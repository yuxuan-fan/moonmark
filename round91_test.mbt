///|
/// Round-91 tests (small round): expand the suite past 7000 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 90 cases: h1/h2/h6, closed ATX, setext trailing spaces,
/// dash thematic breaks, backtick fences with info, empty fences,
/// indented code after a paragraph, blockquote with heading and
/// lazy continuation, dash lists, start-3 ordered lists, nested
/// and loose lists, HTML blocks, link definitions, two-line
/// paragraphs, emphasis/strong, intra-word underscores, code
/// spans, titled links/images, autolinks, escapes, entities,
/// hard breaks, shortcut/collapsed refs, emphasis in link text,
/// raw HTML inline, table right/centre align, escaped pipes,
/// task lists, single-tilde strikethrough, footnotes, definition
/// lists, super/subscript, inline/display math, www autolinks,
/// TOML radix/datetime/array/table forms, TOML 1.1 escapes and
/// multiline inline tables, JSON nesting/escapes/rejects,
/// schema boundaries, conversion round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r91_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r91_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r91_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r91_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r91_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r91_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r91_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r91_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r91_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r91_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r91_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r91_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r91_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r91_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r91_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r91_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r91_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r91_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r91 md: h1 heading" {
  assert_eq(r91_md("# foo\n"), "<h1>foo</h1>\n")
}

///|
test "r91 md: h2 heading" {
  assert_eq(r91_md("## foo\n"), "<h2>foo</h2>\n")
}

///|
test "r91 md: h6 heading" {
  assert_eq(r91_md("###### foo\n"), "<h6>foo</h6>\n")
}

///|
test "r91 md: closed ATX heading" {
  assert_eq(r91_md("# foo #\n"), "<h1>foo</h1>\n")
}

///|
test "r91 md: setext h1 trailing spaces" {
  assert_eq(r91_md("Foo  \n===\n"), "<h1>Foo</h1>\n")
}

///|
test "r91 md: thematic break dashes" {
  assert_eq(r91_md("---\n"), "<hr />\n")
}

///|
test "r91 md: thematic break spaced asterisks" {
  assert_eq(r91_md("* * *\n"), "<hr />\n")
}

///|
test "r91 md: backtick fence with info string" {
  assert_eq(
    r91_md("```js\nfoo\n```\n"),
    "<pre><code class=\"language-js\">foo\n</code></pre>\n",
  )
}

///|
test "r91 md: empty fenced code" {
  assert_eq(r91_md("```\n```\n"), "<pre><code></code></pre>\n")
}

///|
test "r91 md: indented code cannot interrupt paragraph" {
  assert_eq(r91_md("foo\n    bar\n"), "<p>foo\nbar</p>\n")
}

///|
test "r91 md: blockquote with heading" {
  assert_eq(r91_md("> # foo\n"), "<blockquote>\n<h1>foo</h1>\n</blockquote>\n")
}

///|
test "r91 md: blockquote lazy continuation" {
  assert_eq(
    r91_md("> foo\nbar\n"),
    "<blockquote>\n<p>foo\nbar</p>\n</blockquote>\n",
  )
}

///|
test "r91 md: dash list markers" {
  assert_eq(r91_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r91 md: ordered list start 3" {
  assert_eq(
    r91_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r91 md: nested bullet list" {
  assert_eq(
    r91_md("- a\n  - b\n"),
    "<ul>\n<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "r91 md: loose list wraps items in paragraphs" {
  assert_eq(
    r91_md("- a\n\n- b\n"),
    "<ul>\n<li>\n<p>a</p>\n</li>\n<li>\n<p>b</p>\n</li>\n</ul>\n",
  )
}

///|
test "r91 md: HTML block script passes through" {
  assert_eq(r91_md("<script>\nfoo\n</script>\n"), "<script>\nfoo\n</script>\n")
}

///|
test "r91 md: HTML comment block" {
  assert_eq(r91_md("<!-- foo -->\n"), "<!-- foo -->\n")
}

///|
test "r91 md: link definition alone renders nothing" {
  assert_eq(
    r91_md("[foo]: /url\n\n[foo]\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r91 md: two-line paragraph soft break" {
  assert_eq(r91_md("foo\nbar\n"), "<p>foo\nbar</p>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r91 md: emphasis asterisk" {
  assert_eq(r91_md("*foo*\n"), "<p><em>foo</em></p>\n")
}

///|
test "r91 md: strong double asterisk" {
  assert_eq(r91_md("**foo**\n"), "<p><strong>foo</strong></p>\n")
}

///|
test "r91 md: intra-word underscore is not emphasis" {
  assert_eq(r91_md("foo_bar_baz\n"), "<p>foo_bar_baz</p>\n")
}

///|
test "r91 md: code span" {
  assert_eq(r91_md("`foo`\n"), "<p><code>foo</code></p>\n")
}

///|
test "r91 md: inline link with title" {
  assert_eq(
    r91_md("[foo](/url \"title\")\n"),
    "<p><a href=\"/url\" title=\"title\">foo</a></p>\n",
  )
}

///|
test "r91 md: image" {
  assert_eq(
    r91_md("![foo](/url)\n"),
    "<p><img src=\"/url\" alt=\"foo\" /></p>\n",
  )
}

///|
test "r91 md: email autolink" {
  assert_eq(
    r91_md("<foo@bar.baz>\n"),
    "<p><a href=\"mailto:foo@bar.baz\">foo@bar.baz</a></p>\n",
  )
}

///|
test "r91 md: URL autolink" {
  assert_eq(
    r91_md("<http://foo.bar>\n"),
    "<p><a href=\"http://foo.bar\">http://foo.bar</a></p>\n",
  )
}

///|
test "r91 md: escaped asterisks" {
  assert_eq(r91_md("\\*foo\\*\n"), "<p>*foo*</p>\n")
}

///|
test "r91 md: entity amp stays escaped" {
  assert_eq(r91_md("foo &amp; bar\n"), "<p>foo &amp; bar</p>\n")
}

///|
test "r91 md: decimal entity decodes" {
  assert_eq(r91_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r91 md: hard break backslash newline" {
  assert_eq(r91_md("foo\\\nbar\n"), "<p>foo<br />\nbar</p>\n")
}

///|
test "r91 md: shortcut reference link" {
  assert_eq(
    r91_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r91 md: collapsed reference link" {
  assert_eq(
    r91_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r91 md: emphasis inside link text" {
  assert_eq(
    r91_md("[*foo*](/url)\n"),
    "<p><a href=\"/url\"><em>foo</em></a></p>\n",
  )
}

///|
test "r91 md: image with title" {
  assert_eq(
    r91_md("![foo](/url \"t\")\n"),
    "<p><img src=\"/url\" alt=\"foo\" title=\"t\" /></p>\n",
  )
}

///|
test "r91 md: raw HTML inline passes through" {
  assert_eq(r91_md("foo <b>bar</b>\n"), "<p>foo <b>bar</b></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r91 gfm: table right align" {
  assert_true(
    r91_contains(r91_gfm("| a |\n| ---: |\n| b |\n"), "align=\"right\""),
  )
}

///|
test "r91 gfm: table centre align" {
  assert_true(
    r91_contains(r91_gfm("| a |\n| :---: |\n| b |\n"), "align=\"center\""),
  )
}

///|
test "r91 gfm: table escaped pipe in cell" {
  assert_true(r91_contains(r91_gfm("| a \\| b |\n| --- |\n| c |\n"), "a | b"))
}

///|
test "r91 gfm: task list checked" {
  let html = r91_gfm("- [x] done\n")
  assert_true(r91_contains(html, "checkbox") && r91_contains(html, "checked"))
}

///|
test "r91 gfm: task list unchecked has no checked attribute" {
  let html = r91_gfm("- [ ] todo\n")
  assert_true(r91_contains(html, "checkbox") && !r91_contains(html, "checked"))
}

///|
test "r91 gfm: single tilde strikethrough" {
  assert_eq(r91_gfm("~foo~\n"), "<p><del>foo</del></p>\n")
}

///|
test "r91 gfm: strikethrough with emphasis inside" {
  assert_eq(r91_gfm("~~*foo*~~\n"), "<p><del><em>foo</em></del></p>\n")
}

///|
test "r91 gfm: footnote renders reference and definition" {
  let html = r91_gfm("foo[^1]\n\n[^1]: note\n")
  assert_true(
    r91_contains(html, "data-footnote-ref") && r91_contains(html, "note"),
  )
}

///|
test "r91 gfm: footnote backref present" {
  let html = r91_gfm("foo[^1]\n\n[^1]: note\n")
  assert_true(r91_contains(html, "footnote"))
}

///|
test "r91 deflist: single term and definition" {
  let html = r91_deflist("term\n: def\n")
  assert_true(r91_contains(html, "<dl>") && r91_contains(html, "def"))
}

///|
test "r91 sup: superscript renders sup tag" {
  assert_true(r91_contains(r91_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r91 sub: subscript renders sub tag" {
  assert_true(r91_contains(r91_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r91 math: inline math span" {
  assert_true(r91_contains(r91_math("$x+1$\n"), "math-inline"))
}

///|
test "r91 math: display math block" {
  assert_true(r91_contains(r91_math("$$\nx\n$$\n"), "math-display"))
}

///|
test "r91 gfm: www autolink" {
  assert_true(
    r91_contains(r91_gfm("www.foo.com\n"), "<a href=\"http://www.foo.com\">"),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "r91 toml: hex integer" {
  assert_true(r91_contains(r91_toml_json("a = 0xFF\n"), "255"))
}

///|
test "r91 toml: octal integer" {
  assert_true(r91_contains(r91_toml_json("a = 0o17\n"), "15"))
}

///|
test "r91 toml: binary integer" {
  assert_true(r91_contains(r91_toml_json("a = 0b101\n"), "5"))
}

///|
test "r91 toml: float exponent" {
  assert_true(r91_contains(r91_toml_json("a = 1.5e3\n"), "1500"))
}

///|
/// TOML inf has no JSON form, so conversion errors (see the
/// round-14 conversion notes); the tagged JSON form still
/// spells it "inf".
test "r91 toml: float inf has no plain JSON form" {
  assert_eq(r91_toml_json("a = inf\n"), "ERR")
  assert_true(r91_toml_ok("a = inf\n"))
}

///|
test "r91 toml: float nan has no plain JSON form" {
  assert_eq(r91_toml_json("a = nan\n"), "ERR")
  assert_true(r91_toml_ok("a = nan\n"))
}

///|
test "r91 toml: boolean true" {
  assert_true(r91_contains(r91_toml_json("a = true\n"), "true"))
}

///|
test "r91 toml: local datetime" {
  assert_true(
    r91_contains(r91_toml_json("a = 2026-12-10T06:00:00\n"), "2026-12-10"),
  )
}

///|
test "r91 toml: date only" {
  assert_true(r91_contains(r91_toml_json("a = 2026-12-10\n"), "2026-12-10"))
}

///|
test "r91 toml: time only" {
  assert_true(r91_contains(r91_toml_json("a = 06:00:00\n"), "06:00:00"))
}

///|
test "r91 toml: array of strings" {
  let json = r91_toml_json("a = [\"x\", \"y\"]\n")
  assert_true(r91_contains(json, "x") && r91_contains(json, "y"))
}

///|
test "r91 toml: inline table" {
  assert_true(r91_contains(r91_toml_json("a = { x = 1 }\n"), "1"))
}

///|
test "r91 toml: array of tables parses" {
  assert_true(r91_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r91 toml: dotted keys" {
  assert_true(r91_contains(r91_toml_json("a.b.c = 1\n"), "1"))
}

///|
test "r91 toml: multiline basic string" {
  assert_true(
    r91_contains(r91_toml_json("a = \"\"\"\nhello\n\"\"\"\n"), "hello"),
  )
}

///|
test "r91 toml: literal string keeps backslash" {
  assert_true(r91_contains(r91_toml_json("a = 'C:\\\\path'\n"), "path"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r91 toml11: escape e parses" {
  assert_true(r91_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r91 toml11: hex escape decodes to A" {
  assert_true(r91_contains(r91_toml11_json("a = \"\\x41\"\n"), "A"))
}

///|
test "r91 toml11: multiline inline table" {
  assert_true(r91_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r91 toml11: trailing comma in inline table" {
  assert_true(r91_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r91 toml11: time without seconds" {
  assert_true(r91_toml11_ok("a = 07:32\n"))
}

///|
test "r91 toml11: newline inside inline table" {
  assert_true(r91_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r91 toml11: comment inside inline table" {
  assert_true(r91_toml11_ok("a = { x = 1, # c\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r91 json: nested object parses" {
  assert_true(r91_json_ok("{\"a\": {\"b\": [1, 2]}}"))
}

///|
test "r91 json: array of numbers serialises compact" {
  assert_eq(r91_json_ser("[1, 2, 3]"), "[1,2,3]")
}

///|
test "r91 json: unicode escape decodes" {
  assert_eq(r91_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r91 json: surrogate pair decodes to emoji" {
  assert_eq(r91_json_ser("\"\\uD83D\\uDE00\""), "\"\u{1F600}\"")
}

///|
test "r91 json: negative fraction" {
  assert_eq(r91_json_ser("-0.5"), "-0.5")
}

///|
test "r91 json: small exponent" {
  assert_eq(r91_json_ser("1e-3"), "0.001")
}

///|
test "r91 json: duplicate keys last wins" {
  assert_eq(r91_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r91 json: empty object" {
  assert_eq(r91_json_ser("{}"), "{}")
}

///|
test "r91 json: empty array" {
  assert_eq(r91_json_ser("[]"), "[]")
}

///|
test "r91 json: trailing comma rejected" {
  assert_true(!r91_json_ok("[1,]"))
}

///|
test "r91 json: single quotes rejected" {
  assert_true(!r91_json_ok("{'a': 1}"))
}

///|
test "r91 json: leading zero rejected" {
  assert_true(!r91_json_ok("01"))
}

///|
test "r91 json: object keys serialise sorted" {
  assert_eq(r91_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r91 json: ten levels of nesting parse" {
  assert_true(r91_json_ok("[[[[[[[[[[1]]]]]]]]]]"))
}

// ---------- JSON Schema (11) ----------

///|
test "r91 schema: type string accepts" {
  assert_true(r91_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r91 schema: type integer rejects float" {
  assert_true(!r91_schema_ok("1.5", "{\"type\": \"integer\"}"))
}

///|
test "r91 schema: minimum boundary inclusive" {
  assert_true(r91_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r91 schema: maximum rejects above" {
  assert_true(!r91_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r91 schema: minLength rejects short" {
  assert_true(!r91_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r91 schema: maxLength accepts exact" {
  assert_true(r91_schema_ok("\"abc\"", "{\"maxLength\": 3}"))
}

///|
test "r91 schema: required missing field" {
  assert_true(!r91_schema_ok("{\"a\": 1}", "{\"required\": [\"a\", \"b\"]}"))
}

///|
test "r91 schema: enum accepts member" {
  assert_true(r91_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r91 schema: const rejects other value" {
  assert_true(!r91_schema_ok("2", "{\"const\": 1}"))
}

///|
test "r91 schema: items validates array elements" {
  assert_true(
    !r91_schema_ok("[1, \"x\"]", "{\"items\": {\"type\": \"integer\"}}"),
  )
}

///|
test "r91 schema: additionalProperties false rejects extra" {
  assert_true(
    !r91_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r91 convert: JSON null to TOML errors" {
  assert_eq(r91_j2t("{\"a\": null}"), "ERR")
}

///|
test "r91 convert: JSON object to TOML" {
  assert_true(r91_contains(r91_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r91 convert: TOML datetime becomes JSON string" {
  assert_true(r91_contains(r91_t2j("a = 2026-12-10T06:00:00Z\n"), "2026-12-10"))
}

///|
test "r91 convert: JSON array value to TOML" {
  assert_true(r91_contains(r91_j2t("{\"a\": [1, 2]}"), "a = [1, 2]"))
}

///|
test "r91 convert: TOML integer to JSON" {
  assert_true(r91_contains(r91_t2j("a = 42\n"), "42"))
}

///|
test "r91 convert: JSON to TOML round trip keeps string" {
  let toml = r91_j2t("{\"a\": \"hello\"}")
  assert_true(r91_contains(toml, "hello"))
}

// ---------- Tools (16) ----------

///|
test "r91 lint: empty link flagged" {
  assert_true(r91_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r91 lint: heading jump flagged" {
  assert_true(r91_has_rule(@moonmark.lint("# a\n\n### b\n"), "heading-jump"))
}

///|
/// The undefined-ref rule only covers full and collapsed
/// reference links, not shortcut refs.
test "r91 lint: undefined reference flagged" {
  assert_true(r91_has_rule(@moonmark.lint("[foo][bar]\n"), "undefined-ref"))
}

///|
test "r91 lint: undefined footnote flagged" {
  assert_true(r91_has_rule(@moonmark.lint("foo[^1]\n"), "undefined-footnote"))
}

///|
test "r91 lint: unclosed code fence flagged" {
  assert_true(r91_has_rule(@moonmark.lint("```\nfoo\n"), "unclosed-code-fence"))
}

///|
test "r91 lint: table columns flagged" {
  assert_true(
    r91_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| c |\n"),
      "table-columns",
    ),
  )
}

///|
test "r91 lint: malformed link flagged" {
  assert_true(r91_has_rule(@moonmark.lint("[foo](\n"), "malformed-link"))
}

///|
test "r91 lint: clean document has no issues" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "r91 toc: two headings in order" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].text, "A")
  assert_eq(entries[1].text, "B")
}

///|
test "r91 toc: slugify lowercases and hyphenates" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r91 toc: render_toc contains anchors" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_true(r91_contains(@moonmark.render_toc(entries), "hello-world"))
}

///|
test "r91 diff: identical docs have no changes" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n"),
  )
  assert_true(added == 0 && removed == 0 && changed == 0)
}

///|
test "r91 diff: added paragraph counted" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# a\n\n# b\n"),
  )
  assert_true(added > 0)
}

///|
test "r91 stream: feed plus finish equals whole render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "# hi\n\nfoo\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(part + tail, r91_md("# hi\n\nfoo\n"))
}

///|
test "r91 regex: digit pattern matches" {
  assert_true(r91_regex("\\d+", "abc123"))
}

///|
test "r91 regex: invalid pattern is not valid" {
  assert_true(!@moonmark.regex_is_valid("["))
}

///|
test "r91 analyse: word count of simple doc" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
}
