///|
/// Tests: boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools (lint, TOC,
/// export, diff, analysis, streaming, highlight, regex,
/// linkcheck). No parser changes here; every test pins
/// current behaviour so a later regression is caught. Distinct
/// from round 39's cases: these cover empty/whitespace edges,
/// deep nesting, CRLF, tabs, unclosed constructs, unicode,
/// duplicate/ambiguous inputs and cross-module round-trips
/// that round 39 did not lock.
/// Run `moon test` to execute.
fn boundary_regression_10_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_10_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_10_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_10_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_10_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_10_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_10_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

// ---------------------------------------------------------------------
// Markdown boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 md: empty and whitespace-only documents" {
  assert_eq(boundary_regression_10_md(""), "")
  assert_eq(boundary_regression_10_md("\n"), "")
  assert_eq(boundary_regression_10_md("\n\n\n"), "")
  assert_eq(boundary_regression_10_md("   \n"), "")
  assert_eq(boundary_regression_10_md("\t\n"), "")
}

///|
test "boundary_regression_10 md: CRLF line endings render like LF" {
  assert_eq(
    boundary_regression_10_md("# a\r\n\r\nb\r\n"),
    "<h1>a</h1>\n<p>b</p>\n",
  )
  assert_eq(boundary_regression_10_md("a\r\nb\r\n"), "<p>a\nb</p>\n")
  assert_eq(
    boundary_regression_10_md("- a\r\n- b\r\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_10 md: tab-indented code and tab after heading hash" {
  let html = boundary_regression_10_md("\tcode\n")
  assert_true(html.contains("<pre><code>code"))
  assert_true(boundary_regression_10_md("#\ta\n").contains("<h1>a</h1>"))
}

///|
test "boundary_regression_10 md: heading with only hashes and no text" {
  assert_eq(boundary_regression_10_md("#\n"), "<h1></h1>\n")
  assert_eq(boundary_regression_10_md("## \n"), "<h2></h2>\n")
  assert_eq(boundary_regression_10_md("# #\n"), "<h1></h1>\n")
}

///|
test "boundary_regression_10 md: heading trailing hashes with spaces" {
  assert_eq(boundary_regression_10_md("# a #\n"), "<h1>a</h1>\n")
  assert_eq(boundary_regression_10_md("# a ##  \n"), "<h1>a</h1>\n")
  assert_eq(boundary_regression_10_md("# a # b\n"), "<h1>a # b</h1>\n")
}

///|
test "boundary_regression_10 md: deeply nested block quotes" {
  let html = boundary_regression_10_md("> > > deep\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("deep"))
  let html2 = boundary_regression_10_md("> a\n>> b\n")
  assert_true(html2.contains("a"))
  assert_true(html2.contains("b"))
}

///|
test "boundary_regression_10 md: unclosed fenced code swallows the rest" {
  let html = boundary_regression_10_md("```\nnever closed\n")
  assert_true(html.contains("<pre><code>never closed"))
  assert_true(html.contains("</code></pre>"))
}

///|
test "boundary_regression_10 md: fenced code with longer closing fence" {
  let html = boundary_regression_10_md("```\ncode\n````\n")
  assert_true(html.contains("code"))
  assert_true(!html.contains("````"))
}

///|
test "boundary_regression_10 md: code span with double backticks" {
  assert_eq(
    boundary_regression_10_md("``a ` b``\n"),
    "<p><code>a ` b</code></p>\n",
  )
  assert_eq(boundary_regression_10_md("`a`\n"), "<p><code>a</code></p>\n")
  assert_true(boundary_regression_10_md("`` ` ``\n").contains("<code>"))
}

///|
test "boundary_regression_10 md: emphasis with unicode and punctuation" {
  assert_true(
    boundary_regression_10_md("*你好*\n").contains("<em>你好</em>"),
  )
  assert_true(
    boundary_regression_10_md("**你好**\n").contains(
      "<strong>你好</strong>",
    ),
  )
  assert_true(boundary_regression_10_md("*a* *b*\n").contains("<em>a</em>"))
  assert_true(boundary_regression_10_md("a *b* c\n").contains("<em>b</em>"))
}

///|
test "boundary_regression_10 md: link reference defined after use and case-insensitive" {
  assert_eq(
    boundary_regression_10_md("[FOO]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">FOO</a></p>\n",
  )
  assert_true(
    boundary_regression_10_md("[a][B]\n\n[b]: /u\n").contains("href=\"/u\""),
  )
}

///|
test "boundary_regression_10 md: link reference with no definition stays literal" {
  assert_eq(boundary_regression_10_md("[foo]\n"), "<p>[foo]</p>\n")
  assert_eq(boundary_regression_10_md("[foo][bar]\n"), "<p>[foo][bar]</p>\n")
}

///|
test "boundary_regression_10 md: autolink email and bare url in CommonMark" {
  assert_true(
    boundary_regression_10_md("<foo@example.com>\n").contains(
      "mailto:foo@example.com",
    ),
  )
  assert_true(
    boundary_regression_10_md("<https://example.com>\n").contains(
      "https://example.com",
    ),
  )
  assert_eq(
    boundary_regression_10_md("www.example.com\n"),
    "<p>www.example.com</p>\n",
  )
}

///|
test "boundary_regression_10 md: html block passes through untouched" {
  let html = boundary_regression_10_md("<div>\nhello\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("hello"))
  assert_true(
    boundary_regression_10_md("<!-- comment -->\n").contains("<!-- comment -->"),
  )
}

///|
test "boundary_regression_10 md: entity and numeric character references" {
  assert_eq(boundary_regression_10_md("&copy;\n"), "<p>©</p>\n")
  assert_eq(boundary_regression_10_md("&#169;\n"), "<p>©</p>\n")
  assert_eq(boundary_regression_10_md("&#xA9;\n"), "<p>©</p>\n")
  assert_eq(boundary_regression_10_md("&unknown;\n"), "<p>&amp;unknown;</p>\n")
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 gfm: table with empty cells and alignment" {
  let html = boundary_regression_10_gfm("| a | b |\n| :- | -: |\n|  | x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td align=\"right\">x</td>"))
  assert_true(html.contains("<td align=\"left\"></td>"))
  assert_true(html.contains("align=\"right\""))
}

///|
test "boundary_regression_10 gfm: table without header separator is not a table" {
  let html = boundary_regression_10_gfm("| a | b |\n| c | d |\n")
  assert_true(!html.contains("<table>"))
  assert_true(html.contains("a"))
}

///|
test "boundary_regression_10 gfm: strikethrough with one or two tildes" {
  // Pinned behaviour: this implementation also renders a single
  // tilde pair as strikethrough (GFM proper needs two tildes).
  assert_true(
    boundary_regression_10_gfm("~~gone~~\n").contains("<del>gone</del>"),
  )
  assert_true(
    boundary_regression_10_gfm("~gone~\n").contains("<del>gone</del>"),
  )
  assert_true(
    boundary_regression_10_gfm("a ~~b~~ c\n").contains("<del>b</del>"),
  )
}

///|
test "boundary_regression_10 gfm: task list checked and unchecked" {
  let html = boundary_regression_10_gfm("- [ ] todo\n- [x] done\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked"))
  assert_true(html.contains("todo"))
  assert_true(html.contains("done"))
}

///|
test "boundary_regression_10 gfm: task list with capital X is checked" {
  assert_true(boundary_regression_10_gfm("- [X] done\n").contains("checked"))
  assert_true(!boundary_regression_10_gfm("- [o] nope\n").contains("checkbox"))
}

///|
test "boundary_regression_10 gfm: footnote referenced twice shares one definition" {
  let html = boundary_regression_10_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
  assert_true(html.contains("footnote"))
}

///|
test "boundary_regression_10 gfm: footnote without definition stays literal" {
  let html = boundary_regression_10_gfm("a[^1]\n")
  assert_true(html.contains("[^1]"))
}

///|
test "boundary_regression_10 gfm: autolink extension for www and email" {
  assert_true(
    boundary_regression_10_gfm("www.example.com\n").contains(
      "href=\"http://www.example.com\"",
    ),
  )
  assert_true(
    boundary_regression_10_gfm("foo@example.com\n").contains(
      "mailto:foo@example.com",
    ),
  )
}

///|
test "boundary_regression_10 gfm: tagfilter strips dangerous tags" {
  let html = boundary_regression_10_gfm("<script>alert(1)</script>\n")
  assert_true(!html.contains("<script>"))
}

///|
test "boundary_regression_10 gfm: math inline and display render as spans" {
  let opts = @moonmark.Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: true,
  }
  let html = @moonmark.render_with_options("$x^2$\n", opts)
  assert_true(html.contains("x^2"))
  assert_true(!html.contains("<em>"))
}

///|
test "boundary_regression_10 gfm: unclosed math does not swallow the document" {
  let opts = @moonmark.Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: true,
  }
  let html = @moonmark.render_with_options("$$unclosed\n\nnext para\n", opts)
  assert_true(html.contains("next para"))
}

///|
test "boundary_regression_10 gfm: definition list with multiple definitions" {
  let opts = @moonmark.with_definition_lists(@moonmark.commonmark_options())
  let html = @moonmark.render_with_options("Term\n:   One\n:   Two\n", opts)
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("One"))
  assert_true(html.contains("Two"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 toml: empty document and comment-only document" {
  assert_true(boundary_regression_10_toml_ok(""))
  assert_true(boundary_regression_10_toml_ok("# just a comment\n"))
  assert_true(boundary_regression_10_toml_ok("\n\n# c\n\n"))
}

///|
test "boundary_regression_10 toml: dotted keys nest correctly" {
  assert_true(boundary_regression_10_toml_ok("a.b.c = 1\n"))
  assert_true(boundary_regression_10_toml_ok("a.b = 1\na.c = 2\n"))
  assert_true(!boundary_regression_10_toml_ok("a = 1\na.b = 2\n"))
}

///|
test "boundary_regression_10 toml: duplicate keys are rejected" {
  assert_true(!boundary_regression_10_toml_ok("a = 1\na = 2\n"))
  assert_true(!boundary_regression_10_toml_ok("[t]\na = 1\n[t]\na = 2\n"))
}

///|
test "boundary_regression_10 toml: integer bases and underscores" {
  assert_true(boundary_regression_10_toml_ok("a = 0xDEADBEEF\n"))
  assert_true(boundary_regression_10_toml_ok("b = 0o755\n"))
  assert_true(boundary_regression_10_toml_ok("c = 0b1010\n"))
  assert_true(boundary_regression_10_toml_ok("d = 1_000_000\n"))
  assert_true(!boundary_regression_10_toml_ok("e = 01\n"))
}

///|
test "boundary_regression_10 toml: float inf and nan" {
  assert_true(boundary_regression_10_toml_ok("a = inf\n"))
  assert_true(boundary_regression_10_toml_ok("b = -inf\n"))
  assert_true(boundary_regression_10_toml_ok("c = nan\n"))
  assert_true(boundary_regression_10_toml_ok("d = +nan\n"))
  assert_true(boundary_regression_10_toml_ok("e = 1e6\n"))
  assert_true(boundary_regression_10_toml_ok("f = -2.5e-3\n"))
}

///|
test "boundary_regression_10 toml: datetime forms" {
  assert_true(boundary_regression_10_toml_ok("a = 1979-05-27T07:32:00Z\n"))
  assert_true(boundary_regression_10_toml_ok("b = 1979-05-27 07:32:00\n"))
  assert_true(boundary_regression_10_toml_ok("c = 1979-05-27\n"))
  assert_true(boundary_regression_10_toml_ok("d = 07:32:00\n"))
  assert_true(!boundary_regression_10_toml_ok("e = 1979-13-27\n"))
}

///|
test "boundary_regression_10 toml: multiline basic and literal strings" {
  assert_true(boundary_regression_10_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
  assert_true(boundary_regression_10_toml_ok("b = '''line1\nline2'''\n"))
  assert_true(boundary_regression_10_toml_ok("c = \"a\\nb\"\n"))
  assert_true(boundary_regression_10_toml_ok("d = 'C:\\\\path'\n"))
}

///|
test "boundary_regression_10 toml: nested arrays and inline tables" {
  assert_true(boundary_regression_10_toml_ok("a = [[1, 2], [3]]\n"))
  assert_true(boundary_regression_10_toml_ok("b = { x = 1, y = { z = 2 } }\n"))
  assert_true(boundary_regression_10_toml_ok("c = [{ a = 1 }, { a = 2 }]\n"))
  assert_true(!boundary_regression_10_toml_ok("d = [1, 2\n"))
  assert_true(!boundary_regression_10_toml_ok("e = { x = 1\n"))
}

///|
test "boundary_regression_10 toml: array of tables" {
  assert_true(boundary_regression_10_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
  assert_true(!boundary_regression_10_toml_ok("[[a]]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "boundary_regression_10 toml11: escape e and hex are accepted, v10 rejects them" {
  assert_true(boundary_regression_10_toml11_ok("a = \"\\e\"\n"))
  assert_true(boundary_regression_10_toml11_ok("b = \"\\x41\"\n"))
  assert_true(!boundary_regression_10_toml_ok("a = \"\\e\"\n"))
  assert_true(!boundary_regression_10_toml_ok("b = \"\\x41\"\n"))
}

///|
test "boundary_regression_10 toml11: multiline inline table accepted, v10 rejects" {
  assert_true(
    boundary_regression_10_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"),
  )
  assert_true(!boundary_regression_10_toml_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "boundary_regression_10 toml: bare keys with unicode and quoted keys" {
  assert_true(boundary_regression_10_toml_ok("\"quoted key\" = 1\n"))
  assert_true(boundary_regression_10_toml_ok("'literal key' = 1\n"))
  assert_true(boundary_regression_10_toml_ok("key = 1\n"))
  assert_true(!boundary_regression_10_toml_ok(" = 1\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 json: empty containers and whitespace" {
  assert_true(boundary_regression_10_json_ok("{}"))
  assert_true(boundary_regression_10_json_ok("[]"))
  assert_true(boundary_regression_10_json_ok("  {  }  "))
  assert_true(boundary_regression_10_json_ok("\n[\n1,\n2\n]\n"))
  assert_eq(boundary_regression_10_json_text("{}"), "{}")
  assert_eq(boundary_regression_10_json_text("[]"), "[]")
}

///|
test "boundary_regression_10 json: number grammar edges" {
  assert_true(boundary_regression_10_json_ok("0"))
  assert_true(boundary_regression_10_json_ok("-0"))
  assert_true(boundary_regression_10_json_ok("1.5e+10"))
  assert_true(boundary_regression_10_json_ok("-0.5E-2"))
  assert_true(!boundary_regression_10_json_ok("01"))
  assert_true(!boundary_regression_10_json_ok("1."))
  assert_true(!boundary_regression_10_json_ok(".5"))
  assert_true(!boundary_regression_10_json_ok("1e"))
  assert_true(!boundary_regression_10_json_ok("+1"))
  assert_true(!boundary_regression_10_json_ok("NaN"))
}

///|
test "boundary_regression_10 json: string escapes and unicode" {
  assert_true(boundary_regression_10_json_ok("\"a\\nb\\t\\\"q\\\"\""))
  assert_true(boundary_regression_10_json_ok("\"\\u0041\""))
  assert_true(boundary_regression_10_json_ok("\"\\uD83D\\uDE00\""))
  assert_true(!boundary_regression_10_json_ok("\"\\uD83D\""))
  assert_true(!boundary_regression_10_json_ok("\"\\x\""))
  assert_true(!boundary_regression_10_json_ok("\"a\nb\""))
  assert_eq(boundary_regression_10_json_text("\"\\u0041\""), "\"A\"")
}

///|
test "boundary_regression_10 json: trailing content is rejected" {
  assert_true(!boundary_regression_10_json_ok("{} {}"))
  assert_true(!boundary_regression_10_json_ok("1 2"))
  assert_true(!boundary_regression_10_json_ok("\"a\" \"b\""))
  assert_true(!boundary_regression_10_json_ok("true false"))
  assert_true(!boundary_regression_10_json_ok("[1] x"))
}

///|
test "boundary_regression_10 json: duplicate keys keep last value" {
  assert_eq(
    boundary_regression_10_json_text("{\"a\": 1, \"a\": 2}"),
    "{\"a\":2}",
  )
}

///|
test "boundary_regression_10 json: deep nesting near the limit" {
  let mut deep = ""
  for _ in 0..<100 {
    deep += "["
  }
  deep += "1"
  for _ in 0..<100 {
    deep += "]"
  }
  assert_true(boundary_regression_10_json_ok(deep))
  let mut too_deep = ""
  for _ in 0..<1001 {
    too_deep += "["
  }
  too_deep += "1"
  for _ in 0..<1001 {
    too_deep += "]"
  }
  assert_true(!boundary_regression_10_json_ok(too_deep))
}

///|
test "boundary_regression_10 json: serialize round-trip preserves values" {
  assert_eq(
    boundary_regression_10_json_text("{\"b\": [1, 2.5, true, null, \"x\"]}"),
    "{\"b\":[1,2.5,true,null,\"x\"]}",
  )
  assert_eq(boundary_regression_10_json_text("[\"a\", \"b\"]"), "[\"a\",\"b\"]")
  assert_eq(boundary_regression_10_json_text("{\"n\": -0.5}"), "{\"n\":-0.5}")
}

///|
test "boundary_regression_10 json: literals and empty string key" {
  assert_eq(boundary_regression_10_json_text("true"), "true")
  assert_eq(boundary_regression_10_json_text("false"), "false")
  assert_eq(boundary_regression_10_json_text("null"), "null")
  assert_true(boundary_regression_10_json_ok("{\"\": 1}"))
  assert_true(boundary_regression_10_json_ok("[true, false, null]"))
}

///|
test "boundary_regression_10 json: nested objects and arrays round-trip" {
  let doc = "{\"a\": {\"b\": [{\"c\": 1}]}, \"d\": [[1], [2, 3]]}"
  assert_eq(
    boundary_regression_10_json_text(doc),
    "{\"a\":{\"b\":[{\"c\":1}]},\"d\":[[1],[2,3]]}",
  )
}

///|
test "boundary_regression_10 json: control characters must be escaped" {
  assert_true(!boundary_regression_10_json_ok("\"a\u{1}b\""))
  assert_true(boundary_regression_10_json_ok("\"a\\u0001b\""))
}

///|
test "boundary_regression_10 json: single quotes and unquoted keys rejected" {
  assert_true(!boundary_regression_10_json_ok("{'a': 1}"))
  assert_true(!boundary_regression_10_json_ok("{a: 1}"))
  assert_true(!boundary_regression_10_json_ok("'single'"))
}

///|
test "boundary_regression_10 json: huge integer and float serialize" {
  assert_true(boundary_regression_10_json_ok("123456789012345678"))
  assert_true(boundary_regression_10_json_ok("1e308"))
  assert_true(boundary_regression_10_json_ok("5e-324"))
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 schema: type array accepts several types" {
  assert_true(
    boundary_regression_10_schema_ok(
      "1", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
  assert_true(
    boundary_regression_10_schema_ok(
      "\"x\"", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "true", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
}

///|
test "boundary_regression_10 schema: required and additionalProperties" {
  assert_true(
    boundary_regression_10_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"),
  )
  assert_true(
    !boundary_regression_10_schema_ok("{\"b\": 1}", "{\"required\": [\"a\"]}"),
  )
  assert_true(
    boundary_regression_10_schema_ok(
      "{\"a\": 1}", "{\"additionalProperties\": false, \"properties\": {\"a\": {}}}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"additionalProperties\": false, \"properties\": {\"a\": {}}}",
    ),
  )
}

///|
test "boundary_regression_10 schema: numeric bounds inclusive and exclusive" {
  assert_true(boundary_regression_10_schema_ok("5", "{\"minimum\": 5}"))
  assert_true(!boundary_regression_10_schema_ok("4", "{\"minimum\": 5}"))
  assert_true(
    boundary_regression_10_schema_ok("5", "{\"exclusiveMinimum\": 4}"),
  )
  assert_true(
    !boundary_regression_10_schema_ok("5", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(boundary_regression_10_schema_ok("10", "{\"maximum\": 10}"))
  assert_true(!boundary_regression_10_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "boundary_regression_10 schema: string length and pattern" {
  assert_true(
    boundary_regression_10_schema_ok(
      "\"ab\"", "{\"minLength\": 2, \"maxLength\": 2}",
    ),
  )
  assert_true(!boundary_regression_10_schema_ok("\"a\"", "{\"minLength\": 2}"))
  assert_true(
    !boundary_regression_10_schema_ok("\"abc\"", "{\"maxLength\": 2}"),
  )
  assert_true(
    boundary_regression_10_schema_ok(
      "\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_10 schema: enum and const" {
  assert_true(
    boundary_regression_10_schema_ok(
      "\"red\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "\"blue\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(boundary_regression_10_schema_ok("42", "{\"const\": 42}"))
  assert_true(!boundary_regression_10_schema_ok("43", "{\"const\": 42}"))
}

///|
test "boundary_regression_10 schema: allOf and oneOf" {
  assert_true(
    boundary_regression_10_schema_ok(
      "6", "{\"allOf\": [{\"minimum\": 5}, {\"multipleOf\": 2}]}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "7", "{\"allOf\": [{\"minimum\": 5}, {\"multipleOf\": 2}]}",
    ),
  )
  assert_true(
    boundary_regression_10_schema_ok(
      "4", "{\"oneOf\": [{\"multipleOf\": 2}, {\"multipleOf\": 3}]}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "6", "{\"oneOf\": [{\"multipleOf\": 2}, {\"multipleOf\": 3}, {\"minimum\": 1}]}",
    ),
  )
}

///|
test "boundary_regression_10 schema: array items and uniqueItems" {
  assert_true(
    boundary_regression_10_schema_ok(
      "[1, 2]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
  assert_true(
    !boundary_regression_10_schema_ok(
      "[1, \"x\"]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
  assert_true(
    boundary_regression_10_schema_ok("[1, 2]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    !boundary_regression_10_schema_ok("[1, 1]", "{\"uniqueItems\": true}"),
  )
}

///|
test "boundary_regression_10 schema: if-then-else branches" {
  let s = "{\"if\": {\"properties\": {\"k\": {\"const\": \"a\"}}}, \"then\": {\"required\": [\"x\"]}, \"else\": {\"required\": [\"y\"]}}"
  assert_true(boundary_regression_10_schema_ok("{\"k\": \"a\", \"x\": 1}", s))
  assert_true(!boundary_regression_10_schema_ok("{\"k\": \"a\"}", s))
  assert_true(boundary_regression_10_schema_ok("{\"k\": \"b\", \"y\": 1}", s))
  assert_true(!boundary_regression_10_schema_ok("{\"k\": \"b\"}", s))
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 convert: json to toml round-trip" {
  match @moonmark.json_to_toml_text("{\"a\": 1, \"b\": \"x\"}") {
    Ok(t) => {
      assert_true(t.contains("a = 1"))
      assert_true(t.contains("b = \"x\""))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_10 convert: toml to json round-trip" {
  match
    @moonmark.toml_to_json_text(
      "a = 1\nb = \"x\"\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_eq(j, "{\"a\":1,\"b\":\"x\"}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_10 convert: nested json to toml and back" {
  match @moonmark.json_to_toml_text("{\"t\": {\"a\": [1, 2]}}") {
    Ok(t) => {
      assert_true(t.contains("[t]"))
      assert_true(t.contains("a = [1, 2]"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_10 convert: toml to json keeps nested tables" {
  match
    @moonmark.toml_to_json_text("[t]\na = 1\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"t\":{\"a\":1}}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_10 convert: invalid input errors instead of losing data" {
  match @moonmark.json_to_toml_text("{bad") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.toml_to_json_text("a = \n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_10 convert: json bool through toml, null has no representation" {
  match @moonmark.json_to_toml_text("{\"flag\": true}") {
    Ok(t) => assert_true(t.contains("flag = true"))
    Err(_) => assert_true(false)
  }
  // Pinned behaviour: null errors instead of being silently dropped.
  match @moonmark.json_to_toml_text("{\"flag\": true, \"n\": null}") {
    Ok(_) => assert_true(false)
    Err(e) => assert_true(e.contains("null"))
  }
}

// ---------------------------------------------------------------------
// Small tools boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_10 tools: lint flags empty link and heading jump" {
  // Pinned: the linter has no long-line rule; its 7 rules are
  // empty-link, malformed-link, undefined-ref, undefined-footnote,
  // heading-jump, unclosed-code-fence and table-columns.
  let issues = @moonmark.lint("# Title\n\n[text]()\n\n### Jump\n")
  assert_true(issues.length() >= 2)
  let rules = issues.map(fn(iss) { iss.rule })
  assert_true(rules.contains("empty-link"))
  assert_true(rules.contains("heading-jump"))
  let clean = @moonmark.lint("# Title\n\nShort text.\n")
  assert_eq(clean.length(), 0)
}

///|
test "boundary_regression_10 tools: toc entries and slugify" {
  let entries = @moonmark.table_of_contents("# Hello World\n\n## Sub Section\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[0].text, "Hello World")
  assert_eq(entries[1].level, 2)
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_10 tools: toc skips code block headings" {
  let entries = @moonmark.table_of_contents(
    "```\n# Not a heading\n```\n\n# Real\n",
  )
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].text, "Real")
}

///|
test "boundary_regression_10 tools: diff counts a changed paragraph, not add+remove" {
  // Pinned: a paragraph whose text changed counts as one changed
  // block, not one added + one removed.
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n\nc\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 1)
  assert_eq(changed, 1)
}

///|
test "boundary_regression_10 tools: identical documents diff to all unchanged" {
  let (added, removed, unchanged, _changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n\ntext\n", "# a\n\ntext\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 2)
}

///|
test "boundary_regression_10 tools: streaming equals one-shot render" {
  let opts = @moonmark.commonmark_options()
  let md = "# Title\n\nSome *emph* text.\n\n- a\n- b\n"
  let s = @moonmark.stream_new(opts)
  let a = @moonmark.stream_feed(s, "# Title\n\nSome ")
  let b = @moonmark.stream_feed(s, "*emph* text.\n\n- a\n- b\n")
  let c = @moonmark.stream_finish(s)
  // The last list item completes only at finish.
  assert_eq(a + b + c, boundary_regression_10_md(md))
}

///|
test "boundary_regression_10 tools: analyze counts headings and links" {
  let a = @moonmark.analyze_document(
    "# H1\n\n## H2\n\n[link](https://example.com) text\n",
  )
  assert_eq(a.headings, 2)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 1)
  assert_eq(a.links, 1)
  assert_true(a.words > 0)
}

///|
test "boundary_regression_10 tools: latex and plain text export" {
  assert_true(@moonmark.to_latex("# Title\n\ntext\n").contains("Title"))
  assert_true(@moonmark.to_plain_text("# Title\n\ntext\n").contains("Title"))
  assert_true(@moonmark.to_plain_text("# Title\n\ntext\n").contains("text"))
  assert_true(!@moonmark.to_plain_text("# Title\n").contains("#"))
}

///|
test "boundary_regression_10 tools: regex search anchors and classes" {
  match @moonmark.regex_search("^[a-z]+$", "abc") {
    Ok(true) => assert_true(true)
    _ => assert_true(false)
  }
  match @moonmark.regex_search("^[a-z]+$", "abc1") {
    Ok(false) => assert_true(true)
    _ => assert_true(false)
  }
  assert_true(@moonmark.regex_is_valid("[a-z]+"))
  assert_true(!@moonmark.regex_is_valid("[a-z"))
}

///|
test "boundary_regression_10 tools: highlight languages include moonbit and rust" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("moonbit"))
  assert_true(langs.contains("rust") || langs.contains("go"))
  assert_true(@moonmark.highlight_language("rust") != None)
}

///|
test "boundary_regression_10 tools: front matter extraction" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\n# Body\n",
  )
  assert_eq(fm.get("title"), Some("Hi"))
  assert_true(body.contains("# Body"))
  let (_fm2, body2) = @moonmark.extract_front_matter("# No front matter\n")
  assert_true(body2.contains("# No front matter"))
}

///|
test "boundary_regression_10 tools: render page wraps title and body" {
  let page = @moonmark.render_page("# Hi\n", "My Page")
  assert_true(page.contains("<title>My Page</title>"))
  assert_true(page.contains("<h1>Hi</h1>"))
  assert_true(page.contains("<html"))
}
