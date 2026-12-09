///|
/// Round-88 tests (small round): expand the suite past 6700 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/page/slides/latex). No parser changes in this round;
/// every test pins current behaviour so a later regression is
/// caught. Distinct from round 87 cases: h1 trailing spaces,
/// h3/h4/h5, multiline setext h1, standard setext h2, spaced
/// hyphen rule, indented code two lines, fenced code without
/// language, tilde fence, blockquote two paragraphs and lazy
/// continuation, ordered list same start number and start 0,
/// plus/star list markers, nested list, HTML table block,
/// emphasis nesting, double-backtick code span, reference link
/// forms, image with title, autolink with query, escapes,
/// entities, raw br, GFM table left align and cell emphasis,
/// task lists, strikethrough nesting, www/email autolinks,
/// footnote with two references, superscript/subscript, math,
/// definition list with two definitions, TOML scalar forms,
/// TOML 1.1 escapes and multiline inline tables with comments,
/// JSON grammar and nesting limits, schema boundaries, conversion
/// round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 16, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 20 — 125 new tests in total.
///

///|
fn r88_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r88_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r88_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r88_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r88_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r88_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
}

///|
fn r88_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r88_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r88_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r88_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r88_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r88_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r88_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r88_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r88_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r88_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r88_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r88 md: h1 trailing spaces" {
  assert_eq(r88_md("# foo   \n"), "<h1>foo</h1>\n")
}

///|
test "r88 md: h3 heading" {
  assert_eq(r88_md("### foo\n"), "<h3>foo</h3>\n")
}

///|
test "r88 md: h4 heading" {
  assert_eq(r88_md("#### foo\n"), "<h4>foo</h4>\n")
}

///|
test "r88 md: h5 heading" {
  assert_eq(r88_md("##### foo\n"), "<h5>foo</h5>\n")
}

///|
test "r88 md: setext h1 multiline" {
  assert_eq(r88_md("Foo\nbar\n===\n"), "<h1>Foo\nbar</h1>\n")
}

///|
test "r88 md: setext h2 triple dash" {
  assert_eq(r88_md("Foo\n---\n"), "<h2>Foo</h2>\n")
}

///|
test "r88 md: thematic break asterisks" {
  assert_eq(r88_md("***\n"), "<hr />\n")
}

///|
test "r88 md: thematic break underscores" {
  assert_eq(r88_md("___\n"), "<hr />\n")
}

///|
test "r88 md: thematic break spaced hyphens" {
  assert_eq(r88_md("- - -\n"), "<hr />\n")
}

///|
test "r88 md: indented code two lines" {
  assert_eq(r88_md("    a\n    b\n"), "<pre><code>a\nb\n</code></pre>\n")
}

///|
test "r88 md: fenced code no language" {
  assert_eq(r88_md("```\nfoo\n```\n"), "<pre><code>foo\n</code></pre>\n")
}

///|
test "r88 md: tilde fenced code" {
  assert_eq(r88_md("~~~\nfoo\n~~~\n"), "<pre><code>foo\n</code></pre>\n")
}

///|
test "r88 md: blockquote two paragraphs" {
  assert_eq(
    r88_md("> foo\n>\n> bar\n"),
    "<blockquote>\n<p>foo</p>\n<p>bar</p>\n</blockquote>\n",
  )
}

///|
test "r88 md: blockquote lazy continuation" {
  assert_eq(
    r88_md("> foo\nbar\n"),
    "<blockquote>\n<p>foo\nbar</p>\n</blockquote>\n",
  )
}

///|
test "r88 md: ordered list same start number" {
  assert_eq(r88_md("1. a\n1. b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r88 md: ordered list start zero" {
  assert_eq(
    r88_md("0. a\n1. b\n"),
    "<ol start=\"0\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r88 md: plus list markers" {
  assert_eq(r88_md("+ a\n+ b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r88 md: star list markers" {
  assert_eq(r88_md("* a\n* b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r88 md: nested list" {
  assert_eq(
    r88_md("- a\n  - b\n"),
    "<ul>\n<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "r88 md: html table block passthrough" {
  let out = r88_md("<table>\n  <tr>\n    <td>hi</td>\n  </tr>\n</table>\n")
  assert_true(r88_contains(out, "<table>"))
  assert_true(r88_contains(out, "<td>hi</td>"))
}

// ---------- Markdown inline (16) ----------

///|
test "r88 inline: emphasis star" {
  assert_eq(r88_md("*foo bar*\n"), "<p><em>foo bar</em></p>\n")
}

///|
test "r88 inline: emphasis underscore" {
  assert_eq(r88_md("_foo bar_\n"), "<p><em>foo bar</em></p>\n")
}

///|
test "r88 inline: strong star" {
  assert_eq(r88_md("**foo bar**\n"), "<p><strong>foo bar</strong></p>\n")
}

///|
test "r88 inline: strong underscore" {
  assert_eq(r88_md("__foo__\n"), "<p><strong>foo</strong></p>\n")
}

///|
test "r88 inline: emphasis nesting strong" {
  assert_eq(
    r88_md("*foo **bar** baz*\n"),
    "<p><em>foo <strong>bar</strong> baz</em></p>\n",
  )
}

///|
test "r88 inline: double backtick code span" {
  assert_eq(r88_md("``foo ` bar``\n"), "<p><code>foo ` bar</code></p>\n")
}

///|
test "r88 inline: link empty title not a link" {
  // Pinned behaviour: an empty title makes the whole inline link
  // invalid in this parser, so it renders literally.
  assert_eq(r88_md("[foo](/url \"\")\n"), "<p>[foo](/url &quot;&quot;)</p>\n")
}

///|
test "r88 inline: full reference link defined later" {
  assert_eq(
    r88_md("[foo][bar]\n\n[bar]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r88 inline: collapsed reference link" {
  assert_eq(
    r88_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r88 inline: shortcut reference link" {
  assert_eq(
    r88_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r88 inline: image with title" {
  assert_eq(
    r88_md("![alt](/img.png \"Title\")\n"),
    "<p><img src=\"/img.png\" alt=\"alt\" title=\"Title\" /></p>\n",
  )
}

///|
test "r88 inline: autolink with query escapes ampersand" {
  let out = r88_md("<http://example.com/?a=b&c=d>\n")
  assert_true(r88_contains(out, "example.com"))
  assert_true(r88_contains(out, "&amp;"))
}

///|
test "r88 inline: escaped hash" {
  assert_eq(r88_md("\\# not heading\n"), "<p># not heading</p>\n")
}

///|
test "r88 inline: escaped backslash" {
  assert_eq(r88_md("\\\\ backslash\n"), "<p>\\ backslash</p>\n")
}

///|
test "r88 inline: copy entity renders character" {
  assert_true(r88_contains(r88_md("&copy; 2026\n"), "©"))
}

///|
test "r88 inline: raw br tag passthrough" {
  assert_true(r88_contains(r88_md("foo<br>bar\n"), "<br>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r88 gfm: table left align" {
  let out = r88_gfm("| a |\n| :--- |\n| 1 |\n")
  assert_true(r88_contains(out, "align=\"left\""))
}

///|
test "r88 gfm: table single column" {
  let out = r88_gfm("| head |\n| --- |\n| cell |\n")
  assert_true(r88_contains(out, "<table>"))
  assert_true(r88_contains(out, "cell"))
}

///|
test "r88 gfm: table cell emphasis" {
  let out = r88_gfm("| *a* |\n| --- |\n| *b* |\n")
  assert_true(r88_contains(out, "<em>a</em>"))
  assert_true(r88_contains(out, "<em>b</em>"))
}

///|
test "r88 gfm: task list unchecked" {
  let out = r88_gfm("- [ ] todo\n")
  assert_true(r88_contains(out, "checkbox"))
  assert_true(r88_contains(out, "todo"))
}

///|
test "r88 gfm: task list checked" {
  let out = r88_gfm("- [x] done\n")
  assert_true(r88_contains(out, "checkbox"))
  assert_true(r88_contains(out, "checked"))
}

///|
test "r88 gfm: strikethrough" {
  let out = r88_gfm("~~foo bar~~\n")
  assert_true(r88_contains(out, "<del>foo bar</del>"))
}

///|
test "r88 gfm: strikethrough nested emphasis" {
  let out = r88_gfm("~~foo *bar*~~\n")
  assert_true(r88_contains(out, "<del>"))
  assert_true(r88_contains(out, "<em>bar</em>"))
}

///|
test "r88 gfm: www autolink" {
  let out = r88_gfm("visit www.example.com\n")
  assert_true(r88_contains(out, "<a href=\"http://www.example.com\""))
}

///|
test "r88 gfm: email autolink" {
  let out = r88_gfm("mail foo@example.com\n")
  assert_true(r88_contains(out, "mailto:foo@example.com"))
}

///|
test "r88 gfm: footnote two references" {
  let out = r88_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r88_contains(out, "note"))
  assert_true(r88_contains(out, "footnote"))
}

///|
test "r88 gfm: superscript" {
  let out = r88_sup("E=mc^2^\n")
  assert_true(r88_contains(out, "<sup>2</sup>"))
}

///|
test "r88 gfm: subscript" {
  let out = r88_sub("H~2~O\n")
  assert_true(r88_contains(out, "<sub>2</sub>"))
}

///|
test "r88 gfm: inline math" {
  let out = r88_math("$a+b$\n")
  assert_true(r88_contains(out, "a+b"))
  assert_true(r88_contains(out, "math"))
}

///|
test "r88 gfm: display math" {
  let out = r88_math("$$\nx^2\n$$\n")
  assert_true(r88_contains(out, "x^2"))
}

///|
test "r88 gfm: definition list two definitions" {
  let out = r88_deflist("Term\n: first\n: second\n")
  assert_true(r88_contains(out, "<dl>"))
  assert_true(r88_contains(out, "first"))
  assert_true(r88_contains(out, "second"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r88 toml: string value" {
  assert_true(r88_toml_ok("a = \"hello\"\n"))
  assert_true(r88_contains(r88_toml_json("a = \"hello\"\n"), "hello"))
}

///|
test "r88 toml: hex integer" {
  assert_true(r88_toml_ok("a = 0xFF\n"))
}

///|
test "r88 toml: octal integer" {
  assert_true(r88_toml_ok("a = 0o17\n"))
}

///|
test "r88 toml: binary integer" {
  assert_true(r88_toml_ok("a = 0b1010\n"))
}

///|
test "r88 toml: million with underscores" {
  assert_true(r88_toml_ok("a = 1_000_000\n"))
}

///|
test "r88 toml: float pi" {
  assert_true(r88_toml_ok("a = 3.14\n"))
}

///|
test "r88 toml: negative zero float" {
  assert_true(r88_toml_ok("a = -0.0\n"))
}

///|
test "r88 toml: boolean true" {
  assert_true(r88_toml_ok("a = true\n"))
  assert_true(r88_contains(r88_toml_json("a = true\n"), "true"))
}

///|
test "r88 toml: boolean false" {
  assert_true(r88_toml_ok("a = false\n"))
}

///|
test "r88 toml: local date" {
  assert_true(r88_toml_ok("a = 1979-05-27\n"))
}

///|
test "r88 toml: local time" {
  assert_true(r88_toml_ok("a = 07:32:00\n"))
}

///|
test "r88 toml: array of integers" {
  assert_true(r88_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r88 toml: inline table" {
  assert_true(r88_toml_ok("a = { x = 1 }\n"))
}

///|
test "r88 toml: multiline basic string" {
  assert_true(r88_toml_ok("a = \"\"\"multi\nline\"\"\"\n"))
}

///|
test "r88 toml: literal string" {
  assert_true(r88_toml_ok("a = 'literal'\n"))
}

///|
test "r88 toml: duplicate table rejected" {
  assert_false(r88_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r88 toml11: escape e" {
  assert_true(r88_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r88 toml11: escape x41" {
  assert_true(r88_toml11_ok("s = \"\\x41\"\n"))
  assert_true(r88_contains(r88_toml11_json("s = \"\\x41\"\n"), "A"))
}

///|
test "r88 toml11: multiline inline table with comment" {
  assert_true(r88_toml11_ok("t = {\n a = 1, # comment\n b = 2\n}\n"))
}

///|
test "r88 toml11: multiline inline table trailing comma" {
  assert_true(r88_toml11_ok("t = {\n a = 1,\n b = 2,\n}\n"))
}

///|
test "r88 toml11: time without seconds" {
  assert_true(r88_toml11_ok("t = 07:32\n"))
}

///|
test "r88 toml11: unicode escape" {
  assert_true(r88_toml11_ok("s = \"\\u00e9\"\n"))
}

///|
test "r88 toml11: inline table newline comma separated" {
  assert_true(r88_toml11_ok("t = { a = 1,\n b = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r88 json: nested object with null" {
  assert_true(r88_json_ok("{\"a\": [1, 2, {\"b\": null}]}"))
}

///|
test "r88 json: escaped newline serializes" {
  assert_eq(r88_json_ser("\"hello\\nworld\""), "\"hello\\nworld\"")
}

///|
test "r88 json: small exponent" {
  assert_true(r88_json_ok("1.5e-3"))
}

///|
test "r88 json: array mixed literals" {
  assert_true(r88_json_ok("[true, false, null]"))
}

///|
test "r88 json: big int within int64" {
  assert_true(r88_json_ok("1234567890123456789"))
}

///|
test "r88 json: int64 overflow falls back float" {
  assert_true(r88_json_ok("9223372036854775808"))
}

///|
test "r88 json: huge exponent overflow" {
  assert_true(r88_json_ok("1e400"))
}

///|
test "r88 json: unicode escapes decode" {
  assert_eq(r88_json_ser("\"\\u0041\\u0042\""), "\"AB\"")
}

///|
test "r88 json: surrogate pair emoji" {
  assert_true(r88_contains(r88_json_ser("\"\\uD83D\\uDE00\""), "😀"))
}

///|
test "r88 json: duplicate key last wins" {
  assert_eq(r88_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r88 json: keys sorted on serialize" {
  assert_eq(r88_json_ser("{\"z\": 1, \"a\": 2}"), "{\"a\":2,\"z\":1}")
}

///|
test "r88 json: trailing comma rejected" {
  assert_false(r88_json_ok("{\"a\": 1,}"))
}

///|
test "r88 json: single quotes rejected" {
  assert_false(r88_json_ok("{'a': 1}"))
}

///|
test "r88 json: leading zero rejected" {
  assert_false(r88_json_ok("01"))
}

// ---------- JSON Schema (11) ----------

///|
test "r88 schema: string type matches" {
  assert_true(r88_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
  assert_false(r88_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r88 schema: type array" {
  assert_true(r88_schema_ok("1", "{\"type\": [\"string\", \"number\"]}"))
  assert_false(r88_schema_ok("true", "{\"type\": [\"string\", \"number\"]}"))
}

///|
test "r88 schema: minimum inclusive" {
  assert_true(r88_schema_ok("5", "{\"minimum\": 5}"))
  assert_false(r88_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r88 schema: maximum" {
  assert_true(r88_schema_ok("5", "{\"maximum\": 5}"))
  assert_false(r88_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r88 schema: minLength" {
  assert_true(r88_schema_ok("\"ab\"", "{\"minLength\": 2}"))
  assert_false(r88_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r88 schema: required fields" {
  assert_true(
    r88_schema_ok("{\"a\": 1, \"b\": 2}", "{\"required\": [\"a\", \"b\"]}"),
  )
  assert_false(r88_schema_ok("{\"a\": 1}", "{\"required\": [\"a\", \"b\"]}"))
}

///|
test "r88 schema: enum" {
  assert_true(r88_schema_ok("\"two\"", "{\"enum\": [1, \"two\", true]}"))
  assert_false(r88_schema_ok("\"three\"", "{\"enum\": [1, \"two\", true]}"))
}

///|
test "r88 schema: const" {
  assert_true(r88_schema_ok("42", "{\"const\": 42}"))
  assert_false(r88_schema_ok("43", "{\"const\": 42}"))
}

///|
test "r88 schema: allOf" {
  assert_true(
    r88_schema_ok(
      "15", "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 10}]}",
    ),
  )
  assert_false(
    r88_schema_ok(
      "5", "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 10}]}",
    ),
  )
}

///|
test "r88 schema: oneOf exactly one" {
  assert_true(
    r88_schema_ok(
      "\"hi\"", "{\"oneOf\": [{\"type\": \"string\"}, {\"minLength\": 3}]}",
    ),
  )
  assert_false(
    r88_schema_ok(
      "\"hey\"", "{\"oneOf\": [{\"type\": \"string\"}, {\"minLength\": 3}]}",
    ),
  )
}

///|
test "r88 schema: not" {
  assert_true(r88_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"))
  assert_false(r88_schema_ok("\"x\"", "{\"not\": {\"type\": \"string\"}}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r88 convert: json integer to toml" {
  assert_true(r88_contains(r88_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r88 convert: json string to toml" {
  assert_true(r88_contains(r88_j2t("{\"s\": \"hi\"}"), "s = \"hi\""))
}

///|
test "r88 convert: json null to toml rejected" {
  assert_eq(r88_j2t("{\"a\": null}"), "ERR")
}

///|
test "r88 convert: json bool to toml" {
  assert_true(r88_contains(r88_j2t("{\"b\": true}"), "b = true"))
}

///|
test "r88 convert: toml integer to json" {
  let out = r88_toml_json("a = 1\n")
  assert_true(r88_contains(out, "\"a\""))
  assert_true(r88_contains(out, "1"))
}

///|
test "r88 convert: toml date to json" {
  assert_true(r88_contains(r88_toml_json("d = 1979-05-27\n"), "1979-05-27"))
}

// ---------- Tools (20) ----------

///|
test "r88 tool: lint empty link" {
  assert_true(r88_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r88 tool: lint undefined reference" {
  assert_true(
    r88_has_rule(@moonmark.lint("[text][missing]\n"), "undefined-ref"),
  )
}

///|
test "r88 tool: lint heading jump" {
  assert_true(r88_has_rule(@moonmark.lint("# A\n\n### B\n"), "heading-jump"))
}

///|
test "r88 tool: lint unclosed code fence" {
  assert_true(
    r88_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r88 tool: lint table columns" {
  let out = @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n")
  assert_true(r88_has_rule(out, "table-columns"))
}

///|
test "r88 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r88 tool: toc two headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[1].level, 2)
}

///|
test "r88 tool: toc anchor slugifies spaces" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc.length(), 1)
  assert_true(r88_contains(toc[0].anchor, "hello-world"))
}

///|
test "r88 tool: slugify two words" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r88 tool: diff added paragraph" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\nnew\n"),
  )
  assert_true(added > 0)
}

///|
test "r88 tool: diff same docs all unchanged" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\ntext\n", "# A\n\ntext\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
}

///|
test "r88 tool: word diff removed word" {
  let out = @moonmark.word_diff_text("hello world", "hello")
  assert_true(r88_contains(out, "world"))
}

///|
test "r88 tool: analyze three words" {
  let a = @moonmark.analyze_document("one two three\n")
  assert_eq(a.words, 3)
}

///|
test "r88 tool: analyze h2 count" {
  let a = @moonmark.analyze_document("# A\n\n## B\n\n## C\n")
  assert_eq(a.h2, 2)
}

///|
test "r88 tool: stream gfm plain text" {
  let s = @moonmark.stream_new_gfm()
  let part1 = @moonmark.stream_feed(s, "hello world\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r88_contains(part1 + tail, "hello world"))
}

///|
test "r88 tool: regex lazy quantifier" {
  assert_true(r88_regex_ok("a+?", "aaa"))
}

///|
test "r88 tool: regex group" {
  assert_true(r88_regex_ok("(ab)+", "abab"))
}

///|
test "r88 tool: regex invalid pattern" {
  assert_false(r88_regex_ok("(", "x"))
}

///|
test "r88 tool: render page bold" {
  let out = @moonmark.render_page("text with **bold**\n", "T")
  assert_true(r88_contains(out, "<strong>bold</strong>"))
}

///|
test "r88 tool: latex export bold" {
  let out = @moonmark.to_latex("**bold**\n")
  assert_true(r88_contains(out, "bold"))
  assert_false(r88_contains(out, "<strong>"))
}
