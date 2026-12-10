///|
/// Round-90 tests (small round): expand the suite past 6900 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 89 cases: h3/h4/h5, setext multiline, asterisk/underscore
/// breaks, tilde fences, two-line indented code, two-paragraph
/// blockquote, plus lists, nested lists, start-zero lists,
/// heading with link, triple emphasis, titles in quotes/parens,
/// case-insensitive reference links, collapsed/shortcut refs,
/// port autolinks, escapes, decimal/hex entities, hard/soft breaks,
/// double-backtick code spans, angle-bracket destinations, table
/// left align, task lists, strikethrough with code, footnote
/// backrefs, definition lists, display math, www autolink with
/// path, email autolink, tagfilter, TOML scalar/datetime forms,
/// TOML 1.1 escapes, JSON grammar/nesting, schema boundaries,
/// conversion round-trips, tool edge cases.
/// Test counts: Markdown blocks 18, inline 17, GFM/extra/math 15,
/// TOML 1.0 18, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 15 — 121 new tests in total.
///

///|
fn r90_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r90_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r90_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r90_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r90_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r90_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r90_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r90_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r90_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r90_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r90_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r90_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r90_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r90_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r90_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown blocks (18) ----------

///|
test "r90 md: h3 heading" {
  assert_eq(r90_md("### foo\n"), "<h3>foo</h3>\n")
}

///|
test "r90 md: h4 heading" {
  assert_eq(r90_md("#### foo\n"), "<h4>foo</h4>\n")
}

///|
test "r90 md: h5 heading" {
  assert_eq(r90_md("##### foo\n"), "<h5>foo</h5>\n")
}

///|
test "r90 md: setext h1 two lines" {
  assert_eq(r90_md("Foo\nbar\n===\n"), "<h1>Foo\nbar</h1>\n")
}

///|
test "r90 md: setext h2 two lines" {
  assert_eq(r90_md("Foo\nbar\n---\n"), "<h2>Foo\nbar</h2>\n")
}

///|
test "r90 md: thematic break asterisks" {
  assert_eq(r90_md("***\n"), "<hr />\n")
}

///|
test "r90 md: thematic break underscores" {
  assert_eq(r90_md("___\n"), "<hr />\n")
}

///|
test "r90 md: tilde fenced code with language" {
  assert_eq(
    r90_md("~~~py\nfoo\n~~~\n"),
    "<pre><code class=\"language-py\">foo\n</code></pre>\n",
  )
}

///|
test "r90 md: indented code two lines" {
  assert_eq(
    r90_md("    foo\n    bar\n"),
    "<pre><code>foo\nbar\n</code></pre>\n",
  )
}

///|
test "r90 md: blockquote two paragraphs" {
  assert_eq(
    r90_md("> foo\n>\n> bar\n"),
    "<blockquote>\n<p>foo</p>\n<p>bar</p>\n</blockquote>\n",
  )
}

///|
test "r90 md: plus list markers" {
  assert_eq(r90_md("+ a\n+ b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r90 md: nested unordered list" {
  assert_true(
    r90_contains(
      r90_md("- a\n  - b\n"),
      "<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>",
    ),
  )
}

///|
test "r90 md: ordered list start zero" {
  assert_eq(
    r90_md("0. a\n1. b\n"),
    "<ol start=\"0\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r90 md: heading with link" {
  assert_eq(r90_md("# [foo](/url)\n"), "<h1><a href=\"/url\">foo</a></h1>\n")
}

///|
test "r90 md: paragraph trailing spaces" {
  assert_eq(r90_md("foo   \n"), "<p>foo</p>\n")
}

///|
test "r90 md: list item with code block" {
  assert_true(r90_contains(r90_md("- a\n\n      code\n"), "<code>code"))
}

///|
test "r90 md: empty document" {
  assert_eq(r90_md(""), "")
}

///|
test "r90 md: only blank lines" {
  assert_eq(r90_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r90 md: triple emphasis" {
  assert_eq(r90_md("***em***\n"), "<p><em><strong>em</strong></em></p>\n")
}

///|
test "r90 md: link title single quotes" {
  assert_eq(
    r90_md("[foo](/url 'title')\n"),
    "<p><a href=\"/url\" title=\"title\">foo</a></p>\n",
  )
}

///|
test "r90 md: link title parens" {
  assert_eq(
    r90_md("[foo](/url (title))\n"),
    "<p><a href=\"/url\" title=\"title\">foo</a></p>\n",
  )
}

///|
test "r90 md: reference link case insensitive" {
  assert_eq(
    r90_md("[FOO][bar]\n\n[BAR]: /url\n"),
    "<p><a href=\"/url\">FOO</a></p>\n",
  )
}

///|
test "r90 md: collapsed reference link" {
  assert_eq(
    r90_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r90 md: shortcut reference link" {
  assert_eq(
    r90_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r90 md: autolink with port" {
  assert_eq(
    r90_md("<http://example.com:8080>\n"),
    "<p><a href=\"http://example.com:8080\">http://example.com:8080</a></p>\n",
  )
}

///|
test "r90 md: escaped asterisks" {
  assert_eq(r90_md("\\*foo\\*\n"), "<p>*foo*</p>\n")
}

///|
test "r90 md: entity amp" {
  assert_eq(r90_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r90 md: entity decimal hash" {
  assert_eq(r90_md("&#35;\n"), "<p>#</p>\n")
}

///|
test "r90 md: entity hex quote" {
  assert_eq(r90_md("&#x22;\n"), "<p>&quot;</p>\n")
}

///|
test "r90 md: hard break backslash" {
  assert_eq(r90_md("foo\\\nbar\n"), "<p>foo<br />\nbar</p>\n")
}

///|
test "r90 md: soft break newline" {
  assert_eq(r90_md("foo\nbar\n"), "<p>foo\nbar</p>\n")
}

///|
test "r90 md: double backtick code span" {
  assert_eq(r90_md("`` `foo` ``\n"), "<p><code>`foo`</code></p>\n")
}

///|
test "r90 md: angle bracket destination with space" {
  assert_eq(
    r90_md("[foo](</my url>)\n"),
    "<p><a href=\"/my%20url\">foo</a></p>\n",
  )
}

///|
test "r90 md: image with title" {
  assert_eq(
    r90_md("![alt](/img.png \"cap\")\n"),
    "<p><img src=\"/img.png\" alt=\"alt\" title=\"cap\" /></p>\n",
  )
}

///|
test "r90 md: email autolink" {
  assert_eq(
    r90_md("<a@example.com>\n"),
    "<p><a href=\"mailto:a@example.com\">a@example.com</a></p>\n",
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "r90 gfm: table left align" {
  assert_true(
    r90_contains(
      r90_gfm("| a | b |\n| :- | -: |\n| 1 | 2 |\n"),
      "<th align=\"left\">a</th>",
    ),
  )
}

///|
test "r90 gfm: table right align body" {
  assert_true(
    r90_contains(
      r90_gfm("| a | b |\n| :- | -: |\n| 1 | 2 |\n"),
      "<td align=\"right\">2</td>",
    ),
  )
}

///|
test "r90 gfm: task list unchecked" {
  assert_true(r90_contains(r90_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r90 gfm: task list checked uppercase X" {
  assert_true(r90_contains(r90_gfm("- [X] done\n"), "checked"))
}

///|
test "r90 gfm: strikethrough with code" {
  assert_true(
    r90_contains(r90_gfm("~~`code`~~\n"), "<del><code>code</code></del>"),
  )
}

///|
test "r90 gfm: footnote backref present" {
  assert_true(
    r90_contains(r90_gfm("a[^1]\n\n[^1]: note\n"), "footnote-backref"),
  )
}

///|
test "r90 gfm: footnote label text" {
  assert_true(
    r90_contains(r90_gfm("a[^note]\n\n[^note]: some text\n"), "some text"),
  )
}

///|
test "r90 gfm: definition list renders dl" {
  assert_true(
    r90_contains(
      @moonmark.render_with_options(
        "term\n: def\n",
        @moonmark.with_definition_lists(@moonmark.commonmark_options()),
      ),
      "<dl>",
    ),
  )
}

///|
test "r90 gfm: definition list term" {
  assert_true(
    r90_contains(
      @moonmark.render_with_options(
        "term\n: def\n",
        @moonmark.with_definition_lists(@moonmark.commonmark_options()),
      ),
      "<dt>term</dt>",
    ),
  )
}

///|
test "r90 math: inline math class" {
  assert_true(r90_contains(r90_math("$x^2$\n"), "math-inline"))
}

///|
test "r90 math: display math class" {
  assert_true(r90_contains(r90_math("$$x^2$$\n"), "math-display"))
}

///|
test "r90 math: dollar amount protected" {
  assert_true(r90_contains(r90_math("$5 and $10\n"), "$5"))
}

///|
test "r90 gfm: www autolink with path" {
  assert_true(
    r90_contains(r90_gfm("www.example.com/a/b\n"), "www.example.com/a/b"),
  )
}

///|
test "r90 gfm: email autolink" {
  assert_true(r90_contains(r90_gfm("a@example.com\n"), "mailto:a@example.com"))
}

///|
test "r90 gfm: tagfilter escapes script tag" {
  assert_true(
    r90_contains(r90_gfm("<script>alert(1)</script>\n"), "&lt;script>"),
  )
}

// ---------- TOML 1.0 (18) ----------

///|
test "r90 toml: bare key with digits" {
  assert_true(r90_toml_ok("key123 = 1\n"))
}

///|
test "r90 toml: quoted key with dot" {
  assert_true(r90_toml_ok("\"a.b\" = 1\n"))
}

///|
test "r90 toml: integer underscores" {
  assert_true(r90_toml_ok("a = 1_000_000\n"))
}

///|
test "r90 toml: octal integer" {
  assert_true(r90_toml_ok("a = 0o17\n"))
}

///|
test "r90 toml: binary integer" {
  assert_true(r90_toml_ok("a = 0b1010\n"))
}

///|
test "r90 toml: float exponent" {
  assert_true(r90_toml_ok("a = 1e6\n"))
}

///|
test "r90 toml: float inf" {
  assert_true(r90_toml_ok("a = inf\n"))
}

///|
test "r90 toml: float negative inf" {
  assert_true(r90_toml_ok("a = -inf\n"))
}

///|
test "r90 toml: float nan" {
  assert_true(r90_toml_ok("a = nan\n"))
}

///|
test "r90 toml: local date" {
  assert_true(r90_toml_ok("a = 1979-05-27\n"))
}

///|
test "r90 toml: local time" {
  assert_true(r90_toml_ok("a = 07:32:00\n"))
}

///|
test "r90 toml: offset datetime" {
  assert_true(r90_toml_ok("a = 1979-05-27T07:32:00+08:00\n"))
}

///|
test "r90 toml: multiline basic string" {
  assert_true(r90_toml_ok("a = \"\"\"one\ntwo\"\"\"\n"))
}

///|
test "r90 toml: literal string" {
  assert_true(r90_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r90 toml: array of strings" {
  assert_true(r90_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r90 toml: nested tables" {
  assert_true(r90_toml_ok("[a]\n[a.b]\nx = 1\n"))
}

///|
test "r90 toml: int value in json" {
  assert_true(r90_contains(r90_toml_json("a = 42\n"), "42"))
}

///|
test "r90 toml: bool value in json" {
  assert_true(r90_contains(r90_toml_json("a = true\n"), "true"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r90 toml11: escape e gives esc char" {
  assert_true(r90_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r90 toml11: hex escape lowercase" {
  assert_true(r90_contains(r90_toml11_json("a = \"\\x61\"\n"), "a"))
}

///|
test "r90 toml11: multiline inline table comment" {
  assert_true(r90_toml11_ok("a = { x = 1, # c\n y = 2 }\n"))
}

///|
test "r90 toml11: multiline inline table trailing comma" {
  assert_true(r90_toml11_ok("a = {\n x = 1,\n}\n"))
}

///|
test "r90 toml11: time without seconds json" {
  assert_true(r90_contains(r90_toml11_json("a = 07:32\n"), "07:32"))
}

///|
test "r90 toml11: unicode escape e acute" {
  assert_true(r90_contains(r90_toml11_json("a = \"\\u00e9\"\n"), "é"))
}

///|
test "r90 toml11: v10 rejects escape e" {
  assert_false(r90_toml_ok("a = \"\\e\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r90 json: null value ok" {
  assert_true(r90_json_ok("null"))
}

///|
test "r90 json: false serializes" {
  assert_eq(r90_json_ser("false"), "false")
}

///|
test "r90 json: integer zero" {
  assert_eq(r90_json_ser("0"), "0")
}

///|
test "r90 json: negative zero serializes" {
  assert_eq(r90_json_ser("-0"), "0")
}

///|
test "r90 json: exponent positive" {
  assert_true(r90_json_ok("1e10"))
}

///|
test "r90 json: surrogate pair emoji" {
  assert_true(r90_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r90 json: lone surrogate rejected" {
  assert_false(r90_json_ok("\"\\ud800\""))
}

///|
test "r90 json: control char rejected" {
  assert_false(r90_json_ok("\"a\u{0001}b\""))
}

///|
test "r90 json: nested arrays" {
  assert_true(r90_json_ok("[[[[1]]]]"))
}

///|
test "r90 json: object with array value" {
  assert_true(r90_json_ok("{\"k\":[true,false,null]}"))
}

///|
test "r90 json: trailing content rejected" {
  assert_false(r90_json_ok("{} {}"))
}

///|
test "r90 json: leading plus rejected" {
  assert_false(r90_json_ok("+1"))
}

///|
test "r90 json: empty string ok" {
  assert_eq(r90_json_ser("\"\""), "\"\"")
}

///|
test "r90 json: sorted keys serialize" {
  assert_eq(r90_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

// ---------- JSON Schema (11) ----------

///|
test "r90 schema: type integer" {
  assert_true(r90_schema_ok("7", "{\"type\":\"integer\"}"))
}

///|
test "r90 schema: type integer rejects float" {
  assert_false(r90_schema_ok("7.5", "{\"type\":\"integer\"}"))
}

///|
test "r90 schema: minimum boundary inclusive" {
  assert_true(r90_schema_ok("3", "{\"minimum\":3}"))
}

///|
test "r90 schema: maximum boundary inclusive" {
  assert_true(r90_schema_ok("4", "{\"maximum\":4}"))
}

///|
test "r90 schema: minLength boundary" {
  assert_true(r90_schema_ok("\"ab\"", "{\"minLength\":2}"))
}

///|
test "r90 schema: maxLength boundary" {
  assert_true(r90_schema_ok("\"ab\"", "{\"maxLength\":2}"))
}

///|
test "r90 schema: pattern digits" {
  assert_true(r90_schema_ok("\"123\"", "{\"pattern\":\"^[0-9]+$\"}"))
}

///|
test "r90 schema: required present" {
  assert_true(r90_schema_ok("{\"a\":1}", "{\"required\":[\"a\"]}"))
}

///|
test "r90 schema: additionalProperties false blocks" {
  assert_false(
    r90_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r90 schema: enum number" {
  assert_true(r90_schema_ok("2", "{\"enum\":[1,2,3]}"))
}

///|
test "r90 schema: allOf both pass" {
  assert_true(
    r90_schema_ok("5", "{\"allOf\":[{\"minimum\":3},{\"maximum\":9}]}"),
  )
}

// ---------- Conversion (6) ----------

///|
test "r90 conv: json int to toml" {
  assert_true(r90_contains(r90_j2t("{\"n\":5}"), "n = 5"))
}

///|
test "r90 conv: json bool to toml" {
  assert_true(r90_contains(r90_j2t("{\"ok\":true}"), "ok = true"))
}

///|
test "r90 conv: json array to toml" {
  assert_true(r90_contains(r90_j2t("{\"a\":[1,2]}"), "a = [1, 2]"))
}

///|
test "r90 conv: json nested object to toml" {
  assert_true(r90_contains(r90_j2t("{\"a\":{\"b\":1}}"), "[a]"))
}

///|
test "r90 conv: toml string to json" {
  assert_true(r90_contains(r90_toml_json("a = \"x\"\n"), "\"x\""))
}

///|
test "r90 conv: toml array to json" {
  assert_true(r90_contains(r90_toml_json("a = [1, 2]\n"), "1"))
}

// ---------- Tools (15) ----------

///|
test "r90 tool: lint empty link" {
  assert_true(r90_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r90 tool: lint heading jump" {
  assert_true(r90_has_rule(@moonmark.lint("# A\n\n#### B\n"), "heading-jump"))
}

///|
test "r90 tool: lint undefined ref" {
  assert_true(
    r90_has_rule(@moonmark.lint("[text][missing]\n"), "undefined-ref"),
  )
}

///|
test "r90 tool: lint clean doc" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r90 tool: toc two levels" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r90 tool: toc anchor slug" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc[0].anchor, "hello-world")
}

///|
test "r90 tool: slugify spaces" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r90 tool: diff added line" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\n# B\n"),
  )
  assert_true(added > 0)
}

///|
test "r90 tool: diff identical unchanged" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_true(unchanged > 0)
}

///|
test "r90 tool: stream equals render" {
  let doc = "# T\n\nhello\n"
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, doc)
  let rest = @moonmark.stream_finish(s)
  assert_eq(out + rest, r90_md(doc))
}

///|
test "r90 tool: regex digit class" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(b) => assert_true(b)
    Err(_) => assert_true(false)
  }
}

///|
test "r90 tool: regex no match" {
  match @moonmark.regex_search("z+", "aaa") {
    Ok(b) => assert_false(b)
    Err(_) => assert_true(false)
  }
}

///|
test "r90 gfm: superscript renders sup" {
  assert_true(r90_contains(r90_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r90 gfm: subscript renders sub" {
  assert_true(r90_contains(r90_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r90 tool: analyze word count" {
  let a = @moonmark.analyze_document("one two three\n")
  assert_eq(a.words, 3)
}

///|
test "r90 tool: plain text export" {
  assert_true(r90_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r90 tool: chat render drops script" {
  assert_false(
    r90_contains(@moonmark.render_chat("<script>x</script>\n"), "<script>"),
  )
}
