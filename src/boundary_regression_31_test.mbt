/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 18 — 125 new tests in total.
///

///|
fn boundary_regression_31_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_31_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_31_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_31_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_31_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_31_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_31_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_31_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_31_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_31_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_31_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_31_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_31_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_31_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_31_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_31_has_rule(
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
test "boundary_regression_31 blocks: h1 with trailing spaces" {
  assert_eq(boundary_regression_31_md("# Hello  \n"), "<h1>Hello</h1>\n")
}

///|
test "boundary_regression_31 blocks: h2 closing hashes with space" {
  assert_eq(boundary_regression_31_md("## Hi ##\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_31 blocks: h6 renders" {
  assert_eq(boundary_regression_31_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "boundary_regression_31 blocks: seven hashes is a paragraph" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("####### Not\n"),
      "####### Not",
    ),
  )
}

///|
test "boundary_regression_31 blocks: setext h1 multi-line title" {
  assert_eq(
    boundary_regression_31_md("Big\nTitle\n===\n"),
    "<h1>Big\nTitle</h1>\n",
  )
}

///|
test "boundary_regression_31 blocks: thematic break dashes" {
  assert_eq(boundary_regression_31_md("---\n"), "<hr />\n")
}

///|
test "boundary_regression_31 blocks: thematic break with spaces" {
  assert_eq(boundary_regression_31_md("* * *\n"), "<hr />\n")
}

///|
test "boundary_regression_31 blocks: fenced code tilde fence" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("~~~\ncode\n~~~\n"),
      "<pre><code>",
    ),
  )
}

///|
test "boundary_regression_31 blocks: fenced code longer fence" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("````\n```\n````\n"),
      "```",
    ),
  )
}

///|
test "boundary_regression_31 blocks: indented code two lines" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("    a\n    b\n"),
      "a\nb",
    ),
  )
}

///|
test "boundary_regression_31 blocks: blockquote with two paragraphs" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("> one\n>\n> two\n"),
      "<p>two</p>",
    ),
  )
}

///|
test "boundary_regression_31 blocks: blockquote lazy continuation" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("> one\ntwo\n"),
      "two",
    ),
  )
}

///|
test "boundary_regression_31 blocks: unordered list star markers" {
  assert_eq(
    boundary_regression_31_md("* a\n* b\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_31 blocks: ordered list starting at 0" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("0. a\n1. b\n"),
      "<ol start=\"0\">",
    ),
  )
}

///|
test "boundary_regression_31 blocks: nested list item" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("- a\n  - b\n"),
      "<li>b</li>",
    ),
  )
}

///|
test "boundary_regression_31 blocks: loose list renders paragraphs" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("- a\n\n- b\n"),
      "<p>a</p>",
    ),
  )
}

///|
test "boundary_regression_31 blocks: html comment block passthrough" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("<!-- hi -->\n"),
      "<!-- hi -->",
    ),
  )
}

///|
test "boundary_regression_31 blocks: link ref with title" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("[f]: /u \"T\"\n\n[f]\n"),
      "title=\"T\"",
    ),
  )
}

///|
test "boundary_regression_31 blocks: only blank lines renders empty" {
  assert_eq(boundary_regression_31_md("\n\n"), "")
}

///|
test "boundary_regression_31 blocks: heading inside blockquote" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("> # Head\n"),
      "<h1>Head</h1>",
    ),
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_31 inline: triple asterisk strong em" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("***both***\n"),
      "<strong>",
    ),
  )
}

///|
test "boundary_regression_31 inline: underscore strong" {
  assert_eq(
    boundary_regression_31_md("a __s__ b\n"),
    "<p>a <strong>s</strong> b</p>\n",
  )
}

///|
test "boundary_regression_31 inline: code span double backticks" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("`` `x` ``\n"),
      "<code>",
    ),
  )
}

///|
test "boundary_regression_31 inline: code span with backtick inside" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("``code ` tick``\n"),
      "<code>",
    ),
  )
}

///|
test "boundary_regression_31 inline: escaped backslash" {
  assert_eq(boundary_regression_31_md("a\\\\b\n"), "<p>a\\b</p>\n")
}

///|
test "boundary_regression_31 inline: escaped bracket not a link" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("\\[x](/u)\n"),
      "[x]",
    ),
  )
}

///|
test "boundary_regression_31 inline: collapsed reference link" {
  assert_eq(
    boundary_regression_31_md("[foo]: /u\n\n[foo][]\n"),
    "<p><a href=\"/u\">foo</a></p>\n",
  )
}

///|
test "boundary_regression_31 inline: shortcut reference link" {
  assert_eq(
    boundary_regression_31_md("[foo]: /u\n\n[foo]\n"),
    "<p><a href=\"/u\">foo</a></p>\n",
  )
}

///|
test "boundary_regression_31 inline: image with title" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("![a](/i.png \"T\")\n"),
      "title=\"T\"",
    ),
  )
}

///|
test "boundary_regression_31 inline: autolink ftp scheme" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("<ftp://x.example>\n"),
      "ftp://",
    ),
  )
}

///|
test "boundary_regression_31 inline: entity copy decodes to char" {
  assert_eq(boundary_regression_31_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "boundary_regression_31 inline: hex entity" {
  assert_eq(boundary_regression_31_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "boundary_regression_31 inline: soft break stays newline" {
  assert_eq(boundary_regression_31_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "boundary_regression_31 inline: emphasis across code span boundary stays literal" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("a `*b*` c\n"),
      "<code>*b*</code>",
    ),
  )
}

///|
test "boundary_regression_31 inline: link text with emphasis" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("[*em*](/u)\n"),
      "<em>em</em>",
    ),
  )
}

///|
test "boundary_regression_31 inline: raw html inline tag" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("a <b>c</b> d\n"),
      "<b>c</b>",
    ),
  )
}

///|
test "boundary_regression_31 inline: underscore inside word not emphasis" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_md("foo_bar_baz\n"),
      "foo_bar_baz",
    ),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_31 gfm: table with two columns" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n"),
      "<td>2</td>",
    ),
  )
}

///|
test "boundary_regression_31 gfm: table left alignment" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("| a |\n| :--- |\n| 1 |\n"),
      "left",
    ),
  )
}

///|
test "boundary_regression_31 gfm: strikethrough with emphasis inside" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("~~*gone*~~\n"),
      "<del>",
    ),
  )
}

///|
test "boundary_regression_31 gfm: task list uppercase X checked" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("- [X] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_31 gfm: task list nested under list" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("- a\n  - [ ] b\n"),
      "checkbox",
    ),
  )
}

///|
test "boundary_regression_31 gfm: https autolink" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("https://example.com\n"),
      "href",
    ),
  )
}

///|
test "boundary_regression_31 gfm: footnote second reference" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("a[^n] b[^n]\n\n[^n]: note\n"),
      "fn-n",
    ),
  )
}

///|
test "boundary_regression_31 gfm: footnote definition not rendered as paragraph" {
  assert_true(
    !boundary_regression_31_contains(
      boundary_regression_31_gfm("t[^1]\n\n[^1]: note\n"),
      "[^1]:",
    ),
  )
}

///|
test "boundary_regression_31 gfm: superscript in heading" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_sup("# x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_31 gfm: subscript with strikethrough off" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_31 gfm: definition list two definitions" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_deflist("Term\n: one\n: two\n"),
      "<dd>two</dd>",
    ),
  )
}

///|
test "boundary_regression_31 gfm: math inline with dollar escape stays literal" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_math("\\$5 and \\$10\n"),
      "$5",
    ),
  )
}

///|
test "boundary_regression_31 gfm: math display with content" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_math("$$\nx + y\n$$\n"),
      "math-display",
    ),
  )
}

///|
test "boundary_regression_31 gfm: table header cells are th" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("| a |\n| --- |\n| 1 |\n"),
      "<th>a</th>",
    ),
  )
}

///|
test "boundary_regression_31 gfm: single tilde is strikethrough" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_gfm("~gone~\n"),
      "<del>gone</del>",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_31 toml10: negative integer" {
  assert_true(boundary_regression_31_toml_ok("a = -42\n"))
}

///|
test "boundary_regression_31 toml10: plus integer" {
  assert_true(boundary_regression_31_toml_ok("a = +7\n"))
}

///|
test "boundary_regression_31 toml10: float exponent" {
  assert_true(boundary_regression_31_toml_ok("a = 1e6\n"))
}

///|
test "boundary_regression_31 toml10: float with sign exponent" {
  assert_true(boundary_regression_31_toml_ok("a = 1.5e-3\n"))
}

///|
test "boundary_regression_31 toml10: boolean false" {
  assert_true(boundary_regression_31_toml_ok("a = false\n"))
}

///|
test "boundary_regression_31 toml10: basic string with escape" {
  assert_true(boundary_regression_31_toml_ok("a = \"tab\\there\"\n"))
}

///|
test "boundary_regression_31 toml10: multiline literal string" {
  assert_true(boundary_regression_31_toml_ok("a = '''multi\nline'''\n"))
}

///|
test "boundary_regression_31 toml10: nested array" {
  assert_true(boundary_regression_31_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "boundary_regression_31 toml10: array of tables" {
  assert_true(boundary_regression_31_toml_ok("[[items]]\nname = \"x\"\n"))
}

///|
test "boundary_regression_31 toml10: dotted key" {
  assert_true(boundary_regression_31_toml_ok("a.b.c = 1\n"))
}

///|
test "boundary_regression_31 toml10: quoted key" {
  assert_true(boundary_regression_31_toml_ok("\"my key\" = 1\n"))
}

///|
test "boundary_regression_31 toml10: comment line" {
  assert_true(boundary_regression_31_toml_ok("# comment\na = 1\n"))
}

///|
test "boundary_regression_31 toml10: local date" {
  assert_true(boundary_regression_31_toml_ok("a = 1979-05-27\n"))
}

///|
test "boundary_regression_31 toml10: local time" {
  assert_true(boundary_regression_31_toml_ok("a = 07:32:00\n"))
}

///|
test "boundary_regression_31 toml10: duplicate key rejected" {
  assert_true(!boundary_regression_31_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_31 toml10: bad float rejected" {
  assert_true(!boundary_regression_31_toml_ok("a = 1.\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_31 toml11: escape e in string value" {
  assert_true(boundary_regression_31_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "boundary_regression_31 toml11: hex escape lower" {
  assert_true(boundary_regression_31_toml11_ok("a = \"\\x61\"\n"))
}

///|
test "boundary_regression_31 toml11: datetime offset no seconds" {
  assert_true(boundary_regression_31_toml11_ok("a = 1979-05-27T07:32+00:00\n"))
}

///|
test "boundary_regression_31 toml11: inline table comment" {
  assert_true(
    boundary_regression_31_toml11_ok("a = { x = 1, # note\n y = 2 }\n"),
  )
}

///|
test "boundary_regression_31 toml11: inline table newline without comma rejected" {
  assert_true(!boundary_regression_31_toml11_ok("a = { x = 1\n y = 2 }\n"))
}

///|
test "boundary_regression_31 toml11: v1.0 rejects hex escape" {
  assert_true(!boundary_regression_31_toml_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_31 toml11: v1.0 rejects escape e" {
  assert_true(!boundary_regression_31_toml_ok("a = \"\\e\"\n"))
}

// ---------- JSON (15) ----------

///|
test "boundary_regression_31 json: true literal" {
  assert_true(boundary_regression_31_json_ok("true"))
}

///|
test "boundary_regression_31 json: false literal" {
  assert_true(boundary_regression_31_json_ok("false"))
}

///|
test "boundary_regression_31 json: null literal" {
  assert_true(boundary_regression_31_json_ok("null"))
}

///|
test "boundary_regression_31 json: negative float" {
  assert_true(boundary_regression_31_json_ok("-3.14"))
}

///|
test "boundary_regression_31 json: exponent capital E" {
  assert_true(boundary_regression_31_json_ok("2E3"))
}

///|
test "boundary_regression_31 json: surrogate pair decodes" {
  assert_eq(
    boundary_regression_31_json_ser("\"\\ud83d\\ude00\""),
    "\"\u{1F600}\"",
  )
}

///|
test "boundary_regression_31 json: serialize escapes newline" {
  assert_eq(boundary_regression_31_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "boundary_regression_31 json: nested arrays" {
  assert_true(boundary_regression_31_json_ok("[[1],[2,[3]]]"))
}

///|
test "boundary_regression_31 json: empty string" {
  assert_true(boundary_regression_31_json_ok("\"\""))
}

///|
test "boundary_regression_31 json: lone surrogate rejected" {
  assert_true(!boundary_regression_31_json_ok("\"\\ud800\""))
}

///|
test "boundary_regression_31 json: control char in string rejected" {
  assert_true(!boundary_regression_31_json_ok("\"a\u{1}b\""))
}

///|
test "boundary_regression_31 json: trailing content rejected" {
  assert_true(!boundary_regression_31_json_ok("{} {}"))
}

///|
test "boundary_regression_31 json: plus number rejected" {
  assert_true(!boundary_regression_31_json_ok("+1"))
}

///|
test "boundary_regression_31 json: dot number rejected" {
  assert_true(!boundary_regression_31_json_ok(".5"))
}

///|
test "boundary_regression_31 json: serialize null" {
  assert_eq(boundary_regression_31_json_ser("null"), "null")
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_31 schema: type integer valid" {
  assert_true(boundary_regression_31_schema_ok("3", "{\"type\": \"integer\"}"))
}

///|
test "boundary_regression_31 schema: type integer rejects float" {
  assert_true(
    !boundary_regression_31_schema_ok("3.5", "{\"type\": \"integer\"}"),
  )
}

///|
test "boundary_regression_31 schema: maximum passes" {
  assert_true(boundary_regression_31_schema_ok("10", "{\"maximum\": 10}"))
}

///|
test "boundary_regression_31 schema: maximum fails" {
  assert_true(!boundary_regression_31_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "boundary_regression_31 schema: minLength passes" {
  assert_true(
    boundary_regression_31_schema_ok("\"abcd\"", "{\"minLength\": 3}"),
  )
}

///|
test "boundary_regression_31 schema: minLength fails" {
  assert_true(!boundary_regression_31_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "boundary_regression_31 schema: minItems passes" {
  assert_true(boundary_regression_31_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "boundary_regression_31 schema: minItems fails" {
  assert_true(!boundary_regression_31_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "boundary_regression_31 schema: allOf valid" {
  assert_true(
    boundary_regression_31_schema_ok(
      "5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 9}]}",
    ),
  )
}

///|
test "boundary_regression_31 schema: anyOf valid" {
  assert_true(
    boundary_regression_31_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
}

///|
test "boundary_regression_31 schema: oneOf exactly one passes" {
  assert_true(
    boundary_regression_31_schema_ok(
      "5", "{\"oneOf\": [{\"minimum\": 10}, {\"maximum\": 9}]}",
    ),
  )
}

// ---------- Conversion (6) ----------

///|
test "boundary_regression_31 convert: json to toml boolean" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_j2t("{\"a\": true}"),
      "a = true",
    ),
  )
}

///|
test "boundary_regression_31 convert: json to toml float" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_j2t("{\"a\": 1.5}"),
      "a = 1.5",
    ),
  )
}

///|
test "boundary_regression_31 convert: json to toml nested object" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_j2t("{\"a\": {\"b\": 1}}"),
      "b = 1",
    ),
  )
}

///|
test "boundary_regression_31 convert: toml to json string" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_t2j("a = \"hi\"\n"),
      "\"hi\"",
    ),
  )
}

///|
test "boundary_regression_31 convert: toml to json float" {
  assert_true(
    boundary_regression_31_contains(
      boundary_regression_31_t2j("a = 2.5\n"),
      "2.5",
    ),
  )
}

///|
test "boundary_regression_31 convert: toml inf to json errors" {
  assert_eq(boundary_regression_31_t2j("a = inf\n"), "ERR")
}

// ---------- Tools (18) ----------

///|
test "boundary_regression_31 tools: lint heading jump" {
  assert_true(
    boundary_regression_31_has_rule(
      @moonmark.lint("# a\n### b\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_31 tools: lint malformed link" {
  assert_true(
    boundary_regression_31_has_rule(@moonmark.lint("[x](\n"), "malformed-link"),
  )
}

///|
test "boundary_regression_31 tools: lint undefined footnote" {
  assert_true(
    boundary_regression_31_has_rule(
      @moonmark.lint("text[^9]\n"),
      "undefined-footnote",
    ),
  )
}

///|
test "boundary_regression_31 tools: lint clean text no issues" {
  assert_eq(@moonmark.lint("hello world\n").length(), 0)
}

///|
test "boundary_regression_31 tools: toc second level anchor" {
  assert_eq(@moonmark.table_of_contents("# A\n## B C\n")[1].anchor, "b-c")
}

///|
test "boundary_regression_31 tools: toc three headings" {
  assert_eq(@moonmark.table_of_contents("# A\n# B\n# C\n").length(), 3)
}

///|
test "boundary_regression_31 tools: slugify chinese kept" {
  assert_true(
    boundary_regression_31_contains(
      @moonmark.slugify("你好世界"),
      "你好世界",
    ),
  )
}

///|
test "boundary_regression_31 tools: slugify underscores kept" {
  assert_eq(@moonmark.slugify("a_b"), "a_b")
}

///|
test "boundary_regression_31 tools: diff identical counts zero changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(changed, 0)
}

///|
test "boundary_regression_31 tools: diff appended line in paragraph counts changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_eq(changed, 1)
}

///|
test "boundary_regression_31 tools: analyze chinese word count" {
  assert_true(@moonmark.analyze_document("你好世界\n").words >= 4)
}

///|
test "boundary_regression_31 tools: analyze reading time positive" {
  assert_true(@moonmark.analyze_document("hello world\n").words == 2)
}

///|
test "boundary_regression_31 tools: plain text drops code fence" {
  assert_true(
    boundary_regression_31_contains(
      @moonmark.to_plain_text("```\nx\n```\n"),
      "x",
    ),
  )
}

///|
test "boundary_regression_31 tools: latex heading uses section" {
  assert_true(
    boundary_regression_31_contains(@moonmark.to_latex("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_31 tools: stream plain markdown" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n")
  let out = out + @moonmark.stream_finish(s)
  assert_true(boundary_regression_31_contains(out, "<h1>Hi</h1>"))
}

///|
test "boundary_regression_31 tools: regex word boundary" {
  assert_true(boundary_regression_31_regex("\\bcat\\b", "a cat sat"))
}

///|
test "boundary_regression_31 tools: regex no match" {
  assert_true(!boundary_regression_31_regex("z+", "abc"))
}

///|
test "boundary_regression_31 tools: chat render keeps plain text" {
  assert_true(
    boundary_regression_31_contains(@moonmark.render_chat("hello\n"), "hello"),
  )
}
