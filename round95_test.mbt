///|
/// Round-95 tests (small round): expand the suite past 7500 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 94 cases: h1/h2/h6 headings, setext h1, asterisk
/// thematic break, single blockquote, indented code, fenced
/// code info string, dash/numbered lists, one/two paragraphs,
/// HTML div block, empty and blank-only docs, trailing-hash
/// headings, nested lists, two-paragraph blockquotes, heading
/// emphasis, code spans in lists, emphasis/strong/code/link/
/// image/autolink/escape/entity/hard-break inline forms,
/// triple emphasis, underscore emphasis/strong, shortcut and
/// collapsed references, link titles, GFM tables (plain/centre/
/// right aligned), strikethrough, checked/unchecked task lists,
/// www autolinks, footnote reuse, definition lists, super/
/// subscripts, inline/display math, tagfilter, TOML scalars/
/// dates/times/tables/dotted/quoted keys/radix integers/
/// duplicate rejection, TOML 1.1 escapes and multiline inline
/// tables, JSON scalars/escapes/surrogates/nesting/duplicate
/// keys/serialisation sorting, schema type/range/length/
/// required/enum/pattern/allOf, conversion edge cases, tool
/// edge cases.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r95_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r95_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r95_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r95_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r95_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r95_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r95_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r95_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r95_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r95_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r95_nested_json(n : Int32) -> String {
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

///|
fn r95_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r95_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r95_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r95_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r95_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r95_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r95 md: h1 heading" {
  assert_eq(r95_md("# foo\n"), "<h1>foo</h1>\n")
}

///|
test "r95 md: h2 heading" {
  assert_eq(r95_md("## foo\n"), "<h2>foo</h2>\n")
}

///|
test "r95 md: h6 heading" {
  assert_eq(r95_md("###### foo\n"), "<h6>foo</h6>\n")
}

///|
test "r95 md: setext h1" {
  assert_eq(r95_md("Foo\n===\n"), "<h1>Foo</h1>\n")
}

///|
test "r95 md: thematic break asterisks" {
  assert_eq(r95_md("***\n"), "<hr />\n")
}

///|
test "r95 md: single blockquote" {
  assert_eq(r95_md("> quote\n"), "<blockquote>\n<p>quote</p>\n</blockquote>\n")
}

///|
test "r95 md: indented code block" {
  assert_eq(r95_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r95 md: fenced code info string" {
  let out = r95_md("```js\nx\n```\n")
  assert_true(r95_contains(out, "language-js") && r95_contains(out, "x"))
}

///|
test "r95 md: dash unordered list" {
  assert_eq(r95_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r95 md: ordered list" {
  assert_eq(r95_md("1. a\n2. b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r95 md: two lines one paragraph" {
  assert_eq(r95_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r95 md: two paragraphs" {
  assert_eq(r95_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "r95 md: html div block passes through" {
  let out = r95_md("<div>\nfoo\n</div>\n")
  assert_true(r95_contains(out, "<div>") && r95_contains(out, "foo"))
}

///|
test "r95 md: empty document renders empty" {
  assert_eq(r95_md(""), "")
}

///|
test "r95 md: blank-only document renders empty" {
  assert_eq(r95_md("\n\n"), "")
}

///|
test "r95 md: heading trailing hashes stripped" {
  assert_eq(r95_md("# foo #\n"), "<h1>foo</h1>\n")
}

///|
test "r95 md: nested list items" {
  let out = r95_md("- a\n  - b\n")
  assert_true(r95_contains(out, "<li>a") && r95_contains(out, "<li>b</li>"))
}

///|
test "r95 md: blockquote two paragraphs" {
  let out = r95_md("> a\n>\n> b\n")
  assert_true(r95_contains(out, "<p>a</p>") && r95_contains(out, "<p>b</p>"))
}

///|
test "r95 md: heading with emphasis" {
  assert_eq(r95_md("# *em*\n"), "<h1><em>em</em></h1>\n")
}

///|
test "r95 md: code span in list item" {
  let out = r95_md("- `x`\n")
  assert_true(r95_contains(out, "<code>x</code>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r95 inline: emphasis" {
  assert_eq(r95_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r95 inline: strong" {
  assert_eq(r95_md("**bold**\n"), "<p><strong>bold</strong></p>\n")
}

///|
test "r95 inline: code span" {
  assert_eq(r95_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r95 inline: link" {
  assert_eq(
    r95_md("[a](http://x.com)\n"),
    "<p><a href=\"http://x.com\">a</a></p>\n",
  )
}

///|
test "r95 inline: image" {
  assert_eq(
    r95_md("![alt](img.png)\n"),
    "<p><img src=\"img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r95 inline: url autolink" {
  assert_eq(
    r95_md("<http://example.com>\n"),
    "<p><a href=\"http://example.com\">http://example.com</a></p>\n",
  )
}

///|
test "r95 inline: email autolink" {
  let out = r95_md("<a@b.com>\n")
  assert_true(r95_contains(out, "mailto:a@b.com"))
}

///|
test "r95 inline: backslash escape" {
  assert_eq(r95_md("\\*not\\*\n"), "<p>*not*</p>\n")
}

///|
test "r95 inline: named entity amp" {
  assert_eq(r95_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r95 inline: numeric entity star" {
  assert_eq(r95_md("&#42;\n"), "<p>*</p>\n")
}

///|
test "r95 inline: hard break" {
  let out = r95_md("a  \nb\n")
  assert_true(r95_contains(out, "<br />"))
}

///|
test "r95 inline: triple emphasis" {
  assert_eq(r95_md("***both***\n"), "<p><em><strong>both</strong></em></p>\n")
}

///|
test "r95 inline: underscore emphasis" {
  assert_eq(r95_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r95 inline: underscore strong" {
  assert_eq(r95_md("__bold__\n"), "<p><strong>bold</strong></p>\n")
}

///|
test "r95 inline: shortcut reference" {
  let out = r95_md("[foo]\n\n[foo]: /url\n")
  assert_true(r95_contains(out, "href=\"/url\""))
}

///|
test "r95 inline: collapsed reference" {
  let out = r95_md("[foo][]\n\n[foo]: /url\n")
  assert_true(r95_contains(out, "href=\"/url\""))
}

///|
test "r95 inline: link with title" {
  let out = r95_md("[a](/url \"t\")\n")
  assert_true(r95_contains(out, "title=\"t\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r95 gfm: simple table" {
  let out = r95_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r95_contains(out, "<table>") && r95_contains(out, "<td>1</td>"))
}

///|
test "r95 gfm: centre aligned table" {
  let out = r95_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r95_contains(out, "align=\"center\""))
}

///|
test "r95 gfm: strikethrough" {
  let out = r95_gfm("~~del~~\n")
  assert_true(r95_contains(out, "<del>del</del>"))
}

///|
test "r95 gfm: checked task list" {
  let out = r95_gfm("- [x] done\n")
  assert_true(r95_contains(out, "checked"))
}

///|
test "r95 gfm: unchecked task list" {
  let out = r95_gfm("- [ ] todo\n")
  assert_true(r95_contains(out, "type=\"checkbox\""))
}

///|
test "r95 gfm: www autolink" {
  let out = r95_gfm("www.example.com\n")
  assert_true(r95_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r95 gfm: footnote renders" {
  let out = r95_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r95_contains(out, "note") && r95_contains(out, "href=\"#fn"))
}

///|
test "r95 gfm: definition list" {
  let out = r95_deflist("Term\n: Def\n")
  assert_true(r95_contains(out, "<dl>") && r95_contains(out, "<dt>Term</dt>"))
}

///|
test "r95 gfm: superscript" {
  let out = r95_sup("x^2^\n")
  assert_true(r95_contains(out, "<sup>2</sup>"))
}

///|
test "r95 gfm: subscript" {
  let out = r95_sub("H~2~O\n")
  assert_true(r95_contains(out, "<sub>2</sub>"))
}

///|
test "r95 gfm: inline math keeps content" {
  let out = r95_math("$x+1$\n")
  assert_true(r95_contains(out, "x+1"))
}

///|
test "r95 gfm: display math keeps content" {
  let out = r95_math("$$x^2$$\n")
  assert_true(r95_contains(out, "x^2"))
}

///|
test "r95 gfm: tagfilter escapes script tag" {
  let out = r95_gfm("<script>alert(1)</script>\n")
  assert_true(r95_contains(out, "&lt;script"))
}

///|
test "r95 gfm: right aligned table" {
  let out = r95_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(r95_contains(out, "align=\"right\""))
}

///|
test "r95 gfm: footnote reused twice" {
  let out = r95_gfm("a[^1] b[^1]\n\n[^1]: n\n")
  assert_true(r95_contains(out, "n") && r95_contains(out, "href=\"#fn-1\""))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r95 toml: integer" {
  assert_true(r95_toml_ok("a = 1\n"))
}

///|
test "r95 toml: float" {
  assert_true(r95_toml_ok("a = 3.14\n"))
}

///|
test "r95 toml: boolean" {
  assert_true(r95_toml_ok("a = true\n"))
}

///|
test "r95 toml: basic string" {
  assert_true(r95_toml_ok("a = \"hi\"\n"))
}

///|
test "r95 toml: multiline basic string" {
  assert_true(r95_toml_ok("a = '''\nmulti\n'''\n"))
}

///|
test "r95 toml: integer array" {
  assert_true(r95_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r95 toml: offset datetime" {
  assert_true(r95_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r95 toml: local date" {
  assert_true(r95_toml_ok("a = 1979-05-27\n"))
}

///|
test "r95 toml: local time" {
  assert_true(r95_toml_ok("a = 07:32:00\n"))
}

///|
test "r95 toml: table header" {
  assert_true(r95_toml_ok("[t]\nb = 1\n"))
}

///|
test "r95 toml: dotted key" {
  assert_true(r95_toml_ok("a.b = 1\n"))
}

///|
test "r95 toml: quoted key" {
  assert_true(r95_toml_ok("\"quoted key\" = 1\n"))
}

///|
test "r95 toml: hex integer" {
  assert_true(r95_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r95 toml: octal integer" {
  assert_true(r95_toml_ok("a = 0o755\n"))
}

///|
test "r95 toml: binary integer" {
  assert_true(r95_toml_ok("a = 0b1010\n"))
}

///|
test "r95 toml: duplicate key rejected" {
  assert_true(!r95_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r95 toml11: escape e" {
  assert_true(r95_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r95 toml11: escape x41" {
  assert_true(r95_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r95 toml11: multiline inline table" {
  assert_true(r95_toml11_ok("a = {\n b = 1,\n}\n"))
}

///|
test "r95 toml11: inline table trailing comma" {
  assert_true(r95_toml11_ok("a = { b = 1, }\n"))
}

///|
test "r95 toml11: time without seconds" {
  assert_true(r95_toml11_ok("a = 07:32\n"))
}

///|
test "r95 toml11: combined escapes" {
  assert_true(r95_toml11_ok("a = \"\\e\\x41\"\n"))
}

///|
test "r95 toml11: v1.0 rejects x escape" {
  assert_true(!r95_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r95 json: null" {
  assert_true(r95_json_ok("null"))
}

///|
test "r95 json: boolean" {
  assert_true(r95_json_ok("true"))
}

///|
test "r95 json: integer" {
  assert_true(r95_json_ok("42"))
}

///|
test "r95 json: negative float" {
  assert_true(r95_json_ok("-3.14"))
}

///|
test "r95 json: escaped newline in string" {
  assert_true(r95_json_ok("\"a\\nb\""))
}

///|
test "r95 json: surrogate pair" {
  assert_true(r95_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r95 json: array" {
  assert_true(r95_json_ok("[1, 2, 3]"))
}

///|
test "r95 json: object" {
  assert_true(r95_json_ok("{\"a\": 1}"))
}

///|
test "r95 json: deep nesting" {
  assert_true(r95_json_ok("[[[[1]]]]"))
}

///|
test "r95 json: duplicate key last wins" {
  assert_true(r95_contains(r95_json_ser("{\"a\": 1, \"a\": 2}"), "\"a\":2"))
}

///|
test "r95 json: trailing comma rejected" {
  assert_true(!r95_json_ok("[1,]"))
}

///|
test "r95 json: single quotes rejected" {
  assert_true(!r95_json_ok("'a'"))
}

///|
test "r95 json: serialize sorts keys" {
  assert_eq(r95_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r95 json: 100 level nesting parses" {
  assert_true(r95_json_ok(r95_nested_json(100)))
}

// ---------- JSON Schema (11) ----------

///|
test "r95 schema: type string passes" {
  assert_true(r95_schema_ok("\"a\"", "{\"type\":\"string\"}"))
}

///|
test "r95 schema: type string fails on number" {
  assert_true(!r95_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r95 schema: minimum passes" {
  assert_true(r95_schema_ok("5", "{\"minimum\":3}"))
}

///|
test "r95 schema: maximum fails" {
  assert_true(!r95_schema_ok("10", "{\"maximum\":5}"))
}

///|
test "r95 schema: minLength passes" {
  assert_true(r95_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "r95 schema: maxLength fails" {
  assert_true(!r95_schema_ok("\"abcdef\"", "{\"maxLength\":3}"))
}

///|
test "r95 schema: required present" {
  assert_true(r95_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r95 schema: required missing" {
  assert_true(!r95_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r95 schema: enum passes" {
  assert_true(r95_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r95 schema: pattern passes" {
  assert_true(r95_schema_ok("\"abc123\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
}

///|
test "r95 schema: allOf passes" {
  assert_true(
    r95_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r95 convert: json to toml integer" {
  assert_true(r95_contains(r95_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r95 convert: toml to json keeps key and value" {
  let out = r95_t2j("a = 1\n")
  assert_true(r95_contains(out, "a") && r95_contains(out, "1"))
}

///|
test "r95 convert: json null to toml errors" {
  assert_eq(r95_j2t("null"), "ERR")
}

///|
test "r95 convert: toml date to json string" {
  let out = r95_t2j("a = 1979-05-27\n")
  assert_true(r95_contains(out, "1979-05-27"))
}

///|
test "r95 convert: toml inf to json errors" {
  assert_eq(r95_t2j("a = inf\n"), "ERR")
}

///|
test "r95 convert: json array to toml" {
  assert_true(r95_contains(r95_j2t("{\"a\": [1, 2]}"), "a = [1, 2]"))
}

// ---------- Tools (16) ----------

///|
test "r95 tool: lint malformed link" {
  assert_true(r95_has_rule(@moonmark.lint("[a](foo\n"), "malformed-link"))
}

///|
test "r95 tool: lint undefined footnote" {
  assert_true(r95_has_rule(@moonmark.lint("[^x]\n"), "undefined-footnote"))
}

///|
test "r95 tool: lint table columns" {
  let issues = @moonmark.lint("| a | b |\n|---|---|\n| 1 | 2 | 3 |\n")
  assert_true(r95_has_rule(issues, "table-columns"))
}

///|
test "r95 tool: slugify lowercases" {
  assert_true(r95_contains(@moonmark.slugify("Hello World"), "hello-world"))
}

///|
test "r95 tool: toc two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r95 tool: toc anchor slug" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_true(entries.length() == 1 && entries[0].anchor == "hello-world")
}

///|
test "r95 tool: diff added one heading" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n\n# b\n"),
  )
  assert_eq(added, 1)
}

///|
test "r95 tool: diff identical docs no changes" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n"),
  )
  assert_true(added == 0 && removed == 0 && changed == 0)
}

///|
test "r95 tool: analyze counts code blocks" {
  let a = @moonmark.analyze_document("```\nx\n```\n")
  assert_true(a.code_blocks >= 1)
}

///|
test "r95 tool: analyze reading minutes for long doc" {
  let mut s = ""
  for _ in 0..<400 {
    s += "word "
  }
  let a = @moonmark.analyze_document(s)
  assert_true(a.words == 400 && a.reading_minutes >= 1)
}

///|
test "r95 tool: plain text keeps content" {
  let out = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r95_contains(out, "Hi") && r95_contains(out, "text"))
}

///|
test "r95 tool: latex keeps heading text" {
  assert_true(r95_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r95 tool: render page has title and heading" {
  let out = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(r95_contains(out, "My Title") && r95_contains(out, "<h1>Hi</h1>"))
}

///|
test "r95 tool: stream renders strong" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "hello **world**\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r95_contains(part + tail, "<strong>world</strong>"))
}

///|
test "r95 tool: regex matches and misses" {
  assert_true(r95_regex("a.c", "abc") && !r95_regex("a.c", "xyz"))
}

///|
test "r95 tool: highlight knows rust" {
  assert_true(
    match @moonmark.highlight_language("rust") {
      Some(_) => true
      None => false
    },
  )
}

///|
test "r95 tool: chat render drops script tag" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!r95_contains(out, "<script>"))
}
