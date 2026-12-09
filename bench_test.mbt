///|
/// Benchmarks: render a large document repeatedly and print the
/// measured time. These are tests, not just documentation: they
/// fail if rendering is wrong, and the printed milliseconds are
/// the numbers quoted in the README (re-measure after changes).

// Run `moon test` to execute; timings print to the test log.

///|
/// Build a document of roughly `n` copies of a mixed-content
/// paragraph (~150 bytes each: heading, emphasis, link, code).
fn large_document(n : Int32) -> String {
  let sb = StringBuilder()
  sb.write_string("# Benchmark document\n\n")
  let mut i = 0
  while i < n {
    sb.write_string(
      "Paragraph " +
      i.to_string() +
      " with *emphasis*, a [link](https://example.com/" +
      i.to_string() +
      ") and `code`.\n\n",
    )
    i += 1
  }
  sb.to_string()
}

///|
test "bench render large document" {
  let md = large_document(1500)
  let bytes = md.length()
  assert_true(bytes > 100000)
  let html = @moonmark.render(md)
  let ms = @moonmark.bench_render_ms(md, @moonmark.commonmark_options(), 1)
  assert_true(html.contains("Paragraph 1499"))
  assert_true(html.contains("<h1>Benchmark document</h1>"))
  println(
    "bench: CommonMark render of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms",
  )
}

///|
test "bench render large document with gfm" {
  let sb = StringBuilder()
  sb.write_string(large_document(500))
  sb.write_string("| name | score |\n| --- | ---: |\n")
  let mut i = 0
  while i < 200 {
    sb.write_string("| item " + i.to_string() + " | " + i.to_string() + " |\n")
    i += 1
  }
  let md = sb.to_string()
  let bytes = md.length()
  let html = @moonmark.render_gfm(md)
  let ms = @moonmark.bench_render_ms(md, @moonmark.gfm_options(), 1)
  assert_true(html.contains("<table>"))
  assert_true(html.contains("Paragraph 499"))
  println(
    "bench: GFM render of " +
    bytes.to_string() +
    " bytes (incl. 200-row table) took " +
    ms.to_string() +
    " ms",
  )
}

///|
test "bench render small document" {
  let md = "# Hello\n\nA *brave* new world.\n"
  let html = @moonmark.render(md)
  assert_true(html.contains("brave"))
  let ms = @moonmark.bench_render_ms(md, @moonmark.commonmark_options(), 1000)
  println(
    "bench: 1000 renders of a small document took " +
    ms.to_string() +
    " ms (" +
    (ms / 1000.0).to_string() +
    " ms each)",
  )
}
