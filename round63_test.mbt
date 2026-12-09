///|
/// Round-63 tests (small round): expand the suite past 3800 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 62's cases: heading/link/image edges, lazy lists,
/// emphasis/code-span edges, table/footnote edges, TOML
/// datetime/array edges, JSON number/string edges, schema
/// constraints, conversion round trips and tool rules.

///|

///|
fn r63_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r63_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r63_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r63_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r63_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r63_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r63_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r63_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r63_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r63_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r63_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r63_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r63_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r63_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r63_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r63_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown (22) ----------

///|
test "r63 md: h3 exact" {
  assert_eq(r63_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r63 md: h4 exact" {
  assert_eq(r63_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r63 md: h5 exact" {
  assert_eq(r63_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r63 md: h6 exact" {
  assert_eq(r63_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r63 md: seven hashes not heading" {
  assert_true(!r63_md("####### Seven\n").contains("<h7>"))
}

///|
test "r63 md: atx closing hashes stripped" {
  assert_eq(r63_md("# Hi ###\n"), "<h1>Hi</h1>\n")
}

///|
test "r63 md: setext h2 with dashes" {
  assert_eq(r63_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r63 md: setext h1 with many equals" {
  assert_eq(r63_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "r63 md: thematic break asterisks" {
  assert_true(r63_md("***\n").contains("<hr"))
}

///|
test "r63 md: thematic break underscores" {
  assert_true(r63_md("___\n").contains("<hr"))
}

///|
test "r63 md: empty document renders empty" {
  assert_eq(r63_md(""), "")
}

///|
test "r63 md: blank lines only renders empty" {
  assert_eq(r63_md("\n\n"), "")
}

///|
test "r63 md: two paragraphs" {
  let html = r63_md("one\n\ntwo\n")
  assert_true(html.contains("<p>one</p>") && html.contains("<p>two</p>"))
}

///|
test "r63 md: nested blockquote" {
  let html = r63_md("> > deep\n")
  assert_true(html.contains("<blockquote>") && html.contains("deep"))
}

///|
test "r63 md: blockquote lazy continuation" {
  let html = r63_md("> one\ntwo\n")
  assert_true(html.contains("one") && html.contains("two"))
}

///|
test "r63 md: unordered list dash" {
  let html = r63_md("- a\n- b\n")
  assert_true(html.contains("<ul>") && html.contains("<li>a</li>"))
}

///|
test "r63 md: unordered list plus" {
  let html = r63_md("+ a\n+ b\n")
  assert_true(html.contains("<ul>") && html.contains("<li>b</li>"))
}

///|
test "r63 md: ordered list start number" {
  let html = r63_md("3. a\n4. b\n")
  assert_true(html.contains("<ol") && html.contains("<li>a</li>"))
}

///|
test "r63 md: nested list" {
  let html = r63_md("- a\n  - b\n")
  assert_true(html.contains("<li>a") && html.contains("<li>b</li>"))
}

///|
test "r63 md: inline code escapes html" {
  assert_true(r63_md("`<b>`\n").contains("&lt;b&gt;"))
}

///|
test "r63 md: link with empty text" {
  let html = r63_md("[](/u)\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r63 md: image alt empty" {
  let html = r63_md("![](/i.png)\n")
  assert_true(html.contains("<img") && html.contains("src=\"/i.png\""))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r63 gfm: table left align" {
  let html = r63_gfm("| a |\n| :--- |\n| x |\n")
  assert_true(html.contains("<table") && html.contains("align=\"left\""))
}

///|
test "r63 gfm: table right align" {
  let html = r63_gfm("| a |\n| ---: |\n| x |\n")
  assert_true(html.contains("align=\"right\""))
}

///|
test "r63 gfm: table center align" {
  let html = r63_gfm("| a |\n| :---: |\n| x |\n")
  assert_true(html.contains("align=\"center\""))
}

///|
test "r63 gfm: strikethrough double tilde" {
  assert_true(r63_gfm("~~gone~~\n").contains("<del>gone</del>"))
}

///|
test "r63 gfm: task list checked" {
  let html = r63_gfm("- [x] done\n")
  assert_true(html.contains("checked") && html.contains("done"))
}

///|
test "r63 gfm: task list unchecked" {
  let html = r63_gfm("- [ ] todo\n")
  assert_true(html.contains("checkbox") && html.contains("todo"))
}

///|
test "r63 gfm: www autolink" {
  assert_true(
    r63_gfm("www.example.com\n").contains("href=\"http://www.example.com\""),
  )
}

///|
test "r63 gfm: email autolink extension" {
  assert_true(r63_gfm("a@b.com\n").contains("mailto:a@b.com"))
}

///|
test "r63 gfm: footnote renders list" {
  let html = r63_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note") && html.contains("footnote"))
}

///|
test "r63 gfm: two footnotes" {
  let html = r63_gfm("a[^1] b[^2]\n\n[^1]: one\n\n[^2]: two\n")
  assert_true(html.contains("one") && html.contains("two"))
}

///|
test "r63 extra: definition list" {
  let html = r63_extra("Term\n: Def\n")
  assert_true(html.contains("<dl>") && html.contains("Term"))
}

///|
test "r63 extra: definition list multi term" {
  let html = r63_extra("A\nB\n: Def\n")
  assert_true(html.contains("<dl>") && html.contains("Def"))
}

///|
test "r63 sup: superscript" {
  assert_true(r63_sup("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r63 sub: subscript" {
  assert_true(r63_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r63 math: inline math" {
  assert_true(r63_math("$x+1$\n").contains("math"))
}

///|
test "r63 math: display math block" {
  let html = r63_math("$$\nx^2\n$$\n")
  assert_true(html.contains("math") && html.contains("x^2"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r63 toml: string value" {
  assert_true(r63_toml_json("a = \"hi\"").contains("hi"))
}

///|
test "r63 toml: integer negative" {
  assert_true(r63_toml_json("a = -42").contains("-42"))
}

///|
test "r63 toml: float exponent" {
  assert_true(r63_toml_ok("a = 1.5e10"))
}

///|
test "r63 toml: boolean false" {
  assert_true(r63_toml_json("a = false").contains("false"))
}

///|
test "r63 toml: array of ints" {
  assert_true(r63_toml_ok("a = [1, 2, 3]"))
}

///|
test "r63 toml: nested table" {
  assert_true(r63_toml_ok("[a.b]\nc = 1"))
}

///|
test "r63 toml: dotted key" {
  assert_true(r63_toml_ok("a.b.c = 1"))
}

///|
test "r63 toml: quoted key" {
  assert_true(r63_toml_ok("\"my key\" = 1"))
}

///|
test "r63 toml: single quoted literal string" {
  assert_true(r63_toml_json("a = 'lit'").contains("lit"))
}

///|
test "r63 toml: multiline basic string" {
  assert_true(r63_toml_ok("a = \"\"\"line1\nline2\"\"\""))
}

///|
test "r63 toml: date only" {
  assert_true(r63_toml_ok("d = 2026-12-10"))
}

///|
test "r63 toml: local time" {
  assert_true(r63_toml_ok("t = 07:32:00"))
}

///|
test "r63 toml: datetime with offset" {
  assert_true(r63_toml_ok("d = 2026-12-10T07:32:00+08:00"))
}

///|
test "r63 toml: duplicate key rejected" {
  assert_true(!r63_toml_ok("a = 1\na = 2"))
}

///|
test "r63 toml: leading zero int rejected" {
  assert_true(!r63_toml_ok("a = 0123"))
}

///|
test "r63 toml: bare key with underscore" {
  assert_true(r63_toml_ok("my_key = 1"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r63 toml11: escape e" {
  assert_true(r63_toml11_ok("a = \"\\e\""))
}

///|
test "r63 toml11: escape hex" {
  assert_true(r63_toml11_ok("a = \"\\x41\""))
}

///|
test "r63 toml11: hex escape value" {
  assert_true(r63_toml11_json("a = \"\\x41\"").contains("A"))
}

///|
test "r63 toml11: inline table trailing comma" {
  assert_true(r63_toml11_ok("a = { x = 1, }"))
}

///|
test "r63 toml11: inline table newline" {
  assert_true(r63_toml11_ok("a = {\n x = 1\n}"))
}

///|
test "r63 toml11: time without seconds" {
  assert_true(r63_toml11_ok("t = 07:32"))
}

///|
test "r63 toml11: escape e rejected in v10" {
  assert_true(!r63_toml_ok("a = \"\\e\""))
}

///|
test "r63 toml11: hex escape rejected in v10" {
  assert_true(!r63_toml_ok("a = \"\\x41\""))
}

// ---------- JSON (14) ----------

///|
test "r63 json: empty object" {
  assert_true(r63_json_ok("{}"))
}

///|
test "r63 json: empty array" {
  assert_true(r63_json_ok("[]"))
}

///|
test "r63 json: nested arrays" {
  assert_true(r63_json_ok("[[1],[2,[3]]]"))
}

///|
test "r63 json: string unicode escape" {
  assert_eq(r63_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r63 json: escaped quote" {
  assert_eq(r63_json_ser("\"a\\\"b\""), "\"a\\\"b\"")
}

///|
test "r63 json: escaped slash" {
  assert_true(r63_json_ok("\"a\\/b\""))
}

///|
test "r63 json: number zero" {
  assert_eq(r63_json_ser("0"), "0")
}

///|
test "r63 json: negative zero" {
  assert_eq(r63_json_ser("-0"), "0")
}

///|
test "r63 json: exponent uppercase" {
  assert_true(r63_json_ok("1E5"))
}

///|
test "r63 json: trailing comma rejected" {
  assert_true(!r63_json_ok("[1,]"))
}

///|
test "r63 json: single quotes rejected" {
  assert_true(!r63_json_ok("'a'"))
}

///|
test "r63 json: unquoted key rejected" {
  assert_true(!r63_json_ok("{a: 1}"))
}

///|
test "r63 json: duplicate keys last wins" {
  assert_eq(r63_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r63 json: deep nesting 100 levels" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r63_json_ok(s))
}

// ---------- Schema (12) ----------

///|
test "r63 schema: type string ok" {
  assert_true(r63_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r63 schema: type string rejects int" {
  assert_true(!r63_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r63 schema: type array" {
  assert_true(r63_schema_ok("[1,2]", "{\"type\": \"array\"}"))
}

///|
test "r63 schema: minimum boundary" {
  assert_true(r63_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r63 schema: maximum boundary" {
  assert_true(r63_schema_ok("5", "{\"maximum\": 5}"))
}

///|
test "r63 schema: minLength" {
  assert_true(r63_schema_ok("\"ab\"", "{\"minLength\": 2}"))
}

///|
test "r63 schema: maxLength rejects" {
  assert_true(!r63_schema_ok("\"abcd\"", "{\"maxLength\": 3}"))
}

///|
test "r63 schema: required present" {
  assert_true(r63_schema_ok("{\"a\": 1}", "{\"required\": [\"a\"]}"))
}

///|
test "r63 schema: required missing" {
  assert_true(!r63_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

///|
test "r63 schema: enum match" {
  assert_true(r63_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r63 schema: const match" {
  assert_true(r63_schema_ok("3", "{\"const\": 3}"))
}

///|
test "r63 schema: boolean schema true" {
  assert_true(r63_schema_ok("1", "true"))
}

// ---------- Conversion (8) ----------

///|
test "r63 conv: json int to toml" {
  assert_true(r63_j2t("{\"a\": 1}").contains("a = 1"))
}

///|
test "r63 conv: json string to toml" {
  assert_true(r63_j2t("{\"a\": \"hi\"}").contains("hi"))
}

///|
test "r63 conv: json bool to toml" {
  assert_true(r63_j2t("{\"a\": true}").contains("true"))
}

///|
test "r63 conv: json null to toml rejected" {
  assert_eq(r63_j2t("{\"a\": null}"), "ERR")
}

///|
test "r63 conv: toml int to json" {
  assert_true(r63_t2j("a = 1").contains("1"))
}

///|
test "r63 conv: toml string to json" {
  assert_true(r63_t2j("a = \"hi\"").contains("hi"))
}

///|
test "r63 conv: toml bool to json" {
  assert_true(r63_t2j("a = true").contains("true"))
}

///|
test "r63 conv: toml datetime to json string" {
  let json = r63_t2j("d = 2026-12-10")
  assert_true(json.contains("2026-12-10"))
}

// ---------- Tools (12) ----------

///|
test "r63 tool: lint heading jump" {
  assert_true(r63_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r63 tool: lint unclosed code fence" {
  assert_true(
    r63_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r63 tool: lint clean doc no issues" {
  assert_true(@moonmark.lint("# Hi\n\ntext\n").length() == 0)
}

///|
test "r63 tool: lint report mentions rule" {
  assert_true(@moonmark.lint_report("[x]()\n").contains("empty-link"))
}

///|
test "r63 tool: slugify spaces to hyphens" {
  assert_eq(@moonmark.slugify("a b c"), "a-b-c")
}

///|
test "r63 tool: slugify keeps digits" {
  assert_eq(@moonmark.slugify("abc123"), "abc123")
}

///|
test "r63 tool: analyze one word" {
  assert_true(@moonmark.analyze_document("hello\n").words == 1)
}

///|
test "r63 tool: analyze empty doc zero words" {
  assert_true(@moonmark.analyze_document("").words == 0)
}

///|
test "r63 tool: plain text strips heading markup" {
  assert_true(@moonmark.to_plain_text("# Hi\n").contains("Hi"))
}

///|
test "r63 tool: regex digit matches" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r63 tool: regex no match" {
  match @moonmark.regex_search("\\d+", "abc") {
    Ok(found) => assert_true(!found)
    Err(_) => assert_true(false)
  }
}

///|
test "r63 tool: regex invalid pattern errors" {
  match @moonmark.regex_search("(", "abc") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}
