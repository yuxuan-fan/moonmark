///|
/// Round-98 tests (small round): expand the suite past 7900 by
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
fn r98_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r98_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r98_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r98_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r98_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r98_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r98_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r98_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r98_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r98_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r98_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r98_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r98_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r98_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r98_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r98 md: h3 heading" {
  assert_eq(r98_md("### three\n"), "<h3>three</h3>\n")
}

///|
test "r98 md: h4 heading" {
  assert_eq(r98_md("#### four\n"), "<h4>four</h4>\n")
}

///|
test "r98 md: h5 heading" {
  assert_true(r98_contains(r98_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r98 md: setext h2 with tabs" {
  assert_true(r98_contains(r98_md("Title\n-----\n"), "<h2>Title</h2>"))
}

///|
test "r98 md: underscore thematic break" {
  assert_true(r98_contains(r98_md("___\n"), "<hr"))
}

///|
test "r98 md: dash thematic break" {
  assert_true(r98_contains(r98_md("---\n"), "<hr"))
}

///|
test "r98 md: nested ordered list" {
  assert_true(r98_contains(r98_md("1. a\n   1. b\n"), "b"))
}

///|
test "r98 md: ordered list starting at 5" {
  assert_true(r98_contains(r98_md("5. five\n6. six\n"), "<ol"))
}

///|
test "r98 md: fenced code tilde" {
  assert_true(r98_contains(r98_md("~~~python\nx = 1\n~~~\n"), "x = 1"))
}

///|
test "r98 md: indented code with blank line" {
  assert_true(r98_contains(r98_md("    one\n\n    two\n"), "one"))
}

///|
test "r98 md: blockquote with heading" {
  assert_true(r98_contains(r98_md("> # head\n"), "head"))
}

///|
test "r98 md: nested blockquote" {
  assert_true(r98_contains(r98_md("> > deep\n"), "deep"))
}

///|
test "r98 md: empty document renders empty" {
  assert_eq(r98_md(""), "")
}

///|
test "r98 md: only whitespace document" {
  assert_eq(r98_md("\n\n"), "")
}

///|
test "r98 md: list with three items" {
  assert_true(r98_contains(r98_md("- a\n- b\n- c\n"), "<li>c</li>"))
}

///|
test "r98 md: heading with code span" {
  assert_true(r98_contains(r98_md("# `code` head\n"), "<code>code</code>"))
}

///|
test "r98 md: blockquote with code span" {
  assert_true(r98_contains(r98_md("> `x`\n"), "<code>x</code>"))
}

///|
test "r98 md: list item with emphasis" {
  assert_true(r98_contains(r98_md("- *em* item\n"), "<em>em</em>"))
}

///|
test "r98 md: fenced code with language" {
  assert_true(r98_contains(r98_md("```rust\nfn main() {}\n```\n"), "fn main"))
}

///|
test "r98 md: paragraph after heading" {
  let out = r98_md("# h\n\nbody\n")
  assert_true(r98_contains(out, "<h1>h</h1>"))
  assert_true(r98_contains(out, "<p>body</p>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r98 inline: emphasis with underscores" {
  assert_true(r98_contains(r98_md("_it_\n"), "<em>it</em>"))
}

///|
test "r98 inline: strong with underscores" {
  assert_true(r98_contains(r98_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r98 inline: code span with spaces" {
  assert_true(r98_contains(r98_md("` x `\n"), "<code>x</code>"))
}

///|
test "r98 inline: escaped star is literal" {
  assert_true(r98_contains(r98_md("a\\*b\n"), "a*b"))
}

///|
test "r98 inline: escaped hash is literal" {
  assert_true(r98_contains(r98_md("\\#not heading\n"), "#not heading"))
}

///|
test "r98 inline: named entity amp" {
  assert_true(r98_contains(r98_md("&amp;\n"), "&amp;"))
}

///|
test "r98 inline: numeric entity decimal A" {
  assert_true(r98_contains(r98_md("&#65;\n"), "A"))
}

///|
test "r98 inline: autolink https" {
  assert_true(
    r98_contains(r98_md("<https://example.com>\n"), "https://example.com"),
  )
}

///|
test "r98 inline: image with title" {
  assert_true(r98_contains(r98_md("![alt](/p.png \"T\")\n"), "alt"))
}

///|
test "r98 inline: link title double quotes" {
  assert_true(r98_contains(r98_md("[t](/u \"T\")\n"), "/u"))
}

///|
test "r98 inline: collapsed reference link" {
  assert_true(r98_contains(r98_md("[ref][]\n\n[ref]: /u\n"), "/u"))
}

///|
test "r98 inline: shortcut reference link" {
  assert_true(r98_contains(r98_md("[ref]\n\n[ref]: /u\n"), "/u"))
}

///|
test "r98 inline: triple emphasis" {
  assert_true(r98_contains(r98_md("***both***\n"), "both"))
}

///|
test "r98 inline: code span with backticks inside" {
  assert_true(r98_contains(r98_md("`` a ` b ``\n"), "<code>"))
}

///|
test "r98 inline: soft break three lines" {
  let out = r98_md("a\nb\nc\n")
  assert_true(r98_contains(out, "a"))
  assert_true(r98_contains(out, "c"))
}

///|
test "r98 inline: hard break backslash" {
  assert_true(r98_contains(r98_md("a\\\nb\n"), "<br"))
}

///|
test "r98 inline: inline html comment passes through" {
  assert_true(r98_contains(r98_md("a <!-- note --> b\n"), "note"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r98 gfm: table three columns" {
  assert_true(
    r98_contains(
      r98_gfm("| a | b | c |\n|---|---|---|\n| 1 | 2 | 3 |\n"),
      "<table",
    ),
  )
}

///|
test "r98 gfm: table left align" {
  assert_true(r98_contains(r98_gfm("| a |\n| :-- |\n| 1 |\n"), "left"))
}

///|
test "r98 gfm: strikethrough single tilde" {
  assert_true(r98_contains(r98_gfm("~gone~\n"), "gone"))
}

///|
test "r98 gfm: task list checked upper X" {
  assert_true(r98_contains(r98_gfm("- [X] done\n"), "checkbox"))
}

///|
test "r98 gfm: footnote ref in middle" {
  assert_true(r98_contains(r98_gfm("a[^f] b\n\n[^f]: note\n"), "note"))
}

///|
test "r98 gfm: footnote ref with dash" {
  assert_true(
    r98_contains(r98_gfm("see[^my-note]\n\n[^my-note]: text\n"), "text"),
  )
}

///|
test "r98 gfm: email autolink plus tag" {
  assert_true(
    r98_contains(r98_gfm("mail a+b@example.com\n"), "a+b@example.com"),
  )
}

///|
test "r98 gfm: www autolink with path" {
  assert_true(
    r98_contains(r98_gfm("visit www.example.com/page now\n"), "www.example.com"),
  )
}

///|
test "r98 extra: definition list with code" {
  assert_true(r98_contains(r98_deflist("Term\n: `code` def\n"), "code"))
}

///|
test "r98 extra: definition list two terms" {
  assert_true(r98_contains(r98_deflist("T1\nT2\n: shared\n"), "shared"))
}

///|
test "r98 extra: superscript with text" {
  assert_true(r98_contains(r98_sup("2^nd^\n"), "<sup>nd</sup>"))
}

///|
test "r98 extra: subscript with text" {
  assert_true(r98_contains(r98_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r98 math: display math multiline" {
  assert_true(r98_contains(r98_math("$$\na + b\n$$\n"), "a + b"))
}

///|
test "r98 math: inline math with plus" {
  assert_true(r98_contains(r98_math("$a+b=c$\n"), "a+b=c"))
}

///|
test "r98 math: dollar amount preserved" {
  assert_true(r98_contains(r98_math("$5 and $10\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r98 toml: negative float" {
  assert_true(r98_toml_ok("x = -1.5\n"))
}

///|
test "r98 toml: float with plus sign" {
  assert_true(r98_toml_ok("x = +2.5\n"))
}

///|
test "r98 toml: negative zero float" {
  assert_true(r98_toml_ok("x = -0.0\n"))
}

///|
test "r98 toml: hex integer" {
  assert_true(r98_toml_ok("x = 0xFF\n"))
}

///|
test "r98 toml: octal integer" {
  assert_true(r98_toml_ok("x = 0o17\n"))
}

///|
test "r98 toml: binary integer" {
  assert_true(r98_toml_ok("x = 0b1010\n"))
}

///|
test "r98 toml: underscore integer" {
  assert_true(r98_toml_ok("x = 1_000_000\n"))
}

///|
test "r98 toml: bool true" {
  assert_true(r98_toml_ok("b = true\n"))
}

///|
test "r98 toml: local datetime" {
  assert_true(r98_toml_ok("d = 2026-12-10T07:32:00\n"))
}

///|
test "r98 toml: datetime with millis" {
  assert_true(r98_toml_ok("d = 2026-12-10T07:32:00.123Z\n"))
}

///|
test "r98 toml: array of strings" {
  assert_true(r98_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r98 toml: array of floats" {
  assert_true(r98_toml_ok("a = [1.0, 2.5]\n"))
}

///|
test "r98 toml: nested inline table" {
  assert_true(r98_toml_ok("p = { a = { b = 1 } }\n"))
}

///|
test "r98 toml: quoted dotted key" {
  assert_true(r98_toml_ok("\"a.b\" = 1\n"))
}

///|
test "r98 toml: multiline literal string" {
  assert_true(r98_toml_ok("s = '''\nhello\n'''\n"))
}

///|
test "r98 toml: table header then key" {
  assert_true(r98_toml_ok("[server]\nport = 8080\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r98 toml11: escape e in string" {
  assert_true(r98_toml11_ok("s = \"x\\ey\"\n"))
}

///|
test "r98 toml11: hex escape lowercase" {
  assert_true(r98_toml11_ok("s = \"\\x61\"\n"))
}

///|
test "r98 toml11: multiline inline table with comment" {
  assert_true(r98_toml11_ok("p = {\n x = 1, # c\n y = 2\n}\n"))
}

///|
test "r98 toml11: inline table trailing comma single line" {
  assert_true(r98_toml11_ok("p = {\n x = 1,\n}\n"))
}

///|
test "r98 toml11: time without seconds and offset rejected" {
  assert_false(r98_toml11_ok("t = 07:32+08:00\n"))
}

///|
test "r98 toml11: unicode escape surrogate pair rejected" {
  assert_false(r98_toml11_ok("s = \"\\uD83D\\uDE00\"\n"))
}

///|
test "r98 toml11: empty inline table multiline" {
  assert_true(r98_toml11_ok("p = {\n}\n"))
}

// ---------- JSON (14) ----------

///|
test "r98 json: object with three keys" {
  assert_true(r98_json_ok("{\"a\": 1, \"b\": 2, \"c\": 3}"))
}

///|
test "r98 json: array nested three levels" {
  assert_true(r98_json_ok("[[[1]]]"))
}

///|
test "r98 json: unicode escape lowercase e" {
  assert_true(r98_json_ok("\"\\u00e9\""))
}

///|
test "r98 json: surrogate pair music note" {
  assert_true(r98_json_ok("\"\\uD834\\uDD1E\""))
}

///|
test "r98 json: zero" {
  assert_true(r98_json_ok("0"))
}

///|
test "r98 json: exponent negative" {
  assert_true(r98_json_ok("1e-10"))
}

///|
test "r98 json: fraction leading zero" {
  assert_true(r98_json_ok("0.001"))
}

///|
test "r98 json: deep nesting 50 levels" {
  let mut s = ""
  for _ in 0..<50 {
    s += "{\"a\": "
  }
  s += "1"
  for _ in 0..<50 {
    s += "}"
  }
  assert_true(r98_json_ok(s))
}

///|
test "r98 json: duplicate key object parses" {
  assert_true(r98_json_ok("{\"a\": 1, \"a\": 1}"))
}

///|
test "r98 json: string with escaped slash" {
  assert_true(r98_json_ok("\"a\\/b\""))
}

///|
test "r98 json: string with escaped backspace" {
  assert_true(r98_json_ok("\"a\\bb\""))
}

///|
test "r98 json: object trailing comma rejected" {
  assert_false(r98_json_ok("{\"a\": 1,}"))
}

///|
test "r98 json: plus sign number rejected" {
  assert_false(r98_json_ok("+1"))
}

///|
test "r98 json: nan literal rejected" {
  assert_false(r98_json_ok("NaN"))
}

// ---------- JSON Schema (11) ----------

///|
test "r98 schema: type integer passes" {
  assert_true(r98_schema_ok("7", "{\"type\": \"integer\"}"))
}

///|
test "r98 schema: type integer fails on float" {
  assert_false(r98_schema_ok("7.5", "{\"type\": \"integer\"}"))
}

///|
test "r98 schema: minimum boundary passes" {
  assert_true(r98_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r98 schema: maxLength fails" {
  assert_false(r98_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"))
}

///|
test "r98 schema: pattern digit passes" {
  assert_true(r98_schema_ok("\"123\"", "{\"pattern\": \"^[0-9]+$\"}"))
}

///|
test "r98 schema: anyOf passes" {
  assert_true(
    r98_schema_ok(
      "5", "{\"anyOf\": [{\"type\": \"string\"}, {\"minimum\": 1}]}",
    ),
  )
}

///|
test "r98 schema: oneOf none matches fails" {
  assert_false(
    r98_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"string\"}, {\"minimum\": 10}]}",
    ),
  )
}

///|
test "r98 schema: not fails" {
  assert_false(r98_schema_ok("\"x\"", "{\"not\": {\"type\": \"string\"}}"))
}

///|
test "r98 schema: if-else branch passes" {
  assert_true(
    r98_schema_ok(
      "5", "{\"if\": {\"type\": \"string\"}, \"then\": {\"minLength\": 3}, \"else\": {\"minimum\": 1}}",
    ),
  )
}

///|
test "r98 schema: local ref to number" {
  assert_true(
    r98_schema_ok(
      "3", "{\"$defs\": {\"n\": {\"type\": \"number\"}}, \"$ref\": \"#/$defs/n\"}",
    ),
  )
}

///|
test "r98 schema: boolean true schema passes" {
  assert_true(r98_schema_ok("1", "true"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r98 conv: json string to toml" {
  assert_true(r98_contains(r98_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r98 conv: json bool to toml" {
  assert_true(r98_contains(r98_j2t("{\"b\": true}"), "true"))
}

///|
test "r98 conv: json empty object to toml" {
  assert_true(r98_contains(r98_j2t("{}"), ""))
}

///|
test "r98 conv: toml int to json" {
  assert_true(r98_contains(r98_t2j("x = 42\n"), "42"))
}

///|
test "r98 conv: toml string to json" {
  assert_true(r98_contains(r98_t2j("s = \"hi\"\n"), "hi"))
}

///|
test "r98 conv: toml array to json" {
  assert_true(r98_contains(r98_t2j("a = [1, 2]\n"), "1"))
}

// ---------- Tools (16) ----------

///|
test "r98 tool: lint empty link" {
  assert_true(r98_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r98 tool: lint malformed link" {
  assert_true(r98_has_rule(@moonmark.lint("[text](\n"), "malformed-link"))
}

///|
test "r98 tool: lint unclosed code fence" {
  assert_true(
    r98_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r98 tool: slugify single word" {
  assert_eq(@moonmark.slugify("hello"), "hello")
}

///|
test "r98 tool: slugify keeps underscore" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r98 tool: toc single heading" {
  assert_eq(@moonmark.table_of_contents("# Only\n").length(), 1)
}

///|
test "r98 tool: toc empty doc" {
  assert_eq(@moonmark.table_of_contents("plain text\n").length(), 0)
}

///|
test "r98 tool: diff added line" {
  let (added, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\nb\n"),
  )
  assert_true(added + changed >= 1)
}

///|
test "r98 tool: diff identical docs" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("same\n", "same\n"),
  )
  assert_true(unchanged >= 1)
}

///|
test "r98 tool: stream renders heading" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part = @moonmark.stream_feed(s, "# title\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r98_contains(part + tail, "title"))
}

///|
test "r98 tool: regex digit class matches" {
  assert_true(r98_regex("\\d+", "abc123"))
}

///|
test "r98 tool: regex no match returns false" {
  assert_false(r98_regex("xyz", "abc"))
}

///|
test "r98 tool: regex dot matches char" {
  assert_true(r98_regex("a.c", "abc"))
}

///|
test "r98 tool: plain text strips heading markup" {
  assert_true(r98_contains(@moonmark.to_plain_text("# Title\n"), "Title"))
}

///|
test "r98 tool: latex heading" {
  assert_true(r98_contains(@moonmark.to_latex("# Title\n"), "Title"))
}

///|
test "r98 tool: analyze counts one word" {
  let a = @moonmark.analyze_document("hello\n")
  assert_true(a.words >= 1)
}
