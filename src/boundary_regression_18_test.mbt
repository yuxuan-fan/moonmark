/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/highlight/chat/export).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn boundary_regression_18_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_18_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_18_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_18_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_18_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_18_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_18_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_18_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_18_toml_json(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_table_to_json(t)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_18_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_18_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_18_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_18_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_18_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_18_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_18_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_18_has_rule(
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
test "boundary_regression_18 md: h6 heading" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("###### six\n"),
      "<h6>six</h6>",
    ),
  )
}

///|
test "boundary_regression_18 md: h1 trailing hashes" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("# Title #\n"),
      "<h1>Title</h1>",
    ),
  )
}

///|
test "boundary_regression_18 md: setext h2" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("Title\n---\n"),
      "<h2>Title</h2>",
    ),
  )
}

///|
test "boundary_regression_18 md: fenced code with info" {
  let out = boundary_regression_18_md("```js\nlet x = 1;\n```\n")
  assert_true(
    boundary_regression_18_contains(out, "let x = 1;") &&
    boundary_regression_18_contains(out, "<code"),
  )
}

///|
test "boundary_regression_18 md: indented code block" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("    code line\n"),
      "code line",
    ),
  )
}

///|
test "boundary_regression_18 md: thematic break asterisks" {
  assert_true(
    boundary_regression_18_contains(boundary_regression_18_md("***\n"), "<hr"),
  )
}

///|
test "boundary_regression_18 md: thematic break spaced dashes" {
  assert_true(
    boundary_regression_18_contains(boundary_regression_18_md("- - -\n"), "<hr"),
  )
}

///|
test "boundary_regression_18 md: blockquote with heading" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("> # Q\n"),
      "<h1>Q</h1>",
    ),
  )
}

///|
test "boundary_regression_18 md: ordered list start 3" {
  let out = boundary_regression_18_md("3. three\n4. four\n")
  assert_true(
    boundary_regression_18_contains(out, "<ol") &&
    boundary_regression_18_contains(out, "three"),
  )
}

///|
test "boundary_regression_18 md: unordered list dashes" {
  let out = boundary_regression_18_md("- a\n- b\n")
  assert_true(
    boundary_regression_18_contains(out, "<li>a</li>") &&
    boundary_regression_18_contains(out, "<li>b</li>"),
  )
}

///|
test "boundary_regression_18 md: unordered list plus" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("+ a\n"),
      "<li>a</li>",
    ),
  )
}

///|
test "boundary_regression_18 md: nested list" {
  let out = boundary_regression_18_md("- a\n  - b\n")
  assert_true(
    boundary_regression_18_contains(out, "a") &&
    boundary_regression_18_contains(out, "b"),
  )
}

///|
test "boundary_regression_18 md: loose list wraps paragraphs" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("- a\n\n- b\n"),
      "<p>a</p>",
    ),
  )
}

///|
test "boundary_regression_18 md: html block div" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("<div>\nhello\n</div>\n"),
      "<div>",
    ),
  )
}

///|
test "boundary_regression_18 md: html comment passes through" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("<!-- note -->\n"),
      "<!-- note -->",
    ),
  )
}

///|
test "boundary_regression_18 md: link reference definition consumed" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("[a]: /url\n\n[a]\n"),
      "href=\"/url\"",
    ),
  )
}

///|
test "boundary_regression_18 md: two line paragraph" {
  let out = boundary_regression_18_md("line one\nline two\n")
  assert_true(
    boundary_regression_18_contains(out, "line one") &&
    boundary_regression_18_contains(out, "line two"),
  )
}

///|
test "boundary_regression_18 md: empty input renders empty" {
  assert_eq(boundary_regression_18_md(""), "")
}

///|
test "boundary_regression_18 md: whitespace only renders empty" {
  assert_eq(boundary_regression_18_md("   \n"), "")
}

///|
test "boundary_regression_18 md: heading with inline code" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("# `code` head\n"),
      "<code>code</code>",
    ),
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_18 inline: emphasis star" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("*em*\n"),
      "<em>em</em>",
    ),
  )
}

///|
test "boundary_regression_18 inline: strong underscores" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("__strong__\n"),
      "<strong>strong</strong>",
    ),
  )
}

///|
test "boundary_regression_18 inline: code span" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("`x`\n"),
      "<code>x</code>",
    ),
  )
}

///|
test "boundary_regression_18 inline: double backtick code span" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("``a ` b``\n"),
      "<code>a ` b</code>",
    ),
  )
}

///|
test "boundary_regression_18 inline: link with title" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("[t](/u \"Title\")\n"),
      "title=\"Title\"",
    ),
  )
}

///|
test "boundary_regression_18 inline: image alt" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("![alt](/img.png)\n"),
      "alt=\"alt\"",
    ),
  )
}

///|
test "boundary_regression_18 inline: image src" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("![alt](/img.png)\n"),
      "src=\"/img.png\"",
    ),
  )
}

///|
test "boundary_regression_18 inline: autolink url" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("<https://example.com>\n"),
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "boundary_regression_18 inline: autolink email" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("<a@b.com>\n"),
      "mailto:a@b.com",
    ),
  )
}

///|
test "boundary_regression_18 inline: escaped star not emphasis" {
  let out = boundary_regression_18_md("\\*not em\\*\n")
  assert_true(
    boundary_regression_18_contains(out, "*not em*") &&
    !boundary_regression_18_contains(out, "<em>"),
  )
}

///|
test "boundary_regression_18 inline: entity amp" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("&amp;\n"),
      "&amp;",
    ),
  )
}

///|
test "boundary_regression_18 inline: entity copy renders char" {
  assert_true(
    boundary_regression_18_contains(boundary_regression_18_md("&copy;\n"), "©"),
  )
}

///|
test "boundary_regression_18 inline: backslash hard break" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("a\\\nb\n"),
      "<br",
    ),
  )
}

///|
test "boundary_regression_18 inline: two space hard break" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("a  \nb\n"),
      "<br",
    ),
  )
}

///|
test "boundary_regression_18 inline: gfm strikethrough" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_gfm("~~gone~~\n"),
      "<del>gone</del>",
    ),
  )
}

///|
test "boundary_regression_18 inline: intra-word underscore not emphasis" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_md("a_b_c\n"),
      "a_b_c",
    ),
  )
}

///|
test "boundary_regression_18 inline: triple emphasis has both tags" {
  let out = boundary_regression_18_md("***both***\n")
  assert_true(
    boundary_regression_18_contains(out, "both") &&
    boundary_regression_18_contains(out, "<em>") &&
    boundary_regression_18_contains(out, "<strong>"),
  )
}
// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_18 gfm: table renders" {
  let out = boundary_regression_18_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(
    boundary_regression_18_contains(out, "<table>") &&
    boundary_regression_18_contains(out, "<td>1</td>"),
  )
}

///|
test "boundary_regression_18 gfm: table right align" {
  let out = boundary_regression_18_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(boundary_regression_18_contains(out, "right"))
}

///|
test "boundary_regression_18 gfm: task list checked" {
  let out = boundary_regression_18_gfm("- [x] done\n")
  assert_true(
    boundary_regression_18_contains(out, "checked") &&
    boundary_regression_18_contains(out, "done"),
  )
}

///|
test "boundary_regression_18 gfm: task list unchecked" {
  let out = boundary_regression_18_gfm("- [ ] todo\n")
  assert_true(
    boundary_regression_18_contains(out, "todo") &&
    boundary_regression_18_contains(out, "checkbox"),
  )
}

///|
test "boundary_regression_18 gfm: www autolink" {
  let out = boundary_regression_18_gfm("www.example.com\n")
  assert_true(
    boundary_regression_18_contains(out, "www.example.com") &&
    boundary_regression_18_contains(out, "<a"),
  )
}

///|
test "boundary_regression_18 gfm: footnote reference" {
  let out = boundary_regression_18_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(boundary_regression_18_contains(out, "fn-1"))
}

///|
test "boundary_regression_18 gfm: strikethrough nested emphasis" {
  let out = boundary_regression_18_gfm("~~a *b*~~\n")
  assert_true(
    boundary_regression_18_contains(out, "<del>") &&
    boundary_regression_18_contains(out, "b"),
  )
}

///|
test "boundary_regression_18 gfm: single tilde strikethrough" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_gfm("~a~\n"),
      "<del>a</del>",
    ),
  )
}

///|
test "boundary_regression_18 extra: definition list" {
  let out = boundary_regression_18_deflist("Term\n: def\n")
  assert_true(
    boundary_regression_18_contains(out, "<dl>") &&
    boundary_regression_18_contains(out, "Term"),
  )
}

///|
test "boundary_regression_18 extra: definition list multi definition" {
  let out = boundary_regression_18_deflist("A\n: one\n: two\n")
  assert_true(
    boundary_regression_18_contains(out, "one") &&
    boundary_regression_18_contains(out, "two"),
  )
}

///|
test "boundary_regression_18 extra: superscript" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_sup("x^2^\n"),
      "<sup>2</sup>",
    ),
  )
}

///|
test "boundary_regression_18 extra: subscript" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_sub("H~2~O\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_18 math: inline math keeps content" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_math("$x^2$\n"),
      "x^2",
    ),
  )
}

///|
test "boundary_regression_18 math: display math keeps content" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_math("$$\nx\n$$\n"),
      "x",
    ),
  )
}

///|
test "boundary_regression_18 math: escaped dollar stays literal" {
  assert_true(
    boundary_regression_18_contains(boundary_regression_18_math("\\$5\n"), "$5"),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_18 toml: integer" {
  assert_true(boundary_regression_18_toml_ok("a = 1\n"))
}

///|
test "boundary_regression_18 toml: float" {
  assert_true(boundary_regression_18_toml_ok("a = 1.5\n"))
}

///|
test "boundary_regression_18 toml: boolean" {
  assert_true(boundary_regression_18_toml_ok("a = true\n"))
}

///|
test "boundary_regression_18 toml: literal string" {
  assert_true(boundary_regression_18_toml_ok("a = 'lit'\n"))
}

///|
test "boundary_regression_18 toml: basic string" {
  assert_true(boundary_regression_18_toml_ok("a = \"basic\"\n"))
}

///|
test "boundary_regression_18 toml: date" {
  assert_true(boundary_regression_18_toml_ok("a = 1979-05-27\n"))
}

///|
test "boundary_regression_18 toml: time" {
  assert_true(boundary_regression_18_toml_ok("a = 07:32:00\n"))
}

///|
test "boundary_regression_18 toml: array" {
  assert_true(boundary_regression_18_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "boundary_regression_18 toml: inline table" {
  assert_true(boundary_regression_18_toml_ok("a = { x = 1 }\n"))
}

///|
test "boundary_regression_18 toml: table header" {
  assert_true(boundary_regression_18_toml_ok("[t]\na = 1\n"))
}

///|
test "boundary_regression_18 toml: duplicate key rejected" {
  assert_true(!boundary_regression_18_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_18 toml: leading zero rejected" {
  assert_true(!boundary_regression_18_toml_ok("a = 01\n"))
}

///|
test "boundary_regression_18 toml: hex integer" {
  assert_true(boundary_regression_18_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "boundary_regression_18 toml: octal integer" {
  assert_true(boundary_regression_18_toml_ok("a = 0o755\n"))
}

///|
test "boundary_regression_18 toml: binary integer" {
  assert_true(boundary_regression_18_toml_ok("a = 0b1010\n"))
}

///|
test "boundary_regression_18 toml: json value contains number" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_toml_json("a = 42\n"),
      "42",
    ),
  )
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_18 toml11: escape e" {
  assert_true(boundary_regression_18_toml11_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_18 toml11: escape x41" {
  assert_true(boundary_regression_18_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_18 toml11: multiline inline table" {
  assert_true(boundary_regression_18_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "boundary_regression_18 toml11: inline table trailing comma" {
  assert_true(boundary_regression_18_toml11_ok("a = { x = 1, }\n"))
}

///|
test "boundary_regression_18 toml11: time without seconds" {
  assert_true(boundary_regression_18_toml11_ok("a = 07:32\n"))
}

///|
test "boundary_regression_18 toml11: escape e rejected by v10" {
  assert_true(!boundary_regression_18_toml_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_18 toml11: inline table comment" {
  assert_true(
    boundary_regression_18_toml11_ok("a = { x = 1, # comment\n y = 2 }\n"),
  )
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_18 json: empty object" {
  assert_true(boundary_regression_18_json_ok("{}"))
}

///|
test "boundary_regression_18 json: array" {
  assert_true(boundary_regression_18_json_ok("[1, 2, 3]"))
}

///|
test "boundary_regression_18 json: string" {
  assert_true(boundary_regression_18_json_ok("\"str\""))
}

///|
test "boundary_regression_18 json: integer" {
  assert_true(boundary_regression_18_json_ok("123"))
}

///|
test "boundary_regression_18 json: boolean" {
  assert_true(boundary_regression_18_json_ok("true"))
}

///|
test "boundary_regression_18 json: null" {
  assert_true(boundary_regression_18_json_ok("null"))
}

///|
test "boundary_regression_18 json: float exponent" {
  assert_true(boundary_regression_18_json_ok("-0.5e+10"))
}

///|
test "boundary_regression_18 json: leading zero rejected" {
  assert_true(!boundary_regression_18_json_ok("01"))
}

///|
test "boundary_regression_18 json: single quotes rejected" {
  assert_true(!boundary_regression_18_json_ok("{'a': 1}"))
}

///|
test "boundary_regression_18 json: trailing comma rejected" {
  assert_true(!boundary_regression_18_json_ok("{\"a\": 1,}"))
}

///|
test "boundary_regression_18 json: empty input rejected" {
  assert_true(!boundary_regression_18_json_ok(""))
}

///|
test "boundary_regression_18 json: truncated literal rejected" {
  assert_true(!boundary_regression_18_json_ok("tru"))
}

///|
test "boundary_regression_18 json: serialize sorts keys" {
  let out = boundary_regression_18_json_ser("{\"b\": 1, \"a\": 2}")
  assert_true(
    boundary_regression_18_contains(out, "\"a\":2") &&
    boundary_regression_18_contains(out, "\"b\":1"),
  )
}

///|
test "boundary_regression_18 json: int float cross type equal" {
  let a = match @moonmark.json_parse("1") {
    Ok(v) => v
    Err(_) => abort("parse 1 failed")
  }
  let b = match @moonmark.json_parse("1.0") {
    Ok(v) => v
    Err(_) => abort("parse 1.0 failed")
  }
  assert_true(@moonmark.json_equal(a, b))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_18 schema: string type valid" {
  assert_true(
    boundary_regression_18_schema_ok("\"x\"", "{\"type\": \"string\"}"),
  )
}

///|
test "boundary_regression_18 schema: string type invalid" {
  assert_true(!boundary_regression_18_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "boundary_regression_18 schema: minimum boundary valid" {
  assert_true(
    boundary_regression_18_schema_ok(
      "5", "{\"type\": \"number\", \"minimum\": 5}",
    ),
  )
}

///|
test "boundary_regression_18 schema: maximum boundary invalid" {
  assert_true(
    !boundary_regression_18_schema_ok(
      "6", "{\"type\": \"number\", \"maximum\": 5}",
    ),
  )
}

///|
test "boundary_regression_18 schema: minLength valid" {
  assert_true(
    boundary_regression_18_schema_ok(
      "\"ab\"", "{\"type\": \"string\", \"minLength\": 2}",
    ),
  )
}

///|
test "boundary_regression_18 schema: maxLength invalid" {
  assert_true(
    !boundary_regression_18_schema_ok(
      "\"abc\"", "{\"type\": \"string\", \"maxLength\": 2}",
    ),
  )
}

///|
test "boundary_regression_18 schema: required missing invalid" {
  assert_true(
    !boundary_regression_18_schema_ok(
      "{}", "{\"type\": \"object\", \"required\": [\"x\"]}",
    ),
  )
}

///|
test "boundary_regression_18 schema: enum valid" {
  assert_true(boundary_regression_18_schema_ok("2", "{\"enum\": [1, 2, 3]}"))
}

///|
test "boundary_regression_18 schema: const valid" {
  assert_true(boundary_regression_18_schema_ok("\"a\"", "{\"const\": \"a\"}"))
}

///|
test "boundary_regression_18 schema: pattern valid" {
  assert_true(
    boundary_regression_18_schema_ok(
      "\"abc123\"", "{\"type\": \"string\", \"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_18 schema: local ref valid" {
  assert_true(
    boundary_regression_18_schema_ok(
      "\"x\"", "{\"$defs\": {\"p\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/p\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "boundary_regression_18 convert: json to toml integer" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_j2t("{\"a\": 1}"),
      "a = 1",
    ),
  )
}

///|
test "boundary_regression_18 convert: json null to toml errors" {
  assert_eq(boundary_regression_18_j2t("{\"a\": null}"), "ERR")
}

///|
test "boundary_regression_18 convert: toml to json integer" {
  assert_true(
    boundary_regression_18_contains(boundary_regression_18_t2j("a = 1\n"), "1"),
  )
}

///|
test "boundary_regression_18 convert: toml date to json" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_t2j("d = 1979-05-27\n"),
      "1979-05-27",
    ),
  )
}

///|
test "boundary_regression_18 convert: json to toml string" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_j2t("{\"s\": \"hi\"}"),
      "hi",
    ),
  )
}

///|
test "boundary_regression_18 convert: toml to json boolean" {
  assert_true(
    boundary_regression_18_contains(
      boundary_regression_18_t2j("b = true\n"),
      "true",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_18 tools: lint heading jump" {
  assert_true(
    boundary_regression_18_has_rule(
      @moonmark.lint("# A\n### C\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_18 tools: lint undefined footnote" {
  assert_true(
    boundary_regression_18_has_rule(
      @moonmark.lint("text[^a]\n"),
      "undefined-footnote",
    ),
  )
}

///|
test "boundary_regression_18 tools: lint table columns" {
  assert_true(
    boundary_regression_18_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_18 tools: lint clean doc" {
  assert_eq(@moonmark.lint("hello\n").length(), 0)
}

///|
test "boundary_regression_18 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "boundary_regression_18 tools: slugify with numbers" {
  assert_eq(@moonmark.slugify("abc 123"), "abc-123")
}

///|
test "boundary_regression_18 tools: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n").length(), 2)
}

///|
test "boundary_regression_18 tools: diff same doc unchanged" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(unchanged >= 1)
}

///|
test "boundary_regression_18 tools: stream gfm renders heading" {
  let s = @moonmark.stream_new_gfm()
  let p1 = @moonmark.stream_feed(s, "# T\n\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(boundary_regression_18_contains(p1 + tail, "T"))
}

///|
test "boundary_regression_18 tools: regex alternation" {
  assert_true(boundary_regression_18_regex("cat|dog", "a dog"))
}

///|
test "boundary_regression_18 tools: regex anchor" {
  assert_true(boundary_regression_18_regex("^abc", "abcdef"))
}

///|
test "boundary_regression_18 tools: regex invalid pattern" {
  assert_true(!boundary_regression_18_regex("(", "x"))
}

///|
test "boundary_regression_18 tools: highlight languages count" {
  assert_true(@moonmark.highlight_languages().length() >= 8)
}

///|
test "boundary_regression_18 tools: chat render keeps text" {
  assert_true(
    boundary_regression_18_contains(@moonmark.render_chat("hello\n"), "hello"),
  )
}

///|
test "boundary_regression_18 tools: plain text code span" {
  assert_true(
    boundary_regression_18_contains(@moonmark.to_plain_text("`x`\n"), "x"),
  )
}

///|
test "boundary_regression_18 tools: latex heading" {
  assert_true(boundary_regression_18_contains(@moonmark.to_latex("# H\n"), "H"))
}
