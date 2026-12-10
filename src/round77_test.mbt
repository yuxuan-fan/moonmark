///|
/// Round-77 tests (small round): expand the suite past 5300 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/slides/link check/highlight). No parser changes in this
/// round; every test pins current behaviour so a later regression
/// is caught. Distinct from round 76's cases: h2/h3/h5/h6 exact
/// headings, setext h1, thematic breaks with spaces, star lists,
/// ordered lists with a start number, lazy blockquotes, indented
/// and tilde-fenced code, HTML comment blocks, reference
/// definitions alone, underscore emphasis, triple emphasis,
/// double-backtick code spans, backslash and two-space hard
/// breaks, autolinks, empty-alt images, shortcut and collapsed
/// reference links, single-quote link titles, hex and amp
/// entities, intra-word underscores, centre-aligned tables,
/// single-tilde strikethrough, unchecked task lists, footnote
/// reuse, www/email autolinks, tagfilter, multi-definition
/// lists, superscript/subscript, math wrappers, dollar-amount
/// protection, highlight spans, TOML value shapes (float/bool/
/// datetime/array/table), TOML 1.1 escapes and comment inline
/// tables, JSON value shapes and grammar rejections, schema
/// bounds and $ref, conversion round-trips and error cases.
///

///|
fn r77_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r77_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r77_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r77_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r77_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r77_hl(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
}

///|
fn r77_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r77_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r77_toml_val(s : String, key : String) -> @moonmark.TomlValue {
  match @moonmark.toml_parse(s) {
    Ok(doc) => doc[key]
    Err(_) => @moonmark.TomlValue::String("__parse_error__")
  }
}

///|
fn r77_toml11_val(s : String, key : String) -> @moonmark.TomlValue {
  match @moonmark.toml_parse_11(s) {
    Ok(doc) => doc[key]
    Err(_) => @moonmark.TomlValue::String("__parse_error__")
  }
}

///|
fn r77_toml_table(s : String) -> Map[String, @moonmark.TomlValue] {
  match @moonmark.toml_parse(s) {
    Ok(m) => m
    Err(_) => Map([])
  }
}

///|
fn r77_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r77_json_val(s : String) -> @moonmark.JsonValue {
  match @moonmark.json_parse(s) {
    Ok(v) => v
    Err(_) => @moonmark.JsonValue::Null
  }
}

///|
fn r77_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r77_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r77_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r77_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r77_t2j11(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r77_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r77_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r77_json_deep(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "["
  }
  s += "1"
  for _ in 0..<n {
    s += "]"
  }
  s
}

// ---------- Markdown blocks (18) ----------

///|
test "r77 md: h2 exact" {
  assert_eq(r77_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r77 md: h3 exact" {
  assert_eq(r77_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r77 md: h5 exact" {
  assert_eq(r77_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r77 md: h6 exact" {
  assert_eq(r77_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r77 md: setext h1 equals" {
  assert_eq(r77_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r77 md: thematic break stars" {
  assert_eq(r77_md("***\n"), "<hr />\n")
}

///|
test "r77 md: thematic break spaced dashes" {
  let out = r77_md(" - - - \n")
  assert_true(r77_contains(out, "<hr />"))
}

///|
test "r77 md: star unordered list" {
  let out = r77_md("* a\n* b\n")
  assert_true(r77_contains(out, "<ul>"))
  assert_true(r77_contains(out, "<li>a</li>"))
}

///|
test "r77 md: ordered list start number" {
  let out = r77_md("3. a\n4. b\n")
  assert_true(r77_contains(out, "start=\"3\""))
  assert_true(r77_contains(out, "<li>b</li>"))
}

///|
test "r77 md: nested list" {
  let out = r77_md("- a\n  - b\n")
  assert_true(r77_contains(out, "<li>a"))
  assert_true(r77_contains(out, "b"))
}

///|
test "r77 md: lazy blockquote continuation" {
  let out = r77_md("> a\nb\n")
  assert_true(r77_contains(out, "<blockquote>"))
  assert_true(r77_contains(out, "b"))
}

///|
test "r77 md: indented code block" {
  let out = r77_md("    code\n")
  assert_true(r77_contains(out, "<pre><code>code"))
}

///|
test "r77 md: tilde fenced code" {
  let out = r77_md("~~~\ncode\n~~~\n")
  assert_true(r77_contains(out, "<pre><code>code"))
}

///|
test "r77 md: unclosed fence swallows rest" {
  let out = r77_md("```\ncode\n")
  assert_true(r77_contains(out, "<pre><code>code"))
}

///|
test "r77 md: html comment block" {
  let out = r77_md("<!-- hi -->\n")
  assert_true(r77_contains(out, "<!-- hi -->"))
}

///|
test "r77 md: two paragraphs" {
  let out = r77_md("a\n\nb\n")
  assert_true(r77_contains(out, "<p>a</p>"))
  assert_true(r77_contains(out, "<p>b</p>"))
}

///|
test "r77 md: heading with inline code" {
  let out = r77_md("# `x`\n")
  assert_true(r77_contains(out, "<code>x</code>"))
}

///|
test "r77 md: reference definition alone renders nothing" {
  assert_eq(r77_md("[a]: https://example.com\n"), "")
}

// ---------- Markdown inline (16) ----------

///|
test "r77 md: underscore emphasis" {
  assert_eq(r77_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r77 md: underscore strong" {
  assert_eq(r77_md("__s__\n"), "<p><strong>s</strong></p>\n")
}

///|
test "r77 md: triple star emphasis" {
  let out = r77_md("***both***\n")
  assert_true(r77_contains(out, "<strong>both</strong>"))
  assert_true(r77_contains(out, "<em>"))
}

///|
test "r77 md: double backtick code span" {
  let out = r77_md("``a ` b``\n")
  assert_true(r77_contains(out, "<code>a ` b</code>"))
}

///|
test "r77 md: backslash hard break" {
  assert_eq(r77_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r77 md: two-space hard break" {
  assert_eq(r77_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r77 md: url autolink" {
  let out = r77_md("<https://example.com>\n")
  assert_true(r77_contains(out, "href=\"https://example.com\""))
}

///|
test "r77 md: empty alt image" {
  let out = r77_md("![](x.png)\n")
  assert_true(r77_contains(out, "src=\"x.png\""))
}

///|
test "r77 md: shortcut reference link" {
  let out = r77_md("[a]\n\n[a]: https://example.com\n")
  assert_true(r77_contains(out, "href=\"https://example.com\""))
}

///|
test "r77 md: collapsed reference link" {
  let out = r77_md("[a][]\n\n[a]: https://example.com\n")
  assert_true(r77_contains(out, "href=\"https://example.com\""))
}

///|
test "r77 md: single-quote link title" {
  let out = r77_md("[x](https://example.com 'T')\n")
  assert_true(r77_contains(out, "title=\"T\""))
}

///|
test "r77 md: hex entity A" {
  assert_eq(r77_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r77 md: amp entity" {
  assert_eq(r77_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r77 md: escaped backslash" {
  assert_eq(r77_md("a \\\\ b\n"), "<p>a \\ b</p>\n")
}

///|
test "r77 md: intra-word underscore not emphasis" {
  assert_eq(r77_md("a_b_c\n"), "<p>a_b_c</p>\n")
}

///|
test "r77 md: link with nested emphasis" {
  let out = r77_md("[*em*](https://example.com)\n")
  assert_true(r77_contains(out, "<em>em</em>"))
}

// ---------- GFM / extra / math (18) ----------

///|
test "r77 gfm: table center align" {
  let out = r77_gfm("| a |\n| :-: |\n| 1 |\n")
  assert_true(r77_contains(out, "align=\"center\""))
}

///|
test "r77 gfm: table two columns" {
  let out = r77_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r77_contains(out, "<table>"))
  assert_true(r77_contains(out, "<td>2</td>"))
}

///|
test "r77 gfm: single tilde strikethrough" {
  let out = r77_gfm("~gone~\n")
  assert_true(r77_contains(out, "<del>gone</del>"))
}

///|
test "r77 gfm: unchecked task list" {
  let out = r77_gfm("- [ ] todo\n")
  assert_true(r77_contains(out, "type=\"checkbox\""))
}

///|
test "r77 gfm: checked task list" {
  let out = r77_gfm("- [X] done\n")
  assert_true(r77_contains(out, "checked"))
}

///|
test "r77 gfm: footnote reused twice" {
  let out = r77_gfm("[^a]: note\n\nx[^a] y[^a]\n")
  assert_true(r77_contains(out, "footnote"))
  assert_true(r77_contains(out, "note"))
}

///|
test "r77 gfm: https autolink extension" {
  let out = r77_gfm("https://example.com\n")
  assert_true(r77_contains(out, "href=\"https://example.com\""))
}

///|
test "r77 gfm: www autolink extension" {
  let out = r77_gfm("www.example.com\n")
  assert_true(r77_contains(out, "href="))
  assert_true(r77_contains(out, "example.com"))
}

///|
test "r77 gfm: email autolink extension" {
  let out = r77_gfm("a@b.com\n")
  assert_true(r77_contains(out, "mailto:"))
}

///|
test "r77 gfm: tagfilter escapes script tag" {
  let out = r77_gfm("<script>alert(1)</script>\n")
  assert_true(r77_contains(out, "&lt;script"))
}

///|
test "r77 extra: definition list multi definition" {
  let out = r77_extra("T\n: d1\n: d2\n")
  assert_true(r77_contains(out, "<dl>"))
  assert_true(r77_contains(out, "d2"))
}

///|
test "r77 extra: superscript" {
  let out = r77_extra("x^2^\n")
  assert_true(r77_contains(out, "<sup>2</sup>"))
}

///|
test "r77 sub: subscript" {
  let out = r77_sub("H~2~O\n")
  assert_true(r77_contains(out, "<sub>2</sub>"))
}

///|
test "r77 math: inline math wrapper" {
  let out = r77_math("$x^2$\n")
  assert_true(r77_contains(out, "<span class=\"math-inline\">x^2</span>"))
}

///|
test "r77 math: display math block wrapper" {
  let out = r77_math("$$E=mc^2$$\n")
  assert_true(r77_contains(out, "math-display"))
  assert_true(r77_contains(out, "E=mc^2"))
}

///|
test "r77 math: dollar amounts preserved" {
  let out = r77_math("price $5 and $10\n")
  assert_true(r77_contains(out, "$5"))
  assert_true(r77_contains(out, "$10"))
}

///|
test "r77 hl: moonbit code gets spans" {
  let out = r77_hl("```moonbit\nlet x = 1;\n```\n")
  assert_true(r77_contains(out, "<span"))
}

///|
test "r77 hl: unknown language renders plain" {
  let out = r77_hl("```zzzq\nhello\n```\n")
  assert_true(r77_contains(out, "hello"))
}

// ---------- TOML 1.0 (18) ----------

///|
test "r77 toml: integer value" {
  assert_eq(r77_toml_val("a = 42\n", "a"), @moonmark.TomlValue::Integer(42L))
}

///|
test "r77 toml: negative integer" {
  assert_eq(r77_toml_val("a = -7\n", "a"), @moonmark.TomlValue::Integer(-7L))
}

///|
test "r77 toml: float value" {
  assert_eq(r77_toml_val("f = 3.14\n", "f"), @moonmark.TomlValue::Float(3.14))
}

///|
test "r77 toml: boolean true" {
  assert_eq(r77_toml_val("b = true\n", "b"), @moonmark.TomlValue::Boolean(true))
}

///|
test "r77 toml: boolean false" {
  assert_eq(
    r77_toml_val("b = false\n", "b"),
    @moonmark.TomlValue::Boolean(false),
  )
}

///|
test "r77 toml: escaped tab in string" {
  assert_eq(
    r77_toml_val("s = \"a\\tb\"\n", "s"),
    @moonmark.TomlValue::String("a\tb"),
  )
}

///|
test "r77 toml: multiline basic string" {
  assert_eq(
    r77_toml_val("s = \"\"\"a\nb\"\"\"\n", "s"),
    @moonmark.TomlValue::String("a\nb"),
  )
}

///|
test "r77 toml: array of integers" {
  assert_eq(
    r77_toml_val("xs = [1, 2, 3]\n", "xs"),
    @moonmark.TomlValue::Array([
      @moonmark.TomlValue::Integer(1L),
      @moonmark.TomlValue::Integer(2L),
      @moonmark.TomlValue::Integer(3L),
    ]),
  )
}

///|
test "r77 toml: nested table" {
  assert_true(r77_toml_ok("[a.b]\nc = 1\n"))
  assert_true(r77_contains(r77_t2j("[a.b]\nc = 1\n"), "\"c\""))
}

///|
test "r77 toml: array of tables serializes" {
  let table = r77_toml_table(
    "[[items]]\nname = \"a\"\n[[items]]\nname = \"b\"\n",
  )
  assert_true(r77_contains(@moonmark.toml_serialize(table), "[[items]]"))
}

///|
test "r77 toml: date value" {
  assert_eq(
    r77_toml_val("d = 2026-12-10\n", "d"),
    @moonmark.TomlValue::Datetime("2026-12-10"),
  )
}

///|
test "r77 toml: local time value" {
  assert_eq(
    r77_toml_val("t = 07:32:00\n", "t"),
    @moonmark.TomlValue::Datetime("07:32:00"),
  )
}

///|
test "r77 toml: duplicate key rejected" {
  assert_true(!r77_toml_ok("a = 1\na = 2\n"))
}

///|
test "r77 toml: dotted bare key" {
  assert_true(r77_toml_ok("a.b.c = 1\n"))
}

///|
test "r77 toml: quoted key" {
  assert_true(r77_toml_ok("\"my key\" = 1\n"))
}

///|
test "r77 toml: integer overflow rejected" {
  assert_true(!r77_toml_ok("n = 9223372036854775808\n"))
}

///|
test "r77 toml: float exponent" {
  assert_true(r77_toml_ok("f = 6.02e23\n"))
}

///|
test "r77 toml: negative inf" {
  assert_true(r77_toml_ok("f = -inf\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r77 toml11: escape e is ESC char" {
  assert_eq(
    r77_toml11_val("s = \"\\e\"\n", "s"),
    @moonmark.TomlValue::String("\u{1b}"),
  )
}

///|
test "r77 toml11: hex escape upper" {
  assert_eq(
    r77_toml11_val("s = \"\\x41\"\n", "s"),
    @moonmark.TomlValue::String("A"),
  )
}

///|
test "r77 toml11: hex escape lower" {
  assert_eq(
    r77_toml11_val("s = \"\\x7a\"\n", "s"),
    @moonmark.TomlValue::String("z"),
  )
}

///|
test "r77 toml11: multiline inline table v10 rejects" {
  assert_true(!r77_toml_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
  assert_true(r77_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r77 toml11: inline table trailing comma" {
  assert_true(r77_toml11_ok("a = { x = 1, y = 2, }\n"))
}

///|
test "r77 toml11: time without seconds" {
  assert_true(!r77_toml_ok("t = 07:32\n"))
  assert_true(r77_toml11_ok("t = 07:32\n"))
}

///|
test "r77 toml11: datetime without seconds" {
  assert_true(r77_toml11_ok("t = 2026-12-10T07:32\n"))
  assert_true(r77_contains(r77_t2j11("t = 2026-12-10T07:32\n"), "2026-12-10"))
}

///|
test "r77 toml11: comment inside inline table" {
  assert_true(r77_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

// ---------- JSON (17) ----------

///|
test "r77 json: integer value" {
  assert_eq(r77_json_val("42"), @moonmark.JsonValue::Int(42L))
}

///|
test "r77 json: float value" {
  assert_eq(r77_json_val("3.14"), @moonmark.JsonValue::Float(3.14))
}

///|
test "r77 json: unicode escape" {
  assert_eq(r77_json_val("\"a\\u0041\""), @moonmark.JsonValue::String("aA"))
}

///|
test "r77 json: boolean true" {
  assert_eq(r77_json_val("true"), @moonmark.JsonValue::Bool(true))
}

///|
test "r77 json: boolean false" {
  assert_eq(r77_json_val("false"), @moonmark.JsonValue::Bool(false))
}

///|
test "r77 json: null value" {
  assert_eq(r77_json_val("null"), @moonmark.JsonValue::Null)
}

///|
test "r77 json: object keys sorted on serialize" {
  assert_eq(r77_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r77 json: array serialize compact" {
  assert_eq(r77_json_ser("[1, \"x\", true, null]"), "[1,\"x\",true,null]")
}

///|
test "r77 json: int float cross-type equal" {
  assert_true(@moonmark.json_equal(r77_json_val("1"), r77_json_val("1.0")))
}

///|
test "r77 json: array order matters for equal" {
  assert_true(
    !@moonmark.json_equal(r77_json_val("[1,2]"), r77_json_val("[2,1]")),
  )
}

///|
test "r77 json: 500 deep nesting parses" {
  assert_true(r77_json_ok(r77_json_deep(500)))
}

///|
test "r77 json: 1001 deep nesting rejected" {
  assert_true(!r77_json_ok(r77_json_deep(1001)))
}

///|
test "r77 json: leading zero rejected" {
  assert_true(!r77_json_ok("01"))
}

///|
test "r77 json: plus sign rejected" {
  assert_true(!r77_json_ok("+1"))
}

///|
test "r77 json: leading dot rejected" {
  assert_true(!r77_json_ok(".5"))
}

///|
test "r77 json: NaN rejected" {
  assert_true(!r77_json_ok("NaN"))
}

///|
test "r77 json: trailing garbage rejected" {
  assert_true(!r77_json_ok("{\"a\": 1} x"))
}

// ---------- JSON Schema (12) ----------

///|
test "r77 schema: integer in range" {
  assert_true(
    r77_schema_ok("5", "{\"type\":\"integer\",\"minimum\":0,\"maximum\":10}"),
  )
}

///|
test "r77 schema: integer out of range" {
  assert_true(
    !r77_schema_ok("15", "{\"type\":\"integer\",\"minimum\":0,\"maximum\":10}"),
  )
}

///|
test "r77 schema: string length bounds" {
  assert_true(
    r77_schema_ok(
      "\"abc\"", "{\"type\":\"string\",\"minLength\":2,\"maxLength\":3}",
    ),
  )
  assert_true(!r77_schema_ok("\"a\"", "{\"type\":\"string\",\"minLength\":2}"))
}

///|
test "r77 schema: array item bounds" {
  assert_true(
    r77_schema_ok("[1,2]", "{\"type\":\"array\",\"minItems\":2,\"maxItems\":2}"),
  )
  assert_true(!r77_schema_ok("[1]", "{\"type\":\"array\",\"minItems\":2}"))
}

///|
test "r77 schema: enum" {
  assert_true(r77_schema_ok("\"red\"", "{\"enum\":[\"red\",\"green\"]}"))
  assert_true(!r77_schema_ok("\"blue\"", "{\"enum\":[\"red\",\"green\"]}"))
}

///|
test "r77 schema: const" {
  assert_true(r77_schema_ok("7", "{\"const\":7}"))
  assert_true(!r77_schema_ok("8", "{\"const\":7}"))
}

///|
test "r77 schema: allOf" {
  assert_true(
    r77_schema_ok("5", "{\"allOf\":[{\"type\":\"integer\"},{\"minimum\":3}]}"),
  )
  assert_true(
    !r77_schema_ok("2", "{\"allOf\":[{\"type\":\"integer\"},{\"minimum\":3}]}"),
  )
}

///|
test "r77 schema: anyOf" {
  assert_true(
    r77_schema_ok(
      "\"x\"", "{\"anyOf\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
  assert_true(
    !r77_schema_ok(
      "true", "{\"anyOf\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
}

///|
test "r77 schema: not" {
  assert_true(r77_schema_ok("5", "{\"not\":{\"type\":\"string\"}}"))
  assert_true(!r77_schema_ok("\"s\"", "{\"not\":{\"type\":\"string\"}}"))
}

///|
test "r77 schema: pattern" {
  assert_true(
    r77_schema_ok("\"aaa\"", "{\"type\":\"string\",\"pattern\":\"^a+$\"}"),
  )
  assert_true(
    !r77_schema_ok("\"aab\"", "{\"type\":\"string\",\"pattern\":\"^a+$\"}"),
  )
}

///|
test "r77 schema: required fields" {
  assert_true(
    r77_schema_ok("{\"a\":1}", "{\"type\":\"object\",\"required\":[\"a\"]}"),
  )
  assert_true(
    !r77_schema_ok("{}", "{\"type\":\"object\",\"required\":[\"a\"]}"),
  )
}

///|
test "r77 schema: local ref via defs" {
  let schema = "{\"$defs\":{\"pos\":{\"type\":\"integer\",\"minimum\":1}},\"type\":\"object\",\"properties\":{\"a\":{\"$ref\":\"#/$defs/pos\"}}}"
  assert_true(r77_schema_ok("{\"a\":3}", schema))
  assert_true(!r77_schema_ok("{\"a\":0}", schema))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r77 convert: json object to toml" {
  assert_true(r77_contains(r77_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r77 convert: json nested object to toml table" {
  assert_true(r77_contains(r77_j2t("{\"a\": {\"b\": 2}}"), "[a]"))
}

///|
test "r77 convert: json array to toml" {
  assert_true(r77_contains(r77_j2t("{\"a\": [1, 2]}"), "a = [1, 2]"))
}

///|
test "r77 convert: json null has no toml form" {
  assert_eq(r77_j2t("null"), "ERR")
}

///|
test "r77 convert: json float to toml" {
  assert_true(r77_contains(r77_j2t("{\"f\": 1.5}"), "1.5"))
}

///|
test "r77 convert: toml to json plain" {
  let out = r77_t2j("a = 1\n")
  assert_true(r77_contains(out, "\"a\""))
  assert_true(r77_contains(out, "1"))
}

///|
test "r77 convert: toml datetime to json string" {
  assert_true(r77_contains(r77_t2j("d = 2026-12-10\n"), "2026-12-10"))
}

///|
test "r77 convert: toml inf has no json form" {
  assert_eq(r77_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r77 tools: lint empty link rule" {
  assert_true(r77_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r77 tools: lint clean report" {
  assert_true(
    r77_contains(@moonmark.lint_report("# T\n\ntext\n"), "no issues found"),
  )
}

///|
test "r77 tools: lint heading jump rule" {
  assert_true(r77_has_rule(@moonmark.lint("# A\n\n### B\n"), "heading-jump"))
}

///|
test "r77 tools: lint undefined ref rule" {
  assert_true(r77_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r77 tools: lint unclosed fence rule" {
  assert_true(
    r77_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r77 tools: toc three headings" {
  let entries = @moonmark.table_of_contents("# A\n## B\n### C\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[0].anchor, "a")
  assert_eq(entries[2].level, 3)
}

///|
test "r77 tools: slugify spaces to hyphens" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r77 tools: slugify keeps hyphen runs" {
  assert_eq(@moonmark.slugify("a  b"), "a--b")
}

///|
test "r77 tools: render toc contains anchor" {
  let entries = @moonmark.table_of_contents("# A\n## B\n")
  assert_true(r77_contains(@moonmark.render_toc(entries), "#a"))
}

///|
test "r77 tools: identical docs diff all unchanged" {
  let entries = @moonmark.diff_documents("a\n", "a\n")
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 1)
  assert_eq(changed, 0)
}

///|
test "r77 tools: heading change counts as changed" {
  let entries = @moonmark.diff_documents("# A\n", "# B\n")
  let (_, _, _, changed) = @moonmark.diff_counts(entries)
  assert_eq(changed, 1)
}

///|
test "r77 tools: word diff marks old and new" {
  let out = @moonmark.word_diff_text("hello world\n", "hello moon\n")
  assert_true(r77_contains(out, "[-world-]"))
  assert_true(r77_contains(out, "{+moon+}"))
}

///|
test "r77 tools: stream feed outputs complete heading" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n\n")
  assert_true(r77_contains(out, "<h1>Hi</h1>"))
}

///|
test "r77 tools: regex search and validity" {
  assert_true(
    match @moonmark.regex_search("a.c", "abc") {
      Ok(b) => b
      Err(_) => false
    },
  )
  assert_true(!@moonmark.regex_is_valid("["))
  assert_true(@moonmark.regex_is_valid("a+"))
}

///|
test "r77 tools: document analysis counts" {
  let a = @moonmark.analyze_document("# T\n\nhello world\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_eq(a.paragraphs, 1)
  assert_eq(a.words, 3)
}

///|
test "r77 tools: chat render drops script" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!r77_contains(out, "alert"))
}
