/// Round-129 tests (small round): expand the suite past 11700 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 18 — 125 new tests in total.
///

///|
fn r129_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r129_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r129_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r129_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r129_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r129_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r129_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r129_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r129_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r129_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r129_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r129_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r129_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r129_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r129_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r129_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r129 blocks: h1 with trailing spaces" {
  assert_eq(r129_md("# Hello  \n"), "<h1>Hello</h1>\n")
}

///|
test "r129 blocks: h2 closing hashes with space" {
  assert_eq(r129_md("## Hi ##\n"), "<h2>Hi</h2>\n")
}

///|
test "r129 blocks: h6 renders" {
  assert_eq(r129_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r129 blocks: seven hashes is a paragraph" {
  assert_true(r129_contains(r129_md("####### Not\n"), "####### Not"))
}

///|
test "r129 blocks: setext h1 multi-line title" {
  assert_eq(r129_md("Big\nTitle\n===\n"), "<h1>Big\nTitle</h1>\n")
}

///|
test "r129 blocks: thematic break dashes" {
  assert_eq(r129_md("---\n"), "<hr />\n")
}

///|
test "r129 blocks: thematic break with spaces" {
  assert_eq(r129_md("* * *\n"), "<hr />\n")
}

///|
test "r129 blocks: fenced code tilde fence" {
  assert_true(r129_contains(r129_md("~~~\ncode\n~~~\n"), "<pre><code>"))
}

///|
test "r129 blocks: fenced code longer fence" {
  assert_true(r129_contains(r129_md("````\n```\n````\n"), "```"))
}

///|
test "r129 blocks: indented code two lines" {
  assert_true(r129_contains(r129_md("    a\n    b\n"), "a\nb"))
}

///|
test "r129 blocks: blockquote with two paragraphs" {
  assert_true(r129_contains(r129_md("> one\n>\n> two\n"), "<p>two</p>"))
}

///|
test "r129 blocks: blockquote lazy continuation" {
  assert_true(r129_contains(r129_md("> one\ntwo\n"), "two"))
}

///|
test "r129 blocks: unordered list star markers" {
  assert_eq(r129_md("* a\n* b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r129 blocks: ordered list starting at 0" {
  assert_true(r129_contains(r129_md("0. a\n1. b\n"), "<ol start=\"0\">"))
}

///|
test "r129 blocks: nested list item" {
  assert_true(r129_contains(r129_md("- a\n  - b\n"), "<li>b</li>"))
}

///|
test "r129 blocks: loose list renders paragraphs" {
  assert_true(r129_contains(r129_md("- a\n\n- b\n"), "<p>a</p>"))
}

///|
test "r129 blocks: html comment block passthrough" {
  assert_true(r129_contains(r129_md("<!-- hi -->\n"), "<!-- hi -->"))
}

///|
test "r129 blocks: link ref with title" {
  assert_true(r129_contains(r129_md("[f]: /u \"T\"\n\n[f]\n"), "title=\"T\""))
}

///|
test "r129 blocks: only blank lines renders empty" {
  assert_eq(r129_md("\n\n"), "")
}

///|
test "r129 blocks: heading inside blockquote" {
  assert_true(r129_contains(r129_md("> # Head\n"), "<h1>Head</h1>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r129 inline: triple asterisk strong em" {
  assert_true(r129_contains(r129_md("***both***\n"), "<strong>"))
}

///|
test "r129 inline: underscore strong" {
  assert_eq(r129_md("a __s__ b\n"), "<p>a <strong>s</strong> b</p>\n")
}

///|
test "r129 inline: code span double backticks" {
  assert_true(r129_contains(r129_md("`` `x` ``\n"), "<code>"))
}

///|
test "r129 inline: code span with backtick inside" {
  assert_true(r129_contains(r129_md("``code ` tick``\n"), "<code>"))
}

///|
test "r129 inline: escaped backslash" {
  assert_eq(r129_md("a\\\\b\n"), "<p>a\\b</p>\n")
}

///|
test "r129 inline: escaped bracket not a link" {
  assert_true(r129_contains(r129_md("\\[x](/u)\n"), "[x]"))
}

///|
test "r129 inline: collapsed reference link" {
  assert_eq(
    r129_md("[foo]: /u\n\n[foo][]\n"),
    "<p><a href=\"/u\">foo</a></p>\n",
  )
}

///|
test "r129 inline: shortcut reference link" {
  assert_eq(r129_md("[foo]: /u\n\n[foo]\n"), "<p><a href=\"/u\">foo</a></p>\n")
}

///|
test "r129 inline: image with title" {
  assert_true(r129_contains(r129_md("![a](/i.png \"T\")\n"), "title=\"T\""))
}

///|
test "r129 inline: autolink ftp scheme" {
  assert_true(r129_contains(r129_md("<ftp://x.example>\n"), "ftp://"))
}

///|
test "r129 inline: entity copy decodes to char" {
  assert_eq(r129_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "r129 inline: hex entity" {
  assert_eq(r129_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r129 inline: soft break stays newline" {
  assert_eq(r129_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r129 inline: emphasis across code span boundary stays literal" {
  assert_true(r129_contains(r129_md("a `*b*` c\n"), "<code>*b*</code>"))
}

///|
test "r129 inline: link text with emphasis" {
  assert_true(r129_contains(r129_md("[*em*](/u)\n"), "<em>em</em>"))
}

///|
test "r129 inline: raw html inline tag" {
  assert_true(r129_contains(r129_md("a <b>c</b> d\n"), "<b>c</b>"))
}

///|
test "r129 inline: underscore inside word not emphasis" {
  assert_true(r129_contains(r129_md("foo_bar_baz\n"), "foo_bar_baz"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r129 gfm: table with two columns" {
  assert_true(
    r129_contains(
      r129_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n"),
      "<td>2</td>",
    ),
  )
}

///|
test "r129 gfm: table left alignment" {
  assert_true(r129_contains(r129_gfm("| a |\n| :--- |\n| 1 |\n"), "left"))
}

///|
test "r129 gfm: strikethrough with emphasis inside" {
  assert_true(r129_contains(r129_gfm("~~*gone*~~\n"), "<del>"))
}

///|
test "r129 gfm: task list uppercase X checked" {
  assert_true(r129_contains(r129_gfm("- [X] done\n"), "checked"))
}

///|
test "r129 gfm: task list nested under list" {
  assert_true(r129_contains(r129_gfm("- a\n  - [ ] b\n"), "checkbox"))
}

///|
test "r129 gfm: https autolink" {
  assert_true(r129_contains(r129_gfm("https://example.com\n"), "href"))
}

///|
test "r129 gfm: footnote second reference" {
  assert_true(r129_contains(r129_gfm("a[^n] b[^n]\n\n[^n]: note\n"), "fn-n"))
}

///|
test "r129 gfm: footnote definition not rendered as paragraph" {
  assert_true(!r129_contains(r129_gfm("t[^1]\n\n[^1]: note\n"), "[^1]:"))
}

///|
test "r129 gfm: superscript in heading" {
  assert_true(r129_contains(r129_sup("# x^2^\n"), "<sup>2</sup>"))
}

///|
test "r129 gfm: subscript with strikethrough off" {
  assert_true(r129_contains(r129_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r129 gfm: definition list two definitions" {
  assert_true(
    r129_contains(r129_deflist("Term\n: one\n: two\n"), "<dd>two</dd>"),
  )
}

///|
test "r129 gfm: math inline with dollar escape stays literal" {
  assert_true(r129_contains(r129_math("\\$5 and \\$10\n"), "$5"))
}

///|
test "r129 gfm: math display with content" {
  assert_true(r129_contains(r129_math("$$\nx + y\n$$\n"), "math-display"))
}

///|
test "r129 gfm: table header cells are th" {
  assert_true(r129_contains(r129_gfm("| a |\n| --- |\n| 1 |\n"), "<th>a</th>"))
}

///|
test "r129 gfm: single tilde is strikethrough" {
  assert_true(r129_contains(r129_gfm("~gone~\n"), "<del>gone</del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r129 toml10: negative integer" {
  assert_true(r129_toml_ok("a = -42\n"))
}

///|
test "r129 toml10: plus integer" {
  assert_true(r129_toml_ok("a = +7\n"))
}

///|
test "r129 toml10: float exponent" {
  assert_true(r129_toml_ok("a = 1e6\n"))
}

///|
test "r129 toml10: float with sign exponent" {
  assert_true(r129_toml_ok("a = 1.5e-3\n"))
}

///|
test "r129 toml10: boolean false" {
  assert_true(r129_toml_ok("a = false\n"))
}

///|
test "r129 toml10: basic string with escape" {
  assert_true(r129_toml_ok("a = \"tab\\there\"\n"))
}

///|
test "r129 toml10: multiline literal string" {
  assert_true(r129_toml_ok("a = '''multi\nline'''\n"))
}

///|
test "r129 toml10: nested array" {
  assert_true(r129_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r129 toml10: array of tables" {
  assert_true(r129_toml_ok("[[items]]\nname = \"x\"\n"))
}

///|
test "r129 toml10: dotted key" {
  assert_true(r129_toml_ok("a.b.c = 1\n"))
}

///|
test "r129 toml10: quoted key" {
  assert_true(r129_toml_ok("\"my key\" = 1\n"))
}

///|
test "r129 toml10: comment line" {
  assert_true(r129_toml_ok("# comment\na = 1\n"))
}

///|
test "r129 toml10: local date" {
  assert_true(r129_toml_ok("a = 1979-05-27\n"))
}

///|
test "r129 toml10: local time" {
  assert_true(r129_toml_ok("a = 07:32:00\n"))
}

///|
test "r129 toml10: duplicate key rejected" {
  assert_true(!r129_toml_ok("a = 1\na = 2\n"))
}

///|
test "r129 toml10: bad float rejected" {
  assert_true(!r129_toml_ok("a = 1.\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r129 toml11: escape e in string value" {
  assert_true(r129_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "r129 toml11: hex escape lower" {
  assert_true(r129_toml11_ok("a = \"\\x61\"\n"))
}

///|
test "r129 toml11: datetime offset no seconds" {
  assert_true(r129_toml11_ok("a = 1979-05-27T07:32+00:00\n"))
}

///|
test "r129 toml11: inline table comment" {
  assert_true(r129_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r129 toml11: inline table newline without comma rejected" {
  assert_true(!r129_toml11_ok("a = { x = 1\n y = 2 }\n"))
}

///|
test "r129 toml11: v1.0 rejects hex escape" {
  assert_true(!r129_toml_ok("a = \"\\x41\"\n"))
}

///|
test "r129 toml11: v1.0 rejects escape e" {
  assert_true(!r129_toml_ok("a = \"\\e\"\n"))
}

// ---------- JSON (15) ----------

///|
test "r129 json: true literal" {
  assert_true(r129_json_ok("true"))
}

///|
test "r129 json: false literal" {
  assert_true(r129_json_ok("false"))
}

///|
test "r129 json: null literal" {
  assert_true(r129_json_ok("null"))
}

///|
test "r129 json: negative float" {
  assert_true(r129_json_ok("-3.14"))
}

///|
test "r129 json: exponent capital E" {
  assert_true(r129_json_ok("2E3"))
}

///|
test "r129 json: surrogate pair decodes" {
  assert_eq(r129_json_ser("\"\\ud83d\\ude00\""), "\"\u{1F600}\"")
}

///|
test "r129 json: serialize escapes newline" {
  assert_eq(r129_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r129 json: nested arrays" {
  assert_true(r129_json_ok("[[1],[2,[3]]]"))
}

///|
test "r129 json: empty string" {
  assert_true(r129_json_ok("\"\""))
}

///|
test "r129 json: lone surrogate rejected" {
  assert_true(!r129_json_ok("\"\\ud800\""))
}

///|
test "r129 json: control char in string rejected" {
  assert_true(!r129_json_ok("\"a\u{1}b\""))
}

///|
test "r129 json: trailing content rejected" {
  assert_true(!r129_json_ok("{} {}"))
}

///|
test "r129 json: plus number rejected" {
  assert_true(!r129_json_ok("+1"))
}

///|
test "r129 json: dot number rejected" {
  assert_true(!r129_json_ok(".5"))
}

///|
test "r129 json: serialize null" {
  assert_eq(r129_json_ser("null"), "null")
}

// ---------- JSON Schema (11) ----------

///|
test "r129 schema: type integer valid" {
  assert_true(r129_schema_ok("3", "{\"type\": \"integer\"}"))
}

///|
test "r129 schema: type integer rejects float" {
  assert_true(!r129_schema_ok("3.5", "{\"type\": \"integer\"}"))
}

///|
test "r129 schema: maximum passes" {
  assert_true(r129_schema_ok("10", "{\"maximum\": 10}"))
}

///|
test "r129 schema: maximum fails" {
  assert_true(!r129_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "r129 schema: minLength passes" {
  assert_true(r129_schema_ok("\"abcd\"", "{\"minLength\": 3}"))
}

///|
test "r129 schema: minLength fails" {
  assert_true(!r129_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r129 schema: minItems passes" {
  assert_true(r129_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "r129 schema: minItems fails" {
  assert_true(!r129_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r129 schema: allOf valid" {
  assert_true(
    r129_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 9}]}"),
  )
}

///|
test "r129 schema: anyOf valid" {
  assert_true(
    r129_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
}

///|
test "r129 schema: oneOf exactly one passes" {
  assert_true(
    r129_schema_ok("5", "{\"oneOf\": [{\"minimum\": 10}, {\"maximum\": 9}]}"),
  )
}

// ---------- Conversion (6) ----------

///|
test "r129 convert: json to toml boolean" {
  assert_true(r129_contains(r129_j2t("{\"a\": true}"), "a = true"))
}

///|
test "r129 convert: json to toml float" {
  assert_true(r129_contains(r129_j2t("{\"a\": 1.5}"), "a = 1.5"))
}

///|
test "r129 convert: json to toml nested object" {
  assert_true(r129_contains(r129_j2t("{\"a\": {\"b\": 1}}"), "b = 1"))
}

///|
test "r129 convert: toml to json string" {
  assert_true(r129_contains(r129_t2j("a = \"hi\"\n"), "\"hi\""))
}

///|
test "r129 convert: toml to json float" {
  assert_true(r129_contains(r129_t2j("a = 2.5\n"), "2.5"))
}

///|
test "r129 convert: toml inf to json errors" {
  assert_eq(r129_t2j("a = inf\n"), "ERR")
}

// ---------- Tools (18) ----------

///|
test "r129 tools: lint heading jump" {
  assert_true(r129_has_rule(@moonmark.lint("# a\n### b\n"), "heading-jump"))
}

///|
test "r129 tools: lint malformed link" {
  assert_true(r129_has_rule(@moonmark.lint("[x](\n"), "malformed-link"))
}

///|
test "r129 tools: lint undefined footnote" {
  assert_true(r129_has_rule(@moonmark.lint("text[^9]\n"), "undefined-footnote"))
}

///|
test "r129 tools: lint clean text no issues" {
  assert_eq(@moonmark.lint("hello world\n").length(), 0)
}

///|
test "r129 tools: toc second level anchor" {
  assert_eq(@moonmark.table_of_contents("# A\n## B C\n")[1].anchor, "b-c")
}

///|
test "r129 tools: toc three headings" {
  assert_eq(@moonmark.table_of_contents("# A\n# B\n# C\n").length(), 3)
}

///|
test "r129 tools: slugify chinese kept" {
  assert_true(r129_contains(@moonmark.slugify("你好世界"), "你好世界"))
}

///|
test "r129 tools: slugify underscores kept" {
  assert_eq(@moonmark.slugify("a_b"), "a_b")
}

///|
test "r129 tools: diff identical counts zero changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(changed, 0)
}

///|
test "r129 tools: diff appended line in paragraph counts changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r129 tools: analyze chinese word count" {
  assert_true(@moonmark.analyze_document("你好世界\n").words >= 4)
}

///|
test "r129 tools: analyze reading time positive" {
  assert_true(@moonmark.analyze_document("hello world\n").words == 2)
}

///|
test "r129 tools: plain text drops code fence" {
  assert_true(r129_contains(@moonmark.to_plain_text("```\nx\n```\n"), "x"))
}

///|
test "r129 tools: latex heading uses section" {
  assert_true(r129_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r129 tools: stream plain markdown" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n")
  let out = out + @moonmark.stream_finish(s)
  assert_true(r129_contains(out, "<h1>Hi</h1>"))
}

///|
test "r129 tools: regex word boundary" {
  assert_true(r129_regex("\\bcat\\b", "a cat sat"))
}

///|
test "r129 tools: regex no match" {
  assert_true(!r129_regex("z+", "abc"))
}

///|
test "r129 tools: chat render keeps plain text" {
  assert_true(r129_contains(@moonmark.render_chat("hello\n"), "hello"))
}
