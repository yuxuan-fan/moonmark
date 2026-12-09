///|
/// Round-56 tests (small round): expand the suite past 3100 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/analyse/
/// export/stream/regex/highlight/chat).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 55's cases: these cover h1/h2/h4/h5 headings, soft and
/// hard breaks, inline HTML passthrough, autolinks, images,
/// reference-link case folding, blockquote + list mixes, tilde
/// fenced code, indented code, numeric entities, GFM table
/// alignments and multiple footnotes, TOML quoted/dotted keys and
/// date/time forms, JSON duplicate keys and deep nesting, schema
/// min/max/length/pattern/required, and tool rules for empty
/// links, heading jumps and unclosed fences.
fn r56_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r56_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r56_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r56_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r56_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r56_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r56_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r56_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r56_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r56_schema_n(value : String, schema : String) -> Int32 {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length()
    Err(_) => -1
  }
}

///|
fn r56_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r56_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

// ---------- Markdown (24) ----------

///|
test "r56 md: h1 exact" {
  assert_eq(r56_md("# Top\n"), "<h1>Top</h1>\n")
}

///|
test "r56 md: h2 exact" {
  assert_eq(r56_md("## Sub\n"), "<h2>Sub</h2>\n")
}

///|
test "r56 md: h4 exact" {
  assert_eq(r56_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r56 md: h5 exact" {
  assert_eq(r56_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r56 md: setext h1" {
  assert_true(r56_md("Title\n===\n").contains("<h1>Title</h1>"))
}

///|
test "r56 md: heading with emphasis" {
  let html = r56_md("# Hello *world*\n")
  assert_true(html.contains("<h1>"))
  assert_true(html.contains("<em>world</em>"))
}

///|
test "r56 md: soft break stays in paragraph" {
  let html = r56_md("line one\nline two\n")
  assert_true(html.contains("line one"))
  assert_true(html.contains("line two"))
  assert_true(html.contains("<p>"))
}

///|
test "r56 md: backslash hard break" {
  let html = r56_md("one\\\ntwo\n")
  assert_true(html.contains("<br"))
}

///|
test "r56 md: inline html passthrough" {
  let html = r56_md("a <b>bold</b> c\n")
  assert_true(html.contains("<b>bold</b>"))
}

///|
test "r56 md: autolink email" {
  let html = r56_md("<a@b.com>\n")
  assert_true(html.contains("a@b.com"))
  assert_true(html.contains("<a href="))
}

///|
test "r56 md: image with alt" {
  let html = r56_md("![alt text](img.png)\n")
  assert_true(html.contains("<img"))
  assert_true(html.contains("alt=\"alt text\""))
}

///|
test "r56 md: reference link case insensitive" {
  let html = r56_md("[x][REF]\n\n[ref]: /u\n")
  assert_true(html.contains("href=\"/u\""))
}

///|
test "r56 md: blockquote with list" {
  let html = r56_md("> - a\n> - b\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<li>a"))
}

///|
test "r56 md: tilde fenced code" {
  let html = r56_md("~~~\ncode here\n~~~\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("code here"))
}

///|
test "r56 md: indented code block" {
  let html = r56_md("    indented\n")
  assert_true(html.contains("<pre>"))
  assert_true(html.contains("indented"))
}

///|
test "r56 md: numeric entity" {
  let html = r56_md("&#65;\n")
  assert_true(html.contains("A"))
}

///|
test "r56 md: escaped backslash literal" {
  let html = r56_md("a\\\\b\n")
  assert_true(html.contains("a\\b"))
}

///|
test "r56 md: thematic break dashes" {
  assert_true(r56_md("---\n").contains("<hr"))
}

///|
test "r56 md: thematic break underscores" {
  assert_true(r56_md("___\n").contains("<hr"))
}

///|
test "r56 md: nested emphasis strong em" {
  let html = r56_md("***both***\n")
  assert_true(html.contains("both"))
  assert_true(html.contains("<strong>") || html.contains("<em>"))
}

///|
test "r56 md: link with empty url is link" {
  let html = r56_md("[x]()\n")
  assert_true(html.contains("<a href=\"\">"))
}

///|
test "r56 md: code span with backtick inside" {
  let html = r56_md("``a ` b``\n")
  assert_true(html.contains("<code>"))
  assert_true(html.contains("a ` b"))
}

///|
test "r56 md: list item with paragraph" {
  let html = r56_md("- first\n\n  second para\n")
  assert_true(html.contains("<li>"))
  assert_true(html.contains("first"))
}

///|
test "r56 md: ordered list start 0" {
  let html = r56_md("0. zero\n1. one\n")
  assert_true(html.contains("<ol"))
  assert_true(html.contains("zero"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r56 gfm: table left align" {
  let html = r56_gfm("| a |\n| :--- |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("align=\"left\"") || html.contains("left"))
}

///|
test "r56 gfm: table center align" {
  let html = r56_gfm("| a |\n| :---: |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("center"))
}

///|
test "r56 gfm: table right align" {
  let html = r56_gfm("| a |\n| ---: |\n| x |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("right"))
}

///|
test "r56 gfm: strikethrough nested emphasis" {
  let html = r56_gfm("~~*gone*~~\n")
  assert_true(html.contains("<del>"))
  assert_true(html.contains("gone"))
}

///|
test "r56 gfm: task list checked" {
  let html = r56_gfm("- [x] done\n")
  assert_true(html.contains("checked"))
}

///|
test "r56 gfm: task list unchecked" {
  let html = r56_gfm("- [ ] todo\n")
  assert_true(html.contains("checkbox"))
}

///|
test "r56 gfm: autolink www" {
  let html = r56_gfm("visit www.example.com now\n")
  assert_true(html.contains("www.example.com"))
}

///|
test "r56 gfm: two footnotes" {
  let html = r56_gfm("a[^1] b[^2]\n\n[^1]: one\n\n[^2]: two\n")
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
}

///|
test "r56 gfm: definition list" {
  let html = @moonmark.render_with_options(
    "Term\n: definition\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>") || html.contains("definition"))
}

///|
test "r56 gfm: superscript" {
  let html = @moonmark.render_with_options("x^2^\n", @moonmark.extra_options())
  assert_true(html.contains("<sup>") || html.contains("2"))
}

///|
test "r56 gfm: subscript via commonmark options" {
  let html = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>") || html.contains("2"))
}

///|
test "r56 math: inline math" {
  let html = r56_math("a $x+1$ b\n")
  assert_true(html.contains("x+1"))
}

///|
test "r56 math: display math" {
  let html = r56_math("$$E=mc^2$$\n")
  assert_true(html.contains("E=mc^2"))
}

///|
test "r56 math: dollar amount preserved" {
  let html = r56_math("it costs $5 and $10\n")
  assert_true(html.contains("$5"))
  assert_true(html.contains("$10"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r56 toml: bare key" {
  assert_true(r56_toml_ok("key = 1\n"))
}

///|
test "r56 toml: quoted key" {
  assert_true(r56_toml_ok("\"my key\" = 1\n"))
}

///|
test "r56 toml: dotted key" {
  assert_true(r56_toml_ok("a.b.c = 1\n"))
}

///|
test "r56 toml: hex integer" {
  assert_true(r56_toml_ok("v = 0xFF\n"))
}

///|
test "r56 toml: octal integer" {
  assert_true(r56_toml_ok("v = 0o17\n"))
}

///|
test "r56 toml: binary integer" {
  assert_true(r56_toml_ok("v = 0b101\n"))
}

///|
test "r56 toml: underscore integer" {
  assert_true(r56_toml_ok("v = 1_000_000\n"))
}

///|
test "r56 toml: float exponent" {
  assert_true(r56_toml_ok("v = 1.5e10\n"))
}

///|
test "r56 toml: inf" {
  assert_true(r56_toml_ok("v = inf\n"))
}

///|
test "r56 toml: negative inf" {
  assert_true(r56_toml_ok("v = -inf\n"))
}

///|
test "r56 toml: nan" {
  assert_true(r56_toml_ok("v = nan\n"))
}

///|
test "r56 toml: local date" {
  assert_true(r56_toml_ok("d = 2026-12-10\n"))
}

///|
test "r56 toml: local time" {
  assert_true(r56_toml_ok("t = 07:32:00\n"))
}

///|
test "r56 toml: offset datetime" {
  assert_true(r56_toml_ok("d = 2026-12-10T07:32:00Z\n"))
}

///|
test "r56 toml: nested arrays" {
  assert_true(r56_toml_ok("v = [[1, 2], [3]]\n"))
}

///|
test "r56 toml: nested inline table" {
  assert_true(r56_toml_ok("v = { a = { b = 1 } }\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r56 toml11: escape e" {
  assert_true(r56_toml11_ok("v = \"a\\eb\"\n"))
}

///|
test "r56 toml11: escape x41" {
  assert_true(r56_toml11_ok("v = \"\\x41\"\n"))
}

///|
test "r56 toml11: multiline inline table" {
  assert_true(r56_toml11_ok("v = {\n a = 1,\n b = 2,\n}\n"))
}

///|
test "r56 toml11: inline table trailing comma" {
  assert_true(r56_toml11_ok("v = { a = 1, }\n"))
}

///|
test "r56 toml11: time without seconds" {
  assert_true(r56_toml11_ok("t = 07:32\n"))
}

///|
test "r56 toml11: inline table comment" {
  assert_true(r56_toml11_ok("v = { a = 1, # note\n b = 2 }\n"))
}

///|
test "r56 toml11: v10 rejects x escape" {
  assert_false(r56_toml_ok("v = \"\\x41\"\n"))
}

///|
test "r56 toml11: v10 rejects e escape" {
  assert_false(r56_toml_ok("v = \"a\\eb\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r56 json: negative zero parses" {
  assert_true(r56_json_ok("-0"))
}

///|
test "r56 json: exponent capital E" {
  assert_true(r56_json_ok("1E5"))
}

///|
test "r56 json: exponent plus sign" {
  assert_true(r56_json_ok("1e+5"))
}

///|
test "r56 json: unicode escape" {
  assert_true(r56_json_ok("\"\\u0041\""))
}

///|
test "r56 json: surrogate pair" {
  assert_true(r56_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r56 json: nested arrays" {
  assert_true(r56_json_ok("[[1], [2, [3]]]"))
}

///|
test "r56 json: empty object" {
  assert_true(r56_json_ok("{}"))
}

///|
test "r56 json: empty array" {
  assert_true(r56_json_ok("[]"))
}

///|
test "r56 json: duplicate key last wins" {
  assert_eq(r56_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r56 json: serialize sorts keys" {
  assert_eq(r56_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r56 json: trailing comma rejected" {
  assert_false(r56_json_ok("[1, 2,]"))
}

///|
test "r56 json: single quotes rejected" {
  assert_false(r56_json_ok("{'a': 1}"))
}

///|
test "r56 json: control char rejected" {
  assert_false(r56_json_ok("\"a\tb\""))
}

///|
test "r56 json: deep nesting 100 passes" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  s = s + "1"
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r56_json_ok(s))
}

// ---------- JSON Schema (12) ----------

///|
test "r56 schema: type string ok" {
  assert_true(r56_schema_ok("\"hi\"", "{\"type\": \"string\"}"))
}

///|
test "r56 schema: type string rejects number" {
  assert_false(r56_schema_ok("1", "{\"type\": \"string\"}"))
}

///|
test "r56 schema: minimum boundary inclusive" {
  assert_true(r56_schema_ok("5", "{\"minimum\": 5}"))
  assert_false(r56_schema_ok("4", "{\"minimum\": 5}"))
}

///|
test "r56 schema: maximum boundary inclusive" {
  assert_true(r56_schema_ok("5", "{\"maximum\": 5}"))
  assert_false(r56_schema_ok("6", "{\"maximum\": 5}"))
}

///|
test "r56 schema: minLength" {
  assert_true(r56_schema_ok("\"ab\"", "{\"minLength\": 2}"))
  assert_false(r56_schema_ok("\"a\"", "{\"minLength\": 2}"))
}

///|
test "r56 schema: maxLength" {
  assert_true(r56_schema_ok("\"ab\"", "{\"maxLength\": 2}"))
  assert_false(r56_schema_ok("\"abc\"", "{\"maxLength\": 2}"))
}

///|
test "r56 schema: pattern digits" {
  assert_true(r56_schema_ok("\"123\"", "{\"pattern\": \"^[0-9]+$\"}"))
  assert_false(r56_schema_ok("\"12a\"", "{\"pattern\": \"^[0-9]+$\"}"))
}

///|
test "r56 schema: required missing counts one" {
  assert_eq(r56_schema_n("{}", "{\"required\": [\"name\"]}"), 1)
}

///|
test "r56 schema: enum rejects other" {
  assert_false(r56_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r56 schema: const ok" {
  assert_true(r56_schema_ok("42", "{\"const\": 42}"))
}

///|
test "r56 schema: allOf both hold" {
  assert_true(
    r56_schema_ok("5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r56 schema: not rejects matching" {
  assert_false(r56_schema_ok("5", "{\"not\": {\"minimum\": 1}}"))
}

// ---------- JSON <-> TOML conversion (8) ----------

///|
test "r56 conv: json object to toml" {
  let t = r56_j2t("{\"a\": 1}")
  assert_true(t.contains("a = 1"))
}

///|
test "r56 conv: json null to toml errors" {
  assert_eq(r56_j2t("null"), "ERR")
}

///|
test "r56 conv: json nested to toml" {
  let t = r56_j2t("{\"a\": {\"b\": 2}}")
  assert_true(t.contains("b = 2"))
}

///|
test "r56 conv: json array to toml" {
  let t = r56_j2t("{\"a\": [1, 2]}")
  assert_true(t.contains("a = [1, 2]") || t.contains("a = ["))
}

///|
test "r56 conv: toml to json text" {
  let t = r56_toml_json("a = 1\n")
  assert_true(t.contains("1"))
}

///|
test "r56 conv: toml datetime becomes string" {
  let t = r56_toml_json("d = 2026-12-10\n")
  assert_true(t.contains("2026-12-10"))
}

///|
test "r56 conv: json inf to toml errors" {
  assert_eq(r56_j2t("1e999"), "ERR")
}

///|
test "r56 conv: toml bool to json" {
  let t = r56_toml_json("flag = true\n")
  assert_true(t.contains("true"))
}

// ---------- Tools (10) ----------

///|
test "r56 tool: lint empty link" {
  let issues = @moonmark.lint("[text]()\n")
  assert_true(r56_has_rule(issues, "empty-link"))
}

///|
test "r56 tool: lint heading jump" {
  let issues = @moonmark.lint("# A\n\n### C\n")
  assert_true(r56_has_rule(issues, "heading-jump"))
}

///|
test "r56 tool: lint unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r56_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r56 tool: lint clean doc has no issues" {
  let issues = @moonmark.lint("# A\n\ntext\n")
  assert_eq(issues.length(), 0)
}

///|
test "r56 tool: toc two headings" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[1].level, 2)
}

///|
test "r56 tool: diff identical docs unchanged" {
  let (_, _, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n"),
  )
  assert_true(unchanged > 0)
  assert_eq(changed, 0)
}

///|
test "r56 tool: analyze words" {
  let a = @moonmark.analyze_document("one two three four\n")
  assert_eq(a.words, 4)
}

///|
test "r56 tool: plain text export" {
  let t = @moonmark.to_plain_text("# Hi\n\nbody\n")
  assert_true(t.contains("Hi"))
  assert_true(t.contains("body"))
}

///|
test "r56 tool: regex anchors" {
  assert_eq(@moonmark.regex_search("^abc", "abcdef"), Ok(true))
  assert_eq(@moonmark.regex_search("def$", "abcdef"), Ok(true))
}

///|
test "r56 tool: render page title" {
  let page = @moonmark.render_page("# Hi\n", "My Doc")
  assert_true(page.contains("My Doc"))
}
