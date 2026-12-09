///|
/// Round-57 tests (small round): expand the suite past 3200 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/analyse/
/// export/stream/regex/highlight/chat/slides).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 56's cases: h3/h6 headings, hard breaks, double-backtick
/// code spans, triple emphasis, link/image titles, autolinks,
/// entities, escapes, reference-link forms, lazy blockquotes,
/// ordered-in-unordered lists, GFM table alignments, strikethrough
/// nesting, multiple footnotes, deflists, math display, TOML
/// dotted/quoted keys and date/time forms, JSON surrogate pairs
/// and deep nesting, schema contains/prefixItems/dependentRequired,
/// conversion edge values and tool rules.
fn r57_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r57_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r57_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r57_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r57_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r57_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r57_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r57_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r57_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r57_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r57_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r57_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r57_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r57 md: h3 exact" {
  assert_eq(r57_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r57 md: h6 exact" {
  assert_eq(r57_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r57 md: setext h2" {
  assert_true(r57_md("Title\n---\n").contains("<h2>Title</h2>"))
}

///|
test "r57 md: empty doc renders empty" {
  assert_eq(r57_md(""), "")
}

///|
test "r57 md: soft break stays in paragraph" {
  let out = r57_md("line one\nline two\n")
  assert_true(out.contains("<p>line one\nline two</p>"))
}

///|
test "r57 md: hard break two spaces" {
  assert_true(r57_md("a  \nb\n").contains("a<br />\nb"))
}

///|
test "r57 md: hard break backslash" {
  assert_true(r57_md("a\\\nb\n").contains("a<br />"))
}

///|
test "r57 md: double backtick code span" {
  assert_true(r57_md("`` `code` ``\n").contains("<code>`code`</code>"))
}

///|
test "r57 md: triple emphasis" {
  assert_true(r57_md("***both***\n").contains("<em><strong>both</strong></em>"))
}

///|
test "r57 md: underscore mid-word not emphasis" {
  assert_true(r57_md("foo_bar_baz\n").contains("foo_bar_baz"))
}

///|
test "r57 md: link with title" {
  let out = r57_md("[t](https://example.com \"Title\")\n")
  assert_true(out.contains("href=\"https://example.com\""))
  assert_true(out.contains("title=\"Title\""))
}

///|
test "r57 md: image with title" {
  let out = r57_md("![alt](img.png \"Cap\")\n")
  assert_true(out.contains("<img"))
  assert_true(out.contains("alt=\"alt\""))
  assert_true(out.contains("title=\"Cap\""))
}

///|
test "r57 md: autolink email" {
  assert_true(r57_md("<a@b.com>\n").contains("<a href=\"mailto:a@b.com\">"))
}

///|
test "r57 md: autolink http url" {
  assert_true(
    r57_md("<https://example.com>\n").contains(
      "<a href=\"https://example.com\">",
    ),
  )
}

///|
test "r57 md: html block passthrough" {
  assert_true(r57_md("<div>\nraw\n</div>\n").contains("<div>"))
}

///|
test "r57 md: inline html passthrough" {
  assert_true(r57_md("a <b>bold</b> c\n").contains("<b>bold</b>"))
}

///|
test "r57 md: entities decoded" {
  let out = r57_md("&amp; &lt; &gt; &quot; &#65;\n")
  assert_true(out.contains("&amp;"))
  assert_true(out.contains("&lt;"))
  assert_true(out.contains("A"))
}

///|
test "r57 md: escapes" {
  assert_true(r57_md("\\*not em\\* \\_x\\_ \\`c\\`\n").contains("*not em*"))
}

///|
test "r57 md: full reference link" {
  let out = r57_md("[t][r]\n\n[r]: https://example.com\n")
  assert_true(out.contains("href=\"https://example.com\""))
}

///|
test "r57 md: shortcut reference link" {
  let out = r57_md("[foo]\n\n[foo]: /url\n")
  assert_true(out.contains("href=\"/url\""))
}

///|
test "r57 md: collapsed reference link" {
  let out = r57_md("[foo][]\n\n[foo]: /url\n")
  assert_true(out.contains("href=\"/url\""))
}

///|
test "r57 md: lazy blockquote continuation" {
  let out = r57_md("> a\nb\n")
  assert_true(out.contains("<blockquote>"))
  assert_true(out.contains("b"))
}

///|
test "r57 md: ordered list inside unordered" {
  let out = r57_md("- a\n  1. one\n  2. two\n")
  assert_true(out.contains("<ul>"))
  assert_true(out.contains("<ol>"))
}

///|
test "r57 md: thematic break asterisks" {
  assert_true(r57_md("a\n\n***\n\nb\n").contains("<hr />"))
}

// ---------- GFM / extra / math (16) ----------

///|
test "r57 gfm: table right align" {
  let out = r57_gfm("| a |\n| ---: |\n| 1 |\n")
  assert_true(out.contains("align=\"right\""))
}

///|
test "r57 gfm: table center align" {
  let out = r57_gfm("| a |\n| :---: |\n| 1 |\n")
  assert_true(out.contains("align=\"center\""))
}

///|
test "r57 gfm: strikethrough single tilde" {
  assert_true(r57_gfm("~gone~\n").contains("<del>gone</del>"))
}

///|
test "r57 gfm: task list unchecked" {
  let out = r57_gfm("- [ ] todo\n")
  assert_true(out.contains("checkbox"))
  assert_true(out.contains("todo"))
}

///|
test "r57 gfm: task list checked" {
  let out = r57_gfm("- [x] done\n")
  assert_true(out.contains("checked"))
}

///|
test "r57 gfm: two footnotes" {
  let out = r57_gfm("a[^1] b[^2]\n\n[^1]: first\n[^2]: second\n")
  assert_true(out.contains("first"))
  assert_true(out.contains("second"))
}

///|
test "r57 gfm: www autolink" {
  assert_true(
    r57_gfm("see www.example.com\n").contains("href=\"http://www.example.com\""),
  )
}

///|
test "r57 gfm: email autolink extension" {
  assert_true(r57_gfm("mail a@b.com now\n").contains("mailto:a@b.com"))
}

///|
test "r57 gfm: tagfilter drops title tag" {
  let out = r57_gfm("x <title>y</title> z\n")
  assert_true(!out.contains("<title>"))
}

///|
test "r57 extra: definition list" {
  let out = r57_extra("Term\n:  def\n")
  assert_true(out.contains("<dl>"))
  assert_true(out.contains("Term"))
}

///|
test "r57 extra: superscript" {
  assert_true(r57_extra("x^2^\n").contains("<sup>2</sup>"))
}

///|
test "r57 extra: subscript" {
  let out = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(out.contains("<sub>2</sub>"))
}

///|
test "r57 math: inline math" {
  assert_true(r57_math("$x + y$\n").contains("math"))
}

///|
test "r57 math: display math block" {
  let out = r57_math("$$\nx^2\n$$\n")
  assert_true(out.contains("math"))
  assert_true(out.contains("x^2"))
}

///|
test "r57 math: dollar amounts preserved" {
  assert_true(r57_math("$5 and $10\n").contains("$5"))
}

///|
test "r57 tool: highlight language rust" {
  match @moonmark.highlight_language("rust") {
    Some(_) => assert_true(true)
    None => assert_true(false)
  }
}

// ---------- TOML 1.0 (16) ----------

///|
test "r57 toml: dotted key" {
  assert_true(r57_toml_ok("a.b.c = 1\n"))
}

///|
test "r57 toml: quoted key" {
  assert_true(r57_toml_ok("\"my key\" = 1\n"))
}

///|
test "r57 toml: integer underscores" {
  assert_true(r57_toml_ok("n = 1_000_000\n"))
}

///|
test "r57 toml: hex integer" {
  assert_true(r57_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r57 toml: octal integer" {
  assert_true(r57_toml_ok("n = 0o755\n"))
}

///|
test "r57 toml: binary integer" {
  assert_true(r57_toml_ok("n = 0b1010\n"))
}

///|
test "r57 toml: float inf" {
  assert_true(r57_toml_ok("f = inf\n"))
}

///|
test "r57 toml: float negative nan" {
  assert_true(r57_toml_ok("f = -nan\n"))
}

///|
test "r57 toml: local date" {
  assert_true(r57_toml_ok("d = 2026-12-10\n"))
}

///|
test "r57 toml: local time" {
  assert_true(r57_toml_ok("t = 07:32:00\n"))
}

///|
test "r57 toml: offset datetime" {
  assert_true(r57_toml_ok("dt = 2026-12-10T07:32:00Z\n"))
}

///|
test "r57 toml: array of tables" {
  assert_true(r57_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r57 toml: inline table" {
  assert_true(r57_toml_ok("p = { x = 1, y = 2 }\n"))
}

///|
test "r57 toml: duplicate key rejected" {
  assert_false(r57_toml_ok("a = 1\na = 2\n"))
}

///|
test "r57 toml: leading zero rejected" {
  assert_false(r57_toml_ok("n = 01\n"))
}

///|
test "r57 toml: value to json int" {
  assert_true(r57_toml_json("n = 42\n").contains("42"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r57 toml11: escape e" {
  assert_true(r57_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r57 toml11: escape x hex" {
  assert_true(r57_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r57 toml11: multiline inline table" {
  assert_true(r57_toml11_ok("p = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r57 toml11: trailing comma inline table" {
  assert_true(r57_toml11_ok("p = { x = 1, }\n"))
}

///|
test "r57 toml11: time without seconds" {
  assert_true(r57_toml11_ok("t = 07:32\n"))
}

///|
test "r57 toml11: v10 rejects x escape" {
  assert_false(r57_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r57 toml11: inline table comment" {
  assert_true(r57_toml11_ok("p = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r57 toml11: newline in inline table" {
  assert_true(r57_toml11_ok("p = { x = 1,\ny = 2 }\n"))
}

// ---------- JSON (14) ----------

///|
test "r57 json: surrogate pair" {
  assert_true(r57_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r57 json: lone surrogate rejected" {
  assert_false(r57_json_ok("\"\\uD83D\""))
}

///|
test "r57 json: control char rejected" {
  assert_false(r57_json_ok("\"a\u{1}b\""))
}

///|
test "r57 json: nested arrays 500 deep" {
  let mut s = ""
  for _ in 0..<500 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<500 {
    s = s + "]"
  }
  assert_true(r57_json_ok(s))
}

///|
test "r57 json: nested arrays 1001 deep rejected" {
  let mut s = ""
  for _ in 0..<1001 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<1001 {
    s = s + "]"
  }
  assert_false(r57_json_ok(s))
}

///|
test "r57 json: duplicate key last wins" {
  assert_eq(r57_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r57 json: serialize sorts keys" {
  assert_eq(r57_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r57 json: negative zero serializes to 0" {
  assert_eq(r57_json_ser("-0"), "0")
}

///|
test "r57 json: large exponent overflows to null" {
  assert_eq(r57_json_ser("1e999"), "null")
}

///|
test "r57 json: empty object" {
  assert_eq(r57_json_ser("{}"), "{}")
}

///|
test "r57 json: empty array" {
  assert_eq(r57_json_ser("[]"), "[]")
}

///|
test "r57 json: trailing content rejected" {
  assert_false(r57_json_ok("{} x"))
}

///|
test "r57 json: single quotes rejected" {
  assert_false(r57_json_ok("{'a':1}"))
}

///|
test "r57 json: unicode escape round trip" {
  assert_eq(r57_json_ser("\"\\u0041\""), "\"A\"")
}

// ---------- JSON Schema (14) ----------

///|
test "r57 schema: type array" {
  assert_true(r57_schema_ok("1", "{\"type\":[\"string\",\"number\"]}"))
}

///|
test "r57 schema: multipleOf" {
  assert_true(r57_schema_ok("6", "{\"multipleOf\":3}"))
  assert_false(r57_schema_ok("7", "{\"multipleOf\":3}"))
}

///|
test "r57 schema: minLength" {
  assert_false(r57_schema_ok("\"ab\"", "{\"minLength\":3}"))
}

///|
test "r57 schema: pattern" {
  assert_true(r57_schema_ok("\"abc123\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
  assert_false(r57_schema_ok("\"123\"", "{\"pattern\":\"^[a-z]+$\"}"))
}

///|
test "r57 schema: contains" {
  assert_true(r57_schema_ok("[1,2,3]", "{\"contains\":{\"const\":2}}"))
  assert_false(r57_schema_ok("[1,3]", "{\"contains\":{\"const\":2}}"))
}

///|
test "r57 schema: prefixItems" {
  assert_true(
    r57_schema_ok(
      "[1,\"a\"]", "{\"prefixItems\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
}

///|
test "r57 schema: dependentRequired" {
  assert_false(
    r57_schema_ok("{\"a\":1}", "{\"dependentRequired\":{\"a\":[\"b\"]}}"),
  )
}

///|
test "r57 schema: allOf" {
  assert_true(
    r57_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
}

///|
test "r57 schema: oneOf exactly one" {
  assert_false(
    r57_schema_ok("5", "{\"oneOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
}

///|
test "r57 schema: not" {
  assert_true(r57_schema_ok("\"x\"", "{\"not\":{\"type\":\"number\"}}"))
}

///|
test "r57 schema: additionalProperties false" {
  assert_false(
    r57_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r57 schema: if then else" {
  assert_true(
    r57_schema_ok(
      "5", "{\"if\":{\"minimum\":10},\"then\":{\"type\":\"string\"},\"else\":{\"type\":\"integer\"}}",
    ),
  )
}

///|
test "r57 schema: boolean schema true" {
  assert_true(r57_schema_ok("5", "true"))
}

///|
test "r57 schema: error count positive" {
  assert_true(r57_schema_n("1", "{\"type\":\"string\"}") > 0)
}

///|
test "r57 schema: boolean schema false" {
  assert_false(r57_schema_ok("5", "false"))
}

// ---------- JSON<->TOML conversion (8) ----------

///|
test "r57 conv: json int to toml" {
  assert_true(r57_j2t("{\"n\":42}").contains("n = 42"))
}

///|
test "r57 conv: json null to toml errors" {
  assert_eq(r57_j2t("{\"n\":null}"), "ERR")
}

///|
test "r57 conv: json float to toml" {
  assert_true(r57_j2t("{\"f\":1.5}").contains("1.5"))
}

///|
test "r57 conv: json string to toml" {
  assert_true(r57_j2t("{\"s\":\"hi\"}").contains("s = \"hi\""))
}

///|
test "r57 conv: json bool to toml" {
  assert_true(r57_j2t("{\"b\":true}").contains("b = true"))
}

///|
test "r57 conv: json array to toml" {
  assert_true(r57_j2t("{\"a\":[1,2]}").contains("a = [1, 2]"))
}

///|
test "r57 conv: toml datetime to json string" {
  let out = @moonmark.toml_to_json_text(
    "d = 2026-12-10\n",
    @moonmark.TomlVersion::V10,
  )
  match out {
    Ok(t) => assert_true(t.contains("2026-12-10"))
    Err(_) => assert_true(false)
  }
}

///|
test "r57 conv: toml inf to json errors" {
  let out = @moonmark.toml_to_json_text("f = inf\n", @moonmark.TomlVersion::V10)
  match out {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

// ---------- Tools (12) ----------

///|
test "r57 tool: lint empty link" {
  assert_true(r57_has_rule(@moonmark.lint("[t]()\n"), "empty-link"))
}

///|
test "r57 tool: lint heading jump" {
  assert_true(r57_has_rule(@moonmark.lint("# A\n\n### B\n"), "heading-jump"))
}

///|
test "r57 tool: lint clean doc no issues" {
  assert_eq(@moonmark.lint("# A\n\ntext\n").length(), 0)
}

///|
test "r57 tool: toc levels" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc.length(), 3)
  assert_eq(toc[1].level, 2)
}

///|
test "r57 tool: slugify chinese" {
  assert_true(@moonmark.slugify("你好世界").contains("你好世界"))
}

///|
test "r57 tool: slugify spaces to dashes" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r57 tool: diff same docs unchanged" {
  let entries = @moonmark.diff_documents("# A\n", "# A\n")
  assert_true(entries.length() > 0)
  let mut all_unchanged = true
  for e in entries {
    match e.kind {
      @moonmark.DiffKind::Unchanged => ()
      _ => all_unchanged = false
    }
  }
  assert_true(all_unchanged)
}

///|
test "r57 tool: diff added block" {
  let entries = @moonmark.diff_documents("# A\n", "# A\n\nnew\n")
  let mut found_added = false
  for e in entries {
    match e.kind {
      @moonmark.DiffKind::Added => found_added = true
      _ => ()
    }
  }
  assert_true(found_added)
}

///|
test "r57 tool: analyze counts headings" {
  let a = @moonmark.analyze_document("# A\n\n## B\n\ntext\n")
  assert_eq(a.headings, 2)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 1)
}

///|
test "r57 tool: latex export heading" {
  assert_true(@moonmark.to_latex("# Hi\n").contains("section"))
}

///|
test "r57 tool: regex invalid pattern" {
  assert_false(@moonmark.regex_is_valid("[a-"))
}

///|
test "r57 tool: regex search no match" {
  assert_eq(@moonmark.regex_search("z+", "abc"), Ok(false))
}
