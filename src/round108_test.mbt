/// Round-108 tests (small round): expand the suite past 9100 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyze/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 16, TOML 1.1 7, JSON 14, Schema 11, conversion 6,
/// tools 16 — 122 new tests in total.
///

///|
fn r108_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r108_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r108_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r108_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r108_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r108_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r108_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r108_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r108_toml_json(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_table_to_json(t)
    Err(_) => "ERR"
  }
}

///|
fn r108_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r108_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r108_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r108_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r108_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r108_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r108_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r108_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown blocks (20) ----------

///|
test "r108 md: setext h1" {
  assert_true(r108_contains(r108_md("Title\n===\n"), "<h1>Title</h1>"))
}

///|
test "r108 md: h2 with inline emphasis" {
  assert_true(r108_contains(r108_md("## a *b*\n"), "<em>b</em>"))
}

///|
test "r108 md: h4 heading" {
  assert_true(r108_contains(r108_md("#### four\n"), "<h4>four</h4>"))
}

///|
test "r108 md: h5 heading" {
  assert_true(r108_contains(r108_md("##### five\n"), "<h5>five</h5>"))
}

///|
test "r108 md: fenced code tilde" {
  let out = r108_md("~~~python\nprint(1)\n~~~\n")
  assert_true(r108_contains(out, "print(1)") && r108_contains(out, "<code"))
}

///|
test "r108 md: fenced code longer fence" {
  let out = r108_md("````\n```\n````\n")
  assert_true(r108_contains(out, "```"))
}

///|
test "r108 md: nested blockquote" {
  let out = r108_md("> a\n> > b\n")
  assert_true(r108_contains(out, "a") && r108_contains(out, "b"))
}

///|
test "r108 md: blockquote lazy continuation" {
  let out = r108_md("> first\nsecond\n")
  assert_true(r108_contains(out, "first") && r108_contains(out, "second"))
}

///|
test "r108 md: ordered list start 7" {
  let out = r108_md("7. seven\n8. eight\n")
  assert_true(r108_contains(out, "<ol") && r108_contains(out, "seven"))
}

///|
test "r108 md: ordered list with paren marker" {
  let out = r108_md("1) one\n2) two\n")
  assert_true(r108_contains(out, "one") && r108_contains(out, "two"))
}

///|
test "r108 md: list item with code block" {
  let out = r108_md("- item\n\n      code\n")
  assert_true(r108_contains(out, "item") && r108_contains(out, "code"))
}

///|
test "r108 md: two paragraphs" {
  let out = r108_md("para one\n\npara two\n")
  assert_true(r108_contains(out, "<p>para one</p>"))
}

///|
test "r108 md: link reference case insensitive" {
  assert_true(r108_contains(r108_md("[FOO]: /u\n\n[foo]\n"), "href=\"/u\""))
}

///|
test "r108 md: link reference first definition wins" {
  let out = r108_md("[a]: /one\n[a]: /two\n\n[a]\n")
  assert_true(r108_contains(out, "href=\"/one\""))
}

///|
test "r108 md: html block table" {
  assert_true(
    r108_contains(r108_md("<table>\n<tr></tr>\n</table>\n"), "<table>"),
  )
}

///|
test "r108 md: heading then paragraph" {
  let out = r108_md("# H\n\ntext\n")
  assert_true(
    r108_contains(out, "<h1>H</h1>") && r108_contains(out, "<p>text</p>"),
  )
}

///|
test "r108 md: thematic break underscores" {
  assert_true(r108_contains(r108_md("___\n"), "<hr"))
}

///|
test "r108 md: only heading no trailing newline" {
  assert_true(r108_contains(r108_md("# H"), "<h1>H</h1>"))
}

///|
test "r108 md: crlf line endings" {
  assert_true(r108_contains(r108_md("# H\r\n\r\ntext\r\n"), "<h1>H</h1>"))
}

///|
test "r108 md: tab indented code" {
  assert_true(r108_contains(r108_md("\tcode\n"), "code"))
}

// ---------- Markdown inline (17) ----------

///|
test "r108 inline: emphasis underscore" {
  assert_true(r108_contains(r108_md("_em_\n"), "<em>em</em>"))
}

///|
test "r108 inline: strong star" {
  assert_true(r108_contains(r108_md("**strong**\n"), "<strong>strong</strong>"))
}

///|
test "r108 inline: code span with backtick inside" {
  assert_true(r108_contains(r108_md("`` `x` ``\n"), "<code>`x`</code>"))
}

///|
test "r108 inline: link with angle destination" {
  assert_true(r108_contains(r108_md("[t](</u v>)\n"), "href=\"/u%20v\""))
}

///|
test "r108 inline: shortcut reference link" {
  let out = r108_md("[ref]: /u\n\n[ref]\n")
  assert_true(r108_contains(out, "href=\"/u\""))
}

///|
test "r108 inline: collapsed reference link" {
  let out = r108_md("[ref]: /u\n\n[ref][]\n")
  assert_true(r108_contains(out, "href=\"/u\""))
}

///|
test "r108 inline: image with title" {
  let out = r108_md("![alt](/img.png \"Pic\")\n")
  assert_true(
    r108_contains(out, "alt=\"alt\"") && r108_contains(out, "title=\"Pic\""),
  )
}

///|
test "r108 inline: autolink with port" {
  assert_true(
    r108_contains(
      r108_md("<http://example.com:8080/x>\n"),
      "href=\"http://example.com:8080/x\"",
    ),
  )
}

///|
test "r108 inline: escaped backslash" {
  assert_true(r108_contains(r108_md("\\\\\n"), "\\"))
}

///|
test "r108 inline: entity numeric decimal" {
  assert_true(r108_contains(r108_md("&#169;\n"), "©"))
}

///|
test "r108 inline: entity numeric hex" {
  assert_true(r108_contains(r108_md("&#xA9;\n"), "©"))
}

///|
test "r108 inline: entity unknown amp escaped" {
  assert_true(r108_contains(r108_md("&nosuchentity;\n"), "&amp;nosuchentity;"))
}

///|
test "r108 inline: soft break joins lines" {
  let out = r108_md("a\nb\n")
  assert_true(r108_contains(out, "a") && r108_contains(out, "b"))
}

///|
test "r108 inline: emphasis across newline" {
  assert_true(r108_contains(r108_md("*a\nb*\n"), "<em>"))
}

///|
test "r108 inline: code span strips newlines" {
  assert_true(r108_contains(r108_md("`a\nb`\n"), "a b"))
}

///|
test "r108 inline: link title single quotes" {
  assert_true(r108_contains(r108_md("[t](/u 'T')\n"), "title=\"T\""))
}

///|
test "r108 inline: nested emphasis in link text" {
  let out = r108_md("[*em*](/u)\n")
  assert_true(r108_contains(out, "<em>em</em>"))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r108 gfm: table center align" {
  let out = r108_gfm("| a |\n|:-:|\n| 1 |\n")
  assert_true(r108_contains(out, "center"))
}

///|
test "r108 gfm: table header cell" {
  let out = r108_gfm("| head |\n|---|\n| cell |\n")
  assert_true(r108_contains(out, "<th>head</th>"))
}

///|
test "r108 gfm: task list capital X" {
  let out = r108_gfm("- [X] done\n")
  assert_true(r108_contains(out, "checked") && r108_contains(out, "done"))
}

///|
test "r108 gfm: footnote reuse" {
  let out = r108_gfm("a[^f] b[^f]\n\n[^f]: note\n")
  assert_true(r108_contains(out, "fn-f"))
}

///|
test "r108 gfm: strikethrough with code" {
  let out = r108_gfm("~~`code`~~\n")
  assert_true(r108_contains(out, "<del>") && r108_contains(out, "code"))
}

///|
test "r108 gfm: email autolink" {
  let out = r108_gfm("user@example.com\n")
  assert_true(r108_contains(out, "mailto:user@example.com"))
}

///|
test "r108 gfm: https autolink" {
  let out = r108_gfm("https://example.com\n")
  assert_true(r108_contains(out, "href=\"https://example.com\""))
}

///|
test "r108 gfm: tagfilter escapes script tag" {
  let out = r108_gfm("<script>alert(1)</script>\n")
  assert_true(r108_contains(out, "&lt;script"))
}

///|
test "r108 extra: definition list two terms" {
  let out = r108_deflist("A\nB\n: shared\n")
  assert_true(r108_contains(out, "shared"))
}

///|
test "r108 extra: definition list nested list" {
  let out = r108_deflist("Term\n: - one\n")
  assert_true(r108_contains(out, "one"))
}

///|
test "r108 extra: superscript multi char" {
  assert_true(r108_contains(r108_sup("x^abc^\n"), "<sup>abc</sup>"))
}

///|
test "r108 extra: subscript multi char" {
  assert_true(r108_contains(r108_sub("H~2O~x\n"), "<sub>2O</sub>"))
}

///|
test "r108 math: inline math with plus" {
  assert_true(r108_contains(r108_math("$a+b$\n"), "a+b"))
}

///|
test "r108 math: display math block" {
  assert_true(r108_contains(r108_math("$$E=mc^2$$\n"), "E=mc^2"))
}

///|
test "r108 math: dollar amount not math" {
  assert_true(r108_contains(r108_math("$5 and $10\n"), "$5"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r108 toml: negative integer" {
  assert_true(r108_toml_ok("a = -42\n"))
}

///|
test "r108 toml: underscore integer" {
  assert_true(r108_toml_ok("a = 1_000_000\n"))
}

///|
test "r108 toml: inf float" {
  assert_true(r108_toml_ok("a = inf\n"))
}

///|
test "r108 toml: negative inf" {
  assert_true(r108_toml_ok("a = -inf\n"))
}

///|
test "r108 toml: nan float" {
  assert_true(r108_toml_ok("a = nan\n"))
}

///|
test "r108 toml: datetime with offset" {
  assert_true(r108_toml_ok("a = 1979-05-27T07:32:00+08:00\n"))
}

///|
test "r108 toml: local datetime" {
  assert_true(r108_toml_ok("a = 1979-05-27T07:32:00\n"))
}

///|
test "r108 toml: multiline basic string" {
  assert_true(r108_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r108 toml: multiline literal string" {
  assert_true(r108_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r108 toml: dotted keys" {
  assert_true(r108_toml_ok("a.b.c = 1\n"))
}

///|
test "r108 toml: array of tables" {
  assert_true(r108_toml_ok("[[a]]\nx = 1\n\n[[a]]\nx = 2\n"))
}

///|
test "r108 toml: nested table" {
  assert_true(r108_toml_ok("[a.b]\nx = 1\n"))
}

///|
test "r108 toml: quoted key" {
  assert_true(r108_toml_ok("\"a b\" = 1\n"))
}

///|
test "r108 toml: duplicate table rejected" {
  assert_true(!r108_toml_ok("[a]\nx = 1\n\n[a]\ny = 2\n"))
}

///|
test "r108 toml: comment line" {
  assert_true(r108_toml_ok("# comment\na = 1 # trailing\n"))
}

///|
test "r108 toml: json value contains string" {
  assert_true(r108_contains(r108_toml_json("a = \"hi\"\n"), "hi"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r108 toml11: escape x lowercase" {
  assert_true(r108_toml11_ok("a = \"\\x61\"\n"))
}

///|
test "r108 toml11: escape e in middle" {
  assert_true(r108_toml11_ok("a = \"a\\eb\"\n"))
}

///|
test "r108 toml11: multiline inline table with comment" {
  assert_true(r108_toml11_ok("a = {\n x = 1, # c\n y = 2\n}\n"))
}

///|
test "r108 toml11: time without seconds fractional" {
  assert_true(r108_toml11_ok("a = 07:32:00.999\n"))
}

///|
test "r108 toml11: inline table newline after open" {
  assert_true(r108_toml11_ok("a = {\nx = 1\n}\n"))
}

///|
test "r108 toml11: escape x rejected by v10" {
  assert_true(!r108_toml_ok("a = \"\\x41\"\n"))
}

///|
test "r108 toml11: v10 multiline string still ok" {
  assert_true(r108_toml11_ok("a = \"\"\"x\"\"\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r108 json: unicode escape" {
  assert_true(r108_json_ok("\"\\u0041\""))
}

///|
test "r108 json: surrogate pair" {
  assert_true(r108_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r108 json: top level number" {
  assert_true(r108_json_ok("42"))
}

///|
test "r108 json: top level string" {
  assert_true(r108_json_ok("\"hello\""))
}

///|
test "r108 json: exponent negative" {
  assert_true(r108_json_ok("1e-10"))
}

///|
test "r108 json: negative zero" {
  assert_true(r108_json_ok("-0"))
}

///|
test "r108 json: nested arrays" {
  assert_true(r108_json_ok("[[[[1]]]]"))
}

///|
test "r108 json: duplicate keys last wins" {
  let out = r108_json_ser("{\"a\": 1, \"a\": 2}")
  assert_true(r108_contains(out, "\"a\":2"))
}

///|
test "r108 json: unescaped newline in string rejected" {
  assert_true(!r108_json_ok("\"a\nb\""))
}

///|
test "r108 json: lone surrogate rejected" {
  assert_true(!r108_json_ok("\"\\uD800\""))
}

///|
test "r108 json: control char rejected" {
  assert_true(!r108_json_ok("\"a\u{1}b\""))
}

///|
test "r108 json: plus sign rejected" {
  assert_true(!r108_json_ok("+1"))
}

///|
test "r108 json: serialize nested object" {
  let out = r108_json_ser("{\"a\": {\"b\": [1, 2]}}")
  assert_true(r108_contains(out, "\"b\":[1,2]"))
}

///|
test "r108 json: deep nesting 100 passes" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r108_json_ok(s))
}

// ---------- JSON Schema (11) ----------

///|
test "r108 schema: type array valid" {
  assert_true(r108_schema_ok("null", "{\"type\": [\"string\", \"null\"]}"))
}

///|
test "r108 schema: type array invalid" {
  assert_true(!r108_schema_ok("1", "{\"type\": [\"string\", \"null\"]}"))
}

///|
test "r108 schema: minItems valid" {
  assert_true(
    r108_schema_ok("[1, 2]", "{\"type\": \"array\", \"minItems\": 2}"),
  )
}

///|
test "r108 schema: maxItems invalid" {
  assert_true(
    !r108_schema_ok("[1, 2, 3]", "{\"type\": \"array\", \"maxItems\": 2}"),
  )
}

///|
test "r108 schema: minProperties valid" {
  assert_true(
    r108_schema_ok("{\"a\": 1}", "{\"type\": \"object\", \"minProperties\": 1}"),
  )
}

///|
test "r108 schema: additionalProperties false" {
  assert_true(
    !r108_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"type\": \"object\", \"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r108 schema: oneOf exactly one" {
  assert_true(
    r108_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"string\"}, {\"minimum\": 0}]}",
    ),
  )
}

///|
test "r108 schema: not valid" {
  assert_true(r108_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"))
}

///|
test "r108 schema: if then valid" {
  assert_true(
    r108_schema_ok(
      "5", "{\"if\": {\"type\": \"number\"}, \"then\": {\"minimum\": 0}}",
    ),
  )
}

///|
test "r108 schema: contains valid" {
  assert_true(
    r108_schema_ok(
      "[1, 2]", "{\"type\": \"array\", \"contains\": {\"const\": 2}}",
    ),
  )
}

///|
test "r108 schema: uniqueItems invalid" {
  assert_true(
    !r108_schema_ok("[1, 1]", "{\"type\": \"array\", \"uniqueItems\": true}"),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r108 convert: json to toml float" {
  assert_true(r108_contains(r108_j2t("{\"a\": 1.5}"), "1.5"))
}

///|
test "r108 convert: json to toml bool array" {
  assert_true(r108_contains(r108_j2t("{\"a\": [true, false]}"), "true"))
}

///|
test "r108 convert: json to toml nested object" {
  assert_true(r108_contains(r108_j2t("{\"a\": {\"b\": 1}}"), "b = 1"))
}

///|
test "r108 convert: toml to json float" {
  assert_true(r108_contains(r108_t2j("a = 1.5\n"), "1.5"))
}

///|
test "r108 convert: toml to json array" {
  assert_true(r108_contains(r108_t2j("a = [1, 2]\n"), "2"))
}

///|
test "r108 convert: toml datetime to json string" {
  assert_true(
    r108_contains(r108_t2j("d = 1979-05-27T07:32:00Z\n"), "1979-05-27"),
  )
}

// ---------- Tools (16) ----------

///|
test "r108 tools: lint empty link" {
  assert_true(r108_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r108 tools: lint malformed link" {
  assert_true(r108_has_rule(@moonmark.lint("[text](\n"), "malformed-link"))
}

///|
test "r108 tools: lint undefined ref" {
  assert_true(r108_has_rule(@moonmark.lint("[a][b]\n"), "undefined-ref"))
}

///|
test "r108 tools: lint unclosed code fence" {
  assert_true(
    r108_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r108 tools: slugify underscore kept" {
  assert_eq(@moonmark.slugify("a_b c"), "a_b-c")
}

///|
test "r108 tools: slugify uppercase" {
  assert_eq(@moonmark.slugify("ABC"), "abc")
}

///|
test "r108 tools: toc three headings" {
  assert_eq(@moonmark.table_of_contents("# A\n## B\n### C\n").length(), 3)
}

///|
test "r108 tools: analyze words" {
  assert_true(@moonmark.analyze_document("# H\n\nword word\n").words >= 2)
}

///|
test "r108 tools: diff changed paragraph" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "b\n"),
  )
  assert_true(changed >= 1)
}

///|
test "r108 tools: stream renders paragraph" {
  let s = @moonmark.stream_new_gfm()
  let p1 = @moonmark.stream_feed(s, "hello\n\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r108_contains(p1 + tail, "hello"))
}

///|
test "r108 tools: regex digits" {
  assert_true(r108_regex("\\d+", "abc123"))
}

///|
test "r108 tools: regex char class" {
  assert_true(r108_regex("[0-9]+", "42"))
}

///|
test "r108 tools: regex no match" {
  assert_true(!r108_regex("xyz", "abc"))
}

///|
test "r108 tools: chat render escapes script" {
  let out = @moonmark.render_chat("<script>alert(1)</script>\n")
  assert_true(!r108_contains(out, "<script>alert"))
}

///|
test "r108 tools: plain text heading" {
  assert_true(r108_contains(@moonmark.to_plain_text("# Head\n"), "Head"))
}

///|
test "r108 tools: latex code span" {
  assert_true(r108_contains(@moonmark.to_latex("`x`\n"), "x"))
}
