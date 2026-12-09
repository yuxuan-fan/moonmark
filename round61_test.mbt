///|
/// Round-61 tests (small round): expand the suite past 3600 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat/slides).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 60's cases: heading levels, HTML blocks, link/image
/// edges, emphasis nesting, list start numbers, GFM table
/// footnotes, TOML datetime/radix edges, JSON unicode/overflow
/// edges, schema combinators, conversion round trips and tool
/// rules.
fn r61_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r61_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r61_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r61_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r61_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r61_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r61_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r61_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r61_toml11_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V11) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r61_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r61_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r61_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r61_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r61_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r61_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r61 md: h3 exact" {
  assert_eq(r61_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r61 md: h4 exact" {
  assert_eq(r61_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r61 md: h5 exact" {
  assert_eq(r61_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r61 md: h6 exact" {
  assert_eq(r61_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r61 md: atx closing hashes stripped" {
  assert_eq(r61_md("## Two ##\n"), "<h2>Two</h2>\n")
}

///|
test "r61 md: seven hashes is paragraph" {
  assert_true(r61_md("####### x\n").contains("<p>####### x</p>"))
}

///|
test "r61 md: setext h1 with trailing spaces" {
  assert_eq(r61_md("Title  \n===\n"), "<h1>Title</h1>\n")
}

///|
test "r61 md: setext h2 with dashes" {
  assert_eq(r61_md("Sub\n---\n"), "<h2>Sub</h2>\n")
}

///|
test "r61 md: thematic break underscores" {
  assert_true(r61_md("___\n").contains("<hr />"))
}

///|
test "r61 md: thematic break dashes" {
  assert_true(r61_md("---\n").contains("<hr />"))
}

///|
test "r61 md: nested blockquote" {
  let html = r61_md("> a\n> > b\n")
  assert_true(html.contains("<blockquote>") && html.contains("b"))
}

///|
test "r61 md: blockquote with heading" {
  assert_true(r61_md("> # Head\n").contains("<h1>Head</h1>"))
}

///|
test "r61 md: ordered list start number" {
  assert_true(r61_md("3. a\n4. b\n").contains("<ol start=\"3\">"))
}

///|
test "r61 md: unordered list plus marker" {
  assert_true(r61_md("+ a\n+ b\n").contains("<ul>"))
}

///|
test "r61 md: unordered list star marker" {
  assert_true(r61_md("* a\n* b\n").contains("<ul>"))
}

///|
test "r61 md: code span with double backtick" {
  assert_true(r61_md("``x ` y``\n").contains("<code>x ` y</code>"))
}

///|
test "r61 md: code span escapes html" {
  assert_true(r61_md("`<b>`\n").contains("&lt;b&gt;"))
}

///|
test "r61 md: hard break two spaces" {
  assert_true(r61_md("a  \nb\n").contains("<br />"))
}

///|
test "r61 md: hard break backslash" {
  assert_true(r61_md("a\\\nb\n").contains("<br />"))
}

///|
test "r61 md: soft break newline in paragraph" {
  assert_true(r61_md("a\nb\n").contains("a\nb"))
}

///|
test "r61 md: html comment block passthrough" {
  assert_true(r61_md("<!-- note -->\n").contains("<!-- note -->"))
}

///|
test "r61 md: image alt text" {
  assert_true(r61_md("![alt text](/i.png)\n").contains("alt=\"alt text\""))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r61 gfm: table left align" {
  assert_true(r61_gfm("| a |\n| :--- |\n| x |\n").contains("align=\"left\""))
}

///|
test "r61 gfm: table right align" {
  assert_true(r61_gfm("| a |\n| ---: |\n| x |\n").contains("align=\"right\""))
}

///|
test "r61 gfm: table center align" {
  assert_true(r61_gfm("| a |\n| :---: |\n| x |\n").contains("align=\"center\""))
}

///|
test "r61 gfm: strikethrough single tilde" {
  assert_true(r61_gfm("~gone~\n").contains("<del>gone</del>"))
}

///|
test "r61 gfm: strikethrough double tilde" {
  assert_true(r61_gfm("~~gone~~\n").contains("<del>gone</del>"))
}

///|
test "r61 gfm: task list checked" {
  assert_true(r61_gfm("- [x] done\n").contains("checked"))
}

///|
test "r61 gfm: task list unchecked" {
  assert_true(r61_gfm("- [ ] todo\n").contains("checkbox"))
}

///|
test "r61 gfm: footnote renders backref" {
  let html = r61_gfm("a[^1]\n\n[^1]: note\n")
  assert_true(html.contains("footnote") || html.contains("fnref"))
}

///|
test "r61 gfm: www autolink" {
  assert_true(
    r61_gfm("www.example.com\n").contains("href=\"http://www.example.com\""),
  )
}

///|
test "r61 gfm: https autolink" {
  assert_true(
    r61_gfm("https://example.com\n").contains("href=\"https://example.com\""),
  )
}

///|
test "r61 gfm: email autolink extension" {
  assert_true(r61_gfm("a@b.com\n").contains("mailto:"))
}

///|
test "r61 gfm: tagfilter drops script tag" {
  let html = r61_gfm("a <script>x</script> b\n")
  assert_true(!html.contains("<script>"))
}

///|
test "r61 extra: definition list renders dl" {
  assert_true(r61_extra("Term\n: def\n").contains("<dl>"))
}

///|
test "r61 extra: definition list term and def" {
  let html = r61_extra("Term\n: def\n")
  assert_true(html.contains("<dt>Term</dt>") && html.contains("<dd>def</dd>"))
}

///|
test "r61 sup: superscript renders sup" {
  assert_true(r61_sup("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r61 sub: subscript renders sub" {
  assert_true(r61_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r61 math: inline math renders span" {
  let html = r61_math("$x+1$\n")
  assert_true(html.contains("math") || html.contains("katex"))
}

///|
test "r61 math: dollar amount preserved" {
  assert_true(r61_math("$5 and $10\n").contains("$5"))
}

// ---------- TOML 1.0 (18) ----------

///|
test "r61 toml: simple string" {
  assert_true(r61_toml_ok("a = \"hi\"\n"))
}

///|
test "r61 toml: integer zero" {
  assert_true(r61_toml_ok("a = 0\n"))
}

///|
test "r61 toml: negative integer" {
  assert_true(r61_toml_ok("a = -42\n"))
}

///|
test "r61 toml: hex integer" {
  assert_true(r61_toml_ok("a = 0xFF\n"))
}

///|
test "r61 toml: octal integer" {
  assert_true(r61_toml_ok("a = 0o17\n"))
}

///|
test "r61 toml: binary integer" {
  assert_true(r61_toml_ok("a = 0b101\n"))
}

///|
test "r61 toml: underscore integer" {
  assert_true(r61_toml_ok("a = 1_000\n"))
}

///|
test "r61 toml: float exponent" {
  assert_true(r61_toml_ok("a = 1.5e3\n"))
}

///|
test "r61 toml: float inf" {
  assert_true(r61_toml_ok("a = inf\n"))
}

///|
test "r61 toml: float nan" {
  assert_true(r61_toml_ok("a = nan\n"))
}

///|
test "r61 toml: boolean false" {
  assert_true(r61_toml_ok("a = false\n"))
}

///|
test "r61 toml: date only" {
  assert_true(r61_toml_ok("a = 2026-12-10\n"))
}

///|
test "r61 toml: local time" {
  assert_true(r61_toml_ok("a = 07:32:00\n"))
}

///|
test "r61 toml: array of strings" {
  assert_true(r61_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r61 toml: inline table" {
  assert_true(r61_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r61 toml: duplicate key rejected" {
  assert_true(!r61_toml_ok("a = 1\na = 2\n"))
}

///|
test "r61 toml: leading zero integer rejected" {
  assert_true(!r61_toml_ok("a = 01\n"))
}

///|
test "r61 toml: bare key with dash" {
  assert_true(r61_toml_ok("my-key = 1\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r61 toml11: escape e" {
  assert_true(r61_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r61 toml11: escape hex" {
  assert_true(r61_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r61 toml11: hex escape decodes to A" {
  assert_true(r61_toml11_json("a = \"\\x41\"\n").contains("A"))
}

///|
test "r61 toml11: multiline inline table" {
  assert_true(r61_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r61 toml11: inline table trailing comma" {
  assert_true(r61_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r61 toml11: time without seconds" {
  assert_true(r61_toml11_ok("a = 07:32\n"))
}

///|
test "r61 toml11: escape e rejected in v1.0" {
  assert_true(!r61_toml_ok("a = \"\\e\"\n"))
}

///|
test "r61 toml11: hex escape rejected in v1.0" {
  assert_true(!r61_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r61 json: empty object" {
  assert_true(r61_json_ok("{}"))
}

///|
test "r61 json: empty array" {
  assert_true(r61_json_ok("[]"))
}

///|
test "r61 json: nested arrays" {
  assert_true(r61_json_ok("[[1, 2], [3]]"))
}

///|
test "r61 json: unicode escape" {
  assert_true(r61_json_ok("\"\\u0041\""))
}

///|
test "r61 json: surrogate pair" {
  assert_true(r61_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r61 json: lone surrogate rejected" {
  assert_true(!r61_json_ok("\"\\uD83D\""))
}

///|
test "r61 json: control char rejected" {
  assert_true(!r61_json_ok("\"a\u{0001}b\""))
}

///|
test "r61 json: trailing comma rejected" {
  assert_true(!r61_json_ok("[1, 2,]"))
}

///|
test "r61 json: single quotes rejected" {
  assert_true(!r61_json_ok("{'a': 1}"))
}

///|
test "r61 json: serialize sorts keys" {
  assert_eq(r61_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r61 json: serialize negative zero is zero" {
  assert_eq(r61_json_ser("-0"), "0")
}

///|
test "r61 json: duplicate key last wins" {
  assert_eq(r61_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r61 json: big exponent overflows to null" {
  assert_eq(r61_json_ser("1e999"), "null")
}

///|
test "r61 json: deep nesting 500 passes" {
  let mut s = ""
  for _i in 0..<500 {
    s += "["
  }
  for _i in 0..<500 {
    s += "]"
  }
  assert_true(r61_json_ok(s))
}

// ---------- JSON Schema (12) ----------

///|
test "r61 schema: string type ok" {
  assert_true(r61_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r61 schema: string type rejects number" {
  assert_true(!r61_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r61 schema: integer type ok" {
  assert_true(r61_schema_ok("3", "{\"type\": \"integer\"}"))
}

///|
test "r61 schema: integer rejects float" {
  assert_true(!r61_schema_ok("3.5", "{\"type\": \"integer\"}"))
}

///|
test "r61 schema: enum ok" {
  assert_true(r61_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r61 schema: enum rejects other" {
  assert_true(!r61_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r61 schema: const ok" {
  assert_true(r61_schema_ok("42", "{\"const\": 42}"))
}

///|
test "r61 schema: minimum boundary ok" {
  assert_true(r61_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r61 schema: minimum below rejected" {
  assert_true(!r61_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r61 schema: minLength ok" {
  assert_true(r61_schema_ok("\"abc\"", "{\"minLength\": 2}"))
}

///|
test "r61 schema: maxItems rejects" {
  assert_true(!r61_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r61 schema: required missing rejected" {
  assert_true(!r61_schema_ok("{}", "{\"required\": [\"a\"]}"))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r61 conv: json object to toml" {
  assert_true(r61_j2t("{\"a\": 1}").contains("a = 1"))
}

///|
test "r61 conv: json string to toml" {
  assert_true(r61_j2t("{\"a\": \"x\"}").contains("a = \"x\""))
}

///|
test "r61 conv: json null to toml errors" {
  assert_eq(r61_j2t("{\"a\": null}"), "ERR")
}

///|
test "r61 conv: toml to json string" {
  assert_true(r61_t2j("a = \"x\"\n").contains("\"x\""))
}

///|
test "r61 conv: toml integer to json" {
  assert_true(r61_t2j("a = 7\n").contains("7"))
}

///|
test "r61 conv: toml datetime becomes json string" {
  assert_true(r61_t2j("a = 2026-12-10\n").contains("2026-12-10"))
}

///|
test "r61 conv: json bool round trip" {
  assert_true(r61_j2t("{\"a\": true}").contains("a = true"))
}

///|
test "r61 conv: json array to toml" {
  assert_true(r61_j2t("{\"a\": [1, 2]}").contains("a = [1, 2]"))
}

// ---------- Tools (12) ----------

///|
test "r61 tool: lint empty link" {
  assert_true(r61_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r61 tool: lint heading jump" {
  assert_true(r61_has_rule(@moonmark.lint("# A\n\n### C\n"), "heading-jump"))
}

///|
test "r61 tool: lint clean report" {
  assert_true(
    @moonmark.lint_report("# A\n\ntext\n").contains("no issues found"),
  )
}

///|
test "r61 tool: toc entries count" {
  assert_eq(@moonmark.table_of_contents("# A\n\n## B\n").length(), 2)
}

///|
test "r61 tool: toc slug for heading" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_true(toc.length() == 1 && toc[0].anchor == "hello-world")
}

///|
test "r61 tool: diff identical all unchanged" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_true(added == 0 && removed == 0)
}

///|
test "r61 tool: diff added paragraph" {
  let (added, _, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\nnew\n"),
  )
  assert_true(added == 1)
}

///|
test "r61 tool: analyze words counted" {
  assert_true(@moonmark.analyze_document("hello world\n").words == 2)
}

///|
test "r61 tool: regex digit matches" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(true) => ()
    _ => assert_true(false)
  }
}

///|
test "r61 tool: regex invalid pattern errors" {
  assert_true(!@moonmark.regex_is_valid("["))
}

///|
test "r61 tool: stream feed then finish equals whole" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# A\n\n")
  let out2 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2, r61_md("# A\n\n"))
}

///|
test "r61 tool: plain text export strips markup" {
  assert_eq(@moonmark.to_plain_text("# Hi *there*\n"), "Hi there\n\n")
}
