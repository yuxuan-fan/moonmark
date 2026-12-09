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
/// Render Markdown and return document statistics as a JSON string.
/// Shape: { "html", "blocks", "headings", "links", "images",
///          "code_blocks", "list_items", "chars", "spec_passed",
///          "spec_total", "version", "spec_version" }
///
/// `spec_passed` / `spec_total` are the CommonMark conformance
/// measured by `moon test` (spec_wbtest.mbt runs all official
/// examples); they are a property of this library version, not of
/// the input document, so they are reported as constants here and
/// must be updated together with the test if the parser changes.
#export_name("moonmark_stats")
pub fn stats_json(md : String) -> String {
  let (html, stats) = @lib.render_with_stats(md)
  let out : @json.Json = {
    "html": html,
    "blocks": stats.blocks.to_double(),
    "headings": stats.headings.to_double(),
    "links": stats.links.to_double(),
    "images": stats.images.to_double(),
    "code_blocks": stats.code_blocks.to_double(),
    "list_items": stats.list_items.to_double(),
    "chars": md.length().to_double(),
    "spec_passed": 655.0,
    "spec_total": 655.0,
    "version": @lib.version(),
    "spec_version": @lib.spec_version(),
  }
  out.stringify()
}
