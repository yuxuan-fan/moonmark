/// Round-110 tests (small round): expand the suite past 9400 by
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
fn r110_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r110_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r110_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r110_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r110_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r110_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r110_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r110_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r110_toml_json(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_table_to_json(t)
    Err(_) => "ERR"
  }
}

///|
fn r110_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r110_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r110_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r110_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r110_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r110_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r110_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r110_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r110 md: atx h2" {
  assert_true(r110_contains(r110_md("## Second\n"), "<h2>Second</h2>"))
}

///|
test "r110 md: atx h4" {
  assert_true(r110_contains(r110_md("#### four\n"), "<h4>four</h4>"))
}

///|
test "r110 md: atx h5" {
  assert_true(r110_contains(r110_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r110 md: setext h1 equals" {
  assert_true(r110_contains(r110_md("Title\n=====\n"), "<h1>Title</h1>"))
}

///|
test "r110 md: thematic break hyphens" {
  assert_true(r110_contains(r110_md("a\n\n---\n\nb\n"), "<hr"))
}

///|
test "r110 md: fenced code tilde" {
  let out = r110_md("~~~python\nx = 1\n~~~\n")
  assert_true(r110_contains(out, "x = 1"))
}

///|
test "r110 md: fenced code empty" {
  let out = r110_md("```\n```\n")
  assert_true(r110_contains(out, "<code"))
}

///|
test "r110 md: blockquote nested" {
  let out = r110_md("> outer\n> > inner\n")
  assert_true(r110_contains(out, "outer") && r110_contains(out, "inner"))
}

///|
test "r110 md: blockquote lazy continuation" {
  let out = r110_md("> line one\nline two\n")
  assert_true(r110_contains(out, "line one"))
}

///|
test "r110 md: ordered list start 3" {
  let out = r110_md("3. three\n4. four\n")
  assert_true(r110_contains(out, "three") && r110_contains(out, "four"))
}

///|
test "r110 md: ordered list parenthesis marker" {
  let out = r110_md("1) one\n2) two\n")
  assert_true(r110_contains(out, "one") && r110_contains(out, "two"))
}

///|
test "r110 md: nested ordered list" {
  let out = r110_md("1. a\n   1. b\n   2. c\n")
  assert_true(r110_contains(out, "a") && r110_contains(out, "b"))
}

///|
test "r110 md: list with code block" {
  let out = r110_md("- item\n\n      code\n")
  assert_true(r110_contains(out, "item") && r110_contains(out, "code"))
}

///|
test "r110 md: two paragraphs" {
  let out = r110_md("first\n\nsecond\n")
  assert_true(r110_contains(out, "first") && r110_contains(out, "second"))
}

///|
test "r110 md: paragraph with inline code" {
  let out = r110_md("use `code` here\n")
  assert_true(r110_contains(out, "<code>code</code>"))
}

///|
test "r110 md: html block script" {
  let out = r110_md("<script>\nvar x = 1;\n</script>\n")
  assert_true(r110_contains(out, "var x"))
}

///|
test "r110 md: html block table" {
  let out = r110_md("<table>\n<tr><td>cell</td></tr>\n</table>\n")
  assert_true(r110_contains(out, "cell"))
}

///|
test "r110 md: heading with inline emphasis" {
  let out = r110_md("# *Em* Title\n")
  assert_true(r110_contains(out, "<em>Em</em>"))
}

///|
test "r110 md: heading with code span" {
  let out = r110_md("# `code` title\n")
  assert_true(r110_contains(out, "<code>code</code>"))
}

///|
test "r110 md: single line no trailing newline" {
  assert_true(r110_contains(r110_md("hello"), "hello"))
}

// ---------- Markdown inline (17) ----------

///|
test "r110 inline: emphasis asterisks" {
  assert_true(r110_contains(r110_md("*italic*\n"), "<em>italic</em>"))
}

///|
test "r110 inline: triple emphasis" {
  assert_true(r110_contains(r110_md("***both***\n"), "both"))
}

///|
test "r110 inline: intra-word underscore not emphasis" {
  let out = r110_md("a_b_c\n")
  assert_true(!r110_contains(out, "<em>"))
}

///|
test "r110 inline: code span single backtick" {
  let out = r110_md("`x`\n")
  assert_true(r110_contains(out, "<code>x</code>"))
}

///|
test "r110 inline: code span with spaces" {
  let out = r110_md("` a b `\n")
  assert_true(r110_contains(out, "a b"))
}

///|
test "r110 inline: link empty text" {
  let out = r110_md("[]( /u )\n")
  assert_true(r110_contains(out, "/u") || r110_contains(out, "href"))
}

///|
test "r110 inline: image no alt" {
  let out = r110_md("![](/i.png)\n")
  assert_true(r110_contains(out, "src=\"/i.png\""))
}

///|
test "r110 inline: autolink ftp" {
  let out = r110_md("<ftp://example.com>\n")
  assert_true(r110_contains(out, "ftp://example.com"))
}

///|
test "r110 inline: escape underscore" {
  assert_true(r110_contains(r110_md("a\\_b\n"), "a_b"))
}

///|
test "r110 inline: escape hash" {
  assert_true(r110_contains(r110_md("\\# not heading\n"), "# not heading"))
}

///|
test "r110 inline: entity lt" {
  assert_true(r110_contains(r110_md("&lt;\n"), "&lt;"))
}

///|
test "r110 inline: entity gt" {
  assert_true(r110_contains(r110_md("&gt;\n"), "&gt;"))
}

///|
test "r110 inline: numeric entity hex" {
  assert_true(r110_contains(r110_md("&#xA9;\n"), "©"))
}

///|
test "r110 inline: soft break newline" {
  let out = r110_md("a\nb\n")
  assert_true(r110_contains(out, "a") && r110_contains(out, "b"))
}

///|
test "r110 inline: collapsed reference link" {
  let out = r110_md("[foo]: /u\n\n[foo][]\n")
  assert_true(r110_contains(out, "href=\"/u\""))
}

///|
test "r110 inline: full reference link" {
  let out = r110_md("[foo]: /u\n\n[bar][foo]\n")
  assert_true(r110_contains(out, "href=\"/u\""))
}

///|
test "r110 inline: link reference with title" {
  let out = r110_md("[foo]: /u \"Title\"\n\n[foo]\n")
  assert_true(r110_contains(out, "href=\"/u\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r110 gfm: table left align" {
  let out = r110_gfm("| a |\n| :--- |\n| 1 |\n")
  assert_true(
    r110_contains(out, "align=\"left\"") || r110_contains(out, "left"),
  )
}

///|
test "r110 gfm: table no header body" {
  let out = r110_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(r110_contains(out, "1") && r110_contains(out, "2"))
}

///|
test "r110 gfm: strikethrough with emphasis" {
  let out = r110_gfm("~~*gone*~~\n")
  assert_true(r110_contains(out, "<del>") && r110_contains(out, "gone"))
}

///|
test "r110 gfm: task list uppercase X" {
  let out = r110_gfm("- [X] done\n")
  assert_true(r110_contains(out, "checked"))
}

///|
test "r110 gfm: task list in ordered list" {
  let out = r110_gfm("1. [ ] first\n")
  assert_true(r110_contains(out, "checkbox") && r110_contains(out, "first"))
}

///|
test "r110 gfm: autolink email extension" {
  let out = r110_gfm("mail me@example.com please\n")
  assert_true(r110_contains(out, "me@example.com"))
}

///|
test "r110 gfm: footnote reused" {
  let out = r110_gfm("a[^f] b[^f]\n\n[^f]: note\n")
  assert_true(r110_contains(out, "note"))
}

///|
test "r110 gfm: tagfilter style tag escaped" {
  let out = r110_gfm("<style>.x{}</style>\n")
  assert_true(r110_contains(out, "&lt;style"))
}

///|
test "r110 gfm: deflist multi definition" {
  let out = r110_deflist("Term\n: def one\n: def two\n")
  assert_true(r110_contains(out, "Term"))
}

///|
test "r110 extra: superscript with text" {
  assert_true(r110_contains(r110_sup("E = mc^2^\n"), "<sup>2</sup>"))
}

///|
test "r110 extra: subscript water" {
  assert_true(r110_contains(r110_sub("H~2~O is water\n"), "<sub>2</sub>"))
}

///|
test "r110 math: inline math greek" {
  let out = r110_math("$\\alpha + \\beta$\n")
  assert_true(r110_contains(out, "alpha"))
}

///|
test "r110 math: display math fraction" {
  let out = r110_math("$$\\frac{1}{2}$$\n")
  assert_true(r110_contains(out, "frac"))
}

///|
test "r110 math: empty dollars not math" {
  let out = r110_math("$$ $$\n")
  assert_true(!r110_contains(out, "math-display"))
}

///|
test "r110 math: dollar at line end" {
  let out = r110_math("price is $5\n")
  assert_true(r110_contains(out, "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r110 toml: integer plus sign" {
  assert_true(r110_toml_ok("n = +99\n"))
}

///|
test "r110 toml: float negative" {
  assert_true(r110_toml_ok("f = -3.14\n"))
}

///|
test "r110 toml: float inf" {
  assert_true(r110_toml_ok("f = inf\n"))
}

///|
test "r110 toml: float nan" {
  assert_true(r110_toml_ok("f = nan\n"))
}

///|
test "r110 toml: datetime offset" {
  assert_true(r110_toml_ok("d = 2026-12-10T07:32:00Z\n"))
}

///|
test "r110 toml: local datetime" {
  assert_true(r110_toml_ok("d = 2026-12-10T07:32:00\n"))
}

///|
test "r110 toml: array of tables" {
  assert_true(r110_toml_ok("[[products]]\nname = \"a\"\n"))
}

///|
test "r110 toml: inline table" {
  assert_true(r110_toml_ok("p = { x = 1, y = 2 }\n"))
}

///|
test "r110 toml: quoted key" {
  assert_true(r110_toml_ok("\"my key\" = 1\n"))
}

///|
test "r110 toml: octal integer" {
  assert_true(r110_toml_ok("a = 0o755\n"))
}

///|
test "r110 toml: binary integer" {
  assert_true(r110_toml_ok("a = 0b1010\n"))
}

///|
test "r110 toml: underscore integer" {
  assert_true(r110_toml_ok("a = 1_000_000\n"))
}

///|
test "r110 toml: multiline literal string" {
  assert_true(r110_toml_ok("s = '''line1\nline2'''\n"))
}

///|
test "r110 toml: duplicate table rejected" {
  assert_true(!r110_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r110 toml: mixed array accepted lenient" {
  // Actual behaviour (also pinned in round 44): the parser currently
  // accepts mixed-type arrays instead of rejecting them.
  assert_true(r110_toml_ok("a = [1, \"two\"]\n"))
}

///|
test "r110 toml: json output has value" {
  assert_true(r110_contains(r110_toml_json("a = \"hi\"\n"), "hi"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r110 toml11: escape x lowercase" {
  assert_true(r110_toml11_ok("s = \"\\x7a\"\n"))
}

///|
test "r110 toml11: escape e in middle" {
  assert_true(r110_toml11_ok("s = \"a\\eb\\ec\"\n"))
}

///|
test "r110 toml11: seconds optional with offset rejected" {
  // Actual behaviour (also pinned in round 98): a no-seconds time
  // with an offset is rejected by the TOML 1.1 parser.
  assert_true(!r110_toml11_ok("t = 07:32+08:00\n"))
}

///|
test "r110 toml11: multiline inline table comment" {
  assert_true(r110_toml11_ok("p = {\n a = 1, # c\n}\n"))
}

///|
test "r110 toml11: v10 rejects e escape" {
  assert_true(!r110_toml_ok("s = \"\\e\"\n"))
}

///|
test "r110 toml11: newline in inline table" {
  assert_true(r110_toml11_ok("p = { a = 1,\n b = 2 }\n"))
}

///|
test "r110 toml11: trailing comma multiline" {
  assert_true(r110_toml11_ok("p = {\n a = 1,\n}\n"))
}

// ---------- JSON (14) ----------

///|
test "r110 json: top level string" {
  assert_true(r110_json_ok("\"hello\""))
}

///|
test "r110 json: top level number" {
  assert_true(r110_json_ok("42"))
}

///|
test "r110 json: top level true" {
  assert_true(r110_json_ok("true"))
}

///|
test "r110 json: top level null" {
  assert_true(r110_json_ok("null"))
}

///|
test "r110 json: deep nesting 100" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r110_json_ok(s))
}

///|
test "r110 json: escape slash" {
  assert_true(r110_json_ok("\"a\\/b\""))
}

///|
test "r110 json: escape quote" {
  assert_true(r110_json_ok("\"a\\\"b\""))
}

///|
test "r110 json: single quote rejected" {
  assert_true(!r110_json_ok("'single'"))
}

///|
test "r110 json: nan rejected" {
  assert_true(!r110_json_ok("NaN"))
}

///|
test "r110 json: infinity rejected" {
  assert_true(!r110_json_ok("Infinity"))
}

///|
test "r110 json: serialize nested" {
  assert_eq(r110_json_ser("{\"a\":{\"b\":[1,2]}}"), "{\"a\":{\"b\":[1,2]}}")
}

///|
test "r110 json: serialize string escape" {
  assert_eq(r110_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r110 json: serialize empty string key" {
  assert_eq(r110_json_ser("{\"\":1}"), "{\"\":1}")
}

///|
test "r110 json: serialize bool false" {
  assert_eq(r110_json_ser("false"), "false")
}

// ---------- JSON Schema (11) ----------

///|
test "r110 schema: integer type ok" {
  assert_true(r110_schema_ok("7", "{\"type\":\"integer\"}"))
}

///|
test "r110 schema: integer type fail float" {
  assert_true(!r110_schema_ok("7.5", "{\"type\":\"integer\"}"))
}

///|
test "r110 schema: maximum boundary ok" {
  assert_true(r110_schema_ok("10", "{\"maximum\":10}"))
}

///|
test "r110 schema: maximum boundary fail" {
  assert_true(!r110_schema_ok("11", "{\"maximum\":10}"))
}

///|
test "r110 schema: minLength ok" {
  assert_true(r110_schema_ok("\"abc\"", "{\"minLength\":2}"))
}

///|
test "r110 schema: minLength fail" {
  assert_true(!r110_schema_ok("\"a\"", "{\"minLength\":2}"))
}

///|
test "r110 schema: const ok" {
  assert_true(r110_schema_ok("\"x\"", "{\"const\":\"x\"}"))
}

///|
test "r110 schema: const fail" {
  assert_true(!r110_schema_ok("\"y\"", "{\"const\":\"x\"}"))
}

///|
test "r110 schema: anyOf ok" {
  assert_true(
    r110_schema_ok(
      "5", "{\"anyOf\":[{\"type\":\"string\"},{\"type\":\"integer\"}]}",
    ),
  )
}

///|
test "r110 schema: not ok" {
  assert_true(r110_schema_ok("5", "{\"not\":{\"type\":\"string\"}}"))
}

///|
test "r110 schema: boolean schema false" {
  assert_true(!r110_schema_ok("5", "false"))
}

// ---------- JSON<->TOML conversion (6) ----------

///|
test "r110 conv: json bool to toml" {
  let out = r110_j2t("{\"b\":true}")
  assert_true(r110_contains(out, "true"))
}

///|
test "r110 conv: json float to toml" {
  let out = r110_j2t("{\"f\":1.5}")
  assert_true(r110_contains(out, "1.5"))
}

///|
test "r110 conv: toml bool to json" {
  let out = r110_t2j("b = true\n")
  assert_true(r110_contains(out, "true"))
}

///|
test "r110 conv: toml array to json" {
  let out = r110_t2j("a = [1, 2]\n")
  assert_true(r110_contains(out, "1"))
}

///|
test "r110 conv: json nested to toml" {
  let out = r110_j2t("{\"a\":{\"b\":1}}")
  assert_true(r110_contains(out, "b"))
}

///|
test "r110 conv: toml string with spaces" {
  let out = r110_t2j("s = \"hello world\"\n")
  assert_true(r110_contains(out, "hello world"))
}

// ---------- Tools (16) ----------

///|
test "r110 tools: lint undefined ref" {
  assert_true(r110_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r110 tools: lint unclosed fence" {
  assert_true(
    r110_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r110 tools: lint malformed link" {
  assert_true(r110_has_rule(@moonmark.lint("[x](\n"), "malformed-link"))
}

///|
test "r110 tools: lint table columns" {
  // table-columns only fires for a true table: separator row column
  // count must match the header; here the body row has 3 cells.
  let doc = "| a | b |\n| --- | --- |\n| 1 | 2 | 3 |\n"
  assert_true(r110_has_rule(@moonmark.lint(doc), "table-columns"))
}

///|
test "r110 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r110 tools: slugify punctuation" {
  assert_eq(@moonmark.slugify("a, b!"), "a-b")
}

///|
test "r110 tools: toc single heading" {
  assert_eq(@moonmark.table_of_contents("# Only\n").length(), 1)
}

///|
test "r110 tools: analyze headings" {
  let doc = "# A\n\n## B\n\ntext\n"
  assert_true(@moonmark.analyze_document(doc).words >= 2)
}

///|
test "r110 tools: plain text heading only" {
  let out = @moonmark.to_plain_text("# Title\n")
  assert_true(r110_contains(out, "Title"))
}

///|
test "r110 tools: latex code span" {
  assert_true(r110_contains(@moonmark.to_latex("`x`\n"), "x"))
}

///|
test "r110 tools: diff added paragraph" {
  let entries = @moonmark.diff_documents("a\n", "a\n\nb\n")
  assert_true(entries.length() > 0)
}

///|
test "r110 tools: diff removed paragraph" {
  let entries = @moonmark.diff_documents("a\n\nb\n", "a\n")
  assert_true(entries.length() > 0)
}

///|
test "r110 tools: stream plain markdown" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let a = @moonmark.stream_feed(s, "hello\n")
  let b = @moonmark.stream_finish(s)
  assert_true(r110_contains(a + b, "hello"))
}

///|
test "r110 tools: regex word boundary" {
  assert_true(r110_regex("\\bcat\\b", "the cat sat"))
}

///|
test "r110 tools: regex character class" {
  assert_true(r110_regex("[0-9]+", "abc42"))
}

///|
test "r110 tools: render slides splits" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(
    r110_contains(slides[0], "One") && r110_contains(slides[1], "Two"),
  )
}
