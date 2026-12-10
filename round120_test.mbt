/// Round-120 tests (small round): expand the suite past 10600 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r120_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r120_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r120_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r120_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r120_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r120_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r120_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r120_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r120_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r120_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r120_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r120_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r120_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r120_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r120_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r120_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r120 blocks: h1 trailing hashes" {
  assert_eq(r120_md("# Hi #\n"), "<h1>Hi</h1>\n")
}

///|
test "r120 blocks: h3 plain" {
  assert_eq(r120_md("### Hi\n"), "<h3>Hi</h3>\n")
}

///|
test "r120 blocks: h4 plain" {
  assert_eq(r120_md("#### Hi\n"), "<h4>Hi</h4>\n")
}

///|
test "r120 blocks: h5 plain" {
  assert_eq(r120_md("##### Hi\n"), "<h5>Hi</h5>\n")
}

///|
test "r120 blocks: setext h1 trailing spaces" {
  assert_eq(r120_md("Hi   \n===\n"), "<h1>Hi</h1>\n")
}

///|
test "r120 blocks: setext h2 dashes" {
  assert_eq(r120_md("Hi\n--\n"), "<h2>Hi</h2>\n")
}

///|
test "r120 blocks: hr asterisks" {
  assert_eq(r120_md("***\n"), "<hr />\n")
}

///|
test "r120 blocks: hr spaced dashes" {
  assert_eq(r120_md("- - -\n"), "<hr />\n")
}

///|
test "r120 blocks: trailing spaces at paragraph end no break" {
  assert_eq(r120_md("a  \n"), "<p>a</p>\n")
}

///|
test "r120 blocks: blockquote two lines" {
  assert_eq(r120_md("> a\n> b\n"), "<blockquote>\n<p>a\nb</p>\n</blockquote>\n")
}

///|
test "r120 blocks: nested list" {
  assert_true(r120_contains(r120_md("- a\n  - b\n"), "<ul>"))
}

///|
test "r120 blocks: ordered list start zero" {
  assert_true(r120_contains(r120_md("0. a\n"), "<ol start=\"0\">"))
}

///|
test "r120 blocks: ordered list start three" {
  assert_true(r120_contains(r120_md("3. a\n"), "<ol start=\"3\">"))
}

///|
test "r120 blocks: fenced code with info" {
  assert_true(r120_contains(r120_md("```js\nx\n```\n"), "language-js"))
}

///|
test "r120 blocks: indented code two lines" {
  assert_true(r120_contains(r120_md("    a\n    b\n"), "a\nb"))
}

///|
test "r120 blocks: html block div" {
  assert_true(r120_contains(r120_md("<div>\nfoo\n</div>\n"), "<div>"))
}

///|
test "r120 blocks: link definition consumed" {
  assert_eq(r120_md("[a]: /u\n\n[a]\n"), "<p><a href=\"/u\">a</a></p>\n")
}

///|
test "r120 blocks: hr underscores" {
  assert_eq(r120_md("___\n"), "<hr />\n")
}

///|
test "r120 blocks: empty doc" {
  assert_eq(r120_md(""), "")
}

///|
test "r120 blocks: only blank lines" {
  assert_eq(r120_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r120 inline: emphasis" {
  assert_eq(r120_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "r120 inline: strong" {
  assert_eq(r120_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r120 inline: triple emphasis" {
  assert_eq(r120_md("***a***\n"), "<p><em><strong>a</strong></em></p>\n")
}

///|
test "r120 inline: code span" {
  assert_eq(r120_md("`a`\n"), "<p><code>a</code></p>\n")
}

///|
test "r120 inline: double backtick code span" {
  assert_eq(r120_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r120 inline: link" {
  assert_eq(r120_md("[a](/u)\n"), "<p><a href=\"/u\">a</a></p>\n")
}

///|
test "r120 inline: link with title" {
  assert_eq(
    r120_md("[a](/u \"t\")\n"),
    "<p><a href=\"/u\" title=\"t\">a</a></p>\n",
  )
}

///|
test "r120 inline: image" {
  assert_eq(r120_md("![a](/u)\n"), "<p><img src=\"/u\" alt=\"a\" /></p>\n")
}

///|
test "r120 inline: autolink https" {
  assert_eq(
    r120_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r120 inline: autolink email" {
  assert_true(r120_contains(r120_md("<a@b.com>\n"), "mailto:a@b.com"))
}

///|
test "r120 inline: escaped star" {
  assert_eq(r120_md("\\*a\\*\n"), "<p>*a*</p>\n")
}

///|
test "r120 inline: entity amp" {
  assert_eq(r120_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r120 inline: entity copy" {
  assert_true(r120_contains(r120_md("&copy;\n"), "©"))
}

///|
test "r120 inline: hard break" {
  assert_true(r120_contains(r120_md("a  \nb\n"), "<br />"))
}

///|
test "r120 inline: soft break newline kept" {
  assert_eq(r120_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r120 inline: shortcut reference" {
  assert_eq(r120_md("[a]\n\n[a]: /u\n"), "<p><a href=\"/u\">a</a></p>\n")
}

///|
test "r120 inline: collapsed reference" {
  assert_eq(r120_md("[a][]\n\n[a]: /u\n"), "<p><a href=\"/u\">a</a></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r120 gfm: table simple" {
  assert_true(r120_contains(r120_gfm("| a |\n| --- |\n| 1 |\n"), "<table>"))
}

///|
test "r120 gfm: table right align" {
  assert_true(
    r120_contains(r120_gfm("| a |\n| ---: |\n| 1 |\n"), "align=\"right\""),
  )
}

///|
test "r120 gfm: strikethrough" {
  assert_eq(r120_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "r120 gfm: task list checked" {
  assert_true(r120_contains(r120_gfm("- [x] done\n"), "checked"))
}

///|
test "r120 gfm: task list unchecked" {
  assert_true(r120_contains(r120_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r120 gfm: footnote ref" {
  assert_true(r120_contains(r120_gfm("a[^f]\n\n[^f]: note\n"), "#fn-f"))
}

///|
test "r120 gfm: autolink www" {
  assert_true(
    r120_contains(r120_gfm("www.example.com\n"), "http://www.example.com"),
  )
}

///|
test "r120 gfm: superscript" {
  assert_true(r120_contains(r120_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r120 gfm: subscript" {
  assert_true(r120_contains(r120_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r120 gfm: definition list" {
  assert_true(r120_contains(r120_deflist("Term\n: Def\n"), "<dl>"))
}

///|
test "r120 gfm: math inline" {
  assert_true(r120_contains(r120_math("$x$\n"), "math"))
}

///|
test "r120 gfm: math display" {
  assert_true(r120_contains(r120_math("$$x$$\n"), "math"))
}

///|
test "r120 gfm: tagfilter escapes lt" {
  assert_true(r120_contains(r120_gfm("<title>\n"), "&lt;title>"))
}

///|
test "r120 gfm: table escaped pipe" {
  assert_true(r120_contains(r120_gfm("| a \\| b |\n| --- |\n| 1 |\n"), "a | b"))
}

///|
test "r120 gfm: strikethrough nested emphasis" {
  assert_true(r120_contains(r120_gfm("~~*a*~~\n"), "<del><em>a</em></del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r120 toml: basic string" {
  assert_true(r120_toml_ok("a = \"hi\"\n"))
}

///|
test "r120 toml: integer" {
  assert_true(r120_toml_ok("a = 42\n"))
}

///|
test "r120 toml: negative integer" {
  assert_true(r120_toml_ok("a = -7\n"))
}

///|
test "r120 toml: float" {
  assert_true(r120_toml_ok("a = 3.14\n"))
}

///|
test "r120 toml: boolean true" {
  assert_true(r120_toml_ok("a = true\n"))
}

///|
test "r120 toml: array" {
  assert_true(r120_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r120 toml: inline table" {
  assert_true(r120_toml_ok("a = { x = 1 }\n"))
}

///|
test "r120 toml: dotted key" {
  assert_true(r120_toml_ok("a.b.c = 1\n"))
}

///|
test "r120 toml: multiline basic string" {
  assert_true(r120_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r120 toml: literal string" {
  assert_true(r120_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r120 toml: date" {
  assert_true(r120_toml_ok("a = 2026-12-10\n"))
}

///|
test "r120 toml: datetime" {
  assert_true(r120_toml_ok("a = 2026-12-10T08:00:00Z\n"))
}

///|
test "r120 toml: hex integer" {
  assert_true(r120_toml_ok("a = 0xFF\n"))
}

///|
test "r120 toml: underscore integer" {
  assert_true(r120_toml_ok("a = 1_000\n"))
}

///|
test "r120 toml: duplicate key rejected" {
  assert_false(r120_toml_ok("a = 1\na = 2\n"))
}

///|
test "r120 toml: leading zero rejected" {
  assert_false(r120_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r120 toml11: escape e" {
  assert_true(r120_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r120 toml11: escape x41" {
  assert_true(r120_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r120 toml11: multiline inline table" {
  assert_true(r120_toml11_ok("a = {\n x = 1,\n y = 2\n}\n"))
}

///|
test "r120 toml11: inline table trailing comma" {
  assert_true(r120_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r120 toml11: time without seconds" {
  assert_true(r120_toml11_ok("a = 07:32\n"))
}

///|
test "r120 toml11: inline table newline" {
  assert_true(r120_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r120 toml11: inline table comment" {
  assert_true(r120_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r120 json: null" {
  assert_true(r120_json_ok("null"))
}

///|
test "r120 json: true false" {
  assert_true(r120_json_ok("[true, false]"))
}

///|
test "r120 json: integer" {
  assert_true(r120_json_ok("42"))
}

///|
test "r120 json: float" {
  assert_true(r120_json_ok("3.14"))
}

///|
test "r120 json: string escape newline" {
  assert_true(r120_json_ok("\"a\\nb\""))
}

///|
test "r120 json: unicode escape A" {
  assert_eq(r120_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r120 json: nested array" {
  assert_true(r120_json_ok("[[1, 2], [3]]"))
}

///|
test "r120 json: nested object" {
  assert_true(r120_json_ok("{\"a\": {\"b\": 1}}"))
}

///|
test "r120 json: empty object" {
  assert_eq(r120_json_ser("{}"), "{}")
}

///|
test "r120 json: empty array" {
  assert_eq(r120_json_ser("[]"), "[]")
}

///|
test "r120 json: duplicate key last wins" {
  assert_eq(r120_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r120 json: trailing comma rejected" {
  assert_false(r120_json_ok("[1, 2,]"))
}

///|
test "r120 json: single quotes rejected" {
  assert_false(r120_json_ok("{'a': 1}"))
}

///|
test "r120 json: serialize sorted keys" {
  assert_eq(r120_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

// ---------- JSON Schema (11) ----------

///|
test "r120 schema: type string ok" {
  assert_true(r120_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r120 schema: type string fail" {
  assert_false(r120_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r120 schema: minimum ok" {
  assert_true(r120_schema_ok("5", "{\"minimum\": 3}"))
}

///|
test "r120 schema: minimum fail" {
  assert_false(r120_schema_ok("2", "{\"minimum\": 3}"))
}

///|
test "r120 schema: maximum fail" {
  assert_false(r120_schema_ok("9", "{\"maximum\": 5}"))
}

///|
test "r120 schema: minLength ok" {
  assert_true(r120_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "r120 schema: maxLength fail" {
  assert_false(r120_schema_ok("\"abcd\"", "{\"maxLength\": 3}"))
}

///|
test "r120 schema: required missing" {
  assert_false(r120_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r120 schema: enum ok" {
  assert_true(r120_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r120 schema: const fail" {
  assert_false(r120_schema_ok("2", "{\"const\": 1}"))
}

///|
test "r120 schema: allOf ok" {
  assert_true(
    r120_schema_ok("5", "{\"allOf\": [{\"minimum\": 3}, {\"maximum\": 9}]}"),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r120 conv: json to toml simple" {
  assert_true(r120_contains(r120_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r120 conv: json to toml string" {
  assert_true(r120_contains(r120_j2t("{\"a\": \"hi\"}"), "a = \"hi\""))
}

///|
test "r120 conv: toml to json simple" {
  assert_true(r120_contains(r120_t2j("a = 1\n"), "\"a\""))
}

///|
test "r120 conv: json null to toml errors" {
  assert_eq(r120_j2t("{\"a\": null}"), "ERR")
}

///|
test "r120 conv: toml datetime to json string" {
  assert_true(r120_contains(r120_t2j("a = 2026-12-10\n"), "2026-12-10"))
}

///|
test "r120 conv: json bool to toml" {
  assert_true(r120_contains(r120_j2t("{\"a\": true}"), "a = true"))
}

// ---------- Tools (16) ----------

///|
test "r120 tools: lint empty link" {
  assert_true(r120_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r120 tools: lint undefined ref" {
  assert_true(r120_has_rule(@moonmark.lint("[a][missing]\n"), "undefined-ref"))
}

///|
test "r120 tools: lint malformed link" {
  assert_true(r120_has_rule(@moonmark.lint("[a](\n"), "malformed-link"))
}

///|
test "r120 tools: lint undefined footnote" {
  assert_true(r120_has_rule(@moonmark.lint("a[^x]\n"), "undefined-footnote"))
}

///|
test "r120 tools: lint heading jump" {
  assert_true(r120_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r120 tools: lint clean doc" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "r120 tools: toc one heading anchor" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc.length(), 1)
  assert_eq(toc[0].anchor, "hello-world")
}

///|
test "r120 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r120 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r120 tools: diff identical no changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(changed, 0)
}

///|
test "r120 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r120 tools: plain text keeps words" {
  let out = @moonmark.to_plain_text("# Hi\n\nsome text\n")
  assert_true(r120_contains(out, "some text"))
}

///|
test "r120 tools: latex keeps heading" {
  let out = @moonmark.to_latex("# Hi\n")
  assert_true(r120_contains(out, "Hi"))
}

///|
test "r120 tools: regex digits" {
  assert_true(r120_regex("\\d+", "abc123"))
}

///|
test "r120 tools: regex no match" {
  assert_false(r120_regex("z+", "abc"))
}

///|
test "r120 tools: stream round trip" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n") + @moonmark.stream_finish(s)
  assert_eq(out, "<h1>Hi</h1>\n")
}
