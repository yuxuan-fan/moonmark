///|
/// Behaviour-preservation tests for the performance work
/// for the hot-path changes (GFM autolink prefix check in place,
/// footnote extraction fast path, adjacent-text merge fast path,
/// entity table binary search, entity-free text fast paths).
/// Output must be identical to the pre-optimisation code.

///|
test "perf_behavior gfm autolinks still link, plain w/h/f text does not" {
  let html = @moonmark.render_gfm(
    "see www.example.com and https://example.com/a_(b) or ftp://x.io/f, " +
    "mail me at fan@example.com. Words with w h f letters stay plain.\n",
  )
  assert_true(html.contains("<a href=\"http://www.example.com\">"))
  assert_true(html.contains("<a href=\"https://example.com/a_(b)\">"))
  assert_true(html.contains("<a href=\"ftp://x.io/f\">"))
  assert_true(html.contains("<a href=\"mailto:fan@example.com\">"))
  assert_true(html.contains("Words with w h f letters stay plain."))
}

///|
test "perf_behavior gfm without footnotes renders unchanged" {
  let html = @moonmark.render_gfm("# Hi\n\n~~gone~~ and [^not-a-footnote]\n")
  assert_true(html.contains("<del>gone</del>"))
  assert_true(html.contains("[^not-a-footnote]"))
}

///|
test "perf_behavior footnotes still extract and render" {
  let html = @moonmark.render_gfm("Text[^1].\n\n[^1]: The note.\n")
  assert_true(html.contains("footnote"))
  assert_true(html.contains("The note."))
}

///|
test "perf_behavior entity lookup across the table" {
  assert_eq(@moonmark.lookup_entity("AMP"), Some("&"))
  assert_eq(@moonmark.lookup_entity("amp"), Some("&"))
  assert_eq(@moonmark.lookup_entity("copy"), Some("©"))
  assert_eq(@moonmark.lookup_entity("AElig"), Some("Æ"))
  assert_eq(@moonmark.lookup_entity("zwnj"), Some("‌"))
  assert_eq(@moonmark.lookup_entity("nosuchentity"), None)
  assert_eq(@moonmark.lookup_entity(""), None)
}

///|
test "perf_behavior decode_entities and html_to_markdown entity paths" {
  assert_eq(@moonmark.decode_entities("plain text"), "plain text")
  assert_eq(@moonmark.decode_entities("Fish &amp; Chips"), "Fish & Chips")
  let md = @moonmark.html_to_markdown("<p>Fish &amp; Chips</p>")
  assert_true(md.contains("Fish & Chips"))
  let md2 = @moonmark.html_to_markdown("<p>plain</p>")
  assert_true(md2.contains("plain"))
}
