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
