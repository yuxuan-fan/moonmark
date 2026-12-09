/// Round-115 tests (small round): expand the suite past 10000 by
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
fn r115_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r115_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r115_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r115_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r115_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r115_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r115_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r115_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r115_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r115_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r115_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r115_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r115_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r115_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r115_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r115_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r115 md: atx h1" {
  assert_eq(r115_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r115 md: atx h3" {
  assert_eq(r115_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r115 md: atx h6" {
  assert_eq(r115_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r115 md: setext h1 named" {
  assert_true(r115_contains(r115_md("My Title\n=====\n"), "<h1>My Title</h1>"))
}

///|
test "r115 md: thematic break underscores" {
  assert_true(r115_contains(r115_md("___\n"), "<hr />"))
}

///|
test "r115 md: thematic break asterisks" {
  assert_true(r115_contains(r115_md("***\n"), "<hr />"))
}

///|
test "r115 md: fenced code rust info" {
  let out = r115_md("```rust\nfn main() {}\n```\n")
  assert_true(r115_contains(out, "rust") && r115_contains(out, "fn main"))
}

///|
test "r115 md: indented code single line" {
  assert_true(r115_contains(r115_md("    solo\n"), "solo"))
}

///|
test "r115 md: blockquote two levels" {
  let out = r115_md("> a\n> > b\n")
  assert_true(r115_contains(out, "a") && r115_contains(out, "b"))
}

///|
test "r115 md: blockquote with heading" {
  assert_true(r115_contains(r115_md("> ## Head\n"), "<h2>Head</h2>"))
}

///|
test "r115 md: unordered list dash" {
  assert_true(r115_contains(r115_md("- one\n- two\n"), "<li>one</li>"))
}

///|
test "r115 md: unordered list plus" {
  assert_true(r115_contains(r115_md("+ one\n+ two\n"), "<li>one</li>"))
}

///|
test "r115 md: ordered list start zero" {
  assert_true(r115_contains(r115_md("0. zero\n1. one\n"), "zero"))
}

///|
test "r115 md: nested ordered list" {
  let out = r115_md("1. a\n   1. b\n")
  assert_true(r115_contains(out, "a") && r115_contains(out, "b"))
}

///|
test "r115 md: html block table" {
  assert_true(
    r115_contains(r115_md("<table>\n<tr><td>x</td></tr>\n</table>\n"), "x"),
  )
}

///|
test "r115 md: html block pre" {
  assert_true(r115_contains(r115_md("<pre>\nraw\n</pre>\n"), "raw"))
}

///|
test "r115 md: paragraph with code span" {
  assert_true(
    r115_contains(r115_md("hello `code` here\n"), "<code>code</code>"),
  )
}

///|
test "r115 md: three paragraphs" {
  let out = r115_md("one\n\ntwo\n\nthree\n")
  assert_true(
    r115_contains(out, "<p>one</p>") &&
    r115_contains(out, "<p>two</p>") &&
    r115_contains(out, "<p>three</p>"),
  )
}

///|
test "r115 md: list item with emphasis" {
  assert_true(r115_contains(r115_md("- *em* item\n"), "<em>em</em>"))
}

///|
test "r115 md: plain paragraph exact" {
  assert_eq(r115_md("only text\n"), "<p>only text</p>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r115 inline: strong underscore" {
  assert_true(r115_contains(r115_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r115 inline: emphasis underscore" {
  assert_true(r115_contains(r115_md("_em_\n"), "<em>em</em>"))
}

///|
test "r115 inline: code span double backtick" {
  assert_true(r115_contains(r115_md("``code``\n"), "<code>code</code>"))
}

///|
test "r115 inline: link title with spaces" {
  let out = r115_md("[a](/u \"T T\")\n")
  assert_true(r115_contains(out, "href=\"/u\"") && r115_contains(out, "T T"))
}

///|
test "r115 inline: image with title" {
  let out = r115_md("![alt](img.png \"Pic\")\n")
  assert_true(r115_contains(out, "alt=\"alt\"") && r115_contains(out, "Pic"))
}

///|
test "r115 inline: full reference link" {
  let out = r115_md("[text][ref]\n\n[ref]: /u\n")
  assert_true(r115_contains(out, "href=\"/u\"") && r115_contains(out, "text"))
}

///|
test "r115 inline: reference label case insensitive" {
  let out = r115_md("[TEXT][Ref]\n\n[ref]: /u\n")
  assert_true(r115_contains(out, "href=\"/u\""))
}

///|
test "r115 inline: autolink angle url" {
  assert_true(
    r115_contains(r115_md("<https://example.com>\n"), "https://example.com"),
  )
}

///|
test "r115 inline: escaped underscore literal" {
  assert_true(r115_contains(r115_md("a\\_b\n"), "a_b"))
}

///|
test "r115 inline: escaped backslash literal" {
  assert_true(r115_contains(r115_md("a\\\\b\n"), "a\\b"))
}

///|
test "r115 inline: entity copy" {
  assert_true(r115_contains(r115_md("&copy;\n"), "©"))
}

///|
test "r115 inline: numeric entity hex" {
  assert_true(r115_contains(r115_md("&#x41;\n"), "A"))
}

///|
test "r115 inline: hard break backslash" {
  assert_true(r115_contains(r115_md("a\\\nb\n"), "<br />"))
}

///|
test "r115 inline: soft break newline kept" {
  assert_true(r115_contains(r115_md("a\nb\n"), "a\nb"))
}

///|
test "r115 inline: strong inside link text" {
  assert_true(r115_contains(r115_md("[**b**](/u)\n"), "<strong>b</strong>"))
}

///|
test "r115 inline: code span with spaces" {
  assert_true(r115_contains(r115_md("`a b`\n"), "<code>a b</code>"))
}

///|
test "r115 inline: image empty alt" {
  assert_true(r115_contains(r115_md("![](/i.png)\n"), "/i.png"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r115 gfm: table basic" {
  assert_true(r115_contains(r115_gfm("| a |\n| --- |\n| b |\n"), "<table>"))
}

///|
test "r115 gfm: table center align" {
  assert_true(r115_contains(r115_gfm("| a |\n|:---:|\n| b |\n"), "center"))
}

///|
test "r115 gfm: strikethrough" {
  assert_true(r115_contains(r115_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r115 gfm: task list unchecked" {
  assert_true(r115_contains(r115_gfm("- [ ] todo\n"), "checkbox"))
}

///|
test "r115 gfm: task list checked" {
  assert_true(r115_contains(r115_gfm("- [x] done\n"), "checked"))
}

///|
test "r115 gfm: autolink www" {
  assert_true(r115_contains(r115_gfm("www.example.com\n"), "www.example.com"))
}

///|
test "r115 gfm: autolink email" {
  assert_true(r115_contains(r115_gfm("bob@example.com\n"), "bob@example.com"))
}

///|
test "r115 gfm: footnote renders note" {
  assert_true(r115_contains(r115_gfm("[^n]\n\n[^n]: note\n"), "note"))
}

///|
test "r115 math: inline formula" {
  assert_true(r115_contains(r115_math("$x^2$\n"), "x^2"))
}

///|
test "r115 math: display formula" {
  assert_true(r115_contains(r115_math("$$y = 1$$\n"), "y = 1"))
}

///|
test "r115 extra: superscript" {
  assert_true(r115_contains(r115_sup("x^2^\n"), "sup"))
}

///|
test "r115 extra: subscript" {
  assert_true(r115_contains(r115_sub("H~2~O\n"), "sub"))
}

///|
test "r115 extra: definition list" {
  let out = r115_deflist("Term\n: Def\n")
  assert_true(r115_contains(out, "Def") && r115_contains(out, "<dl>"))
}

///|
test "r115 gfm: strikethrough with emphasis" {
  assert_true(r115_contains(r115_gfm("~~*gone*~~\n"), "<del>"))
}

///|
test "r115 gfm: table escaped pipe" {
  assert_true(r115_contains(r115_gfm("| a \\| b |\n| --- |\n| c |\n"), "a | b"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r115 toml: negative integer" {
  assert_true(r115_toml_ok("n = -5\n"))
}

///|
test "r115 toml: plus integer" {
  assert_true(r115_toml_ok("n = +5\n"))
}

///|
test "r115 toml: float exponent" {
  assert_true(r115_toml_ok("f = 1e6\n"))
}

///|
test "r115 toml: float negative exponent" {
  assert_true(r115_toml_ok("f = 1.5e-3\n"))
}

///|
test "r115 toml: boolean false" {
  assert_true(r115_toml_ok("ok = false\n"))
}

///|
test "r115 toml: literal string backslash" {
  assert_true(r115_toml_ok("p = 'C:\\path'\n"))
}

///|
test "r115 toml: multiline basic string" {
  assert_true(r115_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r115 toml: array of strings" {
  assert_true(r115_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r115 toml: nested table" {
  assert_true(r115_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r115 toml: dotted key" {
  assert_true(r115_toml_ok("a.b = 1\n"))
}

///|
test "r115 toml: date only" {
  assert_true(r115_toml_ok("d = 1979-05-27\n"))
}

///|
test "r115 toml: time only" {
  assert_true(r115_toml_ok("t = 07:32:00\n"))
}

///|
test "r115 toml: datetime with Z" {
  assert_true(r115_toml_ok("dt = 1979-05-27T07:32:00Z\n"))
}

///|
test "r115 toml: duplicate key rejected" {
  assert_true(!r115_toml_ok("a = 1\na = 2\n"))
}

///|
test "r115 toml: key with digits" {
  assert_true(r115_toml_ok("key1 = 1\n"))
}

///|
test "r115 toml: nested inline table" {
  assert_true(r115_toml_ok("a = {b = {c = 1}}\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r115 toml11: escape e" {
  assert_true(r115_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r115 toml11: escape x hex" {
  assert_true(r115_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r115 toml11: multiline inline table newline" {
  assert_true(r115_toml11_ok("a = {\nb = 1,\nc = 2\n}\n"))
}

///|
test "r115 toml11: multiline inline table trailing comma" {
  assert_true(r115_toml11_ok("a = {\nb = 1,\n}\n"))
}

///|
test "r115 toml11: time without seconds" {
  assert_true(r115_toml11_ok("t = 07:32\n"))
}

///|
test "r115 toml11: inline table comment" {
  assert_true(r115_toml11_ok("a = {b = 1, # note\n c = 2}\n"))
}

///|
test "r115 toml11: escape x one digit rejected" {
  assert_true(!r115_toml11_ok("s = \"\\x4\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r115 json: zero" {
  assert_true(r115_json_ok("0"))
}

///|
test "r115 json: negative exponent number" {
  assert_true(r115_json_ok("-1.5e10"))
}

///|
test "r115 json: unicode escape A" {
  assert_true(r115_json_ok("\"\\u0041\""))
}

///|
test "r115 json: surrogate pair emoji" {
  assert_true(r115_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r115 json: object null value" {
  assert_true(r115_json_ok("{\"a\": null}"))
}

///|
test "r115 json: deeply nested arrays" {
  assert_true(r115_json_ok("[[[[1]]]]"))
}

///|
test "r115 json: serialize integer" {
  assert_eq(r115_json_ser("123"), "123")
}

///|
test "r115 json: serialize string" {
  assert_eq(r115_json_ser("\"hi\""), "\"hi\"")
}

///|
test "r115 json: serialize false" {
  assert_eq(r115_json_ser("false"), "false")
}

///|
test "r115 json: serialize nested array" {
  assert_eq(r115_json_ser("[1, [2, 3]]"), "[1,[2,3]]")
}

///|
test "r115 json: overflow exponent parses" {
  assert_true(r115_json_ok("1e400"))
}

///|
test "r115 json: truncated true rejected" {
  assert_true(!r115_json_ok("tru"))
}

///|
test "r115 json: trailing comma rejected" {
  assert_true(!r115_json_ok("{\"a\": 1,}"))
}

///|
test "r115 json: deep nesting 500 passes" {
  let mut s = ""
  for _i in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _i in 0..<500 {
    s = s + "]"
  }
  assert_true(r115_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "r115 schema: type string ok" {
  assert_true(r115_schema_ok("\"s\"", "{\"type\": \"string\"}"))
}

///|
test "r115 schema: type boolean ok" {
  assert_true(r115_schema_ok("true", "{\"type\": \"boolean\"}"))
}

///|
test "r115 schema: minimum fail" {
  assert_true(!r115_schema_ok("0", "{\"minimum\": 1}"))
}

///|
test "r115 schema: maximum ok" {
  assert_true(r115_schema_ok("5", "{\"maximum\": 10}"))
}

///|
test "r115 schema: minLength ok" {
  assert_true(r115_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "r115 schema: maxLength fail" {
  assert_true(!r115_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"))
}

///|
test "r115 schema: required fail" {
  assert_true(!r115_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r115 schema: enum fail" {
  assert_true(!r115_schema_ok("3", "{\"enum\": [1, 2]}"))
}

///|
test "r115 schema: const ok" {
  assert_true(r115_schema_ok("\"x\"", "{\"const\": \"x\"}"))
}

///|
test "r115 schema: oneOf neither" {
  assert_true(
    !r115_schema_ok(
      "true", "{\"oneOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
}

///|
test "r115 schema: local ref ok" {
  assert_true(
    r115_schema_ok(
      "\"s\"", "{\"$defs\": {\"x\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/x\"}",
    ),
  )
}

// ---------- Conversion (6) ----------

///|
test "r115 conv: json int to toml" {
  assert_true(r115_contains(r115_j2t("{\"n\": 7}"), "n = 7"))
}

///|
test "r115 conv: json nested object to toml" {
  assert_true(r115_contains(r115_j2t("{\"a\": {\"b\": 1}}"), "b = 1"))
}

///|
test "r115 conv: json null to toml errors" {
  assert_eq(r115_j2t("{\"a\": null}"), "ERR")
}

///|
test "r115 conv: toml int to json" {
  assert_true(r115_contains(r115_t2j("n = 7\n"), "7"))
}

///|
test "r115 conv: toml array to json" {
  assert_true(r115_contains(r115_t2j("a = [1, 2]\n"), "[1,2]"))
}

///|
test "r115 conv: toml date to json string" {
  assert_true(r115_contains(r115_t2j("d = 1979-05-27\n"), "1979-05-27"))
}

// ---------- Tools (16) ----------

///|
test "r115 tools: lint malformed link" {
  assert_true(r115_has_rule(@moonmark.lint("[a](\n"), "malformed-link"))
}

///|
test "r115 tools: lint undefined footnote" {
  assert_true(r115_has_rule(@moonmark.lint("[^x]\n"), "undefined-footnote"))
}

///|
test "r115 tools: lint table columns" {
  assert_true(
    r115_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| c |\n"),
      "table-columns",
    ),
  )
  assert_true(
    !r115_has_rule(
      @moonmark.lint("| a | b |\n| --- |\n| c |\n"),
      "table-columns",
    ),
  )
}

///|
test "r115 tools: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r115 tools: toc two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r115 tools: toc second level" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc[1].level, 2)
}

///|
test "r115 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r115 tools: slugify keeps double hyphen" {
  assert_eq(@moonmark.slugify("a--b"), "a--b")
}

///|
test "r115 tools: analyze three words" {
  assert_eq(@moonmark.analyze_document("one two three\n").words, 3)
}

///|
test "r115 tools: analyze two headings" {
  assert_eq(@moonmark.analyze_document("# A\n\n## B\n").headings, 2)
}

///|
test "r115 tools: diff same doc unchanged" {
  let (_a, _r, u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(u == 1)
}

///|
test "r115 tools: to plain text" {
  assert_true(
    r115_contains(@moonmark.to_plain_text("hello *world*\n"), "world"),
  )
}

///|
test "r115 tools: to latex" {
  assert_true(r115_contains(@moonmark.to_latex("**bold**\n"), "bold"))
}

///|
test "r115 tools: regex alternation" {
  assert_true(r115_regex("cat|dog", "dog"))
}

///|
test "r115 tools: regex plus anchor" {
  assert_true(r115_regex("^a+$", "aaa"))
}

///|
test "r115 tools: render slides two" {
  assert_eq(
    @moonmark.render_slides(
      "# A\n\n---\n\n# B\n",
      @moonmark.commonmark_options(),
    ).length(),
    2,
  )
}
