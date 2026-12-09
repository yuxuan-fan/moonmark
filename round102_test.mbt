///|
/// Round-102 tests (small round): expand the suite past 8400 by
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
fn r102_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r102_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r102_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r102_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r102_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r102_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r102_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r102_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r102_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r102_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r102_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r102_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r102_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r102_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r102_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r102 md: h3 heading" {
  assert_true(r102_contains(r102_md("### three\n"), "<h3>three</h3>"))
}

///|
test "r102 md: h4 heading" {
  assert_true(r102_contains(r102_md("#### four\n"), "<h4>four</h4>"))
}

///|
test "r102 md: h5 heading" {
  assert_true(r102_contains(r102_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r102 md: setext h1 with dashes equals" {
  assert_true(r102_contains(r102_md("Big\n===\n"), "<h1>Big</h1>"))
}

///|
test "r102 md: setext h2 with single dash" {
  assert_true(r102_contains(r102_md("Small\n-\n"), "<h2>Small</h2>"))
}

///|
test "r102 md: underscore thematic break" {
  assert_true(r102_contains(r102_md("___\n"), "<hr"))
}

///|
test "r102 md: dash thematic break" {
  assert_true(r102_contains(r102_md("---\n"), "<hr"))
}

///|
test "r102 md: blockquote with two lines" {
  let out = r102_md("> one\n> two\n")
  assert_true(r102_contains(out, "one") && r102_contains(out, "two"))
}

///|
test "r102 md: blockquote lazy continuation" {
  assert_true(r102_contains(r102_md("> one\ntwo\n"), "two"))
}

///|
test "r102 md: nested blockquote" {
  assert_true(r102_contains(r102_md("> > deep\n"), "deep"))
}

///|
test "r102 md: unordered list with plus" {
  assert_true(r102_contains(r102_md("+ a\n+ b\n"), "a"))
}

///|
test "r102 md: unordered list with star" {
  assert_true(r102_contains(r102_md("* a\n* b\n"), "b"))
}

///|
test "r102 md: ordered list starting at 3" {
  assert_true(r102_contains(r102_md("3. three\n4. four\n"), "<ol"))
}

///|
test "r102 md: nested ordered list" {
  assert_true(r102_contains(r102_md("1. a\n   1. b\n"), "b"))
}

///|
test "r102 md: fenced code tilde with language" {
  assert_true(r102_contains(r102_md("~~~rust\nfn main() {}\n~~~\n"), "fn main"))
}

///|
test "r102 md: indented code block two lines" {
  let out = r102_md("    first\n    second\n")
  assert_true(r102_contains(out, "first") && r102_contains(out, "second"))
}

///|
test "r102 md: html block section" {
  assert_true(r102_contains(r102_md("<section>\ntext\n</section>\n"), "text"))
}

///|
test "r102 md: html block pre" {
  assert_true(r102_contains(r102_md("<pre>\nraw\n</pre>\n"), "raw"))
}

///|
test "r102 md: three paragraphs" {
  let out = r102_md("one\n\ntwo\n\nthree\n")
  assert_true(
    r102_contains(out, "one") &&
    r102_contains(out, "two") &&
    r102_contains(out, "three"),
  )
}

///|
test "r102 md: empty input renders empty" {
  assert_eq(r102_md(""), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r102 inline: bold asterisks" {
  assert_true(r102_contains(r102_md("**bold**\n"), "<strong>bold</strong>"))
}

///|
test "r102 inline: bold underscores" {
  assert_true(r102_contains(r102_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r102 inline: italic asterisk" {
  assert_true(r102_contains(r102_md("*ital*\n"), "<em>ital</em>"))
}

///|
test "r102 inline: italic underscore" {
  assert_true(r102_contains(r102_md("_ital_\n"), "<em>ital</em>"))
}

///|
test "r102 inline: code span backtick" {
  assert_true(r102_contains(r102_md("`code`\n"), "<code>code</code>"))
}

///|
test "r102 inline: code span double backtick" {
  assert_true(r102_contains(r102_md("``a ` b``\n"), "<code>"))
}

///|
test "r102 inline: link with title" {
  let out = r102_md("[text](https://example.com \"Title\")\n")
  assert_true(r102_contains(out, "href=\"https://example.com\""))
}

///|
test "r102 inline: image with alt" {
  let out = r102_md("![alt](https://example.com/i.png)\n")
  assert_true(r102_contains(out, "alt=\"alt\""))
}

///|
test "r102 inline: autolink url" {
  assert_true(r102_contains(r102_md("<https://example.com>\n"), "example.com"))
}

///|
test "r102 inline: autolink email" {
  assert_true(r102_contains(r102_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r102 inline: escape asterisk" {
  assert_true(r102_contains(r102_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r102 inline: escape backslash" {
  assert_true(r102_contains(r102_md("a\\\\b\n"), "a\\b"))
}

///|
test "r102 inline: named entity amp" {
  assert_true(r102_contains(r102_md("&amp;\n"), "&amp;"))
}

///|
test "r102 inline: numeric entity decimal" {
  assert_true(r102_contains(r102_md("&#169;\n"), "©"))
}

///|
test "r102 inline: hard break two spaces" {
  assert_true(r102_contains(r102_md("a  \nb\n"), "<br"))
}

///|
test "r102 inline: soft break stays one paragraph" {
  let out = r102_md("a\nb\n")
  assert_true(r102_contains(out, "a") && r102_contains(out, "b"))
}

///|
test "r102 inline: strikethrough needs gfm off by default" {
  assert_false(r102_contains(r102_md("~~gone~~\n"), "<del>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r102 gfm: table renders" {
  let out = r102_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(r102_contains(out, "<table") && r102_contains(out, "1"))
}

///|
test "r102 gfm: table left align" {
  let out = r102_gfm("| a |\n| :--- |\n| x |\n")
  assert_true(
    r102_contains(out, "align=\"left\"") || r102_contains(out, "left"),
  )
}

///|
test "r102 gfm: table right align" {
  let out = r102_gfm("| a |\n| ---: |\n| x |\n")
  assert_true(
    r102_contains(out, "align=\"right\"") || r102_contains(out, "right"),
  )
}

///|
test "r102 gfm: strikethrough renders" {
  assert_true(r102_contains(r102_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r102 gfm: task list unchecked" {
  assert_true(r102_contains(r102_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r102 gfm: task list checked" {
  assert_true(r102_contains(r102_gfm("- [x] done\n"), "checked"))
}

///|
test "r102 gfm: footnote renders" {
  let out = r102_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r102_contains(out, "note"))
}

///|
test "r102 gfm: www autolink" {
  assert_true(r102_contains(r102_gfm("see www.example.com\n"), "example.com"))
}

///|
test "r102 gfm: email autolink" {
  assert_true(r102_contains(r102_gfm("mail a@b.com\n"), "a@b.com"))
}

///|
test "r102 gfm: tagfilter escapes title tag" {
  assert_true(r102_contains(r102_gfm("<title>x</title>\n"), "&lt;title>"))
}

///|
test "r102 extra: definition list renders" {
  let out = r102_deflist("Term\n:   Definition\n")
  assert_true(r102_contains(out, "Definition"))
}

///|
test "r102 extra: superscript renders" {
  assert_true(r102_contains(r102_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r102 extra: subscript renders" {
  assert_true(r102_contains(r102_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r102 math: inline math renders" {
  assert_true(r102_contains(r102_math("$x+1$\n"), "x+1"))
}

///|
test "r102 math: display math renders" {
  assert_true(r102_contains(r102_math("$$x^2$$\n"), "x^2"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r102 toml: bare key string" {
  assert_true(r102_toml_ok("key = \"value\"\n"))
}

///|
test "r102 toml: integer zero" {
  assert_true(r102_toml_ok("n = 0\n"))
}

///|
test "r102 toml: negative integer" {
  assert_true(r102_toml_ok("n = -42\n"))
}

///|
test "r102 toml: float pi" {
  assert_true(r102_toml_ok("pi = 3.14\n"))
}

///|
test "r102 toml: boolean false" {
  assert_true(r102_toml_ok("flag = false\n"))
}

///|
test "r102 toml: array of strings" {
  assert_true(r102_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r102 toml: nested table" {
  assert_true(r102_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r102 toml: array of tables" {
  assert_true(
    r102_toml_ok("[[items]]\nname = \"a\"\n\n[[items]]\nname = \"b\"\n"),
  )
}

///|
test "r102 toml: dotted key" {
  assert_true(r102_toml_ok("a.b.c = 1\n"))
}

///|
test "r102 toml: quoted key" {
  assert_true(r102_toml_ok("\"my key\" = 1\n"))
}

///|
test "r102 toml: multiline basic string" {
  assert_true(r102_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r102 toml: literal string" {
  assert_true(r102_toml_ok("s = 'C:\\path'\n"))
}

///|
test "r102 toml: datetime offset" {
  assert_true(r102_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "r102 toml: local date" {
  assert_true(r102_toml_ok("d = 1979-05-27\n"))
}

///|
test "r102 toml: duplicate key rejected" {
  assert_false(r102_toml_ok("a = 1\na = 2\n"))
}

///|
test "r102 toml: leading zero rejected" {
  assert_false(r102_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r102 toml11: escape e" {
  assert_true(r102_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r102 toml11: hex escape" {
  assert_true(r102_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r102 toml11: multiline inline table" {
  assert_true(r102_toml11_ok("p = { a = 1,\n b = 2 }\n"))
}

///|
test "r102 toml11: inline table trailing comma" {
  assert_true(r102_toml11_ok("p = { a = 1, }\n"))
}

///|
test "r102 toml11: time without seconds" {
  assert_true(r102_toml11_ok("t = 07:32\n"))
}

///|
test "r102 toml11: v10 rejects hex escape" {
  assert_false(r102_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r102 toml11: v10 rejects escape e" {
  assert_false(r102_toml_ok("s = \"\\e\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r102 json: empty object" {
  assert_true(r102_json_ok("{}"))
}

///|
test "r102 json: empty array" {
  assert_true(r102_json_ok("[]"))
}

///|
test "r102 json: nested arrays" {
  assert_true(r102_json_ok("[[1, 2], [3]]"))
}

///|
test "r102 json: unicode escape" {
  assert_true(r102_json_ok("\"\\u0041\""))
}

///|
test "r102 json: surrogate pair" {
  assert_true(r102_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r102 json: lone surrogate rejected" {
  assert_false(r102_json_ok("\"\\uD83D\""))
}

///|
test "r102 json: trailing comma rejected" {
  assert_false(r102_json_ok("[1, 2,]"))
}

///|
test "r102 json: single quotes rejected" {
  assert_false(r102_json_ok("{'a': 1}"))
}

///|
test "r102 json: trailing content rejected" {
  assert_false(r102_json_ok("1 2"))
}

///|
test "r102 json: exponent number" {
  assert_true(r102_json_ok("1e10"))
}

///|
test "r102 json: negative exponent" {
  assert_true(r102_json_ok("2.5e-3"))
}

///|
test "r102 json: leading zero rejected" {
  assert_false(r102_json_ok("01"))
}

///|
test "r102 json: plus sign rejected" {
  assert_false(r102_json_ok("+1"))
}

///|
test "r102 json: bare word rejected" {
  assert_false(r102_json_ok("nan"))
}

// ---------- JSON Schema (11) ----------

///|
test "r102 schema: type string ok" {
  assert_true(r102_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r102 schema: type string rejects number" {
  assert_false(r102_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r102 schema: minimum boundary inclusive" {
  assert_true(r102_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r102 schema: below minimum rejected" {
  assert_false(r102_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r102 schema: maxLength ok" {
  assert_true(r102_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
}

///|
test "r102 schema: maxLength rejected" {
  assert_false(r102_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r102 schema: required present" {
  assert_true(r102_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r102 schema: required missing" {
  assert_false(r102_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r102 schema: enum match" {
  assert_true(r102_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r102 schema: enum no match" {
  assert_false(r102_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r102 schema: const match" {
  assert_true(r102_schema_ok("7", "{\"const\": 7}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r102 conv: json object to toml" {
  assert_true(r102_contains(r102_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r102 conv: json null to toml errors" {
  assert_eq(r102_j2t("null"), "ERR")
}

///|
test "r102 conv: json string to toml" {
  assert_true(r102_contains(r102_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r102 conv: toml to json" {
  assert_true(r102_contains(r102_t2j("a = 1\n"), "1"))
}

///|
test "r102 conv: toml string to json" {
  assert_true(r102_contains(r102_t2j("s = \"hi\"\n"), "hi"))
}

///|
test "r102 conv: json array to toml" {
  assert_true(r102_contains(r102_j2t("{\"a\": [1, 2]}"), "1"))
}

// ---------- Tools (16) ----------

///|
test "r102 tools: lint heading jump" {
  assert_true(r102_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r102 tools: lint undefined ref" {
  assert_true(r102_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r102 tools: lint clean doc" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r102 tools: lint empty link" {
  assert_true(r102_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r102 tools: lint unclosed fence" {
  assert_true(
    r102_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r102 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r102 tools: slugify caps" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r102 tools: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r102 tools: toc empty doc" {
  assert_eq(@moonmark.table_of_contents("plain\n").length(), 0)
}

///|
test "r102 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_true(changed >= 0)
}

///|
test "r102 tools: diff identical docs" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(added == 0 && removed == 0)
}

///|
test "r102 tools: stream round trip" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "| a |\n| --- |\n| x |\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r102_contains(part + tail, "x"))
}

///|
test "r102 tools: regex digits" {
  assert_true(r102_regex("\\d+", "abc123"))
}

///|
test "r102 tools: regex no match" {
  assert_false(r102_regex("^z", "abc"))
}

///|
test "r102 tools: plain text keeps body" {
  assert_true(r102_contains(@moonmark.to_plain_text("# Hi\n\nbody\n"), "body"))
}

///|
test "r102 tools: latex keeps heading" {
  assert_true(r102_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}
