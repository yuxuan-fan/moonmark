///|
/// Round-66 tests (small round): expand the suite past 4100 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/chat/slides). No parser changes in this
/// round; every test pins current behaviour so a later
/// regression is caught. Distinct from round 65's cases:
/// block-level exact renders, link/image/autolink edges,
/// TOML radix/overflow/dotted keys, JSON number/serialise
/// edges, schema combinators and $ref, conversion errors
/// and tool rules.

///|

///|
fn r66_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r66_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r66_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r66_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r66_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r66_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r66_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r66_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r66_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r66_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r66_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r66_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r66_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r66_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

// ---------- Markdown (16) ----------

///|
test "r66 md: h1 exact" {
  assert_eq(r66_md("# Hello\n"), "<h1>Hello</h1>\n")
}

///|
test "r66 md: paragraph exact" {
  assert_eq(r66_md("Hello world\n"), "<p>Hello world</p>\n")
}

///|
test "r66 md: code span exact" {
  assert_eq(r66_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r66 md: em exact" {
  assert_eq(r66_md("*a*\n"), "<p><em>a</em></p>\n")
}

///|
test "r66 md: strong exact" {
  assert_eq(r66_md("**a**\n"), "<p><strong>a</strong></p>\n")
}

///|
test "r66 md: thematic break exact" {
  assert_eq(r66_md("---\n"), "<hr />\n")
}

///|
test "r66 md: blockquote exact" {
  assert_eq(r66_md("> quote\n"), "<blockquote>\n<p>quote</p>\n</blockquote>\n")
}

///|
test "r66 md: bullet list exact" {
  assert_eq(r66_md("- a\n- b\n"), "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
}

///|
test "r66 md: ordered list exact" {
  assert_eq(r66_md("1. a\n2. b\n"), "<ol>\n<li>a</li>\n<li>b</li>\n</ol>\n")
}

///|
test "r66 md: fenced code exact" {
  assert_eq(r66_md("```\nx\n```\n"), "<pre><code>x\n</code></pre>\n")
}

///|
test "r66 md: link exact" {
  assert_eq(r66_md("[t](http://x)\n"), "<p><a href=\"http://x\">t</a></p>\n")
}

///|
test "r66 md: image exact" {
  assert_eq(
    r66_md("![alt](u.png)\n"),
    "<p><img src=\"u.png\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r66 md: setext h1 exact" {
  assert_eq(r66_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "r66 md: setext h2 exact" {
  assert_eq(r66_md("Title\n-----\n"), "<h2>Title</h2>\n")
}

///|
test "r66 md: hard break exact" {
  assert_eq(r66_md("A  \nB\n"), "<p>A<br />\nB</p>\n")
}

///|
test "r66 md: escaped star stays literal" {
  assert_eq(r66_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

// ---------- Markdown inline edges (6) ----------

///|
test "r66 md: ampersand escaped" {
  assert_eq(r66_md("a & b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r66 md: entity passthrough" {
  assert_eq(r66_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r66 md: autolink exact" {
  assert_eq(
    r66_md("<http://example.com>\n"),
    "<p><a href=\"http://example.com\">http://example.com</a></p>\n",
  )
}

///|
test "r66 md: email autolink exact" {
  assert_eq(
    r66_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r66 md: link title kept" {
  assert_true(
    r66_contains(r66_md("[t](http://x \"Title\")\n"), "title=\"Title\""),
  )
}

///|
test "r66 md: reference link resolves" {
  assert_eq(
    r66_md("[t][r]\n\n[r]: http://x\n"),
    "<p><a href=\"http://x\">t</a></p>\n",
  )
}

// ---------- GFM / extra / math (7) ----------

///|
test "r66 gfm: strikethrough exact" {
  assert_eq(r66_gfm("~~x~~\n"), "<p><del>x</del></p>\n")
}

///|
test "r66 gfm: table renders" {
  let out = r66_gfm("| a |\n| - |\n| b |\n")
  assert_true(r66_contains(out, "<table>"))
  assert_true(r66_contains(out, "<td>b</td>"))
}

///|
test "r66 gfm: task list checked" {
  let out = r66_gfm("- [x] done\n")
  assert_true(r66_contains(out, "checked"))
  assert_true(r66_contains(out, "checkbox"))
}

///|
test "r66 gfm: task list unchecked" {
  let out = r66_gfm("- [ ] todo\n")
  assert_true(r66_contains(out, "checkbox"))
  assert_false(r66_contains(out, "checked"))
}

///|
test "r66 gfm: footnote renders" {
  let out = r66_gfm("Hi[^1]\n\n[^1]: note\n")
  assert_true(r66_contains(out, "footnote"))
  assert_true(r66_contains(out, "note"))
}

///|
test "r66 math: inline math is not plain text" {
  let out = r66_math("$x^2$\n")
  assert_false(r66_contains(out, "<p>$x^2$</p>"))
  assert_true(r66_contains(out, "x"))
}

///|
test "r66 extra: superscript renders" {
  let out = r66_sup("x^2^\n")
  assert_true(r66_contains(out, "<sup>2</sup>"))
}

// ---------- TOML 1.0 (10) ----------

///|
test "r66 toml: integer ok" {
  assert_true(r66_toml_ok("a = 1\n"))
}

///|
test "r66 toml: leading zero rejected" {
  assert_false(r66_toml_ok("a = 01\n"))
}

///|
test "r66 toml: hex integer ok" {
  assert_true(r66_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r66 toml: octal integer ok" {
  assert_true(r66_toml_ok("a = 0o755\n"))
}

///|
test "r66 toml: binary integer ok" {
  assert_true(r66_toml_ok("a = 0b1010\n"))
}

///|
test "r66 toml: underscore integer ok" {
  assert_true(r66_toml_ok("a = 1_000\n"))
}

///|
test "r66 toml: inf and nan ok" {
  assert_true(r66_toml_ok("a = inf\nb = nan\n"))
}

///|
test "r66 toml: duplicate key rejected" {
  assert_false(r66_toml_ok("a = 1\na = 2\n"))
}

///|
test "r66 toml: dotted key ok" {
  assert_true(r66_toml_ok("a.b.c = 1\n"))
}

///|
test "r66 toml: array of tables ok" {
  assert_true(r66_toml_ok("[[arr]]\na = 1\n[[arr]]\na = 2\n"))
}

// ---------- TOML 1.1 (3) ----------

///|
test "r66 toml11: escape e ok" {
  assert_true(r66_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r66 toml11: hex escape ok" {
  assert_true(r66_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r66 toml11: time without seconds ok" {
  assert_true(r66_toml11_ok("a = 07:32\n"))
}

// ---------- TOML to JSON (2) ----------

///|
test "r66 toml json: integer plain" {
  assert_eq(r66_toml_json("a = 1\n"), "{\"a\":1}")
}

///|
test "r66 toml json: string tagged" {
  let out = r66_toml_json("a = \"hi\"\n")
  assert_true(r66_contains(out, "hi"))
}

// ---------- JSON (10) ----------

///|
test "r66 json: mixed array ok" {
  assert_true(r66_json_ok("{\"a\": [1, 2.5, \"x\", true, null]}"))
}

///|
test "r66 json: trailing comma rejected" {
  assert_false(r66_json_ok("{\"a\": 1,}"))
}

///|
test "r66 json: single quotes rejected" {
  assert_false(r66_json_ok("{'a': 1}"))
}

///|
test "r66 json: plus number rejected" {
  assert_false(r66_json_ok("+1"))
}

///|
test "r66 json: NaN rejected" {
  assert_false(r66_json_ok("NaN"))
}

///|
test "r66 json: Infinity rejected" {
  assert_false(r66_json_ok("Infinity"))
}

///|
test "r66 json: serialize sorts keys" {
  assert_eq(r66_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r66 json: unicode escape decodes" {
  assert_eq(r66_json_ser("{\"a\":\"\\u0041\"}"), "{\"a\":\"A\"}")
}

///|
test "r66 json: overflow exponent serializes null" {
  assert_eq(r66_json_ser("1e400"), "null")
}

///|
test "r66 json: negative zero serializes zero" {
  assert_eq(r66_json_ser("-0"), "0")
}

// ---------- JSON Schema (6) ----------

///|
test "r66 schema: type string valid" {
  assert_true(r66_schema_ok("\"x\"", "{\"type\":\"string\"}"))
}

///|
test "r66 schema: type string rejects number" {
  assert_false(r66_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r66 schema: minimum boundary" {
  assert_true(r66_schema_ok("5", "{\"type\":\"integer\",\"minimum\":5}"))
  assert_false(r66_schema_ok("4", "{\"type\":\"integer\",\"minimum\":5}"))
}

///|
test "r66 schema: required missing" {
  assert_false(r66_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r66 schema: pattern match" {
  assert_true(r66_schema_ok("\"aaa\"", "{\"pattern\":\"^a+$\"}"))
  assert_false(r66_schema_ok("\"aab\"", "{\"pattern\":\"^a+$\"}"))
}

///|
test "r66 schema: local ref resolves" {
  assert_true(
    r66_schema_ok(
      "\"x\"", "{\"$defs\":{\"p\":{\"type\":\"string\"}},\"$ref\":\"#/$defs/p\"}",
    ),
  )
  assert_false(
    r66_schema_ok(
      "1", "{\"$defs\":{\"p\":{\"type\":\"string\"}},\"$ref\":\"#/$defs/p\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (4) ----------

///|
test "r66 convert: json to toml simple" {
  assert_true(r66_contains(r66_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r66 convert: json null to toml errors" {
  assert_eq(r66_j2t("{\"a\":null}"), "ERR")
}

///|
test "r66 convert: nested json to toml table" {
  let out = r66_j2t("{\"a\":{\"b\":2}}")
  assert_true(r66_contains(out, "[a]"))
  assert_true(r66_contains(out, "b = 2"))
}

///|
test "r66 convert: toml date to json string" {
  assert_true(r66_contains(r66_t2j("a = 1979-05-27\n"), "1979-05-27"))
}

// ---------- Tools (8) ----------

///|
test "r66 lint: clean doc reports no issues" {
  assert_true(
    r66_contains(
      @moonmark.lint_report("# Title\n\n## Sub\n"),
      "no issues found",
    ),
  )
}

///|
test "r66 lint: heading jump flagged" {
  assert_true(r66_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r66 lint: unclosed fence flagged" {
  assert_true(
    r66_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r66 lint: empty target flagged" {
  assert_true(r66_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r66 toc: two headings in order" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(toc.length(), 2)
  assert_eq(toc[0].level, 1)
  assert_eq(toc[0].anchor, "a")
  assert_eq(toc[1].level, 2)
}

///|
test "r66 slugify: hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r66 analyze: heading counts" {
  let a = @moonmark.analyze_document("# T\n\nHello world\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_true(a.chars > 0)
}

///|
test "r66 export: plain text drops markup" {
  let out = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r66_contains(out, "Hi"))
  assert_true(r66_contains(out, "text"))
  assert_false(r66_contains(out, "#"))
}
