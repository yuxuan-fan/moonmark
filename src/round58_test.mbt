///|
/// Round-58 tests (small round): expand the suite past 3300 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat/slides).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 57's cases: h1/h2/hr exact forms, fenced/indented code
/// edges, link/image title forms, autolink email, entities,
/// escapes, nested emphasis, GFM table/task/footnote edges,
/// deflist multi-definition, math guards, TOML numeric/date
/// forms and 1.1 escapes, JSON number/string edges, schema
/// combinators, conversion round-trips and tool rules.
fn r58_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r58_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r58_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r58_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r58_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r58_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r58_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r58_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r58_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r58_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r58_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r58_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r58_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r58_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r58 md: h1 exact" {
  assert_eq(r58_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r58 md: h2 exact" {
  assert_eq(r58_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r58 md: hr asterisks" {
  assert_eq(r58_md("***\n"), "<hr />\n")
}

///|
test "r58 md: hr dashes" {
  assert_eq(r58_md("---\n"), "<hr />\n")
}

///|
test "r58 md: setext h1" {
  assert_eq(r58_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r58 md: fenced code with info string" {
  assert_true(
    r58_md("```rust\nlet x = 1;\n```\n").contains(
      "<code class=\"language-rust\">",
    ),
  )
}

///|
test "r58 md: indented code block" {
  assert_true(
    r58_md("    code here\n").contains("<pre><code>code here\n</code></pre>"),
  )
}

///|
test "r58 md: link with title" {
  assert_true(
    r58_md("[text](https://example.com \"Title\")\n").contains(
      "title=\"Title\"",
    ),
  )
}

///|
test "r58 md: image with empty alt" {
  assert_true(r58_md("![](pic.png)\n").contains("alt=\"\""))
}

///|
test "r58 md: autolink email" {
  assert_true(
    r58_md("<user@example.com>\n").contains("mailto:user@example.com"),
  )
}

///|
test "r58 md: entity amp" {
  assert_true(r58_md("a &amp; b\n").contains("a &amp; b"))
}

///|
test "r58 md: escape asterisk" {
  assert_true(r58_md("\\*not emphasis\\*\n").contains("*not emphasis*"))
}

///|
test "r58 md: nested emphasis strong in em" {
  assert_true(
    r58_md("*a **b** c*\n").contains("<em>a <strong>b</strong> c</em>"),
  )
}

///|
test "r58 md: code span with backtick inside" {
  assert_true(r58_md("``code ` tick``\n").contains("<code>code ` tick</code>"))
}

///|
test "r58 md: blockquote with heading" {
  assert_true(r58_md("> # Head\n").contains("<blockquote>\n<h1>Head</h1>"))
}

///|
test "r58 md: ordered list start 3" {
  assert_true(r58_md("3. third\n4. fourth\n").contains("start=\"3\""))
}

///|
test "r58 md: two paragraphs separated" {
  let out = r58_md("one\n\ntwo\n")
  assert_true(out.contains("<p>one</p>") && out.contains("<p>two</p>"))
}

///|
test "r58 md: link reference case insensitive" {
  let out = r58_md("[TEXT][REF]\n\n[ref]: /url\n")
  assert_true(out.contains("href=\"/url\""))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r58 gfm: table left align" {
  assert_true(r58_gfm("| a |\n| :--- |\n| b |\n").contains("align=\"left\""))
}

///|
test "r58 gfm: table right align" {
  assert_true(r58_gfm("| a |\n| ---: |\n| b |\n").contains("align=\"right\""))
}

///|
test "r58 gfm: task list unchecked" {
  assert_true(r58_gfm("- [ ] todo\n").contains("type=\"checkbox\""))
}

///|
test "r58 gfm: task list checked" {
  assert_true(r58_gfm("- [x] done\n").contains("checked"))
}

///|
test "r58 gfm: single tilde strikethrough" {
  assert_true(r58_gfm("~gone~\n").contains("<del>gone</del>"))
}

///|
test "r58 gfm: footnote renders section" {
  let out = r58_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(out.contains("footnote") || out.contains("fn"))
}

///|
test "r58 gfm: autolink www" {
  assert_true(
    r58_gfm("see www.example.com now\n").contains(
      "href=\"http://www.example.com\"",
    ),
  )
}

///|
test "r58 extra: deflist renders dl" {
  assert_true(r58_extra("Term\n: definition\n").contains("<dl>"))
}

///|
test "r58 extra: deflist multi definition" {
  let out = r58_extra("Term\n: first\n: second\n")
  assert_true(out.contains("first") && out.contains("second"))
}

///|
test "r58 extra: superscript" {
  assert_true(r58_extra("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r58 sub: subscript" {
  assert_true(r58_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r58 math: inline math" {
  assert_true(r58_math("$x+1$\n").contains("math"))
}

///|
test "r58 math: dollar amount preserved" {
  assert_true(r58_math("$5 and $10\n").contains("$5"))
}

///|
test "r58 gfm: tagfilter drops script tag" {
  assert_false(r58_gfm("<script>alert(1)</script>\n").contains("<script>"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r58 toml: underscore integer" {
  assert_true(r58_toml_ok("n = 1_000_000\n"))
}

///|
test "r58 toml: hex integer" {
  assert_true(r58_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r58 toml: octal integer" {
  assert_true(r58_toml_ok("n = 0o755\n"))
}

///|
test "r58 toml: binary integer" {
  assert_true(r58_toml_ok("n = 0b1010\n"))
}

///|
test "r58 toml: float exponent" {
  assert_true(r58_toml_ok("f = 1.5e10\n"))
}

///|
test "r58 toml: inf and nan" {
  assert_true(r58_toml_ok("a = inf\nb = nan\n"))
}

///|
test "r58 toml: nested array" {
  assert_true(r58_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r58 toml: inline table" {
  assert_true(r58_toml_ok("p = { x = 1, y = 2 }\n"))
}

///|
test "r58 toml: dotted key" {
  assert_true(r58_toml_ok("a.b.c = 1\n"))
}

///|
test "r58 toml: multiline basic string" {
  assert_true(r58_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r58 toml: literal string" {
  assert_true(r58_toml_ok("s = 'C:\\path\\to'\n"))
}

///|
test "r58 toml: local date" {
  assert_true(r58_toml_ok("d = 2026-12-10\n"))
}

///|
test "r58 toml: duplicate key rejected" {
  assert_false(r58_toml_ok("a = 1\na = 2\n"))
}

///|
test "r58 toml: leading zero integer rejected" {
  assert_false(r58_toml_ok("n = 01\n"))
}

///|
test "r58 toml: json output contains key" {
  assert_true(r58_toml_json("a = 1\n").contains("\"a\""))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r58 toml11: escape e" {
  assert_true(r58_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r58 toml11: hex escape" {
  assert_true(r58_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r58 toml11: multiline inline table" {
  assert_true(r58_toml11_ok("p = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r58 toml11: inline table trailing comma" {
  assert_true(r58_toml11_ok("p = { x = 1, }\n"))
}

///|
test "r58 toml11: time without seconds" {
  assert_true(r58_toml11_ok("t = 07:32\n"))
}

///|
test "r58 toml11: inline table comment" {
  assert_true(r58_toml11_ok("p = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r58 toml11: v10 rejects e escape" {
  assert_false(r58_toml_ok("s = \"a\\eb\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r58 json: negative zero serializes to zero" {
  assert_eq(r58_json_ser("-0"), "0")
}

///|
test "r58 json: exponent uppercase" {
  assert_true(r58_json_ok("1E10"))
}

///|
test "r58 json: unicode escape" {
  assert_true(r58_json_ok("\"\\u4e2d\\u6587\""))
}

///|
test "r58 json: surrogate pair" {
  assert_true(r58_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r58 json: lone surrogate rejected" {
  assert_false(r58_json_ok("\"\\uD83D\""))
}

///|
test "r58 json: trailing comma rejected" {
  assert_false(r58_json_ok("[1, 2,]"))
}

///|
test "r58 json: single quotes rejected" {
  assert_false(r58_json_ok("{'a': 1}"))
}

///|
test "r58 json: empty object" {
  assert_eq(r58_json_ser("{}"), "{}")
}

///|
test "r58 json: empty array" {
  assert_eq(r58_json_ser("[]"), "[]")
}

///|
test "r58 json: keys sorted on serialize" {
  assert_eq(r58_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r58 json: duplicate key last wins" {
  assert_eq(r58_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r58 json: nested array depth 50" {
  let mut s = ""
  for _ in 0..<50 {
    s = s + "["
  }
  for _ in 0..<50 {
    s = s + "]"
  }
  assert_true(r58_json_ok(s))
}

///|
test "r58 json: control char in string rejected" {
  assert_false(r58_json_ok("\"a\u{1}b\""))
}

///|
test "r58 json: float 1e2 serializes" {
  assert_true(r58_json_ser("1e2").contains("100"))
}

// ---------- JSON Schema (12) ----------

///|
test "r58 schema: type string ok" {
  assert_true(r58_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r58 schema: type string rejects number" {
  assert_false(r58_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r58 schema: minimum boundary inclusive" {
  assert_true(r58_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r58 schema: maximum rejects above" {
  assert_false(r58_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r58 schema: minLength" {
  assert_false(r58_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r58 schema: maxLength" {
  assert_true(r58_schema_ok("\"ab\"", "{\"maxLength\": 3}"))
}

///|
test "r58 schema: required missing reports error" {
  assert_eq(r58_schema_n("{}", "{\"required\": [\"name\"]}"), 1)
}

///|
test "r58 schema: enum rejects other" {
  assert_false(r58_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r58 schema: const matches" {
  assert_true(r58_schema_ok("42", "{\"const\": 42}"))
}

///|
test "r58 schema: allOf both pass" {
  assert_true(
    r58_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r58 schema: anyOf one passes" {
  assert_true(
    r58_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"number\"}]}",
    ),
  )
}

///|
test "r58 schema: not rejects matching" {
  assert_false(r58_schema_ok("1", "{\"not\": {\"type\": \"number\"}}"))
}

// ---------- Conversion (7) ----------

///|
test "r58 conv: json to toml basic" {
  let out = r58_j2t("{\"a\": 1}")
  assert_true(out.contains("a = 1"))
}

///|
test "r58 conv: json null to toml errors" {
  assert_eq(r58_j2t("{\"a\": null}"), "ERR")
}

///|
test "r58 conv: toml to json basic" {
  match @moonmark.toml_to_json_text("a = 1\n", @moonmark.TomlVersion::V10) {
    Ok(t) => assert_true(t.contains("\"a\""))
    Err(_) => assert_true(false)
  }
}

///|
test "r58 conv: json array to toml" {
  let out = r58_j2t("{\"a\": [1, 2]}")
  assert_true(out.contains("a = [1, 2]") || out.contains("a = ["))
}

///|
test "r58 conv: toml datetime becomes json string" {
  match
    @moonmark.toml_to_json_text("d = 2026-12-10\n", @moonmark.TomlVersion::V10) {
    Ok(t) => assert_true(t.contains("2026-12-10"))
    Err(_) => assert_true(false)
  }
}

///|
test "r58 conv: json inf to toml writes inf" {
  assert_true(r58_j2t("{\"a\": 1e999}").contains("inf"))
}

///|
test "r58 conv: round trip string value" {
  let t = r58_j2t("{\"name\": \"moon\"}")
  assert_true(t.contains("moon"))
}

// ---------- Tools (12) ----------

///|
test "r58 tool: lint empty link flagged" {
  assert_true(r58_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r58 tool: lint heading jump flagged" {
  assert_true(r58_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r58 tool: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r58 tool: slugify chinese kept" {
  assert_true(@moonmark.slugify("你好世界").contains("你好世界"))
}

///|
test "r58 tool: slugify spaces to hyphens" {
  assert_eq(@moonmark.slugify("hello world"), "hello-world")
}

///|
test "r58 tool: diff identical all unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_true(added == 0 && removed == 0 && changed == 0 && unchanged > 0)
}

///|
test "r58 tool: diff added paragraph" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\nnew\n"),
  )
  assert_true(added > 0)
}

///|
test "r58 tool: plain text strips markup" {
  assert_eq(@moonmark.to_plain_text("# Hi *there*\n"), "Hi there\n\n")
}

///|
test "r58 tool: latex heading" {
  assert_true(@moonmark.to_latex("# Hi\n").contains("section"))
}

///|
test "r58 tool: stream concat equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let a = @moonmark.stream_feed(s, "# Hi\n\n")
  let b = @moonmark.stream_feed(s, "text\n")
  let c = @moonmark.stream_finish(s)
  assert_eq(a + b + c, r58_md("# Hi\n\ntext\n"))
}

///|
test "r58 tool: regex search digit" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r58 tool: regex invalid rejected" {
  assert_false(@moonmark.regex_is_valid("[unclosed"))
}
