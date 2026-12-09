/// Round-105 tests (small round): expand the suite past 8800 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r105_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r105_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r105_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r105_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r105_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r105_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r105_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r105_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r105_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r105_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r105_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r105_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r105_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r105_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r105_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r105 md: h6 heading" {
  assert_true(r105_contains(r105_md("###### six\n"), "<h6>six</h6>"))
}

///|
test "r105 md: h1 closing hashes" {
  assert_true(r105_contains(r105_md("# Title #\n"), "<h1>Title</h1>"))
}

///|
test "r105 md: h2 closing hashes" {
  assert_true(r105_contains(r105_md("## Title ##\n"), "<h2>Title</h2>"))
}

///|
test "r105 md: setext h1 single equals" {
  assert_true(r105_contains(r105_md("Title\n=\n"), "<h1>Title</h1>"))
}

///|
test "r105 md: dash thematic break" {
  assert_true(r105_contains(r105_md("---\n"), "<hr"))
}

///|
test "r105 md: star thematic break" {
  assert_true(r105_contains(r105_md("***\n"), "<hr"))
}

///|
test "r105 md: paragraph two lines" {
  let out = r105_md("line one\nline two\n")
  assert_true(r105_contains(out, "line one") && r105_contains(out, "line two"))
}

///|
test "r105 md: blockquote with list" {
  assert_true(r105_contains(r105_md("> - a\n"), "<ul>"))
}

///|
test "r105 md: ordered list starting at zero" {
  let out = r105_md("0. a\n1. b\n")
  assert_true(r105_contains(out, "<ol") && r105_contains(out, "a"))
}

///|
test "r105 md: fenced code js" {
  assert_true(r105_contains(r105_md("```js\nconst x = 1;\n```\n"), "const x"))
}

///|
test "r105 md: indented code single line" {
  assert_true(r105_contains(r105_md("    code\n"), "code"))
}

///|
test "r105 md: html div block" {
  assert_true(r105_contains(r105_md("<div>\nhello\n</div>\n"), "hello"))
}

///|
test "r105 md: heading with code span" {
  assert_true(r105_contains(r105_md("# `code`\n"), "<code>code</code>"))
}

///|
test "r105 md: loose list two items" {
  let out = r105_md("- a\n\n- b\n")
  assert_true(r105_contains(out, "a") && r105_contains(out, "b"))
}

///|
test "r105 md: blockquote lazy continuation" {
  let out = r105_md("> one\ntwo\n")
  assert_true(r105_contains(out, "one") && r105_contains(out, "two"))
}

///|
test "r105 md: three paragraphs" {
  let out = r105_md("a\n\nb\n\nc\n")
  assert_true(r105_contains(out, "<p>a</p>") && r105_contains(out, "<p>c</p>"))
}

///|
test "r105 md: heading after list" {
  assert_true(r105_contains(r105_md("- a\n\n# Head\n"), "<h1>Head</h1>"))
}

///|
test "r105 md: empty blockquote" {
  assert_true(r105_contains(r105_md(">\n"), "<blockquote>"))
}

///|
test "r105 md: setext h2 trailing spaces" {
  assert_true(r105_contains(r105_md("Title\n---   \n"), "<h2>Title</h2>"))
}

///|
test "r105 md: fenced code rust" {
  assert_true(r105_contains(r105_md("```rust\nlet x = 1;\n```\n"), "let x"))
}

// ---------- Markdown inline (17) ----------

///|
test "r105 inline: triple emphasis" {
  let out = r105_md("***bold em***\n")
  assert_true(r105_contains(out, "<em>") && r105_contains(out, "<strong>"))
}

///|
test "r105 inline: shortcut reference link" {
  assert_true(
    r105_contains(r105_md("[foo]\n\n[foo]: /url\n"), "<a href=\"/url\">foo</a>"),
  )
}

///|
test "r105 inline: collapsed reference link" {
  assert_true(
    r105_contains(
      r105_md("[foo][]\n\n[foo]: /url\n"),
      "<a href=\"/url\">foo</a>",
    ),
  )
}

///|
test "r105 inline: image alt text" {
  let out = r105_md("![alt text](/img.png)\n")
  assert_true(r105_contains(out, "<img") && r105_contains(out, "alt text"))
}

///|
test "r105 inline: autolink email" {
  assert_true(r105_contains(r105_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r105 inline: escaped asterisk literal" {
  assert_true(r105_contains(r105_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r105 inline: escaped underscore literal" {
  assert_true(r105_contains(r105_md("\\_hi\\_\n"), "_hi_"))
}

///|
test "r105 inline: decimal entity" {
  assert_true(r105_contains(r105_md("&#65;\n"), "A"))
}

///|
test "r105 inline: amp entity" {
  assert_true(r105_contains(r105_md("&amp;\n"), "&amp;"))
}

///|
test "r105 inline: double backtick code span with backtick" {
  assert_true(r105_contains(r105_md("`` ` ``\n"), "`"))
}

///|
test "r105 inline: underscore in word not emphasis" {
  let out = r105_md("foo_bar\n")
  assert_true(r105_contains(out, "foo_bar") && !r105_contains(out, "<em>"))
}

///|
test "r105 inline: link double quoted title" {
  assert_true(r105_contains(r105_md("[t](/u \"Title\")\n"), "Title"))
}

///|
test "r105 inline: link paren title" {
  assert_true(r105_contains(r105_md("[t](/u (Title))\n"), "Title"))
}

///|
test "r105 inline: hard break two spaces" {
  assert_true(r105_contains(r105_md("one  \ntwo\n"), "<br"))
}

///|
test "r105 inline: soft break newline kept" {
  assert_true(r105_contains(r105_md("one\ntwo\n"), "one\ntwo"))
}

///|
test "r105 inline: strikethrough literal in commonmark" {
  assert_true(r105_contains(r105_md("~~x~~\n"), "~~x~~"))
}

///|
test "r105 inline: emphasis inside strong" {
  let out = r105_md("**bold *em* bold**\n")
  assert_true(
    r105_contains(out, "<strong>") && r105_contains(out, "<em>em</em>"),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "r105 gfm: table right align" {
  let out = r105_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(r105_contains(out, "align=\"right\""))
}

///|
test "r105 gfm: table two columns" {
  let out = r105_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(r105_contains(out, "<table"))
}

///|
test "r105 gfm: task list unchecked" {
  assert_true(r105_contains(r105_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r105 gfm: strikethrough with code" {
  assert_true(r105_contains(r105_gfm("~~`code`~~\n"), "<del>"))
}

///|
test "r105 gfm: footnote ref marker present" {
  let out = r105_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r105_contains(out, "fnref"))
}

///|
test "r105 gfm: definition list renders dl" {
  assert_true(r105_contains(r105_deflist("Term\n: definition\n"), "<dl>"))
}

///|
test "r105 gfm: superscript with space" {
  assert_true(r105_contains(r105_sup("x^2^ y\n"), "<sup>2</sup>"))
}

///|
test "r105 gfm: subscript water" {
  assert_true(r105_contains(r105_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r105 gfm: inline math energy" {
  assert_true(r105_contains(r105_math("$E=mc^2$\n"), "E=mc^2"))
}

///|
test "r105 gfm: escaped dollar not math" {
  assert_true(r105_contains(r105_math("\\$5\n"), "$5"))
}

///|
test "r105 gfm: https autolink" {
  assert_true(
    r105_contains(r105_gfm("https://example.com\n"), "https://example.com"),
  )
}

///|
test "r105 gfm: tagfilter escapes title tag" {
  assert_true(r105_contains(r105_gfm("<title>x</title>\n"), "&lt;title"))
}

///|
test "r105 gfm: table cell inline code" {
  let out = r105_gfm("| `c` |\n| --- |\n| 1 |\n")
  assert_true(r105_contains(out, "<code>c</code>"))
}

///|
test "r105 gfm: ordered task list" {
  assert_true(r105_contains(r105_gfm("1. [ ] task\n"), "checkbox"))
}

///|
test "r105 gfm: single tilde strikethrough" {
  assert_true(r105_contains(r105_gfm("~x~\n"), "<del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r105 toml: zero int" {
  assert_true(r105_toml_ok("a = 0\n"))
}

///|
test "r105 toml: int64 max" {
  assert_true(r105_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r105 toml: int64 overflow rejected" {
  assert_true(!r105_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r105 toml: float one point zero" {
  assert_true(r105_toml_ok("a = 1.0\n"))
}

///|
test "r105 toml: negative zero float" {
  assert_true(r105_toml_ok("a = -0.0\n"))
}

///|
test "r105 toml: float small exponent" {
  assert_true(r105_toml_ok("a = 6.626e-34\n"))
}

///|
test "r105 toml: local date" {
  assert_true(r105_toml_ok("a = 1979-05-27\n"))
}

///|
test "r105 toml: local time" {
  assert_true(r105_toml_ok("a = 07:32:00\n"))
}

///|
test "r105 toml: datetime with Z" {
  assert_true(r105_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r105 toml: literal string" {
  assert_true(r105_toml_ok("a = 'literal'\n"))
}

///|
test "r105 toml: multiline basic string" {
  assert_true(r105_toml_ok("a = \"\"\"multiline\"\"\"\n"))
}

///|
test "r105 toml: dotted key in table" {
  assert_true(r105_toml_ok("[a]\nb.c = 1\n"))
}

///|
test "r105 toml: dotted key top level" {
  assert_true(r105_toml_ok("a.b = 1\n"))
}

///|
test "r105 toml: empty array" {
  assert_true(r105_toml_ok("a = []\n"))
}

///|
test "r105 toml: empty inline table" {
  assert_true(r105_toml_ok("a = {}\n"))
}

///|
test "r105 toml: duplicate key rejected" {
  assert_true(!r105_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r105 toml11: escape char alone" {
  assert_true(r105_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r105 toml11: x escape uppercase A" {
  assert_true(r105_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r105 toml11: inline table trailing comma" {
  assert_true(r105_toml11_ok("a = { x = 1, y = 2, }\n"))
}

///|
test "r105 toml11: space datetime with seconds" {
  assert_true(r105_toml11_ok("a = 1979-05-27 07:32:00\n"))
}

///|
test "r105 toml11: multiline inline table" {
  assert_true(r105_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r105 toml11: two x escapes" {
  assert_true(r105_toml11_ok("a = \"\\x41\\x42\"\n"))
}

///|
test "r105 toml11: combined e and x escapes" {
  assert_true(r105_toml11_ok("a = \"\\e\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r105 json: unicode escape e acute" {
  assert_true(r105_json_ok("\"\\u00e9\""))
}

///|
test "r105 json: emoji surrogate pair" {
  assert_true(r105_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r105 json: small exponent" {
  assert_true(r105_json_ok("1.5e-10"))
}

///|
test "r105 json: negative float" {
  assert_true(r105_json_ok("-1.5"))
}

///|
test "r105 json: zero point one" {
  assert_true(r105_json_ok("0.1"))
}

///|
test "r105 json: control escapes" {
  assert_true(r105_json_ok("\"\\b\\f\\n\\r\\t\""))
}

///|
test "r105 json: nested object in array" {
  assert_true(r105_json_ok("{\"a\": [1, {\"b\": 2}]}"))
}

///|
test "r105 json: four nested arrays" {
  assert_true(r105_json_ok("[[[[1]]]]"))
}

///|
test "r105 json: two values rejected" {
  assert_true(!r105_json_ok("\"a\" \"b\""))
}

///|
test "r105 json: trailing comma rejected" {
  assert_true(!r105_json_ok("[1,]"))
}

///|
test "r105 json: single quotes rejected" {
  assert_true(!r105_json_ok("{'a': 1}"))
}

///|
test "r105 json: leading zero rejected" {
  assert_true(!r105_json_ok("01"))
}

///|
test "r105 json: NaN rejected" {
  assert_true(!r105_json_ok("NaN"))
}

///|
test "r105 json: Infinity rejected" {
  assert_true(!r105_json_ok("Infinity"))
}

// ---------- JSON Schema (11) ----------

///|
test "r105 schema: type string ok" {
  assert_true(r105_schema_ok("\"abc\"", "{\"type\": \"string\"}"))
}

///|
test "r105 schema: type string fails for number" {
  assert_true(!r105_schema_ok("5", "{\"type\": \"string\"}"))
}

///|
test "r105 schema: minimum ok" {
  assert_true(r105_schema_ok("10", "{\"minimum\": 5}"))
}

///|
test "r105 schema: maximum fails" {
  assert_true(!r105_schema_ok("10", "{\"maximum\": 5}"))
}

///|
test "r105 schema: minLength ok" {
  assert_true(r105_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "r105 schema: maxLength fails" {
  assert_true(!r105_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"))
}

///|
test "r105 schema: required ok" {
  assert_true(r105_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r105 schema: required fails" {
  assert_true(!r105_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r105 schema: enum ok" {
  assert_true(r105_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r105 schema: enum fails" {
  assert_true(!r105_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r105 schema: const ok" {
  assert_true(r105_schema_ok("42", "{\"const\": 42}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r105 conv: json int to toml" {
  assert_true(r105_contains(r105_j2t("{\"a\": 42}"), "42"))
}

///|
test "r105 conv: json bool to toml" {
  assert_true(r105_contains(r105_j2t("{\"a\": true}"), "true"))
}

///|
test "r105 conv: json null to toml errors" {
  assert_eq(r105_j2t("{\"a\": null}"), "ERR")
}

///|
test "r105 conv: toml bool to json" {
  assert_true(r105_contains(r105_t2j("a = true\n"), "true"))
}

///|
test "r105 conv: toml array to json" {
  assert_true(r105_contains(r105_t2j("a = [1, 2, 3]\n"), "1"))
}

///|
test "r105 conv: toml datetime to json string" {
  assert_true(
    r105_contains(r105_t2j("a = 1979-05-27T07:32:00Z\n"), "1979-05-27"),
  )
}

// ---------- Tools (16) ----------

///|
test "r105 tools: lint heading jump" {
  assert_true(r105_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r105 tools: lint table columns" {
  assert_true(
    r105_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r105 tools: lint undefined footnote" {
  assert_true(r105_has_rule(@moonmark.lint("text[^x]\n"), "undefined-footnote"))
}

///|
test "r105 tools: lint clean doc" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r105 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r105 tools: slugify double space" {
  assert_eq(@moonmark.slugify("A  B"), "a--b")
}

///|
test "r105 tools: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n# B\n").length(), 2)
}

///|
test "r105 tools: diff identical one unchanged" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(unchanged, 1)
}

///|
test "r105 tools: stream three feeds concat equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let p1 = @moonmark.stream_feed(s, "# T\n\n")
  let p2 = @moonmark.stream_feed(s, "para one\n")
  let p3 = @moonmark.stream_feed(s, "para two\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(p1 + p2 + p3 + tail, r105_md("# T\n\npara one\npara two\n"))
}

///|
test "r105 tools: regex dot wildcard" {
  assert_true(r105_regex("a.c", "abc"))
}

///|
test "r105 tools: regex anchor fails" {
  assert_true(!r105_regex("^b", "abc"))
}

///|
test "r105 tools: regex plus repeat" {
  assert_true(r105_regex("z+", "zzz"))
}

///|
test "r105 tools: plain text bold" {
  assert_true(
    r105_contains(@moonmark.to_plain_text("**bold** and *em*\n"), "bold"),
  )
}

///|
test "r105 tools: latex heading" {
  assert_true(r105_contains(@moonmark.to_latex("# Title\n"), "Title"))
}

///|
test "r105 tools: render page has html" {
  assert_true(r105_contains(@moonmark.render_page("text\n", "T"), "<html"))
}

///|
test "r105 tools: analyze three words" {
  assert_eq(@moonmark.analyze_document("one two three\n").words, 3)
}
