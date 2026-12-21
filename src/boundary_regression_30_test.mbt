/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 18 — 125 new tests in total.
///

///|
fn boundary_regression_30_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_30_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_30_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_30_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_30_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_30_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_30_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_30_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_30_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_30_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_30_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_30_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_30_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_30_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_30_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_30_has_rule(
  issues : Array[@moonmark.LintIssue],
  rule : String,
) -> Bool {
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
test "boundary_regression_30 blocks: h3 with closing hashes" {
  assert_eq(boundary_regression_30_md("### Hi ###\n"), "<h3>Hi</h3>\n")
}

///|
test "boundary_regression_30 blocks: h4 without closing hashes" {
  assert_eq(boundary_regression_30_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "boundary_regression_30 blocks: setext h1 with equals" {
  assert_eq(boundary_regression_30_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_30 blocks: setext h2 with dashes" {
  assert_eq(boundary_regression_30_md("Sub\n---\n"), "<h2>Sub</h2>\n")
}

///|
test "boundary_regression_30 blocks: thematic break asterisks" {
  assert_eq(boundary_regression_30_md("***\n"), "<hr />\n")
}

///|
test "boundary_regression_30 blocks: thematic break underscores" {
  assert_eq(boundary_regression_30_md("___\n"), "<hr />\n")
}

///|
test "boundary_regression_30 blocks: fenced code with info string" {
  assert_eq(
    boundary_regression_30_md("```js\nlet x = 1;\n```\n"),
    "<pre><code class=\"language-js\">let x = 1;\n</code></pre>\n",
  )
}

///|
test "boundary_regression_30 blocks: indented code block" {
  assert_eq(
    boundary_regression_30_md("    code line\n"),
    "<pre><code>code line\n</code></pre>\n",
  )
}

///|
test "boundary_regression_30 blocks: blockquote single level" {
  assert_eq(
    boundary_regression_30_md("> hello\n"),
    "<blockquote>\n<p>hello</p>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_30 blocks: nested blockquote" {
  assert_eq(
    boundary_regression_30_md("> > deep\n"),
    "<blockquote>\n<blockquote>\n<p>deep</p>\n</blockquote>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_30 blocks: unordered list dash markers" {
  assert_eq(
    boundary_regression_30_md("- a\n- b\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_30 blocks: unordered list plus markers" {
  assert_eq(
    boundary_regression_30_md("+ a\n+ b\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_30 blocks: ordered list starting at 3" {
  assert_eq(
    boundary_regression_30_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_30 blocks: two lines soft break in paragraph" {
  assert_eq(
    boundary_regression_30_md("line one\nline two\n"),
    "<p>line one\nline two</p>\n",
  )
}

///|
test "boundary_regression_30 blocks: two paragraphs" {
  assert_eq(
    boundary_regression_30_md("one\n\ntwo\n"),
    "<p>one</p>\n<p>two</p>\n",
  )
}

///|
test "boundary_regression_30 blocks: html block div passthrough" {
  assert_eq(
    boundary_regression_30_md("<div>\nhello\n</div>\n"),
    "<div>\nhello\n</div>\n",
  )
}

///|
test "boundary_regression_30 blocks: link reference definition renders link" {
  assert_eq(
    boundary_regression_30_md("[foo]: /url\n\n[foo]\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "boundary_regression_30 blocks: empty input renders empty" {
  assert_eq(boundary_regression_30_md(""), "")
}

///|
test "boundary_regression_30 blocks: heading with inline code" {
  assert_eq(
    boundary_regression_30_md("# `code` head\n"),
    "<h1><code>code</code> head</h1>\n",
  )
}

///|
test "boundary_regression_30 blocks: heading with emphasis" {
  assert_eq(
    boundary_regression_30_md("# *em* head\n"),
    "<h1><em>em</em> head</h1>\n",
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_30 inline: asterisk emphasis" {
  assert_eq(boundary_regression_30_md("a *em* b\n"), "<p>a <em>em</em> b</p>\n")
}

///|
test "boundary_regression_30 inline: double asterisk strong" {
  assert_eq(
    boundary_regression_30_md("a **strong** b\n"),
    "<p>a <strong>strong</strong> b</p>\n",
  )
}

///|
test "boundary_regression_30 inline: underscore emphasis" {
  assert_eq(boundary_regression_30_md("a _em_ b\n"), "<p>a <em>em</em> b</p>\n")
}

///|
test "boundary_regression_30 inline: code span" {
  assert_eq(
    boundary_regression_30_md("a `x` b\n"),
    "<p>a <code>x</code> b</p>\n",
  )
}

///|
test "boundary_regression_30 inline: escaped asterisk stays literal" {
  assert_eq(boundary_regression_30_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

///|
test "boundary_regression_30 inline: inline link" {
  assert_eq(
    boundary_regression_30_md("[text](/u)\n"),
    "<p><a href=\"/u\">text</a></p>\n",
  )
}

///|
test "boundary_regression_30 inline: inline link with title" {
  assert_eq(
    boundary_regression_30_md("[t](/u \"Title\")\n"),
    "<p><a href=\"/u\" title=\"Title\">t</a></p>\n",
  )
}

///|
test "boundary_regression_30 inline: image" {
  assert_eq(
    boundary_regression_30_md("![alt](/img.png)\n"),
    "<p><img src=\"/img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "boundary_regression_30 inline: uri autolink" {
  assert_eq(
    boundary_regression_30_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "boundary_regression_30 inline: email autolink uses mailto" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_md("<a@b.com>\n"),
      "mailto:",
    ),
  )
}

///|
test "boundary_regression_30 inline: named entity amp" {
  assert_eq(boundary_regression_30_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "boundary_regression_30 inline: numeric entity A" {
  assert_eq(boundary_regression_30_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "boundary_regression_30 inline: hard break two trailing spaces" {
  assert_eq(boundary_regression_30_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_30 inline: backslash line break" {
  assert_eq(boundary_regression_30_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_30 inline: nested emphasis inside strong" {
  assert_eq(
    boundary_regression_30_md("**a *b* c**\n"),
    "<p><strong>a <em>b</em> c</strong></p>\n",
  )
}

///|
test "boundary_regression_30 inline: double backtick code span with backtick" {
  assert_eq(
    boundary_regression_30_md("``a ` b``\n"),
    "<p><code>a ` b</code></p>\n",
  )
}

///|
test "boundary_regression_30 inline: strikethrough literal when gfm off" {
  assert_eq(boundary_regression_30_md("~~x~~\n"), "<p>~~x~~</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_30 gfm: simple table" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("| a |\n| --- |\n| 1 |\n"),
      "<table>",
    ),
  )
}

///|
test "boundary_regression_30 gfm: table center alignment" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("| a |\n| :---: |\n| 1 |\n"),
      "center",
    ),
  )
}

///|
test "boundary_regression_30 gfm: strikethrough renders del" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("~~gone~~\n"),
      "<del>gone</del>",
    ),
  )
}

///|
test "boundary_regression_30 gfm: unchecked task list has checkbox" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("- [ ] todo\n"),
      "checkbox",
    ),
  )
}

///|
test "boundary_regression_30 gfm: checked task list has checked" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("- [x] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_30 gfm: www autolink" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("www.example.com\n"),
      "href",
    ),
  )
}

///|
test "boundary_regression_30 gfm: bare email autolink" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("a@b.com\n"),
      "mailto:",
    ),
  )
}

///|
test "boundary_regression_30 gfm: footnote reference present" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("text[^1]\n\n[^1]: note\n"),
      "fn-1",
    ),
  )
}

///|
test "boundary_regression_30 gfm: superscript renders sup" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_sup("x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_30 gfm: subscript renders sub" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_30 gfm: definition list renders dl" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_deflist("Term\n: def\n"),
      "<dl>",
    ),
  )
}

///|
test "boundary_regression_30 gfm: math inline span" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_math("The value $x^2$ here.\n"),
      "math-inline",
    ),
  )
}

///|
test "boundary_regression_30 gfm: math display block" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_math("$$E = mc^2$$\n"),
      "math-display",
    ),
  )
}

///|
test "boundary_regression_30 gfm: table right alignment" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("| a |\n| ---: |\n| 1 |\n"),
      "right",
    ),
  )
}

///|
test "boundary_regression_30 gfm: two lines without separator is not a table" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_gfm("| a |\n| b |\n"),
      "| a |",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_30 toml10: integer" {
  assert_true(boundary_regression_30_toml_ok("a = 1\n"))
}

///|
test "boundary_regression_30 toml10: hex integer" {
  assert_true(boundary_regression_30_toml_ok("a = 0xFF\n"))
}

///|
test "boundary_regression_30 toml10: octal integer" {
  assert_true(boundary_regression_30_toml_ok("a = 0o17\n"))
}

///|
test "boundary_regression_30 toml10: binary integer" {
  assert_true(boundary_regression_30_toml_ok("a = 0b101\n"))
}

///|
test "boundary_regression_30 toml10: underscored integer" {
  assert_true(boundary_regression_30_toml_ok("a = 1_000\n"))
}

///|
test "boundary_regression_30 toml10: float" {
  assert_true(boundary_regression_30_toml_ok("a = 3.14\n"))
}

///|
test "boundary_regression_30 toml10: positive infinity" {
  assert_true(boundary_regression_30_toml_ok("a = inf\n"))
}

///|
test "boundary_regression_30 toml10: negative infinity" {
  assert_true(boundary_regression_30_toml_ok("a = -inf\n"))
}

///|
test "boundary_regression_30 toml10: nan" {
  assert_true(boundary_regression_30_toml_ok("a = nan\n"))
}

///|
test "boundary_regression_30 toml10: boolean" {
  assert_true(boundary_regression_30_toml_ok("a = true\n"))
}

///|
test "boundary_regression_30 toml10: literal string" {
  assert_true(boundary_regression_30_toml_ok("a = 'literal'\n"))
}

///|
test "boundary_regression_30 toml10: multiline basic string" {
  assert_true(boundary_regression_30_toml_ok("a = \"\"\"multi\nline\"\"\"\n"))
}

///|
test "boundary_regression_30 toml10: array" {
  assert_true(boundary_regression_30_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "boundary_regression_30 toml10: inline table" {
  assert_true(boundary_regression_30_toml_ok("a = { x = 1 }\n"))
}

///|
test "boundary_regression_30 toml10: table header" {
  assert_true(boundary_regression_30_toml_ok("[table]\nkey = \"v\"\n"))
}

///|
test "boundary_regression_30 toml10: leading zero integer rejected" {
  assert_true(!boundary_regression_30_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_30 toml11: escape e" {
  assert_true(boundary_regression_30_toml11_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_30 toml11: escape hex" {
  assert_true(boundary_regression_30_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_30 toml11: datetime with seconds" {
  assert_true(boundary_regression_30_toml11_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "boundary_regression_30 toml11: datetime without seconds" {
  assert_true(boundary_regression_30_toml11_ok("a = 1979-05-27T07:32Z\n"))
}

///|
test "boundary_regression_30 toml11: inline table newline" {
  assert_true(boundary_regression_30_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "boundary_regression_30 toml11: inline table trailing comma" {
  assert_true(boundary_regression_30_toml11_ok("a = { x = 1, }\n"))
}

///|
test "boundary_regression_30 toml11: bad escape rejected" {
  assert_true(!boundary_regression_30_toml11_ok("a = \"bad \\q\"\n"))
}

// ---------- JSON (15) ----------

///|
test "boundary_regression_30 json: empty object" {
  assert_true(boundary_regression_30_json_ok("{}"))
}

///|
test "boundary_regression_30 json: empty array" {
  assert_true(boundary_regression_30_json_ok("[]"))
}

///|
test "boundary_regression_30 json: mixed nested value" {
  assert_true(
    boundary_regression_30_json_ok(
      "{\"a\": [1, 2.5, -3, 1e10, true, false, null]}",
    ),
  )
}

///|
test "boundary_regression_30 json: unicode escape decodes to A" {
  assert_eq(boundary_regression_30_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "boundary_regression_30 json: string escapes" {
  assert_true(boundary_regression_30_json_ok("\"\\n\\t\""))
}

///|
test "boundary_regression_30 json: huge exponent accepted as float" {
  assert_true(boundary_regression_30_json_ok("1e400"))
}

///|
test "boundary_regression_30 json: negative zero" {
  assert_true(boundary_regression_30_json_ok("-0"))
}

///|
test "boundary_regression_30 json: serialize sorts keys" {
  assert_eq(
    boundary_regression_30_json_ser("{\"b\":1,\"a\":2}"),
    "{\"a\":2,\"b\":1}",
  )
}

///|
test "boundary_regression_30 json: trailing comma rejected" {
  assert_true(!boundary_regression_30_json_ok("{\"a\":1,}"))
}

///|
test "boundary_regression_30 json: single quotes rejected" {
  assert_true(!boundary_regression_30_json_ok("{'a':1}"))
}

///|
test "boundary_regression_30 json: unterminated array rejected" {
  assert_true(!boundary_regression_30_json_ok("[1, 2"))
}

///|
test "boundary_regression_30 json: unterminated string rejected" {
  assert_true(!boundary_regression_30_json_ok("\"abc"))
}

///|
test "boundary_regression_30 json: leading zero rejected" {
  assert_true(!boundary_regression_30_json_ok("01"))
}

///|
test "boundary_regression_30 json: bare NaN rejected" {
  assert_true(!boundary_regression_30_json_ok("NaN"))
}

///|
test "boundary_regression_30 json: surrounding whitespace accepted" {
  assert_true(boundary_regression_30_json_ok("  [1, 2]  "))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_30 schema: type string valid" {
  assert_true(
    boundary_regression_30_schema_ok("\"hi\"", "{\"type\": \"string\"}"),
  )
}

///|
test "boundary_regression_30 schema: type string rejects number" {
  assert_true(!boundary_regression_30_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "boundary_regression_30 schema: enum valid" {
  assert_true(
    boundary_regression_30_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_30 schema: enum invalid" {
  assert_true(
    !boundary_regression_30_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_30 schema: const valid" {
  assert_true(boundary_regression_30_schema_ok("7", "{\"const\": 7}"))
}

///|
test "boundary_regression_30 schema: minimum passes" {
  assert_true(boundary_regression_30_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "boundary_regression_30 schema: minimum fails" {
  assert_true(!boundary_regression_30_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "boundary_regression_30 schema: required missing fails" {
  assert_true(
    !boundary_regression_30_schema_ok(
      "{\"a\": 1}", "{\"type\": \"object\", \"required\": [\"b\"]}",
    ),
  )
}

///|
test "boundary_regression_30 schema: additionalProperties false rejects extra" {
  assert_true(
    !boundary_regression_30_schema_ok(
      "{\"a\": 1, \"z\": 2}", "{\"type\": \"object\", \"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "boundary_regression_30 schema: pattern valid" {
  assert_true(
    boundary_regression_30_schema_ok(
      "\"abc123\"", "{\"type\": \"string\", \"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_30 schema: not rejects matching value" {
  assert_true(
    !boundary_regression_30_schema_ok("5", "{\"not\": {\"const\": 5}}"),
  )
}

// ---------- Conversion (6) ----------

///|
test "boundary_regression_30 convert: json to toml integer" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_j2t("{\"a\": 1}"),
      "a = 1",
    ),
  )
}

///|
test "boundary_regression_30 convert: json to toml string" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_j2t("{\"a\": \"x\"}"),
      "a = \"x\"",
    ),
  )
}

///|
test "boundary_regression_30 convert: json null has no toml form" {
  assert_eq(boundary_regression_30_j2t("{\"a\": null}"), "ERR")
}

///|
test "boundary_regression_30 convert: toml to json integer" {
  assert_true(
    boundary_regression_30_contains(boundary_regression_30_t2j("a = 1\n"), "1"),
  )
}

///|
test "boundary_regression_30 convert: toml to json bool" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_t2j("a = true\n"),
      "true",
    ),
  )
}

///|
test "boundary_regression_30 convert: json to toml array" {
  assert_true(
    boundary_regression_30_contains(
      boundary_regression_30_j2t("{\"a\": [1, 2]}"),
      "a = [",
    ),
  )
}

// ---------- Tools (18) ----------

///|
test "boundary_regression_30 tools: lint empty link" {
  assert_true(
    boundary_regression_30_has_rule(@moonmark.lint("[x]()\n"), "empty-link"),
  )
}

///|
test "boundary_regression_30 tools: lint undefined reference" {
  assert_true(
    boundary_regression_30_has_rule(@moonmark.lint("[a][b]\n"), "undefined-ref"),
  )
}

///|
test "boundary_regression_30 tools: lint unclosed code fence" {
  assert_true(
    boundary_regression_30_has_rule(
      @moonmark.lint("```\ncode\n"),
      "unclosed-code-fence",
    ),
  )
}

///|
test "boundary_regression_30 tools: lint table body row wrong columns" {
  assert_true(
    boundary_regression_30_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_30 tools: lint clean heading sequence" {
  assert_eq(@moonmark.lint("# a\n## b\n").length(), 0)
}

///|
test "boundary_regression_30 tools: toc first anchor slugified" {
  assert_eq(
    @moonmark.table_of_contents("# Hello World\n")[0].anchor,
    "hello-world",
  )
}

///|
test "boundary_regression_30 tools: toc duplicate headings get numbered anchor" {
  assert_eq(@moonmark.table_of_contents("# A\n# A\n")[1].anchor, "a-1")
}

///|
test "boundary_regression_30 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_30 tools: slugify does not trim ends" {
  assert_eq(@moonmark.slugify(" hello "), "-hello-")
}

///|
test "boundary_regression_30 tools: diff changed paragraph counts one" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "boundary_regression_30 tools: diff html mentions changed word" {
  assert_true(
    boundary_regression_30_contains(@moonmark.diff_html("a b\n", "a c\n"), "c"),
  )
}

///|
test "boundary_regression_30 tools: analyze english word count" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "boundary_regression_30 tools: plain text export keeps heading text" {
  assert_true(
    boundary_regression_30_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_30 tools: latex export keeps heading text" {
  assert_true(
    boundary_regression_30_contains(@moonmark.to_latex("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_30 tools: stream gfm strikethrough" {
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, "~~x~~\n")
  let out = out + @moonmark.stream_finish(s)
  assert_true(boundary_regression_30_contains(out, "<del>"))
}

///|
test "boundary_regression_30 tools: regex digits match" {
  assert_true(boundary_regression_30_regex("\\d+", "abc123"))
}

///|
test "boundary_regression_30 tools: regex invalid pattern is error" {
  assert_true(!boundary_regression_30_regex("[a", "abc"))
}

///|
test "boundary_regression_30 tools: chat render drops script block" {
  assert_eq(@moonmark.render_chat("<script>alert(1)</script>\n"), "")
}
