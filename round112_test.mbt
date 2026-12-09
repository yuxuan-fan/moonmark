/// Round-112 tests (small round): expand the suite past 9600 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r112_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r112_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r112_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r112_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r112_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r112_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r112_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r112_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r112_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r112_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r112_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r112_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r112_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r112_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r112_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r112_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r112 md: atx h2" {
  assert_true(r112_contains(r112_md("## Two\n"), "<h2>Two</h2>"))
}

///|
test "r112 md: atx h4" {
  assert_true(r112_contains(r112_md("#### Four\n"), "<h4>Four</h4>"))
}

///|
test "r112 md: atx h5" {
  assert_true(r112_contains(r112_md("##### Five\n"), "<h5>Five</h5>"))
}

///|
test "r112 md: setext h1 equals" {
  assert_true(r112_contains(r112_md("Title\n=====\n"), "<h1>Title</h1>"))
}

///|
test "r112 md: thematic break dashes" {
  assert_true(r112_contains(r112_md("---\n"), "<hr"))
}

///|
test "r112 md: fenced code tilde" {
  let out = r112_md("~~~\ncode\n~~~\n")
  assert_true(r112_contains(out, "<pre><code") && r112_contains(out, "code"))
}

///|
test "r112 md: indented code after blank" {
  assert_true(r112_contains(r112_md("para\n\n    code\n"), "<pre><code>code"))
}

///|
test "r112 md: nested blockquote" {
  let out = r112_md("> a\n> > b\n")
  assert_true(r112_contains(out, "<blockquote>"))
}

///|
test "r112 md: blockquote lazy continuation" {
  let out = r112_md("> first\nsecond\n")
  assert_true(r112_contains(out, "first") && r112_contains(out, "second"))
}

///|
test "r112 md: ordered list start 3" {
  let out = r112_md("3. a\n4. b\n")
  assert_true(r112_contains(out, "<ol") && r112_contains(out, "<li>a</li>"))
}

///|
test "r112 md: ordered list paren marker" {
  assert_true(r112_contains(r112_md("1) a\n"), "<li>a</li>"))
}

///|
test "r112 md: loose list wraps paragraphs" {
  let out = r112_md("- a\n\n- b\n")
  assert_true(r112_contains(out, "<li>") && r112_contains(out, "<p>a</p>"))
}

///|
test "r112 md: list item with code span" {
  assert_true(r112_contains(r112_md("- `x`\n"), "<code>x</code>"))
}

///|
test "r112 md: html block comment" {
  assert_true(r112_contains(r112_md("<!-- hi -->\n"), "<!-- hi -->"))
}

///|
test "r112 md: html block div" {
  assert_true(r112_contains(r112_md("<div>\ntext\n</div>\n"), "<div>"))
}

///|
test "r112 md: paragraph soft break" {
  let out = r112_md("one\ntwo\n")
  assert_true(r112_contains(out, "one\ntwo"))
}

///|
test "r112 md: two paragraphs" {
  let out = r112_md("a\n\nb\n")
  assert_true(r112_contains(out, "<p>a</p>") && r112_contains(out, "<p>b</p>"))
}

///|
test "r112 md: empty doc renders empty" {
  assert_eq(r112_md(""), "")
}

///|
test "r112 md: crlf line endings" {
  assert_true(r112_contains(r112_md("# Hi\r\n"), "<h1>Hi</h1>"))
}

///|
test "r112 md: heading trailing spaces" {
  assert_true(r112_contains(r112_md("# Hi   \n"), "<h1>Hi</h1>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r112 inline: emphasis star" {
  assert_true(r112_contains(r112_md("*em*\n"), "<em>em</em>"))
}

///|
test "r112 inline: strong double star" {
  assert_true(r112_contains(r112_md("**strong**\n"), "<strong>strong</strong>"))
}

///|
test "r112 inline: emphasis underscore" {
  assert_true(r112_contains(r112_md("_em_\n"), "<em>em</em>"))
}

///|
test "r112 inline: strong double underscore" {
  assert_true(r112_contains(r112_md("__strong__\n"), "<strong>strong</strong>"))
}

///|
test "r112 inline: code span" {
  assert_true(r112_contains(r112_md("`code`\n"), "<code>code</code>"))
}

///|
test "r112 inline: double backtick code span" {
  assert_true(r112_contains(r112_md("``a ` b``\n"), "<code>a ` b</code>"))
}

///|
test "r112 inline: link with title" {
  let out = r112_md("[t](https://example.com \"Title\")\n")
  assert_true(r112_contains(out, "href=\"https://example.com\""))
}

///|
test "r112 inline: image alt and src" {
  let out = r112_md("![alt](img.png)\n")
  assert_true(
    r112_contains(out, "alt=\"alt\"") && r112_contains(out, "src=\"img.png\""),
  )
}

///|
test "r112 inline: autolink url" {
  assert_true(
    r112_contains(
      r112_md("<https://example.com>\n"),
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "r112 inline: autolink email" {
  assert_true(r112_contains(r112_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r112 inline: escaped star literal" {
  assert_true(r112_contains(r112_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r112 inline: entity amp" {
  assert_true(r112_contains(r112_md("&amp;\n"), "&amp;"))
}

///|
test "r112 inline: numeric entity A" {
  assert_true(r112_contains(r112_md("&#65;\n"), "A"))
}

///|
test "r112 inline: hard break two spaces" {
  assert_true(r112_contains(r112_md("a  \nb\n"), "<br"))
}

///|
test "r112 inline: soft break newline" {
  assert_true(r112_contains(r112_md("a\nb\n"), "a\nb"))
}

///|
test "r112 inline: shortcut reference link" {
  let out = r112_md("[foo]\n\n[foo]: /url\n")
  assert_true(r112_contains(out, "href=\"/url\""))
}

///|
test "r112 inline: collapsed reference link" {
  let out = r112_md("[foo][]\n\n[foo]: /url\n")
  assert_true(r112_contains(out, "href=\"/url\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r112 gfm: table left align" {
  let out = r112_gfm("| a |\n|:--|\n| 1 |\n")
  assert_true(
    r112_contains(out, "<table>") && r112_contains(out, "align=\"left\""),
  )
}

///|
test "r112 gfm: table right align" {
  let out = r112_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(r112_contains(out, "align=\"right\""))
}

///|
test "r112 gfm: table center align" {
  let out = r112_gfm("| a |\n|:--:|\n| 1 |\n")
  assert_true(r112_contains(out, "align=\"center\""))
}

///|
test "r112 gfm: strikethrough" {
  assert_true(r112_contains(r112_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r112 gfm: strikethrough nested emphasis" {
  let out = r112_gfm("~~*gone*~~\n")
  assert_true(
    r112_contains(out, "<del>") && r112_contains(out, "<em>gone</em>"),
  )
}

///|
test "r112 gfm: task list checked" {
  assert_true(r112_contains(r112_gfm("- [x] done\n"), "checked"))
}

///|
test "r112 gfm: task list unchecked" {
  let out = r112_gfm("- [ ] todo\n")
  assert_true(r112_contains(out, "checkbox") && !r112_contains(out, "checked"))
}

///|
test "r112 gfm: footnote definition" {
  assert_true(r112_contains(r112_gfm("Text[^a]\n\n[^a]: note\n"), "fn-a"))
}

///|
test "r112 gfm: footnote reuse link" {
  let out = r112_gfm("A[^f] B[^f]\n\n[^f]: note\n")
  assert_true(r112_contains(out, "fn-f") && r112_contains(out, "fnref-f-2"))
}

///|
test "r112 gfm: autolink www" {
  assert_true(
    r112_contains(r112_gfm("see www.example.com\n"), "www.example.com"),
  )
}

///|
test "r112 gfm: definition list" {
  let out = r112_deflist("Term\n:   Definition\n")
  assert_true(r112_contains(out, "<dl>") && r112_contains(out, "Definition"))
}

///|
test "r112 gfm: superscript" {
  assert_true(r112_contains(r112_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r112 gfm: subscript" {
  assert_true(r112_contains(r112_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r112 gfm: inline math" {
  assert_true(r112_contains(r112_math("$x^2$\n"), "math-inline"))
}

///|
test "r112 gfm: display math" {
  assert_true(r112_contains(r112_math("$$x^2$$\n"), "math-display"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r112 toml: integer" {
  assert_true(r112_toml_ok("n = 42\n"))
}

///|
test "r112 toml: negative integer" {
  assert_true(r112_toml_ok("n = -7\n"))
}

///|
test "r112 toml: float" {
  assert_true(r112_toml_ok("n = 3.14\n"))
}

///|
test "r112 toml: bool true and false" {
  assert_true(r112_toml_ok("a = true\nb = false\n"))
}

///|
test "r112 toml: basic string" {
  assert_true(r112_toml_ok("s = \"hi\"\n"))
}

///|
test "r112 toml: literal string" {
  assert_true(r112_toml_ok("s = 'hi'\n"))
}

///|
test "r112 toml: multiline basic string" {
  assert_true(r112_toml_ok("s = \"\"\"one\ntwo\"\"\"\n"))
}

///|
test "r112 toml: array" {
  assert_true(r112_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r112 toml: inline table" {
  assert_true(r112_toml_ok("p = {x = 1, y = 2}\n"))
}

///|
test "r112 toml: datetime" {
  assert_true(r112_toml_ok("d = 2026-12-10T07:32:00Z\n"))
}

///|
test "r112 toml: local date" {
  assert_true(r112_toml_ok("d = 2026-12-10\n"))
}

///|
test "r112 toml: local time" {
  assert_true(r112_toml_ok("t = 07:32:00\n"))
}

///|
test "r112 toml: dotted key" {
  assert_true(r112_toml_ok("a.b.c = 1\n"))
}

///|
test "r112 toml: quoted key" {
  assert_true(r112_toml_ok("\"my key\" = 1\n"))
}

///|
test "r112 toml: duplicate key rejected" {
  assert_true(!r112_toml_ok("a = 1\na = 2\n"))
}

///|
test "r112 toml: leading zero integer rejected" {
  assert_true(!r112_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r112 toml11: escape e" {
  assert_true(r112_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r112 toml11: escape x41" {
  assert_true(r112_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r112 toml11: multiline inline table" {
  assert_true(r112_toml11_ok("p = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r112 toml11: inline table trailing comma" {
  assert_true(r112_toml11_ok("p = {x = 1,}\n"))
}

///|
test "r112 toml11: time without seconds" {
  assert_true(r112_toml11_ok("t = 07:32\n"))
}

///|
test "r112 toml11: inline table comment" {
  assert_true(r112_toml11_ok("p = {x = 1, # note\n y = 2}\n"))
}

///|
test "r112 toml11: isolated cr rejected" {
  assert_true(!r112_toml11_ok("s = \"a\rb\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r112 json: object parse" {
  assert_true(r112_json_ok("{\"a\": 1}"))
}

///|
test "r112 json: array parse" {
  assert_true(r112_json_ok("[1, 2, 3]"))
}

///|
test "r112 json: nested structure" {
  assert_true(r112_json_ok("{\"a\": {\"b\": [true, null]}}"))
}

///|
test "r112 json: string escape" {
  assert_true(r112_json_ok("\"a\\nb\""))
}

///|
test "r112 json: unicode escape" {
  assert_eq(r112_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r112 json: surrogate pair" {
  assert_true(r112_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r112 json: integer number" {
  assert_eq(r112_json_ser("42"), "42")
}

///|
test "r112 json: float number" {
  assert_true(r112_json_ok("3.14"))
}

///|
test "r112 json: exponent number" {
  assert_true(r112_json_ok("1e10"))
}

///|
test "r112 json: negative zero" {
  assert_true(r112_json_ok("-0"))
}

///|
test "r112 json: literals true false null" {
  assert_true(r112_json_ok("[true, false, null]"))
}

///|
test "r112 json: duplicate key last wins" {
  assert_eq(r112_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r112 json: trailing comma rejected" {
  assert_true(!r112_json_ok("[1, 2,]"))
}

///|
test "r112 json: single quotes rejected" {
  assert_true(!r112_json_ok("{'a': 1}"))
}

// ---------- JSON Schema (11) ----------

///|
test "r112 schema: type string ok" {
  assert_true(r112_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r112 schema: type string fail" {
  assert_true(!r112_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r112 schema: type integer" {
  assert_true(r112_schema_ok("7", "{\"type\": \"integer\"}"))
}

///|
test "r112 schema: minimum" {
  assert_true(r112_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r112 schema: maximum fail" {
  assert_true(!r112_schema_ok("99", "{\"maximum\": 10}"))
}

///|
test "r112 schema: minLength" {
  assert_true(r112_schema_ok("\"abcd\"", "{\"minLength\": 3}"))
}

///|
test "r112 schema: maxLength fail" {
  assert_true(!r112_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"))
}

///|
test "r112 schema: required present" {
  assert_true(r112_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r112 schema: required missing" {
  assert_true(!r112_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r112 schema: enum match" {
  assert_true(r112_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r112 schema: const match" {
  assert_true(r112_schema_ok("42", "{\"const\": 42}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r112 conv: json null to toml errors" {
  assert_eq(r112_j2t("{\"a\": null}"), "ERR")
}

///|
test "r112 conv: json int to toml" {
  assert_true(r112_contains(r112_j2t("{\"n\": 42}"), "42"))
}

///|
test "r112 conv: json string to toml" {
  assert_true(r112_contains(r112_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r112 conv: toml int to json" {
  assert_true(r112_contains(r112_t2j("n = 42\n"), "42"))
}

///|
test "r112 conv: toml datetime to json string" {
  assert_true(r112_contains(r112_t2j("d = 2026-12-10\n"), "2026-12-10"))
}

///|
test "r112 conv: toml inf to json errors" {
  assert_eq(r112_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r112 tools: lint empty link" {
  assert_true(r112_has_rule(@moonmark.lint("[t]()\n"), "empty-link"))
}

///|
test "r112 tools: lint heading jump" {
  assert_true(r112_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r112 tools: lint undefined ref" {
  assert_true(r112_has_rule(@moonmark.lint("[a][x]\n"), "undefined-ref"))
}

///|
test "r112 tools: lint unclosed code fence" {
  assert_true(
    r112_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r112 tools: toc one entry" {
  assert_eq(@moonmark.table_of_contents("# A\n").length(), 1)
}

///|
test "r112 tools: toc three entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r112 tools: toc no headings" {
  assert_eq(@moonmark.table_of_contents("plain text\n").length(), 0)
}

///|
test "r112 tools: slugify lowercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r112 tools: slugify two words" {
  assert_eq(@moonmark.slugify("a b"), "a-b")
}

///|
test "r112 tools: analyze words" {
  assert_eq(@moonmark.analyze_document("one two\n").words, 2)
}

///|
test "r112 tools: analyze empty" {
  assert_eq(@moonmark.analyze_document("").words, 0)
}

///|
test "r112 tools: diff counts changed doc" {
  let (_a, _r, u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_true(c == 1 && u == 0)
}

///|
test "r112 tools: render page title" {
  assert_true(r112_contains(@moonmark.render_page("# Hi\n", "T2"), "T2"))
}

///|
test "r112 tools: render slides one slide" {
  assert_eq(
    @moonmark.render_slides("# A\n", @moonmark.commonmark_options()).length(),
    1,
  )
}

///|
test "r112 tools: regex letters match" {
  assert_true(r112_regex("[a-z]+", "hello"))
}

///|
test "r112 tools: regex digits no match" {
  assert_true(!r112_regex("[0-9]+", "abc"))
}
