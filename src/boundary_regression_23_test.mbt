/// Tests: boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/regex/analyze/export).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn boundary_regression_23_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_23_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_23_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_23_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_23_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn boundary_regression_23_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn boundary_regression_23_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_23_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_23_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_23_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_23_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_23_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_23_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn boundary_regression_23_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn boundary_regression_23_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn boundary_regression_23_has_rule(
  issues : Array[@moonmark.LintIssue],
  rule : String,
) -> Bool {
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
test "boundary_regression_23 blocks: atx closed heading" {
  assert_eq(boundary_regression_23_md("# Title #\n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_23 blocks: atx multiple closing hashes" {
  assert_eq(boundary_regression_23_md("# Title ###\n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_23 blocks: setext h1 trailing spaces" {
  assert_eq(boundary_regression_23_md("Title\n===== \n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_23 blocks: setext h2 trailing spaces" {
  assert_eq(boundary_regression_23_md("Title\n--- \n"), "<h2>Title</h2>\n")
}

///|
test "boundary_regression_23 blocks: fenced code with info string" {
  assert_eq(
    boundary_regression_23_md("```rust\nlet x = 1;\n```\n"),
    "<pre><code class=\"language-rust\">let x = 1;\n</code></pre>\n",
  )
}

///|
test "boundary_regression_23 blocks: indented code" {
  assert_eq(
    boundary_regression_23_md("    code\n"),
    "<pre><code>code\n</code></pre>\n",
  )
}

///|
test "boundary_regression_23 blocks: tilde fenced code" {
  assert_eq(
    boundary_regression_23_md("~~~\ncode\n~~~\n"),
    "<pre><code>code\n</code></pre>\n",
  )
}

///|
test "boundary_regression_23 blocks: empty fenced code" {
  assert_eq(
    boundary_regression_23_md("```\n```\n"),
    "<pre><code></code></pre>\n",
  )
}

///|
test "boundary_regression_23 blocks: blockquote two paragraphs" {
  assert_eq(
    boundary_regression_23_md("> a\n>\n> b\n"),
    "<blockquote>\n<p>a</p>\n<p>b</p>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_23 blocks: nested unordered list" {
  assert_eq(
    boundary_regression_23_md("- a\n  - b\n"),
    "<ul>\n<li>a\n<ul>\n<li>b</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_23 blocks: ordered list start 3" {
  assert_eq(
    boundary_regression_23_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_23 blocks: tight list two items" {
  assert_eq(
    boundary_regression_23_md("- a\n- b\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_23 blocks: hr spaced dashes" {
  assert_eq(boundary_regression_23_md("- - -\n"), "<hr />\n")
}

///|
test "boundary_regression_23 blocks: html block div" {
  assert_eq(
    boundary_regression_23_md("<div>\nfoo\n</div>\n"),
    "<div>\nfoo\n</div>\n",
  )
}

///|
test "boundary_regression_23 blocks: soft break in paragraph" {
  assert_eq(
    boundary_regression_23_md("line one\nline two\n"),
    "<p>line one\nline two</p>\n",
  )
}

///|
test "boundary_regression_23 blocks: empty document" {
  assert_eq(boundary_regression_23_md(""), "")
}

///|
test "boundary_regression_23 blocks: document only newline" {
  assert_eq(boundary_regression_23_md("\n"), "")
}

///|
test "boundary_regression_23 blocks: link reference definition alone" {
  assert_eq(boundary_regression_23_md("[foo]: /url\n"), "")
}

///|
test "boundary_regression_23 blocks: heading with inline code" {
  assert_eq(
    boundary_regression_23_md("# `code`\n"),
    "<h1><code>code</code></h1>\n",
  )
}

///|
test "boundary_regression_23 blocks: heading with link" {
  assert_eq(
    boundary_regression_23_md("# [a](/u)\n"),
    "<h1><a href=\"/u\">a</a></h1>\n",
  )
}

// ---------- Markdown inline (17) ----------

///|
test "boundary_regression_23 inline: emphasis" {
  assert_eq(boundary_regression_23_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "boundary_regression_23 inline: strong" {
  assert_eq(
    boundary_regression_23_md("**strong**\n"),
    "<p><strong>strong</strong></p>\n",
  )
}

///|
test "boundary_regression_23 inline: triple emphasis" {
  assert_eq(
    boundary_regression_23_md("***both***\n"),
    "<p><em><strong>both</strong></em></p>\n",
  )
}

///|
test "boundary_regression_23 inline: code span" {
  assert_eq(boundary_regression_23_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "boundary_regression_23 inline: double backtick code with backtick" {
  assert_eq(
    boundary_regression_23_md("`` `tick` ``\n"),
    "<p><code>`tick`</code></p>\n",
  )
}

///|
test "boundary_regression_23 inline: link" {
  assert_eq(
    boundary_regression_23_md("[text](/url)\n"),
    "<p><a href=\"/url\">text</a></p>\n",
  )
}

///|
test "boundary_regression_23 inline: link with title" {
  assert_eq(
    boundary_regression_23_md("[text](/url \"title\")\n"),
    "<p><a href=\"/url\" title=\"title\">text</a></p>\n",
  )
}

///|
test "boundary_regression_23 inline: image" {
  assert_eq(
    boundary_regression_23_md("![alt](/img.png)\n"),
    "<p><img src=\"/img.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "boundary_regression_23 inline: uri autolink" {
  assert_eq(
    boundary_regression_23_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "boundary_regression_23 inline: email autolink" {
  assert_eq(
    boundary_regression_23_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "boundary_regression_23 inline: escaped asterisks" {
  assert_eq(boundary_regression_23_md("\\*literal\\*\n"), "<p>*literal*</p>\n")
}

///|
test "boundary_regression_23 inline: amp entity" {
  assert_eq(boundary_regression_23_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "boundary_regression_23 inline: numeric entity star" {
  assert_eq(boundary_regression_23_md("&#42;\n"), "<p>*</p>\n")
}

///|
test "boundary_regression_23 inline: hard break two spaces" {
  assert_eq(boundary_regression_23_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_23 inline: hard break backslash" {
  assert_eq(boundary_regression_23_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "boundary_regression_23 inline: shortcut reference link" {
  assert_eq(
    boundary_regression_23_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "boundary_regression_23 inline: collapsed reference link" {
  assert_eq(
    boundary_regression_23_md("[foo][]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

// ---------- GFM / extra / math (15) ----------

///|
test "boundary_regression_23 gfm: table cell" {
  let out = boundary_regression_23_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(
    boundary_regression_23_contains(out, "<table>") &&
    boundary_regression_23_contains(out, "<td>1</td>"),
  )
}

///|
test "boundary_regression_23 gfm: table right align" {
  let out = boundary_regression_23_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(boundary_regression_23_contains(out, "align=\"right\""))
}

///|
test "boundary_regression_23 gfm: single tilde strikethrough" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_gfm("~del~\n"),
      "<del>del</del>",
    ),
  )
}

///|
test "boundary_regression_23 gfm: task list uppercase X" {
  let out = boundary_regression_23_gfm("- [X] done\n")
  assert_true(boundary_regression_23_contains(out, "checked"))
}

///|
test "boundary_regression_23 gfm: footnote reuse link" {
  let out = boundary_regression_23_gfm("a[^f] b[^f]\n\n[^f]: note\n")
  assert_true(boundary_regression_23_contains(out, "#fn-f"))
}

///|
test "boundary_regression_23 gfm: email autolink in text" {
  let out = boundary_regression_23_gfm("mail me at a@b.com\n")
  assert_true(boundary_regression_23_contains(out, "mailto:"))
}

///|
test "boundary_regression_23 extra: superscript second" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_sup("x^2^ and y^3^\n"),
      "<sup>3</sup>",
    ),
  )
}

///|
test "boundary_regression_23 extra: subscript second" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_sub("H~2~O and CO~2~\n"),
      "<sub>2</sub>",
    ),
  )
}

///|
test "boundary_regression_23 math: escaped dollar with inline math" {
  let out = boundary_regression_23_math("\\$5 and $x$\n")
  assert_true(
    boundary_regression_23_contains(out, "math-inline") &&
    boundary_regression_23_contains(out, "$5"),
  )
}

///|
test "boundary_regression_23 math: display math block" {
  let out = boundary_regression_23_math("$$\nx^2\n$$\n")
  assert_true(boundary_regression_23_contains(out, "math-display"))
}

///|
test "boundary_regression_23 extra: definition list multi-term" {
  let out = boundary_regression_23_deflist("Term A\nTerm B\n: Shared def\n")
  assert_true(
    boundary_regression_23_contains(out, "<dl>") &&
    boundary_regression_23_contains(out, "Shared def"),
  )
}

///|
test "boundary_regression_23 gfm: table code cell" {
  let out = boundary_regression_23_gfm("| `code` |\n|---|\n| x |\n")
  assert_true(boundary_regression_23_contains(out, "<code>code</code>"))
}

///|
test "boundary_regression_23 gfm: strikethrough nested in strong" {
  let out = boundary_regression_23_gfm("**~~del~~**\n")
  assert_true(
    boundary_regression_23_contains(out, "<strong>") &&
    boundary_regression_23_contains(out, "<del>"),
  )
}

///|
test "boundary_regression_23 gfm: task list in ordered list" {
  let out = boundary_regression_23_gfm("1. [ ] todo\n")
  assert_true(boundary_regression_23_contains(out, "checkbox"))
}

///|
test "boundary_regression_23 gfm: https autolink in text" {
  let out = boundary_regression_23_gfm("see https://example.com now\n")
  assert_true(
    boundary_regression_23_contains(out, "href=\"https://example.com\""),
  )
}

// ---------- TOML 1.0 (16) ----------

///|
test "boundary_regression_23 toml: basic string" {
  assert_true(boundary_regression_23_toml_ok("s = \"hello\"\n"))
}

///|
test "boundary_regression_23 toml: literal string with backslash" {
  assert_true(boundary_regression_23_toml_ok("s = 'C:\\\\path'\n"))
}

///|
test "boundary_regression_23 toml: multiline basic string" {
  assert_true(boundary_regression_23_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "boundary_regression_23 toml: array of ints" {
  assert_true(boundary_regression_23_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "boundary_regression_23 toml: nested array" {
  assert_true(boundary_regression_23_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "boundary_regression_23 toml: inline table" {
  assert_true(boundary_regression_23_toml_ok("p = {x = 1, y = 2}\n"))
}

///|
test "boundary_regression_23 toml: table header" {
  assert_true(boundary_regression_23_toml_ok("[a]\nb = 1\n"))
}

///|
test "boundary_regression_23 toml: array of tables" {
  assert_true(boundary_regression_23_toml_ok("[[a]]\nb = 1\n"))
}

///|
test "boundary_regression_23 toml: datetime with Z" {
  assert_true(boundary_regression_23_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "boundary_regression_23 toml: local date" {
  assert_true(boundary_regression_23_toml_ok("d = 1979-05-27\n"))
}

///|
test "boundary_regression_23 toml: local time" {
  assert_true(boundary_regression_23_toml_ok("t = 07:32:00\n"))
}

///|
test "boundary_regression_23 toml: booleans" {
  assert_true(boundary_regression_23_toml_ok("a = true\nb = false\n"))
}

///|
test "boundary_regression_23 toml: float with underscores" {
  assert_true(boundary_regression_23_toml_ok("f = 224_617.445_991_228\n"))
}

///|
test "boundary_regression_23 toml: int with underscores" {
  assert_true(boundary_regression_23_toml_ok("n = 1_000\n"))
}

///|
test "boundary_regression_23 toml: duplicate key rejected" {
  assert_true(!boundary_regression_23_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_23 toml: leading zero rejected" {
  assert_true(!boundary_regression_23_toml_ok("n = 01\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "boundary_regression_23 toml11: escape e" {
  assert_true(boundary_regression_23_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "boundary_regression_23 toml11: escape x41" {
  assert_true(boundary_regression_23_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "boundary_regression_23 toml11: multiline inline table" {
  assert_true(boundary_regression_23_toml11_ok("p = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "boundary_regression_23 toml11: inline table trailing comma" {
  assert_true(boundary_regression_23_toml11_ok("p = {x = 1,}\n"))
}

///|
test "boundary_regression_23 toml11: time without seconds" {
  assert_true(boundary_regression_23_toml11_ok("t = 07:32\n"))
}

///|
test "boundary_regression_23 toml10: x escape rejected" {
  assert_true(!boundary_regression_23_toml_ok("s = \"\\x41\"\n"))
}

///|
test "boundary_regression_23 toml11: inline table comment line" {
  assert_true(
    boundary_regression_23_toml11_ok("p = {x = 1, # comment\n y = 2}\n"),
  )
}

// ---------- JSON (14) ----------

///|
test "boundary_regression_23 json: nested object parses" {
  assert_true(
    boundary_regression_23_json_ok("{\"a\":{\"b\":[1,2,{\"c\":null}]}}\n"),
  )
}

///|
test "boundary_regression_23 json: array of objects parses" {
  assert_true(boundary_regression_23_json_ok("[{\"a\":1},{\"b\":2}]\n"))
}

///|
test "boundary_regression_23 json: serialize sorts keys" {
  assert_eq(
    boundary_regression_23_json_ser("{\"b\":1,\"a\":2}"),
    "{\"a\":2,\"b\":1}",
  )
}

///|
test "boundary_regression_23 json: serialize escapes newline" {
  assert_eq(
    boundary_regression_23_json_ser("{\"k\":\"a\\nb\"}"),
    "{\"k\":\"a\\nb\"}",
  )
}

///|
test "boundary_regression_23 json: minus zero serializes to zero" {
  assert_eq(boundary_regression_23_json_ser("-0"), "0")
}

///|
test "boundary_regression_23 json: exponent serializes expanded" {
  assert_eq(boundary_regression_23_json_ser("1e10"), "10000000000.0")
}

///|
test "boundary_regression_23 json: trailing comma rejected" {
  assert_true(!boundary_regression_23_json_ok("[1,2,]"))
}

///|
test "boundary_regression_23 json: single quotes rejected" {
  assert_true(!boundary_regression_23_json_ok("{'a':1}"))
}

///|
test "boundary_regression_23 json: NaN rejected" {
  assert_true(!boundary_regression_23_json_ok("NaN"))
}

///|
test "boundary_regression_23 json: 100 levels nest parses" {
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
  assert_true(boundary_regression_23_json_ok(s))
}

///|
test "boundary_regression_23 json: unicode escape to A" {
  assert_eq(boundary_regression_23_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "boundary_regression_23 json: surrogate pair parses" {
  assert_true(boundary_regression_23_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "boundary_regression_23 json: lone surrogate rejected" {
  assert_true(!boundary_regression_23_json_ok("\"\\uD83D\""))
}

///|
test "boundary_regression_23 json: empty string key parses" {
  assert_true(boundary_regression_23_json_ok("{\"\":1}"))
}

// ---------- JSON Schema (11) ----------

///|
test "boundary_regression_23 schema: integer type rejects string" {
  assert_true(
    !boundary_regression_23_schema_ok("\"x\"", "{\"type\":\"integer\"}"),
  )
}

///|
test "boundary_regression_23 schema: exclusiveMinimum rejects equal" {
  assert_true(
    !boundary_regression_23_schema_ok(
      "5", "{\"type\":\"number\",\"exclusiveMinimum\":5}",
    ),
  )
}

///|
test "boundary_regression_23 schema: exclusiveMinimum accepts above" {
  assert_true(
    boundary_regression_23_schema_ok(
      "6", "{\"type\":\"number\",\"exclusiveMinimum\":5}",
    ),
  )
}

///|
test "boundary_regression_23 schema: maxLength rejects long" {
  assert_true(
    !boundary_regression_23_schema_ok(
      "\"abcd\"", "{\"type\":\"string\",\"maxLength\":3}",
    ),
  )
}

///|
test "boundary_regression_23 schema: minItems rejects short array" {
  assert_true(
    !boundary_regression_23_schema_ok(
      "[1]", "{\"type\":\"array\",\"minItems\":2}",
    ),
  )
}

///|
test "boundary_regression_23 schema: pattern accepts aaa" {
  assert_true(
    boundary_regression_23_schema_ok(
      "\"aaa\"", "{\"type\":\"string\",\"pattern\":\"^a+$\"}",
    ),
  )
}

///|
test "boundary_regression_23 schema: pattern rejects aab" {
  assert_true(
    !boundary_regression_23_schema_ok(
      "\"aab\"", "{\"type\":\"string\",\"pattern\":\"^a+$\"}",
    ),
  )
}

///|
test "boundary_regression_23 schema: enum accepts member" {
  assert_true(boundary_regression_23_schema_ok("2", "{\"enum\":[1,2,3]}"))
}

///|
test "boundary_regression_23 schema: const accepts exact" {
  assert_true(boundary_regression_23_schema_ok("\"x\"", "{\"const\":\"x\"}"))
}

///|
test "boundary_regression_23 schema: const rejects other" {
  assert_true(!boundary_regression_23_schema_ok("\"y\"", "{\"const\":\"x\"}"))
}

///|
test "boundary_regression_23 schema: allOf rejects below minimum" {
  assert_true(
    !boundary_regression_23_schema_ok(
      "5", "{\"allOf\":[{\"type\":\"number\"},{\"minimum\":10}]}",
    ),
  )
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "boundary_regression_23 conv: json to toml simple" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_j2t("{\"a\":1}"),
      "a = 1",
    ),
  )
}

///|
test "boundary_regression_23 conv: json null to toml rejected" {
  assert_eq(boundary_regression_23_j2t("null"), "ERR")
}

///|
test "boundary_regression_23 conv: toml date to json string" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_t2j("d = 1979-05-27\n"),
      "1979-05-27",
    ),
  )
}

///|
test "boundary_regression_23 conv: json nested object to toml table" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_j2t("{\"a\":{\"b\":2}}"),
      "[a]",
    ),
  )
}

///|
test "boundary_regression_23 conv: toml inf to json rejected" {
  assert_eq(boundary_regression_23_t2j("f = inf\n"), "ERR")
}

///|
test "boundary_regression_23 conv: json array to toml" {
  assert_true(
    boundary_regression_23_contains(
      boundary_regression_23_j2t("{\"a\":[1,2]}"),
      "a = [",
    ),
  )
}

// ---------- Tools (16) ----------

///|
test "boundary_regression_23 tools: lint undefined footnote" {
  assert_true(
    boundary_regression_23_has_rule(
      @moonmark.lint("text[^missing]\n"),
      "undefined-footnote",
    ),
  )
}

///|
test "boundary_regression_23 tools: lint table columns" {
  assert_true(
    boundary_regression_23_has_rule(
      @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n"),
      "table-columns",
    ),
  )
}

///|
test "boundary_regression_23 tools: lint clean doc has no heading jump" {
  assert_true(
    !boundary_regression_23_has_rule(
      @moonmark.lint("# A\n\n## B\n"),
      "heading-jump",
    ),
  )
}

///|
test "boundary_regression_23 tools: toc second level" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc[1].level, 2)
}

///|
test "boundary_regression_23 tools: toc anchor" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_true(boundary_regression_23_contains(toc[0].anchor, "hello-world"))
}

///|
test "boundary_regression_23 tools: slugify keeps edge spaces as hyphens" {
  assert_eq(@moonmark.slugify("  Hello  "), "--hello--")
}

///|
test "boundary_regression_23 tools: analyze reading time positive" {
  let words = @moonmark.analyze_document("one two three four five\n").words
  assert_eq(words, 5)
}

///|
test "boundary_regression_23 tools: diff identical all unchanged" {
  let (a, r, u, c) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nsame\n", "# A\n\nsame\n"),
  )
  assert_true(a == 0 && r == 0 && c == 0 && u > 0)
}

///|
test "boundary_regression_23 tools: diff added paragraph" {
  let (a, _r, _u, _c) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\nold\n", "# A\n\nold\n\nnew\n"),
  )
  assert_true(a > 0)
}

///|
test "boundary_regression_23 tools: regex alternation" {
  assert_true(boundary_regression_23_regex("cat|dog", "a dog here"))
}

///|
test "boundary_regression_23 tools: regex invalid pattern" {
  assert_true(!boundary_regression_23_regex("[invalid", "abc"))
}

///|
test "boundary_regression_23 tools: regex anchors" {
  assert_true(boundary_regression_23_regex("^abc$", "abc"))
}

///|
test "boundary_regression_23 tools: plain text strips heading marker" {
  let out = @moonmark.to_plain_text("# Title\n")
  assert_true(
    boundary_regression_23_contains(out, "Title") &&
    !boundary_regression_23_contains(out, "#"),
  )
}

///|
test "boundary_regression_23 tools: latex heading" {
  assert_true(
    boundary_regression_23_contains(@moonmark.to_latex("# Head\n"), "Head"),
  )
}

///|
test "boundary_regression_23 tools: chat render drops script" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!boundary_regression_23_contains(out, "alert"))
}

///|
test "boundary_regression_23 tools: render page wraps html" {
  assert_true(
    boundary_regression_23_contains(
      @moonmark.render_page("# Hi\n", "Hi"),
      "<html",
    ),
  )
}
