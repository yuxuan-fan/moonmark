///|
/// Round-93 tests (small round): expand the suite past 7300 by
/// adding boundary / regression tests across every module —
/// Markdown blocks and inline, GFM/extra/math, TOML (1.0 + 1.1),
/// JSON, JSON Schema, JSON<->TOML conversion and tools
/// (lint/TOC/slugify/diff/stream/regex/analyse/export/chat/page).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 92 cases: h1/h2/h6 headings, setext h1, star thematic
/// breaks, blockquote with list, start-0 ordered lists, empty
/// documents, HTML table blocks, angle-destination and
/// case-insensitive link references, setext with inline markup,
/// lazy blockquote continuation, intra-word underscores, nested
/// emphasis, shortcut/image references, entities, escaped
/// brackets, single/paren link titles, two-space hard breaks,
/// table alignment/escaped pipes, nested task lists,
/// strikethrough with emphasis, multi-line footnotes,
/// multi-definition lists, multi-char super/subscripts,
/// single-line display math, escaped dollar math, tagfilter
/// script, bare https autolinks, header-only tables, TOML
/// radix/underscore integers, inf/nan, offset/fractional
/// datetimes, array of tables, nested inline tables, quoted
/// dotted keys, multiline literal strings, unicode escapes,
/// int64 bounds, TOML 1.1 multiline escapes and inline-table
/// comments, JSON escapes/surrogates/nesting/serialisation
/// sorting, schema type/array/object/null/min-max items/
/// properties/pattern/oneOf/not/if-then-else/dependentRequired/
/// contains, conversion round-trips, tool edge cases.
/// Test counts: Markdown blocks 20, inline 17, GFM/extra/math 15,
/// TOML 1.0 18, TOML 1.1 8, JSON 17, Schema 22, conversion 6,
/// tools 19 — 142 new tests in total.
///

///|
fn r93_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r93_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r93_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r93_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r93_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r93_deflist(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_definition_lists(@moonmark.extra_options()),
  )
}

///|
fn r93_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r93_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r93_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r93_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r93_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r93_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r93_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r93_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

///|
fn r93_regex(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r93_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r93_nest(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "["
  }
  for _ in 0..<n {
    s += "]"
  }
  s
}

///|
fn r93_words_text(n : Int32) -> String {
  let mut s = ""
  for _ in 0..<n {
    s += "word "
  }
  s
}

// ---------- Markdown blocks (20) ----------

///|
test "r93 md: h1 heading" {
  assert_eq(r93_md("# foo\n"), "<h1>foo</h1>\n")
}

///|
test "r93 md: h2 heading" {
  assert_eq(r93_md("## foo\n"), "<h2>foo</h2>\n")
}

///|
test "r93 md: h6 heading" {
  assert_eq(r93_md("###### foo\n"), "<h6>foo</h6>\n")
}

///|
test "r93 md: setext h1" {
  assert_eq(r93_md("Foo\n===\n"), "<h1>Foo</h1>\n")
}

///|
test "r93 md: thematic break stars" {
  assert_eq(r93_md("***\n"), "<hr />\n")
}

///|
test "r93 md: thematic break spaced stars" {
  assert_eq(r93_md("* * *\n"), "<hr />\n")
}

///|
test "r93 md: fenced code info with spaces" {
  let out = r93_md("``` foo bar\ncode\n```\n")
  assert_true(r93_contains(out, "<pre><code") && r93_contains(out, "code\n"))
}

///|
test "r93 md: blockquote with list" {
  let out = r93_md("> - a\n> - b\n")
  assert_true(r93_contains(out, "<blockquote>") && r93_contains(out, "<ul>"))
}

///|
test "r93 md: ordered list start 0" {
  assert_true(r93_contains(r93_md("0. a\n1. b\n"), "start=\"0\""))
}

///|
test "r93 md: nested ordered list" {
  let out = r93_md("1. a\n   1. b\n")
  assert_true(r93_contains(out, "<li>a") && r93_contains(out, "<ol>"))
}

///|
test "r93 md: empty document renders empty" {
  assert_eq(r93_md(""), "")
}

///|
test "r93 md: only blank lines render empty" {
  assert_eq(r93_md("\n\n"), "")
}

///|
test "r93 md: HTML table block" {
  assert_true(r93_contains(r93_md("<table>\n<tr>\n</table>\n"), "<table>"))
}

///|
test "r93 md: link reference angle destination" {
  assert_eq(
    r93_md("[foo]: </my url>\n\n[foo]\n"),
    "<p><a href=\"/my%20url\">foo</a></p>\n",
  )
}

///|
test "r93 md: link reference case insensitive" {
  assert_eq(
    r93_md("[FOO]: /url\n\n[foo]\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r93 md: setext h2 with inline emphasis" {
  assert_eq(r93_md("Foo *bar*\n---\n"), "<h2>Foo <em>bar</em></h2>\n")
}

///|
test "r93 md: paragraph trailing spaces trimmed" {
  assert_eq(r93_md("foo   \n"), "<p>foo</p>\n")
}

///|
test "r93 md: empty fenced code block" {
  assert_eq(r93_md("```\n```\n"), "<pre><code></code></pre>\n")
}

///|
test "r93 md: lazy blockquote continuation" {
  assert_eq(
    r93_md("> foo\nbar\n"),
    "<blockquote>\n<p>foo\nbar</p>\n</blockquote>\n",
  )
}

///|
test "r93 md: three item bullet list" {
  assert_eq(
    r93_md("- a\n- b\n- c\n"),
    "<ul>\n<li>a</li>\n<li>b</li>\n<li>c</li>\n</ul>\n",
  )
}

// ---------- Markdown inline (17) ----------

///|
test "r93 inline: intra-word underscore not emphasis" {
  assert_eq(r93_md("foo_bar_baz\n"), "<p>foo_bar_baz</p>\n")
}

///|
test "r93 inline: strong asterisks" {
  assert_eq(r93_md("**foo**\n"), "<p><strong>foo</strong></p>\n")
}

///|
test "r93 inline: nested emphasis and strong" {
  assert_eq(r93_md("*a **b** c*\n"), "<p><em>a <strong>b</strong> c</em></p>\n")
}

///|
test "r93 inline: double backtick code span with backtick" {
  assert_eq(
    r93_md("``foo `bar` baz``\n"),
    "<p><code>foo `bar` baz</code></p>\n",
  )
}

///|
test "r93 inline: shortcut reference" {
  assert_eq(
    r93_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
}

///|
test "r93 inline: image reference" {
  assert_eq(
    r93_md("![alt][ref]\n\n[ref]: /url\n"),
    "<p><img src=\"/url\" alt=\"alt\" /></p>\n",
  )
}

///|
test "r93 inline: copy entity renders char" {
  assert_eq(r93_md("&copy;\n"), "<p>©</p>\n")
}

///|
test "r93 inline: lt entity stays escaped" {
  assert_eq(r93_md("&lt;\n"), "<p>&lt;</p>\n")
}

///|
test "r93 inline: escaped bracket" {
  assert_eq(r93_md("\\[foo]\n"), "<p>[foo]</p>\n")
}

///|
test "r93 inline: escaped underscore" {
  assert_eq(r93_md("foo\\_bar\n"), "<p>foo_bar</p>\n")
}

///|
test "r93 inline: https autolink" {
  assert_eq(
    r93_md("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "r93 inline: single-quote link title" {
  assert_eq(
    r93_md("[a](url 'title')\n"),
    "<p><a href=\"url\" title=\"title\">a</a></p>\n",
  )
}

///|
test "r93 inline: paren link title" {
  assert_eq(
    r93_md("[a](url (title))\n"),
    "<p><a href=\"url\" title=\"title\">a</a></p>\n",
  )
}

///|
test "r93 inline: two-space hard break" {
  assert_eq(r93_md("foo  \nbar\n"), "<p>foo<br />\nbar</p>\n")
}

///|
test "r93 inline: two separate emphasis spans" {
  assert_eq(
    r93_md("*foo* and *bar*\n"),
    "<p><em>foo</em> and <em>bar</em></p>\n",
  )
}

///|
test "r93 inline: code span in sentence" {
  assert_eq(r93_md("a `code` b\n"), "<p>a <code>code</code> b</p>\n")
}

///|
test "r93 inline: image with empty alt" {
  assert_eq(r93_md("![](/url)\n"), "<p><img src=\"/url\" alt=\"\" /></p>\n")
}

// ---------- GFM / extra / math (15) ----------

///|
test "r93 gfm: table right align only" {
  assert_true(
    r93_contains(r93_gfm("| a |\n| ---: |\n| b |\n"), "align=\"right\""),
  )
}

///|
test "r93 gfm: table escaped pipe in cell" {
  assert_true(r93_contains(r93_gfm("| a \\| b |\n| --- |\n| c |\n"), "a | b"))
}

///|
test "r93 gfm: nested task list" {
  let out = r93_gfm("- [ ] a\n  - [x] b\n")
  assert_true(r93_contains(out, "type=\"checkbox\""))
}

///|
test "r93 gfm: strikethrough with emphasis inside" {
  let out = r93_gfm("~~*gone*~~\n")
  assert_true(r93_contains(out, "<del>") && r93_contains(out, "<em>"))
}

///|
test "r93 gfm: footnote definition two lines" {
  let out = r93_gfm("a[^1]\n\n[^1]: first\n  second\n")
  assert_true(r93_contains(out, "first") && r93_contains(out, "second"))
}

///|
test "r93 gfm: definition list two definitions" {
  let out = r93_deflist("Term\n: one\n: two\n")
  assert_true(
    r93_contains(out, "<dl>") &&
    r93_contains(out, "one") &&
    r93_contains(out, "two"),
  )
}

///|
test "r93 gfm: superscript multi char" {
  assert_true(r93_contains(r93_sup("x^2n^\n"), "<sup>2n</sup>"))
}

///|
test "r93 gfm: subscript multi char" {
  assert_true(r93_contains(r93_sub("H~2~O\n"), "<sub>2</sub>"))
}

///|
test "r93 gfm: display math single line" {
  assert_true(r93_contains(r93_math("$$x^2$$\n"), "x^2"))
}

///|
test "r93 gfm: inline math with escaped dollar" {
  let out = r93_math("\\$5 and $x$\n")
  assert_true(r93_contains(out, "$5") && r93_contains(out, "x"))
}

///|
test "r93 gfm: tagfilter script tag" {
  assert_true(
    r93_contains(
      r93_gfm("<script>alert(1)</script>\n"),
      "&lt;script>alert(1)&lt;/script>",
    ),
  )
}

///|
test "r93 gfm: bare https autolink" {
  assert_true(
    r93_contains(
      r93_gfm("see https://example.com/path\n"),
      "https://example.com/path",
    ),
  )
}

///|
test "r93 gfm: www autolink drops trailing period" {
  assert_true(
    r93_contains(
      r93_gfm("see www.example.com.\n"),
      "href=\"http://www.example.com\"",
    ),
  )
}

///|
test "r93 gfm: table header only no body" {
  let out = r93_gfm("| a |\n| --- |\n")
  assert_true(r93_contains(out, "<table>") && r93_contains(out, "<th>a</th>"))
}

///|
test "r93 gfm: strikethrough around two words" {
  assert_true(r93_contains(r93_gfm("~~a ~~b~~ c~~\n"), "<del>"))
}

// ---------- TOML 1.0 (18) ----------

///|
test "r93 toml: hex integer" {
  assert_true(r93_toml_ok("a = 0xFF\n"))
}

///|
test "r93 toml: octal integer" {
  assert_true(r93_toml_ok("a = 0o777\n"))
}

///|
test "r93 toml: binary integer" {
  assert_true(r93_toml_ok("a = 0b1010\n"))
}

///|
test "r93 toml: underscore integer" {
  assert_true(r93_toml_ok("a = 1_000\n"))
}

///|
test "r93 toml: inf" {
  assert_true(r93_toml_ok("a = inf\n"))
}

///|
test "r93 toml: negative inf" {
  assert_true(r93_toml_ok("a = -inf\n"))
}

///|
test "r93 toml: nan" {
  assert_true(r93_toml_ok("a = nan\n"))
}

///|
test "r93 toml: positive nan" {
  assert_true(r93_toml_ok("a = +nan\n"))
}

///|
test "r93 toml: datetime with offset" {
  assert_true(r93_toml_ok("a = 1979-05-27 07:32:00+08:00\n"))
}

///|
test "r93 toml: datetime fractional seconds" {
  assert_true(r93_toml_ok("a = 1979-05-27T07:32:00.999999Z\n"))
}

///|
test "r93 toml: array of tables" {
  assert_true(r93_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r93 toml: nested inline table" {
  assert_true(r93_toml_ok("a = {b = {c = 1}}\n"))
}

///|
test "r93 toml: quoted dotted key" {
  assert_true(r93_toml_ok("a.\"b.c\" = 1\n"))
}

///|
test "r93 toml: multiline literal string" {
  assert_true(r93_toml_ok("a = '''\nhello\n'''\n"))
}

///|
test "r93 toml: unicode escape" {
  assert_true(r93_toml_ok("a = \"\\U0001F600\"\n"))
}

///|
test "r93 toml: int64 max" {
  assert_true(r93_toml_ok("a = 9223372036854775807\n"))
}

///|
test "r93 toml: int64 overflow rejected" {
  assert_true(!r93_toml_ok("a = 9223372036854775808\n"))
}

///|
test "r93 toml: leading zero rejected" {
  assert_true(!r93_toml_ok("a = 01\n"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r93 toml11: escape e in multiline string" {
  assert_true(r93_toml11_ok("a = \"\"\"\\e\"\"\"\n"))
}

///|
test "r93 toml11: hex escape in multiline string" {
  assert_true(r93_toml11_ok("a = \"\"\"\\x41\"\"\"\n"))
}

///|
test "r93 toml11: inline table with comment" {
  assert_true(r93_toml11_ok("a = {x = 1, # comment\n y = 2}\n"))
}

///|
test "r93 toml11: inline table newline plus comment" {
  assert_true(r93_toml11_ok("a = {x = 1,\n# c\n y = 2}\n"))
}

///|
test "r93 toml11: big unicode escape" {
  assert_true(r93_toml11_ok("a = \"\\U0001F600\"\n"))
}

///|
test "r93 toml11: escape e rejected in 1.0 multiline" {
  assert_true(!r93_toml_ok("a = \"\"\"\\e\"\"\"\n"))
}

///|
test "r93 toml11: dotted key in inline table" {
  assert_true(r93_toml11_ok("a = {b.c = 1}\n"))
}

///|
test "r93 toml11: hex escape rejected in 1.0" {
  assert_true(!r93_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (17) ----------

///|
test "r93 json: control escapes parse" {
  assert_true(r93_json_ok("\"\\b\\f\\n\\r\\t\""))
}

///|
test "r93 json: surrogate pair parses" {
  assert_true(r93_json_ok("\"\\uD83D\\uDE00\""))
}

///|
test "r93 json: negative zero serializes to 0" {
  assert_eq(r93_json_ser("-0"), "0")
}

///|
test "r93 json: small exponent parses" {
  assert_true(r93_json_ok("1e-3"))
}

///|
test "r93 json: half serializes" {
  assert_eq(r93_json_ser("0.5"), "0.5")
}

///|
test "r93 json: 100 level nesting parses" {
  assert_true(r93_json_ok(r93_nest(100)))
}

///|
test "r93 json: empty string key round trip" {
  assert_eq(r93_json_ser("{\"\":1}"), "{\"\":1}")
}

///|
test "r93 json: mixed array round trip" {
  assert_eq(r93_json_ser("[1,\"a\",true,null]"), "[1,\"a\",true,null]")
}

///|
test "r93 json: keys serialize sorted" {
  assert_eq(r93_json_ser("{\"b\":1,\"a\":2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r93 json: NaN rejected" {
  assert_true(!r93_json_ok("NaN"))
}

///|
test "r93 json: Infinity rejected" {
  assert_true(!r93_json_ok("Infinity"))
}

///|
test "r93 json: raw newline in string rejected" {
  assert_true(!r93_json_ok("\"a\nb\""))
}

///|
test "r93 json: leading plus rejected" {
  assert_true(!r93_json_ok("+1"))
}

///|
test "r93 json: leading dot rejected" {
  assert_true(!r93_json_ok(".5"))
}

///|
test "r93 json: trailing dot rejected" {
  assert_true(!r93_json_ok("1."))
}

///|
test "r93 json: missing comma rejected" {
  assert_true(!r93_json_ok("[1 2]"))
}

///|
test "r93 json: stray comma in object rejected" {
  assert_true(!r93_json_ok("{,}"))
}

// ---------- JSON Schema (15) ----------

///|
test "r93 schema: type integer accepts 5" {
  assert_true(r93_schema_ok("5", "{\"type\":\"integer\"}"))
}

///|
test "r93 schema: type integer rejects 1.5" {
  assert_true(!r93_schema_ok("1.5", "{\"type\":\"integer\"}"))
}

///|
test "r93 schema: type array accepts empty array" {
  assert_true(r93_schema_ok("[]", "{\"type\":\"array\"}"))
}

///|
test "r93 schema: type object accepts empty object" {
  assert_true(r93_schema_ok("{}", "{\"type\":\"object\"}"))
}

///|
test "r93 schema: type null accepts null" {
  assert_true(r93_schema_ok("null", "{\"type\":\"null\"}"))
}

///|
test "r93 schema: minItems boundary passes" {
  assert_true(r93_schema_ok("[1,2]", "{\"minItems\":2}"))
}

///|
test "r93 schema: minItems below fails" {
  assert_true(!r93_schema_ok("[1]", "{\"minItems\":2}"))
}

///|
test "r93 schema: maxItems boundary passes" {
  assert_true(r93_schema_ok("[1,2]", "{\"maxItems\":2}"))
}

///|
test "r93 schema: maxItems above fails" {
  assert_true(!r93_schema_ok("[1,2,3]", "{\"maxItems\":2}"))
}

///|
test "r93 schema: minProperties boundary passes" {
  assert_true(r93_schema_ok("{\"a\":1}", "{\"minProperties\":1}"))
}

///|
test "r93 schema: maxProperties above fails" {
  assert_true(!r93_schema_ok("{\"a\":1,\"b\":2}", "{\"maxProperties\":1}"))
}

///|
test "r93 schema: pattern accepts match" {
  assert_true(r93_schema_ok("\"aaa\"", "{\"pattern\":\"^a+$\"}"))
}

///|
test "r93 schema: pattern rejects mismatch" {
  assert_true(!r93_schema_ok("\"bbb\"", "{\"pattern\":\"^a+$\"}"))
}

///|
test "r93 schema: additionalProperties false rejects extra" {
  assert_true(
    !r93_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"properties\":{\"a\":{}},\"additionalProperties\":false}",
    ),
  )
}

///|
test "r93 schema: oneOf exactly one passes" {
  assert_true(
    r93_schema_ok("5", "{\"oneOf\":[{\"minimum\":10},{\"maximum\":9}]}"),
  )
}

///|
test "r93 schema: oneOf two matches fails" {
  assert_true(
    !r93_schema_ok("5", "{\"oneOf\":[{\"minimum\":1},{\"maximum\":9}]}"),
  )
}

///|
test "r93 schema: not rejects matching value" {
  assert_true(!r93_schema_ok("5", "{\"not\":{\"minimum\":1}}"))
}

///|
test "r93 schema: if-then-else then branch" {
  assert_true(
    r93_schema_ok(
      "5", "{\"if\":{\"minimum\":0},\"then\":{\"maximum\":10},\"else\":{\"minimum\":-10}}",
    ),
  )
}

///|
test "r93 schema: if-then-else then branch fails" {
  assert_true(
    !r93_schema_ok(
      "20", "{\"if\":{\"minimum\":0},\"then\":{\"maximum\":10},\"else\":{\"minimum\":-10}}",
    ),
  )
}

///|
test "r93 schema: dependentRequired triggers" {
  assert_true(
    !r93_schema_ok("{\"a\":1}", "{\"dependentRequired\":{\"a\":[\"b\"]}}"),
  )
}

///|
test "r93 schema: contains finds item" {
  assert_true(r93_schema_ok("[1,5,2]", "{\"contains\":{\"const\":5}}"))
}

///|
test "r93 schema: contains misses item" {
  assert_true(!r93_schema_ok("[1,2]", "{\"contains\":{\"const\":5}}"))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r93 convert: json nested object to toml" {
  assert_true(r93_contains(r93_j2t("{\"a\":{\"b\":1}}"), "b = 1"))
}

///|
test "r93 convert: toml array of tables to json" {
  let out = r93_t2j("[[a]]\nb = 1\n")
  assert_true(r93_contains(out, "\"a\"") && r93_contains(out, "1"))
}

///|
test "r93 convert: json string to toml" {
  assert_eq(r93_j2t("{\"a\":\"hi\"}"), "a = \"hi\"\n")
}

///|
test "r93 convert: json bool array to toml" {
  assert_eq(r93_j2t("{\"a\":[true,false]}"), "a = [true, false]\n")
}

///|
test "r93 convert: toml float to json" {
  assert_true(r93_contains(r93_t2j("a = 1.5\n"), "1.5"))
}

///|
test "r93 convert: toml escaped string to json" {
  assert_true(r93_contains(r93_t2j("a = \"hi\\nthere\"\n"), "there"))
}

// ---------- Tools (19) ----------

///|
test "r93 tool: lint undefined collapsed reference" {
  assert_true(r93_has_rule(@moonmark.lint("[foo][]\n"), "undefined-ref"))
}

///|
test "r93 tool: lint correct table has no table-columns" {
  assert_true(
    !r93_has_rule(
      @moonmark.lint("| a | b |\n| --- | --- |\n| c | d |\n"),
      "table-columns",
    ),
  )
}

///|
test "r93 tool: slugify drops punctuation" {
  assert_true(r93_contains(@moonmark.slugify("Hello, World!"), "hello-world"))
}

///|
test "r93 tool: toc duplicate headings both listed" {
  assert_eq(@moonmark.table_of_contents("# A\n\n# A\n").length(), 2)
}

///|
test "r93 tool: diff removed paragraph counted" {
  let (added, removed, _, _) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n\n# b\n", "# a\n"),
  )
  assert_true(removed > 0 && added == 0)
}

///|
test "r93 tool: diff changed paragraph counted" {
  let (_, _, _, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# a\n", "# b\n"),
  )
  assert_true(changed > 0)
}

///|
test "r93 tool: analyse 400 words reads 2 minutes" {
  let a = @moonmark.analyze_document(r93_words_text(400))
  assert_true(a.words == 400 && a.reading_minutes == 2)
}

///|
test "r93 tool: analyse headings counted" {
  let a = @moonmark.analyze_document("# A\n\n## B\n")
  assert_eq(a.headings, 2)
}

///|
test "r93 tool: analyse chars counted" {
  let a = @moonmark.analyze_document("abc\n")
  assert_eq(a.chars, 3)
}

///|
test "r93 tool: plain text export keeps text" {
  let out = @moonmark.to_plain_text("# Hi\n\ntext\n")
  assert_true(r93_contains(out, "Hi") && r93_contains(out, "text"))
}

///|
test "r93 tool: latex export keeps heading text" {
  assert_true(r93_contains(@moonmark.to_latex("# Hi\n"), "Hi"))
}

///|
test "r93 tool: render page has title" {
  let out = @moonmark.render_page("# Hi\n", "My Title")
  assert_true(r93_contains(out, "My Title") && r93_contains(out, "<title>"))
}

///|
test "r93 tool: chat render keeps bold text" {
  assert_true(r93_contains(@moonmark.render_chat("hello **world**\n"), "world"))
}

///|
test "r93 tool: gfm stream renders table" {
  let s = @moonmark.stream_new_gfm()
  let part = @moonmark.stream_feed(s, "| a |\n| --- |\n| b |\n")
  let tail = @moonmark.stream_finish(s)
  assert_true(r93_contains(part + tail, "<table>"))
}

///|
test "r93 tool: regex alternation matches" {
  assert_true(r93_regex("cat|dog", "I have a dog"))
}

///|
test "r93 tool: regex anchor at start matches" {
  assert_true(r93_regex("^abc", "abcdef"))
}

///|
test "r93 tool: regex anchor at start misses" {
  assert_true(!r93_regex("^abc", "xabc"))
}

///|
test "r93 tool: highlight knows moonbit" {
  assert_true(
    match @moonmark.highlight_language("moonbit") {
      Some(_) => true
      None => false
    },
  )
}

///|
test "r93 tool: lint clean table doc has no issues" {
  assert_eq(@moonmark.lint("| a |\n| --- |\n| b |\n").length(), 0)
}
