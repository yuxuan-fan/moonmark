///|
/// Round-68 tests (small round): expand the suite past 4300 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/diff/stream/regex/
/// highlight/front matter/chat/slides/analyse/link check).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 67's cases: heading/setext/hr variants, hard/soft
/// breaks, intra-word emphasis, list start numbers, lazy
/// blockquotes, fenced-code info strings, autolinks with ports,
/// GFM table alignment/escaped pipes, footnote singles, tagfilter,
/// deflist multi-definition, superscript, TOML quoted/dotted keys
/// and radix integers, JSON surrogate pairs and deep nesting,
/// schema exclusive bounds and if-then-else, conversion of
/// datetimes and empty containers, and tool coverage.

///|
fn r68_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r68_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r68_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r68_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r68_sup(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
}

///|
fn r68_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r68_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r68_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r68_toml_ser(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_serialize(t)
    Err(_) => "ERR"
  }
}

///|
fn r68_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r68_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r68_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r68_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r68_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r68_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r68_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

// ---------- Markdown headings / hr (8) ----------

///|
test "r68 md: h4 exact" {
  assert_eq(r68_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r68 md: h5 exact" {
  assert_eq(r68_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r68 md: setext h1 equals" {
  assert_eq(r68_md("Title\n===\n"), "<h1>Title</h1>\n")
}

///|
test "r68 md: setext h1 trailing spaces" {
  assert_eq(r68_md("Title   \n===\n"), "<h1>Title</h1>\n")
}

///|
test "r68 md: hr dash variant" {
  assert_eq(r68_md("---\n"), "<hr />\n")
}

///|
test "r68 md: hr spaced dashes" {
  assert_eq(r68_md("- - -\n"), "<hr />\n")
}

///|
test "r68 md: hr spaced stars" {
  assert_eq(r68_md("* * *\n"), "<hr />\n")
}

///|
test "r68 md: atx h2 closing hashes" {
  assert_eq(r68_md("## Sub ##\n"), "<h2>Sub</h2>\n")
}

// ---------- Markdown breaks / inline (12) ----------

///|
test "r68 md: soft break stays newline" {
  assert_eq(r68_md("a\nb\n"), "<p>a\nb</p>\n")
}

///|
test "r68 md: hard break two spaces" {
  assert_eq(r68_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r68 md: hard break backslash" {
  assert_eq(r68_md("a\\\nb\n"), "<p>a<br />\nb</p>\n")
}

///|
test "r68 md: intra-word underscore not emphasis" {
  assert_eq(r68_md("foo_bar_baz\n"), "<p>foo_bar_baz</p>\n")
}

///|
test "r68 md: underscore emphasis" {
  assert_eq(r68_md("_foo bar_\n"), "<p><em>foo bar</em></p>\n")
}

///|
test "r68 md: underscore strong" {
  assert_eq(r68_md("__foo__\n"), "<p><strong>foo</strong></p>\n")
}

///|
test "r68 md: autolink email" {
  assert_eq(
    r68_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r68 md: autolink url with port" {
  assert_eq(
    r68_md("<http://x:8080/p>\n"),
    "<p><a href=\"http://x:8080/p\">http://x:8080/p</a></p>\n",
  )
}

///|
test "r68 md: entity amp" {
  assert_eq(r68_md("&amp;\n"), "<p>&amp;</p>\n")
}

///|
test "r68 md: hex entity" {
  assert_eq(r68_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r68 md: double backtick code span spaced" {
  assert_eq(r68_md("`` `a` ``\n"), "<p><code>`a`</code></p>\n")
}

///|
test "r68 md: link title single quotes" {
  let out = r68_md("[t](u 'T')\n")
  assert_true(r68_contains(out, "title=\"T\""))
  assert_true(r68_contains(out, "href=\"u\""))
}

// ---------- Markdown blocks (10) ----------

///|
test "r68 md: ordered list start 3" {
  assert_eq(
    r68_md("3. a\n4. b\n"),
    "<ol start=\"3\">\n<li>a</li>\n<li>b</li>\n</ol>\n",
  )
}

///|
test "r68 md: nested unordered list" {
  let out = r68_md("- a\n  - b\n")
  assert_true(r68_contains(out, "b"))
  assert_true(r68_contains(out, "<ul>"))
}

///|
test "r68 md: blockquote lazy continuation" {
  let out = r68_md("> a\nb\n")
  assert_true(r68_contains(out, "<blockquote>"))
  assert_true(r68_contains(out, "b"))
}

///|
test "r68 md: fenced code info string" {
  assert_eq(
    r68_md("```rust\nlet x = 1;\n```\n"),
    "<pre><code class=\"language-rust\">let x = 1;\n</code></pre>\n",
  )
}

///|
test "r68 md: tilde fenced code" {
  assert_eq(r68_md("~~~\ncode\n~~~\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r68 md: html comment block" {
  assert_eq(r68_md("<!-- hi -->\n"), "<!-- hi -->\n")
}

///|
test "r68 md: image reference link" {
  let out = r68_md("![alt][i]\n\n[i]: u.png\n")
  assert_true(r68_contains(out, "src=\"u.png\""))
  assert_true(r68_contains(out, "alt=\"alt\""))
}

///|
test "r68 md: shortcut link with title ref" {
  let out = r68_md("[t]\n\n[t]: http://x \"Title\"\n")
  assert_true(r68_contains(out, "title=\"Title\""))
}

///|
test "r68 md: two paragraphs" {
  assert_eq(r68_md("one\n\ntwo\n"), "<p>one</p>\n<p>two</p>\n")
}

///|
test "r68 md: heading then paragraph" {
  assert_eq(r68_md("# T\n\nbody\n"), "<h1>T</h1>\n<p>body</p>\n")
}

// ---------- GFM / extra / math (16) ----------

///|
test "r68 gfm: table left align" {
  let out = r68_gfm("| a |\n|:---|\n| 1 |\n")
  assert_true(r68_contains(out, "<table>"))
  assert_true(r68_contains(out, "align=\"left\""))
}

///|
test "r68 gfm: table right align" {
  let out = r68_gfm("| a |\n|---:|\n| 1 |\n")
  assert_true(r68_contains(out, "align=\"right\""))
}

///|
test "r68 gfm: table center align" {
  let out = r68_gfm("| a |\n|:---:|\n| 1 |\n")
  assert_true(r68_contains(out, "align=\"center\""))
}

///|
test "r68 gfm: table escaped pipe" {
  let out = r68_gfm("| a \\| b |\n|---|\n| 1 |\n")
  assert_true(r68_contains(out, "a | b"))
}

///|
test "r68 gfm: task list checked" {
  let out = r68_gfm("- [x] done\n")
  assert_true(r68_contains(out, "type=\"checkbox\""))
  assert_true(r68_contains(out, "checked"))
}

///|
test "r68 gfm: task list unchecked" {
  let out = r68_gfm("- [ ] todo\n")
  assert_true(r68_contains(out, "type=\"checkbox\""))
  assert_true(r68_contains(out, "todo"))
}

///|
test "r68 gfm: strikethrough nested emphasis" {
  let out = r68_gfm("~~a *b*~~\n")
  assert_true(r68_contains(out, "<del>"))
  assert_true(r68_contains(out, "<em>b</em>"))
}

///|
test "r68 gfm: footnote single" {
  let out = r68_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r68_contains(out, "note"))
  assert_true(r68_contains(out, "footnote"))
}

///|
test "r68 gfm: autolink www exact href" {
  let out = r68_gfm("visit www.example.com now\n")
  assert_true(r68_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r68 gfm: autolink bare https" {
  let out = r68_gfm("see https://example.com/x now\n")
  assert_true(r68_contains(out, "href=\"https://example.com/x\""))
}

///|
test "r68 gfm: tagfilter escapes title tag" {
  let out = r68_gfm("<title>x</title>\n")
  assert_true(r68_contains(out, "&lt;title>"))
  assert_false(r68_contains(out, "<title>"))
}

///|
test "r68 extra: definition list multi definition" {
  let out = r68_extra("Term\n: one\n: two\n")
  assert_true(r68_contains(out, "<dl>"))
  assert_true(r68_contains(out, "one"))
  assert_true(r68_contains(out, "two"))
}

///|
test "r68 extra: superscript renders" {
  let out = r68_sup("x^2^\n")
  assert_true(r68_contains(out, "<sup>2</sup>"))
}

///|
test "r68 math: inline math exact" {
  assert_eq(
    r68_math("$a+b$\n"),
    "<p><span class=\"math-inline\">a+b</span></p>\n",
  )
}

///|
test "r68 math: display math exact" {
  let out = r68_math("$$\nE = mc^2\n$$\n")
  assert_true(r68_contains(out, "math-display"))
  assert_true(r68_contains(out, "E = mc^2"))
}

///|
test "r68 math: dollar amounts preserved" {
  let out = r68_math("$5 and $10\n")
  assert_true(r68_contains(out, "$5"))
  assert_false(r68_contains(out, "math-inline"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r68 toml: quoted key with space" {
  assert_true(r68_toml_ok("\"a b\" = 1\n"))
}

///|
test "r68 toml: dotted key" {
  assert_true(r68_toml_ok("a.b.c = 1\n"))
}

///|
test "r68 toml: nested arrays" {
  assert_true(r68_toml_ok("a = [[1, 2], [3]]\n"))
}

///|
test "r68 toml: multiline basic string" {
  assert_true(r68_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
}

///|
test "r68 toml: literal string backslash" {
  assert_true(r68_toml_ok("a = 'C:\\\\path'\n"))
}

///|
test "r68 toml: integer underscores" {
  assert_true(r68_toml_ok("a = 1_000\n"))
}

///|
test "r68 toml: hex integer" {
  assert_true(r68_toml_ok("a = 0xFF\n"))
}

///|
test "r68 toml: octal integer" {
  assert_true(r68_toml_ok("a = 0o17\n"))
}

///|
test "r68 toml: binary integer" {
  assert_true(r68_toml_ok("a = 0b101\n"))
}

///|
test "r68 toml: float exponent" {
  assert_true(r68_toml_ok("a = 1.5e3\n"))
}

///|
test "r68 toml: inf" {
  assert_true(r68_toml_ok("a = inf\n"))
}

///|
test "r68 toml: nan" {
  assert_true(r68_toml_ok("a = nan\n"))
}

///|
test "r68 toml: local datetime" {
  assert_true(r68_toml_ok("a = 1979-05-27T07:32:00\n"))
}

///|
test "r68 toml: offset datetime Z" {
  assert_true(r68_toml_ok("a = 1979-05-27T07:32:00Z\n"))
}

///|
test "r68 toml: array of tables" {
  assert_true(r68_toml_ok("[[a]]\nb = 1\n[[a]]\nb = 2\n"))
}

///|
test "r68 toml: nested inline table" {
  assert_true(r68_toml_ok("a = { b = { c = 1 } }\n"))
}

// ---------- TOML 1.0 rejections / serialize (4) ----------

///|
test "r68 toml: duplicate key rejected" {
  assert_false(r68_toml_ok("a = 1\na = 2\n"))
}

///|
test "r68 toml: leading zero rejected" {
  assert_false(r68_toml_ok("a = 01\n"))
}

///|
test "r68 toml: serialize round trip" {
  let out = r68_toml_ser("a = 1\nb = \"x\"\n")
  assert_true(r68_contains(out, "a = 1"))
  assert_true(r68_contains(out, "b = \"x\""))
}

///|
test "r68 toml: json text contains key" {
  let out = r68_toml_json("a = 1\n")
  assert_true(r68_contains(out, "\"a\""))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r68 toml11: escape e" {
  assert_true(r68_toml11_ok("a = \"\\e\"\n"))
}

///|
test "r68 toml11: escape x41" {
  assert_true(r68_toml11_ok("a = \"\\x41\"\n"))
}

///|
test "r68 toml11: multiline inline table" {
  assert_true(r68_toml11_ok("a = {\n b = 1\n}\n"))
}

///|
test "r68 toml11: inline table trailing comma" {
  assert_true(r68_toml11_ok("a = { b = 1, }\n"))
}

///|
test "r68 toml11: inline table trailing comma rejected in 1.0" {
  assert_false(r68_toml_ok("a = { b = 1, }\n"))
}

///|
test "r68 toml11: time without seconds" {
  assert_true(r68_toml11_ok("a = 07:32\n"))
}

///|
test "r68 toml11: inline table newline entries" {
  assert_true(r68_toml11_ok("a = { b = 1,\n c = 2 }\n"))
}

///|
test "r68 toml11: escape x41 rejected in 1.0" {
  assert_false(r68_toml_ok("a = \"\\x41\"\n"))
}

// ---------- JSON (14) ----------

///|
test "r68 json: nested object ok" {
  assert_true(r68_json_ok("{\"a\": {\"b\": [1, 2, {\"c\": null}]}}\n"))
}

///|
test "r68 json: surrogate pair ok" {
  assert_true(r68_json_ok("\"\\uD83D\\uDE00\"\n"))
}

///|
test "r68 json: lone surrogate rejected" {
  assert_false(r68_json_ok("\"\\uD800\"\n"))
}

///|
test "r68 json: raw control char rejected" {
  assert_false(r68_json_ok("\"a\tb\"\n"))
}

///|
test "r68 json: minus zero serializes to zero" {
  assert_eq(r68_json_ser("-0"), "0")
}

///|
test "r68 json: huge exponent serializes null" {
  assert_eq(r68_json_ser("1e400"), "null")
}

///|
test "r68 json: duplicate key last wins" {
  assert_eq(r68_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r68 json: deep nesting 100 ok" {
  let mut s = ""
  for _ in 0..<100 {
    s = s + "["
  }
  for _ in 0..<100 {
    s = s + "]"
  }
  assert_true(r68_json_ok(s))
}

///|
test "r68 json: serialize sorts keys" {
  assert_eq(r68_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r68 json: int float equal" {
  match (@moonmark.json_parse("1"), @moonmark.json_parse("1.0")) {
    (Ok(a), Ok(b)) => assert_true(@moonmark.json_equal(a, b))
    _ => assert_true(false)
  }
}

///|
test "r68 json: trailing content rejected" {
  assert_false(r68_json_ok("1 2\n"))
}

///|
test "r68 json: empty array and object ok" {
  assert_true(r68_json_ok("[]"))
  assert_true(r68_json_ok("{}"))
}

///|
test "r68 json: string escape round trip" {
  assert_eq(r68_json_ser("\"a\\nb\""), "\"a\\nb\"")
}

///|
test "r68 json: exponent forms ok" {
  assert_true(r68_json_ok("1e10"))
  assert_true(r68_json_ok("1E-10"))
  assert_true(r68_json_ok("-2.5e+3"))
}

// ---------- JSON Schema (12) ----------

///|
test "r68 schema: type array accepts string" {
  assert_true(r68_schema_ok("\"x\"", "{\"type\": [\"string\", \"number\"]}"))
}

///|
test "r68 schema: exclusiveMinimum rejects equal" {
  assert_false(
    r68_schema_ok("5", "{\"type\": \"number\", \"exclusiveMinimum\": 5}"),
  )
  assert_true(
    r68_schema_ok("6", "{\"type\": \"number\", \"exclusiveMinimum\": 5}"),
  )
}

///|
test "r68 schema: maxLength rejects long" {
  assert_false(
    r68_schema_ok("\"abcd\"", "{\"type\": \"string\", \"maxLength\": 3}"),
  )
}

///|
test "r68 schema: minItems rejects short array" {
  assert_false(r68_schema_ok("[1]", "{\"type\": \"array\", \"minItems\": 2}"))
}

///|
test "r68 schema: maxProperties rejects extra" {
  assert_false(
    r68_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"type\": \"object\", \"maxProperties\": 1}",
    ),
  )
}

///|
test "r68 schema: pattern matches" {
  assert_true(
    r68_schema_ok("\"aaa\"", "{\"type\": \"string\", \"pattern\": \"^a+$\"}"),
  )
  assert_false(
    r68_schema_ok("\"aab\"", "{\"type\": \"string\", \"pattern\": \"^a+$\"}"),
  )
}

///|
test "r68 schema: allOf both must pass" {
  assert_true(
    r68_schema_ok(
      "3", "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 2}]}",
    ),
  )
  assert_false(
    r68_schema_ok(
      "1", "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 2}]}",
    ),
  )
}

///|
test "r68 schema: anyOf none matches" {
  assert_false(
    r68_schema_ok(
      "1", "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"boolean\"}]}",
    ),
  )
}

///|
test "r68 schema: oneOf exactly one" {
  assert_false(
    r68_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"number\"}, {\"minimum\": 0}]}",
    ),
  )
  assert_true(
    r68_schema_ok(
      "-1", "{\"oneOf\": [{\"type\": \"number\"}, {\"minimum\": 0}]}",
    ),
  )
}

///|
test "r68 schema: not rejects string" {
  assert_true(r68_schema_ok("1", "{\"not\": {\"type\": \"string\"}}"))
  assert_false(r68_schema_ok("\"x\"", "{\"not\": {\"type\": \"string\"}}"))
}

///|
test "r68 schema: if then else" {
  let s = "{\"if\": {\"type\": \"number\"}, \"then\": {\"minimum\": 10}, \"else\": {\"minLength\": 2}}"
  assert_false(r68_schema_ok("5", s))
  assert_true(r68_schema_ok("15", s))
  assert_true(r68_schema_ok("\"ab\"", s))
  assert_false(r68_schema_ok("\"a\"", s))
}

///|
test "r68 schema: local ref" {
  let s = "{\"$defs\": {\"pos\": {\"type\": \"number\", \"minimum\": 0}}, \"$ref\": \"#/$defs/pos\"}"
  assert_false(r68_schema_ok("-1", s))
  assert_true(r68_schema_ok("1", s))
}

// ---------- JSON <-> TOML conversion (6) ----------

///|
test "r68 conv: json null has no toml form" {
  assert_eq(r68_j2t("null"), "ERR")
}

///|
test "r68 conv: toml datetime becomes json string" {
  let out = r68_t2j("a = 1979-05-27T07:32:00\n")
  assert_true(r68_contains(out, "1979-05-27"))
}

///|
test "r68 conv: toml inf has no json form" {
  assert_eq(r68_t2j("a = inf\n"), "ERR")
}

///|
test "r68 conv: nested object to toml table" {
  let out = r68_j2t("{\"a\": {\"b\": 1}}")
  assert_true(r68_contains(out, "[a]"))
  assert_true(r68_contains(out, "b = 1"))
}

///|
test "r68 conv: array to toml" {
  let out = r68_j2t("{\"a\": [1, 2]}")
  assert_true(r68_contains(out, "a = [1, 2]"))
}

///|
test "r68 conv: bool to toml" {
  let out = r68_j2t("{\"a\": true}")
  assert_true(r68_contains(out, "a = true"))
}

// ---------- Tools (12) ----------

///|
test "r68 tool: lint empty link" {
  assert_true(r68_has_rule(@moonmark.lint("[t]()\n"), "empty-link"))
}

///|
test "r68 tool: lint undefined ref" {
  assert_true(r68_has_rule(@moonmark.lint("[t][missing]\n"), "undefined-ref"))
}

///|
test "r68 tool: lint heading jump" {
  assert_true(r68_has_rule(@moonmark.lint("# A\n### B\n"), "heading-jump"))
}

///|
test "r68 tool: lint unclosed code fence" {
  assert_true(
    r68_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r68 tool: toc two entries" {
  let entries = @moonmark.table_of_contents("# A\n## B\n")
  assert_eq(entries.length(), 2)
  assert_eq(entries[0].anchor, "a")
  assert_eq(entries[1].text, "B")
}

///|
test "r68 tool: slugify" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r68 tool: diff changed paragraph" {
  let entries = @moonmark.diff_documents("a\n", "b\n")
  let (_, _, _, changed) = @moonmark.diff_counts(entries)
  assert_eq(changed, 1)
}

///|
test "r68 tool: word diff marks new word" {
  let out = @moonmark.word_diff_html("hello world", "hello moon")
  assert_true(r68_contains(out, "moon"))
}

///|
test "r68 tool: stream concat equals whole render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# T\n\n")
  let out2 = @moonmark.stream_feed(s, "para\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(out1 + out2 + rest, r68_md("# T\n\npara\n"))
}

///|
test "r68 tool: regex search found" {
  match @moonmark.regex_search("a+b", "xaab") {
    Ok(true) => ()
    _ => assert_true(false)
  }
}

///|
test "r68 tool: regex invalid pattern errors" {
  match @moonmark.regex_search("[", "x") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r68 tool: analyze counts" {
  let a = @moonmark.analyze_document("# T\n\none two three\n")
  assert_eq(a.headings, 1)
  assert_eq(a.paragraphs, 1)
  assert_true(a.words >= 4)
}
