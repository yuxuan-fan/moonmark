/// Round-104 tests (small round): expand the suite past 8600 by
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
fn r104_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r104_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r104_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r104_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r104_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r104_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r104_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r104_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r104_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r104_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r104_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r104_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r104_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r104_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r104_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r104_nested_arrays(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s = s + "["
  }
  for _ in 0..<n {
    s = s + "]"
  }
  s
}

// ---------- Markdown blocks (20) ----------

///|
test "r104 md: h3 heading" {
  assert_true(r104_contains(r104_md("### three\n"), "<h3>three</h3>"))
}

///|
test "r104 md: h4 heading" {
  assert_true(r104_contains(r104_md("#### four\n"), "<h4>four</h4>"))
}

///|
test "r104 md: h5 heading" {
  assert_true(r104_contains(r104_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r104 md: setext h1 trailing spaces" {
  assert_true(r104_contains(r104_md("Big\n===  \n"), "<h1>Big</h1>"))
}

///|
test "r104 md: setext h2 trailing spaces" {
  assert_true(r104_contains(r104_md("Small\n---  \n"), "<h2>Small</h2>"))
}

///|
test "r104 md: underscore thematic break" {
  assert_true(r104_contains(r104_md("___\n"), "<hr"))
}

///|
test "r104 md: empty doc renders empty" {
  assert_eq(r104_md(""), "")
}

///|
test "r104 md: paragraph trailing spaces kept out" {
  assert_true(r104_contains(r104_md("hello   \n"), "<p>hello</p>"))
}

///|
test "r104 md: double nested blockquote" {
  assert_true(r104_contains(r104_md("> > deep\n"), "deep"))
}

///|
test "r104 md: blockquote with list" {
  let out = r104_md("> - a\n> - b\n")
  assert_true(r104_contains(out, "<ul>") && r104_contains(out, "a"))
}

///|
test "r104 md: unordered list plus marker" {
  assert_true(r104_contains(r104_md("+ a\n+ b\n"), "<ul>"))
}

///|
test "r104 md: ordered list starting at three" {
  let out = r104_md("3. a\n4. b\n")
  assert_true(r104_contains(out, "<ol") && r104_contains(out, "a"))
}

///|
test "r104 md: fenced code tilde" {
  assert_true(r104_contains(r104_md("~~~\ncode\n~~~\n"), "code"))
}

///|
test "r104 md: fenced code language and content" {
  let out = r104_md("```python\nprint(1)\n```\n")
  assert_true(r104_contains(out, "print(1)"))
}

///|
test "r104 md: indented code two lines" {
  let out = r104_md("    line1\n    line2\n")
  assert_true(r104_contains(out, "line1") && r104_contains(out, "line2"))
}

///|
test "r104 md: html comment block" {
  assert_true(r104_contains(r104_md("<!-- note -->\n"), "note"))
}

///|
test "r104 md: heading with inline emphasis" {
  assert_true(r104_contains(r104_md("# *hi*\n"), "<em>hi</em>"))
}

///|
test "r104 md: nested list" {
  let out = r104_md("- a\n  - b\n")
  assert_true(r104_contains(out, "a") && r104_contains(out, "b"))
}

///|
test "r104 md: two blockquotes" {
  let out = r104_md("> one\n\n> two\n")
  assert_true(r104_contains(out, "one") && r104_contains(out, "two"))
}

///|
test "r104 md: paragraph then heading" {
  let out = r104_md("text\n\n# Head\n")
  assert_true(r104_contains(out, "<h1>Head</h1>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r104 inline: underscore strong" {
  assert_true(r104_contains(r104_md("__strong__\n"), "<strong>strong</strong>"))
}

///|
test "r104 inline: double backtick code span" {
  assert_true(r104_contains(r104_md("``code `x` ``\n"), "code `x`"))
}

///|
test "r104 inline: link single quoted title" {
  assert_true(r104_contains(r104_md("[text](/url 'Title')\n"), "Title"))
}

///|
test "r104 inline: image with title" {
  let out = r104_md("![alt](/img.png \"T\")\n")
  assert_true(r104_contains(out, "<img") && r104_contains(out, "T"))
}

///|
test "r104 inline: full reference link" {
  assert_true(
    r104_contains(
      r104_md("[text][ref]\n\n[ref]: /url\n"),
      "<a href=\"/url\">text</a>",
    ),
  )
}

///|
test "r104 inline: reference label case insensitive" {
  assert_true(
    r104_contains(r104_md("[FOO]\n\n[foo]: /url\n"), "<a href=\"/url\">FOO</a>"),
  )
}

///|
test "r104 inline: autolink with port" {
  assert_true(r104_contains(r104_md("<http://example.com:8080/x>\n"), "8080"))
}

///|
test "r104 inline: escaped backslash is literal" {
  assert_true(r104_contains(r104_md("a \\\\ b\n"), "a \\ b"))
}

///|
test "r104 inline: escaped backtick is literal" {
  assert_true(r104_contains(r104_md("\\`code\\`\n"), "`code`"))
}

///|
test "r104 inline: hex entity" {
  assert_true(r104_contains(r104_md("&#x41;\n"), "A"))
}

///|
test "r104 inline: copy entity renders char" {
  assert_true(r104_contains(r104_md("&copy;\n"), "©"))
}

///|
test "r104 inline: hard break backslash newline" {
  assert_true(r104_contains(r104_md("one\\\ntwo\n"), "<br"))
}

///|
test "r104 inline: emphasis around link" {
  let out = r104_md("*[text](/url)*\n")
  assert_true(r104_contains(out, "<em>") && r104_contains(out, "<a href"))
}

///|
test "r104 inline: emphasis inside link text" {
  assert_true(r104_contains(r104_md("[*em*](/url)\n"), "<em>em</em>"))
}

///|
test "r104 inline: tilde literal in commonmark" {
  assert_true(r104_contains(r104_md("~a~\n"), "~a~"))
}

///|
test "r104 inline: nested emphasis" {
  let out = r104_md("**bold *and* em**\n")
  assert_true(r104_contains(out, "<strong>") && r104_contains(out, "and"))
}

///|
test "r104 inline: intra word underscore not emphasis" {
  let out = r104_md("foo_bar_baz\n")
  assert_true(r104_contains(out, "foo_bar_baz") && !r104_contains(out, "<em>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r104 gfm: table left align" {
  let out = r104_gfm("| a |\n| :--- |\n| 1 |\n")
  assert_true(r104_contains(out, "align=\"left\""))
}

///|
test "r104 gfm: table center align" {
  let out = r104_gfm("| a |\n| :---: |\n| 1 |\n")
  assert_true(r104_contains(out, "align=\"center\""))
}

///|
test "r104 gfm: table escaped pipe" {
  let out = r104_gfm("| a \\| b |\n| --- |\n| 1 \\| 2 |\n")
  assert_true(r104_contains(out, "a | b"))
}

///|
test "r104 gfm: task list uppercase X" {
  assert_true(r104_contains(r104_gfm("- [X] done\n"), "checked"))
}

///|
test "r104 gfm: strikethrough nested emphasis" {
  assert_true(r104_contains(r104_gfm("~~**bold**~~\n"), "<del>"))
}

///|
test "r104 gfm: unreferenced footnote consumed" {
  let out = r104_gfm("text\n\n[^1]: note\n")
  assert_true(!r104_contains(out, "note"))
}

///|
test "r104 gfm: definition list multiple definitions" {
  let out = r104_deflist("Term\n: def one\n: def two\n")
  assert_true(r104_contains(out, "def one") && r104_contains(out, "def two"))
}

///|
test "r104 gfm: superscript multi chars" {
  assert_true(r104_contains(r104_sup("x^abc^\n"), "<sup>abc</sup>"))
}

///|
test "r104 gfm: subscript co2" {
  assert_true(r104_contains(r104_sub("CO~2~\n"), "<sub>2</sub>"))
}

///|
test "r104 gfm: inline math subscript" {
  assert_true(r104_contains(r104_math("$x_2$\n"), "x_2"))
}

///|
test "r104 gfm: display math multiline" {
  let out = r104_math("$$\nx^2 + y^2\n$$\n")
  assert_true(r104_contains(out, "x^2"))
}

///|
test "r104 gfm: dollar in code span not math" {
  assert_true(r104_contains(r104_math("`$x$`\n"), "$x$"))
}

///|
test "r104 gfm: www autolink with path" {
  assert_true(
    r104_contains(r104_gfm("www.example.com/path\n"), "www.example.com/path"),
  )
}

///|
test "r104 gfm: email autolink" {
  assert_true(r104_contains(r104_gfm("mail me a@b.com\n"), "a@b.com"))
}

///|
test "r104 gfm: footnote backref present" {
  let out = r104_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r104_contains(out, "fnref"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r104 toml: plus one int" {
  assert_true(r104_toml_ok("a = +1\n"))
}

///|
test "r104 toml: hex int" {
  assert_true(r104_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r104 toml: octal int" {
  assert_true(r104_toml_ok("a = 0o755\n"))
}

///|
test "r104 toml: binary int" {
  assert_true(r104_toml_ok("a = 0b1010\n"))
}

///|
test "r104 toml: underscore int" {
  assert_true(r104_toml_ok("a = 1_000\n"))
}

///|
test "r104 toml: inf" {
  assert_true(r104_toml_ok("a = inf\n"))
}

///|
test "r104 toml: negative inf" {
  assert_true(r104_toml_ok("a = -inf\n"))
}

///|
test "r104 toml: nan" {
  assert_true(r104_toml_ok("a = nan\n"))
}

///|
test "r104 toml: multiline literal string" {
  assert_true(r104_toml_ok("a = '''\nhello\n'''\n"))
}

///|
test "r104 toml: array of tables" {
  assert_true(r104_toml_ok("[[products]]\nname = \"a\"\n"))
}

///|
test "r104 toml: nested table" {
  assert_true(r104_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r104 toml: quoted key with spaces" {
  assert_true(r104_toml_ok("\"key with spaces\" = 1\n"))
}

///|
test "r104 toml: integer key" {
  assert_true(r104_toml_ok("1234 = \"x\"\n"))
}

///|
test "r104 toml: float exponent" {
  assert_true(r104_toml_ok("a = 5e+22\n"))
}

///|
test "r104 toml: local datetime" {
  assert_true(r104_toml_ok("a = 1979-05-27T07:32:00\n"))
}

///|
test "r104 toml: duplicate table rejected" {
  assert_true(!r104_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r104 toml11: combined x escapes" {
  assert_true(r104_toml11_ok("a = \"\\x4A\\x42\"\n"))
}

///|
test "r104 toml11: escape e in text" {
  assert_true(r104_toml11_ok("a = \"x\\ey\"\n"))
}

///|
test "r104 toml11: newline alone does not separate entries" {
  assert_true(!r104_toml11_ok("a = {\nx = 1\ny = 2\n}\n"))
}

///|
test "r104 toml11: comment before closing brace" {
  assert_true(r104_toml11_ok("a = { x = 1, # done\n}\n"))
}

///|
test "r104 toml11: space separated datetime no seconds" {
  assert_true(r104_toml11_ok("a = 1979-05-27 07:32\n"))
}

///|
test "r104 toml11: comment only line in inline table" {
  assert_true(r104_toml11_ok("a = {\n# comment\n x = 1\n}\n"))
}

///|
test "r104 toml11: lowercase x escape" {
  assert_true(r104_toml11_ok("a = \"\\x6a\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r104 json: unicode escape" {
  assert_true(r104_json_ok("\"\\u0041\""))
}

///|
test "r104 json: surrogate pair" {
  assert_true(r104_json_ok("\"\\uD834\\uDD1E\""))
}

///|
test "r104 json: lone surrogate rejected" {
  assert_true(!r104_json_ok("\"\\uD800\""))
}

///|
test "r104 json: raw newline in string rejected" {
  assert_true(!r104_json_ok("\"a\nb\""))
}

///|
test "r104 json: exponent 1e10" {
  assert_true(r104_json_ok("1e10"))
}

///|
test "r104 json: negative zero" {
  assert_true(r104_json_ok("-0"))
}

///|
test "r104 json: capital E exponent" {
  assert_true(r104_json_ok("1E5"))
}

///|
test "r104 json: empty string" {
  assert_true(r104_json_ok("\"\""))
}

///|
test "r104 json: 500 nested arrays parse" {
  assert_true(r104_json_ok(r104_nested_arrays(500)))
}

///|
test "r104 json: trailing content rejected" {
  assert_true(!r104_json_ok("{\"a\": 1} x"))
}

///|
test "r104 json: unclosed array rejected" {
  assert_true(!r104_json_ok("[1, 2"))
}

///|
test "r104 json: missing value rejected" {
  assert_true(!r104_json_ok("{\"a\":}"))
}

///|
test "r104 json: truncated true rejected" {
  assert_true(!r104_json_ok("tru"))
}

///|
test "r104 json: plus number rejected" {
  assert_true(!r104_json_ok("+1"))
}

// ---------- JSON Schema (11) ----------

///|
test "r104 schema: type array ok for number" {
  assert_true(r104_schema_ok("5", "{\"type\": [\"string\", \"number\"]}"))
}

///|
test "r104 schema: exclusiveMinimum fails" {
  assert_true(!r104_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r104 schema: exclusiveMaximum ok" {
  assert_true(r104_schema_ok("5", "{\"exclusiveMaximum\": 6}"))
}

///|
test "r104 schema: minItems fails" {
  assert_true(!r104_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r104 schema: uniqueItems fails on duplicate" {
  assert_true(!r104_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
}

///|
test "r104 schema: contains ok" {
  assert_true(r104_schema_ok("[1, 2]", "{\"contains\": {\"const\": 2}}"))
}

///|
test "r104 schema: pattern ok" {
  assert_true(r104_schema_ok("\"abc\"", "{\"pattern\": \"^[a-z]+$\"}"))
}

///|
test "r104 schema: pattern fails" {
  assert_true(!r104_schema_ok("\"ABC\"", "{\"pattern\": \"^[a-z]+$\"}"))
}

///|
test "r104 schema: dependentRequired fails" {
  assert_true(
    !r104_schema_ok("{\"a\": 1}", "{\"dependentRequired\": {\"a\": [\"b\"]}}"),
  )
}

///|
test "r104 schema: if then else ok" {
  assert_true(
    r104_schema_ok(
      "5", "{\"if\": {\"minimum\": 1}, \"then\": {\"maximum\": 10}, \"else\": {\"minimum\": 100}}",
    ),
  )
}

///|
test "r104 schema: boolean schema false fails" {
  assert_true(!r104_schema_ok("5", "false"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r104 conv: json string to toml" {
  assert_true(r104_contains(r104_j2t("{\"a\": \"hi\"}"), "hi"))
}

///|
test "r104 conv: json float to toml" {
  assert_true(r104_contains(r104_j2t("{\"a\": 3.14}"), "3.14"))
}

///|
test "r104 conv: json nested object to toml" {
  assert_true(r104_contains(r104_j2t("{\"a\": {\"b\": 1}}"), "[a]"))
}

///|
test "r104 conv: json array to toml" {
  assert_true(r104_contains(r104_j2t("{\"a\": [1, 2]}"), "[1, 2]"))
}

///|
test "r104 conv: toml string to json" {
  assert_true(r104_contains(r104_t2j("a = \"hi\"\n"), "hi"))
}

///|
test "r104 conv: toml inf to json errors" {
  assert_eq(r104_t2j("a = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r104 tools: lint empty link" {
  assert_true(r104_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r104 tools: lint unclosed code fence" {
  assert_true(
    r104_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r104 tools: lint undefined ref" {
  assert_true(r104_has_rule(@moonmark.lint("[foo][bar]\n"), "undefined-ref"))
}

///|
test "r104 tools: lint clean table doc" {
  assert_eq(@moonmark.lint("| a |\n| --- |\n| 1 |\n").length(), 0)
}

///|
test "r104 tools: slugify keeps chinese" {
  assert_true(r104_contains(@moonmark.slugify("你好世界"), "你好"))
}

///|
test "r104 tools: slugify lowercases" {
  assert_eq(@moonmark.slugify("Hello"), "hello")
}

///|
test "r104 tools: toc three levels" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n### C\n").length(), 3)
}

///|
test "r104 tools: diff changed heading" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# B\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r104 tools: stream two feeds concat equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let p1 = @moonmark.stream_feed(s, "# A\n\n")
  let p2 = @moonmark.stream_feed(s, "text\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(p1 + p2 + tail, r104_md("# A\n\ntext\n"))
}

///|
test "r104 tools: regex alternation" {
  assert_true(r104_regex("cat|dog", "dog"))
}

///|
test "r104 tools: regex group repeat" {
  assert_true(r104_regex("(ab)+", "abab"))
}

///|
test "r104 tools: regex invalid pattern errors" {
  assert_true(!r104_regex("[", "x"))
}

///|
test "r104 tools: plain text heading double newline" {
  assert_true(
    r104_contains(@moonmark.to_plain_text("# Hi\n\nbody\n"), "Hi\n\n"),
  )
}

///|
test "r104 tools: latex list" {
  assert_true(r104_contains(@moonmark.to_latex("- a\n- b\n"), "a"))
}

///|
test "r104 tools: render page has html tag" {
  assert_true(
    r104_contains(@moonmark.render_page("# Hi\n", "My Title 2"), "<html"),
  )
}

///|
test "r104 tools: analyze document word count" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}
