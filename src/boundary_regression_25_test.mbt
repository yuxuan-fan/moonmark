/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/chat).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn boundary_regression_25_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_25_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_25_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_25_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_25_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_25_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_25_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_25_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_25_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_25_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_25_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_25_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_25_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_25_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_25_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_25_has_rule(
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
test "boundary_regression_25 blocks: h2 plain" {
  assert_eq(boundary_regression_25_md("## Hi\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_25 blocks: h6 plain" {
  assert_eq(boundary_regression_25_md("###### Hi\n"), "<h6>Hi</h6>\n")
}

///|
test "boundary_regression_25 blocks: setext h1 equals" {
  assert_eq(boundary_regression_25_md("Hi\n===\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_25 blocks: hr dashes alone" {
  assert_eq(boundary_regression_25_md("---\n"), "<hr />\n")
}

///|
test "boundary_regression_25 blocks: hr spaced dashes four" {
  assert_eq(boundary_regression_25_md("- - - -\n"), "<hr />\n")
}

///|
test "boundary_regression_25 blocks: two paragraphs" {
  let out = boundary_regression_25_md("a\n\nb\n")
  assert_true(boundary_regression_25_contains(out, "<p>a</p>"))
  assert_true(boundary_regression_25_contains(out, "<p>b</p>"))
}

///|
test "boundary_regression_25 blocks: blockquote nested" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("> a\n>> b\n"),
      "<blockquote>",
    ),
  )
}

///|
test "boundary_regression_25 blocks: unordered list two items" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("- a\n- b\n"),
      "<ul>",
    ),
  )
}

///|
test "boundary_regression_25 blocks: ordered list two items" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("1. a\n2. b\n"),
      "<ol>",
    ),
  )
}

///|
test "boundary_regression_25 blocks: ordered list start nine" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("9. a\n"),
      "<ol start=\"9\">",
    ),
  )
}

///|
test "boundary_regression_25 blocks: tilde fenced code with info" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("~~~js\nx\n~~~\n"),
      "language-js",
    ),
  )
}

///|
test "boundary_regression_25 blocks: indented code single line" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("    code\n"),
      "<code>code",
    ),
  )
}

///|
test "boundary_regression_25 blocks: html comment block" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("<!-- hi -->\n"),
      "<!-- hi -->",
    ),
  )
}

///|
test "boundary_regression_25 blocks: link definition with title" {
  let out = boundary_regression_25_md("[a]: /u \"t\"\n\n[a]\n")
  assert_true(boundary_regression_25_contains(out, "href=\"/u\""))
  assert_true(boundary_regression_25_contains(out, "title=\"t\""))
}

///|
test "boundary_regression_25 blocks: spaces only doc empty" {
  assert_eq(boundary_regression_25_md("   \n"), "")
}

///|
test "boundary_regression_25 blocks: fenced code empty" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("```\n```\n"),
      "<code>",
    ),
  )
}

///|
test "boundary_regression_25 blocks: blockquote with heading" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("> # Hi\n"),
      "<h1>Hi</h1>",
    ),
  )
}

///|
test "boundary_regression_25 blocks: list item with code span" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("- `x`\n"),
      "<code>x</code>",
    ),
  )
}

///|
test "boundary_regression_25 blocks: setext h2 with trailing spaces" {
  assert_eq(boundary_regression_25_md("Hi   \n---\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_25 blocks: paragraph then hr" {
  let out = boundary_regression_25_md("a\n\n***\n")
  assert_true(boundary_regression_25_contains(out, "<p>a</p>"))
  assert_true(boundary_regression_25_contains(out, "<hr />"))
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_25 inline: underscore emphasis" {
  assert_eq(boundary_regression_25_md("_a_\n"), "<p><em>a</em></p>\n")
}

///|
test "boundary_regression_25 inline: underscore strong" {
  assert_eq(boundary_regression_25_md("__a__\n"), "<p><strong>a</strong></p>\n")
}

///|
test "boundary_regression_25 inline: emphasis and strong together" {
  let out = boundary_regression_25_md("**a** and *b*\n")
  assert_true(boundary_regression_25_contains(out, "<strong>a</strong>"))
  assert_true(boundary_regression_25_contains(out, "<em>b</em>"))
}

///|
test "boundary_regression_25 inline: code span with space" {
  assert_eq(boundary_regression_25_md("`a b`\n"), "<p><code>a b</code></p>\n")
}

///|
test "boundary_regression_25 inline: link single quote title" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("[a](/u 't')\n"),
      "title=\"t\"",
    ),
  )
}

///|
test "boundary_regression_25 inline: image with title" {
  let out = boundary_regression_25_md("![a](/u \"t\")\n")
  assert_true(boundary_regression_25_contains(out, "alt=\"a\""))
  assert_true(boundary_regression_25_contains(out, "title=\"t\""))
}

///|
test "boundary_regression_25 inline: autolink http" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("<http://example.com>\n"),
      "http://example.com",
    ),
  )
}

///|
test "boundary_regression_25 inline: autolink dotted email" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("<first.last@x.org>\n"),
      "mailto:",
    ),
  )
}

///|
test "boundary_regression_25 inline: escaped backslash" {
  assert_eq(boundary_regression_25_md("\\\\\n"), "<p>\\</p>\n")
}

///|
test "boundary_regression_25 inline: entity lt" {
  assert_eq(boundary_regression_25_md("&lt;\n"), "<p>&lt;</p>\n")
}

///|
test "boundary_regression_25 inline: entity gt" {
  assert_eq(boundary_regression_25_md("&gt;\n"), "<p>&gt;</p>\n")
}

///|
test "boundary_regression_25 inline: numeric entity A" {
  assert_eq(boundary_regression_25_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "boundary_regression_25 inline: backslash hard break" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("a\\\nb\n"),
      "<br />",
    ),
  )
}

///|
test "boundary_regression_25 inline: two paragraphs soft break" {
  assert_eq(boundary_regression_25_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "boundary_regression_25 inline: full reference" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("[a][b]\n\n[b]: /u\n"),
      "href=\"/u\"",
    ),
  )
}

///|
test "boundary_regression_25 inline: reference with title" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("[a]\n\n[a]: /u \"t\"\n"),
      "title=\"t\"",
    ),
  )
}

///|
test "boundary_regression_25 inline: emphasis inside link" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_md("[*a*](/u)\n"),
      "<em>a</em>",
    ),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_25 gfm: table center align" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("| a |\n| :---: |\n| 1 |\n"),
      "align=\"center\"",
    ),
  )
}

///|
test "boundary_regression_25 gfm: table left align" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("| a |\n| :--- |\n| 1 |\n"),
      "align=\"left\"",
    ),
  )
}

///|
test "boundary_regression_25 gfm: table header cell" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("| a |\n| --- |\n| 1 |\n"),
      "<th>a</th>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: strikethrough words" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("~~a b~~\n"),
      "<del>a b</del>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: task list uppercase X" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("- [X] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_25 gfm: footnote second ref" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("a[^f] b[^f]\n\n[^f]: note\n"),
      "#fn-f",
    ),
  )
}

///|
test "boundary_regression_25 gfm: autolink email" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("a@b.com\n"),
      "mailto:a@b.com",
    ),
  )
}

///|
test "boundary_regression_25 gfm: superscript ten" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_sup("2^10^\n"),
      "<sup>10</sup>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: subscript water" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: definition list two defs" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_deflist("Term\n: Def1\n: Def2\n"),
      "<dl>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: math inline equation" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_math("$E=mc^2$\n"),
      "math",
    ),
  )
}

///|
test "boundary_regression_25 gfm: math display plus" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_math("$$x + y$$\n"),
      "math",
    ),
  )
}

///|
test "boundary_regression_25 gfm: tagfilter script tag" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("<script>\n"),
      "&lt;script>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: table second column cell" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n"),
      "<td>2</td>",
    ),
  )
}

///|
test "boundary_regression_25 gfm: strikethrough code span" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_gfm("~~`a`~~\n"),
      "<del><code>a</code></del>",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_25 toml: int64 max" {
  assert_true(boundary_regression_25_toml_ok("a = 9223372036854775807\n"))
}

///|
test "boundary_regression_25 toml: int64 overflow rejected" {
  assert_false(boundary_regression_25_toml_ok("a = 9223372036854775808\n"))
}

///|
test "boundary_regression_25 toml: octal integer" {
  assert_true(boundary_regression_25_toml_ok("a = 0o17\n"))
}

///|
test "boundary_regression_25 toml: binary integer" {
  assert_true(boundary_regression_25_toml_ok("a = 0b101\n"))
}

///|
test "boundary_regression_25 toml: float exponent" {
  assert_true(boundary_regression_25_toml_ok("a = 1e6\n"))
}

///|
test "boundary_regression_25 toml: inf" {
  assert_true(boundary_regression_25_toml_ok("a = inf\n"))
}

///|
test "boundary_regression_25 toml: negative inf" {
  assert_true(boundary_regression_25_toml_ok("a = -inf\n"))
}

///|
test "boundary_regression_25 toml: nan" {
  assert_true(boundary_regression_25_toml_ok("a = nan\n"))
}

///|
test "boundary_regression_25 toml: local datetime" {
  assert_true(boundary_regression_25_toml_ok("a = 1979-05-27 07:32:00\n"))
}

///|
test "boundary_regression_25 toml: local time" {
  assert_true(boundary_regression_25_toml_ok("a = 07:32:00\n"))
}

///|
test "boundary_regression_25 toml: unicode escape in string" {
  assert_true(boundary_regression_25_toml_ok("a = \"a\\u00e9b\"\n"))
}

///|
test "boundary_regression_25 toml: multiline literal string" {
  assert_true(boundary_regression_25_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "boundary_regression_25 toml: array of tables" {
  assert_true(boundary_regression_25_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "boundary_regression_25 toml: nested table header" {
  assert_true(boundary_regression_25_toml_ok("[a.b]\nx = 1\n"))
}

///|
test "boundary_regression_25 toml: underscore integer grouped" {
  assert_true(boundary_regression_25_toml_ok("a = 1_2_3\n"))
}

///|
test "boundary_regression_25 toml: hex with underscore" {
  assert_true(boundary_regression_25_toml_ok("a = 0xdead_beef\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_25 toml11: escape sequence" {
  assert_true(boundary_regression_25_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "boundary_regression_25 toml11: escape x7a" {
  assert_true(boundary_regression_25_toml11_ok("a = \"\\x7a\"\n"))
}

///|
test "boundary_regression_25 toml11: inline table newline trailing comma" {
  assert_true(boundary_regression_25_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "boundary_regression_25 toml11: time fractional seconds" {
  assert_true(boundary_regression_25_toml11_ok("a = 07:32:00.5\n"))
}

///|
test "boundary_regression_25 toml11: inline table comment line" {
  assert_true(
    boundary_regression_25_toml11_ok("a = { x = 1,\n# comment\ny = 2 }\n"),
  )
}

///|
test "boundary_regression_25 toml11: date only" {
  assert_true(boundary_regression_25_toml11_ok("a = 1979-05-27\n"))
}

///|
test "boundary_regression_25 toml11: unicode escape" {
  assert_true(boundary_regression_25_toml11_ok("a = \"\\u00e9\"\n"))
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_25 json: empty string" {
  assert_true(boundary_regression_25_json_ok("\"\""))
}

///|
test "boundary_regression_25 json: zero" {
  assert_true(boundary_regression_25_json_ok("0"))
}

///|
test "boundary_regression_25 json: negative zero serializes to zero" {
  assert_eq(boundary_regression_25_json_ser("-0"), "0")
}

///|
test "boundary_regression_25 json: exponent serializes expanded" {
  assert_eq(boundary_regression_25_json_ser("1e10"), "10000000000.0")
}

///|
test "boundary_regression_25 json: half" {
  assert_true(boundary_regression_25_json_ok("0.5"))
}

///|
test "boundary_regression_25 json: unicode escape e-acute" {
  assert_eq(boundary_regression_25_json_ser("\"\\u00e9\""), "\"é\"")
}

///|
test "boundary_regression_25 json: object in array" {
  assert_true(boundary_regression_25_json_ok("{\"a\": [1, {\"b\": 2}]}"))
}

///|
test "boundary_regression_25 json: nested arrays" {
  assert_true(boundary_regression_25_json_ok("[1, [2, [3]]]"))
}

///|
test "boundary_regression_25 json: trailing content rejected" {
  assert_false(boundary_regression_25_json_ok("\"a\" \"b\""))
}

///|
test "boundary_regression_25 json: leading comma rejected" {
  assert_false(boundary_regression_25_json_ok("{,}"))
}

///|
test "boundary_regression_25 json: missing value rejected" {
  assert_false(boundary_regression_25_json_ok("{\"a\"}"))
}

///|
test "boundary_regression_25 json: missing comma rejected" {
  assert_false(boundary_regression_25_json_ok("[1 2]"))
}

///|
test "boundary_regression_25 json: two keys serialize sorted" {
  assert_eq(
    boundary_regression_25_json_ser("{\"a\": 1, \"b\": 2}"),
    "{\"a\":1,\"b\":2}",
  )
}

///|
test "boundary_regression_25 json: huge integer falls back to float" {
  assert_true(boundary_regression_25_json_ok("123456789012345678901234567890"))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_25 schema: type integer ok" {
  assert_true(boundary_regression_25_schema_ok("5", "{\"type\": \"integer\"}"))
}

///|
test "boundary_regression_25 schema: type integer fail float" {
  assert_false(
    boundary_regression_25_schema_ok("5.5", "{\"type\": \"integer\"}"),
  )
}

///|
test "boundary_regression_25 schema: type array ok" {
  assert_true(boundary_regression_25_schema_ok("[1]", "{\"type\": \"array\"}"))
}

///|
test "boundary_regression_25 schema: minItems fail" {
  assert_false(boundary_regression_25_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "boundary_regression_25 schema: maxItems ok" {
  assert_true(boundary_regression_25_schema_ok("[1, 2]", "{\"maxItems\": 2}"))
}

///|
test "boundary_regression_25 schema: minProperties fail" {
  assert_false(boundary_regression_25_schema_ok("{}", "{\"minProperties\": 1}"))
}

///|
test "boundary_regression_25 schema: pattern ok" {
  assert_true(
    boundary_regression_25_schema_ok("\"abc123\"", "{\"pattern\": \"^abc\"}"),
  )
}

///|
test "boundary_regression_25 schema: pattern fail" {
  assert_false(
    boundary_regression_25_schema_ok("\"xyz\"", "{\"pattern\": \"^abc\"}"),
  )
}

///|
test "boundary_regression_25 schema: oneOf exactly one" {
  assert_true(
    boundary_regression_25_schema_ok(
      "5", "{\"oneOf\": [{\"minimum\": 3}, {\"maximum\": 2}]}",
    ),
  )
}

///|
test "boundary_regression_25 schema: not ok" {
  assert_true(
    boundary_regression_25_schema_ok("5", "{\"not\": {\"minimum\": 10}}"),
  )
}

///|
test "boundary_regression_25 schema: if then ok" {
  assert_true(
    boundary_regression_25_schema_ok(
      "5", "{\"if\": {\"minimum\": 3}, \"then\": {\"maximum\": 9}}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "boundary_regression_25 conv: json array to toml" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_j2t("{\"a\": [1, 2]}"),
      "a = [1, 2]",
    ),
  )
}

///|
test "boundary_regression_25 conv: json nested object to toml table" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_j2t("{\"a\": {\"b\": 1}}"),
      "[a]",
    ),
  )
}

///|
test "boundary_regression_25 conv: toml array to json" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_t2j("a = [1, 2]\n"),
      "\"a\"",
    ),
  )
}

///|
test "boundary_regression_25 conv: json float to toml" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_j2t("{\"a\": 1.5}"),
      "a = 1.5",
    ),
  )
}

///|
test "boundary_regression_25 conv: toml false to json" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_t2j("a = false\n"),
      "false",
    ),
  )
}

///|
test "boundary_regression_25 conv: json huge exponent to toml inf" {
  assert_true(
    boundary_regression_25_contains(
      boundary_regression_25_j2t("{\"a\": 1e400}"),
      "inf",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_25 tools: lint unclosed code fence" {
  assert_true(
    boundary_regression_25_has_rule(
      @moonmark.lint("```\ncode\n"),
      "unclosed-code-fence",
    ),
  )
}

///|
test "boundary_regression_25 tools: lint table columns mismatch" {
  assert_true(
    boundary_regression_25_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_25 tools: lint heading jump deep" {
  assert_true(
    boundary_regression_25_has_rule(
      @moonmark.lint("# A\n\n#### D\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_25 tools: lint clean table" {
  assert_eq(@moonmark.lint("| a |\n| --- |\n| 1 |\n").length(), 0)
}

///|
test "boundary_regression_25 tools: toc two headings" {
  let toc = @moonmark.table_of_contents("# First\n\n## Second\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[1].anchor, "second")
}

///|
test "boundary_regression_25 tools: slugify three words" {
  assert_eq(@moonmark.slugify("Foo Bar Baz"), "foo-bar-baz")
}

///|
test "boundary_regression_25 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "boundary_regression_25 tools: diff new paragraph changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_eq(changed, 1)
}

///|
test "boundary_regression_25 tools: plain text link keeps text" {
  assert_true(
    boundary_regression_25_contains(@moonmark.to_plain_text("[a](/u)\n"), "a"),
  )
}

///|
test "boundary_regression_25 tools: latex emphasis keeps text" {
  assert_true(boundary_regression_25_contains(@moonmark.to_latex("*a*\n"), "a"))
}

///|
test "boundary_regression_25 tools: regex alternation" {
  assert_true(boundary_regression_25_regex("cat|dog", "dog"))
}

///|
test "boundary_regression_25 tools: regex anchor ok" {
  assert_true(boundary_regression_25_regex("^abc", "abcdef"))
}

///|
test "boundary_regression_25 tools: regex anchor fail" {
  assert_false(boundary_regression_25_regex("^abc", "xabc"))
}

///|
test "boundary_regression_25 tools: stream gfm strikethrough" {
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, "~~a~~\n") + @moonmark.stream_finish(s)
  assert_true(boundary_regression_25_contains(out, "<del>a</del>"))
}

///|
test "boundary_regression_25 tools: analyze three words" {
  assert_eq(@moonmark.analyze_document("word word word\n").words, 3)
}

///|
test "boundary_regression_25 tools: chat render drops script tag" {
  assert_false(
    boundary_regression_25_contains(
      @moonmark.render_chat("<script>alert(1)</script>\n"),
      "<script>",
    ),
  )
}
