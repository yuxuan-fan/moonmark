/// Round-116 tests (small round): expand the suite past 10100 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r116_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r116_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r116_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r116_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r116_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r116_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r116_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r116_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r116_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r116_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r116_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r116_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r116_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r116_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r116_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r116_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r116 md: atx h2" {
  assert_true(r116_contains(r116_md("## Two\n"), "<h2>Two</h2>"))
}

///|
test "r116 md: atx h4" {
  assert_true(r116_contains(r116_md("#### Four\n"), "<h4>Four</h4>"))
}

///|
test "r116 md: atx h5" {
  assert_true(r116_contains(r116_md("##### Five\n"), "<h5>Five</h5>"))
}

///|
test "r116 md: setext h2" {
  assert_true(r116_contains(r116_md("Title\n-----\n"), "<h2>Title</h2>"))
}

///|
test "r116 md: thematic break hyphens" {
  assert_true(r116_contains(r116_md("---\n"), "<hr />"))
}

///|
test "r116 md: fenced code tilde" {
  assert_true(r116_contains(r116_md("~~~\ncode\n~~~\n"), "code"))
}

///|
test "r116 md: fenced code no info" {
  assert_true(r116_contains(r116_md("```\nplain\n```\n"), "plain"))
}

///|
test "r116 md: indented code two lines" {
  let out = r116_md("    one\n    two\n")
  assert_true(r116_contains(out, "one") && r116_contains(out, "two"))
}

///|
test "r116 md: blockquote nested heading" {
  assert_true(r116_contains(r116_md("> # Head\n"), "<h1>Head</h1>"))
}

///|
test "r116 md: blockquote with list" {
  assert_true(r116_contains(r116_md("> - item\n"), "item"))
}

///|
test "r116 md: unordered list asterisk" {
  assert_true(r116_contains(r116_md("* one\n* two\n"), "<li>one</li>"))
}

///|
test "r116 md: ordered list start three" {
  assert_true(r116_contains(r116_md("3. three\n4. four\n"), "three"))
}

///|
test "r116 md: html block div" {
  assert_true(r116_contains(r116_md("<div>\nhello\n</div>\n"), "hello"))
}

///|
test "r116 md: paragraph soft break" {
  let out = r116_md("line one\nline two\n")
  assert_true(r116_contains(out, "line one") && r116_contains(out, "line two"))
}

///|
test "r116 md: setext h1 trailing spaces" {
  assert_true(r116_contains(r116_md("Title   \n=====\n"), "<h1>Title</h1>"))
}

///|
test "r116 md: tight list three items" {
  assert_true(r116_contains(r116_md("- a\n- b\n- c\n"), "<li>c</li>"))
}

///|
test "r116 md: blockquote lazy continuation" {
  assert_true(r116_contains(r116_md("> first\nsecond\n"), "second"))
}

///|
test "r116 md: fenced code python info" {
  assert_true(r116_contains(r116_md("```python\nprint(1)\n```\n"), "print(1)"))
}

///|
test "r116 md: empty doc renders empty" {
  assert_eq(r116_md(""), "")
}

///|
test "r116 md: atx heading closing hashes" {
  assert_true(r116_contains(r116_md("## Head ##\n"), "<h2>Head</h2>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r116 inline: emphasis asterisk" {
  assert_true(r116_contains(r116_md("*em*\n"), "<em>em</em>"))
}

///|
test "r116 inline: strong underscore" {
  assert_true(r116_contains(r116_md("__strong__\n"), "<strong>strong</strong>"))
}

///|
test "r116 inline: double backtick code span" {
  assert_true(r116_contains(r116_md("``code `x` ``\n"), "code `x`"))
}

///|
test "r116 inline: link with title" {
  assert_true(r116_contains(r116_md("[text](/url \"Title\")\n"), "Title"))
}

///|
test "r116 inline: image alt" {
  assert_true(r116_contains(r116_md("![alt](/img.png)\n"), "alt"))
}

///|
test "r116 inline: autolink angle" {
  assert_true(r116_contains(r116_md("<https://example.com>\n"), "example.com"))
}

///|
test "r116 inline: autolink email angle" {
  assert_true(r116_contains(r116_md("<bob@example.com>\n"), "bob@example.com"))
}

///|
test "r116 inline: escaped asterisk" {
  assert_true(r116_contains(r116_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r116 inline: entity amp" {
  assert_true(r116_contains(r116_md("&amp;\n"), "&amp;"))
}

///|
test "r116 inline: entity numeric" {
  assert_true(r116_contains(r116_md("&#65;\n"), "A"))
}

///|
test "r116 inline: hard break two spaces" {
  assert_true(r116_contains(r116_md("one  \ntwo\n"), "<br />"))
}

///|
test "r116 inline: soft break newline" {
  assert_true(r116_contains(r116_md("one\ntwo\n"), "one\ntwo"))
}

///|
test "r116 inline: emphasis nested strong" {
  let out = r116_md("***both***\n")
  assert_true(r116_contains(out, "<em>") && r116_contains(out, "<strong>"))
}

///|
test "r116 inline: full reference link" {
  assert_true(r116_contains(r116_md("[text][ref]\n\n[ref]: /url\n"), "/url"))
}

///|
test "r116 inline: shortcut reference link" {
  assert_true(r116_contains(r116_md("[ref]\n\n[ref]: /url\n"), "/url"))
}

///|
test "r116 inline: collapsed reference link" {
  assert_true(r116_contains(r116_md("[ref][]\n\n[ref]: /url\n"), "/url"))
}

///|
test "r116 inline: entity copy" {
  assert_true(r116_contains(r116_md("&copy;\n"), "©"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r116 gfm: table right align" {
  assert_true(r116_contains(r116_gfm("| a |\n| ---: |\n| b |\n"), "right"))
}

///|
test "r116 gfm: table left align" {
  assert_true(r116_contains(r116_gfm("| a |\n| :--- |\n| b |\n"), "left"))
}

///|
test "r116 gfm: strikethrough" {
  assert_true(r116_contains(r116_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r116 gfm: task list uppercase X" {
  assert_true(r116_contains(r116_gfm("- [X] done\n"), "checked"))
}

///|
test "r116 gfm: footnote second reference" {
  assert_true(
    r116_contains(r116_gfm("Text[^n] more[^n]\n\n[^n]: note\n"), "note"),
  )
}

///|
test "r116 gfm: autolink https" {
  assert_true(r116_contains(r116_gfm("https://example.com\n"), "example.com"))
}

///|
test "r116 extra: definition list two defs" {
  let out = r116_deflist("Term\n: Def one\n: Def two\n")
  assert_true(r116_contains(out, "Def two") && r116_contains(out, "<dl>"))
}

///|
test "r116 extra: superscript" {
  assert_true(r116_contains(r116_sup("x^2^\n"), "sup"))
}

///|
test "r116 extra: subscript" {
  assert_true(r116_contains(r116_sub("H~2~O\n"), "sub"))
}

///|
test "r116 math: display formula" {
  assert_true(r116_contains(r116_math("$$x = 2$$\n"), "x = 2"))
}

///|
test "r116 math: escaped dollar preserved" {
  assert_true(r116_contains(r116_math("\\$5 and \\$10\n"), "$5"))
}

///|
test "r116 gfm: strikethrough with code" {
  assert_true(r116_contains(r116_gfm("~~`code`~~\n"), "<del>"))
}

///|
test "r116 gfm: table center align" {
  assert_true(r116_contains(r116_gfm("| a |\n|:---:|\n| b |\n"), "center"))
}

///|
test "r116 gfm: nested task list" {
  assert_true(
    r116_contains(r116_gfm("- [ ] parent\n  - [x] child\n"), "checkbox"),
  )
}

///|
test "r116 gfm: strikethrough flanking" {
  assert_true(r116_contains(r116_gfm("a ~~b~~ c\n"), "<del>b</del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r116 toml: hex integer" {
  assert_true(r116_toml_ok("n = 0xFF\n"))
}

///|
test "r116 toml: octal integer" {
  assert_true(r116_toml_ok("n = 0o17\n"))
}

///|
test "r116 toml: binary integer" {
  assert_true(r116_toml_ok("n = 0b101\n"))
}

///|
test "r116 toml: float inf" {
  assert_true(r116_toml_ok("f = inf\n"))
}

///|
test "r116 toml: float nan" {
  assert_true(r116_toml_ok("f = nan\n"))
}

///|
test "r116 toml: local datetime" {
  assert_true(r116_toml_ok("d = 1979-05-27T07:32:00\n"))
}

///|
test "r116 toml: date only" {
  assert_true(r116_toml_ok("d = 1979-05-27\n"))
}

///|
test "r116 toml: time only" {
  assert_true(r116_toml_ok("t = 07:32:00\n"))
}

///|
test "r116 toml: multiline basic string" {
  assert_true(r116_toml_ok("s = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r116 toml: literal string" {
  assert_true(r116_toml_ok("s = 'C:\\\\path'\n"))
}

///|
test "r116 toml: array of tables" {
  assert_true(r116_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r116 toml: dotted key" {
  assert_true(r116_toml_ok("a.b.c = 1\n"))
}

///|
test "r116 toml: quoted key" {
  assert_true(r116_toml_ok("\"key with space\" = 1\n"))
}

///|
test "r116 toml: duplicate key rejected" {
  assert_true(!r116_toml_ok("a = 1\na = 2\n"))
}

///|
test "r116 toml: leading zero rejected" {
  assert_true(!r116_toml_ok("n = 01\n"))
}

///|
test "r116 toml: underscore integer" {
  assert_true(r116_toml_ok("n = 1_000\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r116 toml11: escape e" {
  assert_true(r116_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r116 toml11: escape x41" {
  assert_true(r116_toml11_ok("s = \"A\\x41\"\n"))
}

///|
test "r116 toml11: multiline inline table" {
  assert_true(r116_toml11_ok("t = {\n a = 1,\n b = 2\n}\n"))
}

///|
test "r116 toml11: inline table trailing comma" {
  assert_true(r116_toml11_ok("t = { a = 1, }\n"))
}

///|
test "r116 toml11: time without seconds" {
  assert_true(r116_toml11_ok("t = 07:32\n"))
}

///|
test "r116 toml11: inline table newline" {
  assert_true(r116_toml11_ok("t = {\n a = 1\n}\n"))
}

///|
test "r116 toml11: unicode escape" {
  assert_true(r116_toml11_ok("s = \"\\u0041\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r116 json: nested object" {
  assert_true(r116_json_ok("{\"a\":{\"b\":[1,2,3]}}"))
}

///|
test "r116 json: array of numbers" {
  assert_true(r116_json_ok("[1, 2.5, -3, 1e10]"))
}

///|
test "r116 json: unicode escape" {
  assert_eq(r116_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r116 json: surrogate pair" {
  assert_true(r116_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r116 json: negative exponent" {
  assert_true(r116_json_ok("1e-3"))
}

///|
test "r116 json: minus zero serializes to zero" {
  assert_eq(r116_json_ser("-0"), "0")
}

///|
test "r116 json: duplicate key last wins" {
  assert_eq(r116_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r116 json: trailing content rejected" {
  assert_true(!r116_json_ok("{} x"))
}

///|
test "r116 json: single quote rejected" {
  assert_true(!r116_json_ok("'a'"))
}

///|
test "r116 json: empty array" {
  assert_true(r116_json_ok("[]"))
}

///|
test "r116 json: empty object" {
  assert_true(r116_json_ok("{}"))
}

///|
test "r116 json: ten level nesting" {
  assert_true(r116_json_ok("[[[[[[[[[[]]]]]]]]]]"))
}

///|
test "r116 json: overflow serializes to null" {
  assert_eq(r116_json_ser("1e400"), "null")
}

///|
test "r116 json: boolean false" {
  assert_true(r116_json_ok("false"))
}

// ---------- JSON Schema (11) ----------

///|
test "r116 schema: type string ok" {
  assert_true(r116_schema_ok("\"hello\"", "{\"type\":\"string\"}"))
}

///|
test "r116 schema: type mismatch" {
  assert_true(!r116_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r116 schema: minimum boundary" {
  assert_true(r116_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r116 schema: maximum boundary" {
  assert_true(r116_schema_ok("5", "{\"maximum\":5}"))
}

///|
test "r116 schema: minLength ok" {
  assert_true(r116_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "r116 schema: maxLength fail" {
  assert_true(!r116_schema_ok("\"abc\"", "{\"maxLength\":2}"))
}

///|
test "r116 schema: required missing" {
  assert_true(!r116_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r116 schema: enum ok" {
  assert_true(r116_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r116 schema: const ok" {
  assert_true(r116_schema_ok("42", "{\"const\":42}"))
}

///|
test "r116 schema: allOf ok" {
  assert_true(
    r116_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
}

///|
test "r116 schema: oneOf exactly one" {
  assert_true(
    r116_schema_ok("5", "{\"oneOf\":[{\"type\":\"string\"},{\"minimum\":1}]}"),
  )
}

// ---------- Conversion (6) ----------

///|
test "r116 convert: json to toml simple" {
  assert_true(r116_contains(r116_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r116 convert: json to toml nested table" {
  assert_true(r116_contains(r116_j2t("{\"a\":{\"b\":2}}"), "[a]"))
}

///|
test "r116 convert: toml to json simple" {
  let out = r116_t2j("a = 1\n")
  assert_true(r116_contains(out, "\"a\"") && r116_contains(out, "1"))
}

///|
test "r116 convert: json null to toml errors" {
  assert_eq(r116_j2t("null"), "ERR")
}

///|
test "r116 convert: toml datetime to json string" {
  assert_true(
    r116_contains(r116_t2j("d = 1979-05-27T07:32:00Z\n"), "1979-05-27"),
  )
}

///|
test "r116 convert: toml inf to json errors" {
  assert_eq(r116_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (16) ----------

///|
test "r116 tools: lint empty link" {
  assert_true(r116_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r116 tools: lint heading jump" {
  assert_true(r116_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r116 tools: lint unclosed code fence" {
  assert_true(
    r116_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r116 tools: lint undefined ref" {
  assert_true(r116_has_rule(@moonmark.lint("[a][missing]\n"), "undefined-ref"))
}

///|
test "r116 tools: toc three entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r116 tools: toc third level" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc[2].level, 3)
}

///|
test "r116 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r116 tools: analyze three headings" {
  assert_eq(@moonmark.analyze_document("# A\n\n## B\n\n### C\n").headings, 3)
}

///|
test "r116 tools: analyze five words" {
  assert_eq(@moonmark.analyze_document("one two three four five\n").words, 5)
}

///|
test "r116 tools: diff same doc unchanged" {
  let (_a, _r, u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(u == 1)
}

///|
test "r116 tools: diff changed paragraph" {
  let (_a, _r, _u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_true(c == 1)
}

///|
test "r116 tools: regex character class" {
  assert_true(r116_regex("[0-9]+", "abc123"))
}

///|
test "r116 tools: regex dot" {
  assert_true(r116_regex("a.c", "abc"))
}

///|
test "r116 tools: render slides one" {
  assert_eq(
    @moonmark.render_slides("# A\n", @moonmark.commonmark_options()).length(),
    1,
  )
}

///|
test "r116 tools: to plain text heading" {
  assert_true(r116_contains(@moonmark.to_plain_text("# Title\n"), "Title"))
}

///|
test "r116 tools: to latex heading" {
  assert_true(r116_contains(@moonmark.to_latex("# Head\n"), "Head"))
}
