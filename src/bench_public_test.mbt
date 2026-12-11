///|
/// The public benchmark helpers (used by `cmd/bench` for the
/// benchmarks page) return sane timings and correct results.
test "bench parse helper" {
  let md = "# Hello\n\nA *brave* new world.\n"
  let (blocks, _) = @moonmark.parse(md)
  assert_true(blocks.length() > 0)
  let ms = @moonmark.bench_parse_ms(md, @moonmark.commonmark_options(), 100)
  assert_true(ms >= 0.0)
  assert_true(ms < 1000.0)
}

///|
test "bench html to markdown helper" {
  let html = "<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n"
  assert_eq(
    @moonmark.html_to_markdown(html),
    "# Hello\n\nA *brave* new world.\n",
  )
  let ms = @moonmark.bench_html_to_markdown_ms(html, 100)
  assert_true(ms >= 0.0)
  assert_true(ms < 1000.0)
}
