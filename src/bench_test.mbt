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

///|
/// Build a TOML document of roughly `n` sections (~150 bytes
/// each: a table header, a string, an integer, a float, a
/// boolean, an array, an inline table and a datetime).
fn large_toml_document(n : Int32) -> String {
  let sb = StringBuilder()
  sb.write_string("# Benchmark TOML document\n\n")
  let mut i = 0
  while i < n {
    sb.write_string("[section" + i.to_string() + "]\n")
    sb.write_string("name = \"item " + i.to_string() + "\"\n")
    sb.write_string("count = " + i.to_string() + "\n")
    sb.write_string("ratio = 3.14\n")
    sb.write_string("enabled = true\n")
    sb.write_string("tags = [\"a\", \"b\", \"c\"]\n")
    sb.write_string("point = { x = 1, y = 2 }\n")
    sb.write_string("created = 1979-05-27T07:32:00Z\n\n")
    i += 1
  }
  sb.to_string()
}

///|
test "bench parse large toml document v1.1" {
  let doc = large_toml_document(700)
  let bytes = doc.length()
  assert_true(bytes > 100000)
  let table = @moonmark.toml_parse_11(doc).unwrap()
  match table["section699"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["count"], @moonmark.TomlValue::Integer(699L))
    _ => assert_true(false)
  }
  let ms = @moonmark.bench_toml_parse_ms(doc, @moonmark.TomlVersion::V11, 10)
  println(
    "bench: TOML v1.1 parse of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 10 parses (" +
    (ms / 10.0).to_string() +
    " ms each)",
  )
}

///|
test "bench parse large toml document v1.0" {
  let doc = large_toml_document(700)
  let bytes = doc.length()
  assert_true(bytes > 100000)
  let table = @moonmark.toml_parse(doc).unwrap()
  match table["section0"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["name"], @moonmark.TomlValue::String("item 0"))
    _ => assert_true(false)
  }
  let ms = @moonmark.bench_toml_parse_ms(doc, @moonmark.TomlVersion::V10, 10)
  println(
    "bench: TOML v1.0 parse of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 10 parses (" +
    (ms / 10.0).to_string() +
    " ms each)",
  )
}

///|
test "bench parse small toml document" {
  let doc = "title = \"moonmark\"\n\n[owner]\nname = \"fan\"\n"
  let table = @moonmark.toml_parse_11(doc).unwrap()
  assert_eq(table["title"], @moonmark.TomlValue::String("moonmark"))
  let ms = @moonmark.bench_toml_parse_ms(doc, @moonmark.TomlVersion::V11, 1000)
  println(
    "bench: 1000 parses of a small TOML document took " +
    ms.to_string() +
    " ms (" +
    (ms / 1000.0).to_string() +
    " ms each)",
  )
}

///|
/// MB-scale benchmarks (round 12): the same generators as the
/// 100 KB tests, scaled to ~1.2 MB, so the README can quote
/// large-file throughput instead of extrapolating. Only 3
/// repetitions each — these are the slowest tests in the suite
/// and the numbers are printed for the record, not asserted
/// against a threshold (run-to-run timing noise is too large for a
/// hard bound; a real regression shows up as an order of
/// magnitude, not a few ms).
test "bench render megabyte markdown document" {
  let md = large_document(15000)
  let bytes = md.length()
  assert_true(bytes > 1000000)
  let html = @moonmark.render(md)
  assert_true(html.contains("Paragraph 14999"))
  let ms = @moonmark.bench_render_ms(md, @moonmark.commonmark_options(), 3)
  println(
    "bench: CommonMark render of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 3 renders (" +
    (ms / 3.0).to_string() +
    " ms each, " +
    bytes.to_string() +
    " bytes)",
  )
}

///|
test "bench parse megabyte toml document v1.1" {
  let doc = large_toml_document(8000)
  let bytes = doc.length()
  assert_true(bytes > 1000000)
  let table = @moonmark.toml_parse_11(doc).unwrap()
  match table["section7999"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["count"], @moonmark.TomlValue::Integer(7999L))
    _ => assert_true(false)
  }
  let ms = @moonmark.bench_toml_parse_ms(doc, @moonmark.TomlVersion::V11, 3)
  println(
    "bench: TOML v1.1 parse of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 3 parses (" +
    (ms / 3.0).to_string() +
    " ms each)",
  )
}

///|
test "bench parse megabyte toml document v1.0" {
  let doc = large_toml_document(8000)
  let bytes = doc.length()
  assert_true(bytes > 1000000)
  let table = @moonmark.toml_parse(doc).unwrap()
  match table["section0"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["name"], @moonmark.TomlValue::String("item 0"))
    _ => assert_true(false)
  }
  let ms = @moonmark.bench_toml_parse_ms(doc, @moonmark.TomlVersion::V10, 3)
  println(
    "bench: TOML v1.0 parse of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 3 parses (" +
    (ms / 3.0).to_string() +
    " ms each)",
  )
}

///|
test "bench serialize megabyte toml document" {
  // Serialisation cost on a large document: parse once, then
  // time the serialise step alone via the monotonic clock.
  let doc = large_toml_document(8000)
  let bytes = doc.length()
  assert_true(bytes > 1000000)
  let table = @moonmark.toml_parse_11(doc).unwrap()
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < 3 {
    keeper.keep(@moonmark.toml_serialize(table))
    i += 1
  }
  let ms = @bench.monotonic_clock_end(start) / 1000.0
  let text = @moonmark.toml_serialize(table)
  assert_true(text.contains("[section7999]"))
  match @moonmark.toml_parse_11(text) {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
  println(
    "bench: TOML serialise of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 3 serialisations (" +
    (ms / 3.0).to_string() +
    " ms each)",
  )
}
