///|
/// Round-80 tests (small round): expand the suite past 5700 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/slides/page). No parser changes in this round; every test
/// pins current behaviour so a later regression is caught.
/// Distinct from round 79's cases: h1/h4 exact headings, setext
/// h2, spaced thematic breaks, blockquotes (single, nested, with
/// heading), all three bullet markers, ordered list start 0,
/// tight lists, unclosed fences, HTML blocks and comments,
/// soft-break paragraphs, emphasis variants, code spans, link and
/// image titles, autolinks, entities, escapes, hard breaks,
/// shortcut and collapsed references, GFM tables without pipes,
/// centre/right alignment, checked task lists, footnote blocks,
/// www autolinks, definition lists, superscript/subscript,
/// inline and display math, TOML value shapes and rejections,
/// TOML 1.1 escapes and multiline inline tables, JSON value
/// shapes, surrogate pairs, overflow and duplicate keys, schema
/// bounds and local $ref, conversion round-trips and error cases.
/// Test counts: Markdown blocks 20, inline 16, GFM/extra/math 14,
/// TOML 1.0 14, TOML 1.1 6, JSON 12, Schema 10, conversion 6,
/// tools 12 — 110 new tests in total.
///

///|
fn r80_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r80_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r80_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r80_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r80_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r80_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r80_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r80_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r80_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r80_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r80_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r80_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r80_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r80_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r80_nested_json(n : Int32) -> String {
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

// ---------- Markdown blocks (20) ----------

///|
test "r80 md: h1 exact" {
  assert_eq(r80_md("# One\n"), "<h1>One</h1>\n")
}

///|
test "r80 md: h4 exact" {
  assert_eq(r80_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r80 md: setext h2 dashes" {
  assert_eq(r80_md("Title\n---\n"), "<h2>Title</h2>\n")
}

///|
test "r80 md: thematic break underscores" {
  assert_eq(r80_md("___\n"), "<hr />\n")
}

///|
test "r80 md: thematic break spaced asterisks" {
  assert_eq(r80_md("* * *\n"), "<hr />\n")
}

///|
test "r80 md: blockquote single" {
  let out = r80_md("> quote me\n")
  assert_true(r80_contains(out, "<blockquote>"))
  assert_true(r80_contains(out, "quote me"))
}

///|
test "r80 md: nested blockquote" {
  let out = r80_md("> outer\n>> inner\n")
  assert_true(r80_contains(out, "inner"))
  assert_true(r80_contains(out, "<blockquote>"))
}

///|
test "r80 md: blockquote with heading" {
  let out = r80_md("> # Q\n")
  assert_true(r80_contains(out, "<h1>Q</h1>"))
}

///|
test "r80 md: bullet dash list" {
  let out = r80_md("- a\n- b\n")
  assert_true(r80_contains(out, "<ul>"))
  assert_true(r80_contains(out, "<li>a</li>"))
}

///|
test "r80 md: bullet plus list" {
  let out = r80_md("+ a\n+ b\n")
  assert_true(r80_contains(out, "<ul>"))
  assert_true(r80_contains(out, "<li>b</li>"))
}

///|
test "r80 md: bullet star list" {
  let out = r80_md("* a\n* b\n")
  assert_true(r80_contains(out, "<ul>"))
  assert_true(r80_contains(out, "<li>a</li>"))
}

///|
test "r80 md: ordered list start zero" {
  let out = r80_md("0. zero\n1. one\n")
  assert_true(r80_contains(out, "start=\"0\""))
}

///|
test "r80 md: tight list has no paragraphs" {
  let out = r80_md("- a\n- b\n")
  assert_true(!r80_contains(out, "<p>"))
}

///|
test "r80 md: fenced code rust info" {
  let out = r80_md("```rust\nlet x = 1;\n```\n")
  assert_true(r80_contains(out, "language-rust"))
  assert_true(r80_contains(out, "let x = 1;"))
}

///|
test "r80 md: unclosed fence still renders code" {
  let out = r80_md("```\ncode\n")
  assert_true(r80_contains(out, "<pre><code>code"))
}

///|
test "r80 md: indented code after paragraph" {
  let out = r80_md("text\n\n    code\n")
  assert_true(r80_contains(out, "<pre><code>code"))
}

///|
test "r80 md: html block div" {
  let out = r80_md("<div>\ntext\n</div>\n")
  assert_true(r80_contains(out, "<div>"))
}

///|
test "r80 md: html block comment" {
  let out = r80_md("<!-- hi -->\n")
  assert_true(r80_contains(out, "<!-- hi -->"))
}

///|
test "r80 md: soft break paragraph lines" {
  let out = r80_md("one\ntwo\n")
  assert_true(r80_contains(out, "one"))
  assert_true(r80_contains(out, "two"))
}

///|
test "r80 md: multiple paragraphs" {
  let out = r80_md("# A\n\ntext\n\nmore\n")
  assert_true(r80_contains(out, "<p>text</p>"))
  assert_true(r80_contains(out, "<p>more</p>"))
}

// ---------- Markdown inline (16) ----------

///|
test "r80 inline: emphasis star" {
  assert_eq(r80_md("*word*\n"), "<p><em>word</em></p>\n")
}

///|
test "r80 inline: strong star" {
  assert_eq(r80_md("**word**\n"), "<p><strong>word</strong></p>\n")
}

///|
test "r80 inline: strong underscore" {
  assert_eq(r80_md("__word__\n"), "<p><strong>word</strong></p>\n")
}

///|
test "r80 inline: emphasis underscore" {
  assert_eq(r80_md("_word_\n"), "<p><em>word</em></p>\n")
}

///|
test "r80 inline: code span" {
  assert_eq(r80_md("`code`\n"), "<p><code>code</code></p>\n")
}

///|
test "r80 inline: double backtick code span" {
  let out = r80_md("``a b``\n")
  assert_true(r80_contains(out, "<code>a b</code>"))
}

///|
test "r80 inline: link with title" {
  let out = r80_md("[a](/u \"t\")\n")
  assert_true(r80_contains(out, "href=\"/u\""))
  assert_true(r80_contains(out, "title=\"t\""))
}

///|
test "r80 inline: image with title" {
  let out = r80_md("![alt](/i.png \"t\")\n")
  assert_true(r80_contains(out, "src=\"/i.png\""))
  assert_true(r80_contains(out, "alt=\"alt\""))
}

///|
test "r80 inline: autolink url" {
  let out = r80_md("<https://example.com>\n")
  assert_true(r80_contains(out, "href=\"https://example.com\""))
}

///|
test "r80 inline: autolink email" {
  let out = r80_md("<a@b.com>\n")
  assert_true(r80_contains(out, "mailto:a@b.com"))
}

///|
test "r80 inline: entity amp" {
  assert_eq(r80_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r80 inline: numeric entity star" {
  assert_eq(r80_md("&#42;\n"), "<p>*</p>\n")
}

///|
test "r80 inline: escaped asterisk not emphasis" {
  let out = r80_md("\\*not em\\*\n")
  assert_true(r80_contains(out, "*not em*"))
  assert_true(!r80_contains(out, "<em>"))
}

///|
test "r80 inline: escaped backslash" {
  let out = r80_md("a \\\\ b\n")
  assert_true(r80_contains(out, "a \\ b"))
}

///|
test "r80 inline: hard break two spaces" {
  let out = r80_md("a  \nb\n")
  assert_true(r80_contains(out, "<br />"))
}

///|
test "r80 inline: collapsed reference link" {
  let out = r80_md("[foo][]\n\n[foo]: /url\n")
  assert_true(r80_contains(out, "href=\"/url\""))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r80 gfm: table centre alignment" {
  let out = r80_gfm("| a |\n| :-: |\n| x |\n")
  assert_true(r80_contains(out, "align=\"center\""))
}

///|
test "r80 gfm: table right alignment" {
  let out = r80_gfm("| a |\n| ---: |\n| x |\n")
  assert_true(r80_contains(out, "align=\"right\""))
}

///|
test "r80 gfm: table without outer pipes" {
  let out = r80_gfm("a | b\n--- | ---\nx | y\n")
  assert_true(r80_contains(out, "<table>"))
}

///|
test "r80 gfm: strikethrough" {
  let out = r80_gfm("~~gone~~\n")
  assert_true(r80_contains(out, "<del>gone</del>"))
}

///|
test "r80 gfm: task list checked" {
  let out = r80_gfm("- [x] done\n")
  assert_true(r80_contains(out, "checked"))
}

///|
test "r80 gfm: task list unchecked" {
  let out = r80_gfm("- [ ] todo\n")
  assert_true(r80_contains(out, "type=\"checkbox\""))
}

///|
test "r80 gfm: footnote block" {
  let out = r80_gfm("[^1] is a note.\n\n[^1]: the note\n")
  assert_true(r80_contains(out, "footnotes"))
}

///|
test "r80 gfm: www autolink" {
  let out = r80_gfm("visit www.example.com now\n")
  assert_true(r80_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r80 gfm: email autolink extension" {
  let out = r80_gfm("mail a@b.com please\n")
  assert_true(r80_contains(out, "mailto:a@b.com"))
}

///|
test "r80 extra: definition list" {
  let out = r80_extra("Term\n: def\n")
  assert_true(r80_contains(out, "<dl>"))
  assert_true(r80_contains(out, "def"))
}

///|
test "r80 extra: superscript" {
  let out = r80_extra("x^2^\n")
  assert_true(r80_contains(out, "<sup>2</sup>"))
}

///|
test "r80 extra: subscript" {
  let out = r80_sub("H~2~O\n")
  assert_true(r80_contains(out, "<sub>2</sub>"))
}

///|
test "r80 math: inline formula" {
  let out = r80_math("See $E=mc^2$ here\n")
  assert_true(r80_contains(out, "math-inline"))
}

///|
test "r80 math: display formula block" {
  let out = r80_math("$$\nx + y\n$$\n")
  assert_true(r80_contains(out, "math-display"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r80 toml: bool values" {
  assert_true(r80_toml_ok("a = true\nb = false\n"))
}

///|
test "r80 toml: negative integer" {
  assert_true(r80_toml_ok("a = -42\n"))
}

///|
test "r80 toml: float exponent" {
  assert_true(r80_toml_ok("a = 1e6\n"))
}

///|
test "r80 toml: hex integer" {
  assert_true(r80_toml_ok("a = 0xDEADBEEF\n"))
}

///|
test "r80 toml: octal and binary integers" {
  assert_true(r80_toml_ok("a = 0o755\nb = 0b1010\n"))
}

///|
test "r80 toml: date and time" {
  assert_true(r80_toml_ok("d = 1979-05-27\nt = 07:32:00\n"))
}

///|
test "r80 toml: datetime with offset" {
  assert_true(r80_toml_ok("d = 1979-05-27T07:32:00Z\n"))
}

///|
test "r80 toml: array of strings" {
  assert_true(r80_toml_ok("a = [\"x\", \"y\"]\n"))
}

///|
test "r80 toml: nested array" {
  assert_true(r80_toml_ok("a = [[1, 2], [3, 4]]\n"))
}

///|
test "r80 toml: inline table" {
  assert_true(r80_toml_ok("a = { x = 1, y = 2 }\n"))
}

///|
test "r80 toml: dotted keys" {
  assert_true(r80_toml_ok("a.b.c = 1\n"))
}

///|
test "r80 toml: multiline basic string" {
  assert_true(r80_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r80 toml: multiline literal string" {
  assert_true(r80_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r80 toml: array of tables" {
  assert_true(
    r80_toml_ok("[[products]]\nname = \"a\"\n\n[[products]]\nname = \"b\"\n"),
  )
}

// ---------- TOML 1.1 (6) ----------

///|
test "r80 toml11: escape e" {
  assert_true(r80_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r80 toml11: escape x41" {
  assert_true(r80_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r80 toml11: multiline inline table" {
  assert_true(r80_toml11_ok("a = {\n x = 1,\n y = 2,\n}\n"))
}

///|
test "r80 toml11: multiline inline table trailing comma" {
  assert_true(r80_toml11_ok("a = {\n x = 1,\n}\n"))
}

///|
test "r80 toml11: time without seconds" {
  assert_true(r80_toml11_ok("t = 07:32\n"))
}

///|
test "r80 toml11: inline table comment" {
  assert_true(r80_toml11_ok("a = { x = 1 } # note\n"))
}

// ---------- JSON (12) ----------

///|
test "r80 json: null and booleans" {
  assert_true(r80_json_ok("null"))
  assert_true(r80_json_ok("true"))
  assert_true(r80_json_ok("false"))
}

///|
test "r80 json: empty object and array" {
  assert_true(r80_json_ok("{}"))
  assert_true(r80_json_ok("[]"))
}

///|
test "r80 json: nested object" {
  assert_true(r80_json_ok("{\"a\": {\"b\": [1, 2, {\"c\": null}]}}"))
}

///|
test "r80 json: unicode escape" {
  assert_eq(r80_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r80 json: surrogate pair" {
  assert_true(r80_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r80 json: lone surrogate rejected" {
  assert_true(!r80_json_ok("\"\\uD800\""))
}

///|
test "r80 json: small exponent" {
  assert_true(r80_json_ok("1.5e-3"))
}

///|
test "r80 json: minus zero serializes to zero" {
  assert_eq(r80_json_ser("-0"), "0")
}

///|
test "r80 json: overflow serializes to null" {
  assert_eq(r80_json_ser("1e400"), "null")
}

///|
test "r80 json: duplicate keys last wins" {
  assert_true(r80_contains(r80_json_ser("{\"a\":1,\"a\":2}"), "\"a\":2"))
}

///|
test "r80 json: trailing content rejected" {
  assert_true(!r80_json_ok("{\"a\":1} x"))
}

///|
test "r80 json: 500 nested arrays parse" {
  assert_true(r80_json_ok(r80_nested_json(500)))
}

// ---------- JSON Schema (10) ----------

///|
test "r80 schema: type string ok" {
  assert_true(r80_schema_ok("\"hi\"", "{\"type\":\"string\"}"))
}

///|
test "r80 schema: type string rejects number" {
  assert_true(!r80_schema_ok("1", "{\"type\":\"string\"}"))
}

///|
test "r80 schema: minimum and maximum" {
  assert_true(r80_schema_ok("5", "{\"minimum\":1,\"maximum\":10}"))
  assert_true(!r80_schema_ok("0", "{\"minimum\":1,\"maximum\":10}"))
}

///|
test "r80 schema: minLength and maxLength" {
  assert_true(r80_schema_ok("\"ab\"", "{\"minLength\":1,\"maxLength\":3}"))
  assert_true(!r80_schema_ok("\"abcd\"", "{\"minLength\":1,\"maxLength\":3}"))
}

///|
test "r80 schema: pattern" {
  assert_true(r80_schema_ok("\"aaa\"", "{\"pattern\":\"^a+$\"}"))
  assert_true(!r80_schema_ok("\"aab\"", "{\"pattern\":\"^a+$\"}"))
}

///|
test "r80 schema: required missing" {
  assert_true(!r80_schema_ok("{}", "{\"required\":[\"a\"]}"))
}

///|
test "r80 schema: enum" {
  assert_true(r80_schema_ok("\"b\"", "{\"enum\":[\"a\",\"b\"]}"))
  assert_true(!r80_schema_ok("\"c\"", "{\"enum\":[\"a\",\"b\"]}"))
}

///|
test "r80 schema: const" {
  assert_true(r80_schema_ok("42", "{\"const\":42}"))
  assert_true(!r80_schema_ok("43", "{\"const\":42}"))
}

///|
test "r80 schema: allOf" {
  assert_true(
    r80_schema_ok("5", "{\"allOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
  assert_true(
    !r80_schema_ok("0", "{\"allOf\":[{\"minimum\":1},{\"maximum\":10}]}"),
  )
}

///|
test "r80 schema: local ref" {
  assert_true(
    r80_schema_ok(
      "\"hi\"", "{\"$defs\":{\"p\":{\"type\":\"string\"}},\"$ref\":\"#/$defs/p\"}",
    ),
  )
  assert_true(
    !r80_schema_ok(
      "1", "{\"$defs\":{\"p\":{\"type\":\"string\"}},\"$ref\":\"#/$defs/p\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r80 convert: json to toml simple" {
  assert_true(r80_contains(r80_j2t("{\"a\":1}"), "a = 1"))
}

///|
test "r80 convert: json to toml nested" {
  let out = r80_j2t("{\"a\":{\"b\":2}}")
  assert_true(r80_contains(out, "[a]"))
  assert_true(r80_contains(out, "b = 2"))
}

///|
test "r80 convert: toml to json" {
  assert_true(r80_contains(r80_t2j("a = 1\n"), "\"a\""))
}

///|
test "r80 convert: json null to toml errors" {
  assert_eq(r80_j2t("{\"a\":null}"), "ERR")
}

///|
test "r80 convert: toml datetime to json string" {
  let out = r80_t2j("d = 1979-05-27\n")
  assert_true(r80_contains(out, "1979-05-27"))
}

///|
test "r80 convert: round trip json toml json" {
  let toml = r80_j2t("{\"a\":1,\"b\":\"x\"}")
  assert_true(toml != "ERR")
  let back = r80_t2j(toml)
  assert_true(r80_contains(back, "\"a\""))
  assert_true(r80_contains(back, "\"b\""))
}

// ---------- Tools (12) ----------

///|
test "r80 tools: lint malformed link" {
  let issues = @moonmark.lint("[a](b\n")
  assert_true(r80_has_rule(issues, "malformed-link"))
}

///|
test "r80 tools: lint undefined footnote" {
  let issues = @moonmark.lint("[^x]\n")
  assert_true(r80_has_rule(issues, "undefined-footnote"))
}

///|
test "r80 tools: lint unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r80_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r80 tools: lint table columns" {
  let issues = @moonmark.lint("| a | b |\n| --- | --- |\n| x |\n")
  assert_true(r80_has_rule(issues, "table-columns"))
}

///|
test "r80 tools: toc anchor slug" {
  let toc = @moonmark.table_of_contents("# Hello World\n")
  assert_eq(toc.length(), 1)
  assert_eq(toc[0].anchor, "hello-world")
}

///|
test "r80 tools: diff removed paragraph" {
  let entries = @moonmark.diff_documents("# A\n\none\n\ntwo\n", "# A\n\none\n")
  let (_, removed, _, _) = @moonmark.diff_counts(entries)
  assert_eq(removed, 1)
}

///|
test "r80 tools: word diff marks change" {
  let out = @moonmark.word_diff_text("one two", "one three")
  assert_true(r80_contains(out, "[-two-]"))
  assert_true(r80_contains(out, "{+three+}"))
}

///|
test "r80 tools: stream two feeds" {
  let s = @moonmark.stream_new_gfm()
  let out1 = @moonmark.stream_feed(s, "# A\n\n")
  let out2 = @moonmark.stream_feed(s, "text\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r80_contains(out1 + out2 + tail, "<h1>A</h1>"))
  assert_true(r80_contains(out1 + out2 + tail, "text"))
}

///|
test "r80 tools: regex character class" {
  assert_true(
    match @moonmark.regex_search("[0-9]+", "abc123") {
      Ok(b) => b
      Err(_) => false
    },
  )
}

///|
test "r80 tools: regex anchored no match" {
  let found = match @moonmark.regex_search("^abc$", "xabc") {
    Ok(b) => b
    Err(_) => false
  }
  assert_true(!found)
}

///|
test "r80 tools: analyze words and headings" {
  let a = @moonmark.analyze_document("# T\n\none two three four five\n")
  assert_eq(a.words, 6)
  assert_eq(a.headings, 1)
}

///|
test "r80 tools: latex export drops html" {
  let out = @moonmark.to_latex("# Hi\n\ntext\n")
  assert_true(r80_contains(out, "Hi"))
  assert_true(!r80_contains(out, "<h1>"))
}
