/// Round-103 tests (small round): expand the suite past 8500 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r103_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r103_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r103_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r103_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r103_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r103_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r103_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r103_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r103_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r103_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r103_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r103_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r103_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r103_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r103_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r103 md: h1 heading" {
  assert_true(r103_contains(r103_md("# one\n"), "<h1>one</h1>"))
}

///|
test "r103 md: h2 heading" {
  assert_true(r103_contains(r103_md("## two\n"), "<h2>two</h2>"))
}

///|
test "r103 md: h6 heading" {
  assert_true(r103_contains(r103_md("###### six\n"), "<h6>six</h6>"))
}

///|
test "r103 md: setext h1 with equals" {
  assert_true(r103_contains(r103_md("Big\n===\n"), "<h1>Big</h1>"))
}

///|
test "r103 md: setext h2 with dashes" {
  assert_true(r103_contains(r103_md("Small\n---\n"), "<h2>Small</h2>"))
}

///|
test "r103 md: star thematic break" {
  assert_true(r103_contains(r103_md("***\n"), "<hr"))
}

///|
test "r103 md: dash thematic break with spaces" {
  assert_true(r103_contains(r103_md("- - -\n"), "<hr"))
}

///|
test "r103 md: single paragraph" {
  assert_true(r103_contains(r103_md("hello world\n"), "<p>hello world</p>"))
}

///|
test "r103 md: two paragraphs" {
  let out = r103_md("one\n\ntwo\n")
  assert_true(
    r103_contains(out, "<p>one</p>") && r103_contains(out, "<p>two</p>"),
  )
}

///|
test "r103 md: blockquote single line" {
  assert_true(r103_contains(r103_md("> quoted\n"), "quoted"))
}

///|
test "r103 md: triple nested blockquote" {
  assert_true(r103_contains(r103_md("> > > deep\n"), "deep"))
}

///|
test "r103 md: unordered list dash" {
  assert_true(r103_contains(r103_md("- a\n- b\n"), "<ul>"))
}

///|
test "r103 md: unordered list star" {
  assert_true(r103_contains(r103_md("* a\n* b\n"), "<ul>"))
}

///|
test "r103 md: ordered list one" {
  assert_true(r103_contains(r103_md("1. a\n2. b\n"), "<ol>"))
}

///|
test "r103 md: ordered list starting at zero" {
  assert_true(r103_contains(r103_md("0. a\n1. b\n"), "<ol"))
}

///|
test "r103 md: fenced code backtick" {
  assert_true(r103_contains(r103_md("```\ncode\n```\n"), "code"))
}

///|
test "r103 md: fenced code with info string" {
  assert_true(r103_contains(r103_md("```js\nlet x = 1\n```\n"), "let x = 1"))
}

///|
test "r103 md: indented code block" {
  assert_true(r103_contains(r103_md("    code\n"), "<pre><code>code"))
}

///|
test "r103 md: html block div passes through" {
  assert_true(r103_contains(r103_md("<div>\nraw\n</div>\n"), "raw"))
}

///|
test "r103 md: heading with closing hashes" {
  assert_true(r103_contains(r103_md("# hi #\n"), "<h1>hi</h1>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r103 inline: star emphasis" {
  assert_true(r103_contains(r103_md("*em*\n"), "<em>em</em>"))
}

///|
test "r103 inline: double star strong" {
  assert_true(r103_contains(r103_md("**strong**\n"), "<strong>strong</strong>"))
}

///|
test "r103 inline: underscore emphasis" {
  assert_true(r103_contains(r103_md("_em_\n"), "<em>em</em>"))
}

///|
test "r103 inline: code span" {
  assert_true(r103_contains(r103_md("`code`\n"), "<code>code</code>"))
}

///|
test "r103 inline: link" {
  assert_true(
    r103_contains(r103_md("[text](/url)\n"), "<a href=\"/url\">text</a>"),
  )
}

///|
test "r103 inline: link with title" {
  assert_true(r103_contains(r103_md("[text](/url \"Title\")\n"), "Title"))
}

///|
test "r103 inline: image" {
  assert_true(r103_contains(r103_md("![alt](/img.png)\n"), "<img"))
}

///|
test "r103 inline: autolink url" {
  assert_true(
    r103_contains(r103_md("<https://example.com>\n"), "https://example.com"),
  )
}

///|
test "r103 inline: autolink email" {
  assert_true(r103_contains(r103_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r103 inline: escaped star is literal" {
  assert_true(r103_contains(r103_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r103 inline: amp entity" {
  assert_true(r103_contains(r103_md("a &amp; b\n"), "&amp;"))
}

///|
test "r103 inline: numeric entity" {
  assert_true(r103_contains(r103_md("&#65;\n"), "A"))
}

///|
test "r103 inline: hard break two spaces" {
  assert_true(r103_contains(r103_md("one  \ntwo\n"), "<br"))
}

///|
test "r103 inline: soft break stays in paragraph" {
  assert_true(r103_contains(r103_md("one\ntwo\n"), "one\ntwo"))
}

///|
test "r103 inline: triple star emphasis strong" {
  assert_true(r103_contains(r103_md("***both***\n"), "both"))
}

///|
test "r103 inline: shortcut reference link" {
  assert_true(
    r103_contains(r103_md("[foo]\n\n[foo]: /url\n"), "<a href=\"/url\">foo</a>"),
  )
}

///|
test "r103 inline: collapsed reference link" {
  assert_true(
    r103_contains(
      r103_md("[foo][]\n\n[foo]: /url\n"),
      "<a href=\"/url\">foo</a>",
    ),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "r103 gfm: table basic" {
  let out = r103_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(r103_contains(out, "<table>") && r103_contains(out, "<td>1</td>"))
}

///|
test "r103 gfm: table right align" {
  let out = r103_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(r103_contains(out, "align=\"right\""))
}

///|
test "r103 gfm: task list checked" {
  assert_true(r103_contains(r103_gfm("- [x] done\n"), "checked"))
}

///|
test "r103 gfm: task list unchecked" {
  assert_true(r103_contains(r103_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r103 gfm: strikethrough" {
  assert_true(r103_contains(r103_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r103 gfm: www autolink" {
  assert_true(r103_contains(r103_gfm("www.example.com\n"), "www.example.com"))
}

///|
test "r103 gfm: footnote renders" {
  let out = r103_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r103_contains(out, "note"))
}

///|
test "r103 gfm: footnote reuse link" {
  let out = r103_gfm("a[^f] b[^f]\n\n[^f]: note\n")
  assert_true(r103_contains(out, "#fn-f"))
}

///|
test "r103 gfm: definition list" {
  let out = r103_deflist("Term\n: definition\n")
  assert_true(r103_contains(out, "<dl>") && r103_contains(out, "definition"))
}

///|
test "r103 gfm: superscript" {
  assert_true(r103_contains(r103_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r103 gfm: subscript" {
  assert_true(r103_contains(r103_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r103 gfm: inline math" {
  assert_true(r103_contains(r103_math("$x + y$\n"), "x + y"))
}

///|
test "r103 gfm: display math" {
  assert_true(r103_contains(r103_math("$$x^2$$\n"), "x^2"))
}

///|
test "r103 gfm: dollar amounts preserved" {
  assert_true(r103_contains(r103_math("$5 and $10\n"), "$5"))
}

///|
test "r103 gfm: escaped dollar is literal" {
  assert_true(r103_contains(r103_math("\\$5\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r103 toml: bool true" {
  assert_true(r103_toml_ok("a = true\n"))
}

///|
test "r103 toml: bool false" {
  assert_true(r103_toml_ok("a = false\n"))
}

///|
test "r103 toml: negative int" {
  assert_true(r103_toml_ok("a = -42\n"))
}

///|
test "r103 toml: float" {
  assert_true(r103_toml_ok("a = 3.14\n"))
}

///|
test "r103 toml: basic string" {
  assert_true(r103_toml_ok("a = \"hello\"\n"))
}

///|
test "r103 toml: multiline basic string" {
  assert_true(r103_toml_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r103 toml: literal string" {
  assert_true(r103_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r103 toml: array of strings" {
  assert_true(r103_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r103 toml: array of ints" {
  assert_true(r103_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r103 toml: inline table" {
  assert_true(r103_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r103 toml: datetime" {
  assert_true(r103_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r103 toml: local date" {
  assert_true(r103_toml_ok("a = 1979-05-27\n"))
}

///|
test "r103 toml: local time" {
  assert_true(r103_toml_ok("a = 07:32:00\n"))
}

///|
test "r103 toml: dotted key" {
  assert_true(r103_toml_ok("a.b.c = 1\n"))
}

///|
test "r103 toml: table header" {
  assert_true(r103_toml_ok("[table]\na = 1\n"))
}

///|
test "r103 toml: duplicate key rejected" {
  assert_true(!r103_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r103 toml11: escape e" {
  assert_true(r103_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r103 toml11: escape x41" {
  assert_true(r103_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r103 toml11: multiline inline table" {
  assert_true(r103_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r103 toml11: inline table trailing comma" {
  assert_true(r103_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r103 toml11: time without seconds" {
  assert_true(r103_toml11_ok("a = 07:32\n"))
}

///|
test "r103 toml11: inline table with comment" {
  assert_true(r103_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r103 toml11: newline in inline table" {
  assert_true(r103_toml11_ok("a = {\nx = 1,\n}\n"))
}

// ---------- JSON (14) ----------

///|
test "r103 json: null" {
  assert_true(r103_json_ok("null"))
}

///|
test "r103 json: true" {
  assert_true(r103_json_ok("true"))
}

///|
test "r103 json: false" {
  assert_true(r103_json_ok("false"))
}

///|
test "r103 json: integer" {
  assert_true(r103_json_ok("42"))
}

///|
test "r103 json: float" {
  assert_true(r103_json_ok("3.14"))
}

///|
test "r103 json: string" {
  assert_true(r103_json_ok("\"hello\""))
}

///|
test "r103 json: array" {
  assert_true(r103_json_ok("[1, 2, 3]"))
}

///|
test "r103 json: object" {
  assert_true(r103_json_ok("{\"a\": 1}"))
}

///|
test "r103 json: nested object" {
  assert_true(r103_json_ok("{\"a\": {\"b\": [1, {\"c\": null}]}}"))
}

///|
test "r103 json: empty object" {
  assert_true(r103_json_ok("{}"))
}

///|
test "r103 json: empty array" {
  assert_true(r103_json_ok("[]"))
}

///|
test "r103 json: duplicate key last wins" {
  assert_true(r103_json_ok("{\"a\": 1, \"a\": 2}"))
}

///|
test "r103 json: leading zero rejected" {
  assert_true(!r103_json_ok("01"))
}

///|
test "r103 json: trailing comma rejected" {
  assert_true(!r103_json_ok("[1, 2,]"))
}

// ---------- JSON Schema (11) ----------

///|
test "r103 schema: type string ok" {
  assert_true(r103_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r103 schema: type number fails string" {
  assert_true(!r103_schema_ok("\"hi\"", "{\"type\": \"number\"}"))
}

///|
test "r103 schema: minimum ok" {
  assert_true(r103_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r103 schema: maximum fails" {
  assert_true(!r103_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r103 schema: minLength fails" {
  assert_true(!r103_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r103 schema: maxLength ok" {
  assert_true(r103_schema_ok("\"ab\"", "{\"maxLength\": 3}"))
}

///|
test "r103 schema: required missing fails" {
  assert_true(!r103_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r103 schema: enum ok" {
  assert_true(r103_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r103 schema: const fails" {
  assert_true(!r103_schema_ok("2", "{\"const\": 1}"))
}

///|
test "r103 schema: allOf ok" {
  assert_true(
    r103_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r103 schema: oneOf exactly one" {
  assert_true(
    r103_schema_ok(
      "5", "{\"oneOf\": [{\"minimum\": 1}, {\"type\": \"string\"}]}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r103 conv: json null to toml errors" {
  assert_eq(r103_j2t("null"), "ERR")
}

///|
test "r103 conv: json int to toml" {
  assert_true(r103_contains(r103_j2t("{\"a\": 1}"), "1"))
}

///|
test "r103 conv: json bool to toml" {
  assert_true(r103_contains(r103_j2t("{\"a\": true}"), "true"))
}

///|
test "r103 conv: toml int to json" {
  assert_true(r103_contains(r103_t2j("a = 1\n"), "1"))
}

///|
test "r103 conv: toml datetime to json string" {
  assert_true(r103_contains(r103_t2j("a = 1979-05-27\n"), "1979-05-27"))
}

///|
test "r103 conv: json inf to toml writes inf" {
  assert_true(r103_contains(r103_j2t("{\"a\": 1e999}"), "inf"))
}

// ---------- Tools (16) ----------

///|
test "r103 tools: lint heading jump" {
  assert_true(r103_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r103 tools: lint undefined footnote" {
  assert_true(r103_has_rule(@moonmark.lint("text[^x]\n"), "undefined-footnote"))
}

///|
test "r103 tools: lint clean doc" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r103 tools: lint table columns" {
  assert_true(
    r103_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r103 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r103 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r103 tools: toc length" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r103 tools: toc empty doc" {
  assert_eq(@moonmark.table_of_contents("plain\n").length(), 0)
}

///|
test "r103 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r103 tools: diff identical unchanged" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(unchanged > 0)
}

///|
test "r103 tools: stream concat equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "# Hi\n\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(part + tail, r103_md("# Hi\n\n"))
}

///|
test "r103 tools: regex search digits" {
  assert_true(r103_regex("\\d+", "abc123"))
}

///|
test "r103 tools: regex no match" {
  assert_true(!r103_regex("z+", "abc"))
}

///|
test "r103 tools: plain text export" {
  assert_true(r103_contains(@moonmark.to_plain_text("# Hi\n\nbody\n"), "body"))
}

///|
test "r103 tools: latex export heading" {
  assert_true(r103_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r103 tools: render page contains title" {
  assert_true(
    r103_contains(@moonmark.render_page("# Hi\n", "My Title"), "My Title"),
  )
}
