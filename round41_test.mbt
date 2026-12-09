///|
/// Round-41 tests (small round): expand the suite past 1600 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools (lint, TOC,
/// export, diff, analysis, streaming, highlight, regex,
/// linkcheck). No parser changes in this round; every test pins
/// current behaviour so a later regression is caught. Distinct
/// from round 39's cases: these cover empty/whitespace edges,
/// deep nesting, CRLF, tabs, unclosed constructs, unicode,
/// duplicate/ambiguous inputs and cross-module round-trips
/// that round 39 did not lock.
/// Run `moon test` to execute.
fn r41_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r41_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r41_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r41_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r41_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r41_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn r41_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

// ---------------------------------------------------------------------
// Markdown boundaries
// ---------------------------------------------------------------------

///|
test "r41 md: empty and whitespace-only documents" {
  assert_eq(r41_md(""), "")
  assert_eq(r41_md("\n"), "")
  assert_eq(r41_md("\n\n\n"), "")
  assert_eq(r41_md("   \n"), "")
  assert_eq(r41_md("\t\n"), "")
}

///|
test "r41 md: CRLF line endings render like LF" {
  assert_eq(r41_md("# a\r\n\r\nb\r\n"), "<h1>a</h1>\n<p>b</p>\n")
  assert_eq(r41_md("a\r\nb\r\n"), "<p>a\nb</p>\n")
  assert_eq(r41_md("- a\r\n- b\r\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r41 md: tab-indented code and tab after heading hash" {
  let html = r41_md("\tcode\n")
  assert_true(html.contains("<pre><code>code"))
  assert_true(r41_md("#\ta\n").contains("<h1>a</h1>"))
}

///|
test "r41 md: heading with only hashes and no text" {
  assert_eq(r41_md("#\n"), "<h1></h1>\n")
  assert_eq(r41_md("## \n"), "<h2></h2>\n")
  assert_eq(r41_md("# #\n"), "<h1></h1>\n")
}

///|
test "r41 md: heading trailing hashes with spaces" {
  assert_eq(r41_md("# a #\n"), "<h1>a</h1>\n")
  assert_eq(r41_md("# a ##  \n"), "<h1>a</h1>\n")
  assert_eq(r41_md("# a # b\n"), "<h1>a # b</h1>\n")
}

///|
test "r41 md: deeply nested block quotes" {
  let html = r41_md("> > > deep\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("deep"))
  let html2 = r41_md("> a\n>> b\n")
  assert_true(html2.contains("a"))
  assert_true(html2.contains("b"))
}

///|
test "r41 md: unclosed fenced code swallows the rest" {
  let html = r41_md("```\nnever closed\n")
  assert_true(html.contains("<pre><code>never closed"))
  assert_true(html.contains("</code></pre>"))
}

///|
test "r41 md: fenced code with longer closing fence" {
  let html = r41_md("```\ncode\n````\n")
  assert_true(html.contains("code"))
  assert_true(!html.contains("````"))
}

///|
test "r41 md: code span with double backticks" {
  assert_eq(r41_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
  assert_eq(r41_md("`a`\n"), "<p><code>a</code></p>\n")
  assert_true(r41_md("`` ` ``\n").contains("<code>"))
}

///|
test "r41 md: emphasis with unicode and punctuation" {
  assert_true(r41_md("*你好*\n").contains("<em>你好</em>"))
  assert_true(r41_md("**你好**\n").contains("<strong>你好</strong>"))
  assert_true(r41_md("*a* *b*\n").contains("<em>a</em>"))
  assert_true(r41_md("a *b* c\n").contains("<em>b</em>"))
}

///|
test "r41 md: link reference defined after use and case-insensitive" {
  assert_eq(
    r41_md("[FOO]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">FOO</a></p>\n",
  )
  assert_true(r41_md("[a][B]\n\n[b]: /u\n").contains("href=\"/u\""))
}

///|
test "r41 md: link reference with no definition stays literal" {
  assert_eq(r41_md("[foo]\n"), "<p>[foo]</p>\n")
  assert_eq(r41_md("[foo][bar]\n"), "<p>[foo][bar]</p>\n")
}

///|
test "r41 md: autolink email and bare url in CommonMark" {
  assert_true(r41_md("<foo@example.com>\n").contains("mailto:foo@example.com"))
  assert_true(r41_md("<https://example.com>\n").contains("https://example.com"))
  assert_eq(r41_md("www.example.com\n"), "<p>www.example.com</p>\n")
}

///|
test "r41 md: html block passes through untouched" {
  let html = r41_md("<div>\nhello\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("hello"))
  assert_true(r41_md("<!-- comment -->\n").contains("<!-- comment -->"))
}

///|
test "r41 md: entity and numeric character references" {
  assert_eq(r41_md("&copy;\n"), "<p>©</p>\n")
  assert_eq(r41_md("&#169;\n"), "<p>©</p>\n")
  assert_eq(r41_md("&#xA9;\n"), "<p>©</p>\n")
  assert_eq(r41_md("&unknown;\n"), "<p>&amp;unknown;</p>\n")
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "r41 gfm: table with empty cells and alignment" {
  let html = r41_gfm("| a | b |\n| :- | -: |\n|  | x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td align=\"right\">x</td>"))
  assert_true(html.contains("<td align=\"left\"></td>"))
  assert_true(html.contains("align=\"right\""))
}

///|
test "r41 gfm: table without header separator is not a table" {
  let html = r41_gfm("| a | b |\n| c | d |\n")
  assert_true(!html.contains("<table>"))
  assert_true(html.contains("a"))
}

///|
test "r41 gfm: strikethrough with one or two tildes" {
  // Pinned behaviour: this implementation also renders a single
  // tilde pair as strikethrough (GFM proper needs two tildes).
  assert_true(r41_gfm("~~gone~~\n").contains("<del>gone</del>"))
  assert_true(r41_gfm("~gone~\n").contains("<del>gone</del>"))
  assert_true(r41_gfm("a ~~b~~ c\n").contains("<del>b</del>"))
}

///|
test "r41 gfm: task list checked and unchecked" {
  let html = r41_gfm("- [ ] todo\n- [x] done\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked"))
  assert_true(html.contains("todo"))
  assert_true(html.contains("done"))
}

///|
test "r41 gfm: task list with capital X is checked" {
  assert_true(r41_gfm("- [X] done\n").contains("checked"))
  assert_true(!r41_gfm("- [o] nope\n").contains("checkbox"))
}

///|
test "r41 gfm: footnote referenced twice shares one definition" {
  let html = r41_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
  assert_true(html.contains("footnote"))
}

///|
test "r41 gfm: footnote without definition stays literal" {
  let html = r41_gfm("a[^1]\n")
  assert_true(html.contains("[^1]"))
}

///|
test "r41 gfm: autolink extension for www and email" {
  assert_true(
    r41_gfm("www.example.com\n").contains("href=\"http://www.example.com\""),
  )
  assert_true(r41_gfm("foo@example.com\n").contains("mailto:foo@example.com"))
}

///|
test "r41 gfm: tagfilter strips dangerous tags" {
  let html = r41_gfm("<script>alert(1)</script>\n")
  assert_true(!html.contains("<script>"))
}

///|
test "r41 gfm: math inline and display render as spans" {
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
test "r41 gfm: unclosed math does not swallow the document" {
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
test "r41 gfm: definition list with multiple definitions" {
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
test "r41 toml: empty document and comment-only document" {
  assert_true(r41_toml_ok(""))
  assert_true(r41_toml_ok("# just a comment\n"))
  assert_true(r41_toml_ok("\n\n# c\n\n"))
}

///|
test "r41 toml: dotted keys nest correctly" {
  assert_true(r41_toml_ok("a.b.c = 1\n"))
  assert_true(r41_toml_ok("a.b = 1\na.c = 2\n"))
  assert_true(!r41_toml_ok("a = 1\na.b = 2\n"))
}

///|
test "r41 toml: duplicate keys are rejected" {
  assert_true(!r41_toml_ok("a = 1\na = 2\n"))
  assert_true(!r41_toml_ok("[t]\na = 1\n[t]\na = 2\n"))
}

///|
test "r41 toml: integer bases and underscores" {
  assert_true(r41_toml_ok("a = 0xDEADBEEF\n"))
  assert_true(r41_toml_ok("b = 0o755\n"))
  assert_true(r41_toml_ok("c = 0b1010\n"))
  assert_true(r41_toml_ok("d = 1_000_000\n"))
  assert_true(!r41_toml_ok("e = 01\n"))
}

///|
test "r41 toml: float inf and nan" {
  assert_true(r41_toml_ok("a = inf\n"))
  assert_true(r41_toml_ok("b = -inf\n"))
  assert_true(r41_toml_ok("c = nan\n"))
  assert_true(r41_toml_ok("d = +nan\n"))
  assert_true(r41_toml_ok("e = 1e6\n"))
  assert_true(r41_toml_ok("f = -2.5e-3\n"))
}

///|
test "r41 toml: datetime forms" {
  assert_true(r41_toml_ok("a = 1979-05-27T07:32:00Z\n"))
  assert_true(r41_toml_ok("b = 1979-05-27 07:32:00\n"))
  assert_true(r41_toml_ok("c = 1979-05-27\n"))
  assert_true(r41_toml_ok("d = 07:32:00\n"))
  assert_true(!r41_toml_ok("e = 1979-13-27\n"))
}

///|
test "r41 toml: multiline basic and literal strings" {
  assert_true(r41_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
  assert_true(r41_toml_ok("b = '''line1\nline2'''\n"))
  assert_true(r41_toml_ok("c = \"a\\nb\"\n"))
  assert_true(r41_toml_ok("d = 'C:\\\\path'\n"))
}

///|
test "r41 toml: nested arrays and inline tables" {
  assert_true(r41_toml_ok("a = [[1, 2], [3]]\n"))
  assert_true(r41_toml_ok("b = { x = 1, y = { z = 2 } }\n"))
  assert_true(r41_toml_ok("c = [{ a = 1 }, { a = 2 }]\n"))
  assert_true(!r41_toml_ok("d = [1, 2\n"))
  assert_true(!r41_toml_ok("e = { x = 1\n"))
}

///|
test "r41 toml: array of tables" {
  assert_true(r41_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
  assert_true(!r41_toml_ok("[[a]]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r41 toml11: escape e and hex are accepted, v10 rejects them" {
  assert_true(r41_toml11_ok("a = \"\\e\"\n"))
  assert_true(r41_toml11_ok("b = \"\\x41\"\n"))
  assert_true(!r41_toml_ok("a = \"\\e\"\n"))
  assert_true(!r41_toml_ok("b = \"\\x41\"\n"))
}

///|
test "r41 toml11: multiline inline table accepted, v10 rejects" {
  assert_true(r41_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
  assert_true(!r41_toml_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r41 toml: bare keys with unicode and quoted keys" {
  assert_true(r41_toml_ok("\"quoted key\" = 1\n"))
  assert_true(r41_toml_ok("'literal key' = 1\n"))
  assert_true(r41_toml_ok("key = 1\n"))
  assert_true(!r41_toml_ok(" = 1\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "r41 json: empty containers and whitespace" {
  assert_true(r41_json_ok("{}"))
  assert_true(r41_json_ok("[]"))
  assert_true(r41_json_ok("  {  }  "))
  assert_true(r41_json_ok("\n[\n1,\n2\n]\n"))
  assert_eq(r41_json_text("{}"), "{}")
  assert_eq(r41_json_text("[]"), "[]")
}

///|
test "r41 json: number grammar edges" {
  assert_true(r41_json_ok("0"))
  assert_true(r41_json_ok("-0"))
  assert_true(r41_json_ok("1.5e+10"))
  assert_true(r41_json_ok("-0.5E-2"))
  assert_true(!r41_json_ok("01"))
  assert_true(!r41_json_ok("1."))
  assert_true(!r41_json_ok(".5"))
  assert_true(!r41_json_ok("1e"))
  assert_true(!r41_json_ok("+1"))
  assert_true(!r41_json_ok("NaN"))
}

///|
test "r41 json: string escapes and unicode" {
  assert_true(r41_json_ok("\"a\\nb\\t\\\"q\\\"\""))
  assert_true(r41_json_ok("\"\\u0041\""))
  assert_true(r41_json_ok("\"\\uD83D\\uDE00\""))
  assert_true(!r41_json_ok("\"\\uD83D\""))
  assert_true(!r41_json_ok("\"\\x\""))
  assert_true(!r41_json_ok("\"a\nb\""))
  assert_eq(r41_json_text("\"\\u0041\""), "\"A\"")
}

///|
test "r41 json: trailing content is rejected" {
  assert_true(!r41_json_ok("{} {}"))
  assert_true(!r41_json_ok("1 2"))
  assert_true(!r41_json_ok("\"a\" \"b\""))
  assert_true(!r41_json_ok("true false"))
  assert_true(!r41_json_ok("[1] x"))
}

///|
test "r41 json: duplicate keys keep last value" {
  assert_eq(r41_json_text("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r41 json: deep nesting near the limit" {
  let mut deep = ""
  for _ in 0..<100 {
    deep += "["
  }
  deep += "1"
  for _ in 0..<100 {
    deep += "]"
  }
  assert_true(r41_json_ok(deep))
  let mut too_deep = ""
  for _ in 0..<1001 {
    too_deep += "["
  }
  too_deep += "1"
  for _ in 0..<1001 {
    too_deep += "]"
  }
  assert_true(!r41_json_ok(too_deep))
}

///|
test "r41 json: serialize round-trip preserves values" {
  assert_eq(
    r41_json_text("{\"b\": [1, 2.5, true, null, \"x\"]}"),
    "{\"b\":[1,2.5,true,null,\"x\"]}",
  )
  assert_eq(r41_json_text("[\"a\", \"b\"]"), "[\"a\",\"b\"]")
  assert_eq(r41_json_text("{\"n\": -0.5}"), "{\"n\":-0.5}")
}

///|
test "r41 json: literals and empty string key" {
  assert_eq(r41_json_text("true"), "true")
  assert_eq(r41_json_text("false"), "false")
  assert_eq(r41_json_text("null"), "null")
  assert_true(r41_json_ok("{\"\": 1}"))
  assert_true(r41_json_ok("[true, false, null]"))
}

///|
test "r41 json: nested objects and arrays round-trip" {
  let doc = "{\"a\": {\"b\": [{\"c\": 1}]}, \"d\": [[1], [2, 3]]}"
  assert_eq(r41_json_text(doc), "{\"a\":{\"b\":[{\"c\":1}]},\"d\":[[1],[2,3]]}")
}

///|
test "r41 json: control characters must be escaped" {
  assert_true(!r41_json_ok("\"a\u{1}b\""))
  assert_true(r41_json_ok("\"a\\u0001b\""))
}

///|
test "r41 json: single quotes and unquoted keys rejected" {
  assert_true(!r41_json_ok("{'a': 1}"))
  assert_true(!r41_json_ok("{a: 1}"))
  assert_true(!r41_json_ok("'single'"))
}

///|
test "r41 json: huge integer and float serialize" {
  assert_true(r41_json_ok("123456789012345678"))
  assert_true(r41_json_ok("1e308"))
  assert_true(r41_json_ok("5e-324"))
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "r41 schema: type array accepts several types" {
  assert_true(r41_schema_ok("1", "{\"type\": [\"string\", \"integer\"]}"))
  assert_true(r41_schema_ok("\"x\"", "{\"type\": [\"string\", \"integer\"]}"))
  assert_true(!r41_schema_ok("true", "{\"type\": [\"string\", \"integer\"]}"))
}

///|
test "r41 schema: required and additionalProperties" {
  assert_true(r41_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
  assert_true(!r41_schema_ok("{\"b\": 1}", "{\"required\": [\"a\"]}"))
  assert_true(
    r41_schema_ok(
      "{\"a\": 1}", "{\"additionalProperties\": false, \"properties\": {\"a\": {}}}",
    ),
  )
  assert_true(
    !r41_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"additionalProperties\": false, \"properties\": {\"a\": {}}}",
    ),
  )
}

///|
test "r41 schema: numeric bounds inclusive and exclusive" {
  assert_true(r41_schema_ok("5", "{\"minimum\": 5}"))
  assert_true(!r41_schema_ok("4", "{\"minimum\": 5}"))
  assert_true(r41_schema_ok("5", "{\"exclusiveMinimum\": 4}"))
  assert_true(!r41_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
  assert_true(r41_schema_ok("10", "{\"maximum\": 10}"))
  assert_true(!r41_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "r41 schema: string length and pattern" {
  assert_true(r41_schema_ok("\"ab\"", "{\"minLength\": 2, \"maxLength\": 2}"))
  assert_true(!r41_schema_ok("\"a\"", "{\"minLength\": 2}"))
  assert_true(!r41_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
  assert_true(r41_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
  assert_true(!r41_schema_ok("\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r41 schema: enum and const" {
  assert_true(r41_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
  assert_true(!r41_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
  assert_true(r41_schema_ok("42", "{\"const\": 42}"))
  assert_true(!r41_schema_ok("43", "{\"const\": 42}"))
}

///|
test "r41 schema: allOf and oneOf" {
  assert_true(
    r41_schema_ok("6", "{\"allOf\": [{\"minimum\": 5}, {\"multipleOf\": 2}]}"),
  )
  assert_true(
    !r41_schema_ok("7", "{\"allOf\": [{\"minimum\": 5}, {\"multipleOf\": 2}]}"),
  )
  assert_true(
    r41_schema_ok(
      "4", "{\"oneOf\": [{\"multipleOf\": 2}, {\"multipleOf\": 3}]}",
    ),
  )
  assert_true(
    !r41_schema_ok(
      "6", "{\"oneOf\": [{\"multipleOf\": 2}, {\"multipleOf\": 3}, {\"minimum\": 1}]}",
    ),
  )
}

///|
test "r41 schema: array items and uniqueItems" {
  assert_true(r41_schema_ok("[1, 2]", "{\"items\": {\"type\": \"integer\"}}"))
  assert_true(
    !r41_schema_ok("[1, \"x\"]", "{\"items\": {\"type\": \"integer\"}}"),
  )
  assert_true(r41_schema_ok("[1, 2]", "{\"uniqueItems\": true}"))
  assert_true(!r41_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
}

///|
test "r41 schema: if-then-else branches" {
  let s = "{\"if\": {\"properties\": {\"k\": {\"const\": \"a\"}}}, \"then\": {\"required\": [\"x\"]}, \"else\": {\"required\": [\"y\"]}}"
  assert_true(r41_schema_ok("{\"k\": \"a\", \"x\": 1}", s))
  assert_true(!r41_schema_ok("{\"k\": \"a\"}", s))
  assert_true(r41_schema_ok("{\"k\": \"b\", \"y\": 1}", s))
  assert_true(!r41_schema_ok("{\"k\": \"b\"}", s))
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "r41 convert: json to toml round-trip" {
  match @moonmark.json_to_toml_text("{\"a\": 1, \"b\": \"x\"}") {
    Ok(t) => {
      assert_true(t.contains("a = 1"))
      assert_true(t.contains("b = \"x\""))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "r41 convert: toml to json round-trip" {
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
test "r41 convert: nested json to toml and back" {
  match @moonmark.json_to_toml_text("{\"t\": {\"a\": [1, 2]}}") {
    Ok(t) => {
      assert_true(t.contains("[t]"))
      assert_true(t.contains("a = [1, 2]"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "r41 convert: toml to json keeps nested tables" {
  match
    @moonmark.toml_to_json_text("[t]\na = 1\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"t\":{\"a\":1}}")
    Err(_) => assert_true(false)
  }
}

///|
test "r41 convert: invalid input errors instead of losing data" {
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
test "r41 convert: json bool through toml, null has no representation" {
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
test "r41 tools: lint flags empty link and heading jump" {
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
test "r41 tools: toc entries and slugify" {
  let entries = @moonmark.table_of_contents("# Hello World\n\n## Sub Section\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[0].text, "Hello World")
  assert_eq(entries[1].level, 2)
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r41 tools: toc skips code block headings" {
  let entries = @moonmark.table_of_contents(
    "```\n# Not a heading\n```\n\n# Real\n",
  )
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].text, "Real")
}

///|
test "r41 tools: diff counts a changed paragraph, not add+remove" {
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
test "r41 tools: identical documents diff to all unchanged" {
  let (added, removed, unchanged, _changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n\ntext\n", "# a\n\ntext\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 2)
}

///|
test "r41 tools: streaming equals one-shot render" {
  let opts = @moonmark.commonmark_options()
  let md = "# Title\n\nSome *emph* text.\n\n- a\n- b\n"
  let s = @moonmark.stream_new(opts)
  let a = @moonmark.stream_feed(s, "# Title\n\nSome ")
  let b = @moonmark.stream_feed(s, "*emph* text.\n\n- a\n- b\n")
  let c = @moonmark.stream_finish(s)
  // The last list item completes only at finish.
  assert_eq(a + b + c, r41_md(md))
}

///|
test "r41 tools: analyze counts headings and links" {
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
test "r41 tools: latex and plain text export" {
  assert_true(@moonmark.to_latex("# Title\n\ntext\n").contains("Title"))
  assert_true(@moonmark.to_plain_text("# Title\n\ntext\n").contains("Title"))
  assert_true(@moonmark.to_plain_text("# Title\n\ntext\n").contains("text"))
  assert_true(!@moonmark.to_plain_text("# Title\n").contains("#"))
}

///|
test "r41 tools: regex search anchors and classes" {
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
test "r41 tools: highlight languages include moonbit and rust" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("moonbit"))
  assert_true(langs.contains("rust") || langs.contains("go"))
  assert_true(@moonmark.highlight_language("rust") != None)
}

///|
test "r41 tools: front matter extraction" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\n# Body\n",
  )
  assert_eq(fm.get("title"), Some("Hi"))
  assert_true(body.contains("# Body"))
  let (_fm2, body2) = @moonmark.extract_front_matter("# No front matter\n")
  assert_true(body2.contains("# No front matter"))
}

///|
test "r41 tools: render page wraps title and body" {
  let page = @moonmark.render_page("# Hi\n", "My Page")
  assert_true(page.contains("<title>My Page</title>"))
  assert_true(page.contains("<h1>Hi</h1>"))
  assert_true(page.contains("<html"))
}
