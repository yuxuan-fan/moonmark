///|
/// Round-87 tests (small round): expand the suite past 6500 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter/slides). No parser changes in this round;
/// every test pins current behaviour so a later regression is
/// caught. Distinct from round 86 cases: h2 with inline strong,
/// h6, setext h1 with equals, single-dash setext h2, spaced
/// asterisk rule, indented code, fenced code with info string,
/// tilde fence, blockquote with nested list and with heading,
/// plus/star list markers, ordered list starting at 5, tight
/// list, HTML pre block and comment block, emphasis variants,
/// double-backtick code span, escapes, entities, autolinks,
/// image alt, reference links defined later, GFM table right
/// align and no-leading-pipe, task lists, footnote, bare www
/// and email autolinks, superscript, subscript, inline and
/// display math, definition list, tagfilter, TOML radix and
/// float forms, dotted keys, nested tables, TOML 1.1 escapes
/// and multiline inline tables, JSON nesting and grammar
/// rejections, schema boundaries, conversion round-trips,
/// tool edge cases.
/// Test counts: Markdown blocks 20, inline 16, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 20 — 125 new tests in total.
///

///|
fn r87_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r87_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r87_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r87_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r87_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r87_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
}

///|
fn r87_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r87_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r87_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r87_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r87_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r87_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r87_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r87_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r87_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r87_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r87_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r87_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r87 md: h2 with inline strong" {
  assert_eq(
    r87_md("## Hello **world**\n"),
    "<h2>Hello <strong>world</strong></h2>\n",
  )
}

///|
test "r87 md: h6 heading" {
  assert_eq(r87_md("###### deep\n"), "<h6>deep</h6>\n")
}

///|
test "r87 md: setext h1 with equals" {
  assert_eq(r87_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "r87 md: setext h2 single dash" {
  assert_eq(r87_md("Title\n-\n"), "<h2>Title</h2>\n")
}

///|
test "r87 md: thematic break spaced asterisks" {
  assert_eq(r87_md("* * *\n"), "<hr />\n")
}

///|
test "r87 md: indented code block" {
  let out = r87_md("    code here\n")
  assert_true(r87_contains(out, "<pre><code>code here"))
}

///|
test "r87 md: fenced code with info string" {
  let out = r87_md("```moonbit\nlet x = 1\n```\n")
  assert_true(r87_contains(out, "language-moonbit"))
  assert_true(r87_contains(out, "let x = 1"))
}

///|
test "r87 md: tilde fenced code" {
  let out = r87_md("~~~\nplain\n~~~\n")
  assert_true(r87_contains(out, "<pre><code>plain"))
}

///|
test "r87 md: blockquote with nested list" {
  let out = r87_md("> - one\n> - two\n")
  assert_true(r87_contains(out, "<blockquote>"))
  assert_true(r87_contains(out, "<li>one</li>"))
}

///|
test "r87 md: blockquote with heading" {
  let out = r87_md("> # Head\n>\n> body\n")
  assert_true(r87_contains(out, "<blockquote>"))
  assert_true(r87_contains(out, "<h1>Head</h1>"))
}

///|
test "r87 md: plus list marker" {
  let out = r87_md("+ one\n+ two\n")
  assert_true(r87_contains(out, "<ul>"))
  assert_true(r87_contains(out, "<li>two</li>"))
}

///|
test "r87 md: star list marker" {
  let out = r87_md("* one\n* two\n")
  assert_true(r87_contains(out, "<ul>"))
  assert_true(r87_contains(out, "<li>one</li>"))
}

///|
test "r87 md: ordered list starting at 5" {
  let out = r87_md("5. five\n6. six\n")
  assert_true(r87_contains(out, "<ol start=\"5\">"))
  assert_true(r87_contains(out, "five"))
}

///|
test "r87 md: tight list has no paragraphs" {
  let out = r87_md("- a\n- b\n- c\n")
  assert_false(r87_contains(out, "<p>"))
  assert_true(r87_contains(out, "<li>c</li>"))
}

///|
test "r87 md: list item with two paragraphs is loose" {
  let out = r87_md("- one\n\n  continued\n\n- two\n")
  assert_true(r87_contains(out, "<p>one</p>"))
}

///|
test "r87 md: html block pre" {
  let out = r87_md("<pre>\nraw\n</pre>\n")
  assert_true(r87_contains(out, "<pre>"))
  assert_true(r87_contains(out, "raw"))
}

///|
test "r87 md: html comment block" {
  let out = r87_md("<!-- note -->\n\ntext\n")
  assert_true(r87_contains(out, "<!-- note -->"))
  assert_true(r87_contains(out, "text"))
}

///|
test "r87 md: two paragraphs separated by blank line" {
  let out = r87_md("first\n\nsecond\n")
  assert_true(r87_contains(out, "<p>first</p>"))
  assert_true(r87_contains(out, "<p>second</p>"))
}

///|
test "r87 md: atx heading interrupts paragraph" {
  let out = r87_md("para text\n# Head\n")
  assert_true(r87_contains(out, "<h1>Head</h1>"))
  assert_true(r87_contains(out, "para text"))
}

///|
test "r87 md: heading with trailing hashes" {
  assert_eq(r87_md("## Title ##\n"), "<h2>Title</h2>\n")
}

// ---------- Markdown inline (16) ----------

///|
test "r87 inline: emphasis with asterisks" {
  assert_eq(r87_md("*word*\n"), "<p><em>word</em></p>\n")
}

///|
test "r87 inline: strong with underscores" {
  assert_eq(r87_md("__word__\n"), "<p><strong>word</strong></p>\n")
}

///|
test "r87 inline: triple emphasis" {
  let out = r87_md("***word***\n")
  assert_true(r87_contains(out, "<em>"))
  assert_true(r87_contains(out, "<strong>"))
  assert_true(r87_contains(out, "word"))
}

///|
test "r87 inline: emphasis with underscores" {
  assert_eq(r87_md("_word_\n"), "<p><em>word</em></p>\n")
}

///|
test "r87 inline: double backtick code span" {
  let out = r87_md("``code `x` here``\n")
  assert_true(r87_contains(out, "<code>code `x` here</code>"))
}

///|
test "r87 inline: escaped asterisk is literal" {
  let out = r87_md("\\*not emphasis\\*\n")
  assert_true(r87_contains(out, "*not emphasis*"))
  assert_false(r87_contains(out, "<em>"))
}

///|
test "r87 inline: escaped backslash" {
  let out = r87_md("a\\\\b\n")
  assert_true(r87_contains(out, "a\\b"))
}

///|
test "r87 inline: entity amp" {
  assert_eq(r87_md("a &amp; b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r87 inline: numeric entity decimal" {
  let out = r87_md("&#65;\n")
  assert_true(r87_contains(out, "A"))
}

///|
test "r87 inline: entity copy" {
  let out = r87_md("&copy; 2026\n")
  assert_true(r87_contains(out, "©"))
}

///|
test "r87 inline: autolink https" {
  let out = r87_md("<https://example.com>\n")
  assert_true(r87_contains(out, "<a href=\"https://example.com\""))
}

///|
test "r87 inline: autolink email" {
  let out = r87_md("<user@example.com>\n")
  assert_true(r87_contains(out, "mailto:"))
  assert_true(r87_contains(out, "user@example.com"))
}

///|
test "r87 inline: image alt text" {
  let out = r87_md("![alt text](pic.png)\n")
  assert_true(r87_contains(out, "<img"))
  assert_true(r87_contains(out, "alt=\"alt text\""))
  assert_true(r87_contains(out, "src=\"pic.png\""))
}

///|
test "r87 inline: link with double quoted title" {
  let out = r87_md("[text](https://example.com \"Title\")\n")
  assert_true(r87_contains(out, "title=\"Title\""))
}

///|
test "r87 inline: reference link defined later" {
  let out = r87_md("[text][ref]\n\n[ref]: https://example.com\n")
  assert_true(r87_contains(out, "<a href=\"https://example.com\">text</a>"))
}

///|
test "r87 inline: shortcut reference link" {
  let out = r87_md("[ref]\n\n[ref]: https://example.com\n")
  assert_true(r87_contains(out, "<a href=\"https://example.com\">ref</a>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r87 gfm: table right align" {
  let out = r87_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(r87_contains(out, "align=\"right\""))
}

///|
test "r87 gfm: table no leading pipe" {
  let out = r87_gfm("a | b\n--- | ---\n1 | 2\n")
  assert_true(r87_contains(out, "<table>"))
  assert_true(r87_contains(out, "<td>2</td>"))
}

///|
test "r87 gfm: strikethrough simple" {
  let out = r87_gfm("~~gone~~\n")
  assert_true(r87_contains(out, "<del>gone</del>"))
}

///|
test "r87 gfm: task list unchecked" {
  let out = r87_gfm("- [ ] todo\n")
  assert_true(r87_contains(out, "checkbox"))
  assert_true(r87_contains(out, "todo"))
}

///|
test "r87 gfm: task list checked" {
  let out = r87_gfm("- [x] done\n")
  assert_true(r87_contains(out, "checked"))
  assert_true(r87_contains(out, "done"))
}

///|
test "r87 gfm: footnote single" {
  let out = r87_gfm("text[^1]\n\n[^1]: note here\n")
  assert_true(r87_contains(out, "note here"))
  assert_true(r87_contains(out, "footnote"))
}

///|
test "r87 gfm: bare www autolink" {
  let out = r87_gfm("visit www.example.com now\n")
  assert_true(r87_contains(out, "<a href=\"http://www.example.com\""))
}

///|
test "r87 gfm: bare email autolink" {
  let out = r87_gfm("mail user@example.com ok\n")
  assert_true(r87_contains(out, "mailto:user@example.com"))
}

///|
test "r87 gfm: superscript simple" {
  let out = r87_sup("x^2^\n")
  assert_true(r87_contains(out, "<sup>2</sup>"))
}

///|
test "r87 gfm: subscript with digits" {
  let out = r87_sub("H~2~O\n")
  assert_true(r87_contains(out, "<sub>2</sub>"))
}

///|
test "r87 gfm: inline math" {
  let out = r87_math("$x + 1$\n")
  assert_true(r87_contains(out, "x + 1"))
  assert_true(r87_contains(out, "math"))
}

///|
test "r87 gfm: display math block" {
  let out = r87_math("$$\nx^2\n$$\n")
  assert_true(r87_contains(out, "x^2"))
}

///|
test "r87 gfm: definition list single" {
  let out = r87_deflist("Term\n: definition here\n")
  assert_true(r87_contains(out, "<dl>"))
  assert_true(r87_contains(out, "definition here"))
}

///|
test "r87 gfm: tagfilter escapes title tag" {
  let out = r87_gfm("<title>evil</title>\n")
  assert_false(r87_contains(out, "<title>evil</title>"))
}

///|
test "r87 gfm: dollar amounts not math" {
  let out = r87_math("$5 and $10\n")
  assert_true(r87_contains(out, "$5"))
  assert_true(r87_contains(out, "$10"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r87 toml: integer with underscores" {
  assert_true(r87_toml_ok("n = 1_000_000\n"))
}

///|
test "r87 toml: hex integer" {
  assert_true(r87_toml_ok("n = 0xFF\n"))
  assert_true(r87_contains(r87_toml_json("n = 0xFF\n"), "255"))
}

///|
test "r87 toml: octal integer" {
  assert_true(r87_toml_ok("n = 0o17\n"))
  assert_true(r87_contains(r87_toml_json("n = 0o17\n"), "15"))
}

///|
test "r87 toml: binary integer" {
  assert_true(r87_toml_ok("n = 0b101\n"))
  assert_true(r87_contains(r87_toml_json("n = 0b101\n"), "5"))
}

///|
test "r87 toml: float exponent" {
  assert_true(r87_toml_ok("f = 1.5e3\n"))
}

///|
test "r87 toml: inf value" {
  assert_true(r87_toml_ok("f = inf\n"))
}

///|
test "r87 toml: nan value" {
  assert_true(r87_toml_ok("f = nan\n"))
}

///|
test "r87 toml: boolean false" {
  assert_true(r87_toml_ok("b = false\n"))
  assert_true(r87_contains(r87_toml_json("b = false\n"), "false"))
}

///|
test "r87 toml: basic string escape" {
  assert_true(r87_toml_ok("s = \"a\\tb\"\n"))
}

///|
test "r87 toml: literal string with backslash" {
  assert_true(r87_toml_ok("s = 'C:\\path'\n"))
}

///|
test "r87 toml: multiline basic string" {
  assert_true(r87_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r87 toml: array of integers" {
  assert_true(r87_toml_ok("a = [1, 2, 3]\n"))
  assert_true(r87_contains(r87_toml_json("a = [1, 2, 3]\n"), "2"))
}

///|
test "r87 toml: nested table" {
  assert_true(r87_toml_ok("[a.b]\nc = 1\n"))
  assert_true(r87_contains(r87_toml_json("[a.b]\nc = 1\n"), "1"))
}

///|
test "r87 toml: dotted key" {
  assert_true(r87_toml_ok("a.b.c = 1\n"))
}

///|
test "r87 toml: local datetime" {
  assert_true(r87_toml_ok("d = 2026-12-10T06:30:00\n"))
}

///|
test "r87 toml: duplicate key rejected" {
  assert_false(r87_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r87 toml11: escape e" {
  assert_true(r87_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r87 toml11: escape x41" {
  assert_true(r87_toml11_ok("s = \"\\x41\"\n"))
  assert_true(r87_contains(r87_toml11_json("s = \"\\x41\"\n"), "A"))
}

///|
test "r87 toml11: multiline inline table" {
  assert_true(r87_toml11_ok("t = {\n a = 1,\n b = 2\n}\n"))
}

///|
test "r87 toml11: inline table trailing comma" {
  assert_true(r87_toml11_ok("t = { a = 1, }\n"))
}

///|
test "r87 toml11: time without seconds" {
  assert_true(r87_toml11_ok("t = 07:32\n"))
}

///|
test "r87 toml11: newline in inline table" {
  assert_true(r87_toml11_ok("t = { a = 1,\n b = 2 }\n"))
}

///|
test "r87 toml11: unicode escape" {
  assert_true(r87_toml11_ok("s = \"\\u00e9\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r87 json: nested object" {
  assert_true(r87_json_ok("{\"a\": {\"b\": [1, 2]}}"))
  assert_eq(r87_json_ser("{\"a\": {\"b\": [1, 2]}}"), "{\"a\":{\"b\":[1,2]}}")
}

///|
test "r87 json: array of mixed types" {
  assert_true(r87_json_ok("[1, \"two\", true, null]"))
}

///|
test "r87 json: unicode escape" {
  assert_eq(r87_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r87 json: negative zero" {
  assert_true(r87_json_ok("-0"))
}

///|
test "r87 json: exponent number" {
  assert_true(r87_json_ok("1e10"))
}

///|
test "r87 json: true false null" {
  assert_true(r87_json_ok("[true, false, null]"))
}

///|
test "r87 json: empty object and array" {
  assert_true(r87_json_ok("{\"a\": {}, \"b\": []}"))
}

///|
test "r87 json: deep nesting 100" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r87_json_ok(s))
}

///|
test "r87 json: duplicate key last wins" {
  assert_eq(r87_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r87 json: trailing comma rejected" {
  assert_false(r87_json_ok("[1, 2,]"))
}

///|
test "r87 json: single quotes rejected" {
  assert_false(r87_json_ok("{'a': 1}"))
}

///|
test "r87 json: bare NaN rejected" {
  assert_false(r87_json_ok("NaN"))
}

///|
test "r87 json: leading zero rejected" {
  assert_false(r87_json_ok("01"))
}

///|
test "r87 json: serialize sorts keys" {
  assert_eq(r87_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

// ---------- JSON Schema (11) ----------

///|
test "r87 schema: type string passes" {
  assert_true(r87_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r87 schema: type mismatch fails" {
  assert_false(r87_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r87 schema: minimum boundary inclusive" {
  assert_true(r87_schema_ok("5", "{\"type\": \"integer\", \"minimum\": 5}"))
  assert_false(r87_schema_ok("4", "{\"type\": \"integer\", \"minimum\": 5}"))
}

///|
test "r87 schema: maximum boundary inclusive" {
  assert_true(r87_schema_ok("10", "{\"type\": \"integer\", \"maximum\": 10}"))
  assert_false(r87_schema_ok("11", "{\"type\": \"integer\", \"maximum\": 10}"))
}

///|
test "r87 schema: minLength" {
  assert_true(r87_schema_ok("\"abc\"", "{\"minLength\": 3}"))
  assert_false(r87_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r87 schema: maxLength" {
  assert_true(r87_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
  assert_false(r87_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r87 schema: pattern match" {
  assert_true(r87_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
  assert_false(r87_schema_ok("\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r87 schema: enum" {
  assert_true(r87_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
  assert_false(r87_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r87 schema: required missing" {
  assert_false(r87_schema_ok("{}", "{\"required\": [\"name\"]}"))
  assert_true(r87_schema_ok("{\"name\": \"x\"}", "{\"required\": [\"name\"]}"))
}

///|
test "r87 schema: allOf" {
  assert_true(
    r87_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
  assert_false(
    r87_schema_ok("20", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r87 schema: anyOf" {
  assert_true(
    r87_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}",
    ),
  )
  assert_false(
    r87_schema_ok(
      "true", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r87 convert: json to toml simple" {
  let out = r87_j2t("{\"a\": 1}")
  assert_true(r87_contains(out, "a = 1"))
}

///|
test "r87 convert: json null to toml errors" {
  assert_eq(r87_j2t("{\"a\": null}"), "ERR")
}

///|
test "r87 convert: toml to json int" {
  let out = r87_t2j("a = 42\n")
  assert_true(r87_contains(out, "42"))
}

///|
test "r87 convert: toml datetime to json string" {
  let out = r87_t2j("d = 2026-12-10\n")
  assert_true(r87_contains(out, "2026-12-10"))
}

///|
test "r87 convert: json to toml nested table" {
  let out = r87_j2t("{\"a\": {\"b\": 1}}")
  assert_true(r87_contains(out, "b = 1"))
}

///|
test "r87 convert: toml float inf to json errors" {
  assert_eq(r87_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (20) ----------

///|
test "r87 tool: lint malformed link" {
  assert_true(
    r87_has_rule(@moonmark.lint("[text](http://\n"), "malformed-link"),
  )
}

///|
test "r87 tool: lint table columns mismatch" {
  assert_true(
    r87_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r87 tool: lint undefined footnote" {
  assert_true(
    r87_has_rule(@moonmark.lint("text[^missing]\n"), "undefined-footnote"),
  )
}

///|
test "r87 tool: toc three headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc.length(), 3)
  assert_eq(toc[2].level, 3)
  assert_eq(toc[2].text, "C")
}

///|
test "r87 tool: slugify upper case" {
  assert_eq(@moonmark.slugify("ABC def"), "abc-def")
}

///|
test "r87 tool: diff removed paragraph" {
  let (_, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nold\n", "# A\n"),
  )
  assert_true(removed > 0)
}

///|
test "r87 tool: word diff added word" {
  let out = @moonmark.word_diff_text("hello", "hello world")
  assert_true(r87_contains(out, "world"))
}

///|
test "r87 tool: analyze reading time positive" {
  let a = @moonmark.analyze_document("word ".repeat(400))
  assert_true(a.words >= 400)
}

///|
test "r87 tool: analyze h1 count" {
  let a = @moonmark.analyze_document("# One\n\n# Two\n")
  assert_eq(a.h1, 2)
}

///|
test "r87 tool: plain text strips link markup" {
  let out = @moonmark.to_plain_text("[text](https://example.com)\n")
  assert_true(r87_contains(out, "text"))
  assert_false(r87_contains(out, "<a"))
}

///|
test "r87 tool: stream gfm contains table" {
  let s = @moonmark.stream_new_gfm()
  let part1 = @moonmark.stream_feed(s, "| a |\n| --- |\n")
  let part2 = @moonmark.stream_feed(s, "| 1 |\n")
  let tail = @moonmark.stream_finish(s)
  let whole = part1 + part2 + tail
  assert_true(r87_contains(whole, "<table>"))
}

///|
test "r87 tool: regex alternation" {
  assert_true(r87_regex_ok("cat|dog", "a dog here"))
  assert_false(r87_regex_ok("cat|dog", "a bird here"))
}

///|
test "r87 tool: regex anchors" {
  assert_true(r87_regex_ok("^abc", "abcdef"))
  assert_false(r87_regex_ok("^abc", "xabcdef"))
}

///|
test "r87 tool: regex character class" {
  assert_true(r87_regex_ok("[0-9]+", "abc42"))
  assert_false(r87_regex_ok("[0-9]+", "abc"))
}

///|
test "r87 tool: chat rendering escapes script tag" {
  let out = @moonmark.render_chat("hello <script>x</script>\n")
  assert_true(r87_contains(out, "hello"))
  assert_false(r87_contains(out, "<script>x</script>"))
}

///|
test "r87 tool: render page includes title" {
  let out = @moonmark.render_page("# Hello\n", "My Title")
  assert_true(r87_contains(out, "My Title"))
  assert_true(r87_contains(out, "Hello"))
}

///|
test "r87 tool: slides three slides" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n\n---\n\n# Three\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 3)
}

///|
test "r87 tool: latex export paragraph" {
  let out = @moonmark.to_latex("# Title\n\nsome text\n")
  assert_true(r87_contains(out, "Title"))
  assert_true(r87_contains(out, "some text"))
}

///|
test "r87 tool: lint clean doc has no heading jump" {
  assert_false(r87_has_rule(@moonmark.lint("# A\n\n## B\n"), "heading-jump"))
}

///|
test "r87 tool: toc anchor for chinese heading" {
  let toc = @moonmark.table_of_contents("# 你好世界\n")
  assert_eq(toc.length(), 1)
  assert_true(r87_contains(toc[0].anchor, "你好世界"))
}
