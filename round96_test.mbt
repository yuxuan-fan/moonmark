///|
/// Round-96 tests (small round): expand the suite past 7700 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r96_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r96_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r96_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r96_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r96_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r96_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r96_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r96_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r96_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r96_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r96_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r96_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r96_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r96_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r96_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r96_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r96 md: h3 heading" {
  assert_eq(r96_md("### deep\n"), "<h3>deep</h3>\n")
}

///|
test "r96 md: h4 heading" {
  assert_eq(r96_md("#### deeper\n"), "<h4>deeper</h4>\n")
}

///|
test "r96 md: h5 heading" {
  assert_eq(r96_md("##### deepest\n"), "<h5>deepest</h5>\n")
}

///|
test "r96 md: setext h2" {
  assert_true(r96_contains(r96_md("Title\n-----\n"), "<h2>Title</h2>"))
}

///|
test "r96 md: underscore thematic break" {
  assert_true(r96_contains(r96_md("___\n"), "<hr"))
}

///|
test "r96 md: hyphen thematic break" {
  assert_true(r96_contains(r96_md("---\n"), "<hr"))
}

///|
test "r96 md: nested blockquote" {
  assert_true(r96_contains(r96_md("> a\n> > b\n"), "b"))
}

///|
test "r96 md: tilde fenced code" {
  assert_true(r96_contains(r96_md("~~~\ncode\n~~~\n"), "code"))
}

///|
test "r96 md: fenced code with language" {
  assert_true(r96_contains(r96_md("```moonbit\nlet x = 1\n```\n"), "moonbit"))
}

///|
test "r96 md: ordered list starting at 3" {
  assert_true(r96_contains(r96_md("3. third\n4. fourth\n"), "<ol"))
}

///|
test "r96 md: plus unordered list" {
  assert_true(r96_contains(r96_md("+ one\n+ two\n"), "<li>one</li>"))
}

///|
test "r96 md: star unordered list" {
  assert_true(r96_contains(r96_md("* one\n* two\n"), "<li>two</li>"))
}

///|
test "r96 md: three paragraphs" {
  let out = r96_md("a\n\nb\n\nc\n")
  assert_true(r96_contains(out, "<p>a</p>"))
  assert_true(r96_contains(out, "<p>c</p>"))
}

///|
test "r96 md: html comment block passes through" {
  assert_true(r96_contains(r96_md("<!-- note -->\n"), "note"))
}

///|
test "r96 md: heading with trailing hashes" {
  assert_true(r96_contains(r96_md("## title ##\n"), "<h2>title</h2>"))
}

///|
test "r96 md: heading with inline code" {
  assert_true(r96_contains(r96_md("# `code` title\n"), "<code>code</code>"))
}

///|
test "r96 md: list item with emphasis" {
  assert_true(r96_contains(r96_md("- *em* item\n"), "<em>em</em>"))
}

///|
test "r96 md: blockquote with two lines" {
  assert_true(r96_contains(r96_md("> one\n> two\n"), "one"))
}

///|
test "r96 md: indented code with blank line" {
  assert_true(r96_contains(r96_md("    line1\n\n    line2\n"), "line1"))
}

///|
test "r96 md: paragraph then heading" {
  let out = r96_md("para\n\n# head\n")
  assert_true(r96_contains(out, "<p>para</p>"))
  assert_true(r96_contains(out, "<h1>head</h1>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r96 inline: strong with underscores" {
  assert_true(r96_contains(r96_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r96 inline: emphasis with underscores" {
  assert_true(r96_contains(r96_md("_italic_\n"), "<em>italic</em>"))
}

///|
test "r96 inline: triple asterisk emphasis" {
  assert_true(r96_contains(r96_md("***both***\n"), "both"))
}

///|
test "r96 inline: code span with double backticks" {
  assert_true(r96_contains(r96_md("``a ` b``\n"), "<code>"))
}

///|
test "r96 inline: escaped asterisk is literal" {
  assert_true(r96_contains(r96_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r96 inline: escaped backslash" {
  assert_true(r96_contains(r96_md("a \\\\ b\n"), "a \\ b"))
}

///|
test "r96 inline: numeric entity decimal" {
  assert_true(r96_contains(r96_md("&#65;\n"), "A"))
}

///|
test "r96 inline: numeric entity hex" {
  assert_true(r96_contains(r96_md("&#x41;\n"), "A"))
}

///|
test "r96 inline: named entity amp" {
  assert_true(r96_contains(r96_md("&amp;\n"), "&amp;"))
}

///|
test "r96 inline: named entity lt" {
  assert_true(r96_contains(r96_md("&lt;\n"), "&lt;"))
}

///|
test "r96 inline: autolink email" {
  assert_true(r96_contains(r96_md("<a@b.com>\n"), "a@b.com"))
}

///|
test "r96 inline: autolink https" {
  assert_true(
    r96_contains(r96_md("<https://example.com>\n"), "https://example.com"),
  )
}

///|
test "r96 inline: image with title" {
  assert_true(r96_contains(r96_md("![alt](/img.png \"T\")\n"), "alt"))
}

///|
test "r96 inline: link with empty title" {
  assert_true(r96_contains(r96_md("[t](/u \"\")\n"), "/u"))
}

///|
test "r96 inline: shortcut reference link" {
  assert_true(r96_contains(r96_md("[foo]\n\n[foo]: /url\n"), "/url"))
}

///|
test "r96 inline: collapsed reference link" {
  assert_true(r96_contains(r96_md("[foo][]\n\n[foo]: /url\n"), "/url"))
}

///|
test "r96 inline: hard break with backslash" {
  assert_true(r96_contains(r96_md("a\\\nb\n"), "<br"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r96 gfm: table left align" {
  assert_true(
    r96_contains(r96_gfm("| a |\n| :--- |\n| 1 |\n"), "align=\"left\""),
  )
}

///|
test "r96 gfm: table right align" {
  assert_true(
    r96_contains(r96_gfm("| a |\n| ---: |\n| 1 |\n"), "align=\"right\""),
  )
}

///|
test "r96 gfm: table center align" {
  assert_true(
    r96_contains(r96_gfm("| a |\n| :---: |\n| 1 |\n"), "align=\"center\""),
  )
}

///|
test "r96 gfm: strikethrough single tilde" {
  assert_true(r96_contains(r96_gfm("~gone~\n"), "<del>gone</del>"))
}

///|
test "r96 gfm: strikethrough double tilde" {
  assert_true(r96_contains(r96_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r96 gfm: unchecked task list" {
  assert_true(r96_contains(r96_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r96 gfm: checked task list uppercase X" {
  assert_true(r96_contains(r96_gfm("- [X] done\n"), "checkbox"))
}

///|
test "r96 gfm: footnote definition renders" {
  assert_true(r96_contains(r96_gfm("text[^1]\n\n[^1]: note\n"), "note"))
}

///|
test "r96 gfm: footnote backref anchor" {
  assert_true(r96_contains(r96_gfm("text[^1]\n\n[^1]: note\n"), "#fn-1"))
}

///|
test "r96 gfm: www autolink" {
  assert_true(r96_contains(r96_gfm("see www.example.com\n"), "www.example.com"))
}

///|
test "r96 extra: definition list term" {
  assert_true(r96_contains(r96_deflist("Term\n: def\n"), "Term"))
}

///|
test "r96 extra: superscript" {
  assert_true(r96_contains(r96_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r96 extra: subscript" {
  assert_true(r96_contains(r96_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r96 math: inline math renders" {
  assert_true(r96_contains(r96_math("$a+b$\n"), "a+b"))
}

///|
test "r96 math: dollar amount is not math" {
  assert_true(r96_contains(r96_math("$5 and $10\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r96 toml: integer zero" {
  assert_true(r96_toml_ok("n = 0\n"))
}

///|
test "r96 toml: negative integer" {
  assert_true(r96_toml_ok("n = -42\n"))
}

///|
test "r96 toml: plus integer" {
  assert_true(r96_toml_ok("n = +42\n"))
}

///|
test "r96 toml: float exponent" {
  assert_true(r96_toml_ok("f = 1e6\n"))
}

///|
test "r96 toml: float negative exponent" {
  assert_true(r96_toml_ok("f = 1.5e-3\n"))
}

///|
test "r96 toml: boolean false" {
  assert_true(r96_toml_ok("b = false\n"))
}

///|
test "r96 toml: date only" {
  assert_true(r96_toml_ok("d = 2026-12-10\n"))
}

///|
test "r96 toml: local time" {
  assert_true(r96_toml_ok("t = 07:32:00\n"))
}

///|
test "r96 toml: local datetime" {
  assert_true(r96_toml_ok("dt = 2026-12-10T07:32:00\n"))
}

///|
test "r96 toml: array of strings" {
  assert_true(r96_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r96 toml: nested table header" {
  assert_true(r96_toml_ok("[a.b.c]\nx = 1\n"))
}

///|
test "r96 toml: dotted key three levels" {
  assert_true(r96_toml_ok("a.b.c = 1\n"))
}

///|
test "r96 toml: quoted key with space" {
  assert_true(r96_toml_ok("\"my key\" = 1\n"))
}

///|
test "r96 toml: duplicate key rejected" {
  assert_false(r96_toml_ok("a = 1\na = 2\n"))
}

///|
test "r96 toml: duplicate table rejected" {
  assert_false(r96_toml_ok("[a]\n[a]\n"))
}

///|
test "r96 toml: bare key with underscore" {
  assert_true(r96_toml_ok("my_key_1 = 1\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r96 toml11: escape e" {
  assert_true(r96_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r96 toml11: escape x41" {
  assert_true(r96_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r96 toml11: multiline inline table" {
  assert_true(r96_toml11_ok("t = {\n  a = 1,\n  b = 2\n}\n"))
}

///|
test "r96 toml11: inline table trailing comma" {
  assert_true(r96_toml11_ok("t = { a = 1, }\n"))
}

///|
test "r96 toml11: time without seconds" {
  assert_true(r96_toml11_ok("t = 07:32\n"))
}

///|
test "r96 toml11: v10 rejects escape e" {
  assert_false(r96_toml_ok("s = \"a\\eb\"\n"))
}

///|
test "r96 toml11: v10 rejects x escape" {
  assert_false(r96_toml_ok("s = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r96 json: null value" {
  assert_true(r96_json_ok("null"))
}

///|
test "r96 json: true value" {
  assert_true(r96_json_ok("true"))
}

///|
test "r96 json: false value" {
  assert_true(r96_json_ok("false"))
}

///|
test "r96 json: empty object" {
  assert_true(r96_json_ok("{}"))
}

///|
test "r96 json: empty array" {
  assert_true(r96_json_ok("[]"))
}

///|
test "r96 json: nested arrays" {
  assert_true(r96_json_ok("[[1, 2], [3]]"))
}

///|
test "r96 json: unicode escape" {
  assert_true(r96_json_ok("\"\\u0041\""))
}

///|
test "r96 json: surrogate pair" {
  assert_true(r96_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r96 json: lone surrogate rejected" {
  assert_false(r96_json_ok("\"\\ud800\""))
}

///|
test "r96 json: trailing comma rejected" {
  assert_false(r96_json_ok("[1, 2,]"))
}

///|
test "r96 json: single quotes rejected" {
  assert_false(r96_json_ok("{'a': 1}"))
}

///|
test "r96 json: serialize sorts keys" {
  assert_eq(r96_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r96 json: serialize nested sorts keys" {
  assert_eq(
    r96_json_ser("{\"z\": {\"b\": 1, \"a\": 2}}"),
    "{\"z\":{\"a\":2,\"b\":1}}",
  )
}

///|
test "r96 json: serialize number stays plain" {
  assert_eq(r96_json_ser("42"), "42")
}

// ---------- JSON Schema (11) ----------

///|
test "r96 schema: string type passes" {
  assert_true(r96_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r96 schema: string type fails number" {
  assert_false(r96_schema_ok("3", "{\"type\": \"string\"}"))
}

///|
test "r96 schema: integer type passes" {
  assert_true(r96_schema_ok("3", "{\"type\": \"integer\"}"))
}

///|
test "r96 schema: minimum boundary passes" {
  assert_true(r96_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r96 schema: minimum boundary fails" {
  assert_false(r96_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r96 schema: maxLength passes" {
  assert_true(r96_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
}

///|
test "r96 schema: maxLength fails" {
  assert_false(r96_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r96 schema: required missing fails" {
  assert_false(r96_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r96 schema: required present passes" {
  assert_true(r96_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r96 schema: enum passes" {
  assert_true(r96_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r96 schema: enum fails" {
  assert_false(r96_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r96 conv: json int to toml" {
  assert_true(r96_contains(r96_j2t("{\"n\": 1}"), "n = 1"))
}

///|
test "r96 conv: json string to toml" {
  assert_true(r96_contains(r96_j2t("{\"s\": \"hi\"}"), "s = \"hi\""))
}

///|
test "r96 conv: json bool to toml" {
  assert_true(r96_contains(r96_j2t("{\"b\": true}"), "b = true"))
}

///|
test "r96 conv: json null to toml errors" {
  assert_eq(r96_j2t("{\"n\": null}"), "ERR")
}

///|
test "r96 conv: toml int to json" {
  assert_true(r96_contains(r96_t2j("n = 1\n"), "1"))
}

///|
test "r96 conv: toml string to json" {
  assert_true(r96_contains(r96_t2j("s = \"hi\"\n"), "hi"))
}

// ---------- Tools (16) ----------

///|
test "r96 tool: lint empty link" {
  assert_true(r96_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r96 tool: lint heading jump" {
  assert_true(r96_has_rule(@moonmark.lint("# a\n\n### b\n"), "heading-jump"))
}

///|
test "r96 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# a\n\ntext\n").length(), 0)
}

///|
test "r96 tool: lint unclosed code fence" {
  assert_true(
    r96_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r96 tool: slugify spaces to hyphens" {
  assert_eq(@moonmark.slugify("a b c"), "a-b-c")
}

///|
test "r96 tool: slugify keeps digits" {
  assert_eq(@moonmark.slugify("abc123"), "abc123")
}

///|
test "r96 tool: toc single heading" {
  assert_eq(@moonmark.table_of_contents("# Only\n").length(), 1)
}

///|
test "r96 tool: toc nested levels" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(entries.length(), 3)
}

///|
test "r96 tool: diff identical docs unchanged" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
}

///|
test "r96 tool: diff added line" {
  let (added, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_true(added + changed >= 1)
}

///|
test "r96 tool: stream renders heading" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "# hi\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r96_contains(part + tail, "<h1>hi</h1>"))
}

///|
test "r96 tool: regex digit class matches" {
  assert_true(r96_regex("\\d+", "abc123"))
}

///|
test "r96 tool: regex no match" {
  assert_false(r96_regex("^z", "abc"))
}

///|
test "r96 tool: plain text strips heading markup" {
  assert_true(r96_contains(@moonmark.to_plain_text("# Hello\n"), "Hello"))
}

///|
test "r96 tool: latex heading" {
  assert_true(r96_contains(@moonmark.to_latex("# Hello\n"), "Hello"))
}

///|
test "r96 tool: analyze counts words" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_true(a.words >= 2)
}
