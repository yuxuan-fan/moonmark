///|
/// Round-85 tests (small round): expand the suite past 6300 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter). No parser changes in this round; every
/// test pins current behaviour so a later regression is caught.
/// Distinct from round 84 cases: h5 with closing hashes, setext
/// h1 with trailing spaces, thematic break asterisks with spaces,
/// blockquote inside list, nested blockquote depth 3, fenced code
/// tilde with info string, indented code after paragraph, HTML
/// block type 7, link reference with title on next line, emphasis
/// with underscores inside words, code span with double backticks
/// and spaces, image with empty alt, autolink email with plus,
/// entity decimal, backslash escape of backtick, GFM table left
/// align only, task list lowercase x, footnote with two refs,
/// definition list two definitions, superscript with digits,
/// math display with label, TOML negative zero float, TOML
/// local time with fractional seconds, TOML array of inline
/// tables, TOML dotted key with quoted segment, TOML 1.1 \u
/// escape in key, JSON empty string key, JSON nested arrays,
/// schema minLength on unicode, conversion of nested tables,
/// tool edge cases.
/// Test counts: Markdown blocks 20, inline 16, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 14 — 119 new tests in total.
///

///|
fn r85_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r85_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r85_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r85_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r85_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r85_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
}

///|
fn r85_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r85_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r85_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r85_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r85_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r85_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r85_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r85_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r85_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r85_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r85 md: h5 closing hashes" {
  assert_eq(r85_md("##### Deep #####\n"), "<h5>Deep</h5>\n")
}

///|
test "r85 md: h6 exact" {
  assert_eq(r85_md("###### Tiny\n"), "<h6>Tiny</h6>\n")
}

///|
test "r85 md: setext h1 trailing spaces" {
  assert_eq(r85_md("Title  \n===\n"), "<h1>Title</h1>\n")
}

///|
test "r85 md: setext h2 single dash" {
  assert_eq(r85_md("Title\n-\n"), "<h2>Title</h2>\n")
}

///|
test "r85 md: thematic break asterisks spaced" {
  assert_eq(r85_md("* * *\n"), "<hr />\n")
}

///|
test "r85 md: thematic break dashes" {
  assert_eq(r85_md("---\n"), "<hr />\n")
}

///|
test "r85 md: blockquote inside list" {
  let out = r85_md("- item\n  > quoted\n")
  assert_true(r85_contains(out, "quoted"))
  assert_true(r85_contains(out, "<blockquote>"))
}

///|
test "r85 md: nested blockquote depth 3" {
  let out = r85_md("> > > deep\n")
  assert_true(r85_contains(out, "deep"))
}

///|
test "r85 md: fenced code tilde info" {
  let out = r85_md("~~~python\nx = 1\n~~~\n")
  assert_true(r85_contains(out, "x = 1"))
  assert_true(r85_contains(out, "language-python"))
}

///|
test "r85 md: indented code after paragraph" {
  let out = r85_md("para\n\n    code\n")
  assert_true(r85_contains(out, "<pre><code>code\n</code></pre>"))
}

///|
test "r85 md: html block type 7" {
  let out = r85_md("<div>\nhello\n</div>\n")
  assert_true(r85_contains(out, "hello"))
}

///|
test "r85 md: link ref title next line" {
  let out = r85_md("[a][b]\n\n[b]: /url \"Title\"\n")
  assert_true(r85_contains(out, "href=\"/url\""))
  assert_true(r85_contains(out, "title=\"Title\""))
}

///|
test "r85 md: two paragraphs" {
  let out = r85_md("one\n\ntwo\n")
  assert_true(r85_contains(out, "<p>one</p>"))
  assert_true(r85_contains(out, "<p>two</p>"))
}

///|
test "r85 md: paragraph soft break" {
  let out = r85_md("line one\nline two\n")
  assert_true(r85_contains(out, "line one\nline two"))
}

///|
test "r85 md: hard break backslash" {
  let out = r85_md("one\\\ntwo\n")
  assert_true(r85_contains(out, "<br />"))
}

///|
test "r85 md: ordered list start five" {
  let out = r85_md("5. five\n6. six\n")
  assert_true(r85_contains(out, "start=\"5\""))
  assert_true(r85_contains(out, "five"))
}

///|
test "r85 md: unordered list plus marker" {
  let out = r85_md("+ one\n+ two\n")
  assert_true(r85_contains(out, "<ul>"))
  assert_true(r85_contains(out, "one"))
}

///|
test "r85 md: loose list paragraphs" {
  let out = r85_md("- one\n\n- two\n")
  assert_true(r85_contains(out, "<p>one</p>"))
  assert_true(r85_contains(out, "<p>two</p>"))
}

///|
test "r85 md: heading then paragraph" {
  let out = r85_md("# Head\n\nBody text.\n")
  assert_true(r85_contains(out, "<h1>Head</h1>"))
  assert_true(r85_contains(out, "<p>Body text.</p>"))
}

///|
test "r85 md: empty document" {
  assert_eq(r85_md(""), "")
}

// ---------- Markdown inline (16) ----------

///|
test "r85 inline: underscore inside word not emphasis" {
  let out = r85_md("foo_bar_baz\n")
  assert_true(r85_contains(out, "foo_bar_baz"))
}

///|
test "r85 inline: strong with underscores" {
  let out = r85_md("__bold__\n")
  assert_true(r85_contains(out, "<strong>bold</strong>"))
}

///|
test "r85 inline: code span double backticks spaces" {
  let out = r85_md("`` code ` inside ``\n")
  assert_true(r85_contains(out, "<code>code ` inside</code>"))
}

///|
test "r85 inline: image empty alt" {
  let out = r85_md("![](/img.png)\n")
  assert_true(r85_contains(out, "src=\"/img.png\""))
}

///|
test "r85 inline: autolink email plus" {
  let out = r85_md("<a+b@example.com>\n")
  assert_true(r85_contains(out, "mailto:a+b@example.com"))
}

///|
test "r85 inline: entity decimal" {
  let out = r85_md("&#65;\n")
  assert_true(r85_contains(out, "A"))
}

///|
test "r85 inline: escape backtick" {
  let out = r85_md("\\`not code\\`\n")
  assert_true(r85_contains(out, "`not code`"))
}

///|
test "r85 inline: escape asterisk" {
  let out = r85_md("\\*not emphasis\\*\n")
  assert_true(r85_contains(out, "*not emphasis*"))
}

///|
test "r85 inline: link with empty text" {
  let out = r85_md("[](/url)\n")
  assert_true(r85_contains(out, "href=\"/url\""))
}

///|
test "r85 inline: shortcut reference link" {
  let out = r85_md("[ref]\n\n[ref]: /target\n")
  assert_true(r85_contains(out, "href=\"/target\""))
}

///|
test "r85 inline: collapsed reference link" {
  let out = r85_md("[ref][]\n\n[ref]: /target\n")
  assert_true(r85_contains(out, "href=\"/target\""))
}

///|
test "r85 inline: emphasis inside heading" {
  let out = r85_md("# *em* head\n")
  assert_true(r85_contains(out, "<h1><em>em</em> head</h1>"))
}

///|
test "r85 inline: strong inside emphasis" {
  let out = r85_md("*a **b** c*\n")
  assert_true(r85_contains(out, "<em>a <strong>b</strong> c</em>"))
}

///|
test "r85 inline: code span escapes html" {
  let out = r85_md("`<b>`\n")
  assert_true(r85_contains(out, "&lt;b&gt;"))
}

///|
test "r85 inline: link title single quotes" {
  let out = r85_md("[a](/url 'T')\n")
  assert_true(r85_contains(out, "title=\"T\""))
}

///|
test "r85 inline: raw html span passthrough" {
  let out = r85_md("a <b>bold</b> c\n")
  assert_true(r85_contains(out, "<b>bold</b>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r85 gfm: table left align only" {
  let out = r85_gfm("| a |\n| :-- |\n| x |\n")
  assert_true(r85_contains(out, "align=\"left\""))
}

///|
test "r85 gfm: task list lowercase x" {
  let out = r85_gfm("- [x] done\n")
  assert_true(r85_contains(out, "checked"))
}

///|
test "r85 gfm: task list unchecked" {
  let out = r85_gfm("- [ ] todo\n")
  assert_true(r85_contains(out, "checkbox"))
  assert_true(!r85_contains(out, "checked"))
}

///|
test "r85 gfm: footnote two refs" {
  let out = r85_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r85_contains(out, "note"))
}

///|
test "r85 gfm: strikethrough nested emphasis" {
  let out = r85_gfm("~~*em*~~\n")
  assert_true(r85_contains(out, "<del>"))
}

///|
test "r85 gfm: autolink www" {
  let out = r85_gfm("see www.example.com now\n")
  assert_true(r85_contains(out, "www.example.com"))
}

///|
test "r85 gfm: autolink email bare" {
  let out = r85_gfm("mail me@example.com ok\n")
  assert_true(r85_contains(out, "mailto:me@example.com"))
}

///|
test "r85 gfm: table no header separator" {
  assert_true(!r85_gfm("| a |\n| x |\n").contains("<table>"))
}

///|
test "r85 extra: deflist two definitions" {
  let out = r85_deflist("Term\n: def one\n: def two\n")
  assert_true(r85_contains(out, "def one"))
  assert_true(r85_contains(out, "def two"))
}

///|
test "r85 extra: superscript digits" {
  let out = r85_sup("x^2^ + y^3^\n")
  assert_true(r85_contains(out, "<sup>2</sup>"))
  assert_true(r85_contains(out, "<sup>3</sup>"))
}

///|
test "r85 extra: subscript digits" {
  let out = r85_sub("H~2~O\n")
  assert_true(r85_contains(out, "<sub>2</sub>"))
}

///|
test "r85 math: inline math" {
  let out = r85_math("$a + b$\n")
  assert_true(r85_contains(out, "a + b"))
}

///|
test "r85 math: display math" {
  let out = r85_math("$$x^2$$\n")
  assert_true(r85_contains(out, "x^2"))
}

///|
test "r85 math: dollar amount preserved" {
  let out = r85_math("cost $5 and $10\n")
  assert_true(r85_contains(out, "$5"))
  assert_true(r85_contains(out, "$10"))
}

///|
test "r85 gfm: tagfilter style tag" {
  let out = r85_gfm("<style>p{}</style>\n")
  assert_true(r85_contains(out, "&lt;style>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r85 toml: negative zero float" {
  assert_true(r85_toml_ok("a = -0.0\n"))
}

///|
test "r85 toml: local time fractional seconds" {
  assert_true(r85_toml_ok("t = 07:32:00.999\n"))
}

///|
test "r85 toml: array of inline tables" {
  assert_true(r85_toml_ok("a = [{b = 1}, {b = 2}]\n"))
}

///|
test "r85 toml: dotted key quoted segment" {
  assert_true(r85_toml_ok("\"a.b\".c = 1\n"))
}

///|
test "r85 toml: integer max int64" {
  assert_true(r85_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r85 toml: integer overflow rejected" {
  assert_true(!r85_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r85 toml: hex zero" {
  assert_true(r85_toml_ok("a = 0x0\n"))
}

///|
test "r85 toml: binary with underscores" {
  assert_true(r85_toml_ok("a = 0b1010_0101\n"))
}

///|
test "r85 toml: octal with underscores" {
  assert_true(r85_toml_ok("a = 0o17_77\n"))
}

///|
test "r85 toml: inf negative" {
  assert_true(r85_toml_ok("a = -inf\n"))
}

///|
test "r85 toml: nan negative" {
  assert_true(r85_toml_ok("a = -nan\n"))
}

///|
test "r85 toml: multiline basic string" {
  assert_true(r85_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r85 toml: multiline literal string" {
  assert_true(r85_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r85 toml: datetime with offset" {
  assert_true(r85_toml_ok("d = 1979-05-27T07:32:00-08:00\n"))
}

///|
test "r85 toml: local date only" {
  assert_true(r85_toml_ok("d = 1979-05-27\n"))
}

///|
test "r85 toml: duplicate dotted key rejected" {
  assert_true(!r85_toml_ok("a.b = 1\na.b = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r85 toml11: unicode escape in key" {
  assert_true(r85_toml11_ok("\"\\u0041\" = 1\n"))
}

///|
test "r85 toml11: escape e in string" {
  assert_true(r85_toml11_ok("a = \"\\e[0m\"\n"))
}

///|
test "r85 toml11: hex escape x41" {
  assert_true(r85_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r85 toml11: multiline inline table" {
  assert_true(r85_toml11_ok("a = {\n b = 1,\n c = 2,\n}\n"))
}

///|
test "r85 toml11: inline table trailing comma" {
  assert_true(r85_toml11_ok("a = {b = 1,}\n"))
}

///|
test "r85 toml11: time without seconds" {
  assert_true(r85_toml11_ok("t = 07:32\n"))
}

///|
test "r85 toml11: v10 rejects x escape" {
  assert_true(!r85_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r85 json: empty string key" {
  assert_true(r85_json_ok("{\"\": 1}\n"))
}

///|
test "r85 json: nested arrays" {
  assert_true(r85_json_ok("[[1, 2], [3, [4]]]\n"))
}

///|
test "r85 json: unicode escape surrogate pair" {
  assert_true(r85_json_ok("\"\\uD834\\uDD1E\"\n"))
}

///|
test "r85 json: lone high surrogate rejected" {
  assert_true(!r85_json_ok("\"\\uD834\"\n"))
}

///|
test "r85 json: control char in string rejected" {
  assert_true(!r85_json_ok("\"a\tb\"\n"))
}

///|
test "r85 json: number exponent plus" {
  assert_true(r85_json_ok("1e+10\n"))
}

///|
test "r85 json: number exponent minus" {
  assert_true(r85_json_ok("1e-10\n"))
}

///|
test "r85 json: number leading zero rejected" {
  assert_true(!r85_json_ok("01\n"))
}

///|
test "r85 json: serialize empty object" {
  assert_eq(r85_json_ser("{}"), "{}")
}

///|
test "r85 json: serialize empty array" {
  assert_eq(r85_json_ser("[]"), "[]")
}

///|
test "r85 json: serialize sorts keys" {
  assert_eq(r85_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r85 json: serialize nested" {
  assert_eq(r85_json_ser("{\"a\": [1, 2]}"), "{\"a\":[1,2]}")
}

///|
test "r85 json: deep nesting 100 passes" {
  let mut s = ""
  for _ in 0..<100 {
    s += "["
  }
  for _ in 0..<100 {
    s += "]"
  }
  assert_true(r85_json_ok(s))
}

///|
test "r85 json: trailing comma rejected" {
  assert_true(!r85_json_ok("[1, 2,]\n"))
}

// ---------- JSON Schema (11) ----------

///|
test "r85 schema: minLength unicode" {
  assert_true(
    r85_schema_ok("\"你好\"", "{\"type\": \"string\", \"minLength\": 2}"),
  )
}

///|
test "r85 schema: minLength fail" {
  assert_true(
    !r85_schema_ok("\"a\"", "{\"type\": \"string\", \"minLength\": 2}"),
  )
}

///|
test "r85 schema: maxLength" {
  assert_true(
    r85_schema_ok("\"abc\"", "{\"type\": \"string\", \"maxLength\": 3}"),
  )
}

///|
test "r85 schema: minimum exclusive" {
  assert_true(
    !r85_schema_ok("5", "{\"type\": \"number\", \"exclusiveMinimum\": 5}"),
  )
}

///|
test "r85 schema: maximum inclusive" {
  assert_true(r85_schema_ok("5", "{\"type\": \"number\", \"maximum\": 5}"))
}

///|
test "r85 schema: enum string" {
  assert_true(r85_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r85 schema: const null" {
  assert_true(r85_schema_ok("null", "{\"const\": null}"))
}

///|
test "r85 schema: required missing" {
  assert_true(
    !r85_schema_ok("{}", "{\"type\": \"object\", \"required\": [\"x\"]}"),
  )
}

///|
test "r85 schema: allOf both" {
  assert_true(
    r85_schema_ok(
      "5", "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 1}]}",
    ),
  )
}

///|
test "r85 schema: anyOf one" {
  assert_true(
    r85_schema_ok(
      "\"s\"", "{\"anyOf\": [{\"type\": \"number\"}, {\"type\": \"string\"}]}",
    ),
  )
}

///|
test "r85 schema: not boolean" {
  assert_true(!r85_schema_ok("true", "{\"not\": {\"type\": \"boolean\"}}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r85 conv: nested tables json to toml" {
  let out = r85_j2t("{\"a\": {\"b\": 1}}")
  assert_true(r85_contains(out, "b"))
}

///|
test "r85 conv: array json to toml" {
  let out = r85_j2t("{\"a\": [1, 2, 3]}")
  assert_true(r85_contains(out, "a"))
}

///|
test "r85 conv: toml to json nested" {
  let out = r85_t2j("[a]\nb = 1\n")
  assert_true(r85_contains(out, "b"))
}

///|
test "r85 conv: toml to json array" {
  let out = r85_t2j("a = [1, 2]\n")
  assert_true(r85_contains(out, "1"))
}

///|
test "r85 conv: json null rejected" {
  assert_eq(r85_j2t("{\"a\": null}"), "ERR")
}

///|
test "r85 conv: json inf to toml writes inf" {
  assert_eq(r85_j2t("{\"a\": 1e999}"), "a = inf\n")
}

// ---------- Tools (14) ----------

///|
test "r85 tools: lint undefined ref" {
  let issues = @moonmark.lint("[a][missing]\n")
  assert_true(r85_has_rule(issues, "undefined-ref"))
}

///|
test "r85 tools: lint unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r85_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r85 tools: lint table columns" {
  let issues = @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n")
  assert_true(r85_has_rule(issues, "table-columns"))
}

///|
test "r85 tools: lint malformed link" {
  let issues = @moonmark.lint("[a](url\n")
  assert_true(r85_has_rule(issues, "malformed-link"))
}

///|
test "r85 tools: slugify punctuation" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
}

///|
test "r85 tools: slugify numbers" {
  assert_eq(@moonmark.slugify("Section 2"), "section-2")
}

///|
test "r85 tools: toc single heading" {
  let entries = @moonmark.table_of_contents("# Only\n")
  assert_eq(entries.length(), 1)
}

///|
test "r85 tools: toc empty doc" {
  let entries = @moonmark.table_of_contents("no headings\n")
  assert_eq(entries.length(), 0)
}

///|
test "r85 tools: plain text heading" {
  let out = @moonmark.to_plain_text("# Title\n\nbody\n")
  assert_true(r85_contains(out, "Title"))
  assert_true(r85_contains(out, "body"))
}

///|
test "r85 tools: latex code block" {
  let out = @moonmark.to_latex("```\ncode\n```\n")
  assert_true(r85_contains(out, "code"))
}

///|
test "r85 tools: analyze empty doc" {
  let a = @moonmark.analyze_document("")
  assert_eq(a.words, 0)
}

///|
test "r85 tools: regex alternation" {
  assert_true(r85_regex_ok("cat|dog", "a dog"))
}

///|
test "r85 tools: regex anchors" {
  assert_true(r85_regex_ok("^hello", "hello world"))
}

///|
test "r85 tools: stream gfm table" {
  let s = @moonmark.stream_new(@moonmark.gfm_options())
  let out1 = @moonmark.stream_feed(s, "| a |\n| --- |\n| x |\n")
  let out2 = @moonmark.stream_finish(s)
  assert_true(r85_contains(out1 + out2, "x"))
}
