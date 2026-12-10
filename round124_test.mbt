/// Round-124 tests (small round): expand the suite past 11100 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r124_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r124_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r124_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r124_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r124_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r124_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r124_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r124_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r124_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r124_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r124_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r124_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r124_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r124_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r124_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r124_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r124 blocks: h1 plain" {
  assert_eq(r124_md("# Hi\n"), "<h1>Hi</h1>\n")
}

///|
test "r124 blocks: h2 plain" {
  assert_eq(r124_md("## Hi\n"), "<h2>Hi</h2>\n")
}

///|
test "r124 blocks: h3 plain" {
  assert_eq(r124_md("### Hi\n"), "<h3>Hi</h3>\n")
}

///|
test "r124 blocks: h4 plain" {
  assert_eq(r124_md("#### Hi\n"), "<h4>Hi</h4>\n")
}

///|
test "r124 blocks: h5 plain" {
  assert_eq(r124_md("##### Hi\n"), "<h5>Hi</h5>\n")
}

///|
test "r124 blocks: h6 plain" {
  assert_eq(r124_md("###### Hi\n"), "<h6>Hi</h6>\n")
}

///|
test "r124 blocks: setext h1" {
  assert_eq(r124_md("Hi\n===\n"), "<h1>Hi</h1>\n")
}

///|
test "r124 blocks: setext h2" {
  assert_eq(r124_md("Hi\n---\n"), "<h2>Hi</h2>\n")
}

///|
test "r124 blocks: thematic break asterisks" {
  assert_eq(r124_md("***\n"), "<hr />\n")
}

///|
test "r124 blocks: thematic break dashes" {
  assert_eq(r124_md("---\n"), "<hr />\n")
}

///|
test "r124 blocks: thematic break underscores" {
  assert_eq(r124_md("___\n"), "<hr />\n")
}

///|
test "r124 blocks: single paragraph" {
  assert_eq(r124_md("Hello world\n"), "<p>Hello world</p>\n")
}

///|
test "r124 blocks: two paragraphs" {
  assert_eq(r124_md("A\n\nB\n"), "<p>A</p>\n<p>B</p>\n")
}

///|
test "r124 blocks: blockquote" {
  assert_eq(r124_md("> quote\n"), "<blockquote>\n<p>quote</p>\n</blockquote>\n")
}

///|
test "r124 blocks: nested blockquote" {
  assert_eq(
    r124_md("> > deep\n"),
    "<blockquote>\n<blockquote>\n<p>deep</p>\n</blockquote>\n</blockquote>\n",
  )
}

///|
test "r124 blocks: fenced code plain" {
  assert_eq(r124_md("```\ncode\n```\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r124 blocks: fenced code with language" {
  assert_eq(
    r124_md("```js\nx\n```\n"),
    "<pre><code class=\"language-js\">x\n</code></pre>\n",
  )
}

///|
test "r124 blocks: indented code" {
  assert_eq(r124_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r124 blocks: unordered list" {
  assert_eq(r124_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r124 blocks: ordered list" {
  assert_eq(r124_md("1. a\n2. b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r124 inline: asterisk emphasis" {
  assert_eq(r124_md("*x*\n"), "<p><em>x</em></p>\n")
}

///|
test "r124 inline: double asterisk strong" {
  assert_eq(r124_md("**x**\n"), "<p><strong>x</strong></p>\n")
}

///|
test "r124 inline: underscore emphasis" {
  assert_eq(r124_md("_x_\n"), "<p><em>x</em></p>\n")
}

///|
test "r124 inline: double underscore strong" {
  assert_eq(r124_md("__x__\n"), "<p><strong>x</strong></p>\n")
}

///|
test "r124 inline: code span" {
  assert_eq(r124_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r124 inline: plain link" {
  assert_eq(r124_md("[t](http://x)\n"), "<p><a href=\"http://x\">t</a></p>\n")
}

///|
test "r124 inline: link with title" {
  assert_eq(
    r124_md("[t](http://x \"T\")\n"),
    "<p><a href=\"http://x\" title=\"T\">t</a></p>\n",
  )
}

///|
test "r124 inline: image" {
  assert_eq(
    r124_md("![alt](http://x/i.png)\n"),
    "<p><img src=\"http://x/i.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r124 inline: autolink url" {
  assert_eq(
    r124_md("<http://x>\n"),
    "<p><a href=\"http://x\">http://x</a></p>\n",
  )
}

///|
test "r124 inline: autolink email" {
  assert_eq(
    r124_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r124 inline: escaped asterisks" {
  assert_eq(r124_md("\\*x\\*\n"), "<p>*x*</p>\n")
}

///|
test "r124 inline: hard break two spaces" {
  assert_eq(r124_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r124 inline: soft break newline" {
  assert_eq(r124_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r124 inline: entity amp" {
  assert_eq(r124_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r124 inline: entity copy renders char" {
  assert_eq(r124_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "r124 inline: lone asterisk literal" {
  assert_eq(r124_md("a * b\n"), "<p>a * b</p>\n")
}

///|
test "r124 inline: triple asterisk nested" {
  assert_eq(r124_md("***x***\n"), "<p><em><strong>x</strong></em></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r124 gfm: table renders" {
  assert_true(
    r124_contains(r124_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n"), "<table>"),
  )
}

///|
test "r124 gfm: table cell kept" {
  assert_true(r124_contains(r124_gfm("| a |\n| --- |\n| 1 |\n"), "<td>1</td>"))
}

///|
test "r124 gfm: double tilde strikethrough" {
  assert_eq(r124_gfm("~~x~~\n"), "<p><del>x</del></p>\n")
}

///|
test "r124 gfm: single tilde strikethrough" {
  assert_eq(r124_gfm("~x~\n"), "<p><del>x</del></p>\n")
}

///|
test "r124 gfm: task list unchecked" {
  assert_true(r124_contains(r124_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r124 gfm: task list checked" {
  assert_true(r124_contains(r124_gfm("- [x] done\n"), "checked"))
}

///|
test "r124 gfm: www autolink" {
  assert_true(
    r124_contains(
      r124_gfm("www.example.com\n"),
      "<a href=\"http://www.example.com\">",
    ),
  )
}

///|
test "r124 gfm: footnote reference kept" {
  assert_true(r124_contains(r124_gfm("text[^1]\n\n[^1]: note\n"), "fn-1"))
}

///|
test "r124 extra: definition list" {
  let html = r124_deflist("Term\n: def\n")
  assert_true(r124_contains(html, "<dl>"))
  assert_true(r124_contains(html, "<dt>Term</dt>"))
}

///|
test "r124 extra: superscript" {
  assert_true(r124_contains(r124_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r124 extra: subscript" {
  assert_true(r124_contains(r124_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r124 math: inline keeps content" {
  assert_true(r124_contains(r124_math("$x^2$\n"), "x^2"))
}

///|
test "r124 math: display keeps content" {
  assert_true(r124_contains(r124_math("$$\nx\n$$\n"), "x"))
}

///|
test "r124 gfm: strikethrough nested emphasis" {
  assert_true(r124_contains(r124_gfm("~~*x*~~\n"), "<del><em>x</em></del>"))
}

///|
test "r124 gfm: table center alignment" {
  assert_true(r124_contains(r124_gfm("| a |\n| :---: |\n| 1 |\n"), "center"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r124 toml: integer" {
  assert_true(r124_toml_ok("a = 1\n"))
}

///|
test "r124 toml: float" {
  assert_true(r124_toml_ok("a = 1.5\n"))
}

///|
test "r124 toml: boolean" {
  assert_true(r124_toml_ok("a = true\n"))
}

///|
test "r124 toml: basic string" {
  assert_true(r124_toml_ok("a = \"s\"\n"))
}

///|
test "r124 toml: literal string" {
  assert_true(r124_toml_ok("a = 'lit'\n"))
}

///|
test "r124 toml: array" {
  assert_true(r124_toml_ok("a = [1, 2]\n"))
}

///|
test "r124 toml: table header" {
  assert_true(r124_toml_ok("[t]\nb = 1\n"))
}

///|
test "r124 toml: date" {
  assert_true(r124_toml_ok("a = 1979-05-27\n"))
}

///|
test "r124 toml: hex integer" {
  assert_true(r124_toml_ok("a = 0xFF\n"))
}

///|
test "r124 toml: octal integer" {
  assert_true(r124_toml_ok("a = 0o17\n"))
}

///|
test "r124 toml: binary integer" {
  assert_true(r124_toml_ok("a = 0b101\n"))
}

///|
test "r124 toml: underscored integer" {
  assert_true(r124_toml_ok("a = 1_000\n"))
}

///|
test "r124 toml: inf" {
  assert_true(r124_toml_ok("a = inf\n"))
}

///|
test "r124 toml: nan" {
  assert_true(r124_toml_ok("a = nan\n"))
}

///|
test "r124 toml: duplicate key rejected" {
  assert_false(r124_toml_ok("a = 1\na = 2\n"))
}

///|
test "r124 toml: leading zero rejected" {
  assert_false(r124_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r124 toml11: escape e" {
  assert_true(r124_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r124 toml11: escape x41" {
  assert_true(r124_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r124 toml11: time without seconds" {
  assert_true(r124_toml11_ok("a = 07:32\n"))
}

///|
test "r124 toml11: multiline inline table" {
  assert_true(r124_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r124 toml11: inline table trailing comma" {
  assert_true(r124_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r124 toml11: escape e rejected by v10" {
  assert_false(r124_toml_ok("a = \"\\e\"\n"))
}

///|
test "r124 toml11: escape x41 rejected by v10" {
  assert_false(r124_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r124 json: empty object" {
  assert_true(r124_json_ok("{}"))
}

///|
test "r124 json: empty array" {
  assert_true(r124_json_ok("[]"))
}

///|
test "r124 json: null" {
  assert_true(r124_json_ok("null"))
}

///|
test "r124 json: boolean" {
  assert_true(r124_json_ok("true"))
}

///|
test "r124 json: string" {
  assert_true(r124_json_ok("\"s\""))
}

///|
test "r124 json: exponent serializes expanded" {
  assert_eq(r124_json_ser("1e10"), "10000000000.0")
}

///|
test "r124 json: negative zero serializes to zero" {
  assert_eq(r124_json_ser("-0"), "0")
}

///|
test "r124 json: object serializes compact" {
  assert_eq(r124_json_ser("{\"a\":1}"), "{\"a\":1}")
}

///|
test "r124 json: keys sorted on serialize" {
  assert_eq(r124_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r124 json: array serializes compact" {
  assert_eq(r124_json_ser("[1,2]"), "[1,2]")
}

///|
test "r124 json: unicode escape decodes" {
  assert_eq(r124_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r124 json: trailing comma rejected" {
  assert_false(r124_json_ok("{\"a\":1,}"))
}

///|
test "r124 json: single quotes rejected" {
  assert_false(r124_json_ok("'single'"))
}

///|
test "r124 json: leading zero rejected" {
  assert_false(r124_json_ok("01"))
}

// ---------- JSON Schema (11) ----------

///|
test "r124 schema: type string accepts string" {
  assert_true(r124_schema_ok("\"a\"", "{\"type\":\"string\"}"))
}

///|
test "r124 schema: type string rejects number" {
  assert_false(r124_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r124 schema: enum accepts member" {
  assert_true(r124_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r124 schema: const accepts exact value" {
  assert_true(r124_schema_ok("3", "{\"const\":3}"))
}

///|
test "r124 schema: minimum rejects below" {
  assert_false(r124_schema_ok("5", "{\"minimum\":10}"))
}

///|
test "r124 schema: maxLength rejects long string" {
  assert_false(r124_schema_ok("\"abcd\"", "{\"maxLength\":3}"))
}

///|
test "r124 schema: required rejects missing key" {
  assert_false(r124_schema_ok("{}", "{\"required\":[\"x\"]}"))
}

///|
test "r124 schema: allOf accepts matching" {
  assert_true(
    r124_schema_ok("5", "{\"allOf\":[{\"type\":\"number\"},{\"minimum\":3}]}"),
  )
}

///|
test "r124 schema: oneOf accepts one match" {
  assert_true(
    r124_schema_ok(
      "5", "{\"oneOf\":[{\"type\":\"string\"},{\"type\":\"number\"}]}",
    ),
  )
}

///|
test "r124 schema: not rejects matching" {
  assert_false(r124_schema_ok("\"a\"", "{\"not\":{\"type\":\"string\"}}"))
}

///|
test "r124 schema: boolean true schema accepts" {
  assert_true(r124_schema_ok("1", "true"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r124 convert: json to toml integer" {
  assert_true(r124_contains(r124_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r124 convert: json null to toml rejected" {
  assert_eq(r124_j2t("null"), "ERR")
}

///|
test "r124 convert: toml to json keeps key" {
  assert_true(r124_contains(r124_t2j("a = 1\n"), "a"))
}

///|
test "r124 convert: json toml json roundtrip keeps value" {
  assert_true(r124_contains(r124_t2j(r124_j2t("{\"a\":1}")), "1"))
}

///|
test "r124 convert: toml date becomes json string" {
  assert_true(r124_contains(r124_t2j("a = 1979-05-27\n"), "1979-05-27"))
}

///|
test "r124 convert: json overflow to toml writes inf" {
  assert_true(r124_contains(r124_j2t("{\"a\":1e999}"), "inf"))
}

// ---------- Tools (16) ----------

///|
test "r124 tools: lint empty link" {
  assert_true(r124_has_rule(@moonmark.lint("[t]()\n"), "empty-link"))
}

///|
test "r124 tools: lint heading jump" {
  assert_true(r124_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r124 tools: lint undefined reference" {
  assert_true(r124_has_rule(@moonmark.lint("[a][missing]\n"), "undefined-ref"))
}

///|
test "r124 tools: lint undefined footnote" {
  assert_true(r124_has_rule(@moonmark.lint("text[^x]\n"), "undefined-footnote"))
}

///|
test "r124 tools: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r124 tools: toc anchor slug" {
  let toc = @moonmark.table_of_contents("# Hello\n")
  assert_eq(toc.length(), 1)
  assert_eq(toc[0].anchor, "hello")
}

///|
test "r124 tools: slugify keeps underscore converts space" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r124 tools: diff same doc all unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 1)
  assert_eq(changed, 0)
}

///|
test "r124 tools: plain text heading keeps text" {
  assert_true(r124_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r124 tools: latex heading keeps text" {
  assert_true(r124_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r124 tools: regex plus quantifier" {
  assert_true(r124_regex("a+", "aaa"))
}

///|
test "r124 tools: regex no match" {
  assert_false(r124_regex("z", "aaa"))
}

///|
test "r124 tools: stream two chunks equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Title\n\n") +
    @moonmark.stream_feed(s, "para\n") +
    @moonmark.stream_finish(s)
  assert_eq(out, r124_md("# Title\n\npara\n"))
}

///|
test "r124 tools: analyze two words" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "r124 tools: chat render drops script block" {
  assert_eq(@moonmark.render_chat("<script>alert(1)</script>\n"), "")
}

///|
test "r124 tools: render page keeps heading and title" {
  let html = @moonmark.render_page("# Hi\n", "T")
  assert_true(r124_contains(html, "<h1>Hi</h1>"))
  assert_true(r124_contains(html, "T"))
}
