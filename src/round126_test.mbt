/// Round-126 tests (small round): expand the suite past 11300 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 18 — 125 new tests in total.
///

///|
fn r126_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r126_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r126_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r126_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r126_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r126_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r126_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r126_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r126_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r126_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r126_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r126_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r126_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r126_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r126_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r126_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r126 blocks: h4 with closing hashes" {
  assert_eq(r126_md("#### Hi ####\n"), "<h4>Hi</h4>\n")
}

///|
test "r126 blocks: h5 plain" {
  assert_eq(r126_md("##### Hi\n"), "<h5>Hi</h5>\n")
}

///|
test "r126 blocks: h6 plain" {
  assert_eq(r126_md("###### x\n"), "<h6>x</h6>\n")
}

///|
test "r126 blocks: setext h1" {
  assert_eq(r126_md("Hi\n==\n"), "<h1>Hi</h1>\n")
}

///|
test "r126 blocks: setext h2" {
  assert_eq(r126_md("Hi\n--\n"), "<h2>Hi</h2>\n")
}

///|
test "r126 blocks: thematic break dashes" {
  assert_eq(r126_md("---\n"), "<hr />\n")
}

///|
test "r126 blocks: thematic break underscores" {
  assert_eq(r126_md("___\n"), "<hr />\n")
}

///|
test "r126 blocks: fenced code with language" {
  assert_eq(
    r126_md("```js\ncode\n```\n"),
    "<pre><code class=\"language-js\">code\n</code></pre>\n",
  )
}

///|
test "r126 blocks: fenced code info with space" {
  assert_true(r126_contains(r126_md("``` js\ncode\n```\n"), "language-js"))
}

///|
test "r126 blocks: indented code two lines" {
  assert_eq(r126_md("    a\n    b\n"), "<pre><code>a\nb\n</code></pre>\n")
}

///|
test "r126 blocks: nested blockquote" {
  assert_true(r126_contains(r126_md("> > a\n"), "<blockquote>"))
}

///|
test "r126 blocks: blockquote with list" {
  assert_true(r126_contains(r126_md("> - a\n"), "<li>a</li>"))
}

///|
test "r126 blocks: ordered list starting at 0" {
  assert_eq(
    r126_md("0. a\n1. b\n"),
    "<ol start=\"0\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r126 blocks: ordered list with paren marker" {
  assert_eq(r126_md("1) a\n2) b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r126 blocks: unordered list with plus" {
  assert_eq(r126_md("+ a\n+ b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r126 blocks: loose list wraps items in p" {
  assert_true(r126_contains(r126_md("- a\n\n- b\n"), "<p>a</p>"))
}

///|
test "r126 blocks: soft break inside paragraph" {
  assert_eq(r126_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r126 blocks: empty document" {
  assert_eq(r126_md(""), "")
}

///|
test "r126 blocks: whitespace only document" {
  assert_eq(r126_md("   \n"), "")
}

///|
test "r126 blocks: html block div" {
  let out = r126_md("<div>\nfoo\n</div>\n")
  assert_true(r126_contains(out, "<div>") && r126_contains(out, "foo"))
}

// ---------- Markdown inline (17) ----------

///|
test "r126 inline: emphasis" {
  assert_eq(r126_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "r126 inline: strong" {
  assert_eq(r126_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r126 inline: underscore emphasis" {
  assert_eq(r126_md("_a_\n"), "<p><em>a</em></p>\n")
}

///|
test "r126 inline: code span" {
  assert_eq(r126_md("`a`\n"), "<p><code>a</code></p>\n")
}

///|
test "r126 inline: double backtick code span" {
  assert_eq(r126_md("``a b``\n"), "<p><code>a b</code></p>\n")
}

///|
test "r126 inline: inline link" {
  assert_eq(
    r126_md("[a](http://x.com)\n"),
    "<p><a href=\"http://x.com\">a</a></p>\n",
  )
}

///|
test "r126 inline: link with title" {
  assert_eq(
    r126_md("[a](http://x.com \"t\")\n"),
    "<p><a href=\"http://x.com\" title=\"t\">a</a></p>\n",
  )
}

///|
test "r126 inline: image" {
  assert_eq(
    r126_md("![a](http://x.com/i.png)\n"),
    "<p><img src=\"http://x.com/i.png\" alt=\"a\" /></p>\n",
  )
}

///|
test "r126 inline: autolink url" {
  assert_eq(
    r126_md("<http://x.com>\n"),
    "<p><a href=\"http://x.com\">http://x.com</a></p>\n",
  )
}

///|
test "r126 inline: autolink email" {
  assert_eq(
    r126_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r126 inline: escaped star" {
  assert_eq(r126_md("\\*\n"), "<p>*</p>\n")
}

///|
test "r126 inline: entity amp" {
  assert_eq(r126_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r126 inline: entity copy" {
  assert_eq(r126_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "r126 inline: hard break two spaces" {
  assert_eq(r126_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r126 inline: hard break backslash" {
  assert_eq(r126_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r126 inline: shortcut reference link" {
  assert_true(r126_contains(r126_md("[foo]\n\n[foo]: /url\n"), "href=\"/url\""))
}

///|
test "r126 inline: collapsed reference link" {
  assert_true(
    r126_contains(r126_md("[foo][]\n\n[foo]: /url\n"), "href=\"/url\""),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "r126 gfm: table basic" {
  let out = r126_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r126_contains(out, "<table>") && r126_contains(out, "<td>1</td>"))
}

///|
test "r126 gfm: table align right" {
  assert_true(
    r126_contains(r126_gfm("| a |\n|--:|\n| 1 |\n"), "align=\"right\""),
  )
}

///|
test "r126 gfm: table align center" {
  assert_true(
    r126_contains(r126_gfm("| a |\n|:-:|\n| 1 |\n"), "align=\"center\""),
  )
}

///|
test "r126 gfm: strikethrough" {
  assert_eq(r126_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "r126 gfm: task list unchecked" {
  assert_true(r126_contains(r126_gfm("- [ ] a\n"), "type=\"checkbox\""))
}

///|
test "r126 gfm: task list checked" {
  assert_true(r126_contains(r126_gfm("- [x] a\n"), "checked"))
}

///|
test "r126 gfm: footnote" {
  assert_true(r126_contains(r126_gfm("a[^1]\n\n[^1]: note\n"), "fn-1"))
}

///|
test "r126 gfm: footnote reuse second backref" {
  assert_true(
    r126_contains(r126_gfm("a[^f] b[^f]\n\n[^f]: note\n"), "fnref-f-2"),
  )
}

///|
test "r126 gfm: www autolink" {
  assert_true(
    r126_contains(
      r126_gfm("www.example.com\n"),
      "href=\"http://www.example.com\"",
    ),
  )
}

///|
test "r126 gfm: definition list" {
  let out = r126_deflist("Term\n: Def\n")
  assert_true(r126_contains(out, "<dl>") && r126_contains(out, "<dt>Term</dt>"))
}

///|
test "r126 gfm: superscript" {
  assert_true(r126_contains(r126_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r126 gfm: subscript" {
  assert_true(r126_contains(r126_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r126 gfm: inline math keeps content" {
  assert_true(r126_contains(r126_math("$x+1$\n"), "x+1"))
}

///|
test "r126 gfm: display math keeps content" {
  assert_true(r126_contains(r126_math("$$x+1$$\n"), "x+1"))
}

///|
test "r126 gfm: tagfilter escapes title tag" {
  assert_true(
    r126_contains(r126_gfm("<title>a</title>\n"), "&lt;title>a&lt;/title>"),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "r126 toml: integer" {
  assert_true(r126_toml_ok("a = 1\n"))
}

///|
test "r126 toml: negative integer" {
  assert_true(r126_toml_ok("a = -42\n"))
}

///|
test "r126 toml: float" {
  assert_true(r126_toml_ok("a = 3.14\n"))
}

///|
test "r126 toml: inf" {
  assert_true(r126_toml_ok("a = inf\n"))
}

///|
test "r126 toml: boolean" {
  assert_true(r126_toml_ok("a = true\n"))
}

///|
test "r126 toml: basic string" {
  assert_true(r126_toml_ok("a = \"hi\"\n"))
}

///|
test "r126 toml: multiline string" {
  assert_true(r126_toml_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r126 toml: array" {
  assert_true(r126_toml_ok("a = [1, 2]\n"))
}

///|
test "r126 toml: nested table" {
  assert_true(r126_toml_ok("[t]\na = 1\n"))
}

///|
test "r126 toml: dotted key" {
  assert_true(r126_toml_ok("a.b = 1\n"))
}

///|
test "r126 toml: datetime" {
  assert_true(r126_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r126 toml: local date" {
  assert_true(r126_toml_ok("a = 1979-05-27\n"))
}

///|
test "r126 toml: inline table" {
  assert_true(r126_toml_ok("a = { x = 1 }\n"))
}

///|
test "r126 toml: array of tables" {
  assert_true(r126_toml_ok("[[t]]\na = 1\n"))
}

///|
test "r126 toml: duplicate key rejected" {
  assert_true(!r126_toml_ok("a = 1\na = 2\n"))
}

///|
test "r126 toml: leading zero rejected" {
  assert_true(!r126_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r126 toml11: escape e" {
  assert_true(r126_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r126 toml11: escape x41" {
  assert_true(r126_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r126 toml11: multiline inline table" {
  assert_true(r126_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r126 toml11: inline table trailing comma" {
  assert_true(r126_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r126 toml11: time without seconds" {
  assert_true(r126_toml11_ok("a = 07:32\n"))
}

///|
test "r126 toml11: inline table newline after brace" {
  assert_true(r126_toml11_ok("a = {\n x = 1\n}\n"))
}

///|
test "r126 toml11: inline table comment" {
  assert_true(r126_toml11_ok("a = { x = 1, # hi\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r126 json: empty object" {
  assert_true(r126_json_ok("{}"))
}

///|
test "r126 json: empty array" {
  assert_true(r126_json_ok("[]"))
}

///|
test "r126 json: nested object array" {
  assert_true(r126_json_ok("{\"a\":{\"b\":[1,2]}}"))
}

///|
test "r126 json: unicode escape" {
  assert_true(r126_json_ok("\"\\u0041\""))
}

///|
test "r126 json: surrogate pair" {
  assert_true(r126_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r126 json: big integer accepted" {
  assert_true(r126_json_ok("123456789012345678901234567890"))
}

///|
test "r126 json: exponent" {
  assert_true(r126_json_ok("1e10"))
}

///|
test "r126 json: negative zero" {
  assert_true(r126_json_ok("-0"))
}

///|
test "r126 json: duplicate key last wins" {
  assert_true(r126_json_ok("{\"a\":1,\"a\":2}"))
}

///|
test "r126 json: trailing comma rejected" {
  assert_true(!r126_json_ok("{\"a\":1,}"))
}

///|
test "r126 json: single quotes rejected" {
  assert_true(!r126_json_ok("{'a':1}"))
}

///|
test "r126 json: control char in string rejected" {
  assert_true(!r126_json_ok("{\"a\":\"x\ny\"}"))
}

///|
test "r126 json: 100 level nesting parses" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r126_json_ok(s))
}

///|
test "r126 json: serialization sorts keys" {
  assert_eq(r126_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r126 json: int float cross-type equal" {
  let a = @moonmark.json_parse("1")
  let b = @moonmark.json_parse("1.0")
  match (a, b) {
    (Ok(va), Ok(vb)) => assert_true(@moonmark.json_equal(va, vb))
    _ => assert_true(false)
  }
}

// ---------- JSON Schema (11) ----------

///|
test "r126 schema: string type passes" {
  assert_true(r126_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r126 schema: string type rejects number" {
  assert_true(!r126_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r126 schema: array type passes" {
  assert_true(r126_schema_ok("[\"a\"]", "{\"type\":\"array\"}"))
}

///|
test "r126 schema: minimum passes" {
  assert_true(r126_schema_ok("5", "{\"minimum\":3}"))
}

///|
test "r126 schema: minimum rejects" {
  assert_true(!r126_schema_ok("2", "{\"minimum\":3}"))
}

///|
test "r126 schema: minLength passes" {
  assert_true(r126_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "r126 schema: minLength rejects" {
  assert_true(!r126_schema_ok("\"a\"", "{\"minLength\":2}"))
}

///|
test "r126 schema: required present" {
  assert_true(r126_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r126 schema: enum matches" {
  assert_true(r126_schema_ok("2", "{\"enum\":[1,2]}"))
}

///|
test "r126 schema: const matches" {
  assert_true(r126_schema_ok("3", "{\"const\":3}"))
}

///|
test "r126 schema: pattern matches" {
  assert_true(r126_schema_ok("\"abc123\"", "{\"pattern\":\"^abc\"}"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r126 convert: json to toml int" {
  assert_true(r126_contains(r126_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r126 convert: json to toml string" {
  assert_true(r126_contains(r126_j2t("{\"a\":\"x\"}"), "a = \"x\""))
}

///|
test "r126 convert: json to toml nested table" {
  assert_true(r126_contains(r126_j2t("{\"a\":{\"b\":1}}"), "[a]"))
}

///|
test "r126 convert: json null to toml errors" {
  assert_eq(r126_j2t("{\"a\":null}"), "ERR")
}

///|
test "r126 convert: toml to json int" {
  assert_true(r126_contains(r126_t2j("a = 1\n"), "1"))
}

///|
test "r126 convert: toml datetime becomes json string" {
  assert_true(
    r126_contains(r126_t2j("a = 1979-05-27T07:32:00Z\n"), "1979-05-27"),
  )
}

// ---------- Tools (18) ----------

///|
test "r126 tools: lint empty link" {
  assert_true(r126_has_rule(@moonmark.lint("[a]()\n"), "empty-link"))
}

///|
test "r126 tools: lint undefined ref" {
  assert_true(r126_has_rule(@moonmark.lint("[a][b]\n"), "undefined-ref"))
}

///|
test "r126 tools: lint heading jump" {
  assert_true(r126_has_rule(@moonmark.lint("# a\n### b\n"), "heading-jump"))
}

///|
test "r126 tools: lint unclosed code fence" {
  assert_true(
    r126_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r126 tools: lint table columns" {
  assert_true(
    r126_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r126 tools: lint clean document" {
  assert_eq(@moonmark.lint("# a\n\ntext\n").length(), 0)
}

///|
test "r126 tools: toc length" {
  assert_eq(@moonmark.table_of_contents("# Hello\n## World\n").length(), 2)
}

///|
test "r126 tools: toc first anchor" {
  assert_eq(
    @moonmark.table_of_contents("# Hello\n## World\n")[0].anchor,
    "hello",
  )
}

///|
test "r126 tools: slugify words" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r126 tools: slugify keeps underscore" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r126 tools: diff same document no add or change" {
  let (added, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n"),
  )
  assert_eq(added, 0)
  assert_eq(changed, 0)
}

///|
test "r126 tools: diff changed heading counts one" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r126 tools: diff html mentions new text" {
  assert_true(r126_contains(@moonmark.diff_html("# a\n", "# b\n"), "b"))
}

///|
test "r126 tools: analyze word count" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "r126 tools: plain text export" {
  assert_true(r126_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r126 tools: latex export" {
  assert_true(r126_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r126 tools: stream feed plus finish equals whole render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n") + @moonmark.stream_finish(s)
  assert_eq(out, r126_md("# Hi\n"))
}

///|
test "r126 tools: regex alternation" {
  assert_true(r126_regex("a|b", "xb"))
}
