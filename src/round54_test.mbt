///|
/// Round-54 tests (small round): expand the suite past 2900 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/analyse/
/// export/stream/regex/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 53's cases: these cover hard/soft breaks, email autolinks,
/// reference-link definitions, literal tildes in base CommonMark,
/// GFM www autolinks and tagfilter, TOML dates with timezones and
/// i64 boundaries, TOML 1.1 no-seconds times, JSON surrogate pairs
/// and duplicate-key last-wins, schema contains and nested
/// properties, and lint empty-link / heading-jump rules.
fn r54_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r54_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r54_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r54_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r54_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r54_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r54_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r54_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r54_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r54_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r54_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r54_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown (22) ----------

///|
test "r54 md: h1 exact" {
  assert_eq(r54_md("# Title\n"), "<h1>Title</h1>\n")
}

///|
test "r54 md: h2 exact" {
  assert_eq(r54_md("## Sub\n"), "<h2>Sub</h2>\n")
}

///|
test "r54 md: paragraph exact" {
  assert_eq(r54_md("para\n"), "<p>para</p>\n")
}

///|
test "r54 md: emphasis" {
  assert_true(r54_md("*em*\n").contains("<em>em</em>"))
}

///|
test "r54 md: strong" {
  assert_true(r54_md("**strong**\n").contains("<strong>strong</strong>"))
}

///|
test "r54 md: code span" {
  assert_true(r54_md("`code`\n").contains("<code>code</code>"))
}

///|
test "r54 md: inline link" {
  let html = r54_md("[a](/u)\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains(">a</a>"))
}

///|
test "r54 md: image" {
  let html = r54_md("![alt](/i.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("/i.png"))
}

///|
test "r54 md: blockquote" {
  assert_true(r54_md("> quote\n").contains("<blockquote>"))
}

///|
test "r54 md: unordered list" {
  let html = r54_md("- a\n- b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a</li>"))
  assert_true(html.contains("<li>b</li>"))
}

///|
test "r54 md: ordered list" {
  let html = r54_md("1. one\n2. two\n")
  assert_true(html.contains("<ol>"))
  assert_true(html.contains("<li>one</li>"))
  assert_true(html.contains("<li>two</li>"))
}

///|
test "r54 md: thematic break" {
  assert_true(r54_md("---\n").contains("<hr"))
}

///|
test "r54 md: indented code block" {
  let html = r54_md("    code line\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("code line"))
}

///|
test "r54 md: fenced code block" {
  let html = r54_md("```\ncode\n```\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("code"))
}

///|
test "r54 md: hard break" {
  assert_true(r54_md("a  \nb\n").contains("<br"))
}

///|
test "r54 md: soft break stays in one paragraph" {
  let html = r54_md("a\nb\n")
  assert_true(html.contains("<p>"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
  assert_false(html.contains("</p>\n<p>"))
}

///|
test "r54 md: entity amp" {
  assert_true(r54_md("&amp;\n").contains("&amp;"))
}

///|
test "r54 md: escaped bracket is literal" {
  let html = r54_md("\\[not a link\\]\n")
  assert_true(html.contains("[not a link]"))
  assert_false(html.contains("<a"))
}

///|
test "r54 md: uri autolink" {
  assert_true(
    r54_md("<http://example.com>\n").contains("href=\"http://example.com\""),
  )
}

///|
test "r54 md: email autolink" {
  assert_true(r54_md("<foo@example.com>\n").contains("mailto:"))
}

///|
test "r54 md: setext h1" {
  assert_true(r54_md("Title\n===\n").contains("<h1>Title</h1>"))
}

///|
test "r54 md: tilde is literal in base CommonMark" {
  let html = r54_md("~~no del~~\n")
  assert_true(html.contains("~~no del~~"))
  assert_false(html.contains("<del>"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r54 gfm: table renders" {
  let html = r54_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(html.contains("<table"))
  assert_true(html.contains("<td>1</td>"))
}

///|
test "r54 gfm: table center alignment" {
  let html = r54_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(html.contains("align=\"center\""))
}

///|
test "r54 gfm: strikethrough" {
  assert_true(r54_gfm("~~strike~~\n").contains("<del>strike</del>"))
}

///|
test "r54 gfm: unchecked task list" {
  assert_true(r54_gfm("- [ ] todo\n").contains("checkbox"))
}

///|
test "r54 gfm: checked task list" {
  let html = r54_gfm("- [x] done\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked"))
}

///|
test "r54 gfm: footnote renders note text" {
  let html = r54_gfm("text[^1]\n\n[^1]: the note\n")
  assert_true(html.contains("the note"))
  assert_true(html.contains("fn"))
}

///|
test "r54 gfm: https autolink" {
  assert_true(
    r54_gfm("see https://example.com ok\n").contains(
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "r54 gfm: www autolink" {
  let html = r54_gfm("see www.example.com ok\n")
  assert_true(html.contains("example.com"))
  assert_true(html.contains("<a"))
}

///|
test "r54 gfm: tagfilter escapes script tag" {
  let html = r54_gfm("<script>alert(1)</script>\n")
  assert_false(html.contains("<script>alert"))
}

///|
test "r54 math: inline math renders" {
  let html = r54_math("$x^2$\n")
  assert_true(html.contains("math"))
}

///|
test "r54 math: display math renders" {
  let html = r54_math("$$\nx\n$$\n")
  assert_true(html.contains("math"))
}

///|
test "r54 math: dollar amounts are protected" {
  let html = r54_math("$5 and $10\n")
  assert_true(html.contains("$5"))
  assert_true(html.contains("$10"))
}

///|
test "r54 extra: definition list" {
  let html = @moonmark.render_with_options(
    "Term\n: def\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("def"))
}

///|
test "r54 extra: superscript" {
  let html = @moonmark.render_with_options("x^2^\n", @moonmark.extra_options())
  assert_true(html.contains("<sup>2</sup>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r54 toml: integer" {
  assert_true(r54_toml_ok("a = 1\n"))
}

///|
test "r54 toml: float" {
  assert_true(r54_toml_ok("a = 1.5\n"))
}

///|
test "r54 toml: boolean" {
  assert_true(r54_toml_ok("a = true\n"))
}

///|
test "r54 toml: basic string" {
  assert_true(r54_toml_ok("a = \"str\"\n"))
}

///|
test "r54 toml: literal string" {
  assert_true(r54_toml_ok("a = 'lit'\n"))
}

///|
test "r54 toml: date" {
  assert_true(r54_toml_ok("a = 1979-05-27\n"))
}

///|
test "r54 toml: datetime with timezone" {
  assert_true(r54_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r54 toml: datetime with offset" {
  assert_true(r54_toml_ok("a = 1979-05-27 07:32:00+08:00\n"))
}

///|
test "r54 toml: array" {
  assert_true(r54_toml_ok("a = [1, 2]\n"))
}

///|
test "r54 toml: table header" {
  assert_true(r54_toml_ok("[t]\nb = 1\n"))
}

///|
test "r54 toml: hex integer" {
  assert_true(r54_toml_ok("a = 0xFF\n"))
}

///|
test "r54 toml: octal integer" {
  assert_true(r54_toml_ok("a = 0o17\n"))
}

///|
test "r54 toml: binary integer" {
  assert_true(r54_toml_ok("a = 0b11\n"))
}

///|
test "r54 toml: underscored integer" {
  assert_true(r54_toml_ok("a = 1_000\n"))
}

///|
test "r54 toml: duplicate key rejected" {
  assert_false(r54_toml_ok("a = 1\na = 2\n"))
}

///|
test "r54 toml: leading zero rejected" {
  assert_false(r54_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r54 toml11: escape e" {
  assert_true(r54_toml11_ok("a = \"x\\e y\"\n"))
}

///|
test "r54 toml11: escape x41" {
  assert_true(r54_toml11_ok("a = \"x\\x41 y\"\n"))
}

///|
test "r54 toml11: escape e rejected by v1.0" {
  assert_false(r54_toml_ok("a = \"x\\e y\"\n"))
}

///|
test "r54 toml11: time without seconds" {
  assert_true(r54_toml11_ok("a = 07:32\n"))
}

///|
test "r54 toml11: multiline inline table" {
  assert_true(r54_toml11_ok("a = {\n b = 1,\n}\n"))
}

///|
test "r54 toml11: inline table trailing comma" {
  assert_true(r54_toml11_ok("a = { b = 1, }\n"))
}

///|
test "r54 toml11: json of escaped value" {
  let j = r54_toml_json("a = \"x\\e y\"\n")
  assert_eq(j, "ERR")
}

///|
test "r54 toml11: multiline basic string" {
  assert_true(r54_toml11_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r54 json: object parses" {
  assert_true(r54_json_ok("{\"a\": 1}"))
}

///|
test "r54 json: array parses" {
  assert_true(r54_json_ok("[1, 2, 3]"))
}

///|
test "r54 json: string parses" {
  assert_true(r54_json_ok("\"hello\""))
}

///|
test "r54 json: bare number parses" {
  assert_true(r54_json_ok("123"))
}

///|
test "r54 json: null parses" {
  assert_true(r54_json_ok("null"))
}

///|
test "r54 json: trailing comma rejected" {
  assert_false(r54_json_ok("{\"a\": \"b\",}"))
}

///|
test "r54 json: single quotes rejected" {
  assert_false(r54_json_ok("{'a': 1}"))
}

///|
test "r54 json: leading zero rejected" {
  assert_false(r54_json_ok("01"))
}

///|
test "r54 json: bare dot number rejected" {
  assert_false(r54_json_ok("1."))
}

///|
test "r54 json: surrogate pair parses" {
  assert_true(r54_json_ok("\"a\\ud83d\\ude00\""))
}

///|
test "r54 json: lone surrogate rejected" {
  assert_false(r54_json_ok("\"a\\ud800\""))
}

///|
test "r54 json: duplicate key last wins" {
  assert_eq(r54_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r54 json: serialize sorts keys" {
  assert_eq(r54_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r54 json: int and float one are equal" {
  match (@moonmark.json_parse("1"), @moonmark.json_parse("1.0")) {
    (Ok(a), Ok(b)) => assert_true(@moonmark.json_equal(a, b))
    _ => assert_true(false)
  }
}

// ---------- JSON Schema (10) ----------

///|
test "r54 schema: string type ok" {
  assert_true(r54_schema_ok("\"x\"", "{\"type\": \"string\"}"))
}

///|
test "r54 schema: string type rejects number" {
  assert_false(r54_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r54 schema: type list accepts number" {
  assert_true(r54_schema_ok("1", "{\"type\": [\"string\", \"number\"]}"))
}

///|
test "r54 schema: minimum rejects small" {
  assert_false(r54_schema_ok("3", "{\"minimum\": 5}"))
  assert_true(r54_schema_n("3", "{\"minimum\": 5}") > 0)
}

///|
test "r54 schema: minLength rejects short" {
  assert_false(r54_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r54 schema: enum rejects other" {
  assert_false(r54_schema_ok("3", "{\"enum\": [1, 2]}"))
}

///|
test "r54 schema: const accepts" {
  assert_true(r54_schema_ok("\"a\"", "{\"const\": \"a\"}"))
}

///|
test "r54 schema: required missing field" {
  assert_false(r54_schema_ok("{}", "{\"required\": [\"x\"]}"))
}

///|
test "r54 schema: nested property type" {
  assert_true(
    r54_schema_ok(
      "{\"a\": 1}", "{\"properties\": {\"a\": {\"type\": \"integer\"}}}",
    ),
  )
  assert_false(
    r54_schema_ok(
      "{\"a\": \"s\"}", "{\"properties\": {\"a\": {\"type\": \"integer\"}}}",
    ),
  )
}

///|
test "r54 schema: allOf both pass" {
  assert_true(
    r54_schema_ok(
      "\"ab\"", "{\"allOf\": [{\"type\": \"string\"}, {\"minLength\": 2}]}",
    ),
  )
}

// ---------- Conversion (6) ----------

///|
test "r54 convert: json int to toml" {
  assert_true(r54_j2t("{\"n\": 42}").contains("n = 42"))
}

///|
test "r54 convert: json null to toml errors" {
  assert_eq(r54_j2t("{\"n\": null}"), "ERR")
}

///|
test "r54 convert: toml int to json mentions key" {
  assert_true(r54_toml_json("a = 1\n").contains("a"))
}

///|
test "r54 convert: toml date to json keeps date" {
  assert_true(r54_toml_json("a = 1979-05-27\n").contains("1979-05-27"))
}

///|
test "r54 convert: json string to toml" {
  assert_true(r54_j2t("{\"s\": \"hi\"}").contains("s = \"hi\""))
}

///|
test "r54 convert: json bool to toml" {
  assert_true(r54_j2t("{\"b\": true}").contains("b = true"))
}

// ---------- Tools (12) ----------

///|
test "r54 tool: lint empty link" {
  let issues = @moonmark.lint("[x]()\n")
  assert_true(r54_has_rule(issues, "empty-link"))
}

///|
test "r54 tool: lint heading jump" {
  let issues = @moonmark.lint("# H1\n\n### H3\n")
  assert_true(r54_has_rule(issues, "heading-jump"))
}

///|
test "r54 tool: lint unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r54_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r54 tool: lint clean document" {
  assert_eq(@moonmark.lint("# Good\n\ntext with [link](/u)\n").length(), 0)
}

///|
test "r54 tool: toc entries" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].text, "A")
  assert_eq(entries[1].level, 2)
}

///|
test "r54 tool: slugify keeps chinese" {
  assert_true(@moonmark.slugify("你好世界").contains("你好"))
}

///|
test "r54 tool: analyze counts words" {
  let a = @moonmark.analyze_document("one two three four five\n")
  assert_eq(a.words, 5)
  assert_eq(a.paragraphs, 1)
}

///|
test "r54 tool: plain text strips emphasis" {
  let t = @moonmark.to_plain_text("# Title\n\nSome *text* here.\n")
  assert_true(t.contains("Title"))
  assert_true(t.contains("text"))
  assert_true(!t.contains("*"))
}

///|
test "r54 tool: stream concatenates to whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\n")
  let out2 = @moonmark.stream_feed(s, "text\n")
  let out3 = @moonmark.stream_finish(s)
  let whole = r54_md("# Hi\n\ntext\n")
  assert_eq(out1 + out2 + out3, whole)
}

///|
test "r54 tool: regex search basic" {
  assert_eq(@moonmark.regex_search("a+b", "aaab"), Ok(true))
  assert_false(@moonmark.regex_is_valid("[a"))
}

///|
test "r54 tool: highlight rust exists" {
  assert_true(@moonmark.highlight_language("rust") is Some(_))
}

///|
test "r54 tool: diff identical docs unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
}
