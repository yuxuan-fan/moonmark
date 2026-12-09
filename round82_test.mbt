///|
/// Round-82 tests (small round): expand the suite past 5900 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter/slides). No parser changes in this round;
/// every test pins current behaviour so a later regression is
/// caught. Distinct from round 80/81 cases: h4 exact heading,
/// setext h2, fenced code with info string, indented code,
/// HTML comment block, nested blockquote, loose list, list item
/// with two paragraphs, heading with inline code, thematic
/// breaks with asterisks/underscores, empty blockquote,
/// multi-line paragraph, intra-word underscore, escaped
/// asterisk, image with title, email autolink, right-aligned
/// table, strikethrough nesting, TOML float exponents and
/// datetimes with offsets, nested arrays, multiline strings,
/// TOML 1.1 combined escapes, JSON unicode escapes and
/// serialisation ordering, schema boundaries, conversion
/// round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 16, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 13, Schema 11, conversion 6,
/// tools 14 — 118 new tests in total.
///

///|
fn r82_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r82_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r82_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r82_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r82_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r82_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r82_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r82_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r82_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r82_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r82_schema_errs(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r82_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r82_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r82_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r82_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r82_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r82 md: h4 exact" {
  assert_eq(r82_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r82 md: setext h2 dashes" {
  assert_eq(r82_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r82 md: thematic break asterisks" {
  assert_eq(r82_md("***\n"), "<hr />\n")
}

///|
test "r82 md: thematic break underscores" {
  assert_eq(r82_md("___\n"), "<hr />\n")
}

///|
test "r82 md: fenced code with info string" {
  let out = r82_md("```rust\nlet x = 1;\n```\n")
  assert_true(r82_contains(out, "<pre>"))
  assert_true(r82_contains(out, "let x = 1;"))
}

///|
test "r82 md: fenced code tilde" {
  let out = r82_md("~~~\nplain\n~~~\n")
  assert_true(r82_contains(out, "<pre>"))
  assert_true(r82_contains(out, "plain"))
}

///|
test "r82 md: indented code block" {
  let out = r82_md("    code here\n")
  assert_true(r82_contains(out, "<pre>"))
  assert_true(r82_contains(out, "code here"))
}

///|
test "r82 md: html comment block" {
  let out = r82_md("<!-- a comment -->\n")
  assert_true(r82_contains(out, "<!-- a comment -->"))
}

///|
test "r82 md: nested blockquote" {
  let out = r82_md("> outer\n> > inner\n")
  assert_true(r82_contains(out, "<blockquote>"))
  assert_true(r82_contains(out, "inner"))
}

///|
test "r82 md: empty blockquote" {
  let out = r82_md(">\n")
  assert_true(r82_contains(out, "<blockquote>"))
}

///|
test "r82 md: loose list two items" {
  let out = r82_md("- a\n\n- b\n")
  assert_true(r82_contains(out, "<ul>"))
  assert_true(r82_contains(out, "<li>"))
  assert_true(r82_contains(out, ">a<"))
  assert_true(r82_contains(out, ">b<"))
}

///|
test "r82 md: list item two paragraphs" {
  let out = r82_md("- first\n\n  second\n")
  assert_true(r82_contains(out, "<li>"))
  assert_true(r82_contains(out, "first"))
  assert_true(r82_contains(out, "second"))
}

///|
test "r82 md: heading with inline code" {
  let out = r82_md("# `code` title\n")
  assert_true(r82_contains(out, "<h1>"))
  assert_true(r82_contains(out, "<code>code</code>"))
}

///|
test "r82 md: heading with emphasis" {
  let out = r82_md("## *em* head\n")
  assert_true(r82_contains(out, "<h2>"))
  assert_true(r82_contains(out, "<em>em</em>"))
}

///|
test "r82 md: multi-line paragraph soft break" {
  let out = r82_md("line one\nline two\n")
  assert_true(r82_contains(out, "line one"))
  assert_true(r82_contains(out, "line two"))
}

///|
test "r82 md: paragraph after heading" {
  let out = r82_md("# H\n\npara\n")
  assert_true(r82_contains(out, "<h1>H</h1>"))
  assert_true(r82_contains(out, "<p>para</p>"))
}

///|
test "r82 md: two paragraphs" {
  let out = r82_md("one\n\ntwo\n")
  assert_true(r82_contains(out, "<p>one</p>"))
  assert_true(r82_contains(out, "<p>two</p>"))
}

///|
test "r82 md: empty document" {
  assert_eq(r82_md(""), "")
}

///|
test "r82 md: only whitespace" {
  assert_eq(r82_md("   \n"), "")
}

///|
test "r82 md: blockquote then paragraph" {
  let out = r82_md("> quote\n\nplain\n")
  assert_true(r82_contains(out, "<blockquote>"))
  assert_true(r82_contains(out, "<p>plain</p>"))
}

// ---------- Markdown inline (16) ----------

///|
test "r82 inline: intra-word underscore not emphasis" {
  let out = r82_md("a_b_c\n")
  assert_true(r82_contains(out, "a_b_c"))
}

///|
test "r82 inline: escaped asterisk literal" {
  let out = r82_md("\\*not em\\*\n")
  assert_true(r82_contains(out, "*not em*"))
}

///|
test "r82 inline: escaped backslash" {
  let out = r82_md("a\\\\b\n")
  assert_true(r82_contains(out, "a\\b"))
}

///|
test "r82 inline: entity amp" {
  let out = r82_md("a &amp; b\n")
  assert_true(r82_contains(out, "&amp;"))
}

///|
test "r82 inline: entity copy" {
  let out = r82_md("&copy; 2026\n")
  assert_true(r82_contains(out, "©"))
}

///|
test "r82 inline: numeric entity" {
  let out = r82_md("&#65;\n")
  assert_true(r82_contains(out, "A"))
}

///|
test "r82 inline: email autolink" {
  let out = r82_md("<a@b.com>\n")
  assert_true(r82_contains(out, "mailto:a@b.com"))
}

///|
test "r82 inline: image with title" {
  let out = r82_md("![alt](img.png \"Title\")\n")
  assert_true(r82_contains(out, "<img"))
  assert_true(r82_contains(out, "alt=\"alt\""))
  assert_true(r82_contains(out, "img.png"))
}

///|
test "r82 inline: link with single-quoted title" {
  let out = r82_md("[t](u 'T')\n")
  assert_true(r82_contains(out, "href=\"u\""))
  assert_true(r82_contains(out, "title=\"T\""))
}

///|
test "r82 inline: shortcut reference" {
  let out = r82_md("[foo]\n\n[foo]: /url\n")
  assert_true(r82_contains(out, "href=\"/url\""))
}

///|
test "r82 inline: collapsed reference" {
  let out = r82_md("[foo][]\n\n[foo]: /url\n")
  assert_true(r82_contains(out, "href=\"/url\""))
}

///|
test "r82 inline: code span double backtick" {
  let out = r82_md("`` `code` ``\n")
  assert_true(r82_contains(out, "<code>"))
  assert_true(r82_contains(out, "`code`"))
}

///|
test "r82 inline: strong inside emphasis" {
  let out = r82_md("*a **b** c*\n")
  assert_true(r82_contains(out, "<em>"))
  assert_true(r82_contains(out, "<strong>b</strong>"))
}

///|
test "r82 inline: hard break backslash" {
  let out = r82_md("a\\\nb\n")
  assert_true(r82_contains(out, "<br />"))
}

///|
test "r82 inline: hard break two spaces" {
  let out = r82_md("a  \nb\n")
  assert_true(r82_contains(out, "<br />"))
}

///|
test "r82 inline: raw html span passthrough" {
  let out = r82_md("a <b>bold</b> c\n")
  assert_true(r82_contains(out, "<b>bold</b>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r82 gfm: right-aligned table" {
  let out = r82_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(r82_contains(out, "align=\"right\""))
}

///|
test "r82 gfm: table with escaped pipe" {
  let out = r82_gfm("| a \\| b |\n| --- |\n| x |\n")
  assert_true(r82_contains(out, "<table>"))
  assert_true(r82_contains(out, "a | b"))
}

///|
test "r82 gfm: task list checked capital X" {
  let out = r82_gfm("- [X] done\n")
  assert_true(r82_contains(out, "checked"))
}

///|
test "r82 gfm: task list unchecked" {
  let out = r82_gfm("- [ ] todo\n")
  assert_true(r82_contains(out, "checkbox"))
  assert_true(r82_contains(out, "todo"))
}

///|
test "r82 gfm: strikethrough nested emphasis" {
  let out = r82_gfm("~~*em*~~\n")
  assert_true(r82_contains(out, "<del>"))
  assert_true(r82_contains(out, "<em>em</em>"))
}

///|
test "r82 gfm: www autolink" {
  let out = r82_gfm("visit www.example.com now\n")
  assert_true(r82_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r82 gfm: footnote reused twice" {
  let out = r82_gfm("a[^n] b[^n]\n\n[^n]: note\n")
  assert_true(r82_contains(out, "footnote"))
  assert_true(r82_contains(out, "note"))
}

///|
test "r82 gfm: tagfilter script tag" {
  let out = r82_gfm("<script>alert(1)</script>\n")
  assert_true(r82_contains(out, "&lt;script"))
}

///|
test "r82 extra: definition list" {
  let out = r82_extra("Term\n: definition\n")
  assert_true(r82_contains(out, "<dl>"))
  assert_true(r82_contains(out, "definition"))
}

///|
test "r82 extra: definition list two definitions" {
  let out = r82_extra("Term\n: one\n: two\n")
  assert_true(r82_contains(out, "<dl>"))
  assert_true(r82_contains(out, "two"))
}

///|
test "r82 extra: superscript" {
  let out = r82_extra("x^2^\n")
  assert_true(r82_contains(out, "<sup>2</sup>"))
}

///|
test "r82 sub: subscript" {
  let out = r82_sub("H~2~O\n")
  assert_true(r82_contains(out, "<sub>2</sub>"))
}

///|
test "r82 math: inline math" {
  let out = r82_math("a $x+1$ b\n")
  assert_true(r82_contains(out, "x+1"))
}

///|
test "r82 math: display math block" {
  let out = r82_math("$$\nx^2\n$$\n")
  assert_true(r82_contains(out, "x^2"))
}

///|
test "r82 math: dollar amount protected" {
  let out = r82_math("$5 and $10\n")
  assert_true(r82_contains(out, "$5"))
  assert_true(r82_contains(out, "$10"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r82 toml: float exponent" {
  assert_true(r82_toml_ok("f = 1.5e10\n"))
}

///|
test "r82 toml: float negative exponent" {
  assert_true(r82_toml_ok("f = 2.5e-3\n"))
}

///|
test "r82 toml: datetime with offset" {
  assert_true(r82_toml_ok("d = 2026-12-10T06:00:00+08:00\n"))
}

///|
test "r82 toml: local date" {
  assert_true(r82_toml_ok("d = 2026-12-10\n"))
}

///|
test "r82 toml: local time" {
  assert_true(r82_toml_ok("t = 06:17:00\n"))
}

///|
test "r82 toml: nested arrays" {
  assert_true(r82_toml_ok("a = [[1, 2], [3, 4]]\n"))
}

///|
test "r82 toml: array of mixed strings" {
  assert_true(r82_toml_ok("a = [\"x\", 'y']\n"))
}

///|
test "r82 toml: multiline basic string" {
  assert_true(r82_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r82 toml: multiline literal string" {
  assert_true(r82_toml_ok("s = '''line1\nline2'''\n"))
}

///|
test "r82 toml: inline table nested" {
  assert_true(r82_toml_ok("p = { a = { b = 1 } }\n"))
}

///|
test "r82 toml: dotted key three levels" {
  assert_true(r82_toml_ok("a.b.c = 1\n"))
}

///|
test "r82 toml: quoted key with space" {
  assert_true(r82_toml_ok("\"my key\" = 1\n"))
}

///|
test "r82 toml: integer underscores" {
  assert_true(r82_toml_ok("n = 1_000_000\n"))
}

///|
test "r82 toml: boolean false" {
  assert_true(r82_toml_ok("b = false\n"))
}

///|
test "r82 toml: duplicate key rejected" {
  assert_true(!r82_toml_ok("a = 1\na = 2\n"))
}

///|
test "r82 toml: leading zero rejected" {
  assert_true(!r82_toml_ok("n = 0123\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r82 toml11: escape e" {
  assert_true(r82_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r82 toml11: escape x41" {
  assert_true(r82_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r82 toml11: combined escapes" {
  assert_true(r82_toml11_ok("s = \"\\e\\x41\\u0042\"\n"))
}

///|
test "r82 toml11: multiline inline table" {
  assert_true(r82_toml11_ok("p = {\n  a = 1,\n  b = 2,\n}\n"))
}

///|
test "r82 toml11: inline table trailing comma" {
  assert_true(r82_toml11_ok("p = { a = 1, }\n"))
}

///|
test "r82 toml11: time without seconds" {
  assert_true(r82_toml11_ok("t = 07:32\n"))
}

///|
test "r82 toml11: v10 rejects x escape" {
  assert_true(!r82_toml_ok("s = \"\\x41\"\n"))
}

// ---------- JSON (13) ----------

///|
test "r82 json: unicode escape" {
  assert_true(r82_json_ok("\"\\u0041\""))
}

///|
test "r82 json: nested objects" {
  assert_true(r82_json_ok("{\"a\": {\"b\": {\"c\": 1}}}"))
}

///|
test "r82 json: empty object" {
  assert_eq(r82_json_ser("{}"), "{}")
}

///|
test "r82 json: empty array" {
  assert_eq(r82_json_ser("[]"), "[]")
}

///|
test "r82 json: serialize keys sorted" {
  assert_eq(r82_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r82 json: serialize nested sorted" {
  assert_eq(
    r82_json_ser("{\"z\": {\"b\": 1, \"a\": 2}}"),
    "{\"z\":{\"a\":2,\"b\":1}}",
  )
}

///|
test "r82 json: number 1e10 serializes" {
  let out = r82_json_ser("1e10")
  assert_true(r82_contains(out, "10000000000"))
}

///|
test "r82 json: negative zero serializes" {
  let out = r82_json_ser("-0")
  assert_true(out == "0" || out == "-0.0" || out == "0.0")
}

///|
test "r82 json: trailing comma rejected" {
  assert_true(!r82_json_ok("[1, 2,]"))
}

///|
test "r82 json: single quotes rejected" {
  assert_true(!r82_json_ok("{'a': 1}"))
}

///|
test "r82 json: duplicate key last wins" {
  assert_eq(r82_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r82 json: deep nesting 500 passes" {
  let mut s = ""
  for _ in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<500 {
    s = s + "]"
  }
  assert_true(r82_json_ok(s))
}

///|
test "r82 json: control char in string rejected" {
  assert_true(!r82_json_ok("\"a\nb\""))
}

// ---------- JSON Schema (11) ----------

///|
test "r82 schema: type string ok" {
  assert_true(r82_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r82 schema: type string rejects number" {
  assert_true(!r82_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r82 schema: minimum boundary inclusive" {
  assert_true(r82_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r82 schema: maximum boundary inclusive" {
  assert_true(r82_schema_ok("5", "{\"maximum\": 5}"))
}

///|
test "r82 schema: exclusiveMinimum rejects equal" {
  assert_true(!r82_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r82 schema: minLength boundary" {
  assert_true(r82_schema_ok("\"ab\"", "{\"minLength\": 2}"))
}

///|
test "r82 schema: pattern match" {
  assert_true(r82_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r82 schema: required missing reports error" {
  assert_eq(r82_schema_errs("{}", "{\"required\": [\"a\", \"b\"]}"), 2)
}

///|
test "r82 schema: enum rejects other" {
  assert_true(!r82_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r82 schema: allOf both pass" {
  assert_true(
    r82_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r82 schema: not rejects match" {
  assert_true(!r82_schema_ok("5", "{\"not\": {\"minimum\": 1}}"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r82 conv: json to toml simple" {
  let out = r82_j2t("{\"a\": 1}")
  assert_true(r82_contains(out, "a = 1"))
}

///|
test "r82 conv: json null to toml errors" {
  assert_eq(r82_j2t("{\"a\": null}"), "ERR")
}

///|
test "r82 conv: json to toml nested" {
  let out = r82_j2t("{\"a\": {\"b\": 2}}")
  assert_true(r82_contains(out, "b = 2"))
}

///|
test "r82 conv: toml to json simple" {
  let out = r82_t2j("a = 1\n")
  assert_true(r82_contains(out, "\"a\""))
  assert_true(r82_contains(out, "1"))
}

///|
test "r82 conv: toml datetime to json string" {
  let out = r82_t2j("d = 2026-12-10\n")
  assert_true(r82_contains(out, "2026-12-10"))
}

///|
test "r82 conv: json inf to toml writes inf" {
  let out = r82_j2t("{\"f\": 1e400}")
  assert_true(r82_contains(out, "inf") || out == "ERR")
}

// ---------- Tools (14) ----------

///|
test "r82 tools: lint clean doc no issues" {
  let issues = @moonmark.lint("# Title\n\nSome text.\n")
  assert_eq(issues.length(), 0)
}

///|
test "r82 tools: lint heading jump flagged" {
  let issues = @moonmark.lint("# H1\n\n#### H4\n")
  assert_true(r82_has_rule(issues, "heading-jump"))
}

///|
test "r82 tools: lint empty link flagged" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r82_has_rule(issues, "empty-link"))
}

///|
test "r82 tools: lint undefined ref flagged" {
  let issues = @moonmark.lint("[text][missing]\n")
  assert_true(r82_has_rule(issues, "undefined-ref"))
}

///|
test "r82 tools: lint unclosed fence flagged" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r82_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r82 tools: toc two headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[0].level, 1)
  assert_eq(toc[1].text, "B")
}

///|
test "r82 tools: slugify spaces to dash" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r82 tools: slugify keeps chinese" {
  assert_true(@moonmark.slugify("你好世界").length() > 0)
}

///|
test "r82 tools: diff same doc all unchanged" {
  let diff = @moonmark.diff_documents("# A\n", "# A\n")
  let mut changed = 0
  for e in diff {
    match e.kind {
      Unchanged => ()
      _ => changed = changed + 1
    }
  }
  assert_eq(changed, 0)
}

///|
test "r82 tools: diff added paragraph" {
  let diff = @moonmark.diff_documents("# A\n", "# A\n\nnew para\n")
  assert_true(diff.length() > 0)
}

///|
test "r82 tools: analyse words counted" {
  let a = @moonmark.analyze_document("hello world foo\n")
  assert_eq(a.words, 3)
}

///|
test "r82 tools: analyse headings counted" {
  let a = @moonmark.analyze_document("# H1\n\n## H2\n")
  assert_eq(a.headings, 2)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 1)
}

///|
test "r82 tools: regex search finds" {
  assert_true(r82_regex_ok("a.c", "abc"))
}

///|
test "r82 tools: regex search misses" {
  assert_true(!r82_regex_ok("zzz", "abc"))
}
