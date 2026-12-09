///|
/// Round-92 tests (small round): expand the suite past 7200 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 91 cases: h3/h4/h5 headings, setext h2, underscore and
/// spaced-dash thematic breaks, rust/tilde fences, indented code,
/// two-paragraph and nested blockquotes, plus/asterisk bullets,
/// start-5 ordered lists, loose lists, continued list items,
/// HTML comment blocks, titled reference definitions, two-line
/// paragraphs, underscore emphasis/strong, triple emphasis,
/// backtick code spans, escapes, numeric entities, email/http
/// autolinks, titled images, angle destinations, collapsed/full
/// refs, emphasis in link text, backslash hard breaks, table
/// alignment, uppercase task lists, single-tilde strikethrough,
/// footnote reuse, www/email autolinks, definition lists,
/// super/subscript, inline/display math, tagfilter, TOML
/// scalars/dates/arrays/inline tables/dotted keys, TOML 1.1
/// escapes and multiline inline tables, JSON values/escapes/
/// rejects, schema boundaries and local $ref, conversion
/// round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r92_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r92_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r92_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r92_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r92_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r92_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r92_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r92_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r92_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r92_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r92_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r92_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r92_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r92_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r92_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r92_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r92 md: h3 heading" {
  assert_eq(r92_md("### foo\n"), "<h3>foo</h3>\n")
}

///|
test "r92 md: h4 heading" {
  assert_eq(r92_md("#### foo\n"), "<h4>foo</h4>\n")
}

///|
test "r92 md: h5 heading" {
  assert_eq(r92_md("##### foo\n"), "<h5>foo</h5>\n")
}

///|
test "r92 md: setext h2 trailing spaces" {
  assert_eq(r92_md("Foo  \n---\n"), "<h2>Foo</h2>\n")
}

///|
test "r92 md: thematic break underscores" {
  assert_eq(r92_md("___\n"), "<hr />\n")
}

///|
test "r92 md: thematic break spaced dashes" {
  assert_eq(r92_md("- - -\n"), "<hr />\n")
}

///|
test "r92 md: fenced code with rust info" {
  assert_eq(
    r92_md("```rust\nlet x = 1;\n```\n"),
    "<pre><code class=\"language-rust\">let x = 1;\n</code></pre>\n",
  )
}

///|
test "r92 md: tilde fenced code" {
  assert_eq(r92_md("~~~\ncode\n~~~\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r92 md: indented code block" {
  assert_eq(r92_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r92 md: blockquote two paragraphs" {
  assert_eq(
    r92_md("> a\n>\n> b\n"),
    "<blockquote>\n<p>a</p>\n<p>b</p>\n</blockquote>\n",
  )
}

///|
test "r92 md: nested blockquote" {
  assert_eq(
    r92_md("> > deep\n"),
    "<blockquote>\n<blockquote>\n<p>deep</p>\n</blockquote>\n</blockquote>\n",
  )
}

///|
test "r92 md: plus bullet list" {
  assert_eq(r92_md("+ a\n+ b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r92 md: asterisk bullet list" {
  assert_eq(r92_md("* a\n* b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r92 md: ordered list start 5" {
  assert_eq(
    r92_md("5. a\n6. b\n"),
    "<ol start=\"5\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r92 md: loose list wraps items in paragraphs" {
  assert_eq(
    r92_md("- a\n\n- b\n"),
    "<ul>\n<li>\n<p>a</p>\n</li>\n<li>\n<p>b</p>\n</li>\n</ul>\n",
  )
}

///|
test "r92 md: continued list item" {
  assert_eq(
    r92_md("- a\n  continued\n"),
    "<ul>\n<li>a\ncontinued</li>\n</ul>\n",
  )
}

///|
test "r92 md: HTML comment block" {
  assert_eq(r92_md("<!-- hi -->\n"), "<!-- hi -->\n")
}

///|
test "r92 md: HTML div block" {
  assert_eq(r92_md("<div>\nfoo\n</div>\n"), "<div>\nfoo\n</div>\n")
}

///|
test "r92 md: titled reference definition" {
  assert_eq(
    r92_md("[foo]: /url \"title\"\n\n[foo]\n"),
    "<p><a href=\"/url\" title=\"title\">foo</a></p>\n",
  )
}

///|
test "r92 md: two-line paragraph soft break" {
  assert_eq(r92_md("foo\nbar\n"), "<p>foo\nbar</p>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r92 inline: underscore emphasis" {
  assert_eq(r92_md("_foo_\n"), "<p><em>foo</em></p>\n")
}

///|
test "r92 inline: underscore strong" {
  assert_eq(r92_md("__foo__\n"), "<p><strong>foo</strong></p>\n")
}

///|
test "r92 inline: triple asterisk emphasis" {
  assert_eq(r92_md("***foo***\n"), "<p><em><strong>foo</strong></em></p>\n")
}

///|
test "r92 inline: double backtick code span" {
  assert_eq(r92_md("`` `foo` ``\n"), "<p><code>`foo`</code></p>\n")
}

///|
test "r92 inline: escaped asterisks" {
  assert_eq(r92_md("\\*foo\\*\n"), "<p>*foo*</p>\n")
}

///|
test "r92 inline: escaped backslash" {
  assert_eq(r92_md("\\\\\n"), "<p>\\</p>\n")
}

///|
test "r92 inline: amp entity" {
  assert_eq(r92_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r92 inline: decimal numeric entity" {
  assert_eq(r92_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r92 inline: hex numeric entity" {
  assert_eq(r92_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r92 inline: email autolink" {
  assert_eq(
    r92_md("<foo@example.com>\n"),
    "<p><a href=\"mailto:foo@example.com\">foo@example.com</a></p>\n",
  )
}

///|
test "r92 inline: http autolink" {
  assert_eq(
    r92_md("<http://example.com>\n"),
    "<p><a href=\"http://example.com\">http://example.com</a></p>\n",
  )
}

///|
test "r92 inline: titled image" {
  assert_eq(
    r92_md("![alt](/url \"t\")\n"),
    "<p><img src=\"/url\" alt=\"alt\" title=\"t\" /></p>\n",
  )
}

///|
test "r92 inline: angle-bracket destination" {
  assert_eq(r92_md("[a](</my url>)\n"), "<p><a href=\"/my%20url\">a</a></p>\n")
}

///|
test "r92 inline: collapsed reference" {
  assert_eq(
    r92_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r92 inline: full reference" {
  assert_eq(
    r92_md("[foo][bar]\n\n[bar]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r92 inline: emphasis in link text" {
  assert_eq(
    r92_md("[*foo*](/url)\n"),
    "<p><a href=\"/url\"><em>foo</em></a></p>\n",
  )
}

///|
test "r92 inline: backslash hard break" {
  assert_eq(r92_md("foo\\\nbar\n"), "<p>foo<br />\nbar</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r92 gfm: table left align" {
  assert_true(r92_contains(r92_gfm("| a |\n|:--|\n| b |\n"), "align=\"left\""))
}

///|
test "r92 gfm: table centre and right align" {
  let out = r92_gfm("| a | b |\n|:---:|---:|\n| 1 | 2 |\n")
  assert_true(
    r92_contains(out, "align=\"center\"") &&
    r92_contains(out, "align=\"right\""),
  )
}

///|
test "r92 gfm: task list unchecked" {
  assert_true(r92_contains(r92_gfm("- [ ] todo\n"), "type=\"checkbox\""))
}

///|
test "r92 gfm: task list checked uppercase X" {
  let out = r92_gfm("- [X] done\n")
  assert_true(
    r92_contains(out, "type=\"checkbox\"") && r92_contains(out, "checked"),
  )
}

///|
test "r92 gfm: double tilde strikethrough" {
  assert_eq(r92_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r92 gfm: single tilde strikethrough" {
  assert_eq(r92_gfm("~gone~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r92 gfm: footnote reused twice" {
  let out = r92_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r92_contains(out, "footnote") && r92_contains(out, "note"))
}

///|
test "r92 gfm: www autolink" {
  assert_true(r92_contains(r92_gfm("see www.example.com\n"), "www.example.com"))
}

///|
test "r92 gfm: bare email autolink" {
  assert_true(
    r92_contains(r92_gfm("mail foo@example.com\n"), "mailto:foo@example.com"),
  )
}

///|
test "r92 gfm: definition list renders dl" {
  assert_true(r92_contains(r92_deflist("Term\n: def\n"), "<dl>"))
}

///|
test "r92 gfm: superscript renders sup" {
  assert_true(r92_contains(r92_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r92 gfm: subscript renders sub" {
  assert_true(r92_contains(r92_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r92 gfm: inline math kept" {
  assert_true(r92_contains(r92_math("$x+1$\n"), "x+1"))
}

///|
test "r92 gfm: display math kept" {
  assert_true(r92_contains(r92_math("$$\nx\n$$\n"), "x"))
}

///|
test "r92 gfm: tagfilter escapes opening bracket only" {
  assert_true(
    r92_contains(r92_gfm("<title>x</title>\n"), "&lt;title>x&lt;/title>"),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "r92 toml: integer zero" {
  assert_true(r92_toml_ok("a = 0\n"))
}

///|
test "r92 toml: negative integer" {
  assert_true(r92_toml_ok("a = -42\n"))
}

///|
test "r92 toml: float value" {
  assert_true(r92_toml_ok("a = 3.14\n"))
}

///|
test "r92 toml: float exponent" {
  assert_true(r92_toml_ok("a = 1e6\n"))
}

///|
test "r92 toml: boolean false" {
  assert_true(r92_toml_ok("a = false\n"))
}

///|
test "r92 toml: basic string escape tab" {
  assert_true(r92_toml_ok("a = \"tab\\there\"\n"))
}

///|
test "r92 toml: multiline basic string" {
  assert_true(r92_toml_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r92 toml: literal string backslash" {
  assert_true(r92_toml_ok("a = 'C:\\\\path'\n"))
}

///|
test "r92 toml: array of integers" {
  assert_true(r92_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r92 toml: nested arrays" {
  assert_true(r92_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r92 toml: inline table" {
  assert_true(r92_toml_ok("a = {x = 1, y = 2}\n"))
}

///|
test "r92 toml: local date" {
  assert_true(r92_toml_ok("a = 1979-05-27\n"))
}

///|
test "r92 toml: local time" {
  assert_true(r92_toml_ok("a = 07:32:00\n"))
}

///|
test "r92 toml: datetime with Z" {
  assert_true(r92_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r92 toml: dotted key" {
  assert_true(r92_toml_ok("a.b.c = 1\n"))
}

///|
test "r92 toml: duplicate key rejected" {
  assert_true(!r92_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r92 toml11: escape e accepted" {
  assert_true(r92_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r92 toml11: escape e rejected in 1.0" {
  assert_true(!r92_toml_ok("a = \"\\e\"\n"))
}

///|
test "r92 toml11: hex escape accepted" {
  assert_true(r92_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r92 toml11: multiline inline table" {
  assert_true(r92_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r92 toml11: inline table trailing comma" {
  assert_true(r92_toml11_ok("a = {x = 1,}\n"))
}

///|
test "r92 toml11: time without seconds" {
  assert_true(r92_toml11_ok("a = 07:32\n"))
}

///|
test "r92 toml11: unicode escape still works" {
  assert_true(r92_toml11_ok("a = \"\\u0041\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r92 json: null serializes to null" {
  assert_eq(r92_json_ser("null"), "null")
}

///|
test "r92 json: booleans serialize" {
  assert_eq(r92_json_ser("true"), "true")
  assert_eq(r92_json_ser("false"), "false")
}

///|
test "r92 json: empty array" {
  assert_eq(r92_json_ser("[]"), "[]")
}

///|
test "r92 json: empty object" {
  assert_eq(r92_json_ser("{}"), "{}")
}

///|
test "r92 json: nested object round trip" {
  assert_eq(r92_json_ser("{\"a\":{\"b\":1}}"), "{\"a\":{\"b\":1}}")
}

///|
test "r92 json: integer value" {
  assert_eq(r92_json_ser("42"), "42")
}

///|
test "r92 json: negative float" {
  assert_eq(r92_json_ser("-1.5"), "-1.5")
}

///|
test "r92 json: exponent accepted" {
  assert_true(r92_json_ok("1.5e3"))
}

///|
test "r92 json: unicode escape decodes" {
  assert_eq(r92_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r92 json: escaped slash round trip" {
  assert_eq(r92_json_ser("\"a\\/b\""), "\"a/b\"")
}

///|
test "r92 json: duplicate key last wins" {
  assert_eq(r92_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r92 json: trailing comma rejected" {
  assert_true(!r92_json_ok("[1,]"))
}

///|
test "r92 json: single quotes rejected" {
  assert_true(!r92_json_ok("'a'"))
}

///|
test "r92 json: leading zero rejected" {
  assert_true(!r92_json_ok("01"))
}

// ---------- JSON Schema (11) ----------

///|
test "r92 schema: type string accepts string" {
  assert_true(r92_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r92 schema: type string rejects number" {
  assert_true(!r92_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r92 schema: minimum boundary inclusive" {
  assert_true(r92_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r92 schema: maximum boundary inclusive" {
  assert_true(r92_schema_ok("5", "{\"maximum\":5}"))
}

///|
test "r92 schema: minLength boundary" {
  assert_true(r92_schema_ok("\"abc\"", "{\"minLength\":3}"))
}

///|
test "r92 schema: maxLength boundary" {
  assert_true(r92_schema_ok("\"abc\"", "{\"maxLength\":3}"))
}

///|
test "r92 schema: required missing property fails" {
  assert_true(!r92_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r92 schema: enum accepts listed value" {
  assert_true(r92_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r92 schema: const accepts exact value" {
  assert_true(r92_schema_ok("42", "{\"const\":42}"))
}

///|
test "r92 schema: allOf both branches" {
  assert_true(
    r92_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":9}]}"),
  )
}

///|
test "r92 schema: local ref resolves" {
  assert_true(
    r92_schema_ok(
      "\"x\"", "{\"$defs\":{\"s\":{\"type\":\"string\"}},\"$ref\":\"#/$defs/s\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r92 convert: json object to toml" {
  assert_eq(r92_j2t("{\"a\":1}"), "a = 1\n")
}

///|
test "r92 convert: json array to toml" {
  assert_eq(r92_j2t("{\"a\":[1,2]}"), "a = [1, 2]\n")
}

///|
test "r92 convert: toml int to json" {
  assert_true(r92_contains(r92_t2j("a = 1\n"), "\"a\""))
}

///|
test "r92 convert: toml bool to json" {
  assert_true(r92_contains(r92_t2j("a = true\n"), "true"))
}

///|
test "r92 convert: json null to toml errors" {
  assert_eq(r92_j2t("{\"a\":null}"), "ERR")
}

///|
test "r92 convert: toml datetime to json string" {
  assert_true(r92_contains(r92_t2j("a = 1979-05-27\n"), "1979-05-27"))
}

// ---------- Tools (16) ----------

///|
test "r92 tool: lint empty link" {
  assert_true(r92_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r92 tool: lint undefined reference" {
  assert_true(r92_has_rule(@moonmark.lint("[foo][bar]\n"), "undefined-ref"))
}

///|
test "r92 tool: lint heading jump" {
  assert_true(r92_has_rule(@moonmark.lint("# a\n\n### b\n"), "heading-jump"))
}

///|
test "r92 tool: lint unclosed code fence" {
  assert_true(r92_has_rule(@moonmark.lint("```\nfoo\n"), "unclosed-code-fence"))
}

///|
test "r92 tool: lint table columns" {
  assert_true(
    r92_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| c |\n"),
      "table-columns",
    ),
  )
}

///|
test "r92 tool: lint malformed link" {
  assert_true(r92_has_rule(@moonmark.lint("[foo](\n"), "malformed-link"))
}

///|
test "r92 tool: lint undefined footnote" {
  assert_true(r92_has_rule(@moonmark.lint("foo[^1]\n"), "undefined-footnote"))
}

///|
test "r92 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "r92 tool: slugify lowercases and hyphenates" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r92 tool: toc finds two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r92 tool: diff identical docs unchanged" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n"),
  )
  assert_true(added == 0 && removed == 0 && changed == 0)
}

///|
test "r92 tool: diff added paragraph counted" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n\n# b\n"),
  )
  assert_true(added > 0)
}

///|
test "r92 tool: stream feed plus finish equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "# hi\n\nfoo\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(part + tail, r92_md("# hi\n\nfoo\n"))
}

///|
test "r92 tool: regex digit pattern matches" {
  assert_true(r92_regex("\\d+", "abc123"))
}

///|
test "r92 tool: regex invalid pattern not valid" {
  assert_true(!@moonmark.regex_is_valid("["))
}

///|
test "r92 tool: analyse word count" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
}
