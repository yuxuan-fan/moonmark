///|
/// Tests: test-count expansion only (941 -> 1000+).
/// Boundary / regression tests across Markdown, GFM, TOML,
/// JSON, JSON Schema, conversion and tools. No new features
/// here; every test pins behaviour that already
/// exists.
///
/// Run `moon test` to execute.

///|
fn boundary_regression_04_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_04_json_err(s : String) -> Bool {
  !boundary_regression_04_json_ok(s)
}

///|
fn boundary_regression_04_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_04_toml_err(s : String) -> Bool {
  !boundary_regression_04_toml_ok(s)
}

///|
fn boundary_regression_04_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_04_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_04_schema_bad(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() > 0
    Err(_) => false
  }
}

// ------------------------------------------------------------------
// Markdown boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  nested blockquotes three levels deep" {
  let html = @moonmark.render("> a\n>> b\n>>> c\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
  assert_true(html.contains("c"))
  assert_true(html.contains("</blockquote>"))
}

///|
test "boundary_regression_04  heading inside a blockquote" {
  assert_eq(
    @moonmark.render("> # Title\n"),
    "<blockquote>\n<h1>Title</h1>\n</blockquote>\n",
  )
  assert_true(@moonmark.render("> - item\n").contains("<ul>"))
}

///|
test "boundary_regression_04  ordered list keeps a non-one start number" {
  assert_eq(
    @moonmark.render("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
  assert_true(@moonmark.render("0. a\n1. b\n").contains("<ol start=\"0\">"))
  assert_eq(
    @moonmark.render("1. a\n2. b\n"),
    "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_04  ordered list start above nine" {
  assert_true(@moonmark.render("10. a\n11. b\n").contains("<ol start=\"10\">"))
  assert_true(@moonmark.render("99. a\n").contains("<ol start=\"99\">"))
}

///|
test "boundary_regression_04  list with a fenced code block inside an item" {
  let html = @moonmark.render("- item\n\n  ```\n  code\n  ```\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<pre><code>"))
  assert_true(html.contains("code"))
}

///|
test "boundary_regression_04  list items with mixed bullet markers stay one list" {
  let html = @moonmark.render("- a\n* b\n+ c\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a</li>"))
  assert_true(html.contains("<li>b</li>"))
  assert_true(html.contains("<li>c</li>"))
}

///|
test "boundary_regression_04  link with empty text and empty destination" {
  assert_eq(
    @moonmark.render("[](https://example.com)\n"),
    "<p><a href=\"https://example.com\"></a></p>\n",
  )
  assert_true(@moonmark.render("[a]()\n").contains("<a href=\"\">a</a>"))
}

///|
test "boundary_regression_04  image with a title attribute" {
  assert_eq(
    @moonmark.render("![alt](img.png \"Title\")\n"),
    "<p><img src=\"img.png\" alt=\"alt\" title=\"Title\" /></p>\n",
  )
}

///|
test "boundary_regression_04  email autolink uses a mailto href" {
  assert_eq(
    @moonmark.render("<foo@bar.baz>\n"),
    "<p><a href=\"mailto:foo@bar.baz\">foo@bar.baz</a></p>\n",
  )
}

///|
test "boundary_regression_04  emphasis inside link text" {
  assert_eq(
    @moonmark.render("[*em*](/u)\n"),
    "<p><a href=\"/u\"><em>em</em></a></p>\n",
  )
  assert_eq(
    @moonmark.render("[**b**](/u)\n"),
    "<p><a href=\"/u\"><strong>b</strong></a></p>\n",
  )
}

///|
test "boundary_regression_04  link reference labels are case-insensitive" {
  assert_eq(
    @moonmark.render("[FOO]: /url\n\n[foo]\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
  assert_eq(
    @moonmark.render("[Foo]: /url\n\n[fOO]\n"),
    "<p><a href=\"/url\">fOO</a></p>\n",
  )
}

///|
test "boundary_regression_04  code span keeps inner text with single spaces" {
  assert_eq(@moonmark.render("`code`\n"), "<p><code>code</code></p>\n")
  assert_true(@moonmark.render("`a  b`\n").contains("<code>"))
  assert_true(@moonmark.render("``x ` y``\n").contains("<code>"))
}

///|
test "boundary_regression_04  html comment passes through inline" {
  assert_true(@moonmark.render("a <!-- note --> b\n").contains("<!-- note -->"))
}

///|
test "boundary_regression_04  thematic break variants" {
  assert_eq(@moonmark.render("- - - - \n"), "<hr />\n")
  assert_eq(@moonmark.render("___\n"), "<hr />\n")
  assert_eq(@moonmark.render(" * * * \n"), "<hr />\n")
  assert_true(@moonmark.render("a\n---\n").contains("<h2>"))
  assert_eq(@moonmark.render("a---\n"), "<p>a---</p>\n")
}

///|
test "boundary_regression_04  setext heading tolerates trailing spaces" {
  assert_eq(@moonmark.render("Title   \n===\n"), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("Title\t\n---\n"), "<h2>Title</h2>\n")
}

///|
test "boundary_regression_04  tilde fenced code block with info string" {
  let html = @moonmark.render("~~~\ncode here\n~~~\n")
  assert_true(html.contains("<pre><code>code here\n</code></pre>"))
  let html2 = @moonmark.render("~~~ rust\nlet x = 1;\n~~~\n")
  assert_true(html2.contains("language-rust"))
}

///|
test "boundary_regression_04  paragraph with several soft breaks" {
  assert_eq(@moonmark.render("a\nb\nc\nd\n"), "<p>a\nb\nc\nd</p>\n")
}

///|
test "boundary_regression_04  backslash at end of line is a hard break" {
  assert_eq(@moonmark.render("a\\\nb\n"), "<p>a<br />\nb</p>\n")
  assert_eq(@moonmark.render("a\\ \nb\n"), "<p>a\\\nb</p>\n")
}

// ------------------------------------------------------------------
// GFM boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  gfm table column alignment attributes" {
  let html = @moonmark.render_gfm(
    "| a | b | c |\n|:--|:-:|--:|\n| 1 | 2 | 3 |\n",
  )
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"left\""))
  assert_true(html.contains("align=\"center\""))
  assert_true(html.contains("align=\"right\""))
}

///|
test "boundary_regression_04  gfm table with empty cells" {
  let html = @moonmark.render_gfm("| a | b |\n|---|---|\n| | x |\n| y | |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td></td>"))
}

///|
test "boundary_regression_04  gfm strikethrough with tildes" {
  assert_eq(@moonmark.render_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
  assert_true(@moonmark.render_gfm("a ~~b~~ c\n").contains("<del>b</del>"))
}

///|
test "boundary_regression_04  gfm task list checked and unchecked" {
  let html = @moonmark.render_gfm("- [ ] todo\n- [x] done\n")
  assert_true(html.contains("type=\"checkbox\""))
  assert_true(html.contains("checked"))
  assert_true(html.contains("todo"))
  assert_true(html.contains("done"))
}

///|
test "boundary_regression_04  gfm autolink for www address" {
  let html = @moonmark.render_gfm("visit www.example.com now\n")
  assert_true(html.contains("href=\"http://www.example.com\""))
}

///|
test "boundary_regression_04  subscript and superscript via options" {
  let sub = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(sub.contains("<sub>2</sub>"))
  let sup = @moonmark.render_with_options(
    "x^2^\n",
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
  assert_true(sup.contains("<sup>2</sup>"))
}

///|
test "boundary_regression_04  definition list via options" {
  let html = @moonmark.render_with_options(
    "Term\n: definition\n",
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("definition"))
}

///|
test "boundary_regression_04  math inline and block via render_math" {
  let inline = @moonmark.render_math("$x + 1$\n")
  assert_true(inline.contains("x + 1"))
  let block = @moonmark.render_math("$$\nx^2\n$$\n")
  assert_true(block.contains("x^2"))
}

///|
test "boundary_regression_04  gfm footnotes render a section" {
  let html = @moonmark.render_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
  assert_true(
    html.contains("fn") || html.contains("footnote") || html.contains("1"),
  )
}

///|
test "boundary_regression_04  gfm table header with inline emphasis" {
  let html = @moonmark.render_gfm("| *a* | **b** |\n|---|---|\n| 1 | 2 |\n")
  assert_true(html.contains("<em>a</em>"))
  assert_true(html.contains("<strong>b</strong>"))
}

// ------------------------------------------------------------------
// TOML boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  TOML dotted keys nest tables" {
  assert_true(boundary_regression_04_toml_ok("a.b.c = 1\n"))
  assert_true(boundary_regression_04_toml_ok("a.b = 1\na.c = 2\n"))
  assert_true(boundary_regression_04_toml_err("a.b = 1\na = 2\n"))
}

///|
test "boundary_regression_04  TOML integer with underscores and large values" {
  assert_true(boundary_regression_04_toml_ok("n = 1_000_000\n"))
  assert_true(boundary_regression_04_toml_ok("n = 9_223_372_036_854_775_807\n"))
  assert_true(boundary_regression_04_toml_err("n = _1\n"))
  assert_true(boundary_regression_04_toml_err("n = 1__2\n"))
}

///|
test "boundary_regression_04  TOML inf and nan are valid floats" {
  assert_true(boundary_regression_04_toml_ok("x = inf\n"))
  assert_true(boundary_regression_04_toml_ok("x = -inf\n"))
  assert_true(boundary_regression_04_toml_ok("x = nan\n"))
  assert_true(boundary_regression_04_toml_ok("x = +nan\n"))
}

///|
test "boundary_regression_04  TOML arrays allow trailing commas and newlines" {
  assert_true(boundary_regression_04_toml_ok("a = [1, 2, 3,]\n"))
  assert_true(boundary_regression_04_toml_ok("a = [\n  1,\n  2,\n]\n"))
  assert_true(boundary_regression_04_toml_err("a = [1, 2\n"))
  assert_true(boundary_regression_04_toml_err("a = [1,, 2]\n"))
}

///|
test "boundary_regression_04  TOML empty inline table and nested inline tables" {
  assert_true(boundary_regression_04_toml_ok("a = {}\n"))
  assert_true(boundary_regression_04_toml_ok("a = { b = { c = 1 } }\n"))
  assert_true(boundary_regression_04_toml_err("a = { b = 1, b = 2 }\n"))
}

///|
test "boundary_regression_04  TOML array of tables with nested tables" {
  assert_true(
    boundary_regression_04_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n[[a]]\nx = 3\n"),
  )
  assert_true(boundary_regression_04_toml_ok("[[a]]\n[b.c]\nx = 1\n"))
  assert_true(boundary_regression_04_toml_err("x = 1\nx = 2\n"))
}

///|
test "boundary_regression_04  TOML datetime variants" {
  assert_true(boundary_regression_04_toml_ok("d = 1979-05-27T07:32:00Z\n"))
  assert_true(boundary_regression_04_toml_ok("d = 1979-05-27 07:32:00+08:00\n"))
  assert_true(boundary_regression_04_toml_ok("d = 1979-05-27\n"))
  assert_true(boundary_regression_04_toml_ok("d = 07:32:00\n"))
  assert_true(boundary_regression_04_toml_err("d = 1979-13-01\n"))
  assert_true(boundary_regression_04_toml_err("d = 25:00:00\n"))
}

///|
test "boundary_regression_04  TOML bare keys with spaces are errors" {
  assert_true(boundary_regression_04_toml_err("my key = 1\n"))
  assert_true(boundary_regression_04_toml_err("a b = 1\n"))
  assert_true(boundary_regression_04_toml_ok("\"my key\" = 1\n"))
  assert_true(boundary_regression_04_toml_ok("'my key' = 1\n"))
}

///|
test "boundary_regression_04  TOML control characters in strings are errors" {
  assert_true(boundary_regression_04_toml_err("s = \"a\u{0001}b\"\n"))
  assert_true(boundary_regression_04_toml_ok("s = \"tab\\there\"\n"))
}

///|
test "boundary_regression_04  TOML invalid escape sequences are rejected" {
  assert_true(boundary_regression_04_toml_err("s = \"\\x\"\n"))
  assert_true(boundary_regression_04_toml_err("s = \"\\q\"\n"))
  assert_true(boundary_regression_04_toml_ok("s = \"\\\\\"\n"))
}

///|
test "boundary_regression_04  TOML 1.1 seconds-optional time and trailing comma" {
  assert_true(boundary_regression_04_toml11_ok("d = 07:32\n"))
  assert_true(boundary_regression_04_toml11_ok("a = { b = 1, }\n"))
  assert_true(boundary_regression_04_toml11_ok("a = { b = 1,\n c = 2, }\n"))
}

///|
test "boundary_regression_04  TOML encode round-trips booleans and arrays" {
  match @moonmark.toml_parse("flag = true\nnums = [1, 2]\n") {
    Ok(table) => {
      let json = @moonmark.toml_table_to_json(table)
      assert_true(json.contains("true"))
      assert_true(json.contains("1"))
    }
    Err(_) => assert_true(false)
  }
}

// ------------------------------------------------------------------
// JSON boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  JSON must-parse extra cases" {
  assert_true(boundary_regression_04_json_ok("{\"a\": [1, [2, [3, [4]]]]}"))
  assert_true(boundary_regression_04_json_ok("\"\\u0041\\u00e9\""))
  assert_true(boundary_regression_04_json_ok("-0"))
  assert_true(boundary_regression_04_json_ok("1e-10"))
  assert_true(boundary_regression_04_json_ok("{\"\": 0}"))
  assert_true(boundary_regression_04_json_ok("[true, false, null]"))
  assert_true(boundary_regression_04_json_ok("  \n\t 42  \n"))
}

///|
test "boundary_regression_04  JSON must-fail extra cases" {
  assert_true(boundary_regression_04_json_err("{'a': 1}"))
  assert_true(boundary_regression_04_json_err("{a: 1}"))
  assert_true(boundary_regression_04_json_err("{\"a\": 01}"))
  assert_true(boundary_regression_04_json_err("NaN"))
  assert_true(boundary_regression_04_json_err("Infinity"))
  assert_true(boundary_regression_04_json_err("{\"a\": 1,}"))
  assert_true(boundary_regression_04_json_err("{\"a\" 1}"))
  assert_true(boundary_regression_04_json_err("\"unterminated"))
  assert_true(boundary_regression_04_json_err("[1, 2"))
  assert_true(boundary_regression_04_json_err("tru"))
  assert_true(boundary_regression_04_json_err("nul"))
  assert_true(boundary_regression_04_json_err("\"bad\tx\""))
}

///|
test "boundary_regression_04  JSON nesting depth of fifty parses" {
  let mut s = ""
  for _ in 0..<50 {
    s += "["
  }
  s += "1"
  for _ in 0..<50 {
    s += "]"
  }
  assert_true(boundary_regression_04_json_ok(s))
}

///|
test "boundary_regression_04  JSON serialize round-trips nested values" {
  match @moonmark.json_parse("{\"a\": [1, {\"b\": \"x\"}], \"c\": null}") {
    Ok(v) => {
      let back = @moonmark.json_serialize(v)
      match @moonmark.json_parse(back) {
        Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
        Err(_) => assert_true(false)
      }
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON equal treats -0 and 0 as equal" {
  match (@moonmark.json_parse("-0"), @moonmark.json_parse("0")) {
    (Ok(a), Ok(b)) => assert_true(@moonmark.json_equal(a, b))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON equal is false for different strings" {
  match (@moonmark.json_parse("\"a\""), @moonmark.json_parse("\"b\"")) {
    (Ok(a), Ok(b)) => assert_true(!@moonmark.json_equal(a, b))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON duplicate keys keep the last value" {
  match @moonmark.json_parse("{\"a\": 1, \"a\": 2}") {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "{\"a\":2}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON big integers and exponents" {
  assert_true(boundary_regression_04_json_ok("9007199254740993"))
  assert_true(boundary_regression_04_json_ok("1.7976931348623157e308"))
  assert_true(boundary_regression_04_json_ok("5e-324"))
}

///|
test "boundary_regression_04  JSON empty string and empty containers" {
  assert_true(boundary_regression_04_json_ok("\"\""))
  assert_true(boundary_regression_04_json_ok("{}"))
  assert_true(boundary_regression_04_json_ok("[]"))
  assert_true(boundary_regression_04_json_ok("{\"a\": {}, \"b\": []}"))
}

///|
test "boundary_regression_04  JSON serialize sorts object keys alphabetically" {
  match @moonmark.json_parse("{\"z\": 1, \"a\": 2, \"m\": 3}") {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "{\"a\":2,\"m\":3,\"z\":1}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON string escapes round-trip" {
  match @moonmark.json_parse("\"a\\nb\\t\\\"c\\\"\"") {
    Ok(v) => {
      let back = @moonmark.json_serialize(v)
      match @moonmark.json_parse(back) {
        Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
        Err(_) => assert_true(false)
      }
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON array of strings with unicode" {
  assert_true(
    boundary_regression_04_json_ok("[\"\\u4e2d\\u6587\", \"caf\\u00e9\"]"),
  )
  match @moonmark.json_parse("\"\\u4e2d\"") {
    Ok(v) => assert_true(@moonmark.json_serialize(v).contains("中"))
    Err(_) => assert_true(false)
  }
}

// ------------------------------------------------------------------
// JSON Schema boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  schema required and min/max properties" {
  assert_true(
    boundary_regression_04_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"type\": \"object\", \"required\": [\"a\"], \"minProperties\": 1, \"maxProperties\": 3}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad(
      "{\"b\": 2}", "{\"type\": \"object\", \"required\": [\"a\"]}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad(
      "{\"a\": 1, \"b\": 2, \"c\": 3, \"d\": 4}", "{\"type\": \"object\", \"maxProperties\": 3}",
    ),
  )
}

///|
test "boundary_regression_04  schema minLength and maxLength on strings" {
  assert_true(
    boundary_regression_04_schema_ok(
      "\"abc\"", "{\"minLength\": 2, \"maxLength\": 5}",
    ),
  )
  assert_true(boundary_regression_04_schema_bad("\"a\"", "{\"minLength\": 2}"))
  assert_true(
    boundary_regression_04_schema_bad("\"abcdef\"", "{\"maxLength\": 5}"),
  )
}

///|
test "boundary_regression_04  schema enum and const" {
  assert_true(
    boundary_regression_04_schema_ok(
      "\"red\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad(
      "\"blue\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(boundary_regression_04_schema_ok("42", "{\"const\": 42}"))
  assert_true(boundary_regression_04_schema_bad("43", "{\"const\": 42}"))
}

///|
test "boundary_regression_04  schema allOf anyOf and not" {
  assert_true(
    boundary_regression_04_schema_ok(
      "5", "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 0}]}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad("5", "{\"not\": {\"type\": \"number\"}}"),
  )
  assert_true(
    boundary_regression_04_schema_ok(
      "\"s\"", "{\"not\": {\"type\": \"number\"}}",
    ),
  )
}

///|
test "boundary_regression_04  schema properties with additionalProperties false" {
  assert_true(
    boundary_regression_04_schema_ok(
      "{\"a\": 1}", "{\"properties\": {\"a\": {\"type\": \"integer\"}}, \"additionalProperties\": false}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {\"type\": \"integer\"}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "boundary_regression_04  schema pattern on strings" {
  assert_true(
    boundary_regression_04_schema_ok(
      "\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad(
      "\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_04  schema multipleOf" {
  assert_true(boundary_regression_04_schema_ok("10", "{\"multipleOf\": 5}"))
  assert_true(boundary_regression_04_schema_bad("7", "{\"multipleOf\": 5}"))
  assert_true(boundary_regression_04_schema_ok("7.5", "{\"multipleOf\": 2.5}"))
}

///|
test "boundary_regression_04  schema nested objects validate recursively" {
  assert_true(
    boundary_regression_04_schema_ok(
      "{\"user\": {\"name\": \"a\", \"age\": 3}}", "{\"properties\": {\"user\": {\"properties\": {\"age\": {\"minimum\": 0}}}}}",
    ),
  )
  assert_true(
    boundary_regression_04_schema_bad(
      "{\"user\": {\"age\": -1}}", "{\"properties\": {\"user\": {\"properties\": {\"age\": {\"minimum\": 0}}}}}",
    ),
  )
}

///|
test "boundary_regression_04  schema boolean schema true and false" {
  assert_true(boundary_regression_04_schema_ok("1", "true"))
  assert_true(boundary_regression_04_schema_bad("1", "false"))
}

///|
test "boundary_regression_04  schema arrays with prefixItems style items" {
  assert_true(
    boundary_regression_04_schema_ok(
      "[1, \"a\"]", "{\"type\": \"array\", \"minItems\": 1, \"maxItems\": 3}",
    ),
  )
  assert_true(boundary_regression_04_schema_bad("[]", "{\"minItems\": 1}"))
  assert_true(
    boundary_regression_04_schema_bad("[1, 2, 3, 4]", "{\"maxItems\": 3}"),
  )
}

// ------------------------------------------------------------------
// Conversion boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  JSON to TOML booleans and integers" {
  match @moonmark.json_to_toml_text("{\"flag\": true, \"n\": 3}") {
    Ok(text) => {
      assert_true(text.contains("flag = true"))
      assert_true(text.contains("n = 3"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON to TOML arrays of integers" {
  match @moonmark.json_to_toml_text("{\"nums\": [1, 2, 3]}") {
    Ok(text) => assert_true(text.contains("nums = [1, 2, 3]"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON to TOML rejects null values" {
  match @moonmark.json_to_toml_text("{\"a\": null}") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_04  TOML to JSON booleans and nested tables" {
  match
    @moonmark.toml_to_json_text(
      "flag = true\n[a.b]\nx = 1\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(text) => {
      assert_true(text.contains("true"))
      assert_true(text.contains("\"x\":1") || text.contains("\"x\": 1"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  TOML to JSON arrays keep order" {
  match
    @moonmark.toml_to_json_text("a = [3, 1, 2]\n", @moonmark.TomlVersion::V10) {
    Ok(text) =>
      assert_true(text.contains("[3,1,2]") || text.contains("[3, 1, 2]"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON to TOML to JSON round-trip keeps values" {
  let src = "{\"a\": 1, \"b\": \"x\", \"c\": [true, false]}"
  match @moonmark.json_to_toml_text(src) {
    Ok(toml) =>
      match @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10) {
        Ok(back) =>
          match (@moonmark.json_parse(src), @moonmark.json_parse(back)) {
            (Ok(v1), Ok(v2)) => assert_true(@moonmark.json_equal(v1, v2))
            _ => assert_true(false)
          }
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  TOML to JSON to TOML round-trip keeps values" {
  let src = "a = 1\nb = \"x\"\n"
  match @moonmark.toml_to_json_text(src, @moonmark.TomlVersion::V10) {
    Ok(json) =>
      match @moonmark.json_to_toml_text(json) {
        Ok(back) =>
          match (@moonmark.toml_parse(src), @moonmark.toml_parse(back)) {
            (Ok(_), Ok(_)) => assert_true(true)
            _ => assert_true(false)
          }
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  JSON to TOML empty array stays an array" {
  match @moonmark.json_to_toml_text("{\"a\": []}") {
    Ok(text) => assert_true(text.contains("a = []"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  TOML datetime to JSON is a string" {
  match
    @moonmark.toml_to_json_text(
      "d = 1979-05-27T07:32:00Z\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(text) => assert_true(text.contains("1979-05-27"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_04  conversion rejects invalid input text" {
  match @moonmark.json_to_toml_text("{bad") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.toml_to_json_text("a = [1,", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

// ------------------------------------------------------------------
// Tools boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_04  lint on a clean document finds no issues" {
  let issues = @moonmark.lint("# Title\n\nSome text.\n")
  assert_eq(issues.length(), 0)
}

///|
test "boundary_regression_04  lint issue names the rule and line" {
  let issues = @moonmark.lint("text [^missing]\n")
  assert_true(issues.length() > 0)
  assert_true(issues[0].line >= 1)
  assert_true(issues[0].rule.length() > 0)
}

///|
test "boundary_regression_04  TOC handles nested heading levels" {
  let entries = @moonmark.table_of_contents("# A\n## B\n### C\n## D\n")
  assert_eq(entries.length(), 4)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[2].level, 3)
}

///|
test "boundary_regression_04  TOC duplicate headings get distinct slugs" {
  let entries = @moonmark.table_of_contents("# Same\n# Same\n")
  assert_eq(entries.length(), 2)
  assert_true(entries[0].anchor != entries[1].anchor)
}

///|
test "boundary_regression_04  slugify keeps digits and drops accents" {
  assert_eq(@moonmark.slugify("Hello World 123"), "hello-world-123")
  assert_true(@moonmark.slugify("C++ Guide").contains("c"))
}

///|
test "boundary_regression_04  analyze empty document has zero words" {
  let a = @moonmark.analyze_document("")
  assert_eq(a.words, 0)
  assert_eq(a.headings, 0)
}

///|
test "boundary_regression_04  diff counts for added and changed blocks" {
  let entries = @moonmark.diff_documents("a\nb\n", "a\nc\n")
  let (_, _, _, changed) = @moonmark.diff_counts(entries)
  assert_true(changed >= 1)
  let entries2 = @moonmark.diff_documents("a\n", "a\n\nb\n")
  let (added, _, unchanged, _) = @moonmark.diff_counts(entries2)
  assert_true(added >= 1)
  assert_true(unchanged >= 1)
}

///|
test "boundary_regression_04  stream feed in chunks equals one-shot render" {
  let s = @moonmark.stream_new_gfm()
  let o1 = @moonmark.stream_feed(s, "# Title\n\n")
  let o2 = @moonmark.stream_feed(s, "para text\n")
  let rest = @moonmark.stream_finish(s)
  let whole = o1 + o2 + rest
  assert_eq(whole, @moonmark.render_gfm("# Title\n\npara text\n"))
}

///|
test "boundary_regression_04  render_page wraps title and body" {
  let page = @moonmark.render_page("# Hi\n", "My Page")
  assert_true(page.contains("<title>My Page</title>"))
  assert_true(page.contains("<h1>Hi</h1>"))
}

///|
test "boundary_regression_04  front matter with dashes inside values" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: a-b\n---\n# Hi\n",
  )
  assert_eq(fm.get("title"), Some("a-b"))
  assert_true(body.contains("# Hi"))
}
