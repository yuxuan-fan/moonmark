///|
/// moonmark: a CommonMark Markdown parser and HTML renderer in
/// MoonBit, with opt-in GFM extensions and tools built on
/// top of the same core (full-page rendering, static-site pages,
/// slide decks, sanitized chat rendering).
///
/// The parser runs in two phases: phase 1 builds the block tree
/// (headings, paragraphs, code blocks, quotes, lists, HTML blocks)
/// and collects link reference definitions; phase 2 parses inline
/// content (emphasis, links, code spans, autolinks, entities) inside
/// paragraphs and headings, using the complete set of definitions.
///
/// ```moonbit
/// // moon.pkg: "yuxuan-fan/moonmark/src" @moonmark
/// @moonmark.render("# Hello\n\nA *brave* new world.")
/// // "<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n"
/// ```

///|
/// Render Markdown to HTML (CommonMark 0.31.2).
pub fn render(input : String) -> String {
  render_with_options(input, commonmark_options())
}

///|
/// Render Markdown to HTML and also return document statistics
/// (block, heading, link, image, code block and list item counts).
pub fn render_with_stats(input : String) -> (String, Stats) {
  render_with_options_and_stats(input, commonmark_options())
}

///|
/// Render Markdown with explicit options (see `Options` in
/// `gfm.mbt`). GFM extensions are only active when the matching
/// option is on; with `commonmark_options()` this is identical
/// to `render`.
pub fn render_with_options(input : String, opts : Options) -> String {
  let (html, _) = render_with_options_and_stats(input, opts)
  html
}

///|
/// Render Markdown with all GFM extensions on (tables,
/// strikethrough, task lists, extended autolinks, footnotes).
pub fn render_gfm(input : String) -> String {
  render_with_options(input, gfm_options())
}

///|
/// Render Markdown with options and also return statistics.
pub fn render_with_options_and_stats(
  input : String,
  opts : Options,
) -> (String, Stats) {
  if opts.footnotes {
    let (cleaned, defs) = extract_footnotes(input)
    let (blocks, refs) = parse_document_with_options(cleaned, opts)
    return render_document_stats_with_options(blocks, refs, opts, defs)
  }
  let (blocks, refs) = parse_document_with_options(input, opts)
  render_document_stats_with_options(blocks, refs, opts, Map([]))
}

///|
/// Render `input` `count` times and return the total wall-clock
/// time in milliseconds (monotonic clock; the core clock reports
/// microseconds, so the value is divided by 1000). Used by the
/// `--bench` CLI flag and by the benchmark tests; the numbers
/// printed by those tests are the ones quoted in the README.
pub fn bench_render_ms(input : String, opts : Options, count : Int32) -> Double {
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < count {
    let html = render_with_options(input, opts)
    // Keep the result alive so the render is not optimised away.
    keeper.keep(html)
    i += 1
  }
  @bench.monotonic_clock_end(start) / 1000.0
}

///|
/// Parse `input` `count` times (block parsing only, no rendering)
/// and return the total wall-clock time in milliseconds.
/// Mirrors `bench_render_ms`; used by `cmd/bench` for the public
/// benchmarks page so parse and render can be quoted separately.
pub fn bench_parse_ms(input : String, opts : Options, count : Int32) -> Double {
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < count {
    let parsed = parse_document_with_options(input, opts)
    // Keep the result alive so the parse is not optimised away.
    keeper.keep(parsed)
    i += 1
  }
  @bench.monotonic_clock_end(start) / 1000.0
}

///|
/// Library version.
pub fn version() -> String {
  "0.36.0"
}

///|
/// The CommonMark spec version this parser targets.
pub fn spec_version() -> String {
  "0.31.2"
}

// ---------------------------------------------------------------------
// AST API (for custom renderers and integrations)
// ---------------------------------------------------------------------

///|
/// Parse Markdown into its block tree plus link reference
/// definitions, without rendering. The `Block` / `Inline` enums
/// are public; a caller can walk the tree and render it with
/// `render_ast`, or write a custom renderer on top of it.
pub fn parse(input : String) -> (Array[Block], Map[String, LinkRef]) {
  parse_document(input)
}

///|
/// Parse Markdown into its block tree with options.
pub fn parse_with_options(
  input : String,
  opts : Options,
) -> (Array[Block], Map[String, LinkRef]) {
  parse_document_with_options(input, opts)
}

///|
/// Render a previously parsed block tree to HTML.
pub fn render_ast(blocks : Array[Block], refs : Map[String, LinkRef]) -> String {
  render_document(blocks, refs)
}

///|
/// Parse the inline content of one text run into inline nodes.
pub fn parse_inline_text(text : String) -> Array[Inline] {
  parse_inline(text.to_array(), Map([]))
}

///|
/// Render previously parsed inline nodes to HTML.
pub fn render_inline_html(nodes : Array[Inline]) -> String {
  render_inline_nodes(nodes, Map([]))
}

// ---------------------------------------------------------------------
// Front matter (YAML-lite: `key: value` lines between `---` fences)
// ---------------------------------------------------------------------

///|
/// Extract a YAML-lite front-matter block from the start of the
/// document (`---` fence, `key: value` lines, closing `---`).
/// Returns (front matter map, remaining Markdown). When there is
/// no valid front matter the map is empty and the input is
/// returned unchanged. Values may be quoted with `'` or `"`.
pub fn extract_front_matter(input : String) -> (Map[String, String], String) {
  let fm = Map([])
  let lines = @internal.split_lines(input)
  if lines.length() < 2 {
    return (fm, input)
  }
  if @internal.trim_chars(lines[0]).length() != 3 ||
    @internal.chars_to_string(@internal.trim_chars(lines[0])) != "---" {
    return (fm, input)
  }
  let mut close = -1
  let mut k = 1
  while k < lines.length() {
    if @internal.chars_to_string(@internal.trim_chars(lines[k])) == "---" ||
      @internal.chars_to_string(@internal.trim_chars(lines[k])) == "..." {
      close = k
      break
    }
    k += 1
  }
  if close < 0 {
    return (fm, input)
  }
  let mut j = 1
  while j < close {
    let line = @internal.chars_to_string(lines[j])
    match find_colon(line) {
      Some(pos) => {
        let key = line[0:pos].trim().to_owned()
        let mut value = line[pos + 1:].trim().to_owned()
        if value.length() >= 2 {
          let vchars = value.to_array()
          let first = vchars[0]
          let last = vchars[vchars.length() - 1]
          if (first == '"' && last == '"') || (first == '\'' && last == '\'') {
            value = value[1:value.length() - 1].to_owned()
          }
        }
        if key != "" {
          fm.set(key, value)
        }
      }
      None => ()
    }
    j += 1
  }
  let rest = StringBuilder()
  let mut m = close + 1
  while m < lines.length() {
    if m > close + 1 {
      rest.write_string("\n")
    }
    rest.write_string(@internal.chars_to_string(lines[m]))
    m += 1
  }
  // `split_lines` drops a trailing newline; restore it so the
  // remainder is byte-identical to the input after the fence.
  if input.has_suffix("\n") {
    rest.write_string("\n")
  }
  (fm, rest.to_string())
}

///|
/// Text of the first `# ` (level-1) heading in `md`, or None.
/// Used as the page title fallback in `render_page`.
pub fn first_heading(md : String) -> String? {
  let lines = @internal.split_lines(md)
  let mut i = 0
  while i < lines.length() {
    let line = @internal.chars_to_string(lines[i])
    if line.has_prefix("# ") {
      return Some(line[2:].trim().to_owned())
    }
    i += 1
  }
  None
}

///|
/// Position of the first `:` in `s`, or None.
fn find_colon(s : String) -> Int32? {
  let chars = s.to_array()
  let mut i = 0
  while i < chars.length() {
    if chars[i] == ':' {
      return Some(i)
    }
    i += 1
  }
  None
}

// ---------------------------------------------------------------------
// Full-page rendering and static sites
// ---------------------------------------------------------------------

///|
/// Render Markdown as a complete, standalone HTML document with a
/// small embedded stylesheet. Front matter is honoured: a `title`
/// key overrides the `title` argument when the argument is empty,
/// and a `description` key becomes a `<meta>` tag.
pub fn render_page(md : String, title : String) -> String {
  render_page_with_options(md, title, commonmark_options())
}

///|
/// Render a complete HTML document with options.
pub fn render_page_with_options(
  md : String,
  title : String,
  opts : Options,
) -> String {
  let (fm, body) = extract_front_matter(md)
  let page_title = if title != "" {
    title
  } else {
    match fm.get("title") {
      Some(t) => t
      None =>
        // Fall back to the first `# ` heading, then "moonmark".
        match first_heading(body) {
          Some(h) => h
          None => "moonmark"
        }
    }
  }
  let html = render_with_options(body, opts)
  let desc = match fm.get("description") {
    Some(d) =>
      "<meta name=\"description\" content=\"" + escape_text_str(d) + "\">\n"
    None => ""
  }
  "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n" +
  "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n" +
  desc +
  "<title>" +
  escape_text_str(page_title) +
  "</title>\n" +
  "<style>body{font-family:system-ui,sans-serif;max-width:760px;" +
  "margin:0 auto;padding:24px;line-height:1.6}pre{background:#8882;" +
  "padding:12px;border-radius:8px;overflow-x:auto}code{background:#8882;" +
  "padding:1px 5px;border-radius:4px}pre code{background:none;padding:0}" +
  "blockquote{border-left:3px solid #888;margin-left:0;padding-left:12px;" +
  "color:#888}img{max-width:100%}table{border-collapse:collapse}" +
  "th,td{border:1px solid #888;padding:6px 12px}" +
  (if opts.highlight { highlight_css() } else { "" }) +
  "</style>\n</head>\n<body>\n" +
  html +
  "</body>\n</html>\n"
}

///|
/// One page of a static site: (slug, title, Markdown source).
pub(all) struct SitePage {
  slug : String
  title : String
  markdown : String
}

///|
/// Render a whole static site from in-memory pages: returns
/// (slug, complete HTML document) pairs, with a navigation list
/// linking every page. Pure function — no file IO — so it is
/// testable and reusable; a shell wrapper can write the pairs
/// to disk (see `scripts/moonmark-site.sh`).
pub fn render_site(pages : Array[SitePage]) -> Array[(String, String)] {
  render_site_with_options(pages, commonmark_options())
}

///|
/// Render a static site with options.
pub fn render_site_with_options(
  pages : Array[SitePage],
  opts : Options,
) -> Array[(String, String)] {
  let nav = StringBuilder()
  nav.write_string("<nav><ul>\n")
  for page in pages {
    nav.write_string(
      "<li><a href=\"" +
      escape_text_str(page.slug) +
      ".html\">" +
      escape_text_str(page.title) +
      "</a></li>\n",
    )
  }
  nav.write_string("</ul></nav>\n")
  let out = []
  for page in pages {
    let body = render_with_options(page.markdown, opts)
    let html = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n" +
      "<meta charset=\"utf-8\">\n" +
      "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n" +
      "<title>" +
      escape_text_str(page.title) +
      "</title>\n" +
      "<style>body{font-family:system-ui,sans-serif;max-width:760px;" +
      "margin:0 auto;padding:24px;line-height:1.6}nav ul{list-style:none;" +
      "display:flex;gap:16px;padding:0;flex-wrap:wrap}pre{background:#8882;" +
      "padding:12px;border-radius:8px;overflow-x:auto}code{background:#8882;" +
      "padding:1px 5px;border-radius:4px}pre code{background:none;padding:0}" +
      "blockquote{border-left:3px solid #888;margin-left:0;padding-left:12px;" +
      "color:#888}img{max-width:100%}table{border-collapse:collapse}" +
      "th,td{border:1px solid #888;padding:6px 12px}" +
      (if opts.highlight { highlight_css() } else { "" }) +
      "</style>\n</head>\n<body>\n" +
      nav.to_string() +
      body +
      "</body>\n</html>\n"
    out.push((page.slug, html))
  }
  out
}

// ---------------------------------------------------------------------
// Slides and chat
// ---------------------------------------------------------------------

///|
/// Split a document into slides at top-level thematic breaks
/// (`---`) and render each slide to HTML. Returns one HTML string
/// per slide (empty slides are skipped). A slide deck is just a
/// Markdown document where `---` separates slides — the same
/// source renders as a normal document with `render` too.
pub fn render_slides(input : String, opts : Options) -> Array[String] {
  let (blocks, refs) = parse_document_with_options(input, opts)
  let slides = []
  let mut current = []
  for b in blocks {
    match b {
      ThematicBreak =>
        if current.length() > 0 {
          slides.push(
            render_document_with_options(current, refs, opts, Map([])),
          )
          current = []
        }
      _ => current.push(b)
    }
  }
  if current.length() > 0 {
    slides.push(render_document_with_options(current, refs, opts, Map([])))
  }
  slides
}

///|
/// Render a chat message to HTML, safely: GFM is on (tables,
/// strikethrough, task lists, autolinks), but raw HTML is escaped
/// rather than emitted, so untrusted message content cannot inject
/// markup. Footnotes are off for chat (they need a document tail).
pub fn render_chat(input : String) -> String {
  let opts = Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: false,
    // Chat rendering escapes all raw HTML itself, so the
    // tagfilter has nothing to do here; keep it off.
    tagfilter: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: false,
  }
  let (blocks, refs) = parse_document_with_options(input, opts)
  render_document_sanitized(blocks, refs, opts, Map([]))
}
