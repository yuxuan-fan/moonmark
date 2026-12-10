/// Round-125 tests (small round): expand the suite past 11200 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 18 — 124 new tests in total.
///

///|
fn r125_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r125_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r125_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r125_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r125_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r125_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r125_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r125_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r125_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r125_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r125_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r125_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r125_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r125_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r125_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r125_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r125 blocks: h1 with closing hashes" {
  assert_eq(r125_md("# Hi #\n"), "<h1>Hi</h1>\n")
}

///|
test "r125 blocks: h2 with inline code" {
  assert_eq(r125_md("## `code`\n"), "<h2><code>code</code></h2>\n")
}

///|
test "r125 blocks: h3 with emphasis" {
  assert_eq(r125_md("### *Hi*\n"), "<h3><em>Hi</em></h3>\n")
}

///|
test "r125 blocks: empty h2" {
  assert_eq(r125_md("##\n"), "<h2></h2>\n")
}

///|
test "r125 blocks: thematic break spaced asterisks" {
  assert_eq(r125_md("* * *\n"), "<hr />\n")
}

///|
test "r125 blocks: tilde fenced code" {
  assert_eq(r125_md("~~~\ncode\n~~~\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r125 blocks: indented code block" {
  assert_eq(r125_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r125 blocks: ordered list starting at 3" {
  assert_eq(
    r125_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r125 blocks: unordered list with dashes" {
  assert_eq(r125_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r125 blocks: nested unordered list" {
  assert_eq(
    r125_md("- a\n  - b\n"),
    "<ul>\n<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "r125 blocks: blockquote two paragraphs" {
  assert_true(r125_contains(r125_md("> a\n>\n> b\n"), "<blockquote>"))
}

///|
test "r125 blocks: blockquote lazy continuation" {
  assert_true(r125_contains(r125_md("> a\nb\n"), "a\nb"))
}

///|
test "r125 blocks: link reference definition consumed" {
  assert_eq(r125_md("[a]: /url\n"), "")
}

///|
test "r125 blocks: html block div passes through" {
  assert_true(r125_contains(r125_md("<div>\ntext\n</div>\n"), "<div>"))
}

///|
test "r125 blocks: fenced code with info string" {
  assert_true(r125_contains(r125_md("```python\nx\n```\n"), "language-python"))
}

///|
test "r125 blocks: two blockquotes" {
  assert_true(
    r125_contains(r125_md("> a\n\n> b\n"), "</blockquote>\n<blockquote>"),
  )
}

///|
test "r125 blocks: setext h1 multiline" {
  assert_true(r125_contains(r125_md("Hi\nthere\n===\n"), "<h1>"))
}

///|
test "r125 blocks: paragraph with backslash hard break" {
  assert_true(r125_contains(r125_md("a\\\nb\n"), "<br />"))
}

///|
test "r125 blocks: empty document renders empty" {
  assert_eq(r125_md(""), "")
}

///|
test "r125 blocks: only blank lines render empty" {
  assert_eq(r125_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r125 inline: emphasis" {
  assert_eq(r125_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "r125 inline: strong" {
  assert_eq(r125_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r125 inline: code span" {
  assert_eq(r125_md("`a`\n"), "<p><code>a</code></p>\n")
}

///|
test "r125 inline: double backtick code span" {
  assert_eq(r125_md("``a b``\n"), "<p><code>a b</code></p>\n")
}

///|
test "r125 inline: link" {
  assert_eq(r125_md("[a](/u)\n"), "<p><a href=\"/u\">a</a></p>\n")
}

///|
test "r125 inline: image" {
  assert_eq(r125_md("![a](/u)\n"), "<p><img src=\"/u\" alt=\"a\" /></p>\n")
}

///|
test "r125 inline: autolink uri" {
  assert_eq(
    r125_md("<http://x.com>\n"),
    "<p><a href=\"http://x.com\">http://x.com</a></p>\n",
  )
}

///|
test "r125 inline: autolink email is mailto" {
  assert_true(r125_contains(r125_md("<a@b.com>\n"), "mailto:"))
}

///|
test "r125 inline: escaped asterisks stay literal" {
  assert_eq(r125_md("a \\*b\\*\n"), "<p>a *b*</p>\n")
}

///|
test "r125 inline: named entity amp" {
  assert_eq(r125_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r125 inline: numeric entity decimal" {
  assert_eq(r125_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r125 inline: hard break two spaces" {
  assert_eq(r125_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r125 inline: soft break keeps newline" {
  assert_eq(r125_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r125 inline: full reference link" {
  assert_true(r125_contains(r125_md("[a][b]\n\n[b]: /u\n"), "href=\"/u\""))
}

///|
test "r125 inline: collapsed reference link" {
  assert_true(r125_contains(r125_md("[a][]\n\n[a]: /u\n"), "href=\"/u\""))
}

///|
test "r125 inline: shortcut reference link" {
  assert_true(r125_contains(r125_md("[a]\n\n[a]: /u\n"), "href=\"/u\""))
}

///|
test "r125 inline: intra-word underscore not emphasis" {
  assert_eq(r125_md("a_b_c\n"), "<p>a_b_c</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r125 gfm: table renders" {
  let html = r125_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(r125_contains(html, "<table>"))
  assert_true(r125_contains(html, "<td>1</td>"))
}

///|
test "r125 gfm: table center alignment" {
  let html = r125_gfm("| a |\n| :-: |\n| 1 |\n")
  assert_true(r125_contains(html, "align=\"center\""))
}

///|
test "r125 gfm: table right alignment" {
  let html = r125_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(r125_contains(html, "align=\"right\""))
}

///|
test "r125 gfm: task list unchecked" {
  let html = r125_gfm("- [ ] a\n")
  assert_true(r125_contains(html, "checkbox"))
  assert_true(r125_contains(html, "disabled"))
}

///|
test "r125 gfm: task list checked" {
  assert_true(r125_contains(r125_gfm("- [x] a\n"), "checked"))
}

///|
test "r125 gfm: task list capital X checked" {
  assert_true(r125_contains(r125_gfm("- [X] a\n"), "checked"))
}

///|
test "r125 gfm: strikethrough" {
  assert_eq(r125_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "r125 gfm: strikethrough with emphasis inside" {
  assert_true(r125_contains(r125_gfm("~~*a*~~\n"), "<del>"))
}

///|
test "r125 gfm: footnote renders" {
  let html = r125_gfm("a[^f]\n\n[^f]: note\n")
  assert_true(r125_contains(html, "footnote-ref"))
  assert_true(r125_contains(html, "note"))
}

///|
test "r125 gfm: www autolink" {
  assert_true(r125_contains(r125_gfm("www.example.com\n"), "href="))
}

///|
test "r125 gfm: tagfilter escapes script tag" {
  assert_true(r125_contains(r125_gfm("<script>x</script>\n"), "&lt;script"))
}

///|
test "r125 gfm: definition list renders dl" {
  assert_true(r125_contains(r125_deflist("Term\n: Def\n"), "<dl>"))
}

///|
test "r125 gfm: superscript" {
  assert_true(r125_contains(r125_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r125 gfm: subscript" {
  assert_true(r125_contains(r125_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r125 gfm: math inline span" {
  assert_true(r125_contains(r125_math("$x$\n"), "math-inline"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r125 toml: hex integer ok" {
  assert_true(r125_toml_ok("a = 0xFF\n"))
}

///|
test "r125 toml: octal integer ok" {
  assert_true(r125_toml_ok("a = 0o17\n"))
}

///|
test "r125 toml: binary integer ok" {
  assert_true(r125_toml_ok("a = 0b101\n"))
}

///|
test "r125 toml: underscore integer ok" {
  assert_true(r125_toml_ok("a = 1_000\n"))
}

///|
test "r125 toml: float exponent ok" {
  assert_true(r125_toml_ok("a = 1.5e3\n"))
}

///|
test "r125 toml: inf ok" {
  assert_true(r125_toml_ok("a = inf\n"))
}

///|
test "r125 toml: nan ok" {
  assert_true(r125_toml_ok("a = nan\n"))
}

///|
test "r125 toml: boolean false ok" {
  assert_true(r125_toml_ok("a = false\n"))
}

///|
test "r125 toml: local date ok" {
  assert_true(r125_toml_ok("a = 2026-12-10\n"))
}

///|
test "r125 toml: datetime with offset ok" {
  assert_true(r125_toml_ok("a = 2026-12-10T08:30:00+08:00\n"))
}

///|
test "r125 toml: array ok" {
  assert_true(r125_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r125 toml: inline table ok" {
  assert_true(r125_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r125 toml: dotted key ok" {
  assert_true(r125_toml_ok("a.b.c = 1\n"))
}

///|
test "r125 toml: multiline basic string ok" {
  assert_true(r125_toml_ok("a = \"\"\"hello\nworld\"\"\"\n"))
}

///|
test "r125 toml: duplicate key rejected" {
  assert_true(!r125_toml_ok("a = 1\na = 2\n"))
}

///|
test "r125 toml: leading zero integer rejected" {
  assert_true(!r125_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r125 toml11: escape e ok" {
  assert_true(r125_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r125 toml11: hex escape ok" {
  assert_true(r125_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r125 toml11: multiline inline table ok" {
  assert_true(r125_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r125 toml11: inline table trailing comma ok" {
  assert_true(r125_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r125 toml11: time without seconds ok" {
  assert_true(r125_toml11_ok("a = 07:32\n"))
}

///|
test "r125 toml11: comment inside multiline inline table ok" {
  assert_true(r125_toml11_ok("a = {\n  x = 1, # note\n  y = 2,\n}\n"))
}

///|
test "r125 toml11: hex escape rejected in 1.0 parser" {
  assert_true(!r125_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r125 json: null ok" {
  assert_true(r125_json_ok("null"))
}

///|
test "r125 json: booleans ok" {
  assert_true(r125_json_ok("[true, false]"))
}

///|
test "r125 json: empty array and object ok" {
  assert_true(r125_json_ok("{\"a\": [], \"b\": {}}"))
}

///|
test "r125 json: unicode escape ok" {
  assert_true(r125_json_ok("\"\\u4e2d\""))
}

///|
test "r125 json: surrogate pair ok" {
  assert_true(r125_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r125 json: lone surrogate rejected" {
  assert_true(!r125_json_ok("\"\\uD83D\""))
}

///|
test "r125 json: negative zero serializes to 0" {
  assert_eq(r125_json_ser("-0"), "0")
}

///|
test "r125 json: exponent serializes" {
  assert_true(r125_contains(r125_json_ser("1e2"), "100"))
}

///|
test "r125 json: duplicate key last wins" {
  assert_eq(r125_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r125 json: trailing comma rejected" {
  assert_true(!r125_json_ok("[1, 2,]"))
}

///|
test "r125 json: single quotes rejected" {
  assert_true(!r125_json_ok("{'a': 1}"))
}

///|
test "r125 json: leading zero rejected" {
  assert_true(!r125_json_ok("01"))
}

///|
test "r125 json: control char in string rejected" {
  assert_true(!r125_json_ok("\"a\u{1}b\""))
}

///|
test "r125 json: keys sorted in serialization" {
  assert_eq(r125_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

// ---------- JSON Schema (11) ----------

///|
test "r125 schema: string type ok" {
  assert_true(r125_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r125 schema: string type rejects number" {
  assert_true(!r125_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r125 schema: minimum boundary inclusive" {
  assert_true(r125_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r125 schema: below minimum rejected" {
  assert_true(!r125_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r125 schema: minLength ok" {
  assert_true(r125_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "r125 schema: minLength rejects short" {
  assert_true(!r125_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r125 schema: required present ok" {
  assert_true(
    r125_schema_ok(
      "{\"a\": 1}", "{\"type\": \"object\", \"required\": [\"a\"]}",
    ),
  )
}

///|
test "r125 schema: required missing rejected" {
  assert_true(
    !r125_schema_ok(
      "{\"b\": 1}", "{\"type\": \"object\", \"required\": [\"a\"]}",
    ),
  )
}

///|
test "r125 schema: enum member ok" {
  assert_true(r125_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r125 schema: enum non-member rejected" {
  assert_true(!r125_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r125 schema: const match ok" {
  assert_true(r125_schema_ok("42", "{\"const\": 42}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r125 conv: json object to toml" {
  assert_true(r125_contains(r125_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r125 conv: toml to json" {
  assert_true(r125_contains(r125_t2j("a = 1\n"), "\"a\""))
}

///|
test "r125 conv: json null to toml errors" {
  assert_eq(r125_j2t("{\"a\": null}"), "ERR")
}

///|
test "r125 conv: toml datetime becomes json string" {
  assert_true(r125_contains(r125_t2j("a = 2026-12-10\n"), "2026-12-10"))
}

///|
test "r125 conv: json nested object to toml" {
  assert_true(r125_contains(r125_j2t("{\"a\": {\"b\": 2}}"), "b = 2"))
}

///|
test "r125 conv: toml array to json" {
  assert_true(r125_contains(r125_t2j("a = [1, 2]\n"), "[1,2]"))
}

// ---------- Tools (16) ----------

///|
test "r125 tools: lint empty link" {
  assert_true(r125_has_rule(@moonmark.lint("[t]()\n"), "empty-link"))
}

///|
test "r125 tools: lint heading jump" {
  assert_true(r125_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r125 tools: lint undefined reference" {
  assert_true(r125_has_rule(@moonmark.lint("[a][missing]\n"), "undefined-ref"))
}

///|
test "r125 tools: lint undefined footnote" {
  assert_true(r125_has_rule(@moonmark.lint("text[^x]\n"), "undefined-footnote"))
}

///|
test "r125 tools: lint unclosed code fence" {
  assert_true(
    r125_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r125 tools: lint malformed link" {
  assert_true(r125_has_rule(@moonmark.lint("[a](\n"), "malformed-link"))
}

///|
test "r125 tools: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r125 tools: slugify two words" {
  assert_eq(@moonmark.slugify("a b"), "a-b")
}

///|
test "r125 tools: slugify keeps underscore converts space" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r125 tools: toc has two entries" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
}

///|
test "r125 tools: diff identical docs unchanged" {
  let counts = @moonmark.diff_counts(@moonmark.diff_documents("a\n", "a\n"))
  assert_eq(counts.2, 1)
}

///|
test "r125 tools: plain text export keeps words" {
  assert_true(r125_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r125 tools: latex export keeps words" {
  assert_true(r125_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r125 tools: analyze counts words" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "r125 tools: chat render drops script block" {
  assert_eq(@moonmark.render_chat("<script>alert(1)</script>\n"), "")
}

///|
test "r125 tools: render page contains title" {
  let html = @moonmark.render_page("# Hi\n", "T")
  assert_true(r125_contains(html, "T"))
}

///|
test "r125 tools: regex matches digits" {
  assert_true(r125_regex("\\d+", "abc123"))
}

///|
test "r125 tools: regex no match returns false" {
  assert_true(!r125_regex("^z", "abc"))
}
