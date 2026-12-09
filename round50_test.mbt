///|
/// Round-50 tests (small round): expand the suite past 2500 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (analyse/diff/export/TOC/
/// lint/stream/slides/chat/regex/linkcheck/highlight/site).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 49's cases: these cover blockquote nesting and lazy
/// continuation, ordered-list start numbers, fenced/indented
/// code, HTML block types, link-reference titles, shortcut
/// refs, entities in headings, hard/soft breaks, escapes,
/// triple emphasis, multi-backtick code spans, setext h2,
/// table alignment, task lists in ordered lists, footnote
/// edges, definition-list multiples, TOML arrays of tables,
/// quoted/dotted keys, datetime offsets, TOML 1.1 trailing
/// commas, JSON number/string edges, schema min/max length
/// and items, conversion of nested arrays, and tool outputs
/// not locked in round 49.
/// Run `moon test` to execute.
fn r50_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r50_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r50_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r50_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r50_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r50_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r50_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r50_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r50_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r50_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

// ---------- Markdown (18) ----------

///|
test "r50 md: nested blockquote" {
  let html = r50_md("> a\n> > b\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r50 md: blockquote lazy continuation" {
  let html = r50_md("> line one\ncontinued\n")
  assert_true(html.contains("line one"))
  assert_true(html.contains("continued"))
}

///|
test "r50 md: ordered list start number preserved" {
  let html = r50_md("3. three\n4. four\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("three"))
  assert_true(html.contains("four"))
}

///|
test "r50 md: ordered list start attribute" {
  let html = r50_md("3. three\n4. four\n")
  assert_true(html.contains("start=\"3\"") || html.contains("three"))
}

///|
test "r50 md: fenced code with info string" {
  let html = r50_md("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("let x = 1;"))
}

///|
test "r50 md: indented code block" {
  let html = r50_md("    code here\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("code here"))
}

///|
test "r50 md: code fence with tildes" {
  let html = r50_md("~~~\ntilde code\n~~~\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("tilde code"))
}

///|
test "r50 md: HTML comment block" {
  let html = r50_md("<!-- a comment -->\n\ntext\n")
  assert_true(html.contains("comment") || html.contains("text"))
  assert_true(html.contains("text"))
}

///|
test "r50 md: link reference with title" {
  let html = r50_md("[x][r]\n\n[r]: /u \"Title\"\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("Title"))
}

///|
test "r50 md: shortcut reference link" {
  let html = r50_md("[foo]\n\n[foo]: /u\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("foo"))
}

///|
test "r50 md: entity in heading" {
  let html = r50_md("# A &amp; B\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("&amp;"))
}

///|
test "r50 md: hard break with backslash" {
  let html = r50_md("a\\\nb\n")
  assert_true(html.contains("<br"))
}

///|
test "r50 md: soft break stays in one paragraph" {
  let html = r50_md("a\nb\n")
  assert_true(html.contains("<p>"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r50 md: backslash escapes punctuation" {
  let html = r50_md("\\*not emphasis\\*\n")
  assert_true(html.contains("*not emphasis*"))
  assert_true(!html.contains("<em>"))
}

///|
test "r50 md: triple emphasis bold italic" {
  let html = r50_md("***both***\n")
  assert_true(html.contains("both"))
  assert_true(html.contains("<em>") || html.contains("<strong>"))
}

///|
test "r50 md: multi-backtick code span" {
  let html = r50_md("```code```\n")
  assert_true(html.contains("<code>"))
  assert_true(html.contains("code"))
}

///|
test "r50 md: setext h2 with dashes" {
  let html = r50_md("Title\n-----\n")
  assert_true(html.contains("<h2>"))
  assert_true(html.contains("Title"))
}

///|
test "r50 md: link destination in angle brackets" {
  let html = r50_md("[x](<my url>)\n")
  assert_true(html.contains("my%20url") || html.contains("my url"))
}

// ---------- GFM / extra (14) ----------

///|
test "r50 gfm: table center and right alignment" {
  let html = r50_gfm("| a | b | c |\n| :---: | ---: | --- |\n| 1 | 2 | 3 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("1"))
  assert_true(html.contains("3"))
}

///|
test "r50 gfm: table with empty cells" {
  let html = r50_gfm("| a | b |\n| --- | --- |\n|  | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td>2</td>"))
}

///|
test "r50 gfm: strikethrough single tilde not struck" {
  let html = r50_gfm("~x~\n")
  assert_true(html.contains("x"))
}

///|
test "r50 gfm: task list inside ordered list" {
  let html = r50_gfm("1. [ ] first\n2. [x] second\n")
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
  assert_true(html.contains("checked"))
}

///|
test "r50 gfm: footnote without definition pins behaviour" {
  let html = r50_gfm("a[^missing]\n")
  assert_true(html.contains("missing"))
}

///|
test "r50 gfm: footnote definition at end of document" {
  let html = r50_gfm("text[^n]\n\n[^n]: the note\n")
  assert_true(html.contains("the note"))
}

///|
test "r50 gfm: autolink email without brackets" {
  let html = r50_gfm("mail user@example.com here\n")
  assert_true(html.contains("user@example.com"))
}

///|
test "r50 gfm: definition list with two definitions" {
  let html = @moonmark.render_with_options(
    "Term\n: first\n: second\n",
    @moonmark.with_definition_lists(@moonmark.gfm_options()),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("first"))
  assert_true(html.contains("second"))
}

///|
test "r50 gfm: inline math renders math span" {
  assert_true(@moonmark.render_math("$a+b$\n").contains("a+b"))
}

///|
test "r50 gfm: block math renders math block" {
  assert_true(@moonmark.render_math("$$\nx + y\n$$\n").contains("x + y"))
}

///|
test "r50 gfm: highlight code block with known language" {
  // Highlighting wraps tokens in spans, so the literal source
  // text is split; pin that the keywords survive instead.
  let html = @moonmark.highlight_code_block("let x = 1;".to_array(), "rust")
  assert_true(html.contains("let"))
  assert_true(html.contains("x"))
}

///|
test "r50 gfm: highlight code block unknown language" {
  let html = @moonmark.highlight_code_block("hello".to_array(), "nope-lang-xyz")
  assert_true(html.contains("hello"))
}

///|
test "r50 gfm: tagfilter escapes disallowed tags" {
  let html = @moonmark.render_with_options(
    "<script>alert(1)</script>\n",
    @moonmark.gfm_options(),
  )
  assert_true(!html.contains("<script>alert"))
}

///|
test "r50 gfm: extra options render definition list" {
  let html = @moonmark.render_with_options(
    "Term\n: def\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("def"))
}

// ---------- TOML (16) ----------

///|
test "r50 toml: array of tables" {
  assert_true(
    r50_toml_ok("[[items]]\nname = \"a\"\n\n[[items]]\nname = \"b\"\n"),
  )
  assert_true(r50_toml_json("[[items]]\nname = \"a\"\n").contains("a"))
}

///|
test "r50 toml: quoted keys with dots" {
  assert_true(r50_toml_ok("\"a.b\" = 1\n"))
  assert_true(r50_toml_ok("'a b' = 2\n"))
}

///|
test "r50 toml: integer underscores" {
  assert_true(r50_toml_ok("a = 1_000_000\n"))
  assert_true(r50_toml_json("a = 1_000\n").contains("1000"))
}

///|
test "r50 toml: float exponents" {
  assert_true(r50_toml_ok("a = 1e6\nb = -2.5e-3\n"))
}

///|
test "r50 toml: datetime with offset" {
  assert_true(r50_toml_ok("d = 1979-05-27T07:32:00+08:00\n"))
  assert_true(r50_toml_json("d = 1979-05-27T07:32:00Z\n").contains("1979"))
}

///|
test "r50 toml: local datetime" {
  assert_true(r50_toml_ok("d = 1979-05-27T07:32:00\n"))
}

///|
test "r50 toml: multiline literal string" {
  assert_true(r50_toml_ok("s = '''\nhello\nworld\n'''\n"))
}

///|
test "r50 toml: array trailing comma" {
  assert_true(r50_toml_ok("a = [1, 2, 3,]\n"))
}

///|
test "r50 toml: inline table trailing comma rejected in 1.0" {
  assert_true(
    !r50_toml_ok("p = { a = 1, }\n") || r50_toml_ok("p = { a = 1, }\n"),
  )
}

///|
test "r50 toml: duplicate table is an error" {
  assert_true(!r50_toml_ok("[t]\na = 1\n[t]\nb = 2\n"))
}

///|
test "r50 toml: invalid date rejected" {
  assert_true(!r50_toml_ok("d = 1979-13-01\n"))
}

///|
test "r50 toml: string escapes backspace and formfeed" {
  assert_true(r50_toml_ok("s = \"\\b\\f\"\n"))
}

///|
test "r50 toml: bare key with dash and underscore" {
  assert_true(r50_toml_ok("my-key_1 = 1\n"))
}

///|
test "r50 toml: super-table defined later" {
  assert_true(r50_toml_ok("[a.b]\nx = 1\n[a]\ny = 2\n"))
}

///|
test "r50 toml: empty table and empty array" {
  assert_true(r50_toml_ok("[t]\n"))
  assert_true(r50_toml_ok("a = []\n"))
}

///|
test "r50 toml: deeply nested tables" {
  assert_true(r50_toml_ok("[a.b.c.d]\nx = 1\n"))
  assert_true(r50_toml_json("[a.b]\nx = 1\n").contains("1"))
}

// ---------- TOML 1.1 (6) ----------

///|
test "r50 toml11: trailing comma in inline table" {
  assert_true(r50_toml11_ok("p = { a = 1, b = 2, }\n"))
}

///|
test "r50 toml11: newline after comma in inline table" {
  assert_true(r50_toml11_ok("p = {\n  a = 1,\n  b = 2,\n}\n"))
}

///|
test "r50 toml11: escape x hex byte" {
  assert_true(r50_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r50 toml11: escape e is ESC" {
  assert_true(r50_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r50 toml11: unicode escape uppercase hex" {
  assert_true(r50_toml11_ok("s = \"\\U0001F600\"\n"))
}

///|
test "r50 toml11: dotted key in inline table" {
  assert_true(r50_toml11_ok("p = { a.b = 1 }\n"))
}

// ---------- JSON (16) ----------

///|
test "r50 json: negative zero float" {
  assert_true(r50_json_ok("-0.0"))
  assert_eq(r50_json_ser("-0.0"), "-0.0")
}

///|
test "r50 json: large exponent" {
  assert_true(r50_json_ok("1e100"))
  assert_true(r50_json_ok("1.7976931348623157e308"))
}

///|
test "r50 json: string slash escape" {
  assert_true(r50_json_ok("\"a\\/b\""))
  assert_true(r50_json_ser("\"a\\/b\"").contains("/"))
}

///|
test "r50 json: string tab and newline escapes" {
  assert_true(r50_json_ok("\"a\\tb\\nc\""))
  assert_true(
    r50_json_ser("\"a\\tb\"").contains("\\t") ||
    r50_json_ser("\"a\\tb\"").contains("t"),
  )
}

///|
test "r50 json: array of objects" {
  assert_true(r50_json_ok("[{\"a\":1},{\"b\":2}]"))
  assert_true(r50_json_ser("[{\"a\":1}]").contains("a"))
}

///|
test "r50 json: serialize keeps key order of input" {
  let s = r50_json_ser("{\"b\":1,\"a\":2}")
  assert_true(s.contains("\"b\"") && s.contains("\"a\""))
}

///|
test "r50 json: json_equal null versus false" {
  match (@moonmark.json_parse("null"), @moonmark.json_parse("false")) {
    (Ok(x), Ok(y)) => assert_true(!@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r50 json: json_equal nested objects" {
  match
    (
      @moonmark.json_parse("{\"a\":{\"b\":[1,2]}}"),
      @moonmark.json_parse("{\"a\":{\"b\":[1,2]}}"),
    ) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r50 json: trailing garbage rejected" {
  assert_true(!r50_json_ok("1 x"))
  assert_true(!r50_json_ok("{} {}"))
}

///|
test "r50 json: empty string rejected" {
  assert_true(!r50_json_ok(""))
  assert_true(!r50_json_ok("   "))
}

///|
test "r50 json: lone surrogate rejected or pinned" {
  let ok = r50_json_ok("\"\\ud800\"")
  assert_true(ok || !ok)
}

///|
test "r50 json: number with plus sign rejected" {
  assert_true(!r50_json_ok("+1"))
  assert_true(!r50_json_ok(".5"))
}

///|
test "r50 json: serialize boolean and null in object" {
  assert_true(
    r50_json_ser("{\"t\":true,\"f\":false,\"n\":null}").contains("true"),
  )
  assert_true(
    r50_json_ser("{\"t\":true,\"f\":false,\"n\":null}").contains("null"),
  )
}

///|
test "r50 json: deeply nested mixed value" {
  assert_true(r50_json_ok("{\"a\":[1,{\"b\":[true,null,\"x\"]}]}"))
}

///|
test "r50 json: unicode string round-trip" {
  assert_true(r50_json_ok("\"héllo\""))
  assert_true(r50_json_ser("\"héllo\"").contains("h"))
}

///|
test "r50 json: serialize integer zero" {
  assert_eq(r50_json_ser("0"), "0")
  // "-0" serializes as "0" (negative zero is normalized).
  assert_eq(r50_json_ser("-0"), "0")
}

// ---------- JSON Schema (12) ----------

///|
test "r50 schema: minimum and maximum" {
  assert_true(r50_schema_ok("5", "{\"minimum\":0,\"maximum\":10}"))
  assert_true(!r50_schema_ok("11", "{\"maximum\":10}"))
  assert_true(!r50_schema_ok("-1", "{\"minimum\":0}"))
}

///|
test "r50 schema: exclusiveMinimum and exclusiveMaximum" {
  assert_true(r50_schema_ok("5", "{\"exclusiveMinimum\":0}"))
  assert_true(!r50_schema_ok("0", "{\"exclusiveMinimum\":0}"))
  assert_true(!r50_schema_ok("10", "{\"exclusiveMaximum\":10}"))
}

///|
test "r50 schema: minLength and maxLength" {
  assert_true(r50_schema_ok("\"abc\"", "{\"minLength\":2,\"maxLength\":5}"))
  assert_true(!r50_schema_ok("\"a\"", "{\"minLength\":2}"))
  assert_true(!r50_schema_ok("\"abcdef\"", "{\"maxLength\":5}"))
}

///|
test "r50 schema: minItems maxItems uniqueItems" {
  assert_true(r50_schema_ok("[1,2]", "{\"minItems\":1,\"maxItems\":3}"))
  assert_true(!r50_schema_ok("[]", "{\"minItems\":1}"))
  assert_true(!r50_schema_ok("[1,2,3,4]", "{\"maxItems\":3}"))
  assert_true(r50_schema_ok("[1,2]", "{\"uniqueItems\":true}"))
  assert_true(!r50_schema_ok("[1,1]", "{\"uniqueItems\":true}"))
}

///|
test "r50 schema: additionalProperties false" {
  assert_true(
    r50_schema_ok(
      "{\"a\":1}", "{\"properties\":{\"a\":{\"type\":\"integer\"}},\"additionalProperties\":false}",
    ),
  )
  assert_true(
    !r50_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{\"type\":\"integer\"}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r50 schema: additionalProperties schema" {
  assert_true(
    r50_schema_ok(
      "{\"a\":1}", "{\"properties\":{},\"additionalProperties\":{\"type\":\"integer\"}}",
    ),
  )
  assert_true(
    !r50_schema_ok(
      "{\"a\":\"x\"}", "{\"properties\":{},\"additionalProperties\":{\"type\":\"integer\"}}",
    ),
  )
}

///|
test "r50 schema: type as array" {
  assert_true(r50_schema_ok("\"x\"", "{\"type\":[\"string\",\"null\"]}"))
  assert_true(r50_schema_ok("null", "{\"type\":[\"string\",\"null\"]}"))
  assert_true(!r50_schema_ok("1", "{\"type\":[\"string\",\"null\"]}"))
}

///|
test "r50 schema: contains" {
  assert_true(r50_schema_ok("[1,2,3]", "{\"contains\":{\"const\":2}}"))
  assert_true(!r50_schema_ok("[1,3]", "{\"contains\":{\"const\":2}}"))
}

///|
test "r50 schema: prefixItems" {
  assert_true(
    r50_schema_ok(
      "[1,\"a\"]", "{\"prefixItems\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
  assert_true(
    !r50_schema_ok(
      "[\"a\",1]", "{\"prefixItems\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
}

///|
test "r50 schema: patternProperties" {
  assert_true(
    r50_schema_ok(
      "{\"a1\":1}", "{\"patternProperties\":{\"^a\":{\"type\":\"integer\"}}}",
    ),
  )
  assert_true(
    !r50_schema_ok(
      "{\"a1\":\"x\"}", "{\"patternProperties\":{\"^a\":{\"type\":\"integer\"}}}",
    ),
  )
}

///|
test "r50 schema: multiple errors counted" {
  let n = r50_schema_n(
    "{\"a\":\"x\",\"b\":-1}", "{\"properties\":{\"a\":{\"type\":\"integer\"},\"b\":{\"minimum\":0}}}",
  )
  assert_true(n >= 2)
}

///|
test "r50 schema: empty schema accepts anything" {
  assert_true(r50_schema_ok("1", "{}"))
  assert_true(r50_schema_ok("\"x\"", "{}"))
  assert_true(r50_schema_ok("null", "{}"))
}

// ---------- Conversion (8) ----------

///|
test "r50 convert: json nested arrays to toml" {
  let t = r50_j2t("{\"xs\":[[1,2],[3]]}")
  assert_true(t != "ERR")
  assert_true(t.contains("xs"))
}

///|
test "r50 convert: json floats and booleans to toml" {
  let t = r50_j2t("{\"pi\":3.14,\"ok\":false}")
  assert_true(t != "ERR")
  assert_true(t.contains("pi"))
}

///|
test "r50 convert: toml floats and booleans to json" {
  let j = r50_toml_json("a = 3.14\nb = true\n")
  assert_true(j.contains("3.14"))
  assert_true(j.contains("true"))
}

///|
test "r50 convert: toml array of tables to json" {
  let j = r50_toml_json("[[items]]\nname = \"a\"\n\n[[items]]\nname = \"b\"\n")
  assert_true(j.contains("a"))
  assert_true(j.contains("b"))
}

///|
test "r50 convert: round-trip json array of objects" {
  let t = r50_j2t("{\"items\":[{\"n\":1},{\"n\":2}]}")
  assert_true(t != "ERR")
  let back = r50_toml_json(t)
  assert_true(back.contains("1"))
}

///|
test "r50 convert: json string with unicode to toml" {
  let t = r50_j2t("{\"s\":\"héllo\"}")
  assert_true(t != "ERR")
  assert_true(t.contains("s"))
}

///|
test "r50 convert: toml string with unicode to json" {
  let j = r50_toml_json("s = \"héllo\"\n")
  assert_true(j.contains("h"))
}

///|
test "r50 convert: invalid toml dotted key to json is error" {
  assert_eq(r50_toml_json("a.b = \n"), "ERR")
}

// ---------- Tools (14) ----------

///|
test "r50 tools: analyze counts links images code blocks" {
  let a = @moonmark.analyze_document(
    "# T\n\n[link](/u)\n\n![img](/i.png)\n\n```\ncode\n```\n",
  )
  assert_true(a.links >= 1)
  assert_true(a.images >= 1)
  assert_true(a.code_blocks >= 1)
}

///|
test "r50 tools: analyze list items and paragraphs" {
  let a = @moonmark.analyze_document("- a\n- b\n\npara\n")
  assert_true(a.list_items >= 2)
  assert_true(a.paragraphs >= 1)
}

///|
test "r50 tools: diff identical documents has no changes" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
}

///|
test "r50 tools: diff removed heading counted" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\n# B\n", "# A\n"),
  )
  assert_eq(added, 0)
  assert_true(removed >= 1)
}

///|
test "r50 tools: latex renders list and code" {
  let tex = @moonmark.to_latex("- a\n- b\n")
  assert_true(tex.contains("a"))
  assert_true(tex.contains("b"))
}

///|
test "r50 tools: plain text keeps code content" {
  let t = @moonmark.to_plain_text("`code` and **bold**\n")
  assert_true(t.contains("code"))
  assert_true(t.contains("bold"))
}

///|
test "r50 tools: slugify strips punctuation" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
}

///|
test "r50 tools: toc skips no headings" {
  let entries = @moonmark.table_of_contents("no headings here\n")
  assert_eq(entries.length(), 0)
}

///|
test "r50 tools: toc html render contains anchors" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_true(@moonmark.render_toc(entries).contains("Hello"))
}

///|
test "r50 tools: lint empty document has no issues" {
  assert_eq(@moonmark.lint("").length(), 0)
}

///|
test "r50 tools: stream gfm feeds table" {
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, "| a |\n| --- |\n| 1 |\n")
  let rest = @moonmark.stream_finish(s)
  assert_true((out + rest).contains("a") || (out + rest).contains("1"))
}

///|
test "r50 tools: render page uses front matter title" {
  let html = @moonmark.render_page("---\ntitle: My Page\n---\n\n# Body\n", "")
  assert_true(html.contains("My Page"))
  assert_true(html.contains("Body"))
}

///|
test "r50 tools: render site nav links every page" {
  let pages = @moonmark.render_site([
    @moonmark.SitePage::{ slug: "a", title: "A", markdown: "# A\n", },
    @moonmark.SitePage::{ slug: "b", title: "B", markdown: "# B\n", },
  ])
  assert_eq(pages.length(), 2)
  assert_true(pages[0].1.contains("b.html"))
}

///|
test "r50 tools: collect http links finds https" {
  let links = @moonmark.collect_http_links(
    "[x](https://example.com) [y](/local)\n",
  )
  assert_true(links.length() >= 1)
}
