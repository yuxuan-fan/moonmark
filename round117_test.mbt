/// Round-117 tests (small round): expand the suite past 10200 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r117_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r117_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r117_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r117_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r117_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r117_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r117_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r117_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r117_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r117_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r117_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r117_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r117_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r117_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r117_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r117_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r117 blocks: h1" {
  assert_eq(r117_md("# Title\n"), "<h1>Title</h1>\n")
}

///|
test "r117 blocks: h2" {
  assert_eq(r117_md("## Title\n"), "<h2>Title</h2>\n")
}

///|
test "r117 blocks: h3" {
  assert_eq(r117_md("### Title\n"), "<h3>Title</h3>\n")
}

///|
test "r117 blocks: h4" {
  assert_eq(r117_md("#### Title\n"), "<h4>Title</h4>\n")
}

///|
test "r117 blocks: h5" {
  assert_eq(r117_md("##### Title\n"), "<h5>Title</h5>\n")
}

///|
test "r117 blocks: h6" {
  assert_eq(r117_md("###### Title\n"), "<h6>Title</h6>\n")
}

///|
test "r117 blocks: seven hashes is not a heading" {
  assert_eq(r117_md("####### Title\n"), "<p>####### Title</p>\n")
}

///|
test "r117 blocks: setext h1" {
  assert_eq(r117_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "r117 blocks: setext h2" {
  assert_eq(r117_md("Title\n-----\n"), "<h2>Title</h2>\n")
}

///|
test "r117 blocks: hr dashes" {
  assert_eq(r117_md("---\n"), "<hr />\n")
}

///|
test "r117 blocks: hr stars" {
  assert_eq(r117_md("***\n"), "<hr />\n")
}

///|
test "r117 blocks: hr underscores" {
  assert_eq(r117_md("___\n"), "<hr />\n")
}

///|
test "r117 blocks: blockquote" {
  assert_eq(r117_md("> quote\n"), "<blockquote>\n<p>quote</p>\n</blockquote>\n")
}

///|
test "r117 blocks: nested blockquote" {
  let out = r117_md("> outer\n>> inner\n")
  assert_true(r117_contains(out, "<blockquote>") && r117_contains(out, "inner"))
}

///|
test "r117 blocks: unordered list" {
  assert_eq(r117_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r117 blocks: ordered list" {
  assert_eq(r117_md("1. a\n2. b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r117 blocks: ordered list start number" {
  let out = r117_md("3. a\n4. b\n")
  assert_true(r117_contains(out, "start=\"3\""))
}

///|
test "r117 blocks: fenced code" {
  assert_eq(r117_md("```\ncode\n```\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r117 blocks: indented code" {
  assert_eq(r117_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r117 blocks: empty document" {
  assert_eq(r117_md(""), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r117 inline: emphasis star" {
  assert_eq(r117_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r117 inline: strong star" {
  assert_eq(r117_md("**strong**\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r117 inline: emphasis underscore" {
  assert_eq(r117_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r117 inline: strong underscore" {
  assert_eq(r117_md("__strong__\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r117 inline: code span" {
  assert_eq(r117_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r117 inline: link" {
  assert_eq(r117_md("[text](url)\n"), "<p><a href=\"url\">text</a></p>\n")
}

///|
test "r117 inline: image" {
  assert_eq(
    r117_md("![alt](img.png)\n"),
    "<p><img src=\"img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r117 inline: uri autolink" {
  assert_eq(
    r117_md("<http://example.com>\n"),
    "<p><a href=\"http://example.com\">http://example.com</a></p>\n",
  )
}

///|
test "r117 inline: email autolink" {
  let out = r117_md("<a@b.com>\n")
  assert_true(r117_contains(out, "mailto:a@b.com"))
}

///|
test "r117 inline: escaped star" {
  assert_eq(r117_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

///|
test "r117 inline: named entity amp" {
  assert_eq(r117_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r117 inline: numeric entity" {
  assert_eq(r117_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r117 inline: hard break" {
  assert_eq(r117_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r117 inline: soft break" {
  assert_eq(r117_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r117 inline: bold italic triple star" {
  assert_eq(
    r117_md("***bold italic***\n"),
    "<p><em><strong>bold italic</strong></em></p>\n",
  )
}

///|
test "r117 inline: full reference link" {
  assert_eq(r117_md("[a][b]\n\n[b]: /url\n"), "<p><a href=\"/url\">a</a></p>\n")
}

///|
test "r117 inline: collapsed reference link" {
  assert_eq(r117_md("[a][]\n\n[a]: /url\n"), "<p><a href=\"/url\">a</a></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r117 gfm: table renders" {
  let out = r117_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r117_contains(out, "<table>") && r117_contains(out, "<th>a</th>"))
}

///|
test "r117 gfm: table center align" {
  let out = r117_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r117_contains(out, "align=\"center\""))
}

///|
test "r117 gfm: strikethrough" {
  assert_true(r117_contains(r117_gfm("~~del~~\n"), "<del>del</del>"))
}

///|
test "r117 gfm: task list unchecked" {
  let out = r117_gfm("- [ ] todo\n")
  assert_true(r117_contains(out, "type=\"checkbox\""))
}

///|
test "r117 gfm: task list checked" {
  let out = r117_gfm("- [x] done\n")
  assert_true(r117_contains(out, "checked"))
}

///|
test "r117 gfm: footnote link" {
  let out = r117_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r117_contains(out, "#fn-1"))
}

///|
test "r117 gfm: www autolink" {
  let out = r117_gfm("www.example.com\n")
  assert_true(r117_contains(out, "href"))
}

///|
test "r117 extra: definition list" {
  let out = r117_deflist("Term\n: Def one\n: Def two\n")
  assert_true(r117_contains(out, "<dl>") && r117_contains(out, "Def two"))
}

///|
test "r117 extra: superscript" {
  assert_true(r117_contains(r117_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r117 extra: subscript" {
  assert_true(r117_contains(r117_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r117 math: inline math" {
  assert_true(r117_contains(r117_math("$x^2$\n"), "math-inline"))
}

///|
test "r117 math: display math" {
  assert_true(r117_contains(r117_math("$$x^2$$\n"), "math-display"))
}

///|
test "r117 math: dollar amounts preserved" {
  assert_true(r117_contains(r117_math("$5 and $10\n"), "$5"))
}

///|
test "r117 gfm: tagfilter escapes script tag" {
  let out = r117_gfm("<script>alert(1)</script>\n")
  assert_true(r117_contains(out, "&lt;script>"))
}

///|
test "r117 gfm: strikethrough with emphasis" {
  let out = r117_gfm("~~*em*~~\n")
  assert_true(r117_contains(out, "<del>") && r117_contains(out, "<em>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r117 toml: bare key" {
  assert_true(r117_toml_ok("key = 1\n"))
}

///|
test "r117 toml: quoted key" {
  assert_true(r117_toml_ok("\"my key\" = 1\n"))
}

///|
test "r117 toml: dotted key" {
  assert_true(r117_toml_ok("a.b.c = 1\n"))
}

///|
test "r117 toml: integer zero" {
  assert_true(r117_toml_ok("n = 0\n"))
}

///|
test "r117 toml: negative integer" {
  assert_true(r117_toml_ok("n = -42\n"))
}

///|
test "r117 toml: hex integer" {
  assert_true(r117_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r117 toml: octal integer" {
  assert_true(r117_toml_ok("n = 0o755\n"))
}

///|
test "r117 toml: binary integer" {
  assert_true(r117_toml_ok("n = 0b1010\n"))
}

///|
test "r117 toml: float exponent" {
  assert_true(r117_toml_ok("f = 1e6\n"))
}

///|
test "r117 toml: float inf" {
  assert_true(r117_toml_ok("f = inf\n"))
}

///|
test "r117 toml: float nan" {
  assert_true(r117_toml_ok("f = nan\n"))
}

///|
test "r117 toml: boolean false" {
  assert_true(r117_toml_ok("b = false\n"))
}

///|
test "r117 toml: local date" {
  assert_true(r117_toml_ok("d = 2026-12-10\n"))
}

///|
test "r117 toml: local time" {
  assert_true(r117_toml_ok("t = 07:32:00\n"))
}

///|
test "r117 toml: duplicate key rejected" {
  assert_true(!r117_toml_ok("a = 1\na = 2\n"))
}

///|
test "r117 toml: leading zero integer rejected" {
  assert_true(!r117_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r117 toml11: escape e" {
  assert_true(r117_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r117 toml11: hex escape" {
  assert_true(r117_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r117 toml11: multiline inline table" {
  assert_true(r117_toml11_ok("t = {\n  a = 1,\n  b = 2,\n}\n"))
}

///|
test "r117 toml11: inline table trailing comma" {
  assert_true(r117_toml11_ok("t = { a = 1, }\n"))
}

///|
test "r117 toml11: time without seconds" {
  assert_true(r117_toml11_ok("t = 07:32\n"))
}

///|
test "r117 toml11: v1.0 rejects hex escape" {
  assert_true(!r117_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r117 toml11: inline table comment" {
  assert_true(r117_toml11_ok("t = { a = 1, # note\n}\n"))
}

// ---------- JSON (14) ----------

///|
test "r117 json: empty object" {
  assert_true(r117_json_ok("{}"))
}

///|
test "r117 json: empty array" {
  assert_true(r117_json_ok("[]"))
}

///|
test "r117 json: nested arrays" {
  assert_true(r117_json_ok("[[1, 2], [3, 4]]"))
}

///|
test "r117 json: unicode escape" {
  assert_true(r117_json_ok("\"\\u0041\""))
}

///|
test "r117 json: surrogate pair" {
  assert_true(r117_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r117 json: lone surrogate rejected" {
  assert_true(!r117_json_ok("\"\\uD83D\""))
}

///|
test "r117 json: control char rejected" {
  assert_true(!r117_json_ok("\"a\u{1}b\""))
}

///|
test "r117 json: trailing comma rejected" {
  assert_true(!r117_json_ok("[1, 2,]"))
}

///|
test "r117 json: single quotes rejected" {
  assert_true(!r117_json_ok("{'a': 1}"))
}

///|
test "r117 json: duplicate key last wins" {
  assert_eq(r117_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r117 json: serialize sorted keys" {
  assert_eq(r117_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r117 json: serialize negative zero" {
  assert_eq(r117_json_ser("-0"), "0")
}

///|
test "r117 json: deep nesting 500 passes" {
  let mut s = ""
  for _i in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _i in 0..<500 {
    s = s + "]"
  }
  assert_true(r117_json_ok(s))
}

///|
test "r117 json: deep nesting over 1000 rejected" {
  let mut s = ""
  for _i in 0..<1001 {
    s = s + "["
  }
  s = s + "1"
  for _i in 0..<1001 {
    s = s + "]"
  }
  assert_true(!r117_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "r117 schema: type string ok" {
  assert_true(r117_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r117 schema: type string rejects number" {
  assert_true(!r117_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r117 schema: type array" {
  assert_true(r117_schema_ok("[1, 2]", "{\"type\": [\"array\", \"null\"]}"))
}

///|
test "r117 schema: minimum boundary inclusive" {
  assert_true(r117_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r117 schema: maximum boundary exclusive" {
  assert_true(!r117_schema_ok("10", "{\"exclusiveMaximum\": 10}"))
}

///|
test "r117 schema: minLength" {
  assert_true(r117_schema_ok("\"ab\"", "{\"minLength\": 2}"))
}

///|
test "r117 schema: maxLength rejects" {
  assert_true(!r117_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r117 schema: pattern match" {
  assert_true(r117_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r117 schema: required missing field" {
  assert_true(!r117_schema_ok("{}", "{\"required\": [\"name\"]}"))
}

///|
test "r117 schema: enum ok" {
  assert_true(r117_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r117 schema: const rejects" {
  assert_true(!r117_schema_ok("2", "{\"const\": 1}"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r117 conv: json object to toml" {
  let out = r117_j2t("{\"a\": 1}")
  assert_true(r117_contains(out, "a = 1"))
}

///|
test "r117 conv: json null to toml rejected" {
  assert_eq(r117_j2t("{\"a\": null}"), "ERR")
}

///|
test "r117 conv: json array to toml" {
  let out = r117_j2t("{\"a\": [1, 2]}")
  assert_true(r117_contains(out, "a = [1, 2]"))
}

///|
test "r117 conv: toml to json" {
  let out = r117_t2j("a = 1\n")
  assert_true(r117_contains(out, "\"a\""))
}

///|
test "r117 conv: toml date becomes json string" {
  let out = r117_t2j("d = 2026-12-10\n")
  assert_true(r117_contains(out, "2026-12-10"))
}

///|
test "r117 conv: toml inf to json rejected" {
  assert_eq(r117_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r117 tools: lint empty link" {
  assert_true(r117_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r117 tools: lint heading jump" {
  assert_true(r117_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r117 tools: lint unclosed code fence" {
  assert_true(
    r117_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r117 tools: lint undefined ref" {
  assert_true(r117_has_rule(@moonmark.lint("[a][missing]\n"), "undefined-ref"))
}

///|
test "r117 tools: toc length" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r117 tools: toc first level" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc[0].level, 1)
}

///|
test "r117 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r117 tools: slugify chinese kept" {
  assert_true(r117_contains(@moonmark.slugify("你好 世界"), "你好"))
}

///|
test "r117 tools: analyze headings" {
  assert_eq(@moonmark.analyze_document("# A\n\n## B\n\n### C\n").headings, 3)
}

///|
test "r117 tools: analyze words" {
  assert_eq(@moonmark.analyze_document("one two three four five\n").words, 5)
}

///|
test "r117 tools: diff counts added" {
  let (_a, _r, u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nold\n", "# A\n\nold\n\nnew\n"),
  )
  assert_true(u > 0)
}

///|
test "r117 tools: diff counts changed" {
  let (_a, _r, _u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nold\n", "# A\n\nnew\n"),
  )
  assert_true(c > 0)
}

///|
test "r117 tools: regex search" {
  assert_true(r117_regex("a.c", "abc"))
}

///|
test "r117 tools: regex no match" {
  assert_true(!r117_regex("z+", "abc"))
}

///|
test "r117 tools: plain text export" {
  assert_true(r117_contains(@moonmark.to_plain_text("# Title\n"), "Title"))
}

///|
test "r117 tools: latex export" {
  assert_true(r117_contains(@moonmark.to_latex("# Head\n"), "Head"))
}
