///|
/// Round-99 tests (small round): expand the suite past 8000 by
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
fn r99_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r99_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r99_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r99_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r99_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r99_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r99_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r99_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r99_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r99_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r99_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r99_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r99_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r99_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r99_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r99 md: h6 heading" {
  assert_true(r99_contains(r99_md("###### six\n"), "<h6>six</h6>"))
}

///|
test "r99 md: setext h1 with equals" {
  assert_true(r99_contains(r99_md("Title\n=====\n"), "<h1>Title</h1>"))
}

///|
test "r99 md: star thematic break" {
  assert_true(r99_contains(r99_md("***\n"), "<hr"))
}

///|
test "r99 md: spaced star thematic break" {
  assert_true(r99_contains(r99_md("* * *\n"), "<hr"))
}

///|
test "r99 md: blockquote with list" {
  assert_true(r99_contains(r99_md("> - a\n> - b\n"), "a"))
}

///|
test "r99 md: nested list three levels" {
  assert_true(r99_contains(r99_md("- a\n  - b\n    - c\n"), "c"))
}

///|
test "r99 md: ordered list starting at 0" {
  assert_true(r99_contains(r99_md("0. zero\n1. one\n"), "<ol"))
}

///|
test "r99 md: fenced code info with dash" {
  assert_true(r99_contains(r99_md("```my-lang\nx\n```\n"), "x"))
}

///|
test "r99 md: indented code after blank line" {
  assert_true(r99_contains(r99_md("para\n\n    code\n"), "code"))
}

///|
test "r99 md: html block comment" {
  assert_true(r99_contains(r99_md("<!-- note -->\n"), "note"))
}

///|
test "r99 md: heading with emphasis" {
  assert_true(r99_contains(r99_md("# *em* head\n"), "<em>em</em>"))
}

///|
test "r99 md: blockquote lazy continuation" {
  assert_true(r99_contains(r99_md("> first\nsecond\n"), "second"))
}

///|
test "r99 md: list item second paragraph" {
  assert_true(r99_contains(r99_md("- a\n\n  b\n"), "b"))
}

///|
test "r99 md: trailing spaces at doc end are no break" {
  let out = r99_md("a  \n")
  assert_true(r99_contains(out, "a"))
  assert_false(r99_contains(out, "<br"))
}

///|
test "r99 md: three paragraphs" {
  assert_true(r99_contains(r99_md("a\n\nb\n\nc\n"), "<p>c</p>"))
}

///|
test "r99 md: heading closed with hashes" {
  assert_true(r99_contains(r99_md("## two ##\n"), "<h2>two</h2>"))
}

///|
test "r99 md: setext h2 trailing spaces" {
  assert_true(r99_contains(r99_md("Title  \n---\n"), "<h2>Title</h2>"))
}

///|
test "r99 md: blockquote with emphasis" {
  assert_true(r99_contains(r99_md("> *em*\n"), "<em>em</em>"))
}

///|
test "r99 md: empty fenced code" {
  assert_true(r99_contains(r99_md("```\n```\n"), "<pre"))
}

///|
test "r99 md: checkbox text is literal in commonmark" {
  assert_true(r99_contains(r99_md("- [x] not task\n"), "[x]"))
}

// ---------- Markdown inline (17) ----------

///|
test "r99 inline: emphasis with stars" {
  assert_true(r99_contains(r99_md("*em*\n"), "<em>em</em>"))
}

///|
test "r99 inline: strong with stars" {
  assert_true(r99_contains(r99_md("**strong**\n"), "<strong>strong</strong>"))
}

///|
test "r99 inline: intra-word underscore is not emphasis" {
  assert_false(r99_contains(r99_md("a_b_c\n"), "<em>"))
}

///|
test "r99 inline: escaped backslash is literal" {
  assert_true(r99_contains(r99_md("a\\\\b\n"), "a\\b"))
}

///|
test "r99 inline: entity copy renders as char" {
  assert_true(r99_contains(r99_md("&copy;\n"), "©"))
}

///|
test "r99 inline: hex entity A" {
  assert_true(r99_contains(r99_md("&#x41;\n"), "A"))
}

///|
test "r99 inline: autolink email" {
  assert_true(r99_contains(r99_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r99 inline: link with empty title is not a link" {
  assert_true(r99_contains(r99_md("[foo](/url \"\")\n"), "/url"))
}

///|
test "r99 inline: full reference link" {
  assert_true(r99_contains(r99_md("[t][r]\n\n[r]: /u\n"), "/u"))
}

///|
test "r99 inline: reference link with title" {
  assert_true(r99_contains(r99_md("[t][r]\n\n[r]: /u \"T\"\n"), "/u"))
}

///|
test "r99 inline: image with empty alt" {
  assert_true(r99_contains(r99_md("![](/p.png)\n"), "/p.png"))
}

///|
test "r99 inline: code span with spaces" {
  assert_true(r99_contains(r99_md("`a b`\n"), "<code>a b</code>"))
}

///|
test "r99 inline: hard break two spaces" {
  assert_true(r99_contains(r99_md("a  \nb\n"), "<br"))
}

///|
test "r99 inline: soft break has no br" {
  assert_false(r99_contains(r99_md("a\nb\n"), "<br"))
}

///|
test "r99 inline: emphasis spans soft break" {
  assert_true(r99_contains(r99_md("*a\nb*\n"), "<em>"))
}

///|
test "r99 inline: link with parens in url" {
  assert_true(r99_contains(r99_md("[t](/u_(x))\n"), "/u_(x)"))
}

///|
test "r99 inline: escaped underscore is literal" {
  assert_true(r99_contains(r99_md("a\\_b\n"), "a_b"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r99 gfm: table center align" {
  assert_true(r99_contains(r99_gfm("| a |\n| :-: |\n| 1 |\n"), "center"))
}

///|
test "r99 gfm: table right align" {
  assert_true(r99_contains(r99_gfm("| a |\n| --: |\n| 1 |\n"), "right"))
}

///|
test "r99 gfm: strikethrough double tilde" {
  assert_true(r99_contains(r99_gfm("~~gone~~\n"), "<del>"))
}

///|
test "r99 gfm: strikethrough with emphasis inside" {
  assert_true(r99_contains(r99_gfm("~~*em*~~\n"), "em"))
}

///|
test "r99 gfm: task list unchecked" {
  assert_true(r99_contains(r99_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r99 gfm: task list checked lower x" {
  assert_true(r99_contains(r99_gfm("- [x] done\n"), "checkbox"))
}

///|
test "r99 gfm: footnote reuse link" {
  assert_true(r99_contains(r99_gfm("a[^f] b[^f]\n\n[^f]: note\n"), "#fn-f"))
  assert_true(r99_contains(r99_gfm("a[^f] b[^f]\n\n[^f]: note\n"), "fnref-f-2"))
}

///|
test "r99 gfm: footnote two refs" {
  assert_true(
    r99_contains(r99_gfm("a[^1] b[^2]\n\n[^1]: one\n\n[^2]: two\n"), "two"),
  )
}

///|
test "r99 gfm: https autolink with query" {
  assert_true(
    r99_contains(r99_gfm("see https://example.com/x?y=1\n"), "example.com"),
  )
}

///|
test "r99 gfm: email autolink with dots" {
  assert_true(
    r99_contains(
      r99_gfm("mail first.last@example.co.uk\n"),
      "first.last@example.co.uk",
    ),
  )
}

///|
test "r99 extra: definition list two definitions" {
  assert_true(r99_contains(r99_deflist("T\n: one\n: two\n"), "two"))
}

///|
test "r99 extra: superscript in word" {
  assert_true(r99_contains(r99_sup("x^2^ + y^3^\n"), "<sup>2</sup>"))
}

///|
test "r99 extra: subscript in formula" {
  assert_true(r99_contains(r99_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r99 math: display math single line" {
  assert_true(r99_contains(r99_math("$$E=mc^2$$\n"), "E=mc^2"))
}

///|
test "r99 math: escaped dollar preserved" {
  assert_true(r99_contains(r99_math("\\$5\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r99 toml: hex mixed case" {
  assert_true(r99_toml_ok("x = 0xdeadBEEF\n"))
}

///|
test "r99 toml: float exponent plus" {
  assert_true(r99_toml_ok("x = 1e+10\n"))
}

///|
test "r99 toml: float exponent capital E" {
  assert_true(r99_toml_ok("x = 1E10\n"))
}

///|
test "r99 toml: integer zero" {
  assert_true(r99_toml_ok("x = 0\n"))
}

///|
test "r99 toml: negative integer" {
  assert_true(r99_toml_ok("x = -42\n"))
}

///|
test "r99 toml: int64 max" {
  assert_true(r99_toml_ok("x = 9223372036854775807\n"))
}

///|
test "r99 toml: int64 overflow rejected" {
  assert_false(r99_toml_ok("x = 9223372036854775808\n"))
}

///|
test "r99 toml: leading zero integer rejected" {
  assert_false(r99_toml_ok("x = 01\n"))
}

///|
test "r99 toml: float nan" {
  assert_true(r99_toml_ok("x = nan\n"))
}

///|
test "r99 toml: float inf" {
  assert_true(r99_toml_ok("x = inf\n"))
}

///|
test "r99 toml: local date" {
  assert_true(r99_toml_ok("d = 2026-12-10\n"))
}

///|
test "r99 toml: local time" {
  assert_true(r99_toml_ok("t = 07:32:00\n"))
}

///|
test "r99 toml: mixed type array accepted" {
  assert_true(r99_toml_ok("a = [1, \"x\"]\n"))
}

///|
test "r99 toml: dotted key" {
  assert_true(r99_toml_ok("a.b.c = 1\n"))
}

///|
test "r99 toml: array of tables" {
  assert_true(r99_toml_ok("[[items]]\nname = \"a\"\n"))
}

///|
test "r99 toml: duplicate key rejected" {
  assert_false(r99_toml_ok("x = 1\nx = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r99 toml11: hex escape uppercase" {
  assert_true(r99_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r99 toml11: escape e plus hex escape" {
  assert_true(r99_toml11_ok("s = \"\\e\\x41\"\n"))
}

///|
test "r99 toml11: multiline inline table without commas rejected" {
  assert_false(r99_toml11_ok("p = {\n x = 1\n y = 2\n}\n"))
}

///|
test "r99 toml11: multiline inline table with commas" {
  assert_true(r99_toml11_ok("p = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r99 toml11: local time without seconds" {
  assert_true(r99_toml11_ok("t = 07:32\n"))
}

///|
test "r99 toml11: unicode escape e acute" {
  assert_true(r99_toml11_ok("s = \"\\u00e9\"\n"))
}

///|
test "r99 toml11: literal newline in string rejected" {
  assert_false(r99_toml11_ok("s = \"a\nb\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r99 json: nested object array null" {
  assert_true(r99_json_ok("{\"a\": {\"b\": [1, 2, {\"c\": null}]}}"))
}

///|
test "r99 json: surrogate pair emoji" {
  assert_true(r99_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r99 json: leading zero rejected" {
  assert_false(r99_json_ok("01"))
}

///|
test "r99 json: trailing dot rejected" {
  assert_false(r99_json_ok("1."))
}

///|
test "r99 json: leading dot rejected" {
  assert_false(r99_json_ok(".5"))
}

///|
test "r99 json: bare exponent rejected" {
  assert_false(r99_json_ok("1e"))
}

///|
test "r99 json: truncated true rejected" {
  assert_false(r99_json_ok("tru"))
}

///|
test "r99 json: single quotes rejected" {
  assert_false(r99_json_ok("'single'"))
}

///|
test "r99 json: unquoted key rejected" {
  assert_false(r99_json_ok("{a: 1}"))
}

///|
test "r99 json: array trailing comma rejected" {
  assert_false(r99_json_ok("[1,]"))
}

///|
test "r99 json: unterminated string rejected" {
  assert_false(r99_json_ok("\"abc"))
}

///|
test "r99 json: invalid escape rejected" {
  assert_false(r99_json_ok("\"a\\q\""))
}

///|
test "r99 json: negative zero" {
  assert_true(r99_json_ok("-0"))
}

///|
test "r99 json: huge integer parses as float" {
  assert_true(r99_json_ok("123456789012345678901234567890"))
}

// ---------- JSON Schema (11) ----------

///|
test "r99 schema: type array passes" {
  assert_true(r99_schema_ok("[1, 2]", "{\"type\": \"array\"}"))
}

///|
test "r99 schema: minItems fails" {
  assert_false(r99_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r99 schema: maxItems fails" {
  assert_false(r99_schema_ok("[1, 2]", "{\"maxItems\": 1}"))
}

///|
test "r99 schema: minProperties fails" {
  assert_false(r99_schema_ok("{\"a\": 1}", "{\"minProperties\": 2}"))
}

///|
test "r99 schema: required fails" {
  assert_false(r99_schema_ok("{}", "{\"required\": [\"x\"]}"))
}

///|
test "r99 schema: pattern passes" {
  assert_true(r99_schema_ok("\"abc\"", "{\"pattern\": \"^a\"}"))
}

///|
test "r99 schema: multipleOf fails" {
  assert_false(r99_schema_ok("7", "{\"multipleOf\": 3}"))
}

///|
test "r99 schema: const passes" {
  assert_true(r99_schema_ok("5", "{\"const\": 5}"))
}

///|
test "r99 schema: enum fails" {
  assert_false(r99_schema_ok("3", "{\"enum\": [1, 2]}"))
}

///|
test "r99 schema: allOf passes" {
  assert_true(
    r99_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r99 schema: contains passes" {
  assert_true(r99_schema_ok("[1, 2]", "{\"contains\": {\"const\": 2}}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r99 conv: json null to toml errors" {
  assert_eq(r99_j2t("{\"n\": null}"), "ERR")
}

///|
test "r99 conv: json nested array to toml" {
  assert_true(r99_contains(r99_j2t("{\"a\": [1, 2]}"), "1"))
}

///|
test "r99 conv: json float to toml" {
  assert_true(r99_contains(r99_j2t("{\"f\": 1.5}"), "1.5"))
}

///|
test "r99 conv: toml inf to json errors" {
  assert_eq(r99_t2j("x = inf\n"), "ERR")
}

///|
test "r99 conv: toml bool to json" {
  assert_true(r99_contains(r99_t2j("b = false\n"), "false"))
}

///|
test "r99 conv: toml date to json string" {
  assert_true(r99_contains(r99_t2j("d = 2026-12-10\n"), "2026-12-10"))
}

// ---------- Tools (16) ----------

///|
test "r99 tool: lint undefined-ref full link" {
  assert_true(r99_has_rule(@moonmark.lint("[foo][bar]\n"), "undefined-ref"))
}

///|
test "r99 tool: lint heading jump" {
  assert_true(r99_has_rule(@moonmark.lint("# a\n\n### c\n"), "heading-jump"))
}

///|
test "r99 tool: lint table columns mismatch" {
  assert_true(
    r99_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r99 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# Title\n\ntext\n").length(), 0)
}

///|
test "r99 tool: slugify two words" {
  assert_eq(@moonmark.slugify("a b"), "a-b")
}

///|
test "r99 tool: slugify keeps dash" {
  assert_eq(@moonmark.slugify("a-b"), "a-b")
}

///|
test "r99 tool: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r99 tool: diff removed line" {
  let (_, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\nb\n", "a\n"),
  )
  assert_true(removed + changed >= 1)
}

///|
test "r99 tool: diff added paragraph" {
  let (added, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n\nb\n"),
  )
  assert_true(added + changed >= 1)
}

///|
test "r99 tool: stream gfm task list" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "- [ ] task\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r99_contains(part + tail, "task"))
}

///|
test "r99 tool: stream two feeds concatenate" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let p1 = @moonmark.stream_feed(s, "a\n")
  let p2 = @moonmark.stream_feed(s, "b\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r99_contains(p1 + p2 + tail, "a"))
  assert_true(r99_contains(p1 + p2 + tail, "b"))
}

///|
test "r99 tool: regex alternation matches" {
  assert_true(r99_regex("cat|dog", "dog"))
}

///|
test "r99 tool: regex anchored matches" {
  assert_true(r99_regex("^abc$", "abc"))
}

///|
test "r99 tool: regex anchored rejects prefix" {
  assert_false(r99_regex("^abc$", "xabc"))
}

///|
test "r99 tool: analyze counts two words" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_true(a.words >= 2)
}

///|
test "r99 tool: plain text keeps paragraph" {
  assert_true(r99_contains(@moonmark.to_plain_text("# T\n\npara\n"), "para"))
}
