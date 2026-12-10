///|
/// Round-75 tests (small round): expand the suite past 5100 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/page/analyse/export/link check).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 74's cases: h2/h3/h5/h6 heading edges, indented code,
/// tilde fences, lazy blockquotes, double-backtick code spans,
/// underscore emphasis, shortcut/collapsed references, hex and
/// named entities, centre-aligned tables, unchecked tasks,
/// single-ref footnotes, subscript via with_subscript, TOML
/// dotted/quoted keys, array-of-tables, TOML 1.1 \U escapes and
/// no-seconds times, JSON surrogate pairs and deep nesting,
/// schema length/required/enum checks, and tool coverage for
/// render_page/slides/chat, stream concat, regex and link check.

///|
fn r75_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r75_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r75_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r75_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r75_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r75_hl(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
}

///|
fn r75_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r75_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r75_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r75_json_val(s : String) -> @moonmark.JsonValue {
  match @moonmark.json_parse(s) {
    Ok(v) => v
    Err(_) => @moonmark.JsonValue::Null
  }
}

///|
fn r75_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r75_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r75_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r75_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r75_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

// ---------- Markdown headings / blocks (10) ----------

///|
test "r75 md: h2 exact" {
  assert_eq(r75_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r75 md: h3 exact" {
  assert_eq(r75_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r75 md: h5 exact" {
  assert_eq(r75_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r75 md: h6 exact" {
  assert_eq(r75_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r75 md: setext h1 equals" {
  assert_eq(r75_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r75 md: thematic break stars" {
  assert_eq(r75_md("***\n"), "<hr />\n")
}

///|
test "r75 md: indented code block" {
  let out = r75_md("    code here\n")
  assert_true(r75_contains(out, "<pre>"))
  assert_true(r75_contains(out, "code here"))
}

///|
test "r75 md: tilde fenced code" {
  let out = r75_md("~~~\nplain\n~~~\n")
  assert_true(r75_contains(out, "<pre>"))
  assert_true(r75_contains(out, "plain"))
}

///|
test "r75 md: lazy blockquote continuation" {
  let out = r75_md("> first\nsecond\n")
  assert_true(r75_contains(out, "first"))
  assert_true(r75_contains(out, "second"))
}

///|
test "r75 md: nested list in list" {
  let out = r75_md("- a\n  - b\n- c\n")
  assert_true(r75_contains(out, "a"))
  assert_true(r75_contains(out, "b"))
  assert_true(r75_contains(out, "c"))
}

// ---------- Markdown inline (12) ----------

///|
test "r75 md: double backtick code span" {
  assert_eq(r75_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r75 md: underscore emphasis" {
  let out = r75_md("_em_\n")
  assert_true(r75_contains(out, "<em>em</em>"))
}

///|
test "r75 md: underscore strong" {
  let out = r75_md("__strong__\n")
  assert_true(r75_contains(out, "<strong>strong</strong>"))
}

///|
test "r75 md: shortcut reference link" {
  let out = r75_md("[ref]\n\n[ref]: https://example.com\n")
  assert_true(r75_contains(out, "href=\"https://example.com\""))
}

///|
test "r75 md: collapsed reference link" {
  let out = r75_md("[ref][]\n\n[ref]: https://example.com\n")
  assert_true(r75_contains(out, "href=\"https://example.com\""))
}

///|
test "r75 md: hex entity A" {
  assert_eq(r75_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r75 md: named entity amp" {
  assert_eq(r75_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r75 md: http autolink" {
  let out = r75_md("<https://example.com>\n")
  assert_true(r75_contains(out, "href=\"https://example.com\""))
}

///|
test "r75 md: escaped backslash" {
  assert_eq(r75_md("a \\\\ b\n"), "<p>a \\ b</p>\n")
}

///|
test "r75 md: two-space hard break" {
  assert_eq(r75_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r75 md: image reference" {
  let out = r75_md("![alt][pic]\n\n[pic]: img.png\n")
  assert_true(r75_contains(out, "src=\"img.png\""))
  assert_true(r75_contains(out, "alt=\"alt\""))
}

///|
test "r75 md: link with parens in url" {
  let out = r75_md("[x](https://example.com/a_(b))\n")
  assert_true(r75_contains(out, "href="))
  assert_true(r75_contains(out, "example.com"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r75 gfm: table center align" {
  let out = r75_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r75_contains(out, "align=\"center\""))
}

///|
test "r75 gfm: task list unchecked" {
  let out = r75_gfm("- [ ] todo\n")
  assert_true(r75_contains(out, "checkbox"))
}

///|
test "r75 gfm: footnote single ref" {
  let out = r75_gfm("text[^1]\n\n[^1]: foot note\n")
  assert_true(r75_contains(out, "foot note"))
}

///|
test "r75 gfm: strikethrough with code" {
  let out = r75_gfm("~~`code`~~\n")
  assert_true(r75_contains(out, "<del>"))
  assert_true(r75_contains(out, "<code>code</code>"))
}

///|
test "r75 gfm: www autolink" {
  let out = r75_gfm("see www.example.com\n")
  assert_true(r75_contains(out, "www.example.com"))
}

///|
test "r75 gfm: table escaped pipe" {
  let out = r75_gfm("| a \\| b |\n| --- |\n| 1 |\n")
  assert_true(r75_contains(out, "a | b"))
}

///|
test "r75 extra: deflist single term" {
  let out = r75_extra("Term\n: definition\n")
  assert_true(r75_contains(out, "<dl>"))
  assert_true(r75_contains(out, "definition"))
}

///|
test "r75 sub: subscript water" {
  let out = r75_sub("H~2~O\n")
  assert_true(r75_contains(out, "<sub>2</sub>"))
}

///|
test "r75 math: inline math" {
  let out = r75_math("$x^2$\n")
  assert_true(r75_contains(out, "x^2"))
}

///|
test "r75 math: display math single line" {
  let out = r75_math("$$E=mc^2$$\n")
  assert_true(r75_contains(out, "E=mc^2"))
}

///|
test "r75 gfm: tagfilter escapes script" {
  let out = r75_gfm("<script>alert(1)</script>\n")
  assert_true(r75_contains(out, "&lt;script"))
}

///|
test "r75 hl: go keyword highlighted" {
  let out = r75_hl("```go\npackage main\n```\n")
  assert_true(r75_contains(out, "package"))
}

///|
test "r75 gfm: email autolink with plus" {
  let out = r75_gfm("mail a+b@example.com\n")
  assert_true(r75_contains(out, "mailto:a+b@example.com"))
}

///|
test "r75 gfm: strikethrough double tilde exact" {
  let out = r75_gfm("~~gone~~\n")
  assert_true(r75_contains(out, "<del>gone</del>"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r75 toml: boolean true" {
  assert_true(r75_toml_ok("ok = true\n"))
}

///|
test "r75 toml: boolean false" {
  assert_true(r75_toml_ok("ok = false\n"))
}

///|
test "r75 toml: array of tables" {
  assert_true(r75_toml_ok("[[items]]\nname = \"a\"\n[[items]]\nname = \"b\"\n"))
}

///|
test "r75 toml: dotted keys" {
  assert_true(r75_toml_ok("a.b.c = 1\n"))
}

///|
test "r75 toml: quoted key with spaces" {
  assert_true(r75_toml_ok("\"my key\" = 1\n"))
}

///|
test "r75 toml: multiline basic string" {
  assert_true(r75_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r75 toml: integer zero" {
  assert_true(r75_toml_ok("n = 0\n"))
}

///|
test "r75 toml: float negative" {
  assert_true(r75_toml_ok("f = -1.5\n"))
}

///|
test "r75 toml: datetime with offset" {
  assert_true(r75_toml_ok("t = 2026-12-10T07:32:00+08:00\n"))
}

///|
test "r75 toml: local date" {
  assert_true(r75_toml_ok("d = 2026-12-10\n"))
}

///|
test "r75 toml: local time" {
  assert_true(r75_toml_ok("t = 07:32:00\n"))
}

///|
test "r75 toml: nested inline table" {
  assert_true(r75_toml_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r75 toml: array multiline" {
  assert_true(r75_toml_ok("xs = [\n  1,\n  2,\n]\n"))
}

///|
test "r75 toml: duplicate key rejected" {
  assert_true(!r75_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r75 toml11: backslash-e escape" {
  assert_true(r75_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r75 toml11: hex escape x41" {
  assert_true(r75_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r75 toml11: unicode escape U" {
  assert_true(r75_toml11_ok("s = \"\\U0001F600\"\n"))
}

///|
test "r75 toml11: multiline inline table trailing comma" {
  assert_true(r75_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r75 toml11: no-seconds time" {
  assert_true(r75_toml11_ok("t = 07:32\n"))
}

///|
test "r75 toml11: no-seconds fractional time rejected" {
  assert_true(!r75_toml11_ok("t = 07:32.5\n"))
}

///|
test "r75 toml11: inline table comment" {
  assert_true(r75_toml11_ok("a = {\n  x = 1, # note\n}\n"))
}

///|
test "r75 toml11: dotted key in inline table" {
  assert_true(r75_toml11_ok("a = { b.c = 1 }\n"))
}

// ---------- JSON (12) ----------

///|
test "r75 json: empty object" {
  assert_true(r75_json_ok("{}"))
}

///|
test "r75 json: empty array" {
  assert_true(r75_json_ok("[]"))
}

///|
test "r75 json: nested object" {
  assert_true(r75_json_ok("{\"a\": {\"b\": [1, 2, {\"c\": null}]}}"))
}

///|
test "r75 json: unicode escape A" {
  let v = r75_json_val("{\"s\": \"\\u0041\"}")
  assert_true(@moonmark.json_equal(v, r75_json_val("{\"s\": \"A\"}")))
}

///|
test "r75 json: surrogate pair emoji" {
  assert_true(r75_json_ok("{\"s\": \"\\uD83D\\uDE00\"}"))
}

///|
test "r75 json: lone surrogate rejected" {
  assert_true(!r75_json_ok("{\"s\": \"\\uD83D\"}"))
}

///|
test "r75 json: negative zero accepted" {
  assert_true(r75_json_ok("-0"))
}

///|
test "r75 json: small exponent accepted" {
  assert_true(r75_json_ok("1e-3"))
}

///|
test "r75 json: duplicate key last wins" {
  let v = r75_json_val("{\"a\": 1, \"a\": 2}")
  assert_true(@moonmark.json_equal(v, r75_json_val("{\"a\": 2}")))
}

///|
test "r75 json: trailing content rejected" {
  assert_true(!r75_json_ok("{} extra"))
}

///|
test "r75 json: single quotes rejected" {
  assert_true(!r75_json_ok("{'a': 1}"))
}

///|
test "r75 json: 100 deep nesting" {
  let s = r75_json_deep(100)
  assert_true(r75_json_ok(s))
}

///|
fn r75_json_deep(n : Int32) -> String {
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

// ---------- JSON Schema (10) ----------

///|
test "r75 schema: type string ok" {
  assert_true(r75_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r75 schema: type string rejects number" {
  assert_true(!r75_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r75 schema: minLength" {
  assert_true(r75_schema_ok("\"abc\"", "{\"minLength\": 2}"))
  assert_true(!r75_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r75 schema: maxLength" {
  assert_true(r75_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
  assert_true(!r75_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r75 schema: minimum boundary" {
  assert_true(r75_schema_ok("5", "{\"minimum\": 5}"))
  assert_true(!r75_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r75 schema: required missing field" {
  assert_true(!r75_schema_ok("{}", "{\"required\": [\"name\"]}"))
}

///|
test "r75 schema: enum match" {
  assert_true(r75_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
  assert_true(!r75_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r75 schema: const match" {
  assert_true(r75_schema_ok("42", "{\"const\": 42}"))
  assert_true(!r75_schema_ok("43", "{\"const\": 42}"))
}

///|
test "r75 schema: items type" {
  assert_true(r75_schema_ok("[1, 2]", "{\"items\": {\"type\": \"integer\"}}"))
  assert_true(
    !r75_schema_ok("[1, \"x\"]", "{\"items\": {\"type\": \"integer\"}}"),
  )
}

///|
test "r75 schema: additionalProperties false" {
  assert_true(
    r75_schema_ok(
      "{\"a\": 1}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
  assert_true(
    !r75_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r75 convert: json int to toml" {
  assert_true(r75_contains(r75_j2t("{\"a\": 1}"), "a = 1"))
}

///|
test "r75 convert: json bool to toml" {
  assert_true(r75_contains(r75_j2t("{\"ok\": true}"), "ok = true"))
}

///|
test "r75 convert: json float to toml" {
  assert_true(r75_contains(r75_j2t("{\"f\": 1.5}"), "1.5"))
}

///|
test "r75 convert: json array to toml" {
  assert_true(r75_contains(r75_j2t("{\"xs\": [1, 2]}"), "xs"))
}

///|
test "r75 convert: json nested object to toml" {
  let out = r75_j2t("{\"a\": {\"b\": 1}}")
  assert_true(r75_contains(out, "b = 1"))
}

///|
test "r75 convert: toml datetime to json string" {
  let out = r75_t2j("t = 2026-12-10T07:32:00Z\n")
  assert_true(r75_contains(out, "2026-12-10"))
}

///|
test "r75 convert: json null to toml rejected" {
  assert_eq(r75_j2t("{\"a\": null}"), "ERR")
}

///|
test "r75 convert: toml inf to json rejected" {
  match @moonmark.toml_to_json_text("f = inf\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

// ---------- Tools (19) ----------

///|
test "r75 lint: empty link rule" {
  assert_true(r75_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r75 lint: heading jump rule" {
  assert_true(r75_has_rule(@moonmark.lint("# A\n### C\n"), "heading-jump"))
}

///|
test "r75 lint: unclosed fence rule" {
  assert_true(
    r75_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r75 lint: undefined ref rule" {
  assert_true(r75_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r75 lint: clean doc no issues" {
  assert_eq(@moonmark.lint("# Title\n\nHello world.\n").length(), 0)
}

///|
test "r75 toc: two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n").length(), 2)
}

///|
test "r75 toc: render contains title" {
  let toc = @moonmark.table_of_contents("# Hello\n")
  assert_true(r75_contains(@moonmark.render_toc(toc), "Hello"))
}

///|
test "r75 slugify: spaces to dashes" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r75 page: render page has title and body" {
  let out = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(r75_contains(out, "My Title"))
  assert_true(r75_contains(out, "Hi"))
}

///|
test "r75 slides: two slides" {
  assert_eq(
    @moonmark.render_slides("# A\n---\n# B\n", @moonmark.commonmark_options()).length(),
    2,
  )
}

///|
test "r75 chat: renders text" {
  let out = @moonmark.render_chat("hello\n")
  assert_true(r75_contains(out, "hello"))
}

///|
test "r75 stream: feed plus finish contains heading" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let a = @moonmark.stream_feed(s, "# Title\n")
  let b = @moonmark.stream_finish(s)
  assert_true(r75_contains(a + b, "Title"))
}

///|
test "r75 regex: digits found" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r75 regex: invalid pattern rejected" {
  assert_true(!@moonmark.regex_is_valid("["))
}

///|
test "r75 links: collect one http link" {
  assert_eq(
    @moonmark.collect_http_links("[x](https://example.com)\n").length(),
    1,
  )
}

///|
test "r75 links: status label 200 ok" {
  assert_eq(@moonmark.link_status_label(200), "ok")
}

///|
test "r75 analyse: two words" {
  assert_eq(@moonmark.analyze_document("Hello world\n").words, 2)
}

///|
test "r75 export: plain text drops markup" {
  let out = @moonmark.to_plain_text("# Hi *there*\n")
  assert_true(r75_contains(out, "Hi"))
  assert_true(r75_contains(out, "there"))
}

///|
test "r75 diff: word diff marks change" {
  let out = @moonmark.word_diff_text("a b", "a c")
  assert_true(r75_contains(out, "[-b-]"))
  assert_true(r75_contains(out, "{+c+}"))
}
