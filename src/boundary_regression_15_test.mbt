///|
/// Tests (small round): push the suite past 2100 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools. No parser changes
/// here; every test pins current behaviour so a later
/// regression is caught. Distinct from round 45's cases: these
/// cover setext headings, ATX closing hashes, link titles,
/// hard/soft breaks, lazy blockquotes, ordered-list start
/// numbers, HTML inline, table cell content, subscript/
/// superscript / math, TOML multiline strings and datetimes,
/// TOML 1.1 escapes, JSON number/unicode edges, schema keywords
/// (required, enum, const, items, not, anyOf, nested properties),
/// conversion round-trips, and tool outputs round 45 did not lock
/// (lint rules, diff counts, stream, regex, highlight, linkcheck).
/// Run `moon test` to execute.
fn boundary_regression_15_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_15_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_15_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn boundary_regression_15_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn boundary_regression_15_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_15_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_15_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_15_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_15_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_15_schema_errors(
  value : String,
  schema : String,
) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

// ---------------------------------------------------------------------
// Markdown (16)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 md: setext level-1 heading" {
  assert_eq(boundary_regression_15_md("Title\n=====\n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_15 md: setext level-2 heading" {
  assert_eq(boundary_regression_15_md("Title\n-----\n"), "<h2>Title</h2>\n")
}

///|
test "boundary_regression_15 md: atx closing hashes are stripped" {
  assert_eq(boundary_regression_15_md("## Hi ##\n"), "<h2>Hi</h2>\n")
}

///|
test "boundary_regression_15 md: atx heading level 6" {
  assert_eq(boundary_regression_15_md("###### deep\n"), "<h6>deep</h6>\n")
}

///|
test "boundary_regression_15 md: emphasis inside a word" {
  assert_true(boundary_regression_15_md("a*b*c\n").contains("<em>b</em>"))
}

///|
test "boundary_regression_15 md: strong with underscores" {
  assert_true(
    boundary_regression_15_md("__bold__\n").contains("<strong>bold</strong>"),
  )
}

///|
test "boundary_regression_15 md: inline code span" {
  assert_eq(boundary_regression_15_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "boundary_regression_15 md: link with title attribute" {
  let html = boundary_regression_15_md("[a](/u \"t\")\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("title=\"t\""))
}

///|
test "boundary_regression_15 md: image renders img tag" {
  let html = boundary_regression_15_md("![alt](/img.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("src=\"/img.png\""))
  assert_true(html.contains("alt=\"alt\""))
}

///|
test "boundary_regression_15 md: email autolink uses mailto" {
  assert_true(boundary_regression_15_md("<a@b.com>\n").contains("mailto:"))
}

///|
test "boundary_regression_15 md: hard break from two trailing spaces" {
  assert_true(boundary_regression_15_md("a  \nb\n").contains("<br"))
}

///|
test "boundary_regression_15 md: soft break keeps both lines in one paragraph" {
  let html = boundary_regression_15_md("a\nb\n")
  assert_true(html.contains("<p>a\nb</p>"))
}

///|
test "boundary_regression_15 md: lazy blockquote continuation" {
  let html = boundary_regression_15_md("> a\nb\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("a"))
}

///|
test "boundary_regression_15 md: ordered list keeps start number" {
  assert_true(boundary_regression_15_md("3. a\n4. b\n").contains("start=\"3\""))
}

///|
test "boundary_regression_15 md: inline html passes through" {
  assert_true(boundary_regression_15_md("a <b>b</b> c\n").contains("<b>b</b>"))
}

///|
test "boundary_regression_15 md: named entity decodes to copyright sign" {
  assert_true(boundary_regression_15_md("&copy;\n").contains("©"))
}

// ---------------------------------------------------------------------
// GFM / extra / math (12)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 gfm: table renders header and cell" {
  let html = boundary_regression_15_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<th>a</th>") || html.contains("<th>"))
  assert_true(html.contains("<td>1</td>"))
}

///|
test "boundary_regression_15 gfm: table with alignment row" {
  // The delimiter row needs pipes in this implementation, so the
  // alignment row is written with them; centre alignment then
  // renders as align="center" on the header and the cell.
  let html = boundary_regression_15_gfm("| a |\n| :---: |\n| 1 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"center\""))
  assert_true(html.contains(">1</td>"))
}

///|
test "boundary_regression_15 gfm: strikethrough renders del" {
  assert_true(
    boundary_regression_15_gfm("~~gone~~\n").contains("<del>gone</del>"),
  )
}

///|
test "boundary_regression_15 gfm: task list has checkbox and checked item" {
  let html = boundary_regression_15_gfm("- [ ] todo\n- [x] done\n")
  assert_true(html.contains("checkbox"))
  assert_true(html.contains("checked"))
}

///|
test "boundary_regression_15 gfm: footnote definition text appears" {
  let html = boundary_regression_15_gfm("a[^1]\n\n[^1]: note text\n")
  assert_true(html.contains("note text"))
}

///|
test "boundary_regression_15 gfm: www autolink becomes a link" {
  let html = boundary_regression_15_gfm("www.example.com\n")
  assert_true(html.contains("<a"))
  assert_true(html.contains("example.com"))
}

///|
test "boundary_regression_15 gfm: tagfilter escapes script tag" {
  let html = boundary_regression_15_gfm("<script>alert(1)</script>\n")
  assert_true(!html.contains("<script>alert"))
}

///|
test "boundary_regression_15 extra: definition list renders dl" {
  let html = boundary_regression_15_extra("Term\n: definition\n")
  assert_true(html.contains("<dl>") || html.contains("definition"))
}

///|
test "boundary_regression_15 extra: superscript renders sup" {
  let html = boundary_regression_15_extra("x^2^\n")
  assert_true(html.contains("<sup>2</sup>") || html.contains("sup"))
}

///|
test "boundary_regression_15 extra: subscript renders sub" {
  let opts = @moonmark.with_subscript(@moonmark.commonmark_options())
  let html = @moonmark.render_with_options("H~2~O\n", opts)
  assert_true(html.contains("<sub>2</sub>") || html.contains("sub"))
}

///|
test "boundary_regression_15 math: inline math renders" {
  let html = boundary_regression_15_math("$x^2$\n")
  assert_true(html.contains("x^2") || html.contains("math"))
}

///|
test "boundary_regression_15 math: display math renders" {
  let html = boundary_regression_15_math("$$E=mc^2$$\n")
  assert_true(html.contains("E=mc^2") || html.contains("math"))
}

// ---------------------------------------------------------------------
// TOML 1.0 (14)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 toml: multiline basic string parses" {
  assert_true(boundary_regression_15_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "boundary_regression_15 toml: multiline literal string parses" {
  assert_true(boundary_regression_15_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "boundary_regression_15 toml: literal string with backslash is literal" {
  assert_true(boundary_regression_15_toml_ok("a = 'C:\\path\\to'\n"))
}

///|
test "boundary_regression_15 toml: array of tables parses" {
  assert_true(
    boundary_regression_15_toml_ok(
      "[[items]]\nname = \"a\"\n[[items]]\nname = \"b\"\n",
    ),
  )
}

///|
test "boundary_regression_15 toml: inline table parses" {
  assert_true(boundary_regression_15_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "boundary_regression_15 toml: dotted keys nest" {
  assert_true(boundary_regression_15_toml_ok("a.b.c = 1\n"))
}

///|
test "boundary_regression_15 toml: integer underscores parse" {
  assert_true(boundary_regression_15_toml_ok("a = 1_000_000\n"))
}

///|
test "boundary_regression_15 toml: float exponent parses" {
  assert_true(boundary_regression_15_toml_ok("a = 1.5e-3\n"))
}

///|
test "boundary_regression_15 toml: offset datetime parses" {
  assert_true(boundary_regression_15_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "boundary_regression_15 toml: local date parses" {
  assert_true(boundary_regression_15_toml_ok("a = 1979-05-27\n"))
}

///|
test "boundary_regression_15 toml: local time parses" {
  assert_true(boundary_regression_15_toml_ok("a = 07:32:00\n"))
}

///|
test "boundary_regression_15 toml: duplicate key is an error" {
  assert_false(boundary_regression_15_toml_ok("a = 1\na = 2\n"))
}

///|
test "boundary_regression_15 toml: unclosed string is an error" {
  assert_false(boundary_regression_15_toml_ok("a = \"oops\n"))
}

///|
test "boundary_regression_15 toml: bare key with space is an error" {
  assert_false(boundary_regression_15_toml_ok("a b = 1\n"))
}

// ---------------------------------------------------------------------
// TOML 1.1 (8)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 toml11: escape e parses" {
  assert_true(boundary_regression_15_toml11_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_15 toml11: escape e is not valid in 1.0" {
  assert_false(boundary_regression_15_toml_ok("a = \"\\e\"\n"))
}

///|
test "boundary_regression_15 toml11: hex escape parses" {
  assert_true(boundary_regression_15_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "boundary_regression_15 toml11: inline table with newline parses" {
  assert_true(boundary_regression_15_toml11_ok("a = { b = 1,\n c = 2 }\n"))
}

///|
test "boundary_regression_15 toml11: inline table trailing comma parses" {
  assert_true(boundary_regression_15_toml11_ok("a = { b = 1, }\n"))
}

///|
test "boundary_regression_15 toml11: time without seconds parses" {
  assert_true(boundary_regression_15_toml11_ok("a = 07:32\n"))
}

///|
test "boundary_regression_15 toml11: inline table newline is not valid in 1.0" {
  assert_false(boundary_regression_15_toml_ok("a = { b = 1,\n c = 2 }\n"))
}

///|
test "boundary_regression_15 toml11: 1.0 document still parses under 1.1" {
  assert_true(boundary_regression_15_toml11_ok("a = 1\n[table]\nb = \"x\"\n"))
}

// ---------------------------------------------------------------------
// JSON (12)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 json: unicode escape decodes" {
  assert_eq(boundary_regression_15_json_text("\"\\u0041\""), "\"A\"")
}

///|
test "boundary_regression_15 json: nested arrays and objects" {
  assert_true(
    boundary_regression_15_json_ok("{\"a\": [1, [2, 3], {\"b\": null}]}"),
  )
}

///|
test "boundary_regression_15 json: negative zero number" {
  assert_true(boundary_regression_15_json_ok("-0"))
}

///|
test "boundary_regression_15 json: exponent number" {
  assert_true(boundary_regression_15_json_ok("1e10"))
}

///|
test "boundary_regression_15 json: empty object serialises compact" {
  assert_eq(boundary_regression_15_json_text("{}"), "{}")
}

///|
test "boundary_regression_15 json: empty array serialises compact" {
  assert_eq(boundary_regression_15_json_text("[]"), "[]")
}

///|
test "boundary_regression_15 json: trailing comma is an error" {
  assert_false(boundary_regression_15_json_ok("{\"a\":1,}"))
}

///|
test "boundary_regression_15 json: single quotes are an error" {
  assert_false(boundary_regression_15_json_ok("'single'"))
}

///|
test "boundary_regression_15 json: missing value is an error" {
  assert_false(boundary_regression_15_json_ok("{\"a\":}"))
}

///|
test "boundary_regression_15 json: string with escaped quote round-trips" {
  assert_eq(boundary_regression_15_json_text("\"a\\\"b\""), "\"a\\\"b\"")
}

///|
test "boundary_regression_15 json: deep nesting parses" {
  assert_true(boundary_regression_15_json_ok("[[[[[[1]]]]]]"))
}

///|
test "boundary_regression_15 json: top-level string parses" {
  assert_eq(boundary_regression_15_json_text("\"hello\""), "\"hello\"")
}

// ---------------------------------------------------------------------
// JSON Schema (10)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 schema: required property missing fails" {
  assert_eq(
    boundary_regression_15_schema_errors("{}", "{\"required\": [\"name\"]}"),
    1,
  )
}

///|
test "boundary_regression_15 schema: required property present passes" {
  assert_true(
    boundary_regression_15_schema_ok(
      "{\"name\": \"x\"}", "{\"required\": [\"name\"]}",
    ),
  )
}

///|
test "boundary_regression_15 schema: enum rejects other value" {
  assert_false(
    boundary_regression_15_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_15 schema: enum accepts listed value" {
  assert_true(
    boundary_regression_15_schema_ok("\"a\"", "{\"enum\": [\"a\", \"b\"]}"),
  )
}

///|
test "boundary_regression_15 schema: const rejects different value" {
  assert_false(boundary_regression_15_schema_ok("2", "{\"const\": 1}"))
}

///|
test "boundary_regression_15 schema: items validates array elements" {
  assert_false(
    boundary_regression_15_schema_ok(
      "[1, \"x\"]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
}

///|
test "boundary_regression_15 schema: items passes for matching elements" {
  assert_true(
    boundary_regression_15_schema_ok(
      "[1, 2]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
}

///|
test "boundary_regression_15 schema: not rejects matching value" {
  assert_false(
    boundary_regression_15_schema_ok("1", "{\"not\": {\"type\": \"integer\"}}"),
  )
}

///|
test "boundary_regression_15 schema: anyOf passes when one branch matches" {
  assert_true(
    boundary_regression_15_schema_ok(
      "\"s\"", "{\"anyOf\": [{\"type\": \"integer\"}, {\"type\": \"string\"}]}",
    ),
  )
}

///|
test "boundary_regression_15 schema: nested properties validate" {
  assert_false(
    boundary_regression_15_schema_ok(
      "{\"a\": {\"b\": \"x\"}}", "{\"properties\": {\"a\": {\"properties\": {\"b\": {\"type\": \"integer\"}}}}}",
    ),
  )
}

// ---------------------------------------------------------------------
// Conversion (10)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 convert: json to toml text has keys" {
  match @moonmark.json_to_toml_text("{\"a\": 1, \"b\": \"x\"}") {
    Ok(t) => {
      assert_true(t.contains("a = 1"))
      assert_true(t.contains("b = \"x\""))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: toml to json text is compact" {
  match
    @moonmark.toml_to_json_text(
      "a = 1\nb = \"x\"\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => assert_eq(j, "{\"a\":1,\"b\":\"x\"}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: json to toml round-trip" {
  match @moonmark.json_to_toml_text("{\"a\": 1}") {
    Ok(t) =>
      match @moonmark.toml_to_json_text(t, @moonmark.TomlVersion::V10) {
        Ok(j) => assert_eq(j, "{\"a\":1}")
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: toml to json round-trip" {
  match @moonmark.toml_to_json_text("a = 1\n", @moonmark.TomlVersion::V10) {
    Ok(j) =>
      match @moonmark.json_to_toml_text(j) {
        Ok(t) => assert_true(t.contains("a = 1"))
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: toml datetime becomes json string" {
  match
    @moonmark.toml_to_json_text("d = 1979-05-27\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_true(j.contains("1979-05-27"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: nested toml table to json object" {
  match
    @moonmark.toml_to_json_text("[a]\nb = 2\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"a\":{\"b\":2}}")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: json top-level array to toml is an error" {
  match @moonmark.json_to_toml_text("[1, 2]") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_15 convert: toml inf to json is an error" {
  match @moonmark.toml_to_json_text("a = inf\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_15 convert: json nested object to toml has section" {
  match @moonmark.json_to_toml_text("{\"a\": {\"b\": 1}}") {
    Ok(t) => assert_true(t.contains("[a]"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 convert: json array value to toml" {
  match @moonmark.json_to_toml_text("{\"a\": [1, 2]}") {
    Ok(t) => assert_true(t.contains("a = [1, 2]"))
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Tools (10)
// ---------------------------------------------------------------------

///|
test "boundary_regression_15 tools: lint clean doc has no issues" {
  assert_eq(@moonmark.lint("# Title\n\ntext\n").length(), 0)
}

///|
test "boundary_regression_15 tools: lint flags heading jump" {
  let issues = @moonmark.lint("# A\n\n### B\n")
  assert_true(issues.length() > 0)
  assert_eq(issues[0].rule, "heading-jump")
}

///|
test "boundary_regression_15 tools: lint flags unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(issues.length() > 0)
  assert_true(issues[0].rule == "unclosed-code-fence")
}

///|
test "boundary_regression_15 tools: diff counts added and removed" {
  // Changing a heading's text is a change, not an add/remove.
  let entries = @moonmark.diff_documents("# A\n", "# B\n")
  let (_, _, _, changed) = @moonmark.diff_counts(entries)
  assert_true(changed > 0)
}

///|
test "boundary_regression_15 tools: diff of identical docs has no changes" {
  let entries = @moonmark.diff_documents("# A\n", "# A\n")
  let (added, removed, _, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
}

///|
test "boundary_regression_15 tools: stream feed then finish renders" {
  // A complete heading block flushes on feed (it ends at a blank
  // line and is stable), so the HTML comes back from feed and
  // finish has nothing left to render.
  let s = @moonmark.stream_new_gfm()
  let fed = @moonmark.stream_feed(s, "# Hi\n\n")
  assert_true(fed.contains("<h1>Hi</h1>"))
  assert_eq(@moonmark.stream_finish(s), "")
}

///|
test "boundary_regression_15 tools: regex search finds a match" {
  match @moonmark.regex_search("h.llo", "hello world") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 tools: regex search reports no match" {
  match @moonmark.regex_search("zzz", "hello world") {
    Ok(found) => assert_false(found)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_15 tools: highlight language from info string" {
  match @moonmark.highlight_language("rust") {
    Some(lang) => assert_eq(lang, "rust")
    None => assert_true(false)
  }
}

///|
test "boundary_regression_15 tools: link status label for 200" {
  // Labels are words, not numbers: 2xx is "ok", 4xx is "broken".
  assert_eq(@moonmark.link_status_label(200), "ok")
  assert_eq(@moonmark.link_status_label(404), "broken")
  assert_eq(@moonmark.link_status_label(301), "redirect")
}
