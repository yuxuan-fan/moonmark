/// Round-111 tests (small round): expand the suite past 9500 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r111_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r111_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r111_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r111_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r111_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r111_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r111_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r111_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r111_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r111_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r111_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r111_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r111_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r111_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r111_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r111_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r111 md: atx h1" {
  assert_true(r111_contains(r111_md("# One\n"), "<h1>One</h1>"))
}

///|
test "r111 md: atx h3" {
  assert_true(r111_contains(r111_md("### Three\n"), "<h3>Three</h3>"))
}

///|
test "r111 md: atx h6" {
  assert_true(r111_contains(r111_md("###### Six\n"), "<h6>Six</h6>"))
}

///|
test "r111 md: atx closed heading" {
  assert_true(r111_contains(r111_md("## Two ##\n"), "<h2>Two</h2>"))
}

///|
test "r111 md: setext h2 dashes" {
  assert_true(r111_contains(r111_md("Sub\n---\n"), "<h2>Sub</h2>"))
}

///|
test "r111 md: thematic break asterisks" {
  assert_true(r111_contains(r111_md("***\n"), "<hr"))
}

///|
test "r111 md: thematic break underscores" {
  assert_true(r111_contains(r111_md("___\n"), "<hr"))
}

///|
test "r111 md: fenced code with lang" {
  let out = r111_md("```js\nx\n```\n")
  assert_true(r111_contains(out, "<pre><code") && r111_contains(out, "x"))
}

///|
test "r111 md: indented code block" {
  assert_true(r111_contains(r111_md("    code\n"), "<pre><code>code"))
}

///|
test "r111 md: blockquote plain" {
  assert_true(r111_contains(r111_md("> quote\n"), "<blockquote>"))
}

///|
test "r111 md: blockquote with heading" {
  assert_true(r111_contains(r111_md("> # Hi\n"), "<h1>Hi</h1>"))
}

///|
test "r111 md: unordered list dash" {
  let out = r111_md("- a\n- b\n")
  assert_true(r111_contains(out, "<ul>") && r111_contains(out, "<li>a</li>"))
}

///|
test "r111 md: unordered list asterisk" {
  assert_true(r111_contains(r111_md("* a\n"), "<li>a</li>"))
}

///|
test "r111 md: ordered list" {
  assert_true(r111_contains(r111_md("1. one\n2. two\n"), "<ol>"))
}

///|
test "r111 md: nested list" {
  assert_true(r111_contains(r111_md("- a\n  - b\n"), "<li>b</li>"))
}

///|
test "r111 md: loose list wraps paragraphs" {
  assert_true(r111_contains(r111_md("- a\n\n- b\n"), "<p>a</p>"))
}

///|
test "r111 md: two line paragraph" {
  assert_true(r111_contains(r111_md("a\nb\n"), "<p>a"))
}

///|
test "r111 md: html block div" {
  assert_true(r111_contains(r111_md("<div>\nhello\n</div>\n"), "<div>"))
}

///|
test "r111 md: html comment block" {
  assert_true(r111_contains(r111_md("<!-- note -->\n"), "<!-- note -->"))
}

///|
test "r111 md: heading with link" {
  assert_true(r111_contains(r111_md("# [x](/u)\n"), "<a href=\"/u\">x</a>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r111 inline: emphasis star" {
  assert_true(r111_contains(r111_md("*em*\n"), "<em>em</em>"))
}

///|
test "r111 inline: strong star" {
  assert_true(r111_contains(r111_md("**bold**\n"), "<strong>bold</strong>"))
}

///|
test "r111 inline: emphasis underscore" {
  assert_true(r111_contains(r111_md("_em_\n"), "<em>em</em>"))
}

///|
test "r111 inline: code span" {
  assert_true(r111_contains(r111_md("`code`\n"), "<code>code</code>"))
}

///|
test "r111 inline: double backtick code span" {
  assert_true(r111_contains(r111_md("``a ` b``\n"), "<code>a ` b</code>"))
}

///|
test "r111 inline: link" {
  assert_true(
    r111_contains(
      r111_md("[t](http://e.com)\n"),
      "<a href=\"http://e.com\">t</a>",
    ),
  )
}

///|
test "r111 inline: link with title" {
  assert_true(r111_contains(r111_md("[t](/u \"Title\")\n"), "title=\"Title\""))
}

///|
test "r111 inline: image" {
  let out = r111_md("![alt](/i.png)\n")
  assert_true(r111_contains(out, "<img") && r111_contains(out, "alt=\"alt\""))
}

///|
test "r111 inline: full reference link" {
  assert_true(
    r111_contains(r111_md("[t][r]\n\n[r]: /u\n"), "<a href=\"/u\">t</a>"),
  )
}

///|
test "r111 inline: shortcut reference link" {
  assert_true(
    r111_contains(r111_md("[foo]\n\n[foo]: /u\n"), "<a href=\"/u\">foo</a>"),
  )
}

///|
test "r111 inline: autolink url" {
  assert_true(
    r111_contains(r111_md("<http://e.com>\n"), "<a href=\"http://e.com\">"),
  )
}

///|
test "r111 inline: autolink email" {
  assert_true(r111_contains(r111_md("<a@b.com>\n"), "mailto:a@b.com"))
}

///|
test "r111 inline: escaped star not emphasis" {
  let out = r111_md("\\*not em\\*\n")
  assert_true(r111_contains(out, "*not em*") && !r111_contains(out, "<em>"))
}

///|
test "r111 inline: amp entity" {
  assert_true(r111_contains(r111_md("&amp;\n"), "&amp;"))
}

///|
test "r111 inline: numeric entity star" {
  assert_true(r111_contains(r111_md("&#42;\n"), "*"))
}

///|
test "r111 inline: hard break" {
  assert_true(r111_contains(r111_md("a  \nb\n"), "<br"))
}

///|
test "r111 inline: soft break keeps newline" {
  assert_true(r111_contains(r111_md("a\nb\n"), "a\nb"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r111 gfm: table" {
  let out = r111_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r111_contains(out, "<table>") && r111_contains(out, "<td>1</td>"))
}

///|
test "r111 gfm: table right align" {
  assert_true(
    r111_contains(r111_gfm("| a |\n|--:|\n| 1 |\n"), "align=\"right\""),
  )
}

///|
test "r111 gfm: strikethrough" {
  assert_true(r111_contains(r111_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r111 gfm: task list unchecked" {
  assert_true(r111_contains(r111_gfm("- [ ] todo\n"), "type=\"checkbox\""))
}

///|
test "r111 gfm: task list checked" {
  assert_true(r111_contains(r111_gfm("- [x] done\n"), "checked"))
}

///|
test "r111 gfm: footnote ref" {
  assert_true(r111_contains(r111_gfm("Text[^1]\n\n[^1]: note\n"), "fn-1"))
}

///|
test "r111 gfm: www autolink" {
  assert_true(r111_contains(r111_gfm("www.example.com\n"), "www.example.com"))
}

///|
test "r111 extra: superscript" {
  assert_true(r111_contains(r111_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r111 extra: subscript" {
  assert_true(r111_contains(r111_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r111 math: inline formula" {
  assert_true(r111_contains(r111_math("$E=mc^2$\n"), "E=mc^2"))
}

///|
test "r111 math: display formula" {
  assert_true(r111_contains(r111_math("$$\nx^2\n$$\n"), "x^2"))
}

///|
test "r111 extra: definition list" {
  let out = r111_deflist("Term\n: def\n")
  assert_true(r111_contains(out, "<dl>") && r111_contains(out, "<dt>Term</dt>"))
}

///|
test "r111 extra: definition list multi" {
  assert_true(r111_contains(r111_deflist("T\n: a\n: b\n"), "<dd>a</dd>"))
}

///|
test "r111 gfm: tagfilter escapes lt" {
  assert_true(
    r111_contains(r111_gfm("<script>alert(1)</script>\n"), "&lt;script>"),
  )
}

///|
test "r111 gfm: strikethrough nested strong" {
  let out = r111_gfm("~~**b**~~\n")
  assert_true(
    r111_contains(out, "<del>") && r111_contains(out, "<strong>b</strong>"),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "r111 toml: integer" {
  assert_true(r111_toml_ok("a = 42\n"))
}

///|
test "r111 toml: negative integer" {
  assert_true(r111_toml_ok("a = -7\n"))
}

///|
test "r111 toml: hex integer" {
  assert_true(r111_toml_ok("a = 0xFF\n"))
}

///|
test "r111 toml: underscore integer" {
  assert_true(r111_toml_ok("a = 1_000\n"))
}

///|
test "r111 toml: float" {
  assert_true(r111_toml_ok("a = 3.14\n"))
}

///|
test "r111 toml: float exponent" {
  assert_true(r111_toml_ok("a = 1e6\n"))
}

///|
test "r111 toml: inf" {
  assert_true(r111_toml_ok("a = inf\n"))
}

///|
test "r111 toml: nan" {
  assert_true(r111_toml_ok("a = nan\n"))
}

///|
test "r111 toml: bool false" {
  assert_true(r111_toml_ok("a = false\n"))
}

///|
test "r111 toml: local date" {
  assert_true(r111_toml_ok("d = 2026-12-10\n"))
}

///|
test "r111 toml: datetime utc" {
  assert_true(r111_toml_ok("d = 2026-12-10T07:32:00Z\n"))
}

///|
test "r111 toml: array" {
  assert_true(r111_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r111 toml: inline table" {
  assert_true(r111_toml_ok("p = { x = 1 }\n"))
}

///|
test "r111 toml: duplicate key rejected" {
  assert_true(!r111_toml_ok("a = 1\na = 2\n"))
}

///|
test "r111 toml: leading zero rejected" {
  assert_true(!r111_toml_ok("a = 01\n"))
}

///|
test "r111 toml: multiline basic string" {
  assert_true(r111_toml_ok("s = \"\"\"\nhello\n\"\"\"\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r111 toml11: escape e" {
  assert_true(r111_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r111 toml11: escape x41" {
  assert_true(r111_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r111 toml11: multiline inline table" {
  assert_true(r111_toml11_ok("p = {\n a = 1,\n b = 2,\n}\n"))
}

///|
test "r111 toml11: time no seconds" {
  assert_true(r111_toml11_ok("t = 07:32\n"))
}

///|
test "r111 toml11: inline table comment" {
  assert_true(r111_toml11_ok("p = { a = 1, # c\n }\n"))
}

///|
test "r111 toml11: escape e rejected in v10" {
  assert_true(!r111_toml_ok("s = \"\\e\"\n"))
}

///|
test "r111 toml11: escape x rejected in v10" {
  assert_true(!r111_toml_ok("s = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r111 json: top level array" {
  assert_true(r111_json_ok("[1, 2]"))
}

///|
test "r111 json: empty object" {
  assert_true(r111_json_ok("{}"))
}

///|
test "r111 json: unicode escape" {
  assert_true(r111_json_ok("\"\\u0041\""))
}

///|
test "r111 json: surrogate pair" {
  assert_true(r111_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r111 json: lone surrogate rejected" {
  assert_true(!r111_json_ok("\"\\uD83D\""))
}

///|
test "r111 json: literal tab in string rejected" {
  assert_true(!r111_json_ok("\"a\tb\""))
}

///|
test "r111 json: trailing comma rejected" {
  assert_true(!r111_json_ok("[1,]"))
}

///|
test "r111 json: trailing content rejected" {
  assert_true(!r111_json_ok("1 2"))
}

///|
test "r111 json: leading zero rejected" {
  assert_true(!r111_json_ok("01"))
}

///|
test "r111 json: plus sign rejected" {
  assert_true(!r111_json_ok("+1"))
}

///|
test "r111 json: serialize integer" {
  assert_eq(r111_json_ser("42"), "42")
}

///|
test "r111 json: serialize array order kept" {
  assert_eq(r111_json_ser("[3, 1, 2]"), "[3,1,2]")
}

///|
test "r111 json: serialize object keys sorted" {
  assert_eq(r111_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r111 json: serialize empty array" {
  assert_eq(r111_json_ser("[]"), "[]")
}

// ---------- JSON Schema (11) ----------

///|
test "r111 schema: string type ok" {
  assert_true(r111_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r111 schema: string type fail number" {
  assert_true(!r111_schema_ok("5", "{\"type\":\"string\"}"))
}

///|
test "r111 schema: array type ok" {
  assert_true(r111_schema_ok("[1, 2]", "{\"type\":\"array\"}"))
}

///|
test "r111 schema: minimum boundary ok" {
  assert_true(r111_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r111 schema: minimum boundary fail" {
  assert_true(!r111_schema_ok("4", "{\"minimum\":5}"))
}

///|
test "r111 schema: maxLength ok" {
  assert_true(r111_schema_ok("\"abc\"", "{\"maxLength\":3}"))
}

///|
test "r111 schema: maxLength fail" {
  assert_true(!r111_schema_ok("\"abcd\"", "{\"maxLength\":3}"))
}

///|
test "r111 schema: required ok" {
  assert_true(r111_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r111 schema: required fail" {
  assert_true(!r111_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r111 schema: enum ok" {
  assert_true(r111_schema_ok("\"red\"", "{\"enum\":[\"red\",\"blue\"]}"))
}

///|
test "r111 schema: enum fail" {
  assert_true(!r111_schema_ok("\"green\"", "{\"enum\":[\"red\",\"blue\"]}"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r111 conv: json int to toml" {
  assert_true(r111_contains(r111_j2t("{\"a\":1}"), "1"))
}

///|
test "r111 conv: json string to toml" {
  assert_true(r111_contains(r111_j2t("{\"s\":\"hello\"}"), "hello"))
}

///|
test "r111 conv: json null to toml errors" {
  assert_eq(r111_j2t("{\"n\":null}"), "ERR")
}

///|
test "r111 conv: toml int to json" {
  assert_true(r111_contains(r111_t2j("a = 1\n"), "1"))
}

///|
test "r111 conv: toml datetime to json string" {
  assert_true(r111_contains(r111_t2j("d = 2026-12-10\n"), "2026-12-10"))
}

///|
test "r111 conv: toml float to json" {
  assert_true(r111_contains(r111_t2j("f = 1.5\n"), "1.5"))
}

// ---------- Tools (16) ----------

///|
test "r111 tools: lint empty link" {
  assert_true(r111_has_rule(@moonmark.lint("[t]()\n"), "empty-link"))
}

///|
test "r111 tools: lint heading jump" {
  assert_true(r111_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r111 tools: lint malformed link" {
  assert_true(r111_has_rule(@moonmark.lint("[a](b\n"), "malformed-link"))
}

///|
test "r111 tools: lint undefined footnote" {
  assert_true(r111_has_rule(@moonmark.lint("Text[^x]\n"), "undefined-footnote"))
}

///|
test "r111 tools: lint table columns" {
  assert_true(
    r111_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r111 tools: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r111 tools: toc two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r111 tools: toc empty doc" {
  assert_eq(@moonmark.table_of_contents("plain\n").length(), 0)
}

///|
test "r111 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r111 tools: slugify keeps underscore" {
  assert_eq(@moonmark.slugify("A_B C"), "a_b-c")
}

///|
test "r111 tools: analyze words" {
  assert_eq(@moonmark.analyze_document("one two three\n").words, 3)
}

///|
test "r111 tools: analyze empty" {
  assert_eq(@moonmark.analyze_document("").words, 0)
}

///|
test "r111 tools: diff counts same doc" {
  let (a, r, u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(a == 0 && r == 0 && c == 0 && u == 1)
}

///|
test "r111 tools: render page has title" {
  assert_true(r111_contains(@moonmark.render_page("# Hi\n", "T1"), "T1"))
}

///|
test "r111 tools: render slides two slides" {
  assert_eq(
    @moonmark.render_slides("# A\n---\n# B\n", @moonmark.commonmark_options()).length(),
    2,
  )
}

///|
test "r111 tools: regex digits match" {
  assert_true(r111_regex("\\d+", "abc123"))
}
