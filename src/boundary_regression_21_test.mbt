/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn boundary_regression_21_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_21_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_21_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_21_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_21_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_21_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_21_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_21_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_21_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_21_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_21_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_21_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_21_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_21_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_21_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_21_has_rule(
  issues : Array[@moonmark.LintIssue],
  rule : String,
) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown blocks (20) ----------

///|
test "boundary_regression_21 md: atx h2" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("## Two\n"),
      "<h2>Two</h2>",
    ),
  )
}

///|
test "boundary_regression_21 md: atx h4" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("#### Four\n"),
      "<h4>Four</h4>",
    ),
  )
}

///|
test "boundary_regression_21 md: atx h5" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("##### Five\n"),
      "<h5>Five</h5>",
    ),
  )
}

///|
test "boundary_regression_21 md: setext h1 equals" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("Title\n=====\n"),
      "<h1>Title</h1>",
    ),
  )
}

///|
test "boundary_regression_21 md: thematic break dashes" {
  assert_true(
    boundary_regression_21_contains(boundary_regression_21_md("---\n"), "<hr"),
  )
}

///|
test "boundary_regression_21 md: fenced code tilde" {
  let out = boundary_regression_21_md("~~~\ncode\n~~~\n")
  assert_true(
    boundary_regression_21_contains(out, "<pre><code") &&
    boundary_regression_21_contains(out, "code"),
  )
}

///|
test "boundary_regression_21 md: indented code after blank" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("para\n\n    code\n"),
      "<pre><code>code",
    ),
  )
}

///|
test "boundary_regression_21 md: nested blockquote" {
  let out = boundary_regression_21_md("> a\n> > b\n")
  assert_true(boundary_regression_21_contains(out, "<blockquote>"))
}

///|
test "boundary_regression_21 md: blockquote lazy continuation" {
  let out = boundary_regression_21_md("> first\nsecond\n")
  assert_true(
    boundary_regression_21_contains(out, "first") &&
    boundary_regression_21_contains(out, "second"),
  )
}

///|
test "boundary_regression_21 md: ordered list start 3" {
  let out = boundary_regression_21_md("3. a\n4. b\n")
  assert_true(
    boundary_regression_21_contains(out, "<ol") &&
    boundary_regression_21_contains(out, "<li>a</li>"),
  )
}

///|
test "boundary_regression_21 md: ordered list paren marker" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("1) a\n"),
      "<li>a</li>",
    ),
  )
}

///|
test "boundary_regression_21 md: loose list wraps paragraphs" {
  let out = boundary_regression_21_md("- a\n\n- b\n")
  assert_true(
    boundary_regression_21_contains(out, "<li>") &&
    boundary_regression_21_contains(out, "<p>a</p>"),
  )
}

///|
test "boundary_regression_21 md: list item with code span" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("- `x`\n"),
      "<code>x</code>",
    ),
  )
}

///|
test "boundary_regression_21 md: html block comment" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("<!-- hi -->\n"),
      "<!-- hi -->",
    ),
  )
}

///|
test "boundary_regression_21 md: html block div" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("<div>\ntext\n</div>\n"),
      "<div>",
    ),
  )
}

///|
test "boundary_regression_21 md: paragraph soft break" {
  let out = boundary_regression_21_md("one\ntwo\n")
  assert_true(boundary_regression_21_contains(out, "one\ntwo"))
}

///|
test "boundary_regression_21 md: two paragraphs" {
  let out = boundary_regression_21_md("a\n\nb\n")
  assert_true(
    boundary_regression_21_contains(out, "<p>a</p>") &&
    boundary_regression_21_contains(out, "<p>b</p>"),
  )
}

///|
test "boundary_regression_21 md: empty doc renders empty" {
  assert_eq(boundary_regression_21_md(""), "")
}

///|
test "boundary_regression_21 md: crlf line endings" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("# Hi\r\n"),
      "<h1>Hi</h1>",
    ),
  )
}

///|
test "boundary_regression_21 md: heading trailing spaces" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("# Hi   \n"),
      "<h1>Hi</h1>",
    ),
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_21 inline: emphasis star" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("*em*\n"),
      "<em>em</em>",
    ),
  )
}

///|
test "boundary_regression_21 inline: strong double star" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("**strong**\n"),
      "<strong>strong</strong>",
    ),
  )
}

///|
test "boundary_regression_21 inline: emphasis underscore" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("_em_\n"),
      "<em>em</em>",
    ),
  )
}

///|
test "boundary_regression_21 inline: strong double underscore" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("__strong__\n"),
      "<strong>strong</strong>",
    ),
  )
}

///|
test "boundary_regression_21 inline: code span" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("`code`\n"),
      "<code>code</code>",
    ),
  )
}

///|
test "boundary_regression_21 inline: double backtick code span" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("``a ` b``\n"),
      "<code>a ` b</code>",
    ),
  )
}

///|
test "boundary_regression_21 inline: link with title" {
  let out = boundary_regression_21_md("[t](https://example.com \"Title\")\n")
  assert_true(
    boundary_regression_21_contains(out, "href=\"https://example.com\""),
  )
}

///|
test "boundary_regression_21 inline: image alt and src" {
  let out = boundary_regression_21_md("![alt](img.png)\n")
  assert_true(
    boundary_regression_21_contains(out, "alt=\"alt\"") &&
    boundary_regression_21_contains(out, "src=\"img.png\""),
  )
}

///|
test "boundary_regression_21 inline: autolink url" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("<https://example.com>\n"),
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "boundary_regression_21 inline: autolink email" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("<a@b.com>\n"),
      "a@b.com",
    ),
  )
}

///|
test "boundary_regression_21 inline: escaped star literal" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("\\*not em\\*\n"),
      "*not em*",
    ),
  )
}

///|
test "boundary_regression_21 inline: entity amp" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("&amp;\n"),
      "&amp;",
    ),
  )
}

///|
test "boundary_regression_21 inline: numeric entity A" {
  assert_true(
    boundary_regression_21_contains(boundary_regression_21_md("&#65;\n"), "A"),
  )
}

///|
test "boundary_regression_21 inline: hard break two spaces" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_md("a  \nb\n"),
      "<br",
    ),
  )
}

///|
test "boundary_regression_21 inline: soft break newline" {
  assert_true(
    boundary_regression_21_contains(boundary_regression_21_md("a\nb\n"), "a\nb"),
  )
}

///|
test "boundary_regression_21 inline: shortcut reference link" {
  let out = boundary_regression_21_md("[foo]\n\n[foo]: /url\n")
  assert_true(boundary_regression_21_contains(out, "href=\"/url\""))
}

///|
test "boundary_regression_21 inline: collapsed reference link" {
  let out = boundary_regression_21_md("[foo][]\n\n[foo]: /url\n")
  assert_true(boundary_regression_21_contains(out, "href=\"/url\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_21 gfm: table left align" {
  let out = boundary_regression_21_gfm("| a |\n|:--|\n| 1 |\n")
  assert_true(
    boundary_regression_21_contains(out, "<table>") &&
    boundary_regression_21_contains(out, "align=\"left\""),
  )
}

///|
test "boundary_regression_21 gfm: table right align" {
  let out = boundary_regression_21_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(boundary_regression_21_contains(out, "align=\"right\""))
}

///|
test "boundary_regression_21 gfm: table center align" {
  let out = boundary_regression_21_gfm("| a |\n|:--:|\n| 1 |\n")
  assert_true(boundary_regression_21_contains(out, "align=\"center\""))
}

///|
test "boundary_regression_21 gfm: strikethrough" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_gfm("~~gone~~\n"),
      "<del>gone</del>",
    ),
  )
}

///|
test "boundary_regression_21 gfm: strikethrough nested emphasis" {
  let out = boundary_regression_21_gfm("~~*gone*~~\n")
  assert_true(
    boundary_regression_21_contains(out, "<del>") &&
    boundary_regression_21_contains(out, "<em>gone</em>"),
  )
}

///|
test "boundary_regression_21 gfm: task list checked" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_gfm("- [x] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_21 gfm: task list unchecked" {
  let out = boundary_regression_21_gfm("- [ ] todo\n")
  assert_true(
    boundary_regression_21_contains(out, "checkbox") &&
    !boundary_regression_21_contains(out, "checked"),
  )
}

///|
test "boundary_regression_21 gfm: footnote definition" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_gfm("Text[^a]\n\n[^a]: note\n"),
      "fn-a",
    ),
  )
}

///|
test "boundary_regression_21 gfm: footnote reuse link" {
  let out = boundary_regression_21_gfm("A[^f] B[^f]\n\n[^f]: note\n")
  assert_true(
    boundary_regression_21_contains(out, "fn-f") &&
    boundary_regression_21_contains(out, "fnref-f-2"),
  )
}

///|
test "boundary_regression_21 gfm: autolink www" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_gfm("see www.example.com\n"),
      "www.example.com",
    ),
  )
}

///|
test "boundary_regression_21 gfm: definition list" {
  let out = boundary_regression_21_deflist("Term\n:   Definition\n")
  assert_true(
    boundary_regression_21_contains(out, "<dl>") &&
    boundary_regression_21_contains(out, "Definition"),
  )
}

///|
test "boundary_regression_21 gfm: superscript" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_sup("x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_21 gfm: subscript" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_21 gfm: inline math" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_math("$x^2$\n"),
      "math-inline",
    ),
  )
}

///|
test "boundary_regression_21 gfm: display math" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_math("$$x^2$$\n"),
      "math-display",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_21 toml: integer" {
  assert_true(boundary_regression_21_toml_ok("n = 42\n"))
}

///|
test "boundary_regression_21 toml: negative integer" {
  assert_true(boundary_regression_21_toml_ok("n = -7\n"))
}

///|
test "boundary_regression_21 toml: float" {
  assert_true(boundary_regression_21_toml_ok("n = 3.14\n"))
}

///|
test "boundary_regression_21 toml: bool true and false" {
  assert_true(boundary_regression_21_toml_ok("a = true\nb = false\n"))
}

///|
test "boundary_regression_21 toml: basic string" {
  assert_true(boundary_regression_21_toml_ok("s = \"hi\"\n"))
}

///|
test "boundary_regression_21 toml: literal string" {
  assert_true(boundary_regression_21_toml_ok("s = 'hi'\n"))
}

///|
test "boundary_regression_21 toml: multiline basic string" {
  assert_true(boundary_regression_21_toml_ok("s = \"\"\"one\ntwo\"\"\"\n"))
}

///|
test "boundary_regression_21 toml: array" {
  assert_true(boundary_regression_21_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "boundary_regression_21 toml: inline table" {
  assert_true(boundary_regression_21_toml_ok("p = {x = 1, y = 2}\n"))
}

///|
test "boundary_regression_21 toml: datetime" {
  assert_true(boundary_regression_21_toml_ok("d = 2026-12-10T07:32:00Z\n"))
}

///|
test "boundary_regression_21 toml: local date" {
  assert_true(boundary_regression_21_toml_ok("d = 2026-12-10\n"))
}

///|
test "boundary_regression_21 toml: local time" {
  assert_true(boundary_regression_21_toml_ok("t = 07:32:00\n"))
}

///|
test "boundary_regression_21 toml: dotted key" {
  assert_true(boundary_regression_21_toml_ok("a.b.c = 1\n"))
}

///|
test "boundary_regression_21 toml: quoted key" {
  assert_true(boundary_regression_21_toml_ok("\"my key\" = 1\n"))
}

///|
test "boundary_regression_21 toml: duplicate key rejected" {
  assert_true(!boundary_regression_21_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_21 toml: leading zero integer rejected" {
  assert_true(!boundary_regression_21_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_21 toml11: escape e" {
  assert_true(boundary_regression_21_toml11_ok("s = \"\\e\"\n"))
}

///|
test "boundary_regression_21 toml11: escape x41" {
  assert_true(boundary_regression_21_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "boundary_regression_21 toml11: multiline inline table" {
  assert_true(
    boundary_regression_21_toml11_ok("p = {\n  x = 1,\n  y = 2,\n}\n"),
  )
}

///|
test "boundary_regression_21 toml11: inline table trailing comma" {
  assert_true(boundary_regression_21_toml11_ok("p = {x = 1,}\n"))
}

///|
test "boundary_regression_21 toml11: time without seconds" {
  assert_true(boundary_regression_21_toml11_ok("t = 07:32\n"))
}

///|
test "boundary_regression_21 toml11: inline table comment" {
  assert_true(boundary_regression_21_toml11_ok("p = {x = 1, # note\n y = 2}\n"))
}

///|
test "boundary_regression_21 toml11: isolated cr rejected" {
  assert_true(!boundary_regression_21_toml11_ok("s = \"a\rb\"\n"))
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_21 json: object parse" {
  assert_true(boundary_regression_21_json_ok("{\"a\": 1}"))
}

///|
test "boundary_regression_21 json: array parse" {
  assert_true(boundary_regression_21_json_ok("[1, 2, 3]"))
}

///|
test "boundary_regression_21 json: nested structure" {
  assert_true(boundary_regression_21_json_ok("{\"a\": {\"b\": [true, null]}}"))
}

///|
test "boundary_regression_21 json: string escape" {
  assert_true(boundary_regression_21_json_ok("\"a\\nb\""))
}

///|
test "boundary_regression_21 json: unicode escape" {
  assert_eq(boundary_regression_21_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "boundary_regression_21 json: surrogate pair" {
  assert_true(boundary_regression_21_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "boundary_regression_21 json: integer number" {
  assert_eq(boundary_regression_21_json_ser("42"), "42")
}

///|
test "boundary_regression_21 json: float number" {
  assert_true(boundary_regression_21_json_ok("3.14"))
}

///|
test "boundary_regression_21 json: exponent number" {
  assert_true(boundary_regression_21_json_ok("1e10"))
}

///|
test "boundary_regression_21 json: negative zero" {
  assert_true(boundary_regression_21_json_ok("-0"))
}

///|
test "boundary_regression_21 json: literals true false null" {
  assert_true(boundary_regression_21_json_ok("[true, false, null]"))
}

///|
test "boundary_regression_21 json: duplicate key last wins" {
  assert_eq(
    boundary_regression_21_json_ser("{\"a\": 1, \"a\": 2}"),
    "{\"a\":2}",
  )
}

///|
test "boundary_regression_21 json: trailing comma rejected" {
  assert_true(!boundary_regression_21_json_ok("[1, 2,]"))
}

///|
test "boundary_regression_21 json: single quotes rejected" {
  assert_true(!boundary_regression_21_json_ok("{'a': 1}"))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_21 schema: type string ok" {
  assert_true(
    boundary_regression_21_schema_ok("\"hi\"", "{\"type\": \"string\"}"),
  )
}

///|
test "boundary_regression_21 schema: type string fail" {
  assert_true(!boundary_regression_21_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "boundary_regression_21 schema: type integer" {
  assert_true(boundary_regression_21_schema_ok("7", "{\"type\": \"integer\"}"))
}

///|
test "boundary_regression_21 schema: minimum" {
  assert_true(boundary_regression_21_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "boundary_regression_21 schema: maximum fail" {
  assert_true(!boundary_regression_21_schema_ok("99", "{\"maximum\": 10}"))
}

///|
test "boundary_regression_21 schema: minLength" {
  assert_true(
    boundary_regression_21_schema_ok("\"abcd\"", "{\"minLength\": 3}"),
  )
}

///|
test "boundary_regression_21 schema: maxLength fail" {
  assert_true(
    !boundary_regression_21_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"),
  )
}

///|
test "boundary_regression_21 schema: required present" {
  assert_true(
    boundary_regression_21_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"),
  )
}

///|
test "boundary_regression_21 schema: required missing" {
  assert_true(
    !boundary_regression_21_schema_ok("{}", "{\"required\": [\"a\"]}"),
  )
}

///|
test "boundary_regression_21 schema: enum match" {
  assert_true(
    boundary_regression_21_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_21 schema: const match" {
  assert_true(boundary_regression_21_schema_ok("42", "{\"const\": 42}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "boundary_regression_21 conv: json null to toml errors" {
  assert_eq(boundary_regression_21_j2t("{\"a\": null}"), "ERR")
}

///|
test "boundary_regression_21 conv: json int to toml" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_j2t("{\"n\": 42}"),
      "42",
    ),
  )
}

///|
test "boundary_regression_21 conv: json string to toml" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_j2t("{\"s\": \"hi\"}"),
      "hi",
    ),
  )
}

///|
test "boundary_regression_21 conv: toml int to json" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_t2j("n = 42\n"),
      "42",
    ),
  )
}

///|
test "boundary_regression_21 conv: toml datetime to json string" {
  assert_true(
    boundary_regression_21_contains(
      boundary_regression_21_t2j("d = 2026-12-10\n"),
      "2026-12-10",
    ),
  )
}

///|
test "boundary_regression_21 conv: toml inf to json errors" {
  assert_eq(boundary_regression_21_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_21 tools: lint empty link" {
  assert_true(
    boundary_regression_21_has_rule(@moonmark.lint("[t]()\n"), "empty-link"),
  )
}

///|
test "boundary_regression_21 tools: lint heading jump" {
  assert_true(
    boundary_regression_21_has_rule(
      @moonmark.lint("# A\n### B\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_21 tools: lint undefined ref" {
  assert_true(
    boundary_regression_21_has_rule(@moonmark.lint("[a][x]\n"), "undefined-ref"),
  )
}

///|
test "boundary_regression_21 tools: lint unclosed code fence" {
  assert_true(
    boundary_regression_21_has_rule(
      @moonmark.lint("```\ncode\n"),
      "unclosed-code-fence",
    ),
  )
}

///|
test "boundary_regression_21 tools: toc one entry" {
  assert_eq(@moonmark.table_of_contents("# A\n").length(), 1)
}

///|
test "boundary_regression_21 tools: toc three entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "boundary_regression_21 tools: toc no headings" {
  assert_eq(@moonmark.table_of_contents("plain text\n").length(), 0)
}

///|
test "boundary_regression_21 tools: slugify lowercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "boundary_regression_21 tools: slugify two words" {
  assert_eq(@moonmark.slugify("a b"), "a-b")
}

///|
test "boundary_regression_21 tools: analyze words" {
  assert_eq(@moonmark.analyze_document("one two\n").words, 2)
}

///|
test "boundary_regression_21 tools: analyze empty" {
  assert_eq(@moonmark.analyze_document("").words, 0)
}

///|
test "boundary_regression_21 tools: diff counts changed doc" {
  let (_a, _r, u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_true(c == 1 && u == 0)
}

///|
test "boundary_regression_21 tools: render page title" {
  assert_true(
    boundary_regression_21_contains(@moonmark.render_page("# Hi\n", "T2"), "T2"),
  )
}

///|
test "boundary_regression_21 tools: render slides one slide" {
  assert_eq(
    @moonmark.render_slides("# A\n", @moonmark.commonmark_options()).length(),
    1,
  )
}

///|
test "boundary_regression_21 tools: regex letters match" {
  assert_true(boundary_regression_21_regex("[a-z]+", "hello"))
}

///|
test "boundary_regression_21 tools: regex digits no match" {
  assert_true(!boundary_regression_21_regex("[0-9]+", "abc"))
}
