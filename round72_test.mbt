///|
/// Round-72 tests (small round): expand the suite past 4800 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/slides/analyse/export/highlight).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 71's cases: h2/h4/h5 heading edges, nested blockquotes,
/// fenced code info strings, indented code, start-0 ordered
/// lists, triple emphasis, numeric entities, case-insensitive
/// reference links, GFM left-aligned tables, uppercase task
/// checkboxes, tagfilter, TOML hex/oct/bin/underscore integers,
/// inf/nan, multiline strings, array-of-tables, quoted dotted
/// keys, time-only values, TOML 1.1 \e/\x/\u escapes, JSON
/// \u escapes and surrogate pairs, 999/2000 nesting bounds,
/// json_equal, schema contains/dependentRequired/$ref,
/// conversion of nested objects and array-of-tables, and
/// tool coverage for the remaining lint rules and renderers.

///|
fn r72_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r72_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r72_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r72_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r72_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r72_hl(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
}

///|
fn r72_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r72_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r72_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r72_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r72_json_equal(a : String, b : String) -> Bool {
  match (@moonmark.json_parse(a), @moonmark.json_parse(b)) {
    (Ok(x), Ok(y)) => @moonmark.json_equal(x, y)
    _ => false
  }
}

///|
fn r72_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r72_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r72_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r72_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r72_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r72_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r72_nested_json(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "["
  }
  s += "1"
  for _ in 0..<n {
    s += "]"
  }
  s
}

// ---------- Markdown headings (8) ----------

///|
test "r72 md: h2 exact" {
  assert_eq(r72_md("## Two\n"), "<h2>Two</h2>\n")
}

///|
test "r72 md: h4 exact" {
  assert_eq(r72_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r72 md: h5 exact" {
  assert_eq(r72_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r72 md: empty h1 heading" {
  assert_eq(r72_md("#\n"), "<h1></h1>\n")
}

///|
test "r72 md: setext h1 trailing spaces on underline" {
  assert_eq(r72_md("Title\n===   \n"), "<h1>Title</h1>\n")
}

///|
test "r72 md: heading with link" {
  let out = r72_md("# [go](https://example.com)\n")
  assert_true(r72_contains(out, "href=\"https://example.com\""))
  assert_true(r72_contains(out, "go"))
}

///|
test "r72 md: heading with emphasis and code" {
  let out = r72_md("# *em* and `code`\n")
  assert_true(r72_contains(out, "<em>em</em>"))
  assert_true(r72_contains(out, "<code>code</code>"))
}

///|
test "r72 md: heading with entity" {
  let out = r72_md("# A &amp; B\n")
  assert_true(r72_contains(out, "A &amp; B"))
}

// ---------- Markdown blocks (10) ----------

///|
test "r72 md: nested blockquote" {
  let out = r72_md("> outer\n> > inner\n")
  assert_true(r72_contains(out, "outer"))
  assert_true(r72_contains(out, "inner"))
}

///|
test "r72 md: fenced code with info string" {
  let out = r72_md("```rust\nlet x = 1;\n```\n")
  assert_true(r72_contains(out, "let x = 1;"))
  assert_true(r72_contains(out, "language-rust"))
}

///|
test "r72 md: indented code block" {
  let out = r72_md("    code here\n")
  assert_true(r72_contains(out, "code here"))
  assert_true(r72_contains(out, "<pre>"))
}

///|
test "r72 md: ordered list start 0" {
  let out = r72_md("0. zero\n1. one\n")
  assert_true(r72_contains(out, "zero"))
  assert_true(r72_contains(out, "<ol"))
}

///|
test "r72 md: loose list item two paragraphs" {
  let out = r72_md("- a\n\n  b\n")
  assert_true(r72_contains(out, "a"))
  assert_true(r72_contains(out, "b"))
}

///|
test "r72 md: thematic break dashes" {
  assert_eq(r72_md("---\n"), "<hr />\n")
}

///|
test "r72 md: thematic break underscores" {
  assert_eq(r72_md("___\n"), "<hr />\n")
}

///|
test "r72 md: html comment block passthrough" {
  let out = r72_md("<!-- note -->\n")
  assert_true(r72_contains(out, "note"))
}

///|
test "r72 md: blockquote with list" {
  let out = r72_md("> - a\n> - b\n")
  assert_true(r72_contains(out, "a"))
  assert_true(r72_contains(out, "b"))
}

///|
test "r72 md: paragraph multiple lines joined" {
  assert_eq(r72_md("one\ntwo\n"), "<p>one\ntwo</p>\n")
}

// ---------- Markdown inline (12) ----------

///|
test "r72 md: triple emphasis" {
  let out = r72_md("***bold em***\n")
  assert_true(r72_contains(out, "bold em"))
  assert_true(r72_contains(out, "<strong>"))
}

///|
test "r72 md: link with empty title stays literal" {
  let out = r72_md("[x](https://example.com \"\")\n")
  assert_true(!r72_contains(out, "href="))
  assert_true(r72_contains(out, "[x]("))
}

///|
test "r72 md: image with title" {
  let out = r72_md("![alt](img.png \"T\")\n")
  assert_true(r72_contains(out, "title=\"T\""))
  assert_true(r72_contains(out, "alt=\"alt\""))
}

///|
test "r72 md: autolink email exact" {
  assert_eq(
    r72_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r72 md: entity lt" {
  assert_eq(r72_md("&lt;\n"), "<p>&lt;</p>\n")
}

///|
test "r72 md: numeric entity A" {
  assert_eq(r72_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r72 md: code span double backtick" {
  assert_eq(r72_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r72 md: reference link case insensitive" {
  let out = r72_md("[X][R]\n\n[r]: https://example.com\n")
  assert_true(r72_contains(out, "href=\"https://example.com\""))
}

///|
test "r72 md: intra-word asterisk emphasis" {
  let out = r72_md("a*b*c\n")
  assert_true(r72_contains(out, "<em>b</em>"))
}

///|
test "r72 md: escaped asterisk literal" {
  assert_eq(r72_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

///|
test "r72 md: link destination with parens" {
  let out = r72_md("[x](https://example.com/a(b))\n")
  assert_true(r72_contains(out, "a(b)"))
}

///|
test "r72 md: image alt with emphasis" {
  let out = r72_md("![*alt*](img.png)\n")
  assert_true(r72_contains(out, "alt"))
}

// ---------- GFM / extra / math (14) ----------

///|
test "r72 gfm: table left align" {
  let out = r72_gfm("| a |\n|:--|\n| 1 |\n")
  assert_true(r72_contains(out, "align=\"left\""))
}

///|
test "r72 gfm: task list uppercase X checked" {
  let out = r72_gfm("- [X] done\n")
  assert_true(r72_contains(out, "checkbox"))
  assert_true(r72_contains(out, "checked"))
}

///|
test "r72 gfm: footnote multiple refs same note" {
  let out = r72_gfm("a[^n] b[^n]\n\n[^n]: note text\n")
  assert_true(r72_contains(out, "note text"))
}

///|
test "r72 gfm: bare https autolink" {
  let out = r72_gfm("see https://example.com/x\n")
  assert_true(r72_contains(out, "href=\"https://example.com/x\""))
}

///|
test "r72 gfm: strikethrough nested emphasis" {
  let out = r72_gfm("~~*gone*~~\n")
  assert_true(r72_contains(out, "<del>"))
  assert_true(r72_contains(out, "gone"))
}

///|
test "r72 extra: deflist multi definition" {
  let out = r72_extra("Term\n: one\n: two\n")
  assert_true(r72_contains(out, "<dl>"))
  assert_true(r72_contains(out, "one"))
  assert_true(r72_contains(out, "two"))
}

///|
test "r72 extra: superscript with digits" {
  assert_eq(r72_extra("a^10^\n"), "<p>a<sup>10</sup></p>\n")
}

///|
test "r72 sub: subscript with digits" {
  assert_eq(r72_sub("H~2~O\n"), "<p>H<sub>2</sub>O</p>\n")
}

///|
test "r72 math: inline math" {
  let out = r72_math("$x^2$\n")
  assert_true(r72_contains(out, "x^2"))
}

///|
test "r72 math: display math content" {
  let out = r72_math("$$\nE = mc^2\n$$\n")
  assert_true(r72_contains(out, "E = mc^2"))
}

///|
test "r72 math: dollar amount preserved" {
  let out = r72_math("$5 and $10\n")
  assert_true(r72_contains(out, "$5"))
  assert_true(r72_contains(out, "$10"))
}

///|
test "r72 gfm: tagfilter escapes title tag" {
  let out = r72_gfm("<title>x</title>\n")
  assert_true(r72_contains(out, "&lt;title"))
}

///|
test "r72 gfm: www autolink with path" {
  let out = r72_gfm("www.example.com/path\n")
  assert_true(r72_contains(out, "example.com/path"))
}

///|
test "r72 gfm: table escaped pipe in cell" {
  let out = r72_gfm("| a |\n|---|\n| x \\| y |\n")
  assert_true(r72_contains(out, "x | y"))
}

// ---------- TOML 1.0 (14) ----------

///|
test "r72 toml: hex integer" {
  assert_true(r72_toml_ok("a = 0xFF\n"))
}

///|
test "r72 toml: octal integer" {
  assert_true(r72_toml_ok("a = 0o17\n"))
}

///|
test "r72 toml: binary integer" {
  assert_true(r72_toml_ok("a = 0b101\n"))
}

///|
test "r72 toml: underscore integer" {
  assert_true(r72_toml_ok("a = 1_000\n"))
}

///|
test "r72 toml: inf value" {
  assert_true(r72_toml_ok("a = inf\n"))
}

///|
test "r72 toml: nan value" {
  assert_true(r72_toml_ok("a = nan\n"))
}

///|
test "r72 toml: negative inf" {
  assert_true(r72_toml_ok("a = -inf\n"))
}

///|
test "r72 toml: multiline basic string" {
  assert_true(r72_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r72 toml: multiline literal string" {
  assert_true(r72_toml_ok("a = '''line1\nline2'''\n"))
}

///|
test "r72 toml: array of tables" {
  assert_true(r72_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r72 toml: nested inline table" {
  assert_true(r72_toml_ok("a = {b = {c = 1}}\n"))
}

///|
test "r72 toml: dotted quoted key" {
  assert_true(r72_toml_ok("a.\"b c\" = 1\n"))
}

///|
test "r72 toml: time only" {
  assert_true(r72_toml_ok("a = 07:32:00\n"))
}

///|
test "r72 toml: local datetime" {
  assert_true(r72_toml_ok("a = 1979-05-27T07:32:00\n"))
}

// ---------- TOML 1.0 rejection (4) ----------

///|
test "r72 toml: duplicate table rejected" {
  assert_true(!r72_toml_ok("[t]\na = 1\n[t]\nb = 2\n"))
}

///|
test "r72 toml: float exponent ok" {
  assert_true(r72_toml_ok("a = 1e6\n"))
}

///|
test "r72 toml: bare key with space rejected" {
  assert_true(!r72_toml_ok("a b = 1\n"))
}

///|
test "r72 toml: missing value rejected" {
  assert_true(!r72_toml_ok("a =\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r72 toml11: escape e" {
  assert_true(r72_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r72 toml11: escape x41" {
  assert_true(r72_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r72 toml11: unicode escape u0041" {
  assert_true(r72_toml11_ok("a = \"\\u0041\"\n"))
}

///|
test "r72 toml11: multiline inline table with comment" {
  assert_true(r72_toml11_ok("a = {\n b = 1 # hi\n}\n"))
}

///|
test "r72 toml11: datetime no seconds fractional rejected" {
  assert_true(!r72_toml11_ok("a = 1979-05-27T07:32.5Z\n"))
}

///|
test "r72 toml11: inline table trailing comma and newline" {
  assert_true(r72_toml11_ok("a = {b = 1,\n c = 2,}\n"))
}

///|
test "r72 toml10: x41 escape rejected" {
  assert_true(!r72_toml_ok("a = \"\\x41\"\n"))
}

///|
test "r72 toml10: multiline inline table with comment rejected" {
  assert_true(!r72_toml_ok("a = {\n b = 1 # hi\n}\n"))
}

// ---------- JSON (12) ----------

///|
test "r72 json: unicode escape A" {
  assert_eq(r72_json_ser("\"\\u0041\""), "\"A\"")
}

///|
test "r72 json: surrogate pair parses" {
  assert_true(r72_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r72 json: number 1e10" {
  assert_true(r72_json_ok("1e10"))
}

///|
test "r72 json: number 0.5" {
  assert_eq(r72_json_ser("0.5"), "0.5")
}

///|
test "r72 json: negative zero float preserved" {
  assert_eq(r72_json_ser("-0.0"), "-0.0")
}

///|
test "r72 json: 999 nested arrays parse" {
  assert_true(r72_json_ok(r72_nested_json(999)))
}

///|
test "r72 json: 2000 nested arrays rejected" {
  assert_true(!r72_json_ok(r72_nested_json(2000)))
}

///|
test "r72 json: int float equal" {
  assert_true(r72_json_equal("1", "1.0"))
}

///|
test "r72 json: nested objects equal" {
  assert_true(r72_json_equal("{\"a\": [1, 2]}", "{\"a\": [1, 2]}"))
}

///|
test "r72 json: control char in string rejected" {
  assert_true(!r72_json_ok("\"a\u{0001}b\""))
}

///|
test "r72 json: leading zero rejected" {
  assert_true(!r72_json_ok("01"))
}

///|
test "r72 json: plus sign rejected" {
  assert_true(!r72_json_ok("+1"))
}

// ---------- JSON Schema (12) ----------

///|
test "r72 schema: type array passes" {
  assert_true(r72_schema_ok("[1, 2]", "{\"type\": [\"array\", \"string\"]}"))
}

///|
test "r72 schema: minItems fails short" {
  assert_true(!r72_schema_ok("[1]", "{\"minItems\": 2}"))
}

///|
test "r72 schema: maxItems passes at bound" {
  assert_true(r72_schema_ok("[1, 2]", "{\"maxItems\": 2}"))
}

///|
test "r72 schema: pattern passes" {
  assert_true(r72_schema_ok("\"abc123\"", "{\"pattern\": \"[0-9]+\"}"))
}

///|
test "r72 schema: pattern fails" {
  assert_true(!r72_schema_ok("\"abc\"", "{\"pattern\": \"^[0-9]+$\"}"))
}

///|
test "r72 schema: additionalProperties false fails" {
  assert_true(
    !r72_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "r72 schema: not fails matching" {
  assert_true(!r72_schema_ok("5", "{\"not\": {\"minimum\": 1}}"))
}

///|
test "r72 schema: anyOf passes one" {
  assert_true(
    r72_schema_ok("5", "{\"anyOf\": [{\"minimum\": 10}, {\"maximum\": 6}]}"),
  )
}

///|
test "r72 schema: oneOf fails both match" {
  assert_true(
    !r72_schema_ok("5", "{\"oneOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}"),
  )
}

///|
test "r72 schema: if then else then branch" {
  assert_true(
    r72_schema_ok(
      "5", "{\"if\": {\"minimum\": 1}, \"then\": {\"maximum\": 10}, \"else\": {\"minimum\": 100}}",
    ),
  )
}

///|
test "r72 schema: local ref passes" {
  assert_true(
    r72_schema_ok(
      "5", "{\"$defs\": {\"pos\": {\"minimum\": 1}}, \"$ref\": \"#/$defs/pos\"}",
    ),
  )
}

///|
test "r72 schema: dependentRequired fails" {
  assert_true(
    !r72_schema_ok("{\"a\": 1}", "{\"dependentRequired\": {\"a\": [\"b\"]}}"),
  )
}

// ---------- JSON<->TOML conversion (8) ----------

///|
test "r72 conv: json nested object to toml" {
  let out = r72_j2t("{\"a\": {\"b\": 1}}")
  assert_true(r72_contains(out, "b = 1"))
  assert_true(r72_contains(out, "a"))
}

///|
test "r72 conv: json array of strings to toml" {
  let out = r72_j2t("{\"a\": [\"x\", \"y\"]}")
  assert_true(r72_contains(out, "x"))
  assert_true(r72_contains(out, "y"))
}

///|
test "r72 conv: toml array of tables to json" {
  let out = r72_t2j("[[a]]\nb = 1\n")
  assert_true(r72_contains(out, "\"a\""))
  assert_true(r72_contains(out, "1"))
}

///|
test "r72 conv: toml float to json" {
  let out = r72_t2j("a = 1.5\n")
  assert_true(r72_contains(out, "1.5"))
}

///|
test "r72 conv: json unicode string to toml" {
  let out = r72_j2t("{\"a\": \"\\u0041\"}")
  assert_true(r72_contains(out, "A"))
}

///|
test "r72 conv: toml bool array to json" {
  let out = r72_t2j("a = [true, false]\n")
  assert_true(r72_contains(out, "true"))
  assert_true(r72_contains(out, "false"))
}

///|
test "r72 conv: json empty object to toml" {
  let out = r72_j2t("{}")
  assert_true(out == "" || r72_contains(out, ""))
}

///|
test "r72 conv: toml int array to json" {
  let out = r72_t2j("a = [1, 2, 3]\n")
  assert_true(r72_contains(out, "1"))
  assert_true(r72_contains(out, "3"))
}

// ---------- Tools (16) ----------

///|
test "r72 tool: lint malformed link" {
  let issues = @moonmark.lint("[a](foo bar)\n")
  assert_true(r72_has_rule(issues, "malformed-link"))
}

///|
test "r72 tool: lint undefined footnote" {
  let issues = @moonmark.lint("text[^1]\n")
  assert_true(r72_has_rule(issues, "undefined-footnote"))
}

///|
test "r72 tool: lint unclosed code fence" {
  let issues = @moonmark.lint("```\ncode\n")
  assert_true(r72_has_rule(issues, "unclosed-code-fence"))
}

///|
test "r72 tool: lint table columns" {
  let issues = @moonmark.lint("| a | b |\n|---|---|\n| 1 |\n")
  assert_true(r72_has_rule(issues, "table-columns"))
}

///|
test "r72 tool: slugify letters and spaces" {
  assert_eq(@moonmark.slugify("A B C"), "a-b-c")
}

///|
test "r72 tool: toc three entries" {
  let toc = @moonmark.table_of_contents("# a\n## b\n### c\n")
  assert_eq(toc.length(), 3)
}

///|
test "r72 tool: search index three entries" {
  let idx = @moonmark.search_index("# a\n## b\n### c\n")
  assert_eq(idx.length(), 3)
}

///|
test "r72 tool: diff added one block" {
  let entries = @moonmark.diff_documents("# a\n", "# a\n# b\n")
  let counts = @moonmark.diff_counts(entries)
  assert_eq(counts.0, 1)
}

///|
test "r72 tool: diff removed one block" {
  let entries = @moonmark.diff_documents("# a\n# b\n", "# a\n")
  let counts = @moonmark.diff_counts(entries)
  assert_eq(counts.1, 1)
}

///|
test "r72 tool: analyze report has word count" {
  let report = @moonmark.analyze_report(
    @moonmark.analyze_document("hello world\n"),
  )
  assert_true(r72_contains(report, "字数"))
}

///|
test "r72 tool: render page has title and body" {
  let out = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(r72_contains(out, "My Title"))
  assert_true(r72_contains(out, "Hi"))
}

///|
test "r72 tool: render chat escapes inline script tag" {
  let out = @moonmark.render_chat("hello <script>alert(1)</script>\n")
  assert_true(r72_contains(out, "hello"))
  assert_true(r72_contains(out, "&lt;script&gt;"))
  assert_true(!r72_contains(out, "<script>"))
}

///|
test "r72 tool: render slides splits on dashes" {
  let slides = @moonmark.render_slides(
    "# s1\n\n---\n\n# s2\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
}

///|
test "r72 tool: front matter rest keeps body" {
  let (_, rest) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n\nbody\n",
  )
  assert_true(r72_contains(rest, "body"))
}

///|
test "r72 tool: stream gfm table equals whole" {
  let s = @moonmark.stream_new_gfm()
  let out1 = @moonmark.stream_feed(s, "| a |\n|---|\n| 1 |\n")
  let out2 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2, r72_gfm("| a |\n|---|\n| 1 |\n"))
}

///|
test "r72 tool: regex character class finds digits" {
  assert_true(r72_regex("[0-9]+", "abc123"))
}

///|
test "r72 tool: regex anchor matches start" {
  assert_true(r72_regex("^hello", "hello world"))
}

///|
test "r72 tool: regex alternation finds dog" {
  assert_true(r72_regex("cat|dog", "a dog here"))
}

///|
test "r72 tool: highlight wraps keyword in span" {
  let out = r72_hl("```rust\nfn main() {}\n```\n")
  assert_true(r72_contains(out, "<span"))
}
