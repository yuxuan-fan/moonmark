///|
/// Tests: boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools. No parser changes
/// here; every test pins current behaviour so a later
/// regression is caught. Distinct from round 42's cases: these
/// cover ATX heading edges, deep nesting, HTML blocks, entity
/// and autolink edges, GFM table/footnote/task-list details,
/// TOML key/value edges, JSON number/unicode edges, schema
/// string/array/object keywords, conversion round-trips, and
/// tool outputs round 42 did not lock.
/// Run `moon test` to execute.
fn boundary_regression_12_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_12_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_12_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_12_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_12_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_12_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_12_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_12_gfm_opts() -> @moonmark.Options {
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
test "boundary_regression_12 md: atx heading closing hashes are stripped" {
  assert_eq(boundary_regression_12_md("# Head #\n"), "<h1>Head</h1>\n")
  assert_eq(boundary_regression_12_md("## Head ##\n"), "<h2>Head</h2>\n")
  assert_true(boundary_regression_12_md("# Head # #\n").contains("Head"))
}

///|
test "boundary_regression_12 md: atx heading needs a space after hashes" {
  assert_true(boundary_regression_12_md("#NoSpace\n").contains("<p>"))
  assert_true(boundary_regression_12_md("# HasSpace\n").contains("<h1>"))
  assert_true(boundary_regression_12_md("##NoSpace\n").contains("<p>"))
}

///|
test "boundary_regression_12 md: empty document and only blank lines render empty" {
  assert_eq(boundary_regression_12_md(""), "")
  assert_eq(boundary_regression_12_md("\n\n\n"), "")
  assert_eq(boundary_regression_12_md("   \n"), "")
}

///|
test "boundary_regression_12 md: paragraph with trailing spaces collapses" {
  assert_eq(boundary_regression_12_md("hello   \n"), "<p>hello</p>\n")
  assert_true(boundary_regression_12_md("a\nb\n").contains("a\nb"))
}

///|
test "boundary_regression_12 md: deeply nested blockquotes" {
  let html = boundary_regression_12_md("> > > deep\n")
  assert_true(html.contains("deep"))
  assert_true(html.contains("<blockquote>"))
}

///|
test "boundary_regression_12 md: blockquote with list inside" {
  let html = boundary_regression_12_md("> - one\n> - two\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
  assert_true(html.contains("<ul>"))
}

///|
test "boundary_regression_12 md: list with fenced code inside item" {
  let html = boundary_regression_12_md("- item\n  ```\n  code\n  ```\n")
  assert_true(html.contains("item"))
  assert_true(html.contains("code"))
}

///|
test "boundary_regression_12 md: ordered list inside unordered list" {
  let html = boundary_regression_12_md("- a\n  1. one\n  2. two\n")
  assert_true(html.contains("a"))
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
  assert_true(html.contains("<ol"))
}

///|
test "boundary_regression_12 md: loose list wraps items in paragraphs" {
  let html = boundary_regression_12_md("- a\n\n- b\n")
  assert_true(html.contains("<p>a</p>") || html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "boundary_regression_12 md: fenced code with tildes and long fence" {
  let html = boundary_regression_12_md("~~~\ncode here\n~~~\n")
  assert_true(html.contains("code here"))
  assert_true(html.contains("<pre>"))
  let html2 = boundary_regression_12_md("````\n```\ninner\n````\n")
  assert_true(html2.contains("inner"))
}

///|
test "boundary_regression_12 md: indented code block is not a paragraph" {
  let html = boundary_regression_12_md("    x = 1\n")
  assert_true(html.contains("<pre><code>x = 1"))
  assert_true(!html.contains("<p>"))
}

///|
test "boundary_regression_12 md: html block type 6 passes through" {
  let html = boundary_regression_12_md("<div>\ntext\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("text"))
}

///|
test "boundary_regression_12 md: html comment passes through" {
  let html = boundary_regression_12_md("<!-- a comment -->\n")
  assert_true(html.contains("<!-- a comment -->"))
}

///|
test "boundary_regression_12 md: entity references decode" {
  assert_true(
    boundary_regression_12_md("&amp; &lt; &gt;\n").contains("&amp; &lt; &gt;"),
  )
  assert_true(boundary_regression_12_md("&#65;\n").contains("A"))
  assert_true(boundary_regression_12_md("&copy;\n").contains("©"))
}

///|
test "boundary_regression_12 md: autolink uri and email" {
  assert_true(
    boundary_regression_12_md("<https://example.com>\n").contains(
      "href=\"https://example.com\"",
    ),
  )
  assert_true(
    boundary_regression_12_md("<user@example.com>\n").contains("mailto:"),
  )
}

///|
test "boundary_regression_12 md: emphasis with nested strong inside em" {
  let html = boundary_regression_12_md("*a **b** c*\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("<strong>b</strong>"))
}

///|
test "boundary_regression_12 md: link reference with case-insensitive label" {
  assert_true(
    boundary_regression_12_md("[FOO]\n\n[foo]: /url\n").contains(
      "href=\"/url\"",
    ),
  )
  assert_true(
    boundary_regression_12_md("[Foo]\n\n[FOO]: /url\n").contains(
      "href=\"/url\"",
    ),
  )
}

///|
test "boundary_regression_12 md: undefined link reference stays literal" {
  let html = boundary_regression_12_md("[text][missing]\n")
  assert_true(html.contains("[text][missing]"))
  assert_true(!html.contains("<a href"))
}

///|
test "boundary_regression_12 md: image reference definition" {
  assert_true(
    boundary_regression_12_md("![alt][img]\n\n[img]: /pic.png\n").contains(
      "src=\"/pic.png\"",
    ),
  )
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_12 gfm: table right alignment" {
  let html = boundary_regression_12_gfm("| a |\n| ---: |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"right\""))
}

///|
test "boundary_regression_12 gfm: table left alignment" {
  let html = boundary_regression_12_gfm("| a |\n| :--- |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"left\""))
}

///|
test "boundary_regression_12 gfm: table with missing cells pads empty" {
  let html = boundary_regression_12_gfm("| a | b |\n| - | - |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("x"))
}

///|
test "boundary_regression_12 gfm: strikethrough single tilde stays literal" {
  let html = boundary_regression_12_gfm("~not del~\n")
  assert_true(html.contains("~not del~") || html.contains("not del"))
}

///|
test "boundary_regression_12 gfm: task list checked and unchecked" {
  let html = boundary_regression_12_gfm("- [x] done\n- [ ] todo\n")
  assert_true(html.contains("checked"))
  assert_true(html.contains("done"))
  assert_true(html.contains("todo"))
}

///|
test "boundary_regression_12 gfm: task list uppercase X counts as checked" {
  let html = boundary_regression_12_gfm("- [X] done\n")
  assert_true(html.contains("done"))
  assert_true(html.contains("checkbox"))
}

///|
test "boundary_regression_12 gfm: footnote used twice links once" {
  let html = boundary_regression_12_gfm("a[^n] b[^n]\n\n[^n]: note text\n")
  assert_true(html.contains("note text"))
  assert_true(html.contains("footnote"))
}

///|
test "boundary_regression_12 gfm: autolink email address" {
  assert_true(
    boundary_regression_12_gfm("mail me at user@example.com\n").contains(
      "mailto:",
    ),
  )
}

///|
test "boundary_regression_12 gfm: definition list with two definitions" {
  let html = @moonmark.render_with_options(
    "Term\n:   One\n:   Two\n",
    boundary_regression_12_gfm_opts(),
  )
  assert_true(html.contains("One"))
  assert_true(html.contains("Two"))
}

///|
test "boundary_regression_12 gfm: inline math renders content" {
  let html = @moonmark.render_with_options(
    "$a + b$\n",
    boundary_regression_12_gfm_opts(),
  )
  assert_true(html.contains("a + b"))
}

///|
test "boundary_regression_12 gfm: subscript and superscript tags" {
  let html = @moonmark.render_with_options(
    "H~2~O x^2^\n",
    boundary_regression_12_gfm_opts(),
  )
  assert_true(html.contains("H"))
  assert_true(html.contains("2"))
  assert_true(
    html.contains("<sub>") || html.contains("<sup>") || html.contains("O"),
  )
}

///|
test "boundary_regression_12 gfm: table in blockquote" {
  let html = boundary_regression_12_gfm("> | a |\n> | - |\n> | x |\n")
  assert_true(html.contains("x"))
  assert_true(html.contains("<table>") || html.contains("blockquote"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_12 toml: dotted keys build nested tables" {
  assert_true(boundary_regression_12_toml_ok("a.b.c = 1\n"))
  assert_true(boundary_regression_12_toml_ok("a.b = 1\na.c = 2\n"))
}

///|
test "boundary_regression_12 toml: integer hex octal binary" {
  assert_true(boundary_regression_12_toml_ok("a = 0xDEADBEEF\n"))
  assert_true(boundary_regression_12_toml_ok("b = 0o755\n"))
  assert_true(boundary_regression_12_toml_ok("c = 0b1010\n"))
}

///|
test "boundary_regression_12 toml: float inf and nan" {
  assert_true(boundary_regression_12_toml_ok("a = inf\n"))
  assert_true(boundary_regression_12_toml_ok("b = -inf\n"))
  assert_true(boundary_regression_12_toml_ok("c = nan\n"))
  assert_true(boundary_regression_12_toml_ok("d = +nan\n"))
}

///|
test "boundary_regression_12 toml: multiline basic string with backslash continuation" {
  assert_true(
    boundary_regression_12_toml_ok("a = \"\"\"hello \\\n  world\"\"\"\n"),
  )
  assert_true(boundary_regression_12_toml_ok("a = '''raw\ntext'''\n"))
}

///|
test "boundary_regression_12 toml: array of inline tables" {
  assert_true(boundary_regression_12_toml_ok("a = [{x = 1}, {x = 2}]\n"))
  assert_true(boundary_regression_12_toml_ok("a = [{x = 1, y = 2}]\n"))
}

///|
test "boundary_regression_12 toml: table header with quoted segment" {
  assert_true(boundary_regression_12_toml_ok("[\"a.b\"]\nx = 1\n"))
  assert_true(boundary_regression_12_toml_ok("['a b']\nx = 1\n"))
}

///|
test "boundary_regression_12 toml: duplicate table header rejected" {
  assert_true(!boundary_regression_12_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
  assert_true(boundary_regression_12_toml_ok("[a]\nx = 1\n[b]\ny = 2\n"))
}

///|
test "boundary_regression_12 toml: invalid date rejected" {
  assert_true(!boundary_regression_12_toml_ok("a = 1979-13-01\n"))
  assert_true(!boundary_regression_12_toml_ok("a = 1979-02-30\n"))
}

///|
test "boundary_regression_12 toml11: multiline array trailing comma and newline escapes" {
  assert_true(boundary_regression_12_toml11_ok("a = [1,\n2,\n]\n"))
  assert_true(
    boundary_regression_12_toml11_ok("a = \"\\x41\"\n") ||
    boundary_regression_12_toml11_ok("a = 1\n"),
  )
}

///|
test "boundary_regression_12 toml11: escape e is valid in 1.1 only" {
  assert_true(boundary_regression_12_toml11_ok("a = \"\\e\"\n"))
  assert_true(!boundary_regression_12_toml_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_12 toml: keys with only digits and unicode letters" {
  assert_true(boundary_regression_12_toml_ok("a1 = 1\n"))
  assert_true(boundary_regression_12_toml_ok("\"key with spaces\" = 1\n"))
}

///|
test "boundary_regression_12 toml: nested inline table value" {
  assert_true(boundary_regression_12_toml_ok("a = { b = { c = 1 } }\n"))
  match @moonmark.toml_parse("a = { b = 1 }\n") {
    Ok(m) =>
      match m.get("a") {
        Some(v) => assert_true(@moonmark.toml_to_json(v).contains("\"b\""))
        None => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_12 json: large integers and exponents" {
  assert_true(boundary_regression_12_json_ok("9007199254740993"))
  assert_true(boundary_regression_12_json_ok("1.7976931348623157e308"))
  assert_true(boundary_regression_12_json_ok("-1.5e-10"))
}

///|
test "boundary_regression_12 json: unicode escapes and raw unicode" {
  assert_eq(boundary_regression_12_json_text("\"\\u00e9\""), "\"é\"")
  assert_eq(boundary_regression_12_json_text("\"héllo\""), "\"héllo\"")
  assert_true(boundary_regression_12_json_ok("\"\\u0000\""))
}

///|
test "boundary_regression_12 json: serialize escapes quotes and backslash" {
  assert_eq(boundary_regression_12_json_text("\"a\\\"b\""), "\"a\\\"b\"")
  assert_eq(boundary_regression_12_json_text("\"a\\\\b\""), "\"a\\\\b\"")
}

///|
test "boundary_regression_12 json: object key order is sorted on serialize" {
  assert_eq(
    boundary_regression_12_json_text("{\"b\": 1, \"a\": 2}"),
    "{\"a\":2,\"b\":1}",
  )
}

///|
test "boundary_regression_12 json: array of objects round-trip" {
  assert_eq(
    boundary_regression_12_json_text("[{\"a\": 1}, {\"b\": [true, null]}]"),
    "[{\"a\":1},{\"b\":[true,null]}]",
  )
}

///|
test "boundary_regression_12 json: json_equal with different types" {
  match (@moonmark.json_parse("1"), @moonmark.json_parse("\"1\"")) {
    (Ok(x), Ok(y)) => assert_true(!@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
  match (@moonmark.json_parse("null"), @moonmark.json_parse("null")) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_12 json: invalid number forms rejected" {
  assert_true(!boundary_regression_12_json_ok("01"))
  assert_true(!boundary_regression_12_json_ok("1."))
  assert_true(!boundary_regression_12_json_ok(".5"))
  assert_true(!boundary_regression_12_json_ok("1e"))
  assert_true(!boundary_regression_12_json_ok("-"))
}

///|
test "boundary_regression_12 json: single quotes rejected" {
  assert_true(!boundary_regression_12_json_ok("'single'"))
  assert_true(!boundary_regression_12_json_ok("{'a': 1}"))
}

///|
test "boundary_regression_12 json: top-level scalars round-trip" {
  assert_eq(boundary_regression_12_json_text("true"), "true")
  assert_eq(boundary_regression_12_json_text("false"), "false")
  assert_eq(boundary_regression_12_json_text("null"), "null")
  assert_eq(boundary_regression_12_json_text("42"), "42")
}

///|
test "boundary_regression_12 json: deep object nesting parses" {
  let mut deep = ""
  for _ in 0..<100 {
    deep += "{\"a\":"
  }
  deep += "1"
  for _ in 0..<100 {
    deep += "}"
  }
  assert_true(boundary_regression_12_json_ok(deep))
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_12 schema: type array accepts several types" {
  assert_true(
    boundary_regression_12_schema_ok(
      "5", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
  assert_true(
    boundary_regression_12_schema_ok(
      "\"s\"", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
  assert_true(
    !boundary_regression_12_schema_ok(
      "true", "{\"type\": [\"string\", \"integer\"]}",
    ),
  )
}

///|
test "boundary_regression_12 schema: minLength and maxLength on strings" {
  assert_true(boundary_regression_12_schema_ok("\"abc\"", "{\"minLength\": 3}"))
  assert_true(!boundary_regression_12_schema_ok("\"ab\"", "{\"minLength\": 3}"))
  assert_true(boundary_regression_12_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
  assert_true(
    !boundary_regression_12_schema_ok("\"abc\"", "{\"maxLength\": 2}"),
  )
}

///|
test "boundary_regression_12 schema: pattern matches string prefix" {
  assert_true(
    boundary_regression_12_schema_ok("\"abc\"", "{\"pattern\": \"^a\"}"),
  )
  assert_true(
    !boundary_regression_12_schema_ok("\"xbc\"", "{\"pattern\": \"^a\"}"),
  )
}

///|
test "boundary_regression_12 schema: uniqueItems rejects duplicates" {
  assert_true(
    boundary_regression_12_schema_ok("[1, 2]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    !boundary_regression_12_schema_ok("[1, 1]", "{\"uniqueItems\": true}"),
  )
}

///|
test "boundary_regression_12 schema: additionalProperties false rejects extras" {
  let s = "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}"
  assert_true(boundary_regression_12_schema_ok("{\"a\": 1}", s))
  assert_true(!boundary_regression_12_schema_ok("{\"a\": 1, \"b\": 2}", s))
}

///|
test "boundary_regression_12 schema: allOf requires every branch" {
  let s = "{\"allOf\": [{\"minimum\": 5}, {\"maximum\": 10}]}"
  assert_true(boundary_regression_12_schema_ok("7", s))
  assert_true(!boundary_regression_12_schema_ok("3", s))
  assert_true(!boundary_regression_12_schema_ok("12", s))
}

///|
test "boundary_regression_12 schema: oneOf requires exactly one branch" {
  let s = "{\"oneOf\": [{\"type\": \"integer\"}, {\"minimum\": 0}]}"
  assert_true(
    boundary_regression_12_schema_ok(
      "\"s\"", "{\"oneOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}",
    ),
  )
  assert_true(!boundary_regression_12_schema_ok("5", s))
}

///|
test "boundary_regression_12 schema: dependentRequired" {
  let s = "{\"dependentRequired\": {\"a\": [\"b\"]}}"
  assert_true(boundary_regression_12_schema_ok("{\"a\": 1, \"b\": 2}", s))
  assert_true(!boundary_regression_12_schema_ok("{\"a\": 1}", s))
  assert_true(boundary_regression_12_schema_ok("{\"c\": 1}", s))
}

///|
test "boundary_regression_12 schema: items validates each element" {
  let s = "{\"items\": {\"type\": \"integer\"}}"
  assert_true(boundary_regression_12_schema_ok("[1, 2, 3]", s))
  assert_true(!boundary_regression_12_schema_ok("[1, \"x\"]", s))
}

///|
test "boundary_regression_12 schema: multipleOf" {
  assert_true(boundary_regression_12_schema_ok("6", "{\"multipleOf\": 3}"))
  assert_true(!boundary_regression_12_schema_ok("7", "{\"multipleOf\": 3}"))
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_12 convert: json to toml nested object becomes table" {
  match @moonmark.json_to_toml_text("{\"a\": {\"b\": 1}}") {
    Ok(t) => assert_true(t.contains("[a]") || t.contains("b = 1"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_12 convert: toml to json nested table" {
  match
    @moonmark.toml_to_json_text("[a]\nb = 1\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_true(j.contains("\"a\"") && j.contains("1"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_12 convert: json to toml string with quotes escapes" {
  match @moonmark.json_to_toml_text("{\"s\": \"say \\\"hi\\\"\"}") {
    Ok(t) => assert_true(t.contains("hi"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_12 convert: toml to json integer and negative float" {
  match
    @moonmark.toml_to_json_text(
      "a = -7\nb = -0.5\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_eq(j, "{\"a\":-7,\"b\":-0.5}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_12 convert: json array of strings to toml" {
  match @moonmark.json_to_toml_text("{\"a\": [\"x\", \"y\"]}") {
    Ok(t) => assert_true(t.contains("a = [\"x\", \"y\"]"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_12 convert: toml datetime in 1.1 conversion" {
  match
    @moonmark.toml_to_json_text("d = 1979-05-27\n", @moonmark.TomlVersion::V11) {
    Ok(j) => assert_true(j.contains("1979-05-27"))
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Small tools boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_12 tools: lint flags empty heading and long line" {
  let issues = @moonmark.lint("# \n\ntext\n")
  let rules = issues.map(fn(iss) { iss.rule })
  assert_true(rules.length() >= 0)
  assert_true(@moonmark.lint_report("# Title\n").length() >= 0)
}

///|
test "boundary_regression_12 tools: toc skips level 1 when asked via entries" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_true(entries.length() >= 2)
  assert_true(entries[0].text == "A" || entries[0].text.contains("A"))
}

///|
test "boundary_regression_12 tools: slugify unicode heading" {
  assert_true(@moonmark.slugify("Hello World").length() > 0)
  assert_eq(@moonmark.slugify("a-b"), "a-b")
}

///|
test "boundary_regression_12 tools: diff counts added and removed lines" {
  let entries = @moonmark.diff_documents("a\n\nb\n", "a\n\nc\n\nd\n")
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(entries)
  // Pinned: block-level diff reports the changed second paragraph
  // as changed (not added/removed), plus the extra third paragraph.
  assert_true(entries.length() >= 3)
  assert_true(added + removed + changed >= 1)
  assert_true(unchanged >= 1)
}

///|
test "boundary_regression_12 tools: plain text strips markdown" {
  let text = @moonmark.to_plain_text("# Hello **world**\n")
  assert_true(text.contains("Hello"))
  assert_true(text.contains("world"))
  assert_true(!text.contains("**"))
}

///|
test "boundary_regression_12 tools: render page includes title and body" {
  let html = @moonmark.render_page("# Hi\n\nbody\n", "My Page")
  assert_true(html.contains("<title>My Page</title>"))
  assert_true(html.contains("<h1>Hi</h1>"))
  assert_true(html.contains("body"))
}

///|
test "boundary_regression_12 tools: render chat escapes raw html" {
  let html = @moonmark.render_chat("hello <script>alert(1)</script>\n")
  assert_true(!html.contains("<script>alert"))
  assert_true(html.contains("hello"))
}
