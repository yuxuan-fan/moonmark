///|
/// Round-67 tests (small round): expand the suite past 4200 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/search/diff/
/// stream/regex/highlight/front matter/chat/slides/analyse).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 66's cases: heading/setext/code/link-reference
/// edges, GFM alignment/footnote-reuse/deflist/subscript,
/// TOML dates/multiline strings/arrays, JSON numbers and
/// duplicate keys, schema length/array/object constraints,
/// conversion of arrays/datetimes, and tool coverage.

///|

///|
fn r67_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r67_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r67_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r67_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r67_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r67_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r67_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r67_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r67_toml_ser(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_serialize(t)
    Err(_) => "ERR"
  }
}

///|
fn r67_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r67_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r67_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r67_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r67_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r67_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r67_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

// ---------- Markdown (18) ----------

///|
test "r67 md: h2 exact" {
  assert_eq(r67_md("## Sub\n"), "<h2>Sub</h2>\n")
}

///|
test "r67 md: h3 exact" {
  assert_eq(r67_md("### Deep\n"), "<h3>Deep</h3>\n")
}

///|
test "r67 md: h6 exact" {
  assert_eq(r67_md("###### Tiny\n"), "<h6>Tiny</h6>\n")
}

///|
test "r67 md: seven hashes is paragraph" {
  assert_eq(r67_md("####### Not a heading\n"), "<p>####### Not a heading</p>\n")
}

///|
test "r67 md: atx closing hashes stripped" {
  assert_eq(r67_md("# Title ##\n"), "<h1>Title</h1>\n")
}

///|
test "r67 md: setext h2 trailing spaces" {
  assert_eq(r67_md("Title  \n---\n"), "<h2>Title</h2>\n")
}

///|
test "r67 md: hr star variant" {
  assert_eq(r67_md("***\n"), "<hr />\n")
}

///|
test "r67 md: hr underscore variant" {
  assert_eq(r67_md("___\n"), "<hr />\n")
}

///|
test "r67 md: empty doc renders empty" {
  assert_eq(r67_md(""), "")
}

///|
test "r67 md: blank doc renders empty" {
  assert_eq(r67_md("\n\n"), "")
}

///|
test "r67 md: crlf line endings" {
  assert_eq(r67_md("# A\r\n\r\nB\r\n"), "<h1>A</h1>\n<p>B</p>\n")
}

///|
test "r67 md: nested blockquote" {
  let out = r67_md("> outer\n> > inner\n")
  assert_true(r67_contains(out, "<blockquote>"))
  assert_true(r67_contains(out, "inner"))
}

///|
test "r67 md: indented code block" {
  assert_eq(r67_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r67 md: double backtick code span" {
  assert_eq(r67_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r67 md: shortcut reference link" {
  assert_eq(
    r67_md("[ref]\n\n[ref]: http://x\n"),
    "<p><a href=\"http://x\">ref</a></p>\n",
  )
}

///|
test "r67 md: collapsed reference link" {
  assert_eq(
    r67_md("[ref][]\n\n[ref]: http://x\n"),
    "<p><a href=\"http://x\">ref</a></p>\n",
  )
}

///|
test "r67 md: reference label case insensitive" {
  assert_eq(
    r67_md("[t][REF]\n\n[ref]: http://x\n"),
    "<p><a href=\"http://x\">t</a></p>\n",
  )
}

///|
test "r67 md: image with title" {
  let out = r67_md("![alt](u.png \"Pic\")\n")
  assert_true(r67_contains(out, "alt=\"alt\""))
  assert_true(r67_contains(out, "title=\"Pic\""))
}

// ---------- Markdown inline edges (6) ----------

///|
test "r67 md: triple emphasis" {
  assert_eq(r67_md("***a***\n"), "<p><em><strong>a</strong></em></p>\n")
}

///|
test "r67 md: strong inside em" {
  assert_true(r67_contains(r67_md("*a **b** c*\n"), "<strong>b</strong>"))
}

///|
test "r67 md: entity copy" {
  assert_true(r67_contains(r67_md("&copy;\n"), "©"))
}

///|
test "r67 md: numeric entity" {
  assert_true(r67_contains(r67_md("&#65;\n"), "A"))
}

///|
test "r67 md: backslash hard break" {
  assert_eq(r67_md("A\\\nB\n"), "<p>A<br />\nB</p>\n")
}

///|
test "r67 md: link title single quotes" {
  let out = r67_md("[t](http://x 'Title')\n")
  assert_true(r67_contains(out, "title=\"Title\""))
}

// ---------- GFM / extra / math (12) ----------

///|
test "r67 gfm: table center align" {
  let out = r67_gfm("| a |\n| :-: |\n| b |\n")
  assert_true(r67_contains(out, "align=\"center\""))
}

///|
test "r67 gfm: table right align" {
  let out = r67_gfm("| a |\n| ---: |\n| b |\n")
  assert_true(r67_contains(out, "align=\"right\""))
}

///|
test "r67 gfm: task list uppercase X" {
  let out = r67_gfm("- [X] done\n")
  assert_true(r67_contains(out, "checked"))
}

///|
test "r67 gfm: strikethrough with emphasis inside" {
  let out = r67_gfm("~~*a*~~\n")
  assert_true(r67_contains(out, "<del>"))
  assert_true(r67_contains(out, "<em>a</em>"))
}

///|
test "r67 gfm: footnote reused twice" {
  let out = r67_gfm("A[^1] B[^1]\n\n[^1]: note\n")
  assert_true(r67_contains(out, "note"))
  assert_true(r67_contains(out, "footnote"))
}

///|
test "r67 gfm: autolink www" {
  let out = r67_gfm("visit www.example.com now\n")
  assert_true(r67_contains(out, "www.example.com"))
  assert_true(r67_contains(out, "<a href="))
}

///|
test "r67 gfm: autolink email" {
  let out = r67_gfm("mail a@b.com now\n")
  assert_true(r67_contains(out, "mailto:a@b.com"))
}

///|
test "r67 extra: definition list renders" {
  let out = r67_extra("Term\n: definition\n")
  assert_true(r67_contains(out, "<dl>"))
  assert_true(r67_contains(out, "definition"))
}

///|
test "r67 extra: subscript renders" {
  let out = r67_sub("H~2~O\n")
  assert_true(r67_contains(out, "<sub>2</sub>"))
}

///|
test "r67 math: inline math exact" {
  assert_eq(
    r67_math("$x^2$\n"),
    "<p><span class=\"math-inline\">x^2</span></p>\n",
  )
}

///|
test "r67 math: display math block" {
  let out = r67_math("$$\nE = mc^2\n$$\n")
  assert_true(r67_contains(out, "math-display"))
  assert_true(r67_contains(out, "E = mc^2"))
}

///|
test "r67 math: escaped dollar stays literal" {
  let out = r67_math("\\$5 and \\$10\n")
  assert_true(r67_contains(out, "$5"))
  assert_false(r67_contains(out, "math-inline"))
}

// ---------- TOML 1.0 (12) ----------

///|
test "r67 toml: local date ok" {
  assert_true(r67_toml_ok("a = 1979-05-27\n"))
}

///|
test "r67 toml: local time ok" {
  assert_true(r67_toml_ok("a = 07:32:00\n"))
}

///|
test "r67 toml: offset datetime ok" {
  assert_true(r67_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r67 toml: multiline basic string ok" {
  assert_true(r67_toml_ok("a = \"\"\"\nhello\n\"\"\"\n"))
}

///|
test "r67 toml: literal string ok" {
  assert_true(r67_toml_ok("a = 'C:\\path'\n"))
}

///|
test "r67 toml: multiline literal string ok" {
  assert_true(r67_toml_ok("a = '''\nhello\n'''\n"))
}

///|
test "r67 toml: nested array ok" {
  assert_true(r67_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r67 toml: inline table ok" {
  assert_true(r67_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r67 toml: dotted table header ok" {
  assert_true(r67_toml_ok("[a.b]\nc = 1\n"))
}

///|
test "r67 toml: array of tables with subtable" {
  assert_true(r67_toml_ok("[[a]]\nb = 1\n[a.c]\nd = 2\n"))
}

///|
test "r67 toml: float exponent ok" {
  assert_true(r67_toml_ok("a = 1.5e10\n"))
}

///|
test "r67 toml: int64 max ok" {
  assert_true(r67_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r67 toml: int64 overflow rejected" {
  assert_false(r67_toml_ok("a = 9223372036854775808\n"))
}

// ---------- TOML 1.0 serialization (2) ----------

///|
test "r67 toml ser: round trip integer" {
  assert_eq(r67_toml_ser("a = 1\n"), "a = 1\n")
}

///|
test "r67 toml ser: round trip string" {
  assert_eq(r67_toml_ser("a = \"hi\"\n"), "a = \"hi\"\n")
}

// ---------- TOML 1.1 (6) ----------

///|
test "r67 toml11: escape e ok" {
  assert_true(r67_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r67 toml11: hex escape ok" {
  assert_true(r67_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r67 toml11: multiline inline table ok" {
  assert_true(r67_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r67 toml11: inline table trailing comma ok" {
  assert_true(r67_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r67 toml11: time without seconds ok" {
  assert_true(r67_toml11_ok("a = 07:32\n"))
}

///|
test "r67 toml11: inline table comment ok" {
  assert_true(r67_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

// ---------- TOML to JSON (2) ----------

///|
test "r67 toml json: date keeps value" {
  assert_true(r67_contains(r67_toml_json("a = 1979-05-27\n"), "1979-05-27"))
}

///|
test "r67 toml json: float keeps value" {
  assert_true(r67_contains(r67_toml_json("a = 1.5\n"), "1.5"))
}

// ---------- JSON (12) ----------

///|
test "r67 json: negative decimal ok" {
  assert_true(r67_json_ok("-0.5"))
}

///|
test "r67 json: capital E exponent ok" {
  assert_true(r67_json_ok("1E2"))
}

///|
test "r67 json: surrogate pair decodes" {
  assert_eq(r67_json_ser("\"\\uD83D\\uDE00\""), "\"😀\"")
}

///|
test "r67 json: escaped slash decodes" {
  assert_eq(r67_json_ser("\"a\\/b\""), "\"a/b\"")
}

///|
test "r67 json: duplicate key last wins" {
  assert_eq(r67_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r67 json: empty object serializes" {
  assert_eq(r67_json_ser("{}"), "{}")
}

///|
test "r67 json: empty array serializes" {
  assert_eq(r67_json_ser("[]"), "[]")
}

///|
test "r67 json: control char in string rejected" {
  assert_false(r67_json_ok("\"a\u{1}b\""))
}

///|
test "r67 json: leading zero rejected" {
  assert_false(r67_json_ok("01"))
}

///|
test "r67 json: missing comma rejected" {
  assert_false(r67_json_ok("[1 2]"))
}

///|
test "r67 json: unclosed string rejected" {
  assert_false(r67_json_ok("\"abc"))
}

///|
test "r67 json: int float equal" {
  let a = @moonmark.json_parse("1")
  let b = @moonmark.json_parse("1.0")
  match (a, b) {
    (Ok(x), Ok(y)) => assert_true(@moonmark.json_equal(x, y))
    _ => assert_true(false)
  }
}

// ---------- JSON Schema (10) ----------

///|
test "r67 schema: type array valid" {
  assert_true(r67_schema_ok("[1]", "{\"type\":[\"string\",\"array\"]}"))
  assert_true(r67_schema_ok("\"x\"", "{\"type\":[\"string\",\"array\"]}"))
  assert_false(r67_schema_ok("1", "{\"type\":[\"string\",\"array\"]}"))
}

///|
test "r67 schema: minLength boundary" {
  assert_true(r67_schema_ok("\"ab\"", "{\"minLength\":2}"))
  assert_false(r67_schema_ok("\"a\"", "{\"minLength\":2}"))
}

///|
test "r67 schema: maxLength boundary" {
  assert_true(r67_schema_ok("\"ab\"", "{\"maxLength\":2}"))
  assert_false(r67_schema_ok("\"abc\"", "{\"maxLength\":2}"))
}

///|
test "r67 schema: minItems boundary" {
  assert_true(r67_schema_ok("[1,2]", "{\"minItems\":2}"))
  assert_false(r67_schema_ok("[1]", "{\"minItems\":2}"))
}

///|
test "r67 schema: maxItems boundary" {
  assert_true(r67_schema_ok("[1,2]", "{\"maxItems\":2}"))
  assert_false(r67_schema_ok("[1,2,3]", "{\"maxItems\":2}"))
}

///|
test "r67 schema: minProperties boundary" {
  assert_true(r67_schema_ok("{\"a\":1,\"b\":2}", "{\"minProperties\":2}"))
  assert_false(r67_schema_ok("{\"a\":1}", "{\"minProperties\":2}"))
}

///|
test "r67 schema: additionalProperties false" {
  assert_true(
    r67_schema_ok(
      "{\"a\":1}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
  assert_false(
    r67_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r67 schema: oneOf exactly one" {
  assert_true(
    r67_schema_ok(
      "1", "{\"oneOf\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
  assert_true(
    r67_schema_ok(
      "\"x\"", "{\"oneOf\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
  assert_false(
    r67_schema_ok(
      "1.5", "{\"oneOf\":[{\"type\":\"integer\"},{\"type\":\"string\"}]}",
    ),
  )
  assert_false(
    r67_schema_ok("5", "{\"oneOf\":[{\"type\":\"integer\"},{\"minimum\":0}]}"),
  )
}

///|
test "r67 schema: not rejects" {
  assert_true(r67_schema_ok("\"x\"", "{\"not\":{\"type\":\"integer\"}}"))
  assert_false(r67_schema_ok("1", "{\"not\":{\"type\":\"integer\"}}"))
}

///|
test "r67 schema: if then else" {
  assert_true(
    r67_schema_ok(
      "5", "{\"if\":{\"minimum\":0},\"then\":{\"maximum\":10},\"else\":{\"maximum\":0}}",
    ),
  )
  assert_false(
    r67_schema_ok(
      "15", "{\"if\":{\"minimum\":0},\"then\":{\"maximum\":10},\"else\":{\"maximum\":0}}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r67 convert: json array to toml" {
  assert_true(r67_contains(r67_j2t("{\"a\":[1,2]}"), "a = [1, 2]"))
}

///|
test "r67 convert: json bool to toml" {
  assert_true(r67_contains(r67_j2t("{\"a\":true}"), "a = true"))
}

///|
test "r67 convert: json float to toml" {
  assert_true(r67_contains(r67_j2t("{\"a\":1.5}"), "a = 1.5"))
}

///|
test "r67 convert: json nested array to toml" {
  assert_true(r67_contains(r67_j2t("{\"a\":[[1]]}"), "a = [[1]]"))
}

///|
test "r67 convert: toml array to json" {
  assert_eq(r67_t2j("a = [1, 2]\n"), "{\"a\":[1,2]}")
}

///|
test "r67 convert: toml bool to json" {
  assert_true(r67_contains(r67_t2j("a = true\n"), "true"))
}

// ---------- Tools (14) ----------

///|
test "r67 lint: undefined ref flagged" {
  assert_true(r67_has_rule(@moonmark.lint("[t][missing]\n"), "undefined-ref"))
}

///|
test "r67 lint: malformed link flagged" {
  assert_true(r67_has_rule(@moonmark.lint("[t](http://x\n"), "malformed-link"))
}

///|
test "r67 lint: table columns flagged" {
  let issues = @moonmark.lint_with_options(
    "| a | b |\n| - | - |\n| c |\n",
    @moonmark.gfm_options(),
  )
  assert_true(r67_has_rule(issues, "table-columns"))
}

///|
test "r67 toc: markdown render has links" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  let md = @moonmark.render_toc_markdown(toc)
  assert_true(r67_contains(md, "#hello-world"))
}

///|
test "r67 search index: heading indexed" {
  let entries = @moonmark.search_index("# Guide\n\ntext\n")
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].anchor, "guide")
}

///|
test "r67 slugify: punctuation stripped" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
}

///|
test "r67 diff: report header counts" {
  let report = @moonmark.diff_report("# A\n", "# B\n")
  assert_true(r67_contains(report, "diff: "))
  assert_true(r67_contains(report, "changed"))
}

///|
test "r67 stream: feed concat equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# T\n\n")
  let out2 = @moonmark.stream_feed(s, "para\n")
  let rest = @moonmark.stream_finish(s)
  let combined = out1 + out2 + rest
  assert_eq(combined, r67_md("# T\n\npara\n"))
}

///|
test "r67 regex: simple search matches" {
  match @moonmark.regex_search("a+", "xxaaa") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r67 regex: no match returns false" {
  match @moonmark.regex_search("z+", "abc") {
    Ok(found) => assert_false(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r67 regex: invalid pattern errors" {
  assert_false(@moonmark.regex_is_valid("["))
  match @moonmark.regex_search("[", "x") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "r67 highlight: languages include moonbit" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("moonbit"))
  assert_true(langs.contains("python"))
}

///|
test "r67 front matter: title extracted" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\nBody\n",
  )
  assert_eq(fm["title"], "Hi")
  assert_true(r67_contains(body, "Body"))
}

///|
test "r67 chat: script block dropped" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n\nHello\n")
  assert_false(r67_contains(out, "alert"))
  assert_true(r67_contains(out, "Hello"))
}

///|
test "r67 slides: thematic break splits" {
  let slides = @moonmark.render_slides(
    "# A\n\n---\n\n# B\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(r67_contains(slides[0], "A"))
  assert_true(r67_contains(slides[1], "B"))
}

///|
test "r67 analyze: reading minutes ceil" {
  let a = @moonmark.analyze_document("# T\n\none two three four five\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_eq(a.paragraphs, 1)
  assert_eq(a.reading_minutes, 1)
  assert_true(a.words > 0)
}
