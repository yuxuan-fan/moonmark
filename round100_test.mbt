///|
/// Round-100 tests (small round): expand the suite past 8200 by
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
fn r100_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r100_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r100_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r100_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r100_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r100_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r100_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r100_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r100_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r100_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r100_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r100_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r100_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r100_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r100_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r100 md: h1 heading" {
  assert_true(r100_contains(r100_md("# one\n"), "<h1>one</h1>"))
}

///|
test "r100 md: h3 heading" {
  assert_true(r100_contains(r100_md("### three\n"), "<h3>three</h3>"))
}

///|
test "r100 md: h4 heading" {
  assert_true(r100_contains(r100_md("#### four\n"), "<h4>four</h4>"))
}

///|
test "r100 md: h5 heading" {
  assert_true(r100_contains(r100_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r100 md: dash thematic break" {
  assert_true(r100_contains(r100_md("---\n"), "<hr"))
}

///|
test "r100 md: underscore thematic break" {
  assert_true(r100_contains(r100_md("___\n"), "<hr"))
}

///|
test "r100 md: blockquote single line" {
  assert_true(r100_contains(r100_md("> quoted\n"), "quoted"))
}

///|
test "r100 md: nested blockquote" {
  assert_true(r100_contains(r100_md("> > deep\n"), "deep"))
}

///|
test "r100 md: unordered list with plus" {
  assert_true(r100_contains(r100_md("+ a\n+ b\n"), "a"))
}

///|
test "r100 md: unordered list with star" {
  assert_true(r100_contains(r100_md("* a\n* b\n"), "a"))
}

///|
test "r100 md: ordered list starting at 3" {
  assert_true(r100_contains(r100_md("3. three\n4. four\n"), "<ol"))
}

///|
test "r100 md: fenced code tilde" {
  assert_true(r100_contains(r100_md("~~~\ncode\n~~~\n"), "code"))
}

///|
test "r100 md: fenced code with info string" {
  assert_true(r100_contains(r100_md("```moonbit\nx\n```\n"), "x"))
}

///|
test "r100 md: paragraph after heading" {
  assert_true(r100_contains(r100_md("# H\n\nbody\n"), "body"))
}

///|
test "r100 md: two blockquotes" {
  assert_true(r100_contains(r100_md("> one\n\n> two\n"), "two"))
}

///|
test "r100 md: list with code span" {
  assert_true(r100_contains(r100_md("- `code`\n"), "<code>code</code>"))
}

///|
test "r100 md: heading with code span" {
  assert_true(r100_contains(r100_md("# `code` head\n"), "<code>code</code>"))
}

///|
test "r100 md: setext h1 trailing spaces" {
  assert_true(r100_contains(r100_md("Title  \n=====\n"), "<h1>Title</h1>"))
}

///|
test "r100 md: empty document renders empty" {
  assert_eq(r100_md(""), "")
}

///|
test "r100 md: only blank lines" {
  assert_eq(r100_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r100 inline: emphasis underscore" {
  assert_true(r100_contains(r100_md("_em_\n"), "<em>em</em>"))
}

///|
test "r100 inline: strong underscore" {
  assert_true(r100_contains(r100_md("__strong__\n"), "<strong>strong</strong>"))
}

///|
test "r100 inline: code span double backtick" {
  assert_true(r100_contains(r100_md("``a ` b``\n"), "<code>"))
}

///|
test "r100 inline: entity amp" {
  assert_true(r100_contains(r100_md("&amp;\n"), "&amp;"))
}

///|
test "r100 inline: entity lt" {
  assert_true(r100_contains(r100_md("&lt;\n"), "&lt;"))
}

///|
test "r100 inline: decimal entity 65" {
  assert_true(r100_contains(r100_md("&#65;\n"), "A"))
}

///|
test "r100 inline: autolink url" {
  assert_true(r100_contains(r100_md("<https://example.com>\n"), "example.com"))
}

///|
test "r100 inline: link with title single quotes" {
  assert_true(r100_contains(r100_md("[t](/u 'T')\n"), "/u"))
}

///|
test "r100 inline: collapsed reference link" {
  assert_true(r100_contains(r100_md("[t][]\n\n[t]: /u\n"), "/u"))
}

///|
test "r100 inline: shortcut reference link" {
  assert_true(r100_contains(r100_md("[t]\n\n[t]: /u\n"), "/u"))
}

///|
test "r100 inline: image with title" {
  assert_true(r100_contains(r100_md("![a](/p.png \"T\")\n"), "/p.png"))
}

///|
test "r100 inline: escaped star is literal" {
  assert_true(r100_contains(r100_md("a\\*b\n"), "a*b"))
}

///|
test "r100 inline: escaped bracket is literal" {
  assert_true(r100_contains(r100_md("a\\[b\n"), "a[b"))
}

///|
test "r100 inline: hard break backslash" {
  assert_true(r100_contains(r100_md("a\\\nb\n"), "<br"))
}

///|
test "r100 inline: emphasis across code span boundary" {
  assert_true(r100_contains(r100_md("*a `b` c*\n"), "<em>"))
}

///|
test "r100 inline: link text with emphasis" {
  assert_true(r100_contains(r100_md("[*em*](/u)\n"), "<em>em</em>"))
}

///|
test "r100 inline: plain text unchanged" {
  assert_true(r100_contains(r100_md("hello world\n"), "hello world"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r100 gfm: table left align" {
  assert_true(r100_contains(r100_gfm("| a |\n| :-- |\n| 1 |\n"), "left"))
}

///|
test "r100 gfm: table no alignment" {
  assert_true(r100_contains(r100_gfm("| a |\n| --- |\n| 1 |\n"), "1"))
}

///|
test "r100 gfm: strikethrough single tilde" {
  assert_true(r100_contains(r100_gfm("~gone~\n"), "<del>"))
}

///|
test "r100 gfm: task list checked upper X" {
  assert_true(r100_contains(r100_gfm("- [X] done\n"), "checkbox"))
}

///|
test "r100 gfm: task list in ordered list" {
  assert_true(r100_contains(r100_gfm("1. [ ] todo\n"), "checkbox"))
}

///|
test "r100 gfm: footnote definition alone is consumed" {
  assert_false(r100_contains(r100_gfm("text\n\n[^n]: note\n"), "note"))
}

///|
test "r100 gfm: footnote with emphasis" {
  assert_true(
    r100_contains(r100_gfm("a[^f]\n\n[^f]: *em* note\n"), "<em>em</em>"),
  )
}

///|
test "r100 gfm: www autolink" {
  assert_true(r100_contains(r100_gfm("see www.example.com\n"), "example.com"))
}

///|
test "r100 gfm: email autolink simple" {
  assert_true(r100_contains(r100_gfm("mail a@b.com\n"), "a@b.com"))
}

///|
test "r100 extra: definition list single term" {
  assert_true(r100_contains(r100_deflist("Term\n: def\n"), "def"))
}

///|
test "r100 extra: definition list two terms" {
  assert_true(r100_contains(r100_deflist("A\nB\n: def\n"), "def"))
}

///|
test "r100 extra: superscript with word" {
  assert_true(r100_contains(r100_sup("E=mc^2^\n"), "<sup>2</sup>"))
}

///|
test "r100 extra: subscript in water" {
  assert_true(r100_contains(r100_sub("H~2~O is water\n"), "<sub>2</sub>"))
}

///|
test "r100 math: inline math" {
  assert_true(r100_contains(r100_math("$x+1$\n"), "x+1"))
}

///|
test "r100 math: dollar amount preserved" {
  assert_true(r100_contains(r100_math("$5 and $10\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r100 toml: octal integer" {
  assert_true(r100_toml_ok("x = 0o17\n"))
}

///|
test "r100 toml: binary integer" {
  assert_true(r100_toml_ok("x = 0b101\n"))
}

///|
test "r100 toml: underscore integer" {
  assert_true(r100_toml_ok("x = 1_000_000\n"))
}

///|
test "r100 toml: float with underscore" {
  assert_true(r100_toml_ok("x = 1_000.5\n"))
}

///|
test "r100 toml: negative float" {
  assert_true(r100_toml_ok("x = -3.14\n"))
}

///|
test "r100 toml: float exponent negative" {
  assert_true(r100_toml_ok("x = 1e-10\n"))
}

///|
test "r100 toml: int64 min" {
  assert_true(r100_toml_ok("x = -9223372036854775808\n"))
}

///|
test "r100 toml: int64 underflow rejected" {
  assert_false(r100_toml_ok("x = -9223372036854775809\n"))
}

///|
test "r100 toml: plus sign integer accepted" {
  assert_true(r100_toml_ok("x = +1\n"))
}

///|
test "r100 toml: boolean true" {
  assert_true(r100_toml_ok("b = true\n"))
}

///|
test "r100 toml: datetime with offset" {
  assert_true(r100_toml_ok("d = 2026-12-10T07:32:00+08:00\n"))
}

///|
test "r100 toml: local datetime" {
  assert_true(r100_toml_ok("d = 2026-12-10T07:32:00\n"))
}

///|
test "r100 toml: empty array" {
  assert_true(r100_toml_ok("a = []\n"))
}

///|
test "r100 toml: empty inline table" {
  assert_true(r100_toml_ok("t = {}\n"))
}

///|
test "r100 toml: multiline basic string" {
  assert_true(r100_toml_ok("s = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r100 toml: duplicate table rejected" {
  assert_false(r100_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r100 toml11: escape e alone" {
  assert_true(r100_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r100 toml11: hex escape lowercase" {
  assert_true(r100_toml11_ok("s = \"\\x61\"\n"))
}

///|
test "r100 toml11: local time with seconds" {
  assert_true(r100_toml11_ok("t = 07:32:00\n"))
}

///|
test "r100 toml11: local time fractional seconds" {
  assert_true(r100_toml11_ok("t = 07:32:00.123\n"))
}

///|
test "r100 toml11: inline table trailing comma" {
  assert_true(r100_toml11_ok("p = { x = 1, }\n"))
}

///|
test "r100 toml11: inline table comment" {
  assert_true(r100_toml11_ok("p = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r100 toml11: v10 rejects hex escape" {
  assert_false(r100_toml_ok("s = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r100 json: empty object" {
  assert_true(r100_json_ok("{}"))
}

///|
test "r100 json: empty array" {
  assert_true(r100_json_ok("[]"))
}

///|
test "r100 json: string with slash escape" {
  assert_true(r100_json_ok("\"a\\/b\""))
}

///|
test "r100 json: string with tab escape" {
  assert_true(r100_json_ok("\"a\\tb\""))
}

///|
test "r100 json: exponent plus" {
  assert_true(r100_json_ok("1e+5"))
}

///|
test "r100 json: exponent capital E" {
  assert_true(r100_json_ok("1E5"))
}

///|
test "r100 json: minus zero point zero" {
  assert_true(r100_json_ok("-0.0"))
}

///|
test "r100 json: deep nesting 100 arrays" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r100_json_ok(s))
}

///|
test "r100 json: top level true" {
  assert_true(r100_json_ok("true"))
}

///|
test "r100 json: top level false" {
  assert_true(r100_json_ok("false"))
}

///|
test "r100 json: top level null" {
  assert_true(r100_json_ok("null"))
}

///|
test "r100 json: duplicate key last wins parses" {
  assert_true(r100_json_ok("{\"a\": 1, \"a\": 2}"))
}

///|
test "r100 json: object trailing comma rejected" {
  assert_false(r100_json_ok("{\"a\": 1,}"))
}

///|
test "r100 json: plus sign number rejected" {
  assert_false(r100_json_ok("+1"))
}

// ---------- JSON Schema (11) ----------

///|
test "r100 schema: type string passes" {
  assert_true(r100_schema_ok("\"x\"", "{\"type\": \"string\"}"))
}

///|
test "r100 schema: type number fails for string" {
  assert_false(r100_schema_ok("\"x\"", "{\"type\": \"number\"}"))
}

///|
test "r100 schema: minimum passes" {
  assert_true(r100_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r100 schema: maximum fails" {
  assert_false(r100_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "r100 schema: minLength fails" {
  assert_false(r100_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r100 schema: maxLength passes" {
  assert_true(r100_schema_ok("\"ab\"", "{\"maxLength\": 3}"))
}

///|
test "r100 schema: additionalProperties false fails" {
  assert_false(
    r100_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r100 schema: oneOf passes with one match" {
  assert_true(
    r100_schema_ok("5", "{\"oneOf\": [{\"minimum\": 10}, {\"maximum\": 6}]}"),
  )
}

///|
test "r100 schema: not fails when inner passes" {
  assert_false(r100_schema_ok("5", "{\"not\": {\"minimum\": 1}}"))
}

///|
test "r100 schema: if then passes" {
  assert_true(
    r100_schema_ok(
      "5", "{\"if\": {\"minimum\": 1}, \"then\": {\"maximum\": 10}}",
    ),
  )
}

///|
test "r100 schema: boolean schema true passes" {
  assert_true(r100_schema_ok("5", "true"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r100 conv: json string to toml" {
  assert_true(r100_contains(r100_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r100 conv: json bool true to toml" {
  assert_true(r100_contains(r100_j2t("{\"b\": true}"), "true"))
}

///|
test "r100 conv: json int to toml" {
  assert_true(r100_contains(r100_j2t("{\"n\": 42}"), "42"))
}

///|
test "r100 conv: toml string to json" {
  assert_true(r100_contains(r100_t2j("s = \"hi\"\n"), "hi"))
}

///|
test "r100 conv: toml int to json" {
  assert_true(r100_contains(r100_t2j("n = 42\n"), "42"))
}

///|
test "r100 conv: toml float to json" {
  assert_true(r100_contains(r100_t2j("f = 1.5\n"), "1.5"))
}

// ---------- Tools (16) ----------

///|
test "r100 tool: lint empty link" {
  assert_true(r100_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r100 tool: lint malformed link" {
  assert_true(r100_has_rule(@moonmark.lint("[text](\n"), "malformed-link"))
}

///|
test "r100 tool: lint unclosed code fence" {
  assert_true(
    r100_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r100 tool: lint undefined footnote" {
  assert_true(r100_has_rule(@moonmark.lint("a[^x]\n"), "undefined-footnote"))
}

///|
test "r100 tool: slugify three words" {
  assert_eq(@moonmark.slugify("a b c"), "a-b-c")
}

///|
test "r100 tool: slugify chinese kept" {
  assert_true(r100_contains(@moonmark.slugify("中文标题"), "中文标题"))
}

///|
test "r100 tool: toc three headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r100 tool: toc empty doc" {
  assert_eq(@moonmark.table_of_contents("plain\n").length(), 0)
}

///|
test "r100 tool: diff identical docs unchanged" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(unchanged >= 1)
}

///|
test "r100 tool: diff empty to text" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("", "a\n"),
  )
  assert_true(added >= 1)
}

///|
test "r100 tool: stream plain text" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "hello\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r100_contains(part + tail, "hello"))
}

///|
test "r100 tool: stream heading" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "# Title\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r100_contains(part + tail, "Title"))
}

///|
test "r100 tool: regex dot matches any" {
  assert_true(r100_regex("a.c", "abc"))
}

///|
test "r100 tool: regex digit class" {
  assert_true(r100_regex("\\d+", "abc123"))
}

///|
test "r100 tool: regex no match" {
  assert_false(r100_regex("zzz", "abc"))
}

///|
test "r100 tool: analyze heading counted" {
  let a = @moonmark.analyze_document("# Title\n\ntext\n")
  assert_true(a.words >= 2)
}
