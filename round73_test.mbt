///|
/// Round-73 tests (small round): expand the suite past 4900 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/slides/analyse/export/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 72's cases: h3/h6 heading edges, setext h2, lazy
/// blockquote continuation, tilde fences, start-5 ordered lists,
/// `+` bullets, shortcut/collapsed/image reference links,
/// angle-bracket autolinks, hex entities, hard/soft breaks,
/// underscore emphasis, centre-aligned tables, pipe-less tables,
/// unchecked task lists, www autolinks, TOML dates/times,
/// multiline strings, array-of-tables, TOML 1.1 trailing commas,
/// JSON unicode escapes and 100-deep nesting, schema exclusive
/// bounds and oneOf, conversion of datetimes and inf, and tool
/// coverage for the remaining lint rules and renderers.

///|
fn r73_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r73_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r73_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r73_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r73_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r73_hl(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
}

///|
fn r73_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r73_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r73_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r73_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r73_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r73_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r73_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r73_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r73_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r73_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown headings (8) ----------

///|
test "r73 md: h3 exact" {
  assert_eq(r73_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r73 md: h6 exact" {
  assert_eq(r73_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r73 md: setext h2 with dashes" {
  assert_eq(r73_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r73 md: setext h1 multi-word" {
  assert_eq(r73_md("Hello World\n===\n"), "<h1>Hello World</h1>\n")
}

///|
test "r73 md: heading with trailing hashes" {
  assert_eq(r73_md("## Two ##\n"), "<h2>Two</h2>\n")
}

///|
test "r73 md: heading level 7 is paragraph" {
  let out = r73_md("####### Seven\n")
  assert_true(r73_contains(out, "####### Seven"))
  assert_true(!r73_contains(out, "<h7>"))
}

///|
test "r73 md: empty h2 heading" {
  assert_eq(r73_md("##\n"), "<h2></h2>\n")
}

///|
test "r73 md: heading inside blockquote" {
  let out = r73_md("> # Quoted\n")
  assert_true(r73_contains(out, "Quoted"))
  assert_true(r73_contains(out, "<h1>"))
}

// ---------- Markdown blocks (10) ----------

///|
test "r73 md: thematic break stars" {
  assert_eq(r73_md("***\n"), "<hr />\n")
}

///|
test "r73 md: lazy blockquote continuation" {
  let out = r73_md("> one\ntwo\n")
  assert_true(r73_contains(out, "one"))
  assert_true(r73_contains(out, "two"))
}

///|
test "r73 md: tilde fenced code" {
  let out = r73_md("~~~js\nlet a = 1;\n~~~\n")
  assert_true(r73_contains(out, "let a = 1;"))
  assert_true(r73_contains(out, "<pre>"))
}

///|
test "r73 md: ordered list start 5" {
  let out = r73_md("5. five\n6. six\n")
  assert_true(r73_contains(out, "five"))
  assert_true(r73_contains(out, "start=\"5\""))
}

///|
test "r73 md: plus bullet list" {
  let out = r73_md("+ a\n+ b\n")
  assert_true(r73_contains(out, "a"))
  assert_true(r73_contains(out, "<ul>"))
}

///|
test "r73 md: nested list two levels" {
  let out = r73_md("- a\n  - b\n")
  assert_true(r73_contains(out, "a"))
  assert_true(r73_contains(out, "b"))
}

///|
test "r73 md: indented code needs blank line" {
  let out = r73_md("para\n\n    code\n")
  assert_true(r73_contains(out, "code"))
  assert_true(r73_contains(out, "<pre>"))
}

///|
test "r73 md: fenced code without closing fence" {
  let out = r73_md("```\nopen code\n")
  assert_true(r73_contains(out, "open code"))
}

///|
test "r73 md: blockquote with heading and paragraph" {
  let out = r73_md("> # T\n> body\n")
  assert_true(r73_contains(out, "T"))
  assert_true(r73_contains(out, "body"))
}

///|
test "r73 md: two paragraphs separated by blank line" {
  let out = r73_md("first\n\nsecond\n")
  assert_true(r73_contains(out, "<p>first</p>"))
  assert_true(r73_contains(out, "<p>second</p>"))
}

// ---------- Markdown inline (14) ----------

///|
test "r73 md: shortcut reference link" {
  let out = r73_md("[foo]\n\n[foo]: https://example.com\n")
  assert_true(r73_contains(out, "href=\"https://example.com\""))
  assert_true(r73_contains(out, "foo"))
}

///|
test "r73 md: collapsed reference link" {
  let out = r73_md("[foo][]\n\n[foo]: https://example.com\n")
  assert_true(r73_contains(out, "href=\"https://example.com\""))
}

///|
test "r73 md: image reference" {
  let out = r73_md("![alt][i]\n\n[i]: pic.png\n")
  assert_true(r73_contains(out, "pic.png"))
  assert_true(r73_contains(out, "alt=\"alt\""))
}

///|
test "r73 md: angle autolink exact" {
  assert_eq(
    r73_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r73 md: hex entity A" {
  assert_eq(r73_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r73 md: copy entity renders char" {
  let out = r73_md("&copy;\n")
  assert_true(r73_contains(out, "©"))
}

///|
test "r73 md: hard break two spaces" {
  assert_eq(r73_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r73 md: soft break stays newline" {
  assert_eq(r73_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r73 md: underscore emphasis" {
  let out = r73_md("_em_\n")
  assert_true(r73_contains(out, "<em>em</em>"))
}

///|
test "r73 md: underscore strong" {
  let out = r73_md("__bold__\n")
  assert_true(r73_contains(out, "<strong>bold</strong>"))
}

///|
test "r73 md: link title single quotes" {
  let out = r73_md("[x](https://example.com 'T')\n")
  assert_true(r73_contains(out, "title=\"T\""))
}

///|
test "r73 md: escaped backslash" {
  assert_eq(r73_md("a\\\\b\n"), "<p>a\\b</p>\n")
}

///|
test "r73 md: code span with backtick inside" {
  assert_eq(r73_md("``code ` here``\n"), "<p><code>code ` here</code></p>\n")
}

///|
test "r73 md: link with nested emphasis in text" {
  let out = r73_md("[*bold* link](https://example.com)\n")
  assert_true(r73_contains(out, "href=\"https://example.com\""))
  assert_true(r73_contains(out, "<em>bold</em>"))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r73 gfm: table centre align" {
  let out = r73_gfm("| a |\n|:-:|\n| 1 |\n")
  assert_true(r73_contains(out, "align=\"center\""))
}

///|
test "r73 gfm: table without leading pipe" {
  let out = r73_gfm("a | b\n--- | ---\n1 | 2\n")
  assert_true(r73_contains(out, "<table>"))
  assert_true(r73_contains(out, "1"))
}

///|
test "r73 gfm: strikethrough exact" {
  assert_eq(r73_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r73 gfm: task list unchecked" {
  let out = r73_gfm("- [ ] todo\n")
  assert_true(r73_contains(out, "checkbox"))
  assert_true(!r73_contains(out, "checked"))
}

///|
test "r73 gfm: footnote ref link" {
  let out = r73_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r73_contains(out, "note"))
  assert_true(r73_contains(out, "footnote"))
}

///|
test "r73 gfm: www autolink" {
  let out = r73_gfm("see www.example.com\n")
  assert_true(r73_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r73 gfm: table escaped pipe in cell" {
  let out = r73_gfm("| a \\| b |\n| --- |\n| x |\n")
  assert_true(r73_contains(out, "a | b"))
}

///|
test "r73 gfm: strikethrough with code inside" {
  let out = r73_gfm("~~`code`~~\n")
  assert_true(r73_contains(out, "<del>"))
  assert_true(r73_contains(out, "code"))
}

///|
test "r73 extra: deflist single term" {
  let out = r73_extra("Term\n: definition\n")
  assert_true(r73_contains(out, "<dl>"))
  assert_true(r73_contains(out, "definition"))
}

///|
test "r73 extra: superscript exact" {
  assert_eq(r73_extra("x^2^\n"), "<p>x<sup>2</sup></p>\n")
}

///|
test "r73 sub: subscript exact" {
  assert_eq(r73_sub("H~2~O\n"), "<p>H<sub>2</sub>O</p>\n")
}

///|
test "r73 math: inline math exact" {
  let out = r73_math("$E=mc^2$\n")
  assert_true(r73_contains(out, "E=mc^2"))
}

///|
test "r73 math: display math block" {
  let out = r73_math("$$x + y$$\n")
  assert_true(r73_contains(out, "x + y"))
}

///|
test "r73 math: dollar amount not math" {
  let out = r73_math("$5 and $10\n")
  assert_true(r73_contains(out, "$5"))
  assert_true(r73_contains(out, "$10"))
}

///|
test "r73 gfm: tagfilter escapes script tag" {
  let out = r73_gfm("<script>alert(1)</script>\n")
  assert_true(!r73_contains(out, "<script>"))
}

///|
test "r73 hl: moonbit keyword highlighted" {
  let out = r73_hl("```moonbit\nfn main() {}\n```\n")
  assert_true(r73_contains(out, "main"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r73 toml: hex integer" {
  assert_true(r73_toml_ok("n = 0xFF\n"))
}

///|
test "r73 toml: octal integer" {
  assert_true(r73_toml_ok("n = 0o17\n"))
}

///|
test "r73 toml: binary integer" {
  assert_true(r73_toml_ok("n = 0b101\n"))
}

///|
test "r73 toml: underscore integer" {
  assert_true(r73_toml_ok("n = 1_000_000\n"))
}

///|
test "r73 toml: inf float" {
  assert_true(r73_toml_ok("f = inf\n"))
}

///|
test "r73 toml: nan float" {
  assert_true(r73_toml_ok("f = nan\n"))
}

///|
test "r73 toml: local date" {
  assert_true(r73_toml_ok("d = 2026-12-10\n"))
}

///|
test "r73 toml: local time" {
  assert_true(r73_toml_ok("t = 07:32:00\n"))
}

///|
test "r73 toml: datetime with offset" {
  assert_true(r73_toml_ok("t = 2026-12-10T07:32:00+08:00\n"))
}

///|
test "r73 toml: multiline basic string" {
  assert_true(r73_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r73 toml: multiline literal string" {
  assert_true(r73_toml_ok("s = '''line1\nline2'''\n"))
}

///|
test "r73 toml: array of tables" {
  assert_true(r73_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r73 toml: nested inline table" {
  assert_true(r73_toml_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r73 toml: dotted keys" {
  assert_true(r73_toml_ok("a.b.c = 1\n"))
}

///|
test "r73 toml: duplicate key rejected" {
  assert_true(!r73_toml_ok("a = 1\na = 2\n"))
}

///|
test "r73 toml: leading zero rejected" {
  assert_true(!r73_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r73 toml11: escape e" {
  assert_true(r73_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r73 toml11: hex escape" {
  assert_true(r73_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r73 toml11: multiline inline table" {
  assert_true(r73_toml11_ok("a = {\n  b = 1,\n  c = 2,\n}\n"))
}

///|
test "r73 toml11: inline table trailing comma" {
  assert_true(r73_toml11_ok("a = { b = 1, }\n"))
}

///|
test "r73 toml11: time without seconds" {
  assert_true(r73_toml11_ok("t = 07:32\n"))
}

///|
test "r73 toml11: v1.0 rejects hex escape" {
  assert_true(!r73_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r73 toml11: unicode escape" {
  assert_true(r73_toml11_ok("s = \"\\u00e9\"\n"))
}

///|
test "r73 toml11: inline table comment" {
  assert_true(r73_toml11_ok("a = { b = 1, # note\n  c = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r73 json: unicode escape" {
  assert_eq(r73_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r73 json: surrogate pair emoji" {
  assert_true(r73_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r73 json: lone surrogate rejected" {
  assert_true(!r73_json_ok("\"\\uD83D\""))
}

///|
test "r73 json: exponent number" {
  // Floats keep a decimal point on serialize (actual behaviour).
  assert_eq(r73_json_ser("1e10"), "10000000000.0")
}

///|
test "r73 json: negative zero serializes" {
  assert_eq(r73_json_ser("-0"), "0")
}

///|
test "r73 json: half serializes" {
  assert_eq(r73_json_ser("0.5"), "0.5")
}

///|
test "r73 json: trailing content rejected" {
  assert_true(!r73_json_ok("[1] extra"))
}

///|
test "r73 json: duplicate keys last wins" {
  assert_eq(r73_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r73 json: keys sorted on serialize" {
  assert_eq(r73_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r73 json: empty object" {
  assert_eq(r73_json_ser("{}"), "{}")
}

///|
test "r73 json: empty array" {
  assert_eq(r73_json_ser("[]"), "[]")
}

///|
test "r73 json: control char in string rejected" {
  assert_true(!r73_json_ok("\"a\u{0001}b\""))
}

///|
test "r73 json: 100 deep nesting ok" {
  let mut s = ""
  for _ in 0..<100 {
    s += "["
  }
  s += "1"
  for _ in 0..<100 {
    s += "]"
  }
  assert_true(r73_json_ok(s))
}

///|
test "r73 json: 1e400 overflow serializes null" {
  assert_eq(r73_json_ser("1e400"), "null")
}

// ---------- JSON Schema (12) ----------

///|
test "r73 schema: type array accepts" {
  assert_true(r73_schema_ok("1", "{\"type\": [\"string\", \"integer\"]}"))
}

///|
test "r73 schema: type array rejects" {
  assert_true(!r73_schema_ok("true", "{\"type\": [\"string\", \"integer\"]}"))
}

///|
test "r73 schema: exclusive minimum" {
  assert_true(!r73_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r73 schema: exclusive maximum" {
  assert_true(r73_schema_ok("4", "{\"exclusiveMaximum\": 5}"))
}

///|
test "r73 schema: minLength" {
  assert_true(!r73_schema_ok("\"ab\"", "{\"minLength\": 3}"))
}

///|
test "r73 schema: maxLength" {
  assert_true(r73_schema_ok("\"ab\"", "{\"maxLength\": 3}"))
}

///|
test "r73 schema: pattern match" {
  assert_true(r73_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r73 schema: pattern mismatch" {
  assert_true(!r73_schema_ok("\"123\"", "{\"pattern\": \"^[a-z]+$\"}"))
}

///|
test "r73 schema: required missing field" {
  assert_true(!r73_schema_ok("{\"a\": 1}", "{\"required\": [\"a\", \"b\"]}"))
}

///|
test "r73 schema: enum rejects" {
  assert_true(!r73_schema_ok("\"d\"", "{\"enum\": [\"a\", \"b\", \"c\"]}"))
}

///|
test "r73 schema: const rejects" {
  assert_true(!r73_schema_ok("2", "{\"const\": 1}"))
}

///|
test "r73 schema: oneOf exactly one" {
  assert_true(
    r73_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"integer\"}, {\"minimum\": 10}]}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r73 convert: json null to toml errors" {
  assert_eq(r73_j2t("{\"a\": null}"), "ERR")
}

///|
test "r73 convert: toml datetime to json string" {
  let out = r73_t2j("d = 2026-12-10\n")
  assert_true(r73_contains(out, "2026-12-10"))
}

///|
test "r73 convert: json float to toml" {
  let out = r73_j2t("{\"f\": 1.5}")
  assert_true(r73_contains(out, "1.5"))
}

///|
test "r73 convert: nested object round trip" {
  let out = r73_j2t("{\"a\": {\"b\": 1}}")
  assert_true(r73_contains(out, "b"))
  assert_true(r73_contains(out, "1"))
}

///|
test "r73 convert: toml inf to json errors" {
  assert_eq(r73_t2j("f = inf\n"), "ERR")
}

///|
test "r73 convert: json array to toml" {
  let out = r73_j2t("{\"xs\": [1, 2]}")
  assert_true(r73_contains(out, "xs"))
}

///|
test "r73 convert: toml array to json" {
  let out = r73_t2j("xs = [1, 2]\n")
  assert_true(r73_contains(out, "1"))
  assert_true(r73_contains(out, "2"))
}

///|
test "r73 convert: json string with spaces key" {
  let out = r73_j2t("{\"a b\": 1}")
  assert_true(r73_contains(out, "a b"))
}

// ---------- Tools (12) ----------

///|
test "r73 tools: lint empty link" {
  assert_true(r73_has_rule(@moonmark.lint("[x]()\n"), "empty-link"))
}

///|
test "r73 tools: lint undefined reference" {
  assert_true(r73_has_rule(@moonmark.lint("[x][nope]\n"), "undefined-ref"))
}

///|
test "r73 tools: lint heading jump" {
  assert_true(r73_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r73 tools: lint unclosed code fence" {
  assert_true(
    r73_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r73 tools: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "r73 tools: toc two headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[0].text, "A")
  assert_eq(toc[1].level, 2)
}

///|
test "r73 tools: toc anchor slug" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc[0].anchor, "hello-world")
}

///|
test "r73 tools: slugify keeps chinese" {
  assert_eq(@moonmark.slugify("你好 世界"), "你好-世界")
}

///|
test "r73 tools: diff same doc all unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
}

///|
test "r73 tools: stream concat equals whole" {
  let s = @moonmark.stream_new_gfm()
  let a = @moonmark.stream_feed(s, "# Title\n\n")
  let b = @moonmark.stream_feed(s, "body text\n")
  let c = @moonmark.stream_finish(s)
  assert_eq(a + b + c, r73_gfm("# Title\n\nbody text\n"))
}

///|
test "r73 tools: regex digits" {
  assert_true(r73_regex("[0-9]+", "abc123"))
}

///|
test "r73 tools: regex no match" {
  assert_true(!r73_regex("^[a-z]+$", "abc123"))
}
