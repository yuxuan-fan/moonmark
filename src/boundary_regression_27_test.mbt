/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/chat/page).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 18 — 124 new tests in total.
///

///|
fn boundary_regression_27_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_27_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_27_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_27_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_27_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_27_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_27_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_27_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_27_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_27_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_27_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_27_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_27_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_27_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_27_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_27_has_rule(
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
test "boundary_regression_27 blocks: h1 with closing hashes" {
  assert_eq(boundary_regression_27_md("# Hi #\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_27 blocks: h2 with inline code" {
  assert_eq(
    boundary_regression_27_md("## `code`\n"),
    "<h2><code>code</code></h2>\n",
  )
}

///|
test "boundary_regression_27 blocks: h3 with emphasis" {
  assert_eq(boundary_regression_27_md("### *Hi*\n"), "<h3><em>Hi</em></h3>\n")
}

///|
test "boundary_regression_27 blocks: empty h2" {
  assert_eq(boundary_regression_27_md("##\n"), "<h2></h2>\n")
}

///|
test "boundary_regression_27 blocks: thematic break spaced asterisks" {
  assert_eq(boundary_regression_27_md("* * *\n"), "<hr />\n")
}

///|
test "boundary_regression_27 blocks: tilde fenced code" {
  assert_eq(
    boundary_regression_27_md("~~~\ncode\n~~~\n"),
    "<pre><code>code\n</code></pre>\n",
  )
}

///|
test "boundary_regression_27 blocks: indented code block" {
  assert_eq(
    boundary_regression_27_md("    code\n"),
    "<pre><code>code\n</code></pre>\n",
  )
}

///|
test "boundary_regression_27 blocks: ordered list starting at 3" {
  assert_eq(
    boundary_regression_27_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_27 blocks: unordered list with dashes" {
  assert_eq(
    boundary_regression_27_md("- a\n- b\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_27 blocks: nested unordered list" {
  assert_eq(
    boundary_regression_27_md("- a\n  - b\n"),
    "<ul>\n<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_27 blocks: blockquote two paragraphs" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("> a\n>\n> b\n"),
      "<blockquote>",
    ),
  )
}

///|
test "boundary_regression_27 blocks: blockquote lazy continuation" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("> a\nb\n"),
      "a\nb",
    ),
  )
}

///|
test "boundary_regression_27 blocks: link reference definition consumed" {
  assert_eq(boundary_regression_27_md("[a]: /url\n"), "")
}

///|
test "boundary_regression_27 blocks: html block div passes through" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("<div>\ntext\n</div>\n"),
      "<div>",
    ),
  )
}

///|
test "boundary_regression_27 blocks: fenced code with info string" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("```python\nx\n```\n"),
      "language-python",
    ),
  )
}

///|
test "boundary_regression_27 blocks: two blockquotes" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("> a\n\n> b\n"),
      "</blockquote>\n<blockquote>",
    ),
  )
}

///|
test "boundary_regression_27 blocks: setext h1 multiline" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("Hi\nthere\n===\n"),
      "<h1>",
    ),
  )
}

///|
test "boundary_regression_27 blocks: paragraph with backslash hard break" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("a\\\nb\n"),
      "<br />",
    ),
  )
}

///|
test "boundary_regression_27 blocks: empty document renders empty" {
  assert_eq(boundary_regression_27_md(""), "")
}

///|
test "boundary_regression_27 blocks: only blank lines render empty" {
  assert_eq(boundary_regression_27_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_27 inline: emphasis" {
  assert_eq(boundary_regression_27_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "boundary_regression_27 inline: strong" {
  assert_eq(boundary_regression_27_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "boundary_regression_27 inline: code span" {
  assert_eq(boundary_regression_27_md("`a`\n"), "<p><code>a</code></p>\n")
}

///|
test "boundary_regression_27 inline: double backtick code span" {
  assert_eq(boundary_regression_27_md("``a b``\n"), "<p><code>a b</code></p>\n")
}

///|
test "boundary_regression_27 inline: link" {
  assert_eq(
    boundary_regression_27_md("[a](/u)\n"),
    "<p><a href=\"/u\">a</a></p>\n",
  )
}

///|
test "boundary_regression_27 inline: image" {
  assert_eq(
    boundary_regression_27_md("![a](/u)\n"),
    "<p><img src=\"/u\" alt=\"a\" /></p>\n",
  )
}

///|
test "boundary_regression_27 inline: autolink uri" {
  assert_eq(
    boundary_regression_27_md("<http://x.com>\n"),
    "<p><a href=\"http://x.com\">http://x.com</a></p>\n",
  )
}

///|
test "boundary_regression_27 inline: autolink email is mailto" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("<a@b.com>\n"),
      "mailto:",
    ),
  )
}

///|
test "boundary_regression_27 inline: escaped asterisks stay literal" {
  assert_eq(boundary_regression_27_md("a \\*b\\*\n"), "<p>a *b*</p>\n")
}

///|
test "boundary_regression_27 inline: named entity amp" {
  assert_eq(boundary_regression_27_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "boundary_regression_27 inline: numeric entity decimal" {
  assert_eq(boundary_regression_27_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "boundary_regression_27 inline: hard break two spaces" {
  assert_eq(boundary_regression_27_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_27 inline: soft break keeps newline" {
  assert_eq(boundary_regression_27_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "boundary_regression_27 inline: full reference link" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("[a][b]\n\n[b]: /u\n"),
      "href=\"/u\"",
    ),
  )
}

///|
test "boundary_regression_27 inline: collapsed reference link" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("[a][]\n\n[a]: /u\n"),
      "href=\"/u\"",
    ),
  )
}

///|
test "boundary_regression_27 inline: shortcut reference link" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_md("[a]\n\n[a]: /u\n"),
      "href=\"/u\"",
    ),
  )
}

///|
test "boundary_regression_27 inline: intra-word underscore not emphasis" {
  assert_eq(boundary_regression_27_md("a_b_c\n"), "<p>a_b_c</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_27 gfm: table renders" {
  let html = boundary_regression_27_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(boundary_regression_27_contains(html, "<table>"))
  assert_true(boundary_regression_27_contains(html, "<td>1</td>"))
}

///|
test "boundary_regression_27 gfm: table center alignment" {
  let html = boundary_regression_27_gfm("| a |\n| :-: |\n| 1 |\n")
  assert_true(boundary_regression_27_contains(html, "align=\"center\""))
}

///|
test "boundary_regression_27 gfm: table right alignment" {
  let html = boundary_regression_27_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(boundary_regression_27_contains(html, "align=\"right\""))
}

///|
test "boundary_regression_27 gfm: task list unchecked" {
  let html = boundary_regression_27_gfm("- [ ] a\n")
  assert_true(boundary_regression_27_contains(html, "checkbox"))
  assert_true(boundary_regression_27_contains(html, "disabled"))
}

///|
test "boundary_regression_27 gfm: task list checked" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_gfm("- [x] a\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_27 gfm: task list capital X checked" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_gfm("- [X] a\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_27 gfm: strikethrough" {
  assert_eq(boundary_regression_27_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "boundary_regression_27 gfm: strikethrough with emphasis inside" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_gfm("~~*a*~~\n"),
      "<del>",
    ),
  )
}

///|
test "boundary_regression_27 gfm: footnote renders" {
  let html = boundary_regression_27_gfm("a[^f]\n\n[^f]: note\n")
  assert_true(boundary_regression_27_contains(html, "footnote-ref"))
  assert_true(boundary_regression_27_contains(html, "note"))
}

///|
test "boundary_regression_27 gfm: www autolink" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_gfm("www.example.com\n"),
      "href=",
    ),
  )
}

///|
test "boundary_regression_27 gfm: tagfilter escapes script tag" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_gfm("<script>x</script>\n"),
      "&lt;script",
    ),
  )
}

///|
test "boundary_regression_27 gfm: definition list renders dl" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_deflist("Term\n: Def\n"),
      "<dl>",
    ),
  )
}

///|
test "boundary_regression_27 gfm: superscript" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_sup("x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_27 gfm: subscript" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_27 gfm: math inline span" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_math("$x$\n"),
      "math-inline",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_27 toml: hex integer ok" {
  assert_true(boundary_regression_27_toml_ok("a = 0xFF\n"))
}

///|
test "boundary_regression_27 toml: octal integer ok" {
  assert_true(boundary_regression_27_toml_ok("a = 0o17\n"))
}

///|
test "boundary_regression_27 toml: binary integer ok" {
  assert_true(boundary_regression_27_toml_ok("a = 0b101\n"))
}

///|
test "boundary_regression_27 toml: underscore integer ok" {
  assert_true(boundary_regression_27_toml_ok("a = 1_000\n"))
}

///|
test "boundary_regression_27 toml: float exponent ok" {
  assert_true(boundary_regression_27_toml_ok("a = 1.5e3\n"))
}

///|
test "boundary_regression_27 toml: inf ok" {
  assert_true(boundary_regression_27_toml_ok("a = inf\n"))
}

///|
test "boundary_regression_27 toml: nan ok" {
  assert_true(boundary_regression_27_toml_ok("a = nan\n"))
}

///|
test "boundary_regression_27 toml: boolean false ok" {
  assert_true(boundary_regression_27_toml_ok("a = false\n"))
}

///|
test "boundary_regression_27 toml: local date ok" {
  assert_true(boundary_regression_27_toml_ok("a = 2026-12-10\n"))
}

///|
test "boundary_regression_27 toml: datetime with offset ok" {
  assert_true(boundary_regression_27_toml_ok("a = 2026-12-10T08:30:00+08:00\n"))
}

///|
test "boundary_regression_27 toml: array ok" {
  assert_true(boundary_regression_27_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "boundary_regression_27 toml: inline table ok" {
  assert_true(boundary_regression_27_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "boundary_regression_27 toml: dotted key ok" {
  assert_true(boundary_regression_27_toml_ok("a.b.c = 1\n"))
}

///|
test "boundary_regression_27 toml: multiline basic string ok" {
  assert_true(boundary_regression_27_toml_ok("a = \"\"\"hello\nworld\"\"\"\n"))
}

///|
test "boundary_regression_27 toml: duplicate key rejected" {
  assert_true(!boundary_regression_27_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_27 toml: leading zero integer rejected" {
  assert_true(!boundary_regression_27_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_27 toml11: escape e ok" {
  assert_true(boundary_regression_27_toml11_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_27 toml11: hex escape ok" {
  assert_true(boundary_regression_27_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_27 toml11: multiline inline table ok" {
  assert_true(
    boundary_regression_27_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"),
  )
}

///|
test "boundary_regression_27 toml11: inline table trailing comma ok" {
  assert_true(boundary_regression_27_toml11_ok("a = { x = 1, }\n"))
}

///|
test "boundary_regression_27 toml11: time without seconds ok" {
  assert_true(boundary_regression_27_toml11_ok("a = 07:32\n"))
}

///|
test "boundary_regression_27 toml11: comment inside multiline inline table ok" {
  assert_true(
    boundary_regression_27_toml11_ok("a = {\n  x = 1, # note\n  y = 2,\n}\n"),
  )
}

///|
test "boundary_regression_27 toml11: hex escape rejected in 1.0 parser" {
  assert_true(!boundary_regression_27_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_27 json: null ok" {
  assert_true(boundary_regression_27_json_ok("null"))
}

///|
test "boundary_regression_27 json: booleans ok" {
  assert_true(boundary_regression_27_json_ok("[true, false]"))
}

///|
test "boundary_regression_27 json: empty array and object ok" {
  assert_true(boundary_regression_27_json_ok("{\"a\": [], \"b\": {}}"))
}

///|
test "boundary_regression_27 json: unicode escape ok" {
  assert_true(boundary_regression_27_json_ok("\"\\u4e2d\""))
}

///|
test "boundary_regression_27 json: surrogate pair ok" {
  assert_true(boundary_regression_27_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "boundary_regression_27 json: lone surrogate rejected" {
  assert_true(!boundary_regression_27_json_ok("\"\\uD83D\""))
}

///|
test "boundary_regression_27 json: negative zero serializes to 0" {
  assert_eq(boundary_regression_27_json_ser("-0"), "0")
}

///|
test "boundary_regression_27 json: exponent serializes" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_json_ser("1e2"),
      "100",
    ),
  )
}

///|
test "boundary_regression_27 json: duplicate key last wins" {
  assert_eq(
    boundary_regression_27_json_ser("{\"a\": 1, \"a\": 2}"),
    "{\"a\":2}",
  )
}

///|
test "boundary_regression_27 json: trailing comma rejected" {
  assert_true(!boundary_regression_27_json_ok("[1, 2,]"))
}

///|
test "boundary_regression_27 json: single quotes rejected" {
  assert_true(!boundary_regression_27_json_ok("{'a': 1}"))
}

///|
test "boundary_regression_27 json: leading zero rejected" {
  assert_true(!boundary_regression_27_json_ok("01"))
}

///|
test "boundary_regression_27 json: control char in string rejected" {
  assert_true(!boundary_regression_27_json_ok("\"a\u{1}b\""))
}

///|
test "boundary_regression_27 json: keys sorted in serialization" {
  assert_eq(
    boundary_regression_27_json_ser("{\"b\": 1, \"a\": 2}"),
    "{\"a\":2,\"b\":1}",
  )
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_27 schema: string type ok" {
  assert_true(
    boundary_regression_27_schema_ok("\"hi\"", "{\"type\": \"string\"}"),
  )
}

///|
test "boundary_regression_27 schema: string type rejects number" {
  assert_true(!boundary_regression_27_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "boundary_regression_27 schema: minimum boundary inclusive" {
  assert_true(boundary_regression_27_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "boundary_regression_27 schema: below minimum rejected" {
  assert_true(!boundary_regression_27_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "boundary_regression_27 schema: minLength ok" {
  assert_true(boundary_regression_27_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "boundary_regression_27 schema: minLength rejects short" {
  assert_true(!boundary_regression_27_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "boundary_regression_27 schema: required present ok" {
  assert_true(
    boundary_regression_27_schema_ok(
      "{\"a\": 1}", "{\"type\": \"object\", \"required\": [\"a\"]}",
    ),
  )
}

///|
test "boundary_regression_27 schema: required missing rejected" {
  assert_true(
    !boundary_regression_27_schema_ok(
      "{\"b\": 1}", "{\"type\": \"object\", \"required\": [\"a\"]}",
    ),
  )
}

///|
test "boundary_regression_27 schema: enum member ok" {
  assert_true(
    boundary_regression_27_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_27 schema: enum non-member rejected" {
  assert_true(
    !boundary_regression_27_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_27 schema: const match ok" {
  assert_true(boundary_regression_27_schema_ok("42", "{\"const\": 42}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "boundary_regression_27 conv: json object to toml" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_j2t("{\"a\": 1}"),
      "a = 1",
    ),
  )
}

///|
test "boundary_regression_27 conv: toml to json" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_t2j("a = 1\n"),
      "\"a\"",
    ),
  )
}

///|
test "boundary_regression_27 conv: json null to toml errors" {
  assert_eq(boundary_regression_27_j2t("{\"a\": null}"), "ERR")
}

///|
test "boundary_regression_27 conv: toml datetime becomes json string" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_t2j("a = 2026-12-10\n"),
      "2026-12-10",
    ),
  )
}

///|
test "boundary_regression_27 conv: json nested object to toml" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_j2t("{\"a\": {\"b\": 2}}"),
      "b = 2",
    ),
  )
}

///|
test "boundary_regression_27 conv: toml array to json" {
  assert_true(
    boundary_regression_27_contains(
      boundary_regression_27_t2j("a = [1, 2]\n"),
      "[1,2]",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_27 tools: lint empty link" {
  assert_true(
    boundary_regression_27_has_rule(@moonmark.lint("[t]()\n"), "empty-link"),
  )
}

///|
test "boundary_regression_27 tools: lint heading jump" {
  assert_true(
    boundary_regression_27_has_rule(
      @moonmark.lint("# A\n### B\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_27 tools: lint undefined reference" {
  assert_true(
    boundary_regression_27_has_rule(
      @moonmark.lint("[a][missing]\n"),
      "undefined-ref",
    ),
  )
}

///|
test "boundary_regression_27 tools: lint undefined footnote" {
  assert_true(
    boundary_regression_27_has_rule(
      @moonmark.lint("text[^x]\n"),
      "undefined-footnote",
    ),
  )
}

///|
test "boundary_regression_27 tools: lint unclosed code fence" {
  assert_true(
    boundary_regression_27_has_rule(
      @moonmark.lint("```\ncode\n"),
      "unclosed-code-fence",
    ),
  )
}

///|
test "boundary_regression_27 tools: lint malformed link" {
  assert_true(
    boundary_regression_27_has_rule(@moonmark.lint("[a](\n"), "malformed-link"),
  )
}

///|
test "boundary_regression_27 tools: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "boundary_regression_27 tools: slugify two words" {
  assert_eq(@moonmark.slugify("a b"), "a-b")
}

///|
test "boundary_regression_27 tools: slugify keeps underscore converts space" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "boundary_regression_27 tools: toc has two entries" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
}

///|
test "boundary_regression_27 tools: diff identical docs unchanged" {
  let counts = @moonmark.diff_counts(@moonmark.diff_documents("a\n", "a\n"))
  assert_eq(counts.2, 1)
}

///|
test "boundary_regression_27 tools: plain text export keeps words" {
  assert_true(
    boundary_regression_27_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_27 tools: latex export keeps words" {
  assert_true(
    boundary_regression_27_contains(@moonmark.to_latex("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_27 tools: analyze counts words" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "boundary_regression_27 tools: chat render drops script block" {
  assert_eq(@moonmark.render_chat("<script>alert(1)</script>\n"), "")
}

///|
test "boundary_regression_27 tools: render page contains title" {
  let html = @moonmark.render_page("# Hi\n", "T")
  assert_true(boundary_regression_27_contains(html, "T"))
}

///|
test "boundary_regression_27 tools: regex matches digits" {
  assert_true(boundary_regression_27_regex("\\d+", "abc123"))
}

///|
test "boundary_regression_27 tools: regex no match returns false" {
  assert_true(!boundary_regression_27_regex("^z", "abc"))
}
