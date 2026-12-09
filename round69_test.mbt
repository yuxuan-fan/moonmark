///|
/// Round-69 tests (small round): expand the suite past 4400 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/slides/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 68's cases: h6/setext/heading-inline variants, nested
/// blockquotes, list delimiters and markers, loose lists, indented
/// code, angle-destination links, collapsed references, GFM tables
/// without outer pipes, single-tilde strikethrough, uppercase task
/// markers, reused footnotes, tagfilter script/iframe, deflist,
/// subscript via commonmark options, TOML digit keys, dotted quoted
/// keys, multiline literal strings, line-ending backslash, signed
/// integers, local dates/times, empty inline tables, TOML 1.1
/// escapes and inline-table comments, JSON number grammar edges,
/// 500/1001-level nesting, schema multipleOf/contains/prefixItems/
/// dependentRequired, conversion of arrays and floats, and tool
/// coverage.

///|
fn r69_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r69_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r69_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r69_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r69_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r69_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r69_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r69_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r69_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r69_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r69_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r69_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r69_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r69_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r69_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

// ---------- Markdown headings (8) ----------

///|
test "r69 md: h6 exact" {
  assert_eq(r69_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r69 md: h1 trailing spaces" {
  assert_eq(r69_md("# Title   \n"), "<h1>Title</h1>\n")
}

///|
test "r69 md: setext h2 dashes" {
  assert_eq(r69_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r69 md: atx h3 closing hashes" {
  assert_eq(r69_md("### Sub ###\n"), "<h3>Sub</h3>\n")
}

///|
test "r69 md: empty heading is empty h2" {
  assert_eq(r69_md("## \n"), "<h2></h2>\n")
}

///|
test "r69 md: heading with inline code" {
  assert_eq(r69_md("# `code` title\n"), "<h1><code>code</code> title</h1>\n")
}

///|
test "r69 md: heading with emphasis" {
  assert_eq(r69_md("# *em* title\n"), "<h1><em>em</em> title</h1>\n")
}

///|
test "r69 md: hr underscore variant" {
  assert_eq(r69_md("___\n"), "<hr />\n")
}

// ---------- Markdown blocks (10) ----------

///|
test "r69 md: nested blockquote" {
  let out = r69_md("> > deep\n")
  assert_true(r69_contains(out, "<blockquote>"))
  assert_true(r69_contains(out, "deep"))
}

///|
test "r69 md: blockquote with heading" {
  let out = r69_md("> # Head\n")
  assert_true(r69_contains(out, "<blockquote>"))
  assert_true(r69_contains(out, "<h1>Head</h1>"))
}

///|
test "r69 md: ordered list start 0" {
  let out = r69_md("0. a\n1. b\n")
  assert_true(r69_contains(out, "start=\"0\""))
  assert_true(r69_contains(out, "a"))
}

///|
test "r69 md: ordered list paren delimiter" {
  let out = r69_md("1) a\n2) b\n")
  assert_true(r69_contains(out, "<ol>"))
  assert_true(r69_contains(out, "a"))
}

///|
test "r69 md: unordered list plus marker" {
  let out = r69_md("+ a\n+ b\n")
  assert_true(r69_contains(out, "<ul>"))
  assert_true(r69_contains(out, "b"))
}

///|
test "r69 md: unordered list star marker" {
  let out = r69_md("* a\n* b\n")
  assert_true(r69_contains(out, "<ul>"))
  assert_true(r69_contains(out, "a"))
}

///|
test "r69 md: loose list items contain paragraphs" {
  let out = r69_md("- a\n\n- b\n")
  assert_true(r69_contains(out, "<li>\n<p>a</p>"))
}

///|
test "r69 md: indented code block" {
  assert_eq(r69_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r69 md: four backtick fence" {
  assert_eq(r69_md("````\n```\n````\n"), "<pre><code>```\n</code></pre>\n")
}

///|
test "r69 md: three line soft break paragraph" {
  assert_eq(r69_md("a\nb\nc\n"), "<p>a\nb\nc</p>\n")
}

// ---------- Markdown links / inline (6) ----------

///|
test "r69 md: link angle destination" {
  let out = r69_md("[t](<http://x/a b>)\n")
  assert_true(r69_contains(out, "href=\"http://x/a%20b\""))
}

///|
test "r69 md: image with title" {
  let out = r69_md("![alt](u.png \"T\")\n")
  assert_true(r69_contains(out, "src=\"u.png\""))
  assert_true(r69_contains(out, "title=\"T\""))
}

///|
test "r69 md: reference link case insensitive label" {
  let out = r69_md("[T][REF]\n\n[ref]: http://x\n")
  assert_true(r69_contains(out, "href=\"http://x\""))
}

///|
test "r69 md: collapsed reference link" {
  let out = r69_md("[t][]\n\n[t]: http://x\n")
  assert_true(r69_contains(out, "href=\"http://x\""))
}

///|
test "r69 md: shortcut link exact" {
  let out = r69_md("[t]\n\n[t]: http://x\n")
  assert_true(r69_contains(out, "<a href=\"http://x\">t</a>"))
}

///|
test "r69 md: code span with double backtick and spaces" {
  assert_eq(r69_md("`` a b ``\n"), "<p><code>a b</code></p>\n")
}

// ---------- GFM / extra / math (17) ----------

///|
test "r69 gfm: table without outer pipes" {
  let out = r69_gfm("a | b\n--- | ---\n1 | 2\n")
  assert_true(r69_contains(out, "<table>"))
  assert_true(r69_contains(out, "1"))
}

///|
test "r69 gfm: table mixed alignment" {
  let out = r69_gfm("| a | b | c |\n|:--|--:|:-:|\n| 1 | 2 | 3 |\n")
  assert_true(r69_contains(out, "align=\"left\""))
  assert_true(r69_contains(out, "align=\"right\""))
  assert_true(r69_contains(out, "align=\"center\""))
}

///|
test "r69 gfm: single tilde strikethrough" {
  let out = r69_gfm("~gone~\n")
  assert_true(r69_contains(out, "<del>gone</del>"))
}

///|
test "r69 gfm: strikethrough with code span" {
  let out = r69_gfm("~~`code`~~\n")
  assert_true(r69_contains(out, "<del>"))
  assert_true(r69_contains(out, "<code>code</code>"))
}

///|
test "r69 gfm: task list uppercase X" {
  let out = r69_gfm("- [X] done\n")
  assert_true(r69_contains(out, "type=\"checkbox\""))
  assert_true(r69_contains(out, "checked"))
}

///|
test "r69 gfm: nested task list" {
  let out = r69_gfm("- [ ] outer\n  - [x] inner\n")
  assert_true(r69_contains(out, "outer"))
  assert_true(r69_contains(out, "inner"))
}

///|
test "r69 gfm: footnote reused twice" {
  let out = r69_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r69_contains(out, "note"))
  assert_true(r69_contains(out, "footnote"))
}

///|
test "r69 gfm: footnote multi paragraph stays in footnote" {
  let out = r69_gfm("a[^1]\n\n[^1]: first\n\n    second\n")
  assert_true(r69_contains(out, "first"))
  assert_true(r69_contains(out, "second"))
}

///|
test "r69 gfm: autolink email" {
  let out = r69_gfm("mail a@b.com now\n")
  assert_true(r69_contains(out, "mailto:a@b.com"))
}

///|
test "r69 gfm: autolink www with path" {
  let out = r69_gfm("see www.example.com/x now\n")
  assert_true(r69_contains(out, "href=\"http://www.example.com/x\""))
}

///|
test "r69 gfm: tagfilter script tag" {
  let out = r69_gfm("<script>alert(1)</script>\n")
  assert_true(r69_contains(out, "&lt;script>"))
  assert_false(r69_contains(out, "<script>"))
}

///|
test "r69 gfm: tagfilter iframe tag" {
  let out = r69_gfm("<iframe src=\"x\"></iframe>\n")
  assert_true(r69_contains(out, "&lt;iframe"))
}

///|
test "r69 extra: definition list single" {
  let out = r69_extra("Term\n: definition\n")
  assert_true(r69_contains(out, "<dl>"))
  assert_true(r69_contains(out, "<dt>Term</dt>"))
  assert_true(r69_contains(out, "definition"))
}

///|
test "r69 extra: subscript renders" {
  let out = r69_sub("H~2~O\n")
  assert_true(r69_contains(out, "<sub>2</sub>"))
}

///|
test "r69 math: display math on own lines" {
  let out = r69_math("$$\nx^2\n$$\n")
  assert_true(r69_contains(out, "math-display"))
  assert_true(r69_contains(out, "x^2"))
}

///|
test "r69 math: escaped dollar preserved" {
  let out = r69_math("\\$5 and \\$10\n")
  assert_true(r69_contains(out, "$5"))
  assert_false(r69_contains(out, "math-inline"))
}

///|
test "r69 math: inline math with subscript" {
  let out = r69_math("$x_1$\n")
  assert_true(r69_contains(out, "math-inline"))
  assert_true(r69_contains(out, "x_1"))
}

// ---------- TOML 1.0 (18) ----------

///|
test "r69 toml: digit key" {
  assert_true(r69_toml_ok("1234 = \"x\"\n"))
}

///|
test "r69 toml: dotted quoted key" {
  assert_true(r69_toml_ok("a.\"b.c\" = 1\n"))
}

///|
test "r69 toml: array of strings" {
  assert_true(r69_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r69 toml: multiline literal string" {
  assert_true(r69_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r69 toml: multiline basic string line ending backslash" {
  assert_true(r69_toml_ok("a = \"\"\"one \\\n  two\"\"\"\n"))
}

///|
test "r69 toml: signed plus integer" {
  assert_true(r69_toml_ok("a = +99\n"))
}

///|
test "r69 toml: negative zero integer" {
  assert_true(r69_toml_ok("a = -0\n"))
}

///|
test "r69 toml: float zero" {
  assert_true(r69_toml_ok("a = 0.0\n"))
}

///|
test "r69 toml: negative inf" {
  assert_true(r69_toml_ok("a = -inf\n"))
}

///|
test "r69 toml: negative nan" {
  assert_true(r69_toml_ok("a = -nan\n"))
}

///|
test "r69 toml: local date" {
  assert_true(r69_toml_ok("a = 1979-05-27\n"))
}

///|
test "r69 toml: local time" {
  assert_true(r69_toml_ok("a = 07:32:00\n"))
}

///|
test "r69 toml: local time fractional seconds" {
  assert_true(r69_toml_ok("a = 07:32:00.999\n"))
}

///|
test "r69 toml: table header dotted" {
  assert_true(r69_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r69 toml: super table after subtable" {
  assert_true(r69_toml_ok("[a.b]\nc = 1\n[a]\nd = 2\n"))
}

///|
test "r69 toml: empty inline table" {
  assert_true(r69_toml_ok("a = {}\n"))
}

///|
test "r69 toml: empty array" {
  assert_true(r69_toml_ok("a = []\n"))
}

///|
test "r69 toml: duplicate table rejected" {
  assert_false(r69_toml_ok("[a]\nb = 1\n[a]\nc = 2\n"))
}

// ---------- TOML 1.0 rejections / values (4) ----------

///|
test "r69 toml: bare key dash underscore" {
  assert_true(r69_toml_ok("a-b_c = 1\n"))
}

///|
test "r69 toml: unicode escape in string" {
  assert_true(r69_toml_ok("a = \"\\u00E9\"\n"))
}

///|
test "r69 toml: json text for datetime" {
  let out = r69_toml_json("a = 1979-05-27\n")
  assert_true(r69_contains(out, "1979-05-27"))
}

///|
test "r69 toml: array of tables json contains key" {
  let out = r69_toml_json("[[a]]\nb = 1\n")
  assert_true(r69_contains(out, "\"b\""))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r69 toml11: escape e in string" {
  assert_true(r69_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "r69 toml11: escape x7a" {
  assert_true(r69_toml11_ok("a = \"\\x7A\"\n"))
}

///|
test "r69 toml11: multiline inline table with comment" {
  assert_true(r69_toml11_ok("a = {\n b = 1, # note\n c = 2\n}\n"))
}

///|
test "r69 toml11: inline table trailing comma and newline" {
  assert_true(r69_toml11_ok("a = { b = 1,\n c = 2,\n}\n"))
}

///|
test "r69 toml11: time fractional seconds" {
  assert_true(r69_toml11_ok("a = 07:32:00.5\n"))
}

///|
test "r69 toml11: escape e rejected in 1.0" {
  assert_false(r69_toml_ok("a = \"\\e\"\n"))
}

///|
test "r69 toml11: multiline inline table rejected in 1.0" {
  assert_false(r69_toml_ok("a = {\n b = 1\n}\n"))
}

///|
test "r69 toml11: x escape rejected in 1.0" {
  assert_false(r69_toml_ok("a = \"\\x7A\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r69 json: number zero ok" {
  assert_true(r69_json_ok("0"))
}

///|
test "r69 json: number negative zero point zero" {
  assert_eq(r69_json_ser("-0.0"), "-0.0")
}

///|
test "r69 json: unicode escape serializes as char" {
  assert_eq(r69_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r69 json: empty string key" {
  assert_true(r69_json_ok("{\"\": 1}"))
}

///|
test "r69 json: nested empty arrays" {
  assert_true(r69_json_ok("[[[]]]"))
}

///|
test "r69 json: small exponent ok" {
  assert_true(r69_json_ok("1e-9"))
}

///|
test "r69 json: plus sign rejected" {
  assert_false(r69_json_ok("+1"))
}

///|
test "r69 json: leading dot rejected" {
  assert_false(r69_json_ok(".5"))
}

///|
test "r69 json: trailing dot rejected" {
  assert_false(r69_json_ok("1."))
}

///|
test "r69 json: NaN rejected" {
  assert_false(r69_json_ok("NaN"))
}

///|
test "r69 json: single quotes rejected" {
  assert_false(r69_json_ok("'a'"))
}

///|
test "r69 json: trailing comma rejected" {
  assert_false(r69_json_ok("[1, 2,]"))
}

///|
test "r69 json: nesting 500 ok" {
  let mut s = ""
  for _ in 0..<500 {
    s = s + "["
  }
  for _ in 0..<500 {
    s = s + "]"
  }
  assert_true(r69_json_ok(s))
}

///|
test "r69 json: nesting 1001 rejected" {
  let mut s = ""
  for _ in 0..<1001 {
    s = s + "["
  }
  for _ in 0..<1001 {
    s = s + "]"
  }
  assert_false(r69_json_ok(s))
}

// ---------- JSON Schema (12) ----------

///|
test "r69 schema: minimum maximum inclusive" {
  assert_true(
    r69_schema_ok("5", "{\"type\": \"number\", \"minimum\": 5, \"maximum\": 5}"),
  )
  assert_false(r69_schema_ok("6", "{\"type\": \"number\", \"maximum\": 5}"))
}

///|
test "r69 schema: multipleOf" {
  assert_true(r69_schema_ok("6", "{\"type\": \"number\", \"multipleOf\": 3}"))
  assert_false(r69_schema_ok("7", "{\"type\": \"number\", \"multipleOf\": 3}"))
}

///|
test "r69 schema: minLength maxLength" {
  assert_true(
    r69_schema_ok(
      "\"ab\"", "{\"type\": \"string\", \"minLength\": 2, \"maxLength\": 2}",
    ),
  )
  assert_false(
    r69_schema_ok("\"a\"", "{\"type\": \"string\", \"minLength\": 2}"),
  )
}

///|
test "r69 schema: uniqueItems rejects dup" {
  assert_false(
    r69_schema_ok("[1, 1]", "{\"type\": \"array\", \"uniqueItems\": true}"),
  )
  assert_true(
    r69_schema_ok("[1, 2]", "{\"type\": \"array\", \"uniqueItems\": true}"),
  )
}

///|
test "r69 schema: contains" {
  assert_true(
    r69_schema_ok(
      "[1, 2]", "{\"type\": \"array\", \"contains\": {\"const\": 2}}",
    ),
  )
  assert_false(
    r69_schema_ok(
      "[1, 3]", "{\"type\": \"array\", \"contains\": {\"const\": 2}}",
    ),
  )
}

///|
test "r69 schema: prefixItems" {
  assert_true(
    r69_schema_ok(
      "[1, \"a\"]", "{\"prefixItems\": [{\"type\": \"number\"}, {\"type\": \"string\"}]}",
    ),
  )
  assert_false(
    r69_schema_ok(
      "[\"a\", 1]", "{\"prefixItems\": [{\"type\": \"number\"}, {\"type\": \"string\"}]}",
    ),
  )
}

///|
test "r69 schema: dependentRequired" {
  let s = "{\"type\": \"object\", \"dependentRequired\": {\"a\": [\"b\"]}}"
  assert_false(r69_schema_ok("{\"a\": 1}", s))
  assert_true(r69_schema_ok("{\"a\": 1, \"b\": 2}", s))
}

///|
test "r69 schema: enum numbers" {
  assert_true(r69_schema_ok("2", "{\"enum\": [1, 2, 3]}"))
  assert_false(r69_schema_ok("4", "{\"enum\": [1, 2, 3]}"))
}

///|
test "r69 schema: const null" {
  assert_true(r69_schema_ok("null", "{\"const\": null}"))
  assert_false(r69_schema_ok("0", "{\"const\": null}"))
}

///|
test "r69 schema: additionalProperties false with pattern" {
  let s = "{\"type\": \"object\", \"properties\": {\"a\": {}}, \"patternProperties\": {\"^x\": {}}, \"additionalProperties\": false}"
  assert_true(r69_schema_ok("{\"a\": 1, \"x1\": 2}", s))
  assert_false(r69_schema_ok("{\"a\": 1, \"b\": 2}", s))
}

///|
test "r69 schema: nested property type" {
  let s = "{\"type\": \"object\", \"properties\": {\"a\": {\"type\": \"object\", \"properties\": {\"b\": {\"type\": \"string\"}}}}}"
  assert_true(r69_schema_ok("{\"a\": {\"b\": \"x\"}}", s))
  assert_false(r69_schema_ok("{\"a\": {\"b\": 1}}", s))
}

///|
test "r69 schema: boolean schema true accepts all" {
  assert_true(r69_schema_ok("1", "true"))
  assert_true(r69_schema_ok("\"x\"", "true"))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r69 conv: json array of objects to toml" {
  let out = r69_j2t("{\"a\": [{\"b\": 1}]}")
  assert_true(r69_contains(out, "[[a]]"))
  assert_true(r69_contains(out, "b = 1"))
}

///|
test "r69 conv: json nested arrays to toml" {
  let out = r69_j2t("{\"a\": [[1, 2], [3]]}")
  assert_true(r69_contains(out, "a = [[1, 2], [3]]"))
}

///|
test "r69 conv: json float to toml" {
  let out = r69_j2t("{\"a\": 1.5}")
  assert_true(r69_contains(out, "a = 1.5"))
}

///|
test "r69 conv: json string with quotes to toml" {
  let out = r69_j2t("{\"a\": \"say \\\"hi\\\"\"}")
  assert_true(r69_contains(out, "a = "))
  assert_true(r69_contains(out, "hi"))
}

///|
test "r69 conv: toml array of tables to json" {
  let out = r69_t2j("[[a]]\nb = 1\n[[a]]\nb = 2\n")
  assert_true(r69_contains(out, "\"a\""))
  assert_true(r69_contains(out, "2"))
}

///|
test "r69 conv: toml string to json" {
  let out = r69_t2j("a = \"hello\"\n")
  assert_true(r69_contains(out, "\"hello\""))
}

///|
test "r69 conv: toml int to json" {
  let out = r69_t2j("a = 42\n")
  assert_true(r69_contains(out, "42"))
}

///|
test "r69 conv: toml bool false to json" {
  let out = r69_t2j("a = false\n")
  assert_true(r69_contains(out, "false"))
}

// ---------- Tools (12) ----------

///|
test "r69 tool: lint malformed link" {
  assert_true(
    r69_has_rule(@moonmark.lint("[t](ht tp://x)\n"), "malformed-link"),
  )
}

///|
test "r69 tool: lint table columns mismatch" {
  assert_true(
    r69_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r69 tool: lint undefined footnote" {
  assert_true(r69_has_rule(@moonmark.lint("text[^x]\n"), "undefined-footnote"))
}

///|
test "r69 tool: lint clean doc has no issues" {
  let issues = @moonmark.lint("# Title\n\nSome text.\n")
  assert_eq(issues.length(), 0)
}

///|
test "r69 tool: toc chinese anchor retained" {
  let entries = @moonmark.table_of_contents("# 你好\n")
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].anchor, "你好")
}

///|
test "r69 tool: slugify double space keeps double hyphen" {
  assert_eq(@moonmark.slugify("Hello  World"), "hello--world")
}

///|
test "r69 tool: plain text export contains words" {
  let out = @moonmark.to_plain_text("# Title\n\nbody text\n")
  assert_true(r69_contains(out, "Title"))
  assert_true(r69_contains(out, "body text"))
}

///|
test "r69 tool: latex export contains title" {
  let out = @moonmark.to_latex("# Title\n")
  assert_true(r69_contains(out, "Title"))
}

///|
test "r69 tool: page render strips front matter" {
  let out = @moonmark.render_page("---\ntitle: Hi\n---\n\n# T\n", "T")
  assert_true(r69_contains(out, "T"))
  assert_false(r69_contains(out, "title: Hi"))
}

///|
test "r69 tool: chat render drops script block" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_false(r69_contains(out, "<script>"))
}

///|
test "r69 tool: slides split on separator" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
}

///|
test "r69 tool: diff same docs all unchanged" {
  let entries = @moonmark.diff_documents("a\n", "a\n")
  let (added, removed, _, _) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
}
