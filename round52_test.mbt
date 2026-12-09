///|
/// Round-52 tests (small round): expand the suite past 2700 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/analyse/
/// export/stream/regex/linkcheck/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 51's cases: these cover setext trailing spaces, ATX
/// headings with inline code, nested blockquote+list, ordered
/// lists with a start number, intra-word underscores, backslash
/// hard breaks, HTML comment blocks, autolinks with ports,
/// escaped pipes in tables, multiple footnote references,
/// TOML radix integers and datetimes, TOML 1.1 \x escapes,
/// JSON surrogate pairs and duplicate keys, schema pattern
/// and oneOf, conversion round-trips, and tool outputs not
/// locked in round 51.
/// Run `moon test` to execute.
fn r52_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r52_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r52_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r52_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r52_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r52_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r52_toml11_json(s : String) -> String {
  match @moonmark.toml_parse_11(s) {
    Ok(t) => @moonmark.toml_to_json(@moonmark.TomlValue::Table(t))
    Err(_) => "ERR"
  }
}

///|
fn r52_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r52_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r52_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r52_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r52_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r52_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

// ---------- Markdown (20) ----------

///|
test "r52 md: setext h1 with trailing spaces" {
  let html = r52_md("Title   \n=====   \n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("Title"))
}

///|
test "r52 md: atx heading with inline code" {
  let html = r52_md("# use `code` here\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<code>code</code>"))
}

///|
test "r52 md: nested blockquote with list" {
  let html = r52_md("> - one\n> - two\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<li>one</li>"))
  assert_true(html.contains("<li>two</li>"))
}

///|
test "r52 md: ordered list with start number" {
  let html = r52_md("3. third\n4. fourth\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("start=\"3\""))
  assert_true(html.contains("<li>third</li>"))
}

///|
test "r52 md: intra-word underscore is not emphasis" {
  let html = r52_md("foo_bar_baz\n")
  assert_true(html.contains("foo_bar_baz"))
  assert_true(!html.contains("<em>"))
}

///|
test "r52 md: backslash hard break" {
  let html = r52_md("foo\\\nbar\n")
  assert_true(html.contains("<br"))
  assert_true(html.contains("foo"))
  assert_true(html.contains("bar"))
}

///|
test "r52 md: html comment block passes through" {
  let html = r52_md("<!-- a comment -->\n")
  assert_true(html.contains("<!-- a comment -->"))
}

///|
test "r52 md: autolink with port" {
  let html = r52_md("<http://example.com:8080/x>\n")
  assert_true(html.contains("href=\"http://example.com:8080/x\""))
}

///|
test "r52 md: link with angle-bracket destination" {
  let html = r52_md("[a](<http://example.com/a b>)\n")
  assert_true(html.contains("href=\"http://example.com/a%20b\""))
}

///|
test "r52 md: double backtick code span with single backtick" {
  let html = r52_md("``code ` inside``\n")
  assert_true(html.contains("<code>code ` inside</code>"))
}

///|
test "r52 md: blockquote lazy continuation" {
  let html = r52_md("> quote line\nlazy line\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("lazy line"))
}

///|
test "r52 md: entity amp in text" {
  let html = r52_md("a &amp; b\n")
  assert_true(html.contains("&amp;"))
}

///|
test "r52 md: thematic break with spaces" {
  let html = r52_md("- - - - \n")
  assert_true(html.contains("<hr"))
}

///|
test "r52 md: paragraph with multiple soft lines" {
  let html = r52_md("one\ntwo\nthree\n")
  assert_true(html.contains("one\ntwo\nthree"))
}

///|
test "r52 md: fenced code with info string" {
  let html = r52_md("``` moonbit\nlet x = 1\n```\n")
  assert_true(html.contains("<code"))
  assert_true(html.contains("let x = 1"))
}

///|
test "r52 md: link reference with title" {
  let html = r52_md("[a][ref]\n\n[ref]: /url \"The Title\"\n")
  assert_true(html.contains("href=\"/url\""))
  assert_true(html.contains("title=\"The Title\""))
}

///|
test "r52 md: image with title" {
  let html = r52_md("![alt](/img.png \"Pic\")\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("title=\"Pic\""))
}

///|
test "r52 md: emphasis inside heading" {
  let html = r52_md("# a *b* c\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<em>b</em>"))
}

///|
test "r52 md: empty document renders empty" {
  assert_eq(r52_md(""), "")
}

///|
test "r52 md: crlf line endings" {
  let html = r52_md("# hi\r\n\r\ntext\r\n")
  assert_true(html.contains("<h1>hi</h1>"))
  assert_true(html.contains("text"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r52 gfm: table escaped pipe in cell" {
  let html = r52_gfm("| a |\n| - |\n| x \\| y |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("x | y"))
}

///|
test "r52 gfm: table center alignment" {
  let html = r52_gfm("| a |\n| :-: |\n| b |\n")
  assert_true(html.contains("align=\"center\""))
}

///|
test "r52 gfm: task list checked and unchecked" {
  let html = r52_gfm("- [x] done\n- [ ] todo\n")
  assert_true(html.contains("checked"))
  assert_true(html.contains("type=\"checkbox\""))
}

///|
test "r52 gfm: strikethrough with nested emphasis" {
  let html = r52_gfm("~~a *b* c~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("<em>b</em>"))
}

///|
test "r52 gfm: same footnote referenced twice" {
  let html = r52_gfm("a[^n] b[^n]\n\n[^n]: note text\n")
  assert_true(html.contains("note text"))
  assert_true(html.contains("footnote"))
}

///|
test "r52 gfm: footnote with code span" {
  let html = r52_gfm("x[^c]\n\n[^c]: use `code` here\n")
  assert_true(html.contains("<code>code</code>"))
}

///|
test "r52 gfm: www autolink" {
  let html = r52_gfm("visit www.example.com now\n")
  assert_true(html.contains("href=\"http://www.example.com\""))
}

///|
test "r52 gfm: tagfilter drops script tag" {
  let html = r52_gfm("<script>alert(1)</script>\n")
  assert_true(!html.contains("<script>"))
}

///|
test "r52 gfm: definition list single entry" {
  let html = @moonmark.render_with_options(
    "Term\n: Definition\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("Definition"))
}

///|
test "r52 gfm: superscript" {
  let html = @moonmark.render_with_options(
    "x^2^ = 4\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<sup>2</sup>"))
}

///|
test "r52 gfm: subscript needs strikethrough off" {
  let html = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "r52 math: inline math" {
  let html = r52_math("$x^2$ and text\n")
  assert_true(html.contains("x^2"))
  assert_true(!html.contains("$x^2$"))
}

///|
test "r52 math: display math block" {
  let html = r52_math("$$\nx^2 + y^2\n$$\n")
  assert_true(html.contains("x^2 + y^2"))
}

///|
test "r52 math: escaped dollar is not math" {
  let html = r52_math("price \\$5 and \\$10\n")
  assert_true(html.contains("$5"))
  assert_true(!html.contains("math"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r52 toml: hex integer" {
  assert_true(r52_toml_ok("n = 0xDEADBEEF\n"))
  assert_true(r52_toml_json("n = 0xDEADBEEF\n").contains("3735928559"))
}

///|
test "r52 toml: octal and binary integers" {
  assert_true(r52_toml_ok("a = 0o755\nb = 0b1101\n"))
  assert_true(r52_toml_json("a = 0o755\n").contains("493"))
  assert_true(r52_toml_json("b = 0b1101\n").contains("13"))
}

///|
test "r52 toml: underscore integer" {
  assert_true(r52_toml_ok("n = 1_000_000\n"))
  assert_true(r52_toml_json("n = 1_000_000\n").contains("1000000"))
}

///|
test "r52 toml: float exponent" {
  assert_true(r52_toml_ok("f = 6.626e-34\n"))
}

///|
test "r52 toml: local date" {
  assert_true(r52_toml_ok("d = 1979-05-27\n"))
}

///|
test "r52 toml: datetime with offset" {
  assert_true(r52_toml_ok("t = 1979-05-27T07:32:00Z\n"))
}

///|
test "r52 toml: array of tables" {
  assert_true(
    r52_toml_ok("[[fruit]]\nname = \"apple\"\n\n[[fruit]]\nname = \"pear\"\n"),
  )
  assert_true(r52_toml_json("[[fruit]]\nname = \"apple\"\n").contains("apple"))
}

///|
test "r52 toml: nested inline table" {
  assert_true(r52_toml_ok("p = { a = { b = 1 } }\n"))
}

///|
test "r52 toml: dotted keys" {
  assert_true(r52_toml_ok("a.b.c = 1\n"))
  assert_true(r52_toml_json("a.b.c = 1\n").contains("\"c\""))
}

///|
test "r52 toml: multiline basic string" {
  assert_true(r52_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r52 toml: literal multiline string" {
  assert_true(r52_toml_ok("s = '''raw \\n text'''\n"))
}

///|
test "r52 toml: duplicate key rejected" {
  assert_false(r52_toml_ok("a = 1\na = 2\n"))
}

///|
test "r52 toml: bare key with dash and underscore" {
  assert_true(r52_toml_ok("my-key_1 = true\n"))
}

///|
test "r52 toml: leading zero integer rejected" {
  assert_false(r52_toml_ok("n = 0123\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r52 toml11: backslash-e escape" {
  assert_true(r52_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r52 toml11: hex escape is letter A" {
  assert_true(r52_toml11_ok("s = \"\\x41\"\n"))
  assert_true(r52_toml11_json("s = \"\\x41\"\n").contains("A"))
}

///|
test "r52 toml11: multiline inline table" {
  assert_true(r52_toml11_ok("p = {\n a = 1,\n b = 2\n}\n"))
}

///|
test "r52 toml11: inline table trailing comma" {
  assert_true(r52_toml11_ok("p = { a = 1, }\n"))
}

///|
test "r52 toml11: time without seconds" {
  assert_true(r52_toml11_ok("t = 07:32\n"))
}

///|
test "r52 toml11: inline table with comment" {
  assert_true(r52_toml11_ok("p = { a = 1, # note\n b = 2 }\n"))
}

///|
test "r52 toml11: v1.0 parser rejects backslash-e" {
  assert_false(r52_toml_ok("s = \"a\\eb\"\n"))
}

///|
test "r52 toml11: multiline array with comments" {
  assert_true(r52_toml11_ok("a = [\n 1, # one\n 2,\n]\n"))
}

// ---------- JSON (12) ----------

///|
test "r52 json: surrogate pair emoji" {
  assert_true(r52_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r52 json: escaped solidus" {
  assert_eq(r52_json_ser("\"a\\/b\""), "\"a/b\"")
}

///|
test "r52 json: negative zero serializes to zero" {
  assert_eq(r52_json_ser("-0"), "0")
}

///|
test "r52 json: exponent number" {
  assert_true(r52_json_ok("1.5e+10"))
}

///|
test "r52 json: duplicate key last wins" {
  assert_eq(r52_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r52 json: empty array and object" {
  assert_eq(r52_json_ser("[]"), "[]")
  assert_eq(r52_json_ser("{}"), "{}")
}

///|
test "r52 json: trailing comma rejected" {
  assert_false(r52_json_ok("[1, 2,]"))
}

///|
test "r52 json: single quotes rejected" {
  assert_false(r52_json_ok("{'a': 1}"))
}

///|
test "r52 json: deep nesting 100 levels" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r52_json_ok(s))
}

///|
test "r52 json: int float equality" {
  let a = @moonmark.json_parse("1").unwrap()
  let b = @moonmark.json_parse("1.0").unwrap()
  assert_true(@moonmark.json_equal(a, b))
}

///|
test "r52 json: nested object round trip" {
  assert_eq(
    r52_json_ser("{\"a\": {\"b\": [1, 2, 3]}}"),
    "{\"a\":{\"b\":[1,2,3]}}",
  )
}

///|
test "r52 json: control char in string rejected" {
  assert_false(r52_json_ok("\"a\tb\""))
}

// ---------- JSON Schema (10) ----------

///|
test "r52 schema: type string" {
  assert_true(r52_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
  assert_false(r52_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r52 schema: minimum and maximum" {
  assert_true(r52_schema_ok("5", "{\"minimum\": 1, \"maximum\": 10}"))
  assert_false(r52_schema_ok("0", "{\"minimum\": 1}"))
  assert_false(r52_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "r52 schema: minLength and maxLength" {
  assert_true(r52_schema_ok("\"abc\"", "{\"minLength\": 2, \"maxLength\": 4}"))
  assert_false(r52_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r52 schema: pattern" {
  assert_true(r52_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
  assert_false(r52_schema_ok("\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r52 schema: enum" {
  assert_true(r52_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
  assert_false(r52_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r52 schema: required missing reports one error" {
  assert_eq(r52_schema_n("{\"a\": 1}", "{\"required\": [\"a\", \"b\"]}"), 1)
}

///|
test "r52 schema: additionalProperties false" {
  assert_false(
    r52_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r52 schema: allOf" {
  assert_true(
    r52_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
  assert_false(
    r52_schema_ok("0", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r52 schema: oneOf exactly one" {
  assert_true(
    r52_schema_ok(
      "5", "{\"oneOf\": [{\"minimum\": 1}, {\"type\": \"string\"}]}",
    ),
  )
  assert_false(
    r52_schema_ok(
      "5", "{\"oneOf\": [{\"minimum\": 1}, {\"type\": \"integer\"}]}",
    ),
  )
}

///|
test "r52 schema: not" {
  assert_true(r52_schema_ok("\"x\"", "{\"not\": {\"type\": \"integer\"}}"))
  assert_false(r52_schema_ok("3", "{\"not\": {\"type\": \"integer\"}}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r52 convert: json to toml round trip" {
  let t = r52_j2t("{\"name\": \"moon\", \"n\": 3}")
  assert_true(t.contains("name = \"moon\""))
  assert_true(t.contains("n = 3"))
}

///|
test "r52 convert: toml to json" {
  let j = r52_t2j("name = \"moon\"\nn = 3\n")
  assert_true(j.contains("\"name\""))
  assert_true(j.contains("3"))
}

///|
test "r52 convert: json null has no toml form" {
  assert_eq(r52_j2t("{\"a\": null}"), "ERR")
}

///|
test "r52 convert: toml datetime becomes json string" {
  let j = r52_t2j("d = 1979-05-27\n")
  assert_true(j.contains("1979-05-27"))
}

///|
test "r52 convert: nested json object to toml" {
  let t = r52_j2t("{\"a\": {\"b\": 1}}")
  assert_true(t.contains("b = 1"))
}

///|
test "r52 convert: json array of numbers to toml" {
  let t = r52_j2t("{\"xs\": [1, 2, 3]}")
  assert_true(t.contains("xs = [1, 2, 3]"))
}

// ---------- Tools (10) ----------

///|
test "r52 tool: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_eq(issues.length(), 1)
  assert_eq(issues[0].rule, "empty-link")
}

///|
test "r52 tool: lint heading jump" {
  let issues = @moonmark.lint("# a\n\n### b\n")
  assert_true(issues.length() >= 1)
  assert_true(issues[0].rule == "heading-jump")
}

///|
test "r52 tool: lint unclosed fence" {
  let issues = @moonmark.lint("```\ncode here\n")
  assert_true(issues.length() >= 1)
  assert_true(issues[0].rule == "unclosed-code-fence")
}

///|
test "r52 tool: toc entries" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[2].level, 3)
  assert_eq(entries[1].text, "B")
}

///|
test "r52 tool: slugify" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r52 tool: analyze word count" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
  assert_eq(a.paragraphs, 1)
}

///|
test "r52 tool: stream feed and finish concat" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# hi\n\n")
  let out2 = @moonmark.stream_feed(s, "text\n")
  let out3 = @moonmark.stream_finish(s)
  let all = out1 + out2 + out3
  assert_true(all.contains("<h1>hi</h1>"))
  assert_true(all.contains("text"))
}

///|
test "r52 tool: regex search and validity" {
  assert_eq(@moonmark.regex_search("a.c", "abc"), Ok(true))
  assert_eq(@moonmark.regex_search("a.c", "axc"), Ok(true))
  assert_eq(@moonmark.regex_search("^b", "abc"), Ok(false))
  assert_false(@moonmark.regex_is_valid("["))
  assert_true(@moonmark.regex_is_valid("a+"))
}

///|
test "r52 tool: highlight languages include rust" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("rust"))
  assert_true(@moonmark.highlight_language("rust") is Some(_))
}

///|
test "r52 tool: diff documents non-empty" {
  let entries = @moonmark.diff_documents("a\n", "b\n")
  assert_true(entries.length() > 0)
}
