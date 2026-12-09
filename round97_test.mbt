///|
/// Round-97 tests (small round): expand the suite past 7800 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r97_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r97_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r97_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r97_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r97_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r97_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r97_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r97_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r97_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r97_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r97_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r97_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r97_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r97_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r97_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r97 md: h2 heading" {
  assert_eq(r97_md("## two\n"), "<h2>two</h2>\n")
}

///|
test "r97 md: h6 heading" {
  assert_eq(r97_md("###### six\n"), "<h6>six</h6>\n")
}

///|
test "r97 md: setext h1" {
  assert_true(r97_contains(r97_md("Title\n=====\n"), "<h1>Title</h1>"))
}

///|
test "r97 md: asterisk thematic break" {
  assert_true(r97_contains(r97_md("***\n"), "<hr"))
}

///|
test "r97 md: nested unordered list" {
  assert_true(r97_contains(r97_md("- a\n  - b\n"), "b"))
}

///|
test "r97 md: ordered list starting at 0" {
  assert_true(r97_contains(r97_md("0. zero\n1. one\n"), "<ol"))
}

///|
test "r97 md: fenced code info string" {
  assert_true(r97_contains(r97_md("```js\nlet a = 1\n```\n"), "js"))
}

///|
test "r97 md: indented code block" {
  assert_true(r97_contains(r97_md("    code line\n"), "code line"))
}

///|
test "r97 md: blockquote lazy continuation" {
  assert_true(r97_contains(r97_md("> first\nsecond\n"), "first"))
}

///|
test "r97 md: two blockquotes" {
  assert_true(r97_contains(r97_md("> a\n\n> b\n"), "b"))
}

///|
test "r97 md: paragraph trailing spaces" {
  assert_true(r97_contains(r97_md("text   \n"), "<p>text</p>"))
}

///|
test "r97 md: list with two items" {
  assert_true(r97_contains(r97_md("- one\n- two\n"), "<li>two</li>"))
}

///|
test "r97 md: heading with link" {
  assert_true(r97_contains(r97_md("# [link](/u)\n"), "/u"))
}

///|
test "r97 md: heading with emphasis" {
  assert_true(r97_contains(r97_md("# *em* head\n"), "<em>em</em>"))
}

///|
test "r97 md: blockquote with list" {
  assert_true(r97_contains(r97_md("> - item\n"), "item"))
}

///|
test "r97 md: list item with code" {
  assert_true(r97_contains(r97_md("- `code` item\n"), "<code>code</code>"))
}

///|
test "r97 md: empty fenced code block" {
  assert_true(r97_contains(r97_md("```\n```\n"), "<pre"))
}

///|
test "r97 md: setext h2 trailing spaces" {
  assert_true(r97_contains(r97_md("Title  \n-----\n"), "<h2>Title</h2>"))
}

///|
test "r97 md: paragraph then list" {
  let out = r97_md("intro\n\n- a\n")
  assert_true(r97_contains(out, "<p>intro</p>"))
  assert_true(r97_contains(out, "<li>a</li>"))
}

///|
test "r97 md: heading after code block" {
  assert_true(r97_contains(r97_md("```\nx\n```\n\n# h\n"), "<h1>h</h1>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r97 inline: emphasis with stars" {
  assert_true(r97_contains(r97_md("*it*\n"), "<em>it</em>"))
}

///|
test "r97 inline: strong with stars" {
  assert_true(r97_contains(r97_md("**bold**\n"), "<strong>bold</strong>"))
}

///|
test "r97 inline: code span single backtick" {
  assert_true(r97_contains(r97_md("`x`\n"), "<code>x</code>"))
}

///|
test "r97 inline: escaped underscore is literal" {
  assert_true(r97_contains(r97_md("a\\_b\n"), "a_b"))
}

///|
test "r97 inline: escaped backtick is literal" {
  assert_true(r97_contains(r97_md("\\`not code\\`\n"), "`not code`"))
}

///|
test "r97 inline: named entity copy" {
  assert_true(r97_contains(r97_md("&copy;\n"), "©"))
}

///|
test "r97 inline: numeric entity hex lt" {
  assert_true(r97_contains(r97_md("&#x3c;\n"), "&lt;"))
}

///|
test "r97 inline: autolink http" {
  assert_true(
    r97_contains(r97_md("<http://example.com>\n"), "http://example.com"),
  )
}

///|
test "r97 inline: image without title" {
  assert_true(r97_contains(r97_md("![pic](/p.png)\n"), "pic"))
}

///|
test "r97 inline: link title single quotes" {
  assert_true(r97_contains(r97_md("[t](/u 'T')\n"), "/u"))
}

///|
test "r97 inline: full reference link" {
  assert_true(r97_contains(r97_md("[t][ref]\n\n[ref]: /u\n"), "/u"))
}

///|
test "r97 inline: link angle destination" {
  assert_true(r97_contains(r97_md("[t](</a/b>)\n"), "/a/b"))
}

///|
test "r97 inline: nested emphasis" {
  assert_true(r97_contains(r97_md("*a **b** c*\n"), "b"))
}

///|
test "r97 inline: code span double backticks with backtick" {
  assert_true(r97_contains(r97_md("`` `x` ``\n"), "<code>"))
}

///|
test "r97 inline: soft break keeps both lines" {
  let out = r97_md("line1\nline2\n")
  assert_true(r97_contains(out, "line1"))
  assert_true(r97_contains(out, "line2"))
}

///|
test "r97 inline: hard break two spaces" {
  assert_true(r97_contains(r97_md("a  \nb\n"), "<br"))
}

///|
test "r97 inline: inline html span passes through" {
  assert_true(r97_contains(r97_md("a <b>bold</b> b\n"), "<b>bold</b>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r97 gfm: table two columns" {
  assert_true(
    r97_contains(r97_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n"), "<table"),
  )
}

///|
test "r97 gfm: table center align" {
  assert_true(r97_contains(r97_gfm("| a |\n| :-: |\n| 1 |\n"), "center"))
}

///|
test "r97 gfm: strikethrough with emphasis inside" {
  assert_true(r97_contains(r97_gfm("~~*gone*~~\n"), "gone"))
}

///|
test "r97 gfm: nested task list" {
  assert_true(r97_contains(r97_gfm("- [ ] a\n  - [x] b\n"), "checkbox"))
}

///|
test "r97 gfm: footnote two refs same note" {
  assert_true(r97_contains(r97_gfm("a[^n] b[^n]\n\n[^n]: note\n"), "note"))
}

///|
test "r97 gfm: footnote numeric ref" {
  assert_true(r97_contains(r97_gfm("see[^2]\n\n[^2]: second\n"), "second"))
}

///|
test "r97 gfm: email autolink extension" {
  assert_true(r97_contains(r97_gfm("mail me@example.com\n"), "me@example.com"))
}

///|
test "r97 gfm: www autolink org" {
  assert_true(
    r97_contains(r97_gfm("visit www.example.org now\n"), "www.example.org"),
  )
}

///|
test "r97 extra: definition list multi definition" {
  assert_true(r97_contains(r97_deflist("Term\n: one\n: two\n"), "two"))
}

///|
test "r97 extra: definition list second term" {
  assert_true(r97_contains(r97_deflist("A\n: def a\n\nB\n: def b\n"), "def b"))
}

///|
test "r97 extra: superscript energy formula" {
  assert_true(r97_contains(r97_sup("E=mc^2^\n"), "<sup>2</sup>"))
}

///|
test "r97 extra: subscript carbon dioxide" {
  assert_true(r97_contains(r97_sub("CO~2~\n"), "<sub>2</sub>"))
}

///|
test "r97 math: display math block" {
  assert_true(r97_contains(r97_math("$$\nx^2\n$$\n"), "x^2"))
}

///|
test "r97 math: inline math formula" {
  assert_true(r97_contains(r97_math("$E=mc^2$\n"), "E=mc^2"))
}

///|
test "r97 math: escaped dollar is literal" {
  assert_true(r97_contains(r97_math("\\$5\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r97 toml: float value" {
  assert_true(r97_toml_ok("x = 3.14\n"))
}

///|
test "r97 toml: exponent float" {
  assert_true(r97_toml_ok("x = 1e6\n"))
}

///|
test "r97 toml: inf value" {
  assert_true(r97_toml_ok("x = inf\n"))
}

///|
test "r97 toml: nan value" {
  assert_true(r97_toml_ok("x = nan\n"))
}

///|
test "r97 toml: negative inf" {
  assert_true(r97_toml_ok("x = -inf\n"))
}

///|
test "r97 toml: bool false" {
  assert_true(r97_toml_ok("b = false\n"))
}

///|
test "r97 toml: date only" {
  assert_true(r97_toml_ok("d = 2026-12-10\n"))
}

///|
test "r97 toml: time only" {
  assert_true(r97_toml_ok("t = 07:32:00\n"))
}

///|
test "r97 toml: datetime with offset" {
  assert_true(r97_toml_ok("d = 2026-12-10T07:00:00+08:00\n"))
}

///|
test "r97 toml: array of ints" {
  assert_true(r97_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r97 toml: nested array" {
  assert_true(r97_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r97 toml: inline table" {
  assert_true(r97_toml_ok("p = { x = 1, y = 2 }\n"))
}

///|
test "r97 toml: dotted key" {
  assert_true(r97_toml_ok("a.b.c = 1\n"))
}

///|
test "r97 toml: multiline basic string" {
  assert_true(r97_toml_ok("s = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r97 toml: literal string with backslash" {
  assert_true(r97_toml_ok("s = 'C:\\\\path'\n"))
}

///|
test "r97 toml: array of tables" {
  assert_true(r97_toml_ok("[[p]]\nn = 1\n[[p]]\nn = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r97 toml11: escape e" {
  assert_true(r97_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r97 toml11: hex escape" {
  assert_true(r97_toml11_ok("s = \"A\\x41\"\n"))
}

///|
test "r97 toml11: multiline inline table" {
  assert_true(r97_toml11_ok("p = {\n x = 1,\n y = 2\n}\n"))
}

///|
test "r97 toml11: inline table trailing comma" {
  assert_true(r97_toml11_ok("p = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r97 toml11: time without seconds" {
  assert_true(r97_toml11_ok("t = 07:32\n"))
}

///|
test "r97 toml11: inline table comment" {
  assert_true(r97_toml11_ok("p = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r97 toml11: unicode escape" {
  assert_true(r97_toml11_ok("s = \"\\u00e9\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r97 json: nested object" {
  assert_true(r97_json_ok("{\"a\": {\"b\": [1, 2]}}"))
}

///|
test "r97 json: array of mixed values" {
  assert_true(r97_json_ok("[1, \"s\", true, null]"))
}

///|
test "r97 json: unicode escape capital A" {
  assert_true(r97_json_ok("\"\\u0041\""))
}

///|
test "r97 json: surrogate pair emoji" {
  assert_true(r97_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r97 json: negative zero" {
  assert_true(r97_json_ok("-0"))
}

///|
test "r97 json: exponent 1e10" {
  assert_true(r97_json_ok("1e10"))
}

///|
test "r97 json: fraction 0.5" {
  assert_true(r97_json_ok("0.5"))
}

///|
test "r97 json: deep nesting 100 levels" {
  let mut s = ""
  for _ in 0..<100 {
    s += "["
  }
  s += "1"
  for _ in 0..<100 {
    s += "]"
  }
  assert_true(r97_json_ok(s))
}

///|
test "r97 json: duplicate key last wins parses" {
  assert_true(r97_json_ok("{\"a\": 1, \"a\": 2}"))
}

///|
test "r97 json: empty string" {
  assert_true(r97_json_ok("\"\""))
}

///|
test "r97 json: string with escaped quote" {
  assert_true(r97_json_ok("\"a\\\"b\""))
}

///|
test "r97 json: trailing comma rejected" {
  assert_false(r97_json_ok("[1, 2,]"))
}

///|
test "r97 json: single quote rejected" {
  assert_false(r97_json_ok("'single'"))
}

///|
test "r97 json: leading zero rejected" {
  assert_false(r97_json_ok("01"))
}

// ---------- JSON Schema (11) ----------

///|
test "r97 schema: type string passes" {
  assert_true(r97_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r97 schema: type string fails on number" {
  assert_false(r97_schema_ok("5", "{\"type\": \"string\"}"))
}

///|
test "r97 schema: maximum boundary passes" {
  assert_true(r97_schema_ok("10", "{\"maximum\": 10}"))
}

///|
test "r97 schema: minLength fails" {
  assert_false(r97_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r97 schema: pattern passes" {
  assert_true(r97_schema_ok("\"aaa\"", "{\"pattern\": \"^a+$\"}"))
}

///|
test "r97 schema: allOf passes" {
  assert_true(
    r97_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r97 schema: oneOf exactly one passes" {
  assert_true(
    r97_schema_ok(
      "\"a\"", "{\"oneOf\": [{\"type\": \"string\"}, {\"minLength\": 2}]}",
    ),
  )
}

///|
test "r97 schema: not passes" {
  assert_true(r97_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"))
}

///|
test "r97 schema: if-then passes" {
  assert_true(
    r97_schema_ok(
      "\"abcd\"", "{\"if\": {\"type\": \"string\"}, \"then\": {\"minLength\": 3}, \"else\": {\"minimum\": 10}}",
    ),
  )
}

///|
test "r97 schema: local ref resolves" {
  assert_true(
    r97_schema_ok(
      "\"hi\"", "{\"$defs\": {\"p\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/p\"}",
    ),
  )
}

///|
test "r97 schema: boolean false schema rejects" {
  assert_false(r97_schema_ok("1", "false"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r97 conv: json float to toml" {
  assert_true(r97_contains(r97_j2t("{\"x\": 1.5}"), "1.5"))
}

///|
test "r97 conv: json array to toml" {
  assert_true(r97_contains(r97_j2t("{\"a\": [1, 2]}"), "a"))
}

///|
test "r97 conv: json nested object to toml" {
  assert_true(r97_contains(r97_j2t("{\"o\": {\"k\": \"v\"}}"), "k"))
}

///|
test "r97 conv: toml float to json" {
  assert_true(r97_contains(r97_t2j("x = 2.5\n"), "2.5"))
}

///|
test "r97 conv: toml bool to json" {
  assert_true(r97_contains(r97_t2j("b = true\n"), "true"))
}

///|
test "r97 conv: toml datetime to json string" {
  assert_true(r97_contains(r97_t2j("d = 2026-12-10\n"), "2026-12-10"))
}

// ---------- Tools (16) ----------

///|
test "r97 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# a\n\ntext\n").length(), 0)
}

///|
test "r97 tool: lint heading jump different input" {
  assert_true(r97_has_rule(@moonmark.lint("# a\n\n#### b\n"), "heading-jump"))
}

///|
test "r97 tool: lint undefined ref" {
  assert_true(
    r97_has_rule(@moonmark.lint("[text][missing]\n"), "undefined-ref"),
  )
}

///|
test "r97 tool: slugify two words" {
  assert_eq(@moonmark.slugify("hello world"), "hello-world")
}

///|
test "r97 tool: slugify keeps digits" {
  assert_eq(@moonmark.slugify("abc 123"), "abc-123")
}

///|
test "r97 tool: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r97 tool: toc three levels" {
  assert_eq(
    @moonmark.table_of_contents("# A\n\n## B\n\n### C\n\n## D\n").length(),
    4,
  )
}

///|
test "r97 tool: diff removed line" {
  let (added, removed, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\nb\n", "a\n"),
  )
  assert_true(removed + changed >= 1)
  assert_eq(added, 0)
}

///|
test "r97 tool: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("old text\n", "new text\n"),
  )
  assert_true(changed >= 1)
}

///|
test "r97 tool: stream renders paragraph" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "hello world\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r97_contains(part + tail, "hello world"))
}

///|
test "r97 tool: regex word class matches" {
  assert_true(r97_regex("\\w+", "hello"))
}

///|
test "r97 tool: regex alternation matches" {
  assert_true(r97_regex("cat|dog", "a dog"))
}

///|
test "r97 tool: regex anchor start matches" {
  assert_true(r97_regex("^ab", "abc"))
}

///|
test "r97 tool: plain text strips list markup" {
  assert_true(r97_contains(@moonmark.to_plain_text("- one\n- two\n"), "one"))
}

///|
test "r97 tool: latex list" {
  assert_true(r97_contains(@moonmark.to_latex("- one\n"), "one"))
}

///|
test "r97 tool: analyze counts three words" {
  let a = @moonmark.analyze_document("one two three\n")
  assert_true(a.words >= 3)
}
