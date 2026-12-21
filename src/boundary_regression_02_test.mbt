///|
/// Tests: test-count expansion only (754 -> 800+).
/// Boundary / regression tests across Markdown, TOML, JSON
/// and JSON Schema. No new features here; every
/// test pins behaviour that already exists, so a future
/// change that breaks one of them names the case.
///
/// Run `moon test` to execute.

///|
fn boundary_regression_02_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_02_json_err(s : String) -> Bool {
  !boundary_regression_02_json_ok(s)
}

///|
fn boundary_regression_02_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_02_toml_err(s : String) -> Bool {
  !boundary_regression_02_toml_ok(s)
}

///|
fn boundary_regression_02_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_02_schema_text_err(
  value : String,
  schema : String,
) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(_) => false
    Err(_) => true
  }
}

// ------------------------------------------------------------------
// Markdown boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_02  empty and whitespace-only documents render empty" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("   \n\n  \n"), "")
  assert_eq(@moonmark.render("\n"), "")
}

///|
test "boundary_regression_02  CRLF line endings render the same as LF" {
  assert_eq(
    @moonmark.render("# Hi\r\n\r\nText\r\n"),
    @moonmark.render("# Hi\n\nText\n"),
  )
}

///|
test "boundary_regression_02  hash without a space is a paragraph, not a heading" {
  assert_eq(@moonmark.render("#nospace\n"), "<p>#nospace</p>\n")
  assert_eq(@moonmark.render("####### seven\n"), "<p>####### seven</p>\n")
}

///|
test "boundary_regression_02  ATX closing hashes are stripped, escaped hash stays" {
  assert_eq(@moonmark.render("## Title ##\n"), "<h2>Title</h2>\n")
  assert_eq(@moonmark.render("## Title ## ##\n"), "<h2>Title ##</h2>\n")
  assert_eq(@moonmark.render("\\# not a heading\n"), "<p># not a heading</p>\n")
}

///|
test "boundary_regression_02  setext headings and thematic breaks" {
  assert_eq(@moonmark.render("Title\n===\n"), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("Title\n---\n"), "<h2>Title</h2>\n")
  assert_eq(@moonmark.render("***\n"), "<hr />\n")
  assert_eq(@moonmark.render("___\n"), "<hr />\n")
  assert_eq(@moonmark.render("- - -\n"), "<hr />\n")
}

///|
test "boundary_regression_02  unclosed fenced code block still renders as code" {
  let html = @moonmark.render("```rust\nlet x = 1;\n")
  assert_true(html.contains("<pre><code class=\"language-rust\">"))
  assert_true(html.contains("let x = 1;"))
}

///|
test "boundary_regression_02  fenced code info string is escaped" {
  let html = @moonmark.render("```a<b\ncode\n```\n")
  assert_true(html.contains("language-a&lt;b"))
}

///|
test "boundary_regression_02  nested block quotes and lazy continuation" {
  let html = @moonmark.render("> outer\n>> inner\n> still outer\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("inner"))
  assert_true(html.contains("still outer"))
}

///|
test "boundary_regression_02  ordered list keeps its start number" {
  let html = @moonmark.render("3. three\n4. four\n")
  assert_true(html.contains("<ol start=\"3\">"))
  assert_true(html.contains("<li>three</li>"))
}

///|
test "boundary_regression_02  loose list wraps items in paragraphs" {
  let html = @moonmark.render("- a\n\n- b\n")
  assert_true(html.contains("<li>"))
  assert_true(html.contains("<p>a</p>"))
  assert_true(html.contains("<p>b</p>"))
}

///|
test "boundary_regression_02  emphasis edges — intraword underscore, unclosed, triple" {
  assert_eq(@moonmark.render("foo_bar_baz\n"), "<p>foo_bar_baz</p>\n")
  assert_eq(@moonmark.render("**unclosed\n"), "<p>**unclosed</p>\n")
  assert_true(@moonmark.render("***bold italic***\n").contains("<em>"))
  assert_true(@moonmark.render("***bold italic***\n").contains("<strong>"))
}

///|
test "boundary_regression_02  links — shortcut, collapsed, image alt, autolink email" {
  let html = @moonmark.render("[ref]\n\n[ref]: /url\n")
  assert_true(html.contains("<a href=\"/url\">ref</a>"))
  let html2 = @moonmark.render("[text][]\n\n[text]: /u \"t\"\n")
  assert_true(html2.contains("href=\"/u\""))
  assert_true(html2.contains("title=\"t\""))
  let html3 = @moonmark.render("![alt *text*](img.png)\n")
  assert_true(html3.contains("<img src=\"img.png\" alt=\"alt text\""))
  assert_true(@moonmark.render("<a@b.com>\n").contains("mailto:a@b.com"))
}

///|
test "boundary_regression_02  entities and numeric character references" {
  assert_eq(
    @moonmark.render("&amp; &copy; &#65; &#x41;\n"),
    "<p>&amp; © A A</p>\n",
  )
  // `&nbsp;` decodes to a literal non-breaking space, not `&nbsp;`.
  let nbsp_html = @moonmark.render("&nbsp; &unknown;\n")
  assert_true(nbsp_html.contains("&amp;unknown;"))
  assert_true(!nbsp_html.contains("&nbsp;"))
  assert_true(!nbsp_html.contains("&unknown;"))
}

///|
test "boundary_regression_02  inline HTML passes through, block HTML stays raw" {
  assert_true(@moonmark.render("a <b>bold</b> c\n").contains("<b>bold</b>"))
  let html = @moonmark.render("<div>\ntext\n</div>\n")
  assert_true(html.contains("<div>"))
}

///|
test "boundary_regression_02  backslash escapes and hard breaks" {
  assert_eq(@moonmark.render("\\*not em\\*\n"), "<p>*not em*</p>\n")
  assert_true(@moonmark.render("line one  \nline two\n").contains("<br />"))
  assert_true(@moonmark.render("line one\\\nline two\n").contains("<br />"))
}

///|
test "boundary_regression_02  stats count headings, links, images, code, list items" {
  let (html, stats) = @moonmark.render_with_stats(
    "# H\n\n[link](x) ![img](y.png)\n\n```\nc\n```\n\n- one\n- two\n",
  )
  assert_true(html.contains("<h1>H</h1>"))
  assert_eq(stats.headings, 1)
  assert_eq(stats.links, 1)
  assert_eq(stats.images, 1)
  assert_eq(stats.code_blocks, 1)
  assert_eq(stats.list_items, 2)
}

///|
test "boundary_regression_02  GFM table alignment and strikethrough nesting" {
  let html = @moonmark.render_gfm(
    "| L | C | R |\n| :--- | :---: | ---: |\n| a | b | c |\n\n~~gone *and* emph~~\n",
  )
  assert_true(html.contains("align=\"left\""))
  assert_true(html.contains("align=\"center\""))
  assert_true(html.contains("align=\"right\""))
  assert_true(html.contains("<del>gone <em>and</em> emph</del>"))
}

///|
test "boundary_regression_02  GFM task lists checked and unchecked" {
  let html = @moonmark.render_gfm("- [ ] todo\n- [x] done\n- [X] also done\n")
  assert_true(html.contains("type=\"checkbox\""))
  assert_true(html.contains("checked"))
  assert_true(html.contains("todo"))
}

///|
test "boundary_regression_02  GFM footnotes render once, multiple refs share it" {
  let html = @moonmark.render_gfm(
    "First[^a] and again[^a].\n\n[^a]: the note\n",
  )
  assert_true(html.contains("the note"))
  assert_true(html.contains("fnref"))
  assert_true(html.contains("footnote"))
}

///|
test "boundary_regression_02  GFM extended autolinks www and email" {
  let html = @moonmark.render_gfm("see www.example.com and me@example.com\n")
  assert_true(html.contains("href=\"http://www.example.com\""))
  assert_true(html.contains("mailto:me@example.com"))
}

///|
test "boundary_regression_02  TOC slugifies duplicates and unicode headings" {
  let entries = @moonmark.table_of_contents("# Hello\n\n## Hello\n\n# 你好\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[0].anchor, "hello")
  assert_eq(entries[1].anchor, "hello-1")
  assert_eq(entries[2].level, 1)
  assert_true(@moonmark.slugify("Hello World!") == "hello-world")
}

// ------------------------------------------------------------------
// TOML boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_02  TOML bare, quoted and dotted keys" {
  let doc = @moonmark.toml_parse(
    "bare = 1\n\"quoted key\" = 2\n' literal ' = 3\na.b.c = 4\n",
  ).unwrap()
  match doc.get("bare") {
    Some(@moonmark.TomlValue::Integer(1)) => ()
    _ => assert_true(false)
  }
  match doc.get("quoted key") {
    Some(@moonmark.TomlValue::Integer(2)) => ()
    _ => assert_true(false)
  }
  match doc.get("a") {
    Some(@moonmark.TomlValue::Table(t)) =>
      match t.get("b") {
        Some(@moonmark.TomlValue::Table(t2)) =>
          assert_eq(t2.get("c"), Some(@moonmark.TomlValue::Integer(4)))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML integer bases and underscores" {
  let doc = @moonmark.toml_parse(
    "hex = 0xDEADBEEF\noct = 0o755\nbin = 0b1010\nbig = 1_000_000\nneg = -42\n",
  ).unwrap()
  assert_eq(doc.get("hex"), Some(@moonmark.TomlValue::Integer(0xDEADBEEF)))
  assert_eq(doc.get("oct"), Some(@moonmark.TomlValue::Integer(0o755)))
  assert_eq(doc.get("bin"), Some(@moonmark.TomlValue::Integer(0b1010)))
  assert_eq(doc.get("big"), Some(@moonmark.TomlValue::Integer(1000000)))
  assert_eq(doc.get("neg"), Some(@moonmark.TomlValue::Integer(-42)))
}

///|
test "boundary_regression_02  TOML floats inf nan exponents and underscores" {
  let doc = @moonmark.toml_parse(
    "a = inf\nb = -inf\nc = nan\nd = 1.5e-3\ne = 3.14_15\n",
  ).unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::Float(f)) => assert_true(f == 1.0 / 0.0)
    _ => assert_true(false)
  }
  match doc.get("c") {
    Some(@moonmark.TomlValue::Float(f)) => assert_true(f.is_nan())
    _ => assert_true(false)
  }
  match doc.get("d") {
    Some(@moonmark.TomlValue::Float(f)) => assert_true(f > 0.001 && f < 0.002)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML datetimes parse to Datetime strings" {
  let doc = @moonmark.toml_parse(
    "d1 = 1979-05-27\nt1 = 07:32:00\nt2 = 07:32:00.999\ndt = 1979-05-27T07:32:00Z\n",
  ).unwrap()
  match doc.get("d1") {
    Some(@moonmark.TomlValue::Datetime(s)) => assert_eq(s, "1979-05-27")
    _ => assert_true(false)
  }
  match doc.get("dt") {
    Some(@moonmark.TomlValue::Datetime(s)) =>
      assert_true(s.contains("1979-05-27"))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML multiline strings and literal strings" {
  let doc = @moonmark.toml_parse(
    "a = \"\"\"line1\nline2\"\"\"\nb = '''raw \\n stays'''\nc = \"tab\\there\"\n",
  ).unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::String(s)) => assert_true(s.contains("line2"))
    _ => assert_true(false)
  }
  match doc.get("b") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "raw \\n stays")
    _ => assert_true(false)
  }
  match doc.get("c") {
    Some(@moonmark.TomlValue::String(s)) => assert_true(s.contains("\t"))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML nested arrays and inline tables round-trip" {
  let doc = @moonmark.toml_parse("arr = [[1, 2], [3]]\npt = { x = 1, y = 2 }\n").unwrap()
  match doc.get("arr") {
    Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 2)
    _ => assert_true(false)
  }
  match
    @moonmark.toml_to_json_text(
      "pt = { x = 1, y = 2 }\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(json) => {
      assert_true(json.contains("\"x\":1"))
      assert_true(json.contains("\"y\":2"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML duplicate keys and bad values are errors" {
  assert_true(boundary_regression_02_toml_err("a = 1\na = 2\n"))
  assert_true(boundary_regression_02_toml_err("a = 01\n"))
  assert_true(boundary_regression_02_toml_err("a = 1.\n"))
  assert_true(boundary_regression_02_toml_err("a = \"unclosed\n"))
  assert_true(boundary_regression_02_toml_err("a b = 1\n"))
  assert_true(boundary_regression_02_toml_err("a = 1979-13-01\n"))
  assert_true(boundary_regression_02_toml_err("[table\n"))
  assert_true(boundary_regression_02_toml_ok(""))
}

///|
test "boundary_regression_02  TOML 1.1 escapes and inline-table newlines" {
  let doc = @moonmark.toml_parse_11("s = \"\\e\\x41\"\n").unwrap()
  match doc.get("s") {
    Some(@moonmark.TomlValue::String(s)) => assert_true(s.contains("A"))
    _ => assert_true(false)
  }
  // Valid 1.1, invalid 1.0: newline inside an inline table.
  assert_true(boundary_regression_02_toml_err("a = { b = 1,\n}\n"))
  assert_true(boundary_regression_02_toml11_ok("a = { b = 1,\n}\n"))
  // Optional seconds in 1.1 times.
  assert_true(boundary_regression_02_toml11_ok("t = 07:32\n"))
}

///|
test "boundary_regression_02  TOML array of tables and dotted table headers" {
  let doc = @moonmark.toml_parse(
    "[[fruit]]\nname = \"apple\"\n\n[[fruit]]\nname = \"pear\"\n\n[a.b]\nc = 1\n",
  ).unwrap()
  match doc.get("fruit") {
    Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 2)
    _ => assert_true(false)
  }
  match doc.get("a") {
    Some(@moonmark.TomlValue::Table(t)) => assert_true(t.get("b") != None)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML comments and trailing commas in arrays" {
  let doc = @moonmark.toml_parse("# comment\narr = [1, # one\n 2, # two\n]\n").unwrap()
  match doc.get("arr") {
    Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 2)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  JSON to TOML conversion round-trips scalars" {
  match @moonmark.json_to_toml_text("{\"a\": 1, \"b\": \"x\", \"c\": true}") {
    Ok(toml) => {
      assert_true(toml.contains("a = 1"))
      assert_true(toml.contains("b = \"x\""))
      assert_true(toml.contains("c = true"))
      match @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10) {
        Ok(json) => assert_true(json.contains("\"a\":1"))
        Err(_) => assert_true(false)
      }
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_02  TOML encode of a document keeps keys and types" {
  let doc = @moonmark.toml_parse("title = \"T\"\ncount = 3\nflag = false\n").unwrap()
  // `toml_table_to_json` uses the TOML-spec JSON encoding:
  // each value is `{"type": ..., "value": ...}`.
  let json = @moonmark.toml_table_to_json(doc)
  assert_true(json.contains("\"title\""))
  assert_true(json.contains("\"value\":\"T\""))
  assert_true(json.contains("\"type\":\"integer\""))
  assert_true(json.contains("\"value\":\"false\""))
}

// ------------------------------------------------------------------
// JSON boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_02  JSON deep nesting and empty containers" {
  match
    @moonmark.json_parse("{\"a\": {\"b\": [1, [2, [3, null]]], \"c\": {}}}") {
    Ok(@moonmark.JsonValue::Object(m)) => assert_true(m.get("a") != None)
    _ => assert_true(false)
  }
  match @moonmark.json_parse("[[], {}, \"\", 0]") {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 4)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  JSON surrogate pair decodes to one character" {
  match @moonmark.json_parse("[\"\\uD834\\uDD1E\"]") {
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String(s)])) =>
      assert_eq(s, "𝄞")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  JSON numbers — minus zero, exponents, fractions" {
  match @moonmark.json_parse("[-0, 1e10, 0.5, -2.5e-2, 123456789]") {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 5)
    _ => assert_true(false)
  }
  assert_true(boundary_regression_02_json_err("[01]"))
  assert_true(boundary_regression_02_json_err("[1.]"))
  assert_true(boundary_regression_02_json_err("[.5]"))
  assert_true(boundary_regression_02_json_err("[+1]"))
  assert_true(boundary_regression_02_json_err("[NaN]"))
  assert_true(boundary_regression_02_json_err("[Infinity]"))
}

///|
test "boundary_regression_02  JSON rejects trailing content and single quotes" {
  assert_true(boundary_regression_02_json_err("{} {}"))
  assert_true(boundary_regression_02_json_err("{'a': 1}"))
  assert_true(boundary_regression_02_json_err("{\"a\": 1,}"))
  assert_true(boundary_regression_02_json_err("[1 2]"))
  assert_true(boundary_regression_02_json_err("{\"a\" 1}"))
  assert_true(boundary_regression_02_json_err(""))
  assert_true(boundary_regression_02_json_err("   "))
}

///|
test "boundary_regression_02  JSON duplicate keys keep the last value" {
  match @moonmark.json_parse("{\"a\": 1, \"a\": 2}") {
    Ok(@moonmark.JsonValue::Object(m)) =>
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::Int(2)))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_02  JSON serialize round-trips strings with escapes" {
  let value = @moonmark.json_parse(
    "{\"s\": \"a\\nb\\t\\\"q\\\"\\\\\", \"n\": null}",
  ).unwrap()
  let text = @moonmark.json_serialize(value)
  match @moonmark.json_parse(text) {
    Ok(v2) => assert_true(@moonmark.json_equal(value, v2))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_02  JSON equal treats Int 1 and Float 1.0 as equal" {
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::Int(1),
      @moonmark.JsonValue::Float(1.0),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::Int(1),
      @moonmark.JsonValue::Int(2),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::String("1"),
      @moonmark.JsonValue::Int(1),
    ),
  )
}

///|
test "boundary_regression_02  JSONTestSuite-style must-parse cases" {
  let good = [
    "[[] ]", "[\"\\u0000\"]", "{\"a\":\"b\",\"a\":\"b\"}", "[1e-2]", "[null]", "{\"\": \"\"}",
    "[true, false, null]", "[[[[[[[[[[1]]]]]]]]]]",
  ]
  for input in good {
    assert_true(boundary_regression_02_json_ok(input))
  }
}

///|
test "boundary_regression_02  JSONTestSuite-style must-fail cases" {
  let bad = [
    "[3[4]]", "[0e]", "[0e+]", "[1.0e+]", "[\"\": 1]", "[\"x\",,]", "{\"a\":}", "[\"a\",]",
    "{,}", "[\"\\uD800\"]", "[\"\\uZZZZ\"]", "{\"a\": 1 \"b\": 2}",
  ]
  for input in bad {
    assert_true(boundary_regression_02_json_err(input))
  }
}

///|
test "boundary_regression_02  JSON control character in string is rejected" {
  // A literal newline inside a JSON string is invalid.
  assert_true(boundary_regression_02_json_err("[\"a\nb\"]"))
  assert_true(boundary_regression_02_json_err("[\"a\tb\"]"))
}

// ------------------------------------------------------------------
// JSON Schema boundaries
// ------------------------------------------------------------------

///|
fn boundary_regression_02_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_02_schema_bad(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() > 0
    Err(_) => false
  }
}

///|
test "boundary_regression_02  schema type as array and integer vs float" {
  assert_true(
    boundary_regression_02_schema_ok(
      "1", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "\"x\"", "{\"type\": [\"integer\", \"boolean\"]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_ok("1.0", "{\"type\": \"integer\"}"),
  )
  assert_true(
    boundary_regression_02_schema_bad("1.5", "{\"type\": \"integer\"}"),
  )
  assert_true(boundary_regression_02_schema_ok("1.5", "{\"type\": \"number\"}"))
}

///|
test "boundary_regression_02  schema enum and const" {
  assert_true(
    boundary_regression_02_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
  assert_true(
    boundary_regression_02_schema_bad("\"c\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
  assert_true(boundary_regression_02_schema_ok("42", "{\"const\": 42}"))
  assert_true(boundary_regression_02_schema_bad("43", "{\"const\": 42}"))
  assert_true(boundary_regression_02_schema_ok("1.0", "{\"const\": 1}"))
}

///|
test "boundary_regression_02  schema numeric bounds exclusive and multipleOf" {
  assert_true(boundary_regression_02_schema_ok("5", "{\"minimum\": 5}"))
  assert_true(
    boundary_regression_02_schema_bad("5", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(
    boundary_regression_02_schema_ok("6", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(boundary_regression_02_schema_bad("10", "{\"maximum\": 9}"))
  assert_true(
    boundary_regression_02_schema_ok("9", "{\"exclusiveMaximum\": 10}"),
  )
  assert_true(boundary_regression_02_schema_ok("9", "{\"multipleOf\": 3}"))
  assert_true(boundary_regression_02_schema_bad("10", "{\"multipleOf\": 3}"))
}

///|
test "boundary_regression_02  schema string length and pattern" {
  assert_true(
    boundary_regression_02_schema_ok(
      "\"ab\"", "{\"minLength\": 2, \"maxLength\": 2}",
    ),
  )
  assert_true(boundary_regression_02_schema_bad("\"a\"", "{\"minLength\": 2}"))
  assert_true(
    boundary_regression_02_schema_bad("\"abc\"", "{\"maxLength\": 2}"),
  )
  assert_true(
    boundary_regression_02_schema_ok(
      "\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_02  schema required, properties, additionalProperties" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\"], " +
    "\"properties\": {\"name\": {\"type\": \"string\"}}, " +
    "\"additionalProperties\": false}"
  assert_true(boundary_regression_02_schema_ok("{\"name\": \"x\"}", schema))
  assert_true(boundary_regression_02_schema_bad("{}", schema))
  assert_true(
    boundary_regression_02_schema_bad("{\"name\": \"x\", \"extra\": 1}", schema),
  )
  assert_true(boundary_regression_02_schema_bad("{\"name\": 1}", schema))
}

///|
test "boundary_regression_02  schema allOf anyOf oneOf not" {
  assert_true(
    boundary_regression_02_schema_ok(
      "5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "0", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_ok(
      "\"a\"", "{\"anyOf\": [{\"type\": \"string\"}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"string\"}, {\"minimum\": 1}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "5", "{\"oneOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "\"x\"", "{\"not\": {\"type\": \"string\"}}",
    ),
  )
}

///|
test "boundary_regression_02  schema if then else" {
  let schema = "{\"if\": {\"properties\": {\"kind\": {\"const\": \"a\"}}, " +
    "\"required\": [\"kind\"]}, \"then\": {\"required\": [\"x\"]}, " +
    "\"else\": {\"required\": [\"y\"]}}"
  assert_true(
    boundary_regression_02_schema_ok("{\"kind\": \"a\", \"x\": 1}", schema),
  )
  assert_true(boundary_regression_02_schema_bad("{\"kind\": \"a\"}", schema))
  assert_true(
    boundary_regression_02_schema_ok("{\"kind\": \"b\", \"y\": 1}", schema),
  )
  assert_true(boundary_regression_02_schema_bad("{\"kind\": \"b\"}", schema))
}

///|
test "boundary_regression_02  schema items prefixItems contains uniqueItems" {
  assert_true(
    boundary_regression_02_schema_ok(
      "[1, \"a\"]", "{\"prefixItems\": [{\"type\": \"integer\"}, {\"type\": \"string\"}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "[\"a\", \"b\"]", "{\"prefixItems\": [{\"type\": \"integer\"}]}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_ok(
      "[1, 2]", "{\"minItems\": 2, \"maxItems\": 2}",
    ),
  )
  assert_true(boundary_regression_02_schema_bad("[1]", "{\"minItems\": 2}"))
  assert_true(
    boundary_regression_02_schema_ok("[1, 2]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    boundary_regression_02_schema_bad("[1, 1]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    boundary_regression_02_schema_ok(
      "[1, 2, 3]", "{\"contains\": {\"const\": 2}, \"minContains\": 1}",
    ),
  )
  assert_true(
    boundary_regression_02_schema_bad(
      "[1, 3]", "{\"contains\": {\"const\": 2}}",
    ),
  )
}

///|
test "boundary_regression_02  schema boolean schemas and $ref local" {
  assert_true(boundary_regression_02_schema_ok("1", "true"))
  assert_true(boundary_regression_02_schema_bad("1", "false"))
  let schema = "{\"$defs\": {\"pos\": {\"type\": \"integer\", \"minimum\": 0}}, " +
    "\"properties\": {\"n\": {\"$ref\": \"#/$defs/pos\"}}}"
  assert_true(boundary_regression_02_schema_ok("{\"n\": 3}", schema))
  assert_true(boundary_regression_02_schema_bad("{\"n\": -1}", schema))
}

///|
test "boundary_regression_02  schema dependentRequired and minProperties" {
  let schema = "{\"dependentRequired\": {\"a\": [\"b\"]}, " +
    "\"minProperties\": 1, \"maxProperties\": 2}"
  assert_true(boundary_regression_02_schema_ok("{\"a\": 1, \"b\": 2}", schema))
  assert_true(boundary_regression_02_schema_bad("{\"a\": 1}", schema))
  assert_true(boundary_regression_02_schema_bad("{}", schema))
  assert_true(
    boundary_regression_02_schema_bad("{\"a\": 1, \"b\": 2, \"c\": 3}", schema),
  )
}

///|
test "boundary_regression_02  schema malformed schema is an error not a panic" {
  match @moonmark.json_schema_validate_text("1", "{\"type\": 42}") {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
  // A non-array `required` is ignored (validates as Ok([])),
  // while a non-string `type` is a schema error — pin both.
  match @moonmark.json_schema_validate_text("1", "{\"required\": \"name\"}") {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  // Invalid document / schema JSON are Err, not Ok.
  assert_true(boundary_regression_02_schema_text_err("nope", "{}"))
  assert_true(boundary_regression_02_schema_text_err("{}", "nope"))
}

///|
test "boundary_regression_02  TOML config validated against a JSON Schema" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"], " +
    "\"properties\": {\"name\": {\"type\": \"string\"}, " +
    "\"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}}"
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\nport = 8080\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\nport = 0\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
}

// ------------------------------------------------------------------
// Cross-module regression pins
// ------------------------------------------------------------------

///|
test "boundary_regression_02  lint catches empty link, heading jump, unclosed fence" {
  let issues = @moonmark.lint("# H\n\n[empty]()\n\n### Jump\n\n```\ncode\n")
  let rules = []
  for issue in issues {
    rules.push(issue.rule)
  }
  assert_true(rules.contains("empty-link"))
  assert_true(rules.contains("heading-jump"))
  assert_true(rules.contains("unclosed-code-fence"))
  assert_true(
    @moonmark.lint("# Clean\n\nText [ok](https://example.com).\n").length() == 0,
  )
}

///|
test "boundary_regression_02  render_page and render_site produce full documents" {
  let page = @moonmark.render_page("# Title\n\nBody.\n", "Title")
  assert_true(page.contains("<title>Title</title>"))
  assert_true(page.contains("<h1>Title</h1>"))
  let files = @moonmark.render_site([
    @moonmark.SitePage::{ slug: "a", title: "A", markdown: "# A\n", },
  ])
  assert_eq(files.length(), 1)
  assert_eq(files[0].0, "a")
  assert_true(files[0].1.contains("<h1>A</h1>"))
}

///|
test "boundary_regression_02  version and spec version are pinned" {
  assert_eq(@moonmark.spec_version(), "0.31.2")
  assert_true(@moonmark.version().length() > 0)
}

///|
test "boundary_regression_02  front matter is extracted and stripped from rendering" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hello\n---\n\n# Hello\n",
  )
  assert_eq(fm.get("title"), Some("Hello"))
  assert_true(body.contains("# Hello"))
  assert_true(!body.contains("---"))
}

///|
test "boundary_regression_02  chat rendering sanitizes raw HTML" {
  let html = @moonmark.render_chat("Hi <script>alert(1)</script> **bold**\n")
  assert_true(!html.contains("<script>"))
  assert_true(html.contains("<strong>bold</strong>"))
}

///|
test "boundary_regression_02  slides split on horizontal rules" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[0].contains("One"))
  assert_true(slides[1].contains("Two"))
}
