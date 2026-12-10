/// Round-106 tests (small round): expand the suite past 8900 by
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
fn r106_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r106_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r106_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r106_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r106_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r106_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r106_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r106_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r106_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r106_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r106_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r106_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r106_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r106_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r106_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r106 md: h3 heading" {
  assert_true(r106_contains(r106_md("### three\n"), "<h3>three</h3>"))
}

///|
test "r106 md: h4 heading" {
  assert_true(r106_contains(r106_md("#### four\n"), "<h4>four</h4>"))
}

///|
test "r106 md: h5 heading" {
  assert_true(r106_contains(r106_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r106 md: setext h1 multiple equals" {
  assert_true(r106_contains(r106_md("Title\n===\n"), "<h1>Title</h1>"))
}

///|
test "r106 md: setext h1 trailing spaces" {
  assert_true(r106_contains(r106_md("Title\n===   \n"), "<h1>Title</h1>"))
}

///|
test "r106 md: underscore thematic break" {
  assert_true(r106_contains(r106_md("___\n"), "<hr"))
}

///|
test "r106 md: thematic break after paragraph" {
  let out = r106_md("para\n\n---\n")
  assert_true(r106_contains(out, "para") && r106_contains(out, "<hr"))
}

///|
test "r106 md: paragraph trailing spaces" {
  assert_true(r106_contains(r106_md("text   \n"), "text"))
}

///|
test "r106 md: nested blockquote" {
  assert_true(r106_contains(r106_md(">> deep\n"), "deep"))
}

///|
test "r106 md: blockquote two paragraphs" {
  let out = r106_md("> a\n>\n> b\n")
  assert_true(r106_contains(out, "a") && r106_contains(out, "b"))
}

///|
test "r106 md: blockquote two lines" {
  let out = r106_md("> one\n> two\n")
  assert_true(r106_contains(out, "one") && r106_contains(out, "two"))
}

///|
test "r106 md: ordered list start five" {
  let out = r106_md("5. a\n6. b\n")
  assert_true(r106_contains(out, "<ol") && r106_contains(out, "a"))
}

///|
test "r106 md: tight list three items" {
  let out = r106_md("- a\n- b\n- c\n")
  assert_true(
    r106_contains(out, "a") &&
    r106_contains(out, "b") &&
    r106_contains(out, "c"),
  )
}

///|
test "r106 md: list inside blockquote" {
  assert_true(r106_contains(r106_md("> - a\n> - b\n"), "<ul>"))
}

///|
test "r106 md: fenced code python" {
  assert_true(r106_contains(r106_md("```python\nprint(1)\n```\n"), "print(1)"))
}

///|
test "r106 md: code block after paragraph" {
  let out = r106_md("text\n\n```\ncode\n```\n")
  assert_true(r106_contains(out, "text") && r106_contains(out, "code"))
}

///|
test "r106 md: indented code two lines" {
  let out = r106_md("    a\n    b\n")
  assert_true(r106_contains(out, "a") && r106_contains(out, "b"))
}

///|
test "r106 md: html comment block" {
  assert_true(r106_contains(r106_md("<!-- hi -->\n"), "hi"))
}

///|
test "r106 md: heading with emphasis" {
  assert_true(r106_contains(r106_md("# *em* title\n"), "<em>em</em>"))
}

///|
test "r106 md: empty document no paragraph" {
  assert_true(!r106_contains(r106_md(""), "<p>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r106 inline: underscore emphasis" {
  assert_true(r106_contains(r106_md("_em_\n"), "<em>em</em>"))
}

///|
test "r106 inline: double underscore strong" {
  assert_true(r106_contains(r106_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r106 inline: code span with spaces" {
  assert_true(r106_contains(r106_md("` code `\n"), "<code>code</code>"))
}

///|
test "r106 inline: double backtick code span" {
  assert_true(r106_contains(r106_md("`` `x` ``\n"), "`x`"))
}

///|
test "r106 inline: autolink https" {
  assert_true(
    r106_contains(r106_md("<https://example.com>\n"), "https://example.com"),
  )
}

///|
test "r106 inline: hex entity" {
  assert_true(r106_contains(r106_md("&#x41;\n"), "A"))
}

///|
test "r106 inline: lt entity" {
  assert_true(r106_contains(r106_md("&lt;\n"), "&lt;"))
}

///|
test "r106 inline: escaped backslash literal" {
  assert_true(r106_contains(r106_md("\\\\\n"), "\\"))
}

///|
test "r106 inline: escaped backtick literal" {
  assert_true(r106_contains(r106_md("\\`x\\`\n"), "`x`"))
}

///|
test "r106 inline: link single quoted title" {
  assert_true(r106_contains(r106_md("[t](/u 'Title')\n"), "Title"))
}

///|
test "r106 inline: image with title" {
  let out = r106_md("![alt](/img.png \"Pic\")\n")
  assert_true(r106_contains(out, "<img") && r106_contains(out, "Pic"))
}

///|
test "r106 inline: emphasis across newline" {
  assert_true(r106_contains(r106_md("*a\nb*\n"), "<em>"))
}

///|
test "r106 inline: strong inside emphasis" {
  assert_true(
    r106_contains(r106_md("*em **strong** em*\n"), "<strong>strong</strong>"),
  )
}

///|
test "r106 inline: link reference case insensitive" {
  assert_true(r106_contains(r106_md("[FOO]\n\n[foo]: /url\n"), "/url"))
}

///|
test "r106 inline: autolink email plus" {
  assert_true(r106_contains(r106_md("<a+b@c.com>\n"), "a+b@c.com"))
}

///|
test "r106 inline: hard break backslash" {
  assert_true(r106_contains(r106_md("one\\\ntwo\n"), "<br"))
}

///|
test "r106 inline: emphasis inside strong reverse" {
  let out = r106_md("**bold *em* bold**\n")
  assert_true(
    r106_contains(out, "<strong>") && r106_contains(out, "<em>em</em>"),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "r106 gfm: table left align" {
  let out = r106_gfm("| a |\n| :--- |\n| 1 |\n")
  assert_true(r106_contains(out, "align=\"left\""))
}

///|
test "r106 gfm: table center align" {
  let out = r106_gfm("| a |\n| :---: |\n| 1 |\n")
  assert_true(r106_contains(out, "align=\"center\""))
}

///|
test "r106 gfm: task list checked" {
  assert_true(r106_contains(r106_gfm("- [x] done\n"), "checkbox"))
}

///|
test "r106 gfm: strikethrough with emphasis" {
  let out = r106_gfm("~~*em*~~\n")
  assert_true(r106_contains(out, "<del>") && r106_contains(out, "<em>"))
}

///|
test "r106 gfm: footnote single ref" {
  let out = r106_gfm("a[^n]\n\n[^n]: note\n")
  assert_true(r106_contains(out, "fnref"))
}

///|
test "r106 gfm: definition list two definitions" {
  assert_true(r106_contains(r106_deflist("Term\n: one\n: two\n"), "<dl>"))
}

///|
test "r106 gfm: superscript single letter" {
  assert_true(r106_contains(r106_sup("a^b^\n"), "<sup>b</sup>"))
}

///|
test "r106 gfm: subscript co2" {
  assert_true(r106_contains(r106_sub("CO~2~\n"), "<sub>2</sub>"))
}

///|
test "r106 gfm: display math" {
  assert_true(r106_contains(r106_math("$$a+b$$\n"), "a+b"))
}

///|
test "r106 gfm: www autolink" {
  assert_true(r106_contains(r106_gfm("www.example.com\n"), "www.example.com"))
}

///|
test "r106 gfm: tagfilter escapes style tag" {
  assert_true(r106_contains(r106_gfm("<style>x</style>\n"), "&lt;style"))
}

///|
test "r106 gfm: table header only" {
  assert_true(r106_contains(r106_gfm("| a |\n| --- |\n"), "<table"))
}

///|
test "r106 gfm: ordered task list checked" {
  assert_true(r106_contains(r106_gfm("1. [x] done\n"), "checkbox"))
}

///|
test "r106 gfm: strikethrough with spaces" {
  assert_true(r106_contains(r106_gfm("~~a b~~\n"), "<del>"))
}

///|
test "r106 gfm: dollar amounts not math" {
  assert_true(r106_contains(r106_math("$5 and $10\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r106 toml: negative int" {
  assert_true(r106_toml_ok("a = -42\n"))
}

///|
test "r106 toml: plus int" {
  assert_true(r106_toml_ok("a = +99\n"))
}

///|
test "r106 toml: float exponent no dot" {
  assert_true(r106_toml_ok("a = 1e6\n"))
}

///|
test "r106 toml: float pi" {
  assert_true(r106_toml_ok("a = 3.14\n"))
}

///|
test "r106 toml: inf" {
  assert_true(r106_toml_ok("a = inf\n"))
}

///|
test "r106 toml: nan" {
  assert_true(r106_toml_ok("a = nan\n"))
}

///|
test "r106 toml: bool false" {
  assert_true(r106_toml_ok("a = false\n"))
}

///|
test "r106 toml: array of strings" {
  assert_true(r106_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r106 toml: nested array" {
  assert_true(r106_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r106 toml: array of tables" {
  assert_true(r106_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r106 toml: dotted table header" {
  assert_true(r106_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r106 toml: multiline literal string" {
  assert_true(r106_toml_ok("a = '''multi\nline'''\n"))
}

///|
test "r106 toml: basic string escape quote" {
  assert_true(r106_toml_ok("a = \"a\\\"b\"\n"))
}

///|
test "r106 toml: datetime space separator" {
  assert_true(r106_toml_ok("a = 1979-05-27 07:32:00\n"))
}

///|
test "r106 toml: duplicate table rejected" {
  assert_true(!r106_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r106 toml: bare key with digits" {
  assert_true(r106_toml_ok("a1 = 1\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r106 toml11: x escape del" {
  assert_true(r106_toml11_ok("a = \"\\x7f\"\n"))
}

///|
test "r106 toml11: inline table comment" {
  assert_true(r106_toml11_ok("a = { x = 1, # c\n y = 2 }\n"))
}

///|
test "r106 toml11: local time no seconds" {
  assert_true(r106_toml11_ok("a = 07:32\n"))
}

///|
test "r106 toml11: datetime no seconds with Z" {
  assert_true(r106_toml11_ok("a = 1979-05-27T07:32Z\n"))
}

///|
test "r106 toml11: inline table trailing comma newline" {
  assert_true(r106_toml11_ok("a = { x = 1,\n}\n"))
}

///|
test "r106 toml11: three x escapes" {
  assert_true(r106_toml11_ok("a = \"\\x41\\x42\\x43\"\n"))
}

///|
test "r106 toml11: e escape with text" {
  assert_true(r106_toml11_ok("a = \"a\\eb\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r106 json: true literal" {
  assert_true(r106_json_ok("true"))
}

///|
test "r106 json: false literal" {
  assert_true(r106_json_ok("false"))
}

///|
test "r106 json: null literal" {
  assert_true(r106_json_ok("null"))
}

///|
test "r106 json: zero" {
  assert_true(r106_json_ok("0"))
}

///|
test "r106 json: negative zero" {
  assert_true(r106_json_ok("-0"))
}

///|
test "r106 json: big exponent" {
  assert_true(r106_json_ok("1e100"))
}

///|
test "r106 json: unicode escape capital A" {
  assert_true(r106_json_ok("\"\\u0041\""))
}

///|
test "r106 json: empty object in object" {
  assert_true(r106_json_ok("{\"a\": {}}"))
}

///|
test "r106 json: nested empty array" {
  assert_true(r106_json_ok("[[]]"))
}

///|
test "r106 json: whitespace around array" {
  assert_true(r106_json_ok("  [1, 2]  "))
}

///|
test "r106 json: missing comma rejected" {
  assert_true(!r106_json_ok("[1 2]"))
}

///|
test "r106 json: missing value rejected" {
  assert_true(!r106_json_ok("{\"a\":}"))
}

///|
test "r106 json: unterminated string rejected" {
  assert_true(!r106_json_ok("\"abc"))
}

///|
test "r106 json: trailing dot rejected" {
  assert_true(!r106_json_ok("1."))
}

// ---------- JSON Schema (11) ----------

///|
test "r106 schema: type integer ok" {
  assert_true(r106_schema_ok("5", "{\"type\": \"integer\"}"))
}

///|
test "r106 schema: type integer fails for float" {
  assert_true(!r106_schema_ok("1.5", "{\"type\": \"integer\"}"))
}

///|
test "r106 schema: type array ok" {
  assert_true(r106_schema_ok("[1, 2]", "{\"type\": \"array\"}"))
}

///|
test "r106 schema: type boolean fails for number" {
  assert_true(!r106_schema_ok("1", "{\"type\": \"boolean\"}"))
}

///|
test "r106 schema: minItems ok" {
  assert_true(r106_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "r106 schema: maxItems fails" {
  assert_true(!r106_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r106 schema: pattern ok" {
  assert_true(r106_schema_ok("\"abc\"", "{\"pattern\": \"a.c\"}"))
}

///|
test "r106 schema: pattern fails" {
  assert_true(!r106_schema_ok("\"xyz\"", "{\"pattern\": \"a.c\"}"))
}

///|
test "r106 schema: allOf ok" {
  assert_true(
    r106_schema_ok(
      "5", "{\"allOf\": [{\"type\": \"integer\"}, {\"minimum\": 1}]}",
    ),
  )
}

///|
test "r106 schema: oneOf fails when both match" {
  assert_true(
    !r106_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"integer\"}, {\"minimum\": 1}]}",
    ),
  )
}

///|
test "r106 schema: not ok" {
  assert_true(r106_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r106 conv: json float to toml" {
  assert_true(r106_contains(r106_j2t("{\"a\": 1.5}"), "1.5"))
}

///|
test "r106 conv: json string to toml" {
  assert_true(r106_contains(r106_j2t("{\"a\": \"hello\"}"), "hello"))
}

///|
test "r106 conv: json array to toml" {
  assert_true(r106_contains(r106_j2t("{\"a\": [1, 2]}"), "1"))
}

///|
test "r106 conv: toml int to json" {
  assert_true(r106_contains(r106_t2j("a = 42\n"), "42"))
}

///|
test "r106 conv: toml string to json" {
  assert_true(r106_contains(r106_t2j("a = \"hello\"\n"), "hello"))
}

///|
test "r106 conv: toml inf to json errors" {
  assert_eq(r106_t2j("a = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r106 tools: lint empty link" {
  assert_true(r106_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r106 tools: lint undefined ref" {
  assert_true(r106_has_rule(@moonmark.lint("[foo][bar]\n"), "undefined-ref"))
}

///|
test "r106 tools: lint unclosed code fence" {
  assert_true(
    r106_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r106 tools: slugify three words" {
  assert_eq(@moonmark.slugify("a b c"), "a-b-c")
}

///|
test "r106 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r106 tools: toc one heading" {
  assert_eq(@moonmark.table_of_contents("# A\n").length(), 1)
}

///|
test "r106 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_true(changed >= 1)
}

///|
test "r106 tools: stream two feeds concat equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let p1 = @moonmark.stream_feed(s, "# T\n\n")
  let p2 = @moonmark.stream_feed(s, "para one\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(p1 + p2 + tail, r106_md("# T\n\npara one\n"))
}

///|
test "r106 tools: regex char class digits" {
  assert_true(r106_regex("[0-9]+", "abc123"))
}

///|
test "r106 tools: regex no match" {
  assert_true(!r106_regex("z", "abc"))
}

///|
test "r106 tools: plain text heading" {
  assert_true(r106_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r106 tools: latex bold" {
  assert_true(r106_contains(@moonmark.to_latex("**bold**\n"), "bold"))
}

///|
test "r106 tools: render page title" {
  assert_true(
    r106_contains(@moonmark.render_page("x\n", "My Title"), "My Title"),
  )
}

///|
test "r106 tools: analyze two words" {
  assert_eq(@moonmark.analyze_document("one two\n").words, 2)
}

///|
test "r106 tools: plain text link text" {
  assert_true(r106_contains(@moonmark.to_plain_text("[t](/u)\n"), "t"))
}

///|
test "r106 tools: latex code span" {
  assert_true(r106_contains(@moonmark.to_latex("`code`\n"), "code"))
}
