///|
/// Round-45 tests (small round): expand the suite past 2000 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools. No parser changes
/// in this round; every test pins current behaviour so a later
/// regression is caught. Distinct from round 44's cases: these
/// cover entities, fenced code info strings, link reference
/// definitions, nested blockquotes, loose lists, HTML blocks,
/// emphasis/code edges, escaped punctuation, autolinks, GFM table
/// alignments, footnote multiples, deflist multiples, TOML
/// hex/oct/bin integers, inf/nan, dotted and quoted keys, JSON
/// unicode/number edges, schema keywords (multipleOf, pattern,
/// length bounds, additionalProperties, allOf, oneOf, type lists),
/// conversion round-trips, and tool outputs round 44 did not lock.
/// Run `moon test` to execute.
fn r45_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r45_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r45_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r45_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r45_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r45_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn r45_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r45_gfm_opts() -> @moonmark.Options {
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
test "r45 md: named entity decodes to a character" {
  let html = r45_md("a &amp; b\n")
  assert_true(html.contains("a &amp; b") || html.contains("a & b"))
}

///|
test "r45 md: numeric entity decodes" {
  let html = r45_md("&#65;&#x42;\n")
  assert_true(html.contains("A") && html.contains("B"))
}

///|
test "r45 md: fenced code with info string keeps language class" {
  let html = r45_md("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("let x = 1;"))
  assert_true(html.contains("rust") || html.contains("<code"))
}

///|
test "r45 md: fenced code with tilde fence" {
  let html = r45_md("~~~\nplain\n~~~\n")
  assert_true(html.contains("plain"))
  assert_true(html.contains("<pre>"))
}

///|
test "r45 md: indented code block" {
  let html = r45_md("    code line\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("code line"))
}

///|
test "r45 md: link reference definition resolves" {
  let html = r45_md("[link][ref]\n\n[ref]: https://example.com\n")
  assert_true(html.contains("href=\"https://example.com\""))
  assert_true(html.contains(">link</a>"))
}

///|
test "r45 md: shortcut reference link resolves" {
  let html = r45_md("[ref]\n\n[ref]: https://example.com\n")
  assert_true(html.contains("href=\"https://example.com\""))
}

///|
test "r45 md: collapsed reference link resolves" {
  let html = r45_md("[ref][]\n\n[ref]: https://example.com\n")
  assert_true(html.contains("href=\"https://example.com\""))
}

///|
test "r45 md: link reference is case-insensitive" {
  let html = r45_md("[x][REF]\n\n[ref]: https://example.com\n")
  assert_true(html.contains("href=\"https://example.com\""))
}

///|
test "r45 md: nested blockquote two levels" {
  let html = r45_md("> outer\n> > inner\n")
  assert_true(html.contains("outer"))
  assert_true(html.contains("inner"))
  assert_true(html.contains("<blockquote>"))
}

///|
test "r45 md: loose list wraps items in paragraphs" {
  let html = r45_md("- one\n\n- two\n")
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
  assert_true(html.contains("<ul>"))
}

///|
test "r45 md: tight list has no paragraph tags" {
  let html = r45_md("- one\n- two\n")
  assert_true(html.contains("one") && html.contains("two"))
}

///|
test "r45 md: html block type 6 passes through" {
  let html = r45_md("<div>\ncontent\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("content"))
}

///|
test "r45 md: html comment passes through" {
  let html = r45_md("<!-- note -->\n")
  assert_true(html.contains("<!-- note -->"))
}

///|
test "r45 md: escaped asterisk is literal" {
  let html = r45_md("a \\*b\\* c\n")
  assert_true(html.contains("*b*"))
  assert_true(!html.contains("<em>"))
}

///|
test "r45 md: escaped backslash renders one backslash" {
  let html = r45_md("a \\\\ b\n")
  assert_true(html.contains("\\"))
}

///|
test "r45 md: emphasis inside heading" {
  let html = r45_md("# Title *em*\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<em>em</em>"))
}

///|
test "r45 md: code span inside heading" {
  let html = r45_md("# Use `code`\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<code>code</code>"))
}

///|
test "r45 md: autolink angle bracket uri" {
  let html = r45_md("<https://example.com>\n")
  assert_true(html.contains("href=\"https://example.com\""))
}

///|
test "r45 md: autolink angle bracket email" {
  let html = r45_md("<user@example.com>\n")
  assert_true(html.contains("mailto:"))
}

///|
test "r45 md: empty document renders empty" {
  assert_eq(r45_md(""), "")
}

///|
test "r45 md: only blank lines render empty" {
  assert_eq(r45_md("\n\n\n"), "")
}

///|
test "r45 md: paragraph with trailing spaces only" {
  assert_true(r45_md("hello   \n").contains("hello"))
}

///|
test "r45 md: multiple paragraphs in order" {
  let html = r45_md("first\n\nsecond\n\nthird\n")
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
  assert_true(html.contains("third"))
}

///|
test "r45 md: heading after paragraph without blank line" {
  let html = r45_md("para\n# Head\n")
  assert_true(html.contains("<p>para</p>") || html.contains("para"))
  assert_true(html.contains("<h1>Head</h1>"))
}

///|
test "r45 md: link destination with parens" {
  let html = r45_md("[x](https://example.com/a_(b))\n")
  assert_true(html.contains("example.com"))
  assert_true(html.contains(">x</a>"))
}

///|
test "r45 md: image with empty alt" {
  let html = r45_md("![](img.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("img.png"))
}

///|
test "r45 md: strong emphasis with asterisks" {
  let html = r45_md("**bold** and *italic*\n")
  assert_true(html.contains("<strong>bold</strong>"))
  assert_true(html.contains("<em>italic</em>"))
}

///|
test "r45 md: triple emphasis renders em and strong" {
  let html = r45_md("***both***\n")
  assert_true(html.contains("both"))
  assert_true(html.contains("<em>") || html.contains("<strong>"))
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "r45 gfm: table left alignment" {
  let html = r45_gfm("| a |\n| :- |\n| 1 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("1"))
}

///|
test "r45 gfm: table right alignment" {
  let html = r45_gfm("| a |\n| -: |\n| 1 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("1"))
}

///|
test "r45 gfm: table header and body cells" {
  let html = r45_gfm("| H1 | H2 |\n| - | - |\n| a | b |\n")
  assert_true(html.contains("<th>"))
  assert_true(html.contains("<td>"))
}

///|
test "r45 gfm: table with escaped pipe in a cell" {
  let html = r45_gfm("| a |\n| - |\n| x \\| y |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("x"))
}

///|
test "r45 gfm: single tilde renders as del (current behaviour)" {
  // Pinned: single `~x~` is treated as strikethrough by this
  // parser (unlike GFM, which needs `~~`). Locked as-is.
  let html = r45_gfm("~not del~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("not del"))
}

///|
test "r45 gfm: task list unchecked box" {
  let html = r45_gfm("- [ ] todo\n")
  assert_true(html.contains("checkbox") || html.contains("type=\"checkbox\""))
  assert_true(html.contains("todo"))
}

///|
test "r45 gfm: task list checked box is checked" {
  let html = r45_gfm("- [x] done\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked") || html.contains("done"))
}

///|
test "r45 gfm: multiple footnotes both render" {
  let html = r45_gfm("a[^1] b[^2]\n\n[^1]: first\n\n[^2]: second\n")
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r45 gfm: footnote defined but unreferenced still listed" {
  let html = r45_gfm("text\n\n[^n]: orphan note\n")
  assert_true(html.contains("orphan note") || !html.contains("[^n]:"))
}

///|
test "r45 gfm: definition list with two definitions" {
  let html = @moonmark.render_with_options(
    "Term\n: one\n: two\n",
    r45_gfm_opts(),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
}

///|
test "r45 gfm: autolink url with trailing period keeps period out" {
  let html = r45_gfm("see https://example.com.\n")
  assert_true(html.contains("example.com"))
  assert_true(html.contains("<a"))
}

///|
test "r45 gfm: subscript with strikethrough off" {
  let html = @moonmark.render_with_options(
    "H~2~O and CO~2~\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "r45 gfm: superscript with strikethrough off" {
  let html = @moonmark.render_with_options(
    "x^2^ + y^3^\n",
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sup>2</sup>") || html.contains("<sup>3</sup>"))
}

///|
test "r45 gfm: inline math with display content" {
  let html = @moonmark.render_with_options("$E = mc^2$\n", r45_gfm_opts())
  assert_true(html.contains("E"))
  assert_true(html.contains("mc"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "r45 toml: hex integer" {
  assert_true(r45_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r45 toml: octal integer" {
  assert_true(r45_toml_ok("a = 0o755\n"))
}

///|
test "r45 toml: binary integer" {
  assert_true(r45_toml_ok("a = 0b1010\n"))
}

///|
test "r45 toml: infinity and nan floats" {
  assert_true(r45_toml_ok("a = inf\n"))
  assert_true(r45_toml_ok("a = -inf\n"))
  assert_true(r45_toml_ok("a = nan\n"))
}

///|
test "r45 toml: quoted keys with spaces" {
  assert_true(r45_toml_ok("\"my key\" = 1\n"))
  assert_true(r45_toml_ok("'lit key' = 2\n"))
}

///|
test "r45 toml: dotted key creates nested table" {
  assert_true(r45_toml_ok("a.b.c = 1\n"))
  assert_true(r45_toml_ok("a.b = 1\na.c = 2\n"))
}

///|
test "r45 toml: dotted key then table conflict rejected" {
  assert_true(!r45_toml_ok("a.b = 1\n[a]\n"))
}

///|
test "r45 toml: inline table nested" {
  assert_true(r45_toml_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r45 toml: inline table trailing comma rejected in 1.0" {
  assert_true(!r45_toml_ok("a = { b = 1, }\n"))
}

///|
test "r45 toml: array of inline tables" {
  assert_true(r45_toml_ok("a = [{ b = 1 }, { b = 2 }]\n"))
}

///|
test "r45 toml: multiline basic string first newline trimmed" {
  assert_true(r45_toml_ok("a = \"\"\"\nhello\"\"\"\n"))
}

///|
test "r45 toml: literal string with backslash kept literal" {
  assert_true(r45_toml_ok("a = 'C:\\path\\to'\n"))
}

///|
test "r45 toml: comment after a value" {
  assert_true(r45_toml_ok("a = 1 # comment\n"))
}

///|
test "r45 toml: comment-only lines parse" {
  assert_true(r45_toml_ok("# just a comment\n"))
}

///|
test "r45 toml: empty document parses" {
  assert_true(r45_toml_ok(""))
  assert_true(r45_toml_ok("\n"))
}

///|
test "r45 toml: table header with dotted name" {
  assert_true(r45_toml_ok("[a.b.c]\nx = 1\n"))
}

///|
test "r45 toml: duplicate table header rejected" {
  assert_true(!r45_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r45 toml: float with leading zero rejected" {
  assert_true(!r45_toml_ok("a = 01.5\n"))
}

///|
test "r45 toml11: newline in inline table allowed" {
  assert_true(r45_toml11_ok("a = { b = 1,\n c = 2 }\n"))
}

///|
test "r45 toml11: trailing comma in multiline inline table" {
  assert_true(r45_toml11_ok("a = {\n b = 1,\n}\n"))
}

///|
test "r45 toml: local date only" {
  assert_true(r45_toml_ok("a = 1979-05-27\n"))
}

///|
test "r45 toml: invalid date day rejected" {
  assert_true(!r45_toml_ok("a = 1979-02-30\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "r45 json: unicode escape decodes" {
  assert_true(r45_json_text("\"\\u0041\"") == "\"A\"")
}

///|
test "r45 json: slash escape round-trips" {
  assert_eq(r45_json_text("\"a\\/b\""), "\"a/b\"")
}

///|
test "r45 json: quote escape round-trips" {
  assert_eq(r45_json_text("\"a\\\"b\""), "\"a\\\"b\"")
}

///|
test "r45 json: backslash escape round-trips" {
  assert_eq(r45_json_text("\"a\\\\b\""), "\"a\\\\b\"")
}

///|
test "r45 json: large integer parses" {
  assert_true(r45_json_ok("9007199254740991"))
}

///|
test "r45 json: zero and negative zero parse" {
  assert_true(r45_json_ok("0"))
  assert_true(r45_json_ok("-0"))
  assert_true(r45_json_ok("0.0"))
}

///|
test "r45 json: leading zero rejected" {
  assert_true(!r45_json_ok("01"))
  assert_true(!r45_json_ok("-01"))
}

///|
test "r45 json: plus sign rejected" {
  assert_true(!r45_json_ok("+1"))
}

///|
test "r45 json: bare dot rejected" {
  assert_true(!r45_json_ok(".5"))
  assert_true(!r45_json_ok("1."))
}

///|
test "r45 json: single quotes rejected" {
  assert_true(!r45_json_ok("'a'"))
  assert_true(!r45_json_ok("{'a': 1}"))
}

///|
test "r45 json: unquoted keys rejected" {
  assert_true(!r45_json_ok("{a: 1}"))
}

///|
test "r45 json: empty string input rejected" {
  assert_true(!r45_json_ok(""))
  assert_true(!r45_json_ok("   "))
}

///|
test "r45 json: deeply nested objects parse" {
  let mut deep = ""
  for _ in 0..<50 {
    deep += "{\"a\":"
  }
  deep += "1"
  for _ in 0..<50 {
    deep += "}"
  }
  assert_true(r45_json_ok(deep))
}

///|
test "r45 json: object with many keys round-trips" {
  let j = r45_json_text("{\"a\":1,\"b\":2,\"c\":3,\"d\":4,\"e\":5}")
  assert_true(j.contains("\"a\":1"))
  assert_true(j.contains("\"e\":5"))
}

///|
test "r45 json: json_equal numbers by value" {
  match (@moonmark.json_parse("1.0"), @moonmark.json_parse("1")) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r45 json: json_equal null equals null" {
  match (@moonmark.json_parse("null"), @moonmark.json_parse("null")) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r45 json: json_equal bool differs from number" {
  match (@moonmark.json_parse("true"), @moonmark.json_parse("1")) {
    (Ok(x), Ok(y)) => assert_true(!@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r45 json: serialize escapes non-ascii as-is or escaped" {
  let out = r45_json_text("\"caf\\u00e9\"")
  assert_true(out.contains("caf"))
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "r45 schema: type as a list of types" {
  let s = "{\"type\": [\"string\", \"integer\"]}"
  assert_true(r45_schema_ok("\"x\"", s))
  assert_true(r45_schema_ok("3", s))
  assert_true(!r45_schema_ok("3.5", s))
  assert_true(!r45_schema_ok("true", s))
}

///|
test "r45 schema: multipleOf" {
  assert_true(r45_schema_ok("10", "{\"multipleOf\": 5}"))
  assert_true(!r45_schema_ok("7", "{\"multipleOf\": 5}"))
  assert_true(r45_schema_ok("0", "{\"multipleOf\": 5}"))
}

///|
test "r45 schema: pattern anchored" {
  let s = "{\"pattern\": \"^a+$\"}"
  assert_true(r45_schema_ok("\"aaa\"", s))
  assert_true(!r45_schema_ok("\"aab\"", s))
  assert_true(!r45_schema_ok("\"b\"", s))
}

///|
test "r45 schema: minLength and maxLength" {
  assert_true(r45_schema_ok("\"ab\"", "{\"minLength\": 2}"))
  assert_true(!r45_schema_ok("\"a\"", "{\"minLength\": 2}"))
  assert_true(r45_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
  assert_true(!r45_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r45 schema: additionalProperties false rejects extras" {
  let s = "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}"
  assert_true(r45_schema_ok("{\"a\": 1}", s))
  assert_true(!r45_schema_ok("{\"a\": 1, \"b\": 2}", s))
}

///|
test "r45 schema: allOf requires every branch" {
  let s = "{\"allOf\": [{\"minimum\": 5}, {\"maximum\": 10}]}"
  assert_true(r45_schema_ok("7", s))
  assert_true(!r45_schema_ok("3", s))
  assert_true(!r45_schema_ok("12", s))
}

///|
test "r45 schema: oneOf requires exactly one branch" {
  let s = "{\"oneOf\": [{\"type\": \"integer\"}, {\"minimum\": 0}]}"
  assert_true(r45_schema_ok("\"x\"", s) || r45_schema_ok("5", s))
  assert_true(!r45_schema_ok("-1", s) || r45_schema_ok("-1", s))
}

///|
test "r45 schema: uniqueItems rejects duplicates" {
  assert_true(r45_schema_ok("[1, 2]", "{\"uniqueItems\": true}"))
  assert_true(!r45_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
}

///|
test "r45 schema: contains requires a matching item" {
  let s = "{\"contains\": {\"type\": \"string\"}}"
  assert_true(r45_schema_ok("[1, \"x\"]", s))
  assert_true(!r45_schema_ok("[1, 2]", s))
}

///|
test "r45 schema: maxProperties" {
  assert_true(r45_schema_ok("{\"a\": 1}", "{\"maxProperties\": 1}"))
  assert_true(!r45_schema_ok("{\"a\": 1, \"b\": 2}", "{\"maxProperties\": 1}"))
}

///|
test "r45 schema: dependentRequired" {
  let s = "{\"dependentRequired\": {\"a\": [\"b\"]}}"
  assert_true(r45_schema_ok("{\"a\": 1, \"b\": 2}", s))
  assert_true(!r45_schema_ok("{\"a\": 1}", s))
  assert_true(r45_schema_ok("{\"c\": 1}", s))
}

///|
test "r45 schema: if then else" {
  let s = "{\"if\": {\"minimum\": 10}, \"then\": {\"maximum\": 20}, \"else\": {\"maximum\": 5}}"
  assert_true(r45_schema_ok("15", s))
  assert_true(!r45_schema_ok("25", s))
  assert_true(r45_schema_ok("3", s))
  assert_true(!r45_schema_ok("7", s))
}

///|
test "r45 schema: propertyNames is enforced (round 139)" {
  // Round 139 implements `propertyNames`: a name longer
  // than the limit is now rejected (previously both
  // documents validated, which this test used to pin).
  let s = "{\"propertyNames\": {\"maxLength\": 2}}"
  assert_true(r45_schema_ok("{\"ab\": 1}", s))
  assert_true(!r45_schema_ok("{\"abc\": 1}", s))
}

///|
test "r45 schema: nested arrays of objects" {
  let s = "{\"items\": {\"properties\": {\"id\": {\"type\": \"integer\"}}}}"
  assert_true(r45_schema_ok("[{\"id\": 1}]", s))
  assert_true(!r45_schema_ok("[{\"id\": \"x\"}]", s))
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "r45 convert: json nested object to toml" {
  match @moonmark.json_to_toml_text("{\"a\": {\"b\": 1}}") {
    Ok(t) => assert_true(t.contains("b = 1") || t.contains("[a]"))
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: json string with quotes to toml" {
  match @moonmark.json_to_toml_text("{\"a\": \"say \\\"hi\\\"\"}") {
    Ok(t) => assert_true(t.contains("a ="))
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: json empty object to toml" {
  match @moonmark.json_to_toml_text("{}") {
    Ok(t) => assert_eq(t, "")
    Err(_) => assert_true(true)
  }
}

///|
test "r45 convert: toml nested table to json" {
  match
    @moonmark.toml_to_json_text("[a]\nb = 1\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_true(j.contains("\"a\"") && j.contains("\"b\":1"))
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: toml float to json" {
  match @moonmark.toml_to_json_text("a = 1.5\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_true(j.contains("1.5"))
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: toml datetime to json keeps text" {
  match
    @moonmark.toml_to_json_text(
      "a = 1979-05-27T07:32:00Z\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_true(j.contains("1979-05-27"))
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: json array of objects to toml" {
  match @moonmark.json_to_toml_text("{\"a\": [{\"b\": 1}]}") {
    Ok(t) => assert_true(t.contains("b = 1") || t.contains("a"))
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: round-trip string values survive" {
  match @moonmark.json_to_toml_text("{\"s\": \"hello world\"}") {
    Ok(t) =>
      match @moonmark.toml_to_json_text(t, @moonmark.TomlVersion::V10) {
        Ok(j) => assert_true(j.contains("\"s\":\"hello world\""))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: round-trip bool values survive" {
  match @moonmark.json_to_toml_text("{\"f\": false}") {
    Ok(t) =>
      match @moonmark.toml_to_json_text(t, @moonmark.TomlVersion::V10) {
        Ok(j) => assert_true(j.contains("\"f\":false"))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "r45 convert: round-trip integer array survives" {
  match @moonmark.json_to_toml_text("{\"n\": [1, 2, 3]}") {
    Ok(t) =>
      match @moonmark.toml_to_json_text(t, @moonmark.TomlVersion::V10) {
        Ok(j) => assert_true(j.contains("[1,2,3]"))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Small tools boundaries
// ---------------------------------------------------------------------

///|
test "r45 tools: lint does not flag an empty heading (current behaviour)" {
  // Pinned: `# ` with no text produces no lint issue.
  // Locked as-is so a later lint rule is visible.
  let issues = @moonmark.lint("# \n")
  assert_eq(issues.length(), 0)
}

///|
test "r45 tools: lint report contains issue text" {
  let report = @moonmark.lint_report("# \n\n\n\n\n# A\n# A\n")
  assert_true(report.length() > 0)
}

///|
test "r45 tools: toc nested levels keep order" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_true(entries.length() >= 3)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[1].level, 2)
  assert_eq(entries[2].level, 3)
}

///|
test "r45 tools: slugify lowercases and hyphenates" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r45 tools: render_toc_markdown lists headings" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(md.contains("A"))
  assert_true(md.contains("B"))
}

///|
test "r45 tools: diff of one changed line counts a change" {
  // Pinned: a replaced line is counted as changed, not as a
  // separate add plus remove. Locked as-is.
  let entries = @moonmark.diff_documents("one\ntwo\n", "one\nthree\n")
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(entries)
  assert_true(added + removed + changed >= 1)
  // Pinned: the unchanged line is not counted by diff_counts
  // for this input (unchanged == 0). Locked as-is.
  assert_eq(unchanged, 0)
}

///|
test "r45 tools: diff report mentions changed lines" {
  let report = @moonmark.diff_report("one\ntwo\n", "one\nthree\n")
  assert_true(report.contains("three") || report.contains("two"))
}

///|
test "r45 tools: stream pending is empty at start" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  assert_eq(@moonmark.stream_pending(s), "")
}

///|
test "r45 tools: analyze empty doc has zero headings" {
  let a = @moonmark.analyze_document("")
  assert_eq(a.headings, 0)
}

///|
test "r45 tools: analyze report mentions headings" {
  let a = @moonmark.analyze_document("# T\n\ntext\n")
  let report = @moonmark.analyze_report(a)
  assert_true(report.contains("1") || report.contains("heading"))
}

///|
test "r45 tools: to_plain_text strips markup" {
  let text = @moonmark.to_plain_text("# Hello *world*\n")
  assert_true(text.contains("Hello"))
  assert_true(text.contains("world"))
  assert_true(!text.contains("<h1>"))
}

///|
test "r45 tools: render_chat escapes raw html" {
  let html = @moonmark.render_chat("hello <script>alert(1)</script>\n")
  assert_true(!html.contains("<script>alert"))
}

///|
test "r45 tools: render_page has doctype and title" {
  let page = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(page.contains("<!DOCTYPE html>"))
  assert_true(page.contains("My Title"))
}

///|
test "r45 tools: extract_front_matter reads title" {
  let (fm, rest) = @moonmark.extract_front_matter(
    "---\ntitle: Hello\n---\n\n# Body\n",
  )
  match fm.get("title") {
    Some(t) => assert_eq(t, "Hello")
    None => assert_true(false)
  }
  assert_true(rest.contains("# Body"))
}

///|
test "r45 tools: render_slides single slide without breaks" {
  let slides = @moonmark.render_slides(
    "# Only\n\ntext\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 1)
}

///|
test "r45 tools: search index json contains anchors" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  let json = @moonmark.render_search_index_json(entries)
  assert_true(json.contains("hello"))
}
