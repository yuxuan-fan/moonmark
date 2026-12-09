///|
/// Round-60 tests (small round): expand the suite past 3500 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat/slides).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 59's cases: setext/thematic breaks, fenced/indented
/// code, link/image titles, nested emphasis, code-span edges,
/// lazy quotes, loose lists, reference titles, intra-word
/// underscores, table alignment/escaped pipes, footnote refs,
/// deflist multi-def, display math, TOML array-of-tables/
/// radix/datetime edges, JSON surrogate/control-char/overflow
/// edges, schema length/pattern/items edges, conversion
/// inf/datetime edges and tool rules.
fn r60_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r60_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r60_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r60_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r60_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r60_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r60_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r60_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r60_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r60_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r60_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r60_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r60_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r60_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown (20) ----------

///|
test "r60 md: h1 exact" {
  assert_eq(r60_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r60 md: h2 setext exact" {
  assert_eq(r60_md("Two\n---\n"), "<h2>Two</h2>\n")
}

///|
test "r60 md: h1 setext exact" {
  assert_eq(r60_md("Two\n===\n"), "<h1>Two</h1>\n")
}

///|
test "r60 md: thematic break hr" {
  assert_true(r60_md("***\n").contains("<hr />"))
}

///|
test "r60 md: fenced code info string" {
  assert_true(r60_md("```moonbit\nx\n```\n").contains("language-moonbit"))
}

///|
test "r60 md: indented code block" {
  assert_true(r60_md("    code\n").contains("<pre><code>code"))
}

///|
test "r60 md: image with title" {
  assert_true(
    r60_md("![alt](/img.png \"Title\")\n").contains("title=\"Title\""),
  )
}

///|
test "r60 md: link with title" {
  assert_true(r60_md("[t](/u \"T\")\n").contains("title=\"T\""))
}

///|
test "r60 md: nested emphasis strong em" {
  let html = r60_md("***bold italic***\n")
  assert_true(html.contains("<strong>") && html.contains("<em>"))
}

///|
test "r60 md: double backtick code span" {
  assert_true(r60_md("``a ` b``\n").contains("<code>a ` b</code>"))
}

///|
test "r60 md: email autolink" {
  assert_true(r60_md("<a@b.com>\n").contains("mailto:"))
}

///|
test "r60 md: numeric entity is A" {
  assert_true(r60_md("&#65;\n").contains("A"))
}

///|
test "r60 md: blockquote lazy continuation" {
  assert_true(r60_md("> a\nb\n").contains("a\nb"))
}

///|
test "r60 md: loose list renders ul" {
  assert_true(r60_md("- a\n\n- b\n").contains("<ul>"))
}

///|
test "r60 md: reference link with title" {
  assert_true(r60_md("[a][r]\n\n[r]: /u \"T\"\n").contains("href=\"/u\""))
}

///|
test "r60 md: intra-word underscore not emphasis" {
  assert_true(r60_md("a_b_c\n").contains("a_b_c"))
}

///|
test "r60 md: escaped star literal" {
  assert_true(r60_md("foo \\* bar\n").contains("* bar"))
}

///|
test "r60 md: link inside heading" {
  assert_true(r60_md("# [x](/u)\n").contains("<h1><a href=\"/u\">x</a></h1>"))
}

///|
test "r60 md: inline html passthrough" {
  assert_true(r60_md("a <b>b</b> c\n").contains("<b>b</b>"))
}

///|
test "r60 md: empty document renders empty" {
  assert_eq(r60_md(""), "")
}

// ---------- GFM / extra / math (14) ----------

///|
test "r60 gfm: table center align" {
  assert_true(r60_gfm("| a |\n|:---:|\n| 1 |\n").contains("align=\"center\""))
}

///|
test "r60 gfm: table escaped pipe" {
  assert_true(r60_gfm("| a \\| b |\n|---|\n| 1 |\n").contains("a | b"))
}

///|
test "r60 gfm: task list uppercase X checked" {
  assert_true(r60_gfm("- [X] done\n").contains("checked"))
}

///|
test "r60 gfm: strikethrough nested emphasis" {
  let html = r60_gfm("~~*gone*~~\n")
  assert_true(html.contains("<del>") && html.contains("<em>"))
}

///|
test "r60 gfm: footnote two refs" {
  assert_true(r60_gfm("a[^n] b[^n]\n\n[^n]: note\n").contains("footnote"))
}

///|
test "r60 gfm: www autolink with path" {
  assert_true(r60_gfm("www.example.com/path\n").contains("href="))
}

///|
test "r60 gfm: email autolink extension" {
  assert_true(r60_gfm("a@b.com\n").contains("mailto:"))
}

///|
test "r60 extra: definition list multi def" {
  let html = r60_extra("Term\n: one\n: two\n")
  assert_true(html.contains("<dl>") && html.contains("<dd>"))
}

///|
test "r60 extra: superscript text" {
  assert_true(r60_extra("x^sup^\n").contains("<sup>sup</sup>"))
}

///|
test "r60 sub: subscript" {
  assert_true(r60_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r60 math: display math" {
  assert_true(r60_math("$$x^2$$\n").contains("math"))
}

///|
test "r60 math: escaped dollar stays literal" {
  assert_true(r60_math("\\$5 and \\$10\n").contains("$5"))
}

///|
test "r60 math: math inside code not parsed" {
  assert_true(r60_math("`$x$`\n").contains("<code>$x$</code>"))
}

///|
test "r60 gfm: tagfilter escapes style tag" {
  assert_true(r60_gfm("<style>x{}</style>\n").contains("&lt;style"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r60 toml: array of tables" {
  assert_true(r60_toml_ok("[[p]]\nname=\"a\"\n[[p]]\nname=\"b\"\n"))
}

///|
test "r60 toml: nested inline table" {
  assert_true(r60_toml_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r60 toml: datetime with offset" {
  assert_true(r60_toml_ok("d = 1979-05-27T07:32:00-08:00\n"))
}

///|
test "r60 toml: local time" {
  assert_true(r60_toml_ok("t = 07:32:00\n"))
}

///|
test "r60 toml: float with underscores" {
  assert_true(r60_toml_ok("a = 224_617.445\n"))
}

///|
test "r60 toml: octal integer" {
  assert_true(r60_toml_ok("a = 0o777\n"))
}

///|
test "r60 toml: binary integer" {
  assert_true(r60_toml_ok("a = 0b1010\n"))
}

///|
test "r60 toml: multiline literal string" {
  assert_true(r60_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r60 toml: quoted key with dot" {
  assert_true(r60_toml_ok("\"a.b\" = 1\n"))
}

///|
test "r60 toml: dotted key inside table" {
  assert_true(r60_toml_ok("[a]\nb.c = 1\n"))
}

///|
test "r60 toml: int64 max ok" {
  assert_true(r60_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r60 toml: int64 overflow rejected" {
  assert_true(!r60_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r60 toml: float inf" {
  assert_true(r60_toml_ok("a = inf\n"))
}

///|
test "r60 toml: float nan" {
  assert_true(r60_toml_ok("a = nan\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r60 toml11: escape e in multiline string" {
  assert_true(r60_toml11_ok("a = \"\"\"x\\ey\"\"\"\n"))
}

///|
test "r60 toml11: escape x41 in multiline string" {
  assert_true(r60_toml11_ok("a = \"\"\"\\x41\"\"\"\n"))
}

///|
test "r60 toml11: fractional seconds time" {
  assert_true(r60_toml11_ok("t = 07:32:00.999\n"))
}

///|
test "r60 toml11: inline table comment" {
  assert_true(r60_toml11_ok("a = {\n  x = 1, # comment\n  y = 2\n}\n"))
}

///|
test "r60 toml11: inline table newline no trailing comma" {
  assert_true(r60_toml11_ok("a = {\n  x = 1\n}\n"))
}

///|
test "r60 toml11: unicode escape" {
  assert_true(r60_toml11_ok("a = \"\\u00e9\"\n"))
}

///|
test "r60 toml11: x escape decodes to A in json" {
  assert_true(r60_toml11_json("a = \"\\x41\"\n").contains("\"A\""))
}

///|
test "r60 toml: v1.0 rejects inline table newline" {
  assert_true(!r60_toml_ok("a = {\n  x = 1\n}\n"))
}

// ---------- JSON (14) ----------

///|
test "r60 json: surrogate pair parses" {
  assert_true(r60_json_ok("\"\\ud83d\\ude00\""))
}

///|
test "r60 json: lone surrogate rejected" {
  assert_true(!r60_json_ok("\"\\ud800\""))
}

///|
test "r60 json: raw control char in string rejected" {
  assert_true(!r60_json_ok("\"a\tb\""))
}

///|
test "r60 json: 1e400 parses to inf" {
  assert_true(r60_json_ok("1e400"))
}

///|
test "r60 json: 1e400 serializes to null" {
  assert_eq(r60_json_ser("1e400"), "null")
}

///|
test "r60 json: negative zero serializes to 0" {
  assert_eq(r60_json_ser("-0"), "0")
}

///|
test "r60 json: escape roundtrip keeps backslash escapes" {
  assert_true(r60_json_ser("\"\\b\\f\\n\\r\\t\"").contains("\\b"))
}

///|
test "r60 json: trailing whitespace ok" {
  assert_true(r60_json_ok("  [1]  \n"))
}

///|
test "r60 json: trailing garbage rejected" {
  assert_true(!r60_json_ok("[1] x"))
}

///|
test "r60 json: empty string key" {
  assert_eq(r60_json_ser("{\"\": 1}"), "{\"\":1}")
}

///|
test "r60 json: nested empty containers" {
  assert_eq(r60_json_ser("{\"a\": [[], {}]}"), "{\"a\":[[],{}]}")
}

///|
test "r60 json: unicode escapes decode to AB" {
  assert_eq(r60_json_ser("\"\\u0041\\u0042\""), "\"AB\"")
}

///|
test "r60 json: int beyond int64 parses as float" {
  assert_true(r60_json_ok("9223372036854775808"))
}

///|
test "r60 json: deep nesting ten levels" {
  assert_true(r60_json_ok("[[[[[[[[[[1]]]]]]]]]]"))
}

// ---------- JSON Schema (12) ----------

///|
test "r60 schema: type array accepts string" {
  assert_true(r60_schema_ok("\"x\"", "{\"type\": [\"string\", \"null\"]}"))
}

///|
test "r60 schema: minLength below fails" {
  assert_true(!r60_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r60 schema: maxLength above fails" {
  assert_true(!r60_schema_ok("\"abcd\"", "{\"maxLength\": 3}"))
}

///|
test "r60 schema: pattern match" {
  assert_true(r60_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r60 schema: minItems below fails" {
  assert_true(!r60_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r60 schema: maxItems above fails" {
  assert_true(!r60_schema_ok("[1,2,3]", "{\"maxItems\": 2}"))
}

///|
test "r60 schema: uniqueItems duplicate fails" {
  assert_true(!r60_schema_ok("[1,1]", "{\"uniqueItems\": true}"))
}

///|
test "r60 schema: oneOf both match fails" {
  assert_true(
    !r60_schema_ok("5", "{\"oneOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r60 schema: not passes when inner fails" {
  assert_true(r60_schema_ok("5", "{\"not\": {\"minimum\": 10}}"))
}

///|
test "r60 schema: if then passes" {
  assert_true(
    r60_schema_ok(
      "5", "{\"if\": {\"minimum\": 1}, \"then\": {\"maximum\": 10}}",
    ),
  )
}

///|
test "r60 schema: local ref resolves" {
  assert_true(
    r60_schema_ok(
      "5", "{\"$defs\": {\"pos\": {\"minimum\": 1}}, \"$ref\": \"#/$defs/pos\"}",
    ),
  )
}

///|
test "r60 schema: boolean false schema rejects" {
  assert_true(!r60_schema_ok("5", "false"))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r60 conv: json float to toml" {
  assert_true(r60_j2t("{\"a\": 1.5}").contains("1.5"))
}

///|
test "r60 conv: toml bool to json" {
  assert_true(r60_t2j("a = true\n").contains("true"))
}

///|
test "r60 conv: toml array to json" {
  assert_true(r60_t2j("a = [1, 2]\n").contains("1"))
}

///|
test "r60 conv: json nested object to toml table" {
  assert_true(r60_j2t("{\"a\": {\"b\": 1}}").contains("[a]"))
}

///|
test "r60 conv: toml inf to json rejected" {
  assert_eq(r60_t2j("a = inf\n"), "ERR")
}

///|
test "r60 conv: json inf writes inf to toml" {
  assert_true(r60_j2t("{\"a\": 1e400}").contains("inf"))
}

///|
test "r60 conv: toml quoted string to json" {
  assert_true(r60_t2j("a = \"say \\\"hi\\\"\"\n").contains("hi"))
}

///|
test "r60 conv: json unicode string to toml" {
  assert_true(r60_j2t("{\"s\": \"\\u00e9\"}").contains("é"))
}

// ---------- Tools (12) ----------

///|
test "r60 tool: lint unclosed code fence" {
  assert_true(
    r60_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r60 tool: lint undefined footnote" {
  assert_true(r60_has_rule(@moonmark.lint("[^a]\n"), "undefined-footnote"))
}

///|
test "r60 tool: lint table columns mismatch" {
  // The delimiter row must match the header cell count or the
  // block is not a table at all; the mismatch is in the body row.
  assert_true(
    r60_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r60 tool: lint report clean says no issues" {
  assert_true(
    @moonmark.lint_report("# A\n\ntext\n").contains("no issues found"),
  )
}

///|
test "r60 tool: toc two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r60 tool: render toc contains heading" {
  let html = @moonmark.render_toc(@moonmark.table_of_contents("# A\n"))
  assert_true(html.contains("A"))
}

///|
test "r60 tool: search index non empty" {
  assert_true(@moonmark.search_index("# A\n\ntext\n").length() >= 1)
}

///|
test "r60 tool: render page has title and heading" {
  let html = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(html.contains("My Title") && html.contains("<h1>Hi</h1>"))
}

///|
test "r60 tool: render slides splits at thematic break" {
  let slides = @moonmark.render_slides(
    "# A\n\n---\n\n# B\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
}

///|
test "r60 tool: highlight moonbit code has spans" {
  let html = @moonmark.highlight_code("fn main() {}\n".to_array(), "moonbit")
  assert_true(html.contains("<span") && html.contains("main"))
}

///|
test "r60 tool: diff removed line counted" {
  let (_, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nold\n", "# A\n"),
  )
  assert_eq(removed, 1)
}

///|
test "r60 tool: analyze headings counted" {
  let a = @moonmark.analyze_document("# A\n\n## B\n")
  assert_eq(a.headings, 2)
}
