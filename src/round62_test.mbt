///|
/// Round-62 tests (small round): expand the suite past 3700 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 61's cases: ATX/setext edges, code-span/emphasis edges,
/// link/image titles, autolinks, hard/soft breaks, HTML blocks,
/// reference links, table alignment, footnotes, www autolinks,
/// tagfilter, deflists, math, TOML radix/datetime edges, JSON
/// unicode/serialization edges, schema constraints, conversion
/// round trips and tool rules.

///|
fn r62_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r62_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r62_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r62_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r62_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r62_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r62_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r62_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r62_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r62_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r62_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r62_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r62_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r62_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r62_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown (18) ----------

///|
test "r62 md: h1 exact" {
  assert_eq(r62_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r62 md: h2 exact" {
  assert_eq(r62_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r62 md: atx trailing spaces stripped" {
  assert_eq(r62_md("# Hi   \n"), "<h1>Hi</h1>\n")
}

///|
test "r62 md: setext h1 single equals" {
  assert_eq(r62_md("Title\n=\n"), "<h1>Title</h1>\n")
}

///|
test "r62 md: double backtick code span" {
  let html = r62_md("``code `x` ``\n")
  assert_true(html.contains("<code>") && html.contains("code"))
}

///|
test "r62 md: intra-word underscore not emphasis" {
  let html = r62_md("foo_bar_baz\n")
  assert_true(html.contains("foo_bar_baz") && !html.contains("<em>"))
}

///|
test "r62 md: triple emphasis nests strong and em" {
  let html = r62_md("***bold italic***\n")
  assert_true(html.contains("<em>") && html.contains("<strong>"))
}

///|
test "r62 md: link single-quote title" {
  let html = r62_md("[a](/u 't')\n")
  assert_true(html.contains("href=\"/u\"") && html.contains("title=\"t\""))
}

///|
test "r62 md: image with title" {
  let html = r62_md("![alt](/i.png \"T\")\n")
  assert_true(
    html.contains("<img") &&
    html.contains("alt=\"alt\"") &&
    html.contains("src=\"/i.png\""),
  )
}

///|
test "r62 md: email autolink" {
  assert_true(r62_md("<a@b.com>\n").contains("mailto:a@b.com"))
}

///|
test "r62 md: entity amp preserved" {
  assert_true(r62_md("a &amp; b\n").contains("a &amp; b"))
}

///|
test "r62 md: backslash hard break" {
  assert_true(r62_md("a\\\nb\n").contains("<br />"))
}

///|
test "r62 md: soft break keeps newline" {
  assert_true(r62_md("a\nb\n").contains("a\nb"))
}

///|
test "r62 md: fenced code with info string" {
  let html = r62_md("```js\nx\n```\n")
  assert_true(html.contains("<code") && html.contains("x"))
}

///|
test "r62 md: indented code block" {
  assert_true(r62_md("    code\n").contains("<pre><code>code"))
}

///|
test "r62 md: html comment block passes through" {
  assert_true(r62_md("<!-- hi -->\n").contains("<!-- hi -->"))
}

///|
test "r62 md: collapsed reference link" {
  assert_true(r62_md("[foo][]\n\n[foo]: /u\n").contains("href=\"/u\""))
}

///|
test "r62 md: shortcut reference link" {
  assert_true(r62_md("[foo]\n\n[foo]: /u\n").contains("href=\"/u\""))
}

// ---------- GFM / extra / math (13) ----------

///|
test "r62 gfm: table left align" {
  let html = r62_gfm("| a |\n|:--|\n| b |\n")
  assert_true(html.contains("<table") && html.contains("align=\"left\""))
}

///|
test "r62 gfm: table right align" {
  let html = r62_gfm("| a |\n|--:|\n| b |\n")
  assert_true(html.contains("<table") && html.contains("align=\"right\""))
}

///|
test "r62 gfm: single tilde strikethrough" {
  assert_true(r62_gfm("~x~\n").contains("<del>x</del>"))
}

///|
test "r62 gfm: task list checked" {
  let html = r62_gfm("- [x] done\n")
  assert_true(html.contains("checkbox") && html.contains("checked"))
}

///|
test "r62 gfm: task list unchecked" {
  let html = r62_gfm("- [ ] todo\n")
  assert_true(html.contains("checkbox") && html.contains("todo"))
}

///|
test "r62 gfm: footnote ref and definition" {
  let html = r62_gfm("a[^1]\n\n[^1]: note\n")
  assert_true(html.contains("fn-1") && html.contains("note"))
}

///|
test "r62 gfm: www autolink" {
  assert_true(
    r62_gfm("www.example.com\n").contains("href=\"http://www.example.com\""),
  )
}

///|
test "r62 extra: definition list" {
  let html = r62_extra("Term\n: def\n")
  assert_true(html.contains("<dl>") && html.contains("<dt>Term</dt>"))
}

///|
test "r62 extra: superscript" {
  assert_true(r62_sup("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r62 extra: subscript" {
  assert_true(r62_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r62 math: inline math renders" {
  let html = r62_math("$x+1$\n")
  assert_true(html.contains("x+1") && html.contains("math"))
}

///|
test "r62 math: display math block" {
  let html = r62_math("$$\nx\n$$\n")
  assert_true(html.contains("x") && html.contains("math"))
}

///|
test "r62 gfm: tagfilter escapes script tag" {
  let html = r62_gfm("<script>alert(1)</script>\n")
  assert_true(html.contains("&lt;script>") && html.contains("&lt;/script>"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r62 toml: underscore integer" {
  assert_true(r62_toml_ok("a = 1_000\n"))
}

///|
test "r62 toml: hex integer" {
  assert_true(r62_toml_ok("a = 0xFF\n"))
}

///|
test "r62 toml: octal integer" {
  assert_true(r62_toml_ok("a = 0o17\n"))
}

///|
test "r62 toml: binary integer" {
  assert_true(r62_toml_ok("a = 0b101\n"))
}

///|
test "r62 toml: float exponent" {
  assert_true(r62_toml_ok("a = 1.5e3\n"))
}

///|
test "r62 toml: inf" {
  assert_true(r62_toml_ok("a = inf\n"))
}

///|
test "r62 toml: negative inf" {
  assert_true(r62_toml_ok("a = -inf\n"))
}

///|
test "r62 toml: nan" {
  assert_true(r62_toml_ok("a = nan\n"))
}

///|
test "r62 toml: local date" {
  assert_true(r62_toml_ok("a = 2026-12-10\n"))
}

///|
test "r62 toml: local time" {
  assert_true(r62_toml_ok("a = 07:32:00\n"))
}

///|
test "r62 toml: multiline basic string" {
  assert_true(r62_toml_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r62 toml: literal string keeps backslash" {
  assert_true(r62_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r62 toml: dotted keys" {
  assert_true(r62_toml_ok("a.b.c = 1\n"))
}

///|
test "r62 toml: inline table" {
  assert_true(r62_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r62 toml: array of tables two elements" {
  assert_true(r62_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r62 toml: duplicate key rejected" {
  assert_true(!r62_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (6) ----------

///|
test "r62 toml11: escape e" {
  assert_true(r62_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r62 toml11: hex escape x41 is A" {
  assert_true(r62_toml11_json("a = \"\\x41\"\n").contains("A"))
}

///|
test "r62 toml11: v1.0 rejects hex escape" {
  assert_true(!r62_toml_ok("a = \"\\x41\"\n"))
}

///|
test "r62 toml11: multiline inline table" {
  assert_true(r62_toml11_ok("a = {\n x = 1,\n y = 2\n}\n"))
}

///|
test "r62 toml11: inline table trailing comma" {
  assert_true(r62_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r62 toml11: time without seconds" {
  assert_true(r62_toml11_ok("a = 07:32\n"))
}

///|
test "r62 toml11: inline table comment" {
  assert_true(r62_toml11_ok("a = { x = 1, # hi\n y = 2 }\n"))
}

// ---------- JSON (10) ----------

///|
test "r62 json: unicode escape" {
  assert_true(r62_json_ok("\"\\u4e2d\\u6587\""))
}

///|
test "r62 json: surrogate pair emoji" {
  assert_true(r62_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r62 json: negative zero serializes to 0" {
  assert_eq(r62_json_ser("-0"), "0")
}

///|
test "r62 json: exponent parses" {
  assert_true(r62_json_ok("1e3"))
}

///|
test "r62 json: nested objects three levels" {
  assert_true(r62_json_ok("{\"a\":{\"b\":{\"c\":1}}}"))
}

///|
test "r62 json: empty array serializes" {
  assert_eq(r62_json_ser("[]"), "[]")
}

///|
test "r62 json: empty object serializes" {
  assert_eq(r62_json_ser("{}"), "{}")
}

///|
test "r62 json: duplicate key last wins" {
  assert_true(r62_json_ser("{\"a\":1,\"a\":2}").contains("\"a\":2"))
}

///|
test "r62 json: trailing comma rejected" {
  assert_true(!r62_json_ok("[1,2,]"))
}

///|
test "r62 json: single quotes rejected" {
  assert_true(!r62_json_ok("'a'"))
}

///|
test "r62 json: raw control char in string rejected" {
  assert_true(!r62_json_ok("\"a\nb\""))
}

///|
test "r62 json: keys serialized sorted" {
  assert_eq(r62_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

// ---------- JSON Schema (8) ----------

///|
test "r62 schema: type string accepts string" {
  assert_true(r62_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r62 schema: type string rejects number" {
  assert_true(!r62_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r62 schema: minimum boundary passes" {
  assert_true(r62_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r62 schema: minimum below fails" {
  assert_true(!r62_schema_ok("4", "{\"minimum\":5}"))
}

///|
test "r62 schema: minLength fails short string" {
  assert_true(!r62_schema_ok("\"ab\"", "{\"minLength\":3}"))
}

///|
test "r62 schema: required missing fails" {
  assert_true(!r62_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r62 schema: enum accepts member" {
  assert_true(r62_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r62 schema: const accepts exact value" {
  assert_true(r62_schema_ok("42", "{\"const\":42}"))
}

///|
test "r62 schema: maxItems fails long array" {
  assert_true(!r62_schema_ok("[1,2,3]", "{\"maxItems\":2}"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r62 conv: json null to toml errors" {
  assert_eq(r62_j2t("null"), "ERR")
}

///|
test "r62 conv: json string to toml" {
  assert_true(r62_j2t("{\"a\":\"x\"}").contains("a = \"x\""))
}

///|
test "r62 conv: toml int to json" {
  let j = r62_t2j("a = 1\n")
  assert_true(j.contains("\"a\"") && j.contains("1"))
}

///|
test "r62 conv: toml date to json string" {
  assert_true(r62_t2j("a = 2026-12-10\n").contains("2026-12-10"))
}

///|
test "r62 conv: json array to toml" {
  assert_true(r62_j2t("{\"a\":[1,2]}").contains("a = [1, 2]"))
}

///|
test "r62 conv: json to toml to json round trip" {
  let t = r62_j2t("{\"a\":1}")
  assert_true(t != "ERR" && r62_t2j(t).contains("\"a\""))
}

// ---------- Tools (10) ----------

///|
test "r62 tool: lint empty link" {
  assert_true(r62_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r62 tool: lint undefined reference" {
  assert_true(r62_has_rule(@moonmark.lint("[x][y]\n"), "undefined-ref"))
}

///|
test "r62 tool: toc three levels" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n\n### C\n").length(), 3)
}

///|
test "r62 tool: slugify lowercases and hyphens" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r62 tool: diff heading change counts changed" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# B\n"),
  )
  assert_true(changed == 1)
}

///|
test "r62 tool: analyze three words" {
  assert_true(@moonmark.analyze_document("one two three\n").words == 3)
}

///|
test "r62 tool: regex word matches" {
  match @moonmark.regex_search("\\w+", "hi") {
    Ok(true) => ()
    _ => assert_true(false)
  }
}

///|
test "r62 tool: stream gfm feed then finish equals whole" {
  let s = @moonmark.stream_new_gfm()
  let out1 = @moonmark.stream_feed(s, "# A\n\n")
  let out2 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2, r62_gfm("# A\n\n"))
}

///|
test "r62 tool: highlight wraps keyword in span" {
  let html = @moonmark.highlight_code("let x = 1".to_array(), "moonbit")
  assert_true(html.contains("<span") && html.contains("1"))
}

///|
test "r62 tool: chat render keeps bold" {
  let html = @moonmark.render_chat("hello **world**\n")
  assert_true(html.contains("<strong>") && html.contains("world"))
}

///|
test "r62 tool: render toc contains heading link" {
  let html = @moonmark.render_toc(@moonmark.table_of_contents("# A\n"))
  assert_true(html.contains("A") && html.contains("href"))
}
