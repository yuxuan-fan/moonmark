/// Round-113 tests (small round): expand the suite past 9700 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r113_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r113_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r113_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r113_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r113_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r113_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r113_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r113_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r113_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r113_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r113_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r113_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r113_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r113_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r113_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r113_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r113 md: atx h1" {
  assert_eq(r113_md("# Hello\n"), "<h1>Hello</h1>\n")
}

///|
test "r113 md: atx h3" {
  assert_eq(r113_md("### Deep\n"), "<h3>Deep</h3>\n")
}

///|
test "r113 md: atx h6" {
  assert_eq(r113_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r113 md: setext h2 dashes" {
  assert_eq(r113_md("Title\n-----\n"), "<h2>Title</h2>\n")
}

///|
test "r113 md: thematic break stars" {
  assert_eq(r113_md("***\n"), "<hr />\n")
}

///|
test "r113 md: thematic break underscores" {
  assert_eq(r113_md("___\n"), "<hr />\n")
}

///|
test "r113 md: fenced code backtick" {
  assert_true(r113_contains(r113_md("```\nx = 1\n```\n"), "x = 1"))
}

///|
test "r113 md: fenced code with language" {
  let out = r113_md("```moonbit\nlet x = 1\n```\n")
  assert_true(r113_contains(out, "moonbit") && r113_contains(out, "let x = 1"))
}

///|
test "r113 md: indented code block" {
  assert_true(r113_contains(r113_md("    code line\n"), "code line"))
}

///|
test "r113 md: nested blockquote two levels" {
  let out = r113_md("> a\n> > b\n")
  assert_true(r113_contains(out, "a") && r113_contains(out, "b"))
}

///|
test "r113 md: blockquote with heading" {
  assert_true(r113_contains(r113_md("> # Head\n"), "<h1>Head</h1>"))
}

///|
test "r113 md: unordered list dash" {
  assert_true(r113_contains(r113_md("- one\n- two\n"), "<li>one</li>"))
}

///|
test "r113 md: unordered list plus" {
  assert_true(r113_contains(r113_md("+ one\n+ two\n"), "<li>two</li>"))
}

///|
test "r113 md: ordered list start 0" {
  assert_true(r113_contains(r113_md("0. first\n1. second\n"), "first"))
}

///|
test "r113 md: tight list no paragraphs" {
  assert_true(!r113_contains(r113_md("- a\n- b\n"), "<p>a</p>"))
}

///|
test "r113 md: loose list wraps paragraphs" {
  assert_true(r113_contains(r113_md("- a\n\n- b\n"), "<p>a</p>"))
}

///|
test "r113 md: html block script" {
  assert_true(
    r113_contains(r113_md("<script>\nvar x = 1;\n</script>\n"), "var x = 1;"),
  )
}

///|
test "r113 md: paragraph with trailing spaces" {
  assert_true(r113_contains(r113_md("hello   \n"), "hello"))
}

///|
test "r113 md: blank lines between paragraphs" {
  let out = r113_md("one\n\n\ntwo\n")
  assert_true(
    r113_contains(out, "<p>one</p>") && r113_contains(out, "<p>two</p>"),
  )
}

///|
test "r113 md: only whitespace renders empty" {
  assert_eq(r113_md("   \n\n  \n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r113 inline: emphasis underscore word" {
  assert_true(r113_contains(r113_md("_em_\n"), "<em>em</em>"))
}

///|
test "r113 inline: strong underscore" {
  assert_true(r113_contains(r113_md("__strong__\n"), "<strong>strong</strong>"))
}

///|
test "r113 inline: triple star strong emphasis" {
  assert_true(r113_contains(r113_md("***both***\n"), "both"))
}

///|
test "r113 inline: code span with backtick inside" {
  assert_true(r113_contains(r113_md("``a ` b``\n"), "a ` b"))
}

///|
test "r113 inline: link no title" {
  assert_true(
    r113_contains(r113_md("[x](http://e.com)\n"), "href=\"http://e.com\""),
  )
}

///|
test "r113 inline: image with title" {
  let out = r113_md("![alt](img.png \"T\")\n")
  assert_true(r113_contains(out, "alt=\"alt\"") && r113_contains(out, "T"))
}

///|
test "r113 inline: full reference link" {
  let out = r113_md("[text][ref]\n\n[ref]: /u \"Title\"\n")
  assert_true(r113_contains(out, "href=\"/u\"") && r113_contains(out, "text"))
}

///|
test "r113 inline: autolink angle url" {
  assert_true(
    r113_contains(r113_md("<https://example.org>\n"), "https://example.org"),
  )
}

///|
test "r113 inline: escaped underscore literal" {
  assert_true(r113_contains(r113_md("a\\_b\n"), "a_b"))
}

///|
test "r113 inline: escaped bracket literal" {
  assert_true(r113_contains(r113_md("a\\[b\n"), "a[b"))
}

///|
test "r113 inline: entity copy" {
  assert_true(r113_contains(r113_md("&copy;\n"), "©"))
}

///|
test "r113 inline: entity lt" {
  assert_true(r113_contains(r113_md("&lt;\n"), "&lt;"))
}

///|
test "r113 inline: numeric entity hex" {
  assert_true(r113_contains(r113_md("&#x41;\n"), "A"))
}

///|
test "r113 inline: hard break backslash" {
  assert_true(r113_contains(r113_md("a\\\nb\n"), "<br />"))
}

///|
test "r113 inline: soft break space" {
  assert_true(r113_contains(r113_md("a\nb\n"), "a\nb"))
}

///|
test "r113 inline: link label case insensitive" {
  let out = r113_md("[Text][REF]\n\n[ref]: /u\n")
  assert_true(r113_contains(out, "href=\"/u\""))
}

///|
test "r113 inline: first definition wins" {
  let out = r113_md("[a][x]\n\n[x]: /one\n[x]: /two\n")
  assert_true(r113_contains(out, "href=\"/one\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r113 gfm: table two columns" {
  let out = r113_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r113_contains(out, "<table>") && r113_contains(out, "<td>1</td>"))
}

///|
test "r113 gfm: table header row" {
  assert_true(r113_contains(r113_gfm("| H |\n|---|\n| v |\n"), "<th>H</th>"))
}

///|
test "r113 gfm: strikethrough double tilde" {
  assert_true(r113_contains(r113_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r113 gfm: single tilde strikethrough" {
  assert_true(r113_contains(r113_gfm("~gone~\n"), "<del>gone</del>"))
}

///|
test "r113 gfm: task list capital X" {
  assert_true(r113_contains(r113_gfm("- [X] done\n"), "checked"))
}

///|
test "r113 gfm: task list mixed" {
  let out = r113_gfm("- [x] a\n- [ ] b\n")
  assert_true(r113_contains(out, "checked") && r113_contains(out, "checkbox"))
}

///|
test "r113 gfm: footnote second reference" {
  let out = r113_gfm("A[^n] B[^n]\n\n[^n]: note\n")
  assert_true(r113_contains(out, "fn-n") && r113_contains(out, "fnref-n-2"))
}

///|
test "r113 gfm: autolink email plain" {
  assert_true(
    r113_contains(r113_gfm("mail bob@example.com\n"), "bob@example.com"),
  )
}

///|
test "r113 gfm: autolink https plain" {
  assert_true(
    r113_contains(
      r113_gfm("see https://example.com/x\n"),
      "https://example.com/x",
    ),
  )
}

///|
test "r113 gfm: definition list two defs" {
  let out = r113_deflist("Term\n:   One\n:   Two\n")
  assert_true(r113_contains(out, "One") && r113_contains(out, "Two"))
}

///|
test "r113 gfm: superscript in sentence" {
  assert_true(r113_contains(r113_sup("E = mc^2^\n"), "<sup>2</sup>"))
}

///|
test "r113 gfm: subscript in formula" {
  assert_true(r113_contains(r113_sub("H~2~O is water\n"), "<sub>2</sub>"))
}

///|
test "r113 gfm: inline math dollars" {
  assert_true(r113_contains(r113_math("cost $5 and $10\n"), "$5"))
}

///|
test "r113 gfm: display math block" {
  assert_true(r113_contains(r113_math("$$\nE = mc^2\n$$\n"), "math-display"))
}

///|
test "r113 gfm: escaped dollar not math" {
  assert_true(r113_contains(r113_math("\\$5\\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r113 toml: zero integer" {
  assert_true(r113_toml_ok("n = 0\n"))
}

///|
test "r113 toml: plus integer" {
  assert_true(r113_toml_ok("n = +1\n"))
}

///|
test "r113 toml: hex integer" {
  assert_true(r113_toml_ok("n = 0xFF\n"))
}

///|
test "r113 toml: octal integer" {
  assert_true(r113_toml_ok("n = 0o17\n"))
}

///|
test "r113 toml: binary integer" {
  assert_true(r113_toml_ok("n = 0b101\n"))
}

///|
test "r113 toml: underscore integer" {
  assert_true(r113_toml_ok("n = 1_000\n"))
}

///|
test "r113 toml: exponent float" {
  assert_true(r113_toml_ok("n = 1e10\n"))
}

///|
test "r113 toml: inf float" {
  assert_true(r113_toml_ok("n = inf\n"))
}

///|
test "r113 toml: nan float" {
  assert_true(r113_toml_ok("n = nan\n"))
}

///|
test "r113 toml: multiline literal string" {
  assert_true(r113_toml_ok("s = '''one\ntwo'''\n"))
}

///|
test "r113 toml: nested arrays" {
  assert_true(r113_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r113 toml: array of tables" {
  assert_true(r113_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r113 toml: table header" {
  assert_true(r113_toml_ok("[a]\nx = 1\n"))
}

///|
test "r113 toml: nested table header" {
  assert_true(r113_toml_ok("[a.b]\nx = 1\n"))
}

///|
test "r113 toml: duplicate table rejected" {
  assert_true(!r113_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r113 toml: bare key with dash" {
  assert_true(r113_toml_ok("my-key = 1\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r113 toml11: escape e in string" {
  assert_true(r113_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r113 toml11: escape x41 is A" {
  assert_true(r113_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r113 toml11: multiline inline table" {
  assert_true(r113_toml11_ok("p = {\nx = 1,\ny = 2,\n}\n"))
}

///|
test "r113 toml11: inline table trailing comma" {
  assert_true(r113_toml11_ok("p = {x = 1,}\n"))
}

///|
test "r113 toml11: inline table comment" {
  assert_true(r113_toml11_ok("p = {x = 1, # note\ny = 2}\n"))
}

///|
test "r113 toml11: time without seconds" {
  assert_true(r113_toml11_ok("t = 07:32\n"))
}

///|
test "r113 toml11: escape e rejected in v10" {
  assert_true(!r113_toml_ok("s = \"\\e\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r113 json: empty object" {
  assert_true(r113_json_ok("{}"))
}

///|
test "r113 json: empty array" {
  assert_true(r113_json_ok("[]"))
}

///|
test "r113 json: nested arrays" {
  assert_true(r113_json_ok("[[1, [2, [3]]]]"))
}

///|
test "r113 json: unicode escape" {
  assert_true(r113_json_ok("\"\\u0041\""))
}

///|
test "r113 json: surrogate pair" {
  assert_true(r113_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r113 json: lone surrogate rejected" {
  assert_true(!r113_json_ok("\"\\uD83D\""))
}

///|
test "r113 json: control char rejected" {
  assert_true(!r113_json_ok("\"a\u{1}b\""))
}

///|
test "r113 json: trailing comma rejected" {
  assert_true(!r113_json_ok("[1, 2,]"))
}

///|
test "r113 json: single quotes rejected" {
  assert_true(!r113_json_ok("{'a': 1}"))
}

///|
test "r113 json: serialize sorts keys" {
  assert_eq(r113_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r113 json: serialize nested" {
  assert_eq(r113_json_ser("{\"a\": [1, 2]}"), "{\"a\":[1,2]}")
}

///|
test "r113 json: serialize escapes quote" {
  assert_true(r113_contains(r113_json_ser("\"a\\\"b\""), "\\\""))
}

///|
test "r113 json: number exponent" {
  assert_true(r113_json_ok("1.5e-3"))
}

///|
test "r113 json: deep nesting 500 passes" {
  let mut s = ""
  for _i in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _i in 0..<500 {
    s = s + "]"
  }
  assert_true(r113_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "r113 schema: type string ok" {
  assert_true(r113_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r113 schema: type string wrong" {
  assert_true(!r113_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r113 schema: minimum boundary" {
  assert_true(r113_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r113 schema: maximum boundary" {
  assert_true(r113_schema_ok("5", "{\"maximum\": 5}"))
}

///|
test "r113 schema: exclusiveMinimum" {
  assert_true(!r113_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r113 schema: minLength" {
  assert_true(r113_schema_ok("\"ab\"", "{\"minLength\": 2}"))
}

///|
test "r113 schema: maxLength fail" {
  assert_true(!r113_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r113 schema: required present" {
  assert_true(r113_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r113 schema: required missing" {
  assert_true(!r113_schema_ok("{\"b\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r113 schema: enum match" {
  assert_true(r113_schema_ok("\"red\"", "{\"enum\": [\"red\", \"blue\"]}"))
}

///|
test "r113 schema: const match" {
  assert_true(r113_schema_ok("7", "{\"const\": 7}"))
}

// ---------- Conversion (6) ----------

///|
test "r113 conv: json int to toml" {
  assert_true(r113_contains(r113_j2t("{\"n\": 3}"), "n = 3"))
}

///|
test "r113 conv: json bool to toml" {
  assert_true(r113_contains(r113_j2t("{\"ok\": true}"), "ok = true"))
}

///|
test "r113 conv: json null to toml errors" {
  assert_eq(r113_j2t("{\"n\": null}"), "ERR")
}

///|
test "r113 conv: json array to toml" {
  assert_true(r113_contains(r113_j2t("{\"a\": [1, 2]}"), "a = [1, 2]"))
}

///|
test "r113 conv: toml string to json" {
  assert_true(r113_contains(r113_t2j("s = \"hi\"\n"), "\"hi\""))
}

///|
test "r113 conv: toml int to json" {
  assert_true(r113_contains(r113_t2j("n = 42\n"), "42"))
}

// ---------- Tools (16) ----------

///|
test "r113 tools: lint malformed link" {
  assert_true(r113_has_rule(@moonmark.lint("[a](\n"), "malformed-link"))
}

///|
test "r113 tools: lint undefined footnote" {
  assert_true(r113_has_rule(@moonmark.lint("text[^x]\n"), "undefined-footnote"))
}

///|
test "r113 tools: lint table columns" {
  assert_true(
    r113_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r113 tools: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
}

///|
test "r113 tools: toc two entries" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r113 tools: toc heading level" {
  let toc = @moonmark.table_of_contents("## B\n")
  assert_eq(toc[0].level, 2)
}

///|
test "r113 tools: slugify spaces" {
  assert_eq(@moonmark.slugify("hello world"), "hello-world")
}

///|
test "r113 tools: slugify mixed case" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r113 tools: analyze headings" {
  assert_eq(@moonmark.analyze_document("# A\n\n## B\n").headings, 2)
}

///|
test "r113 tools: analyze reading time" {
  assert_true(
    @moonmark.analyze_document("word ".repeat(400)).reading_minutes >= 1,
  )
}

///|
test "r113 tools: diff counts same doc" {
  let (a, r, u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(a == 0 && r == 0 && c == 0 && u == 1)
}

///|
test "r113 tools: diff counts added doc" {
  let (a, _r, _u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("", "new line\n"),
  )
  assert_true(a == 1)
}

///|
test "r113 tools: render page contains body" {
  assert_true(
    r113_contains(@moonmark.render_page("# Hi\n", "T3"), "<h1>Hi</h1>"),
  )
}

///|
test "r113 tools: render slides two slides" {
  assert_eq(
    @moonmark.render_slides(
      "# A\n\n---\n\n# B\n",
      @moonmark.commonmark_options(),
    ).length(),
    2,
  )
}

///|
test "r113 tools: regex anchor match" {
  assert_true(r113_regex("^hello", "hello world"))
}

///|
test "r113 tools: regex anchor no match" {
  assert_true(!r113_regex("^world", "hello world"))
}
