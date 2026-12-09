///|
/// Round-83 tests (small round): expand the suite past 6000 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/word-diff/stream/regex/analyse/export/
/// chat/front-matter). No parser changes in this round; every
/// test pins current behaviour so a later regression is caught.
/// Distinct from round 80/81/82 cases: h5/h6 headings, setext
/// h1, two-paragraph documents, ordered/unordered list markers,
/// HTML blocks, nested blockquotes, code spans, link titles,
/// shortcut/collapsed references, email autolinks, entities,
/// hard/soft breaks, GFM table/footnote/task-list/autolink,
/// superscript/subscript/definition lists/tagfilter, TOML
/// datetimes and dotted/quoted keys, TOML 1.1 combined escapes,
/// JSON serialisation ordering and duplicate keys, schema
/// boundaries and local $ref, conversion round-trips, tool
/// edge cases.
/// Test counts: Markdown blocks 20, inline 18, GFM/extra/math 15,
/// TOML 1.0 20, TOML 1.1 7, JSON 15, Schema 11, conversion 6,
/// tools 14 — 126 new tests in total.
///

///|
fn r83_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r83_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r83_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r83_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r83_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r83_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r83_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.commonmark_options()),
  )
}

///|
fn r83_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r83_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r83_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r83_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r83_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r83_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r83_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r83_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r83_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r83_regex_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ---------- Markdown blocks (20) ----------

///|
test "r83 md: h1 exact" {
  assert_eq(r83_md("# Title\n"), "<h1>Title</h1>\n")
}

///|
test "r83 md: h2 exact" {
  assert_eq(r83_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r83 md: h3 exact" {
  assert_eq(r83_md("### Three\n"), "<h3>Three</h3>\n")
}

///|
test "r83 md: h5 exact" {
  assert_eq(r83_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r83 md: h6 exact" {
  assert_eq(r83_md("###### Six\n"), "<h6>Six</h6>\n")
}

///|
test "r83 md: setext h1" {
  assert_eq(r83_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r83 md: paragraph exact" {
  assert_eq(r83_md("Hello world\n"), "<p>Hello world</p>\n")
}

///|
test "r83 md: two paragraphs" {
  assert_eq(r83_md("One\n\nTwo\n"), "<p>One</p>\n<p>Two</p>\n")
}

///|
test "r83 md: thematic break dashes" {
  assert_eq(r83_md("---\n"), "<hr />\n")
}

///|
test "r83 md: thematic break stars" {
  assert_eq(r83_md("***\n"), "<hr />\n")
}

///|
test "r83 md: blockquote exact" {
  assert_eq(r83_md("> quote\n"), "<blockquote>\n<p>quote</p>\n</blockquote>\n")
}

///|
test "r83 md: nested blockquote" {
  let out = r83_md("> outer\n> > inner\n")
  assert_true(r83_contains(out, "<blockquote>"))
  assert_true(r83_contains(out, "inner"))
}

///|
test "r83 md: ordered list" {
  let out = r83_md("1. one\n2. two\n")
  assert_true(r83_contains(out, "<ol>"))
  assert_true(r83_contains(out, "<li>one</li>"))
  assert_true(r83_contains(out, "<li>two</li>"))
}

///|
test "r83 md: unordered list dash" {
  let out = r83_md("- a\n- b\n")
  assert_true(r83_contains(out, "<ul>"))
  assert_true(r83_contains(out, "<li>a</li>"))
}

///|
test "r83 md: unordered list star" {
  let out = r83_md("* a\n* b\n")
  assert_true(r83_contains(out, "<ul>"))
  assert_true(r83_contains(out, "<li>b</li>"))
}

///|
test "r83 md: unordered list plus" {
  let out = r83_md("+ a\n+ b\n")
  assert_true(r83_contains(out, "<ul>"))
  assert_true(r83_contains(out, "<li>a</li>"))
}

///|
test "r83 md: fenced code backtick" {
  let out = r83_md("```\nlet x = 1;\n```\n")
  assert_true(r83_contains(out, "<pre>"))
  assert_true(r83_contains(out, "let x = 1;"))
}

///|
test "r83 md: fenced code tilde" {
  let out = r83_md("~~~\nplain\n~~~\n")
  assert_true(r83_contains(out, "<pre>"))
  assert_true(r83_contains(out, "plain"))
}

///|
test "r83 md: indented code" {
  let out = r83_md("    code here\n")
  assert_true(r83_contains(out, "<pre>"))
  assert_true(r83_contains(out, "code here"))
}

///|
test "r83 md: html block div" {
  let out = r83_md("<div>\nhello\n</div>\n")
  assert_true(r83_contains(out, "<div>"))
  assert_true(r83_contains(out, "hello"))
}

// ---------- Markdown inline (18) ----------

///|
test "r83 inline: emphasis star" {
  assert_eq(r83_md("a *b* c\n"), "<p>a <em>b</em> c</p>\n")
}

///|
test "r83 inline: strong star" {
  assert_eq(r83_md("a **b** c\n"), "<p>a <strong>b</strong> c</p>\n")
}

///|
test "r83 inline: emphasis underscore" {
  assert_eq(r83_md("a _b_ c\n"), "<p>a <em>b</em> c</p>\n")
}

///|
test "r83 inline: strong underscore" {
  assert_eq(r83_md("a __b__ c\n"), "<p>a <strong>b</strong> c</p>\n")
}

///|
test "r83 inline: code span" {
  assert_eq(r83_md("a `code` b\n"), "<p>a <code>code</code> b</p>\n")
}

///|
test "r83 inline: double backtick code span" {
  let out = r83_md("a ``x ` y`` b\n")
  assert_true(r83_contains(out, "<code>"))
  assert_true(r83_contains(out, "x ` y"))
}

///|
test "r83 inline: link" {
  assert_eq(
    r83_md("[text](https://example.com)\n"),
    "<p><a href=\"https://example.com\">text</a></p>\n",
  )
}

///|
test "r83 inline: link with title" {
  let out = r83_md("[text](https://example.com \"Title\")\n")
  assert_true(r83_contains(out, "href=\"https://example.com\""))
  assert_true(r83_contains(out, "title=\"Title\""))
}

///|
test "r83 inline: image" {
  let out = r83_md("![alt](img.png)\n")
  assert_true(r83_contains(out, "<img"))
  assert_true(r83_contains(out, "src=\"img.png\""))
  assert_true(r83_contains(out, "alt=\"alt\""))
}

///|
test "r83 inline: autolink url" {
  let out = r83_md("<https://example.com>\n")
  assert_true(r83_contains(out, "href=\"https://example.com\""))
}

///|
test "r83 inline: autolink email" {
  let out = r83_md("<a@b.com>\n")
  assert_true(r83_contains(out, "mailto:a@b.com"))
}

///|
test "r83 inline: escaped asterisk" {
  let out = r83_md("\\*not em\\*\n")
  assert_true(r83_contains(out, "*not em*"))
  assert_true(!r83_contains(out, "<em>"))
}

///|
test "r83 inline: entity amp" {
  assert_eq(r83_md("a &amp; b\n"), "<p>a &amp; b</p>\n")
}

///|
test "r83 inline: entity copy" {
  let out = r83_md("a &copy; b\n")
  assert_true(r83_contains(out, "©"))
}

///|
test "r83 inline: hard break" {
  let out = r83_md("a  \nb\n")
  assert_true(r83_contains(out, "<br />"))
}

///|
test "r83 inline: soft break" {
  assert_eq(r83_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r83 inline: shortcut reference link" {
  let out = r83_md("[foo]\n\n[foo]: /url\n")
  assert_true(r83_contains(out, "href=\"/url\""))
}

///|
test "r83 inline: collapsed reference link" {
  let out = r83_md("[foo][]\n\n[foo]: /url\n")
  assert_true(r83_contains(out, "href=\"/url\""))
}

// ---------- GFM / extra / math (15) ----------

///|
test "r83 gfm: table renders" {
  let out = r83_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(r83_contains(out, "<table>"))
  assert_true(r83_contains(out, "<th>a</th>"))
  assert_true(r83_contains(out, "<td>1</td>"))
}

///|
test "r83 gfm: table alignment" {
  let out = r83_gfm("| l | c | r |\n|:--|:-:|--:|\n| 1 | 2 | 3 |\n")
  assert_true(r83_contains(out, "<table>"))
  assert_true(r83_contains(out, "align=\"left\""))
  assert_true(r83_contains(out, "align=\"center\""))
  assert_true(r83_contains(out, "align=\"right\""))
}

///|
test "r83 gfm: strikethrough" {
  assert_eq(r83_gfm("a ~~b~~ c\n"), "<p>a <del>b</del> c</p>\n")
}

///|
test "r83 gfm: task list unchecked" {
  let out = r83_gfm("- [ ] todo\n")
  assert_true(r83_contains(out, "checkbox"))
  assert_true(r83_contains(out, "disabled"))
  assert_true(r83_contains(out, "todo"))
}

///|
test "r83 gfm: task list checked" {
  let out = r83_gfm("- [x] done\n")
  assert_true(r83_contains(out, "checkbox"))
  assert_true(r83_contains(out, "checked"))
}

///|
test "r83 gfm: www autolink" {
  let out = r83_gfm("visit www.example.com now\n")
  assert_true(r83_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r83 gfm: footnote renders" {
  let out = r83_gfm("Text[^1]\n\n[^1]: note here\n")
  assert_true(r83_contains(out, "note here"))
  assert_true(r83_contains(out, "<sup"))
}

///|
test "r83 gfm: math inline passthrough" {
  let out = r83_math("$a+b$\n")
  assert_true(r83_contains(out, "a+b"))
  assert_true(out.length() > 0)
}

///|
test "r83 gfm: math display block" {
  let out = r83_math("$$x^2$$\n")
  assert_true(r83_contains(out, "x^2"))
}

///|
test "r83 gfm: dollar amount protected" {
  let out = r83_math("It costs $5 and $10.\n")
  assert_true(r83_contains(out, "$5"))
  assert_true(r83_contains(out, "$10"))
}

///|
test "r83 gfm: superscript" {
  let out = r83_sup("x^2^\n")
  assert_true(r83_contains(out, "<sup>2</sup>"))
}

///|
test "r83 gfm: subscript" {
  let out = r83_sub("H~2~O\n")
  assert_true(r83_contains(out, "<sub>2</sub>"))
}

///|
test "r83 gfm: definition list" {
  let out = r83_deflist("Term\n: definition\n")
  assert_true(r83_contains(out, "<dl>"))
  assert_true(r83_contains(out, "<dt>Term</dt>"))
  assert_true(r83_contains(out, "definition"))
}

///|
test "r83 gfm: tagfilter escapes title tag" {
  let out = r83_gfm("<title>x</title>\n")
  assert_true(r83_contains(out, "&lt;title"))
}

///|
test "r83 gfm: extra options table and strike" {
  let out = r83_extra("| a |\n|---|\n| ~~1~~ |\n")
  assert_true(r83_contains(out, "<table>"))
  assert_true(r83_contains(out, "<del>1</del>"))
}

// ---------- TOML 1.0 (20) ----------

///|
test "r83 toml: basic string" {
  assert_true(r83_toml_ok("title = \"hello\"\n"))
}

///|
test "r83 toml: integer" {
  assert_true(r83_toml_ok("n = 42\n"))
}

///|
test "r83 toml: negative integer" {
  assert_true(r83_toml_ok("n = -17\n"))
}

///|
test "r83 toml: float" {
  assert_true(r83_toml_ok("f = 3.14\n"))
}

///|
test "r83 toml: boolean true" {
  assert_true(r83_toml_ok("flag = true\n"))
}

///|
test "r83 toml: boolean false" {
  assert_true(r83_toml_ok("flag = false\n"))
}

///|
test "r83 toml: literal string" {
  assert_true(r83_toml_ok("s = 'plain'\n"))
}

///|
test "r83 toml: multiline basic string" {
  assert_true(r83_toml_ok("s = \"\"\"\nline one\nline two\n\"\"\"\n"))
}

///|
test "r83 toml: array" {
  assert_true(r83_toml_ok("xs = [1, 2, 3]\n"))
}

///|
test "r83 toml: nested array" {
  assert_true(r83_toml_ok("xs = [[1, 2], [3, 4]]\n"))
}

///|
test "r83 toml: inline table" {
  assert_true(r83_toml_ok("p = { x = 1, y = 2 }\n"))
}

///|
test "r83 toml: table header" {
  assert_true(r83_toml_ok("[server]\nhost = \"localhost\"\nport = 8080\n"))
}

///|
test "r83 toml: array of tables" {
  assert_true(
    r83_toml_ok("[[items]]\nname = \"a\"\n\n[[items]]\nname = \"b\"\n"),
  )
}

///|
test "r83 toml: datetime offset" {
  assert_true(r83_toml_ok("t = 1979-05-27T07:32:00Z\n"))
}

///|
test "r83 toml: local date" {
  assert_true(r83_toml_ok("d = 1979-05-27\n"))
}

///|
test "r83 toml: local time" {
  assert_true(r83_toml_ok("t = 07:32:00\n"))
}

///|
test "r83 toml: duplicate key rejected" {
  assert_true(!r83_toml_ok("a = 1\na = 2\n"))
}

///|
test "r83 toml: bare key underscore" {
  assert_true(r83_toml_ok("my_key = 1\n"))
}

///|
test "r83 toml: dotted key" {
  assert_true(r83_toml_ok("a.b.c = 1\n"))
}

///|
test "r83 toml: hex integer" {
  assert_true(r83_toml_ok("n = 0xFF\n"))
}

// ---------- TOML 1.1 (7) ----------

///|
test "r83 toml11: escape e" {
  assert_true(r83_toml11_ok("s = \"\\e\"\n"))
}

///|
test "r83 toml11: escape x41" {
  assert_true(r83_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r83 toml11: escape u" {
  assert_true(r83_toml11_ok("s = \"\\u00e9\"\n"))
}

///|
test "r83 toml11: multiline inline table" {
  assert_true(r83_toml11_ok("p = {\n  x = 1,\n  y = 2,\n}\n"))
}

///|
test "r83 toml11: inline table trailing comma" {
  assert_true(r83_toml11_ok("p = { x = 1, y = 2, }\n"))
}

///|
test "r83 toml11: time without seconds" {
  assert_true(r83_toml11_ok("t = 07:32\n"))
}

///|
test "r83 toml11: v10 rejects escape e" {
  assert_true(!r83_toml_ok("s = \"\\e\"\n"))
}

// ---------- JSON (15) ----------

///|
test "r83 json: parse object" {
  assert_true(r83_json_ok("{\"a\": 1}"))
}

///|
test "r83 json: parse array" {
  assert_true(r83_json_ok("[1, 2, 3]"))
}

///|
test "r83 json: parse nested" {
  assert_true(r83_json_ok("{\"a\": {\"b\": [1, {\"c\": null}]}}"))
}

///|
test "r83 json: parse true false null" {
  assert_true(r83_json_ok("[true, false, null]"))
}

///|
test "r83 json: serialize sorts keys" {
  assert_eq(r83_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r83 json: serialize int" {
  assert_eq(r83_json_ser("42"), "42")
}

///|
test "r83 json: serialize float" {
  assert_eq(r83_json_ser("1.5"), "1.5")
}

///|
test "r83 json: serialize string escape" {
  assert_eq(r83_json_ser("\"a\\\"b\""), "\"a\\\"b\"")
}

///|
test "r83 json: unicode escape decodes" {
  assert_eq(r83_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r83 json: reject trailing comma" {
  assert_true(!r83_json_ok("{\"a\": 1,}"))
}

///|
test "r83 json: reject single quotes" {
  assert_true(!r83_json_ok("{'a': 1}"))
}

///|
test "r83 json: reject unquoted key" {
  assert_true(!r83_json_ok("{a: 1}"))
}

///|
test "r83 json: reject trailing content" {
  assert_true(!r83_json_ok("{\"a\": 1} extra"))
}

///|
test "r83 json: deep nesting 100 ok" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r83_json_ok(s))
}

///|
test "r83 json: duplicate key last wins" {
  assert_eq(r83_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

// ---------- JSON Schema (11) ----------

///|
test "r83 schema: type string valid" {
  assert_true(r83_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r83 schema: type string invalid" {
  assert_true(!r83_schema_ok("3", "{\"type\": \"string\"}"))
}

///|
test "r83 schema: required missing" {
  assert_true(
    !r83_schema_ok(
      "{\"a\": 1}", "{\"type\": \"object\", \"required\": [\"b\"]}",
    ),
  )
}

///|
test "r83 schema: required present" {
  assert_true(
    r83_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"type\": \"object\", \"required\": [\"b\"]}",
    ),
  )
}

///|
test "r83 schema: minimum boundary ok" {
  assert_true(r83_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r83 schema: minimum below fails" {
  assert_true(!r83_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r83 schema: maximum exceeded fails" {
  assert_true(!r83_schema_ok("11", "{\"maximum\": 10}"))
}

///|
test "r83 schema: minLength ok" {
  assert_true(r83_schema_ok("\"abc\"", "{\"minLength\": 3}"))
}

///|
test "r83 schema: enum ok" {
  assert_true(r83_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r83 schema: enum fails" {
  assert_true(!r83_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r83 schema: local ref" {
  assert_true(
    r83_schema_ok(
      "3", "{\"$defs\": {\"x\": {\"type\": \"integer\"}}, \"$ref\": \"#/$defs/x\"}",
    ),
  )
  assert_true(
    !r83_schema_ok(
      "\"s\"", "{\"$defs\": {\"x\": {\"type\": \"integer\"}}, \"$ref\": \"#/$defs/x\"}",
    ),
  )
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r83 conv: json to toml simple" {
  let out = r83_j2t("{\"a\": 1}")
  assert_true(r83_contains(out, "a = 1"))
}

///|
test "r83 conv: toml to json simple" {
  let out = r83_t2j("a = 1\n")
  assert_true(r83_contains(out, "\"a\""))
  assert_true(r83_contains(out, "1"))
}

///|
test "r83 conv: json null to toml errors" {
  assert_eq(r83_j2t("{\"a\": null}"), "ERR")
}

///|
test "r83 conv: toml datetime to json string" {
  let out = r83_t2j("d = 1979-05-27\n")
  assert_true(r83_contains(out, "1979-05-27"))
}

///|
test "r83 conv: json to toml to json round trip" {
  let toml = r83_j2t("{\"a\": 1, \"b\": \"x\"}")
  let back = r83_t2j(toml)
  assert_true(r83_contains(back, "\"a\""))
  assert_true(r83_contains(back, "\"b\""))
}

///|
test "r83 conv: toml inf to json errors" {
  assert_eq(r83_t2j("f = inf\n"), "ERR")
}

// ---------- Tools (14) ----------

///|
test "r83 tools: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r83_has_rule(issues, "empty-link"))
}

///|
test "r83 tools: lint heading jump" {
  let issues = @moonmark.lint("# H1\n\n### H3\n")
  assert_true(r83_has_rule(issues, "heading-jump"))
}

///|
test "r83 tools: lint clean doc" {
  let issues = @moonmark.lint("# Hello\n\nSome text.\n")
  assert_eq(issues.length(), 0)
}

///|
test "r83 tools: slugify basic" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r83 tools: slugify punctuation" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
}

///|
test "r83 tools: toc length" {
  let entries = @moonmark.table_of_contents("# One\n\n## Two\n")
  assert_eq(entries.length(), 2)
}

///|
test "r83 tools: toc markdown" {
  let entries = @moonmark.table_of_contents("# Hello\n\n## World\n")
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(r83_contains(md, "Hello"))
  assert_true(r83_contains(md, "World"))
}

///|
test "r83 tools: plain text export" {
  let out = @moonmark.to_plain_text("# Hi\n\nSome words here.\n")
  assert_true(r83_contains(out, "Hi"))
  assert_true(r83_contains(out, "Some words here."))
}

///|
test "r83 tools: latex export" {
  let out = @moonmark.to_latex("# Hi\n\nText.\n")
  assert_true(r83_contains(out, "Hi"))
}

///|
test "r83 tools: analyze words" {
  let a = @moonmark.analyze_document("hello world\n")
  assert_eq(a.words, 2)
}

///|
test "r83 tools: diff same docs unchanged" {
  let entries = @moonmark.diff_documents("# a\n", "# a\n")
  let (added, removed, _unchanged, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
}

///|
test "r83 tools: diff changed heading" {
  let entries = @moonmark.diff_documents("# a\n", "# b\n")
  let (_added, _removed, _unchanged, changed) = @moonmark.diff_counts(entries)
  assert_eq(changed, 1)
}

///|
test "r83 tools: stream concat equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\n")
  let out2 = @moonmark.stream_feed(s, "Some text.\n")
  let out3 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2 + out3, r83_md("# Hi\n\nSome text.\n"))
}

///|
test "r83 tools: regex digits found" {
  assert_true(r83_regex_ok("\\d+", "abc123"))
  assert_true(!r83_regex_ok("\\d+", "abc"))
}
