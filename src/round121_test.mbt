/// Round-121 tests (small round): expand the suite past 10700 by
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
fn r121_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r121_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r121_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r121_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r121_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r121_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r121_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r121_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r121_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r121_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r121_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r121_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r121_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r121_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r121_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r121_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r121 blocks: h2 plain" {
  assert_eq(r121_md("## Hi\n"), "<h2>Hi</h2>\n")
}

///|
test "r121 blocks: h6 plain" {
  assert_eq(r121_md("###### Hi\n"), "<h6>Hi</h6>\n")
}

///|
test "r121 blocks: setext h1 equals" {
  assert_eq(r121_md("Hi\n===\n"), "<h1>Hi</h1>\n")
}

///|
test "r121 blocks: hr dashes alone" {
  assert_eq(r121_md("---\n"), "<hr />\n")
}

///|
test "r121 blocks: hr spaced dashes four" {
  assert_eq(r121_md("- - - -\n"), "<hr />\n")
}

///|
test "r121 blocks: two paragraphs" {
  let out = r121_md("a\n\nb\n")
  assert_true(r121_contains(out, "<p>a</p>"))
  assert_true(r121_contains(out, "<p>b</p>"))
}

///|
test "r121 blocks: blockquote nested" {
  assert_true(r121_contains(r121_md("> a\n>> b\n"), "<blockquote>"))
}

///|
test "r121 blocks: unordered list two items" {
  assert_true(r121_contains(r121_md("- a\n- b\n"), "<ul>"))
}

///|
test "r121 blocks: ordered list two items" {
  assert_true(r121_contains(r121_md("1. a\n2. b\n"), "<ol>"))
}

///|
test "r121 blocks: ordered list start nine" {
  assert_true(r121_contains(r121_md("9. a\n"), "<ol start=\"9\">"))
}

///|
test "r121 blocks: tilde fenced code with info" {
  assert_true(r121_contains(r121_md("~~~js\nx\n~~~\n"), "language-js"))
}

///|
test "r121 blocks: indented code single line" {
  assert_true(r121_contains(r121_md("    code\n"), "<code>code"))
}

///|
test "r121 blocks: html comment block" {
  assert_true(r121_contains(r121_md("<!-- hi -->\n"), "<!-- hi -->"))
}

///|
test "r121 blocks: link definition with title" {
  let out = r121_md("[a]: /u \"t\"\n\n[a]\n")
  assert_true(r121_contains(out, "href=\"/u\""))
  assert_true(r121_contains(out, "title=\"t\""))
}

///|
test "r121 blocks: spaces only doc empty" {
  assert_eq(r121_md("   \n"), "")
}

///|
test "r121 blocks: fenced code empty" {
  assert_true(r121_contains(r121_md("```\n```\n"), "<code>"))
}

///|
test "r121 blocks: blockquote with heading" {
  assert_true(r121_contains(r121_md("> # Hi\n"), "<h1>Hi</h1>"))
}

///|
test "r121 blocks: list item with code span" {
  assert_true(r121_contains(r121_md("- `x`\n"), "<code>x</code>"))
}

///|
test "r121 blocks: setext h2 with trailing spaces" {
  assert_eq(r121_md("Hi   \n---\n"), "<h2>Hi</h2>\n")
}

///|
test "r121 blocks: paragraph then hr" {
  let out = r121_md("a\n\n***\n")
  assert_true(r121_contains(out, "<p>a</p>"))
  assert_true(r121_contains(out, "<hr />"))
}

// ---------- Markdown inline (17) ----------

///|
test "r121 inline: underscore emphasis" {
  assert_eq(r121_md("_a_\n"), "<p><em>a</em></p>\n")
}

///|
test "r121 inline: underscore strong" {
  assert_eq(r121_md("__a__\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r121 inline: emphasis and strong together" {
  let out = r121_md("**a** and *b*\n")
  assert_true(r121_contains(out, "<strong>a</strong>"))
  assert_true(r121_contains(out, "<em>b</em>"))
}

///|
test "r121 inline: code span with space" {
  assert_eq(r121_md("`a b`\n"), "<p><code>a b</code></p>\n")
}

///|
test "r121 inline: link single quote title" {
  assert_true(r121_contains(r121_md("[a](/u 't')\n"), "title=\"t\""))
}

///|
test "r121 inline: image with title" {
  let out = r121_md("![a](/u \"t\")\n")
  assert_true(r121_contains(out, "alt=\"a\""))
  assert_true(r121_contains(out, "title=\"t\""))
}

///|
test "r121 inline: autolink http" {
  assert_true(
    r121_contains(r121_md("<http://example.com>\n"), "http://example.com"),
  )
}

///|
test "r121 inline: autolink dotted email" {
  assert_true(r121_contains(r121_md("<first.last@x.org>\n"), "mailto:"))
}

///|
test "r121 inline: escaped backslash" {
  assert_eq(r121_md("\\\\\n"), "<p>\\</p>\n")
}

///|
test "r121 inline: entity lt" {
  assert_eq(r121_md("&lt;\n"), "<p>&lt;</p>\n")
}

///|
test "r121 inline: entity gt" {
  assert_eq(r121_md("&gt;\n"), "<p>&gt;</p>\n")
}

///|
test "r121 inline: numeric entity A" {
  assert_eq(r121_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r121 inline: backslash hard break" {
  assert_true(r121_contains(r121_md("a\\\nb\n"), "<br />"))
}

///|
test "r121 inline: two paragraphs soft break" {
  assert_eq(r121_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "r121 inline: full reference" {
  assert_true(r121_contains(r121_md("[a][b]\n\n[b]: /u\n"), "href=\"/u\""))
}

///|
test "r121 inline: reference with title" {
  assert_true(r121_contains(r121_md("[a]\n\n[a]: /u \"t\"\n"), "title=\"t\""))
}

///|
test "r121 inline: emphasis inside link" {
  assert_true(r121_contains(r121_md("[*a*](/u)\n"), "<em>a</em>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r121 gfm: table center align" {
  assert_true(
    r121_contains(r121_gfm("| a |\n| :---: |\n| 1 |\n"), "align=\"center\""),
  )
}

///|
test "r121 gfm: table left align" {
  assert_true(
    r121_contains(r121_gfm("| a |\n| :--- |\n| 1 |\n"), "align=\"left\""),
  )
}

///|
test "r121 gfm: table header cell" {
  assert_true(r121_contains(r121_gfm("| a |\n| --- |\n| 1 |\n"), "<th>a</th>"))
}

///|
test "r121 gfm: strikethrough words" {
  assert_true(r121_contains(r121_gfm("~~a b~~\n"), "<del>a b</del>"))
}

///|
test "r121 gfm: task list uppercase X" {
  assert_true(r121_contains(r121_gfm("- [X] done\n"), "checked"))
}

///|
test "r121 gfm: footnote second ref" {
  assert_true(r121_contains(r121_gfm("a[^f] b[^f]\n\n[^f]: note\n"), "#fn-f"))
}

///|
test "r121 gfm: autolink email" {
  assert_true(r121_contains(r121_gfm("a@b.com\n"), "mailto:a@b.com"))
}

///|
test "r121 gfm: superscript ten" {
  assert_true(r121_contains(r121_sup("2^10^\n"), "<sup>10</sup>"))
}

///|
test "r121 gfm: subscript water" {
  assert_true(r121_contains(r121_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r121 gfm: definition list two defs" {
  assert_true(r121_contains(r121_deflist("Term\n: Def1\n: Def2\n"), "<dl>"))
}

///|
test "r121 gfm: math inline equation" {
  assert_true(r121_contains(r121_math("$E=mc^2$\n"), "math"))
}

///|
test "r121 gfm: math display plus" {
  assert_true(r121_contains(r121_math("$$x + y$$\n"), "math"))
}

///|
test "r121 gfm: tagfilter script tag" {
  assert_true(r121_contains(r121_gfm("<script>\n"), "&lt;script>"))
}

///|
test "r121 gfm: table second column cell" {
  assert_true(
    r121_contains(
      r121_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n"),
      "<td>2</td>",
    ),
  )
}

///|
test "r121 gfm: strikethrough code span" {
  assert_true(r121_contains(r121_gfm("~~`a`~~\n"), "<del><code>a</code></del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r121 toml: int64 max" {
  assert_true(r121_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r121 toml: int64 overflow rejected" {
  assert_false(r121_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r121 toml: octal integer" {
  assert_true(r121_toml_ok("a = 0o17\n"))
}

///|
test "r121 toml: binary integer" {
  assert_true(r121_toml_ok("a = 0b101\n"))
}

///|
test "r121 toml: float exponent" {
  assert_true(r121_toml_ok("a = 1e6\n"))
}

///|
test "r121 toml: inf" {
  assert_true(r121_toml_ok("a = inf\n"))
}

///|
test "r121 toml: negative inf" {
  assert_true(r121_toml_ok("a = -inf\n"))
}

///|
test "r121 toml: nan" {
  assert_true(r121_toml_ok("a = nan\n"))
}

///|
test "r121 toml: local datetime" {
  assert_true(r121_toml_ok("a = 1979-05-27 07:32:00\n"))
}

///|
test "r121 toml: local time" {
  assert_true(r121_toml_ok("a = 07:32:00\n"))
}

///|
test "r121 toml: unicode escape in string" {
  assert_true(r121_toml_ok("a = \"a\\u00e9b\"\n"))
}

///|
test "r121 toml: multiline literal string" {
  assert_true(r121_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r121 toml: array of tables" {
  assert_true(r121_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r121 toml: nested table header" {
  assert_true(r121_toml_ok("[a.b]\nx = 1\n"))
}

///|
test "r121 toml: underscore integer grouped" {
  assert_true(r121_toml_ok("a = 1_2_3\n"))
}

///|
test "r121 toml: hex with underscore" {
  assert_true(r121_toml_ok("a = 0xdead_beef\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r121 toml11: escape sequence" {
  assert_true(r121_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "r121 toml11: escape x7a" {
  assert_true(r121_toml11_ok("a = \"\\x7a\"\n"))
}

///|
test "r121 toml11: inline table newline trailing comma" {
  assert_true(r121_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r121 toml11: time fractional seconds" {
  assert_true(r121_toml11_ok("a = 07:32:00.5\n"))
}

///|
test "r121 toml11: inline table comment line" {
  assert_true(r121_toml11_ok("a = { x = 1,\n# comment\ny = 2 }\n"))
}

///|
test "r121 toml11: date only" {
  assert_true(r121_toml11_ok("a = 1979-05-27\n"))
}

///|
test "r121 toml11: unicode escape" {
  assert_true(r121_toml11_ok("a = \"\\u00e9\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r121 json: empty string" {
  assert_true(r121_json_ok("\"\""))
}

///|
test "r121 json: zero" {
  assert_true(r121_json_ok("0"))
}

///|
test "r121 json: negative zero serializes to zero" {
  assert_eq(r121_json_ser("-0"), "0")
}

///|
test "r121 json: exponent serializes expanded" {
  assert_eq(r121_json_ser("1e10"), "10000000000.0")
}

///|
test "r121 json: half" {
  assert_true(r121_json_ok("0.5"))
}

///|
test "r121 json: unicode escape e-acute" {
  assert_eq(r121_json_ser("\"\\u00e9\""), "\"é\"")
}

///|
test "r121 json: object in array" {
  assert_true(r121_json_ok("{\"a\": [1, {\"b\": 2}]}"))
}

///|
test "r121 json: nested arrays" {
  assert_true(r121_json_ok("[1, [2, [3]]]"))
}

///|
test "r121 json: trailing content rejected" {
  assert_false(r121_json_ok("\"a\" \"b\""))
}

///|
test "r121 json: leading comma rejected" {
  assert_false(r121_json_ok("{,}"))
}

///|
test "r121 json: missing value rejected" {
  assert_false(r121_json_ok("{\"a\"}"))
}

///|
test "r121 json: missing comma rejected" {
  assert_false(r121_json_ok("[1 2]"))
}

///|
test "r121 json: two keys serialize sorted" {
  assert_eq(r121_json_ser("{\"a\": 1, \"b\": 2}"), "{\"a\":1,\"b\":2}")
}

///|
test "r121 json: huge integer falls back to float" {
  assert_true(r121_json_ok("123456789012345678901234567890"))
}

// ---------- JSON Schema (11) ----------

///|
test "r121 schema: type integer ok" {
  assert_true(r121_schema_ok("5", "{\"type\": \"integer\"}"))
}

///|
test "r121 schema: type integer fail float" {
  assert_false(r121_schema_ok("5.5", "{\"type\": \"integer\"}"))
}

///|
test "r121 schema: type array ok" {
  assert_true(r121_schema_ok("[1]", "{\"type\": \"array\"}"))
}

///|
test "r121 schema: minItems fail" {
  assert_false(r121_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r121 schema: maxItems ok" {
  assert_true(r121_schema_ok("[1, 2]", "{\"maxItems\": 2}"))
}

///|
test "r121 schema: minProperties fail" {
  assert_false(r121_schema_ok("{}", "{\"minProperties\": 1}"))
}

///|
test "r121 schema: pattern ok" {
  assert_true(r121_schema_ok("\"abc123\"", "{\"pattern\": \"^abc\"}"))
}

///|
test "r121 schema: pattern fail" {
  assert_false(r121_schema_ok("\"xyz\"", "{\"pattern\": \"^abc\"}"))
}

///|
test "r121 schema: oneOf exactly one" {
  assert_true(
    r121_schema_ok("5", "{\"oneOf\": [{\"minimum\": 3}, {\"maximum\": 2}]}"),
  )
}

///|
test "r121 schema: not ok" {
  assert_true(r121_schema_ok("5", "{\"not\": {\"minimum\": 10}}"))
}

///|
test "r121 schema: if then ok" {
  assert_true(
    r121_schema_ok(
      "5", "{\"if\": {\"minimum\": 3}, \"then\": {\"maximum\": 9}}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r121 conv: json array to toml" {
  assert_true(r121_contains(r121_j2t("{\"a\": [1, 2]}"), "a = [1, 2]"))
}

///|
test "r121 conv: json nested object to toml table" {
  assert_true(r121_contains(r121_j2t("{\"a\": {\"b\": 1}}"), "[a]"))
}

///|
test "r121 conv: toml array to json" {
  assert_true(r121_contains(r121_t2j("a = [1, 2]\n"), "\"a\""))
}

///|
test "r121 conv: json float to toml" {
  assert_true(r121_contains(r121_j2t("{\"a\": 1.5}"), "a = 1.5"))
}

///|
test "r121 conv: toml false to json" {
  assert_true(r121_contains(r121_t2j("a = false\n"), "false"))
}

///|
test "r121 conv: json huge exponent to toml inf" {
  assert_true(r121_contains(r121_j2t("{\"a\": 1e400}"), "inf"))
}

// ---------- Tools (16) ----------

///|
test "r121 tools: lint unclosed code fence" {
  assert_true(
    r121_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r121 tools: lint table columns mismatch" {
  assert_true(
    r121_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r121 tools: lint heading jump deep" {
  assert_true(r121_has_rule(@moonmark.lint("# A\n\n#### D\n"), "heading-jump"))
}

///|
test "r121 tools: lint clean table" {
  assert_eq(@moonmark.lint("| a |\n| --- |\n| 1 |\n").length(), 0)
}

///|
test "r121 tools: toc two headings" {
  let toc = @moonmark.table_of_contents("# First\n\n## Second\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[1].anchor, "second")
}

///|
test "r121 tools: slugify three words" {
  assert_eq(@moonmark.slugify("Foo Bar Baz"), "foo-bar-baz")
}

///|
test "r121 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r121 tools: diff new paragraph changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r121 tools: plain text link keeps text" {
  assert_true(r121_contains(@moonmark.to_plain_text("[a](/u)\n"), "a"))
}

///|
test "r121 tools: latex emphasis keeps text" {
  assert_true(r121_contains(@moonmark.to_latex("*a*\n"), "a"))
}

///|
test "r121 tools: regex alternation" {
  assert_true(r121_regex("cat|dog", "dog"))
}

///|
test "r121 tools: regex anchor ok" {
  assert_true(r121_regex("^abc", "abcdef"))
}

///|
test "r121 tools: regex anchor fail" {
  assert_false(r121_regex("^abc", "xabc"))
}

///|
test "r121 tools: stream gfm strikethrough" {
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, "~~a~~\n") + @moonmark.stream_finish(s)
  assert_true(r121_contains(out, "<del>a</del>"))
}

///|
test "r121 tools: analyze three words" {
  assert_eq(@moonmark.analyze_document("word word word\n").words, 3)
}

///|
test "r121 tools: chat render drops script tag" {
  assert_false(
    r121_contains(
      @moonmark.render_chat("<script>alert(1)</script>\n"),
      "<script>",
    ),
  )
}
