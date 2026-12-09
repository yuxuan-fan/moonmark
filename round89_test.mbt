///|
/// Round-89 tests (small round): expand the suite past 6800 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 88 cases: h2/h6, closing-hash headings, setext single
/// line, fenced code with language, nested blockquotes, paren
/// ordered lists, HTML comment/div blocks, inline emphasis and
/// code-span forms, reference link forms, image with title,
/// email autolink, escapes and entities, hard/soft breaks,
/// GFM table right/center align and escaped pipes, task lists,
/// single-tilde strikethrough, footnote reuse, www/https
/// autolinks, superscript/subscript, math, TOML scalar and
/// datetime forms, TOML 1.1 escapes and multiline inline tables,
/// JSON grammar and nesting, schema boundaries, conversion
/// round-trips, tool edge cases.
/// Test counts: Markdown blocks 18, inline 17, GFM/extra/math 15,
/// TOML 1.0 18, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 15 — 121 new tests in total.
///

///|
fn r89_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r89_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r89_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r89_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r89_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r89_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r89_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r89_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r89_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r89_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r89_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r89_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r89_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r89_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r89_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown blocks (18) ----------

///|
test "r89 md: h2 heading" {
  assert_eq(r89_md("## foo\n"), "<h2>foo</h2>\n")
}

///|
test "r89 md: h6 heading" {
  assert_eq(r89_md("###### foo\n"), "<h6>foo</h6>\n")
}

///|
test "r89 md: h1 closing hashes" {
  assert_eq(r89_md("# foo #\n"), "<h1>foo</h1>\n")
}

///|
test "r89 md: setext h1 single line" {
  assert_eq(r89_md("Foo\n===\n"), "<h1>Foo</h1>\n")
}

///|
test "r89 md: setext h2 single line" {
  assert_eq(r89_md("Foo\n---\n"), "<h2>Foo</h2>\n")
}

///|
test "r89 md: thematic break hyphens" {
  assert_eq(r89_md("---\n"), "<hr />\n")
}

///|
test "r89 md: fenced code with language" {
  assert_eq(
    r89_md("```js\nfoo\n```\n"),
    "<pre><code class=\"language-js\">foo\n</code></pre>\n",
  )
}

///|
test "r89 md: indented code single line" {
  assert_eq(r89_md("    foo\n"), "<pre><code>foo\n</code></pre>\n")
}

///|
test "r89 md: blockquote single paragraph" {
  assert_eq(r89_md("> foo\n"), "<blockquote>\n<p>foo</p>\n</blockquote>\n")
}

///|
test "r89 md: nested blockquote" {
  assert_eq(
    r89_md("> > foo\n"),
    "<blockquote>\n<blockquote>\n<p>foo</p>\n</blockquote>\n</blockquote>\n",
  )
}

///|
test "r89 md: ordered list start three" {
  assert_eq(
    r89_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r89 md: ordered list paren markers" {
  assert_eq(r89_md("1) a\n2) b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r89 md: dash list markers" {
  assert_eq(r89_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r89 md: html comment block" {
  assert_eq(r89_md("<!-- hi -->\n"), "<!-- hi -->\n")
}

///|
test "r89 md: html div block passthrough" {
  assert_true(r89_contains(r89_md("<div>\nfoo\n</div>\n"), "<div>"))
}

///|
test "r89 md: two paragraphs" {
  assert_eq(r89_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "r89 md: heading with inline code" {
  assert_eq(r89_md("# `code`\n"), "<h1><code>code</code></h1>\n")
}

///|
test "r89 md: heading with emphasis" {
  assert_eq(r89_md("# *em*\n"), "<h1><em>em</em></h1>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r89 md: emphasis asterisk" {
  assert_eq(r89_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r89 md: strong double asterisk" {
  assert_eq(r89_md("**strong**\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r89 md: emphasis underscore" {
  assert_eq(r89_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r89 md: strong double underscore" {
  assert_eq(r89_md("__strong__\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r89 md: code span single backtick" {
  assert_eq(r89_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r89 md: code span double backtick" {
  assert_eq(r89_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r89 md: inline link" {
  assert_eq(
    r89_md("[text](http://example.com)\n"),
    "<p><a href=\"http://example.com\">text</a></p>\n",
  )
}

///|
test "r89 md: inline link with title" {
  assert_eq(
    r89_md("[text](http://example.com \"title\")\n"),
    "<p><a href=\"http://example.com\" title=\"title\">text</a></p>\n",
  )
}

///|
test "r89 md: full reference link" {
  assert_true(
    r89_contains(
      r89_md("[text][ref]\n\n[ref]: http://example.com\n"),
      "<a href=\"http://example.com\">text</a>",
    ),
  )
}

///|
test "r89 md: collapsed reference link" {
  assert_true(
    r89_contains(r89_md("[ref][]\n\n[ref]: /url\n"), "<a href=\"/url\">ref</a>"),
  )
}

///|
test "r89 md: shortcut reference link" {
  assert_true(
    r89_contains(r89_md("[ref]\n\n[ref]: /url\n"), "<a href=\"/url\">ref</a>"),
  )
}

///|
test "r89 md: image inline" {
  assert_eq(
    r89_md("![alt](http://example.com/img.png)\n"),
    "<p><img src=\"http://example.com/img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r89 md: autolink email" {
  assert_eq(
    r89_md("<foo@example.com>\n"),
    "<p><a href=\"mailto:foo@example.com\">foo@example.com</a></p>\n",
  )
}

///|
test "r89 md: escape asterisk" {
  assert_eq(r89_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

///|
test "r89 md: entity amp" {
  assert_eq(r89_md("a &amp; b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r89 md: hard break backslash" {
  assert_eq(r89_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r89 md: soft break newline" {
  assert_eq(r89_md("a\nb\n"), "<p>a\nb</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r89 gfm: table right align" {
  assert_true(
    r89_contains(r89_gfm("| a |\n| ---: |\n| 1 |\n"), "align=\"right\""),
  )
}

///|
test "r89 gfm: table center align" {
  assert_true(
    r89_contains(r89_gfm("| a |\n| :---: |\n| 1 |\n"), "align=\"center\""),
  )
}

///|
test "r89 gfm: table escaped pipe" {
  assert_true(r89_contains(r89_gfm("| a \\| b |\n| --- |\n| 1 |\n"), "a | b"))
}

///|
test "r89 gfm: task list checked" {
  assert_true(r89_contains(r89_gfm("- [x] done\n"), "checked"))
}

///|
test "r89 gfm: task list unchecked has checkbox" {
  assert_true(r89_contains(r89_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r89 gfm: strikethrough double tilde" {
  assert_eq(r89_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r89 gfm: strikethrough single tilde" {
  assert_true(r89_contains(r89_gfm("~gone~\n"), "<del>gone</del>"))
}

///|
test "r89 gfm: footnote note text present" {
  assert_true(r89_contains(r89_gfm("a[^1]\n\n[^1]: note\n"), "note"))
}

///|
test "r89 gfm: footnote two references" {
  assert_true(r89_contains(r89_gfm("a[^1] b[^1]\n\n[^1]: note\n"), "note"))
}

///|
test "r89 gfm: www autolink" {
  assert_true(
    r89_contains(
      r89_gfm("www.example.com\n"),
      "<a href=\"http://www.example.com\">",
    ),
  )
}

///|
test "r89 gfm: https autolink" {
  assert_true(
    r89_contains(
      r89_gfm("https://example.com\n"),
      "<a href=\"https://example.com\">",
    ),
  )
}

///|
test "r89 gfm: superscript" {
  assert_eq(r89_sup("x^2^\n"), "<p>x<sup>2</sup></p>\n")
}

///|
test "r89 gfm: subscript" {
  assert_eq(r89_sub("H~2~O\n"), "<p>H<sub>2</sub>O</p>\n")
}

///|
test "r89 gfm: inline math keeps content" {
  assert_true(r89_contains(r89_math("$x+1$\n"), "x+1"))
}

///|
test "r89 gfm: display math keeps content" {
  assert_true(r89_contains(r89_math("$$\nx\n$$\n"), "x"))
}

// ---------- TOML 1.0 (18) ----------

///|
test "r89 toml: integer zero" {
  assert_true(r89_toml_ok("a = 0\n"))
}

///|
test "r89 toml: negative integer" {
  assert_true(r89_toml_ok("a = -17\n"))
}

///|
test "r89 toml: int64 max" {
  assert_true(r89_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r89 toml: int64 overflow rejected" {
  assert_false(r89_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r89 toml: float exponent" {
  assert_true(r89_toml_ok("a = 1e6\n"))
}

///|
test "r89 toml: float inf" {
  assert_true(r89_toml_ok("a = inf\n"))
}

///|
test "r89 toml: float negative inf" {
  assert_true(r89_toml_ok("a = -inf\n"))
}

///|
test "r89 toml: float nan" {
  assert_true(r89_toml_ok("a = nan\n"))
}

///|
test "r89 toml: datetime with Z" {
  assert_true(r89_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r89 toml: local datetime space separator" {
  assert_true(r89_toml_ok("a = 1979-05-27 07:32:00\n"))
}

///|
test "r89 toml: multiline literal string" {
  assert_true(r89_toml_ok("a = '''lit'''\n"))
}

///|
test "r89 toml: dotted key" {
  assert_true(r89_toml_ok("a.b.c = 1\n"))
}

///|
test "r89 toml: quoted key" {
  assert_true(r89_toml_ok("\"quoted key\" = 1\n"))
}

///|
test "r89 toml: nested arrays" {
  assert_true(r89_toml_ok("a = [[1,2],[3]]\n"))
}

///|
test "r89 toml: array of tables" {
  assert_true(r89_toml_ok("[[a]]\nx=1\n[[a]]\nx=2\n"))
}

///|
test "r89 toml: leading zero rejected" {
  assert_false(r89_toml_ok("a = 01\n"))
}

///|
test "r89 toml: duplicate key rejected" {
  assert_false(r89_toml_ok("a = 1\na = 2\n"))
}

///|
test "r89 toml: hex lowercase" {
  assert_true(r89_toml_ok("a = 0xdeadbeef\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r89 toml11: escape e" {
  assert_true(r89_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r89 toml11: hex escape gives A" {
  assert_true(r89_contains(r89_toml11_json("a = \"\\x41\"\n"), "A"))
}

///|
test "r89 toml11: multiline inline table" {
  assert_true(r89_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r89 toml11: inline table trailing comma" {
  assert_true(r89_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r89 toml11: inline table comment" {
  assert_true(r89_toml11_ok("a = { x = 1, # comment\n y = 2 }\n"))
}

///|
test "r89 toml11: time without seconds" {
  assert_true(r89_toml11_ok("a = 07:32\n"))
}

///|
test "r89 toml11: unicode escape" {
  assert_true(r89_toml11_ok("a = \"\\u00e9\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r89 json: null serializes" {
  assert_eq(r89_json_ser("null"), "null")
}

///|
test "r89 json: true serializes" {
  assert_eq(r89_json_ser("true"), "true")
}

///|
test "r89 json: empty object" {
  assert_eq(r89_json_ser("{}"), "{}")
}

///|
test "r89 json: empty array" {
  assert_eq(r89_json_ser("[]"), "[]")
}

///|
test "r89 json: nested object array" {
  assert_true(r89_json_ok("{\"a\":{\"b\":[1,2]}}"))
}

///|
test "r89 json: unicode escape gives A" {
  assert_eq(r89_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r89 json: escaped newline in string" {
  assert_true(r89_json_ok("\"a\\nb\""))
}

///|
test "r89 json: small exponent ok" {
  assert_true(r89_json_ok("1.5e-3"))
}

///|
test "r89 json: duplicate key last wins" {
  assert_true(r89_contains(r89_json_ser("{\"a\":1,\"a\":2}"), "\"a\":2"))
}

///|
test "r89 json: trailing comma rejected" {
  assert_false(r89_json_ok("[1,2,]"))
}

///|
test "r89 json: single quotes rejected" {
  assert_false(r89_json_ok("{'a':1}"))
}

///|
test "r89 json: unquoted key rejected" {
  assert_false(r89_json_ok("{a:1}"))
}

///|
test "r89 json: leading zero rejected" {
  assert_false(r89_json_ok("01"))
}

///|
test "r89 json: unterminated string rejected" {
  assert_false(r89_json_ok("\"abc"))
}

// ---------- JSON Schema (11) ----------

///|
test "r89 schema: type string ok" {
  assert_true(r89_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r89 schema: type string fails number" {
  assert_false(r89_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r89 schema: minimum ok" {
  assert_true(r89_schema_ok("5", "{\"minimum\":3}"))
}

///|
test "r89 schema: maximum fails" {
  assert_false(r89_schema_ok("5", "{\"maximum\":4}"))
}

///|
test "r89 schema: minLength ok" {
  assert_true(r89_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "r89 schema: maxLength fails" {
  assert_false(r89_schema_ok("\"abcdef\"", "{\"maxLength\":3}"))
}

///|
test "r89 schema: pattern ok" {
  assert_true(r89_schema_ok("\"abc123\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
}

///|
test "r89 schema: required missing fails" {
  assert_false(r89_schema_ok("{\"a\":1}", "{\"required\":[\"a\",\"b\"]}"))
}

///|
test "r89 schema: enum ok" {
  assert_true(r89_schema_ok("\"red\"", "{\"enum\":[\"red\",\"blue\"]}"))
}

///|
test "r89 schema: const ok" {
  assert_true(r89_schema_ok("42", "{\"const\":42}"))
}

///|
test "r89 schema: additionalProperties false fails" {
  assert_false(
    r89_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r89 convert: json object to toml int" {
  assert_true(r89_contains(r89_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r89 convert: json object to toml string" {
  assert_true(r89_contains(r89_j2t("{\"a\":\"x\"}"), "a = \"x\""))
}

///|
test "r89 convert: json null to toml errors" {
  assert_eq(r89_j2t("null"), "ERR")
}

///|
test "r89 convert: toml int to json" {
  assert_true(r89_contains(r89_toml_json("a = 1\n"), "\"a\""))
}

///|
test "r89 convert: toml date to json keeps date" {
  assert_true(r89_contains(r89_toml_json("a = 1979-05-27\n"), "1979-05-27"))
}

///|
test "r89 convert: json array value to toml" {
  assert_true(r89_contains(r89_j2t("{\"a\":[1,2,3]}"), "a = [1, 2, 3]"))
}

// ---------- Tools (15) ----------

///|
test "r89 tool: lint undefined footnote" {
  assert_true(r89_has_rule(@moonmark.lint("a[^1]\n"), "undefined-footnote"))
}

///|
test "r89 tool: lint report clean doc" {
  assert_true(
    r89_contains(@moonmark.lint_report("# A\n\ntext\n"), "no issues found"),
  )
}

///|
test "r89 tool: toc three headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r89 tool: toc anchor hello world" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc[0].anchor, "hello-world")
}

///|
test "r89 tool: slugify uppercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r89 tool: slugify keeps hyphen" {
  assert_eq(@moonmark.slugify("a-b"), "a-b")
}

///|
test "r89 tool: diff identical counts" {
  let counts = @moonmark.diff_counts(@moonmark.diff_documents("# A\n", "# A\n"))
  assert_eq(counts.0, 0)
  assert_eq(counts.1, 0)
  assert_eq(counts.2, 1)
  assert_eq(counts.3, 0)
}

///|
test "r89 tool: diff changed doc has entries" {
  assert_true(@moonmark.diff_documents("# A\n", "# B\n").length() > 0)
}

///|
test "r89 tool: stream feed plus finish equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let first = @moonmark.stream_feed(s, "# A\n\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(first + rest, r89_md("# A\n\n"))
}

///|
test "r89 tool: stream gfm feed plus finish equals whole" {
  let s = @moonmark.stream_new_gfm()
  let first = @moonmark.stream_feed(s, "a\n\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(first + rest, r89_gfm("a\n\n"))
}

///|
test "r89 tool: regex plus matches" {
  match @moonmark.regex_search("a+", "aaa") {
    Ok(b) => assert_true(b)
    Err(_) => assert_true(false)
  }
}

///|
test "r89 tool: regex no match" {
  match @moonmark.regex_search("z+", "aaa") {
    Ok(b) => assert_false(b)
    Err(_) => assert_true(false)
  }
}

///|
test "r89 tool: regex invalid pattern errors" {
  match @moonmark.regex_search("(", "x") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "r89 tool: analyze words and headings" {
  let a = @moonmark.analyze_document("# A\n\nhello world\n")
  assert_eq(a.words, 3)
  assert_eq(a.headings, 1)
}

///|
test "r89 tool: plain text keeps words" {
  let t = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r89_contains(t, "Hi"))
  assert_true(r89_contains(t, "text"))
}
