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
fn boundary_regression_28_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_28_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_28_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_28_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_28_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_28_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_28_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_28_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_28_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_28_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_28_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_28_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_28_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_28_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_28_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_28_has_rule(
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
test "boundary_regression_28 blocks: h4 with closing hashes" {
  assert_eq(boundary_regression_28_md("#### Hi ####\n"), "<h4>Hi</h4>\n")
}

///|
test "boundary_regression_28 blocks: h5 plain" {
  assert_eq(boundary_regression_28_md("##### Hi\n"), "<h5>Hi</h5>\n")
}

///|
test "boundary_regression_28 blocks: h6 plain" {
  assert_eq(boundary_regression_28_md("###### x\n"), "<h6>x</h6>\n")
}

///|
test "boundary_regression_28 blocks: setext h1" {
  assert_eq(boundary_regression_28_md("Hi\n==\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_28 blocks: setext h2" {
  assert_eq(boundary_regression_28_md("Hi\n--\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_28 blocks: thematic break dashes" {
  assert_eq(boundary_regression_28_md("---\n"), "<hr />\n")
}

///|
test "boundary_regression_28 blocks: thematic break underscores" {
  assert_eq(boundary_regression_28_md("___\n"), "<hr />\n")
}

///|
test "boundary_regression_28 blocks: fenced code with language" {
  assert_eq(
    boundary_regression_28_md("```js\ncode\n```\n"),
    "<pre><code class=\"language-js\">code\n</code></pre>\n",
  )
}

///|
test "boundary_regression_28 blocks: fenced code info with space" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_md("``` js\ncode\n```\n"),
      "language-js",
    ),
  )
}

///|
test "boundary_regression_28 blocks: indented code two lines" {
  assert_eq(
    boundary_regression_28_md("    a\n    b\n"),
    "<pre><code>a\nb\n</code></pre>\n",
  )
}

///|
test "boundary_regression_28 blocks: nested blockquote" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_md("> > a\n"),
      "<blockquote>",
    ),
  )
}

///|
test "boundary_regression_28 blocks: blockquote with list" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_md("> - a\n"),
      "<li>a</li>",
    ),
  )
}

///|
test "boundary_regression_28 blocks: ordered list starting at 0" {
  assert_eq(
    boundary_regression_28_md("0. a\n1. b\n"),
    "<ol start=\"0\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_28 blocks: ordered list with paren marker" {
  assert_eq(
    boundary_regression_28_md("1) a\n2) b\n"),
    "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_28 blocks: unordered list with plus" {
  assert_eq(
    boundary_regression_28_md("+ a\n+ b\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_28 blocks: loose list wraps items in p" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_md("- a\n\n- b\n"),
      "<p>a</p>",
    ),
  )
}

///|
test "boundary_regression_28 blocks: soft break inside paragraph" {
  assert_eq(boundary_regression_28_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "boundary_regression_28 blocks: empty document" {
  assert_eq(boundary_regression_28_md(""), "")
}

///|
test "boundary_regression_28 blocks: whitespace only document" {
  assert_eq(boundary_regression_28_md("   \n"), "")
}

///|
test "boundary_regression_28 blocks: html block div" {
  let out = boundary_regression_28_md("<div>\nfoo\n</div>\n")
  assert_true(
    boundary_regression_28_contains(out, "<div>") &&
    boundary_regression_28_contains(out, "foo"),
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_28 inline: emphasis" {
  assert_eq(boundary_regression_28_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "boundary_regression_28 inline: strong" {
  assert_eq(boundary_regression_28_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "boundary_regression_28 inline: underscore emphasis" {
  assert_eq(boundary_regression_28_md("_a_\n"), "<p><em>a</em></p>\n")
}

///|
test "boundary_regression_28 inline: code span" {
  assert_eq(boundary_regression_28_md("`a`\n"), "<p><code>a</code></p>\n")
}

///|
test "boundary_regression_28 inline: double backtick code span" {
  assert_eq(boundary_regression_28_md("``a b``\n"), "<p><code>a b</code></p>\n")
}

///|
test "boundary_regression_28 inline: inline link" {
  assert_eq(
    boundary_regression_28_md("[a](http://x.com)\n"),
    "<p><a href=\"http://x.com\">a</a></p>\n",
  )
}

///|
test "boundary_regression_28 inline: link with title" {
  assert_eq(
    boundary_regression_28_md("[a](http://x.com \"t\")\n"),
    "<p><a href=\"http://x.com\" title=\"t\">a</a></p>\n",
  )
}

///|
test "boundary_regression_28 inline: image" {
  assert_eq(
    boundary_regression_28_md("![a](http://x.com/i.png)\n"),
    "<p><img src=\"http://x.com/i.png\" alt=\"a\" /></p>\n",
  )
}

///|
test "boundary_regression_28 inline: autolink url" {
  assert_eq(
    boundary_regression_28_md("<http://x.com>\n"),
    "<p><a href=\"http://x.com\">http://x.com</a></p>\n",
  )
}

///|
test "boundary_regression_28 inline: autolink email" {
  assert_eq(
    boundary_regression_28_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "boundary_regression_28 inline: escaped star" {
  assert_eq(boundary_regression_28_md("\\*\n"), "<p>*</p>\n")
}

///|
test "boundary_regression_28 inline: entity amp" {
  assert_eq(boundary_regression_28_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "boundary_regression_28 inline: entity copy" {
  assert_eq(boundary_regression_28_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "boundary_regression_28 inline: hard break two spaces" {
  assert_eq(boundary_regression_28_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_28 inline: hard break backslash" {
  assert_eq(boundary_regression_28_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_28 inline: shortcut reference link" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_md("[foo]\n\n[foo]: /url\n"),
      "href=\"/url\"",
    ),
  )
}

///|
test "boundary_regression_28 inline: collapsed reference link" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_md("[foo][]\n\n[foo]: /url\n"),
      "href=\"/url\"",
    ),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_28 gfm: table basic" {
  let out = boundary_regression_28_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(
    boundary_regression_28_contains(out, "<table>") &&
    boundary_regression_28_contains(out, "<td>1</td>"),
  )
}

///|
test "boundary_regression_28 gfm: table align right" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("| a |\n|--:|\n| 1 |\n"),
      "align=\"right\"",
    ),
  )
}

///|
test "boundary_regression_28 gfm: table align center" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("| a |\n|:-:|\n| 1 |\n"),
      "align=\"center\"",
    ),
  )
}

///|
test "boundary_regression_28 gfm: strikethrough" {
  assert_eq(boundary_regression_28_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "boundary_regression_28 gfm: task list unchecked" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("- [ ] a\n"),
      "type=\"checkbox\"",
    ),
  )
}

///|
test "boundary_regression_28 gfm: task list checked" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("- [x] a\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_28 gfm: footnote" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("a[^1]\n\n[^1]: note\n"),
      "fn-1",
    ),
  )
}

///|
test "boundary_regression_28 gfm: footnote reuse second backref" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("a[^f] b[^f]\n\n[^f]: note\n"),
      "fnref-f-2",
    ),
  )
}

///|
test "boundary_regression_28 gfm: www autolink" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("www.example.com\n"),
      "href=\"http://www.example.com\"",
    ),
  )
}

///|
test "boundary_regression_28 gfm: definition list" {
  let out = boundary_regression_28_deflist("Term\n: Def\n")
  assert_true(
    boundary_regression_28_contains(out, "<dl>") &&
    boundary_regression_28_contains(out, "<dt>Term</dt>"),
  )
}

///|
test "boundary_regression_28 gfm: superscript" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_sup("x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_28 gfm: subscript" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_28 gfm: inline math keeps content" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_math("$x+1$\n"),
      "x+1",
    ),
  )
}

///|
test "boundary_regression_28 gfm: display math keeps content" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_math("$$x+1$$\n"),
      "x+1",
    ),
  )
}

///|
test "boundary_regression_28 gfm: tagfilter escapes title tag" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_gfm("<title>a</title>\n"),
      "&lt;title>a&lt;/title>",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_28 toml: integer" {
  assert_true(boundary_regression_28_toml_ok("a = 1\n"))
}

///|
test "boundary_regression_28 toml: negative integer" {
  assert_true(boundary_regression_28_toml_ok("a = -42\n"))
}

///|
test "boundary_regression_28 toml: float" {
  assert_true(boundary_regression_28_toml_ok("a = 3.14\n"))
}

///|
test "boundary_regression_28 toml: inf" {
  assert_true(boundary_regression_28_toml_ok("a = inf\n"))
}

///|
test "boundary_regression_28 toml: boolean" {
  assert_true(boundary_regression_28_toml_ok("a = true\n"))
}

///|
test "boundary_regression_28 toml: basic string" {
  assert_true(boundary_regression_28_toml_ok("a = \"hi\"\n"))
}

///|
test "boundary_regression_28 toml: multiline string" {
  assert_true(boundary_regression_28_toml_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "boundary_regression_28 toml: array" {
  assert_true(boundary_regression_28_toml_ok("a = [1, 2]\n"))
}

///|
test "boundary_regression_28 toml: nested table" {
  assert_true(boundary_regression_28_toml_ok("[t]\na = 1\n"))
}

///|
test "boundary_regression_28 toml: dotted key" {
  assert_true(boundary_regression_28_toml_ok("a.b = 1\n"))
}

///|
test "boundary_regression_28 toml: datetime" {
  assert_true(boundary_regression_28_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "boundary_regression_28 toml: local date" {
  assert_true(boundary_regression_28_toml_ok("a = 1979-05-27\n"))
}

///|
test "boundary_regression_28 toml: inline table" {
  assert_true(boundary_regression_28_toml_ok("a = { x = 1 }\n"))
}

///|
test "boundary_regression_28 toml: array of tables" {
  assert_true(boundary_regression_28_toml_ok("[[t]]\na = 1\n"))
}

///|
test "boundary_regression_28 toml: duplicate key rejected" {
  assert_true(!boundary_regression_28_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_28 toml: leading zero rejected" {
  assert_true(!boundary_regression_28_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_28 toml11: escape e" {
  assert_true(boundary_regression_28_toml11_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_28 toml11: escape x41" {
  assert_true(boundary_regression_28_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_28 toml11: multiline inline table" {
  assert_true(boundary_regression_28_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "boundary_regression_28 toml11: inline table trailing comma" {
  assert_true(boundary_regression_28_toml11_ok("a = { x = 1, }\n"))
}

///|
test "boundary_regression_28 toml11: time without seconds" {
  assert_true(boundary_regression_28_toml11_ok("a = 07:32\n"))
}

///|
test "boundary_regression_28 toml11: inline table newline after brace" {
  assert_true(boundary_regression_28_toml11_ok("a = {\n x = 1\n}\n"))
}

///|
test "boundary_regression_28 toml11: inline table comment" {
  assert_true(boundary_regression_28_toml11_ok("a = { x = 1, # hi\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_28 json: empty object" {
  assert_true(boundary_regression_28_json_ok("{}"))
}

///|
test "boundary_regression_28 json: empty array" {
  assert_true(boundary_regression_28_json_ok("[]"))
}

///|
test "boundary_regression_28 json: nested object array" {
  assert_true(boundary_regression_28_json_ok("{\"a\":{\"b\":[1,2]}}"))
}

///|
test "boundary_regression_28 json: unicode escape" {
  assert_true(boundary_regression_28_json_ok("\"\\u0041\""))
}

///|
test "boundary_regression_28 json: surrogate pair" {
  assert_true(boundary_regression_28_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "boundary_regression_28 json: big integer accepted" {
  assert_true(boundary_regression_28_json_ok("123456789012345678901234567890"))
}

///|
test "boundary_regression_28 json: exponent" {
  assert_true(boundary_regression_28_json_ok("1e10"))
}

///|
test "boundary_regression_28 json: negative zero" {
  assert_true(boundary_regression_28_json_ok("-0"))
}

///|
test "boundary_regression_28 json: duplicate key last wins" {
  assert_true(boundary_regression_28_json_ok("{\"a\":1,\"a\":2}"))
}

///|
test "boundary_regression_28 json: trailing comma rejected" {
  assert_true(!boundary_regression_28_json_ok("{\"a\":1,}"))
}

///|
test "boundary_regression_28 json: single quotes rejected" {
  assert_true(!boundary_regression_28_json_ok("{'a':1}"))
}

///|
test "boundary_regression_28 json: control char in string rejected" {
  assert_true(!boundary_regression_28_json_ok("{\"a\":\"x\ny\"}"))
}

///|
test "boundary_regression_28 json: 100 level nesting parses" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(boundary_regression_28_json_ok(s))
}

///|
test "boundary_regression_28 json: serialization sorts keys" {
  assert_eq(
    boundary_regression_28_json_ser("{\"b\":1,\"a\":2}"),
    "{\"a\":2,\"b\":1}",
  )
}

///|
test "boundary_regression_28 json: int float cross-type equal" {
  let a = @moonmark.json_parse("1")
  let b = @moonmark.json_parse("1.0")
  match (a, b) {
    (Ok(va), Ok(vb)) => assert_true(@moonmark.json_equal(va, vb))
    _ => assert_true(false)
  }
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_28 schema: string type passes" {
  assert_true(
    boundary_regression_28_schema_ok("\"hi\"", "{\"type\":\"string\"}"),
  )
}

///|
test "boundary_regression_28 schema: string type rejects number" {
  assert_true(!boundary_regression_28_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "boundary_regression_28 schema: array type passes" {
  assert_true(
    boundary_regression_28_schema_ok("[\"a\"]", "{\"type\":\"array\"}"),
  )
}

///|
test "boundary_regression_28 schema: minimum passes" {
  assert_true(boundary_regression_28_schema_ok("5", "{\"minimum\":3}"))
}

///|
test "boundary_regression_28 schema: minimum rejects" {
  assert_true(!boundary_regression_28_schema_ok("2", "{\"minimum\":3}"))
}

///|
test "boundary_regression_28 schema: minLength passes" {
  assert_true(boundary_regression_28_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "boundary_regression_28 schema: minLength rejects" {
  assert_true(!boundary_regression_28_schema_ok("\"a\"", "{\"minLength\":2}"))
}

///|
test "boundary_regression_28 schema: required present" {
  assert_true(
    boundary_regression_28_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"),
  )
}

///|
test "boundary_regression_28 schema: enum matches" {
  assert_true(boundary_regression_28_schema_ok("2", "{\"enum\":[1,2]}"))
}

///|
test "boundary_regression_28 schema: const matches" {
  assert_true(boundary_regression_28_schema_ok("3", "{\"const\":3}"))
}

///|
test "boundary_regression_28 schema: pattern matches" {
  assert_true(
    boundary_regression_28_schema_ok("\"abc123\"", "{\"pattern\":\"^abc\"}"),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "boundary_regression_28 convert: json to toml int" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_j2t("{\"a\":1}"),
      "a = 1",
    ),
  )
}

///|
test "boundary_regression_28 convert: json to toml string" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_j2t("{\"a\":\"x\"}"),
      "a = \"x\"",
    ),
  )
}

///|
test "boundary_regression_28 convert: json to toml nested table" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_j2t("{\"a\":{\"b\":1}}"),
      "[a]",
    ),
  )
}

///|
test "boundary_regression_28 convert: json null to toml errors" {
  assert_eq(boundary_regression_28_j2t("{\"a\":null}"), "ERR")
}

///|
test "boundary_regression_28 convert: toml to json int" {
  assert_true(
    boundary_regression_28_contains(boundary_regression_28_t2j("a = 1\n"), "1"),
  )
}

///|
test "boundary_regression_28 convert: toml datetime becomes json string" {
  assert_true(
    boundary_regression_28_contains(
      boundary_regression_28_t2j("a = 1979-05-27T07:32:00Z\n"),
      "1979-05-27",
    ),
  )
}

// ---------- Tools (18) ----------

///|
test "boundary_regression_28 tools: lint empty link" {
  assert_true(
    boundary_regression_28_has_rule(@moonmark.lint("[a]()\n"), "empty-link"),
  )
}

///|
test "boundary_regression_28 tools: lint undefined ref" {
  assert_true(
    boundary_regression_28_has_rule(@moonmark.lint("[a][b]\n"), "undefined-ref"),
  )
}

///|
test "boundary_regression_28 tools: lint heading jump" {
  assert_true(
    boundary_regression_28_has_rule(
      @moonmark.lint("# a\n### b\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_28 tools: lint unclosed code fence" {
  assert_true(
    boundary_regression_28_has_rule(
      @moonmark.lint("```\ncode\n"),
      "unclosed-code-fence",
    ),
  )
}

///|
test "boundary_regression_28 tools: lint table columns" {
  assert_true(
    boundary_regression_28_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_28 tools: lint clean document" {
  assert_eq(@moonmark.lint("# a\n\ntext\n").length(), 0)
}

///|
test "boundary_regression_28 tools: toc length" {
  assert_eq(@moonmark.table_of_contents("# Hello\n## World\n").length(), 2)
}

///|
test "boundary_regression_28 tools: toc first anchor" {
  assert_eq(
    @moonmark.table_of_contents("# Hello\n## World\n")[0].anchor,
    "hello",
  )
}

///|
test "boundary_regression_28 tools: slugify words" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_28 tools: slugify keeps underscore" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "boundary_regression_28 tools: diff same document no add or change" {
  let (added, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n"),
  )
  assert_eq(added, 0)
  assert_eq(changed, 0)
}

///|
test "boundary_regression_28 tools: diff changed heading counts one" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "boundary_regression_28 tools: diff html mentions new text" {
  assert_true(
    boundary_regression_28_contains(@moonmark.diff_html("# a\n", "# b\n"), "b"),
  )
}

///|
test "boundary_regression_28 tools: analyze word count" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "boundary_regression_28 tools: plain text export" {
  assert_true(
    boundary_regression_28_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_28 tools: latex export" {
  assert_true(
    boundary_regression_28_contains(@moonmark.to_latex("# Hi\n"), "Hi"),
  )
}

///|
test "boundary_regression_28 tools: stream feed plus finish equals whole render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n") + @moonmark.stream_finish(s)
  assert_eq(out, boundary_regression_28_md("# Hi\n"))
}

///|
test "boundary_regression_28 tools: regex alternation" {
  assert_true(boundary_regression_28_regex("a|b", "xb"))
}
