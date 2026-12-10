/// Round-118 tests (small round): expand the suite past 10400 by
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
fn r118_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r118_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r118_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r118_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r118_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r118_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r118_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r118_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r118_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r118_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r118_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r118_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r118_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r118_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r118_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r118_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r118 blocks: atx closed heading" {
  assert_eq(r118_md("# Title #\n"), "<h1>Title</h1>\n")
}

///|
test "r118 blocks: atx multiple closing hashes" {
  assert_eq(r118_md("# Title ###\n"), "<h1>Title</h1>\n")
}

///|
test "r118 blocks: setext h1 trailing spaces" {
  assert_eq(r118_md("Title\n===== \n"), "<h1>Title</h1>\n")
}

///|
test "r118 blocks: setext h2 trailing spaces" {
  assert_eq(r118_md("Title\n--- \n"), "<h2>Title</h2>\n")
}

///|
test "r118 blocks: fenced code with info string" {
  assert_eq(
    r118_md("```rust\nlet x = 1;\n```\n"),
    "<pre><code class=\"language-rust\">let x = 1;\n</code></pre>\n",
  )
}

///|
test "r118 blocks: indented code" {
  assert_eq(r118_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r118 blocks: tilde fenced code" {
  assert_eq(r118_md("~~~\ncode\n~~~\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r118 blocks: empty fenced code" {
  assert_eq(r118_md("```\n```\n"), "<pre><code></code></pre>\n")
}

///|
test "r118 blocks: blockquote two paragraphs" {
  assert_eq(
    r118_md("> a\n>\n> b\n"),
    "<blockquote>\n<p>a</p>\n<p>b</p>\n</blockquote>\n",
  )
}

///|
test "r118 blocks: nested unordered list" {
  assert_eq(
    r118_md("- a\n  - b\n"),
    "<ul>\n<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "r118 blocks: ordered list start 3" {
  assert_eq(
    r118_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r118 blocks: tight list two items" {
  assert_eq(r118_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r118 blocks: hr spaced dashes" {
  assert_eq(r118_md("- - -\n"), "<hr />\n")
}

///|
test "r118 blocks: html block div" {
  assert_eq(r118_md("<div>\nfoo\n</div>\n"), "<div>\nfoo\n</div>\n")
}

///|
test "r118 blocks: soft break in paragraph" {
  assert_eq(r118_md("line one\nline two\n"), "<p>line one\nline two</p>\n")
}

///|
test "r118 blocks: empty document" {
  assert_eq(r118_md(""), "")
}

///|
test "r118 blocks: document only newline" {
  assert_eq(r118_md("\n"), "")
}

///|
test "r118 blocks: link reference definition alone" {
  assert_eq(r118_md("[foo]: /url\n"), "")
}

///|
test "r118 blocks: heading with inline code" {
  assert_eq(r118_md("# `code`\n"), "<h1><code>code</code></h1>\n")
}

///|
test "r118 blocks: heading with link" {
  assert_eq(r118_md("# [a](/u)\n"), "<h1><a href=\"/u\">a</a></h1>\n")
}

// ---------- Markdown inline (17) ----------

///|
test "r118 inline: emphasis" {
  assert_eq(r118_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r118 inline: strong" {
  assert_eq(r118_md("**strong**\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r118 inline: triple emphasis" {
  assert_eq(r118_md("***both***\n"), "<p><em><strong>both</strong></em></p>\n")
}

///|
test "r118 inline: code span" {
  assert_eq(r118_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r118 inline: double backtick code with backtick" {
  assert_eq(r118_md("`` `tick` ``\n"), "<p><code>`tick`</code></p>\n")
}

///|
test "r118 inline: link" {
  assert_eq(r118_md("[text](/url)\n"), "<p><a href=\"/url\">text</a></p>\n")
}

///|
test "r118 inline: link with title" {
  assert_eq(
    r118_md("[text](/url \"title\")\n"),
    "<p><a href=\"/url\" title=\"title\">text</a></p>\n",
  )
}

///|
test "r118 inline: image" {
  assert_eq(
    r118_md("![alt](/img.png)\n"),
    "<p><img src=\"/img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r118 inline: uri autolink" {
  assert_eq(
    r118_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r118 inline: email autolink" {
  assert_eq(
    r118_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r118 inline: escaped asterisks" {
  assert_eq(r118_md("\\*literal\\*\n"), "<p>*literal*</p>\n")
}

///|
test "r118 inline: amp entity" {
  assert_eq(r118_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r118 inline: numeric entity star" {
  assert_eq(r118_md("&#42;\n"), "<p>*</p>\n")
}

///|
test "r118 inline: hard break two spaces" {
  assert_eq(r118_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r118 inline: hard break backslash" {
  assert_eq(r118_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r118 inline: shortcut reference link" {
  assert_eq(
    r118_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r118 inline: collapsed reference link" {
  assert_eq(
    r118_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "r118 gfm: table cell" {
  let out = r118_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r118_contains(out, "<table>") && r118_contains(out, "<td>1</td>"))
}

///|
test "r118 gfm: table right align" {
  let out = r118_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(r118_contains(out, "align=\"right\""))
}

///|
test "r118 gfm: single tilde strikethrough" {
  assert_true(r118_contains(r118_gfm("~del~\n"), "<del>del</del>"))
}

///|
test "r118 gfm: task list uppercase X" {
  let out = r118_gfm("- [X] done\n")
  assert_true(r118_contains(out, "checked"))
}

///|
test "r118 gfm: footnote reuse link" {
  let out = r118_gfm("a[^f] b[^f]\n\n[^f]: note\n")
  assert_true(r118_contains(out, "#fn-f"))
}

///|
test "r118 gfm: email autolink in text" {
  let out = r118_gfm("mail me at a@b.com\n")
  assert_true(r118_contains(out, "mailto:"))
}

///|
test "r118 extra: superscript second" {
  assert_true(r118_contains(r118_sup("x^2^ and y^3^\n"), "<sup>3</sup>"))
}

///|
test "r118 extra: subscript second" {
  assert_true(r118_contains(r118_sub("H~2~O and CO~2~\n"), "<sub>2</sub>"))
}

///|
test "r118 math: escaped dollar with inline math" {
  let out = r118_math("\\$5 and $x$\n")
  assert_true(r118_contains(out, "math-inline") && r118_contains(out, "$5"))
}

///|
test "r118 math: display math block" {
  let out = r118_math("$$\nx^2\n$$\n")
  assert_true(r118_contains(out, "math-display"))
}

///|
test "r118 extra: definition list multi-term" {
  let out = r118_deflist("Term A\nTerm B\n: Shared def\n")
  assert_true(r118_contains(out, "<dl>") && r118_contains(out, "Shared def"))
}

///|
test "r118 gfm: table code cell" {
  let out = r118_gfm("| `code` |\n|---|\n| x |\n")
  assert_true(r118_contains(out, "<code>code</code>"))
}

///|
test "r118 gfm: strikethrough nested in strong" {
  let out = r118_gfm("**~~del~~**\n")
  assert_true(r118_contains(out, "<strong>") && r118_contains(out, "<del>"))
}

///|
test "r118 gfm: task list in ordered list" {
  let out = r118_gfm("1. [ ] todo\n")
  assert_true(r118_contains(out, "checkbox"))
}

///|
test "r118 gfm: https autolink in text" {
  let out = r118_gfm("see https://example.com now\n")
  assert_true(r118_contains(out, "href=\"https://example.com\""))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r118 toml: basic string" {
  assert_true(r118_toml_ok("s = \"hello\"\n"))
}

///|
test "r118 toml: literal string with backslash" {
  assert_true(r118_toml_ok("s = 'C:\\\\path'\n"))
}

///|
test "r118 toml: multiline basic string" {
  assert_true(r118_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r118 toml: array of ints" {
  assert_true(r118_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r118 toml: nested array" {
  assert_true(r118_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r118 toml: inline table" {
  assert_true(r118_toml_ok("p = {x = 1, y = 2}\n"))
}

///|
test "r118 toml: table header" {
  assert_true(r118_toml_ok("[a]\nb = 1\n"))
}

///|
test "r118 toml: array of tables" {
  assert_true(r118_toml_ok("[[a]]\nb = 1\n"))
}

///|
test "r118 toml: datetime with Z" {
  assert_true(r118_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "r118 toml: local date" {
  assert_true(r118_toml_ok("d = 1979-05-27\n"))
}

///|
test "r118 toml: local time" {
  assert_true(r118_toml_ok("t = 07:32:00\n"))
}

///|
test "r118 toml: booleans" {
  assert_true(r118_toml_ok("a = true\nb = false\n"))
}

///|
test "r118 toml: float with underscores" {
  assert_true(r118_toml_ok("f = 224_617.445_991_228\n"))
}

///|
test "r118 toml: int with underscores" {
  assert_true(r118_toml_ok("n = 1_000\n"))
}

///|
test "r118 toml: duplicate key rejected" {
  assert_true(!r118_toml_ok("a = 1\na = 2\n"))
}

///|
test "r118 toml: leading zero rejected" {
  assert_true(!r118_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r118 toml11: escape e" {
  assert_true(r118_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r118 toml11: escape x41" {
  assert_true(r118_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r118 toml11: multiline inline table" {
  assert_true(r118_toml11_ok("p = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r118 toml11: inline table trailing comma" {
  assert_true(r118_toml11_ok("p = {x = 1,}\n"))
}

///|
test "r118 toml11: time without seconds" {
  assert_true(r118_toml11_ok("t = 07:32\n"))
}

///|
test "r118 toml10: x escape rejected" {
  assert_true(!r118_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r118 toml11: inline table comment line" {
  assert_true(r118_toml11_ok("p = {x = 1, # comment\n y = 2}\n"))
}

// ---------- JSON (14) ----------

///|
test "r118 json: nested object parses" {
  assert_true(r118_json_ok("{\"a\":{\"b\":[1,2,{\"c\":null}]}}\n"))
}

///|
test "r118 json: array of objects parses" {
  assert_true(r118_json_ok("[{\"a\":1},{\"b\":2}]\n"))
}

///|
test "r118 json: serialize sorts keys" {
  assert_eq(r118_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r118 json: serialize escapes newline" {
  assert_eq(r118_json_ser("{\"k\":\"a\\nb\"}"), "{\"k\":\"a\\nb\"}")
}

///|
test "r118 json: minus zero serializes to zero" {
  assert_eq(r118_json_ser("-0"), "0")
}

///|
test "r118 json: exponent serializes expanded" {
  assert_eq(r118_json_ser("1e10"), "10000000000.0")
}

///|
test "r118 json: trailing comma rejected" {
  assert_true(!r118_json_ok("[1,2,]"))
}

///|
test "r118 json: single quotes rejected" {
  assert_true(!r118_json_ok("{'a':1}"))
}

///|
test "r118 json: NaN rejected" {
  assert_true(!r118_json_ok("NaN"))
}

///|
test "r118 json: 100 levels nest parses" {
  let mut s = ""
  let mut i = 0
  while i < 100 {
    s = s + "["
    i = i + 1
  }
  s = s + "1"
  i = 0
  while i < 100 {
    s = s + "]"
    i = i + 1
  }
  assert_true(r118_json_ok(s))
}

///|
test "r118 json: unicode escape to A" {
  assert_eq(r118_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r118 json: surrogate pair parses" {
  assert_true(r118_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r118 json: lone surrogate rejected" {
  assert_true(!r118_json_ok("\"\\uD83D\""))
}

///|
test "r118 json: empty string key parses" {
  assert_true(r118_json_ok("{\"\":1}"))
}

// ---------- JSON Schema (11) ----------

///|
test "r118 schema: integer type rejects string" {
  assert_true(!r118_schema_ok("\"x\"", "{\"type\":\"integer\"}"))
}

///|
test "r118 schema: exclusiveMinimum rejects equal" {
  assert_true(
    !r118_schema_ok("5", "{\"type\":\"number\",\"exclusiveMinimum\":5}"),
  )
}

///|
test "r118 schema: exclusiveMinimum accepts above" {
  assert_true(
    r118_schema_ok("6", "{\"type\":\"number\",\"exclusiveMinimum\":5}"),
  )
}

///|
test "r118 schema: maxLength rejects long" {
  assert_true(
    !r118_schema_ok("\"abcd\"", "{\"type\":\"string\",\"maxLength\":3}"),
  )
}

///|
test "r118 schema: minItems rejects short array" {
  assert_true(!r118_schema_ok("[1]", "{\"type\":\"array\",\"minItems\":2}"))
}

///|
test "r118 schema: pattern accepts aaa" {
  assert_true(
    r118_schema_ok("\"aaa\"", "{\"type\":\"string\",\"pattern\":\"^a+$\"}"),
  )
}

///|
test "r118 schema: pattern rejects aab" {
  assert_true(
    !r118_schema_ok("\"aab\"", "{\"type\":\"string\",\"pattern\":\"^a+$\"}"),
  )
}

///|
test "r118 schema: enum accepts member" {
  assert_true(r118_schema_ok("2", "{\"enum\":[1,2,3]}"))
}

///|
test "r118 schema: const accepts exact" {
  assert_true(r118_schema_ok("\"x\"", "{\"const\":\"x\"}"))
}

///|
test "r118 schema: const rejects other" {
  assert_true(!r118_schema_ok("\"y\"", "{\"const\":\"x\"}"))
}

///|
test "r118 schema: allOf rejects below minimum" {
  assert_true(
    !r118_schema_ok("5", "{\"allOf\":[{\"type\":\"number\"},{\"minimum\":10}]}"),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r118 conv: json to toml simple" {
  assert_true(r118_contains(r118_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r118 conv: json null to toml rejected" {
  assert_eq(r118_j2t("null"), "ERR")
}

///|
test "r118 conv: toml date to json string" {
  assert_true(r118_contains(r118_t2j("d = 1979-05-27\n"), "1979-05-27"))
}

///|
test "r118 conv: json nested object to toml table" {
  assert_true(r118_contains(r118_j2t("{\"a\":{\"b\":2}}"), "[a]"))
}

///|
test "r118 conv: toml inf to json rejected" {
  assert_eq(r118_t2j("f = inf\n"), "ERR")
}

///|
test "r118 conv: json array to toml" {
  assert_true(r118_contains(r118_j2t("{\"a\":[1,2]}"), "a = ["))
}

// ---------- Tools (16) ----------

///|
test "r118 tools: lint undefined footnote" {
  assert_true(
    r118_has_rule(@moonmark.lint("text[^missing]\n"), "undefined-footnote"),
  )
}

///|
test "r118 tools: lint table columns" {
  assert_true(
    r118_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "r118 tools: lint clean doc has no heading jump" {
  assert_true(!r118_has_rule(@moonmark.lint("# A\n\n## B\n"), "heading-jump"))
}

///|
test "r118 tools: toc second level" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc[1].level, 2)
}

///|
test "r118 tools: toc anchor" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_true(r118_contains(toc[0].anchor, "hello-world"))
}

///|
test "r118 tools: slugify keeps edge spaces as hyphens" {
  assert_eq(@moonmark.slugify("  Hello  "), "--hello--")
}

///|
test "r118 tools: analyze reading time positive" {
  let words = @moonmark.analyze_document("one two three four five\n").words
  assert_eq(words, 5)
}

///|
test "r118 tools: diff identical all unchanged" {
  let (a, r, u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nsame\n", "# A\n\nsame\n"),
  )
  assert_true(a == 0 && r == 0 && c == 0 && u > 0)
}

///|
test "r118 tools: diff added paragraph" {
  let (a, _r, _u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nold\n", "# A\n\nold\n\nnew\n"),
  )
  assert_true(a > 0)
}

///|
test "r118 tools: regex alternation" {
  assert_true(r118_regex("cat|dog", "a dog here"))
}

///|
test "r118 tools: regex invalid pattern" {
  assert_true(!r118_regex("[invalid", "abc"))
}

///|
test "r118 tools: regex anchors" {
  assert_true(r118_regex("^abc$", "abc"))
}

///|
test "r118 tools: plain text strips heading marker" {
  let out = @moonmark.to_plain_text("# Title\n")
  assert_true(r118_contains(out, "Title") && !r118_contains(out, "#"))
}

///|
test "r118 tools: latex heading" {
  assert_true(r118_contains(@moonmark.to_latex("# Head\n"), "Head"))
}

///|
test "r118 tools: chat render drops script" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!r118_contains(out, "alert"))
}

///|
test "r118 tools: render page wraps html" {
  assert_true(r118_contains(@moonmark.render_page("# Hi\n", "Hi"), "<html"))
}
