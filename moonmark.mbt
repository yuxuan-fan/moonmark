///|
/// moonmark: a CommonMark Markdown parser and HTML renderer in
/// MoonBit.
///
/// The parser runs in two phases: phase 1 builds the block tree
/// (headings, paragraphs, code blocks, quotes, lists, HTML blocks)
/// and collects link reference definitions; phase 2 parses inline
/// content (emphasis, links, code spans, autolinks, entities) inside
/// paragraphs and headings, using the complete set of definitions.
///
/// ```moonbit
/// moonmark.render("# Hello\n\nA *brave* new world.")
/// // "<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n"
/// ```

///|
/// Render Markdown to HTML (CommonMark 0.31.2).
pub fn render(input : String) -> String {
  let (blocks, refs) = parse_document(input)
  render_document(blocks, refs)
}

///|
/// Render Markdown to HTML and also return document statistics
/// (block, heading, link, image, code block and list item counts).
pub fn render_with_stats(input : String) -> (String, Stats) {
  let (blocks, refs) = parse_document(input)
  render_document_stats(blocks, refs)
}

///|
/// Library version.
pub fn version() -> String {
  "0.1.0"
}

///|
/// The CommonMark spec version this parser targets.
pub fn spec_version() -> String {
  "0.31.2"
}
