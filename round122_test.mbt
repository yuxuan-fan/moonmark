/// Round-122 tests (small round): expand the suite past 10800 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/chat).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r122_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r122_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r122_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r122_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r122_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r122_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r122_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r122_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r122_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r122_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r122_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r122_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r122_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r122_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r122_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r122_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r122 blocks: h3 plain" {
  assert_eq(r122_md("### Hi\n"), "<h3>Hi</h3>\n")
}

///|
test "r122 blocks: h4 plain" {
  assert_eq(r122_md("#### Hi\n"), "<h4>Hi</h4>\n")
}

///|
test "r122 blocks: h5 plain" {
  assert_eq(r122_md("##### Hi\n"), "<h5>Hi</h5>\n")
}

///|
test "r122 blocks: setext h1 trailing spaces" {
  assert_eq(r122_md("Hi   \n===\n"), "<h1>Hi</h1>\n")
}

///|
test "r122 blocks: hr underscores" {
  assert_eq(r122_md("___\n"), "<hr />\n")
}

///|
test "r122 blocks: hr asterisks" {
  assert_eq(r122_md("***\n"), "<hr />\n")
}

///|
test "r122 blocks: blockquote with list" {
  assert_true(r122_contains(r122_md("> - a\n"), "<ul>"))
}

///|
test "r122 blocks: list with nested list" {
  assert_true(r122_contains(r122_md("- a\n  - b\n"), "<ul>"))
}

///|
test "r122 blocks: ordered list start three" {
  assert_true(r122_contains(r122_md("3. a\n"), "<ol start=\"3\">"))
}

///|
test "r122 blocks: fenced code python info" {
  assert_true(r122_contains(r122_md("```python\nx\n```\n"), "language-python"))
}

///|
test "r122 blocks: indented code two lines" {
  let out = r122_md("    a\n    b\n")
  assert_true(r122_contains(out, "a"))
  assert_true(r122_contains(out, "b"))
}

///|
test "r122 blocks: div html block" {
  assert_true(r122_contains(r122_md("<div>\ntext\n</div>\n"), "<div>"))
}

///|
test "r122 blocks: first link definition wins" {
  let out = r122_md("[a]: /u1\n[a]: /u2\n\n[a]\n")
  assert_true(r122_contains(out, "/u1"))
}

///|
test "r122 blocks: empty doc" {
  assert_eq(r122_md(""), "")
}

///|
test "r122 blocks: paragraph trailing spaces" {
  assert_eq(r122_md("a   \n"), "<p>a</p>\n")
}

///|
test "r122 blocks: blockquote lazy continuation" {
  let out = r122_md("> a\nb\n")
  assert_true(r122_contains(out, "<blockquote>"))
  assert_true(r122_contains(out, "b"))
}

///|
test "r122 blocks: list item with paragraph" {
  assert_true(r122_contains(r122_md("- a\n\n  b\n"), "<p>b</p>"))
}

///|
test "r122 blocks: setext h2 two lines" {
  assert_true(r122_contains(r122_md("a\nb\n---\n"), "<h2>"))
}

///|
test "r122 blocks: heading with inline code" {
  assert_true(r122_contains(r122_md("# `x`\n"), "<code>x</code>"))
}

///|
test "r122 blocks: fenced code no info" {
  assert_true(r122_contains(r122_md("```\nx\n```\n"), "<code>x"))
}

// ---------- Markdown inline (17) ----------

///|
test "r122 inline: triple emphasis" {
  assert_true(r122_contains(r122_md("***a***\n"), "<strong>a</strong>"))
}

///|
test "r122 inline: double backtick code span" {
  assert_true(r122_contains(r122_md("``a ` b``\n"), "<code>a ` b</code>"))
}

///|
test "r122 inline: link url with parens" {
  assert_true(r122_contains(r122_md("[a](/u_(x))\n"), "/u_(x)"))
}

///|
test "r122 inline: image empty alt" {
  assert_true(r122_contains(r122_md("![](/u)\n"), "alt=\"\""))
}

///|
test "r122 inline: autolink email plain" {
  assert_true(r122_contains(r122_md("<a@b.com>\n"), "mailto:a@b.com"))
}

///|
test "r122 inline: escaped asterisk" {
  assert_true(r122_contains(r122_md("\\*\n"), "*"))
}

///|
test "r122 inline: escaped underscore" {
  assert_true(r122_contains(r122_md("\\_\n"), "_"))
}

///|
test "r122 inline: entity amp" {
  assert_eq(r122_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r122 inline: entity quot" {
  assert_eq(r122_md("&quot;\n"), "<p>&quot;</p>\n")
}

///|
test "r122 inline: hex entity A" {
  assert_eq(r122_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r122 inline: hard break two spaces" {
  assert_true(r122_contains(r122_md("a  \nb\n"), "<br />"))
}

///|
test "r122 inline: soft break newline kept" {
  assert_eq(r122_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r122 inline: shortcut reference" {
  assert_true(r122_contains(r122_md("[a]\n\n[a]: /u\n"), "href=\"/u\""))
}

///|
test "r122 inline: collapsed reference" {
  assert_true(r122_contains(r122_md("[a][]\n\n[a]: /u\n"), "href=\"/u\""))
}

///|
test "r122 inline: emphasis in heading" {
  assert_true(r122_contains(r122_md("# *a*\n"), "<em>a</em>"))
}

///|
test "r122 inline: link title in parens" {
  assert_true(r122_contains(r122_md("[a](/u (t))\n"), "title=\"t\""))
}

///|
test "r122 inline: code span in link" {
  assert_true(r122_contains(r122_md("[`a`](/u)\n"), "<code>a</code>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r122 gfm: table right align" {
  assert_true(
    r122_contains(r122_gfm("| a |\n| ---: |\n| 1 |\n"), "align=\"right\""),
  )
}

///|
test "r122 gfm: table escaped pipe" {
  assert_true(r122_contains(r122_gfm("| a \\| b |\n| --- |\n| 1 |\n"), "a | b"))
}

///|
test "r122 gfm: task list unchecked" {
  assert_true(r122_contains(r122_gfm("- [ ] todo\n"), "type=\"checkbox\""))
}

///|
test "r122 gfm: footnote text rendered" {
  assert_true(r122_contains(r122_gfm("a[^f]\n\n[^f]: note\n"), "note"))
}

///|
test "r122 gfm: autolink www" {
  assert_true(
    r122_contains(r122_gfm("www.example.com\n"), "http://www.example.com"),
  )
}

///|
test "r122 gfm: strikethrough with emphasis" {
  assert_true(r122_contains(r122_gfm("~~*a*~~\n"), "<del><em>a</em></del>"))
}

///|
test "r122 gfm: superscript in sentence" {
  assert_true(r122_contains(r122_sup("x^2^ y\n"), "<sup>2</sup>"))
}

///|
test "r122 gfm: subscript formula" {
  assert_true(r122_contains(r122_sub("CO~2~\n"), "<sub>2</sub>"))
}

///|
test "r122 gfm: definition list two terms" {
  assert_true(r122_contains(r122_deflist("T1\nT2\n: Def\n"), "<dl>"))
}

///|
test "r122 gfm: math display newline" {
  assert_true(r122_contains(r122_math("$$x$$\n"), "math"))
}

///|
test "r122 gfm: escaped dollar kept" {
  assert_true(r122_contains(r122_math("\\$5\n"), "$5"))
}

///|
test "r122 gfm: tagfilter iframe" {
  assert_true(r122_contains(r122_gfm("<iframe>\n"), "&lt;iframe>"))
}

///|
test "r122 gfm: table second column right align" {
  assert_true(
    r122_contains(
      r122_gfm("| a | b |\n| --- | ---: |\n| 1 | 2 |\n"),
      "align=\"right\"",
    ),
  )
}

///|
test "r122 gfm: single tilde strikethrough" {
  assert_true(r122_contains(r122_gfm("~a~\n"), "<del>a</del>"))
}

///|
test "r122 gfm: task list checked lowercase" {
  assert_true(r122_contains(r122_gfm("- [x] done\n"), "checked"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r122 toml: int64 min" {
  assert_true(r122_toml_ok("a = -9223372036854775808\n"))
}

///|
test "r122 toml: float trailing dot rejected" {
  assert_false(r122_toml_ok("a = 5.\n"))
}

///|
test "r122 toml: million grouped" {
  assert_true(r122_toml_ok("a = 1_000_000\n"))
}

///|
test "r122 toml: hex zero" {
  assert_true(r122_toml_ok("a = 0x0\n"))
}

///|
test "r122 toml: datetime utc z" {
  assert_true(r122_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r122 toml: datetime with offset" {
  assert_true(r122_toml_ok("a = 1979-05-27T00:32:00-07:00\n"))
}

///|
test "r122 toml: time fractional seconds" {
  assert_true(r122_toml_ok("a = 07:32:00.999999\n"))
}

///|
test "r122 toml: dotted key three levels" {
  assert_true(r122_toml_ok("a.b.c = 1\n"))
}

///|
test "r122 toml: quoted key with space" {
  assert_true(r122_toml_ok("'a b' = 1\n"))
}

///|
test "r122 toml: tab escape in string" {
  assert_true(r122_toml_ok("a = \"tab\\tchar\"\n"))
}

///|
test "r122 toml: duplicate key rejected" {
  assert_false(r122_toml_ok("a = 1\na = 2\n"))
}

///|
test "r122 toml: duplicate table rejected" {
  assert_false(r122_toml_ok("[a]\n[a]\n"))
}

///|
test "r122 toml: nested arrays" {
  assert_true(r122_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r122 toml: inline table two keys" {
  assert_true(r122_toml_ok("a = {x = 1, y = 2}\n"))
}

///|
test "r122 toml: multiline basic string line ending" {
  assert_true(r122_toml_ok("a = \"\"\"line1\\\nline2\"\"\"\n"))
}

///|
test "r122 toml: octal 777" {
  assert_true(r122_toml_ok("a = 0o777\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r122 toml11: escape x41" {
  assert_true(r122_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r122 toml11: escape e" {
  assert_true(r122_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r122 toml11: inline table newline no trailing comma" {
  assert_true(r122_toml11_ok("a = {\n x = 1\n}\n"))
}

///|
test "r122 toml11: time no seconds" {
  assert_true(r122_toml11_ok("a = 07:32\n"))
}

///|
test "r122 toml11: time fractional nanoseconds" {
  assert_true(r122_toml11_ok("a = 07:32:00.123456789\n"))
}

///|
test "r122 toml11: unicode escape uppercase U" {
  assert_true(r122_toml11_ok("a = \"\\U0001F600\"\n"))
}

///|
test "r122 toml11: inline table comment after value" {
  assert_true(r122_toml11_ok("a = { x = 1, # c\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r122 json: true literal" {
  assert_true(r122_json_ok("true"))
}

///|
test "r122 json: false literal" {
  assert_true(r122_json_ok("false"))
}

///|
test "r122 json: null literal" {
  assert_true(r122_json_ok("null"))
}

///|
test "r122 json: newline escape" {
  assert_true(r122_json_ok("\"\\n\""))
}

///|
test "r122 json: unicode escape A serializes" {
  assert_eq(r122_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r122 json: array of literals" {
  assert_true(r122_json_ok("[true, false, null]"))
}

///|
test "r122 json: empty object value" {
  assert_true(r122_json_ok("{\"a\": {}}"))
}

///|
test "r122 json: negative exponent" {
  assert_true(r122_json_ok("-1.5e-3"))
}

///|
test "r122 json: uppercase exponent serializes" {
  assert_eq(r122_json_ser("1E2"), "100.0")
}

///|
test "r122 json: leading zero rejected" {
  assert_false(r122_json_ok("01"))
}

///|
test "r122 json: plus sign rejected" {
  assert_false(r122_json_ok("+1"))
}

///|
test "r122 json: single quotes rejected" {
  assert_false(r122_json_ok("'a'"))
}

///|
test "r122 json: NaN rejected" {
  assert_false(r122_json_ok("NaN"))
}

///|
test "r122 json: Infinity rejected" {
  assert_false(r122_json_ok("Infinity"))
}

// ---------- JSON Schema (11) ----------

///|
test "r122 schema: type string ok" {
  assert_true(r122_schema_ok("\"x\"", "{\"type\": \"string\"}"))
}

///|
test "r122 schema: type boolean fail number" {
  assert_false(r122_schema_ok("1", "{\"type\": \"boolean\"}"))
}

///|
test "r122 schema: minimum boundary ok" {
  assert_true(r122_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r122 schema: maximum boundary fail" {
  assert_false(r122_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r122 schema: minLength ok" {
  assert_true(r122_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "r122 schema: maxLength fail" {
  assert_false(r122_schema_ok("\"abcd\"", "{\"maxLength\": 3}"))
}

///|
test "r122 schema: required present ok" {
  assert_true(r122_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r122 schema: enum ok" {
  assert_true(r122_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r122 schema: const ok" {
  assert_true(r122_schema_ok("3", "{\"const\": 3}"))
}

///|
test "r122 schema: allOf ok" {
  assert_true(
    r122_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 9}]}"),
  )
}

///|
test "r122 schema: anyOf neither fail" {
  assert_false(
    r122_schema_ok("5", "{\"anyOf\": [{\"minimum\": 10}, {\"maximum\": 1}]}"),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r122 conv: json int to toml" {
  assert_true(r122_contains(r122_j2t("{\"a\": 5}"), "a = 5"))
}

///|
test "r122 conv: json bool to toml" {
  assert_true(r122_contains(r122_j2t("{\"a\": true}"), "a = true"))
}

///|
test "r122 conv: json string to toml" {
  assert_true(r122_contains(r122_j2t("{\"a\": \"x\"}"), "a = \"x\""))
}

///|
test "r122 conv: toml int to json" {
  assert_true(r122_contains(r122_t2j("a = 5\n"), "\"a\""))
}

///|
test "r122 conv: toml string to json" {
  assert_true(r122_contains(r122_t2j("a = \"x\"\n"), "\"x\""))
}

///|
test "r122 conv: json null to toml errors" {
  assert_eq(r122_j2t("{\"a\": null}"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r122 tools: lint empty link" {
  assert_true(r122_has_rule(@moonmark.lint("[a]()\n"), "empty-link"))
}

///|
test "r122 tools: lint undefined ref" {
  assert_true(r122_has_rule(@moonmark.lint("[a][b]\n"), "undefined-ref"))
}

///|
test "r122 tools: lint heading jump two levels" {
  assert_true(r122_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r122 tools: lint empty doc clean" {
  assert_eq(@moonmark.lint("").length(), 0)
}

///|
test "r122 tools: toc single heading" {
  let toc = @moonmark.table_of_contents("# Only\n")
  assert_eq(toc.length(), 1)
  assert_eq(toc[0].anchor, "only")
}

///|
test "r122 tools: slugify with numbers" {
  assert_eq(@moonmark.slugify("abc 123"), "abc-123")
}

///|
test "r122 tools: slugify hyphen kept" {
  assert_eq(@moonmark.slugify("a-b"), "a-b")
}

///|
test "r122 tools: diff identical docs unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
}

///|
test "r122 tools: plain text heading keeps text" {
  assert_true(r122_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r122 tools: latex code keeps text" {
  assert_true(r122_contains(@moonmark.to_latex("`x`\n"), "x"))
}

///|
test "r122 tools: regex digit class" {
  assert_true(r122_regex("\\d+", "abc123"))
}

///|
test "r122 tools: regex invalid pattern errors" {
  assert_false(r122_regex("[", "abc"))
}

///|
test "r122 tools: stream two chunks equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n\n") +
    @moonmark.stream_feed(s, "text\n") +
    @moonmark.stream_finish(s)
  assert_eq(out, r122_md("# Hi\n\ntext\n"))
}

///|
test "r122 tools: analyze empty doc zero words" {
  assert_eq(@moonmark.analyze_document("").words, 0)
}

///|
test "r122 tools: chat render plain text kept" {
  assert_true(r122_contains(@moonmark.render_chat("hello\n"), "hello"))
}

///|
test "r122 tools: lint undefined footnote" {
  assert_true(r122_has_rule(@moonmark.lint("a[^f]\n"), "undefined-footnote"))
}
