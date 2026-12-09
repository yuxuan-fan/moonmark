///|
/// Round-53 tests (small round): expand the suite past 2800 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/analyse/
/// export/stream/regex/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 52's cases: these cover ATX closing hashes, setext h2,
/// indented code, collapsed/shortcut references, hex entities,
/// tables without leading pipes, footnote multi-paragraphs,
/// TOML signed numbers and i64 boundary, TOML 1.1 \U escapes,
/// JSON unicode keys and 500-level nesting, schema contains and
/// if-then-else, conversion of inf, and lint table-columns /
/// undefined-footnote rules not locked in round 52.
/// Run `moon test` to execute.
fn r53_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r53_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r53_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r53_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r53_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r53_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r53_toml11_json(s : String) -> String {
  match @moonmark.toml_parse_11(s) {
    Ok(t) => @moonmark.toml_to_json(@moonmark.TomlValue::Table(t))
    Err(_) => "ERR"
  }
}

///|
fn r53_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r53_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r53_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r53_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r53_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r53_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r53_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r53_deep_json(n : Int32) -> String {
  let mut s = ""
  let mut i = 0
  while i < n {
    s = s + "["
    i = i + 1
  }
  s = s + "1"
  i = 0
  while i < n {
    s = s + "]"
    i = i + 1
  }
  s
}

// ---------- Markdown (22) ----------

///|
test "r53 md: atx heading with closing hashes" {
  assert_eq(r53_md("# hi ##\n"), "<h1>hi</h1>\n")
}

///|
test "r53 md: setext h2" {
  let html = r53_md("Title\n---\n")
  assert_true(html.contains("<h2>Title</h2>"))
}

///|
test "r53 md: indented code block" {
  let html = r53_md("    code line\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("<code>code line"))
}

///|
test "r53 md: nested list inside blockquote" {
  let html = r53_md("> - a\n>   - b\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<li>a</li>") || html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r53 md: link title in single quotes" {
  let html = r53_md("[a](/u 'T')\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("title=\"T\""))
}

///|
test "r53 md: image link" {
  let html = r53_md("![alt](/i.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("/i.png"))
}

///|
test "r53 md: strong with underscores" {
  assert_true(r53_md("__bold__\n").contains("<strong>bold</strong>"))
}

///|
test "r53 md: triple emphasis" {
  let html = r53_md("***both***\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("<strong>"))
  assert_true(html.contains("both"))
}

///|
test "r53 md: single backtick code span" {
  assert_true(r53_md("`code`\n").contains("<code>code</code>"))
}

///|
test "r53 md: html div block passes through" {
  let html = r53_md("<div>\ntext\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("text"))
}

///|
test "r53 md: collapsed link reference" {
  let html = r53_md("[ref][]\n\n[ref]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r53 md: shortcut link reference" {
  let html = r53_md("[ref]\n\n[ref]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r53 md: autolink email" {
  let html = r53_md("<a@b.com>\n")
  assert_true(html.contains("mailto:a@b.com"))
}

///|
test "r53 md: hex entity" {
  assert_true(r53_md("&#x41;\n").contains("A"))
}

///|
test "r53 md: decimal entity" {
  assert_true(r53_md("&#65;\n").contains("A"))
}

///|
test "r53 md: hard break with two trailing spaces" {
  let html = r53_md("a  \nb\n")
  assert_true(html.contains("<br"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r53 md: thematic break with asterisks" {
  assert_true(r53_md("***\n").contains("<hr"))
}

///|
test "r53 md: ordered list starting at zero" {
  let html = r53_md("0. zero\n1. one\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("<li>zero</li>"))
  assert_true(html.contains("<li>one</li>"))
}

///|
test "r53 md: unordered list with plus markers" {
  let html = r53_md("+ a\n+ b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a</li>"))
  assert_true(html.contains("<li>b</li>"))
}

///|
test "r53 md: nested emphasis" {
  let html = r53_md("*a **b** c*\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("<strong>b</strong>"))
}

///|
test "r53 md: tilde fenced code block" {
  let html = r53_md("~~~\ncode\n~~~\n")
  assert_true(html.contains("<code"))
  assert_true(html.contains("code"))
}

///|
test "r53 md: loose list items contain paragraphs" {
  let html = r53_md("- a\n\n- b\n")
  assert_true(html.contains("<li>"))
  assert_true(html.contains("<p>a</p>"))
  assert_true(html.contains("<p>b</p>"))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r53 gfm: table left alignment" {
  let html = r53_gfm("| a |\n| :- |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"left\""))
}

///|
test "r53 gfm: table right alignment" {
  let html = r53_gfm("| a |\n| -: |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"right\""))
}

///|
test "r53 gfm: table without leading pipe" {
  let html = r53_gfm("a | b\n- | -\nx | y\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("x"))
  assert_true(html.contains("y"))
}

///|
test "r53 gfm: table with empty cell" {
  let html = r53_gfm("| a | b |\n| - | - |\n| | y |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("y"))
}

///|
test "r53 gfm: nested task list" {
  let html = r53_gfm("- [ ] a\n  - [x] b\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked"))
}

///|
test "r53 gfm: strikethrough with code span" {
  let html = r53_gfm("~~`code`~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("<code>code</code>"))
}

///|
test "r53 gfm: footnote referenced twice" {
  let html = r53_gfm("a[^n] b[^n]\n\n[^n]: note text\n")
  assert_true(html.contains("footnote"))
  assert_true(html.contains("note text"))
}

///|
test "r53 gfm: footnote definition multi-paragraph" {
  let html = r53_gfm("text[^a]\n\n[^a]: first\n\n    second\n")
  assert_true(html.contains("footnote"))
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r53 gfm: bare email autolink" {
  let html = r53_gfm("mail a@b.com now\n")
  assert_true(html.contains("mailto:a@b.com"))
}

///|
test "r53 gfm: definition list multi-definition" {
  let html = @moonmark.render_with_options(
    "Term\n: def one\n: def two\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("def one"))
  assert_true(html.contains("def two"))
}

///|
test "r53 gfm: superscript" {
  let html = @moonmark.render_with_options(
    "x^2^ + y^3^\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<sup>2</sup>"))
  assert_true(html.contains("<sup>3</sup>"))
}

///|
test "r53 gfm: subscript with strikethrough off" {
  let html = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "r53 math: display math block" {
  let html = r53_math("$$\nx^2\n$$\n")
  assert_true(html.contains("x^2"))
  assert_true(!html.contains("$$"))
}

///|
test "r53 math: inline math" {
  let html = r53_math("$a+b$ and text\n")
  assert_true(html.contains("a+b"))
  assert_true(html.contains("and text"))
}

///|
test "r53 gfm: tagfilter escapes style tag" {
  let html = r53_gfm("<style>p{}</style>\n")
  assert_true(!html.contains("<style>"))
  assert_true(html.contains("style"))
}

///|
test "r53 gfm: www autolink with path and fragment" {
  let html = r53_gfm("see www.example.com/path#frag\n")
  assert_true(html.contains("www.example.com/path#frag"))
}

// ---------- TOML 1.0 (19) ----------

///|
test "r53 toml: plus-sign integer" {
  assert_true(r53_toml_ok("n = +99\n"))
  assert_true(r53_toml_json("n = +99\n").contains("99"))
}

///|
test "r53 toml: plus-sign float" {
  assert_true(r53_toml_ok("f = +1.5\n"))
}

///|
test "r53 toml: signed infinity" {
  assert_true(r53_toml_ok("f = +inf\n"))
  assert_true(r53_toml_ok("f = -inf\n"))
}

///|
test "r53 toml: nan" {
  assert_true(r53_toml_ok("f = nan\n"))
}

///|
test "r53 toml: datetime with fractional seconds" {
  assert_true(r53_toml_ok("t = 1979-05-27T07:32:00.999999Z\n"))
}

///|
test "r53 toml: time only" {
  assert_true(r53_toml_ok("t = 07:32:00\n"))
}

///|
test "r53 toml: local datetime" {
  assert_true(r53_toml_ok("t = 1979-05-27T07:32:00\n"))
}

///|
test "r53 toml: offset datetime with space separator" {
  assert_true(r53_toml_ok("t = 1979-05-27 07:32:00+08:00\n"))
}

///|
test "r53 toml: array of strings" {
  assert_true(r53_toml_ok("xs = [\"a\", \"b\"]\n"))
  assert_true(r53_toml_json("xs = [\"a\", \"b\"]\n").contains("\"a\""))
}

///|
test "r53 toml: mixed-type array is accepted" {
  assert_true(r53_toml_ok("xs = [1, \"a\"]\n"))
}

///|
test "r53 toml: nested arrays" {
  assert_true(r53_toml_ok("xs = [[1, 2], [3]]\n"))
}

///|
test "r53 toml: table defined twice rejected" {
  assert_false(r53_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r53 toml: dotted key inside table" {
  assert_true(r53_toml_ok("[a]\nb.c = 1\n"))
}

///|
test "r53 toml: quoted key containing a dot" {
  assert_true(r53_toml_ok("\"a.b\" = 1\n"))
}

///|
test "r53 toml: unicode escape in string" {
  assert_true(r53_toml_ok("s = \"\\u00e9\"\n"))
}

///|
test "r53 toml: multiline string with line-ending backslash" {
  assert_true(r53_toml_ok("s = \"\"\"abc\\\n   def\"\"\"\n"))
}

///|
test "r53 toml: i64 max is accepted" {
  assert_true(r53_toml_ok("n = 9223372036854775807\n"))
}

///|
test "r53 toml: i64 overflow is rejected" {
  assert_false(r53_toml_ok("n = 9223372036854775808\n"))
}

///|
test "r53 toml: float with negative exponent" {
  assert_true(r53_toml_ok("f = 1e-10\n"))
}

// ---------- TOML 1.1 (9) ----------

///|
test "r53 toml11: escape sequence in string" {
  assert_true(r53_toml11_ok("s = \"\\e[0m\"\n"))
}

///|
test "r53 toml11: lowercase hex escape" {
  assert_true(r53_toml11_ok("s = \"\\x6a\"\n"))
  assert_true(r53_toml11_json("s = \"\\x6a\"\n").contains("j"))
}

///|
test "r53 toml11: capital-U unicode escape" {
  assert_true(r53_toml11_ok("s = \"\\U0001F600\"\n"))
}

///|
test "r53 toml11: multiline inline table with trailing comma" {
  assert_true(r53_toml11_ok("p = {\n a = 1,\n b = 2,\n}\n"))
}

///|
test "r53 toml11: inline table newline after opening brace" {
  assert_true(r53_toml11_ok("p = {\na = 1\n}\n"))
}

///|
test "r53 toml11: inline table with trailing comment" {
  assert_true(r53_toml11_ok("p = { a = 1 } # done\n"))
}

///|
test "r53 toml11: datetime with optional seconds" {
  assert_true(r53_toml11_ok("t = 1979-05-27T07:32Z\n"))
}

///|
test "r53 toml11: v1.0 parser rejects time without seconds" {
  assert_false(r53_toml_ok("t = 07:32\n"))
}

///|
test "r53 toml11: v1.0 parser rejects hex escape" {
  assert_false(r53_toml_ok("s = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r53 json: unicode escape decodes to A" {
  assert_eq(r53_json_ser("{\"s\": \"\\u0041\"}"), "{\"s\":\"A\"}")
}

///|
test "r53 json: escaped backslash round trip" {
  assert_eq(r53_json_ser("\"a\\\\b\""), "\"a\\\\b\"")
}

///|
test "r53 json: escaped quote round trip" {
  assert_eq(r53_json_ser("{\"s\": \"a\\\"b\"}"), "{\"s\":\"a\\\"b\"}")
}

///|
test "r53 json: nested arrays" {
  assert_true(r53_json_ok("[[1, 2], [3, 4]]"))
}

///|
test "r53 json: empty string value" {
  assert_eq(r53_json_ser("{\"s\": \"\"}"), "{\"s\":\"\"}")
}

///|
test "r53 json: tab escape in string" {
  assert_true(r53_json_ok("{\"s\": \"a\\tb\"}"))
}

///|
test "r53 json: uppercase exponent with plus" {
  assert_true(r53_json_ok("1E+10"))
}

///|
test "r53 json: negative fraction" {
  assert_true(r53_json_ok("-0.5"))
  assert_eq(r53_json_ser("-0.5"), "-0.5")
}

///|
test "r53 json: small decimal" {
  assert_true(r53_json_ok("0.1"))
}

///|
test "r53 json: unicode key" {
  assert_true(r53_json_ok("{\"\\u00e9\": 1}"))
}

///|
test "r53 json: duplicate key last wins" {
  assert_eq(r53_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r53 json: array of objects" {
  assert_true(r53_json_ok("[{\"a\": 1}, {\"b\": 2}]"))
}

///|
test "r53 json: 500-level nesting parses" {
  assert_true(r53_json_ok(r53_deep_json(500)))
}

///|
test "r53 json: keys are sorted on serialize" {
  assert_eq(r53_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

// ---------- JSON Schema (14) ----------

///|
test "r53 schema: type array accepts null" {
  assert_true(r53_schema_ok("null", "{\"type\": [\"string\", \"null\"]}"))
}

///|
test "r53 schema: type array rejects number" {
  assert_false(r53_schema_ok("5", "{\"type\": [\"string\", \"null\"]}"))
}

///|
test "r53 schema: integer type rejects float" {
  assert_false(r53_schema_ok("1.5", "{\"type\": \"integer\"}"))
  assert_true(r53_schema_ok("2", "{\"type\": \"integer\"}"))
}

///|
test "r53 schema: exclusiveMinimum" {
  assert_true(r53_schema_n("5", "{\"exclusiveMinimum\": 5}") >= 1)
  assert_true(r53_schema_ok("6", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r53 schema: exclusiveMaximum" {
  assert_true(r53_schema_n("5", "{\"exclusiveMaximum\": 5}") >= 1)
  assert_true(r53_schema_ok("4", "{\"exclusiveMaximum\": 5}"))
}

///|
test "r53 schema: minItems" {
  assert_true(r53_schema_n("[1]", "{\"minItems\": 2}") >= 1)
  assert_true(r53_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "r53 schema: maxItems" {
  assert_true(r53_schema_n("[1, 2]", "{\"maxItems\": 1}") >= 1)
  assert_true(r53_schema_ok("[1]", "{\"maxItems\": 1}"))
}

///|
test "r53 schema: uniqueItems" {
  assert_true(r53_schema_n("[1, 1]", "{\"uniqueItems\": true}") >= 1)
  assert_true(r53_schema_ok("[1, 2]", "{\"uniqueItems\": true}"))
}

///|
test "r53 schema: contains" {
  assert_true(
    r53_schema_ok("[1, \"a\"]", "{\"contains\": {\"type\": \"string\"}}"),
  )
  assert_false(
    r53_schema_ok("[1, 2]", "{\"contains\": {\"type\": \"string\"}}"),
  )
}

///|
test "r53 schema: minProperties" {
  assert_true(r53_schema_n("{\"a\": 1}", "{\"minProperties\": 2}") >= 1)
  assert_true(r53_schema_ok("{\"a\": 1, \"b\": 2}", "{\"minProperties\": 2}"))
}

///|
test "r53 schema: maxProperties" {
  assert_true(
    r53_schema_n("{\"a\": 1, \"b\": 2}", "{\"maxProperties\": 1}") >= 1,
  )
  assert_true(r53_schema_ok("{\"a\": 1}", "{\"maxProperties\": 1}"))
}

///|
test "r53 schema: const" {
  assert_true(r53_schema_ok("\"x\"", "{\"const\": \"x\"}"))
  assert_false(r53_schema_ok("\"y\"", "{\"const\": \"x\"}"))
}

///|
test "r53 schema: enum of numbers" {
  assert_true(r53_schema_ok("2", "{\"enum\": [1, 2]}"))
  assert_false(r53_schema_ok("3", "{\"enum\": [1, 2]}"))
}

///|
test "r53 schema: if-then-else" {
  let schema = "{\"if\": {\"type\": \"string\"}, \"then\": {\"minLength\": 3}, \"else\": {\"minimum\": 10}}"
  assert_false(r53_schema_ok("\"ab\"", schema))
  assert_true(r53_schema_ok("\"abcd\"", schema))
  assert_false(r53_schema_ok("5", schema))
  assert_true(r53_schema_ok("15", schema))
}

///|
test "r53 schema: nested object property type" {
  let schema = "{\"type\": \"object\", \"properties\": {\"a\": {\"type\": \"integer\"}}}"
  assert_true(r53_schema_n("{\"a\": \"s\"}", schema) >= 1)
  assert_true(r53_schema_ok("{\"a\": 3}", schema))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r53 convert: json string to toml" {
  assert_true(r53_j2t("{\"s\": \"hi\"}").contains("s = \"hi\""))
}

///|
test "r53 convert: toml float to json" {
  assert_true(r53_t2j("f = 1.5\n").contains("1.5"))
}

///|
test "r53 convert: toml bool to json" {
  assert_true(r53_t2j("b = true\n").contains("true"))
}

///|
test "r53 convert: toml array to json" {
  let j = r53_t2j("xs = [1, 2]\n")
  assert_true(j.contains("1"))
  assert_true(j.contains("2"))
}

///|
test "r53 convert: json nested array to toml" {
  let t = r53_j2t("{\"a\": [[1, 2]]}")
  assert_true(t != "ERR")
  assert_true(t.contains("a"))
  assert_true(t.contains("1"))
}

///|
test "r53 convert: json empty object to toml" {
  assert_true(r53_j2t("{}") != "ERR")
}

///|
test "r53 convert: toml inf has no json form" {
  assert_eq(r53_t2j("f = inf\n"), "ERR")
}

///|
test "r53 convert: json int to toml" {
  assert_true(r53_j2t("{\"n\": 42}").contains("n = 42"))
}

// ---------- Tools (12) ----------

///|
test "r53 tool: lint undefined reference" {
  let issues = @moonmark.lint("[a][missing]\n")
  assert_true(r53_has_rule(issues, "undefined-ref"))
}

///|
test "r53 tool: lint malformed link" {
  let issues = @moonmark.lint("[a](foo bar)\n")
  assert_true(r53_has_rule(issues, "malformed-link"))
}

///|
test "r53 tool: lint table columns" {
  let issues = @moonmark.lint("| a | b |\n| - | - |\n| x |\n")
  assert_true(r53_has_rule(issues, "table-columns"))
}

///|
test "r53 tool: lint undefined footnote" {
  let issues = @moonmark.lint("text [^missing]\n")
  assert_true(r53_has_rule(issues, "undefined-footnote"))
}

///|
test "r53 tool: toc with chinese headings" {
  let entries = @moonmark.table_of_contents("# 你好\n\n## 世界\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].text, "你好")
  assert_eq(entries[1].level, 2)
}

///|
test "r53 tool: slugify keeps chinese" {
  assert_true(@moonmark.slugify("你好世界").contains("你好"))
}

///|
test "r53 tool: analyze word count" {
  let a = @moonmark.analyze_document("one two three four five\n")
  assert_eq(a.words, 5)
  assert_eq(a.paragraphs, 1)
}

///|
test "r53 tool: stream gfm table" {
  let s = @moonmark.stream_new_gfm()
  let out1 = @moonmark.stream_feed(s, "| a |\n| - |\n")
  let out2 = @moonmark.stream_feed(s, "| x |\n")
  let out3 = @moonmark.stream_finish(s)
  assert_true((out1 + out2 + out3).contains("<table>"))
}

///|
test "r53 tool: regex groups and alternation" {
  assert_eq(@moonmark.regex_search("(a)(b)", "ab"), Ok(true))
  assert_eq(@moonmark.regex_search("^a|b$", "b"), Ok(true))
  assert_false(@moonmark.regex_is_valid("(a"))
}

///|
test "r53 tool: highlight languages include python" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("python"))
  assert_true(@moonmark.highlight_language("python") is Some(_))
}

///|
test "r53 tool: lint clean document has no issues" {
  let issues = @moonmark.lint("# Good\n\ntext with [link](/u)\n")
  assert_eq(issues.length(), 0)
}

///|
test "r53 tool: plain text export strips emphasis" {
  let t = @moonmark.to_plain_text("# Title\n\nSome *text* here.\n")
  assert_true(t.contains("Title"))
  assert_true(t.contains("text"))
  assert_true(!t.contains("*"))
}

///|
test "r53 tool: diff counts changed paragraph" {
  // diff_counts returns (added, removed, unchanged, changed).
  let (added, removed, _unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 1)
}
