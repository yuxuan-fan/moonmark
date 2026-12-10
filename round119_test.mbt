/// Round-119 tests (small round): expand the suite past 10500 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r119_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r119_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r119_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r119_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r119_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r119_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r119_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r119_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r119_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r119_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r119_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r119_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r119_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r119_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r119_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r119_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r119 blocks: h1 plain" {
  assert_eq(r119_md("# Hello\n"), "<h1>Hello</h1>\n")
}

///|
test "r119 blocks: h2 plain" {
  assert_eq(r119_md("## Hello\n"), "<h2>Hello</h2>\n")
}

///|
test "r119 blocks: h6 plain" {
  assert_eq(r119_md("###### Deep\n"), "<h6>Deep</h6>\n")
}

///|
test "r119 blocks: seven hashes is paragraph" {
  assert_eq(r119_md("####### Not heading\n"), "<p>####### Not heading</p>\n")
}

///|
test "r119 blocks: paragraph" {
  assert_eq(r119_md("hello world\n"), "<p>hello world</p>\n")
}

///|
test "r119 blocks: two paragraphs" {
  assert_eq(r119_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "r119 blocks: setext h1" {
  assert_eq(r119_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "r119 blocks: setext h2" {
  assert_eq(r119_md("Title\n-----\n"), "<h2>Title</h2>\n")
}

///|
test "r119 blocks: hr dashes" {
  assert_eq(r119_md("---\n"), "<hr />\n")
}

///|
test "r119 blocks: hr asterisks" {
  assert_eq(r119_md("***\n"), "<hr />\n")
}

///|
test "r119 blocks: hr underscores" {
  assert_eq(r119_md("___\n"), "<hr />\n")
}

///|
test "r119 blocks: blockquote" {
  assert_eq(
    r119_md("> quoted\n"),
    "<blockquote>\n<p>quoted</p>\n</blockquote>\n",
  )
}

///|
test "r119 blocks: nested blockquote" {
  assert_eq(
    r119_md("> a\n> > b\n"),
    "<blockquote>\n<p>a</p>\n<blockquote>\n<p>b</p>\n</blockquote>\n</blockquote>\n",
  )
}

///|
test "r119 blocks: unordered list" {
  assert_eq(r119_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r119 blocks: plus list" {
  assert_eq(r119_md("+ a\n+ b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r119 blocks: star list" {
  assert_eq(r119_md("* a\n* b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r119 blocks: ordered list" {
  assert_eq(r119_md("1. a\n2. b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r119 blocks: fenced code" {
  assert_eq(r119_md("```\ncode\n```\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r119 blocks: indented code" {
  assert_eq(r119_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r119 blocks: empty document" {
  assert_eq(r119_md(""), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r119 inline: emphasis" {
  assert_eq(r119_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r119 inline: strong" {
  assert_eq(r119_md("**strong**\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r119 inline: underscore emphasis" {
  assert_eq(r119_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r119 inline: underscore strong" {
  assert_eq(r119_md("__strong__\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r119 inline: triple emphasis" {
  assert_eq(r119_md("***both***\n"), "<p><em><strong>both</strong></em></p>\n")
}

///|
test "r119 inline: code span" {
  assert_eq(r119_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r119 inline: code span double backtick" {
  assert_eq(r119_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r119 inline: inline link" {
  assert_eq(
    r119_md("[text](https://example.com)\n"),
    "<p><a href=\"https://example.com\">text</a></p>\n",
  )
}

///|
test "r119 inline: link with title" {
  assert_eq(
    r119_md("[text](https://example.com \"Title\")\n"),
    "<p><a href=\"https://example.com\" title=\"Title\">text</a></p>\n",
  )
}

///|
test "r119 inline: image" {
  assert_eq(
    r119_md("![alt](img.png)\n"),
    "<p><img src=\"img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r119 inline: reference link" {
  assert_eq(
    r119_md("[foo][bar]\n\n[bar]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r119 inline: collapsed reference link" {
  assert_eq(
    r119_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r119 inline: shortcut reference link" {
  assert_eq(
    r119_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r119 inline: autolink url" {
  assert_eq(
    r119_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r119 inline: autolink email" {
  assert_eq(
    r119_md("<user@example.com>\n"),
    "<p><a href=\"mailto:user@example.com\">user@example.com</a></p>\n",
  )
}

///|
test "r119 inline: escaped star" {
  assert_eq(r119_md("a\\*b\n"), "<p>a*b</p>\n")
}

///|
test "r119 inline: ampersand entity" {
  assert_eq(r119_md("AT&T\n"), "<p>AT&amp;T</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r119 gfm: strikethrough" {
  assert_eq(r119_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r119 gfm: single tilde strikethrough" {
  assert_eq(r119_gfm("~gone~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r119 gfm: table renders" {
  let out = r119_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r119_contains(out, "<table>"))
  assert_true(r119_contains(out, "<td>1</td>"))
}

///|
test "r119 gfm: table center align" {
  let out = r119_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r119_contains(out, "align=\"center\""))
}

///|
test "r119 gfm: table right align" {
  let out = r119_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(r119_contains(out, "align=\"right\""))
}

///|
test "r119 gfm: task list checked" {
  let out = r119_gfm("- [x] done\n")
  assert_true(r119_contains(out, "checked"))
  assert_true(r119_contains(out, "type=\"checkbox\""))
}

///|
test "r119 gfm: task list unchecked" {
  let out = r119_gfm("- [ ] todo\n")
  assert_true(r119_contains(out, "type=\"checkbox\""))
  assert_false(r119_contains(out, "checked"))
}

///|
test "r119 gfm: footnote renders" {
  let out = r119_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r119_contains(out, "fn-1"))
}

///|
test "r119 gfm: footnote backref" {
  let out = r119_gfm("text[^a]\n\n[^a]: note\n")
  assert_true(r119_contains(out, "fnref-a"))
}

///|
test "r119 gfm: www autolink" {
  let out = r119_gfm("visit www.example.com now\n")
  assert_true(r119_contains(out, "www.example.com"))
}

///|
test "r119 gfm: superscript" {
  let out = r119_sup("x^2^\n")
  assert_true(r119_contains(out, "<sup>2</sup>"))
}

///|
test "r119 gfm: subscript" {
  let out = r119_sub("H~2~O\n")
  assert_true(r119_contains(out, "<sub>2</sub>"))
}

///|
test "r119 gfm: definition list" {
  let out = r119_deflist("Term\n: Definition\n")
  assert_true(r119_contains(out, "<dl>"))
  assert_true(r119_contains(out, "<dt>Term</dt>"))
}

///|
test "r119 gfm: math inline keeps content" {
  let out = r119_math("$x + y$\n")
  assert_true(r119_contains(out, "x"))
}

///|
test "r119 gfm: math display keeps content" {
  let out = r119_math("$$E = mc^2$$\n")
  assert_true(r119_contains(out, "E"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r119 toml: bare key integer" {
  assert_true(r119_toml_ok("a = 1\n"))
}

///|
test "r119 toml: string value" {
  assert_true(r119_toml_ok("a = \"hello\"\n"))
}

///|
test "r119 toml: literal string" {
  assert_true(r119_toml_ok("a = 'hello'\n"))
}

///|
test "r119 toml: boolean" {
  assert_true(r119_toml_ok("a = true\nb = false\n"))
}

///|
test "r119 toml: float" {
  assert_true(r119_toml_ok("a = 3.14\n"))
}

///|
test "r119 toml: hex integer" {
  assert_true(r119_toml_ok("a = 0xFF\n"))
}

///|
test "r119 toml: octal integer" {
  assert_true(r119_toml_ok("a = 0o17\n"))
}

///|
test "r119 toml: binary integer" {
  assert_true(r119_toml_ok("a = 0b101\n"))
}

///|
test "r119 toml: underscore integer" {
  assert_true(r119_toml_ok("a = 1_000\n"))
}

///|
test "r119 toml: array" {
  assert_true(r119_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r119 toml: inline table" {
  assert_true(r119_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r119 toml: table header" {
  assert_true(r119_toml_ok("[a]\nb = 1\n"))
}

///|
test "r119 toml: array of tables" {
  assert_true(r119_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r119 toml: duplicate key rejected" {
  assert_false(r119_toml_ok("a = 1\na = 2\n"))
}

///|
test "r119 toml: leading zero rejected" {
  assert_false(r119_toml_ok("a = 01\n"))
}

///|
test "r119 toml: bare key with dash" {
  assert_true(r119_toml_ok("my-key = 1\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r119 toml11: escape e" {
  assert_true(r119_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r119 toml11: escape x41" {
  assert_true(r119_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r119 toml11: multiline inline table" {
  assert_true(r119_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r119 toml11: time without seconds" {
  assert_true(r119_toml11_ok("a = 07:32\n"))
}

///|
test "r119 toml11: escape e rejected in v10" {
  assert_false(r119_toml_ok("a = \"\\e\"\n"))
}

///|
test "r119 toml11: inline table trailing comma" {
  assert_true(r119_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r119 toml11: inline table comment" {
  assert_true(r119_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r119 json: object" {
  assert_true(r119_json_ok("{\"a\": 1}"))
}

///|
test "r119 json: array" {
  assert_true(r119_json_ok("[1, 2, 3]"))
}

///|
test "r119 json: nested" {
  assert_true(r119_json_ok("{\"a\": {\"b\": [true, null]}}"))
}

///|
test "r119 json: string escapes" {
  assert_true(r119_json_ok("\"a\\n\\t\\\"b\\\"\""))
}

///|
test "r119 json: unicode escape" {
  assert_true(r119_json_ok("\"\\u4e2d\\u6587\""))
}

///|
test "r119 json: exponent" {
  assert_true(r119_json_ok("1.5e10"))
}

///|
test "r119 json: negative zero" {
  assert_true(r119_json_ok("-0"))
}

///|
test "r119 json: trailing comma rejected" {
  assert_false(r119_json_ok("[1, 2,]"))
}

///|
test "r119 json: single quotes rejected" {
  assert_false(r119_json_ok("{'a': 1}"))
}

///|
test "r119 json: trailing content rejected" {
  assert_false(r119_json_ok("{} {}"))
}

///|
test "r119 json: serialize sorts keys" {
  assert_eq(r119_json_ser("{\"b\": 2, \"a\": 1}"), "{\"a\":1,\"b\":2}")
}

///|
test "r119 json: serialize array" {
  assert_eq(r119_json_ser("[1, 2, 3]"), "[1,2,3]")
}

///|
test "r119 json: serialize nested" {
  assert_eq(r119_json_ser("{\"a\": [true, null]}"), "{\"a\":[true,null]}")
}

///|
test "r119 json: serialize string" {
  assert_eq(r119_json_ser("\"hi\""), "\"hi\"")
}

// ---------- JSON Schema (11) ----------

///|
test "r119 schema: type string ok" {
  assert_true(r119_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r119 schema: type string fails" {
  assert_false(r119_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r119 schema: type array" {
  assert_true(r119_schema_ok("1", "{\"type\": [\"string\", \"integer\"]}"))
}

///|
test "r119 schema: minimum" {
  assert_true(r119_schema_ok("5", "{\"minimum\": 5}"))
  assert_false(r119_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r119 schema: maximum" {
  assert_true(r119_schema_ok("5", "{\"maximum\": 5}"))
  assert_false(r119_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r119 schema: minLength" {
  assert_true(r119_schema_ok("\"abc\"", "{\"minLength\": 3}"))
  assert_false(r119_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r119 schema: required" {
  assert_true(r119_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
  assert_false(r119_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r119 schema: enum" {
  assert_true(r119_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
  assert_false(r119_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r119 schema: const" {
  assert_true(r119_schema_ok("42", "{\"const\": 42}"))
  assert_false(r119_schema_ok("43", "{\"const\": 42}"))
}

///|
test "r119 schema: minItems" {
  assert_true(r119_schema_ok("[1, 2]", "{\"minItems\": 2}"))
  assert_false(r119_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r119 schema: pattern" {
  assert_true(r119_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
  assert_false(
    r119_schema_ok("\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r119 conv: json int to toml" {
  assert_true(r119_contains(r119_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r119 conv: json string to toml" {
  assert_true(r119_contains(r119_j2t("{\"a\": \"hi\"}"), "a = \"hi\""))
}

///|
test "r119 conv: json bool to toml" {
  assert_true(r119_contains(r119_j2t("{\"a\": true}"), "a = true"))
}

///|
test "r119 conv: json null to toml errors" {
  assert_eq(r119_j2t("{\"a\": null}"), "ERR")
}

///|
test "r119 conv: toml to json has key" {
  assert_true(r119_contains(r119_t2j("a = 1\n"), "a"))
}

///|
test "r119 conv: toml string to json has value" {
  assert_true(r119_contains(r119_t2j("a = \"hi\"\n"), "hi"))
}

// ---------- Tools (16) ----------

///|
test "r119 tools: lint empty link" {
  assert_true(r119_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r119 tools: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "r119 tools: lint heading jump" {
  assert_true(r119_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r119 tools: lint unclosed fence" {
  assert_true(
    r119_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r119 tools: toc two headings" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
}

///|
test "r119 tools: toc anchor" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(entries[0].anchor, "hello-world")
}

///|
test "r119 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r119 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r119 tools: diff identical no adds" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
}

///|
test "r119 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_eq(changed, 1)
}

///|
test "r119 tools: plain text keeps words" {
  let out = @moonmark.to_plain_text("# Hi\n\nsome text\n")
  assert_true(r119_contains(out, "Hi"))
  assert_true(r119_contains(out, "some text"))
}

///|
test "r119 tools: latex keeps heading" {
  let out = @moonmark.to_latex("# Hi\n")
  assert_true(r119_contains(out, "Hi"))
}

///|
test "r119 tools: regex digits" {
  assert_true(r119_regex("\\d+", "abc123"))
}

///|
test "r119 tools: regex no match" {
  assert_false(r119_regex("^a", "ba"))
}

///|
test "r119 tools: regex invalid pattern" {
  assert_false(@moonmark.regex_is_valid("[a-z"))
}

///|
test "r119 tools: stream round trip" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n") + @moonmark.stream_finish(s)
  assert_true(r119_contains(out, "<h1>Hi</h1>"))
}
