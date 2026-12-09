///|
/// Round-76 tests (small round): expand the suite past 5200 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/page/analyse/export/link check).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 75's cases: h1/h4 heading edges, setext h2, dash and
/// underscore thematic breaks, ordered lists, nested blockquotes,
/// fenced code with language, HTML blocks, loose lists, empty
/// documents, soft breaks, single-backtick code spans, star
/// emphasis, links/images with titles, decimal entities, escaped
/// brackets, full reference links, right/left table alignment,
/// checked and uppercase task lists, footnote reuse, GFM https
/// autolinks, multi-definition lists, superscript via extra,
/// display math blocks, dollar-amount protection, tagfilter on
/// style tags, single-tilde strikethrough, TOML radix integers,
/// inf/nan, fractional datetimes, mixed and nested arrays,
/// TOML 1.1 combined escapes, JSON cross-type equality and
/// sorted serialization, schema integer/boolean/array/null
/// types, and tool coverage for front matter, diff counts,
/// LaTeX export and regex alternation.

///|
fn r76_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r76_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r76_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r76_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r76_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r76_hl(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
}

///|
fn r76_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r76_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r76_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r76_json_val(s : String) -> @moonmark.JsonValue {
  match @moonmark.json_parse(s) {
    Ok(v) => v
    Err(_) => @moonmark.JsonValue::Null
  }
}

///|
fn r76_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r76_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r76_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r76_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r76_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r76_json_deep(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "["
  }
  s += "1"
  for _ in 0..<n {
    s += "]"
  }
  s
}

// ---------- Markdown blocks (13) ----------

///|
test "r76 md: h1 exact" {
  assert_eq(r76_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r76 md: h4 exact" {
  assert_eq(r76_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r76 md: setext h2 dashes" {
  assert_eq(r76_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r76 md: thematic break dashes" {
  assert_eq(r76_md("---\n"), "<hr />\n")
}

///|
test "r76 md: thematic break underscores" {
  assert_eq(r76_md("___\n"), "<hr />\n")
}

///|
test "r76 md: ordered list" {
  assert_eq(
    r76_md("1. one\n2. two\n"),
    "<ol>\n<li>one</li>\n<li>two</li>\n</ol>\n",
  )
}

///|
test "r76 md: nested blockquote" {
  let out = r76_md("> > deep\n")
  assert_true(r76_contains(out, "deep"))
}

///|
test "r76 md: fenced code with language" {
  let out = r76_md("```rust\nlet x = 1;\n```\n")
  assert_true(r76_contains(out, "<pre>"))
  assert_true(r76_contains(out, "let x = 1;"))
}

///|
test "r76 md: html block" {
  let out = r76_md("<div>\nhello\n</div>\n")
  assert_true(r76_contains(out, "<div>"))
  assert_true(r76_contains(out, "hello"))
}

///|
test "r76 md: blockquote with heading" {
  let out = r76_md("> # Head\n")
  assert_true(r76_contains(out, "<h1>Head</h1>"))
}

///|
test "r76 md: loose list" {
  let out = r76_md("- a\n\n- b\n")
  assert_true(r76_contains(out, "<li>"))
  assert_true(r76_contains(out, "a"))
  assert_true(r76_contains(out, "b"))
}

///|
test "r76 md: empty document" {
  assert_eq(r76_md(""), "")
}

///|
test "r76 md: soft break in paragraph" {
  assert_eq(r76_md("a\nb\n"), "<p>a\nb</p>\n")
}

// ---------- Markdown inline (14) ----------

///|
test "r76 md: single backtick code span" {
  assert_eq(r76_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r76 md: star emphasis" {
  assert_eq(r76_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r76 md: double star strong" {
  assert_eq(r76_md("**strong**\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r76 md: link with title" {
  let out = r76_md("[x](https://example.com \"Title\")\n")
  assert_true(r76_contains(out, "title=\"Title\""))
}

///|
test "r76 md: image inline" {
  let out = r76_md("![alt](img.png)\n")
  assert_true(r76_contains(out, "src=\"img.png\""))
  assert_true(r76_contains(out, "alt=\"alt\""))
}

///|
test "r76 md: email autolink" {
  let out = r76_md("<a@b.com>\n")
  assert_true(r76_contains(out, "mailto:a@b.com"))
}

///|
test "r76 md: decimal entity A" {
  assert_eq(r76_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r76 md: named entity copy" {
  let out = r76_md("&copy;\n")
  assert_true(r76_contains(out, "©"))
}

///|
test "r76 md: escaped asterisk" {
  assert_eq(r76_md("a \\* b\n"), "<p>a * b</p>\n")
}

///|
test "r76 md: full reference link" {
  let out = r76_md("[a][b]\n\n[b]: https://example.com\n")
  assert_true(r76_contains(out, "href=\"https://example.com\""))
}

///|
test "r76 md: nested emphasis" {
  let out = r76_md("text *with **nested** em*\n")
  assert_true(r76_contains(out, "<em>"))
  assert_true(r76_contains(out, "<strong>nested</strong>"))
}

///|
test "r76 md: reference link with title" {
  let out = r76_md("[x]\n\n[x]: https://example.com \"T\"\n")
  assert_true(r76_contains(out, "title=\"T\""))
}

///|
test "r76 md: image with title" {
  let out = r76_md("![alt](img.png \"Pic\")\n")
  assert_true(r76_contains(out, "title=\"Pic\""))
}

///|
test "r76 md: escaped bracket" {
  assert_eq(r76_md("a \\[ b\n"), "<p>a [ b</p>\n")
}

// ---------- GFM / extra / math (16) ----------

///|
test "r76 gfm: table right align" {
  let out = r76_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(r76_contains(out, "align=\"right\""))
}

///|
test "r76 gfm: table left align" {
  let out = r76_gfm("| a |\n| :--- |\n| 1 |\n")
  assert_true(r76_contains(out, "align=\"left\""))
}

///|
test "r76 gfm: task list checked" {
  let out = r76_gfm("- [x] done\n")
  assert_true(r76_contains(out, "checkbox"))
  assert_true(r76_contains(out, "checked"))
}

///|
test "r76 gfm: task list uppercase X" {
  let out = r76_gfm("- [X] done\n")
  assert_true(r76_contains(out, "checkbox"))
}

///|
test "r76 gfm: strikethrough nested emphasis" {
  let out = r76_gfm("~~a *b* c~~\n")
  assert_true(r76_contains(out, "<del>"))
  assert_true(r76_contains(out, "<em>b</em>"))
}

///|
test "r76 gfm: footnote reused" {
  let out = r76_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r76_contains(out, "note"))
}

///|
test "r76 gfm: https autolink in text" {
  let out = r76_gfm("visit https://example.com now\n")
  assert_true(r76_contains(out, "https://example.com"))
}

///|
test "r76 gfm: email autolink plain" {
  let out = r76_gfm("mail a@example.com\n")
  assert_true(r76_contains(out, "mailto:a@example.com"))
}

///|
test "r76 extra: deflist multi definition" {
  let out = r76_extra("Term\n: one\n: two\n")
  assert_true(r76_contains(out, "<dl>"))
  assert_true(r76_contains(out, "one"))
  assert_true(r76_contains(out, "two"))
}

///|
test "r76 extra: superscript" {
  let out = r76_extra("x^2^\n")
  assert_true(r76_contains(out, "<sup>2</sup>"))
}

///|
test "r76 sub: subscript CO2" {
  let out = r76_sub("CO~2~\n")
  assert_true(r76_contains(out, "<sub>2</sub>"))
}

///|
test "r76 math: display math block" {
  let out = r76_math("$$\nx + y\n$$\n")
  assert_true(r76_contains(out, "x + y"))
}

///|
test "r76 math: dollar amount protected" {
  let out = r76_math("$5 and $10\n")
  assert_true(r76_contains(out, "$5"))
  assert_true(r76_contains(out, "$10"))
}

///|
test "r76 gfm: tagfilter escapes style" {
  let out = r76_gfm("<style>p{}</style>\n")
  assert_true(r76_contains(out, "&lt;style"))
}

///|
test "r76 hl: python keyword highlighted" {
  let out = r76_hl("```python\ndef f():\n    pass\n```\n")
  assert_true(r76_contains(out, "def"))
}

///|
test "r76 gfm: single tilde strikethrough" {
  let out = r76_gfm("~gone~\n")
  assert_true(r76_contains(out, "<del>gone</del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r76 toml: hex integer" {
  assert_true(r76_toml_ok("n = 0xFF\n"))
}

///|
test "r76 toml: octal integer" {
  assert_true(r76_toml_ok("n = 0o17\n"))
}

///|
test "r76 toml: binary integer" {
  assert_true(r76_toml_ok("n = 0b101\n"))
}

///|
test "r76 toml: underscore integer" {
  assert_true(r76_toml_ok("n = 1_000\n"))
}

///|
test "r76 toml: float inf" {
  assert_true(r76_toml_ok("f = inf\n"))
}

///|
test "r76 toml: float nan" {
  assert_true(r76_toml_ok("f = nan\n"))
}

///|
test "r76 toml: float exponent" {
  assert_true(r76_toml_ok("f = 1e6\n"))
}

///|
test "r76 toml: datetime fractional seconds" {
  assert_true(r76_toml_ok("t = 2026-12-10T07:32:00.123Z\n"))
}

///|
test "r76 toml: local datetime" {
  assert_true(r76_toml_ok("t = 2026-12-10T07:32:00\n"))
}

///|
test "r76 toml: array of strings" {
  assert_true(r76_toml_ok("xs = [\"a\", \"b\"]\n"))
}

///|
test "r76 toml: mixed type array accepted" {
  assert_true(r76_toml_ok("xs = [1, \"a\"]\n"))
}

///|
test "r76 toml: nested arrays" {
  assert_true(r76_toml_ok("xs = [[1, 2], [3]]\n"))
}

///|
test "r76 toml: table header dotted" {
  assert_true(r76_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r76 toml: array of tables with subtable" {
  assert_true(r76_toml_ok("[[items]]\nname = \"a\"\n[items.meta]\nx = 1\n"))
}

///|
test "r76 toml: unicode escape" {
  assert_true(r76_toml_ok("s = \"\\u00e9\"\n"))
}

///|
test "r76 toml: literal string with backslash" {
  assert_true(r76_toml_ok("s = 'C:\\path'\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r76 toml11: hex escape x7a" {
  assert_true(r76_toml11_ok("s = \"\\x7a\"\n"))
}

///|
test "r76 toml11: unicode escape e9" {
  assert_true(r76_toml11_ok("s = \"\\u00e9\"\n"))
}

///|
test "r76 toml11: multiline inline table three entries" {
  assert_true(r76_toml11_ok("a = {\n  x = 1,\n  y = 2,\n  z = 3,\n}\n"))
}

///|
test "r76 toml11: no-seconds local datetime" {
  assert_true(r76_toml11_ok("t = 2026-12-10T07:32\n"))
}

///|
test "r76 toml11: fractional seconds time" {
  assert_true(r76_toml11_ok("t = 07:32:00.5\n"))
}

///|
test "r76 toml11: full line comment in inline table" {
  assert_true(r76_toml11_ok("a = {\n  x = 1,\n  # note\n  y = 2,\n}\n"))
}

///|
test "r76 toml11: nested inline table" {
  assert_true(r76_toml11_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r76 toml11: combined escapes" {
  assert_true(r76_toml11_ok("s = \"\\e\\x41\\u00e9\"\n"))
}

// ---------- JSON (12) ----------

///|
test "r76 json: null" {
  assert_true(r76_json_ok("null"))
}

///|
test "r76 json: boolean true" {
  assert_true(r76_json_ok("true"))
}

///|
test "r76 json: string newline escape" {
  assert_true(r76_json_ok("\"a\\nb\""))
}

///|
test "r76 json: string slash escape" {
  assert_true(r76_json_ok("\"a\\/b\""))
}

///|
test "r76 json: number 0.5" {
  assert_true(r76_json_ok("0.5"))
}

///|
test "r76 json: number capital E exponent" {
  assert_true(r76_json_ok("1E2"))
}

///|
test "r76 json: negative exponent" {
  assert_true(r76_json_ok("-1.5e-2"))
}

///|
test "r76 json: nested arrays" {
  assert_true(r76_json_ok("[[[1]]]"))
}

///|
test "r76 json: 500 deep nesting" {
  assert_true(r76_json_ok(r76_json_deep(500)))
}

///|
test "r76 json: serialize sorted keys" {
  assert_eq(
    @moonmark.json_serialize(r76_json_val("{\"b\": 1, \"a\": 2}")),
    "{\"a\":2,\"b\":1}",
  )
}

///|
test "r76 json: int float cross-type equal" {
  assert_true(@moonmark.json_equal(r76_json_val("1"), r76_json_val("1.0")))
}

///|
test "r76 json: leading zero rejected" {
  assert_true(!r76_json_ok("01"))
}

// ---------- JSON Schema (12) ----------

///|
test "r76 schema: type integer ok" {
  assert_true(r76_schema_ok("5", "{\"type\": \"integer\"}"))
}

///|
test "r76 schema: type integer rejects float" {
  assert_true(!r76_schema_ok("5.5", "{\"type\": \"integer\"}"))
}

///|
test "r76 schema: type boolean ok" {
  assert_true(r76_schema_ok("true", "{\"type\": \"boolean\"}"))
}

///|
test "r76 schema: type array ok" {
  assert_true(r76_schema_ok("[1]", "{\"type\": \"array\"}"))
}

///|
test "r76 schema: type null ok" {
  assert_true(r76_schema_ok("null", "{\"type\": \"null\"}"))
}

///|
test "r76 schema: maximum boundary" {
  assert_true(r76_schema_ok("5", "{\"maximum\": 5}"))
  assert_true(!r76_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r76 schema: exclusiveMinimum" {
  assert_true(!r76_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
  assert_true(r76_schema_ok("6", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r76 schema: minItems" {
  assert_true(r76_schema_ok("[1, 2]", "{\"minItems\": 2}"))
  assert_true(!r76_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r76 schema: maxItems" {
  assert_true(r76_schema_ok("[1]", "{\"maxItems\": 2}"))
  assert_true(!r76_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r76 schema: pattern match" {
  assert_true(r76_schema_ok("\"aaa\"", "{\"pattern\": \"^a+$\"}"))
  assert_true(!r76_schema_ok("\"b\"", "{\"pattern\": \"^a+$\"}"))
}

///|
test "r76 schema: uniqueItems" {
  assert_true(r76_schema_ok("[1, 2]", "{\"uniqueItems\": true}"))
  assert_true(!r76_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
}

///|
test "r76 schema: nested properties" {
  assert_true(
    r76_schema_ok(
      "{\"a\": {\"b\": 1}}", "{\"properties\": {\"a\": {\"properties\": {\"b\": {\"type\": \"integer\"}}}}}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r76 convert: json string to toml" {
  assert_true(r76_contains(r76_j2t("{\"s\": \"hi\"}"), "hi"))
}

///|
test "r76 convert: json nested array to toml" {
  assert_true(r76_contains(r76_j2t("{\"xs\": [[1, 2]]}"), "xs"))
}

///|
test "r76 convert: json negative float to toml" {
  assert_true(r76_contains(r76_j2t("{\"f\": -1.5}"), "-1.5"))
}

///|
test "r76 convert: toml string to json" {
  assert_true(r76_contains(r76_t2j("s = \"hi\"\n"), "hi"))
}

///|
test "r76 convert: toml int to json" {
  assert_true(r76_contains(r76_t2j("n = 42\n"), "42"))
}

///|
test "r76 convert: toml bool to json" {
  assert_true(r76_contains(r76_t2j("ok = true\n"), "true"))
}

///|
test "r76 convert: toml array to json" {
  assert_true(r76_contains(r76_t2j("xs = [1, 2]\n"), "1"))
}

///|
test "r76 convert: json overflow inf to toml writes inf" {
  assert_eq(r76_j2t("{\"f\": 1e999}"), "f = inf\n")
}

// ---------- Tools (18) ----------

///|
test "r76 lint: undefined footnote rule" {
  assert_true(r76_has_rule(@moonmark.lint("text[^1]\n"), "undefined-footnote"))
}

///|
test "r76 lint: table columns rule" {
  assert_true(
    r76_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r76 analyse: report json has words" {
  let report = @moonmark.analyze_report_json(
    @moonmark.analyze_document("Hello world\n"),
  )
  assert_true(r76_contains(report, "words"))
}

///|
test "r76 toc: render markdown contains title" {
  let toc = @moonmark.table_of_contents("# Hello\n## World\n")
  assert_true(r76_contains(@moonmark.render_toc_markdown(toc), "Hello"))
}

///|
test "r76 slugify: three words" {
  assert_eq(@moonmark.slugify("A B C"), "a-b-c")
}

///|
test "r76 diff: counts for changed block" {
  assert_eq(
    @moonmark.diff_counts(@moonmark.diff_documents("a\n", "b\n")),
    (0, 0, 0, 1),
  )
}

///|
test "r76 diff: html contains new heading" {
  let out = @moonmark.diff_html("# A\n", "# B\n")
  assert_true(r76_contains(out, "B"))
}

///|
test "r76 front matter: body extracted" {
  let res = @moonmark.extract_front_matter("---\ntitle: Hi\n---\n# Body\n")
  assert_true(r76_contains(res.1, "Body"))
  assert_true(!r76_contains(res.1, "title:"))
}

///|
test "r76 page: with options has title and body" {
  let out = @moonmark.render_page_with_options(
    "# Hi\n",
    "T",
    @moonmark.commonmark_options(),
  )
  assert_true(r76_contains(out, "T"))
  assert_true(r76_contains(out, "Hi"))
}

///|
test "r76 slides: three slides" {
  assert_eq(
    @moonmark.render_slides(
      "# A\n---\n# B\n---\n# C\n",
      @moonmark.commonmark_options(),
    ).length(),
    3,
  )
}

///|
test "r76 chat: script block dropped" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!r76_contains(out, "alert"))
}

///|
test "r76 stream: gfm feed plus finish contains heading" {
  let s = @moonmark.stream_new_gfm()
  let a = @moonmark.stream_feed(s, "# Title\n")
  let b = @moonmark.stream_finish(s)
  assert_true(r76_contains(a + b, "Title"))
}

///|
test "r76 regex: anchored search" {
  match @moonmark.regex_search("^abc", "abcdef") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r76 regex: alternation search" {
  match @moonmark.regex_search("cat|dog", "a dog") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r76 export: latex heading" {
  let out = @moonmark.to_latex("# Hi\n")
  assert_true(r76_contains(out, "Hi"))
  assert_true(r76_contains(out, "\\section"))
}

///|
test "r76 analyse: five words" {
  assert_eq(@moonmark.analyze_document("one two three four five\n").words, 5)
}

///|
test "r76 links: collect two http links" {
  assert_eq(
    @moonmark.collect_http_links("[a](https://a.com) [b](https://b.com)\n").length(),
    2,
  )
}

///|
test "r76 links: status label 404 broken" {
  assert_eq(@moonmark.link_status_label(404), "broken")
}
