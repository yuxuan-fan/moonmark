///|
/// HTML → Markdown reverse converter.
///
/// Parses an HTML fragment (or a whole document) into moonmark's
/// own AST (`Block` / `Inline` in `ast.mbt`) and renders Markdown
/// from it, so `Markdown → HTML → Markdown` is a round-trip that
/// preserves meaning on representative documents. The public
/// entry points are `html_to_markdown` (one call), `parse_html`
/// (HTML → AST) and `render_markdown` (AST → Markdown).
///
/// Covered tags: `h1`–`h6`, `p`, `em`/`i`, `strong`/`b`, `a`,
/// `img`, `ul`/`ol`/`li`, `blockquote`, `code`/`pre` (with the
/// `language-*` class as the fenced-code info string), GFM
/// tables, `hr`, `br`, `del`/`s` (strikethrough), task-list
/// checkboxes (`<input type="checkbox">` inside `<li>`),
/// definition lists (`dl`/`dt`/`dd`). Nested inline content
/// inside blocks works; `div`/`section`/`article` and friends
/// are transparent containers.
///
/// Behaviour on the rest (deliberate, not accidental):
/// - HTML entities are decoded with the link parser's
///   `decode_entities` (`&amp;`, `&copy;`, `&#169;`,
///   `&#xA9;`, …); an unknown or unterminated entity is kept
///   literally, and code point 0 / surrogates / values above
///   U+10FFFF become U+FFFD.
/// - Unknown tags are dropped but their text content is kept;
///   unknown *attributes* are ignored except `href`/`src`/`alt`/
///   `title`/`class` (code language) / `align` (table columns) /
///   `start` (ordered lists) / `type`+`checked` (task lists).
/// - `script`, `style`, `head` (and everything inside them) and
///   `textarea` are dropped entirely, including their text:
///   they are not document content.
/// - `sub`/`sup` have no CommonMark spelling, so the tags are
///   dropped and their text is kept.
/// - Malformed HTML is tolerated: a stray close tag is ignored,
///   an unclosed element is closed at end of input, a `<` that
///   does not start a tag is literal text, and a close tag for
///   an outer element closes the innermost open element too
///   (mismatched nesting unwinds one level at a time).
///   Nesting deeper than 200 levels stops recursing (the inner
///   elements are dropped but their text is still collected).
///
/// Round-trip fidelity is *meaning-preserving, not lossless*.
/// What is lost is listed in the README and CHANGELOG; the
/// headline items: raw HTML blocks become their text content,
/// fenced-code info strings keep only the first word (the
/// `language-*` class), reference-style links become inline
/// links, soft line breaks become spaces, tight/loose list
/// nuance is re-derived from the HTML (a list is loose when an
/// item holds two blocks or a non-paragraph block), and
/// footnotes / math / `sub`/`sup` do not survive (their text
/// does, except the footnote section's numbering).

///|
/// Convert HTML to Markdown in one call: parse it into the AST
/// and render Markdown from the AST.
///
/// ```moonbit nocheck
/// @moonmark.html_to_markdown("<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n")
/// // "# Hello\n\nA *brave* new world.\n"
/// ```
pub fn html_to_markdown(html : String) -> String {
  render_markdown(parse_html(html))
}

///|
/// Convert `html` to Markdown `count` times and return the total
/// wall-clock time in milliseconds. Mirrors `bench_render_ms`;
/// used by `cmd/bench` for the public benchmarks page.
pub fn bench_html_to_markdown_ms(html : String, count : Int32) -> Double {
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < count {
    // Keep the result alive so the conversion is not optimised away.
    keeper.keep(html_to_markdown(html))
    i += 1
  }
  @bench.monotonic_clock_end(start) / 1000.0
}

///|
/// Parse HTML into moonmark's block AST. Text-bearing blocks
/// keep their inline content as Markdown source text (already
/// converted from the HTML inline elements), so `render_markdown`
/// can emit it directly; `render` / `render_ast` on the same
/// tree re-parses that inline text with the normal inline
/// parser.
pub fn parse_html(html : String) -> Array[Block] {
  let p = HtmlParser::new(html)
  let nodes = p.parse_nodes(None, 0)
  nodes_to_blocks(nodes)
}

///|
/// Render a parsed block tree to Markdown. This is the Markdown
/// counterpart of `render_ast`: headings, paragraphs, code
/// blocks, quotes, lists (including task lists), GFM tables,
/// definition lists, thematic breaks and raw HTML blocks are
/// all emitted; anything the AST cannot spell in Markdown is
/// rendered in its closest form (see the module doc).
pub fn render_markdown(blocks : Array[Block]) -> String {
  let sb = StringBuilder()
  render_blocks_md(blocks, false, sb)
  sb.to_string()
}

// ---------------------------------------------------------------------
// HTML tree
// ---------------------------------------------------------------------

///|
/// One node of the parsed HTML tree. Attributes keep their raw
/// (entity-decoded) values; text is already entity-decoded.
priv enum HtmlNode {
  HtmlText(Array[Char])
  HtmlElem(String, Array[(String, String)], Array[HtmlNode])
}

///|
/// A tolerant, single-pass HTML parser: it builds a tree, never
/// fails, and drops nothing it can keep as text. Tag and
/// attribute names are lowercased.
priv struct HtmlParser {
  chars : Array[Char]
  mut pos : Int32
}

///|
fn HtmlParser::new(html : String) -> HtmlParser {
  HtmlParser::{ chars: html.to_array(), pos: 0, }
}

///|
fn HtmlParser::eof(self : HtmlParser) -> Bool {
  self.pos >= self.chars.length()
}

///|
/// True when the input at the cursor starts with `s`.
fn HtmlParser::starts_with(self : HtmlParser, s : String) -> Bool {
  let w = s.to_array()
  if self.pos + w.length() > self.chars.length() {
    return false
  }
  let mut i = 0
  while i < w.length() {
    if self.chars[self.pos + i] != w[i] {
      return false
    }
    i += 1
  }
  true
}

///|
/// Parse sibling nodes until end of input, or until the close
/// tag `stop` (which is consumed). `depth` guards against
/// pathological nesting: past 200 levels elements are kept
/// as empty shells and their text is collected as siblings.
fn HtmlParser::parse_nodes(
  self : HtmlParser,
  stop : String?,
  depth : Int32,
) -> Array[HtmlNode] {
  let nodes = []
  while !self.eof() {
    if self.chars[self.pos] == '<' {
      if self.starts_with("<!--") {
        self.skip_comment()
        continue
      }
      if self.starts_with("<!") || self.starts_with("<?") {
        self.skip_to_gt()
        continue
      }
      if self.starts_with("</") {
        let name = self.parse_close_tag()
        match stop {
          Some(s) =>
            if name == s {
              return nodes
            } else {
              // A close tag for an outer element: this
              // element ends here too. The caller sees the
              // tag as already consumed and decides what it
              // closes; mismatched nesting unwinds one level
              // at a time.
              return nodes
            }
          // A stray close tag at the top level: ignore it.
          None => continue
        }
      }
      match self.try_parse_open_tag() {
        Some((name, attrs, self_closing)) =>
          if is_void_tag(name) || self_closing {
            nodes.push(HtmlElem(name, attrs, []))
          } else if is_skip_content_tag(name) {
            // script / style / head / textarea: drop the
            // whole subtree, including its text.
            self.skip_to_close_tag(name)
          } else if depth >= 200 {
            // Too deep: keep the element as an empty shell;
            // its text still arrives as following siblings.
            nodes.push(HtmlElem(name, attrs, []))
          } else {
            let children = self.parse_nodes(Some(name), depth + 1)
            nodes.push(HtmlElem(name, attrs, children))
          }
        // '<' that does not start a tag is literal text.
        None => {
          self.pos += 1
          nodes.push(HtmlText(['<']))
        }
      }
    } else {
      let text = self.read_text()
      if text.length() > 0 {
        nodes.push(HtmlText(text))
      }
    }
  }
  nodes
}

///|
/// Read text up to the next `<` (or end of input) and decode
/// HTML entities in it.
fn HtmlParser::read_text(self : HtmlParser) -> Array[Char] {
  let raw = []
  while !self.eof() && self.chars[self.pos] != '<' {
    raw.push(self.chars[self.pos])
    self.pos += 1
  }
  // Fast path: no '&', no entities — skip the String round-trip.
  let mut has_amp = false
  for c in raw {
    if c == '&' {
      has_amp = true
      break
    }
  }
  if !has_amp {
    return raw
  }
  // Reuse the link parser's entity decoder (named, decimal and
  // hex references; unknown or malformed ones stay literal).
  decode_entities(@internal.chars_to_string(raw)).to_array()
}

///|
/// Skip a comment (`<!-- ... -->`); an unterminated comment
/// runs to end of input.
fn HtmlParser::skip_comment(self : HtmlParser) -> Unit {
  self.pos += 4
  while !self.eof() && !self.starts_with("-->") {
    self.pos += 1
  }
  if self.starts_with("-->") {
    self.pos += 3
  }
}

///|
/// Skip to just after the next `>` (doctype, processing
/// instruction, bogus markup); an unterminated one runs to
/// end of input.
fn HtmlParser::skip_to_gt(self : HtmlParser) -> Unit {
  while !self.eof() && self.chars[self.pos] != '>' {
    self.pos += 1
  }
  if !self.eof() {
    self.pos += 1
  }
}

///|
/// Parse a close tag at the cursor (`</name ...>`), consuming
/// through the `>`, and return the lowercased name. An
/// unterminated close tag consumes to end of input.
fn HtmlParser::parse_close_tag(self : HtmlParser) -> String {
  self.pos += 2
  self.skip_inline_ws()
  let name = self.read_tag_name()
  self.skip_to_gt()
  name
}

///|
/// Try to parse an open tag at the cursor. Returns
/// (lowercased name, attributes, self-closing) and consumes
/// through the `>`; returns None (consuming nothing) when the
/// `<` is not followed by an ASCII letter, i.e. not a tag.
fn HtmlParser::try_parse_open_tag(
  self : HtmlParser,
) -> (String, Array[(String, String)], Bool)? {
  let start = self.pos
  let next = if self.pos + 1 < self.chars.length() {
    Some(self.chars[self.pos + 1])
  } else {
    None
  }
  match next {
    Some(c) => if !@internal.is_alpha(c) { return None }
    None => return None
  }
  self.pos += 1
  let name = self.read_tag_name()
  let attrs = []
  let mut self_closing = false
  let mut done = false
  while !self.eof() && !done {
    self.skip_inline_ws()
    if self.eof() {
      done = true
    } else if self.chars[self.pos] == '>' {
      self.pos += 1
      done = true
    } else if self.starts_with("/>") {
      self.pos += 2
      self_closing = true
      done = true
    } else if self.chars[self.pos] == '/' {
      // A lone '/' before something else: skip it.
      self.pos += 1
    } else {
      match self.read_attr() {
        Some(pair) => attrs.push(pair)
        // An attribute that cannot be read: skip one char so
        // the loop always makes progress.
        None => self.pos += 1
      }
    }
  }
  // A tag with an empty name (cannot happen: the first char
  // was checked to be a letter) is rejected defensively.
  if name == "" {
    self.pos = start
    return None
  }
  Some((name, attrs, self_closing))
}

///|
/// Read a tag or attribute name at the cursor (ASCII letters,
/// digits, `-`, `_`, `:`, `.`), lowercased.
fn HtmlParser::read_tag_name(self : HtmlParser) -> String {
  let out = []
  while !self.eof() {
    let c = self.chars[self.pos]
    if @internal.is_alnum(c) || c == '-' || c == '_' || c == ':' || c == '.' {
      out.push(c.to_ascii_lowercase())
      self.pos += 1
    } else {
      break
    }
  }
  @internal.chars_to_string(out)
}

///|
/// Skip spaces, tabs, newlines and carriage returns.
fn HtmlParser::skip_inline_ws(self : HtmlParser) -> Unit {
  while !self.eof() {
    let c = self.chars[self.pos]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      self.pos += 1
    } else {
      break
    }
  }
}

///|
/// Read one attribute at the cursor: `name`, `name=value`,
/// `name="value"` or `name='value'`. The value is
/// entity-decoded; a valueless attribute gets `""`. Returns
/// None when there is no attribute name here.
fn HtmlParser::read_attr(self : HtmlParser) -> (String, String)? {
  let name = self.read_tag_name()
  if name == "" {
    return None
  }
  self.skip_inline_ws()
  if self.eof() || self.chars[self.pos] != '=' {
    return Some((name, ""))
  }
  self.pos += 1
  self.skip_inline_ws()
  if self.eof() {
    return Some((name, ""))
  }
  let quote = self.chars[self.pos]
  if quote == '"' || quote == '\'' {
    self.pos += 1
    let raw = []
    while !self.eof() && self.chars[self.pos] != quote {
      raw.push(self.chars[self.pos])
      self.pos += 1
    }
    if !self.eof() {
      self.pos += 1
    }
    Some((name, decode_entities(@internal.chars_to_string(raw))))
  } else {
    let raw = []
    while !self.eof() {
      let c = self.chars[self.pos]
      if c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '>' {
        break
      }
      raw.push(c)
      self.pos += 1
    }
    Some((name, decode_entities(@internal.chars_to_string(raw))))
  }
}

///|
/// Skip raw text up to the matching close tag `</name ...>`
/// (case-insensitive) and consume that tag. Used for elements
/// whose content is not document text (`script`, `style`,
/// `head`, `textarea`). No such tag means: skip to end of input.
fn HtmlParser::skip_to_close_tag(self : HtmlParser, name : String) -> Unit {
  let needle = ("</" + name).to_array()
  while !self.eof() {
    if self.chars[self.pos] == '<' &&
      self.pos + needle.length() <= self.chars.length() {
      let mut ok = true
      let mut k = 0
      while k < needle.length() {
        if self.chars[self.pos + k].to_ascii_lowercase() != needle[k] {
          ok = false
          break
        }
        k += 1
      }
      if ok {
        let after = self.pos + needle.length()
        if after >= self.chars.length() {
          self.pos = self.chars.length()
          return
        }
        let c = self.chars[after]
        if c == ' ' ||
          c == '\t' ||
          c == '\n' ||
          c == '\r' ||
          c == '>' ||
          c == '/' {
          self.skip_to_gt()
          return
        }
      }
    }
    self.pos += 1
  }
}

///|
/// Void elements: never have children or a close tag.
fn is_void_tag(tag : String) -> Bool {
  match tag {
    "area"
    | "base"
    | "br"
    | "col"
    | "embed"
    | "hr"
    | "img"
    | "input"
    | "link"
    | "meta"
    | "param"
    | "source"
    | "track"
    | "wbr" => true
    _ => false
  }
}

///|
/// Elements whose whole subtree is dropped (not document text).
fn is_skip_content_tag(tag : String) -> Bool {
  match tag {
    "script" | "style" | "head" | "textarea" => true
    _ => false
  }
}

///|
/// Elements that start a block in `nodes_to_blocks`. Anything
/// else is inline (or transparent at the inline level).
fn is_block_tag(tag : String) -> Bool {
  match tag {
    "p"
    | "h1"
    | "h2"
    | "h3"
    | "h4"
    | "h5"
    | "h6"
    | "pre"
    | "blockquote"
    | "ul"
    | "ol"
    | "li"
    | "table"
    | "thead"
    | "tbody"
    | "tfoot"
    | "tr"
    | "td"
    | "th"
    | "hr"
    | "dl"
    | "dt"
    | "dd"
    | "div"
    | "section"
    | "article"
    | "main"
    | "header"
    | "footer"
    | "nav"
    | "aside"
    | "figure"
    | "figcaption"
    | "body"
    | "html"
    | "center"
    | "fieldset"
    | "details"
    | "summary"
    | "address"
    | "form"
    | "hgroup"
    | "caption"
    | "colgroup"
    | "col"
    | "legend"
    | "dialog" => true
    _ => false
  }
}

// ---------------------------------------------------------------------
// HTML tree -> AST blocks
// ---------------------------------------------------------------------

///|
/// Convert parsed HTML nodes to blocks. Consecutive inline
/// nodes are gathered into one paragraph; a block element
/// flushes the pending paragraph first.
fn nodes_to_blocks(nodes : Array[HtmlNode]) -> Array[Block] {
  let blocks = []
  let mut acc = []
  for node in nodes {
    match node {
      HtmlText(_) => acc.push(node)
      HtmlElem(tag, attrs, children) =>
        if is_block_tag(tag) {
          acc = flush_inline_para(blocks, acc)
          append_block_elem(blocks, tag, attrs, children)
        } else {
          acc.push(node)
        }
    }
  }
  ignore(flush_inline_para(blocks, acc))
  blocks
}

///|
/// Turn the accumulated inline nodes into a paragraph (when
/// non-empty after trimming) and return a fresh accumulator.
fn flush_inline_para(
  blocks : Array[Block],
  acc : Array[HtmlNode],
) -> Array[HtmlNode] {
  if acc.length() > 0 {
    let text = trim_md_chars(inline_md(acc, false))
    if text.length() > 0 {
      blocks.push(Paragraph(text))
    }
  }
  []
}

///|
/// Convert one block-level element and append its block(s).
fn append_block_elem(
  blocks : Array[Block],
  tag : String,
  attrs : Array[(String, String)],
  children : Array[HtmlNode],
) -> Unit {
  match tag {
    "h1" | "h2" | "h3" | "h4" | "h5" | "h6" => {
      let level = tag.to_array()[1].to_int() - '0'.to_int()
      let text = trim_md_chars(inline_md(children, false))
      if text.length() > 0 {
        blocks.push(Heading(level, text))
      }
    }
    "p" =>
      if children_contain_block(children) {
        // Malformed `<p>` holding block children: treat the
        // children as blocks in their own right.
        for b in nodes_to_blocks(children) {
          blocks.push(b)
        }
      } else {
        let text = trim_md_chars(inline_md(children, false))
        if text.length() > 0 {
          blocks.push(Paragraph(text))
        }
      }
    "pre" => {
      let (info, content) = pre_parts(children)
      blocks.push(CodeBlock(content, info))
    }
    "blockquote" => blocks.push(BlockQuote(nodes_to_blocks(children)))
    "ul" => blocks.push(list_block(false, 1, children))
    "ol" => blocks.push(list_block(true, list_start(attrs), children))
    "table" =>
      match table_block(children) {
        Some(t) => blocks.push(t)
        // A table with no usable rows: keep its text.
        None =>
          for b in nodes_to_blocks(children) {
            blocks.push(b)
          }
      }
    "hr" => blocks.push(ThematicBreak)
    "dl" =>
      match deflist_block(children) {
        Some(d) => blocks.push(d)
        None =>
          for b in nodes_to_blocks(children) {
            blocks.push(b)
          }
      }
    // Transparent containers and stray table/list parts:
    // recurse into their children as blocks.
    _ =>
      for b in nodes_to_blocks(children) {
        blocks.push(b)
      }
  }
}

///|
/// True when any child is a block-level element.
fn children_contain_block(children : Array[HtmlNode]) -> Bool {
  for child in children {
    match child {
      HtmlElem(tag, _, _) => if is_block_tag(tag) { return true }
      _ => ()
    }
  }
  false
}

///|
/// The `language-*` info string and the verbatim content of a
/// `<pre>`: the first `<code>` child supplies both (its class
/// and its raw text); without one, the whole `<pre>` text is
/// the content. Whitespace is preserved exactly, as code.
fn pre_parts(children : Array[HtmlNode]) -> (String, Array[Char]) {
  for child in children {
    match child {
      HtmlElem("code", attrs, code_children) => {
        let info = match get_attr(attrs, "class") {
          Some(cls) => language_from_class(cls)
          None => ""
        }
        return (info, raw_text(code_children))
      }
      _ => ()
    }
  }
  ("", raw_text(children))
}

///|
/// First word after a `language-` (or `lang-`) class token, or
/// `""` when the class has none.
fn language_from_class(cls : String) -> String {
  for token in cls.split(" ") {
    if token.has_prefix("language-") {
      return token[9:].to_owned()
    }
    if token.has_prefix("lang-") {
      return token[5:].to_owned()
    }
  }
  ""
}

///|
/// Verbatim text of a subtree: every text node, in order,
/// with no whitespace collapsing (for `<pre>` / `<code>`).
fn raw_text(nodes : Array[HtmlNode]) -> Array[Char] {
  let out = []
  for node in nodes {
    match node {
      HtmlText(chars) => @internal.push_chars(out, chars)
      HtmlElem(_, _, children) => @internal.push_chars(out, raw_text(children))
    }
  }
  out
}

///|
/// The `start` attribute of an `<ol>` (default 1; anything
/// unparseable is 1).
fn list_start(attrs : Array[(String, String)]) -> Int32 {
  match get_attr(attrs, "start") {
    Some(s) => parse_nonneg_int(s, 1)
    None => 1
  }
}

///|
/// Parse a non-negative integer; `fallback` for anything else.
fn parse_nonneg_int(s : String, fallback : Int32) -> Int32 {
  let chars = s.to_array()
  if chars.length() == 0 {
    return fallback
  }
  let mut v = 0
  for c in chars {
    if !@internal.is_digit(c) {
      return fallback
    }
    v = v * 10 + (c.to_int() - '0'.to_int())
    if v > 1000000 {
      return fallback
    }
  }
  v
}

///|
/// Build a list block from a `<ul>` / `<ol>`'s children. An
/// item whose first child is a checkbox `<input>` becomes a
/// task item (`[ ] ` / `[x] ` on its first paragraph). The
/// list is loose when any item holds two paragraphs (the HTML
/// trace of a blank line between blocks); HTML carries no
/// blank-line information between items, so a source list
/// separated by blank lines alone comes back tight (see the
/// module doc).
fn list_block(
  ordered : Bool,
  start : Int32,
  children : Array[HtmlNode],
) -> Block {
  let items = []
  let mut loose = false
  for child in children {
    match child {
      HtmlElem("li", _, li_children) => {
        let (is_task, checked, rest) = take_task_checkbox(li_children)
        let mut item_blocks = nodes_to_blocks(rest)
        if is_task {
          item_blocks = prepend_task_marker(item_blocks, checked)
        }
        // Loose when an item holds two paragraphs: in the
        // HTML that means the source had a blank line between
        // blocks. A nested list or code block alone does not
        // make the list loose, and blank lines between items
        // leave no trace in HTML (see the module doc).
        let mut paras = 0
        for b in item_blocks {
          match b {
            Paragraph(_) => paras += 1
            _ => ()
          }
        }
        if paras >= 2 {
          loose = true
        }
        items.push(item_blocks)
      }
      // Stray text / elements between items are ignored.
      _ => ()
    }
  }
  List(ordered, start, items, loose)
}

///|
/// When the first child is `<input type="checkbox">`, return
/// (true, checked?, the remaining children); otherwise
/// (false, false, the children unchanged). A valueless
/// `checked` attribute counts as checked.
fn take_task_checkbox(
  children : Array[HtmlNode],
) -> (Bool, Bool, Array[HtmlNode]) {
  if children.length() == 0 {
    return (false, false, children)
  }
  match children[0] {
    HtmlElem("input", attrs, _) =>
      match get_attr(attrs, "type") {
        Some(t) =>
          if @internal.chars_to_string(@internal.ascii_lower(t.to_array())) ==
            "checkbox" {
            let checked = match get_attr(attrs, "checked") {
              Some(_) => true
              None => false
            }
            let rest = []
            let mut i = 1
            while i < children.length() {
              rest.push(children[i])
              i += 1
            }
            (true, checked, rest)
          } else {
            (false, false, children)
          }
        None => (false, false, children)
      }
    _ => (false, false, children)
  }
}

///|
/// Prefix an item's first paragraph with the task marker, so
/// the HTML renderer (which detects `[ ] ` / `[x] ` on the
/// first paragraph) renders the checkbox back. When the item
/// has no paragraph, the marker becomes its own paragraph.
fn prepend_task_marker(
  item_blocks : Array[Block],
  checked : Bool,
) -> Array[Block] {
  let marker = (if checked { "[x] " } else { "[ ] " }).to_array()
  if item_blocks.length() == 0 {
    return [Paragraph(marker)]
  }
  match item_blocks[0] {
    Paragraph(text) => {
      let prefixed = []
      @internal.push_chars(prefixed, marker)
      @internal.push_chars(prefixed, text)
      item_blocks[0] = Paragraph(prefixed)
      item_blocks
    }
    _ => {
      let out = [Paragraph(marker)]
      for b in item_blocks {
        out.push(b)
      }
      out
    }
  }
}

///|
/// Build a GFM table from a `<table>`'s children, or None when
/// there is no usable row. The first `<thead>` row (or, failing
/// that, the first row) is the header; the rest are body rows.
/// Column alignment comes from the cells' `align` attribute;
/// rows are padded / truncated to the header width.
fn table_block(children : Array[HtmlNode]) -> Block? {
  let rows = []
  for child in children {
    match child {
      HtmlElem("thead", _, thead_children) => collect_rows(thead_children, rows)
      HtmlElem("tbody", _, tbody_children) => collect_rows(tbody_children, rows)
      HtmlElem("tfoot", _, tfoot_children) => collect_rows(tfoot_children, rows)
      HtmlElem("tr", _, _) => collect_rows([child], rows)
      _ => ()
    }
  }
  if rows.length() == 0 {
    return None
  }
  // The header is the first row that came from a <thead>, else
  // the first row overall.
  let header_idx = match find_thead_row(children) {
    Some(i) => i
    None => 0
  }
  let header_cells = rows[header_idx]
  let n = header_cells.length()
  if n == 0 {
    return None
  }
  let headers = []
  let aligns = []
  for cell in header_cells {
    match cell {
      (cell_nodes, align) => {
        headers.push(trim_md_chars(inline_md(cell_nodes, true)))
        aligns.push(align)
      }
    }
  }
  let body = []
  let mut ri = 0
  while ri < rows.length() {
    if ri != header_idx {
      let row_cells = []
      let mut ci = 0
      while ci < n {
        if ci < rows[ri].length() {
          let (cell_nodes, _) = rows[ri][ci]
          row_cells.push(trim_md_chars(inline_md(cell_nodes, true)))
        } else {
          row_cells.push([])
        }
        ci += 1
      }
      body.push(row_cells)
    }
    ri += 1
  }
  Some(Table(headers, aligns, body))
}

///|
/// Index (in row order) of the first row that came from a
/// `<thead>`, or None when the table has no `<thead>` rows.
fn find_thead_row(children : Array[HtmlNode]) -> Int32? {
  let mut count = 0
  for child in children {
    match child {
      HtmlElem("thead", _, thead_children) =>
        for grandchild in thead_children {
          match grandchild {
            HtmlElem("tr", _, _) => return Some(count)
            _ => ()
          }
        }
      HtmlElem("tbody", _, tbody_children) =>
        for grandchild in tbody_children {
          match grandchild {
            HtmlElem("tr", _, _) => count += 1
            _ => ()
          }
        }
      HtmlElem("tfoot", _, tfoot_children) =>
        for grandchild in tfoot_children {
          match grandchild {
            HtmlElem("tr", _, _) => count += 1
            _ => ()
          }
        }
      HtmlElem("tr", _, _) => count += 1
      _ => ()
    }
  }
  None
}

///|
/// Append every `<tr>` in `nodes` to `rows`, as a list of
/// (cell children, column alignment) pairs. `th` and `td`
/// are both accepted as cells.
fn collect_rows(
  nodes : Array[HtmlNode],
  rows : Array[Array[(Array[HtmlNode], Int32)]],
) -> Unit {
  for node in nodes {
    match node {
      HtmlElem("tr", _, tr_children) => {
        let cells = []
        for cell in tr_children {
          match cell {
            HtmlElem("th", attrs, cell_children) =>
              cells.push((cell_children, cell_align(attrs)))
            HtmlElem("td", attrs, cell_children) =>
              cells.push((cell_children, cell_align(attrs)))
            _ => ()
          }
        }
        rows.push(cells)
      }
      _ => ()
    }
  }
}

///|
/// Column alignment from a cell's `align` attribute
/// (0 none, 1 left, 2 center, 3 right — the AST's codes).
fn cell_align(attrs : Array[(String, String)]) -> Int32 {
  match get_attr(attrs, "align") {
    Some(a) =>
      match @internal.chars_to_string(@internal.ascii_lower(a.to_array())) {
        "left" => 1
        "center" => 2
        "right" => 3
        _ => 0
      }
    None => 0
  }
}

///|
/// Build a definition list from a `<dl>`'s children, or None
/// when it has no terms or no definitions.
fn deflist_block(children : Array[HtmlNode]) -> Block? {
  let terms = []
  let defs = []
  for child in children {
    match child {
      HtmlElem("dt", _, term_children) =>
        terms.push(trim_md_chars(inline_md(term_children, false)))
      HtmlElem("dd", _, def_children) =>
        defs.push(trim_md_chars(inline_md(def_children, false)))
      _ => ()
    }
  }
  if terms.length() == 0 || defs.length() == 0 {
    None
  } else {
    Some(DefinitionList(terms, defs))
  }
}

///|
/// Value of the first attribute called `name`, or None.
fn get_attr(attrs : Array[(String, String)], name : String) -> String? {
  for (k, v) in attrs {
    if k == name {
      return Some(v)
    }
  }
  None
}

///|
/// Drop leading / trailing spaces, tabs, newlines and carriage
/// returns from a char array.
fn trim_md_chars(chars : Array[Char]) -> Array[Char] {
  let mut s = 0
  let mut e = chars.length()
  while s < e {
    let c = chars[s]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      s += 1
    } else {
      break
    }
  }
  while e > s {
    let c = chars[e - 1]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      e -= 1
    } else {
      break
    }
  }
  @internal.sub_chars(chars, s, e)
}

// ---------------------------------------------------------------------
// HTML inline nodes -> Markdown text
// ---------------------------------------------------------------------

///|
/// Convert inline HTML nodes to Markdown source text.
/// `escape_pipe` is on inside table cells, where a literal
/// `|` would end the cell.
fn inline_md(nodes : Array[HtmlNode], escape_pipe : Bool) -> Array[Char] {
  let w = MdInlineWriter::new(escape_pipe)
  w.write_nodes(nodes)
  w.out
}

///|
/// Mutable writer for one inline run. Text is whitespace-
/// collapsed (HTML semantics: any run becomes one space) and
/// Markdown-escaped; markup elements emit their Markdown
/// spelling around recursively converted children.
priv struct MdInlineWriter {
  out : Array[Char]
  escape_pipe : Bool
}

///|
fn MdInlineWriter::new(escape_pipe : Bool) -> MdInlineWriter {
  MdInlineWriter::{ out: [], escape_pipe, }
}

///|
fn MdInlineWriter::last_char(self : MdInlineWriter) -> Char? {
  if self.out.length() == 0 {
    None
  } else {
    Some(self.out[self.out.length() - 1])
  }
}

///|
/// True at the start of the output or just after a newline:
/// the spot where `#`, `>`, `-`, `+` or an ordered-list
/// marker would start a block, so they need escaping.
fn MdInlineWriter::at_line_start(self : MdInlineWriter) -> Bool {
  match self.last_char() {
    None => true
    Some(c) => c == '\n'
  }
}

///|
fn MdInlineWriter::push_str(self : MdInlineWriter, s : String) -> Unit {
  for c in s.to_array() {
    self.out.push(c)
  }
}

///|
fn MdInlineWriter::push_chars(
  self : MdInlineWriter,
  chars : Array[Char],
) -> Unit {
  for c in chars {
    self.out.push(c)
  }
}

///|
fn MdInlineWriter::write_nodes(
  self : MdInlineWriter,
  nodes : Array[HtmlNode],
) -> Unit {
  for node in nodes {
    match node {
      HtmlText(chars) => self.write_text(chars)
      HtmlElem(tag, attrs, children) => self.write_elem(tag, attrs, children)
    }
  }
}

///|
/// Convert inline children on their own (for emphasis, link
/// labels, …): an empty result means "emit nothing, not even
/// the markers".
fn MdInlineWriter::children_md(
  self : MdInlineWriter,
  children : Array[HtmlNode],
) -> Array[Char] {
  let w = MdInlineWriter::new(self.escape_pipe)
  w.write_nodes(children)
  w.out
}

///|
/// Write one text run: collapse every whitespace run to a
/// single space (never a leading space, never two in a row),
/// backslash-escape characters that would be read as Markdown
/// markup, and escape a `&` that would re-form an entity.
fn MdInlineWriter::write_text(
  self : MdInlineWriter,
  chars : Array[Char],
) -> Unit {
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      match self.last_char() {
        None => ()
        Some(last) => if last != ' ' && last != '\n' { self.out.push(' ') }
      }
      i += 1
      continue
    }
    if self.at_line_start() {
      if c == '#' || c == '>' || c == '-' || c == '+' {
        self.out.push('\\')
      }
    }
    if (c == '.' || c == ')') &&
      self.ends_with_line_start_digits() &&
      next_is_space_or_end(chars, i) {
      // `2024. ` at the start of a line would read as an
      // ordered-list marker: escape the punctuation.
      self.out.push('\\')
    }
    if c == '&' && entity_ahead(chars, i) {
      // `&amp;` in the text must not re-form an entity when
      // the Markdown is parsed again: `\&amp;` renders as
      // the literal text `&amp;`.
      self.out.push('\\')
      self.out.push('&')
      i += 1
      continue
    }
    if needs_md_escape(c) || (c == '|' && self.escape_pipe) {
      self.out.push('\\')
    }
    self.out.push(c)
    i += 1
  }
}

///|
/// True when the writer's output ends with a digit run that
/// starts at the beginning of a line — the run a `.` or `)`
/// after it would turn into an ordered-list marker.
fn MdInlineWriter::ends_with_line_start_digits(self : MdInlineWriter) -> Bool {
  let mut j = self.out.length() - 1
  if j < 0 || !@internal.is_digit(self.out[j]) {
    return false
  }
  while j >= 0 && @internal.is_digit(self.out[j]) {
    j -= 1
  }
  j < 0 || self.out[j] == '\n'
}

///|
/// True when `chars[i]` is the last character, or the next
/// one is a space, tab or newline.
fn next_is_space_or_end(chars : Array[Char], i : Int32) -> Bool {
  i + 1 >= chars.length() ||
  chars[i + 1] == ' ' ||
  chars[i + 1] == '\t' ||
  chars[i + 1] == '\n' ||
  chars[i + 1] == '\r'
}

///|
/// True when the `&` at `chars[i]` starts something that
/// would parse as an entity again: a numeric reference
/// (`&#123;`, `&#xAB;`) or a *known* named reference
/// (`&amp;`). An unknown name (`&nosuch;`) is left alone —
/// the Markdown parser keeps it literal too, so escaping it
/// would only add noise.
fn entity_ahead(chars : Array[Char], i : Int32) -> Bool {
  let len = chars.length()
  if i + 1 >= len {
    return false
  }
  let next = chars[i + 1]
  if next == '#' {
    let mut j = i + 2
    if j < len && (chars[j] == 'x' || chars[j] == 'X') {
      j += 1
      let start = j
      while j < len && is_ascii_hexdigit(chars[j]) {
        j += 1
      }
      j > start && j < len && chars[j] == ';'
    } else {
      let start = j
      while j < len && @internal.is_digit(chars[j]) {
        j += 1
      }
      j > start && j < len && chars[j] == ';'
    }
  } else if @internal.is_alpha(next) {
    let mut j = i + 1
    while j < len && @internal.is_alnum(chars[j]) && j - (i + 1) < 32 {
      j += 1
    }
    if j >= len || chars[j] != ';' {
      return false
    }
    let name = @internal.chars_to_string(@internal.sub_chars(chars, i + 1, j))
    match lookup_entity(name) {
      Some(_) => true
      None => false
    }
  } else {
    false
  }
}

///|
/// Characters that must be backslash-escaped in plain text so
/// the Markdown parser reads them literally.
fn needs_md_escape(c : Char) -> Bool {
  match c {
    '\\' | '`' | '*' | '_' | '[' | ']' | '<' => true
    _ => false
  }
}

///|
/// Convert one inline element.
fn MdInlineWriter::write_elem(
  self : MdInlineWriter,
  tag : String,
  attrs : Array[(String, String)],
  children : Array[HtmlNode],
) -> Unit {
  match tag {
    "em" | "i" => {
      let inner = self.children_md(children)
      if inner.length() > 0 {
        self.out.push('*')
        self.push_chars(inner)
        self.out.push('*')
      }
    }
    "strong" | "b" => {
      let inner = self.children_md(children)
      if inner.length() > 0 {
        self.push_str("**")
        self.push_chars(inner)
        self.push_str("**")
      }
    }
    "del" | "s" | "strike" => {
      let inner = self.children_md(children)
      if inner.length() > 0 {
        self.push_str("~~")
        self.push_chars(inner)
        self.push_str("~~")
      }
    }
    "code" => self.write_code_span(children)
    "a" => self.write_link(attrs, children)
    "img" => self.write_image(attrs)
    "br" =>
      // Hard break: two spaces + newline.
      self.push_str("  \n")
    // Dropped outright (a stray checkbox outside a list, a
    // script/style that survived parsing, …).
    "input" | "script" | "style" => ()
    // No CommonMark spelling: keep the text, drop the tag.
    // (sub / sup / u / mark / kbd / small / span / …)
    _ => self.write_nodes(children)
  }
}

///|
/// Write a code span: pick a backtick fence one longer than
/// the longest backtick run inside, and pad with a space when
/// the content starts or ends with a backtick or a space
/// (otherwise the parser would strip one space at each end).
fn MdInlineWriter::write_code_span(
  self : MdInlineWriter,
  children : Array[HtmlNode],
) -> Unit {
  let content = raw_text(children)
  let mut max_run = 0
  let mut run = 0
  for c in content {
    if c == '`' {
      run += 1
      if run > max_run {
        max_run = run
      }
    } else {
      run = 0
    }
  }
  let fence_len = max_run + 1
  let pad = content.length() > 0 &&
    (
      content[0] == '`' ||
      content[0] == ' ' ||
      content[content.length() - 1] == '`' ||
      content[content.length() - 1] == ' '
    )
  let mut k = 0
  while k < fence_len {
    self.out.push('`')
    k += 1
  }
  if pad {
    self.out.push(' ')
  }
  self.push_chars(content)
  if pad {
    self.out.push(' ')
  }
  k = 0
  while k < fence_len {
    self.out.push('`')
    k += 1
  }
}

///|
/// Write a link. Without an `href` the label is plain text.
/// A label identical to its destination becomes an autolink
/// (`<https://…>`); otherwise `[label](dest)` with an optional
/// ` "title"`.
fn MdInlineWriter::write_link(
  self : MdInlineWriter,
  attrs : Array[(String, String)],
  children : Array[HtmlNode],
) -> Unit {
  let href = match get_attr(attrs, "href") {
    Some(h) => h
    None => ""
  }
  let label = trim_md_chars(self.children_md(children))
  if href == "" {
    self.push_chars(label)
    return
  }
  let label_str = @internal.chars_to_string(label)
  if label_str == "" {
    // Empty label: an autolink when the destination allows
    // it, otherwise a link with an empty label.
    if link_dest_md(href) == href {
      self.push_str("<" + href + ">")
    } else {
      self.push_str("[](" + link_dest_md(href) + ")")
    }
    return
  }
  if label_str == href && link_dest_md(href) == href {
    self.push_str("<" + href + ">")
    return
  }
  self.out.push('[')
  self.push_chars(label)
  self.out.push(']')
  self.out.push('(')
  self.push_str(link_dest_md(href))
  match get_attr(attrs, "title") {
    Some(title) =>
      if title != "" {
        self.push_str(" \"" + escape_link_title(title) + "\"")
      }
    None => ()
  }
  self.out.push(')')
}

///|
/// Write an image: `![alt](src "title")`. Without a `src`
/// the alt text is emitted as plain text.
fn MdInlineWriter::write_image(
  self : MdInlineWriter,
  attrs : Array[(String, String)],
) -> Unit {
  let src = match get_attr(attrs, "src") {
    Some(s) => s
    None => ""
  }
  let alt = match get_attr(attrs, "alt") {
    Some(a) => a
    None => ""
  }
  if src == "" {
    self.push_chars(escape_alt_text(alt))
    return
  }
  self.push_str("![")
  self.push_chars(escape_alt_text(alt))
  self.push_str("](")
  self.push_str(link_dest_md(src))
  match get_attr(attrs, "title") {
    Some(title) =>
      if title != "" {
        self.push_str(" \"" + escape_link_title(title) + "\"")
      }
    None => ()
  }
  self.push_str(")")
}

///|
/// Escape alt text for `![...]`: collapse whitespace and
/// escape `\`, `[`, `]`.
fn escape_alt_text(alt : String) -> Array[Char] {
  let out = []
  let mut last_space = true
  for c in alt.to_array() {
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      if !last_space {
        out.push(' ')
        last_space = true
      }
    } else {
      if c == '\\' || c == '[' || c == ']' {
        out.push('\\')
      }
      out.push(c)
      last_space = false
    }
  }
  trim_md_chars(out)
}

///|
/// Escape a link / image title for `"..."`: `\` → `\\`,
/// `"` → `\"`.
fn escape_link_title(title : String) -> String {
  let sb = StringBuilder()
  for c in title.to_array() {
    if c == '\\' || c == '"' {
      sb.write_char('\\')
    }
    sb.write_char(c)
  }
  sb.to_string()
}

///|
/// A link destination for `(...)`: bare when it has no space
/// or parenthesis, `<...>` when wrapping is enough, and
/// percent-encoded when it holds `<`, `>` or control
/// characters that `<...>` cannot carry.
fn link_dest_md(dest : String) -> String {
  let chars = dest.to_array()
  let mut needs_wrap = false
  let mut needs_encode = false
  for c in chars {
    if c == ' ' || c == '(' || c == ')' {
      needs_wrap = true
    }
    if c == '<' || c == '>' || c.to_int() < 0x20 {
      needs_encode = true
    }
  }
  if needs_encode {
    let sb = StringBuilder()
    for c in chars {
      match c {
        ' ' => sb.write_string("%20")
        '(' => sb.write_string("%28")
        ')' => sb.write_string("%29")
        '<' => sb.write_string("%3C")
        '>' => sb.write_string("%3E")
        '"' => sb.write_string("%22")
        _ =>
          if c.to_int() < 0x20 {
            sb.write_string("%" + @internal.hex2(c.to_int()))
          } else {
            sb.write_char(c)
          }
      }
    }
    sb.to_string()
  } else if needs_wrap {
    "<" + dest + ">"
  } else {
    dest
  }
}

// ---------------------------------------------------------------------
// AST blocks -> Markdown
// ---------------------------------------------------------------------

///|
/// Render blocks to Markdown, appending to `sb`. Blocks are
/// separated by a blank line, except in a tight list (single
/// newline). Every block's rendering ends with exactly one
/// newline; the caller of the top level (`render_markdown`)
/// therefore gets output ending in a single newline.
fn render_blocks_md(
  blocks : Array[Block],
  tight : Bool,
  sb : StringBuilder,
) -> Unit {
  let mut first = true
  for b in blocks {
    if !first {
      sb.write_string("\n")
      if !tight {
        sb.write_string("\n")
      }
    }
    first = false
    render_block_md(b, sb)
  }
  if blocks.length() > 0 {
    sb.write_string("\n")
  }
}

///|
/// Render one block (no trailing newline — the caller adds
/// separators and the final newline).
fn render_block_md(b : Block, sb : StringBuilder) -> Unit {
  match b {
    Heading(level, text) => {
      let mut n = 0
      while n < level && n < 6 {
        sb.write_char('#')
        n += 1
      }
      sb.write_string(" " + single_line(text))
    }
    Paragraph(text) => sb.write_string(@internal.chars_to_string(text))
    CodeBlock(content, info) => {
      sb.write_string("```" + info + "\n")
      sb.write_string(@internal.chars_to_string(content))
      if content.length() > 0 && content[content.length() - 1] != '\n' {
        sb.write_string("\n")
      }
      sb.write_string("```")
    }
    HtmlBlock(content) => {
      let s = @internal.chars_to_string(trim_md_chars(content))
      sb.write_string(s)
    }
    MathBlock(content) => {
      sb.write_string("$$\n")
      sb.write_string(@internal.chars_to_string(content))
      if content.length() > 0 && content[content.length() - 1] != '\n' {
        sb.write_string("\n")
      }
      sb.write_string("$$")
    }
    ThematicBreak => sb.write_string("---")
    BlockQuote(inner) => {
      let rendered = blocks_md_string(inner, false)
      let body = if rendered.has_suffix("\n") {
        rendered[0:rendered.length() - 1].to_owned()
      } else {
        rendered
      }
      let mut first_line = true
      for line in body.split("\n") {
        if !first_line {
          sb.write_string("\n")
        }
        first_line = false
        if line == "" {
          sb.write_string(">")
        } else {
          sb.write_string("> " + line.to_owned())
        }
      }
    }
    List(ordered, start, items, loose) => {
      let mut n = start
      let mut first_item = true
      for item in items {
        if !first_item {
          sb.write_string("\n")
          if loose {
            sb.write_string("\n")
          }
        }
        first_item = false
        let marker = if ordered { n.to_string() + ". " } else { "- " }
        n += 1
        let content = blocks_md_string(item, !loose)
        let body = if content.has_suffix("\n") {
          content[0:content.length() - 1].to_owned()
        } else {
          content
        }
        if body == "" {
          sb.write_string(marker.trim_end().to_owned())
          continue
        }
        let indent = spaces(marker.length())
        let mut is_first = true
        for line in body.split("\n") {
          if !is_first {
            sb.write_string("\n")
          }
          let first_line = is_first
          is_first = false
          if line == "" {
            // A blank line inside an item stays blank (no
            // trailing spaces).
            continue
          }
          if first_line {
            sb.write_string(marker + line.to_owned())
          } else {
            sb.write_string(indent + line.to_owned())
          }
        }
      }
    }
    Table(headers, aligns, rows) => {
      sb.write_string("| ")
      write_md_table_cells(headers, sb)
      sb.write_string(" |")
      sb.write_string("\n| ")
      let mut first_col = true
      for a in aligns {
        if !first_col {
          sb.write_string(" | ")
        }
        first_col = false
        sb.write_string(
          match a {
            1 => ":---"
            2 => ":---:"
            3 => "---:"
            _ => "---"
          },
        )
      }
      sb.write_string(" |")
      for row in rows {
        sb.write_string("\n| ")
        write_md_table_cells(row, sb)
        sb.write_string(" |")
      }
    }
    DefinitionList(terms, definitions) => {
      let mut first_entry = true
      for term in terms {
        if !first_entry {
          sb.write_string("\n")
        }
        first_entry = false
        sb.write_string(single_line(term))
      }
      for definition in definitions {
        sb.write_string("\n:   " + single_line(definition))
      }
    }
  }
}

///|
/// Render blocks to a Markdown string (tight when `tight`).
fn blocks_md_string(blocks : Array[Block], tight : Bool) -> String {
  let sb = StringBuilder()
  render_blocks_md(blocks, tight, sb)
  sb.to_string()
}

///|
/// One table row's cells, joined with ` | ` (cells are
/// single-lined; `|` inside them was escaped at conversion
/// time, so the row stays well-formed).
fn write_md_table_cells(cells : Array[Array[Char]], sb : StringBuilder) -> Unit {
  let mut first = true
  for cell in cells {
    if !first {
      sb.write_string(" | ")
    }
    first = false
    sb.write_string(single_line(cell))
  }
}

///|
/// Inline text as a single line: newlines become spaces
/// (for headings and table cells, which cannot span lines).
fn single_line(chars : Array[Char]) -> String {
  let sb = StringBuilder()
  for c in chars {
    if c == '\n' || c == '\r' {
      sb.write_char(' ')
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// A string of `n` spaces (list-item continuation indent).
fn spaces(n : Int32) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < n {
    sb.write_char(' ')
    i += 1
  }
  sb.to_string()
}
