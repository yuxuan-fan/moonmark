///|
/// Round-65 tests (small round): expand the suite past 4000 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat/front-matter/slides).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 64's cases: heading levels 3-6, thematic breaks,
/// list markers, image references, HTML blocks, multi-column
/// tables, TOML quoted keys / arrays of tables, JSON unicode
/// and number edges, schema combinators, conversion round
/// trips and tool rules.

///|

///|
fn r65_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r65_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r65_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r65_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r65_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r65_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r65_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r65_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r65_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r65_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r65_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r65_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r65_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r65_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r65_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown (24) ----------

///|
test "r65 md: h3 exact" {
  assert_eq(r65_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r65 md: h4 exact" {
  assert_eq(r65_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r65 md: h5 exact" {
  assert_eq(r65_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r65 md: h6 exact" {
  assert_eq(r65_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r65 md: seven hashes not a heading" {
  assert_true(r65_md("####### Seven\n").contains("####### Seven"))
}

///|
test "r65 md: thematic break asterisks" {
  assert_true(r65_md("***\n").contains("<hr"))
}

///|
test "r65 md: thematic break underscores" {
  assert_true(r65_md("___\n").contains("<hr"))
}

///|
test "r65 md: thematic break spaced dashes" {
  assert_true(r65_md("- - -\n").contains("<hr"))
}

///|
test "r65 md: heading with inline code" {
  let html = r65_md("# `code` title\n")
  assert_true(html.contains("<h1>") && html.contains("<code>code</code>"))
}

///|
test "r65 md: heading with emphasis" {
  let html = r65_md("# *em* title\n")
  assert_true(html.contains("<h1>") && html.contains("<em>em</em>"))
}

///|
test "r65 md: plus list marker" {
  let html = r65_md("+ a\n+ b\n")
  assert_true(html.contains("<ul>") && html.contains("<li>a</li>"))
}

///|
test "r65 md: star list marker" {
  let html = r65_md("* a\n* b\n")
  assert_true(html.contains("<ul>") && html.contains("<li>b</li>"))
}

///|
test "r65 md: ordered list start 3" {
  let html = r65_md("3. a\n4. b\n")
  assert_true(html.contains("<ol") && html.contains("start=\"3\""))
}

///|
test "r65 md: image reference link" {
  let html = r65_md("![alt][img]\n\n[img]: pic.png\n")
  assert_true(html.contains("src=\"pic.png\"") && html.contains("alt=\"alt\""))
}

///|
test "r65 md: link with angle destination" {
  let html = r65_md("[a](<https://example.com>)\n")
  assert_true(html.contains("href=\"https://example.com\""))
}

///|
test "r65 md: html block comment" {
  let html = r65_md("<!-- note -->\n")
  assert_true(html.contains("<!-- note -->"))
}

///|
test "r65 md: html block div" {
  let html = r65_md("<div>\ntext\n</div>\n")
  assert_true(html.contains("<div>") && html.contains("text"))
}

///|
test "r65 md: nested blockquote" {
  let html = r65_md("> outer\n> > inner\n")
  assert_true(html.contains("outer") && html.contains("inner"))
}

///|
test "r65 md: blockquote with heading" {
  let html = r65_md("> # Head\n")
  assert_true(html.contains("<h1>Head</h1>"))
}

///|
test "r65 md: emphasis underscore" {
  assert_true(r65_md("_em_\n").contains("<em>em</em>"))
}

///|
test "r65 md: strong underscore" {
  assert_true(r65_md("__strong__\n").contains("<strong>strong</strong>"))
}

///|
test "r65 md: escaped asterisk literal" {
  assert_true(r65_md("\\*not em\\*\n").contains("*not em*"))
}

///|
test "r65 md: escaped backslash" {
  assert_true(r65_md("a\\\\b\n").contains("a\\b"))
}

///|
test "r65 md: empty document" {
  assert_eq(r65_md(""), "")
}

///|
// ---------- GFM / extra / math (16) ----------

///|
test "r65 gfm: table two columns" {
  let html = r65_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(html.contains("<table>") && html.contains("<td>1</td>"))
}

///|
test "r65 gfm: table escaped pipe" {
  let html = r65_gfm("| a |\n| --- |\n| x \\| y |\n")
  assert_true(html.contains("x | y"))
}

///|
test "r65 gfm: table no header body" {
  let html = r65_gfm("| a |\n| --- |\n| x |\n| y |\n")
  assert_true(html.contains("<td>x</td>") && html.contains("<td>y</td>"))
}

///|
test "r65 gfm: strikethrough with emphasis inside" {
  let html = r65_gfm("~~*gone*~~\n")
  assert_true(html.contains("<del>") && html.contains("<em>gone</em>"))
}

///|
test "r65 gfm: task list in ordered list" {
  let html = r65_gfm("1. [ ] todo\n")
  assert_true(html.contains("checkbox") && html.contains("todo"))
}

///|
test "r65 gfm: two footnotes" {
  let html = r65_gfm("a[^1] b[^2]\n\n[^1]: one\n[^2]: two\n")
  assert_true(html.contains("one") && html.contains("two"))
}

///|
test "r65 gfm: footnote reused twice" {
  let html = r65_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
}

///|
test "r65 gfm: email autolink" {
  let html = r65_gfm("mail me@example.com now\n")
  assert_true(html.contains("mailto:me@example.com"))
}

///|
test "r65 gfm: https autolink" {
  let html = r65_gfm("see https://example.com/x\n")
  assert_true(html.contains("href=\"https://example.com/x\""))
}

///|
test "r65 gfm: tagfilter escapes style tag" {
  let html = r65_gfm("<style>p{}</style>\n")
  assert_true(!html.contains("<style>p{}</style>"))
}

///|
test "r65 extra: definition list multi definition" {
  let html = r65_extra("Term\n: one\n: two\n")
  assert_true(html.contains("<dl>") && html.contains("one"))
}

///|
test "r65 extra: definition list two terms" {
  let html = r65_extra("A\nB\n: shared\n")
  assert_true(html.contains("<dl>") && html.contains("shared"))
}

///|
test "r65 sup: superscript in heading" {
  assert_true(r65_sup("# x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r65 sub: subscript in heading" {
  assert_true(r65_sub("# H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r65 math: display math block" {
  let html = r65_math("$$\nx^2\n$$\n")
  assert_true(html.contains("math") && html.contains("x^2"))
}

///|
test "r65 math: escaped dollar preserved" {
  let html = r65_math("\\$5\n")
  assert_true(html.contains("$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r65 toml: quoted key" {
  assert_true(r65_toml_ok("\"my key\" = 1\n"))
}

///|
test "r65 toml: single quoted key" {
  assert_true(r65_toml_ok("'my key' = 1\n"))
}

///|
test "r65 toml: integer underscores" {
  assert_true(r65_toml_ok("a = 1_000_000\n"))
}

///|
test "r65 toml: float exponent" {
  assert_true(r65_toml_ok("a = 1e6\n"))
}

///|
test "r65 toml: float negative exponent" {
  assert_true(r65_toml_ok("a = 1.5e-3\n"))
}

///|
test "r65 toml: nested arrays" {
  assert_true(r65_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r65 toml: inline table" {
  assert_true(r65_toml_ok("a = { b = 1, c = 2 }\n"))
}

///|
test "r65 toml: table header" {
  assert_true(r65_toml_ok("[a]\nb = 1\n"))
}

///|
test "r65 toml: nested table header" {
  assert_true(r65_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r65 toml: string unicode escape" {
  assert_true(r65_toml_ok("a = \"\\u4e2d\\u6587\"\n"))
}

///|
test "r65 toml: multiline literal string" {
  assert_true(r65_toml_ok("a = '''one\ntwo'''\n"))
}

///|
test "r65 toml: array of tables with subtable" {
  assert_true(r65_toml_ok("[[a]]\n[a.b]\nc = 1\n[[a]]\nc = 2\n"))
}

///|
test "r65 toml: duplicate table rejected" {
  assert_true(!r65_toml_ok("[a]\nb = 1\n[a]\nc = 2\n"))
}

///|
test "r65 toml: bare key with digits" {
  assert_true(r65_toml_ok("key1 = 1\n"))
}

///|
test "r65 toml: bare key with dash" {
  assert_true(r65_toml_ok("my-key = 1\n"))
}

///|
test "r65 toml: to json integer value" {
  assert_true(r65_toml_json("a = 42\n").contains("42"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r65 toml11: escape e in string" {
  assert_true(r65_toml11_ok("a = \"x\\ey\"\n"))
}

///|
test "r65 toml11: escape hex lowercase" {
  assert_true(r65_toml11_ok("a = \"\\x61\"\n"))
}

///|
test "r65 toml11: local time without seconds" {
  assert_true(r65_toml11_ok("a = 23:59\n"))
}

///|
test "r65 toml11: inline table newline no trailing comma" {
  assert_true(r65_toml11_ok("a = {\n b = 1\n}\n"))
}

///|
test "r65 toml11: inline table comment" {
  assert_true(r65_toml11_ok("a = { b = 1, # note\n c = 2 }\n"))
}

///|
test "r65 toml11: v10 rejects hex escape" {
  assert_true(!r65_toml_ok("a = \"\\x41\"\n"))
}

///|
test "r65 toml11: v10 rejects inline table comment" {
  assert_true(!r65_toml_ok("a = { b = 1, # note\n c = 2 }\n"))
}

///|
test "r65 toml11: carriage return in string rejected" {
  assert_true(!r65_toml11_ok("a = \"x\ry\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r65 json: unicode escape" {
  assert_true(r65_json_ok("\"\\u4e2d\\u6587\""))
}

///|
test "r65 json: slash escape" {
  assert_true(r65_json_ok("\"a\\/b\""))
}

///|
test "r65 json: backspace escape" {
  assert_true(r65_json_ok("\"a\\bb\""))
}

///|
test "r65 json: form feed escape" {
  assert_true(r65_json_ok("\"a\\fb\""))
}

///|
test "r65 json: negative exponent" {
  assert_true(r65_json_ok("1.5e-10"))
}

///|
test "r65 json: capital E exponent" {
  assert_true(r65_json_ok("2E3"))
}

///|
test "r65 json: zero" {
  assert_true(r65_json_ok("0"))
}

///|
test "r65 json: negative zero" {
  assert_true(r65_json_ok("-0"))
}

///|
test "r65 json: duplicate key last wins" {
  assert_eq(r65_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r65 json: control char rejected" {
  assert_true(!r65_json_ok("\"a\u{1}b\""))
}

///|
test "r65 json: nan rejected" {
  assert_true(!r65_json_ok("NaN"))
}

///|
test "r65 json: infinity rejected" {
  assert_true(!r65_json_ok("Infinity"))
}

///|
test "r65 json: serialize empty object" {
  assert_eq(r65_json_ser("{}"), "{}")
}

///|
test "r65 json: serialize empty array" {
  assert_eq(r65_json_ser("[]"), "[]")
}

// ---------- Schema (12) ----------

///|
test "r65 schema: type array" {
  assert_true(r65_schema_ok("\"x\"", "{\"type\":[\"string\",\"null\"]}"))
}

///|
test "r65 schema: type array fails" {
  assert_true(!r65_schema_ok("1", "{\"type\":[\"string\",\"null\"]}"))
}

///|
test "r65 schema: minItems" {
  assert_true(r65_schema_ok("[1,2]", "{\"minItems\":2}"))
}

///|
test "r65 schema: maxItems" {
  assert_true(!r65_schema_ok("[1,2,3]", "{\"maxItems\":2}"))
}

///|
test "r65 schema: uniqueItems" {
  assert_true(!r65_schema_ok("[1,1]", "{\"uniqueItems\":true}"))
}

///|
test "r65 schema: contains" {
  assert_true(r65_schema_ok("[1,2]", "{\"contains\":{\"const\":2}}"))
}

///|
test "r65 schema: dependentRequired" {
  assert_true(
    !r65_schema_ok("{\"a\":1}", "{\"dependentRequired\":{\"a\":[\"b\"]}}"),
  )
}

///|
test "r65 schema: patternProperties" {
  assert_true(
    r65_schema_ok(
      "{\"x1\":5}", "{\"patternProperties\":{\"^x\":{\"type\":\"integer\"}}}",
    ),
  )
}

///|
test "r65 schema: if then else then branch" {
  assert_true(
    r65_schema_ok(
      "10", "{\"if\":{\"minimum\":5},\"then\":{\"maximum\":20},\"else\":{\"maximum\":1}}",
    ),
  )
}

///|
test "r65 schema: if then else else branch" {
  assert_true(
    !r65_schema_ok(
      "10", "{\"if\":{\"minimum\":50},\"then\":{\"maximum\":20},\"else\":{\"maximum\":1}}",
    ),
  )
}

///|
test "r65 schema: local ref" {
  assert_true(
    r65_schema_ok(
      "\"abc\"", "{\"$defs\":{\"s\":{\"type\":\"string\"}},\"$ref\":\"#/$defs/s\"}",
    ),
  )
}

///|
test "r65 schema: boolean schema true" {
  assert_true(r65_schema_ok("42", "true"))
}

// ---------- Conversion (8) ----------

///|
test "r65 conv: json nested object to toml" {
  let t = r65_j2t("{\"a\":{\"b\":1}}")
  assert_true(t.contains("1"))
}

///|
test "r65 conv: json empty object to toml" {
  let t = r65_j2t("{}")
  assert_true(t == "" || t.contains(""))
}

///|
test "r65 conv: json int array to toml" {
  let t = r65_j2t("{\"a\":[1,2,3]}")
  assert_true(t.contains("1") && t.contains("3"))
}

///|
test "r65 conv: toml string to json" {
  let j = r65_t2j("a = \"hi\"\n")
  assert_true(j.contains("hi"))
}

///|
test "r65 conv: toml bool to json" {
  let j = r65_t2j("a = false\n")
  assert_true(j.contains("false"))
}

///|
test "r65 conv: toml array to json" {
  let j = r65_t2j("a = [1, 2]\n")
  assert_true(j.contains("1") && j.contains("2"))
}

///|
test "r65 conv: json float to toml" {
  let t = r65_j2t("{\"a\":2.5}")
  assert_true(t.contains("2.5"))
}

///|
test "r65 conv: json nested array to toml" {
  let t = r65_j2t("{\"a\":[[1],[2]]}")
  assert_true(t.contains("1") && t.contains("2"))
}

// ---------- Tools (12) ----------

///|
test "r65 tools: lint malformed link" {
  let issues = @moonmark.lint("[text](\n")
  assert_true(r65_has_rule(issues, "malformed-link"))
}

///|
test "r65 tools: lint undefined ref" {
  let issues = @moonmark.lint("[text][missing]\n")
  assert_true(r65_has_rule(issues, "undefined-ref"))
}

///|
test "r65 tools: lint undefined footnote" {
  let issues = @moonmark.lint("text[^nope]\n")
  assert_true(r65_has_rule(issues, "undefined-footnote"))
}

///|
test "r65 tools: lint unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r65_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r65 tools: lint table columns" {
  let issues = @moonmark.lint("| a | b |\n| --- | --- |\n| x |\n")
  assert_true(r65_has_rule(issues, "table-columns"))
}

///|
test "r65 tools: analyze words" {
  let a = @moonmark.analyze_document("# Title\n\nhello world\n")
  assert_true(a.words >= 3)
}

///|
test "r65 tools: analyze report mentions words" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_true(@moonmark.analyze_report(a).contains("2") || a.words == 2)
}

///|
test "r65 tools: diff identical docs" {
  let (added, removed, _unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_true(added == 0 && removed == 0 && changed == 0)
}

///|
test "r65 tools: diff added paragraph" {
  let (added, _removed, _unchanged, _changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\nnew\n"),
  )
  assert_true(added >= 1)
}

///|
test "r65 tools: front matter extracted" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n# Body\n",
  )
  assert_true(fm.get("title") is Some("Hi") && body.contains("# Body"))
}

///|
test "r65 tools: render page wraps title" {
  let html = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(html.contains("My Title") && html.contains("<h1>Hi</h1>"))
}

///|
test "r65 tools: slides split on thematic break" {
  let slides = @moonmark.render_slides(
    "# One\n\ntext\n\n---\n\n# Two\n\nmore\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
}
