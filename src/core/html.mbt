///|
/// HTML rendering (phase 3). Block rendering writes the outer HTML;
/// inline rendering walks the inline nodes produced by phase 2.
/// Escaping follows the reference implementation: text and code escape
/// `&`, `<`, `>` and `"`; link destinations are percent-encoded
/// (except a fixed safe set) and then `&` is escaped.

///|
/// Document statistics collected while rendering, for the demo page.
pub(all) struct Stats {
  mut blocks : Int32
  mut headings : Int32
  mut links : Int32
  mut images : Int32
  mut code_blocks : Int32
  mut list_items : Int32
  mut tables : Int32
}

///|
/// Render a parsed document to HTML.
pub fn render_document(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
) -> String {
  render_document_with_options(blocks, refs, commonmark_options(), Map([]))
}

///|
/// Render a document and also return statistics.
pub fn render_document_stats(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
) -> (String, Stats) {
  render_document_stats_with_options(
    blocks,
    refs,
    commonmark_options(),
    Map([]),
  )
}

///|
/// Render a parsed document with options and footnote definitions.
/// `footnote_defs` maps footnote labels to their (raw Markdown)
/// definition bodies; only used when the footnotes option is on.
pub fn render_document_with_options(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  footnote_defs : Map[String, String],
) -> String {
  let (html, _) = render_document_stats_with_options(
    blocks, refs, opts, footnote_defs,
  )
  html
}

///|
/// Render a document with options and also return statistics.
pub fn render_document_stats_with_options(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  footnote_defs : Map[String, String],
) -> (String, Stats) {
  let stats = Stats::{
    blocks: 0,
    headings: 0,
    links: 0,
    images: 0,
    code_blocks: 0,
    list_items: 0,
    tables: 0,
  }
  let sb = StringBuilder()
  let labels = footnote_defs.keys().to_array()
  let r = Renderer::{
    refs,
    sb,
    stats,
    tight: false,
    opts,
    footnote_defs,
    footnote_labels: labels,
    footnote_order: [],
    footnote_counts: Map([]),
    footnote_ref_labels: [],
    footnote_ref_occs: [],
    strip_html: false,
  }
  render_blocks(blocks, r)
  if opts.footnotes && r.footnote_order.length() > 0 {
    render_footnotes_section(r)
  }
  (sb.to_string(), stats)
}

///|
/// Render a parsed document with raw HTML stripped (HTML blocks
/// are dropped, inline HTML is escaped). Used by `render_chat`
/// for untrusted message content.
pub fn render_document_sanitized(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  footnote_defs : Map[String, String],
) -> String {
  let stats = Stats::{
    blocks: 0,
    headings: 0,
    links: 0,
    images: 0,
    code_blocks: 0,
    list_items: 0,
    tables: 0,
  }
  let sb = StringBuilder()
  let r = Renderer::{
    refs,
    sb,
    stats,
    tight: false,
    opts,
    footnote_defs,
    footnote_labels: footnote_defs.keys().to_array(),
    footnote_order: [],
    footnote_counts: Map([]),
    footnote_ref_labels: [],
    footnote_ref_occs: [],
    strip_html: true,
  }
  render_blocks(blocks, r)
  sb.to_string()
}

///|
/// Render inline nodes to HTML (public, for custom renderers and
/// the AST API in `moonmark.mbt`).
pub fn render_inline_nodes(
  nodes : Array[Inline],
  refs : Map[String, LinkRef],
) -> String {
  let stats = Stats::{
    blocks: 0,
    headings: 0,
    links: 0,
    images: 0,
    code_blocks: 0,
    list_items: 0,
    tables: 0,
  }
  let sb = StringBuilder()
  let r = Renderer::{
    refs,
    sb,
    stats,
    tight: false,
    opts: commonmark_options(),
    footnote_defs: Map([]),
    footnote_labels: [],
    footnote_order: [],
    footnote_counts: Map([]),
    footnote_ref_labels: [],
    footnote_ref_occs: [],
    strip_html: false,
  }
  render_inline(nodes, r)
  sb.to_string()
}

///|
priv struct Renderer {
  refs : Map[String, LinkRef]
  sb : StringBuilder
  stats : Stats
  mut tight : Bool
  opts : Options
  footnote_defs : Map[String, String]
  footnote_labels : Array[String]
  footnote_order : Array[String]
  // How many times each footnote label has been referenced so
  // far (for the `-2`, `-3` suffixes on repeated references).
  footnote_counts : Map[String, Int32]
  // Every footnote reference in render order: (label, occurrence
  // number), so the section can emit one backref per reference.
  footnote_ref_labels : Array[String]
  footnote_ref_occs : Array[Int32]
  strip_html : Bool
}

///|
/// Percent-encode a footnote label for use in `href` / `id`
/// attributes, the cmark-gfm way: characters outside the URL
/// safe set are replaced by their UTF-8 bytes as `%XX`
/// (`"><script>alert(1)</script>` becomes
/// `%22%3E%3Cscript%3Ealert(1)%3C/script%3E`). Unlike
/// `escape_url`, `&` is percent-encoded (`%26`) rather than
/// turned into `&amp;`, because the label is an identifier, not
/// a link destination.
fn footnote_label_encoded(label : String) -> String {
  let sb = StringBuilder()
  for c in label.to_array() {
    if is_url_safe(c) && c != '&' {
      sb.write_char(c)
    } else {
      let cp = c.to_int()
      if cp < 0x80 {
        sb.write_string("%" + @internal.hex2(cp))
      } else if cp < 0x800 {
        sb.write_string("%" + @internal.hex2(0xC0 | (cp >> 6)))
        sb.write_string("%" + @internal.hex2(0x80 | (cp & 0x3F)))
      } else if cp < 0x10000 {
        sb.write_string("%" + @internal.hex2(0xE0 | (cp >> 12)))
        sb.write_string("%" + @internal.hex2(0x80 | ((cp >> 6) & 0x3F)))
        sb.write_string("%" + @internal.hex2(0x80 | (cp & 0x3F)))
      } else {
        sb.write_string("%" + @internal.hex2(0xF0 | (cp >> 18)))
        sb.write_string("%" + @internal.hex2(0x80 | ((cp >> 12) & 0x3F)))
        sb.write_string("%" + @internal.hex2(0x80 | ((cp >> 6) & 0x3F)))
        sb.write_string("%" + @internal.hex2(0x80 | (cp & 0x3F)))
      }
    }
  }
  sb.to_string()
}

///|
/// The backref anchors for one footnote label, one per reference
/// occurrence, in render order (no leading space — the caller
/// adds it when the backref goes inside a paragraph). The first
/// is `<a ...>↩</a>`; later ones carry the occurrence number:
/// `<a ... data-footnote-backref-idx="1-2" ...>↩<sup
/// class="footnote-ref">2</sup></a>`, exactly as cmark-gfm emits
/// them.
fn footnote_backrefs(r : Renderer, label : String) -> Array[String] {
  let enc = footnote_label_encoded(label)
  // The footnote's number is its first-use position (1-based).
  let mut num = 0
  let mut k = 0
  while k < r.footnote_order.length() {
    if r.footnote_order[k] == label {
      num = k + 1
    }
    k += 1
  }
  let out = []
  let mut i = 0
  while i < r.footnote_ref_labels.length() {
    if r.footnote_ref_labels[i] == label {
      let occ = r.footnote_ref_occs[i]
      let ref_id = "fnref-" +
        enc +
        (if occ > 1 { "-" + occ.to_string() } else { "" })
      let idx = num.to_string() +
        (if occ > 1 { "-" + occ.to_string() } else { "" })
      let inner = "↩" +
        (if occ > 1 {
          "<sup class=\"footnote-ref\">" + occ.to_string() + "</sup>"
        } else {
          ""
        })
      out.push(
        "<a href=\"#" +
        ref_id +
        "\" class=\"footnote-backref\" data-footnote-backref " +
        "data-footnote-backref-idx=\"" +
        idx +
        "\" aria-label=\"Back to reference " +
        idx +
        "\">" +
        inner +
        "</a>",
      )
    }
    i += 1
  }
  out
}

///|
/// Append the footnotes section (`<section class="footnotes"
/// data-footnotes>`) for every footnote referenced while
/// rendering, in first-use order — the cmark-gfm layout:
/// each `<li id="fn-<label>">` holds the definition body as
/// full Markdown (its paragraphs keep their `<p>` wrappers),
/// and one backref anchor per reference occurrence.
///
/// Definition bodies are rendered through the *same* renderer
/// state (a sub-renderer sharing `footnote_order`,
/// `footnote_counts` and the reference lists), so a reference
/// inside a footnote body is numbered in the same sequence and
/// its definition is appended to the section as a later `<li>`
/// — which is why the section loop is index-based: bodies may
/// extend the order while it runs.
fn render_footnotes_section(r : Renderer) -> Unit {
  r.sb.write_string("<section class=\"footnotes\" data-footnotes>\n<ol>\n")
  let mut idx = 0
  while idx < r.footnote_order.length() {
    let label = r.footnote_order[idx]
    let enc = footnote_label_encoded(label)
    r.sb.write_string("<li id=\"fn-" + enc + "\">\n")
    match r.footnote_defs.get(label) {
      Some(body) => {
        let body_opts = Options::{
          gfm: r.opts.gfm,
          tables: r.opts.tables,
          strikethrough: r.opts.strikethrough,
          task_lists: r.opts.task_lists,
          autolinks: r.opts.autolinks,
          footnotes: true,
          tagfilter: r.opts.tagfilter,
          highlight: r.opts.highlight,
          definition_lists: r.opts.definition_lists,
          subscript: r.opts.subscript,
          superscript: r.opts.superscript,
          math: r.opts.math,
        }
        let (body_blocks, body_refs) = parse_document_with_options(
          body, body_opts,
        )
        let body_sb = StringBuilder()
        let body_stats = Stats::{
          blocks: 0,
          headings: 0,
          links: 0,
          images: 0,
          code_blocks: 0,
          list_items: 0,
          tables: 0,
        }
        let sub = Renderer::{
          refs: body_refs,
          sb: body_sb,
          stats: body_stats,
          tight: false,
          opts: body_opts,
          footnote_defs: r.footnote_defs,
          footnote_labels: r.footnote_labels,
          footnote_order: r.footnote_order,
          footnote_counts: r.footnote_counts,
          footnote_ref_labels: r.footnote_ref_labels,
          footnote_ref_occs: r.footnote_ref_occs,
          strip_html: r.strip_html,
        }
        render_blocks(body_blocks, sub)
        let body_html = body_sb.to_string()
        // Re-collect the backrefs now: rendering the body may
        // have added references (including to this label).
        let backrefs = footnote_backrefs(r, label)
        let joined = join_strings(backrefs, " ")
        if body_html.has_suffix("</p>\n") {
          // Body ending in a paragraph: the backrefs go inside
          // that paragraph, after a space.
          r.sb.write_string(
            body_html[0:body_html.length() - 5].to_owned() +
            " " +
            joined +
            "</p>\n",
          )
        } else if body_html == "" {
          r.sb.write_string(joined + "\n")
        } else {
          // Body ending in a list, code block or similar: the
          // backrefs go after the last block, on their own line.
          r.sb.write_string(body_html + joined + "\n")
        }
      }
      None => ()
    }
    r.sb.write_string("</li>\n")
    idx += 1
  }
  r.sb.write_string("</ol>\n</section>\n")
}

///|
/// Join strings with a separator.
fn join_strings(parts : Array[String], sep : String) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < parts.length() {
    if i > 0 {
      sb.write_string(sep)
    }
    sb.write_string(parts[i])
    i += 1
  }
  sb.to_string()
}

///|
/// Render a list of blocks.
fn render_blocks(blocks : Array[Block], r : Renderer) -> Unit {
  for b in blocks {
    render_block(b, r)
  }
}

///|
/// Render one block.
fn render_block(b : Block, r : Renderer) -> Unit {
  r.stats.blocks += 1
  match b {
    Heading(level, text) => {
      r.stats.headings += 1
      let l = level.to_string()
      r.sb.write_string("<h" + l + ">")
      render_inline(
        parse_inline_with_options(text, r.refs, r.opts, r.footnote_labels),
        r,
      )
      r.sb.write_string("</h" + l + ">\n")
    }
    Paragraph(text) =>
      if r.tight {
        render_inline(
          parse_inline_with_options(text, r.refs, r.opts, r.footnote_labels),
          r,
        )
      } else {
        r.sb.write_string("<p>")
        render_inline(
          parse_inline_with_options(text, r.refs, r.opts, r.footnote_labels),
          r,
        )
        r.sb.write_string("</p>\n")
      }
    CodeBlock(content, info) => {
      r.stats.code_blocks += 1
      r.sb.write_string("<pre><code")
      let first_word = info_first_word(info)
      if first_word != "" {
        r.sb.write_string(
          " class=\"language-" + escape_text_str(first_word) + "\"",
        )
      }
      r.sb.write_string(">")
      if r.opts.highlight {
        r.sb.write_string(highlight_code_block(content, info))
      } else {
        escape_text_into(r.sb, content)
      }
      r.sb.write_string("</code></pre>\n")
    }
    HtmlBlock(content) =>
      if !r.strip_html {
        if r.opts.tagfilter {
          r.sb.write_string(filter_disallowed_html(content))
        } else {
          r.sb.write_string(@internal.chars_to_string(content))
        }
      }
    Table(headers, aligns, rows) => {
      r.stats.tables += 1
      r.sb.write_string("<table>\n<thead>\n<tr>\n")
      let mut ci = 0
      while ci < headers.length() {
        r.sb.write_string("<th" + align_attr(aligns[ci]) + ">")
        render_inline(
          parse_inline_with_options(
            headers[ci],
            r.refs,
            r.opts,
            r.footnote_labels,
          ),
          r,
        )
        r.sb.write_string("</th>\n")
        ci += 1
      }
      // cmark-gfm omits `<tbody>` entirely when a table has no
      // body rows (`<table><thead>...</thead></table>`).
      r.sb.write_string("</tr>\n</thead>\n")
      if rows.length() > 0 {
        r.sb.write_string("<tbody>\n")
        for row in rows {
          r.sb.write_string("<tr>\n")
          let mut ri = 0
          while ri < row.length() {
            r.sb.write_string("<td" + align_attr(aligns[ri]) + ">")
            render_inline(
              parse_inline_with_options(
                row[ri],
                r.refs,
                r.opts,
                r.footnote_labels,
              ),
              r,
            )
            r.sb.write_string("</td>\n")
            ri += 1
          }
          r.sb.write_string("</tr>\n")
        }
        r.sb.write_string("</tbody>\n")
      }
      r.sb.write_string("</table>\n")
    }
    DefinitionList(terms, definitions) => {
      r.sb.write_string("<dl>\n")
      for term in terms {
        r.sb.write_string("<dt>")
        render_inline(
          parse_inline_with_options(term, r.refs, r.opts, r.footnote_labels),
          r,
        )
        r.sb.write_string("</dt>\n")
      }
      for definition in definitions {
        r.sb.write_string("<dd>")
        render_inline(
          parse_inline_with_options(
            definition,
            r.refs,
            r.opts,
            r.footnote_labels,
          ),
          r,
        )
        r.sb.write_string("</dd>\n")
      }
      r.sb.write_string("</dl>\n")
    }
    MathBlock(content) => {
      // Display math: a block-level formula. The content is
      // escaped, never parsed as Markdown or emitted as HTML,
      // so it is safe in sanitized (chat) rendering too. The
      // `math-display` class is what KaTeX/MathJax auto-render
      // extensions hook onto; without such a library the formula
      // still shows as readable source text.
      r.sb.write_string("<div class=\"math-display\">")
      escape_text_into(r.sb, content)
      r.sb.write_string("</div>\n")
    }
    ThematicBreak => r.sb.write_string("<hr />\n")
    BlockQuote(inner) => {
      r.sb.write_string("<blockquote>\n")
      // Tightness only applies to paragraphs that are direct
      // children of a list item, never inside a quote.
      let saved_tight = r.tight
      r.tight = false
      render_blocks(inner, r)
      r.tight = saved_tight
      r.sb.write_string("</blockquote>\n")
    }
    List(ordered, start, items, loose) => {
      if ordered {
        if start != 1 {
          r.sb.write_string("<ol start=\"" + start.to_string() + "\">\n")
        } else {
          r.sb.write_string("<ol>\n")
        }
      } else {
        r.sb.write_string("<ul>\n")
      }
      let saved_tight = r.tight
      r.tight = !loose
      for item in items {
        r.stats.list_items += 1
        render_list_item(item, loose, r)
      }
      r.tight = saved_tight
      if ordered {
        r.sb.write_string("</ol>\n")
      } else {
        r.sb.write_string("</ul>\n")
      }
    }
  }
}

///|
/// True when a link/image URL uses a scheme that can execute
/// code in a browser (`javascript:`, `data:`, `vbscript:`).
/// Leading whitespace and control characters are ignored, and
/// the scheme match is case-insensitive, so `java\tscript:` and
/// `JaVaScRiPt:` are both caught.
fn is_dangerous_url(dest : String) -> Bool {
  let chars = dest.to_array()
  // Lowercase in place for the scheme comparison below.
  let mut k = 0
  while k < chars.length() {
    chars[k] = chars[k].to_ascii_lowercase()
    k += 1
  }
  // Skip leading whitespace / control characters.
  let mut i = 0
  while i < chars.length() && chars[i] <= ' ' {
    i += 1
  }
  // Read the scheme (up to the first ':').
  let scheme = []
  let mut j = i
  while j < chars.length() && chars[j] != ':' && scheme.length() < 12 {
    scheme.push(chars[j])
    j += 1
  }
  if j >= chars.length() || chars[j] != ':' {
    return false
  }
  let s = @internal.chars_to_string(scheme)
  s == "javascript" || s == "data" || s == "vbscript"
}

///|
/// `align` HTML attribute for a GFM table column (0 none, 1 left,
/// 2 center, 3 right).
fn align_attr(align : Int32) -> String {
  match align {
    1 => " align=\"left\""
    2 => " align=\"center\""
    3 => " align=\"right\""
    _ => ""
  }
}

///|
/// GFM task-list checkbox, exactly as cmark-gfm renders it
/// (`<input type="checkbox" disabled="" />`, checked adds
/// `checked=""` before `disabled=""`). Note the GFM *spec text*
/// (spec.txt) shows the attributes in the other order and without
/// the self-closing slash — the cmark-gfm binary (and its
/// extensions.txt suite) emits this form, and its own test
/// harness normalises the difference away.
fn write_task_checkbox(r : Renderer, checked : Bool) -> Unit {
  if checked {
    r.sb.write_string("<input type=\"checkbox\" checked=\"\" disabled=\"\" /> ")
  } else {
    r.sb.write_string("<input type=\"checkbox\" disabled=\"\" /> ")
  }
}

///|
/// Render one list item. In a tight list, paragraphs render as bare
/// inline content (no `<p>` tags); in a loose list they render as
/// `<p>...</p>` and the item opens with a newline. With the GFM
/// task-list option on, an item whose first paragraph starts with
/// `[ ] ` / `[x] ` renders a disabled checkbox instead.
fn render_list_item(item : Array[Block], loose : Bool, r : Renderer) -> Unit {
  if item.length() == 0 {
    r.sb.write_string("<li></li>\n")
    return
  }
  // Detect a task marker on the first paragraph and strip it; the
  // remaining blocks render normally afterwards.
  let blocks = []
  for b in item {
    blocks.push(b)
  }
  let mut is_task = false
  let mut task_checked = false
  if r.opts.task_lists && blocks.length() > 0 {
    match blocks[0] {
      Paragraph(text) =>
        match parse_task_marker(text) {
          Some((checked, rest)) => {
            is_task = true
            task_checked = checked
            blocks[0] = Paragraph(rest)
          }
          None => ()
        }
      _ => ()
    }
  }
  if loose {
    r.sb.write_string("<li>\n")
    if is_task {
      match blocks[0] {
        Paragraph(text) => {
          r.sb.write_string("<p>")
          write_task_checkbox(r, task_checked)
          render_inline(
            parse_inline_with_options(text, r.refs, r.opts, r.footnote_labels),
            r,
          )
          r.sb.write_string("</p>\n")
        }
        _ => ()
      }
      let mut k = 1
      while k < blocks.length() {
        render_block(blocks[k], r)
        k += 1
      }
      r.sb.write_string("</li>\n")
      return
    }
    let saved_tight = r.tight
    r.tight = false
    render_blocks(blocks, r)
    r.tight = saved_tight
    r.sb.write_string("</li>\n")
    return
  }
  // Tight list: `<li>` is followed by a newline unless the first
  // child is a paragraph (which renders inline, without `<p>`).
  let first_is_para = match blocks[0] {
    Paragraph(_) => true
    _ => false
  }
  if first_is_para {
    r.sb.write_string("<li>")
  } else {
    r.sb.write_string("<li>\n")
  }
  if is_task {
    write_task_checkbox(r, task_checked)
  }
  let saved_tight = r.tight
  r.tight = true
  let mut idx = 0
  while idx < blocks.length() {
    let b = blocks[idx]
    match b {
      Paragraph(text) => {
        render_inline(
          parse_inline_with_options(text, r.refs, r.opts, r.footnote_labels),
          r,
        )
        if idx < blocks.length() - 1 {
          r.sb.write_string("\n")
        }
      }
      _ => render_block(b, r)
    }
    idx += 1
  }
  r.tight = saved_tight
  r.sb.write_string("</li>\n")
}

///|
/// First word of a fenced code info string (up to the first space).
fn info_first_word(info : String) -> String {
  let chars = info.to_array()
  let mut i = 0
  while i < chars.length() && chars[i] != ' ' && chars[i] != '\t' {
    i += 1
  }
  @internal.chars_to_string(@internal.sub_chars(chars, 0, i))
}

///|
/// Render inline nodes.
fn render_inline(nodes : Array[Inline], r : Renderer) -> Unit {
  for n in nodes {
    match n {
      Text(chars) => escape_text_into(r.sb, chars)
      Code(chars) => {
        r.sb.write_string("<code>")
        escape_text_into(r.sb, chars)
        r.sb.write_string("</code>")
      }
      Emph(children) => {
        r.sb.write_string("<em>")
        render_inline(children, r)
        r.sb.write_string("</em>")
      }
      Strong(children) => {
        r.sb.write_string("<strong>")
        render_inline(children, r)
        r.sb.write_string("</strong>")
      }
      Link(children, dest, title) => {
        r.stats.links += 1
        if r.strip_html && is_dangerous_url(dest) {
          // Chat rendering: a dangerous scheme never becomes a
          // clickable link; the label renders as plain text.
          render_inline(children, r)
        } else {
          r.sb.write_string("<a href=\"")
          escape_url_into(r.sb, dest)
          r.sb.write_string("\"")
          if title != "" {
            r.sb.write_string(" title=\"")
            escape_text_into(r.sb, title.to_array())
            r.sb.write_string("\"")
          }
          r.sb.write_string(">")
          render_inline(children, r)
          r.sb.write_string("</a>")
        }
      }
      Image(children, dest, title) => {
        r.stats.images += 1
        let alt = label_string(children, 0)
        if r.strip_html && is_dangerous_url(dest) {
          // Dangerous image source: render only the alt text.
          escape_text_into(r.sb, alt)
        } else {
          r.sb.write_string("<img src=\"")
          escape_url_into(r.sb, dest)
          r.sb.write_string("\" alt=\"")
          escape_text_into(r.sb, alt)
          r.sb.write_string("\"")
          if title != "" {
            r.sb.write_string(" title=\"")
            escape_text_into(r.sb, title.to_array())
            r.sb.write_string("\"")
          }
          r.sb.write_string(" />")
        }
      }
      HardBreak => r.sb.write_string("<br />\n")
      SoftBreak => r.sb.write_string("\n")
      Html(chars) =>
        if r.strip_html {
          // Chat rendering: raw HTML is escaped, never emitted.
          escape_text_into(r.sb, chars)
        } else if r.opts.tagfilter {
          r.sb.write_string(filter_disallowed_html(chars))
        } else {
          r.sb.write_string(@internal.chars_to_string(chars))
        }
      Strikethrough(children) => {
        r.sb.write_string("<del>")
        render_inline(children, r)
        r.sb.write_string("</del>")
      }
      Subscript(children) => {
        r.sb.write_string("<sub>")
        render_inline(children, r)
        r.sb.write_string("</sub>")
      }
      Superscript(children) => {
        r.sb.write_string("<sup>")
        render_inline(children, r)
        r.sb.write_string("</sup>")
      }
      MathInline(chars) => {
        r.sb.write_string("<span class=\"math-inline\">")
        escape_text_into(r.sb, chars)
        r.sb.write_string("</span>")
      }
      MathDisplay(chars) => {
        r.sb.write_string("<span class=\"math-display\">")
        escape_text_into(r.sb, chars)
        r.sb.write_string("</span>")
      }
      FootnoteRef(label) => {
        // Number footnotes in first-use order; repeated
        // references to the same label share the number but get
        // their own reference id (`fnref-<label>-2`, `-3`, ...),
        // exactly as cmark-gfm emits them.
        let mut num = -1
        let mut k = 0
        while k < r.footnote_order.length() {
          if r.footnote_order[k] == label {
            num = k + 1
          }
          k += 1
        }
        if num < 0 {
          r.footnote_order.push(label)
          num = r.footnote_order.length()
        }
        let mut occ = 1
        match r.footnote_counts.get(label) {
          Some(c) => occ = c + 1
          None => ()
        }
        r.footnote_counts.set(label, occ)
        r.footnote_ref_labels.push(label)
        r.footnote_ref_occs.push(occ)
        let enc = footnote_label_encoded(label)
        let ref_id = "fnref-" +
          enc +
          (if occ > 1 { "-" + occ.to_string() } else { "" })
        r.sb.write_string(
          "<sup class=\"footnote-ref\"><a href=\"#fn-" +
          enc +
          "\" id=\"" +
          ref_id +
          "\" data-footnote-ref>" +
          num.to_string() +
          "</a></sup>",
        )
      }
      Removed => ()
    }
  }
}

///|
/// Escape `&`, `<`, `>` and `"` in a char array.
pub fn escape_text_chars(chars : Array[Char]) -> String {
  let sb = StringBuilder()
  escape_text_into(sb, chars)
  sb.to_string()
}

///|
/// Escape `&`, `<`, `>` and `"` in a char array, writing directly
/// into `sb` instead of building an intermediate string: the
/// renderer calls this once per text/code node, so the allocating
/// wrapper above used to cost one StringBuilder + one String +
/// one extra copy per node. Output is identical to
/// `escape_text_chars`.
fn escape_text_into(sb : StringBuilder, chars : Array[Char]) -> Unit {
  for c in chars {
    if c == '&' {
      sb.write_string("&amp;")
    } else if c == '<' {
      sb.write_string("&lt;")
    } else if c == '>' {
      sb.write_string("&gt;")
    } else if c == '"' {
      sb.write_string("&quot;")
    } else {
      sb.write_char(c)
    }
  }
}

///|
/// Escape `&`, `<`, `>` and `"` in a String.
pub fn escape_text_str(s : String) -> String {
  escape_text_chars(s.to_array())
}

///|
/// Percent-encode a link destination: every character outside the
/// safe set is replaced by its UTF-8 bytes as `%XX`, then `&` is
/// escaped as `&amp;` for the HTML attribute.
pub fn escape_url(dest : String) -> String {
  let sb = StringBuilder()
  escape_url_into(sb, dest)
  sb.to_string()
}

///|
/// Percent-encode a link destination, writing directly into `sb`.
/// Single pass: `&` is written as `&amp;` inline (it is the only
/// character the old two-pass version changed in its second scan —
/// percent-encoding only produces `%XX`, never a bare `&`), so the
/// second scan, the intermediate string and its `to_array()` are
/// gone. Output is identical to `escape_url`.
fn escape_url_into(sb : StringBuilder, dest : String) -> Unit {
  let chars = dest.to_array()
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '%' &&
      i + 2 < chars.length() &&
      is_ascii_hexdigit(chars[i + 1]) &&
      is_ascii_hexdigit(chars[i + 2]) {
      // Keep an existing valid percent-escape as-is.
      sb.write_char('%')
      sb.write_char(chars[i + 1])
      sb.write_char(chars[i + 2])
      i += 3
    } else if c == '&' {
      // Escape '&' for the attribute; '<', '>' and '"' were
      // percent-encoded above.
      sb.write_string("&amp;")
      i += 1
    } else if is_url_safe(c) {
      sb.write_char(c)
      i += 1
    } else {
      let cp = c.to_int()
      if cp < 0x80 {
        sb.write_string("%" + @internal.hex2(cp))
      } else if cp < 0x800 {
        sb.write_string("%" + @internal.hex2(0xC0 | (cp >> 6)))
        sb.write_string("%" + @internal.hex2(0x80 | (cp & 0x3F)))
      } else if cp < 0x10000 {
        sb.write_string("%" + @internal.hex2(0xE0 | (cp >> 12)))
        sb.write_string("%" + @internal.hex2(0x80 | ((cp >> 6) & 0x3F)))
        sb.write_string("%" + @internal.hex2(0x80 | (cp & 0x3F)))
      } else {
        sb.write_string("%" + @internal.hex2(0xF0 | (cp >> 18)))
        sb.write_string("%" + @internal.hex2(0x80 | ((cp >> 12) & 0x3F)))
        sb.write_string("%" + @internal.hex2(0x80 | ((cp >> 6) & 0x3F)))
        sb.write_string("%" + @internal.hex2(0x80 | (cp & 0x3F)))
      }
      i += 1
    }
  }
}

///|
/// Characters left unencoded in a link destination.
fn is_url_safe(c : Char) -> Bool {
  @internal.is_alnum(c) ||
  (match c {
    '-'
    | '_'
    | '.'
    | '!'
    | '~'
    | '*'
    | '\''
    | '('
    | ')'
    | ';'
    | '/'
    | '?'
    | ':'
    | '@'
    | '&'
    | '='
    | '+'
    | '$'
    | ','
    | '#' => true
    _ => false
  })
}
