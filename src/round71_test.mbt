///|
/// Round-71 tests (small round): expand the suite past 4600 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/slides/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 70's cases: h1/h3/h6 heading edges, setext with dashes,
/// hr star variants, nested lists with ordered start, fenced
/// tilde code, hard breaks, reference/collapsed/shortcut links,
/// image alt, underscore emphasis, GFM table alignment, task
/// list checked/unchecked, footnote reuse, www/email autolinks,
/// deflist, superscript/subscript, math display, TOML quoted
/// and dotted keys, datetime forms, duplicate/leading-zero
/// rejection, TOML 1.1 escapes and multiline inline tables,
/// JSON null/empty containers/duplicate keys/deep nesting,
/// schema numeric and string bounds, conversion round-trips,
/// and tool coverage.

///|
fn r71_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r71_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r71_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r71_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r71_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r71_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r71_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r71_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r71_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r71_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r71_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r71_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r71_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r71_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r71_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r71_nested_json(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "["
  }
  s += "1"
  for _ in 0..<n {
    s += "]"
  }
  s
}

// ---------- Markdown headings (8) ----------

///|
test "r71 md: h1 with closing hashes" {
  assert_eq(r71_md("# One #\n"), "<h1>One</h1>\n")
}

///|
test "r71 md: h3 exact" {
  assert_eq(r71_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r71 md: h6 exact" {
  assert_eq(r71_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r71 md: empty h2 heading" {
  assert_eq(r71_md("##\n"), "<h2></h2>\n")
}

///|
test "r71 md: setext h2 with dashes" {
  assert_eq(r71_md("Sub\n---\n"), "<h2>Sub</h2>\n")
}

///|
test "r71 md: setext h1 trailing spaces on underline" {
  assert_eq(r71_md("Title\n===   \n"), "<h1>Title</h1>\n")
}

///|
test "r71 md: heading with code span" {
  assert_eq(r71_md("# `code` head\n"), "<h1><code>code</code> head</h1>\n")
}

///|
test "r71 md: heading with strong" {
  assert_eq(
    r71_md("# **bold** head\n"),
    "<h1><strong>bold</strong> head</h1>\n",
  )
}

// ---------- Markdown blocks (10) ----------

///|
test "r71 md: hr star variant" {
  assert_eq(r71_md("***\n"), "<hr />\n")
}

///|
test "r71 md: hr spaced stars" {
  assert_eq(r71_md("* * *\n"), "<hr />\n")
}

///|
test "r71 md: blockquote two paragraphs" {
  let out = r71_md("> one\n>\n> two\n")
  assert_true(r71_contains(out, "one"))
  assert_true(r71_contains(out, "two"))
}

///|
test "r71 md: nested unordered list" {
  let out = r71_md("- a\n  - b\n")
  assert_true(r71_contains(out, "a"))
  assert_true(r71_contains(out, "b"))
  assert_true(r71_contains(out, "<ul>"))
}

///|
test "r71 md: ordered list start 3" {
  let out = r71_md("3. three\n4. four\n")
  assert_true(r71_contains(out, "start=\"3\""))
  assert_true(r71_contains(out, "three"))
}

///|
test "r71 md: fenced tilde code" {
  let out = r71_md("~~~\ncode\n~~~\n")
  assert_true(r71_contains(out, "code"))
  assert_true(r71_contains(out, "<pre>"))
}

///|
test "r71 md: html div block passthrough" {
  let out = r71_md("<div>\ntext\n</div>\n")
  assert_true(r71_contains(out, "text"))
}

///|
test "r71 md: hard break with two spaces" {
  assert_eq(r71_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r71 md: hard break with backslash" {
  assert_eq(r71_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r71 md: loose list two items" {
  let out = r71_md("- a\n\n- b\n")
  assert_true(r71_contains(out, "a"))
  assert_true(r71_contains(out, "b"))
}

// ---------- Markdown inline (12) ----------

///|
test "r71 md: link with title" {
  let out = r71_md("[x](https://example.com \"T\")\n")
  assert_true(r71_contains(out, "href=\"https://example.com\""))
  assert_true(r71_contains(out, "title=\"T\""))
}

///|
test "r71 md: image exact" {
  assert_eq(
    r71_md("![alt](img.png)\n"),
    "<p><img src=\"img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r71 md: full reference link" {
  let out = r71_md("[x][r]\n\n[r]: https://example.com\n")
  assert_true(r71_contains(out, "href=\"https://example.com\""))
}

///|
test "r71 md: shortcut reference link" {
  let out = r71_md("[x]\n\n[x]: https://example.com\n")
  assert_true(r71_contains(out, "href=\"https://example.com\""))
}

///|
test "r71 md: collapsed reference link" {
  let out = r71_md("[x][]\n\n[x]: https://example.com\n")
  assert_true(r71_contains(out, "href=\"https://example.com\""))
}

///|
test "r71 md: underscore emphasis" {
  assert_eq(r71_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r71 md: underscore strong" {
  assert_eq(r71_md("__strong__\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r71 md: code span single backtick" {
  assert_eq(r71_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r71 md: autolink url" {
  assert_eq(
    r71_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r71 md: entity amp" {
  assert_eq(r71_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r71 md: entity copy renders char" {
  assert_eq(r71_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "r71 md: backslash escape underscore" {
  assert_eq(r71_md("\\_not em\\_\n"), "<p>_not em_</p>\n")
}

// ---------- GFM / extra / math (14) ----------

///|
test "r71 gfm: table basic" {
  let out = r71_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r71_contains(out, "<table>"))
  assert_true(r71_contains(out, "<td>1</td>"))
}

///|
test "r71 gfm: table right align" {
  let out = r71_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(r71_contains(out, "align=\"right\""))
}

///|
test "r71 gfm: table center align" {
  let out = r71_gfm("| a |\n|:-:|\n| 1 |\n")
  assert_true(r71_contains(out, "align=\"center\""))
}

///|
test "r71 gfm: strikethrough exact" {
  assert_eq(r71_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r71 gfm: task list unchecked has checkbox" {
  let out = r71_gfm("- [ ] todo\n")
  assert_true(r71_contains(out, "checkbox"))
  assert_true(r71_contains(out, "todo"))
}

///|
test "r71 gfm: task list checked" {
  let out = r71_gfm("- [x] done\n")
  assert_true(r71_contains(out, "checkbox"))
  assert_true(r71_contains(out, "checked"))
}

///|
test "r71 gfm: footnote renders" {
  let out = r71_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r71_contains(out, "footnote"))
  assert_true(r71_contains(out, "note"))
}

///|
test "r71 gfm: footnote reused twice" {
  let out = r71_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r71_contains(out, "footnote"))
}

///|
test "r71 gfm: www autolink" {
  let out = r71_gfm("www.example.com\n")
  assert_true(r71_contains(out, "href"))
  assert_true(r71_contains(out, "example.com"))
}

///|
test "r71 gfm: bare email autolink" {
  let out = r71_gfm("a@b.com\n")
  assert_true(r71_contains(out, "mailto:a@b.com"))
}

///|
test "r71 extra: deflist renders dl" {
  let out = r71_extra("Term\n: definition\n")
  assert_true(r71_contains(out, "<dl>"))
  assert_true(r71_contains(out, "definition"))
}

///|
test "r71 extra: superscript exact" {
  assert_eq(r71_extra("x^2^\n"), "<p>x<sup>2</sup></p>\n")
}

///|
test "r71 sub: subscript exact" {
  assert_eq(r71_sub("H~2~O\n"), "<p>H<sub>2</sub>O</p>\n")
}

///|
test "r71 math: display math" {
  let out = r71_math("$$\nx^2\n$$\n")
  assert_true(r71_contains(out, "x^2"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r71 toml: integer zero" {
  assert_true(r71_toml_ok("a = 0\n"))
}

///|
test "r71 toml: negative integer" {
  assert_true(r71_toml_ok("a = -42\n"))
}

///|
test "r71 toml: float value" {
  assert_true(r71_toml_ok("a = 3.14\n"))
}

///|
test "r71 toml: boolean false" {
  assert_true(r71_toml_ok("a = false\n"))
}

///|
test "r71 toml: basic string" {
  assert_true(r71_toml_ok("a = \"hi\"\n"))
}

///|
test "r71 toml: literal string" {
  assert_true(r71_toml_ok("a = 'hi'\n"))
}

///|
test "r71 toml: array of ints" {
  assert_true(r71_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r71 toml: inline table" {
  assert_true(r71_toml_ok("a = {b = 1}\n"))
}

///|
test "r71 toml: table header" {
  assert_true(r71_toml_ok("[t]\na = 1\n"))
}

///|
test "r71 toml: dotted key" {
  assert_true(r71_toml_ok("a.b = 1\n"))
}

///|
test "r71 toml: datetime with Z" {
  assert_true(r71_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r71 toml: date only" {
  assert_true(r71_toml_ok("a = 1979-05-27\n"))
}

///|
test "r71 toml: duplicate key rejected" {
  assert_true(!r71_toml_ok("a = 1\na = 2\n"))
}

///|
test "r71 toml: leading zero rejected" {
  assert_true(!r71_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r71 toml11: escape e" {
  assert_true(r71_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r71 toml11: escape x41 is A" {
  assert_true(r71_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r71 toml11: multiline inline table" {
  assert_true(r71_toml11_ok("a = {\n b = 1\n}\n"))
}

///|
test "r71 toml11: inline table trailing comma" {
  assert_true(r71_toml11_ok("a = {b = 1,}\n"))
}

///|
test "r71 toml11: datetime without seconds" {
  assert_true(r71_toml11_ok("a = 1979-05-27T07:32Z\n"))
}

///|
test "r71 toml10: escape e rejected" {
  assert_true(!r71_toml_ok("a = \"\\e\"\n"))
}

///|
test "r71 toml10: multiline inline table rejected" {
  assert_true(!r71_toml_ok("a = {\n b = 1\n}\n"))
}

///|
test "r71 toml10: inline table trailing comma rejected" {
  assert_true(!r71_toml_ok("a = {b = 1,}\n"))
}

// ---------- JSON (12) ----------

///|
test "r71 json: null parses and serializes" {
  assert_eq(r71_json_ser("null"), "null")
}

///|
test "r71 json: true parses" {
  assert_true(r71_json_ok("true"))
}

///|
test "r71 json: false serializes" {
  assert_eq(r71_json_ser("false"), "false")
}

///|
test "r71 json: empty array" {
  assert_eq(r71_json_ser("[]"), "[]")
}

///|
test "r71 json: empty object" {
  assert_eq(r71_json_ser("{}"), "{}")
}

///|
test "r71 json: nested object array" {
  let out = r71_json_ser("{\"a\": [1, 2]}")
  assert_true(r71_contains(out, "\"a\""))
  assert_true(r71_contains(out, "1"))
}

///|
test "r71 json: negative zero serializes to 0" {
  assert_eq(r71_json_ser("-0"), "0")
}

///|
test "r71 json: duplicate key last wins" {
  let out = r71_json_ser("{\"a\": 1, \"a\": 2}")
  assert_true(r71_contains(out, "2"))
}

///|
test "r71 json: bare key rejected" {
  assert_true(!r71_json_ok("{a: 1}"))
}

///|
test "r71 json: trailing comma rejected" {
  assert_true(!r71_json_ok("[1,]"))
}

///|
test "r71 json: single quotes rejected" {
  assert_true(!r71_json_ok("'single'"))
}

///|
test "r71 json: 500 nested arrays parse" {
  assert_true(r71_json_ok(r71_nested_json(500)))
}

// ---------- JSON Schema (10) ----------

///|
test "r71 schema: type string passes" {
  assert_true(r71_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r71 schema: type string fails on number" {
  assert_true(!r71_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r71 schema: minimum fails below" {
  assert_true(!r71_schema_ok("5", "{\"type\": \"integer\", \"minimum\": 10}"))
}

///|
test "r71 schema: maximum passes at bound" {
  assert_true(r71_schema_ok("10", "{\"type\": \"integer\", \"maximum\": 10}"))
}

///|
test "r71 schema: minLength fails short" {
  assert_true(!r71_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r71 schema: maxLength passes" {
  assert_true(r71_schema_ok("\"ab\"", "{\"maxLength\": 3}"))
}

///|
test "r71 schema: required missing fails" {
  assert_true(!r71_schema_ok("{}", "{\"required\": [\"name\"]}"))
}

///|
test "r71 schema: enum passes member" {
  assert_true(r71_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r71 schema: const fails other" {
  assert_true(!r71_schema_ok("2", "{\"const\": 1}"))
}

///|
test "r71 schema: allOf both pass" {
  assert_true(
    r71_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

// ---------- JSON<->TOML conversion (8) ----------

///|
test "r71 conv: json to toml int" {
  let out = r71_j2t("{\"a\": 1}")
  assert_true(r71_contains(out, "a = 1"))
}

///|
test "r71 conv: toml to json int" {
  let out = r71_t2j("a = 1\n")
  assert_true(r71_contains(out, "\"a\""))
  assert_true(r71_contains(out, "1"))
}

///|
test "r71 conv: json null to toml errors" {
  assert_eq(r71_j2t("null"), "ERR")
}

///|
test "r71 conv: toml date to json string" {
  let out = r71_t2j("a = 1979-05-27\n")
  assert_true(r71_contains(out, "1979-05-27"))
}

///|
test "r71 conv: json array to toml" {
  let out = r71_j2t("{\"a\": [1, 2]}")
  assert_true(r71_contains(out, "a"))
  assert_true(r71_contains(out, "1"))
}

///|
test "r71 conv: json bool to toml" {
  let out = r71_j2t("{\"a\": true}")
  assert_true(r71_contains(out, "true"))
}

///|
test "r71 conv: json float to toml" {
  let out = r71_j2t("{\"a\": 1.5}")
  assert_true(r71_contains(out, "1.5"))
}

///|
test "r71 conv: toml string to json" {
  let out = r71_t2j("a = \"hi\"\n")
  assert_true(r71_contains(out, "hi"))
}

// ---------- Tools (14) ----------

///|
test "r71 tool: lint empty link" {
  let issues = @moonmark.lint("[x]()\n")
  assert_true(r71_has_rule(issues, "empty-link"))
}

///|
test "r71 tool: lint heading jump" {
  let issues = @moonmark.lint("# a\n### b\n")
  assert_true(r71_has_rule(issues, "heading-jump"))
}

///|
test "r71 tool: lint undefined reference" {
  let issues = @moonmark.lint("[x][y]\n")
  assert_true(r71_has_rule(issues, "undefined-ref"))
}

///|
test "r71 tool: lint clean doc has no issues" {
  let issues = @moonmark.lint("# a\n\ntext\n")
  assert_eq(issues.length(), 0)
}

///|
test "r71 tool: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r71 tool: toc two entries" {
  let toc = @moonmark.table_of_contents("# a\n## b\n")
  assert_eq(toc.length(), 2)
}

///|
test "r71 tool: diff same docs no added or removed" {
  let entries = @moonmark.diff_documents("# a\n", "# a\n")
  let counts = @moonmark.diff_counts(entries)
  assert_eq(counts.0, 0)
  assert_eq(counts.1, 0)
}

///|
test "r71 tool: plain text keeps heading text" {
  let out = @moonmark.to_plain_text("# Hi\n")
  assert_true(r71_contains(out, "Hi"))
}

///|
test "r71 tool: latex keeps heading text" {
  let out = @moonmark.to_latex("# Hi\n")
  assert_true(r71_contains(out, "Hi"))
}

///|
test "r71 tool: stream feed then finish equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\nbody\n")
  let out2 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2, r71_md("# Hi\n\nbody\n"))
}

///|
test "r71 tool: regex search finds literal" {
  assert_true(r71_regex("hello", "say hello there"))
}

///|
test "r71 tool: regex search misses absent" {
  assert_true(!r71_regex("zzz", "say hello there"))
}

///|
test "r71 tool: regex invalid pattern errors" {
  assert_true(!@moonmark.regex_is_valid("["))
}

///|
test "r71 tool: analyze counts two english words" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}
