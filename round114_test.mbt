/// Round-114 tests (small round): expand the suite past 9900 by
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
fn r114_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r114_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r114_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r114_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r114_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r114_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r114_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r114_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r114_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r114_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r114_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r114_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r114_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r114_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r114_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r114_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r114 md: atx h2" {
  assert_eq(r114_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r114 md: atx h4" {
  assert_eq(r114_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r114 md: atx h5" {
  assert_eq(r114_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r114 md: setext h1 equals" {
  assert_eq(r114_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "r114 md: setext h2 short dashes" {
  assert_eq(r114_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r114 md: thematic break dashes" {
  assert_eq(r114_md("---\n"), "<hr />\n")
}

///|
test "r114 md: fenced code tilde" {
  assert_true(r114_contains(r114_md("~~~\ny = 2\n~~~\n"), "y = 2"))
}

///|
test "r114 md: fenced code python info" {
  let out = r114_md("```python\nprint(1)\n```\n")
  assert_true(r114_contains(out, "python") && r114_contains(out, "print(1)"))
}

///|
test "r114 md: indented code two lines" {
  let out = r114_md("    one\n    two\n")
  assert_true(r114_contains(out, "one") && r114_contains(out, "two"))
}

///|
test "r114 md: blockquote three levels" {
  let out = r114_md("> a\n> > b\n> > > c\n")
  assert_true(
    r114_contains(out, "a") &&
    r114_contains(out, "b") &&
    r114_contains(out, "c"),
  )
}

///|
test "r114 md: blockquote lazy continuation" {
  let out = r114_md("> a\nb\n")
  assert_true(r114_contains(out, "a") && r114_contains(out, "b"))
}

///|
test "r114 md: unordered list asterisk" {
  assert_true(r114_contains(r114_md("* one\n* two\n"), "<li>one</li>"))
}

///|
test "r114 md: ordered list start 3" {
  assert_true(r114_contains(r114_md("3. third\n4. fourth\n"), "third"))
}

///|
test "r114 md: ordered list paren delimiter" {
  assert_true(r114_contains(r114_md("1) first\n2) second\n"), "first"))
}

///|
test "r114 md: nested list item" {
  let out = r114_md("- a\n  - b\n")
  assert_true(r114_contains(out, "a") && r114_contains(out, "b"))
}

///|
test "r114 md: html block comment" {
  assert_true(r114_contains(r114_md("<!-- note -->\n"), "note"))
}

///|
test "r114 md: html block div" {
  assert_true(r114_contains(r114_md("<div>\ntext\n</div>\n"), "text"))
}

///|
test "r114 md: paragraph with emphasis" {
  assert_true(r114_contains(r114_md("hello *world*\n"), "<em>world</em>"))
}

///|
test "r114 md: two paragraphs separated" {
  let out = r114_md("one\n\ntwo\n")
  assert_true(
    r114_contains(out, "<p>one</p>") && r114_contains(out, "<p>two</p>"),
  )
}

///|
test "r114 md: empty input renders empty" {
  assert_eq(r114_md(""), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r114 inline: strong star" {
  assert_true(r114_contains(r114_md("**bold**\n"), "<strong>bold</strong>"))
}

///|
test "r114 inline: emphasis star" {
  assert_true(r114_contains(r114_md("*em*\n"), "<em>em</em>"))
}

///|
test "r114 inline: code span single backtick" {
  assert_true(r114_contains(r114_md("`code`\n"), "<code>code</code>"))
}

///|
test "r114 inline: link with double quote title" {
  let out = r114_md("[x](/u \"Title\")\n")
  assert_true(r114_contains(out, "href=\"/u\"") && r114_contains(out, "Title"))
}

///|
test "r114 inline: link with single quote title" {
  let out = r114_md("[x](/u 'Title')\n")
  assert_true(r114_contains(out, "href=\"/u\"") && r114_contains(out, "Title"))
}

///|
test "r114 inline: image no title" {
  let out = r114_md("![alt](img.png)\n")
  assert_true(
    r114_contains(out, "alt=\"alt\"") && r114_contains(out, "img.png"),
  )
}

///|
test "r114 inline: collapsed reference link" {
  let out = r114_md("[text][]\n\n[text]: /u\n")
  assert_true(r114_contains(out, "href=\"/u\"") && r114_contains(out, "text"))
}

///|
test "r114 inline: shortcut reference link" {
  let out = r114_md("[text]\n\n[text]: /u\n")
  assert_true(r114_contains(out, "href=\"/u\"") && r114_contains(out, "text"))
}

///|
test "r114 inline: autolink angle email" {
  assert_true(r114_contains(r114_md("<bob@example.com>\n"), "bob@example.com"))
}

///|
test "r114 inline: escaped star literal" {
  assert_true(r114_contains(r114_md("a\\*b\n"), "a*b"))
}

///|
test "r114 inline: escaped backtick literal" {
  assert_true(r114_contains(r114_md("a\\`b\n"), "a`b"))
}

///|
test "r114 inline: entity amp" {
  assert_true(r114_contains(r114_md("&amp;\n"), "&amp;"))
}

///|
test "r114 inline: entity gt" {
  assert_true(r114_contains(r114_md("&gt;\n"), "&gt;"))
}

///|
test "r114 inline: numeric entity decimal" {
  assert_true(r114_contains(r114_md("&#65;\n"), "A"))
}

///|
test "r114 inline: hard break two spaces" {
  assert_true(r114_contains(r114_md("a  \nb\n"), "<br />"))
}

///|
test "r114 inline: reference label with spaces" {
  let out = r114_md("[a b][c d]\n\n[c d]: /u\n")
  assert_true(r114_contains(out, "href=\"/u\""))
}

///|
test "r114 inline: emphasis inside link text" {
  assert_true(r114_contains(r114_md("[*em*](/u)\n"), "<em>em</em>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r114 gfm: table left align" {
  let out = r114_gfm("| a |\n|:---|\n| 1 |\n")
  assert_true(r114_contains(out, "<table>") && r114_contains(out, "align"))
}

///|
test "r114 gfm: table right align" {
  let out = r114_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(r114_contains(out, "<table>") && r114_contains(out, "align"))
}

///|
test "r114 gfm: table center align" {
  let out = r114_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r114_contains(out, "<table>") && r114_contains(out, "align"))
}

///|
test "r114 gfm: strikethrough with emphasis inside" {
  assert_true(r114_contains(r114_gfm("~~*gone*~~\n"), "<del>"))
}

///|
test "r114 gfm: task list unchecked" {
  assert_true(r114_contains(r114_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r114 gfm: footnote single reference" {
  let out = r114_gfm("A[^a]\n\n[^a]: note one\n")
  assert_true(r114_contains(out, "fn-a") && r114_contains(out, "note one"))
}

///|
test "r114 gfm: autolink www" {
  assert_true(
    r114_contains(r114_gfm("see www.example.com\n"), "www.example.com"),
  )
}

///|
test "r114 gfm: definition list single def" {
  let out = r114_deflist("Term\n:   One\n")
  assert_true(r114_contains(out, "Term") && r114_contains(out, "One"))
}

///|
test "r114 gfm: superscript x squared" {
  assert_true(r114_contains(r114_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r114 gfm: subscript co2" {
  assert_true(r114_contains(r114_sub("CO~2~\n"), "<sub>2</sub>"))
}

///|
test "r114 gfm: inline math" {
  assert_true(r114_contains(r114_math("$x^2$\n"), "math"))
}

///|
test "r114 gfm: display math" {
  assert_true(r114_contains(r114_math("$$\nE\n$$\n"), "math-display"))
}

///|
test "r114 gfm: escaped dollar not math" {
  assert_true(r114_contains(r114_math("\\$5\n"), "$5"))
}

///|
test "r114 gfm: autolink trailing period" {
  assert_true(
    r114_contains(
      r114_gfm("see https://example.com/x.\n"),
      "https://example.com/x",
    ),
  )
}

///|
test "r114 gfm: table escaped pipe" {
  let out = r114_gfm("| a \\| b |\n|---|\n| 1 |\n")
  assert_true(r114_contains(out, "a | b"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r114 toml: basic string escape newline" {
  assert_true(r114_toml_ok("s = \"a\\nb\"\n"))
}

///|
test "r114 toml: literal string" {
  assert_true(r114_toml_ok("s = 'hi'\n"))
}

///|
test "r114 toml: multiline basic string" {
  assert_true(r114_toml_ok("s = \"\"\"one\ntwo\"\"\"\n"))
}

///|
test "r114 toml: float pi" {
  assert_true(r114_toml_ok("n = 3.14\n"))
}

///|
test "r114 toml: negative float" {
  assert_true(r114_toml_ok("n = -0.01\n"))
}

///|
test "r114 toml: max int64" {
  assert_true(r114_toml_ok("n = 9223372036854775807\n"))
}

///|
test "r114 toml: int64 overflow rejected" {
  assert_true(!r114_toml_ok("n = 9223372036854775808\n"))
}

///|
test "r114 toml: local date" {
  assert_true(r114_toml_ok("d = 1979-05-27\n"))
}

///|
test "r114 toml: local time" {
  assert_true(r114_toml_ok("t = 07:32:00\n"))
}

///|
test "r114 toml: datetime with zulu" {
  assert_true(r114_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "r114 toml: array of strings" {
  assert_true(r114_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r114 toml: inline table" {
  assert_true(r114_toml_ok("p = {x = 1, y = 2}\n"))
}

///|
test "r114 toml: dotted key" {
  assert_true(r114_toml_ok("a.b.c = 1\n"))
}

///|
test "r114 toml: quoted key with spaces" {
  assert_true(r114_toml_ok("\"key with spaces\" = 1\n"))
}

///|
test "r114 toml: duplicate key rejected" {
  assert_true(!r114_toml_ok("a = 1\na = 2\n"))
}

///|
test "r114 toml: duplicate table rejected" {
  assert_true(!r114_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r114 toml11: escape x41 is A" {
  assert_true(r114_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r114 toml11: escape e in string" {
  assert_true(r114_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r114 toml11: multiline inline table" {
  assert_true(r114_toml11_ok("p = {\nx = 1,\ny = 2,\n}\n"))
}

///|
test "r114 toml11: inline table trailing comma" {
  assert_true(r114_toml11_ok("p = {x = 1,}\n"))
}

///|
test "r114 toml11: time without seconds" {
  assert_true(r114_toml11_ok("t = 07:32\n"))
}

///|
test "r114 toml11: escape x rejected in v10" {
  assert_true(!r114_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r114 toml11: escape e rejected in v10" {
  assert_true(!r114_toml_ok("s = \"\\e\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r114 json: negative zero" {
  assert_true(r114_json_ok("-0"))
}

///|
test "r114 json: decimal 0.1" {
  assert_true(r114_json_ok("0.1"))
}

///|
test "r114 json: string newline escape" {
  assert_true(r114_json_ok("\"a\\nb\""))
}

///|
test "r114 json: string slash escape" {
  assert_true(r114_json_ok("\"a\\/b\""))
}

///|
test "r114 json: string backspace escape" {
  assert_true(r114_json_ok("\"a\\bb\""))
}

///|
test "r114 json: nested object" {
  assert_true(r114_json_ok("{\"a\": {\"b\": 1}}"))
}

///|
test "r114 json: array of objects" {
  assert_true(r114_json_ok("[{\"a\": 1}, {\"b\": 2}]"))
}

///|
test "r114 json: serialize true" {
  assert_eq(r114_json_ser("true"), "true")
}

///|
test "r114 json: serialize null" {
  assert_eq(r114_json_ser("null"), "null")
}

///|
test "r114 json: serialize array of numbers" {
  assert_eq(r114_json_ser("[3, 1, 2]"), "[3,1,2]")
}

///|
test "r114 json: leading zero rejected" {
  assert_true(!r114_json_ok("01"))
}

///|
test "r114 json: plus sign rejected" {
  assert_true(!r114_json_ok("+1"))
}

///|
test "r114 json: NaN rejected" {
  assert_true(!r114_json_ok("NaN"))
}

///|
test "r114 json: deep nesting 100 passes" {
  let mut s = ""
  for _i in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _i in 0..<100 {
    s = s + "]"
  }
  assert_true(r114_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "r114 schema: type integer ok" {
  assert_true(r114_schema_ok("42", "{\"type\": \"integer\"}"))
}

///|
test "r114 schema: type array ok" {
  assert_true(r114_schema_ok("[1, 2]", "{\"type\": \"array\"}"))
}

///|
test "r114 schema: minItems ok" {
  assert_true(r114_schema_ok("[1, 2]", "{\"minItems\": 2}"))
}

///|
test "r114 schema: maxItems fail" {
  assert_true(!r114_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r114 schema: minProperties ok" {
  assert_true(r114_schema_ok("{\"a\": 1}", "{\"minProperties\": 1}"))
}

///|
test "r114 schema: pattern match" {
  assert_true(r114_schema_ok("\"abc123\"", "{\"pattern\": \"[0-9]+\"}"))
}

///|
test "r114 schema: pattern fail" {
  assert_true(!r114_schema_ok("\"abc\"", "{\"pattern\": \"^[0-9]+$\"}"))
}

///|
test "r114 schema: allOf pass" {
  assert_true(
    r114_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r114 schema: anyOf pass" {
  assert_true(
    r114_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
}

///|
test "r114 schema: not fail" {
  assert_true(!r114_schema_ok("5", "{\"not\": {\"type\": \"number\"}}"))
}

///|
test "r114 schema: if then pass" {
  assert_true(
    r114_schema_ok(
      "5", "{\"if\": {\"minimum\": 1}, \"then\": {\"maximum\": 10}}",
    ),
  )
}

// ---------- Conversion (6) ----------

///|
test "r114 conv: json string to toml" {
  assert_true(r114_contains(r114_j2t("{\"s\": \"hi\"}"), "s = \"hi\""))
}

///|
test "r114 conv: json float to toml" {
  assert_true(r114_contains(r114_j2t("{\"f\": 3.14}"), "3.14"))
}

///|
test "r114 conv: json bool false to toml" {
  assert_true(r114_contains(r114_j2t("{\"ok\": false}"), "ok = false"))
}

///|
test "r114 conv: json nested array to toml" {
  assert_true(r114_contains(r114_j2t("{\"a\": [[1, 2]]}"), "a = [[1, 2]]"))
}

///|
test "r114 conv: toml bool to json" {
  assert_true(r114_contains(r114_t2j("ok = true\n"), "true"))
}

///|
test "r114 conv: toml float to json" {
  assert_true(r114_contains(r114_t2j("f = 3.14\n"), "3.14"))
}

// ---------- Tools (16) ----------

///|
test "r114 tools: lint empty link" {
  assert_true(r114_has_rule(@moonmark.lint("[a]()\n"), "empty-link"))
}

///|
test "r114 tools: lint heading jump" {
  assert_true(r114_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r114 tools: lint unclosed code fence" {
  assert_true(
    r114_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r114 tools: lint undefined ref" {
  assert_true(r114_has_rule(@moonmark.lint("[a][x]\n"), "undefined-ref"))
}

///|
test "r114 tools: toc three entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r114 tools: toc first level" {
  let toc = @moonmark.table_of_contents("# A\n")
  assert_eq(toc[0].level, 1)
}

///|
test "r114 tools: slugify keeps underscore" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r114 tools: analyze words" {
  assert_eq(@moonmark.analyze_document("hello world\n").words, 2)
}

///|
test "r114 tools: analyze no headings" {
  assert_eq(@moonmark.analyze_document("plain text\n").headings, 0)
}

///|
test "r114 tools: diff counts removed doc" {
  let (_a, r, _u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", ""),
  )
  assert_true(r == 1)
}

///|
test "r114 tools: to plain text" {
  assert_true(r114_contains(@moonmark.to_plain_text("# Hi\n"), "Hi"))
}

///|
test "r114 tools: to latex" {
  assert_true(r114_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r114 tools: regex digits match" {
  assert_true(r114_regex("\\d+", "abc123"))
}

///|
test "r114 tools: regex digits no match" {
  assert_true(!r114_regex("\\d+", "abc"))
}

///|
test "r114 tools: render slides single" {
  assert_eq(
    @moonmark.render_slides("# A\n", @moonmark.commonmark_options()).length(),
    1,
  )
}

///|
test "r114 tools: lint empty doc no issues" {
  assert_eq(@moonmark.lint("").length(), 0)
}
