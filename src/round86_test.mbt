///|
/// Round-86 tests (small round): expand the suite past 6400 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter/slides). No parser changes in this round;
/// every test pins current behaviour so a later regression is
/// caught. Distinct from round 85 cases: h1 with inline code,
/// setext h2 with many dashes, underscore thematic break, HTML
/// block type 6, loose list paragraphs, ordered list starting at
/// 0, nested list depth 3, blockquote lazy continuation, empty
/// and whitespace-only documents, triple emphasis, mid-word
/// underscores, code span with backtick, link title in single
/// quotes, image with title, autolink with port, numeric entity,
/// hard breaks, shortcut/collapsed/reference links, GFM table
/// centre align and escaped pipe, task list capital X, footnote
/// reuse, subscript with digits, display math, tagfilter,
/// TOML radix ints and datetimes, TOML 1.1 combined escapes,
/// JSON surrogate pairs and deep nesting, schema boundaries,
/// conversion round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 16, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 20 — 125 new tests in total.
///

///|
fn r86_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r86_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r86_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r86_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r86_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r86_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
}

///|
fn r86_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r86_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r86_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r86_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r86_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r86_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r86_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r86_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r86_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r86_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r86_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r86_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r86 md: h1 with inline code" {
  assert_eq(r86_md("# Hello `code`\n"), "<h1>Hello <code>code</code></h1>\n")
}

///|
test "r86 md: setext h2 many dashes" {
  assert_eq(r86_md("Title\n------\n"), "<h2>Title</h2>\n")
}

///|
test "r86 md: thematic break underscores" {
  assert_eq(r86_md("___\n"), "<hr />\n")
}

///|
test "r86 md: thematic break underscores spaced" {
  assert_eq(r86_md("_ _ _\n"), "<hr />\n")
}

///|
test "r86 md: html block type 6 div" {
  let out = r86_md("<div>\nhello\n</div>\n")
  assert_true(r86_contains(out, "<div>"))
  assert_true(r86_contains(out, "hello"))
}

///|
test "r86 md: loose list paragraphs" {
  let out = r86_md("- one\n\n- two\n")
  assert_true(r86_contains(out, "<p>one</p>"))
  assert_true(r86_contains(out, "<p>two</p>"))
}

///|
test "r86 md: ordered list starting at 0" {
  let out = r86_md("0. zero\n1. one\n")
  assert_true(r86_contains(out, "<ol start=\"0\">"))
  assert_true(r86_contains(out, "zero"))
}

///|
test "r86 md: nested list depth 3" {
  let out = r86_md("- a\n  - b\n    - c\n")
  assert_true(r86_contains(out, "c"))
  assert_true(r86_contains(out, "<ul>"))
}

///|
test "r86 md: blockquote lazy continuation" {
  assert_eq(
    r86_md("> one\ntwo\n"),
    "<blockquote>\n<p>one\ntwo</p>\n</blockquote>\n",
  )
}

///|
test "r86 md: blockquote two paragraphs" {
  let out = r86_md("> one\n>\n> two\n")
  assert_true(r86_contains(out, "<p>one</p>"))
  assert_true(r86_contains(out, "<p>two</p>"))
}

///|
test "r86 md: empty document" {
  assert_eq(r86_md(""), "")
}

///|
test "r86 md: whitespace only document" {
  assert_eq(r86_md("   \n\n"), "")
}

///|
test "r86 md: heading with entity" {
  assert_eq(r86_md("# A &amp; B\n"), "<h1>A &amp; B</h1>\n")
}

///|
test "r86 md: paragraph hr paragraph" {
  let out = r86_md("before\n\n---\n\nafter\n")
  assert_true(r86_contains(out, "<p>before</p>"))
  assert_true(r86_contains(out, "<hr />"))
  assert_true(r86_contains(out, "<p>after</p>"))
}

///|
test "r86 md: fenced code no info string" {
  let out = r86_md("```\nplain\n```\n")
  assert_true(r86_contains(out, "plain"))
  assert_true(r86_contains(out, "<code>"))
}

///|
test "r86 md: indented code after blank line" {
  let out = r86_md("para\n\n    code\n")
  assert_true(r86_contains(out, "<pre><code>code\n</code></pre>"))
}

///|
test "r86 md: list item with fenced code" {
  let out = r86_md("- item\n  ```\n  x\n  ```\n")
  assert_true(r86_contains(out, "x"))
  assert_true(r86_contains(out, "<code>"))
}

///|
test "r86 md: atx h3 closing hashes spaces" {
  assert_eq(r86_md("### Head ###\n"), "<h3>Head</h3>\n")
}

///|
test "r86 md: setext h1 equals with spaces" {
  assert_eq(r86_md("Title\n  ===\n"), "<h1>Title</h1>\n")
}

///|
test "r86 md: seven hashes is paragraph" {
  assert_eq(r86_md("####### not heading\n"), "<p>####### not heading</p>\n")
}

// ---------- Markdown inline (16) ----------

///|
test "r86 inline: triple emphasis" {
  assert_eq(
    r86_md("***bold italic***\n"),
    "<p><em><strong>bold italic</strong></em></p>\n",
  )
}

///|
test "r86 inline: mid-word underscores literal" {
  assert_eq(r86_md("foo_bar_baz\n"), "<p>foo_bar_baz</p>\n")
}

///|
test "r86 inline: code span with backtick" {
  assert_eq(r86_md("`` `code` ``\n"), "<p><code>`code`</code></p>\n")
}

///|
test "r86 inline: link title single quotes" {
  assert_eq(
    r86_md("[text](/url 'title')\n"),
    "<p><a href=\"/url\" title=\"title\">text</a></p>\n",
  )
}

///|
test "r86 inline: image with title" {
  assert_eq(
    r86_md("![alt](/img.png \"cap\")\n"),
    "<p><img src=\"/img.png\" alt=\"alt\" title=\"cap\" /></p>\n",
  )
}

///|
test "r86 inline: autolink with port" {
  let out = r86_md("<http://example.com:8080/x>\n")
  assert_true(r86_contains(out, "href=\"http://example.com:8080/x\""))
}

///|
test "r86 inline: numeric entity decimal" {
  assert_eq(r86_md("&#65;&#66;\n"), "<p>AB</p>\n")
}

///|
test "r86 inline: numeric entity hex" {
  assert_eq(r86_md("&#x41;&#x42;\n"), "<p>AB</p>\n")
}

///|
test "r86 inline: backslash escape asterisk" {
  assert_eq(r86_md("\\*not emphasis\\*\n"), "<p>*not emphasis*</p>\n")
}

///|
test "r86 inline: backslash escape backslash" {
  assert_eq(r86_md("a\\\\b\n"), "<p>a\\b</p>\n")
}

///|
test "r86 inline: hard break two spaces" {
  assert_eq(r86_md("one  \ntwo\n"), "<p>one<br />\ntwo</p>\n")
}

///|
test "r86 inline: hard break backslash" {
  assert_eq(r86_md("one\\\ntwo\n"), "<p>one<br />\ntwo</p>\n")
}

///|
test "r86 inline: shortcut reference link" {
  let out = r86_md("[foo]\n\n[foo]: /url\n")
  assert_true(r86_contains(out, "href=\"/url\""))
}

///|
test "r86 inline: collapsed reference link" {
  let out = r86_md("[foo][]\n\n[foo]: /url\n")
  assert_true(r86_contains(out, "href=\"/url\""))
}

///|
test "r86 inline: reference link case insensitive" {
  let out = r86_md("[FOO]\n\n[foo]: /url\n")
  assert_true(r86_contains(out, "href=\"/url\""))
}

///|
test "r86 inline: strong double underscore" {
  assert_eq(r86_md("__bold__\n"), "<p><strong>bold</strong></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r86 gfm: table centre align" {
  let out = r86_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r86_contains(out, "align=\"center\""))
}

///|
test "r86 gfm: table escaped pipe" {
  let out = r86_gfm("| a \\| b |\n|---|\n| 1 |\n")
  assert_true(r86_contains(out, "a | b"))
}

///|
test "r86 gfm: task list capital X" {
  let out = r86_gfm("- [X] done\n- [ ] todo\n")
  assert_true(r86_contains(out, "checked"))
  assert_true(r86_contains(out, "todo"))
}

///|
test "r86 gfm: strikethrough nested emphasis" {
  let out = r86_gfm("~~*em*~~\n")
  assert_true(r86_contains(out, "<del>"))
  assert_true(r86_contains(out, "<em>em</em>"))
}

///|
test "r86 gfm: autolink www" {
  let out = r86_gfm("visit www.example.com now\n")
  assert_true(r86_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r86 gfm: footnote reused twice" {
  let out = r86_gfm("a[^n] b[^n]\n\n[^n]: note\n")
  assert_true(r86_contains(out, "footnote"))
  assert_true(r86_contains(out, "note"))
}

///|
test "r86 gfm: deflist single term" {
  let out = r86_deflist("Term\n:   Definition\n")
  assert_true(r86_contains(out, "<dl>"))
  assert_true(r86_contains(out, "<dt>Term</dt>"))
  assert_true(r86_contains(out, "Definition"))
}

///|
test "r86 extra: superscript digits" {
  let out = r86_sup("x^10^\n")
  assert_true(r86_contains(out, "<sup>10</sup>"))
}

///|
test "r86 extra: subscript digits" {
  let out = r86_sub("H~2~O\n")
  assert_true(r86_contains(out, "<sub>2</sub>"))
}

///|
test "r86 math: inline math" {
  let out = r86_math("solve $x + y$ now\n")
  assert_true(r86_contains(out, "x + y"))
  assert_false(r86_contains(out, "$x + y$"))
}

///|
test "r86 math: display math" {
  let out = r86_math("$$x + y$$\n")
  assert_true(r86_contains(out, "x + y"))
  assert_false(r86_contains(out, "$$"))
}

///|
test "r86 math: dollar amount protected" {
  let out = r86_math("it costs $5 and $10\n")
  assert_true(r86_contains(out, "$5"))
  assert_true(r86_contains(out, "$10"))
}

///|
test "r86 gfm: tagfilter script escaped" {
  let out = r86_gfm("<script>alert(1)</script>\n")
  assert_true(r86_contains(out, "&lt;script>"))
}

///|
test "r86 gfm: table without separator is paragraph" {
  let out = r86_gfm("| a | b |\n| 1 | 2 |\n")
  assert_false(r86_contains(out, "<table>"))
}

///|
test "r86 gfm: single tilde strikethrough" {
  let out = r86_gfm("~gone~\n")
  assert_true(r86_contains(out, "<del>gone</del>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r86 toml: underscore integer" {
  assert_true(r86_contains(r86_toml_json("a = 1_000\n"), "1000"))
}

///|
test "r86 toml: hex integer" {
  assert_true(r86_contains(r86_toml_json("a = 0xFF\n"), "255"))
}

///|
test "r86 toml: octal integer" {
  assert_true(r86_contains(r86_toml_json("a = 0o17\n"), "15"))
}

///|
test "r86 toml: binary integer" {
  assert_true(r86_contains(r86_toml_json("a = 0b101\n"), "5"))
}

///|
test "r86 toml: float exponent" {
  assert_true(r86_toml_ok("a = 1e6\n"))
}

///|
test "r86 toml: float inf" {
  assert_true(r86_toml_ok("a = inf\n"))
}

///|
test "r86 toml: float nan" {
  assert_true(r86_toml_ok("a = nan\n"))
}

///|
test "r86 toml: booleans" {
  assert_true(r86_toml_ok("a = true\nb = false\n"))
}

///|
test "r86 toml: date only" {
  assert_true(r86_toml_ok("a = 1979-05-27\n"))
}

///|
test "r86 toml: datetime with offset" {
  assert_true(r86_toml_ok("a = 1979-05-27 07:32:00+08:00\n"))
}

///|
test "r86 toml: local time" {
  assert_true(r86_toml_ok("a = 07:32:00\n"))
}

///|
test "r86 toml: multiline basic string" {
  assert_true(r86_toml_ok("a = \"\"\"\nhello\nworld\n\"\"\"\n"))
}

///|
test "r86 toml: literal string backslash" {
  assert_true(r86_toml_ok("a = 'C:\\path\\to'\n"))
}

///|
test "r86 toml: dotted key" {
  assert_true(r86_contains(r86_toml_json("a.b.c = 1\n"), "1"))
}

///|
test "r86 toml: duplicate key rejected" {
  assert_false(r86_toml_ok("a = 1\na = 2\n"))
}

///|
test "r86 toml: inline table" {
  assert_true(r86_toml_ok("a = { x = 1, y = 2 }\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r86 toml11: escape e" {
  assert_true(r86_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r86 toml11: escape x41" {
  assert_true(r86_contains(r86_toml11_json("a = \"\\x41\"\n"), "A"))
}

///|
test "r86 toml11: multiline inline table trailing comma" {
  assert_true(r86_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r86 toml11: inline table comment" {
  assert_true(r86_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r86 toml11: time without seconds" {
  assert_true(r86_toml11_ok("a = 07:32\n"))
}

///|
test "r86 toml11: newline in inline table" {
  assert_true(r86_toml11_ok("a = {\n x = 1,\n y = 2\n}\n"))
}

///|
test "r86 toml11: escape x in key" {
  assert_true(r86_toml11_ok("\"\\x41\" = 1\n"))
}

// ---------- JSON (14) ----------

///|
test "r86 json: empty object" {
  assert_eq(r86_json_ser("{}"), "{}")
}

///|
test "r86 json: empty array" {
  assert_eq(r86_json_ser("[]"), "[]")
}

///|
test "r86 json: nested object" {
  assert_true(r86_json_ok("{\"a\": {\"b\": [1, 2, {\"c\": null}]}}"))
}

///|
test "r86 json: unicode escape A" {
  assert_eq(r86_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r86 json: surrogate pair emoji" {
  assert_true(r86_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r86 json: negative zero int" {
  assert_eq(r86_json_ser("-0"), "0")
}

///|
test "r86 json: negative zero float" {
  assert_eq(r86_json_ser("-0.0"), "-0.0")
}

///|
test "r86 json: small exponent" {
  assert_eq(r86_json_ser("1e-10"), "1e-10")
}

///|
test "r86 json: duplicate key last wins" {
  assert_eq(r86_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r86 json: trailing comma rejected" {
  assert_false(r86_json_ok("[1, 2,]"))
}

///|
test "r86 json: single quotes rejected" {
  assert_false(r86_json_ok("{'a': 1}"))
}

///|
test "r86 json: unquoted key rejected" {
  assert_false(r86_json_ok("{a: 1}"))
}

///|
test "r86 json: control char in string rejected" {
  assert_false(r86_json_ok("\"a\tb\""))
}

///|
test "r86 json: keys sorted on serialize" {
  assert_eq(
    r86_json_ser("{\"z\": 1, \"m\": 2, \"a\": 3}"),
    "{\"a\":3,\"m\":2,\"z\":1}",
  )
}

// ---------- JSON Schema (11) ----------

///|
test "r86 schema: type string ok" {
  assert_true(r86_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r86 schema: type string rejects number" {
  assert_false(r86_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r86 schema: minimum maximum" {
  assert_true(r86_schema_ok("5", "{\"minimum\": 1, \"maximum\": 10}"))
  assert_false(r86_schema_ok("0", "{\"minimum\": 1, \"maximum\": 10}"))
}

///|
test "r86 schema: minLength maxLength" {
  assert_true(r86_schema_ok("\"abc\"", "{\"minLength\": 2, \"maxLength\": 4}"))
  assert_false(r86_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r86 schema: pattern digits" {
  assert_true(r86_schema_ok("\"abc123\"", "{\"pattern\": \"[0-9]+\"}"))
  assert_false(r86_schema_ok("\"abc\"", "{\"pattern\": \"[0-9]+\"}"))
}

///|
test "r86 schema: required field" {
  assert_true(r86_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
  assert_false(r86_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r86 schema: enum" {
  assert_true(r86_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
  assert_false(r86_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r86 schema: const" {
  assert_true(r86_schema_ok("7", "{\"const\": 7}"))
  assert_false(r86_schema_ok("8", "{\"const\": 7}"))
}

///|
test "r86 schema: items type" {
  assert_true(r86_schema_ok("[1, 2]", "{\"items\": {\"type\": \"integer\"}}"))
  assert_false(
    r86_schema_ok("[1, \"x\"]", "{\"items\": {\"type\": \"integer\"}}"),
  )
}

///|
test "r86 schema: additionalProperties false" {
  assert_false(
    r86_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r86 schema: allOf" {
  assert_true(
    r86_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
  assert_false(
    r86_schema_ok("0", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r86 convert: json object to toml" {
  let out = r86_j2t("{\"a\": 1, \"b\": \"x\"}")
  assert_true(r86_contains(out, "a = 1"))
  assert_true(r86_contains(out, "b = \"x\""))
}

///|
test "r86 convert: json nested table to toml" {
  let out = r86_j2t("{\"t\": {\"a\": 1}}")
  assert_true(r86_contains(out, "[t]"))
  assert_true(r86_contains(out, "a = 1"))
}

///|
test "r86 convert: toml to json" {
  let out = r86_t2j("a = 1\nb = \"x\"\n")
  assert_true(r86_contains(out, "\"a\""))
  assert_true(r86_contains(out, "1"))
}

///|
test "r86 convert: json null to toml rejected" {
  assert_eq(r86_j2t("{\"a\": null}"), "ERR")
}

///|
test "r86 convert: toml datetime to json string" {
  let out = r86_t2j("a = 1979-05-27\n")
  assert_true(r86_contains(out, "1979-05-27"))
}

///|
test "r86 convert: round trip json toml json" {
  let toml = r86_j2t("{\"a\": 1}")
  assert_true(r86_contains(r86_t2j(toml), "\"a\""))
}

// ---------- Tools (14) ----------

///|
test "r86 tool: lint empty link" {
  assert_true(r86_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r86 tool: lint heading jump" {
  assert_true(r86_has_rule(@moonmark.lint("# A\n\n### B\n"), "heading-jump"))
}

///|
test "r86 tool: lint unclosed fence" {
  assert_true(
    r86_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r86 tool: lint undefined ref" {
  assert_true(r86_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r86 tool: toc two headings" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[0].level, 1)
  assert_eq(toc[0].text, "A")
  assert_eq(toc[0].anchor, "a")
  assert_eq(toc[1].level, 2)
}

///|
test "r86 tool: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r86 tool: diff same docs unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
}

///|
test "r86 tool: diff added paragraph" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\nnew\n"),
  )
  assert_true(added > 0)
}

///|
test "r86 tool: word diff marks change" {
  let out = @moonmark.word_diff_text("hello world", "hello moon")
  assert_true(r86_contains(out, "world"))
  assert_true(r86_contains(out, "moon"))
}

///|
test "r86 tool: analyze word count" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
  assert_eq(a.headings, 0)
}

///|
test "r86 tool: analyze headings" {
  let a = @moonmark.analyze_document("# T\n\n## S\n\ntext\n")
  assert_eq(a.headings, 2)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 1)
}

///|
test "r86 tool: plain text export" {
  let out = @moonmark.to_plain_text("# Title\n\nhello\n")
  assert_true(r86_contains(out, "Title"))
  assert_true(r86_contains(out, "hello"))
  assert_false(r86_contains(out, "<h1>"))
}

///|
test "r86 tool: stream feed plus finish equals whole" {
  let whole = r86_md("# Hi\n\nsome text here\n")
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let part1 = @moonmark.stream_feed(s, "# Hi\n\n")
  let part2 = @moonmark.stream_feed(s, "some text here\n")
  let tail = @moonmark.stream_finish(s)
  assert_eq(part1 + part2 + tail, whole)
}

///|
test "r86 tool: regex digits found" {
  assert_true(r86_regex_ok("\\d+", "abc123"))
}

///|
test "r86 tool: regex no match" {
  assert_false(r86_regex_ok("z+", "abc"))
}

///|
test "r86 tool: regex invalid pattern errors" {
  match @moonmark.regex_search("a(", "abc") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "r86 tool: chat rendering drops script block" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n\nhello\n")
  assert_true(r86_contains(out, "hello"))
  assert_false(r86_contains(out, "alert"))
}

///|
test "r86 tool: render page strips front matter" {
  let out = @moonmark.render_page("---\ntitle: Hi\n---\n\n# Hello\n", "T")
  assert_true(r86_contains(out, "Hello"))
  assert_false(r86_contains(out, "title:"))
}

///|
test "r86 tool: slides split on separator" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
}

///|
test "r86 tool: latex export heading" {
  let out = @moonmark.to_latex("# Title\n")
  assert_true(r86_contains(out, "Title"))
}
