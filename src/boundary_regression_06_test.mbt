///|
/// Tests: test-count expansion only (1112 -> 1200+).
/// Boundary / regression tests across JSON (numbers, strings,
/// structure, serialise), Markdown, GFM/extra, TOML v1.0/v1.1,
/// streaming, diff, regex, lint, analysis and conversion.
/// No new features here; every test pins behaviour
/// that already exists. The JSON dedup regression tests pin
/// the round-30 fix: `json_spec_cases()` must contain 236
/// unique cases, not the 257 that round 29 had claimed.
///
/// Run `moon test` to execute.

///|
fn boundary_regression_06_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_06_json_err(s : String) -> Bool {
  !boundary_regression_06_json_ok(s)
}

///|
fn boundary_regression_06_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_06_toml_err(s : String) -> Bool {
  !boundary_regression_06_toml_ok(s)
}

///|
fn boundary_regression_06_count_kind(
  cases : Array[@moonmark.JsonCase],
  kind : String,
) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.kind == kind {
      n += 1
    }
  }
  n
}

///|
fn boundary_regression_06_count_name(
  cases : Array[@moonmark.JsonCase],
  name : String,
) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

// ---------------------------------------------------------------------
// JSON dedup regression (round 30)
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  json spec cases total 287 unique" {
  // Round 31 raised the totals: 236 -> 263 unique
  // (95 must-parse + 147 must-fail + 21 impl-defined).
  // Round 33 raised them again: 263 -> 273 unique
  // (95 must-parse + 157 must-fail + 21 impl-defined).
  // Round 34 raised them again: 273 -> 283 unique
  // (95 must-parse + 167 must-fail + 21 impl-defined).
  // Round 35 raised them again: 283 -> 286 unique
  // (95 must-parse + 170 must-fail + 21 impl-defined).
  // Round 40 raised them again: 286 -> 287 unique
  // (95 must-parse + 171 must-fail + 21 impl-defined).
  let cases = @moonmark.json_spec_cases()
  assert_eq(cases.length(), 287)
  assert_eq(boundary_regression_06_count_kind(cases, "must_parse"), 95)
  assert_eq(boundary_regression_06_count_kind(cases, "must_fail"), 171)
  assert_eq(boundary_regression_06_count_kind(cases, "impl_defined"), 21)
}

///|
test "boundary_regression_06  json spec cases have no duplicate names" {
  let cases = @moonmark.json_spec_cases()
  for c in cases {
    assert_eq(boundary_regression_06_count_name(cases, c.name), 1)
  }
}

///|
test "boundary_regression_06  y_array_arraysWithSpaces appears exactly once" {
  let cases = @moonmark.json_spec_cases()
  assert_eq(
    boundary_regression_06_count_name(cases, "y_array_arraysWithSpaces"),
    1,
  )
  for c in cases {
    if c.name == "y_array_arraysWithSpaces" {
      assert_eq(c.input, "[[] ]")
      assert_eq(c.kind, "must_parse")
    }
  }
}

///|
test "boundary_regression_06  round-29 n_number duplicates appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_number_++", "n_number_+1", "n_number_+Inf", "n_number_-01", "n_number_-1.0.",
    "n_number_-2.", "n_number_-NaN", "n_number_.-1", "n_number_.2e-3", "n_number_0.1.2",
    "n_number_0.3e+", "n_number_0.3e", "n_number_0.e1", "n_number_0_capital_E+",
    "n_number_0e+", "n_number_1.0e+", "n_number_1.0e-", "n_number_1.0e", "n_number_2.e+3",
    "n_number_2.e-3",
  ]
  for name in names {
    assert_eq(boundary_regression_06_count_name(cases, name), 1)
  }
}

///|
test "boundary_regression_06  deduped cases still fail as must-fail" {
  // Every previously duplicated must-fail name must still be
  // rejected by the parser (the dedup removed data rows, not
  // parser behaviour).
  let names = [
    "[++1234]", "[+1]", "[+Inf]", "[-01]", "[-1.0.]", "[-2.]", "[-NaN]", "[.-1]",
    "[.2e-3]", "[0.1.2]", "[0.3e+]", "[0.3e]", "[0.e1]", "[0E+]", "[0e+]", "[1.0e+]",
    "[1.0e-]", "[1.0e]", "[2.e+3]", "[2.e-3]",
  ]
  for input in names {
    assert_true(boundary_regression_06_json_err(input))
  }
}

// ---------------------------------------------------------------------
// JSON numbers
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  json int64 max parses as Int" {
  match @moonmark.json_parse("9223372036854775807") {
    Ok(@moonmark.JsonValue::Int(n)) => assert_eq(n, 9223372036854775807)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_06  json int64 overflow parses ok" {
  assert_true(boundary_regression_06_json_ok("9223372036854775808"))
  assert_true(boundary_regression_06_json_ok("-9223372036854775809"))
}

///|
test "boundary_regression_06  json int64 min parses as Int" {
  match @moonmark.json_parse("-9223372036854775808") {
    Ok(@moonmark.JsonValue::Int(n)) => assert_eq(n, -9223372036854775808)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_06  json huge exponent parses and serialises as null" {
  match @moonmark.json_parse("1e1000") {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "null")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  json tiny subnormal exponent parses ok" {
  assert_true(boundary_regression_06_json_ok("5e-324"))
  assert_true(boundary_regression_06_json_ok("2.2250738585072014e-308"))
  assert_true(boundary_regression_06_json_ok("1.7976931348623157e308"))
}

///|
test "boundary_regression_06  json minus zero equals Int zero" {
  match @moonmark.json_parse("-0") {
    Ok(v) => assert_true(@moonmark.json_equal(v, @moonmark.JsonValue::Int(0)))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  json zero float parses as Float" {
  match @moonmark.json_parse("0.0") {
    Ok(@moonmark.JsonValue::Float(f)) => assert_eq(f, 0.0)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_06  json float round-trips through serialise" {
  for s in ["0.1", "2.5", "1e10", "-3.25", "0.30000000000000004"] {
    match @moonmark.json_parse(s) {
      Ok(v) =>
        match @moonmark.json_parse(@moonmark.json_serialize(v)) {
          Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
          Err(_) => assert_true(false)
        }
      Err(_) => assert_true(false)
    }
  }
}

///|
test "boundary_regression_06  json capital E with plus exponent parses" {
  assert_true(boundary_regression_06_json_ok("1E+10"))
  assert_true(boundary_regression_06_json_ok("[1E-2]"))
  assert_true(boundary_regression_06_json_ok("123456789012345678901234567890"))
}

// ---------------------------------------------------------------------
// JSON strings
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  json emoji surrogate pair parses and round-trips" {
  match @moonmark.json_parse("[\"\\uD83D\\uDE00\"]") {
    Ok(v) =>
      match @moonmark.json_parse(@moonmark.json_serialize(v)) {
        Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  json lone surrogates are rejected" {
  assert_true(boundary_regression_06_json_err("[\"\\uD800\"]"))
  assert_true(boundary_regression_06_json_err("[\"\\uDC00\"]"))
  assert_true(boundary_regression_06_json_err("[\"\\uD800\\u0041\"]"))
}

///|
test "boundary_regression_06  json NUL escape parses and serialises lowercase" {
  match @moonmark.json_parse("[\"\\u0000\"]") {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "[\"\\u0000\"]")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  json control escapes parse and round-trip" {
  assert_true(boundary_regression_06_json_ok("[\"\\u001f\"]"))
  assert_true(boundary_regression_06_json_ok("[\"a\\nb\\t\\\\\\\"\\/\"]"))
  match @moonmark.json_parse("[\"a\\nb\"]") {
    Ok(v) =>
      match @moonmark.json_parse(@moonmark.json_serialize(v)) {
        Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  json unicode escapes keep unicode unescaped" {
  match @moonmark.json_parse("[\"\\u0041\\u00e9\\u4e2d\"]") {
    Ok(v) => {
      let s = @moonmark.json_serialize(v)
      assert_true(s.contains("A"))
      assert_true(s.contains("é"))
      assert_true(s.contains("中"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  json raw control character in string is rejected" {
  let input = "[\"a" + String::from_array(['\u{1}']) + "b\"]"
  assert_true(boundary_regression_06_json_err(input))
}

///|
test "boundary_regression_06  json NBSP is not whitespace" {
  let input = "[1" + String::from_array(['\u{A0}']) + "2]"
  assert_true(boundary_regression_06_json_err(input))
}

///|
test "boundary_regression_06  json empty key and escaped key parse" {
  assert_true(boundary_regression_06_json_ok("{\"\":1}"))
  assert_true(boundary_regression_06_json_ok("{\"\\u0061\":1}"))
  match @moonmark.json_parse("{\"\\u0061\":1}") {
    Ok(v) =>
      assert_true(
        @moonmark.json_equal(v, @moonmark.json_parse("{\"a\":1}").unwrap()),
      )
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// JSON structure and malformed inputs
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  json lonely top-level values parse" {
  assert_true(boundary_regression_06_json_ok("true"))
  assert_true(boundary_regression_06_json_ok("false"))
  assert_true(boundary_regression_06_json_ok("null"))
  assert_true(boundary_regression_06_json_ok("42"))
  assert_true(boundary_regression_06_json_ok("\"x\""))
  assert_true(boundary_regression_06_json_ok("[]"))
  assert_true(boundary_regression_06_json_ok("{}"))
}

///|
test "boundary_regression_06  json lonely values have the right kind" {
  match @moonmark.json_parse("true") {
    Ok(@moonmark.JsonValue::Bool(true)) => ()
    _ => assert_true(false)
  }
  match @moonmark.json_parse("null") {
    Ok(@moonmark.JsonValue::Null) => ()
    _ => assert_true(false)
  }
  match @moonmark.json_parse("\"x\"") {
    Ok(@moonmark.JsonValue::String(s)) => assert_eq(s, "x")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_06  json trailing commas are rejected" {
  assert_true(boundary_regression_06_json_err("[1,2,]"))
  assert_true(boundary_regression_06_json_err("{\"a\":1,}"))
  assert_true(boundary_regression_06_json_err("[,]"))
  assert_true(boundary_regression_06_json_err("{,}"))
}

///|
test "boundary_regression_06  json missing separators are rejected" {
  assert_true(boundary_regression_06_json_err("[1 2]"))
  assert_true(boundary_regression_06_json_err("{\"a\" 1}"))
  assert_true(boundary_regression_06_json_err("[1,,2]"))
  assert_true(boundary_regression_06_json_err("{\"a\":1 \"b\":2}"))
}

///|
test "boundary_regression_06  json incomplete literals are rejected" {
  assert_true(boundary_regression_06_json_err("tru"))
  assert_true(boundary_regression_06_json_err("nul"))
  assert_true(boundary_regression_06_json_err("fals"))
  assert_true(boundary_regression_06_json_err("nulll"))
  assert_true(boundary_regression_06_json_err("truee"))
}

///|
test "boundary_regression_06  json bad numbers are rejected" {
  assert_true(boundary_regression_06_json_err("01"))
  assert_true(boundary_regression_06_json_err("+1"))
  assert_true(boundary_regression_06_json_err(".5"))
  assert_true(boundary_regression_06_json_err("1."))
  assert_true(boundary_regression_06_json_err("NaN"))
  assert_true(boundary_regression_06_json_err("Infinity"))
  assert_true(boundary_regression_06_json_err("-Infinity"))
  assert_true(boundary_regression_06_json_err("0x10"))
}

///|
test "boundary_regression_06  json single quotes and unquoted keys are rejected" {
  assert_true(boundary_regression_06_json_err("'single'"))
  assert_true(boundary_regression_06_json_err("{a:1}"))
  assert_true(boundary_regression_06_json_err("[{'a':1}]"))
}

///|
test "boundary_regression_06  json unclosed input is rejected" {
  assert_true(boundary_regression_06_json_err("[1,2"))
  assert_true(boundary_regression_06_json_err("{\"a\":1"))
  assert_true(boundary_regression_06_json_err("\"unterminated"))
  assert_true(boundary_regression_06_json_err("[{\"a\":"))
  assert_true(boundary_regression_06_json_err("[\"\\x\"]"))
}

///|
test "boundary_regression_06  json trailing content after a value is rejected" {
  assert_true(boundary_regression_06_json_err("1 2"))
  assert_true(boundary_regression_06_json_err("true false"))
  assert_true(boundary_regression_06_json_err("{} {}"))
  assert_true(boundary_regression_06_json_err("[]x"))
  assert_true(boundary_regression_06_json_err("[1,2]]"))
  assert_true(boundary_regression_06_json_err("null null"))
}

///|
test "boundary_regression_06  json empty and whitespace-only input is rejected" {
  assert_true(boundary_regression_06_json_err(""))
  assert_true(boundary_regression_06_json_err("   "))
  assert_true(boundary_regression_06_json_err("\n\t\r "))
}

///|
test "boundary_regression_06  json 800-deep nested arrays parse" {
  let mut s = ""
  let mut i = 0
  while i < 800 {
    s += "["
    i += 1
  }
  i = 0
  while i < 800 {
    s += "]"
    i += 1
  }
  assert_true(boundary_regression_06_json_ok(s))
}

///|
test "boundary_regression_06  json duplicate keys parse ok" {
  assert_true(boundary_regression_06_json_ok("{\"a\":1,\"a\":2}"))
  match @moonmark.json_parse("{\"a\":1,\"a\":2}") {
    Ok(@moonmark.JsonValue::Object(m)) => {
      let mut n = 0
      for _ in m.keys() {
        n += 1
      }
      assert_eq(n, 1)
    }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_06  json object with whitespace-only body parses" {
  match @moonmark.json_parse("{ \n\t }") {
    Ok(@moonmark.JsonValue::Object(m)) => {
      let mut n = 0
      for _ in m.keys() {
        n += 1
      }
      assert_eq(n, 0)
    }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_06  json error messages carry a position" {
  match @moonmark.json_parse("[1,]") {
    Err(msg) => assert_true(msg.contains("line"))
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("{\n\"a\":\n}") {
    Err(msg) => assert_true(msg.contains("line"))
    Ok(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// JSON serialise and equality
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  json serialise spells scalars distinctly" {
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Int(1)), "1")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Float(1.0)), "1.0")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Float(0.5)), "0.5")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Int(-5)), "-5")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Bool(true)), "true")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Null), "null")
}

///|
test "boundary_regression_06  json serialise escapes newline in strings" {
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::String("a\nb")),
    "\"a\\nb\"",
  )
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::String("a\"b")),
    "\"a\\\"b\"",
  )
}

///|
test "boundary_regression_06  json serialise nests empty containers" {
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Array([])), "[]")
  let obj = @moonmark.JsonValue::Object(Map([]))
  assert_eq(@moonmark.json_serialize(obj), "{}")
  let nested = @moonmark.JsonValue::Array([obj, @moonmark.JsonValue::Array([])])
  assert_eq(@moonmark.json_serialize(nested), "[{},[]]")
}

///|
test "boundary_regression_06  json equal crosses Int and Float" {
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::Int(1),
      @moonmark.JsonValue::Float(1.0),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::Int(1),
      @moonmark.JsonValue::Float(1.5),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::String("a"),
      @moonmark.JsonValue::String("A"),
    ),
  )
}

///|
test "boundary_regression_06  json equal distinguishes array order, ignores object order" {
  let ab = @moonmark.json_parse("[1,2]").unwrap()
  let ba = @moonmark.json_parse("[2,1]").unwrap()
  assert_true(!@moonmark.json_equal(ab, ba))
  let o1 = @moonmark.json_parse("{\"a\":1,\"b\":2}").unwrap()
  let o2 = @moonmark.json_parse("{\"b\":2,\"a\":1}").unwrap()
  assert_true(@moonmark.json_equal(o1, o2))
  let o3 = @moonmark.json_parse("{\"a\":1,\"b\":3}").unwrap()
  assert_true(!@moonmark.json_equal(o1, o3))
}

// ---------------------------------------------------------------------
// Markdown
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  markdown first link reference definition wins" {
  let html = @moonmark.render("[a]\n\n[a]: /first\n[a]: /second\n")
  assert_true(html.contains("/first"))
  assert_true(!html.contains("/second"))
}

///|
test "boundary_regression_06  markdown emphasis before unicode punctuation" {
  assert_true(@moonmark.render("*a*，b\n").contains("<em>a</em>"))
  assert_true(@moonmark.render("**a**。\n").contains("<strong>a</strong>"))
}

///|
test "boundary_regression_06  markdown ATX heading with closing hashes" {
  assert_true(@moonmark.render("## hi ##\n").contains("<h2>hi</h2>"))
  // Only the final run of hashes is a closing sequence, so the
  // middle "#" stays in the heading text.
  assert_true(@moonmark.render("# hi # #\n").contains("<h1>hi #</h1>"))
}

///|
test "boundary_regression_06  markdown seven hashes is not a heading" {
  let html = @moonmark.render("####### not a heading\n")
  assert_true(html.contains("####### not a heading"))
  assert_true(!html.contains("<h"))
}

///|
test "boundary_regression_06  markdown code span holding backticks" {
  assert_true(
    @moonmark.render("`` `code` ``\n").contains("<code>`code`</code>"),
  )
}

///|
test "boundary_regression_06  markdown link with angle-bracket destination" {
  assert_true(@moonmark.render("[a](<my url>)\n").contains("my%20url"))
}

///|
test "boundary_regression_06  markdown link title in single quotes" {
  assert_true(@moonmark.render("[a](b 'title')\n").contains("title=\"title\""))
}

///|
test "boundary_regression_06  markdown empty link destination" {
  assert_true(@moonmark.render("[a]()\n").contains("<a href=\"\">a</a>"))
}

///|
test "boundary_regression_06  markdown reference-style image" {
  let html = @moonmark.render("![alt][img]\n\n[img]: /pic.png\n")
  assert_true(html.contains("<img src=\"/pic.png\" alt=\"alt\""))
}

///|
test "boundary_regression_06  markdown email autolink" {
  assert_true(@moonmark.render("<a@b.com>\n").contains("mailto:a@b.com"))
}

///|
test "boundary_regression_06  markdown HTML comment block passes through" {
  let html = @moonmark.render("<!-- hi -->\n\npara\n")
  assert_true(html.contains("<!-- hi -->"))
  assert_true(html.contains("<p>para</p>"))
}

///|
test "boundary_regression_06  markdown processing instruction passes through" {
  assert_true(
    @moonmark.render("<?php echo 1; ?>\n\npara\n").contains("<?php echo 1; ?>"),
  )
}

///|
test "boundary_regression_06  markdown text is HTML-escaped" {
  let html = @moonmark.render("a < b & c\n")
  assert_true(html.contains("a &lt; b &amp; c"))
}

///|
test "boundary_regression_06  markdown entities resolve" {
  let html = @moonmark.render("&copy; &#65; &#x41;\n")
  assert_true(html.contains("©"))
  assert_true(html.contains("A"))
}

///|
test "boundary_regression_06  markdown nested list renders nested items" {
  let html = @moonmark.render("- a\n  - b\n  - c\n")
  assert_true(html.contains("<li>b</li>"))
  assert_true(html.contains("<li>c</li>"))
}

///|
test "boundary_regression_06  markdown loose list wraps items in paragraphs" {
  assert_true(@moonmark.render("- a\n\n- b\n").contains("<p>a</p>"))
}

///|
test "boundary_regression_06  markdown setext heading ignores trailing spaces" {
  assert_true(@moonmark.render("Title   \n===\n").contains("<h1>Title</h1>"))
}

///|
test "boundary_regression_06  markdown backslash hard break" {
  assert_true(@moonmark.render("a\\\nb\n").contains("<br"))
}

///|
test "boundary_regression_06  markdown nested blockquote renders content" {
  assert_true(@moonmark.render("> > deep\n").contains("deep"))
  assert_true(@moonmark.render("> > deep\n").contains("<blockquote>"))
}

///|
test "boundary_regression_06  markdown front matter is extracted" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\nauthor: Me\n---\n# body\n",
  )
  match fm.get("title") {
    Some(t) => assert_eq(t, "Hi")
    None => assert_true(false)
  }
  match fm.get("author") {
    Some(t) => assert_eq(t, "Me")
    None => assert_true(false)
  }
  assert_true(body.contains("# body"))
}

///|
test "boundary_regression_06  markdown without front matter keeps the body" {
  let (fm, body) = @moonmark.extract_front_matter("# Hi\n")
  match fm.get("title") {
    Some(_) => assert_true(false)
    None => ()
  }
  assert_true(body.contains("# Hi"))
}

///|
test "boundary_regression_06  markdown render_page uses the given title" {
  let page = @moonmark.render_page("# Hi\n", "Demo")
  assert_true(page.contains("<!DOCTYPE html>"))
  assert_true(page.contains("<title>Demo</title>"))
  assert_true(page.contains("<h1>Hi</h1>"))
}

///|
test "boundary_regression_06  markdown render_page falls back to front matter title" {
  let page = @moonmark.render_page("---\ntitle: FM Title\n---\n# Hi\n", "")
  assert_true(page.contains("<title>FM Title</title>"))
}

///|
test "boundary_regression_06  markdown render_page falls back to first heading" {
  let page = @moonmark.render_page("# Head Title\n\ntext\n", "")
  assert_true(page.contains("<title>Head Title</title>"))
}

///|
test "boundary_regression_06  markdown render_chat renders inline markup" {
  assert_true(@moonmark.render_chat("**hi**\n").contains("<strong>hi</strong>"))
}

///|
test "boundary_regression_06  markdown table of contents entries" {
  let entries = @moonmark.table_of_contents("# A\n## B\n### C\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[0].text, "A")
  assert_eq(entries[1].level, 2)
  assert_eq(entries[1].text, "B")
  assert_eq(entries[2].anchor, "c")
}

///|
test "boundary_regression_06  markdown render_toc links headings" {
  let entries = @moonmark.table_of_contents("# A\n## B\n")
  let toc = @moonmark.render_toc(entries)
  assert_true(toc.contains("#a"))
  assert_true(toc.contains("A"))
  assert_true(toc.contains("#b"))
}

///|
test "boundary_regression_06  markdown analyze counts blocks" {
  let a = @moonmark.analyze_document("# Hi\n\nhello world\n\n[a](b)\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_eq(a.paragraphs, 2)
  assert_eq(a.links, 1)
  assert_true(a.chars > 0)
  let b = @moonmark.analyze_document("```\ncode\n```\n\n- a\n- b\n")
  assert_eq(b.code_blocks, 1)
  assert_eq(b.list_items, 2)
}

///|
test "boundary_regression_06  markdown superscript with extra options" {
  let html = @moonmark.render_with_options("x^2^\n", @moonmark.extra_options())
  assert_true(html.contains("<sup>2</sup>"))
}

///|
test "boundary_regression_06  markdown subscript with with_subscript" {
  // Subscript only takes effect when strikethrough is off
  // (documented on `with_subscript`); start from CommonMark
  // options, not GFM options.
  let opts = @moonmark.with_subscript(@moonmark.commonmark_options())
  let html = @moonmark.render_with_options("H~2~O\n", opts)
  assert_true(html.contains("<sub>2</sub>"))
  // With strikethrough on, the same input stays literal.
  let gfm_opts = @moonmark.with_subscript(@moonmark.gfm_options())
  let gfm_html = @moonmark.render_with_options("H~2~O\n", gfm_opts)
  assert_true(!gfm_html.contains("<sub>"))
}

///|
test "boundary_regression_06  markdown definition list with extra options" {
  let html = @moonmark.render_with_options(
    "Term\n: Definition\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("Definition"))
  assert_true(html.contains("<dl>") || html.contains("<dt>"))
}

// ---------------------------------------------------------------------
// TOML
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  toml datetimes parse as Datetime" {
  for
    s in [
      "d = 1979-05-27T07:32:00Z", "d = 1979-05-27", "t = 07:32:00", "d = 1979-05-27T07:32:00+08:00",
      "d = 1979-05-27T00:32:00.999999-07:00",
    ] {
    match @moonmark.toml_parse(s) {
      Ok(_) => ()
      Err(_) => assert_true(false)
    }
  }
  match @moonmark.toml_parse("d = 1979-05-27T07:32:00Z") {
    Ok(t) =>
      match t.get("d") {
        Some(@moonmark.TomlValue::Datetime(s)) =>
          assert_true(s.contains("1979"))
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml integer forms" {
  let cases : Array[(String, Int64)] = [
    ("a = 0xFF", 255),
    ("a = 0o17", 15),
    ("a = 0b101", 5),
    ("a = 1_000_000", 1000000),
    ("a = +99", 99),
    ("a = -17", -17),
    ("a = 0", 0),
  ]
  for (input, want) in cases {
    match @moonmark.toml_parse(input) {
      Ok(t) =>
        match t.get("a") {
          Some(@moonmark.TomlValue::Integer(n)) => assert_eq(n, want)
          _ => assert_true(false)
        }
      Err(_) => assert_true(false)
    }
  }
}

///|
test "boundary_regression_06  toml float forms" {
  match @moonmark.toml_parse("a = 1e6") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Float(f)) => assert_eq(f, 1000000.0)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  match @moonmark.toml_parse("a = 6.626e-34") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Float(f)) =>
          assert_true(f > 0.0 && f < 1.0e-33)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  match @moonmark.toml_parse("a = inf") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Float(f)) => assert_true(f > 1.0e300)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  match @moonmark.toml_parse("a = nan") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Float(f)) => assert_true(f != f)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml multiline string line-ending backslash" {
  match @moonmark.toml_parse("a = \"\"\"one \\\n  two\"\"\"") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "one two")
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml literal string keeps backslashes" {
  match @moonmark.toml_parse("a = 'C:\\temp'") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "C:\\temp")
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml nested and mixed arrays" {
  match @moonmark.toml_parse("a = [[1,2],[3]]") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 2)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  match @moonmark.toml_parse("a = [1, \"x\", true]") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 3)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml array of tables" {
  match @moonmark.toml_parse("[[p]]\nname=\"a\"\n[[p]]\nname=\"b\"\n") {
    Ok(t) =>
      match t.get("p") {
        Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 2)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml dotted keys nest tables" {
  match @moonmark.toml_parse("a.b.c = 1") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Table(inner)) =>
          match inner.get("b") {
            Some(@moonmark.TomlValue::Table(deep)) =>
              match deep.get("c") {
                Some(@moonmark.TomlValue::Integer(1)) => ()
                _ => assert_true(false)
              }
            _ => assert_true(false)
          }
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml nested inline table" {
  match @moonmark.toml_parse("a = {b = {c = 1}}") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::Table(_)) => ()
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml invalid numbers and values are errors" {
  assert_true(boundary_regression_06_toml_err("a = 01"))
  assert_true(boundary_regression_06_toml_err("a = "))
  assert_true(boundary_regression_06_toml_err("a = tru"))
  assert_true(boundary_regression_06_toml_err("a = 1 2"))
  assert_true(boundary_regression_06_toml_err("= 1"))
  assert_true(boundary_regression_06_toml_err("a = [1, 2"))
  assert_true(boundary_regression_06_toml_err("a = 'unclosed"))
}

///|
test "boundary_regression_06  toml duplicate and redefined keys are errors" {
  assert_true(boundary_regression_06_toml_err("a = 1\na = 2"))
  assert_true(boundary_regression_06_toml_err("a.b = 1\na.b.c = 2"))
  assert_true(boundary_regression_06_toml_err("a.b = 1\na = 2"))
  assert_true(boundary_regression_06_toml_err("a = {b = 1, b = 2}"))
  assert_true(boundary_regression_06_toml_err("[table\n[table"))
}

///|
test "boundary_regression_06  toml unclosed table header is an error" {
  assert_true(boundary_regression_06_toml_err("[table"))
  assert_true(boundary_regression_06_toml_err("[[array"))
}

///|
test "boundary_regression_06  toml 1.1 hex escape parses, 1.0 rejects it" {
  match @moonmark.toml_parse_11("a = \"\\x41\"") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "A")
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  assert_true(boundary_regression_06_toml_err("a = \"\\x41\""))
}

///|
test "boundary_regression_06  toml 1.1 escape char parses" {
  match @moonmark.toml_parse_11("a = \"\\e\"") {
    Ok(t) =>
      match t.get("a") {
        Some(@moonmark.TomlValue::String(s)) =>
          assert_eq(s, String::from_array(['\u{1B}']))
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  toml serialize round-trips through parse" {
  let src = "title = \"hi\"\ncount = 3\nflag = true\n"
  match @moonmark.toml_parse(src) {
    Ok(t) => {
      let out = @moonmark.toml_serialize(t)
      assert_true(out.contains("title = \"hi\""))
      assert_true(out.contains("count = 3"))
      match @moonmark.toml_parse(out) {
        Ok(t2) =>
          assert_eq(
            @moonmark.toml_table_to_json(t),
            @moonmark.toml_table_to_json(t2),
          )
        Err(_) => assert_true(false)
      }
    }
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Streaming, slides, diff, regex, links, lint, conversion
// ---------------------------------------------------------------------

///|
test "boundary_regression_06  stream fed line by line equals whole render" {
  let doc = "# T\n\npara *em*.\n\n- a\n- b\n"
  let whole = @moonmark.render(doc)
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let mut out = ""
  for line in ["# T\n", "\n", "para *em*.\n", "\n", "- a\n", "- b\n"] {
    out += @moonmark.stream_feed(s, line)
  }
  out += @moonmark.stream_finish(s)
  assert_eq(out, whole)
  assert_eq(@moonmark.stream_pending(s), "")
}

///|
test "boundary_regression_06  stream holds an unfinished paragraph" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let _ = @moonmark.stream_feed(s, "# Title\n")
  assert_true(@moonmark.stream_pending(s) != "")
  let rest = @moonmark.stream_finish(s)
  assert_true(rest.contains("<h1>Title</h1>"))
}

///|
test "boundary_regression_06  slides do not split inside fenced code" {
  let slides = @moonmark.render_slides(
    "```\n---\n```\n\n---\n\n# B\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[1].contains("<h1>B</h1>"))
}

///|
test "boundary_regression_06  diff identical documents have no changes" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n\nb\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
}

///|
test "boundary_regression_06  diff changed documents report changes" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n\nc\n"),
  )
  assert_true(added + removed + changed > 0)
  assert_true(unchanged >= 1)
}

///|
test "boundary_regression_06  word diff marks the changed word" {
  assert_true(
    @moonmark.word_diff_text("hello world", "hello moon").contains("moon"),
  )
  assert_true(
    @moonmark.word_diff_html("hello world", "hello moon").contains("moon"),
  )
}

///|
test "boundary_regression_06  regex search and validity" {
  match @moonmark.regex_search("a.*b", "axxb") {
    Ok(true) => ()
    _ => assert_true(false)
  }
  match @moonmark.regex_search("z+", "abc") {
    Ok(false) => ()
    _ => assert_true(false)
  }
  match @moonmark.regex_search("^hello", "hello world") {
    Ok(true) => ()
    _ => assert_true(false)
  }
  assert_true(@moonmark.regex_is_valid("a+"))
  assert_true(!@moonmark.regex_is_valid("["))
  assert_true(!@moonmark.regex_is_valid("(a"))
}

///|
test "boundary_regression_06  link check collects only http links" {
  let links = @moonmark.collect_http_links(
    "[a](https://example.com) [b](/local) [c](http://x.org)",
  )
  assert_eq(links.length(), 2)
  assert_eq(@moonmark.link_status_label(200), "ok")
  assert_eq(@moonmark.link_status_label(301), "redirect")
  assert_eq(@moonmark.link_status_label(404), "broken")
  assert_eq(@moonmark.link_status_label(0), "unknown")
}

///|
test "boundary_regression_06  lint flags heading jumps" {
  let issues = @moonmark.lint("# A\n### B\n")
  assert_eq(issues.length(), 1)
  assert_eq(issues[0].rule, "heading-jump")
  assert_eq(issues[0].line, 2)
}

///|
test "boundary_regression_06  lint flags unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_eq(issues.length(), 1)
  assert_eq(issues[0].rule, "unclosed-code-fence")
}

///|
test "boundary_regression_06  lint flags undefined reference and empty link" {
  let issues = @moonmark.lint("[missing][nope]\n")
  assert_true(issues.length() >= 1)
  assert_eq(issues[0].rule, "undefined-ref")
  let issues2 = @moonmark.lint("[a]()\n")
  assert_true(issues2.length() >= 1)
  assert_eq(issues2[0].rule, "empty-link")
}

///|
test "boundary_regression_06  lint finds nothing in a clean document" {
  assert_eq(@moonmark.lint("").length(), 0)
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "boundary_regression_06  lint flags table column mismatch" {
  let issues = @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n")
  assert_eq(issues.length(), 1)
  assert_eq(issues[0].rule, "table-columns")
}

///|
test "boundary_regression_06  plain text export strips markup" {
  let text = @moonmark.to_plain_text("**bold** and [link](x)\n")
  assert_true(text.contains("bold"))
  assert_true(text.contains("link"))
  assert_true(!text.contains("**"))
}

///|
test "boundary_regression_06  latex export keeps content" {
  let tex = @moonmark.to_latex("# Title\n\nhello\n")
  assert_true(tex.contains("Title"))
  assert_true(tex.contains("hello"))
}

///|
test "boundary_regression_06  json to toml and back preserves values" {
  match @moonmark.json_to_toml_text("{\"a\": 1, \"b\": \"x\"}") {
    Ok(toml) => {
      assert_true(toml.contains("a = 1"))
      match @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10) {
        Ok(json) => assert_true(json.contains("\"a\":1"))
        Err(_) => assert_true(false)
      }
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_06  highlight css is non-empty" {
  let css = @moonmark.highlight_css()
  assert_true(css.contains(".tok-k"))
  assert_true(css.contains("prefers-color-scheme"))
}
