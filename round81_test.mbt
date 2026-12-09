///|
/// Round-81 tests (small round): expand the suite past 5800 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter). No parser changes in this round; every test
/// pins current behaviour so a later regression is caught.
/// Distinct from round 80's cases: h2/h3/h5/h6 exact headings,
/// setext h1, lazy blockquotes, ordered lists starting at 5 and
/// with ')' delimiters, loose lists, tilde fences, reference
/// definitions with titles, trailing-space hard breaks, closed
/// headings, empty documents, triple emphasis, double-backtick
/// code spans, full/collapsed references, single-quoted link
/// titles, left-aligned tables, escaped pipes, multi-ref
/// footnotes, www autolinks, TOML radix ints and datetimes,
/// array-of-tables, dotted/quoted keys, TOML 1.1 \e and \x,
/// JSON -0/1e10 serialisation, duplicate-key last wins,
/// schema oneOf/not/local $ref, conversion error cases,
/// front-matter and chat sanitisation.
/// Test counts: Markdown blocks 21, inline 16, GFM/extra/math 14,
/// TOML 1.0 16, TOML 1.1 6, JSON 12, Schema 11, conversion 6,
/// tools 15 — 117 new tests in total.
///

///|
fn r81_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r81_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r81_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r81_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r81_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r81_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r81_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r81_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r81_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r81_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r81_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r81_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r81_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r81_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r81_nested_json(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<n {
    s = s + "]"
  }
  s
}

// ---------- Markdown blocks (21) ----------

///|
test "r81 md: h2 exact" {
  assert_eq(r81_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r81 md: h3 exact" {
  assert_eq(r81_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r81 md: h5 exact" {
  assert_eq(r81_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r81 md: h6 exact" {
  assert_eq(r81_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r81 md: setext h1 equals" {
  assert_eq(r81_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r81 md: thematic break dashes" {
  assert_eq(r81_md("---\n"), "<hr />\n")
}

///|
test "r81 md: blockquote lazy continuation" {
  let out = r81_md("> one\ntwo\n")
  assert_true(r81_contains(out, "<blockquote>"))
  assert_true(r81_contains(out, "two"))
}

///|
test "r81 md: blockquote with list" {
  let out = r81_md("> - a\n> - b\n")
  assert_true(r81_contains(out, "<blockquote>"))
  assert_true(r81_contains(out, "<ul>"))
  assert_true(r81_contains(out, "<li>b</li>"))
}

///|
test "r81 md: ordered list start five" {
  let out = r81_md("5. five\n6. six\n")
  assert_true(r81_contains(out, "start=\"5\""))
  assert_true(r81_contains(out, "<li>six</li>"))
}

///|
test "r81 md: ordered list paren delimiter" {
  let out = r81_md("1) one\n2) two\n")
  assert_true(r81_contains(out, "<ol>"))
  assert_true(r81_contains(out, "<li>two</li>"))
}

///|
test "r81 md: tight nested list" {
  let out = r81_md("- a\n  - b\n- c\n")
  assert_true(r81_contains(out, "<ul>"))
  assert_true(r81_contains(out, "<li>b</li>"))
  assert_true(!r81_contains(out, "<p>"))
}

///|
test "r81 md: loose list has paragraphs" {
  let out = r81_md("- a\n\n- b\n")
  assert_true(r81_contains(out, "<p>a</p>"))
  assert_true(r81_contains(out, "<p>b</p>"))
}

///|
test "r81 md: fenced code tilde with info" {
  let out = r81_md("~~~python\nprint(1)\n~~~\n")
  assert_true(r81_contains(out, "language-python"))
  assert_true(r81_contains(out, "print(1)"))
}

///|
test "r81 md: indented code with blank line inside" {
  let out = r81_md("    one\n\n    two\n")
  assert_true(r81_contains(out, "<pre><code>"))
  assert_true(r81_contains(out, "one"))
  assert_true(r81_contains(out, "two"))
}

///|
test "r81 md: link reference definition with title" {
  let out = r81_md("[ref]: /url \"Title\"\n\n[link][ref]\n")
  assert_true(r81_contains(out, "href=\"/url\""))
  assert_true(r81_contains(out, "title=\"Title\""))
  assert_true(r81_contains(out, ">link</a>"))
}

///|
test "r81 md: many blank lines between paragraphs" {
  let out = r81_md("one\n\n\n\ntwo\n")
  assert_true(r81_contains(out, "<p>one</p>"))
  assert_true(r81_contains(out, "<p>two</p>"))
}

///|
test "r81 md: trailing two spaces hard break" {
  let out = r81_md("one  \ntwo\n")
  assert_true(r81_contains(out, "<br />"))
}

///|
test "r81 md: setext h2 with inline emphasis" {
  let out = r81_md("Title *em*\n---\n")
  assert_true(r81_contains(out, "<h2>"))
  assert_true(r81_contains(out, "<em>em</em>"))
}

///|
test "r81 md: heading with closing hashes" {
  assert_eq(r81_md("## Closed ##\n"), "<h2>Closed</h2>\n")
}

///|
test "r81 md: empty document renders empty" {
  assert_eq(r81_md(""), "")
}

///|
test "r81 md: document of only blank lines renders empty" {
  assert_eq(r81_md("\n\n\n"), "")
}

// ---------- Markdown inline (16) ----------

///|
test "r81 inline: strong with underscores" {
  assert_eq(r81_md("__bold__\n"), "<p><strong>bold</strong></p>\n")
}

///|
test "r81 inline: triple emphasis" {
  let out = r81_md("***both***\n")
  assert_true(r81_contains(out, "<em>"))
  assert_true(r81_contains(out, "<strong>"))
}

///|
test "r81 inline: double backtick code span with backtick" {
  let out = r81_md("``code ` tick``\n")
  assert_true(r81_contains(out, "<code>code ` tick</code>"))
}

///|
test "r81 inline: link with double-quoted title" {
  let out = r81_md("[t](/u \"My Title\")\n")
  assert_true(r81_contains(out, "title=\"My Title\""))
}

///|
test "r81 inline: image with title" {
  let out = r81_md("![alt](/img.png \"Pic\")\n")
  assert_true(r81_contains(out, "<img"))
  assert_true(r81_contains(out, "alt=\"alt\""))
  assert_true(r81_contains(out, "title=\"Pic\""))
}

///|
test "r81 inline: autolink email" {
  let out = r81_md("<a@b.com>\n")
  assert_true(r81_contains(out, "mailto:a@b.com"))
}

///|
test "r81 inline: entity amp" {
  assert_eq(r81_md("a &amp; b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r81 inline: numeric entity copyright" {
  let out = r81_md("&#169;\n")
  assert_true(r81_contains(out, "©"))
}

///|
test "r81 inline: escaped asterisk is literal" {
  let out = r81_md("\\*not emphasis\\*\n")
  assert_true(r81_contains(out, "*not emphasis*"))
  assert_true(!r81_contains(out, "<em>"))
}

///|
test "r81 inline: hard break with backslash" {
  let out = r81_md("one\\\ntwo\n")
  assert_true(r81_contains(out, "<br />"))
}

///|
test "r81 inline: soft break stays newline in paragraph" {
  assert_eq(r81_md("one\ntwo\n"), "<p>one\ntwo</p>\n")
}

///|
test "r81 inline: shortcut reference link" {
  let out = r81_md("[ref]: /u\n\n[ref]\n")
  assert_true(r81_contains(out, "href=\"/u\""))
}

///|
test "r81 inline: full reference link" {
  let out = r81_md("[text][REF]\n\n[ref]: /u\n")
  assert_true(r81_contains(out, "href=\"/u\""))
  assert_true(r81_contains(out, ">text</a>"))
}

///|
test "r81 inline: collapsed reference case-insensitive" {
  let out = r81_md("[REF][]\n\n[ref]: /u\n")
  assert_true(r81_contains(out, "href=\"/u\""))
}

///|
test "r81 inline: link title single quotes" {
  let out = r81_md("[t](/u 'Single')\n")
  assert_true(r81_contains(out, "title=\"Single\""))
}

///|
test "r81 inline: emphasis inside link text" {
  let out = r81_md("[*em* link](/u)\n")
  assert_true(r81_contains(out, "<em>em</em> link</a>"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r81 gfm: table left alignment" {
  let out = r81_gfm("| a |\n| :--- |\n| x |\n")
  assert_true(r81_contains(out, "<table>"))
  assert_true(r81_contains(out, "align=\"left\""))
}

///|
test "r81 gfm: table escaped pipe in cell" {
  let out = r81_gfm("| a \\| b |\n| --- |\n| x |\n")
  assert_true(r81_contains(out, "a | b"))
}

///|
test "r81 gfm: task list unchecked" {
  let out = r81_gfm("- [ ] todo\n")
  assert_true(r81_contains(out, "type=\"checkbox\""))
  assert_true(r81_contains(out, "todo"))
}

///|
test "r81 gfm: strikethrough with emphasis inside" {
  let out = r81_gfm("~~*gone*~~\n")
  assert_true(r81_contains(out, "<del>"))
  assert_true(r81_contains(out, "<em>gone</em>"))
}

///|
test "r81 gfm: footnote single reference" {
  let out = r81_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r81_contains(out, "data-footnote-ref"))
  assert_true(r81_contains(out, "note"))
}

///|
test "r81 gfm: footnote referenced twice" {
  let out = r81_gfm("a[^n] b[^n]\n\n[^n]: note\n")
  assert_true(r81_contains(out, "note"))
  assert_true(r81_contains(out, "data-footnote-ref"))
}

///|
test "r81 gfm: autolink https in text" {
  let out = r81_gfm("visit https://example.com now\n")
  assert_true(r81_contains(out, "href=\"https://example.com\""))
}

///|
test "r81 gfm: www autolink" {
  let out = r81_gfm("visit www.example.com now\n")
  assert_true(r81_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r81 gfm: definition list single term" {
  let out = r81_extra("Term\n: definition\n")
  assert_true(r81_contains(out, "<dl>"))
  assert_true(r81_contains(out, "<dt>Term</dt>"))
  assert_true(r81_contains(out, "<dd>definition</dd>"))
}

///|
test "r81 extra: superscript" {
  let out = r81_extra("x^2^\n")
  assert_true(r81_contains(out, "<sup>2</sup>"))
}

///|
test "r81 extra: subscript needs subscript options" {
  let out = r81_sub("H~2~O\n")
  assert_true(r81_contains(out, "<sub>2</sub>"))
}

///|
test "r81 math: inline math" {
  let out = r81_math("cost is $x+1$ here\n")
  assert_true(r81_contains(out, "x+1"))
  assert_true(!r81_contains(out, "$x+1$"))
}

///|
test "r81 math: display math block" {
  let out = r81_math("$$x^2$$\n")
  assert_true(r81_contains(out, "x^2"))
  assert_true(!r81_contains(out, "$$"))
}

///|
test "r81 gfm: tagfilter escapes script tag" {
  let out = r81_gfm("<script>alert(1)</script>\n")
  assert_true(!r81_contains(out, "<script>"))
  assert_true(r81_contains(out, "&lt;script"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r81 toml: hex integer" {
  assert_true(r81_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r81 toml: octal integer" {
  assert_true(r81_toml_ok("n = 0o755\n"))
}

///|
test "r81 toml: binary integer" {
  assert_true(r81_toml_ok("n = 0b1010\n"))
}

///|
test "r81 toml: float exponent" {
  assert_true(r81_toml_ok("f = 1.5e10\n"))
}

///|
test "r81 toml: local date" {
  assert_true(r81_toml_ok("d = 2026-12-10\n"))
}

///|
test "r81 toml: local time with fractional seconds" {
  assert_true(r81_toml_ok("t = 07:32:00.999\n"))
}

///|
test "r81 toml: array of tables" {
  assert_true(
    r81_toml_ok("[[fruit]]\nname = \"apple\"\n\n[[fruit]]\nname = \"pear\"\n"),
  )
}

///|
test "r81 toml: nested inline table" {
  assert_true(r81_toml_ok("a = { b = { c = 1 } }\n"))
}

///|
test "r81 toml: dotted keys" {
  assert_true(r81_toml_ok("a.b.c = 1\n"))
}

///|
test "r81 toml: multiline basic string" {
  assert_true(r81_toml_ok("s = \"\"\"line one\nline two\"\"\"\n"))
}

///|
test "r81 toml: literal string keeps backslash" {
  assert_true(r81_toml_ok("s = 'C:\\path\\to'\n"))
}

///|
test "r81 toml: duplicate table header rejected" {
  assert_true(!r81_toml_ok("[a]\nx = 1\n\n[a]\ny = 2\n"))
}

///|
test "r81 toml: bare key with digits" {
  assert_true(r81_toml_ok("key123 = 1\n"))
}

///|
test "r81 toml: quoted key with spaces" {
  assert_true(r81_toml_ok("\"my key\" = 1\n"))
}

///|
test "r81 toml: integer with underscores" {
  assert_true(r81_toml_ok("n = 1_000_000\n"))
}

///|
test "r81 toml: datetime with offset" {
  assert_true(r81_toml_ok("d = 2026-12-10T07:32:00+08:00\n"))
}

// ---------- TOML 1.1 (6) ----------

///|
test "r81 toml11: escape e" {
  assert_true(r81_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r81 toml11: hex escape x41" {
  assert_true(r81_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r81 toml11: multiline inline table trailing comma" {
  assert_true(r81_toml11_ok("a = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r81 toml11: time without seconds" {
  assert_true(r81_toml11_ok("t = 07:32\n"))
}

///|
test "r81 toml11: inline table with comment" {
  assert_true(r81_toml11_ok("a = { x = 1, # note\n y = 2 }\n"))
}

///|
test "r81 toml11: hex escape in multiline string" {
  assert_true(r81_toml11_ok("s = \"\"\"\\x41\\x42\"\"\"\n"))
}

// ---------- JSON (12) ----------

///|
test "r81 json: null parses" {
  assert_true(r81_json_ok("null"))
}

///|
test "r81 json: empty object" {
  assert_eq(r81_json_ser("{}"), "{}")
}

///|
test "r81 json: empty array" {
  assert_eq(r81_json_ser("[]"), "[]")
}

///|
test "r81 json: nested object serialises sorted keys" {
  assert_eq(
    r81_json_ser("{\"b\":1,\"a\":{\"d\":4,\"c\":3}}"),
    "{\"a\":{\"c\":3,\"d\":4},\"b\":1}",
  )
}

///|
test "r81 json: minus zero serialises to zero" {
  assert_eq(r81_json_ser("-0"), "0")
}

///|
test "r81 json: exponent 1e10 serialises expanded" {
  assert_eq(r81_json_ser("1e10"), "10000000000.0")
}

///|
test "r81 json: unicode escape parses" {
  assert_true(r81_json_ok("\"caf\\u00e9\""))
}

///|
test "r81 json: surrogate pair emoji parses" {
  assert_true(r81_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r81 json: duplicate key last wins" {
  assert_eq(r81_json_ser("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "r81 json: trailing comma rejected" {
  assert_true(!r81_json_ok("[1,2,]"))
}

///|
test "r81 json: single quotes rejected" {
  assert_true(!r81_json_ok("{'a':1}"))
}

///|
test "r81 json: 500 nested arrays parse" {
  assert_true(r81_json_ok(r81_nested_json(500)))
}

// ---------- JSON Schema (11) ----------

///|
test "r81 schema: type string accepts string rejects number" {
  assert_true(r81_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
  assert_true(!r81_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r81 schema: minimum maximum boundary" {
  assert_true(r81_schema_ok("5", "{\"minimum\":5,\"maximum\":5}"))
  assert_true(!r81_schema_ok("6", "{\"minimum\":5,\"maximum\":5}"))
}

///|
test "r81 schema: minLength" {
  assert_true(r81_schema_ok("\"abc\"", "{\"minLength\":3}"))
  assert_true(!r81_schema_ok("\"ab\"", "{\"minLength\":3}"))
}

///|
test "r81 schema: pattern digits" {
  assert_true(r81_schema_ok("\"123\"", "{\"pattern\":\"^[0-9]+$\"}"))
  assert_true(!r81_schema_ok("\"12a\"", "{\"pattern\":\"^[0-9]+$\"}"))
}

///|
test "r81 schema: required missing field" {
  assert_true(!r81_schema_ok("{}", "{\"required\":[\"name\"]}"))
  assert_true(r81_schema_ok("{\"name\":\"x\"}", "{\"required\":[\"name\"]}"))
}

///|
test "r81 schema: additionalProperties false" {
  assert_true(
    !r81_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
  assert_true(
    r81_schema_ok(
      "{\"a\":1}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r81 schema: enum" {
  assert_true(r81_schema_ok("\"red\"", "{\"enum\":[\"red\",\"green\"]}"))
  assert_true(!r81_schema_ok("\"blue\"", "{\"enum\":[\"red\",\"green\"]}"))
}

///|
test "r81 schema: allOf" {
  assert_true(
    r81_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":9}]}"),
  )
  assert_true(
    !r81_schema_ok("0", "{\"allOf\":[{\"minimum\":1},{\"maximum\":9}]}"),
  )
}

///|
test "r81 schema: oneOf exactly one match" {
  assert_true(
    r81_schema_ok("5", "{\"oneOf\":[{\"type\":\"integer\"},{\"minimum\":10}]}"),
  )
  assert_true(
    !r81_schema_ok(
      "15", "{\"oneOf\":[{\"type\":\"integer\"},{\"minimum\":10}]}",
    ),
  )
}

///|
test "r81 schema: not" {
  assert_true(r81_schema_ok("\"x\"", "{\"not\":{\"type\":\"integer\"}}"))
  assert_true(!r81_schema_ok("3", "{\"not\":{\"type\":\"integer\"}}"))
}

///|
test "r81 schema: local ref" {
  assert_true(
    r81_schema_ok(
      "5", "{\"$defs\":{\"pos\":{\"type\":\"integer\",\"minimum\":0}},\"$ref\":\"#/$defs/pos\"}",
    ),
  )
  assert_true(
    !r81_schema_ok(
      "-1", "{\"$defs\":{\"pos\":{\"type\":\"integer\",\"minimum\":0}},\"$ref\":\"#/$defs/pos\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r81 convert: json object to toml" {
  let out = r81_j2t("{\"name\":\"moon\",\"n\":1}")
  assert_true(r81_contains(out, "name"))
  assert_true(r81_contains(out, "moon"))
}

///|
test "r81 convert: toml datetime becomes json string" {
  let out = r81_t2j("d = 2026-12-10\n")
  assert_true(r81_contains(out, "2026-12-10"))
}

///|
test "r81 convert: json null to toml errors" {
  assert_eq(r81_j2t("{\"a\":null}"), "ERR")
}

///|
test "r81 convert: toml inf to json errors" {
  assert_eq(r81_t2j("f = inf\n"), "ERR")
}

///|
test "r81 convert: json nested object to toml" {
  let out = r81_j2t("{\"a\":{\"b\":2}}")
  assert_true(r81_contains(out, "b"))
  assert_true(r81_contains(out, "2"))
}

///|
test "r81 convert: toml to json round trip keeps key" {
  let out = r81_t2j("title = \"hi\"\nn = 3\n")
  assert_true(r81_contains(out, "\"title\""))
  assert_true(r81_contains(out, "\"hi\""))
}

// ---------- Tools (15) ----------

///|
test "r81 tools: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r81_has_rule(issues, "empty-link"))
}

///|
test "r81 tools: lint undefined reference" {
  let issues = @moonmark.lint("[text][missing]\n")
  assert_true(r81_has_rule(issues, "undefined-ref"))
}

///|
test "r81 tools: lint heading jump" {
  let issues = @moonmark.lint("# H1\n\n### H3\n")
  assert_true(r81_has_rule(issues, "heading-jump"))
}

///|
test "r81 tools: slugify hello world" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r81 tools: slugify keeps chinese" {
  assert_eq(@moonmark.slugify("你好"), "你好")
}

///|
test "r81 tools: toc counts three headings" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[2].level, 3)
}

///|
test "r81 tools: diff identical docs unchanged" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n\nb\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
}

///|
test "r81 tools: word diff marks removed and added" {
  let out = @moonmark.word_diff_text("hello world", "hello moon")
  assert_true(r81_contains(out, "[-world-]"))
  assert_true(r81_contains(out, "{+moon+}"))
}

///|
test "r81 tools: stream feed plus finish equals whole render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let a = @moonmark.stream_feed(s, "# Hi\n\n")
  let b = @moonmark.stream_feed(s, "text\n")
  let c = @moonmark.stream_finish(s)
  let whole = a + b + c
  assert_true(r81_contains(whole, "<h1>Hi</h1>"))
  assert_true(r81_contains(whole, "text"))
}

///|
test "r81 tools: regex search digits" {
  match @moonmark.regex_search("\\d+", "abc123") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r81 tools: regex invalid pattern rejected" {
  assert_true(!@moonmark.regex_is_valid("(unclosed"))
}

///|
test "r81 tools: analyse counts words and headings" {
  let a = @moonmark.analyze_document("# Hi\n\nhello world\n")
  assert_eq(a.words, 3)
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
}

///|
test "r81 tools: plain text export keeps heading text" {
  let out = @moonmark.to_plain_text("# Title\n\nbody text\n")
  assert_true(r81_contains(out, "Title"))
  assert_true(r81_contains(out, "body text"))
}

///|
test "r81 tools: chat render strips script keeps bold" {
  let html = @moonmark.render_chat("Hi <script>alert(1)</script> **bold**\n")
  assert_true(!r81_contains(html, "<script>"))
  assert_true(r81_contains(html, "<strong>bold</strong>"))
}

///|
test "r81 tools: front matter title extracted" {
  let (fm, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hello\n---\n\n# Hello\n",
  )
  assert_eq(fm.get("title"), Some("Hello"))
  assert_true(body.contains("# Hello"))
}
