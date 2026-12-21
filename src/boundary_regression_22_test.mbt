/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn boundary_regression_22_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_22_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_22_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_22_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_22_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_22_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_22_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_22_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_22_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_22_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_22_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_22_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_22_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_22_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_22_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_22_has_rule(
  issues : Array[@moonmark.LintIssue],
  rule : String,
) -> Bool {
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
test "boundary_regression_22 md: atx h1" {
  assert_eq(boundary_regression_22_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "boundary_regression_22 md: atx h3" {
  assert_eq(boundary_regression_22_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "boundary_regression_22 md: atx h6" {
  assert_eq(boundary_regression_22_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "boundary_regression_22 md: setext h1 named" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("My Title\n=====\n"),
      "<h1>My Title</h1>",
    ),
  )
}

///|
test "boundary_regression_22 md: thematic break underscores" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("___\n"),
      "<hr />",
    ),
  )
}

///|
test "boundary_regression_22 md: thematic break asterisks" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("***\n"),
      "<hr />",
    ),
  )
}

///|
test "boundary_regression_22 md: fenced code rust info" {
  let out = boundary_regression_22_md("```rust\nfn main() {}\n```\n")
  assert_true(
    boundary_regression_22_contains(out, "rust") &&
    boundary_regression_22_contains(out, "fn main"),
  )
}

///|
test "boundary_regression_22 md: indented code single line" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("    solo\n"),
      "solo",
    ),
  )
}

///|
test "boundary_regression_22 md: blockquote two levels" {
  let out = boundary_regression_22_md("> a\n> > b\n")
  assert_true(
    boundary_regression_22_contains(out, "a") &&
    boundary_regression_22_contains(out, "b"),
  )
}

///|
test "boundary_regression_22 md: blockquote with heading" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("> ## Head\n"),
      "<h2>Head</h2>",
    ),
  )
}

///|
test "boundary_regression_22 md: unordered list dash" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("- one\n- two\n"),
      "<li>one</li>",
    ),
  )
}

///|
test "boundary_regression_22 md: unordered list plus" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("+ one\n+ two\n"),
      "<li>one</li>",
    ),
  )
}

///|
test "boundary_regression_22 md: ordered list start zero" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("0. zero\n1. one\n"),
      "zero",
    ),
  )
}

///|
test "boundary_regression_22 md: nested ordered list" {
  let out = boundary_regression_22_md("1. a\n   1. b\n")
  assert_true(
    boundary_regression_22_contains(out, "a") &&
    boundary_regression_22_contains(out, "b"),
  )
}

///|
test "boundary_regression_22 md: html block table" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("<table>\n<tr><td>x</td></tr>\n</table>\n"),
      "x",
    ),
  )
}

///|
test "boundary_regression_22 md: html block pre" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("<pre>\nraw\n</pre>\n"),
      "raw",
    ),
  )
}

///|
test "boundary_regression_22 md: paragraph with code span" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("hello `code` here\n"),
      "<code>code</code>",
    ),
  )
}

///|
test "boundary_regression_22 md: three paragraphs" {
  let out = boundary_regression_22_md("one\n\ntwo\n\nthree\n")
  assert_true(
    boundary_regression_22_contains(out, "<p>one</p>") &&
    boundary_regression_22_contains(out, "<p>two</p>") &&
    boundary_regression_22_contains(out, "<p>three</p>"),
  )
}

///|
test "boundary_regression_22 md: list item with emphasis" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("- *em* item\n"),
      "<em>em</em>",
    ),
  )
}

///|
test "boundary_regression_22 md: plain paragraph exact" {
  assert_eq(boundary_regression_22_md("only text\n"), "<p>only text</p>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_22 inline: strong underscore" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("__bold__\n"),
      "<strong>bold</strong>",
    ),
  )
}

///|
test "boundary_regression_22 inline: emphasis underscore" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("_em_\n"),
      "<em>em</em>",
    ),
  )
}

///|
test "boundary_regression_22 inline: code span double backtick" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("``code``\n"),
      "<code>code</code>",
    ),
  )
}

///|
test "boundary_regression_22 inline: link title with spaces" {
  let out = boundary_regression_22_md("[a](/u \"T T\")\n")
  assert_true(
    boundary_regression_22_contains(out, "href=\"/u\"") &&
    boundary_regression_22_contains(out, "T T"),
  )
}

///|
test "boundary_regression_22 inline: image with title" {
  let out = boundary_regression_22_md("![alt](img.png \"Pic\")\n")
  assert_true(
    boundary_regression_22_contains(out, "alt=\"alt\"") &&
    boundary_regression_22_contains(out, "Pic"),
  )
}

///|
test "boundary_regression_22 inline: full reference link" {
  let out = boundary_regression_22_md("[text][ref]\n\n[ref]: /u\n")
  assert_true(
    boundary_regression_22_contains(out, "href=\"/u\"") &&
    boundary_regression_22_contains(out, "text"),
  )
}

///|
test "boundary_regression_22 inline: reference label case insensitive" {
  let out = boundary_regression_22_md("[TEXT][Ref]\n\n[ref]: /u\n")
  assert_true(boundary_regression_22_contains(out, "href=\"/u\""))
}

///|
test "boundary_regression_22 inline: autolink angle url" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("<https://example.com>\n"),
      "https://example.com",
    ),
  )
}

///|
test "boundary_regression_22 inline: escaped underscore literal" {
  assert_true(
    boundary_regression_22_contains(boundary_regression_22_md("a\\_b\n"), "a_b"),
  )
}

///|
test "boundary_regression_22 inline: escaped backslash literal" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("a\\\\b\n"),
      "a\\b",
    ),
  )
}

///|
test "boundary_regression_22 inline: entity copy" {
  assert_true(
    boundary_regression_22_contains(boundary_regression_22_md("&copy;\n"), "©"),
  )
}

///|
test "boundary_regression_22 inline: numeric entity hex" {
  assert_true(
    boundary_regression_22_contains(boundary_regression_22_md("&#x41;\n"), "A"),
  )
}

///|
test "boundary_regression_22 inline: hard break backslash" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("a\\\nb\n"),
      "<br />",
    ),
  )
}

///|
test "boundary_regression_22 inline: soft break newline kept" {
  assert_true(
    boundary_regression_22_contains(boundary_regression_22_md("a\nb\n"), "a\nb"),
  )
}

///|
test "boundary_regression_22 inline: strong inside link text" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("[**b**](/u)\n"),
      "<strong>b</strong>",
    ),
  )
}

///|
test "boundary_regression_22 inline: code span with spaces" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("`a b`\n"),
      "<code>a b</code>",
    ),
  )
}

///|
test "boundary_regression_22 inline: image empty alt" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_md("![](/i.png)\n"),
      "/i.png",
    ),
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_22 gfm: table basic" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("| a |\n| --- |\n| b |\n"),
      "<table>",
    ),
  )
}

///|
test "boundary_regression_22 gfm: table center align" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("| a |\n|:---:|\n| b |\n"),
      "center",
    ),
  )
}

///|
test "boundary_regression_22 gfm: strikethrough" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("~~gone~~\n"),
      "<del>gone</del>",
    ),
  )
}

///|
test "boundary_regression_22 gfm: task list unchecked" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("- [ ] todo\n"),
      "checkbox",
    ),
  )
}

///|
test "boundary_regression_22 gfm: task list checked" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("- [x] done\n"),
      "checked",
    ),
  )
}

///|
test "boundary_regression_22 gfm: autolink www" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("www.example.com\n"),
      "www.example.com",
    ),
  )
}

///|
test "boundary_regression_22 gfm: autolink email" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("bob@example.com\n"),
      "bob@example.com",
    ),
  )
}

///|
test "boundary_regression_22 gfm: footnote renders note" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("[^n]\n\n[^n]: note\n"),
      "note",
    ),
  )
}

///|
test "boundary_regression_22 math: inline formula" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_math("$x^2$\n"),
      "x^2",
    ),
  )
}

///|
test "boundary_regression_22 math: display formula" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_math("$$y = 1$$\n"),
      "y = 1",
    ),
  )
}

///|
test "boundary_regression_22 extra: superscript" {
  assert_true(
    boundary_regression_22_contains(boundary_regression_22_sup("x^2^\n"), "sup"),
  )
}

///|
test "boundary_regression_22 extra: subscript" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_sub("H~2~O\n"),
      "sub",
    ),
  )
}

///|
test "boundary_regression_22 extra: definition list" {
  let out = boundary_regression_22_deflist("Term\n: Def\n")
  assert_true(
    boundary_regression_22_contains(out, "Def") &&
    boundary_regression_22_contains(out, "<dl>"),
  )
}

///|
test "boundary_regression_22 gfm: strikethrough with emphasis" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("~~*gone*~~\n"),
      "<del>",
    ),
  )
}

///|
test "boundary_regression_22 gfm: table escaped pipe" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_gfm("| a \\| b |\n| --- |\n| c |\n"),
      "a | b",
    ),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_22 toml: negative integer" {
  assert_true(boundary_regression_22_toml_ok("n = -5\n"))
}

///|
test "boundary_regression_22 toml: plus integer" {
  assert_true(boundary_regression_22_toml_ok("n = +5\n"))
}

///|
test "boundary_regression_22 toml: float exponent" {
  assert_true(boundary_regression_22_toml_ok("f = 1e6\n"))
}

///|
test "boundary_regression_22 toml: float negative exponent" {
  assert_true(boundary_regression_22_toml_ok("f = 1.5e-3\n"))
}

///|
test "boundary_regression_22 toml: boolean false" {
  assert_true(boundary_regression_22_toml_ok("ok = false\n"))
}

///|
test "boundary_regression_22 toml: literal string backslash" {
  assert_true(boundary_regression_22_toml_ok("p = 'C:\\path'\n"))
}

///|
test "boundary_regression_22 toml: multiline basic string" {
  assert_true(boundary_regression_22_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "boundary_regression_22 toml: array of strings" {
  assert_true(boundary_regression_22_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "boundary_regression_22 toml: nested table" {
  assert_true(boundary_regression_22_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "boundary_regression_22 toml: dotted key" {
  assert_true(boundary_regression_22_toml_ok("a.b = 1\n"))
}

///|
test "boundary_regression_22 toml: date only" {
  assert_true(boundary_regression_22_toml_ok("d = 1979-05-27\n"))
}

///|
test "boundary_regression_22 toml: time only" {
  assert_true(boundary_regression_22_toml_ok("t = 07:32:00\n"))
}

///|
test "boundary_regression_22 toml: datetime with Z" {
  assert_true(boundary_regression_22_toml_ok("dt = 1979-05-27T07:32:00Z\n"))
}

///|
test "boundary_regression_22 toml: duplicate key rejected" {
  assert_true(!boundary_regression_22_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_22 toml: key with digits" {
  assert_true(boundary_regression_22_toml_ok("key1 = 1\n"))
}

///|
test "boundary_regression_22 toml: nested inline table" {
  assert_true(boundary_regression_22_toml_ok("a = {b = {c = 1}}\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_22 toml11: escape e" {
  assert_true(boundary_regression_22_toml11_ok("s = \"\\e\"\n"))
}

///|
test "boundary_regression_22 toml11: escape x hex" {
  assert_true(boundary_regression_22_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "boundary_regression_22 toml11: multiline inline table newline" {
  assert_true(boundary_regression_22_toml11_ok("a = {\nb = 1,\nc = 2\n}\n"))
}

///|
test "boundary_regression_22 toml11: multiline inline table trailing comma" {
  assert_true(boundary_regression_22_toml11_ok("a = {\nb = 1,\n}\n"))
}

///|
test "boundary_regression_22 toml11: time without seconds" {
  assert_true(boundary_regression_22_toml11_ok("t = 07:32\n"))
}

///|
test "boundary_regression_22 toml11: inline table comment" {
  assert_true(boundary_regression_22_toml11_ok("a = {b = 1, # note\n c = 2}\n"))
}

///|
test "boundary_regression_22 toml11: escape x one digit rejected" {
  assert_true(!boundary_regression_22_toml11_ok("s = \"\\x4\"\n"))
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_22 json: zero" {
  assert_true(boundary_regression_22_json_ok("0"))
}

///|
test "boundary_regression_22 json: negative exponent number" {
  assert_true(boundary_regression_22_json_ok("-1.5e10"))
}

///|
test "boundary_regression_22 json: unicode escape A" {
  assert_true(boundary_regression_22_json_ok("\"\\u0041\""))
}

///|
test "boundary_regression_22 json: surrogate pair emoji" {
  assert_true(boundary_regression_22_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "boundary_regression_22 json: object null value" {
  assert_true(boundary_regression_22_json_ok("{\"a\": null}"))
}

///|
test "boundary_regression_22 json: deeply nested arrays" {
  assert_true(boundary_regression_22_json_ok("[[[[1]]]]"))
}

///|
test "boundary_regression_22 json: serialize integer" {
  assert_eq(boundary_regression_22_json_ser("123"), "123")
}

///|
test "boundary_regression_22 json: serialize string" {
  assert_eq(boundary_regression_22_json_ser("\"hi\""), "\"hi\"")
}

///|
test "boundary_regression_22 json: serialize false" {
  assert_eq(boundary_regression_22_json_ser("false"), "false")
}

///|
test "boundary_regression_22 json: serialize nested array" {
  assert_eq(boundary_regression_22_json_ser("[1, [2, 3]]"), "[1,[2,3]]")
}

///|
test "boundary_regression_22 json: overflow exponent parses" {
  assert_true(boundary_regression_22_json_ok("1e400"))
}

///|
test "boundary_regression_22 json: truncated true rejected" {
  assert_true(!boundary_regression_22_json_ok("tru"))
}

///|
test "boundary_regression_22 json: trailing comma rejected" {
  assert_true(!boundary_regression_22_json_ok("{\"a\": 1,}"))
}

///|
test "boundary_regression_22 json: deep nesting 500 passes" {
  let mut s = ""
  for _i in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _i in 0..<500 {
    s = s + "]"
  }
  assert_true(boundary_regression_22_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_22 schema: type string ok" {
  assert_true(
    boundary_regression_22_schema_ok("\"s\"", "{\"type\": \"string\"}"),
  )
}

///|
test "boundary_regression_22 schema: type boolean ok" {
  assert_true(
    boundary_regression_22_schema_ok("true", "{\"type\": \"boolean\"}"),
  )
}

///|
test "boundary_regression_22 schema: minimum fail" {
  assert_true(!boundary_regression_22_schema_ok("0", "{\"minimum\": 1}"))
}

///|
test "boundary_regression_22 schema: maximum ok" {
  assert_true(boundary_regression_22_schema_ok("5", "{\"maximum\": 10}"))
}

///|
test "boundary_regression_22 schema: minLength ok" {
  assert_true(boundary_regression_22_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "boundary_regression_22 schema: maxLength fail" {
  assert_true(
    !boundary_regression_22_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"),
  )
}

///|
test "boundary_regression_22 schema: required fail" {
  assert_true(
    !boundary_regression_22_schema_ok("{}", "{\"required\": [\"a\"]}"),
  )
}

///|
test "boundary_regression_22 schema: enum fail" {
  assert_true(!boundary_regression_22_schema_ok("3", "{\"enum\": [1, 2]}"))
}

///|
test "boundary_regression_22 schema: const ok" {
  assert_true(boundary_regression_22_schema_ok("\"x\"", "{\"const\": \"x\"}"))
}

///|
test "boundary_regression_22 schema: oneOf neither" {
  assert_true(
    !boundary_regression_22_schema_ok(
      "true", "{\"oneOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
}

///|
test "boundary_regression_22 schema: local ref ok" {
  assert_true(
    boundary_regression_22_schema_ok(
      "\"s\"", "{\"$defs\": {\"x\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/x\"}",
    ),
  )
}

// ---------- Conversion (6) ----------

///|
test "boundary_regression_22 conv: json int to toml" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_j2t("{\"n\": 7}"),
      "n = 7",
    ),
  )
}

///|
test "boundary_regression_22 conv: json nested object to toml" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_j2t("{\"a\": {\"b\": 1}}"),
      "b = 1",
    ),
  )
}

///|
test "boundary_regression_22 conv: json null to toml errors" {
  assert_eq(boundary_regression_22_j2t("{\"a\": null}"), "ERR")
}

///|
test "boundary_regression_22 conv: toml int to json" {
  assert_true(
    boundary_regression_22_contains(boundary_regression_22_t2j("n = 7\n"), "7"),
  )
}

///|
test "boundary_regression_22 conv: toml array to json" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_t2j("a = [1, 2]\n"),
      "[1,2]",
    ),
  )
}

///|
test "boundary_regression_22 conv: toml date to json string" {
  assert_true(
    boundary_regression_22_contains(
      boundary_regression_22_t2j("d = 1979-05-27\n"),
      "1979-05-27",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_22 tools: lint malformed link" {
  assert_true(
    boundary_regression_22_has_rule(@moonmark.lint("[a](\n"), "malformed-link"),
  )
}

///|
test "boundary_regression_22 tools: lint undefined footnote" {
  assert_true(
    boundary_regression_22_has_rule(
      @moonmark.lint("[^x]\n"),
      "undefined-footnote",
    ),
  )
}

///|
test "boundary_regression_22 tools: lint table columns" {
  assert_true(
    boundary_regression_22_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| c |\n"),
      "table-columns",
    ),
  )
  assert_true(
    !boundary_regression_22_has_rule(
      @moonmark.lint("| a | b |\n| --- |\n| c |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_22 tools: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "boundary_regression_22 tools: toc two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "boundary_regression_22 tools: toc second level" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc[1].level, 2)
}

///|
test "boundary_regression_22 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_22 tools: slugify keeps double hyphen" {
  assert_eq(@moonmark.slugify("a--b"), "a--b")
}

///|
test "boundary_regression_22 tools: analyze three words" {
  assert_eq(@moonmark.analyze_document("one two three\n").words, 3)
}

///|
test "boundary_regression_22 tools: analyze two headings" {
  assert_eq(@moonmark.analyze_document("# A\n\n## B\n").headings, 2)
}

///|
test "boundary_regression_22 tools: diff same doc unchanged" {
  let (_a, _r, u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(u == 1)
}

///|
test "boundary_regression_22 tools: to plain text" {
  assert_true(
    boundary_regression_22_contains(
      @moonmark.to_plain_text("hello *world*\n"),
      "world",
    ),
  )
}

///|
test "boundary_regression_22 tools: to latex" {
  assert_true(
    boundary_regression_22_contains(@moonmark.to_latex("**bold**\n"), "bold"),
  )
}

///|
test "boundary_regression_22 tools: regex alternation" {
  assert_true(boundary_regression_22_regex("cat|dog", "dog"))
}

///|
test "boundary_regression_22 tools: regex plus anchor" {
  assert_true(boundary_regression_22_regex("^a+$", "aaa"))
}

///|
test "boundary_regression_22 tools: render slides two" {
  assert_eq(
    @moonmark.render_slides(
      "# A\n\n---\n\n# B\n",
      @moonmark.commonmark_options(),
    ).length(),
    2,
  )
}
