/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/highlight).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn boundary_regression_24_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_24_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_24_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_24_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_24_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_24_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_24_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_24_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_24_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_24_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_24_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_24_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_24_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_24_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_24_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_24_has_rule(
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
test "boundary_regression_24 blocks: h1 trailing hashes" {
  assert_eq(boundary_regression_24_md("# Hi #\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_24 blocks: h3 plain" {
  assert_eq(boundary_regression_24_md("### Hi\n"), "<h3>Hi</h3>\n")
}

///|
test "boundary_regression_24 blocks: h4 plain" {
  assert_eq(boundary_regression_24_md("#### Hi\n"), "<h4>Hi</h4>\n")
}

///|
test "boundary_regression_24 blocks: h5 plain" {
  assert_eq(boundary_regression_24_md("##### Hi\n"), "<h5>Hi</h5>\n")
}

///|
test "boundary_regression_24 blocks: setext h1 trailing spaces" {
  assert_eq(boundary_regression_24_md("Hi   \n===\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_24 blocks: setext h2 dashes" {
  assert_eq(boundary_regression_24_md("Hi\n--\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_24 blocks: hr asterisks" {
  assert_eq(boundary_regression_24_md("***\n"), "<hr />\n")
}

///|
test "boundary_regression_24 blocks: hr spaced dashes" {
  assert_eq(boundary_regression_24_md("- - -\n"), "<hr />\n")
}

///|
test "boundary_regression_24 blocks: trailing spaces at paragraph end no break" {
  assert_eq(boundary_regression_24_md("a  \n"), "<p>a</p>\n")
}

///|
test "boundary_regression_24 blocks: blockquote two lines" {
  assert_eq(
    boundary_regression_24_md("> a\n> b\n"),
    "<blockquote>\n<p>a\nb</p>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_24 blocks: nested list" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("- a\n  - b\n"),
      "<ul>",
    ),
  )
}

///|
test "boundary_regression_24 blocks: ordered list start zero" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("0. a\n"),
      "<ol start=\"0\">",
    ),
  )
}

///|
test "boundary_regression_24 blocks: ordered list start three" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("3. a\n"),
      "<ol start=\"3\">",
    ),
  )
}

///|
test "boundary_regression_24 blocks: fenced code with info" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("```js\nx\n```\n"),
      "language-js",
    ),
  )
}

///|
test "boundary_regression_24 blocks: indented code two lines" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("    a\n    b\n"),
      "a\nb",
    ),
  )
}

///|
test "boundary_regression_24 blocks: html block div" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("<div>\nfoo\n</div>\n"),
      "<div>",
    ),
  )
}

///|
test "boundary_regression_24 blocks: link definition consumed" {
  assert_eq(
    boundary_regression_24_md("[a]: /u\n\n[a]\n"),
    "<p><a href=\"/u\">a</a></p>\n",
  )
}

///|
test "boundary_regression_24 blocks: hr underscores" {
  assert_eq(boundary_regression_24_md("___\n"), "<hr />\n")
}

///|
test "boundary_regression_24 blocks: empty doc" {
  assert_eq(boundary_regression_24_md(""), "")
}

///|
test "boundary_regression_24 blocks: only blank lines" {
  assert_eq(boundary_regression_24_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_24 inline: emphasis" {
  assert_eq(boundary_regression_24_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "boundary_regression_24 inline: strong" {
  assert_eq(boundary_regression_24_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "boundary_regression_24 inline: triple emphasis" {
  assert_eq(
    boundary_regression_24_md("***a***\n"),
    "<p><em><strong>a</strong></em></p>\n",
  )
}

///|
test "boundary_regression_24 inline: code span" {
  assert_eq(boundary_regression_24_md("`a`\n"), "<p><code>a</code></p>\n")
}

///|
test "boundary_regression_24 inline: double backtick code span" {
  assert_eq(
    boundary_regression_24_md("``a ` b``\n"),
    "<p><code>a ` b</code></p>\n",
  )
}

///|
test "boundary_regression_24 inline: link" {
  assert_eq(
    boundary_regression_24_md("[a](/u)\n"),
    "<p><a href=\"/u\">a</a></p>\n",
  )
}

///|
test "boundary_regression_24 inline: link with title" {
  assert_eq(
    boundary_regression_24_md("[a](/u \"t\")\n"),
    "<p><a href=\"/u\" title=\"t\">a</a></p>\n",
  )
}

///|
test "boundary_regression_24 inline: image" {
  assert_eq(
    boundary_regression_24_md("![a](/u)\n"),
    "<p><img src=\"/u\" alt=\"a\" /></p>\n",
  )
}

///|
test "boundary_regression_24 inline: autolink https" {
  assert_eq(
    boundary_regression_24_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "boundary_regression_24 inline: autolink email" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("<a@b.com>\n"),
      "mailto:a@b.com",
    ),
  )
}

///|
test "boundary_regression_24 inline: escaped star" {
  assert_eq(boundary_regression_24_md("\\*a\\*\n"), "<p>*a*</p>\n")
}

///|
test "boundary_regression_24 inline: entity amp" {
  assert_eq(boundary_regression_24_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "boundary_regression_24 inline: entity copy" {
  assert_true(
    boundary_regression_24_contains(boundary_regression_24_md("&copy;\n"), "©"),
  )
}

///|
test "boundary_regression_24 inline: hard break" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_md("a  \nb\n"),
      "<br />",
    ),
  )
}

///|
test "boundary_regression_24 inline: soft break newline kept" {
  assert_eq(boundary_regression_24_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "boundary_regression_24 inline: shortcut reference" {
  assert_eq(
    boundary_regression_24_md("[a]\n\n[a]: /u\n"),
    "<p><a href=\"/u\">a</a></p>\n",
  )
}

///|
test "boundary_regression_24 inline: collapsed reference" {
  assert_eq(
    boundary_regression_24_md("[a][]\n\n[a]: /u\n"),
    "<p><a href=\"/u\">a</a></p>\n",
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_24 gfm: table simple" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("| a |\n| --- |\n| 1 |\n"),
      "<table>",
    ),
  )
}

///|
test "boundary_regression_24 gfm: table right align" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("| a |\n| ---: |\n| 1 |\n"),
      "align=\"right\"",
    ),
  )
}

///|
test "boundary_regression_24 gfm: strikethrough" {
  assert_eq(boundary_regression_24_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "boundary_regression_24 gfm: task list checked" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("- [x] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_24 gfm: task list unchecked" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("- [ ] todo\n"),
      "checkbox",
    ),
  )
}

///|
test "boundary_regression_24 gfm: footnote ref" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("a[^f]\n\n[^f]: note\n"),
      "#fn-f",
    ),
  )
}

///|
test "boundary_regression_24 gfm: autolink www" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("www.example.com\n"),
      "http://www.example.com",
    ),
  )
}

///|
test "boundary_regression_24 gfm: superscript" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_sup("x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_24 gfm: subscript" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_24 gfm: definition list" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_deflist("Term\n: Def\n"),
      "<dl>",
    ),
  )
}

///|
test "boundary_regression_24 gfm: math inline" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_math("$x$\n"),
      "math",
    ),
  )
}

///|
test "boundary_regression_24 gfm: math display" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_math("$$x$$\n"),
      "math",
    ),
  )
}

///|
test "boundary_regression_24 gfm: tagfilter escapes lt" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("<title>\n"),
      "&lt;title>",
    ),
  )
}

///|
test "boundary_regression_24 gfm: table escaped pipe" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("| a \\| b |\n| --- |\n| 1 |\n"),
      "a | b",
    ),
  )
}

///|
test "boundary_regression_24 gfm: strikethrough nested emphasis" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_gfm("~~*a*~~\n"),
      "<del><em>a</em></del>",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_24 toml: basic string" {
  assert_true(boundary_regression_24_toml_ok("a = \"hi\"\n"))
}

///|
test "boundary_regression_24 toml: integer" {
  assert_true(boundary_regression_24_toml_ok("a = 42\n"))
}

///|
test "boundary_regression_24 toml: negative integer" {
  assert_true(boundary_regression_24_toml_ok("a = -7\n"))
}

///|
test "boundary_regression_24 toml: float" {
  assert_true(boundary_regression_24_toml_ok("a = 3.14\n"))
}

///|
test "boundary_regression_24 toml: boolean true" {
  assert_true(boundary_regression_24_toml_ok("a = true\n"))
}

///|
test "boundary_regression_24 toml: array" {
  assert_true(boundary_regression_24_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "boundary_regression_24 toml: inline table" {
  assert_true(boundary_regression_24_toml_ok("a = { x = 1 }\n"))
}

///|
test "boundary_regression_24 toml: dotted key" {
  assert_true(boundary_regression_24_toml_ok("a.b.c = 1\n"))
}

///|
test "boundary_regression_24 toml: multiline basic string" {
  assert_true(boundary_regression_24_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "boundary_regression_24 toml: literal string" {
  assert_true(boundary_regression_24_toml_ok("a = 'C:\\path'\n"))
}

///|
test "boundary_regression_24 toml: date" {
  assert_true(boundary_regression_24_toml_ok("a = 2026-12-10\n"))
}

///|
test "boundary_regression_24 toml: datetime" {
  assert_true(boundary_regression_24_toml_ok("a = 2026-12-10T08:00:00Z\n"))
}

///|
test "boundary_regression_24 toml: hex integer" {
  assert_true(boundary_regression_24_toml_ok("a = 0xFF\n"))
}

///|
test "boundary_regression_24 toml: underscore integer" {
  assert_true(boundary_regression_24_toml_ok("a = 1_000\n"))
}

///|
test "boundary_regression_24 toml: duplicate key rejected" {
  assert_false(boundary_regression_24_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_24 toml: leading zero rejected" {
  assert_false(boundary_regression_24_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_24 toml11: escape e" {
  assert_true(boundary_regression_24_toml11_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_24 toml11: escape x41" {
  assert_true(boundary_regression_24_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_24 toml11: multiline inline table" {
  assert_true(boundary_regression_24_toml11_ok("a = {\n x = 1,\n y = 2\n}\n"))
}

///|
test "boundary_regression_24 toml11: inline table trailing comma" {
  assert_true(boundary_regression_24_toml11_ok("a = { x = 1, }\n"))
}

///|
test "boundary_regression_24 toml11: time without seconds" {
  assert_true(boundary_regression_24_toml11_ok("a = 07:32\n"))
}

///|
test "boundary_regression_24 toml11: inline table newline" {
  assert_true(boundary_regression_24_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "boundary_regression_24 toml11: inline table comment" {
  assert_true(
    boundary_regression_24_toml11_ok("a = { x = 1, # note\n y = 2 }\n"),
  )
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_24 json: null" {
  assert_true(boundary_regression_24_json_ok("null"))
}

///|
test "boundary_regression_24 json: true false" {
  assert_true(boundary_regression_24_json_ok("[true, false]"))
}

///|
test "boundary_regression_24 json: integer" {
  assert_true(boundary_regression_24_json_ok("42"))
}

///|
test "boundary_regression_24 json: float" {
  assert_true(boundary_regression_24_json_ok("3.14"))
}

///|
test "boundary_regression_24 json: string escape newline" {
  assert_true(boundary_regression_24_json_ok("\"a\\nb\""))
}

///|
test "boundary_regression_24 json: unicode escape A" {
  assert_eq(boundary_regression_24_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "boundary_regression_24 json: nested array" {
  assert_true(boundary_regression_24_json_ok("[[1, 2], [3]]"))
}

///|
test "boundary_regression_24 json: nested object" {
  assert_true(boundary_regression_24_json_ok("{\"a\": {\"b\": 1}}"))
}

///|
test "boundary_regression_24 json: empty object" {
  assert_eq(boundary_regression_24_json_ser("{}"), "{}")
}

///|
test "boundary_regression_24 json: empty array" {
  assert_eq(boundary_regression_24_json_ser("[]"), "[]")
}

///|
test "boundary_regression_24 json: duplicate key last wins" {
  assert_eq(
    boundary_regression_24_json_ser("{\"a\": 1, \"a\": 2}"),
    "{\"a\":2}",
  )
}

///|
test "boundary_regression_24 json: trailing comma rejected" {
  assert_false(boundary_regression_24_json_ok("[1, 2,]"))
}

///|
test "boundary_regression_24 json: single quotes rejected" {
  assert_false(boundary_regression_24_json_ok("{'a': 1}"))
}

///|
test "boundary_regression_24 json: serialize sorted keys" {
  assert_eq(
    boundary_regression_24_json_ser("{\"b\": 1, \"a\": 2}"),
    "{\"a\":2,\"b\":1}",
  )
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_24 schema: type string ok" {
  assert_true(
    boundary_regression_24_schema_ok("\"hi\"", "{\"type\": \"string\"}"),
  )
}

///|
test "boundary_regression_24 schema: type string fail" {
  assert_false(boundary_regression_24_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "boundary_regression_24 schema: minimum ok" {
  assert_true(boundary_regression_24_schema_ok("5", "{\"minimum\": 3}"))
}

///|
test "boundary_regression_24 schema: minimum fail" {
  assert_false(boundary_regression_24_schema_ok("2", "{\"minimum\": 3}"))
}

///|
test "boundary_regression_24 schema: maximum fail" {
  assert_false(boundary_regression_24_schema_ok("9", "{\"maximum\": 5}"))
}

///|
test "boundary_regression_24 schema: minLength ok" {
  assert_true(boundary_regression_24_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "boundary_regression_24 schema: maxLength fail" {
  assert_false(
    boundary_regression_24_schema_ok("\"abcd\"", "{\"maxLength\": 3}"),
  )
}

///|
test "boundary_regression_24 schema: required missing" {
  assert_false(
    boundary_regression_24_schema_ok("{}", "{\"required\": [\"a\"]}"),
  )
}

///|
test "boundary_regression_24 schema: enum ok" {
  assert_true(
    boundary_regression_24_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_24 schema: const fail" {
  assert_false(boundary_regression_24_schema_ok("2", "{\"const\": 1}"))
}

///|
test "boundary_regression_24 schema: allOf ok" {
  assert_true(
    boundary_regression_24_schema_ok(
      "5", "{\"allOf\": [{\"minimum\": 3}, {\"maximum\": 9}]}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "boundary_regression_24 conv: json to toml simple" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_j2t("{\"a\": 1}"),
      "a = 1",
    ),
  )
}

///|
test "boundary_regression_24 conv: json to toml string" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_j2t("{\"a\": \"hi\"}"),
      "a = \"hi\"",
    ),
  )
}

///|
test "boundary_regression_24 conv: toml to json simple" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_t2j("a = 1\n"),
      "\"a\"",
    ),
  )
}

///|
test "boundary_regression_24 conv: json null to toml errors" {
  assert_eq(boundary_regression_24_j2t("{\"a\": null}"), "ERR")
}

///|
test "boundary_regression_24 conv: toml datetime to json string" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_t2j("a = 2026-12-10\n"),
      "2026-12-10",
    ),
  )
}

///|
test "boundary_regression_24 conv: json bool to toml" {
  assert_true(
    boundary_regression_24_contains(
      boundary_regression_24_j2t("{\"a\": true}"),
      "a = true",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_24 tools: lint empty link" {
  assert_true(
    boundary_regression_24_has_rule(@moonmark.lint("[text]()\n"), "empty-link"),
  )
}

///|
test "boundary_regression_24 tools: lint undefined ref" {
  assert_true(
    boundary_regression_24_has_rule(
      @moonmark.lint("[a][missing]\n"),
      "undefined-ref",
    ),
  )
}

///|
test "boundary_regression_24 tools: lint malformed link" {
  assert_true(
    boundary_regression_24_has_rule(@moonmark.lint("[a](\n"), "malformed-link"),
  )
}

///|
test "boundary_regression_24 tools: lint undefined footnote" {
  assert_true(
    boundary_regression_24_has_rule(
      @moonmark.lint("a[^x]\n"),
      "undefined-footnote",
    ),
  )
}

///|
test "boundary_regression_24 tools: lint heading jump" {
  assert_true(
    boundary_regression_24_has_rule(
      @moonmark.lint("# A\n\n### C\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_24 tools: lint clean doc" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "boundary_regression_24 tools: toc one heading anchor" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc.length(), 1)
  assert_eq(toc[0].anchor, "hello-world")
}

///|
test "boundary_regression_24 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_24 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "boundary_regression_24 tools: diff identical no changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(changed, 0)
}

///|
test "boundary_regression_24 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "boundary_regression_24 tools: plain text keeps words" {
  let out = @moonmark.to_plain_text("# Hi\n\nsome text\n")
  assert_true(boundary_regression_24_contains(out, "some text"))
}

///|
test "boundary_regression_24 tools: latex keeps heading" {
  let out = @moonmark.to_latex("# Hi\n")
  assert_true(boundary_regression_24_contains(out, "Hi"))
}

///|
test "boundary_regression_24 tools: regex digits" {
  assert_true(boundary_regression_24_regex("\\d+", "abc123"))
}

///|
test "boundary_regression_24 tools: regex no match" {
  assert_false(boundary_regression_24_regex("z+", "abc"))
}

///|
test "boundary_regression_24 tools: stream round trip" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n") + @moonmark.stream_finish(s)
  assert_eq(out, "<h1>Hi</h1>\n")
}
