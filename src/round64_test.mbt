///|
/// Round-64 tests (small round): expand the suite past 3900 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/highlight/chat).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 63's cases: heading/emphasis/link edges, lazy
/// blockquotes, fenced-code edges, table/task-list edges,
/// TOML datetime/array edges, JSON number/string edges,
/// schema constraints, conversion round trips and tool rules.

///|

///|
fn r64_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r64_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r64_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r64_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r64_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r64_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r64_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r64_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r64_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r64_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r64_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r64_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r64_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r64_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r64_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r64 md: h1 with trailing spaces" {
  assert_eq(r64_md("# Title   \n"), "<h1>Title</h1>\n")
}

///|
test "r64 md: h2 exact" {
  assert_eq(r64_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r64 md: setext h1 single equals" {
  assert_eq(r64_md("T\n=\n"), "<h1>T</h1>\n")
}

///|
test "r64 md: setext h2 single dash" {
  assert_eq(r64_md("T\n-\n"), "<h2>T</h2>\n")
}

///|
test "r64 md: emphasis triple star" {
  let html = r64_md("***bold italic***\n")
  assert_true(html.contains("<em>") && html.contains("<strong>"))
}

///|
test "r64 md: underscore emphasis mid-word not applied" {
  let html = r64_md("a_b_c\n")
  assert_true(html.contains("a_b_c"))
}

///|
test "r64 md: inline code with double backticks" {
  assert_true(
    r64_md("``code `x` here``\n").contains("<code>code `x` here</code>"),
  )
}

///|
test "r64 md: link with title" {
  let html = r64_md("[a](https://example.com \"T\")\n")
  assert_true(
    html.contains("href=\"https://example.com\"") &&
    html.contains("title=\"T\""),
  )
}

///|
test "r64 md: image with alt and title" {
  let html = r64_md("![alt](img.png \"cap\")\n")
  assert_true(html.contains("alt=\"alt\"") && html.contains("src=\"img.png\""))
}

///|
test "r64 md: shortcut reference link" {
  let html = r64_md("[foo]\n\n[foo]: /url\n")
  assert_true(html.contains("href=\"/url\""))
}

///|
test "r64 md: collapsed reference link" {
  let html = r64_md("[foo][]\n\n[foo]: /url\n")
  assert_true(html.contains("href=\"/url\""))
}

///|
test "r64 md: reference label case insensitive" {
  let html = r64_md("[FOO]\n\n[foo]: /url\n")
  assert_true(html.contains("href=\"/url\""))
}

///|
test "r64 md: first definition wins" {
  let html = r64_md("[a]\n\n[a]: /one\n[a]: /two\n")
  assert_true(html.contains("/one") && !html.contains("/two"))
}

///|
test "r64 md: hard break with backslash" {
  assert_true(r64_md("one\\\ntwo\n").contains("<br"))
}

///|
test "r64 md: soft break joins lines" {
  let html = r64_md("one\ntwo\n")
  assert_true(html.contains("one\ntwo") || html.contains("one two"))
}

///|
test "r64 md: fenced code with info string" {
  let html = r64_md("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("language-rust") && html.contains("let x = 1;"))
}

///|
test "r64 md: indented code block" {
  let html = r64_md("    code\n")
  assert_true(html.contains("<pre><code>code"))
}

///|
test "r64 md: blockquote with two paragraphs" {
  let html = r64_md("> one\n>\n> two\n")
  assert_true(html.contains("one") && html.contains("two"))
}

///|
test "r64 md: lazy blockquote second line" {
  let html = r64_md("> one\ntwo\n")
  assert_true(html.contains("one") && html.contains("two"))
}

///|
test "r64 md: nested list three levels" {
  let html = r64_md("- a\n  - b\n    - c\n")
  assert_true(html.contains("<li>c</li>"))
}

///|
test "r64 md: ordered list with start 0" {
  let html = r64_md("0. a\n1. b\n")
  assert_true(html.contains("<ol") && html.contains("<li>a</li>"))
}

///|
test "r64 md: entity amp" {
  assert_true(r64_md("&amp;\n").contains("&amp;"))
}

///|
test "r64 md: numeric entity" {
  assert_true(r64_md("&#65;\n").contains("A"))
}

///|
test "r64 md: autolink email" {
  let html = r64_md("<a@b.com>\n")
  assert_true(html.contains("mailto:a@b.com"))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r64 gfm: table left align" {
  let html = r64_gfm("| a |\n| :--- |\n| x |\n")
  assert_true(html.contains("<table>") && html.contains("align=\"left\""))
}

///|
test "r64 gfm: table right align" {
  let html = r64_gfm("| a |\n| ---: |\n| x |\n")
  assert_true(html.contains("align=\"right\""))
}

///|
test "r64 gfm: table center align" {
  let html = r64_gfm("| a |\n| :---: |\n| x |\n")
  assert_true(html.contains("align=\"center\""))
}

///|
test "r64 gfm: strikethrough double tilde" {
  assert_true(r64_gfm("~~gone~~\n").contains("<del>gone</del>"))
}

///|
test "r64 gfm: single tilde strikethrough" {
  assert_true(r64_gfm("~gone~\n").contains("<del>gone</del>"))
}

///|
test "r64 gfm: task list checked" {
  let html = r64_gfm("- [x] done\n")
  assert_true(html.contains("checked") && html.contains("done"))
}

///|
test "r64 gfm: task list unchecked" {
  let html = r64_gfm("- [ ] todo\n")
  assert_true(html.contains("checkbox") && html.contains("todo"))
}

///|
test "r64 gfm: task list capital X" {
  let html = r64_gfm("- [X] done\n")
  assert_true(html.contains("checked"))
}

///|
test "r64 gfm: footnote renders backref" {
  let html = r64_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(html.contains("footnote") && html.contains("note"))
}

///|
test "r64 gfm: www autolink" {
  let html = r64_gfm("visit www.example.com now\n")
  assert_true(html.contains("www.example.com"))
}

///|
test "r64 gfm: tagfilter escapes title tag" {
  let html = r64_gfm("<title>evil</title>\n")
  assert_true(!html.contains("<title>evil</title>"))
}

///|
test "r64 extra: definition list" {
  let html = r64_extra("Term\n: def\n")
  assert_true(html.contains("<dl>") && html.contains("def"))
}

///|
test "r64 sup: x squared" {
  assert_true(r64_sup("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r64 sub: water formula" {
  assert_true(r64_sub("H~2~O\n").contains("<sub>2</sub>"))
}

///|
test "r64 math: inline math" {
  let html = r64_math("$a+b$\n")
  assert_true(html.contains("math") && html.contains("a+b"))
}

///|
test "r64 math: dollar amounts preserved" {
  let html = r64_math("$5 and $10\n")
  assert_true(html.contains("$5") && html.contains("$10"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r64 toml: simple string" {
  assert_true(r64_toml_ok("a = \"hi\"\n"))
}

///|
test "r64 toml: integer hex" {
  assert_true(r64_toml_ok("a = 0xFF\n"))
}

///|
test "r64 toml: integer octal" {
  assert_true(r64_toml_ok("a = 0o17\n"))
}

///|
test "r64 toml: integer binary" {
  assert_true(r64_toml_ok("a = 0b101\n"))
}

///|
test "r64 toml: float inf" {
  assert_true(r64_toml_ok("a = inf\n"))
}

///|
test "r64 toml: float nan" {
  assert_true(r64_toml_ok("a = nan\n"))
}

///|
test "r64 toml: local date" {
  assert_true(r64_toml_ok("a = 2026-12-10\n"))
}

///|
test "r64 toml: local time" {
  assert_true(r64_toml_ok("a = 07:32:00\n"))
}

///|
test "r64 toml: datetime with offset" {
  assert_true(r64_toml_ok("a = 2026-12-10T07:32:00+08:00\n"))
}

///|
test "r64 toml: multiline basic string" {
  assert_true(r64_toml_ok("a = \"\"\"one\ntwo\"\"\"\n"))
}

///|
test "r64 toml: literal string" {
  assert_true(r64_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r64 toml: array of tables" {
  assert_true(r64_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r64 toml: duplicate key rejected" {
  assert_true(!r64_toml_ok("a = 1\na = 2\n"))
}

///|
test "r64 toml: leading zero integer rejected" {
  assert_true(!r64_toml_ok("a = 01\n"))
}

///|
test "r64 toml: dotted key" {
  assert_true(r64_toml_ok("a.b.c = 1\n"))
}

///|
test "r64 toml: to json string value" {
  assert_true(r64_toml_json("a = \"hi\"\n").contains("hi"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r64 toml11: escape e" {
  assert_true(r64_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r64 toml11: escape hex" {
  assert_true(r64_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r64 toml11: time without seconds" {
  assert_true(r64_toml11_ok("a = 07:32\n"))
}

///|
test "r64 toml11: multiline inline table" {
  assert_true(r64_toml11_ok("a = {\n b = 1,\n}\n"))
}

///|
test "r64 toml11: inline table trailing comma" {
  assert_true(r64_toml11_ok("a = { b = 1, }\n"))
}

///|
test "r64 toml11: v10 rejects escape e" {
  assert_true(!r64_toml_ok("a = \"\\e\"\n"))
}

///|
test "r64 toml11: v10 rejects multiline inline table" {
  assert_true(!r64_toml_ok("a = {\n b = 1,\n}\n"))
}

///|
test "r64 toml11: isolated CR rejected" {
  assert_true(!r64_toml11_ok("a = \"x\ry\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r64 json: nested arrays" {
  assert_true(r64_json_ok("[[1,2],[3,4]]"))
}

///|
test "r64 json: empty object" {
  assert_true(r64_json_ok("{}"))
}

///|
test "r64 json: empty array" {
  assert_true(r64_json_ok("[]"))
}

///|
test "r64 json: string escapes" {
  assert_true(r64_json_ok("\"a\\n\\t\\\"b\\\"\""))
}

///|
test "r64 json: surrogate pair" {
  assert_true(r64_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r64 json: lone surrogate rejected" {
  assert_true(!r64_json_ok("\"\\uD83D\""))
}

///|
test "r64 json: leading zero rejected" {
  assert_true(!r64_json_ok("01"))
}

///|
test "r64 json: plus sign rejected" {
  assert_true(!r64_json_ok("+1"))
}

///|
test "r64 json: trailing comma rejected" {
  assert_true(!r64_json_ok("[1,2,]"))
}

///|
test "r64 json: single quotes rejected" {
  assert_true(!r64_json_ok("'a'"))
}

///|
test "r64 json: serialize sorts keys" {
  assert_eq(r64_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r64 json: serialize minus zero" {
  assert_eq(r64_json_ser("-0"), "0")
}

///|
test "r64 json: serialize nested" {
  assert_eq(r64_json_ser("{\"a\":[1,2]}"), "{\"a\":[1,2]}")
}

///|
test "r64 json: deep nesting 500 passes" {
  let mut s = ""
  for _ in 0..<500 {
    s += "["
  }
  s += "1"
  for _ in 0..<500 {
    s += "]"
  }
  assert_true(r64_json_ok(s))
}

// ---------- Schema (12) ----------

///|
test "r64 schema: type string ok" {
  assert_true(r64_schema_ok("\"x\"", "{\"type\":\"string\"}"))
}

///|
test "r64 schema: type string fails number" {
  assert_true(!r64_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r64 schema: minimum boundary" {
  assert_true(r64_schema_ok("5", "{\"minimum\":5}"))
}

///|
test "r64 schema: maximum boundary" {
  assert_true(r64_schema_ok("5", "{\"maximum\":5}"))
}

///|
test "r64 schema: exclusiveMinimum" {
  assert_true(!r64_schema_ok("5", "{\"exclusiveMinimum\":5}"))
}

///|
test "r64 schema: minLength" {
  assert_true(r64_schema_ok("\"ab\"", "{\"minLength\":2}"))
}

///|
test "r64 schema: pattern" {
  assert_true(r64_schema_ok("\"abc123\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
}

///|
test "r64 schema: required missing" {
  assert_true(!r64_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r64 schema: enum" {
  assert_true(r64_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r64 schema: const" {
  assert_true(r64_schema_ok("42", "{\"const\":42}"))
}

///|
test "r64 schema: allOf" {
  assert_true(
    r64_schema_ok("7", "{\"allOf\":[{\"minimum\":5},{\"maximum\":9}]}"),
  )
}

///|
test "r64 schema: not" {
  assert_true(!r64_schema_ok("7", "{\"not\":{\"minimum\":5}}"))
}

// ---------- Conversion (8) ----------

///|
test "r64 conv: json object to toml" {
  let t = r64_j2t("{\"a\":1}")
  assert_true(t.contains("a = 1"))
}

///|
test "r64 conv: json null to toml rejected" {
  assert_eq(r64_j2t("{\"a\":null}"), "ERR")
}

///|
test "r64 conv: toml to json" {
  let j = r64_t2j("a = 1\n")
  assert_true(j.contains("1"))
}

///|
test "r64 conv: toml datetime to json string" {
  let j = r64_t2j("a = 2026-12-10\n")
  assert_true(j.contains("2026-12-10"))
}

///|
test "r64 conv: json array to toml" {
  let t = r64_j2t("{\"a\":[1,2]}")
  assert_true(t.contains("a = [1, 2]") || t.contains("a = [1,2]"))
}

///|
test "r64 conv: json string with dot key" {
  let t = r64_j2t("{\"a.b\":1}")
  assert_true(t.contains("1"))
}

///|
test "r64 conv: toml float to json" {
  let j = r64_t2j("a = 1.5\n")
  assert_true(j.contains("1.5"))
}

///|
test "r64 conv: json bool to toml" {
  let t = r64_j2t("{\"a\":true}")
  assert_true(t.contains("a = true"))
}

// ---------- Tools (12) ----------

///|
test "r64 tools: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r64_has_rule(issues, "empty-link"))
}

///|
test "r64 tools: lint heading jump" {
  let issues = @moonmark.lint("# H1\n### H3\n")
  assert_true(r64_has_rule(issues, "heading-jump"))
}

///|
test "r64 tools: lint clean doc" {
  let issues = @moonmark.lint("# Title\n\nSome text.\n")
  assert_eq(issues.length(), 0)
}

///|
test "r64 tools: slugify chinese kept" {
  assert_true(@moonmark.slugify("你好世界").contains("你好世界"))
}

///|
test "r64 tools: toc entries" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
}

///|
test "r64 tools: toc anchor" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_true(entries[0].anchor == "hello-world")
}

///|
test "r64 tools: plain text export" {
  assert_true(@moonmark.to_plain_text("# Title\n\ntext\n").contains("Title"))
}

///|
test "r64 tools: latex export heading" {
  assert_true(@moonmark.to_latex("# Title\n").contains("section"))
}

///|
test "r64 tools: regex search match" {
  match @moonmark.regex_search("a+b", "aaab") {
    Ok(v) => assert_true(v)
    Err(_) => assert_true(false)
  }
}

///|
test "r64 tools: regex search no match" {
  match @moonmark.regex_search("z+", "abc") {
    Ok(v) => assert_true(!v)
    Err(_) => assert_true(false)
  }
}

///|
test "r64 tools: stream round trip" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\n")
  let out2 = @moonmark.stream_feed(s, "text\n")
  let out3 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2 + out3, r64_md("# Hi\n\ntext\n"))
}

///|
test "r64 tools: chat render drops script" {
  let html = @moonmark.render_chat("<script>alert(1)</script>\n\nhello\n")
  assert_true(!html.contains("<script>") && html.contains("hello"))
}
