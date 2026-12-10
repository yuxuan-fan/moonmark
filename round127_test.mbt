/// Round-127 tests (small round): expand the suite past 11500 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export/stream).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 18 — 125 new tests in total.
///

///|
fn r127_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r127_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r127_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r127_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r127_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r127_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r127_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r127_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r127_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r127_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r127_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r127_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r127_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r127_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r127_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r127_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r127 blocks: h1 with closing hashes" {
  assert_eq(r127_md("# Hi #\n"), "<h1>Hi</h1>\n")
}

///|
test "r127 blocks: h2 with closing hashes" {
  assert_eq(r127_md("## Hi ##\n"), "<h2>Hi</h2>\n")
}

///|
test "r127 blocks: h3 plain" {
  assert_eq(r127_md("### Hi\n"), "<h3>Hi</h3>\n")
}

///|
test "r127 blocks: setext h1 long underline" {
  assert_eq(r127_md("Hi\n====\n"), "<h1>Hi</h1>\n")
}

///|
test "r127 blocks: setext h2 dashes" {
  assert_eq(r127_md("Hi\n----\n"), "<h2>Hi</h2>\n")
}

///|
test "r127 blocks: thematic break stars" {
  assert_eq(r127_md("***\n"), "<hr />\n")
}

///|
test "r127 blocks: thematic break spaced dashes" {
  assert_eq(r127_md("- - -\n"), "<hr />\n")
}

///|
test "r127 blocks: fenced code tilde with language" {
  assert_true(r127_contains(r127_md("~~~js\ncode\n~~~\n"), "language-js"))
}

///|
test "r127 blocks: unclosed fence renders code to eof" {
  assert_true(r127_contains(r127_md("```\ncode\n"), "<pre><code>code"))
}

///|
test "r127 blocks: indented code single line" {
  assert_eq(r127_md("    x\n"), "<pre><code>x\n</code></pre>\n")
}

///|
test "r127 blocks: blockquote two lines" {
  assert_eq(r127_md("> a\n> b\n"), "<blockquote>\n<p>a\nb</p>\n</blockquote>\n")
}

///|
test "r127 blocks: blockquote lazy continuation" {
  assert_true(r127_contains(r127_md("> a\nb\n"), "<p>a\nb</p>"))
}

///|
test "r127 blocks: ordered list starting at 3" {
  assert_eq(
    r127_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r127 blocks: unordered list with dash" {
  assert_eq(r127_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r127 blocks: nested list" {
  assert_true(r127_contains(r127_md("- a\n  - b\n"), "<li>a\n<ul>"))
}

///|
test "r127 blocks: paragraph soft break" {
  assert_eq(r127_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r127 blocks: html block table" {
  assert_true(
    r127_contains(
      r127_md("<table>\n<tr><td>x</td></tr>\n</table>\n"),
      "<table>",
    ),
  )
}

///|
test "r127 blocks: link reference definition alone is empty" {
  assert_eq(r127_md("[foo]: /url\n"), "")
}

///|
test "r127 blocks: atx heading with emphasis" {
  assert_eq(r127_md("# *Hi*\n"), "<h1><em>Hi</em></h1>\n")
}

///|
test "r127 blocks: two paragraphs" {
  assert_eq(r127_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r127 inline: intra-word underscore not emphasis" {
  assert_eq(r127_md("a_b_c\n"), "<p>a_b_c</p>\n")
}

///|
test "r127 inline: strong with double underscore" {
  assert_eq(r127_md("__a__\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r127 inline: double backtick code span with backtick" {
  assert_eq(r127_md("`` `a` ``\n"), "<p><code>`a`</code></p>\n")
}

///|
test "r127 inline: link with title" {
  assert_eq(
    r127_md("[a](/u \"t\")\n"),
    "<p><a href=\"/u\" title=\"t\">a</a></p>\n",
  )
}

///|
test "r127 inline: image with title" {
  assert_eq(
    r127_md("![a](/u \"t\")\n"),
    "<p><img src=\"/u\" alt=\"a\" title=\"t\" /></p>\n",
  )
}

///|
test "r127 inline: autolink url" {
  assert_eq(
    r127_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r127 inline: escaped underscore" {
  assert_eq(r127_md("a\\_b\n"), "<p>a_b</p>\n")
}

///|
test "r127 inline: numeric entity" {
  assert_eq(r127_md("&#35;\n"), "<p>#</p>\n")
}

///|
test "r127 inline: hex entity" {
  assert_eq(r127_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r127 inline: hard break backslash" {
  assert_eq(r127_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r127 inline: emphasis across soft break" {
  assert_eq(r127_md("*a\nb*\n"), "<p><em>a\nb</em></p>\n")
}

///|
test "r127 inline: full reference link" {
  assert_eq(r127_md("[a][b]\n\n[b]: /u\n"), "<p><a href=\"/u\">a</a></p>\n")
}

///|
test "r127 inline: nested emphasis" {
  assert_eq(
    r127_md("*a **b** c*\n"),
    "<p><em>a <strong>b</strong> c</em></p>\n",
  )
}

///|
test "r127 inline: code span trims spaces" {
  assert_eq(r127_md("` code `\n"), "<p><code>code</code></p>\n")
}

///|
test "r127 inline: angle link with space percent-encoded" {
  assert_eq(r127_md("[a](</my url>)\n"), "<p><a href=\"/my%20url\">a</a></p>\n")
}

///|
test "r127 inline: triple emphasis" {
  assert_eq(r127_md("***a***\n"), "<p><em><strong>a</strong></em></p>\n")
}

///|
test "r127 inline: two emphases" {
  assert_eq(r127_md("*a* and *b*\n"), "<p><em>a</em> and <em>b</em></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r127 gfm: table align left" {
  assert_true(
    r127_contains(r127_gfm("| a |\n|:--|\n| 1 |\n"), "align=\"left\""),
  )
}

///|
test "r127 gfm: table without leading pipe" {
  assert_true(r127_contains(r127_gfm("a | b\n--- | ---\n1 | 2\n"), "<table>"))
}

///|
test "r127 gfm: strikethrough double tilde" {
  assert_eq(r127_gfm("~~a~~\n"), "<p><del>a</del></p>\n")
}

///|
test "r127 gfm: strikethrough single tilde" {
  assert_true(r127_contains(r127_gfm("~a~\n"), "<del>a</del>"))
}

///|
test "r127 gfm: task list checked with capital X" {
  assert_true(r127_contains(r127_gfm("- [X] a\n"), "checked"))
}

///|
test "r127 gfm: task list in ordered list" {
  assert_true(r127_contains(r127_gfm("1. [ ] a\n"), "type=\"checkbox\""))
}

///|
test "r127 gfm: footnote with two references" {
  assert_true(
    r127_contains(r127_gfm("a[^n] b[^n]\n\n[^n]: note\n"), "fnref-n-2"),
  )
}

///|
test "r127 gfm: email autolink extension" {
  assert_true(r127_contains(r127_gfm("a@b.com\n"), "href=\"mailto:a@b.com\""))
}

///|
test "r127 gfm: https autolink extension" {
  assert_true(
    r127_contains(
      r127_gfm("https://example.com\n"),
      "href=\"https://example.com\"",
    ),
  )
}

///|
test "r127 gfm: definition list two definitions" {
  let out = r127_deflist("Term\n: One\n: Two\n")
  assert_true(r127_contains(out, "<dl>") && r127_contains(out, "<dd>Two</dd>"))
}

///|
test "r127 gfm: superscript power" {
  assert_true(r127_contains(r127_sup("2^10^\n"), "<sup>10</sup>"))
}

///|
test "r127 gfm: subscript water" {
  assert_true(r127_contains(r127_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r127 gfm: inline math fraction" {
  assert_true(r127_contains(r127_math("$\\frac{1}{2}$\n"), "frac"))
}

///|
test "r127 gfm: display math block" {
  assert_true(r127_contains(r127_math("$$x^2$$\n"), "x^2"))
}

///|
test "r127 gfm: tagfilter escapes style tag open" {
  assert_true(r127_contains(r127_gfm("<style>a</style>\n"), "&lt;style"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r127 toml: hex integer" {
  assert_true(r127_toml_ok("a = 0xFF\n"))
}

///|
test "r127 toml: octal integer" {
  assert_true(r127_toml_ok("a = 0o17\n"))
}

///|
test "r127 toml: binary integer" {
  assert_true(r127_toml_ok("a = 0b1010\n"))
}

///|
test "r127 toml: integer with underscores" {
  assert_true(r127_toml_ok("a = 1_000\n"))
}

///|
test "r127 toml: float exponent" {
  assert_true(r127_toml_ok("a = 1e6\n"))
}

///|
test "r127 toml: float with underscores" {
  assert_true(r127_toml_ok("a = 3.14_15\n"))
}

///|
test "r127 toml: negative infinity" {
  assert_true(r127_toml_ok("a = -inf\n"))
}

///|
test "r127 toml: nan" {
  assert_true(r127_toml_ok("a = nan\n"))
}

///|
test "r127 toml: literal string with backslash" {
  assert_true(r127_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r127 toml: multiline literal string" {
  assert_true(r127_toml_ok("a = '''\nline\n'''\n"))
}

///|
test "r127 toml: array of arrays" {
  assert_true(r127_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r127 toml: array of tables two elements" {
  assert_true(r127_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r127 toml: dotted key" {
  assert_true(r127_toml_ok("a.b.c = 1\n"))
}

///|
test "r127 toml: quoted key with space" {
  assert_true(r127_toml_ok("\"a b\" = 1\n"))
}

///|
test "r127 toml: local time" {
  assert_true(r127_toml_ok("a = 07:32:00\n"))
}

///|
test "r127 toml: local datetime" {
  assert_true(r127_toml_ok("a = 1979-05-27T07:32:00\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r127 toml11: escape e inside text" {
  assert_true(r127_toml11_ok("a = \"A\\eB\"\n"))
}

///|
test "r127 toml11: escape x7a" {
  assert_true(r127_toml11_ok("a = \"\\x7A\"\n"))
}

///|
test "r127 toml11: time without seconds with offset rejected" {
  assert_true(!r127_toml11_ok("a = 07:32+01:00\n"))
}

///|
test "r127 toml11: inline table newline without comma rejected" {
  assert_true(!r127_toml11_ok("a = { x = 1\n y = 2 }\n"))
}

///|
test "r127 toml11: inline table trailing comma multiline" {
  assert_true(r127_toml11_ok("a = {\n x = 1,\n}\n"))
}

///|
test "r127 toml11: multiline basic string line ending backslash" {
  assert_true(r127_toml11_ok("a = \"\"\"\nfoo \\\n  bar\n\"\"\"\n"))
}

///|
test "r127 toml11: hex escapes spell Mi" {
  assert_true(r127_toml11_ok("a = \"\\x4D\\x69\"\n"))
}

// ---------- JSON (15) ----------

///|
test "r127 json: empty string" {
  assert_true(r127_json_ok("\"\""))
}

///|
test "r127 json: string with newline escape" {
  assert_true(r127_json_ok("\"a\\nb\""))
}

///|
test "r127 json: fraction number" {
  assert_true(r127_json_ok("0.5"))
}

///|
test "r127 json: negative exponent number" {
  assert_true(r127_json_ok("-1.5e-3"))
}

///|
test "r127 json: true false null array" {
  assert_true(r127_json_ok("[true, false, null]"))
}

///|
test "r127 json: nested arrays" {
  assert_true(r127_json_ok("[[[1]]]"))
}

///|
test "r127 json: unicode escape key" {
  assert_true(r127_json_ok("{\"\\u4e2d\":1}"))
}

///|
test "r127 json: serialize empty object" {
  assert_eq(r127_json_ser("{}"), "{}")
}

///|
test "r127 json: serialize array keeps order" {
  assert_eq(r127_json_ser("[3,1,2]"), "[3,1,2]")
}

///|
test "r127 json: serialize nested object" {
  assert_eq(r127_json_ser("{\"a\":{\"b\":1}}"), "{\"a\":{\"b\":1}}")
}

///|
test "r127 json: huge exponent overflows to inf and parses" {
  assert_true(r127_json_ok("1e400"))
}

///|
test "r127 json: leading zero rejected" {
  assert_true(!r127_json_ok("01"))
}

///|
test "r127 json: unquoted key rejected" {
  assert_true(!r127_json_ok("{a:1}"))
}

///|
test "r127 json: trailing content rejected" {
  assert_true(!r127_json_ok("1 2"))
}

///|
test "r127 json: 500 level nesting parses" {
  let mut s = ""
  for _ in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<500 {
    s = s + "]"
  }
  assert_true(r127_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "r127 schema: integer type passes" {
  assert_true(r127_schema_ok("5", "{\"type\":\"integer\"}"))
}

///|
test "r127 schema: integer type rejects float" {
  assert_true(!r127_schema_ok("5.5", "{\"type\":\"integer\"}"))
}

///|
test "r127 schema: boolean type passes" {
  assert_true(r127_schema_ok("true", "{\"type\":\"boolean\"}"))
}

///|
test "r127 schema: null type passes" {
  assert_true(r127_schema_ok("null", "{\"type\":\"null\"}"))
}

///|
test "r127 schema: maximum passes" {
  assert_true(r127_schema_ok("5", "{\"maximum\":10}"))
}

///|
test "r127 schema: maximum rejects" {
  assert_true(!r127_schema_ok("15", "{\"maximum\":10}"))
}

///|
test "r127 schema: maxLength passes" {
  assert_true(r127_schema_ok("\"abc\"", "{\"maxLength\":5}"))
}

///|
test "r127 schema: maxLength rejects" {
  assert_true(!r127_schema_ok("\"abcdef\"", "{\"maxLength\":5}"))
}

///|
test "r127 schema: minItems passes" {
  assert_true(r127_schema_ok("[1,2]", "{\"minItems\":2}"))
}

///|
test "r127 schema: minItems rejects" {
  assert_true(!r127_schema_ok("[1]", "{\"minItems\":2}"))
}

///|
test "r127 schema: additionalProperties false rejects extra" {
  assert_true(
    !r127_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"type\":\"object\",\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r127 convert: json to toml bool" {
  assert_true(r127_contains(r127_j2t("{\"a\": true}"), "a = true"))
}

///|
test "r127 convert: json to toml float" {
  assert_true(r127_contains(r127_j2t("{\"a\": 1.5}"), "a = 1.5"))
}

///|
test "r127 convert: json to toml array" {
  assert_true(r127_contains(r127_j2t("{\"a\": [1, 2]}"), "a = [1, 2]"))
}

///|
test "r127 convert: json bare null to toml errors" {
  assert_eq(r127_j2t("null"), "ERR")
}

///|
test "r127 convert: toml to json string" {
  assert_true(r127_contains(r127_t2j("a = \"x\"\n"), "x"))
}

///|
test "r127 convert: toml to json bool" {
  assert_true(r127_contains(r127_t2j("a = true\n"), "true"))
}

// ---------- Tools (18) ----------

///|
test "r127 tools: lint malformed link" {
  assert_true(r127_has_rule(@moonmark.lint("[a](b\n"), "malformed-link"))
}

///|
test "r127 tools: lint undefined footnote" {
  assert_true(r127_has_rule(@moonmark.lint("[^a]\n"), "undefined-footnote"))
}

///|
test "r127 tools: lint plain text clean" {
  assert_eq(@moonmark.lint("text\n").length(), 0)
}

///|
test "r127 tools: lint heading jump two levels" {
  assert_true(r127_has_rule(@moonmark.lint("# a\n#### b\n"), "heading-jump"))
}

///|
test "r127 tools: toc second anchor" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n")[1].anchor, "b")
}

///|
test "r127 tools: toc three headings" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n### C\n").length(), 3)
}

///|
test "r127 tools: slugify keeps chinese" {
  assert_true(r127_contains(@moonmark.slugify("你好世界"), "你好"))
}

///|
test "r127 tools: slugify double space becomes double hyphen" {
  assert_eq(@moonmark.slugify("a  b"), "a--b")
}

///|
test "r127 tools: diff added paragraph counts one" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n\nb\n"),
  )
  assert_eq(added, 1)
}

///|
test "r127 tools: diff removed paragraph counts one" {
  let (_, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n"),
  )
  assert_eq(removed, 1)
}

///|
test "r127 tools: diff report mentions new text" {
  assert_true(r127_contains(@moonmark.diff_report("a\n", "b\n"), "b"))
}

///|
test "r127 tools: analyze chinese word count per char" {
  assert_eq(@moonmark.analyze_document("你好世界\n").words, 4)
}

///|
test "r127 tools: plain text export keeps link text" {
  assert_true(r127_contains(@moonmark.to_plain_text("[a](/u)\n"), "a"))
}

///|
test "r127 tools: latex export h2 keeps text" {
  assert_true(r127_contains(@moonmark.to_latex("## Hi\n"), "Hi"))
}

///|
test "r127 tools: stream two feeds plus finish equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out = @moonmark.stream_feed(s, "# Hi\n")
  let out = out + @moonmark.stream_feed(s, "text\n")
  let out = out + @moonmark.stream_finish(s)
  assert_eq(out, r127_md("# Hi\ntext\n"))
}

///|
test "r127 tools: regex dot matches any char" {
  assert_true(r127_regex("a.c", "axc"))
}

///|
test "r127 tools: regex anchor start no match" {
  assert_true(!r127_regex("^b", "abc"))
}

///|
test "r127 tools: regex character class digits" {
  assert_true(r127_regex("[0-9]+", "a12"))
}
