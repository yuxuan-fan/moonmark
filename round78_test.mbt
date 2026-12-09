///|
/// Round-78 tests (small round): expand the suite past 5400 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/slides/page/front-matter/highlight). No parser changes in
/// this round; every test pins current behaviour so a later
/// regression is caught. Distinct from round 77's cases: h1/h4
/// exact headings, setext h2, underscore breaks, plus lists,
/// zero-start ordered lists, loose lists, nested blockquotes,
/// fenced code info strings, HTML blocks, case-insensitive
/// reference definitions, images with titles, angle-bracket
/// destinations, collapsed/shortcut references, escaped
/// punctuation, triple emphasis, double-backtick code spans,
/// intra-word underscores, table alignments, checked task
/// lists, footnote refs, www autolinks, tagfilter, definition
/// lists, superscript/subscript, math wrappers, TOML value
/// shapes (hex/oct/bin/underscore ints, datetimes, arrays of
/// tables, dotted keys, multiline strings), TOML 1.1 escapes
/// and multiline inline tables, JSON value shapes and grammar
/// rejections, schema bounds and $ref, conversion round-trips
/// and error cases. Test counts: Markdown blocks 20, inline
/// 16, GFM/extra/math 16, TOML 1.0 20, TOML 1.1 8, JSON 19,
/// Schema 18, conversion 8, tools 22 — 147 new tests in total.
///

///|
fn r78_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r78_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r78_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r78_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r78_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r78_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r78_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r78_toml_val(s : String, key : String) -> @moonmark.TomlValue {
  match @moonmark.toml_parse(s) {
    Ok(doc) => doc[key]
    Err(_) => @moonmark.TomlValue::String("__parse_error__")
  }
}

///|
fn r78_toml11_val(s : String, key : String) -> @moonmark.TomlValue {
  match @moonmark.toml_parse_11(s) {
    Ok(doc) => doc[key]
    Err(_) => @moonmark.TomlValue::String("__parse_error__")
  }
}

///|
fn r78_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r78_json_val(s : String) -> @moonmark.JsonValue {
  match @moonmark.json_parse(s) {
    Ok(v) => v
    Err(_) => @moonmark.JsonValue::Null
  }
}

///|
fn r78_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r78_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r78_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r78_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r78_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r78_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r78_json_deep(n : Int32) -> String {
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

// ---------- Markdown blocks (20) ----------

///|
test "r78 md: h1 exact" {
  assert_eq(r78_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r78 md: h4 exact" {
  assert_eq(r78_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r78 md: setext h2 dashes" {
  assert_eq(r78_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r78 md: thematic break underscores" {
  assert_eq(r78_md("___\n"), "<hr />\n")
}

///|
test "r78 md: empty document renders empty" {
  assert_eq(r78_md(""), "")
}

///|
test "r78 md: whitespace only renders empty" {
  assert_eq(r78_md("   \n"), "")
}

///|
test "r78 md: paragraph soft break kept" {
  assert_eq(r78_md("line1\nline2\n"), "<p>line1\nline2</p>\n")
}

///|
test "r78 md: heading trailing hashes stripped" {
  assert_eq(r78_md("# H ##\n"), "<h1>H</h1>\n")
}

///|
test "r78 md: plus unordered list" {
  let out = r78_md("+ a\n+ b\n")
  assert_true(r78_contains(out, "<ul>"))
  assert_true(r78_contains(out, "<li>b</li>"))
}

///|
test "r78 md: ordered list start zero" {
  let out = r78_md("0. a\n1. b\n")
  assert_true(r78_contains(out, "start=\"0\""))
  assert_true(r78_contains(out, "<li>a</li>"))
}

///|
test "r78 md: loose list wraps items in paragraphs" {
  let out = r78_md("- a\n\n- b\n")
  assert_true(r78_contains(out, "<ul>"))
  assert_true(r78_contains(out, "<p>a</p>"))
}

///|
test "r78 md: nested blockquote" {
  let out = r78_md("> > deep\n")
  assert_true(r78_contains(out, "<blockquote>"))
  assert_true(r78_contains(out, "deep"))
}

///|
test "r78 md: blockquote with heading" {
  let out = r78_md("> # H\n")
  assert_true(r78_contains(out, "<blockquote>"))
  assert_true(r78_contains(out, "<h1>H</h1>"))
}

///|
test "r78 md: fenced code with info string" {
  let out = r78_md("```js\nx\n```\n")
  assert_true(r78_contains(out, "language-js"))
  assert_true(r78_contains(out, "x"))
}

///|
test "r78 md: html block div passes through" {
  let out = r78_md("<div>\nhello\n</div>\n")
  assert_true(r78_contains(out, "<div>"))
  assert_true(r78_contains(out, "hello"))
}

///|
test "r78 md: crlf line endings" {
  let out = r78_md("# A\r\n\r\ntext\r\n")
  assert_true(r78_contains(out, "<h1>A</h1>"))
  assert_true(r78_contains(out, "text"))
}

///|
test "r78 md: list item with inline code" {
  let out = r78_md("- `c`\n")
  assert_true(r78_contains(out, "<code>c</code>"))
}

///|
test "r78 md: heading with inline code" {
  let out = r78_md("# `code`\n")
  assert_true(r78_contains(out, "<code>code</code>"))
}

///|
test "r78 md: two paragraphs separated by blank line" {
  let out = r78_md("one\n\ntwo\n")
  assert_true(r78_contains(out, "<p>one</p>"))
  assert_true(r78_contains(out, "<p>two</p>"))
}

///|
test "r78 md: indented code after paragraph" {
  let out = r78_md("para\n\n    code\n")
  assert_true(r78_contains(out, "<pre><code>code"))
}

// ---------- Markdown inline (16) ----------

///|
test "r78 inline: underscore emphasis" {
  assert_eq(r78_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r78 inline: underscore strong" {
  assert_eq(r78_md("__st__\n"), "<p><strong>st</strong></p>\n")
}

///|
test "r78 inline: triple emphasis" {
  let out = r78_md("***both***\n")
  assert_true(r78_contains(out, "<em>"))
  assert_true(r78_contains(out, "<strong>"))
  assert_true(r78_contains(out, "both"))
}

///|
test "r78 inline: nested emphasis" {
  let out = r78_md("*a **b** c*\n")
  assert_true(r78_contains(out, "<em>a <strong>b</strong> c</em>"))
}

///|
test "r78 inline: intra-word underscore not emphasis" {
  let out = r78_md("a_b_c\n")
  assert_true(r78_contains(out, "a_b_c"))
  assert_true(!r78_contains(out, "<em>"))
}

///|
test "r78 inline: escaped asterisk literal" {
  let out = r78_md("\\*not emph\\*\n")
  assert_true(r78_contains(out, "*not emph*"))
  assert_true(!r78_contains(out, "<em>"))
}

///|
test "r78 inline: backslash hard break" {
  let out = r78_md("a\\\nb\n")
  assert_true(r78_contains(out, "<br />"))
}

///|
test "r78 inline: double backtick code span" {
  assert_eq(r78_md("``code `x` ``\n"), "<p><code>code `x` </code></p>\n")
}

///|
test "r78 inline: autolink email" {
  let out = r78_md("<a@b.com>\n")
  assert_true(r78_contains(out, "mailto:a@b.com"))
}

///|
test "r78 inline: decimal entity" {
  assert_eq(r78_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r78 inline: named entity amp" {
  assert_eq(r78_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r78 inline: link with angle destination" {
  let out = r78_md("[x](<a b>)\n")
  assert_true(r78_contains(out, "href=\"a"))
}

///|
test "r78 inline: shortcut reference link" {
  let out = r78_md("[foo]\n\n[foo]: /u\n")
  assert_true(r78_contains(out, "href=\"/u\""))
}

///|
test "r78 inline: collapsed reference link" {
  let out = r78_md("[foo][]\n\n[foo]: /u\n")
  assert_true(r78_contains(out, "href=\"/u\""))
}

///|
test "r78 inline: reference definition case-insensitive" {
  let out = r78_md("[FOO]: /url\n\n[foo]\n")
  assert_true(r78_contains(out, "href=\"/url\""))
}

///|
test "r78 inline: image with title" {
  let out = r78_md("![alt](/img.png \"Title\")\n")
  assert_true(r78_contains(out, "src=\"/img.png\""))
  assert_true(r78_contains(out, "title=\"Title\""))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r78 gfm: table left align" {
  let out = r78_gfm("| a |\n| :- |\n| b |\n")
  assert_true(r78_contains(out, "align=\"left\""))
}

///|
test "r78 gfm: table right align" {
  let out = r78_gfm("| a |\n| -: |\n| b |\n")
  assert_true(r78_contains(out, "align=\"right\""))
}

///|
test "r78 gfm: table escaped pipe" {
  let out = r78_gfm("| a \\| b |\n| --- |\n| c |\n")
  assert_true(r78_contains(out, "a | b"))
}

///|
test "r78 gfm: checked task list" {
  let out = r78_gfm("- [x] done\n")
  assert_true(r78_contains(out, "checkbox"))
  assert_true(r78_contains(out, "checked"))
}

///|
test "r78 gfm: unchecked task list" {
  let out = r78_gfm("- [ ] todo\n")
  assert_true(r78_contains(out, "checkbox"))
  assert_true(r78_contains(out, "todo"))
}

///|
test "r78 gfm: strikethrough" {
  assert_eq(r78_gfm("~~del~~\n"), "<p><del>del</del></p>\n")
}

///|
test "r78 gfm: footnote reference" {
  let out = r78_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r78_contains(out, "data-footnote-ref"))
  assert_true(r78_contains(out, "note"))
}

///|
test "r78 gfm: www autolink" {
  let out = r78_gfm("www.example.com\n")
  assert_true(r78_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r78 gfm: bare email autolink" {
  let out = r78_gfm("a@b.com\n")
  assert_true(r78_contains(out, "mailto:a@b.com"))
}

///|
test "r78 gfm: tagfilter escapes script tag" {
  let out = r78_gfm("<script>alert(1)</script>\n")
  assert_true(!r78_contains(out, "<script>"))
}

///|
test "r78 extra: definition list" {
  let out = r78_extra("Term\n: def\n")
  assert_true(r78_contains(out, "<dl>"))
  assert_true(r78_contains(out, "<dt>Term</dt>"))
}

///|
test "r78 extra: superscript" {
  let out = r78_extra("x^2^\n")
  assert_true(r78_contains(out, "<sup>2</sup>"))
}

///|
test "r78 extra: subscript" {
  let out = r78_sub("H~2~O\n")
  assert_true(r78_contains(out, "<sub>2</sub>"))
}

///|
test "r78 math: inline formula wrapper" {
  assert_eq(
    r78_math("$x^2$\n"),
    "<p><span class=\"math-inline\">x^2</span></p>\n",
  )
}

///|
test "r78 math: display math block" {
  assert_eq(
    r78_math("$$E = mc^2$$\n"),
    "<div class=\"math-display\">E = mc^2</div>\n",
  )
}

///|
test "r78 math: dollar amounts protected" {
  let out = r78_math("$5 and $10\n")
  assert_true(r78_contains(out, "$5 and $10"))
}

// ---------- TOML 1.0 (20) ----------

///|
test "r78 toml: hex integer" {
  assert_eq(r78_toml_val("a = 0xFF\n", "a"), @moonmark.TomlValue::Integer(255L))
}

///|
test "r78 toml: octal integer" {
  assert_eq(r78_toml_val("a = 0o17\n", "a"), @moonmark.TomlValue::Integer(15L))
}

///|
test "r78 toml: binary integer" {
  assert_eq(r78_toml_val("a = 0b101\n", "a"), @moonmark.TomlValue::Integer(5L))
}

///|
test "r78 toml: underscore integer" {
  assert_eq(
    r78_toml_val("a = 1_000\n", "a"),
    @moonmark.TomlValue::Integer(1000L),
  )
}

///|
test "r78 toml: float exponent" {
  assert_eq(
    r78_toml_val("a = 1e6\n", "a"),
    @moonmark.TomlValue::Float(1000000.0),
  )
}

///|
test "r78 toml: inf accepted" {
  assert_true(r78_toml_ok("a = inf\n"))
}

///|
test "r78 toml: nan accepted" {
  assert_true(r78_toml_ok("a = nan\n"))
}

///|
test "r78 toml: full datetime" {
  assert_eq(
    r78_toml_val("a = 1979-05-27T07:32:00\n", "a"),
    @moonmark.TomlValue::Datetime("1979-05-27T07:32:00"),
  )
}

///|
test "r78 toml: local date" {
  assert_eq(
    r78_toml_val("a = 2026-01-02\n", "a"),
    @moonmark.TomlValue::Datetime("2026-01-02"),
  )
}

///|
test "r78 toml: local time" {
  assert_eq(
    r78_toml_val("a = 07:32:00\n", "a"),
    @moonmark.TomlValue::Datetime("07:32:00"),
  )
}

///|
test "r78 toml: array of tables" {
  assert_true(r78_toml_ok("[[p]]\nname = \"a\"\n[[p]]\nname = \"b\"\n"))
}

///|
test "r78 toml: nested inline table" {
  assert_true(r78_toml_ok("a = { x = { y = 1 } }\n"))
}

///|
test "r78 toml: dotted keys" {
  assert_true(r78_toml_ok("a.b.c = 1\n"))
}

///|
test "r78 toml: multiline basic string" {
  assert_eq(
    r78_toml_val("a = \"\"\"line1\nline2\"\"\"\n", "a"),
    @moonmark.TomlValue::String("line1\nline2"),
  )
}

///|
test "r78 toml: literal string backslash kept" {
  assert_eq(
    r78_toml_val("a = 'C:\\path'\n", "a"),
    @moonmark.TomlValue::String("C:\\path"),
  )
}

///|
test "r78 toml: duplicate key rejected" {
  assert_true(!r78_toml_ok("a = 1\na = 2\n"))
}

///|
test "r78 toml: duplicate table rejected" {
  assert_true(!r78_toml_ok("[t]\na = 1\n[t]\nb = 2\n"))
}

///|
test "r78 toml: leading zero integer rejected" {
  assert_true(!r78_toml_ok("a = 01\n"))
}

///|
test "r78 toml: quoted key with space" {
  assert_true(r78_toml_ok("\"my key\" = 1\n"))
}

///|
test "r78 toml: nested arrays" {
  assert_true(r78_toml_ok("a = [[1, 2], [3]]\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r78 toml11: escape e" {
  assert_eq(
    r78_toml11_val("a = \"\\e\"\n", "a"),
    @moonmark.TomlValue::String("\u{1b}"),
  )
}

///|
test "r78 toml11: escape x41" {
  assert_eq(
    r78_toml11_val("a = \"\\x41\"\n", "a"),
    @moonmark.TomlValue::String("A"),
  )
}

///|
test "r78 toml11: multiline inline table" {
  assert_true(r78_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r78 toml11: time without seconds" {
  assert_eq(
    r78_toml11_val("a = 07:32\n", "a"),
    @moonmark.TomlValue::Datetime("07:32:00"),
  )
}

///|
test "r78 toml11: multiline inline table needs commas" {
  assert_true(!r78_toml11_ok("a = {\n x = 1\n y = 2\n}\n"))
}

///|
test "r78 toml11: unicode escape" {
  assert_eq(
    r78_toml11_val("a = \"\\u00e9\"\n", "a"),
    @moonmark.TomlValue::String("é"),
  )
}

///|
test "r78 toml10: escape e rejected" {
  assert_true(!r78_toml_ok("a = \"\\e\"\n"))
}

///|
test "r78 toml10: escape x41 rejected" {
  assert_true(!r78_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (19) ----------

///|
test "r78 json: unicode escape" {
  assert_eq(r78_json_val("\"\\u00e9\""), @moonmark.JsonValue::String("é"))
}

///|
test "r78 json: surrogate pair emoji" {
  assert_eq(
    r78_json_val("\"\\uD83D\\uDE00\""),
    @moonmark.JsonValue::String("😀"),
  )
}

///|
test "r78 json: lone surrogate rejected" {
  assert_true(!r78_json_ok("\"\\uD83D\""))
}

///|
test "r78 json: big integer above int64 accepted" {
  assert_true(r78_json_ok("9223372036854775808"))
}

///|
test "r78 json: minus zero serializes to zero" {
  assert_eq(r78_json_ser("-0"), "0")
}

///|
test "r78 json: exponent serializes expanded" {
  assert_eq(r78_json_ser("1e10"), "10000000000.0")
}

///|
test "r78 json: duplicate key last wins" {
  assert_eq(r78_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r78 json: trailing comma rejected" {
  assert_true(!r78_json_ok("[1, 2,]"))
}

///|
test "r78 json: single quotes rejected" {
  assert_true(!r78_json_ok("{'a':1}"))
}

///|
test "r78 json: raw tab in string rejected" {
  assert_true(!r78_json_ok("\"a\u{9}b\""))
}

///|
test "r78 json: empty object serializes" {
  assert_eq(r78_json_ser("{}"), "{}")
}

///|
test "r78 json: empty array serializes" {
  assert_eq(r78_json_ser("[]"), "[]")
}

///|
test "r78 json: nested 999 arrays parse" {
  assert_true(r78_json_ok(r78_json_deep(999)))
}

///|
test "r78 json: nested 2000 arrays rejected" {
  assert_true(!r78_json_ok(r78_json_deep(2000)))
}

///|
test "r78 json: int float cross-type equal" {
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::Int(1L),
      @moonmark.JsonValue::Float(1.0),
    ),
  )
}

///|
test "r78 json: keys serialize sorted" {
  assert_eq(r78_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r78 json: string escape round trip" {
  assert_eq(r78_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r78 json: exponent negative" {
  assert_eq(r78_json_val("1e-3"), @moonmark.JsonValue::Float(0.001))
}

///|
test "r78 json: mixed array parses" {
  assert_true(r78_json_ok("[1, \"a\", true, null]"))
}

// ---------- JSON Schema (18) ----------

///|
test "r78 schema: type string valid" {
  assert_true(r78_schema_ok("\"hello\"", "{\"type\":\"string\"}"))
}

///|
test "r78 schema: type string invalid" {
  assert_true(!r78_schema_ok("42", "{\"type\":\"string\"}"))
}

///|
test "r78 schema: minimum boundary" {
  assert_true(!r78_schema_ok("5", "{\"minimum\":10}"))
  assert_true(r78_schema_ok("10", "{\"minimum\":10}"))
}

///|
test "r78 schema: maximum boundary" {
  assert_true(!r78_schema_ok("11", "{\"maximum\":10}"))
  assert_true(r78_schema_ok("10", "{\"maximum\":10}"))
}

///|
test "r78 schema: minLength" {
  assert_true(!r78_schema_ok("\"ab\"", "{\"minLength\":3}"))
}

///|
test "r78 schema: maxLength" {
  assert_true(!r78_schema_ok("\"abcd\"", "{\"maxLength\":3}"))
}

///|
test "r78 schema: pattern match and miss" {
  assert_true(r78_schema_ok("\"abc123\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
  assert_true(!r78_schema_ok("\"123abc\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
}

///|
test "r78 schema: required missing and present" {
  assert_true(!r78_schema_ok("{}", "{\"required\":[\"a\"]}"))
  assert_true(r78_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r78 schema: additionalProperties false" {
  assert_true(
    !r78_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r78 schema: allOf both pass" {
  assert_true(
    r78_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
}

///|
test "r78 schema: anyOf one passes" {
  assert_true(
    r78_schema_ok("5", "{\"anyOf\":[{\"type\":\"string\"},{\"minimum\":1}]}"),
  )
}

///|
test "r78 schema: oneOf both match fails" {
  assert_true(
    !r78_schema_ok("5", "{\"oneOf\":[{\"type\":\"integer\"},{\"minimum\":1}]}"),
  )
}

///|
test "r78 schema: not string passes for number" {
  assert_true(r78_schema_ok("5", "{\"not\":{\"type\":\"string\"}}"))
}

///|
test "r78 schema: if then else" {
  assert_true(
    r78_schema_ok(
      "5", "{\"if\":{\"minimum\":10},\"then\":{\"maximum\":20},\"else\":{\"maximum\":6}}",
    ),
  )
}

///|
test "r78 schema: local ref" {
  assert_true(
    r78_schema_ok(
      "5", "{\"$defs\":{\"pos\":{\"minimum\":0}},\"$ref\":\"#/$defs/pos\"}",
    ),
  )
  assert_true(
    !r78_schema_ok(
      "-1", "{\"$defs\":{\"pos\":{\"minimum\":0}},\"$ref\":\"#/$defs/pos\"}",
    ),
  )
}

///|
test "r78 schema: boolean false schema rejects" {
  assert_true(!r78_schema_ok("1", "false"))
}

///|
test "r78 schema: enum member and non-member" {
  assert_true(r78_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
  assert_true(!r78_schema_ok("\"c\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r78 schema: const match" {
  assert_true(r78_schema_ok("3", "{\"const\":3}"))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r78 convert: json object to toml" {
  assert_true(r78_contains(r78_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r78 convert: json nested to toml table" {
  let out = r78_j2t("{\"a\":{\"b\":2}}")
  assert_true(r78_contains(out, "[a]"))
  assert_true(r78_contains(out, "b = 2"))
}

///|
test "r78 convert: json null has no toml form" {
  assert_eq(r78_j2t("null"), "ERR")
}

///|
test "r78 convert: json bool to toml" {
  assert_true(r78_contains(r78_j2t("{\"a\":true}"), "a = true"))
}

///|
test "r78 convert: json spaced key to toml" {
  assert_true(r78_contains(r78_j2t("{\"my key\":1}"), "my key"))
}

///|
test "r78 convert: toml datetime to json string" {
  assert_true(r78_contains(r78_t2j("a = 2026-01-02\n"), "\"2026-01-02\""))
}

///|
test "r78 convert: toml float to json" {
  assert_true(r78_contains(r78_t2j("a = 3.14\n"), "3.14"))
}

///|
test "r78 convert: json to toml keeps string value" {
  assert_true(r78_contains(r78_j2t("{\"a\":1,\"b\":\"x\"}"), "b = \"x\""))
}

// ---------- Tools (22) ----------

///|
test "r78 tools: lint empty link" {
  assert_true(r78_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r78 tools: lint heading jump" {
  assert_true(r78_has_rule(@moonmark.lint("# A\n### C\n"), "heading-jump"))
}

///|
test "r78 tools: lint undefined reference" {
  assert_true(r78_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r78 tools: lint unclosed code fence" {
  assert_true(
    r78_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r78 tools: lint table columns" {
  assert_true(
    r78_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| c |\n"),
      "table-columns",
    ),
  )
}

///|
test "r78 tools: lint clean document" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r78 tools: toc duplicate anchor suffix" {
  let entries = @moonmark.table_of_contents("# A\n# A\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[1].anchor, "a-1")
}

///|
test "r78 tools: slugify keeps chinese" {
  assert_eq(@moonmark.slugify("你好世界"), "你好世界")
}

///|
test "r78 tools: diff added paragraph" {
  let entries = @moonmark.diff_documents("# A\n\none\n", "# A\n\none\n\ntwo\n")
  let (added, _, _, _) = @moonmark.diff_counts(entries)
  assert_eq(added, 1)
}

///|
test "r78 tools: diff removed paragraph" {
  let entries = @moonmark.diff_documents("# A\n\none\n\ntwo\n", "# A\n\none\n")
  let (_, removed, _, _) = @moonmark.diff_counts(entries)
  assert_eq(removed, 1)
}

///|
test "r78 tools: word diff html marks both sides" {
  let out = @moonmark.word_diff_html("hello world\n", "hello moon\n")
  assert_true(r78_contains(out, "world"))
  assert_true(r78_contains(out, "moon"))
}

///|
test "r78 tools: stream gfm heading" {
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, "# Hi\n\n")
  assert_true(r78_contains(out, "<h1>Hi</h1>"))
}

///|
test "r78 tools: regex digit search" {
  assert_true(
    match @moonmark.regex_search("\\d+", "abc123") {
      Ok(b) => b
      Err(_) => false
    },
  )
}

///|
test "r78 tools: analyze words count" {
  let a = @moonmark.analyze_document("# T\n\none two three\n")
  assert_eq(a.words, 4)
  assert_eq(a.headings, 1)
}

///|
test "r78 tools: plain text export" {
  let out = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r78_contains(out, "Hi"))
  assert_true(r78_contains(out, "text"))
}

///|
test "r78 tools: latex export heading" {
  let out = @moonmark.to_latex("# Hi\n")
  assert_true(r78_contains(out, "\\section"))
  assert_true(r78_contains(out, "Hi"))
}

///|
test "r78 tools: chat render drops div block" {
  assert_eq(@moonmark.render_chat("<div>hi</div>\n"), "")
}

///|
test "r78 tools: render page contains title" {
  let out = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(r78_contains(out, "My Title"))
  assert_true(r78_contains(out, "<h1>Hi</h1>"))
}

///|
test "r78 tools: front matter extracted" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\ntext\n",
  )
  assert_eq(fm["title"], "Hi")
  assert_true(r78_contains(body, "text"))
}

///|
test "r78 tools: slides split on separator" {
  let slides = @moonmark.render_slides(
    "# A\n\n---\n\n# B\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(r78_contains(slides[0], "A"))
  assert_true(r78_contains(slides[1], "B"))
}

///|
test "r78 tools: highlight moonbit code" {
  let html = @moonmark.highlight_code("fn main() {}\n".to_array(), "moonbit")
  assert_true(r78_contains(html, "<span"))
  assert_true(r78_contains(html, "main"))
}

///|
test "r78 tools: search index finds heading" {
  let idx = @moonmark.search_index("# Title\n\n## A\n")
  assert_true(idx.length() >= 2)
  assert_eq(idx[0].anchor, "title")
}
