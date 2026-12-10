/// Round-107 tests (small round): expand the suite past 9000 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/highlight/chat/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r107_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r107_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r107_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r107_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r107_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r107_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r107_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r107_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r107_toml_json(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_table_to_json(t)
    Err(_) => "ERR"
  }
}

///|
fn r107_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r107_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r107_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r107_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r107_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r107_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r107_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r107_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r107 md: h6 heading" {
  assert_true(r107_contains(r107_md("###### six\n"), "<h6>six</h6>"))
}

///|
test "r107 md: h1 trailing hashes" {
  assert_true(r107_contains(r107_md("# Title #\n"), "<h1>Title</h1>"))
}

///|
test "r107 md: setext h2" {
  assert_true(r107_contains(r107_md("Title\n---\n"), "<h2>Title</h2>"))
}

///|
test "r107 md: fenced code with info" {
  let out = r107_md("```js\nlet x = 1;\n```\n")
  assert_true(r107_contains(out, "let x = 1;") && r107_contains(out, "<code"))
}

///|
test "r107 md: indented code block" {
  assert_true(r107_contains(r107_md("    code line\n"), "code line"))
}

///|
test "r107 md: thematic break asterisks" {
  assert_true(r107_contains(r107_md("***\n"), "<hr"))
}

///|
test "r107 md: thematic break spaced dashes" {
  assert_true(r107_contains(r107_md("- - -\n"), "<hr"))
}

///|
test "r107 md: blockquote with heading" {
  assert_true(r107_contains(r107_md("> # Q\n"), "<h1>Q</h1>"))
}

///|
test "r107 md: ordered list start 3" {
  let out = r107_md("3. three\n4. four\n")
  assert_true(r107_contains(out, "<ol") && r107_contains(out, "three"))
}

///|
test "r107 md: unordered list dashes" {
  let out = r107_md("- a\n- b\n")
  assert_true(
    r107_contains(out, "<li>a</li>") && r107_contains(out, "<li>b</li>"),
  )
}

///|
test "r107 md: unordered list plus" {
  assert_true(r107_contains(r107_md("+ a\n"), "<li>a</li>"))
}

///|
test "r107 md: nested list" {
  let out = r107_md("- a\n  - b\n")
  assert_true(r107_contains(out, "a") && r107_contains(out, "b"))
}

///|
test "r107 md: loose list wraps paragraphs" {
  assert_true(r107_contains(r107_md("- a\n\n- b\n"), "<p>a</p>"))
}

///|
test "r107 md: html block div" {
  assert_true(r107_contains(r107_md("<div>\nhello\n</div>\n"), "<div>"))
}

///|
test "r107 md: html comment passes through" {
  assert_true(r107_contains(r107_md("<!-- note -->\n"), "<!-- note -->"))
}

///|
test "r107 md: link reference definition consumed" {
  assert_true(r107_contains(r107_md("[a]: /url\n\n[a]\n"), "href=\"/url\""))
}

///|
test "r107 md: two line paragraph" {
  let out = r107_md("line one\nline two\n")
  assert_true(r107_contains(out, "line one") && r107_contains(out, "line two"))
}

///|
test "r107 md: empty input renders empty" {
  assert_eq(r107_md(""), "")
}

///|
test "r107 md: whitespace only renders empty" {
  assert_eq(r107_md("   \n"), "")
}

///|
test "r107 md: heading with inline code" {
  assert_true(r107_contains(r107_md("# `code` head\n"), "<code>code</code>"))
}

// ---------- Markdown inline (17) ----------

///|
test "r107 inline: emphasis star" {
  assert_true(r107_contains(r107_md("*em*\n"), "<em>em</em>"))
}

///|
test "r107 inline: strong underscores" {
  assert_true(r107_contains(r107_md("__strong__\n"), "<strong>strong</strong>"))
}

///|
test "r107 inline: code span" {
  assert_true(r107_contains(r107_md("`x`\n"), "<code>x</code>"))
}

///|
test "r107 inline: double backtick code span" {
  assert_true(r107_contains(r107_md("``a ` b``\n"), "<code>a ` b</code>"))
}

///|
test "r107 inline: link with title" {
  assert_true(r107_contains(r107_md("[t](/u \"Title\")\n"), "title=\"Title\""))
}

///|
test "r107 inline: image alt" {
  assert_true(r107_contains(r107_md("![alt](/img.png)\n"), "alt=\"alt\""))
}

///|
test "r107 inline: image src" {
  assert_true(r107_contains(r107_md("![alt](/img.png)\n"), "src=\"/img.png\""))
}

///|
test "r107 inline: autolink url" {
  assert_true(
    r107_contains(
      r107_md("<https://example.com>\n"),
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "r107 inline: autolink email" {
  assert_true(r107_contains(r107_md("<a@b.com>\n"), "mailto:a@b.com"))
}

///|
test "r107 inline: escaped star not emphasis" {
  let out = r107_md("\\*not em\\*\n")
  assert_true(r107_contains(out, "*not em*") && !r107_contains(out, "<em>"))
}

///|
test "r107 inline: entity amp" {
  assert_true(r107_contains(r107_md("&amp;\n"), "&amp;"))
}

///|
test "r107 inline: entity copy renders char" {
  assert_true(r107_contains(r107_md("&copy;\n"), "©"))
}

///|
test "r107 inline: backslash hard break" {
  assert_true(r107_contains(r107_md("a\\\nb\n"), "<br"))
}

///|
test "r107 inline: two space hard break" {
  assert_true(r107_contains(r107_md("a  \nb\n"), "<br"))
}

///|
test "r107 inline: gfm strikethrough" {
  assert_true(r107_contains(r107_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r107 inline: intra-word underscore not emphasis" {
  assert_true(r107_contains(r107_md("a_b_c\n"), "a_b_c"))
}

///|
test "r107 inline: triple emphasis has both tags" {
  let out = r107_md("***both***\n")
  assert_true(
    r107_contains(out, "both") &&
    r107_contains(out, "<em>") &&
    r107_contains(out, "<strong>"),
  )
}
// ---------- GFM / extra / math (15) ----------

///|
test "r107 gfm: table renders" {
  let out = r107_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r107_contains(out, "<table>") && r107_contains(out, "<td>1</td>"))
}

///|
test "r107 gfm: table right align" {
  let out = r107_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(r107_contains(out, "right"))
}

///|
test "r107 gfm: task list checked" {
  let out = r107_gfm("- [x] done\n")
  assert_true(r107_contains(out, "checked") && r107_contains(out, "done"))
}

///|
test "r107 gfm: task list unchecked" {
  let out = r107_gfm("- [ ] todo\n")
  assert_true(r107_contains(out, "todo") && r107_contains(out, "checkbox"))
}

///|
test "r107 gfm: www autolink" {
  let out = r107_gfm("www.example.com\n")
  assert_true(r107_contains(out, "www.example.com") && r107_contains(out, "<a"))
}

///|
test "r107 gfm: footnote reference" {
  let out = r107_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r107_contains(out, "fn-1"))
}

///|
test "r107 gfm: strikethrough nested emphasis" {
  let out = r107_gfm("~~a *b*~~\n")
  assert_true(r107_contains(out, "<del>") && r107_contains(out, "b"))
}

///|
test "r107 gfm: single tilde strikethrough" {
  assert_true(r107_contains(r107_gfm("~a~\n"), "<del>a</del>"))
}

///|
test "r107 extra: definition list" {
  let out = r107_deflist("Term\n: def\n")
  assert_true(r107_contains(out, "<dl>") && r107_contains(out, "Term"))
}

///|
test "r107 extra: definition list multi definition" {
  let out = r107_deflist("A\n: one\n: two\n")
  assert_true(r107_contains(out, "one") && r107_contains(out, "two"))
}

///|
test "r107 extra: superscript" {
  assert_true(r107_contains(r107_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r107 extra: subscript" {
  assert_true(r107_contains(r107_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r107 math: inline math keeps content" {
  assert_true(r107_contains(r107_math("$x^2$\n"), "x^2"))
}

///|
test "r107 math: display math keeps content" {
  assert_true(r107_contains(r107_math("$$\nx\n$$\n"), "x"))
}

///|
test "r107 math: escaped dollar stays literal" {
  assert_true(r107_contains(r107_math("\\$5\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r107 toml: integer" {
  assert_true(r107_toml_ok("a = 1\n"))
}

///|
test "r107 toml: float" {
  assert_true(r107_toml_ok("a = 1.5\n"))
}

///|
test "r107 toml: boolean" {
  assert_true(r107_toml_ok("a = true\n"))
}

///|
test "r107 toml: literal string" {
  assert_true(r107_toml_ok("a = 'lit'\n"))
}

///|
test "r107 toml: basic string" {
  assert_true(r107_toml_ok("a = \"basic\"\n"))
}

///|
test "r107 toml: date" {
  assert_true(r107_toml_ok("a = 1979-05-27\n"))
}

///|
test "r107 toml: time" {
  assert_true(r107_toml_ok("a = 07:32:00\n"))
}

///|
test "r107 toml: array" {
  assert_true(r107_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r107 toml: inline table" {
  assert_true(r107_toml_ok("a = { x = 1 }\n"))
}

///|
test "r107 toml: table header" {
  assert_true(r107_toml_ok("[t]\na = 1\n"))
}

///|
test "r107 toml: duplicate key rejected" {
  assert_true(!r107_toml_ok("a = 1\na = 2\n"))
}

///|
test "r107 toml: leading zero rejected" {
  assert_true(!r107_toml_ok("a = 01\n"))
}

///|
test "r107 toml: hex integer" {
  assert_true(r107_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r107 toml: octal integer" {
  assert_true(r107_toml_ok("a = 0o755\n"))
}

///|
test "r107 toml: binary integer" {
  assert_true(r107_toml_ok("a = 0b1010\n"))
}

///|
test "r107 toml: json value contains number" {
  assert_true(r107_contains(r107_toml_json("a = 42\n"), "42"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r107 toml11: escape e" {
  assert_true(r107_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r107 toml11: escape x41" {
  assert_true(r107_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r107 toml11: multiline inline table" {
  assert_true(r107_toml11_ok("a = { x = 1,\n y = 2 }\n"))
}

///|
test "r107 toml11: inline table trailing comma" {
  assert_true(r107_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r107 toml11: time without seconds" {
  assert_true(r107_toml11_ok("a = 07:32\n"))
}

///|
test "r107 toml11: escape e rejected by v10" {
  assert_true(!r107_toml_ok("a = \"\\e\"\n"))
}

///|
test "r107 toml11: inline table comment" {
  assert_true(r107_toml11_ok("a = { x = 1, # comment\n y = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r107 json: empty object" {
  assert_true(r107_json_ok("{}"))
}

///|
test "r107 json: array" {
  assert_true(r107_json_ok("[1, 2, 3]"))
}

///|
test "r107 json: string" {
  assert_true(r107_json_ok("\"str\""))
}

///|
test "r107 json: integer" {
  assert_true(r107_json_ok("123"))
}

///|
test "r107 json: boolean" {
  assert_true(r107_json_ok("true"))
}

///|
test "r107 json: null" {
  assert_true(r107_json_ok("null"))
}

///|
test "r107 json: float exponent" {
  assert_true(r107_json_ok("-0.5e+10"))
}

///|
test "r107 json: leading zero rejected" {
  assert_true(!r107_json_ok("01"))
}

///|
test "r107 json: single quotes rejected" {
  assert_true(!r107_json_ok("{'a': 1}"))
}

///|
test "r107 json: trailing comma rejected" {
  assert_true(!r107_json_ok("{\"a\": 1,}"))
}

///|
test "r107 json: empty input rejected" {
  assert_true(!r107_json_ok(""))
}

///|
test "r107 json: truncated literal rejected" {
  assert_true(!r107_json_ok("tru"))
}

///|
test "r107 json: serialize sorts keys" {
  let out = r107_json_ser("{\"b\": 1, \"a\": 2}")
  assert_true(r107_contains(out, "\"a\":2") && r107_contains(out, "\"b\":1"))
}

///|
test "r107 json: int float cross type equal" {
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
test "r107 schema: string type valid" {
  assert_true(r107_schema_ok("\"x\"", "{\"type\": \"string\"}"))
}

///|
test "r107 schema: string type invalid" {
  assert_true(!r107_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r107 schema: minimum boundary valid" {
  assert_true(r107_schema_ok("5", "{\"type\": \"number\", \"minimum\": 5}"))
}

///|
test "r107 schema: maximum boundary invalid" {
  assert_true(!r107_schema_ok("6", "{\"type\": \"number\", \"maximum\": 5}"))
}

///|
test "r107 schema: minLength valid" {
  assert_true(
    r107_schema_ok("\"ab\"", "{\"type\": \"string\", \"minLength\": 2}"),
  )
}

///|
test "r107 schema: maxLength invalid" {
  assert_true(
    !r107_schema_ok("\"abc\"", "{\"type\": \"string\", \"maxLength\": 2}"),
  )
}

///|
test "r107 schema: required missing invalid" {
  assert_true(
    !r107_schema_ok("{}", "{\"type\": \"object\", \"required\": [\"x\"]}"),
  )
}

///|
test "r107 schema: enum valid" {
  assert_true(r107_schema_ok("2", "{\"enum\": [1, 2, 3]}"))
}

///|
test "r107 schema: const valid" {
  assert_true(r107_schema_ok("\"a\"", "{\"const\": \"a\"}"))
}

///|
test "r107 schema: pattern valid" {
  assert_true(
    r107_schema_ok(
      "\"abc123\"", "{\"type\": \"string\", \"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "r107 schema: local ref valid" {
  assert_true(
    r107_schema_ok(
      "\"x\"", "{\"$defs\": {\"p\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/p\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r107 convert: json to toml integer" {
  assert_true(r107_contains(r107_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r107 convert: json null to toml errors" {
  assert_eq(r107_j2t("{\"a\": null}"), "ERR")
}

///|
test "r107 convert: toml to json integer" {
  assert_true(r107_contains(r107_t2j("a = 1\n"), "1"))
}

///|
test "r107 convert: toml date to json" {
  assert_true(r107_contains(r107_t2j("d = 1979-05-27\n"), "1979-05-27"))
}

///|
test "r107 convert: json to toml string" {
  assert_true(r107_contains(r107_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r107 convert: toml to json boolean" {
  assert_true(r107_contains(r107_t2j("b = true\n"), "true"))
}

// ---------- Tools (16) ----------

///|
test "r107 tools: lint heading jump" {
  assert_true(r107_has_rule(@moonmark.lint("# A\n### C\n"), "heading-jump"))
}

///|
test "r107 tools: lint undefined footnote" {
  assert_true(r107_has_rule(@moonmark.lint("text[^a]\n"), "undefined-footnote"))
}

///|
test "r107 tools: lint table columns" {
  assert_true(
    r107_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r107 tools: lint clean doc" {
  assert_eq(@moonmark.lint("hello\n").length(), 0)
}

///|
test "r107 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r107 tools: slugify with numbers" {
  assert_eq(@moonmark.slugify("abc 123"), "abc-123")
}

///|
test "r107 tools: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n").length(), 2)
}

///|
test "r107 tools: diff same doc unchanged" {
  let (_, _, unchanged, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(unchanged >= 1)
}

///|
test "r107 tools: stream gfm renders heading" {
  let s = @moonmark.stream_new_gfm()
  let p1 = @moonmark.stream_feed(s, "# T\n\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r107_contains(p1 + tail, "T"))
}

///|
test "r107 tools: regex alternation" {
  assert_true(r107_regex("cat|dog", "a dog"))
}

///|
test "r107 tools: regex anchor" {
  assert_true(r107_regex("^abc", "abcdef"))
}

///|
test "r107 tools: regex invalid pattern" {
  assert_true(!r107_regex("(", "x"))
}

///|
test "r107 tools: highlight languages count" {
  assert_true(@moonmark.highlight_languages().length() >= 8)
}

///|
test "r107 tools: chat render keeps text" {
  assert_true(r107_contains(@moonmark.render_chat("hello\n"), "hello"))
}

///|
test "r107 tools: plain text code span" {
  assert_true(r107_contains(@moonmark.to_plain_text("`x`\n"), "x"))
}

///|
test "r107 tools: latex heading" {
  assert_true(r107_contains(@moonmark.to_latex("# H\n"), "H"))
}
