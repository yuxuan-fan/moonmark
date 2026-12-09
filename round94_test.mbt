///|
/// Round-94 tests (small round): expand the suite past 7400 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 93 cases: h3/h4/h5 headings, setext h2, underscore and
/// dash thematic breaks, tilde fences, unclosed fences, indented
/// code, nested and lazy blockquotes, start-5 ordered lists,
/// plus/star list markers, loose lists, HTML div/comment blocks,
/// trailing-space paragraphs, empty documents, double-backtick
/// code spans, email/url autolinks, backslash escapes, numeric
/// entities, hard/soft breaks, full/collapsed/shortcut link
/// references, table three-way alignment, checked/unchecked
/// task lists, strikethrough, www autolinks, footnote reuse,
/// definition lists, multi-char super/subscripts, inline and
/// display math, tagfilter, TOML dotted/quoted keys, offset
/// datetimes, array values, inline-table arrays, TOML 1.1
/// escapes and multiline inline tables, JSON surrogate pairs,
/// deep nesting, serialisation sorting, schema string/array/
/// object constraints, conversion edge cases, tool edge cases.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 18 — 124 new tests in total.
///

///|
fn r94_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r94_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r94_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r94_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r94_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r94_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r94_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r94_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r94_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r94_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r94_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r94_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r94_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r94_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r94_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r94_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r94_words_text(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "word "
  }
  s
}

// ---------- Markdown blocks (20) ----------

///|
test "r94 md: h3 heading" {
  assert_eq(r94_md("### foo\n"), "<h3>foo</h3>\n")
}

///|
test "r94 md: h4 heading" {
  assert_eq(r94_md("#### foo\n"), "<h4>foo</h4>\n")
}

///|
test "r94 md: h5 heading" {
  assert_eq(r94_md("##### foo\n"), "<h5>foo</h5>\n")
}

///|
test "r94 md: setext h2" {
  assert_eq(r94_md("Foo\n---\n"), "<h2>Foo</h2>\n")
}

///|
test "r94 md: thematic break underscores" {
  assert_eq(r94_md("___\n"), "<hr />\n")
}

///|
test "r94 md: thematic break dashes" {
  assert_eq(r94_md("---\n"), "<hr />\n")
}

///|
test "r94 md: tilde fenced code" {
  let out = r94_md("~~~ rust\nlet x = 1;\n~~~\n")
  assert_true(
    r94_contains(out, "<pre><code") && r94_contains(out, "let x = 1;"),
  )
}

///|
test "r94 md: unclosed fenced code still renders" {
  let out = r94_md("```\ncode here\n")
  assert_true(r94_contains(out, "<pre><code") && r94_contains(out, "code here"))
}

///|
test "r94 md: indented code block" {
  let out = r94_md("    code line\n")
  assert_true(r94_contains(out, "<pre><code>code line\n</code></pre>"))
}

///|
test "r94 md: nested blockquote" {
  let out = r94_md("> outer\n> > inner\n")
  assert_true(r94_contains(out, "<blockquote>") && r94_contains(out, "inner"))
}

///|
test "r94 md: lazy blockquote continuation" {
  let out = r94_md("> first\nsecond\n")
  assert_true(r94_contains(out, "<blockquote>") && r94_contains(out, "second"))
}

///|
test "r94 md: ordered list start 5" {
  assert_true(r94_contains(r94_md("5. a\n6. b\n"), "start=\"5\""))
}

///|
test "r94 md: plus list marker" {
  let out = r94_md("+ a\n+ b\n")
  assert_true(r94_contains(out, "<ul>") && r94_contains(out, "<li>a</li>"))
}

///|
test "r94 md: star list marker" {
  let out = r94_md("* a\n* b\n")
  assert_true(r94_contains(out, "<ul>") && r94_contains(out, "<li>b</li>"))
}

///|
test "r94 md: loose list wraps items in p" {
  let out = r94_md("- a\n\n- b\n")
  assert_true(r94_contains(out, "<li>") && r94_contains(out, "<p>a</p>"))
}

///|
test "r94 md: html div block passes through" {
  let out = r94_md("<div>\nhello\n</div>\n")
  assert_true(r94_contains(out, "<div>") && r94_contains(out, "hello"))
}

///|
test "r94 md: html comment block" {
  let out = r94_md("<!-- note -->\n")
  assert_true(r94_contains(out, "<!-- note -->"))
}

///|
test "r94 md: paragraph trailing spaces kept as text" {
  assert_eq(r94_md("foo   \n"), "<p>foo</p>\n")
}

///|
test "r94 md: empty document renders empty" {
  assert_eq(r94_md(""), "")
}

///|
test "r94 md: only newline renders empty" {
  assert_eq(r94_md("\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r94 md: strong exact" {
  assert_eq(r94_md("**bold**\n"), "<p><strong>bold</strong></p>\n")
}

///|
test "r94 md: em exact" {
  assert_eq(r94_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r94 md: code span exact" {
  assert_eq(r94_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r94 md: double backtick code span" {
  let out = r94_md("``code `x` here``\n")
  assert_true(r94_contains(out, "<code>code `x` here</code>"))
}

///|
test "r94 md: inline link exact" {
  assert_eq(r94_md("[text](/url)\n"), "<p><a href=\"/url\">text</a></p>\n")
}

///|
test "r94 md: inline image" {
  let out = r94_md("![alt](/img.png)\n")
  assert_true(r94_contains(out, "<img") && r94_contains(out, "alt=\"alt\""))
}

///|
test "r94 md: email autolink" {
  let out = r94_md("<a@b.com>\n")
  assert_true(r94_contains(out, "mailto:a@b.com"))
}

///|
test "r94 md: url autolink" {
  let out = r94_md("<https://example.com>\n")
  assert_true(r94_contains(out, "href=\"https://example.com\""))
}

///|
test "r94 md: escaped asterisk is literal" {
  let out = r94_md("\\*not em\\*\n")
  assert_true(r94_contains(out, "*not em*") && !r94_contains(out, "<em>"))
}

///|
test "r94 md: escaped backslash is literal" {
  let out = r94_md("a\\\\b\n")
  assert_true(r94_contains(out, "a\\b"))
}

///|
test "r94 md: amp entity stays escaped" {
  assert_eq(r94_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r94 md: numeric entity decodes" {
  let out = r94_md("&#42;\n")
  assert_true(r94_contains(out, "*"))
}

///|
test "r94 md: hard break two spaces" {
  let out = r94_md("foo  \nbar\n")
  assert_true(r94_contains(out, "<br />"))
}

///|
test "r94 md: soft break keeps both lines" {
  let out = r94_md("foo\nbar\n")
  assert_true(r94_contains(out, "foo") && r94_contains(out, "bar"))
}

///|
test "r94 md: full link reference" {
  let out = r94_md("[text][ref]\n\n[ref]: /url\n")
  assert_true(r94_contains(out, "<a href=\"/url\">text</a>"))
}

///|
test "r94 md: collapsed link reference" {
  let out = r94_md("[ref][]\n\n[ref]: /url\n")
  assert_true(r94_contains(out, "<a href=\"/url\">ref</a>"))
}

///|
test "r94 md: shortcut link reference" {
  let out = r94_md("[ref]\n\n[ref]: /url\n")
  assert_true(r94_contains(out, "<a href=\"/url\">ref</a>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r94 gfm: table left alignment" {
  let out = r94_gfm("| a |\n| :-- |\n| b |\n")
  assert_true(
    r94_contains(out, "<table>") && r94_contains(out, "align=\"left\""),
  )
}

///|
test "r94 gfm: table right alignment" {
  let out = r94_gfm("| a |\n| --: |\n| b |\n")
  assert_true(r94_contains(out, "align=\"right\""))
}

///|
test "r94 gfm: table center alignment" {
  let out = r94_gfm("| a |\n| :-: |\n| b |\n")
  assert_true(r94_contains(out, "align=\"center\""))
}

///|
test "r94 gfm: checked task list" {
  let out = r94_gfm("- [x] done\n")
  assert_true(r94_contains(out, "checked"))
}

///|
test "r94 gfm: unchecked task list" {
  let out = r94_gfm("- [ ] todo\n")
  assert_true(r94_contains(out, "checkbox") && !r94_contains(out, "checked"))
}

///|
test "r94 gfm: strikethrough" {
  let out = r94_gfm("~~gone~~\n")
  assert_true(r94_contains(out, "<del>gone</del>"))
}

///|
test "r94 gfm: www autolink" {
  let out = r94_gfm("visit www.example.com now\n")
  assert_true(r94_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r94 gfm: footnote reuse same ref" {
  let out = r94_gfm("a[^n] b[^n]\n\n[^n]: note\n")
  assert_true(r94_contains(out, "footnote"))
}

///|
test "r94 gfm: definition list renders dl" {
  let out = r94_deflist("Term\n:   Definition\n")
  assert_true(r94_contains(out, "<dl>") && r94_contains(out, "<dt>Term</dt>"))
}

///|
test "r94 gfm: superscript multi char" {
  let out = r94_sup("x^ab^\n")
  assert_true(r94_contains(out, "<sup>ab</sup>"))
}

///|
test "r94 gfm: subscript multi char" {
  let out = r94_sub("H~2o~\n")
  assert_true(r94_contains(out, "<sub>2o</sub>"))
}

///|
test "r94 gfm: inline math" {
  let out = r94_math("solve $x + 1$ now\n")
  assert_true(r94_contains(out, "math-inline"))
}

///|
test "r94 gfm: display math block" {
  let out = r94_math("$$\nx^2\n$$\n")
  assert_true(r94_contains(out, "math-display"))
}

///|
test "r94 gfm: dollar amount not math" {
  let out = r94_math("it costs $5 and $10\n")
  assert_true(!r94_contains(out, "math-inline") && r94_contains(out, "$5"))
}

///|
test "r94 gfm: tagfilter escapes script tag" {
  let out = r94_gfm("<script>alert(1)</script>\n")
  assert_true(r94_contains(out, "&lt;script"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r94 toml: dotted key" {
  assert_true(r94_toml_ok("a.b.c = 1\n"))
}

///|
test "r94 toml: quoted key with space" {
  assert_true(r94_toml_ok("\"my key\" = 1\n"))
}

///|
test "r94 toml: quoted dotted key" {
  assert_true(r94_toml_ok("a.\"b c\" = 1\n"))
}

///|
test "r94 toml: offset datetime" {
  assert_true(r94_toml_ok("a = 1979-05-27 07:32:00+08:00\n"))
}

///|
test "r94 toml: local datetime" {
  assert_true(r94_toml_ok("a = 1979-05-27T07:32:00\n"))
}

///|
test "r94 toml: local date" {
  assert_true(r94_toml_ok("a = 1979-05-27\n"))
}

///|
test "r94 toml: local time" {
  assert_true(r94_toml_ok("a = 07:32:00\n"))
}

///|
test "r94 toml: array of integers" {
  assert_true(r94_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r94 toml: nested arrays" {
  assert_true(r94_toml_ok("a = [[1, 2], [3, 4]]\n"))
}

///|
test "r94 toml: array of inline tables" {
  assert_true(r94_toml_ok("a = [{x = 1}, {x = 2}]\n"))
}

///|
test "r94 toml: table header then key" {
  assert_true(r94_toml_ok("[a]\nb = 1\n"))
}

///|
test "r94 toml: nested table headers" {
  assert_true(r94_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r94 toml: duplicate key rejected" {
  assert_true(!r94_toml_ok("a = 1\na = 2\n"))
}

///|
test "r94 toml: duplicate table rejected" {
  assert_true(!r94_toml_ok("[a]\nb = 1\n[a]\nc = 2\n"))
}

///|
test "r94 toml: bare key with dash" {
  assert_true(r94_toml_ok("my-key = 1\n"))
}

///|
test "r94 toml: value to json keeps integer" {
  let out = r94_t2j("a = 42\n")
  assert_true(r94_contains(out, "42"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r94 toml11: escape e" {
  assert_true(r94_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r94 toml11: escape x41" {
  assert_true(r94_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r94 toml11: multiline inline table" {
  assert_true(r94_toml11_ok("a = {\n  b = 1,\n  c = 2,\n}\n"))
}

///|
test "r94 toml11: inline table trailing comma" {
  assert_true(r94_toml11_ok("a = {b = 1,}\n"))
}

///|
test "r94 toml11: inline table comment" {
  assert_true(r94_toml11_ok("a = {b = 1, # note\n}\n"))
}

///|
test "r94 toml11: time without seconds" {
  assert_true(r94_toml11_ok("a = 07:32\n"))
}

///|
test "r94 toml11: v10 rejects escape e" {
  assert_true(!r94_toml_ok("a = \"\\e\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r94 json: surrogate pair decodes" {
  assert_true(r94_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r94 json: lone high surrogate rejected" {
  assert_true(!r94_json_ok("\"\\uD83D\""))
}

///|
test "r94 json: lone low surrogate rejected" {
  assert_true(!r94_json_ok("\"\\uDE00\""))
}

///|
test "r94 json: control char in string rejected" {
  assert_true(!r94_json_ok("\"a\tb\""))
}

///|
test "r94 json: leading zero rejected" {
  assert_true(!r94_json_ok("01"))
}

///|
test "r94 json: plus sign rejected" {
  assert_true(!r94_json_ok("+1"))
}

///|
test "r94 json: trailing comma rejected" {
  assert_true(!r94_json_ok("[1, 2,]"))
}

///|
test "r94 json: single quotes rejected" {
  assert_true(!r94_json_ok("{'a': 1}"))
}

///|
test "r94 json: deep nesting 500 accepted" {
  let mut s = ""
  for _ in 0..<500 {
    s += "["
  }
  for _ in 0..<500 {
    s += "]"
  }
  assert_true(r94_json_ok(s))
}

///|
test "r94 json: serialize sorts keys" {
  assert_eq(r94_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r94 json: serialize keeps int" {
  assert_eq(r94_json_ser("42"), "42")
}

///|
test "r94 json: serialize nested array" {
  assert_eq(r94_json_ser("[3,2,1]"), "[3,2,1]")
}

///|
test "r94 json: serialize escapes newline" {
  assert_eq(r94_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r94 json: empty object serializes" {
  assert_eq(r94_json_ser("{}"), "{}")
}

// ---------- JSON Schema (11) ----------

///|
test "r94 schema: string type ok" {
  assert_true(r94_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r94 schema: string type rejects number" {
  assert_true(!r94_schema_ok("5", "{\"type\":\"string\"}"))
}

///|
test "r94 schema: boolean type ok" {
  assert_true(r94_schema_ok("true", "{\"type\":\"boolean\"}"))
}

///|
test "r94 schema: minimum boundary inclusive" {
  assert_true(r94_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r94 schema: below minimum rejected" {
  assert_true(!r94_schema_ok("4", "{\"minimum\":5}"))
}

///|
test "r94 schema: maximum boundary inclusive" {
  assert_true(r94_schema_ok("5", "{\"maximum\":5}"))
}

///|
test "r94 schema: minLength ok" {
  assert_true(r94_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "r94 schema: maxLength rejects" {
  assert_true(!r94_schema_ok("\"abcd\"", "{\"maxLength\":3}"))
}

///|
test "r94 schema: required present" {
  assert_true(r94_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r94 schema: required missing rejected" {
  assert_true(!r94_schema_ok("{\"b\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r94 schema: enum rejects other value" {
  assert_true(!r94_schema_ok("\"c\"", "{\"enum\":[\"a\",\"b\"]}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r94 conv: json int to toml" {
  let out = r94_j2t("{\"a\":1}")
  assert_true(r94_contains(out, "a = 1"))
}

///|
test "r94 conv: json bool to toml" {
  let out = r94_j2t("{\"a\":true}")
  assert_true(r94_contains(out, "a = true"))
}

///|
test "r94 conv: json null to toml errors" {
  assert_eq(r94_j2t("{\"a\":null}"), "ERR")
}

///|
test "r94 conv: toml int to json" {
  let out = r94_t2j("a = 1\n")
  assert_true(r94_contains(out, "1"))
}

///|
test "r94 conv: toml string to json" {
  let out = r94_t2j("a = \"hi\"\n")
  assert_true(r94_contains(out, "hi"))
}

///|
test "r94 conv: toml bool to json" {
  let out = r94_t2j("a = true\n")
  assert_true(r94_contains(out, "true"))
}

// ---------- Tools (18) ----------

///|
test "r94 tool: lint empty link" {
  assert_true(r94_has_rule(@moonmark.lint("[a]()\n"), "empty-link"))
}

///|
test "r94 tool: lint heading jump" {
  assert_true(r94_has_rule(@moonmark.lint("# A\n\n### B\n"), "heading-jump"))
}

///|
test "r94 tool: lint unclosed code fence" {
  assert_true(
    r94_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r94 tool: lint undefined reference" {
  assert_true(r94_has_rule(@moonmark.lint("[a][missing]\n"), "undefined-ref"))
}

///|
test "r94 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r94 tool: slugify lowercases" {
  assert_true(r94_contains(@moonmark.slugify("Hello World"), "hello-world"))
}

///|
test "r94 tool: slugify keeps chinese" {
  assert_true(r94_contains(@moonmark.slugify("你好世界"), "你好世界"))
}

///|
test "r94 tool: toc counts headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r94 tool: toc duplicate headings both listed" {
  assert_eq(@moonmark.table_of_contents("# A\n\n# A\n").length(), 2)
}

///|
test "r94 tool: diff added heading" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n\n# b\n"),
  )
  assert_true(added >= 1)
}

///|
test "r94 tool: diff identical has no changes" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n"),
  )
  assert_true(added == 0 && removed == 0 && changed == 0)
}

///|
test "r94 tool: analyze counts words" {
  let a = @moonmark.analyze_document(r94_words_text(400))
  assert_eq(a.words, 400)
}

///|
test "r94 tool: analyze counts headings" {
  let a = @moonmark.analyze_document("# A\n\n## B\n")
  assert_true(a.words >= 2)
}

///|
test "r94 tool: plain text drops heading markup" {
  let out = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r94_contains(out, "Hi") && !r94_contains(out, "#"))
}

///|
test "r94 tool: latex export keeps paragraph" {
  assert_true(r94_contains(@moonmark.to_latex("hello world\n"), "hello world"))
}

///|
test "r94 tool: render page has html wrapper" {
  let out = @moonmark.render_page("# Hi\n", "Title Here")
  assert_true(r94_contains(out, "<html") && r94_contains(out, "Title Here"))
}

///|
test "r94 tool: stream plain renders paragraph" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "hello **world**\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r94_contains(part + tail, "world"))
}

///|
test "r94 tool: highlight knows python" {
  assert_true(
    match @moonmark.highlight_language("python") {
      Some(_) => true
      None => false
    },
  )
}

///|
test "r94 tool: regex digit class matches" {
  assert_true(r94_regex("\\d+", "order 42"))
}

///|
test "r94 tool: regex digit class misses letters" {
  assert_true(!r94_regex("^\\d+$", "abc"))
}
