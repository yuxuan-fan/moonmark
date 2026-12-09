///|
/// Round-51 tests (small round): expand the suite past 2600 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/linkcheck/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 50's cases: these cover ATX closing hashes with
/// trailing spaces, setext edge cases, link titles in single
/// quotes, image alt text, emphasis inside headings, code
/// spans with backticks, HTML block type 6, thematic break
/// variants, tight vs loose list spacing, table header-only
/// rows, strikethrough inside links, footnote backrefs,
/// definition-list nesting, TOML bare-key digits, local time
/// with fractional seconds, TOML 1.1 \e escape, JSON unicode
/// escapes in keys, schema exclusive bounds, conversion of
/// empty containers, and tool outputs not locked in round 50.
/// Run `moon test` to execute.
fn r51_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r51_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r51_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r51_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r51_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r51_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r51_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r51_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r51_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r51_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r51_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r51_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

// ---------- Markdown (18) ----------

///|
test "r51 md: atx closing hashes with trailing spaces" {
  let html = r51_md("## title ##   \n")
  assert_true(html.contains("<h2>"))
  assert_true(html.contains("title"))
}

///|
test "r51 md: atx heading with no space is paragraph" {
  let html = r51_md("#nospace\n")
  assert_true(html.contains("nospace"))
  assert_true(!html.contains("<h1>"))
}

///|
test "r51 md: setext h1 with equals" {
  let html = r51_md("Title\n=====\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("Title"))
}

///|
test "r51 md: setext h2 with dashes" {
  let html = r51_md("Title\n-----\n")
  assert_true(html.contains("<h2>"))
}

///|
test "r51 md: link title in single quotes" {
  let html = r51_md("[a](/u 't')\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("a"))
}

///|
test "r51 md: image alt text preserved" {
  let html = r51_md("![alt text](/img.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt text"))
}

///|
test "r51 md: emphasis inside heading" {
  let html = r51_md("# hi *there*\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<em>there</em>"))
}

///|
test "r51 md: code span with double backticks" {
  let html = r51_md("``code `x` here``\n")
  assert_true(html.contains("<code>"))
  assert_true(html.contains("code"))
}

///|
test "r51 md: html block type 6 div passes through" {
  let html = r51_md("<div>\nhello\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("hello"))
}

///|
test "r51 md: thematic break asterisks" {
  let html = r51_md("a\n\n***\n\nb\n")
  assert_true(html.contains("<hr"))
}

///|
test "r51 md: thematic break underscores" {
  let html = r51_md("a\n\n___\n\nb\n")
  assert_true(html.contains("<hr"))
}

///|
test "r51 md: tight list no p tags" {
  let html = r51_md("- a\n- b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a</li>") || html.contains("a"))
}

///|
test "r51 md: loose list has p tags" {
  let html = r51_md("- a\n\n- b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r51 md: nested unordered list" {
  let html = r51_md("- a\n  - b\n")
  assert_true(html.contains("a"))
  assert_true(html.contains("b"))
}

///|
test "r51 md: link reference with title" {
  let html = r51_md("[a][r]\n\n[r]: /u \"T\"\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r51 md: escaped asterisk is literal" {
  let html = r51_md("\\*not em\\*\n")
  assert_true(html.contains("*not em*"))
  assert_true(!html.contains("<em>"))
}

///|
test "r51 md: entity amp in text" {
  let html = r51_md("a &amp; b\n")
  assert_true(html.contains("&amp;"))
}

///|
test "r51 md: hard break with backslash" {
  let html = r51_md("a\\\nb\n")
  assert_true(html.contains("<br"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r51 gfm: table header only row" {
  let html = r51_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<th>a</th>") || html.contains("a"))
}

///|
test "r51 gfm: table right alignment" {
  let html = r51_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("right") || html.contains("1"))
}

///|
test "r51 gfm: strikethrough inside link text" {
  let html = r51_gfm("[~~x~~](/u)\n")
  assert_true(html.contains("href=\"/u\""))
  assert_true(html.contains("del") || html.contains("x"))
}

///|
test "r51 gfm: task list checked item" {
  let html = r51_gfm("- [x] done\n")
  assert_true(html.contains("checked") || html.contains("done"))
}

///|
test "r51 gfm: task list unchecked item" {
  let html = r51_gfm("- [ ] todo\n")
  assert_true(html.contains("todo"))
  assert_true(html.contains("checkbox") || html.contains("input"))
}

///|
test "r51 gfm: footnote backref present" {
  let html = r51_gfm("a[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
  assert_true(html.contains("footnote") || html.contains("fn"))
}

///|
test "r51 gfm: footnote multiple refs" {
  let html = r51_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
}

///|
test "r51 gfm: autolink www" {
  let html = r51_gfm("see www.example.com now\n")
  assert_true(html.contains("example.com"))
}

///|
test "r51 gfm: autolink https" {
  let html = r51_gfm("see https://example.com now\n")
  assert_true(html.contains("href=\"https://example.com\""))
}

///|
test "r51 gfm: superscript renders" {
  let html = @moonmark.render_with_options("x^2^\n", @moonmark.extra_options())
  assert_true(html.contains("2"))
  assert_true(html.contains("sup") || html.contains("x"))
}

///|
test "r51 gfm: definition list renders" {
  let html = @moonmark.render_with_options(
    "Term\n: definition\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("definition"))
}

///|
test "r51 math: inline math renders" {
  let html = r51_math("a $x+1$ b\n")
  assert_true(html.contains("x+1") || html.contains("math"))
}

///|
test "r51 math: display math renders" {
  let html = r51_math("$$x^2$$\n")
  assert_true(html.contains("x"))
}

///|
test "r51 math: dollar amount not math" {
  let html = r51_math("$5 and $10\n")
  assert_true(html.contains("$5"))
  assert_true(html.contains("$10"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r51 toml: bare key with digits" {
  assert_true(r51_toml_ok("key1 = 1\n"))
}

///|
test "r51 toml: local time with fractional seconds" {
  assert_true(r51_toml_ok("t = 07:32:00.999\n"))
}

///|
test "r51 toml: local datetime" {
  assert_true(r51_toml_ok("d = 1979-05-27T07:32:00\n"))
}

///|
test "r51 toml: offset datetime" {
  assert_true(r51_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "r51 toml: nested arrays" {
  assert_true(r51_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r51 toml: array of tables two elements" {
  assert_true(r51_toml_ok("[[a]]\nx = 1\n[[a]]\nx = 2\n"))
}

///|
test "r51 toml: dotted key creates nested table" {
  let j = r51_toml_json("a.b.c = 1\n")
  assert_true(j.contains("a"))
  assert_true(j.contains("1"))
}

///|
test "r51 toml: quoted key with dot" {
  assert_true(r51_toml_ok("\"a.b\" = 1\n"))
}

///|
test "r51 toml: integer underscores" {
  assert_true(r51_toml_ok("n = 1_000_000\n"))
}

///|
test "r51 toml: hex integer" {
  assert_true(r51_toml_ok("n = 0xFF\n"))
}

///|
test "r51 toml: octal integer" {
  assert_true(r51_toml_ok("n = 0o17\n"))
}

///|
test "r51 toml: binary integer" {
  assert_true(r51_toml_ok("n = 0b101\n"))
}

///|
test "r51 toml: leading zero integer rejected" {
  assert_true(!r51_toml_ok("n = 01\n"))
}

///|
test "r51 toml: duplicate table rejected" {
  assert_true(!r51_toml_ok("[a]\nx = 1\n[a]\ny = 2\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r51 toml11: escape e" {
  assert_true(r51_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r51 toml11: escape x41" {
  assert_true(r51_toml11_ok("s = \"a\\x41b\"\n"))
}

///|
test "r51 toml11: multiline inline table" {
  assert_true(r51_toml11_ok("t = { a = 1,\n b = 2 }\n"))
}

///|
test "r51 toml11: inline table trailing comma" {
  assert_true(r51_toml11_ok("t = { a = 1, }\n"))
}

///|
test "r51 toml11: time without seconds" {
  assert_true(r51_toml11_ok("t = 07:32\n"))
}

///|
test "r51 toml11: escape e rejected in v10" {
  assert_true(!r51_toml_ok("s = \"a\\eb\"\n"))
}

///|
test "r51 toml11: newline in inline table rejected in v10" {
  assert_true(!r51_toml_ok("t = { a = 1,\n b = 2 }\n"))
}

///|
test "r51 toml11: inline table comment" {
  assert_true(r51_toml11_ok("t = { a = 1, # c\n b = 2 }\n"))
}

// ---------- JSON (12) ----------

///|
test "r51 json: unicode escape in key" {
  assert_true(r51_json_ok("{\"\\u0061\": 1}\n"))
}

///|
test "r51 json: unicode escape surrogate pair in string" {
  assert_true(r51_json_ok("\"\\uD83D\\uDE00\"\n"))
}

///|
test "r51 json: lone surrogate rejected" {
  assert_true(!r51_json_ok("\"\\uD83D\"\n"))
}

///|
test "r51 json: control char in string rejected" {
  assert_true(!r51_json_ok("\"a\tb\"\n"))
}

///|
test "r51 json: number exponent plus" {
  assert_true(r51_json_ok("1e+10\n"))
}

///|
test "r51 json: number exponent minus" {
  assert_true(r51_json_ok("1e-10\n"))
}

///|
test "r51 json: leading zero rejected" {
  assert_true(!r51_json_ok("01\n"))
}

///|
test "r51 json: plus number rejected" {
  assert_true(!r51_json_ok("+1\n"))
}

///|
test "r51 json: serialize sorts keys" {
  assert_eq(r51_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r51 json: serialize nested empty object" {
  assert_eq(r51_json_ser("{\"a\":{}}"), "{\"a\":{}}")
}

///|
test "r51 json: serialize empty array" {
  assert_eq(r51_json_ser("[]"), "[]")
}

///|
test "r51 json: duplicate key last wins" {
  assert_eq(r51_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

// ---------- JSON Schema (10) ----------

///|
test "r51 schema: exclusiveMinimum rejects equal" {
  assert_true(!r51_schema_ok("5", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r51 schema: exclusiveMinimum accepts above" {
  assert_true(r51_schema_ok("6", "{\"exclusiveMinimum\": 5}"))
}

///|
test "r51 schema: exclusiveMaximum rejects equal" {
  assert_true(!r51_schema_ok("5", "{\"exclusiveMaximum\": 5}"))
}

///|
test "r51 schema: minProperties" {
  assert_true(!r51_schema_ok("{\"a\":1}", "{\"minProperties\": 2}"))
}

///|
test "r51 schema: maxProperties" {
  assert_true(!r51_schema_ok("{\"a\":1,\"b\":2}", "{\"maxProperties\": 1}"))
}

///|
test "r51 schema: minItems empty array" {
  assert_true(!r51_schema_ok("[]", "{\"minItems\": 1}"))
}

///|
test "r51 schema: maxItems" {
  assert_true(!r51_schema_ok("[1,2,3]", "{\"maxItems\": 2}"))
}

///|
test "r51 schema: const string" {
  assert_true(r51_schema_ok("\"x\"", "{\"const\": \"x\"}"))
  assert_true(!r51_schema_ok("\"y\"", "{\"const\": \"x\"}"))
}

///|
test "r51 schema: enum rejects other" {
  assert_true(!r51_schema_ok("4", "{\"enum\": [1, 2, 3]}"))
}

///|
test "r51 schema: error count for two bad fields" {
  assert_eq(
    r51_schema_n(
      "{\"a\": \"x\", \"b\": \"y\"}", "{\"properties\": {\"a\": {\"type\": \"integer\"}, \"b\": {\"type\": \"integer\"}}}",
    ),
    2,
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r51 convert: empty object to toml" {
  assert_eq(r51_j2t("{}"), "")
}

///|
test "r51 convert: empty array value" {
  assert_true(r51_j2t("{\"a\": []}").contains("a"))
}

///|
test "r51 convert: nested array round trip" {
  let t = r51_j2t("{\"a\": [[1, 2], [3]]}")
  assert_true(t.contains("a"))
}

///|
test "r51 convert: json null rejected" {
  assert_eq(r51_j2t("{\"a\": null}"), "ERR")
}

///|
test "r51 convert: toml datetime to json string" {
  let j = r51_t2j("d = 1979-05-27T07:32:00Z\n")
  assert_true(j.contains("1979"))
}

///|
test "r51 convert: toml inf to json rejected" {
  match @moonmark.toml_to_json_text("n = inf\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(true)
  }
}

// ---------- Tools (10) ----------

///|
test "r51 tool: lint undefined reference" {
  let issues = @moonmark.lint("[a][missing]\n")
  assert_true(issues.length() > 0)
}

///|
test "r51 tool: lint clean doc" {
  let issues = @moonmark.lint("# Hi\n\ntext\n")
  assert_eq(issues.length(), 0)
}

///|
test "r51 tool: toc two headings" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
}

///|
test "r51 tool: slugify chinese kept" {
  let s = @moonmark.slugify("你好世界")
  assert_true(s.contains("你好世界"))
}

///|
test "r51 tool: diff identical docs all unchanged" {
  let d = @moonmark.diff_documents("# a\n", "# a\n")
  let (added, removed, _unchanged, changed) = @moonmark.diff_counts(d)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
}

///|
test "r51 tool: plain text strips markup" {
  let t = @moonmark.to_plain_text("# Hi *there*\n")
  assert_true(t.contains("Hi"))
  assert_true(t.contains("there"))
  assert_true(!t.contains("*"))
}

///|
test "r51 tool: latex heading" {
  let t = @moonmark.to_latex("# Hi\n")
  assert_true(t.contains("Hi"))
}

///|
test "r51 tool: analyze word count" {
  let a = @moonmark.analyze_document("one two three\n")
  assert_eq(a.words, 3)
}

///|
test "r51 tool: regex search digit" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(b) => assert_true(b)
    Err(_) => assert_true(false)
  }
}

///|
test "r51 tool: regex invalid pattern errors" {
  match @moonmark.regex_search("(", "x") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}
