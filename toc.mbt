///|
/// Table of contents and a searchable heading index, built on the
/// parser: headings come from the real AST (so headings inside
/// code blocks or block quotes are never mistaken for document
/// headings), the visible text is the heading's plain text
/// (inline markup stripped), and anchors follow GitHub's slug
/// rules (lowercase, spaces to hyphens, punctuation dropped,
/// duplicates suffixed `-1`, `-2`, …).

///|
/// One heading: its level (1–6), plain text, and URL anchor.
pub(all) struct TocEntry {
  level : Int32
  text : String
  anchor : String
}

///|
/// Collect every heading in `input` as a TOC entry, in document
/// order. CommonMark parsing is enough (headings are the same
/// with GFM on), so this never depends on the GFM switch.
pub fn table_of_contents(input : String) -> Array[TocEntry] {
  let (blocks, refs) = parse_document(input)
  let opts = commonmark_options()
  let entries = []
  let used = Map([])
  for b in blocks {
    match b {
      Heading(level, text) => {
        let nodes = parse_inline_with_options(text, refs, opts, [])
        let plain = inline_plain_text(nodes)
        let anchor = unique_anchor(slugify(plain), used)
        entries.push(TocEntry::{ level, text: plain, anchor, })
      }
      _ => ()
    }
  }
  entries
}

///|
/// The same heading list as a search index: heading text, anchor
/// and level, ready to be rendered to JSON for client-side
/// searching (see `render_search_index_json`).
pub fn search_index(input : String) -> Array[TocEntry] {
  table_of_contents(input)
}

// ---------------------------------------------------------------------
// Anchors
// ---------------------------------------------------------------------

///|
/// GitHub-style slug: lowercase, spaces become hyphens, ASCII
/// punctuation is dropped, non-ASCII letters (e.g. Chinese) are
/// kept. Runs of spaces become runs of hyphens, as on GitHub.
pub fn slugify(text : String) -> String {
  let sb = StringBuilder()
  for c in text.to_array() {
    if is_alnum(c) || c.to_int() >= 0x80 {
      sb.write_char(unicode_lowercase(c))
    } else if c == ' ' || c == '-' {
      sb.write_char('-')
    } else if c == '_' {
      sb.write_char('_')
    }
    // All other punctuation is dropped.
  }
  sb.to_string()
}

///|
/// Make `slug` unique among already-used anchors by appending
/// `-1`, `-2`, … (GitHub's rule for duplicate headings).
/// Records the result in `used`, so callers pass one map per
/// document.
fn unique_anchor(slug : String, used : Map[String, Int32]) -> String {
  match used.get(slug) {
    Some(n) => {
      let next = n + 1
      used.set(slug, next)
      slug + "-" + next.to_string()
    }
    None => {
      used.set(slug, 0)
      slug
    }
  }
}

// ---------------------------------------------------------------------
// Rendering
// ---------------------------------------------------------------------

///|
/// Render TOC entries as a nested HTML list (`<ul>` inside the
/// parent `<li>`), each item linking to its anchor. Empty input
/// renders as an empty string.
pub fn render_toc(entries : Array[TocEntry]) -> String {
  if entries.length() == 0 {
    return ""
  }
  let sb = StringBuilder()
  let mut i = 0
  while i < entries.length() {
    let (html, next) = render_toc_list(entries, i, entries[i].level)
    sb.write_string(html)
    i = next
  }
  sb.to_string()
}

///|
/// Render one `<ul>` of entries at `level`, starting at `pos`,
/// recursing into deeper entries as children of the item above
/// them. Returns the HTML and the index of the first entry not
/// consumed (a shallower heading, or the end of the list).
fn render_toc_list(
  entries : Array[TocEntry],
  pos : Int32,
  level : Int32,
) -> (String, Int32) {
  let sb = StringBuilder()
  sb.write_string("<ul>\n")
  let mut i = pos
  while i < entries.length() {
    let e = entries[i]
    if e.level < level {
      break
    }
    if e.level > level {
      // A deeper heading without a parent item at this level:
      // it cannot happen when children are consumed below, but
      // stay safe and stop rather than mis-nesting.
      break
    }
    sb.write_string(
      "<li><a href=\"#" +
      escape_text_str(e.anchor) +
      "\">" +
      escape_text_str(e.text) +
      "</a>",
    )
    if i + 1 < entries.length() && entries[i + 1].level > level {
      let (child_html, next) = render_toc_list(
        entries,
        i + 1,
        entries[i + 1].level,
      )
      sb.write_string("\n" + child_html)
      i = next
    } else {
      i += 1
    }
    sb.write_string("</li>\n")
  }
  sb.write_string("</ul>\n")
  (sb.to_string(), i)
}

///|
/// Render TOC entries as a Markdown list:
///
/// ```markdown
/// - [Title](#title)
///   - [Section](#section)
/// ```
///
/// Indentation is relative to the shallowest heading in the list.
pub fn render_toc_markdown(entries : Array[TocEntry]) -> String {
  if entries.length() == 0 {
    return ""
  }
  let mut min_level = 7
  for e in entries {
    if e.level < min_level {
      min_level = e.level
    }
  }
  let sb = StringBuilder()
  for e in entries {
    let mut k = min_level
    while k < e.level {
      sb.write_string("  ")
      k += 1
    }
    sb.write_string("- [" + e.text + "](#" + e.anchor + ")\n")
  }
  sb.to_string()
}

///|
/// Render a heading index as a JSON array for client-side search:
///
/// ```json
/// [{"level":1,"text":"Title","anchor":"title"}]
/// ```
///
/// Text is JSON-escaped; the output is a single line.
pub fn render_search_index_json(entries : Array[TocEntry]) -> String {
  let sb = StringBuilder()
  sb.write_string("[")
  let mut i = 0
  while i < entries.length() {
    if i > 0 {
      sb.write_string(",")
    }
    let e = entries[i]
    sb.write_string(
      "{\"level\":" +
      e.level.to_string() +
      ",\"text\":\"" +
      json_escape(e.text) +
      "\",\"anchor\":\"" +
      json_escape(e.anchor) +
      "\"}",
    )
    i += 1
  }
  sb.write_string("]")
  sb.to_string()
}

// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------

///|
/// Plain text of parsed inline nodes: markup is stripped, code
/// spans keep their text, soft/hard breaks become spaces.
fn inline_plain_text(nodes : Array[Inline]) -> String {
  let chars = label_string(nodes, 0)
  let out = []
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '\n' {
      out.push(' ')
    } else {
      out.push(chars[i])
    }
    i += 1
  }
  // Trim leading/trailing spaces left by breaks.
  chars_to_string(trim_chars(out))
}

///|
/// Escape a string for use inside a JSON string literal.
fn json_escape(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    let cp = c.to_int()
    if c == '"' {
      sb.write_string("\\\"")
    } else if c == '\\' {
      sb.write_string("\\\\")
    } else if c == '\n' {
      sb.write_string("\\n")
    } else if c == '\r' {
      sb.write_string("\\r")
    } else if c == '\t' {
      sb.write_string("\\t")
    } else if cp < 0x20 {
      sb.write_string("\\u00" + hex2(cp))
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}
