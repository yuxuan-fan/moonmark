///|
/// Round-101 tests (small round): expand the suite past 8300 by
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
fn r101_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r101_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r101_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r101_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r101_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r101_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r101_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r101_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r101_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r101_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r101_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r101_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r101_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r101_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r101_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r101 md: h2 heading" {
  assert_true(r101_contains(r101_md("## two\n"), "<h2>two</h2>"))
}

///|
test "r101 md: h6 heading" {
  assert_true(r101_contains(r101_md("###### six\n"), "<h6>six</h6>"))
}

///|
test "r101 md: setext h1" {
  assert_true(r101_contains(r101_md("Title\n=====\n"), "<h1>Title</h1>"))
}

///|
test "r101 md: setext h2" {
  assert_true(r101_contains(r101_md("Title\n-----\n"), "<h2>Title</h2>"))
}

///|
test "r101 md: star thematic break" {
  assert_true(r101_contains(r101_md("***\n"), "<hr"))
}

///|
test "r101 md: blockquote with heading inside" {
  assert_true(r101_contains(r101_md("> # inner\n"), "inner"))
}

///|
test "r101 md: blockquote with list inside" {
  assert_true(r101_contains(r101_md("> - item\n"), "item"))
}

///|
test "r101 md: unordered list with dash" {
  assert_true(r101_contains(r101_md("- a\n- b\n"), "a"))
}

///|
test "r101 md: ordered list starting at 0" {
  assert_true(r101_contains(r101_md("0. zero\n1. one\n"), "<ol"))
}

///|
test "r101 md: nested unordered list" {
  assert_true(r101_contains(r101_md("- a\n  - b\n"), "b"))
}

///|
test "r101 md: fenced code backtick with language" {
  assert_true(r101_contains(r101_md("```python\nprint(1)\n```\n"), "print"))
}

///|
test "r101 md: indented code block" {
  assert_true(r101_contains(r101_md("    code\n"), "code"))
}

///|
test "r101 md: html block passthrough" {
  assert_true(r101_contains(r101_md("<div>\ntext\n</div>\n"), "text"))
}

///|
test "r101 md: html comment block" {
  assert_true(r101_contains(r101_md("<!-- note -->\n"), "note"))
}

///|
test "r101 md: two paragraphs separated" {
  let out = r101_md("first\n\nsecond\n")
  assert_true(r101_contains(out, "first") && r101_contains(out, "second"))
}

///|
test "r101 md: heading then list" {
  let out = r101_md("# H\n\n- x\n- y\n")
  assert_true(r101_contains(out, "x") && r101_contains(out, "y"))
}

///|
test "r101 md: empty document renders empty" {
  assert_eq(r101_md(""), "")
}

///|
test "r101 md: only blank lines" {
  assert_eq(r101_md("\n\n\n"), "")
}

///|
test "r101 md: crlf line endings" {
  assert_true(r101_contains(r101_md("# hi\r\n\r\nbody\r\n"), "body"))
}

///|
test "r101 md: lazy continuation in quote" {
  assert_true(r101_contains(r101_md("> one\ntwo\n"), "two"))
}

// ---------- Markdown inline (17) ----------

///|
test "r101 inline: strong with stars" {
  assert_true(r101_contains(r101_md("**bold**\n"), "<strong>bold</strong>"))
}

///|
test "r101 inline: strong with underscores" {
  assert_true(r101_contains(r101_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r101 inline: emphasis with underscore" {
  assert_true(r101_contains(r101_md("_ital_\n"), "<em>ital</em>"))
}

///|
test "r101 inline: code span double backtick" {
  assert_true(r101_contains(r101_md("``a ` b``\n"), "a ` b"))
}

///|
test "r101 inline: link with title" {
  assert_true(r101_contains(r101_md("[t](/u \"title\")\n"), "href=\"/u\""))
}

///|
test "r101 inline: image with title" {
  assert_true(r101_contains(r101_md("![a](/i.png \"cap\")\n"), "/i.png"))
}

///|
test "r101 inline: autolink email" {
  assert_true(r101_contains(r101_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r101 inline: autolink https" {
  assert_true(r101_contains(r101_md("<https://example.com>\n"), "https://"))
}

///|
test "r101 inline: escape asterisk" {
  assert_true(r101_contains(r101_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r101 inline: escape backslash" {
  assert_true(r101_contains(r101_md("a\\\\b\n"), "a\\b"))
}

///|
test "r101 inline: entity amp" {
  assert_true(r101_contains(r101_md("&amp;\n"), "&amp;"))
}

///|
test "r101 inline: entity copy" {
  assert_true(r101_contains(r101_md("&copy;\n"), "©"))
}

///|
test "r101 inline: numeric entity" {
  assert_true(r101_contains(r101_md("&#65;\n"), "A"))
}

///|
test "r101 inline: hard break two spaces" {
  assert_true(r101_contains(r101_md("a  \nb\n"), "<br"))
}

///|
test "r101 inline: soft break newline" {
  assert_true(r101_contains(r101_md("a\nb\n"), "a\nb"))
}

///|
test "r101 inline: nested emphasis in strong" {
  assert_true(r101_contains(r101_md("**a *b* c**\n"), "<em>b</em>"))
}

///|
test "r101 inline: reference link case insensitive" {
  assert_true(r101_contains(r101_md("[x][REF]\n\n[ref]: /u\n"), "href=\"/u\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r101 gfm: table left align" {
  assert_true(
    r101_contains(r101_gfm("| a |\n| :--- |\n| x |\n"), "align=\"left\""),
  )
}

///|
test "r101 gfm: table right align" {
  assert_true(
    r101_contains(r101_gfm("| a |\n| ---: |\n| x |\n"), "align=\"right\""),
  )
}

///|
test "r101 gfm: strikethrough single tilde" {
  assert_true(r101_contains(r101_gfm("~gone~\n"), "<del>gone</del>"))
}

///|
test "r101 gfm: task list unchecked" {
  assert_true(r101_contains(r101_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r101 gfm: task list checked capital X" {
  assert_true(r101_contains(r101_gfm("- [X] done\n"), "checked"))
}

///|
test "r101 gfm: footnote renders backref" {
  assert_true(r101_contains(r101_gfm("a[^1]\n\n[^1]: note\n"), "fn-1"))
}

///|
test "r101 gfm: autolink www" {
  assert_true(r101_contains(r101_gfm("see www.example.com\n"), "example.com"))
}

///|
test "r101 gfm: autolink email bare" {
  assert_true(r101_contains(r101_gfm("mail a@b.com here\n"), "a@b.com"))
}

///|
test "r101 gfm: tagfilter escapes lt only" {
  assert_true(r101_contains(r101_gfm("<title>x</title>\n"), "&lt;title"))
}

///|
test "r101 extra: superscript x squared" {
  assert_true(r101_contains(r101_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r101 extra: subscript water" {
  assert_true(r101_contains(r101_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r101 extra: definition list term" {
  assert_true(r101_contains(r101_deflist("Term\n: def\n"), "<dl>"))
}

///|
test "r101 extra: definition list definition" {
  assert_true(r101_contains(r101_deflist("Term\n: def\n"), "def"))
}

///|
test "r101 math: inline math" {
  assert_true(r101_contains(r101_math("$a+b$\n"), "a+b"))
}

///|
test "r101 math: display math block" {
  assert_true(r101_contains(r101_math("$$x^2$$\n"), "x^2"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r101 toml: integer zero" {
  assert_true(r101_toml_ok("a = 0\n"))
}

///|
test "r101 toml: integer negative" {
  assert_true(r101_toml_ok("a = -42\n"))
}

///|
test "r101 toml: integer plus sign" {
  assert_true(r101_toml_ok("a = +7\n"))
}

///|
test "r101 toml: float exponent" {
  assert_true(r101_toml_ok("a = 1.5e3\n"))
}

///|
test "r101 toml: float negative exponent" {
  assert_true(r101_toml_ok("a = 2e-2\n"))
}

///|
test "r101 toml: boolean false" {
  assert_true(r101_toml_ok("a = false\n"))
}

///|
test "r101 toml: literal string" {
  assert_true(r101_toml_ok("a = 'plain'\n"))
}

///|
test "r101 toml: basic string escapes" {
  assert_true(r101_toml_ok("a = \"tab\\there\"\n"))
}

///|
test "r101 toml: multiline basic string" {
  assert_true(r101_toml_ok("a = \"\"\"one\ntwo\"\"\"\n"))
}

///|
test "r101 toml: array of integers" {
  assert_true(r101_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r101 toml: nested table" {
  assert_true(r101_toml_ok("[a.b.c]\nx = 1\n"))
}

///|
test "r101 toml: dotted key" {
  assert_true(r101_toml_ok("a.b.c = 1\n"))
}

///|
test "r101 toml: duplicate key rejected" {
  assert_false(r101_toml_ok("a = 1\na = 2\n"))
}

///|
test "r101 toml: leading zero rejected" {
  assert_false(r101_toml_ok("a = 01\n"))
}

///|
test "r101 toml: bare key with dash" {
  assert_true(r101_toml_ok("my-key = 1\n"))
}

///|
test "r101 toml: local date" {
  assert_true(r101_toml_ok("a = 2026-12-10\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r101 toml11: escape e" {
  assert_true(r101_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "r101 toml11: escape x hex" {
  assert_true(r101_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r101 toml11: time without seconds" {
  assert_true(r101_toml11_ok("a = 07:32\n"))
}

///|
test "r101 toml11: multiline inline table" {
  assert_true(r101_toml11_ok("a = {\n b = 1,\n c = 2\n}\n"))
}

///|
test "r101 toml11: inline table trailing comma" {
  assert_true(r101_toml11_ok("a = { b = 1, }\n"))
}

///|
test "r101 toml11: v10 rejects escape e" {
  assert_false(r101_toml_ok("a = \"\\e[0m\"\n"))
}

///|
test "r101 toml11: v10 rejects x escape" {
  assert_false(r101_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r101 json: empty object" {
  assert_true(r101_json_ok("{}"))
}

///|
test "r101 json: empty array" {
  assert_true(r101_json_ok("[]"))
}

///|
test "r101 json: nested arrays" {
  assert_true(r101_json_ok("[[1, 2], [3]]"))
}

///|
test "r101 json: unicode escape" {
  assert_true(r101_json_ok("\"\\u4e2d\\u6587\""))
}

///|
test "r101 json: surrogate pair" {
  assert_true(r101_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r101 json: lone surrogate rejected" {
  assert_false(r101_json_ok("\"\\ud83d\""))
}

///|
test "r101 json: control char rejected" {
  assert_false(r101_json_ok("\"a\tb\""))
}

///|
test "r101 json: trailing comma rejected" {
  assert_false(r101_json_ok("[1, 2,]"))
}

///|
test "r101 json: single quotes rejected" {
  assert_false(r101_json_ok("{'a': 1}"))
}

///|
test "r101 json: number exponent plus" {
  assert_true(r101_json_ok("1e+10"))
}

///|
test "r101 json: number negative exponent" {
  assert_true(r101_json_ok("2.5e-3"))
}

///|
test "r101 json: deep nesting 100 passes" {
  let mut s = ""
  for _ in 0..<100 {
    s += "["
  }
  s += "1"
  for _ in 0..<100 {
    s += "]"
  }
  assert_true(r101_json_ok(s))
}

///|
test "r101 json: duplicate key last wins" {
  match @moonmark.json_parse("{\"a\": 1, \"a\": 2}") {
    Ok(v) => assert_true(r101_contains(@moonmark.json_serialize(v), "2"))
    Err(_) => assert_true(false)
  }
}

///|
test "r101 json: serialize sorts keys" {
  match @moonmark.json_parse("{\"b\": 1, \"a\": 2}") {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "{\"a\":2,\"b\":1}")
    Err(_) => assert_true(false)
  }
}

// ---------- JSON Schema (11) ----------

///|
test "r101 schema: string type ok" {
  assert_true(r101_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r101 schema: string type wrong" {
  assert_false(r101_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r101 schema: minimum boundary ok" {
  assert_true(r101_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r101 schema: below minimum rejected" {
  assert_false(r101_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r101 schema: maxLength ok" {
  assert_true(r101_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
}

///|
test "r101 schema: maxLength exceeded" {
  assert_false(r101_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r101 schema: required present" {
  assert_true(r101_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r101 schema: required missing" {
  assert_false(r101_schema_ok("{\"b\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r101 schema: enum match" {
  assert_true(r101_schema_ok("\"red\"", "{\"enum\": [\"red\", \"blue\"]}"))
}

///|
test "r101 schema: const match" {
  assert_true(r101_schema_ok("7", "{\"const\": 7}"))
}

///|
test "r101 schema: allOf both pass" {
  assert_true(
    r101_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r101 conv: json object to toml" {
  assert_true(r101_contains(r101_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r101 conv: json string to toml" {
  assert_true(r101_contains(r101_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r101 conv: json null to toml errors" {
  assert_eq(r101_j2t("{\"a\": null}"), "ERR")
}

///|
test "r101 conv: toml int to json" {
  assert_true(r101_contains(r101_t2j("a = 3\n"), "3"))
}

///|
test "r101 conv: toml bool to json" {
  assert_true(r101_contains(r101_t2j("a = true\n"), "true"))
}

///|
test "r101 conv: toml datetime to json string" {
  assert_true(r101_contains(r101_t2j("a = 2026-12-10\n"), "2026-12-10"))
}

// ---------- Tools (16) ----------

///|
test "r101 tool: lint heading jump" {
  assert_true(r101_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r101 tool: lint undefined ref" {
  assert_true(r101_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r101 tool: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r101 tool: lint table columns" {
  assert_true(
    r101_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| x |\n"),
      "table-columns",
    ),
  )
}

///|
test "r101 tool: slugify uppercase lowered" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r101 tool: slugify digits kept" {
  assert_eq(@moonmark.slugify("v2 release"), "v2-release")
}

///|
test "r101 tool: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r101 tool: toc single heading" {
  assert_eq(@moonmark.table_of_contents("# Only\n").length(), 1)
}

///|
test "r101 tool: diff added line counted" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_true(changed >= 1)
}

///|
test "r101 tool: diff removed line counted" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\nb\n", "a\n"),
  )
  assert_true(changed >= 1)
}

///|
test "r101 tool: stream gfm table" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "| a |\n| --- |\n| x |\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r101_contains(part + tail, "x"))
}

///|
test "r101 tool: regex alternation" {
  assert_true(r101_regex("cat|dog", "a dog"))
}

///|
test "r101 tool: regex anchor start" {
  assert_true(r101_regex("^abc", "abcdef"))
}

///|
test "r101 tool: regex anchor no match" {
  assert_false(r101_regex("^bcd", "abcdef"))
}

///|
test "r101 tool: plain text export keeps words" {
  assert_true(r101_contains(@moonmark.to_plain_text("# Hi\n\nbody\n"), "body"))
}

///|
test "r101 tool: latex export heading" {
  assert_true(r101_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}
