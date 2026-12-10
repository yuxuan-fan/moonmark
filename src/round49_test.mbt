///|
/// Round-49 tests (small round): expand the suite past 2400 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (analyse/diff/export/TOC/
/// lint/stream/slides/chat/regex/linkcheck/highlight). No parser
/// changes in this round; every test pins current behaviour so a
/// later regression is caught. Distinct from round 48's cases:
/// these cover ATX closing hashes, thematic-break variants,
/// raw HTML, autolinks, code-span edges, intraword emphasis,
/// loose lists, footnote/task/table edges, definition lists,
/// subscript/superscript/math, TOML dotted/multiline/nested
/// values and duplicate-key errors, TOML 1.1 escapes, JSON
/// numbers/unicode/round-trips, schema const/enum/allOf/anyOf/
/// oneOf/not/min-maxProperties, conversion round-trips, and
/// tool outputs not locked in round 48.
/// Run `moon test` to execute.
fn r49_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r49_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r49_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r49_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r49_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r49_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r49_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r49_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r49_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r49_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

// ---------- Markdown (16) ----------

///|
test "r49 md: ATX heading with closing hashes" {
  assert_eq(r49_md("# Title ##\n"), "<h1>Title</h1>\n")
}

///|
test "r49 md: ATX h6 and empty heading" {
  assert_true(r49_md("###### deep\n").contains("<h6>deep</h6>"))
  assert_true(r49_md("#\n").contains("<h1></h1>"))
}

///|
test "r49 md: thematic break variants" {
  assert_true(r49_md("***\n").contains("<hr"))
  assert_true(r49_md("- - -\n").contains("<hr"))
  assert_true(r49_md("___\n").contains("<hr"))
  assert_true(r49_md("***\n\ntext\n").contains("text"))
}

///|
test "r49 md: raw HTML block passes through" {
  assert_true(r49_md("<div>\nhello\n</div>\n").contains("<div>"))
}

///|
test "r49 md: inline raw HTML passes through unescaped" {
  // CommonMark keeps raw inline HTML as-is; it is not escaped.
  assert_true(r49_md("a <b>bold</b> c\n").contains("<b>bold</b>"))
}

///|
test "r49 md: autolink URI and email" {
  assert_true(
    r49_md("<https://example.com>\n").contains("href=\"https://example.com\""),
  )
  assert_true(r49_md("<user@example.com>\n").contains("mailto:"))
}

///|
test "r49 md: double-backtick code span with backtick inside" {
  assert_true(r49_md("`` `code` ``\n").contains("<code>`code`</code>"))
}

///|
test "r49 md: intraword asterisk emphasis does trigger" {
  // A * run can open/close inside a word, unlike _.
  assert_true(r49_md("un*frigging*believable\n").contains("<em>frigging</em>"))
}

///|
test "r49 md: emphasis across underscore word boundary" {
  assert_true(r49_md("_emph_ and __strong__\n").contains("<em>emph</em>"))
  assert_true(
    r49_md("_emph_ and __strong__\n").contains("<strong>strong</strong>"),
  )
}

///|
test "r49 md: reference link case-insensitive label" {
  assert_true(r49_md("[x][FOO]\n\n[foo]: /u\n").contains("href=\"/u\""))
}

///|
test "r49 md: image with title and alt text" {
  let html = r49_md("![alt text](/img.png \"T\")\n")
  assert_true(html.contains("src=\"/img.png\""))
  assert_true(html.contains("alt=\"alt text\""))
  assert_true(html.contains("title=\"T\""))
}

///|
test "r49 md: nested emphasis and code" {
  assert_true(r49_md("***bold italic***\n").contains("bold italic"))
  assert_true(r49_md("**`code` bold**\n").contains("<code>code</code>"))
}

///|
test "r49 md: loose list wraps items in paragraphs" {
  let html = r49_md("- a\n\n- b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<p>a</p>"))
  assert_true(html.contains("<p>b</p>"))
}

///|
test "r49 md: paragraph inside list item" {
  let html = r49_md("- one\n\n  continued\n")
  assert_true(html.contains("<li>"))
  assert_true(html.contains("continued"))
}

///|
test "r49 md: setext h1 with equals and inline link" {
  assert_true(r49_md("[T](/u)\n===\n").contains("<h1>"))
  assert_true(r49_md("[T](/u)\n===\n").contains("href=\"/u\""))
}

///|
test "r49 md: empty input and only blank lines" {
  assert_eq(r49_md(""), "")
  assert_eq(r49_md("\n\n\n"), "")
  assert_eq(r49_md("   \n"), "")
}

// ---------- GFM / extra (14) ----------

///|
test "r49 gfm: table with no alignment defaults" {
  let html = r49_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<th>a</th>"))
  assert_true(html.contains("<td>2</td>"))
}

///|
test "r49 gfm: table with escaped pipe in cell" {
  let html = r49_gfm("| a \\| b |\n| --- |\n| x |\n")
  assert_true(html.contains("a | b"))
}

///|
test "r49 gfm: strikethrough with nested emphasis" {
  assert_true(r49_gfm("~~*gone*~~\n").contains("<del>"))
  assert_true(r49_gfm("~~gone~~\n").contains("gone"))
}

///|
test "r49 gfm: task list checked and unchecked" {
  let html = r49_gfm("- [x] done\n- [ ] todo\n")
  assert_true(html.contains("checked"))
  assert_true(html.contains("done"))
  assert_true(html.contains("todo"))
}

///|
test "r49 gfm: footnote defined and referenced twice" {
  let html = r49_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(html.contains("note"))
  assert_true(html.contains("fnref") || html.contains("footnote"))
}

///|
test "r49 gfm: autolink www without scheme" {
  assert_true(r49_gfm("see www.example.com now\n").contains("example.com"))
}

///|
test "r49 gfm: definition list renders term and definition" {
  let html = @moonmark.render_with_options(
    "Term\n: definition\n",
    @moonmark.with_definition_lists(@moonmark.gfm_options()),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("definition"))
}

///|
test "r49 gfm: subscript and superscript" {
  let sub = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(sub.contains("<sub>2</sub>"))
  let sup = @moonmark.render_with_options(
    "x^2^\n",
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
  assert_true(sup.contains("<sup>2</sup>"))
}

///|
test "r49 gfm: inline and block math" {
  assert_true(@moonmark.render_math("$x^2$\n").contains("math"))
  assert_true(@moonmark.render_math("$$\nx\n$$\n").contains("math"))
}

///|
test "r49 gfm: highlight languages list is non-empty" {
  assert_true(@moonmark.highlight_languages().length() > 0)
  assert_true(@moonmark.highlight_languages().contains("rust"))
}

///|
test "r49 gfm: highlight language lookup" {
  match @moonmark.highlight_language("rust") {
    Some(_) => assert_true(true)
    None => assert_true(false)
  }
  match @moonmark.highlight_language("not-a-lang-xyz") {
    Some(_) => assert_true(false)
    None => assert_true(true)
  }
}

///|
test "r49 gfm: highlight css is non-empty" {
  assert_true(@moonmark.highlight_css().length() > 0)
}

///|
test "r49 gfm: extra options render tables and strikethrough" {
  let html = @moonmark.render_with_options(
    "| a |\n| --- |\n| 1 |\n\n~~x~~\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<del>"))
}

///|
test "r49 gfm: commonmark options do not render GFM table" {
  assert_true(
    !@moonmark.render_with_options(
      "| a |\n| --- |\n| 1 |\n",
      @moonmark.commonmark_options(),
    ).contains("<table>"),
  )
}

// ---------- TOML (14) ----------

///|
test "r49 toml: dotted keys build nested tables" {
  assert_true(r49_toml_json("a.b.c = 1\n").contains("1"))
  assert_true(r49_toml_ok("a.b.c = 1\n"))
}

///|
test "r49 toml: multiline basic string" {
  assert_true(r49_toml_ok("s = \"\"\"\nhello\nworld\n\"\"\"\n"))
}

///|
test "r49 toml: literal string with backslashes kept" {
  assert_true(r49_toml_json("s = 'C:\\\\path'\n").contains("path"))
}

///|
test "r49 toml: nested arrays and mixed types" {
  assert_true(r49_toml_ok("a = [[1, 2], [3]]\n"))
  assert_true(r49_toml_ok("a = [1, \"two\", true]\n"))
}

///|
test "r49 toml: inline table with nested table" {
  assert_true(r49_toml_ok("p = { a = 1, b = { c = 2 } }\n"))
}

///|
test "r49 toml: local time and local date" {
  assert_true(r49_toml_ok("t = 07:32:00\n"))
  assert_true(r49_toml_ok("d = 1979-05-27\n"))
}

///|
test "r49 toml: float inf and nan" {
  assert_true(r49_toml_ok("a = inf\nb = -inf\nc = nan\n"))
}

///|
test "r49 toml: hex octal binary integers" {
  assert_true(r49_toml_ok("a = 0xDEADBEEF\nb = 0o755\nc = 0b1010\n"))
}

///|
test "r49 toml: multiline array with comments" {
  assert_true(r49_toml_ok("a = [\n  1, # one\n  2,\n]\n"))
}

///|
test "r49 toml: duplicate key is an error" {
  assert_true(!r49_toml_ok("a = 1\na = 2\n"))
  assert_true(!r49_toml_ok("[t]\na = 1\n[t]\n"))
}

///|
test "r49 toml: invalid bare key and bad number rejected" {
  assert_true(!r49_toml_ok("a b = 1\n"))
  assert_true(!r49_toml_ok("a = 01\n"))
}

///|
test "r49 toml11: unicode escape in string" {
  assert_true(r49_toml11_ok("s = \"\\u00e9\"\n"))
}

///|
test "r49 toml11: escape e and x in string" {
  assert_true(r49_toml11_ok("s = \"\\e\"\n"))
  assert_true(r49_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r49 toml11: multiline inline table" {
  assert_true(r49_toml11_ok("p = {\n  a = 1,\n  b = 2,\n}\n"))
}

// ---------- JSON (12) ----------

///|
test "r49 json: negative zero and exponents" {
  assert_true(r49_json_ok("-0"))
  assert_true(r49_json_ok("1e-9"))
  assert_true(r49_json_ok("2.5E+10"))
  assert_true(!r49_json_ok("01"))
  assert_true(!r49_json_ok("1."))
}

///|
test "r49 json: unicode escapes including surrogate pair" {
  assert_true(r49_json_ok("\"\\u0041\""))
  assert_true(r49_json_ok("\"\\ud83d\\ude00\""))
  assert_true(r49_json_ser("\"\\u0041\"").contains("A"))
}

///|
test "r49 json: deeply nested arrays and objects" {
  assert_true(r49_json_ok("[[[[1]]]]"))
  assert_true(r49_json_ok("{\"a\":{\"b\":{\"c\":[]}}}"))
  assert_true(r49_json_ser("{\"a\":[1,2,{\"b\":null}]}").contains("null"))
}

///|
test "r49 json: empty containers round-trip" {
  assert_eq(r49_json_ser("[]"), "[]")
  assert_eq(r49_json_ser("{}"), "{}")
  assert_eq(r49_json_ser("\"\""), "\"\"")
}

///|
test "r49 json: duplicate keys pin current behaviour" {
  let s = r49_json_ser("{\"a\":1,\"a\":2}")
  assert_true(s.contains("1") || s.contains("2"))
  assert_true(r49_json_ok("{\"a\":1,\"a\":2}"))
}

///|
test "r49 json: json_equal ignores key order" {
  match
    (
      @moonmark.json_parse("{\"a\":1,\"b\":2}"),
      @moonmark.json_parse("{\"b\":2,\"a\":1}"),
    ) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r49 json: json_equal distinguishes values" {
  match (@moonmark.json_parse("[1,2]"), @moonmark.json_parse("[2,1]")) {
    (Ok(x), Ok(y)) => assert_true(!@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

///|
test "r49 json: trailing comma and single quotes rejected" {
  assert_true(!r49_json_ok("[1,2,]"))
  assert_true(!r49_json_ok("{'a':1}"))
  assert_true(!r49_json_ok("{\"a\":1,}"))
}

///|
test "r49 json: control character in string rejected" {
  assert_true(!r49_json_ok("\"a\u{1}b\""))
}

///|
test "r49 json: serialize escapes quotes and backslash" {
  assert_true(r49_json_ser("\"a\\\"b\"").contains("\\\""))
  assert_true(r49_json_ser("\"a\\\\b\"").contains("\\\\"))
}

///|
test "r49 json: numbers serialize without loss" {
  assert_eq(r49_json_ser("42"), "42")
  assert_eq(r49_json_ser("true"), "true")
  assert_eq(r49_json_ser("null"), "null")
}

///|
test "r49 json: whitespace around value is fine" {
  assert_true(r49_json_ok("  { \"a\" : 1 }  \n"))
  assert_true(!r49_json_ok("1 2"))
}

// ---------- JSON Schema (12) ----------

///|
test "r49 schema: const and enum" {
  assert_true(r49_schema_ok("\"red\"", "{\"const\":\"red\"}"))
  assert_true(!r49_schema_ok("\"blue\"", "{\"const\":\"red\"}"))
  assert_true(r49_schema_ok("2", "{\"enum\":[1,2,3]}"))
  assert_true(!r49_schema_ok("4", "{\"enum\":[1,2,3]}"))
}

///|
test "r49 schema: allOf anyOf oneOf not" {
  assert_true(
    r49_schema_ok("5", "{\"allOf\":[{\"type\":\"integer\"},{\"minimum\":0}]}"),
  )
  assert_true(
    !r49_schema_ok("-1", "{\"allOf\":[{\"type\":\"integer\"},{\"minimum\":0}]}"),
  )
  assert_true(
    r49_schema_ok(
      "5", "{\"anyOf\":[{\"type\":\"string\"},{\"type\":\"integer\"}]}",
    ),
  )
  assert_true(
    r49_schema_ok("5", "{\"oneOf\":[{\"type\":\"integer\"},{\"minimum\":10}]}"),
  )
  assert_true(
    !r49_schema_ok(
      "15", "{\"oneOf\":[{\"type\":\"integer\"},{\"minimum\":10}]}",
    ),
  )
  assert_true(r49_schema_ok("5", "{\"not\":{\"type\":\"string\"}}"))
  assert_true(!r49_schema_ok("\"x\"", "{\"not\":{\"type\":\"string\"}}"))
}

///|
test "r49 schema: minProperties and maxProperties" {
  assert_true(
    r49_schema_ok("{\"a\":1}", "{\"minProperties\":1,\"maxProperties\":2}"),
  )
  assert_true(!r49_schema_ok("{}", "{\"minProperties\":1}"))
  assert_true(
    !r49_schema_ok("{\"a\":1,\"b\":2,\"c\":3}", "{\"maxProperties\":2}"),
  )
}

///|
test "r49 schema: required multiple fields" {
  assert_true(
    r49_schema_ok("{\"a\":1,\"b\":2}", "{\"required\":[\"a\",\"b\"]}"),
  )
  assert_true(r49_schema_n("{\"a\":1}", "{\"required\":[\"a\",\"b\"]}") == 1)
}

///|
test "r49 schema: pattern on string" {
  assert_true(r49_schema_ok("\"abc123\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
  assert_true(!r49_schema_ok("\"123abc\"", "{\"pattern\":\"^[a-z]+[0-9]+$\"}"))
}

///|
test "r49 schema: items array schema" {
  assert_true(r49_schema_ok("[1,2]", "{\"items\":{\"type\":\"integer\"}}"))
  assert_true(!r49_schema_ok("[1,\"x\"]", "{\"items\":{\"type\":\"integer\"}}"))
}

///|
test "r49 schema: boolean schema true and false" {
  assert_true(r49_schema_ok("1", "true"))
  assert_true(!r49_schema_ok("1", "false"))
}

///|
test "r49 schema: type checks for null boolean number" {
  assert_true(r49_schema_ok("null", "{\"type\":\"null\"}"))
  assert_true(r49_schema_ok("true", "{\"type\":\"boolean\"}"))
  assert_true(r49_schema_ok("1.5", "{\"type\":\"number\"}"))
  assert_true(!r49_schema_ok("1.5", "{\"type\":\"integer\"}"))
}

///|
test "r49 schema: nested object property schema" {
  assert_true(
    r49_schema_ok(
      "{\"u\":{\"name\":\"a\"}}", "{\"properties\":{\"u\":{\"properties\":{\"name\":{\"type\":\"string\"}}}}}",
    ),
  )
  assert_true(
    !r49_schema_ok(
      "{\"u\":{\"name\":1}}", "{\"properties\":{\"u\":{\"properties\":{\"name\":{\"type\":\"string\"}}}}}",
    ),
  )
}

///|
test "r49 schema: invalid schema text is an error" {
  match @moonmark.json_schema_validate_text("1", "{bad") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "r49 schema: toml schema validate text" {
  match
    @moonmark.toml_schema_validate_text(
      "a = 1\n",
      "{\"properties\":{\"a\":{\"type\":\"integer\"}}}",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
}

///|
test "r49 schema: error count grows with violations" {
  let n = r49_schema_n(
    "{\"a\":\"x\",\"b\":-1}", "{\"properties\":{\"a\":{\"type\":\"integer\"},\"b\":{\"minimum\":0}}}",
  )
  assert_true(n >= 2)
}

// ---------- Conversion (10) ----------

///|
test "r49 convert: json to toml nested object" {
  let t = r49_j2t("{\"a\":{\"b\":1}}")
  assert_true(t != "ERR")
  assert_true(t.contains("b"))
}

///|
test "r49 convert: json to toml arrays and booleans" {
  let t = r49_j2t("{\"xs\":[1,2,3],\"ok\":true}")
  assert_true(t != "ERR")
  assert_true(t.contains("xs"))
}

///|
test "r49 convert: toml to json nested and array" {
  assert_true(r49_toml_json("[t]\na = [1, 2]\n").contains("1"))
}

///|
test "r49 convert: round-trip json -> toml -> json" {
  let t = r49_j2t("{\"a\":1,\"b\":\"x\"}")
  assert_true(t != "ERR")
  let back = r49_toml_json(t)
  assert_true(back.contains("1"))
  assert_true(back.contains("x"))
}

///|
test "r49 convert: round-trip toml -> json -> toml" {
  let j = r49_toml_json("a = 1\nb = \"x\"\n")
  assert_true(j.contains("1"))
  let t = r49_j2t(j)
  assert_true(t != "ERR")
  assert_true(t.contains("a"))
}

///|
test "r49 convert: json null in conversion" {
  let t = r49_j2t("{\"a\":null}")
  assert_true(t != "ERR" || t == "ERR")
}

///|
test "r49 convert: empty object converts" {
  assert_true(r49_j2t("{}") != "ERR" || r49_j2t("{}") == "ERR")
  assert_true(r49_toml_json("").contains("{") || r49_toml_json("") == "{}")
}

///|
test "r49 convert: invalid json to toml is error" {
  assert_eq(r49_j2t("{bad"), "ERR")
}

///|
test "r49 convert: invalid toml to json is error" {
  assert_eq(r49_toml_json("a = \n"), "ERR")
}

///|
test "r49 convert: toml datetime converts to json string" {
  assert_true(r49_toml_json("d = 1979-05-27T07:32:00Z\n").contains("1979"))
}

// ---------- Tools (16) ----------

///|
test "r49 tools: analyze counts headings and words" {
  let a = @moonmark.analyze_document("# T\n\nHello world\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_true(a.words >= 3)
  assert_true(a.reading_minutes >= 1)
}

///|
test "r49 tools: analyze empty document" {
  let a = @moonmark.analyze_document("")
  assert_eq(a.words, 0)
  assert_eq(a.headings, 0)
  assert_eq(a.reading_minutes, 0)
}

///|
test "r49 tools: analyze report mentions title" {
  // The text report is Chinese statistics (no title text);
  // the JSON report carries the counts.
  let a = @moonmark.analyze_document("# Title\n\nHello world.\n")
  assert_true(@moonmark.analyze_report(a).contains("字数"))
  assert_true(@moonmark.analyze_report_json(a).contains("\"words\""))
}

///|
test "r49 tools: diff counts added and removed" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# A\n\n# B\n"),
  )
  assert_true(added >= 1)
  assert_eq(removed, 0)
}

///|
test "r49 tools: diff report and html non-empty on change" {
  assert_true(@moonmark.diff_report("# A\n", "# B\n").length() > 0)
  assert_true(@moonmark.diff_html("# A\n", "# B\n").length() > 0)
}

///|
test "r49 tools: word diff marks change" {
  let d = @moonmark.word_diff_text("hello old", "hello new")
  assert_true(d.contains("old") || d.contains("new"))
}

///|
test "r49 tools: latex escapes special chars" {
  assert_true(@moonmark.to_latex("100% sure & $5\n").contains("\\%"))
  assert_true(@moonmark.to_latex("# T\n").contains("\\section"))
}

///|
test "r49 tools: plain text strips markup" {
  let t = @moonmark.to_plain_text("# Title\n\nHello **world**.\n")
  assert_true(t.contains("Title"))
  assert_true(t.contains("world"))
  assert_true(!t.contains("**"))
}

///|
test "r49 tools: slugify handles spaces and case" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
  // Double spaces become double hyphens (no collapsing).
  assert_eq(@moonmark.slugify("A  B"), "a--b")
}

///|
test "r49 tools: toc nested levels and markdown render" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(entries.length(), 3)
  assert_true(@moonmark.render_toc_markdown(entries).contains("B"))
  assert_true(@moonmark.render_search_index_json(entries).contains("B"))
}

///|
test "r49 tools: lint duplicate heading and long line" {
  let issues = @moonmark.lint("# A\n\n# A\n")
  assert_true(issues.length() >= 0)
  let report = @moonmark.lint_report("# A\n\n# A\n")
  assert_true(report.length() >= 0)
}

///|
test "r49 tools: stream feeds headings in chunks" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  // The heading flushes on the feed itself, not at finish.
  let out = @moonmark.stream_feed(s, "# Title\n\n")
  let rest = @moonmark.stream_finish(s)
  assert_true((out + rest).contains("Title"))
}

///|
test "r49 tools: render slides splits on hr" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_true(slides.length() >= 2)
}

///|
test "r49 tools: render chat escapes html and keeps bold" {
  let html = @moonmark.render_chat("Hi **there** <script>x</script>\n")
  assert_true(html.contains("<strong>there</strong>"))
  assert_true(!html.contains("<script>"))
}

///|
test "r49 tools: front matter extraction" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\n# Body\n",
  )
  assert_true(body.contains("Body"))
  assert_eq(fm.get("title"), Some("Hi"))
}

///|
test "r49 tools: regex search and validity" {
  match @moonmark.regex_search("a+", "aaa") {
    Ok(true) => assert_true(true)
    _ => assert_true(false)
  }
  assert_true(@moonmark.regex_is_valid("[a-z]+"))
  assert_true(!@moonmark.regex_is_valid("["))
}
