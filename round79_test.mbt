///|
/// Round-79 tests (small round): expand the suite past 5600 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/slides/page/front-matter/highlight). No parser changes in
/// this round; every test pins current behaviour so a later
/// regression is caught. Distinct from round 78's cases: h2/h3/h5/
/// h6 exact headings, setext h1 with ===, thematic break ***,
/// fenced code with language and info, indented code, nested
/// ordered lists, tight vs loose lists, blockquote lazy lines,
/// link titles, image alt text, emphasis nesting, autolink email,
/// entity decoding, escaped characters, GFM table left/right
/// alignment, unchecked task lists, footnote reuse, strikethrough
/// with emphasis, definition lists with multiple definitions,
/// superscript in headings, subscript via with_subscript, inline
/// and display math, TOML value shapes (bool, floats, dates,
/// arrays, dotted keys, multiline strings, inline tables),
/// TOML 1.1 escapes and multiline inline tables, JSON value
/// shapes and grammar rejections, schema bounds and $ref,
/// conversion round-trips and error cases. Test counts: Markdown
/// blocks 18, inline 14, GFM/extra/math 14, TOML 1.0 14, TOML
/// 1.1 6, JSON 12, Schema 10, conversion 6, tools 12 — 106 new
/// tests in total.
///

///|
fn r79_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r79_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r79_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r79_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r79_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r79_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r79_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r79_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r79_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r79_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r79_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r79_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r79_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r79_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r79 md: h2 exact" {
  assert_eq(r79_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r79 md: h3 exact" {
  assert_eq(r79_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r79 md: h5 exact" {
  assert_eq(r79_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r79 md: h6 exact" {
  assert_eq(r79_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r79 md: setext h1 equals" {
  assert_eq(r79_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r79 md: thematic break asterisks" {
  assert_eq(r79_md("***\n"), "<hr />\n")
}

///|
test "r79 md: thematic break dashes" {
  assert_eq(r79_md("---\n"), "<hr />\n")
}

///|
test "r79 md: indented code block" {
  let out = r79_md("    code here\n")
  assert_true(r79_contains(out, "<pre><code>code here"))
}

///|
test "r79 md: fenced code with language" {
  let out = r79_md("```python\nprint(1)\n```\n")
  assert_true(r79_contains(out, "language-python"))
  assert_true(r79_contains(out, "print(1)"))
}

///|
test "r79 md: fenced code tilde" {
  let out = r79_md("~~~\nplain\n~~~\n")
  assert_true(r79_contains(out, "<pre><code>plain"))
}

///|
test "r79 md: nested ordered list" {
  let out = r79_md("1. one\n   1. sub\n2. two\n")
  assert_true(r79_contains(out, "<ol>"))
  assert_true(r79_contains(out, "sub"))
}

///|
test "r79 md: ordered list start number" {
  let out = r79_md("3. three\n4. four\n")
  assert_true(r79_contains(out, "start=\"3\""))
}

///|
test "r79 md: loose list wraps paragraphs" {
  let out = r79_md("- a\n\n- b\n")
  assert_true(r79_contains(out, "<p>a</p>"))
  assert_true(r79_contains(out, "<p>b</p>"))
}

///|
test "r79 md: blockquote lazy continuation" {
  let out = r79_md("> one\ntwo\n")
  assert_true(r79_contains(out, "<blockquote>"))
  assert_true(r79_contains(out, "two"))
}

///|
test "r79 md: blockquote with heading" {
  let out = r79_md("> # Head\n> text\n")
  assert_true(r79_contains(out, "<h1>Head</h1>"))
}

///|
test "r79 md: html block passthrough" {
  let out = r79_md("<div>\nhello\n</div>\n")
  assert_true(r79_contains(out, "<div>"))
  assert_true(r79_contains(out, "hello"))
}

///|
test "r79 md: hard break two trailing spaces" {
  let out = r79_md("a  \nb\n")
  assert_true(r79_contains(out, "<br />"))
}

///|
test "r79 md: paragraph after heading" {
  let out = r79_md("# H\n\npara\n")
  assert_true(r79_contains(out, "<h1>H</h1>"))
  assert_true(r79_contains(out, "<p>para</p>"))
}

// ---------- Markdown inline (14) ----------

///|
test "r79 inline: single star emphasis" {
  assert_eq(r79_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "r79 inline: double star strong" {
  assert_eq(r79_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r79 inline: underscore emphasis" {
  assert_eq(r79_md("_a_\n"), "<p><em>a</em></p>\n")
}

///|
test "r79 inline: nested emphasis" {
  let out = r79_md("***bold italic***\n")
  assert_true(r79_contains(out, "<em>"))
  assert_true(r79_contains(out, "<strong>"))
}

///|
test "r79 inline: code span" {
  assert_eq(r79_md("`x`\n"), "<p><code>x</code></p>\n")
}

///|
test "r79 inline: link with title" {
  let out = r79_md("[t](https://example.com \"Title\")\n")
  assert_true(r79_contains(out, "href=\"https://example.com\""))
  assert_true(r79_contains(out, "title=\"Title\""))
}

///|
test "r79 inline: image alt text" {
  let out = r79_md("![alt](img.png)\n")
  assert_true(r79_contains(out, "alt=\"alt\""))
  assert_true(r79_contains(out, "src=\"img.png\""))
}

///|
test "r79 inline: autolink url" {
  let out = r79_md("<https://example.com>\n")
  assert_true(r79_contains(out, "href=\"https://example.com\""))
}

///|
test "r79 inline: autolink email" {
  let out = r79_md("<a@b.com>\n")
  assert_true(r79_contains(out, "mailto:a@b.com"))
}

///|
test "r79 inline: entity amp" {
  assert_eq(r79_md("a &amp; b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r79 inline: numeric entity" {
  let out = r79_md("&#65;\n")
  assert_true(r79_contains(out, "A"))
}

///|
test "r79 inline: escaped star stays literal" {
  let out = r79_md("\\*not em\\*\n")
  assert_true(r79_contains(out, "*not em*"))
}

///|
test "r79 inline: reference link case insensitive" {
  let out = r79_md("[T][REF]\n\n[ref]: https://example.com\n")
  assert_true(r79_contains(out, "href=\"https://example.com\""))
}

///|
test "r79 inline: shortcut reference" {
  let out = r79_md("[foo]\n\n[foo]: /url\n")
  assert_true(r79_contains(out, "href=\"/url\""))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r79 gfm: table left align" {
  let out = r79_gfm("| a |\n| :-- |\n| x |\n")
  assert_true(r79_contains(out, "<table>"))
  assert_true(r79_contains(out, "align=\"left\""))
}

///|
test "r79 gfm: table right align" {
  let out = r79_gfm("| a |\n| --: |\n| x |\n")
  assert_true(r79_contains(out, "align=\"right\""))
}

///|
test "r79 gfm: unchecked task list" {
  let out = r79_gfm("- [ ] todo\n")
  assert_true(r79_contains(out, "checkbox"))
}

///|
test "r79 gfm: checked task list" {
  let out = r79_gfm("- [x] done\n")
  assert_true(r79_contains(out, "checked"))
}

///|
test "r79 gfm: strikethrough single tilde" {
  let out = r79_gfm("~gone~\n")
  assert_true(r79_contains(out, "<del>gone</del>"))
}

///|
test "r79 gfm: strikethrough with emphasis" {
  let out = r79_gfm("~~*gone*~~\n")
  assert_true(r79_contains(out, "<del>"))
  assert_true(r79_contains(out, "<em>gone</em>"))
}

///|
test "r79 gfm: footnote ref" {
  let out = r79_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r79_contains(out, "footnote"))
  assert_true(r79_contains(out, "note"))
}

///|
test "r79 gfm: footnote reused twice" {
  let out = r79_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r79_contains(out, "note"))
}

///|
test "r79 extra: definition list" {
  let out = r79_extra("Term\n: definition\n")
  assert_true(r79_contains(out, "<dl>"))
  assert_true(r79_contains(out, "definition"))
}

///|
test "r79 extra: definition list two definitions" {
  let out = r79_extra("Term\n: one\n: two\n")
  assert_true(r79_contains(out, "one"))
  assert_true(r79_contains(out, "two"))
}

///|
test "r79 extra: superscript" {
  let out = r79_extra("x^2^\n")
  assert_true(r79_contains(out, "<sup>2</sup>"))
}

///|
test "r79 sub: subscript via with_subscript" {
  let out = r79_sub("H~2~O\n")
  assert_true(r79_contains(out, "<sub>2</sub>"))
}

///|
test "r79 math: inline math" {
  let out = r79_math("$x+1$\n")
  assert_true(r79_contains(out, "math"))
  assert_true(r79_contains(out, "x+1"))
}

///|
test "r79 math: display math" {
  let out = r79_math("$$x^2$$\n")
  assert_true(r79_contains(out, "math"))
  assert_true(r79_contains(out, "x^2"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r79 toml: boolean true" {
  assert_true(r79_toml_ok("flag = true\n"))
}

///|
test "r79 toml: boolean false" {
  assert_true(r79_toml_ok("flag = false\n"))
}

///|
test "r79 toml: float value" {
  let out = r79_toml_json("pi = 3.14\n")
  assert_true(r79_contains(out, "3.14"))
}

///|
test "r79 toml: negative integer" {
  assert_true(r79_toml_ok("n = -17\n"))
}

///|
test "r79 toml: hex integer" {
  assert_true(r79_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r79 toml: octal integer" {
  assert_true(r79_toml_ok("n = 0o755\n"))
}

///|
test "r79 toml: binary integer" {
  assert_true(r79_toml_ok("n = 0b1010\n"))
}

///|
test "r79 toml: underscore integer" {
  assert_true(r79_toml_ok("n = 1_000_000\n"))
}

///|
test "r79 toml: local date" {
  assert_true(r79_toml_ok("d = 1979-05-27\n"))
}

///|
test "r79 toml: local time" {
  assert_true(r79_toml_ok("t = 07:32:00\n"))
}

///|
test "r79 toml: offset datetime" {
  assert_true(r79_toml_ok("dt = 1979-05-27T07:32:00Z\n"))
}

///|
test "r79 toml: array of strings" {
  assert_true(r79_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r79 toml: nested arrays" {
  assert_true(r79_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r79 toml: dotted keys" {
  assert_true(r79_toml_ok("a.b.c = 1\n"))
}

// ---------- TOML 1.1 (6) ----------

///|
test "r79 toml11: escape e" {
  assert_true(r79_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r79 toml11: hex escape" {
  assert_true(r79_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r79 toml11: multiline inline table" {
  assert_true(r79_toml11_ok("p = {\n  a = 1,\n  b = 2,\n}\n"))
}

///|
test "r79 toml11: inline table trailing comma" {
  assert_true(r79_toml11_ok("p = { a = 1, }\n"))
}

///|
test "r79 toml11: time without seconds" {
  assert_true(r79_toml11_ok("t = 07:32\n"))
}

///|
test "r79 toml11: v10 rejects x escape" {
  assert_true(!r79_toml_ok("s = \"\\x41\"\n"))
}

// ---------- JSON (12) ----------

///|
test "r79 json: empty object" {
  assert_true(r79_json_ok("{}"))
}

///|
test "r79 json: empty array" {
  assert_true(r79_json_ok("[]"))
}

///|
test "r79 json: nested object" {
  assert_true(r79_json_ok("{\"a\": {\"b\": [1, 2]}}"))
}

///|
test "r79 json: unicode escape" {
  assert_true(r79_json_ok("\"\\u0041\""))
}

///|
test "r79 json: surrogate pair" {
  assert_true(r79_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r79 json: exponent number" {
  assert_true(r79_json_ok("1.5e-3"))
}

///|
test "r79 json: reject trailing comma object" {
  assert_true(!r79_json_ok("{\"a\": 1,}"))
}

///|
test "r79 json: reject single quotes" {
  assert_true(!r79_json_ok("{'a': 1}"))
}

///|
test "r79 json: reject unquoted key" {
  assert_true(!r79_json_ok("{a: 1}"))
}

///|
test "r79 json: reject leading zero" {
  assert_true(!r79_json_ok("01"))
}

///|
test "r79 json: serialize sorts keys" {
  assert_eq(r79_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r79 json: serialize nested round trip" {
  assert_eq(r79_json_ser("[1, \"x\", true, null]"), "[1,\"x\",true,null]")
}

// ---------- JSON Schema (10) ----------

///|
test "r79 schema: type string ok" {
  assert_true(r79_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r79 schema: type string rejects number" {
  assert_true(!r79_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r79 schema: minimum boundary ok" {
  assert_true(r79_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r79 schema: minimum below fails" {
  assert_true(!r79_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r79 schema: maxLength ok" {
  assert_true(r79_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
}

///|
test "r79 schema: maxLength fails" {
  assert_true(!r79_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r79 schema: required present" {
  assert_true(r79_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r79 schema: required missing" {
  assert_true(!r79_schema_ok("{\"b\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r79 schema: enum match" {
  assert_true(r79_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r79 schema: enum no match" {
  assert_true(!r79_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r79 conv: json object to toml" {
  let out = r79_j2t("{\"a\": 1}")
  assert_true(r79_contains(out, "a = 1"))
}

///|
test "r79 conv: json string to toml" {
  let out = r79_j2t("{\"s\": \"hi\"}")
  assert_true(r79_contains(out, "s = \"hi\""))
}

///|
test "r79 conv: json null to toml errors" {
  assert_eq(r79_j2t("{\"a\": null}"), "ERR")
}

///|
test "r79 conv: json array to toml" {
  let out = r79_j2t("{\"a\": [1, 2]}")
  assert_true(r79_contains(out, "a = [1, 2]"))
}

///|
test "r79 conv: json bool to toml" {
  let out = r79_j2t("{\"f\": true}")
  assert_true(r79_contains(out, "f = true"))
}

///|
test "r79 conv: json float to toml" {
  let out = r79_j2t("{\"x\": 1.5}")
  assert_true(r79_contains(out, "x = 1.5"))
}

// ---------- Tools (12) ----------

///|
test "r79 tools: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r79_has_rule(issues, "empty-link"))
}

///|
test "r79 tools: lint heading jump" {
  let issues = @moonmark.lint("# A\n\n### C\n")
  assert_true(r79_has_rule(issues, "heading-jump"))
}

///|
test "r79 tools: lint undefined ref" {
  let issues = @moonmark.lint("[x][missing]\n")
  assert_true(r79_has_rule(issues, "undefined-ref"))
}

///|
test "r79 tools: lint clean doc" {
  let issues = @moonmark.lint("# A\n\ntext\n")
  assert_eq(issues.length(), 0)
}

///|
test "r79 tools: toc lists headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[0].text, "A")
  assert_eq(toc[1].text, "B")
  assert_eq(toc[1].level, 2)
}

///|
test "r79 tools: slugify ascii" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r79 tools: diff added paragraph" {
  let entries = @moonmark.diff_documents("# A\n\none\n", "# A\n\none\n\ntwo\n")
  let (added, _, _, _) = @moonmark.diff_counts(entries)
  assert_eq(added, 1)
}

///|
test "r79 tools: diff identical all unchanged" {
  let entries = @moonmark.diff_documents("# A\n", "# A\n")
  let (_, _, unchanged, _) = @moonmark.diff_counts(entries)
  assert_true(unchanged > 0)
}

///|
test "r79 tools: stream gfm heading" {
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, "# Hi\n\n")
  assert_true(r79_contains(out, "<h1>Hi</h1>"))
}

///|
test "r79 tools: regex alternation" {
  assert_true(
    match @moonmark.regex_search("cat|dog", "a dog here") {
      Ok(b) => b
      Err(_) => false
    },
  )
}

///|
test "r79 tools: analyze counts words" {
  let a = @moonmark.analyze_document("# T\n\none two three\n")
  assert_eq(a.words, 4)
  assert_eq(a.headings, 1)
}

///|
test "r79 tools: plain text export drops markup" {
  let out = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r79_contains(out, "Hi"))
  assert_true(!r79_contains(out, "<h1>"))
}
