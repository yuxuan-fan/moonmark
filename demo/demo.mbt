///|
/// JSON bridge between the browser demo page and the moonmark core.
///
/// The demo page owns the DOM (textarea, preview pane, sample
/// picker). It owns NO rendering logic: every HTML string and every
/// statistic on the page is computed here, in MoonBit, through the
/// exported functions below. The page never re-implements Markdown
/// parsing in JavaScript, so what you see in the demo is exactly
/// what the tests in `moonmark_test.mbt` and the spec conformance
/// test in `spec_wbtest.mbt` cover.

///|
/// Render Markdown to HTML. This is the whole parser + renderer,
/// running in the browser as WebAssembly.
#export_name("moonmark_render")
pub fn render_html(md : String) -> String {
  @lib.render(md)
}

///|
/// Render Markdown to HTML with all GFM extensions on.
#export_name("moonmark_render_gfm")
pub fn render_html_gfm(md : String) -> String {
  @lib.render_gfm(md)
}

///|
/// Render Markdown and return document statistics as a JSON string.
/// Shape: { "html", "blocks", "headings", "links", "images",
///          "code_blocks", "list_items", "tables", "chars", "ms",
///          "spec_passed", "spec_total", "version", "spec_version" }
///
/// `ms` is the wall-clock time of one render, measured here in
/// MoonBit with the monotonic clock — the number the demo page
/// shows as "渲染耗时". `spec_passed` / `spec_total` are the
/// CommonMark conformance measured by `moon test`
/// (spec_wbtest.mbt runs all official examples); they are a
/// property of this library version, not of the input document,
/// so they are reported as constants here and must be updated
/// together with the test if the parser changes.
#export_name("moonmark_stats")
pub fn stats_json(md : String) -> String {
  stats_json_with(md, @lib.commonmark_options())
}

///|
/// Same as `stats_json`, but with GFM extensions on.
#export_name("moonmark_stats_gfm")
pub fn stats_json_gfm(md : String) -> String {
  stats_json_with(md, @lib.gfm_options())
}

///|
/// Render Markdown to HTML with code highlighting on
/// (MoonBit, JavaScript, Python, Go, Rust, Java, CSS and HTML
/// keywords, strings, comments and numbers get `tok-*` spans).
#export_name("moonmark_render_hl")
pub fn render_html_hl(md : String) -> String {
  @lib.render_with_options(md, @lib.with_highlight(@lib.commonmark_options()))
}

///|
/// Same as `render_html_hl`, but with GFM extensions on.
#export_name("moonmark_render_gfm_hl")
pub fn render_html_gfm_hl(md : String) -> String {
  @lib.render_with_options(md, @lib.with_highlight(@lib.gfm_options()))
}

///|
/// Same as `stats_json`, but with code highlighting on.
#export_name("moonmark_stats_hl")
pub fn stats_json_hl(md : String) -> String {
  stats_json_with(md, @lib.with_highlight(@lib.commonmark_options()))
}

///|
/// Same as `stats_json_gfm`, but with code highlighting on.
#export_name("moonmark_stats_gfm_hl")
pub fn stats_json_gfm_hl(md : String) -> String {
  stats_json_with(md, @lib.with_highlight(@lib.gfm_options()))
}

///|
/// Lint the input and return the human-readable lint report
/// (the same text `moon run cmd/main -- --lint` prints).
#export_name("moonmark_lint")
pub fn lint_report_json(md : String) -> String {
  @lib.lint_report(md)
}

///|
/// Table of contents of the input, as a Markdown list.
#export_name("moonmark_toc")
pub fn toc_markdown(md : String) -> String {
  @lib.render_toc_markdown(@lib.table_of_contents(md))
}

///|
/// Analyse the input document and return the human-readable
/// report (word count, reading time, heading levels and
/// heading-structure issues) computed by
/// `analyze_document` in the core library.
#export_name("moonmark_analyze")
pub fn analyze_report_text(md : String) -> String {
  @lib.analyze_report(@lib.analyze_document(md))
}

///|
/// Run the incremental renderer (`Stream`) on `md` and return
/// a JSON object proving the streaming contract:
/// `{ "chunks": [html per feed...], "finish": html,
///    "whole": html, "equal": true/false }`.
/// The input is split into chunks at blank lines, exactly as a
/// live feed would deliver it; `chunks + finish` concatenated
/// must equal `whole` (the one-shot render). The demo page
/// plays the chunks back one by one and shows the check.
#export_name("moonmark_stream_demo")
pub fn stream_demo_json(md : String) -> String {
  let opts = @lib.gfm_options()
  let s = @lib.stream_new(opts)
  let chunks = []
  for chunk in split_at_blank_lines(md) {
    chunks.push(@lib.stream_feed(s, chunk))
  }
  let finish = @lib.stream_finish(s)
  let whole = @lib.render_with_options(md, opts)
  let mut joined = ""
  for html in chunks {
    joined += html
  }
  joined += finish
  let sb = StringBuilder()
  sb.write_string("{\"chunks\":[")
  let mut i = 0
  while i < chunks.length() {
    if i > 0 {
      sb.write_string(",")
    }
    sb.write_string("\"" + json_escape_str(chunks[i]) + "\"")
    i += 1
  }
  sb.write_string(
    "],\"finish\":\"" +
    json_escape_str(finish) +
    "\",\"whole\":\"" +
    json_escape_str(whole) +
    "\",\"equal\":" +
    (if joined == whole { "true" } else { "false" }) +
    "}",
  )
  sb.to_string()
}

///|
/// Diff two Markdown documents and return the result as a JSON
/// string: `{ "report", "html", "added", "removed",
/// "unchanged", "changed" }`. The diff is block-level (LCS on
/// block signatures) with word-level detail inside changed
/// blocks, computed in MoonBit with the GFM options on, so
/// tables count as blocks. The demo page shows the report and
/// renders the HTML diff side by side.
#export_name("moonmark_diff")
pub fn diff_json(a : String, b : String) -> String {
  let opts = @lib.gfm_options()
  let report = @lib.diff_report_with_options(a, b, opts)
  let html = @lib.diff_html_with_options(a, b, opts)
  let (added, removed, unchanged, changed) = @lib.diff_counts(
    @lib.diff_documents_with_options(a, b, opts),
  )
  let out : @json.Json = {
    "report": report,
    "html": html,
    "added": added.to_double(),
    "removed": removed.to_double(),
    "unchanged": unchanged.to_double(),
    "changed": changed.to_double(),
  }
  out.stringify()
}

///|
/// Split `md` into chunks at blank lines (each chunk ends with
/// the blank line that closes it), the way a live feed delivers
/// text. The split goes through `split_lines`, the same line
/// splitter the parser uses, so tabs are expanded exactly as
/// the parser would expand them.
fn split_at_blank_lines(md : String) -> Array[String] {
  let lines = @lib.split_lines(md)
  let chunks = []
  let mut cur = StringBuilder()
  for line in lines {
    cur.write_string(@lib.chars_to_string(line))
    cur.write_string("\n")
    if @lib.is_blank_line(line) {
      chunks.push(cur.to_string())
      cur = StringBuilder()
    }
  }
  let rest = cur.to_string()
  if rest != "" {
    chunks.push(rest)
  }
  chunks
}

///|
/// Escape a string for inclusion in a JSON string literal
/// (quotes, backslashes and control characters).
fn json_escape_str(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    match c.to_int() {
      34 => sb.write_string("\\\"")
      92 => sb.write_string("\\\\")
      10 => sb.write_string("\\n")
      13 => sb.write_string("\\r")
      9 => sb.write_string("\\t")
      _ =>
        if c.to_int() < 32 {
          sb.write_string("\\u" + hex4(c.to_int()))
        } else {
          sb.write_char(c)
        }
    }
  }
  sb.to_string()
}

///|
/// A code point as 4 lowercase hex digits.
fn hex4(n : Int32) -> String {
  let digits = "0123456789abcdef"
  let sb = StringBuilder()
  let mut i = 3
  while i >= 0 {
    let d = (n >> (i * 4)) & 0xF
    sb.write_char(digits.to_array()[d])
    i -= 1
  }
  sb.to_string()
}

///|
fn stats_json_with(md : String, opts : @lib.Options) -> String {
  let (html, stats) = @lib.render_with_options_and_stats(md, opts)
  let ms = @lib.bench_render_ms(md, opts, 1)
  let out : @json.Json = {
    "html": html,
    "blocks": stats.blocks.to_double(),
    "headings": stats.headings.to_double(),
    "links": stats.links.to_double(),
    "images": stats.images.to_double(),
    "code_blocks": stats.code_blocks.to_double(),
    "list_items": stats.list_items.to_double(),
    "tables": stats.tables.to_double(),
    "chars": md.length().to_double(),
    "ms": ms,
    "spec_passed": 655.0,
    "spec_total": 655.0,
    "version": @lib.version(),
    "spec_version": @lib.spec_version(),
  }
  out.stringify()
}
