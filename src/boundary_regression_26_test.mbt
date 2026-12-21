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
fn boundary_regression_26_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_26_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_26_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_26_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_26_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_26_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_26_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_26_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_26_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_26_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_26_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_26_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_26_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_26_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_26_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_26_has_rule(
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
test "boundary_regression_26 blocks: h6 plain" {
  assert_eq(boundary_regression_26_md("###### Hi\n"), "<h6>Hi</h6>\n")
}

///|
test "boundary_regression_26 blocks: h1 closing hashes" {
  assert_eq(boundary_regression_26_md("# Hi #\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_26 blocks: hr dashes" {
  assert_eq(boundary_regression_26_md("---\n"), "<hr />\n")
}

///|
test "boundary_regression_26 blocks: hr spaced asterisks" {
  assert_eq(boundary_regression_26_md("* * *\n"), "<hr />\n")
}

///|
test "boundary_regression_26 blocks: nested blockquote" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("> > a\n"),
      "<blockquote>",
    ),
  )
}

///|
test "boundary_regression_26 blocks: blockquote with heading" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("> # H\n"),
      "<h1>H</h1>",
    ),
  )
}

///|
test "boundary_regression_26 blocks: ordered list start zero" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("0. a\n"),
      "<ol start=\"0\">",
    ),
  )
}

///|
test "boundary_regression_26 blocks: fenced code tilde" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("~~~\nx\n~~~\n"),
      "<code>x",
    ),
  )
}

///|
test "boundary_regression_26 blocks: fenced code js with space" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("``` js\nx\n```\n"),
      "language-js",
    ),
  )
}

///|
test "boundary_regression_26 blocks: div html block with class" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("<div class=\"x\">\ntext\n</div>\n"),
      "<div",
    ),
  )
}

///|
test "boundary_regression_26 blocks: link definition case-insensitive" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("[A]: /u\n\n[a]\n"),
      "/u",
    ),
  )
}

///|
test "boundary_regression_26 blocks: setext h1 equals" {
  assert_eq(boundary_regression_26_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_26 blocks: list two items" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("- a\n- b\n"),
      "<li>b</li>",
    ),
  )
}

///|
test "boundary_regression_26 blocks: nested ordered in unordered" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("- 1. a\n"),
      "<ol>",
    ),
  )
}

///|
test "boundary_regression_26 blocks: blockquote two lines" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("> a\n> b\n"),
      "a\nb",
    ),
  )
}

///|
test "boundary_regression_26 blocks: empty h2" {
  assert_eq(boundary_regression_26_md("##\n"), "<h2></h2>\n")
}

///|
test "boundary_regression_26 blocks: setext h2 trailing spaces" {
  assert_eq(boundary_regression_26_md("Hi  \n---\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_26 blocks: unclosed fence renders code" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("```\nx\n"),
      "<code>x",
    ),
  )
}

///|
test "boundary_regression_26 blocks: paragraph three lines" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("one\ntwo\nthree\n"),
      "one\ntwo\nthree",
    ),
  )
}

///|
test "boundary_regression_26 blocks: fenced code c-plus-plus info" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("```c++\nx\n```\n"),
      "language-c++",
    ),
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_26 inline: intra-word underscore kept" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("a_b_c\n"),
      "a_b_c",
    ),
  )
}

///|
test "boundary_regression_26 inline: strong underscore" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("__a__\n"),
      "<strong>a</strong>",
    ),
  )
}

///|
test "boundary_regression_26 inline: link title single quotes" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("[a](/u 't')\n"),
      "title=\"t\"",
    ),
  )
}

///|
test "boundary_regression_26 inline: image title" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("![a](/u \"t\")\n"),
      "title=\"t\"",
    ),
  )
}

///|
test "boundary_regression_26 inline: autolink https" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("<https://example.com>\n"),
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "boundary_regression_26 inline: autolink ftp" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("<ftp://example.com>\n"),
      "ftp://example.com",
    ),
  )
}

///|
test "boundary_regression_26 inline: escaped backslash" {
  assert_eq(boundary_regression_26_md("\\\\\n"), "<p>\\</p>\n")
}

///|
test "boundary_regression_26 inline: escaped backtick" {
  assert_true(
    boundary_regression_26_contains(boundary_regression_26_md("\\`\n"), "`"),
  )
}

///|
test "boundary_regression_26 inline: entity copy" {
  assert_eq(boundary_regression_26_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "boundary_regression_26 inline: entity lt" {
  assert_eq(boundary_regression_26_md("&lt;\n"), "<p>&lt;</p>\n")
}

///|
test "boundary_regression_26 inline: entity gt" {
  assert_eq(boundary_regression_26_md("&gt;\n"), "<p>&gt;</p>\n")
}

///|
test "boundary_regression_26 inline: decimal entity A" {
  assert_eq(boundary_regression_26_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "boundary_regression_26 inline: hard break backslash" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("a\\\nb\n"),
      "<br />",
    ),
  )
}

///|
test "boundary_regression_26 inline: link reference with title" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("[a]\n\n[a]: /u \"t\"\n"),
      "title=\"t\"",
    ),
  )
}

///|
test "boundary_regression_26 inline: full reference link" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("[a][b]\n\n[b]: /u\n"),
      "href=\"/u\"",
    ),
  )
}

///|
test "boundary_regression_26 inline: emphasis in link text" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("[*a*](/u)\n"),
      "<em>a</em>",
    ),
  )
}

///|
test "boundary_regression_26 inline: double backtick with single" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_md("`` `a` ``\n"),
      "<code>`a`</code>",
    ),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_26 gfm: table left align" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("| a |\n| :--- |\n| 1 |\n"),
      "align=\"left\"",
    ),
  )
}

///|
test "boundary_regression_26 gfm: table center align" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("| a |\n| :---: |\n| 1 |\n"),
      "align=\"center\"",
    ),
  )
}

///|
test "boundary_regression_26 gfm: table no align attribute" {
  assert_false(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("| a |\n| --- |\n| 1 |\n"),
      "align=",
    ),
  )
}

///|
test "boundary_regression_26 gfm: task list checked uppercase X" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("- [X] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_26 gfm: task list in ordered list" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("1. [ ] todo\n"),
      "checkbox",
    ),
  )
}

///|
test "boundary_regression_26 gfm: footnote reused" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("a[^f] b[^f]\n\n[^f]: note\n"),
      "fnref-f-2",
    ),
  )
}

///|
test "boundary_regression_26 gfm: autolink email" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("a@b.com\n"),
      "mailto:a@b.com",
    ),
  )
}

///|
test "boundary_regression_26 gfm: strikethrough with code" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("~~`a`~~\n"),
      "<del><code>a</code></del>",
    ),
  )
}

///|
test "boundary_regression_26 gfm: superscript twice" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_sup("a^2^ + b^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_26 gfm: subscript water" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_26 gfm: definition list two definitions" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_deflist("T\n: D1\n: D2\n"),
      "<dl>",
    ),
  )
}

///|
test "boundary_regression_26 gfm: math inline" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_math("$x^2$\n"),
      "math",
    ),
  )
}

///|
test "boundary_regression_26 gfm: math display multiline" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_math("$$x\ny$$\n"),
      "math",
    ),
  )
}

///|
test "boundary_regression_26 gfm: tagfilter script" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("<script>\n"),
      "&lt;script>",
    ),
  )
}

///|
test "boundary_regression_26 gfm: strikethrough strong" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_gfm("~~**a**~~\n"),
      "<del><strong>a</strong></del>",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_26 toml: int64 max" {
  assert_true(boundary_regression_26_toml_ok("a = 9223372036854775807\n"))
}

///|
test "boundary_regression_26 toml: int64 overflow rejected" {
  assert_false(boundary_regression_26_toml_ok("a = 9223372036854775808\n"))
}

///|
test "boundary_regression_26 toml: float inf" {
  assert_true(boundary_regression_26_toml_ok("a = inf\n"))
}

///|
test "boundary_regression_26 toml: float minus inf" {
  assert_true(boundary_regression_26_toml_ok("a = -inf\n"))
}

///|
test "boundary_regression_26 toml: float nan" {
  assert_true(boundary_regression_26_toml_ok("a = nan\n"))
}

///|
test "boundary_regression_26 toml: float exponent plus" {
  assert_true(boundary_regression_26_toml_ok("a = 1e+10\n"))
}

///|
test "boundary_regression_26 toml: binary zero" {
  assert_true(boundary_regression_26_toml_ok("a = 0b0\n"))
}

///|
test "boundary_regression_26 toml: date only" {
  assert_true(boundary_regression_26_toml_ok("a = 1979-05-27\n"))
}

///|
test "boundary_regression_26 toml: time only" {
  assert_true(boundary_regression_26_toml_ok("a = 07:32:00\n"))
}

///|
test "boundary_regression_26 toml: local datetime" {
  assert_true(boundary_regression_26_toml_ok("a = 1979-05-27T07:32:00\n"))
}

///|
test "boundary_regression_26 toml: dotted quoted key" {
  assert_true(boundary_regression_26_toml_ok("\"a\".\"b\" = 1\n"))
}

///|
test "boundary_regression_26 toml: multiline literal string" {
  assert_true(boundary_regression_26_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "boundary_regression_26 toml: array of tables twice" {
  assert_true(boundary_regression_26_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "boundary_regression_26 toml: super table after subtable" {
  assert_true(boundary_regression_26_toml_ok("[a.b]\n[a]\n"))
}

///|
test "boundary_regression_26 toml: bare key with dash" {
  assert_true(boundary_regression_26_toml_ok("a-b = 1\n"))
}

///|
test "boundary_regression_26 toml: bare key with underscore" {
  assert_true(boundary_regression_26_toml_ok("a_b = 1\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_26 toml11: escape x7e" {
  assert_true(boundary_regression_26_toml11_ok("a = \"\\x7e\"\n"))
}

///|
test "boundary_regression_26 toml11: escape x41 x42" {
  assert_true(boundary_regression_26_toml11_ok("a = \"\\x41\\x42\"\n"))
}

///|
test "boundary_regression_26 toml11: inline table trailing comma" {
  assert_true(boundary_regression_26_toml11_ok("a = {\n x = 1,\n}\n"))
}

///|
test "boundary_regression_26 toml11: inline table comment line" {
  assert_true(boundary_regression_26_toml11_ok("a = {\n x = 1, # c\n}\n"))
}

///|
test "boundary_regression_26 toml11: time no seconds with offset rejected" {
  assert_false(boundary_regression_26_toml11_ok("a = 07:32+08:00\n"))
}

///|
test "boundary_regression_26 toml11: time fractional seconds" {
  assert_true(boundary_regression_26_toml11_ok("a = 07:32:00.5\n"))
}

///|
test "boundary_regression_26 toml11: escape e in string" {
  assert_true(boundary_regression_26_toml11_ok("a = \"\\e[0m\"\n"))
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_26 json: empty object" {
  assert_true(boundary_regression_26_json_ok("{}"))
}

///|
test "boundary_regression_26 json: empty array" {
  assert_true(boundary_regression_26_json_ok("[]"))
}

///|
test "boundary_regression_26 json: nested empty array" {
  assert_true(boundary_regression_26_json_ok("{\"a\": []}"))
}

///|
test "boundary_regression_26 json: zero serializes" {
  assert_eq(boundary_regression_26_json_ser("0"), "0")
}

///|
test "boundary_regression_26 json: minus zero serializes" {
  assert_eq(boundary_regression_26_json_ser("-0"), "0")
}

///|
test "boundary_regression_26 json: exponent serializes" {
  assert_eq(boundary_regression_26_json_ser("1e10"), "10000000000.0")
}

///|
test "boundary_regression_26 json: half serializes" {
  assert_eq(boundary_regression_26_json_ser("0.5"), "0.5")
}

///|
test "boundary_regression_26 json: big integer" {
  assert_true(boundary_regression_26_json_ok("123456789"))
}

///|
test "boundary_regression_26 json: slash escape" {
  assert_true(boundary_regression_26_json_ok("\"a\\/b\""))
}

///|
test "boundary_regression_26 json: backspace escape" {
  assert_true(boundary_regression_26_json_ok("\"\\b\""))
}

///|
test "boundary_regression_26 json: form feed escape" {
  assert_true(boundary_regression_26_json_ok("\"\\f\""))
}

///|
test "boundary_regression_26 json: carriage return escape" {
  assert_true(boundary_regression_26_json_ok("\"\\r\""))
}

///|
test "boundary_regression_26 json: tab escape" {
  assert_true(boundary_regression_26_json_ok("\"\\t\""))
}

///|
test "boundary_regression_26 json: trailing comma rejected" {
  assert_false(boundary_regression_26_json_ok("[1,]"))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_26 schema: type integer ok" {
  assert_true(boundary_regression_26_schema_ok("5", "{\"type\": \"integer\"}"))
}

///|
test "boundary_regression_26 schema: type number accepts int" {
  assert_true(boundary_regression_26_schema_ok("5", "{\"type\": \"number\"}"))
}

///|
test "boundary_regression_26 schema: type array fails object" {
  assert_false(boundary_regression_26_schema_ok("{}", "{\"type\": \"array\"}"))
}

///|
test "boundary_regression_26 schema: minItems ok" {
  assert_true(boundary_regression_26_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "boundary_regression_26 schema: maxItems fail" {
  assert_false(
    boundary_regression_26_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"),
  )
}

///|
test "boundary_regression_26 schema: minProperties ok" {
  assert_true(
    boundary_regression_26_schema_ok("{\"a\": 1}", "{\"minProperties\": 1}"),
  )
}

///|
test "boundary_regression_26 schema: maxProperties fail" {
  assert_false(
    boundary_regression_26_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"maxProperties\": 1}",
    ),
  )
}

///|
test "boundary_regression_26 schema: pattern ok" {
  assert_true(
    boundary_regression_26_schema_ok("\"abc\"", "{\"pattern\": \"^a\"}"),
  )
}

///|
test "boundary_regression_26 schema: pattern fail" {
  assert_false(
    boundary_regression_26_schema_ok("\"xyz\"", "{\"pattern\": \"^a\"}"),
  )
}

///|
test "boundary_regression_26 schema: not ok" {
  assert_true(
    boundary_regression_26_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"),
  )
}

///|
test "boundary_regression_26 schema: oneOf both match fails" {
  assert_false(
    boundary_regression_26_schema_ok(
      "5", "{\"oneOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "boundary_regression_26 conv: json float to toml" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_j2t("{\"a\": 1.5}"),
      "a = 1.5",
    ),
  )
}

///|
test "boundary_regression_26 conv: json array to toml" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_j2t("{\"a\": [1, 2]}"),
      "a = [",
    ),
  )
}

///|
test "boundary_regression_26 conv: json nested object to toml" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_j2t("{\"a\": {\"b\": 1}}"),
      "b = 1",
    ),
  )
}

///|
test "boundary_regression_26 conv: toml float to json" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_t2j("a = 1.5\n"),
      "1.5",
    ),
  )
}

///|
test "boundary_regression_26 conv: toml bool to json" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_t2j("a = true\n"),
      "true",
    ),
  )
}

///|
test "boundary_regression_26 conv: toml array to json compact" {
  assert_true(
    boundary_regression_26_contains(
      boundary_regression_26_t2j("a = [1, 2]\n"),
      "[1,2]",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_26 tools: lint malformed link" {
  assert_true(
    boundary_regression_26_has_rule(@moonmark.lint("[a](\n"), "malformed-link"),
  )
}

///|
test "boundary_regression_26 tools: lint unclosed code fence" {
  assert_true(
    boundary_regression_26_has_rule(
      @moonmark.lint("```\ncode\n"),
      "unclosed-code-fence",
    ),
  )
}

///|
test "boundary_regression_26 tools: lint table columns" {
  assert_true(
    boundary_regression_26_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_26 tools: lint clean doc" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "boundary_regression_26 tools: toc two headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[1].anchor, "b")
}

///|
test "boundary_regression_26 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_26 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b"), "a_b")
}

///|
test "boundary_regression_26 tools: diff added doc mentions new line" {
  let html = @moonmark.diff_html("a\n", "a\nb\n")
  assert_true(boundary_regression_26_contains(html, "b"))
}

///|
test "boundary_regression_26 tools: diff removed doc mentions old line" {
  let html = @moonmark.diff_html("a\nb\n", "a\n")
  assert_true(boundary_regression_26_contains(html, "b"))
}

///|
test "boundary_regression_26 tools: plain text link keeps text" {
  assert_true(
    boundary_regression_26_contains(@moonmark.to_plain_text("[a](/u)\n"), "a"),
  )
}

///|
test "boundary_regression_26 tools: latex heading keeps text" {
  assert_true(
    boundary_regression_26_contains(@moonmark.to_latex("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_26 tools: regex alternation" {
  assert_true(boundary_regression_26_regex("a|b", "xb"))
}

///|
test "boundary_regression_26 tools: regex anchor start" {
  assert_true(boundary_regression_26_regex("^a", "abc"))
}

///|
test "boundary_regression_26 tools: stream three chunks equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Title\n\n") +
    @moonmark.stream_feed(s, "para\n") +
    @moonmark.stream_finish(s)
  assert_eq(out, boundary_regression_26_md("# Title\n\npara\n"))
}

///|
test "boundary_regression_26 tools: analyze two words" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "boundary_regression_26 tools: chat render drops script block" {
  assert_eq(@moonmark.render_chat("<script>alert(1)</script>\n"), "")
}
