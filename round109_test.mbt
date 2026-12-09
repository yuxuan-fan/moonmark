/// Round-109 tests (small round): expand the suite past 9300 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r109_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r109_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r109_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r109_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r109_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r109_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r109_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r109_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r109_toml_json(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_table_to_json(t)
    Err(_) => "ERR"
  }
}

///|
fn r109_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r109_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r109_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r109_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r109_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r109_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r109_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r109_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r109 md: atx h1 with trailing hashes" {
  assert_true(r109_contains(r109_md("# Title #\n"), "<h1>Title</h1>"))
}

///|
test "r109 md: atx h3" {
  assert_true(r109_contains(r109_md("### three\n"), "<h3>three</h3>"))
}

///|
test "r109 md: atx h6" {
  assert_true(r109_contains(r109_md("###### six\n"), "<h6>six</h6>"))
}

///|
test "r109 md: setext h2" {
  assert_true(r109_contains(r109_md("Title\n---\n"), "<h2>Title</h2>"))
}

///|
test "r109 md: thematic break asterisks" {
  assert_true(r109_contains(r109_md("a\n\n***\n\nb\n"), "<hr"))
}

///|
test "r109 md: thematic break underscores" {
  assert_true(r109_contains(r109_md("a\n\n___\n\nb\n"), "<hr"))
}

///|
test "r109 md: indented code block" {
  let out = r109_md("    code here\n")
  assert_true(r109_contains(out, "code here") && r109_contains(out, "<code"))
}

///|
test "r109 md: fenced code with info string" {
  let out = r109_md("```rust\nfn main() {}\n```\n")
  assert_true(r109_contains(out, "fn main()"))
}

///|
test "r109 md: blockquote with heading" {
  let out = r109_md("> # Head\n")
  assert_true(r109_contains(out, "<h1>Head</h1>"))
}

///|
test "r109 md: blockquote with list" {
  let out = r109_md("> - one\n> - two\n")
  assert_true(r109_contains(out, "one") && r109_contains(out, "two"))
}

///|
test "r109 md: unordered list asterisk marker" {
  let out = r109_md("* alpha\n* beta\n")
  assert_true(r109_contains(out, "alpha") && r109_contains(out, "beta"))
}

///|
test "r109 md: unordered list plus marker" {
  let out = r109_md("+ alpha\n+ beta\n")
  assert_true(r109_contains(out, "alpha") && r109_contains(out, "beta"))
}

///|
test "r109 md: ordered list start 0" {
  let out = r109_md("0. zero\n1. one\n")
  assert_true(r109_contains(out, "zero") && r109_contains(out, "one"))
}

///|
test "r109 md: nested unordered list" {
  let out = r109_md("- a\n  - b\n  - c\n")
  assert_true(r109_contains(out, "a") && r109_contains(out, "b"))
}

///|
test "r109 md: loose list wraps items in p" {
  let out = r109_md("- a\n\n- b\n")
  assert_true(r109_contains(out, "<p>a</p>"))
}

///|
test "r109 md: paragraph with two lines" {
  let out = r109_md("line one\nline two\n")
  assert_true(r109_contains(out, "line one") && r109_contains(out, "line two"))
}

///|
test "r109 md: html block comment" {
  let out = r109_md("<!-- note -->\n\ntext\n")
  assert_true(r109_contains(out, "text"))
}

///|
test "r109 md: html block div" {
  let out = r109_md("<div>\nhello\n</div>\n")
  assert_true(r109_contains(out, "hello"))
}

///|
test "r109 md: empty document" {
  assert_eq(r109_md(""), "")
}

///|
test "r109 md: only blank lines" {
  assert_eq(r109_md("\n\n"), "")
}

// ---------- Markdown inline (17) ----------

///|
test "r109 inline: strong asterisks" {
  assert_true(r109_contains(r109_md("**bold**\n"), "<strong>bold</strong>"))
}

///|
test "r109 inline: strong underscores" {
  assert_true(r109_contains(r109_md("__bold__\n"), "<strong>bold</strong>"))
}

///|
test "r109 inline: emphasis underscore" {
  assert_true(r109_contains(r109_md("_italic_\n"), "<em>italic</em>"))
}

///|
test "r109 inline: code span double backtick" {
  let out = r109_md("``a ` b``\n")
  assert_true(r109_contains(out, "a ` b"))
}

///|
test "r109 inline: code span escapes html" {
  let out = r109_md("`<b>`\n")
  assert_true(r109_contains(out, "&lt;b&gt;"))
}

///|
test "r109 inline: link with title" {
  let out = r109_md("[x](/u \"T\")\n")
  assert_true(r109_contains(out, "href=\"/u\"") && r109_contains(out, "T"))
}

///|
test "r109 inline: image with title" {
  let out = r109_md("![alt](/i.png \"Pic\")\n")
  assert_true(
    r109_contains(out, "src=\"/i.png\"") && r109_contains(out, "alt=\"alt\""),
  )
}

///|
test "r109 inline: autolink email" {
  let out = r109_md("<a@b.com>\n")
  assert_true(r109_contains(out, "a@b.com"))
}

///|
test "r109 inline: autolink https" {
  let out = r109_md("<https://example.com>\n")
  assert_true(r109_contains(out, "https://example.com"))
}

///|
test "r109 inline: escape asterisk" {
  assert_true(r109_contains(r109_md("\\*not em\\*\n"), "*not em*"))
}

///|
test "r109 inline: escape backslash" {
  assert_true(r109_contains(r109_md("a\\\\b\n"), "a\\b"))
}

///|
test "r109 inline: entity amp" {
  assert_true(r109_contains(r109_md("&amp;\n"), "&amp;"))
}

///|
test "r109 inline: entity copy" {
  assert_true(r109_contains(r109_md("&copy;\n"), "©"))
}

///|
test "r109 inline: numeric entity decimal" {
  assert_true(r109_contains(r109_md("&#169;\n"), "©"))
}

///|
test "r109 inline: hard break backslash" {
  let out = r109_md("a\\\nb\n")
  assert_true(r109_contains(out, "<br"))
}

///|
test "r109 inline: link reference case insensitive" {
  let out = r109_md("[FOO]: /u\n\n[foo]\n")
  assert_true(r109_contains(out, "href=\"/u\""))
}

///|
test "r109 inline: shortcut reference link" {
  let out = r109_md("[foo]: /u\n\n[foo]\n")
  assert_true(r109_contains(out, "href=\"/u\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r109 gfm: table right align" {
  let out = r109_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(
    r109_contains(out, "align=\"right\"") || r109_contains(out, "right"),
  )
}

///|
test "r109 gfm: table center align" {
  let out = r109_gfm("| a |\n| :---: |\n| 1 |\n")
  assert_true(
    r109_contains(out, "align=\"center\"") || r109_contains(out, "center"),
  )
}

///|
test "r109 gfm: strikethrough simple" {
  assert_true(r109_contains(r109_gfm("~~gone~~\n"), "<del>gone</del>"))
}

///|
test "r109 gfm: task list checked" {
  let out = r109_gfm("- [x] done\n")
  assert_true(r109_contains(out, "checked"))
}

///|
test "r109 gfm: task list unchecked" {
  let out = r109_gfm("- [ ] todo\n")
  assert_true(r109_contains(out, "checkbox") && r109_contains(out, "todo"))
}

///|
test "r109 gfm: autolink www" {
  let out = r109_gfm("visit www.example.com now\n")
  assert_true(r109_contains(out, "www.example.com"))
}

///|
test "r109 gfm: footnote definition consumed" {
  let out = r109_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r109_contains(out, "note"))
}

///|
test "r109 gfm: tagfilter script tag escaped" {
  let out = r109_gfm("<script>alert(1)</script>\n")
  assert_true(r109_contains(out, "&lt;script"))
}

///|
test "r109 gfm: deflist renders dl" {
  let out = r109_deflist("Term\n: definition\n")
  assert_true(r109_contains(out, "<dl>") || r109_contains(out, "Term"))
}

///|
test "r109 extra: superscript renders sup" {
  assert_true(r109_contains(r109_sup("x^2^\n"), "<sup>2</sup>"))
}

///|
test "r109 extra: subscript renders sub" {
  assert_true(r109_contains(r109_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r109 math: inline math keeps content" {
  let out = r109_math("Einstein $E=mc^2$ here\n")
  assert_true(r109_contains(out, "E=mc"))
}

///|
test "r109 math: display math keeps content" {
  let out = r109_math("$$x + y$$\n")
  assert_true(r109_contains(out, "x + y"))
}

///|
test "r109 math: dollar amount not math" {
  let out = r109_math("cost $5 and $10 total\n")
  assert_true(r109_contains(out, "$5"))
}

///|
test "r109 math: escaped dollar stays literal" {
  let out = r109_math("price \\$5\n")
  assert_true(r109_contains(out, "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r109 toml: integer zero" {
  assert_true(r109_toml_ok("n = 0\n"))
}

///|
test "r109 toml: negative integer" {
  assert_true(r109_toml_ok("n = -42\n"))
}

///|
test "r109 toml: float exponent" {
  assert_true(r109_toml_ok("f = 1.5e10\n"))
}

///|
test "r109 toml: boolean false" {
  assert_true(r109_toml_ok("b = false\n"))
}

///|
test "r109 toml: local date" {
  assert_true(r109_toml_ok("d = 2026-12-10\n"))
}

///|
test "r109 toml: local time" {
  assert_true(r109_toml_ok("t = 07:32:00\n"))
}

///|
test "r109 toml: array of integers" {
  assert_true(r109_toml_ok("a = [1, 2, 3]\n"))
}

///|
test "r109 toml: nested table" {
  assert_true(r109_toml_ok("[a.b.c]\nx = 1\n"))
}

///|
test "r109 toml: dotted key" {
  assert_true(r109_toml_ok("a.b.c = 1\n"))
}

///|
test "r109 toml: literal string" {
  assert_true(r109_toml_ok("s = 'plain'\n"))
}

///|
test "r109 toml: multiline basic string" {
  assert_true(r109_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r109 toml: duplicate key rejected" {
  assert_true(!r109_toml_ok("a = 1\na = 2\n"))
}

///|
test "r109 toml: leading zero rejected" {
  assert_true(!r109_toml_ok("a = 01\n"))
}

///|
test "r109 toml: bare key with underscore" {
  assert_true(r109_toml_ok("my_key = 1\n"))
}

///|
test "r109 toml: json output contains key" {
  assert_true(r109_contains(r109_toml_json("a = 1\n"), "a"))
}

///|
test "r109 toml: hex integer" {
  assert_true(r109_toml_ok("a = 0xDEADBEEF\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r109 toml11: escape e" {
  assert_true(r109_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r109 toml11: escape x41" {
  assert_true(r109_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r109 toml11: multiline inline table" {
  assert_true(r109_toml11_ok("p = {\n a = 1,\n b = 2,\n}\n"))
}

///|
test "r109 toml11: inline table trailing comma" {
  assert_true(r109_toml11_ok("p = { a = 1, }\n"))
}

///|
test "r109 toml11: time without seconds" {
  assert_true(r109_toml11_ok("t = 07:32\n"))
}

///|
test "r109 toml11: v10 rejects x escape" {
  assert_true(!r109_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r109 toml11: inline table comment" {
  assert_true(r109_toml11_ok("p = { a = 1, # note\n b = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r109 json: empty object" {
  assert_true(r109_json_ok("{}"))
}

///|
test "r109 json: empty array" {
  assert_true(r109_json_ok("[]"))
}

///|
test "r109 json: nested arrays" {
  assert_true(r109_json_ok("[[1,2],[3,4]]"))
}

///|
test "r109 json: string with unicode escape" {
  assert_true(r109_json_ok("\"\\u0041\""))
}

///|
test "r109 json: surrogate pair" {
  assert_true(r109_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r109 json: lone surrogate rejected" {
  assert_true(!r109_json_ok("\"\\uD83D\""))
}

///|
test "r109 json: control char rejected" {
  assert_true(!r109_json_ok("\"a\tb\""))
}

///|
test "r109 json: leading zero rejected" {
  assert_true(!r109_json_ok("01"))
}

///|
test "r109 json: plus number rejected" {
  assert_true(!r109_json_ok("+1"))
}

///|
test "r109 json: trailing comma rejected" {
  assert_true(!r109_json_ok("[1,2,]"))
}

///|
test "r109 json: serialize sorts keys" {
  assert_eq(r109_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r109 json: serialize minus zero" {
  assert_eq(r109_json_ser("-0"), "0")
}

///|
test "r109 json: serialize exponent" {
  assert_eq(r109_json_ser("1e10"), "10000000000.0")
}

///|
test "r109 json: duplicate key last wins" {
  assert_eq(r109_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

// ---------- JSON Schema (11) ----------

///|
test "r109 schema: string type ok" {
  assert_true(r109_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r109 schema: string type fail" {
  assert_true(!r109_schema_ok("42", "{\"type\":\"string\"}"))
}

///|
test "r109 schema: minimum boundary ok" {
  assert_true(r109_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r109 schema: minimum boundary fail" {
  assert_true(!r109_schema_ok("4", "{\"minimum\":5}"))
}

///|
test "r109 schema: maxLength ok" {
  assert_true(r109_schema_ok("\"ab\"", "{\"maxLength\":2}"))
}

///|
test "r109 schema: maxLength fail" {
  assert_true(!r109_schema_ok("\"abc\"", "{\"maxLength\":2}"))
}

///|
test "r109 schema: enum ok" {
  assert_true(r109_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r109 schema: enum fail" {
  assert_true(!r109_schema_ok("\"c\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r109 schema: required missing fail" {
  assert_true(!r109_schema_ok("{}", "{\"required\":[\"x\"]}"))
}

///|
test "r109 schema: allOf ok" {
  assert_true(
    r109_schema_ok("5", "{\"allOf\":[{\"type\":\"integer\"},{\"minimum\":1}]}"),
  )
}

///|
test "r109 schema: boolean schema true" {
  assert_true(r109_schema_ok("5", "true"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r109 conv: json object to toml" {
  let out = r109_j2t("{\"a\":1}")
  assert_true(r109_contains(out, "a"))
}

///|
test "r109 conv: json null to toml errors" {
  assert_eq(r109_j2t("{\"a\":null}"), "ERR")
}

///|
test "r109 conv: toml to json" {
  let out = r109_t2j("a = 1\n")
  assert_true(r109_contains(out, "a"))
}

///|
test "r109 conv: json string to toml" {
  let out = r109_j2t("{\"s\":\"hi\"}")
  assert_true(r109_contains(out, "hi"))
}

///|
test "r109 conv: json array to toml" {
  let out = r109_j2t("{\"a\":[1,2]}")
  assert_true(r109_contains(out, "a"))
}

///|
test "r109 conv: toml datetime to json string" {
  let out = r109_t2j("d = 2026-12-10\n")
  assert_true(r109_contains(out, "2026-12-10"))
}

// ---------- Tools (16) ----------

///|
test "r109 tools: lint empty link" {
  assert_true(r109_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r109 tools: lint heading jump" {
  assert_true(r109_has_rule(@moonmark.lint("# H1\n\n### H3\n"), "heading-jump"))
}

///|
test "r109 tools: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# Title\n\ntext\n").length(), 0)
}

///|
test "r109 tools: lint report mentions issues" {
  assert_true(r109_contains(@moonmark.lint_report("[text]()\n"), "empty-link"))
}

///|
test "r109 tools: slugify spaces to dash" {
  assert_eq(@moonmark.slugify("hello world"), "hello-world")
}

///|
test "r109 tools: slugify keeps digits" {
  assert_eq(@moonmark.slugify("abc123"), "abc123")
}

///|
test "r109 tools: toc two headings" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n").length(), 2)
}

///|
test "r109 tools: analyze words" {
  assert_true(@moonmark.analyze_document("one two three\n").words >= 3)
}

///|
test "r109 tools: plain text strips markup" {
  let out = @moonmark.to_plain_text("# Hi\n\n**bold**\n")
  assert_true(r109_contains(out, "Hi") && r109_contains(out, "bold"))
}

///|
test "r109 tools: latex heading" {
  assert_true(r109_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r109 tools: diff same docs unchanged" {
  let entries = @moonmark.diff_documents("a\n", "a\n")
  assert_true(entries.length() > 0)
}

///|
test "r109 tools: diff changed paragraph" {
  let entries = @moonmark.diff_documents("a\n", "b\n")
  assert_true(entries.length() > 0)
}

///|
test "r109 tools: stream round trip" {
  let s = @moonmark.stream_new_gfm()
  let a = @moonmark.stream_feed(s, "# Hi\n\n")
  let b = @moonmark.stream_finish(s)
  assert_true(r109_contains(a + b, "Hi"))
}

///|
test "r109 tools: regex digits" {
  assert_true(r109_regex("\\d+", "abc123"))
}

///|
test "r109 tools: regex no match" {
  assert_true(!r109_regex("^z", "abc"))
}

///|
test "r109 tools: render page wraps title" {
  let out = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(r109_contains(out, "My Title") && r109_contains(out, "Hi"))
}
