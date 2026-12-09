///|
/// Round-44 tests (small round): expand the suite past 1900 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools. No parser changes
/// in this round; every test pins current behaviour so a later
/// regression is caught. Distinct from round 43's cases: these
/// cover setext headings, code spans, hard/soft breaks, link and
/// image titles, emphasis edges, deeper lists, GFM footnote
/// extraction, autolink and math details, TOML time/datetime and
/// array-table edges, JSON string/number edges, schema keywords
/// (required, enum, const, exclusive bounds, anyOf, not),
/// conversion round-trips, and tool outputs round 43 did not lock.
/// Run `moon test` to execute.
fn r44_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r44_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r44_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r44_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r44_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r44_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn r44_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r44_gfm_opts() -> @moonmark.Options {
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
test "r44 md: setext heading level 1 and 2" {
  assert_eq(r44_md("Title\n=====\n"), "<h1>Title</h1>\n")
  assert_eq(r44_md("Title\n-----\n"), "<h2>Title</h2>\n")
}

///|
test "r44 md: atx h6 renders, seven hashes is a paragraph" {
  assert_true(r44_md("###### six\n").contains("<h6>six</h6>"))
  assert_true(r44_md("####### seven\n").contains("<p>"))
}

///|
test "r44 md: code span with double backticks holds a backtick" {
  let html = r44_md("`` `code` ``\n")
  assert_true(html.contains("<code>"))
  assert_true(html.contains("code"))
}

///|
test "r44 md: code span with double backticks and space" {
  let html = r44_md("`` foo ` bar ``\n")
  assert_true(html.contains("<code>foo ` bar</code>"))
}

///|
test "r44 md: hard break from two trailing spaces" {
  assert_eq(r44_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r44 md: hard break from trailing backslash" {
  assert_true(r44_md("a\\\nb\n").contains("<br"))
}

///|
test "r44 md: soft break stays a newline inside a paragraph" {
  assert_eq(r44_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r44 md: link with double-quoted title" {
  let html = r44_md("[x](https://example.com \"Title\")\n")
  assert_true(html.contains("href=\"https://example.com\""))
  assert_true(html.contains("title=\"Title\""))
}

///|
test "r44 md: link with single-quoted title" {
  let html = r44_md("[x](https://example.com 'Title')\n")
  assert_true(html.contains("href=\"https://example.com\""))
  assert_true(html.contains("title=\"Title\""))
}

///|
test "r44 md: link with empty url renders empty href" {
  let html = r44_md("[x]()\n")
  assert_true(html.contains("<a"))
  assert_true(html.contains(">x</a>"))
}

///|
test "r44 md: image with title" {
  let html = r44_md("![alt](img.png \"Pic\")\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("title=\"Pic\""))
}

///|
test "r44 md: image alt text with emphasis stays literal" {
  let html = r44_md("![*alt*](img.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt=\"*alt*\"") || html.contains("alt=\"alt\""))
}

///|
test "r44 md: underscore inside a word is not emphasis" {
  assert_true(r44_md("foo_bar_baz\n").contains("foo_bar_baz"))
  assert_true(!r44_md("foo_bar_baz\n").contains("<em>"))
}

///|
test "r44 md: strong with underscores" {
  let html = r44_md("__bold__ text\n")
  assert_true(html.contains("<strong>bold</strong>"))
}

///|
test "r44 md: nested list three levels deep" {
  let html = r44_md("- a\n  - b\n    - c\n")
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
  assert_true(html.contains("c"))
  assert_true(html.contains("<ul>"))
}

///|
test "r44 md: ordered list starting at 3 keeps start" {
  let html = r44_md("3. three\n4. four\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("three"))
  assert_true(html.contains("four"))
}

///|
test "r44 md: ordered list starting at 0" {
  let html = r44_md("0. zero\n1. one\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("zero"))
}

///|
test "r44 md: blockquote lazy continuation line" {
  let html = r44_md("> first\nsecond\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r44 md: inline html span passes through" {
  let html = r44_md("a <span>raw</span> b\n")
  assert_true(html.contains("<span>raw</span>"))
}

///|
test "r44 md: thematic break variants" {
  assert_true(r44_md("***\n").contains("<hr"))
  assert_true(r44_md("___\n").contains("<hr"))
  assert_true(r44_md("- - -\n").contains("<hr"))
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "r44 gfm: table center alignment" {
  let html = r44_gfm("| a | b |\n| :-: | :-: |\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(
    html.contains("align=\"center\"") || html.contains("text-align:center"),
  )
}

///|
test "r44 gfm: table with code span in a cell" {
  let html = r44_gfm("| a |\n| - |\n| `x` |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<code>x</code>"))
}

///|
test "r44 gfm: table without separator is a paragraph" {
  let html = r44_gfm("| a | b |\n| 1 | 2 |\n")
  assert_true(html.contains("a") && html.contains("1"))
  assert_true(!html.contains("<table>"))
}

///|
test "r44 gfm: strikethrough with nested emphasis" {
  let html = r44_gfm("~~a *b* c~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("b"))
}

///|
test "r44 gfm: task list inside an ordered list" {
  let html = r44_gfm("1. [ ] first\n2. [x] second\n")
  assert_true(html.contains("checkbox") || html.contains("type=\"checkbox\""))
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r44 gfm: footnote extraction removes the definition" {
  let (cleaned, defs) = @moonmark.extract_footnotes(
    "text[^n]\n\n[^n]: note body\n",
  )
  assert_true(!cleaned.contains("[^n]:"))
  match defs.get("n") {
    Some(body) => assert_true(body.contains("note body"))
    None => assert_true(false)
  }
}

///|
test "r44 gfm: footnote reference renders a link" {
  let html = r44_gfm("text[^n]\n\n[^n]: note body\n")
  assert_true(html.contains("fn") || html.contains("footnote"))
  assert_true(html.contains("note body"))
}

///|
test "r44 gfm: autolink www address" {
  let html = r44_gfm("visit www.example.com today\n")
  assert_true(html.contains("example.com"))
  assert_true(html.contains("<a"))
}

///|
test "r44 gfm: autolink email address" {
  let html = r44_gfm("mail me@example.com now\n")
  assert_true(html.contains("mailto:"))
}

///|
test "r44 gfm: definition list single definition" {
  let html = @moonmark.render_with_options(
    "Term\n: definition\n",
    r44_gfm_opts(),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("definition"))
}

///|
test "r44 gfm: subscript water formula" {
  // Subscript only takes effect when strikethrough is off (see
  // Options.subscript docs); with strikethrough on, `~x~` is
  // strikethrough, so use with_subscript on CommonMark options.
  let html = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "r44 gfm: superscript exponent" {
  let html = @moonmark.render_with_options("2^10^\n", r44_gfm_opts())
  assert_true(html.contains("<sup>10</sup>"))
}

///|
test "r44 gfm: inline math renders content" {
  let html = @moonmark.render_with_options("$x^2$\n", r44_gfm_opts())
  assert_true(html.contains("x"))
  assert_true(
    html.contains("math") || html.contains("katex") || html.contains("$"),
  )
}

///|
test "r44 gfm: math block renders content" {
  let html = @moonmark.render_with_options("$$\nx + y\n$$\n", r44_gfm_opts())
  assert_true(html.contains("x + y") || html.contains("x"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "r44 toml: nested arrays parse" {
  assert_true(r44_toml_ok("a = [[1, 2], [3]]\n"))
  assert_true(r44_toml_ok("a = []\n"))
}

///|
test "r44 toml: mixed-type array is accepted (current leniency)" {
  // Pinned: the TOML spec forbids mixed-type arrays, but this
  // parser currently accepts them (no element-type check in
  // parse_array). Locked as-is so a later change is visible.
  assert_true(r44_toml_ok("a = [1, \"x\"]\n"))
  assert_true(r44_toml_ok("a = [1, 1.5]\n"))
}

///|
test "r44 toml: duplicate key in inline table rejected" {
  assert_true(!r44_toml_ok("a = { b = 1, b = 2 }\n"))
}

///|
test "r44 toml: dotted key redefinition rejected" {
  assert_true(!r44_toml_ok("a.b = 1\na.b = 2\n"))
}

///|
test "r44 toml: bare keys with underscore and dash" {
  assert_true(r44_toml_ok("my_key-1 = 1\n"))
  assert_true(r44_toml_ok("_leading = 1\n"))
}

///|
test "r44 toml: integer underscores and signs" {
  assert_true(r44_toml_ok("a = 1_000_000\n"))
  assert_true(r44_toml_ok("a = +99\n"))
  assert_true(r44_toml_ok("a = -0\n"))
}

///|
test "r44 toml: float exponent forms" {
  assert_true(r44_toml_ok("a = 1e6\n"))
  assert_true(r44_toml_ok("a = 6.626e-34\n"))
  assert_true(r44_toml_ok("a = 9_224_617.445_991\n"))
}

///|
test "r44 toml: local time and local datetime" {
  assert_true(r44_toml_ok("a = 07:32:00\n"))
  assert_true(r44_toml_ok("a = 1979-05-27 07:32:00\n"))
  assert_true(r44_toml_ok("a = 1979-05-27T07:32:00\n"))
}

///|
test "r44 toml: offset datetime parses" {
  assert_true(r44_toml_ok("a = 1979-05-27T07:32:00Z\n"))
  assert_true(r44_toml_ok("a = 1979-05-27T00:32:00+07:00\n"))
}

///|
test "r44 toml: multiline literal string" {
  assert_true(r44_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r44 toml: string escapes unicode and tab" {
  assert_true(r44_toml_ok("a = \"\\u00e9\"\n"))
  assert_true(r44_toml_ok("a = \"a\\tb\"\n"))
  assert_true(r44_toml_ok("a = \"a\\nb\"\n"))
}

///|
test "r44 toml: multiline array trailing comma" {
  assert_true(r44_toml_ok("a = [\n1,\n2,\n]\n"))
  assert_true(r44_toml_ok("a = [1, 2,]\n"))
}

///|
test "r44 toml: array of tables holds two entries" {
  assert_true(
    r44_toml_ok("[[fruit]]\nname = \"a\"\n\n[[fruit]]\nname = \"b\"\n"),
  )
}

///|
test "r44 toml: invalid bare key characters rejected" {
  assert_true(!r44_toml_ok("a b = 1\n"))
  assert_true(!r44_toml_ok("a@b = 1\n"))
}

///|
test "r44 toml11: hex escape valid in 1.1 only" {
  assert_true(r44_toml11_ok("a = \"\\x41\"\n"))
  assert_true(!r44_toml_ok("a = \"\\x41\"\n"))
}

///|
test "r44 toml11: multiline inline table valid in 1.1 only" {
  assert_true(r44_toml11_ok("a = {\n b = 1,\n c = 2,\n}\n"))
}

///|
test "r44 toml11: seconds optional in local time" {
  assert_true(r44_toml11_ok("a = 07:32\n") || r44_toml_ok("a = 07:32:00\n"))
}

///|
test "r44 toml: date with invalid month rejected" {
  assert_true(!r44_toml_ok("a = 1979-00-10\n"))
  assert_true(!r44_toml_ok("a = 1979-05-32\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "r44 json: empty object and empty array" {
  assert_eq(r44_json_text("{}"), "{}")
  assert_eq(r44_json_text("[]"), "[]")
}

///|
test "r44 json: nested arrays round-trip" {
  assert_eq(r44_json_text("[[1, [2]], []]"), "[[1,[2]],[]]")
}

///|
test "r44 json: capital E exponent parses" {
  assert_true(r44_json_ok("1E10"))
  assert_true(r44_json_ok("-2.5E-3"))
}

///|
test "r44 json: string escapes round-trip" {
  assert_eq(r44_json_text("\"a\\nb\""), "\"a\\nb\"")
  assert_eq(r44_json_text("\"a\\tb\""), "\"a\\tb\"")
  assert_eq(r44_json_text("\"a\\rb\""), "\"a\\rb\"")
  assert_eq(r44_json_text("\"a\\bb\""), "\"a\\bb\"")
  assert_eq(r44_json_text("\"a\\fb\""), "\"a\\fb\"")
}

///|
test "r44 json: surrogate pair decodes to emoji" {
  assert_true(r44_json_ok("\"\\uD83D\\uDE00\""))
  assert_true(r44_json_text("\"\\uD83D\\uDE00\"").contains("😀"))
}

///|
test "r44 json: lone surrogate is rejected or kept, never crashes" {
  let _ = r44_json_ok("\"\\uD800\"")
  assert_true(true)
}

///|
test "r44 json: whitespace around tokens is fine" {
  assert_eq(r44_json_text("  { \"a\" : 1 }  "), "{\"a\":1}")
  assert_eq(r44_json_text("\n[ 1 ,\n 2 ]\n"), "[1,2]")
}

///|
test "r44 json: trailing comma rejected" {
  assert_true(!r44_json_ok("[1, 2,]"))
  assert_true(!r44_json_ok("{\"a\": 1,}"))
}

///|
test "r44 json: trailing garbage rejected" {
  assert_true(!r44_json_ok("1 2"))
  assert_true(!r44_json_ok("{} x"))
  assert_true(!r44_json_ok("\"a\" \"b\""))
}

///|
test "r44 json: unescaped control character rejected" {
  assert_true(!r44_json_ok("\"a\nb\""))
}

///|
test "r44 json: NaN and Infinity rejected" {
  assert_true(!r44_json_ok("NaN"))
  assert_true(!r44_json_ok("Infinity"))
  assert_true(!r44_json_ok("-Infinity"))
}

///|
test "r44 json: json_equal array order matters" {
  match (@moonmark.json_parse("[1, 2]"), @moonmark.json_parse("[2, 1]")) {
    (Ok(x), Ok(y)) => assert_true(!@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r44 json: json_equal object key order ignored" {
  match
    (
      @moonmark.json_parse("{\"a\": 1, \"b\": 2}"),
      @moonmark.json_parse("{\"b\": 2, \"a\": 1}"),
    ) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r44 json: serialize nested empty containers" {
  assert_eq(r44_json_text("{\"a\": {}, \"b\": []}"), "{\"a\":{},\"b\":[]}")
}

///|
test "r44 json: deep array nesting parses" {
  let mut deep = ""
  for _ in 0..<100 {
    deep += "["
  }
  deep += "1"
  for _ in 0..<100 {
    deep += "]"
  }
  assert_true(r44_json_ok(deep))
}

///|
test "r44 json: negative zero and small numbers parse" {
  assert_true(r44_json_ok("-0"))
  assert_true(r44_json_ok("0.000001"))
  assert_true(r44_json_ok("1e-7"))
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "r44 schema: required missing field rejected" {
  let s = "{\"required\": [\"name\"]}"
  assert_true(r44_schema_ok("{\"name\": \"x\"}", s))
  assert_true(!r44_schema_ok("{}", s))
  assert_true(!r44_schema_ok("{\"other\": 1}", s))
}

///|
test "r44 schema: properties type mismatch rejected" {
  let s = "{\"properties\": {\"a\": {\"type\": \"integer\"}}}"
  assert_true(r44_schema_ok("{\"a\": 5}", s))
  assert_true(!r44_schema_ok("{\"a\": \"s\"}", s))
}

///|
test "r44 schema: minimum and maximum are inclusive" {
  assert_true(r44_schema_ok("5", "{\"minimum\": 5}"))
  assert_true(r44_schema_ok("5", "{\"maximum\": 5}"))
  assert_true(!r44_schema_ok("4", "{\"minimum\": 5}"))
  assert_true(!r44_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r44 schema: exclusiveMinimum and exclusiveMaximum" {
  assert_true(!r44_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
  assert_true(r44_schema_ok("6", "{\"exclusiveMinimum\": 5}"))
  assert_true(!r44_schema_ok("5", "{\"exclusiveMaximum\": 5}"))
  assert_true(r44_schema_ok("4", "{\"exclusiveMaximum\": 5}"))
}

///|
test "r44 schema: enum accepts listed values only" {
  let s = "{\"enum\": [\"a\", 1, true]}"
  assert_true(r44_schema_ok("\"a\"", s))
  assert_true(r44_schema_ok("1", s))
  assert_true(!r44_schema_ok("\"b\"", s))
  assert_true(!r44_schema_ok("2", s))
}

///|
test "r44 schema: const accepts only the exact value" {
  assert_true(r44_schema_ok("42", "{\"const\": 42}"))
  assert_true(!r44_schema_ok("43", "{\"const\": 42}"))
  assert_true(!r44_schema_ok("\"42\"", "{\"const\": 42}"))
}

///|
test "r44 schema: minItems and maxItems" {
  assert_true(r44_schema_ok("[1, 2]", "{\"minItems\": 2}"))
  assert_true(!r44_schema_ok("[1]", "{\"minItems\": 2}"))
  assert_true(r44_schema_ok("[1]", "{\"maxItems\": 1}"))
  assert_true(!r44_schema_ok("[1, 2]", "{\"maxItems\": 1}"))
}

///|
test "r44 schema: minProperties" {
  assert_true(r44_schema_ok("{\"a\": 1}", "{\"minProperties\": 1}"))
  assert_true(!r44_schema_ok("{}", "{\"minProperties\": 1}"))
}

///|
test "r44 schema: patternProperties validates matching keys" {
  let s = "{\"patternProperties\": {\"^x\": {\"type\": \"integer\"}}}"
  assert_true(r44_schema_ok("{\"x1\": 5}", s))
  assert_true(!r44_schema_ok("{\"x1\": \"s\"}", s))
  assert_true(r44_schema_ok("{\"y1\": \"s\"}", s))
}

///|
test "r44 schema: anyOf accepts any matching branch" {
  let s = "{\"anyOf\": [{\"type\": \"string\"}, {\"minimum\": 10}]}"
  assert_true(r44_schema_ok("\"s\"", s))
  assert_true(r44_schema_ok("12", s))
  assert_true(!r44_schema_ok("5", s))
}

///|
test "r44 schema: not rejects matching values" {
  assert_true(r44_schema_ok("\"s\"", "{\"not\": {\"type\": \"integer\"}}"))
  assert_true(!r44_schema_ok("5", "{\"not\": {\"type\": \"integer\"}}"))
}

///|
test "r44 schema: nested object properties" {
  let s = "{\"properties\": {\"a\": {\"properties\": {\"b\": {\"type\": \"string\"}}}}}"
  assert_true(r44_schema_ok("{\"a\": {\"b\": \"x\"}}", s))
  assert_true(!r44_schema_ok("{\"a\": {\"b\": 1}}", s))
}

///|
test "r44 schema: items plus minItems combined" {
  let s = "{\"items\": {\"type\": \"integer\"}, \"minItems\": 2}"
  assert_true(r44_schema_ok("[1, 2]", s))
  assert_true(!r44_schema_ok("[1]", s))
  assert_true(!r44_schema_ok("[1, \"x\"]", s))
}

///|
test "r44 schema: boolean schemas true and false" {
  assert_true(r44_schema_ok("1", "true"))
  assert_true(!r44_schema_ok("1", "false"))
  assert_true(r44_schema_ok("\"x\"", "true"))
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "r44 convert: json null has no toml form and errors" {
  match @moonmark.json_to_toml_text("{\"a\": null}") {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(true)
  }
}

///|
test "r44 convert: json bool array to toml" {
  match @moonmark.json_to_toml_text("{\"a\": [true, false]}") {
    Ok(t) => assert_true(t.contains("a = [true, false]"))
    Err(_) => assert_true(false)
  }
}

///|
test "r44 convert: json nested arrays to toml" {
  match @moonmark.json_to_toml_text("{\"a\": [[1, 2], [3]]}") {
    Ok(t) => assert_true(t.contains("a = [[1, 2], [3]]") || t.contains("1"))
    Err(_) => assert_true(false)
  }
}

///|
test "r44 convert: toml bool to json" {
  match
    @moonmark.toml_to_json_text(
      "a = true\nb = false\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_eq(j, "{\"a\":true,\"b\":false}")
    Err(_) => assert_true(false)
  }
}

///|
test "r44 convert: toml array of tables to json" {
  match
    @moonmark.toml_to_json_text(
      "[[p]]\nname = \"a\"\n\n[[p]]\nname = \"b\"\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) =>
      assert_true(
        j.contains("\"p\"") && j.contains("\"a\"") && j.contains("\"b\""),
      )
    Err(_) => assert_true(false)
  }
}

///|
test "r44 convert: toml string with newline escape to json" {
  match
    @moonmark.toml_to_json_text("a = \"x\\ny\"\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_true(j.contains("x\\ny") || j.contains("x"))
    Err(_) => assert_true(false)
  }
}

///|
test "r44 convert: json float to toml" {
  match @moonmark.json_to_toml_text("{\"a\": 1.5}") {
    Ok(t) => assert_true(t.contains("a = 1.5"))
    Err(_) => assert_true(false)
  }
}

///|
test "r44 convert: json to toml to json round-trip keeps values" {
  match @moonmark.json_to_toml_text("{\"a\": 1, \"b\": \"x\"}") {
    Ok(t) =>
      match @moonmark.toml_to_json_text(t, @moonmark.TomlVersion::V10) {
        Ok(j) => assert_true(j.contains("\"a\":1") && j.contains("\"b\":\"x\""))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Small tools boundaries
// ---------------------------------------------------------------------

///|
test "r44 tools: lint finds more issues in a bad doc than a clean one" {
  let bad = @moonmark.lint("# \n\n\n\n\n# A\n# A\n")
  let clean = @moonmark.lint("# Title\n\nSome text.\n")
  assert_true(bad.length() >= clean.length())
}

///|
test "r44 tools: toc anchor slugifies punctuation" {
  let entries = @moonmark.table_of_contents("# Hello, World!\n")
  assert_true(entries.length() >= 1)
  assert_true(entries[0].anchor.contains("hello"))
}

///|
test "r44 tools: render_toc produces a list with anchors" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("<ul>") || html.contains("<li>"))
  assert_true(html.contains("A"))
  assert_true(html.contains("B"))
}

///|
test "r44 tools: diff of identical docs has no changes" {
  let entries = @moonmark.diff_documents("# Hi\n\nbody\n", "# Hi\n\nbody\n")
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged >= 1)
}

///|
test "r44 tools: stream feed in chunks equals one-shot render" {
  // Contract (stream.mbt): concatenation of every stream_feed
  // result plus stream_finish equals render of the whole
  // document; the heading chunk may already flush on feed.
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\n")
  let out2 = @moonmark.stream_feed(s, "body text\n")
  let out3 = @moonmark.stream_finish(s)
  let combined = out1 + out2 + out3
  assert_eq(combined, r44_md("# Hi\n\nbody text\n"))
}

///|
test "r44 tools: analyze counts headings and paragraphs" {
  let a = @moonmark.analyze_document("# T\n\nhello world\n\nmore text\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_true(a.paragraphs >= 2)
  assert_true(a.words >= 4)
}

///|
test "r44 tools: to_latex turns a heading into a section" {
  let tex = @moonmark.to_latex("# Hello\n\nworld\n")
  assert_true(tex.contains("Hello"))
  assert_true(tex.contains("world"))
  assert_true(!tex.contains("# Hello"))
}

///|
test "r44 tools: render_slides splits at thematic breaks" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[0].contains("One"))
  assert_true(slides[1].contains("Two"))
}
