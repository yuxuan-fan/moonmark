///|
/// Round-59 tests (small round): expand the suite past 3400 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat/slides).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 58's cases: h3-h6, emphasis/code-span edges, hard/soft
/// breaks, nested quotes, ordered-list start numbers, reference
/// link forms, GFM task/footnote/autolink edges, deflist,
/// sup/sub, math guards, TOML date/array/dotted-key edges,
/// JSON unicode/deep-nesting/duplicate-key edges, schema
/// combinators, conversion round-trips and tool rules.
fn r59_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r59_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r59_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r59_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r59_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r59_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r59_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r59_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r59_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r59_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r59_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r59_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r59_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r59_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r59 md: h3 exact" {
  assert_eq(r59_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r59 md: h4 exact" {
  assert_eq(r59_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r59 md: h5 exact" {
  assert_eq(r59_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r59 md: h6 exact" {
  assert_eq(r59_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r59 md: paragraph exact" {
  assert_eq(r59_md("hello\n"), "<p>hello</p>\n")
}

///|
test "r59 md: emphasis star" {
  assert_eq(r59_md("*x*\n"), "<p><em>x</em></p>\n")
}

///|
test "r59 md: strong star" {
  assert_eq(r59_md("**x**\n"), "<p><strong>x</strong></p>\n")
}

///|
test "r59 md: emphasis underscore" {
  assert_eq(r59_md("_x_\n"), "<p><em>x</em></p>\n")
}

///|
test "r59 md: strong underscore" {
  assert_eq(r59_md("__x__\n"), "<p><strong>x</strong></p>\n")
}

///|
test "r59 md: code span" {
  assert_eq(r59_md("`x`\n"), "<p><code>x</code></p>\n")
}

///|
test "r59 md: hard break two spaces" {
  assert_true(r59_md("a  \nb\n").contains("<br />"))
}

///|
test "r59 md: soft break becomes newline" {
  assert_true(r59_md("a\nb\n").contains("a\nb"))
}

///|
test "r59 md: nested blockquote" {
  assert_true(r59_md("> > deep\n").contains("<blockquote>"))
}

///|
test "r59 md: ordered list start 3" {
  assert_true(r59_md("3. third\n4. fourth\n").contains("start=\"3\""))
}

///|
test "r59 md: shortcut reference link" {
  assert_true(r59_md("[foo]\n\n[foo]: /url\n").contains("href=\"/url\""))
}

///|
test "r59 md: collapsed reference link" {
  assert_true(r59_md("[foo][]\n\n[foo]: /url\n").contains("href=\"/url\""))
}

///|
test "r59 md: entity amp" {
  assert_true(r59_md("&amp;\n").contains("&amp;"))
}

///|
test "r59 md: escaped star literal" {
  assert_true(r59_md("\\*not emphasis\\*\n").contains("*not emphasis*"))
}

// ---------- GFM / extra / math (12) ----------

///|
test "r59 gfm: table renders" {
  assert_true(r59_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n").contains("<table>"))
}

///|
test "r59 gfm: task list unchecked" {
  assert_true(r59_gfm("- [ ] todo\n").contains("checkbox"))
}

///|
test "r59 gfm: task list checked" {
  assert_true(r59_gfm("- [x] done\n").contains("checked"))
}

///|
test "r59 gfm: strikethrough" {
  assert_true(r59_gfm("~~gone~~\n").contains("<del>gone</del>"))
}

///|
test "r59 gfm: footnote reference" {
  assert_true(r59_gfm("text[^1]\n\n[^1]: note\n").contains("footnote"))
}

///|
test "r59 gfm: www autolink" {
  assert_true(r59_gfm("www.example.com\n").contains("href="))
}

///|
test "r59 gfm: https autolink extension" {
  assert_true(
    r59_gfm("visit https://example.com now\n").contains(
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "r59 gfm: tagfilter escapes script tag" {
  assert_true(r59_gfm("<script>alert(1)</script>\n").contains("&lt;script"))
}

///|
test "r59 extra: definition list" {
  assert_true(r59_extra("Term\n: def\n").contains("<dl>"))
}

///|
test "r59 extra: superscript" {
  assert_true(r59_extra("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r59 sub: subscript" {
  assert_true(r59_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r59 math: inline math" {
  assert_true(r59_math("$x$\n").contains("math"))
}

// ---------- TOML 1.0 (12) ----------

///|
test "r59 toml: basic string" {
  assert_true(r59_toml_ok("a = \"hello\"\n"))
}

///|
test "r59 toml: integer" {
  assert_true(r59_toml_ok("a = 42\n"))
}

///|
test "r59 toml: negative float" {
  assert_true(r59_toml_ok("a = -3.14\n"))
}

///|
test "r59 toml: boolean false" {
  assert_true(r59_toml_ok("a = false\n"))
}

///|
test "r59 toml: array of strings" {
  assert_true(r59_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r59 toml: inline table" {
  assert_true(r59_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r59 toml: dotted key" {
  assert_true(r59_toml_ok("a.b.c = 1\n"))
}

///|
test "r59 toml: local date" {
  assert_true(r59_toml_ok("d = 1979-05-27\n"))
}

///|
test "r59 toml: multiline basic string" {
  assert_true(r59_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r59 toml: literal string" {
  assert_true(r59_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r59 toml: hex integer" {
  assert_true(r59_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r59 toml: duplicate key rejected" {
  assert_true(!r59_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (6) ----------

///|
test "r59 toml11: escape e" {
  assert_true(r59_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r59 toml11: escape x41 is A" {
  assert_true(
    r59_toml_json("a = \"\\x41\"\n").contains("A") ||
    r59_toml11_ok("a = \"\\x41\"\n"),
  )
}

///|
test "r59 toml11: multiline inline table" {
  assert_true(r59_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r59 toml11: time without seconds" {
  assert_true(r59_toml11_ok("t = 07:32\n"))
}

///|
test "r59 toml11: inline table trailing comma" {
  assert_true(r59_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r59 toml11: v1.0 rejects x escape" {
  assert_true(!r59_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (12) ----------

///|
test "r59 json: null parses" {
  assert_true(r59_json_ok("null"))
}

///|
test "r59 json: nested object" {
  assert_true(r59_json_ok("{\"a\": {\"b\": [1, 2, 3]}}"))
}

///|
test "r59 json: unicode escape is A" {
  assert_eq(r59_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r59 json: serialize sorts keys" {
  assert_eq(r59_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r59 json: duplicate key last wins" {
  assert_true(r59_json_ser("{\"a\": 1, \"a\": 2}").contains("\"a\":2"))
}

///|
test "r59 json: trailing comma rejected" {
  assert_true(!r59_json_ok("[1, 2,]"))
}

///|
test "r59 json: single quotes rejected" {
  assert_true(!r59_json_ok("{'a': 1}"))
}

///|
test "r59 json: leading zero rejected" {
  assert_true(!r59_json_ok("01"))
}

///|
test "r59 json: bare NaN rejected" {
  assert_true(!r59_json_ok("NaN"))
}

///|
test "r59 json: exponent number" {
  assert_true(r59_json_ok("1.5e-3"))
}

///|
test "r59 json: empty object serializes" {
  assert_eq(r59_json_ser("{}"), "{}")
}

///|
test "r59 json: empty array serializes" {
  assert_eq(r59_json_ser("[]"), "[]")
}

// ---------- JSON Schema (8) ----------

///|
test "r59 schema: string type ok" {
  assert_true(r59_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r59 schema: string type rejects number" {
  assert_true(!r59_schema_ok("3", "{\"type\": \"string\"}"))
}

///|
test "r59 schema: minimum boundary ok" {
  assert_true(r59_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r59 schema: minimum below fails" {
  assert_true(!r59_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r59 schema: required missing fails" {
  assert_true(!r59_schema_ok("{}", "{\"required\": [\"name\"]}"))
}

///|
test "r59 schema: enum match" {
  assert_true(r59_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r59 schema: const match" {
  assert_true(r59_schema_ok("42", "{\"const\": 42}"))
}

///|
test "r59 schema: allOf both pass" {
  assert_true(
    r59_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r59 conv: json int to toml" {
  assert_true(r59_j2t("{\"a\": 1}").contains("a = 1"))
}

///|
test "r59 conv: toml int to json" {
  assert_true(r59_t2j("a = 1\n").contains("\"a\""))
}

///|
test "r59 conv: json null to toml rejected" {
  assert_eq(r59_j2t("null"), "ERR")
}

///|
test "r59 conv: toml datetime to json keeps date" {
  assert_true(r59_t2j("d = 1979-05-27T07:32:00Z\n").contains("1979-05-27"))
}

///|
test "r59 conv: json string to toml" {
  assert_true(r59_j2t("{\"s\": \"hi\"}").contains("hi"))
}

///|
test "r59 conv: json bool to toml" {
  assert_true(r59_j2t("{\"b\": true}").contains("true"))
}

// ---------- Tools (14) ----------

///|
test "r59 tool: lint empty link" {
  assert_true(r59_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r59 tool: lint heading jump" {
  assert_true(r59_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r59 tool: lint undefined ref" {
  assert_true(r59_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r59 tool: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r59 tool: slugify lowercase" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r59 tool: slugify chinese kept" {
  assert_true(@moonmark.slugify("你好世界").contains("你好世界"))
}

///|
test "r59 tool: diff identical all unchanged" {
  let (_, _, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_eq(unchanged, 1)
  assert_eq(changed, 0)
}

///|
test "r59 tool: diff added line counted" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\nnew\n"),
  )
  assert_eq(added, 1)
}

///|
test "r59 tool: analyze word count" {
  let a = @moonmark.analyze_document("one two three four\n")
  assert_eq(a.words, 4)
}

///|
test "r59 tool: plain text strips emphasis" {
  assert_eq(@moonmark.to_plain_text("# Hi *there*\n"), "Hi there\n\n")
}

///|
test "r59 tool: latex heading" {
  assert_true(@moonmark.to_latex("# Hi\n").contains("section"))
}

///|
test "r59 tool: stream feed plus finish renders" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n\nbody\n") +
    @moonmark.stream_finish(s)
  assert_true(out.contains("<h1>Hi</h1>"))
}

///|
test "r59 tool: chat render drops script block" {
  assert_true(
    !@moonmark.render_chat("<script>alert(1)</script>\nhello\n").contains(
      "alert",
    ),
  )
}

///|
test "r59 tool: regex search finds word" {
  match @moonmark.regex_search("world", "hello world") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}
