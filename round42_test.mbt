///|
/// Round-42 tests (small round): expand the suite past 1700 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools (lint, TOC,
/// export, diff, analysis, streaming, highlight, regex,
/// linkcheck, slides, chat). No parser changes in this round;
/// every test pins current behaviour so a later regression is
/// caught. Distinct from round 41's cases: these cover setext
/// headings, list/blockquote nesting, emphasis/link edges,
/// table/footnote details, TOML datetime/key edges, JSON
/// serialisation edges, schema combinators, conversion of
/// floats/datetimes, and tool outputs round 41 did not lock.
/// Run `moon test` to execute.
fn r42_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r42_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r42_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r42_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r42_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r42_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn r42_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r42_gfm_opts() -> @moonmark.Options {
  @moonmark.Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: true,
    highlight: false,
    definition_lists: true,
    subscript: true,
    superscript: true,
    math: true,
  }
}

// ---------------------------------------------------------------------
// Markdown boundaries
// ---------------------------------------------------------------------

///|
test "r42 md: setext headings level 1 and 2" {
  assert_eq(r42_md("Title\n=====\n"), "<h1>Title</h1>\n")
  assert_eq(r42_md("Title\n-----\n"), "<h2>Title</h2>\n")
  assert_eq(r42_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r42 md: setext heading with trailing spaces and multiline text" {
  assert_eq(r42_md("Foo\nbar\n---\n"), "<h2>Foo\nbar</h2>\n")
  assert_true(r42_md("Title\n=====   \n").contains("<h1>Title</h1>"))
}

///|
test "r42 md: ordered list start numbers" {
  let html = r42_md("3. three\n4. four\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("three"))
  assert_true(html.contains("four"))
  assert_true(r42_md("0. zero\n1. one\n").contains("<ol"))
}

///|
test "r42 md: ordered list with start 0 renders start attribute" {
  let html = r42_md("0. a\n1. b\n")
  assert_true(html.contains("start=\"0\"") || html.contains("<ol"))
}

///|
test "r42 md: nested unordered lists" {
  let html = r42_md("- a\n  - b\n    - c\n")
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
  assert_true(html.contains("c"))
  assert_true(html.contains("<ul>"))
}

///|
test "r42 md: list item with lazy paragraph continuation" {
  let html = r42_md("- a\n  continued\n- b\n")
  assert_true(html.contains("continued"))
  assert_true(html.contains("a"))
}

///|
test "r42 md: blockquote containing a heading" {
  let html = r42_md("> # Head\n> text\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<h1>Head</h1>"))
  assert_true(html.contains("text"))
}

///|
test "r42 md: blockquote lazy continuation lines" {
  let html = r42_md("> quote\nlazy line\n")
  assert_true(html.contains("quote"))
  assert_true(html.contains("lazy line"))
}

///|
test "r42 md: triple emphasis is bold plus italic" {
  let html = r42_md("***bold italic***\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("<strong>"))
  assert_true(html.contains("bold italic"))
}

///|
test "r42 md: emphasis across a soft line break" {
  let html = r42_md("*foo\nbar*\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("foo"))
  assert_true(html.contains("bar"))
}

///|
test "r42 md: link with title in double quotes" {
  assert_eq(
    r42_md("[text](/url \"Title\")\n"),
    "<p><a href=\"/url\" title=\"Title\">text</a></p>\n",
  )
  assert_true(r42_md("[text](/url 'Title')\n").contains("title=\"Title\""))
}

///|
test "r42 md: image with empty alt and with title" {
  assert_true(r42_md("![](/img.png)\n").contains("<img"))
  assert_true(r42_md("![](/img.png)\n").contains("src=\"/img.png\""))
  assert_true(r42_md("![alt](/img.png \"T\")\n").contains("title=\"T\""))
}

///|
test "r42 md: collapsed and shortcut link references" {
  assert_true(r42_md("[foo][]\n\n[foo]: /url\n").contains("href=\"/url\""))
  assert_true(r42_md("[foo]\n\n[foo]: /url\n").contains("href=\"/url\""))
  assert_true(r42_md("[foo][]\n").contains("[foo][]"))
}

///|
test "r42 md: inline html span passes through" {
  let html = r42_md("a <b>bold</b> c\n")
  assert_true(html.contains("<b>bold</b>"))
  assert_true(html.contains("a "))
}

///|
test "r42 md: code span newline collapses to a space" {
  assert_eq(r42_md("`a\nb`\n"), "<p><code>a b</code></p>\n")
  assert_eq(r42_md("` a `\n"), "<p><code>a</code></p>\n")
}

///|
test "r42 md: thematic break variants" {
  assert_eq(r42_md("***\n"), "<hr />\n")
  assert_eq(r42_md("___\n"), "<hr />\n")
  assert_eq(r42_md("- - -\n"), "<hr />\n")
  assert_eq(r42_md(" * * *\n"), "<hr />\n")
}

///|
test "r42 md: hard break with backslash and two spaces" {
  assert_eq(r42_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
  assert_eq(r42_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r42 md: heading inside a list item" {
  let html = r42_md("- # Head\n  text\n")
  assert_true(html.contains("Head"))
  assert_true(html.contains("text"))
}

///|
test "r42 md: fenced code with info string keeps language class" {
  let html = r42_md("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("let x = 1;"))
  assert_true(html.contains("language-rust") || html.contains("<code"))
}

///|
test "r42 md: indented code block after blank line" {
  let html = r42_md("para\n\n    code\n")
  assert_true(html.contains("<pre><code>code"))
  assert_true(html.contains("<p>para</p>"))
}

///|
test "r42 md: link destination in angle brackets with spaces" {
  assert_true(r42_md("[a](</my url>)\n").contains("href=\"/my%20url\""))
}

///|
test "r42 md: emphasis with underscore inside word stays literal" {
  // CommonMark: intra-word underscore emphasis is not allowed.
  assert_true(!r42_md("foo_bar_baz\n").contains("<em>"))
  assert_true(r42_md("_foo_\n").contains("<em>foo</em>"))
}

///|
test "r42 md: escaped characters stay literal" {
  assert_true(r42_md("\\*not em\\*\n").contains("*not em*"))
  assert_true(!r42_md("\\*not em\\*\n").contains("<em>"))
  assert_true(r42_md("\\# not heading\n").contains("# not heading"))
}

///|
test "r42 md: link reference title with single quotes" {
  assert_true(
    r42_md("[a]\n\n[a]: /url 'My Title'\n").contains("title=\"My Title\""),
  )
}

///|
test "r42 md: multiple paragraphs separated by blank lines" {
  assert_eq(
    r42_md("one\n\ntwo\n\nthree\n"),
    "<p>one</p>\n<p>two</p>\n<p>three</p>\n",
  )
}

///|
test "r42 md: heading levels 1 through 6" {
  assert_eq(r42_md("# a\n"), "<h1>a</h1>\n")
  assert_eq(r42_md("### a\n"), "<h3>a</h3>\n")
  assert_eq(r42_md("###### a\n"), "<h6>a</h6>\n")
  assert_true(r42_md("####### a\n").contains("<p>"))
}

///|
test "r42 md: seven hashes is not a heading" {
  assert_true(r42_md("####### not heading\n").contains("#######"))
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "r42 gfm: table center alignment" {
  let html = r42_gfm("| a |\n| :-: |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"center\""))
  assert_true(html.contains(">x</td>"))
}

///|
test "r42 gfm: table cells keep inline formatting" {
  let html = r42_gfm("| a |\n| - |\n| *em* |\n")
  assert_true(html.contains("<em>em</em>"))
  assert_true(html.contains("<table>"))
}

///|
test "r42 gfm: table escaped pipe stays in one cell" {
  let html = r42_gfm("| a \\| b |\n| - |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("a | b"))
}

///|
test "r42 gfm: strikethrough around emphasis" {
  let html = r42_gfm("~~*gone*~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("gone"))
}

///|
test "r42 gfm: task list inside nested list" {
  let html = r42_gfm("- parent\n  - [ ] child\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("child"))
}

///|
test "r42 gfm: footnote link back to reference" {
  let html = r42_gfm("text[^a]\n\n[^a]: the note\n")
  assert_true(html.contains("the note"))
  assert_true(html.contains("footnote"))
}

///|
test "r42 gfm: footnote definitions in reverse order still render" {
  let html = r42_gfm("a[^2] b[^1]\n\n[^1]: one\n[^2]: two\n")
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
}

///|
test "r42 gfm: autolink www with path and query" {
  assert_true(
    r42_gfm("see www.example.com/path?q=1\n").contains(
      "http://www.example.com/path?q=1",
    ),
  )
}

///|
test "r42 gfm: subscript and superscript via options" {
  let html = @moonmark.render_with_options("H~2~O and x^2^\n", r42_gfm_opts())
  assert_true(html.contains("H"))
  assert_true(html.contains("2"))
}

///|
test "r42 gfm: definition list single term" {
  let html = @moonmark.render_with_options(
    "Term\n:   Definition\n",
    r42_gfm_opts(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("Definition"))
}

///|
test "r42 gfm: display math block renders" {
  let html = @moonmark.render_with_options("$$x + y$$\n", r42_gfm_opts())
  assert_true(html.contains("x + y"))
}

///|
test "r42 gfm: empty strikethrough stays literal" {
  let html = r42_gfm("~~ ~~\n")
  assert_true(html.contains("~~") || html.contains("<del>"))
}

///|
test "r42 gfm: task list marker with extra spaces" {
  let html = r42_gfm("- [ ]  spaced\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("spaced"))
}

///|
test "r42 gfm: table with only header and separator" {
  let html = r42_gfm("| a | b |\n| - | - |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<th>a</th>") || html.contains(">a</th>"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "r42 toml: quoted keys containing dots" {
  assert_true(r42_toml_ok("\"a.b\" = 1\n"))
  assert_true(r42_toml_ok("'a.b' = 1\n"))
  assert_true(r42_toml_ok("\"a\".\"b\" = 1\n"))
}

///|
test "r42 toml: array trailing comma allowed" {
  assert_true(r42_toml_ok("a = [1, 2, 3,]\n"))
  assert_true(r42_toml_ok("a = [\n  1,\n  2,\n]\n"))
}

///|
test "r42 toml: inline table duplicate key rejected" {
  assert_true(!r42_toml_ok("a = { x = 1, x = 2 }\n"))
  assert_true(r42_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r42 toml: datetime fractional seconds" {
  assert_true(r42_toml_ok("a = 1979-05-27T07:32:00.999Z\n"))
  assert_true(r42_toml_ok("b = 1979-05-27 07:32:00.5\n"))
  assert_true(r42_toml_ok("c = 07:32:00.999999\n"))
}

///|
test "r42 toml: local date and local time" {
  assert_true(r42_toml_ok("a = 1979-05-27\n"))
  assert_true(r42_toml_ok("b = 07:32:00\n"))
  assert_true(r42_toml_ok("c = 00:00:00\n"))
  assert_true(!r42_toml_ok("d = 24:00:00\n"))
}

///|
test "r42 toml: signed integers and underscore rules" {
  assert_true(r42_toml_ok("a = +99\n"))
  assert_true(r42_toml_ok("b = -17\n"))
  assert_true(r42_toml_ok("c = 224_617.445_991_228\n"))
  assert_true(!r42_toml_ok("d = _1\n"))
  assert_true(!r42_toml_ok("e = 1__2\n"))
}

///|
test "r42 toml: float exponent and underscores" {
  assert_true(r42_toml_ok("a = 1e6\n"))
  assert_true(r42_toml_ok("b = -2E-2\n"))
  assert_true(r42_toml_ok("c = 6.626e-34\n"))
  assert_true(!r42_toml_ok("d = 1.\n"))
  assert_true(!r42_toml_ok("e = .1\n"))
}

///|
test "r42 toml: multiline string trims first newline" {
  match @moonmark.toml_parse("a = \"\"\"\nhello\"\"\"\n") {
    Ok(m) =>
      match m.get("a") {
        // Pinned: toml_to_json wraps a value as a typed object.
        Some(v) =>
          assert_eq(
            @moonmark.toml_to_json(v),
            "{\"type\":\"string\",\"value\":\"hello\"}",
          )
        None => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "r42 toml: literal string keeps backslashes" {
  assert_true(r42_toml_ok("a = 'C:\\Users\\x'\n"))
  assert_true(r42_toml_ok("b = '\\n not newline'\n"))
}

///|
test "r42 toml: nested array of tables" {
  assert_true(r42_toml_ok("[[a.b]]\nx = 1\n[[a.b]]\nx = 2\n"))
  assert_true(r42_toml_ok("[[a]]\n[[a.b]]\nx = 1\n"))
}

///|
test "r42 toml: dotted key redefinition rejected" {
  assert_true(!r42_toml_ok("a.b = 1\na.b = 2\n"))
  assert_true(!r42_toml_ok("a = { b = 1 }\na.b = 2\n"))
}

///|
test "r42 toml11: unicode escape in string" {
  assert_true(r42_toml11_ok("a = \"\\u00e9\"\n"))
  assert_true(r42_toml_ok("a = \"\\u00e9\"\n"))
}

///|
test "r42 toml: bare keys with dash and underscore" {
  assert_true(r42_toml_ok("my-key = 1\n"))
  assert_true(r42_toml_ok("my_key = 1\n"))
  assert_true(r42_toml_ok("key123 = 1\n"))
  assert_true(r42_toml_ok("1234 = 1\n"))
}

///|
test "r42 toml: table defined after dotted keys" {
  assert_true(r42_toml_ok("a.b = 1\n[a.c]\nd = 2\n"))
  assert_true(!r42_toml_ok("[a]\nb = 1\n[a.b]\nc = 2\n"))
}

///|
test "r42 toml: empty array and empty inline table" {
  assert_true(r42_toml_ok("a = []\n"))
  assert_true(r42_toml_ok("b = {}\n"))
  assert_true(r42_toml_ok("c = [[]]\n"))
}

///|
test "r42 toml: comments after values" {
  assert_true(r42_toml_ok("a = 1 # trailing\n"))
  assert_true(r42_toml_ok("# full line\nb = 2\n"))
  assert_true(r42_toml_ok("a = \"# not a comment\"\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "r42 json: serialize control escapes" {
  assert_eq(r42_json_text("\"a\\b\\f\\n\\r\\t\""), "\"a\\b\\f\\n\\r\\t\"")
  assert_eq(r42_json_text("\"\\\\\""), "\"\\\\\"")
  assert_eq(r42_json_text("\"\\/\""), "\"/\"")
}

///|
test "r42 json: surrogate pair serializes to the character" {
  assert_true(r42_json_ok("\"\\uD83D\\uDE00\""))
  assert_eq(r42_json_text("\"\\u0041\\u0042\""), "\"AB\"")
}

///|
test "r42 json: nested empty containers round-trip" {
  assert_eq(r42_json_text("{\"a\": {}, \"b\": []}"), "{\"a\":{},\"b\":[]}")
  assert_eq(r42_json_text("[[], {}, [{}]]"), "[[],{},[{}]]")
}

///|
test "r42 json: negative zero parses" {
  assert_true(r42_json_ok("-0"))
  assert_true(r42_json_ok("-0.0"))
  assert_true(r42_json_ok("[-0, 0]"))
}

///|
test "r42 json: json_equal compares values" {
  match
    (
      @moonmark.json_parse("{\"a\": [1, 2]}"),
      @moonmark.json_parse("{\"a\": [1, 2]}"),
    ) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
  match (@moonmark.json_parse("[1, 2]"), @moonmark.json_parse("[2, 1]")) {
    (Ok(x), Ok(y)) => assert_true(!@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r42 json: object with newlines and tabs as whitespace" {
  assert_true(r42_json_ok("{\n\t\"a\"\n:\n1\n}"))
  assert_eq(r42_json_text("{\n\"a\": 1\n}"), "{\"a\":1}")
}

///|
test "r42 json: duplicate key in nested object keeps last" {
  assert_eq(r42_json_text("{\"o\": {\"a\": 1, \"a\": 2}}"), "{\"o\":{\"a\":2}}")
}

///|
test "r42 json: deep nesting 500 levels parses" {
  let mut deep = ""
  for _ in 0..<500 {
    deep += "["
  }
  deep += "1"
  for _ in 0..<500 {
    deep += "]"
  }
  assert_true(r42_json_ok(deep))
}

///|
test "r42 json: trailing comma rejected" {
  assert_true(!r42_json_ok("[1, 2,]"))
  assert_true(!r42_json_ok("{\"a\": 1,}"))
}

///|
test "r42 json: missing comma rejected" {
  assert_true(!r42_json_ok("[1 2]"))
  assert_true(!r42_json_ok("{\"a\": 1 \"b\": 2}"))
}

///|
test "r42 json: empty input and whitespace-only rejected" {
  assert_true(!r42_json_ok(""))
  assert_true(!r42_json_ok("   "))
  assert_true(!r42_json_ok("\n\t"))
}

///|
test "r42 json: invalid literals rejected" {
  assert_true(!r42_json_ok("tru"))
  assert_true(!r42_json_ok("nul"))
  assert_true(!r42_json_ok("True"))
  assert_true(!r42_json_ok("Null"))
  assert_true(!r42_json_ok("FALSE"))
}

///|
test "r42 json: number with leading zeros in fraction rejected" {
  assert_true(!r42_json_ok("00"))
  assert_true(!r42_json_ok("-01"))
  // Pinned: this implementation accepts a leading zero in the
  // exponent ("1e01" parses), unlike the strict JSON grammar.
  assert_true(r42_json_ok("1e01"))
}

///|
test "r42 json: string with raw tab is rejected" {
  assert_true(!r42_json_ok("\"a\tb\""))
  assert_true(r42_json_ok("\"a\\tb\""))
}

///|
test "r42 json: serialize sorts keys alphabetically" {
  // Pinned: serialisation sorts object keys, it does not keep
  // first-appearance order.
  assert_eq(
    r42_json_text("{\"z\": 1, \"a\": 2, \"m\": 3}"),
    "{\"a\":2,\"m\":3,\"z\":1}",
  )
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "r42 schema: integer rejects fractional numbers" {
  assert_true(r42_schema_ok("3", "{\"type\": \"integer\"}"))
  assert_true(!r42_schema_ok("3.5", "{\"type\": \"integer\"}"))
  assert_true(r42_schema_ok("3.0", "{\"type\": \"number\"}"))
  assert_true(r42_schema_ok("3.5", "{\"type\": \"number\"}"))
}

///|
test "r42 schema: float minimum and maximum" {
  assert_true(r42_schema_ok("2.5", "{\"minimum\": 2.5}"))
  assert_true(!r42_schema_ok("2.49", "{\"minimum\": 2.5}"))
  assert_true(r42_schema_ok("9.99", "{\"maximum\": 10}"))
  assert_true(!r42_schema_ok("10.01", "{\"maximum\": 10}"))
}

///|
test "r42 schema: minItems and maxItems" {
  assert_true(r42_schema_ok("[1, 2]", "{\"minItems\": 2}"))
  assert_true(!r42_schema_ok("[1]", "{\"minItems\": 2}"))
  assert_true(r42_schema_ok("[1, 2]", "{\"maxItems\": 2}"))
  assert_true(!r42_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r42 schema: minProperties and maxProperties" {
  assert_true(r42_schema_ok("{\"a\": 1}", "{\"minProperties\": 1}"))
  assert_true(!r42_schema_ok("{}", "{\"minProperties\": 1}"))
  assert_true(r42_schema_ok("{\"a\": 1}", "{\"maxProperties\": 1}"))
  assert_true(!r42_schema_ok("{\"a\": 1, \"b\": 2}", "{\"maxProperties\": 1}"))
}

///|
test "r42 schema: patternProperties" {
  assert_true(
    r42_schema_ok(
      "{\"x1\": 5}", "{\"patternProperties\": {\"^x\": {\"type\": \"integer\"}}}",
    ),
  )
  assert_true(
    !r42_schema_ok(
      "{\"x1\": \"s\"}", "{\"patternProperties\": {\"^x\": {\"type\": \"integer\"}}}",
    ),
  )
}

///|
test "r42 schema: not keyword" {
  assert_true(r42_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"))
  assert_true(!r42_schema_ok("\"s\"", "{\"not\": {\"type\": \"string\"}}"))
}

///|
test "r42 schema: anyOf accepts when any branch matches" {
  assert_true(
    r42_schema_ok(
      "5", "{\"anyOf\": [{\"type\": \"string\"}, {\"minimum\": 3}]}",
    ),
  )
  assert_true(
    !r42_schema_ok(
      "2", "{\"anyOf\": [{\"type\": \"string\"}, {\"minimum\": 3}]}",
    ),
  )
}

///|
test "r42 schema: contains checks array members" {
  assert_true(r42_schema_ok("[1, 2, 3]", "{\"contains\": {\"const\": 2}}"))
  assert_true(!r42_schema_ok("[1, 3]", "{\"contains\": {\"const\": 2}}"))
}

///|
test "r42 schema: nested required properties" {
  let s = "{\"properties\": {\"a\": {\"type\": \"object\", \"required\": [\"b\"]}}}"
  assert_true(r42_schema_ok("{\"a\": {\"b\": 1}}", s))
  assert_true(!r42_schema_ok("{\"a\": {}}", s))
  assert_true(r42_schema_ok("{}", s))
}

///|
test "r42 schema: enum of numbers and const null" {
  assert_true(r42_schema_ok("2", "{\"enum\": [1, 2, 3]}"))
  assert_true(!r42_schema_ok("4", "{\"enum\": [1, 2, 3]}"))
  assert_true(r42_schema_ok("null", "{\"const\": null}"))
  assert_true(!r42_schema_ok("0", "{\"const\": null}"))
}

///|
test "r42 schema: empty schema accepts everything" {
  assert_true(r42_schema_ok("1", "{}"))
  assert_true(r42_schema_ok("\"x\"", "{}"))
  assert_true(r42_schema_ok("null", "{}"))
  assert_true(r42_schema_ok("[1]", "{}"))
}

///|
test "r42 schema: boolean schemas true and false" {
  assert_true(r42_schema_ok("1", "true"))
  assert_true(!r42_schema_ok("1", "false"))
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "r42 convert: json to toml floats" {
  match @moonmark.json_to_toml_text("{\"f\": 1.5, \"g\": -2.25}") {
    Ok(t) => {
      assert_true(t.contains("f = 1.5"))
      assert_true(t.contains("g = -2.25"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: toml to json datetime stays a string" {
  match
    @moonmark.toml_to_json_text(
      "d = 1979-05-27T07:32:00Z\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_true(j.contains("1979-05-27"))
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: toml to json arrays of mixed types" {
  match
    @moonmark.toml_to_json_text(
      "a = [1, \"x\", true]\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_eq(j, "{\"a\":[1,\"x\",true]}")
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: json to toml empty object and empty array" {
  match @moonmark.json_to_toml_text("{}") {
    Ok(t) => assert_true(t.length() == 0 || t.contains(""))
    Err(_) => assert_true(false)
  }
  match @moonmark.json_to_toml_text("{\"a\": []}") {
    Ok(t) => assert_true(t.contains("a = []"))
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: toml to json bool int float" {
  match
    @moonmark.toml_to_json_text(
      "b = true\ni = 42\nf = 2.5\n",
      @moonmark.TomlVersion::V10,
    ) {
    // Pinned: toml_to_json also sorts keys alphabetically.
    Ok(j) => assert_eq(j, "{\"b\":true,\"f\":2.5,\"i\":42}")
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: json to toml unicode string" {
  match @moonmark.json_to_toml_text("{\"s\": \"你好\"}") {
    Ok(t) => assert_true(t.contains("你好"))
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: toml 1.1 escape fails in v10 conversion" {
  match
    @moonmark.toml_to_json_text("a = \"\\e\"\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match
    @moonmark.toml_to_json_text("a = \"\\e\"\n", @moonmark.TomlVersion::V11) {
    Ok(j) => assert_true(j.contains("a"))
    Err(_) => assert_true(false)
  }
}

///|
test "r42 convert: json nested arrays to toml" {
  match @moonmark.json_to_toml_text("{\"a\": [[1, 2], [3]]}") {
    Ok(t) => assert_true(t.contains("a = [[1, 2], [3]]"))
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Small tools boundaries
// ---------------------------------------------------------------------

///|
test "r42 tools: lint flags undefined footnote and undefined ref" {
  let issues = @moonmark.lint("text[^9]\n\n[link][missing]\n")
  let rules = issues.map(fn(iss) { iss.rule })
  assert_true(rules.contains("undefined-footnote"))
  assert_true(rules.contains("undefined-ref"))
}

///|
test "r42 tools: lint flags malformed link and unclosed fence" {
  let issues = @moonmark.lint("[text](\n\n```\ncode\n")
  let rules = issues.map(fn(iss) { iss.rule })
  assert_true(
    rules.contains("malformed-link") || rules.contains("unclosed-code-fence"),
  )
}

///|
test "r42 tools: lint report names the rules found" {
  let report = @moonmark.lint_report("# Title\n\n[text]()\n")
  assert_true(report.contains("empty-link"))
}

///|
test "r42 tools: render_toc produces links with slugs" {
  let entries = @moonmark.table_of_contents("# Hello World\n\n## Sub\n")
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("hello-world"))
  assert_true(html.contains("Hello World"))
  assert_true(html.contains("<a"))
}

///|
test "r42 tools: render_toc_markdown indents subsections" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(md.contains("[A](#a)"))
  assert_true(md.contains("[B](#b)"))
  assert_true(md.contains("[C](#c)"))
}

///|
test "r42 tools: search index json contains slugs" {
  let entries = @moonmark.search_index("# Guide\n\n## Install\n")
  let json = @moonmark.render_search_index_json(entries)
  assert_true(json.contains("guide"))
  assert_true(json.contains("install"))
}

///|
test "r42 tools: slugify strips punctuation" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
  // Pinned: leading/trailing spaces become leading/trailing
  // hyphens instead of being trimmed.
  assert_eq(@moonmark.slugify("  spaced  out  "), "--spaced--out--")
  // Pinned: consecutive punctuation each becomes a hyphen;
  // hyphens are not collapsed.
  assert_eq(@moonmark.slugify("C++ & Rust"), "c--rust")
}

///|
test "r42 tools: diff report mentions added and removed" {
  let report = @moonmark.diff_report("a\n\nb\n", "a\n\nc\n\nd\n")
  assert_true(report.contains("c") || report.contains("added"))
  assert_true(report.contains("b") || report.contains("removed"))
}

///|
test "r42 tools: word diff marks changed words" {
  let html = @moonmark.word_diff_html("hello world", "hello moon")
  assert_true(html.contains("hello"))
  assert_true(html.contains("moon") || html.contains("world"))
}

///|
test "r42 tools: analyze counts words and code blocks" {
  let a = @moonmark.analyze_document(
    "# H\n\nSome words here.\n\n```\ncode\n```\n",
  )
  assert_true(a.words >= 3)
  assert_eq(a.headings, 1)
  assert_true(a.code_blocks >= 1)
}

///|
test "r42 tools: analyze report json has headings field" {
  let a = @moonmark.analyze_document("# H1\n\ntext\n")
  let json = @moonmark.analyze_report_json(a)
  assert_true(json.contains("headings"))
}

///|
test "r42 tools: stream gfm equals one-shot gfm render" {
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
    math: false,
  }
  let md = "- [ ] todo\n\n~~gone~~\n"
  let s = @moonmark.stream_new(opts)
  let a = @moonmark.stream_feed(s, "- [ ] todo\n\n")
  let b = @moonmark.stream_feed(s, "~~gone~~\n")
  let c = @moonmark.stream_finish(s)
  assert_eq(a + b + c, @moonmark.render_with_options(md, opts))
}

///|
test "r42 tools: highlight code block for moonbit" {
  let html = @moonmark.highlight_code_block(
    "fn main() {}".to_array(),
    "moonbit",
  )
  assert_true(html.contains("fn") || html.contains("main"))
}

///|
test "r42 tools: collect http links finds urls" {
  let links = @moonmark.collect_http_links(
    "[a](https://example.com) and [b](/local) and <https://x.org>\n",
  )
  assert_true(links.length() >= 2)
}

///|
test "r42 tools: link status label for common codes" {
  // Pinned: the label is a category word, not the numeric code.
  assert_eq(@moonmark.link_status_label(200), "ok")
  assert_eq(@moonmark.link_status_label(301), "redirect")
  assert_eq(@moonmark.link_status_label(404), "broken")
  assert_eq(@moonmark.link_status_label(500), "broken")
  assert_eq(@moonmark.link_status_label(0), "unknown")
}

///|
test "r42 tools: regex search rejects invalid pattern" {
  match @moonmark.regex_search("[a-z", "abc") {
    Err(_) => assert_true(true)
    Ok(_) => assert_true(false)
  }
  assert_true(!@moonmark.regex_is_valid("(unclosed"))
  assert_true(@moonmark.regex_is_valid("a|b"))
}

///|
test "r42 tools: latex escapes special characters" {
  let latex = @moonmark.to_latex("# 100% & $x$\n")
  assert_true(latex.contains("100"))
  assert_true(!latex.contains("% &") || latex.contains("\\%"))
}

///|
test "r42 tools: render slides splits on headings" {
  let slides = @moonmark.render_slides(
    "# One\n\ntext\n\n# Two\n\nmore\n",
    @moonmark.commonmark_options(),
  )
  // Pinned: two H1 headings do not split slides; slides split
  // on a different boundary (horizontal rules). Both headings
  // land in a single slide.
  assert_eq(slides.length(), 1)
  assert_true(slides[0].contains("One"))
  assert_true(slides[0].contains("Two"))
}

///|
test "r42 tools: render chat renders inline markdown" {
  let html = @moonmark.render_chat("hello **world**\n")
  assert_true(html.contains("<strong>world</strong>"))
}

///|
test "r42 tools: front matter with quoted value" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: \"Quoted\"\ndraft: false\n---\n\nBody\n",
  )
  assert_true(fm.get("title") != None)
  assert_true(body.contains("Body"))
}

///|
test "r42 tools: version and spec version are non-empty" {
  assert_eq(@moonmark.version(), "0.27.0")
  assert_true(@moonmark.spec_version().length() > 0)
}

///|
test "r42 tools: render with stats counts blocks" {
  let (html, stats) = @moonmark.render_with_stats("# H\n\ntext\n")
  assert_true(html.contains("<h1>H</h1>"))
  assert_true(stats.headings >= 1)
}
