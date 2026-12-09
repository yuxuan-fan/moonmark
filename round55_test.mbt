///|
/// Round-55 tests (small round): expand the suite past 3000 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/analyse/
/// export/stream/regex/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 54's cases: these cover h3-h6 headings, reference-link
/// forms, nested lists and blockquotes, fenced code info strings,
/// GFM right-aligned tables and multiple footnotes, TOML inf/nan
/// and i64 edges, JSON exponent forms and deep nesting, schema
/// maximum/pattern/uniqueItems/oneOf/not/if-then-else, and tool
/// rules for undefined references and footnotes.
fn r55_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r55_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r55_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r55_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r55_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r55_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r55_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r55_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r55_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r55_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r55_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r55_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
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
test "r55 md: h3 exact" {
  assert_eq(r55_md("### Deep\n"), "<h3>Deep</h3>\n")
}

///|
test "r55 md: h6 exact" {
  assert_eq(r55_md("###### Tiny\n"), "<h6>Tiny</h6>\n")
}

///|
test "r55 md: setext h2" {
  assert_true(r55_md("Title\n---\n").contains("<h2>Title</h2>"))
}

///|
test "r55 md: heading with inline code" {
  let html = r55_md("# Use `code` here\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<code>code</code>"))
}

///|
test "r55 md: empty document renders empty" {
  assert_eq(r55_md(""), "")
}

///|
test "r55 md: only whitespace renders empty" {
  assert_eq(r55_md("   \n\n"), "")
}

///|
test "r55 md: two paragraphs" {
  let html = r55_md("one\n\ntwo\n")
  assert_true(html.contains("<p>one</p>"))
  assert_true(html.contains("<p>two</p>"))
}

///|
test "r55 md: nested blockquote" {
  let html = r55_md("> outer\n>> inner\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("inner"))
}

///|
test "r55 md: nested unordered list" {
  let html = r55_md("- a\n  - b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a"))
  assert_true(html.contains("b"))
}

///|
test "r55 md: ordered list starting at 3" {
  let html = r55_md("3. three\n4. four\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("three"))
  assert_true(html.contains("four"))
}

///|
test "r55 md: link with title" {
  let html = r55_md("[a](/u \"Title\")\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("title=\"Title\""))
}

///|
test "r55 md: full reference link" {
  let html = r55_md("[a][ref]\n\n[ref]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r55 md: collapsed reference link" {
  let html = r55_md("[ref][]\n\n[ref]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r55 md: shortcut reference link" {
  let html = r55_md("[ref]\n\n[ref]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r55 md: double backtick code span" {
  assert_true(r55_md("``a ` b``\n").contains("<code>"))
}

///|
test "r55 md: triple emphasis" {
  let html = r55_md("***both***\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("<strong>"))
}

///|
test "r55 md: fenced code with info string" {
  let html = r55_md("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("let x = 1;"))
}

///|
test "r55 md: thematic break stars" {
  assert_true(r55_md("***\n").contains("<hr"))
}

///|
test "r55 md: escaped asterisk is literal" {
  let html = r55_md("\\*not em\\*\n")
  assert_true(html.contains("*not em*"))
  assert_false(html.contains("<em>"))
}

///|
test "r55 md: entity copy" {
  assert_true(r55_md("&copy;\n").contains("©"))
}

///|
test "r55 md: crlf line endings" {
  let html = r55_md("a\r\nb\r\n")
  assert_true(html.contains("<p>"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r55 md: inline html passthrough" {
  let html = r55_md("a <b>bold</b> c\n")
  assert_true(html.contains("<b>bold</b>"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r55 gfm: table right alignment" {
  let html = r55_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(html.contains("align=\"right\""))
}

///|
test "r55 gfm: table left alignment" {
  let html = r55_gfm("| a |\n|:---|\n| 1 |\n")
  assert_true(html.contains("align=\"left\""))
}

///|
test "r55 gfm: table escaped pipe" {
  let html = r55_gfm("| a |\n|---|\n| x \\| y |\n")
  assert_true(html.contains("x | y"))
}

///|
test "r55 gfm: strikethrough with emphasis inside" {
  let html = r55_gfm("~~a *b* c~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("<em>b</em>"))
}

///|
test "r55 gfm: two footnotes" {
  let html = r55_gfm("a[^1] b[^2]\n\n[^1]: one\n\n[^2]: two\n")
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
}

///|
test "r55 gfm: footnote with code" {
  let html = r55_gfm("text[^1]\n\n[^1]: use `code`\n")
  assert_true(html.contains("code"))
}

///|
test "r55 gfm: email autolink extension" {
  let html = r55_gfm("mail foo@example.com ok\n")
  assert_true(html.contains("mailto:"))
}

///|
test "r55 gfm: task list nested" {
  let html = r55_gfm("- [ ] outer\n  - [x] inner\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked"))
}

///|
test "r55 math: escaped dollar is literal" {
  let html = r55_math("price \\$5\n")
  assert_true(html.contains("$5"))
  assert_false(html.contains("math"))
}

///|
test "r55 math: math inside code not parsed" {
  let html = r55_math("`$x$`\n")
  assert_true(html.contains("$x$"))
  assert_false(html.contains("math"))
}

///|
test "r55 math: display block on one line" {
  let html = r55_math("$$x + y$$\n")
  assert_true(html.contains("math"))
}

///|
test "r55 extra: subscript via with_subscript" {
  let html = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "r55 extra: definition list two definitions" {
  let html = @moonmark.render_with_options(
    "Term\n: first\n: second\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r55 extra: superscript in heading" {
  let html = @moonmark.render_with_options(
    "# E=mc^2^\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<sup>2</sup>"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r55 toml: inf" {
  assert_true(r55_toml_ok("a = inf\n"))
}

///|
test "r55 toml: negative inf" {
  assert_true(r55_toml_ok("a = -inf\n"))
}

///|
test "r55 toml: nan" {
  assert_true(r55_toml_ok("a = nan\n"))
}

///|
test "r55 toml: datetime fractional seconds" {
  assert_true(r55_toml_ok("a = 1979-05-27T07:32:00.999Z\n"))
}

///|
test "r55 toml: local time" {
  assert_true(r55_toml_ok("a = 07:32:00\n"))
}

///|
test "r55 toml: array of tables" {
  assert_true(r55_toml_ok("[[a]]\nb = 1\n\n[[a]]\nb = 2\n"))
}

///|
test "r55 toml: nested inline table" {
  assert_true(r55_toml_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r55 toml: dotted keys" {
  assert_true(r55_toml_ok("a.b.c = 1\n"))
}

///|
test "r55 toml: quoted key with dot" {
  assert_true(r55_toml_ok("\"a.b\" = 1\n"))
}

///|
test "r55 toml: multiline literal string" {
  assert_true(r55_toml_ok("a = '''\nhello\n'''\n"))
}

///|
test "r55 toml: multiline basic string trim" {
  assert_true(r55_toml_ok("a = \"\"\"\\\n  hello\n  \"\"\"\n"))
}

///|
test "r55 toml: i64 max" {
  assert_true(r55_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r55 toml: i64 min" {
  assert_true(r55_toml_ok("a = -9223372036854775808\n"))
}

///|
test "r55 toml: i64 overflow rejected" {
  assert_false(r55_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r55 toml: float exponent" {
  assert_true(r55_toml_ok("a = 1e6\n"))
}

///|
test "r55 toml: table defined twice rejected" {
  assert_false(r55_toml_ok("[t]\na = 1\n\n[t]\nb = 2\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r55 toml11: unicode escape" {
  assert_true(r55_toml11_ok("a = \"x\\u4e2d y\"\n"))
}

///|
test "r55 toml11: x escape lowercase hex" {
  assert_true(r55_toml11_ok("a = \"x\\x4a y\"\n"))
}

///|
test "r55 toml11: multiline inline table with comment" {
  assert_true(r55_toml11_ok("a = {\n b = 1, # note\n}\n"))
}

///|
test "r55 toml11: datetime without seconds" {
  assert_true(r55_toml11_ok("a = 1979-05-27T07:32Z\n"))
}

///|
test "r55 toml11: unicode escape accepted by v1.0 too" {
  assert_true(r55_toml_ok("a = \"x\\u4e2d y\"\n"))
}

///|
test "r55 toml11: inline table newline rejected by v1.0" {
  assert_false(r55_toml_ok("a = {\n b = 1,\n}\n"))
}

///|
test "r55 toml11: json of datetime without seconds" {
  let j = match
    @moonmark.toml_to_json_text(
      "a = 1979-05-27T07:32Z\n",
      @moonmark.TomlVersion::V11,
    ) {
    Ok(t) => t
    Err(_) => "ERR"
  }
  assert_true(j.contains("1979-05-27"))
}

///|
test "r55 toml11: seconds optional time" {
  assert_true(r55_toml11_ok("a = 07:32:00\n"))
}

// ---------- JSON (14) ----------

///|
test "r55 json: exponent plus" {
  assert_true(r55_json_ok("1e+10"))
}

///|
test "r55 json: exponent minus" {
  assert_true(r55_json_ok("1e-10"))
}

///|
test "r55 json: negative zero" {
  assert_true(r55_json_ok("-0"))
}

///|
test "r55 json: empty object" {
  assert_eq(r55_json_ser("{}"), "{}")
}

///|
test "r55 json: empty array" {
  assert_eq(r55_json_ser("[]"), "[]")
}

///|
test "r55 json: nested arrays" {
  assert_true(r55_json_ok("[[1, [2]], []]"))
}

///|
test "r55 json: unicode escape chinese" {
  assert_true(r55_json_ok("\"\\u4e2d\\u6587\""))
}

///|
test "r55 json: escaped slash" {
  assert_true(r55_json_ok("\"a\\/b\""))
}

///|
test "r55 json: control char in string rejected" {
  assert_false(r55_json_ok("\"a\nb\""))
}

///|
test "r55 json: trailing content rejected" {
  assert_false(r55_json_ok("{\"a\": 1} extra"))
}

///|
test "r55 json: deep nesting 500 parses" {
  let mut s = ""
  let mut i = 0
  while i < 500 {
    s = s + "["
    i = i + 1
  }
  s = s + "1"
  i = 0
  while i < 500 {
    s = s + "]"
    i = i + 1
  }
  assert_true(r55_json_ok(s))
}

///|
test "r55 json: serialize nested object" {
  assert_eq(r55_json_ser("{\"a\": {\"b\": [1, 2]}}"), "{\"a\":{\"b\":[1,2]}}")
}

///|
test "r55 json: int and float equal cross type" {
  match (@moonmark.json_parse("2"), @moonmark.json_parse("2.0")) {
    (Ok(a), Ok(b)) => assert_true(@moonmark.json_equal(a, b))
    _ => assert_true(false)
  }
}

///|
test "r55 json: different values not equal" {
  match (@moonmark.json_parse("1"), @moonmark.json_parse("2")) {
    (Ok(a), Ok(b)) => assert_false(@moonmark.json_equal(a, b))
    _ => assert_true(false)
  }
}

// ---------- JSON Schema (10) ----------

///|
test "r55 schema: maximum rejects big" {
  assert_false(r55_schema_ok("10", "{\"maximum\": 5}"))
  assert_true(r55_schema_n("10", "{\"maximum\": 5}") > 0)
}

///|
test "r55 schema: exclusiveMaximum rejects equal" {
  assert_false(r55_schema_ok("5", "{\"exclusiveMaximum\": 5}"))
}

///|
test "r55 schema: maxLength rejects long" {
  assert_false(r55_schema_ok("\"abcdef\"", "{\"maxLength\": 3}"))
}

///|
test "r55 schema: pattern accepts match" {
  assert_true(r55_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
  assert_false(r55_schema_ok("\"123\"", "{\"pattern\": \"^[a-z]+\"}"))
}

///|
test "r55 schema: minItems rejects short array" {
  assert_false(r55_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r55 schema: maxItems rejects long array" {
  assert_false(r55_schema_ok("[1, 2, 3]", "{\"maxItems\": 2}"))
}

///|
test "r55 schema: uniqueItems rejects duplicates" {
  assert_false(r55_schema_ok("[1, 1]", "{\"uniqueItems\": true}"))
  assert_true(r55_schema_ok("[1, 2]", "{\"uniqueItems\": true}"))
}

///|
test "r55 schema: oneOf exactly one passes" {
  assert_true(
    r55_schema_ok(
      "1", "{\"oneOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}",
    ),
  )
  assert_false(
    r55_schema_ok(
      "1", "{\"oneOf\": [{\"type\": \"number\"}, {\"type\": \"integer\"}]}",
    ),
  )
}

///|
test "r55 schema: not rejects matching" {
  assert_false(r55_schema_ok("1", "{\"not\": {\"type\": \"integer\"}}"))
  assert_true(r55_schema_ok("\"a\"", "{\"not\": {\"type\": \"integer\"}}"))
}

///|
test "r55 schema: if then else" {
  let schema = "{\"if\": {\"type\": \"string\"}, \"then\": {\"minLength\": 2}, \"else\": {\"minimum\": 10}}"
  assert_true(r55_schema_ok("\"ab\"", schema))
  assert_false(r55_schema_ok("\"a\"", schema))
  assert_true(r55_schema_ok("20", schema))
  assert_false(r55_schema_ok("5", schema))
}

// ---------- Conversion (6) ----------

///|
test "r55 convert: json float to toml" {
  assert_true(r55_j2t("{\"f\": 1.5}").contains("f = 1.5"))
}

///|
test "r55 convert: json array to toml" {
  assert_true(r55_j2t("{\"a\": [1, 2]}").contains("a = [1, 2]"))
}

///|
test "r55 convert: toml float to json" {
  assert_true(r55_toml_json("a = 2.5\n").contains("2.5"))
}

///|
test "r55 convert: toml bool to json" {
  assert_true(r55_toml_json("a = true\n").contains("true"))
}

///|
test "r55 convert: toml array to json" {
  assert_true(r55_toml_json("a = [1, 2]\n").contains("1"))
}

///|
test "r55 convert: json nested object to toml has key" {
  let t = r55_j2t("{\"o\": {\"x\": 1}}")
  assert_true(t.contains("x = 1") || t.contains("[o]"))
}

// ---------- Tools (12) ----------

///|
test "r55 tool: lint malformed link" {
  let issues = @moonmark.lint("[a](ht tp://x)\n")
  assert_true(r55_has_rule(issues, "malformed-link"))
}

///|
test "r55 tool: lint undefined reference" {
  let issues = @moonmark.lint("[a][missing]\n")
  assert_true(r55_has_rule(issues, "undefined-ref"))
}

///|
test "r55 tool: lint undefined footnote" {
  let issues = @moonmark.lint("text[^nope]\n")
  assert_true(r55_has_rule(issues, "undefined-footnote"))
}

///|
test "r55 tool: lint table columns mismatch" {
  let issues = @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n")
  assert_true(r55_has_rule(issues, "table-columns"))
}

///|
test "r55 tool: toc anchor slug" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(entries.length(), 1)
  assert_true(entries[0].text.contains("Hello"))
}

///|
test "r55 tool: toc nested levels" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[2].level, 3)
}

///|
test "r55 tool: latex export heading" {
  let t = @moonmark.to_latex("# Title\n\nSome text.\n")
  assert_true(t.contains("Title"))
  assert_true(t.contains("text"))
}

///|
test "r55 tool: render page wraps html" {
  let page = @moonmark.render_page("# Hi\n", "Doc")
  assert_true(page.contains("<html"))
  assert_true(page.contains("Hi"))
}

///|
test "r55 tool: chat render drops script" {
  let html = @moonmark.render_chat("<script>alert(1)</script>\n\nhello\n")
  assert_false(html.contains("<script>alert"))
  assert_true(html.contains("hello"))
}

///|
test "r55 tool: diff changed paragraph counts" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n\nc\n"),
  )
  assert_true(changed > 0)
}

///|
test "r55 tool: analyze reading time present" {
  let a = @moonmark.analyze_document("one two three\n")
  assert_eq(a.words, 3)
  assert_true(a.reading_minutes >= 0)
}

///|
test "r55 tool: regex digit class" {
  assert_eq(@moonmark.regex_search("\\d+", "abc123"), Ok(true))
  assert_eq(@moonmark.regex_search("\\d+", "abc"), Ok(false))
}
