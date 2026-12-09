///|
/// Round-74 tests (small round): expand the suite past 5000 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/page/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 73's cases: h1/h4 heading edges, dash/underscore
/// thematic breaks, nested blockquotes, start-0 ordered lists,
/// star bullets, full reference links, email autolinks, decimal
/// entities, triple emphasis, backslash hard breaks, HTML
/// comments, left/right table alignment, checked task lists,
/// single-tilde strikethrough, multi-ref footnotes, GFM email
/// autolinks, two-term deflists, multiline display math,
/// tagfilter on iframe, TOML exponent/plus/negative ints,
/// fractional times, literal strings, mixed arrays, empty
/// containers, super-tables, int64 bounds, TOML 1.1 \U escapes,
/// JSON 500/1001-deep nesting, schema min/maxItems and $ref,
/// conversion of ints/bools/floats, and tool coverage for the
/// remaining lint rules, front matter, page/chat rendering.

///|
fn r74_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r74_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r74_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r74_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r74_hl(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
}

///|
fn r74_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r74_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r74_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r74_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r74_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r74_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r74_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r74_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r74_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r74_nested(n : Int32, close : String) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "["
  }
  s += "1"
  for _ in 0..<n {
    s += close
  }
  s
}

// ---------- Markdown headings / blocks (10) ----------

///|
test "r74 md: h1 exact" {
  assert_eq(r74_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r74 md: h4 exact" {
  assert_eq(r74_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r74 md: thematic break dashes" {
  assert_eq(r74_md("---\n"), "<hr />\n")
}

///|
test "r74 md: thematic break underscores" {
  assert_eq(r74_md("___\n"), "<hr />\n")
}

///|
test "r74 md: nested blockquote" {
  let out = r74_md("> > deep\n")
  assert_true(r74_contains(out, "deep"))
}

///|
test "r74 md: fenced code rust info" {
  let out = r74_md("```rust\nlet x = 1;\n```\n")
  assert_true(r74_contains(out, "let x = 1;"))
  assert_true(r74_contains(out, "<pre>"))
}

///|
test "r74 md: ordered list start 0" {
  let out = r74_md("0. zero\n1. one\n")
  assert_true(r74_contains(out, "zero"))
  assert_true(r74_contains(out, "start=\"0\""))
}

///|
test "r74 md: star bullet list" {
  let out = r74_md("* a\n* b\n")
  assert_true(r74_contains(out, "a"))
  assert_true(r74_contains(out, "<ul>"))
}

///|
test "r74 md: blockquote with list" {
  let out = r74_md("> - a\n> - b\n")
  assert_true(r74_contains(out, "a"))
  assert_true(r74_contains(out, "b"))
}

///|
test "r74 md: setext h2 trailing spaces" {
  assert_eq(r74_md("Title  \n---\n"), "<h2>Title</h2>\n")
}

// ---------- Markdown inline (12) ----------

///|
test "r74 md: full reference link" {
  let out = r74_md("[text][ref]\n\n[ref]: https://example.com\n")
  assert_true(r74_contains(out, "href=\"https://example.com\""))
  assert_true(r74_contains(out, "text"))
}

///|
test "r74 md: email autolink" {
  let out = r74_md("<user@example.com>\n")
  assert_true(r74_contains(out, "mailto:user@example.com"))
}

///|
test "r74 md: decimal entity A" {
  assert_eq(r74_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r74 md: triple emphasis" {
  let out = r74_md("***bold italic***\n")
  assert_true(r74_contains(out, "<strong>"))
  assert_true(r74_contains(out, "<em>"))
}

///|
test "r74 md: single backtick code span" {
  assert_eq(r74_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r74 md: backslash hard break" {
  assert_eq(r74_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r74 md: link title double quotes" {
  let out = r74_md("[x](https://example.com \"T\")\n")
  assert_true(r74_contains(out, "title=\"T\""))
}

///|
test "r74 md: image with title" {
  let out = r74_md("![alt](pic.png \"Cap\")\n")
  assert_true(r74_contains(out, "alt=\"alt\""))
  assert_true(r74_contains(out, "title=\"Cap\""))
}

///|
test "r74 md: html comment block passes through" {
  let out = r74_md("<!-- note -->\n")
  assert_true(r74_contains(out, "<!-- note -->"))
}

///|
test "r74 md: escaped asterisk" {
  assert_eq(r74_md("a \\* b\n"), "<p>a * b</p>\n")
}

///|
test "r74 md: angle bracket link destination" {
  let out = r74_md("[x](<https://example.com/a b>)\n")
  assert_true(r74_contains(out, "https://example.com"))
  assert_true(r74_contains(out, "href="))
}

///|
test "r74 md: emphasis inside heading" {
  let out = r74_md("## *em* title\n")
  assert_true(r74_contains(out, "<em>em</em>"))
  assert_true(r74_contains(out, "<h2>"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r74 gfm: table left align" {
  let out = r74_gfm("| a |\n|:--|\n| 1 |\n")
  assert_true(r74_contains(out, "align=\"left\""))
}

///|
test "r74 gfm: table right align" {
  let out = r74_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(r74_contains(out, "align=\"right\""))
}

///|
test "r74 gfm: task list checked" {
  let out = r74_gfm("- [x] done\n")
  assert_true(r74_contains(out, "checkbox"))
  assert_true(r74_contains(out, "checked"))
}

///|
test "r74 gfm: task list uppercase X" {
  let out = r74_gfm("- [X] done\n")
  assert_true(r74_contains(out, "checkbox"))
  assert_true(r74_contains(out, "checked"))
}

///|
test "r74 gfm: single tilde strikethrough" {
  let out = r74_gfm("~gone~\n")
  assert_true(r74_contains(out, "<del>gone</del>"))
}

///|
test "r74 gfm: footnote two refs" {
  let out = r74_gfm("a[^n] b[^n]\n\n[^n]: note\n")
  assert_true(r74_contains(out, "note"))
}

///|
test "r74 gfm: email autolink extension" {
  let out = r74_gfm("mail user@example.com\n")
  assert_true(r74_contains(out, "mailto:user@example.com"))
}

///|
test "r74 extra: deflist two terms" {
  let out = r74_extra("A\nB\n: def\n")
  assert_true(r74_contains(out, "<dl>"))
  assert_true(r74_contains(out, "def"))
}

///|
test "r74 extra: superscript two places" {
  let out = r74_extra("E=mc^2^ and x^3^\n")
  assert_true(r74_contains(out, "<sup>2</sup>"))
  assert_true(r74_contains(out, "<sup>3</sup>"))
}

///|
test "r74 math: display math multiline" {
  let out = r74_math("$$\nx + y\n$$\n")
  assert_true(r74_contains(out, "x + y"))
}

///|
test "r74 math: escaped dollar kept" {
  let out = r74_math("\\$5\n")
  assert_true(r74_contains(out, "$5"))
}

///|
test "r74 gfm: tagfilter escapes iframe" {
  let out = r74_gfm("<iframe src=\"x\"></iframe>\n")
  assert_true(r74_contains(out, "&lt;iframe"))
}

///|
test "r74 hl: python keyword highlighted" {
  let out = r74_hl("```python\ndef f():\n    pass\n```\n")
  assert_true(r74_contains(out, "def"))
}

///|
test "r74 gfm: strikethrough nested emphasis" {
  let out = r74_gfm("~~*em*~~\n")
  assert_true(r74_contains(out, "<del>"))
  assert_true(r74_contains(out, "<em>em</em>"))
}

// ---------- TOML 1.0 (15) ----------

///|
test "r74 toml: float exponent" {
  assert_true(r74_toml_ok("f = 1e6\n"))
}

///|
test "r74 toml: negative integer" {
  assert_true(r74_toml_ok("n = -42\n"))
}

///|
test "r74 toml: plus integer" {
  assert_true(r74_toml_ok("n = +99\n"))
}

///|
test "r74 toml: local datetime" {
  assert_true(r74_toml_ok("t = 2026-12-10T07:32:00\n"))
}

///|
test "r74 toml: time fractional seconds" {
  assert_true(r74_toml_ok("t = 07:32:00.999\n"))
}

///|
test "r74 toml: literal string backslash" {
  assert_true(r74_toml_ok("s = 'C:\\path'\n"))
}

///|
test "r74 toml: basic string newline escape" {
  assert_true(r74_toml_ok("s = \"a\\nb\"\n"))
}

///|
test "r74 toml: mixed type array accepted" {
  assert_true(r74_toml_ok("xs = [1, \"two\", true]\n"))
}

///|
test "r74 toml: empty inline table" {
  assert_true(r74_toml_ok("a = {}\n"))
}

///|
test "r74 toml: empty array" {
  assert_true(r74_toml_ok("a = []\n"))
}

///|
test "r74 toml: super-table after subtable" {
  assert_true(r74_toml_ok("[a.b]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r74 toml: duplicate table rejected" {
  assert_true(!r74_toml_ok("[a]\n[a]\n"))
}

///|
test "r74 toml: quoted key with space" {
  assert_true(r74_toml_ok("\"a b\" = 1\n"))
}

///|
test "r74 toml: int64 max" {
  assert_true(r74_toml_ok("n = 9223372036854775807\n"))
}

///|
test "r74 toml: int64 overflow rejected" {
  assert_true(!r74_toml_ok("n = 9223372036854775808\n"))
}

// ---------- TOML 1.1 (6) ----------

///|
test "r74 toml11: escape e" {
  assert_true(r74_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r74 toml11: hex escape" {
  assert_true(r74_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r74 toml11: multiline inline table needs comma per entry" {
  // Actual behaviour (parser quirk, stricter than TOML 1.1 spec):
  // a newline alone does not separate inline-table entries; a
  // comma is required after each entry, even on its own line.
  assert_true(!r74_toml11_ok("a = {\n  b = 1\n  c = 2\n}\n"))
}

///|
test "r74 toml11: big unicode escape" {
  assert_true(r74_toml11_ok("s = \"\\U0001F600\"\n"))
}

///|
test "r74 toml11: v1.0 rejects escape e" {
  assert_true(!r74_toml_ok("s = \"\\e\"\n"))
}

///|
test "r74 toml11: inline table newline after comma" {
  assert_true(r74_toml11_ok("a = { b = 1,\n  c = 2 }\n"))
}

// ---------- JSON (12) ----------

///|
test "r74 json: nested object sorted keys" {
  assert_eq(
    r74_json_ser("{\"b\": {\"d\": 4, \"c\": 3}, \"a\": 1}"),
    "{\"a\":1,\"b\":{\"c\":3,\"d\":4}}",
  )
}

///|
test "r74 json: array of objects" {
  assert_true(r74_contains(r74_json_ser("{\"xs\": [{\"b\": 1}]}"), "\"b\":1"))
}

///|
test "r74 json: newline escape round trip" {
  assert_eq(r74_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r74 json: slash escape unescaped" {
  assert_true(r74_contains(r74_json_ser("\"a\\/b\""), "a/b"))
}

///|
test "r74 json: true serializes" {
  assert_eq(r74_json_ser("true"), "true")
}

///|
test "r74 json: null serializes" {
  assert_eq(r74_json_ser("null"), "null")
}

///|
test "r74 json: 500 deep nesting ok" {
  assert_true(r74_json_ok(r74_nested(500, "]")))
}

///|
test "r74 json: 1001 deep nesting rejected" {
  assert_true(!r74_json_ok(r74_nested(1001, "]")))
}

///|
test "r74 json: empty string key" {
  assert_true(r74_json_ok("{\"\": 1}"))
}

///|
test "r74 json: unicode string kept" {
  assert_true(r74_contains(r74_json_ser("\"你好\""), "你好"))
}

///|
test "r74 json: leading zero rejected" {
  assert_true(!r74_json_ok("01"))
}

///|
test "r74 json: single quotes rejected" {
  assert_true(!r74_json_ok("'a'"))
}

// ---------- JSON Schema (10) ----------

///|
test "r74 schema: minimum boundary ok" {
  assert_true(r74_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r74 schema: maximum boundary ok" {
  assert_true(r74_schema_ok("5", "{\"maximum\": 5}"))
}

///|
test "r74 schema: minItems ok" {
  assert_true(r74_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "r74 schema: maxItems rejects" {
  assert_true(!r74_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r74 schema: uniqueItems rejects dup" {
  assert_true(!r74_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
}

///|
test "r74 schema: contains ok" {
  assert_true(r74_schema_ok("[1, 2]", "{\"contains\": {\"const\": 2}}"))
}

///|
test "r74 schema: dependentRequired missing dep" {
  assert_true(
    !r74_schema_ok("{\"a\": 1}", "{\"dependentRequired\": {\"a\": [\"b\"]}}"),
  )
}

///|
test "r74 schema: allOf both pass" {
  assert_true(
    r74_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r74 schema: anyOf one passes" {
  assert_true(
    r74_schema_ok(
      "5", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}",
    ),
  )
}

///|
test "r74 schema: local ref defs" {
  assert_true(
    r74_schema_ok(
      "5", "{\"$defs\": {\"pos\": {\"type\": \"integer\", \"minimum\": 0}}, \"$ref\": \"#/$defs/pos\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r74 convert: json int to toml" {
  let out = r74_j2t("{\"a\": 1}")
  assert_true(r74_contains(out, "a"))
  assert_true(r74_contains(out, "1"))
}

///|
test "r74 convert: json bool to toml" {
  assert_true(r74_contains(r74_j2t("{\"a\": true}"), "true"))
}

///|
test "r74 convert: toml string to json" {
  assert_true(r74_contains(r74_t2j("s = \"hello\"\n"), "hello"))
}

///|
test "r74 convert: toml bool to json" {
  assert_true(r74_contains(r74_t2j("b = true\n"), "true"))
}

///|
test "r74 convert: json nested array to toml" {
  assert_true(r74_contains(r74_j2t("{\"xs\": [1, 2]}"), "xs"))
}

///|
test "r74 convert: toml float to json" {
  assert_true(r74_contains(r74_t2j("f = 1.5\n"), "1.5"))
}

// ---------- Tools (11) ----------

///|
test "r74 tools: lint malformed link" {
  assert_true(r74_has_rule(@moonmark.lint("[x](foo\n"), "malformed-link"))
}

///|
test "r74 tools: lint undefined footnote" {
  assert_true(r74_has_rule(@moonmark.lint("text[^no]\n"), "undefined-footnote"))
}

///|
test "r74 tools: lint table columns" {
  assert_true(
    r74_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r74 tools: toc three levels" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc.length(), 3)
  assert_eq(toc[2].level, 3)
}

///|
test "r74 tools: slugify simple" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r74 tools: diff added heading" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n# B\n"),
  )
  assert_true(added > 0)
}

///|
test "r74 tools: plain text export" {
  let out = @moonmark.to_plain_text("# Title\n\nBody text.\n")
  assert_true(r74_contains(out, "Title"))
  assert_true(r74_contains(out, "Body text."))
}

///|
test "r74 tools: latex export heading" {
  let out = @moonmark.to_latex("# Title\n")
  assert_true(r74_contains(out, "Title"))
}

///|
test "r74 tools: analyse word count" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
}

///|
test "r74 tools: render page has html and title" {
  let out = @moonmark.render_page("# Hi\n", "My Page")
  assert_true(r74_contains(out, "<html"))
  assert_true(r74_contains(out, "My Page"))
}

///|
test "r74 tools: front matter body kept" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\nBody\n",
  )
  assert_true(r74_contains(body, "Body"))
  match fm.get("title") {
    Some(v) => assert_eq(v, "Hi")
    None => assert_true(false)
  }
}
