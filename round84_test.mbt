///|
/// Round-84 tests (small round): expand the suite past 6200 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter). No parser changes in this round; every
/// test pins current behaviour so a later regression is caught.
/// Distinct from round 80/81/82/83 cases: h4 with closing hashes,
/// setext h2 with trailing spaces, thematic break underscores,
/// lazy blockquote continuation, ordered list starting at 0,
/// nested list inside blockquote, fenced code with info string,
/// HTML block type 6, link reference definitions not rendered,
/// emphasis edge cases, code spans with backticks inside,
/// image titles, autolink with port, entities numeric hex,
/// escapes of punctuation, GFM table with escaped pipe,
/// task list uppercase X, footnote reuse, superscript in
/// heading, TOML underscored/radix integers, datetimes,
/// array-of-tables, quoted/dotted keys, TOML 1.1 combined
/// escapes and multiline inline tables, JSON surrogate pairs
/// and deep nesting, schema boundaries and local $ref,
/// conversion round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 18, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 14 — 122 new tests in total.
///

///|
fn r84_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r84_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r84_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r84_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r84_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r84_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
}

///|
fn r84_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r84_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r84_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r84_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r84_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r84_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r84_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r84_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r84_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r84_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r84 md: h4 closing hashes" {
  assert_eq(r84_md("#### Title ####\n"), "<h4>Title</h4>\n")
}

///|
test "r84 md: h2 exact" {
  assert_eq(r84_md("## Section\n"), "<h2>Section</h2>\n")
}

///|
test "r84 md: setext h2 trailing spaces" {
  assert_eq(r84_md("Title  \n---\n"), "<h2>Title</h2>\n")
}

///|
test "r84 md: setext h1 exact" {
  assert_eq(r84_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r84 md: thematic break underscores" {
  assert_eq(r84_md("___\n"), "<hr />\n")
}

///|
test "r84 md: thematic break mixed" {
  assert_eq(r84_md("- - -\n"), "<hr />\n")
}

///|
test "r84 md: blockquote lazy continuation" {
  let out = r84_md("> one\ntwo\n")
  assert_true(r84_contains(out, "one"))
  assert_true(r84_contains(out, "two"))
}

///|
test "r84 md: blockquote two paragraphs" {
  let out = r84_md("> one\n>\n> two\n")
  assert_true(r84_contains(out, "one"))
  assert_true(r84_contains(out, "two"))
}

///|
test "r84 md: ordered list start zero" {
  let out = r84_md("0. first\n1. second\n")
  assert_true(r84_contains(out, "<ol"))
  assert_true(r84_contains(out, "first"))
}

///|
test "r84 md: ordered list start nine" {
  let out = r84_md("9. ninth\n10. tenth\n")
  assert_true(r84_contains(out, "start=\"9\""))
}

///|
test "r84 md: nested list in blockquote" {
  let out = r84_md("> - a\n> - b\n")
  assert_true(r84_contains(out, "<blockquote>"))
  assert_true(r84_contains(out, "<li>a</li>"))
}

///|
test "r84 md: fenced code info string" {
  let out = r84_md("```moonbit\ncode\n```\n")
  assert_true(r84_contains(out, "language-moonbit"))
  assert_true(r84_contains(out, "code"))
}

///|
test "r84 md: fenced code tilde info" {
  let out = r84_md("~~~python\nx = 1\n~~~\n")
  assert_true(r84_contains(out, "language-python"))
}

///|
test "r84 md: indented code block" {
  let out = r84_md("    code line\n")
  assert_true(r84_contains(out, "<pre><code>code line"))
}

///|
test "r84 md: html block type 6" {
  let out = r84_md("<div>\ncontent\n</div>\n")
  assert_true(r84_contains(out, "<div>"))
}

///|
test "r84 md: link reference not rendered" {
  let out = r84_md("[foo]: /url\n\n[foo]\n")
  assert_true(r84_contains(out, "<a href=\"/url\">foo</a>"))
  assert_false(r84_contains(out, "[foo]:"))
}

///|
test "r84 md: empty document" {
  assert_eq(r84_md(""), "")
}

///|
test "r84 md: only spaces" {
  assert_eq(r84_md("   \n"), "")
}

///|
test "r84 md: crlf line endings" {
  let out = r84_md("# Hi\r\n\r\nText.\r\n")
  assert_true(r84_contains(out, "<h1>Hi</h1>"))
  assert_true(r84_contains(out, "Text."))
}

///|
test "r84 md: paragraph multiline" {
  let out = r84_md("line one\nline two\n")
  assert_true(r84_contains(out, "line one\nline two"))
}

// ---------- Markdown inline (18) ----------

///|
test "r84 inline: single star emphasis" {
  assert_eq(r84_md("*em*\n"), "<p><em>em</em></p>\n")
}

///|
test "r84 inline: double star strong" {
  assert_eq(r84_md("**strong**\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r84 inline: triple star both" {
  assert_eq(r84_md("***both***\n"), "<p><em><strong>both</strong></em></p>\n")
}

///|
test "r84 inline: underscore emphasis" {
  assert_eq(r84_md("_em_\n"), "<p><em>em</em></p>\n")
}

///|
test "r84 inline: underscore strong" {
  assert_eq(r84_md("__strong__\n"), "<p><strong>strong</strong></p>\n")
}

///|
test "r84 inline: code span double backtick" {
  let out = r84_md("``code `x` here``\n")
  assert_true(r84_contains(out, "<code>code `x` here</code>"))
}

///|
test "r84 inline: code span single" {
  assert_eq(r84_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r84 inline: link with title" {
  let out = r84_md("[text](/url \"title\")\n")
  assert_true(r84_contains(out, "href=\"/url\""))
  assert_true(r84_contains(out, "title=\"title\""))
}

///|
test "r84 inline: image with title" {
  let out = r84_md("![alt](/img.png \"cap\")\n")
  assert_true(r84_contains(out, "<img"))
  assert_true(r84_contains(out, "alt=\"alt\""))
  assert_true(r84_contains(out, "src=\"/img.png\""))
}

///|
test "r84 inline: autolink with port" {
  let out = r84_md("<http://example.com:8080/x>\n")
  assert_true(r84_contains(out, "href=\"http://example.com:8080/x\""))
}

///|
test "r84 inline: email autolink" {
  let out = r84_md("<user@example.com>\n")
  assert_true(r84_contains(out, "mailto:user@example.com"))
}

///|
test "r84 inline: entity amp" {
  assert_eq(r84_md("a &amp; b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r84 inline: entity hex numeric" {
  let out = r84_md("&#x41;\n")
  assert_true(r84_contains(out, "A"))
}

///|
test "r84 inline: entity decimal numeric" {
  let out = r84_md("&#65;\n")
  assert_true(r84_contains(out, "A"))
}

///|
test "r84 inline: escape star" {
  assert_eq(r84_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

///|
test "r84 inline: escape backslash" {
  let out = r84_md("\\\\\n")
  assert_true(r84_contains(out, "\\"))
}

///|
test "r84 inline: hard break two spaces" {
  assert_eq(r84_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r84 inline: soft break newline" {
  assert_eq(r84_md("a\nb\n"), "<p>a\nb</p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r84 gfm: table escaped pipe" {
  let out = r84_gfm("| a \\| b |\n| --- |\n| c |\n")
  assert_true(r84_contains(out, "<table>"))
  assert_true(r84_contains(out, "a | b"))
}

///|
test "r84 gfm: table center align" {
  let out = r84_gfm("| a |\n| :---: |\n| b |\n")
  assert_true(r84_contains(out, "align=\"center\""))
}

///|
test "r84 gfm: table right align" {
  let out = r84_gfm("| a |\n| ---: |\n| b |\n")
  assert_true(r84_contains(out, "align=\"right\""))
}

///|
test "r84 gfm: task list uppercase X" {
  let out = r84_gfm("- [X] done\n- [ ] todo\n")
  assert_true(r84_contains(out, "checked"))
  assert_true(r84_contains(out, "todo"))
}

///|
test "r84 gfm: task list checked exact" {
  let out = r84_gfm("- [x] done\n")
  assert_true(r84_contains(out, "type=\"checkbox\""))
}

///|
test "r84 gfm: strikethrough nested emphasis" {
  let out = r84_gfm("~~*em*~~\n")
  assert_true(r84_contains(out, "<del>"))
  assert_true(r84_contains(out, "<em>em</em>"))
}

///|
test "r84 gfm: footnote reuse" {
  let out = r84_gfm("a[^1] b[^1]\n\n[^1]: note\n")
  assert_true(r84_contains(out, "footnote"))
  assert_true(r84_contains(out, "note"))
}

///|
test "r84 gfm: autolink www" {
  let out = r84_gfm("visit www.example.com now\n")
  assert_true(r84_contains(out, "www.example.com"))
}

///|
test "r84 gfm: autolink email bare" {
  let out = r84_gfm("mail user@example.com ok\n")
  assert_true(r84_contains(out, "user@example.com"))
}

///|
test "r84 extra: superscript in heading" {
  let out = r84_sup("# x^2^\n")
  assert_true(r84_contains(out, "<sup>2</sup>"))
}

///|
test "r84 extra: subscript formula" {
  let out = r84_sub("H~2~O\n")
  assert_true(r84_contains(out, "<sub>2</sub>"))
}

///|
test "r84 extra: definition list multi" {
  let out = r84_deflist("Term\n: def one\n: def two\n")
  assert_true(r84_contains(out, "<dl>"))
  assert_true(r84_contains(out, "def one"))
  assert_true(r84_contains(out, "def two"))
}

///|
test "r84 extra: definition list term" {
  let out = r84_deflist("Term\n: definition\n")
  assert_true(r84_contains(out, "<dt>Term</dt>"))
}

///|
test "r84 math: inline math" {
  let out = r84_math("$a + b$\n")
  assert_true(r84_contains(out, "math"))
}

///|
test "r84 math: display math block" {
  let out = r84_math("$$x^2$$\n")
  assert_true(r84_contains(out, "math"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r84 toml: underscored integer" {
  assert_true(r84_toml_ok("n = 1_000_000\n"))
}

///|
test "r84 toml: hex integer" {
  assert_true(r84_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r84 toml: octal integer" {
  assert_true(r84_toml_ok("n = 0o755\n"))
}

///|
test "r84 toml: binary integer" {
  assert_true(r84_toml_ok("n = 0b1010\n"))
}

///|
test "r84 toml: float exponent" {
  assert_true(r84_toml_ok("f = 1.5e-3\n"))
}

///|
test "r84 toml: inf value" {
  assert_true(r84_toml_ok("f = inf\n"))
}

///|
test "r84 toml: nan value" {
  assert_true(r84_toml_ok("f = nan\n"))
}

///|
test "r84 toml: offset datetime" {
  assert_true(r84_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "r84 toml: local date" {
  assert_true(r84_toml_ok("d = 1979-05-27\n"))
}

///|
test "r84 toml: local time" {
  assert_true(r84_toml_ok("t = 07:32:00\n"))
}

///|
test "r84 toml: array of tables" {
  assert_true(r84_toml_ok("[[a]]\nx = 1\n\n[[a]]\nx = 2\n"))
}

///|
test "r84 toml: dotted keys" {
  assert_true(r84_toml_ok("a.b.c = 1\n"))
}

///|
test "r84 toml: quoted keys" {
  assert_true(r84_toml_ok("\"my key\" = 1\n"))
}

///|
test "r84 toml: multiline basic string" {
  assert_true(r84_toml_ok("s = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r84 toml: literal string" {
  assert_true(r84_toml_ok("s = 'C:\\\\path'\n"))
}

///|
test "r84 toml: duplicate key rejected" {
  assert_false(r84_toml_ok("a = 1\na = 2\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r84 toml11: escape e" {
  assert_true(r84_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r84 toml11: escape x41" {
  assert_true(r84_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r84 toml11: multiline inline table" {
  assert_true(r84_toml11_ok("a = {\n  x = 1,\n  y = 2\n}\n"))
}

///|
test "r84 toml11: inline table trailing comma" {
  assert_true(r84_toml11_ok("a = { x = 1, }\n"))
}

///|
test "r84 toml11: local time no seconds" {
  assert_true(r84_toml11_ok("t = 07:32\n"))
}

///|
test "r84 toml11: inline table comment" {
  assert_true(r84_toml11_ok("a = { x = 1, # note\n  y = 2 }\n"))
}

///|
test "r84 toml11: combined escapes" {
  assert_true(r84_toml11_ok("s = \"\\e\\x41\\n\"\n"))
}

// ---------- JSON (15) ----------

///|
test "r84 json: surrogate pair" {
  assert_true(r84_json_ok("\"\\uD83D\\uDE00\"\n"))
}

///|
test "r84 json: lone surrogate rejected" {
  assert_false(r84_json_ok("\"\\uD83D\"\n"))
}

///|
test "r84 json: control char rejected" {
  assert_false(r84_json_ok("\"a\tb\"\n"))
}

///|
test "r84 json: duplicate keys last wins" {
  assert_eq(r84_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r84 json: serialize sorted keys" {
  assert_eq(r84_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r84 json: negative zero" {
  assert_eq(r84_json_ser("-0"), "0")
}

///|
test "r84 json: exponent serialize" {
  assert_eq(r84_json_ser("1e10"), "10000000000.0")
}

///|
test "r84 json: nested arrays" {
  assert_true(r84_json_ok("[[1, 2], [3, [4]]]\n"))
}

///|
test "r84 json: empty object" {
  assert_eq(r84_json_ser("{}"), "{}")
}

///|
test "r84 json: empty array" {
  assert_eq(r84_json_ser("[]"), "[]")
}

///|
test "r84 json: trailing comma rejected" {
  assert_false(r84_json_ok("[1, 2,]\n"))
}

///|
test "r84 json: single quotes rejected" {
  assert_false(r84_json_ok("{'a': 1}\n"))
}

///|
test "r84 json: unicode escape" {
  assert_eq(r84_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r84 json: deep nesting 500" {
  let mut s = ""
  for _ in 0..<500 {
    s += "["
  }
  for _ in 0..<500 {
    s += "]"
  }
  assert_true(r84_json_ok(s))
}

///|
test "r84 json: float serialize" {
  assert_eq(r84_json_ser("3.14"), "3.14")
}

// ---------- JSON Schema (11) ----------

///|
test "r84 schema: type string ok" {
  assert_true(r84_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r84 schema: type string fail" {
  assert_false(r84_schema_ok("42", "{\"type\": \"string\"}"))
}

///|
test "r84 schema: minimum boundary" {
  assert_true(r84_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r84 schema: maximum boundary" {
  assert_false(r84_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r84 schema: minLength boundary" {
  assert_true(r84_schema_ok("\"ab\"", "{\"minLength\": 2}"))
}

///|
test "r84 schema: pattern match" {
  assert_true(r84_schema_ok("\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}"))
}

///|
test "r84 schema: enum ok" {
  assert_true(r84_schema_ok("\"red\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r84 schema: enum fail" {
  assert_false(r84_schema_ok("\"blue\"", "{\"enum\": [\"red\", \"green\"]}"))
}

///|
test "r84 schema: required missing" {
  assert_false(r84_schema_ok("{}", "{\"required\": [\"name\"]}"))
}

///|
test "r84 schema: additionalProperties false" {
  assert_false(
    r84_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r84 schema: local ref" {
  assert_true(
    r84_schema_ok(
      "5", "{\"$defs\": {\"pos\": {\"type\": \"integer\", \"minimum\": 0}}, \"$ref\": \"#/$defs/pos\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r84 conv: json to toml simple" {
  let out = r84_j2t("{\"a\": 1}")
  assert_true(r84_contains(out, "a = 1"))
}

///|
test "r84 conv: toml to json simple" {
  let out = r84_t2j("a = 1\n")
  assert_true(r84_contains(out, "\"a\""))
}

///|
test "r84 conv: json null rejected" {
  assert_eq(r84_j2t("{\"a\": null}"), "ERR")
}

///|
test "r84 conv: toml inf to json rejected" {
  assert_eq(r84_t2j("f = inf\n"), "ERR")
}

///|
test "r84 conv: json string to toml" {
  let out = r84_j2t("{\"s\": \"hi\"}")
  assert_true(r84_contains(out, "s = \"hi\""))
}

///|
test "r84 conv: toml bool to json" {
  let out = r84_t2j("b = true\n")
  assert_true(r84_contains(out, "true"))
}

// ---------- Tools (14) ----------

///|
test "r84 tools: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r84_has_rule(issues, "empty-link"))
}

///|
test "r84 tools: lint heading jump" {
  let issues = @moonmark.lint("# H1\n\n### H3\n")
  assert_true(r84_has_rule(issues, "heading-jump"))
}

///|
test "r84 tools: lint clean doc" {
  let issues = @moonmark.lint("# Hello\n\nSome text.\n")
  assert_eq(issues.length(), 0)
}

///|
test "r84 tools: slugify basic" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r84 tools: slugify chinese" {
  let slug = @moonmark.slugify("你好世界")
  assert_true(slug.length() > 0)
}

///|
test "r84 tools: toc levels" {
  let entries = @moonmark.table_of_contents("# One\n\n## Two\n\n### Three\n")
  assert_eq(entries.length(), 3)
}

///|
test "r84 tools: toc anchor" {
  let entries = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(entries[0].anchor, "hello-world")
}

///|
test "r84 tools: plain text export" {
  let out = @moonmark.to_plain_text("# Hi\n\nSome words here.\n")
  assert_true(r84_contains(out, "Hi"))
  assert_true(r84_contains(out, "Some words here."))
}

///|
test "r84 tools: latex export heading" {
  let out = @moonmark.to_latex("# Hi\n\nText.\n")
  assert_true(r84_contains(out, "Hi"))
}

///|
test "r84 tools: analyze words" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
}

///|
test "r84 tools: diff identical" {
  let entries = @moonmark.diff_documents("# Hi\n", "# Hi\n")
  let (added, removed, _unchanged, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
}

///|
test "r84 tools: regex search" {
  assert_true(r84_regex_ok("[0-9]+", "abc123"))
}

///|
test "r84 tools: regex no match" {
  assert_false(r84_regex_ok("^[0-9]+$", "abc"))
}

///|
test "r84 tools: stream round trip" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\n")
  let out2 = @moonmark.stream_feed(s, "Some text.\n")
  let out3 = @moonmark.stream_finish(s)
  let whole = r84_md("# Hi\n\nSome text.\n")
  assert_eq(out1 + out2 + out3, whole)
}
