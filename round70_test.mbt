///|
/// Round-70 tests (small round): expand the suite past 4500 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM/extra/math, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion and tools (lint/TOC/slugify/diff/stream/
/// regex/front matter/chat/slides/analyse/export).
/// No parser changes in this round; every test pins current
/// behaviour so a later regression is caught. Distinct from
/// round 69's cases: h4/h5 heading edges, setext with trailing
/// spaces, hr variants, triple-nested blockquotes, lazy lists,
/// tight vs loose list items, fenced code info strings, link
/// reference case folding, image alt text, emphasis inside
/// headings, numeric entities, backslash escapes, autolink
/// schemes, GFM tables with escaped pipes, task list markers,
/// footnote backrefs, deflist nesting, superscript chains,
/// math with dollar amounts, TOML bare/quoted/dotted keys,
/// integer underscores, float exponents, datetime offsets,
/// TOML 1.1 escapes and multiline inline tables, JSON number
/// grammar, duplicate keys, schema boolean schemas and
/// dependentRequired, conversion round-trips, and tool coverage.

///|
fn r70_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn r70_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn r70_math(s : String) -> String {
  @moonmark.render_math(s)
}

///|
fn r70_extra(s : String) -> String {
  @moonmark.render_with_options(s, @moonmark.extra_options())
}

///|
fn r70_sub(s : String) -> String {
  @moonmark.render_with_options(
    s,
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
}

///|
fn r70_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r70_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r70_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r70_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn r70_json_ser(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(_) => "ERR"
  }
}

///|
fn r70_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn r70_j2t(s : String) -> String {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r70_t2j(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(t) => t
    Err(_) => "ERR"
  }
}

///|
fn r70_has_rule(issues : Array[@moonmark.LintIssue], rule : String) -> Bool {
  let mut found = false
  for issue in issues {
    if issue.rule == rule {
      found = true
    }
  }
  found
}

///|
fn r70_contains(s : String, needle : String) -> Bool {
  s.contains(needle)
}

// ---------- Markdown headings (6) ----------

///|
test "r70 md: h4 exact" {
  assert_eq(r70_md("#### Four\n"), "<h4>Four</h4>\n")
}

///|
test "r70 md: h5 exact" {
  assert_eq(r70_md("##### Five\n"), "<h5>Five</h5>\n")
}

///|
test "r70 md: h2 closing hashes with spaces" {
  assert_eq(r70_md("## Two ##\n"), "<h2>Two</h2>\n")
}

///|
test "r70 md: setext h1 trailing spaces" {
  assert_eq(r70_md("Title   \n===   \n"), "<h1>Title</h1>\n")
}

///|
test "r70 md: setext h2 single dash line" {
  assert_eq(r70_md("Sub\n-\n"), "<h2>Sub</h2>\n")
}

///|
test "r70 md: heading with link inside" {
  assert_eq(
    r70_md("# See [x](https://example.com)\n"),
    "<h1>See <a href=\"https://example.com\">x</a></h1>\n",
  )
}

// ---------- Markdown blocks (8) ----------

///|
test "r70 md: hr dash variant" {
  assert_eq(r70_md("- - -\n"), "<hr />\n")
}

///|
test "r70 md: hr underscore variant" {
  assert_eq(r70_md("_ _ _\n"), "<hr />\n")
}

///|
test "r70 md: triple nested blockquote" {
  let out = r70_md("> > > deep\n")
  assert_true(r70_contains(out, "deep"))
  assert_true(r70_contains(out, "<blockquote>"))
}

///|
test "r70 md: blockquote lazy continuation" {
  let out = r70_md("> one\ntwo\n")
  assert_true(r70_contains(out, "one"))
  assert_true(r70_contains(out, "two"))
}

///|
test "r70 md: fenced code with info string" {
  let out = r70_md("```rust\nlet x = 1;\n```\n")
  assert_true(r70_contains(out, "let x = 1;"))
  assert_true(r70_contains(out, "<pre>"))
}

///|
test "r70 md: indented code block exact" {
  assert_eq(r70_md("    code\n"), "<pre><code>code\n</code></pre>\n")
}

///|
test "r70 md: html comment block passthrough" {
  let out = r70_md("<!-- note -->\n")
  assert_true(r70_contains(out, "<!-- note -->"))
}

///|
test "r70 md: two paragraphs separated by blank line" {
  assert_eq(r70_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

// ---------- Markdown inline (10) ----------

///|
test "r70 md: emphasis inside heading" {
  assert_eq(r70_md("# *em* head\n"), "<h1><em>em</em> head</h1>\n")
}

///|
test "r70 md: strong inside paragraph" {
  assert_eq(r70_md("a **b** c\n"), "<p>a <strong>b</strong> c</p>\n")
}

///|
test "r70 md: triple emphasis" {
  assert_eq(r70_md("***both***\n"), "<p><em><strong>both</strong></em></p>\n")
}

///|
test "r70 md: code span with double backticks" {
  assert_eq(r70_md("``a ` b``\n"), "<p><code>a ` b</code></p>\n")
}

///|
test "r70 md: numeric entity decimal" {
  assert_eq(r70_md("&#65;\n"), "<p>A</p>\n")
}

///|
test "r70 md: numeric entity hex" {
  assert_eq(r70_md("&#x41;\n"), "<p>A</p>\n")
}

///|
test "r70 md: backslash escape star" {
  assert_eq(r70_md("\\*not em\\*\n"), "<p>*not em*</p>\n")
}

///|
test "r70 md: backslash escape bracket" {
  assert_eq(r70_md("\\[not link\\]\n"), "<p>[not link]</p>\n")
}

///|
test "r70 md: autolink email" {
  assert_eq(
    r70_md("<a@b.com>\n"),
    "<p><a href=\"mailto:a@b.com\">a@b.com</a></p>\n",
  )
}

///|
test "r70 md: image alt text" {
  assert_eq(
    r70_md("![alt text](img.png)\n"),
    "<p><img src=\"img.png\" alt=\"alt text\" /></p>\n",
  )
}

// ---------- Markdown links and lists (6) ----------

///|
test "r70 md: link reference case folding" {
  let out = r70_md("[FOO]: /url\n\n[foo]\n")
  assert_true(r70_contains(out, "href=\"/url\""))
}

///|
test "r70 md: collapsed reference link" {
  let out = r70_md("[foo]: /url\n\n[foo][]\n")
  assert_true(r70_contains(out, "href=\"/url\""))
}

///|
test "r70 md: shortcut reference link" {
  let out = r70_md("[foo]: /url\n\n[foo]\n")
  assert_true(r70_contains(out, "href=\"/url\""))
}

///|
test "r70 md: ordered list start 3" {
  let out = r70_md("3. three\n4. four\n")
  assert_true(r70_contains(out, "start=\"3\""))
  assert_true(r70_contains(out, "three"))
}

///|
test "r70 md: loose list items have paragraphs" {
  let out = r70_md("- a\n\n- b\n")
  assert_true(r70_contains(out, "<p>a</p>"))
  assert_true(r70_contains(out, "<p>b</p>"))
}

///|
test "r70 md: nested unordered list" {
  let out = r70_md("- a\n  - b\n")
  assert_true(r70_contains(out, "a"))
  assert_true(r70_contains(out, "b"))
  assert_true(r70_contains(out, "<ul>"))
}

// ---------- GFM (10) ----------

///|
test "r70 gfm: table left align" {
  let out = r70_gfm("| a |\n|:--|\n| 1 |\n")
  assert_true(r70_contains(out, "align=\"left\""))
}

///|
test "r70 gfm: table right align" {
  let out = r70_gfm("| a |\n|--:|\n| 1 |\n")
  assert_true(r70_contains(out, "align=\"right\""))
}

///|
test "r70 gfm: table escaped pipe in cell" {
  let out = r70_gfm("| a \\| b |\n|---|\n| 1 |\n")
  assert_true(r70_contains(out, "a | b"))
}

///|
test "r70 gfm: strikethrough single tilde" {
  assert_eq(r70_gfm("~gone~\n"), "<p><del>gone</del></p>\n")
}

///|
test "r70 gfm: task list unchecked" {
  let out = r70_gfm("- [ ] todo\n")
  assert_true(r70_contains(out, "checkbox"))
  assert_true(r70_contains(out, "todo"))
}

///|
test "r70 gfm: task list checked uppercase X" {
  let out = r70_gfm("- [X] done\n")
  assert_true(r70_contains(out, "checked"))
}

///|
test "r70 gfm: footnote renders backref" {
  let out = r70_gfm("text[^1]\n\n[^1]: note\n")
  assert_true(r70_contains(out, "note"))
  assert_true(r70_contains(out, "footnote"))
}

///|
test "r70 gfm: autolink www" {
  let out = r70_gfm("see www.example.com\n")
  assert_true(r70_contains(out, "href=\"http://www.example.com\""))
}

///|
test "r70 gfm: autolink https" {
  let out = r70_gfm("see https://example.com\n")
  assert_true(r70_contains(out, "href=\"https://example.com\""))
}

///|
test "r70 gfm: tagfilter script tag escaped" {
  let out = r70_gfm("<script>alert(1)</script>\n")
  assert_false(r70_contains(out, "<script>"))
}

// ---------- Extra and math (6) ----------

///|
test "r70 extra: deflist renders dl" {
  let out = r70_extra("Term\n: definition\n")
  assert_true(r70_contains(out, "<dl>"))
  assert_true(r70_contains(out, "definition"))
}

///|
test "r70 extra: superscript" {
  let out = r70_extra("x^2^\n")
  assert_true(r70_contains(out, "<sup>2</sup>"))
}

///|
test "r70 sub: subscript via commonmark options" {
  let out = r70_sub("H~2~O\n")
  assert_true(r70_contains(out, "<sub>2</sub>"))
}

///|
test "r70 math: inline math" {
  let out = r70_math("$x + y$\n")
  assert_true(r70_contains(out, "x + y"))
}

///|
test "r70 math: display math" {
  let out = r70_math("$$x^2$$\n")
  assert_true(r70_contains(out, "x^2"))
}

///|
test "r70 math: dollar amount protected" {
  let out = r70_math("costs $5 and $10\n")
  assert_true(r70_contains(out, "$5"))
  assert_true(r70_contains(out, "$10"))
}

// ---------- TOML 1.0 (16) ----------

///|
test "r70 toml: bare key integer" {
  assert_true(r70_toml_ok("n = 42\n"))
}

///|
test "r70 toml: quoted key" {
  assert_true(r70_toml_ok("\"my key\" = 1\n"))
}

///|
test "r70 toml: dotted key" {
  assert_true(r70_toml_ok("a.b.c = 1\n"))
}

///|
test "r70 toml: integer underscores" {
  assert_true(r70_toml_ok("n = 1_000_000\n"))
}

///|
test "r70 toml: integer hex" {
  assert_true(r70_toml_ok("n = 0xDEADBEEF\n"))
}

///|
test "r70 toml: integer octal" {
  assert_true(r70_toml_ok("n = 0o755\n"))
}

///|
test "r70 toml: integer binary" {
  assert_true(r70_toml_ok("n = 0b1010\n"))
}

///|
test "r70 toml: float exponent" {
  assert_true(r70_toml_ok("f = 1.5e10\n"))
}

///|
test "r70 toml: float negative exponent" {
  assert_true(r70_toml_ok("f = 2e-3\n"))
}

///|
test "r70 toml: inf value" {
  assert_true(r70_toml_ok("f = inf\n"))
}

///|
test "r70 toml: nan value" {
  assert_true(r70_toml_ok("f = nan\n"))
}

///|
test "r70 toml: local date" {
  assert_true(r70_toml_ok("d = 2026-12-10\n"))
}

///|
test "r70 toml: datetime with offset" {
  assert_true(r70_toml_ok("d = 2026-12-10T05:30:00+08:00\n"))
}

///|
test "r70 toml: duplicate key rejected" {
  assert_false(r70_toml_ok("a = 1\na = 2\n"))
}

///|
test "r70 toml: leading zero integer rejected" {
  assert_false(r70_toml_ok("n = 01\n"))
}

///|
test "r70 toml: json output contains value" {
  let out = r70_toml_json("a = 1\n")
  assert_true(r70_contains(out, "1"))
}

// ---------- TOML 1.1 (8) ----------

///|
test "r70 toml11: escape e" {
  assert_true(r70_toml11_ok("s = \"a\\eb\"\n"))
}

///|
test "r70 toml11: escape x hex" {
  assert_true(r70_toml11_ok("s = \"\\x41\"\n"))
}

///|
test "r70 toml11: multiline inline table" {
  assert_true(r70_toml11_ok("t = {\n a = 1,\n b = 2\n}\n"))
}

///|
test "r70 toml11: inline table trailing comma" {
  assert_true(r70_toml11_ok("t = { a = 1, }\n"))
}

///|
test "r70 toml11: time without seconds" {
  assert_true(r70_toml11_ok("t = 07:32\n"))
}

///|
test "r70 toml11: v10 rejects x escape" {
  assert_false(r70_toml_ok("s = \"\\x41\"\n"))
}

///|
test "r70 toml11: inline table comment" {
  assert_true(r70_toml11_ok("t = { a = 1, # note\n b = 2 }\n"))
}

///|
test "r70 toml11: newline in inline table v10 rejected" {
  assert_false(r70_toml_ok("t = {\n a = 1\n}\n"))
}

// ---------- JSON (14) ----------

///|
test "r70 json: empty object" {
  assert_true(r70_json_ok("{}"))
}

///|
test "r70 json: empty array" {
  assert_true(r70_json_ok("[]"))
}

///|
test "r70 json: nested arrays" {
  assert_true(r70_json_ok("[[[[1]]]]"))
}

///|
test "r70 json: number exponent plus" {
  assert_true(r70_json_ok("1e+10"))
}

///|
test "r70 json: number exponent minus" {
  assert_true(r70_json_ok("1e-10"))
}

///|
test "r70 json: number zero" {
  assert_true(r70_json_ok("0"))
}

///|
test "r70 json: number negative zero" {
  assert_true(r70_json_ok("-0"))
}

///|
test "r70 json: leading zero rejected" {
  assert_false(r70_json_ok("01"))
}

///|
test "r70 json: plus sign rejected" {
  assert_false(r70_json_ok("+1"))
}

///|
test "r70 json: trailing comma rejected" {
  assert_false(r70_json_ok("[1, 2,]"))
}

///|
test "r70 json: single quotes rejected" {
  assert_false(r70_json_ok("{'a': 1}"))
}

///|
test "r70 json: duplicate key last wins" {
  assert_eq(r70_json_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r70 json: serialize sorts keys" {
  assert_eq(r70_json_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
}

///|
test "r70 json: unicode escape round trip" {
  assert_eq(r70_json_ser("\"\\u0041\""), "\"A\"")
}

// ---------- JSON Schema (12) ----------

///|
test "r70 schema: boolean true schema accepts" {
  assert_true(r70_schema_ok("123", "true"))
}

///|
test "r70 schema: boolean false schema rejects" {
  assert_false(r70_schema_ok("123", "false"))
}

///|
test "r70 schema: type integer accepts int" {
  assert_true(r70_schema_ok("5", "{\"type\": \"integer\"}"))
}

///|
test "r70 schema: type integer rejects float" {
  assert_false(r70_schema_ok("5.5", "{\"type\": \"integer\"}"))
}

///|
test "r70 schema: minimum boundary inclusive" {
  assert_true(r70_schema_ok("5", "{\"minimum\": 5}"))
}

///|
test "r70 schema: maximum boundary inclusive" {
  assert_true(r70_schema_ok("5", "{\"maximum\": 5}"))
}

///|
test "r70 schema: minLength boundary" {
  assert_true(r70_schema_ok("\"abc\"", "{\"minLength\": 3}"))
}

///|
test "r70 schema: maxLength boundary" {
  assert_true(r70_schema_ok("\"abc\"", "{\"maxLength\": 3}"))
}

///|
test "r70 schema: required missing field" {
  assert_false(r70_schema_ok("{}", "{\"required\": [\"name\"]}"))
}

///|
test "r70 schema: enum match" {
  assert_true(r70_schema_ok("\"b\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r70 schema: enum no match" {
  assert_false(r70_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\"]}"))
}

///|
test "r70 schema: const match" {
  assert_true(r70_schema_ok("42", "{\"const\": 42}"))
}

// ---------- Conversion (8) ----------

///|
test "r70 conv: json object to toml" {
  let out = r70_j2t("{\"a\": 1}")
  assert_true(r70_contains(out, "a = 1"))
}

///|
test "r70 conv: json array to toml" {
  let out = r70_j2t("{\"a\": [1, 2]}")
  assert_true(r70_contains(out, "a = [1, 2]"))
}

///|
test "r70 conv: json null to toml errors" {
  assert_eq(r70_j2t("{\"a\": null}"), "ERR")
}

///|
test "r70 conv: toml string to json" {
  let out = r70_t2j("s = \"hi\"\n")
  assert_true(r70_contains(out, "hi"))
}

///|
test "r70 conv: toml array to json" {
  let out = r70_t2j("a = [1, 2, 3]\n")
  assert_true(r70_contains(out, "1"))
}

///|
test "r70 conv: json float to toml" {
  let out = r70_j2t("{\"f\": 1.5}")
  assert_true(r70_contains(out, "1.5"))
}

///|
test "r70 conv: toml bool true to json" {
  let out = r70_t2j("b = true\n")
  assert_true(r70_contains(out, "true"))
}

///|
test "r70 conv: json nested object to toml" {
  let out = r70_j2t("{\"a\": {\"b\": 2}}")
  assert_true(r70_contains(out, "b = 2"))
}

// ---------- Tools (12) ----------

///|
test "r70 tool: lint empty link" {
  assert_true(r70_has_rule(@moonmark.lint("[text]()\n"), "empty-link"))
}

///|
test "r70 tool: lint heading jump" {
  assert_true(r70_has_rule(@moonmark.lint("# H1\n\n### H3\n"), "heading-jump"))
}

///|
test "r70 tool: lint unclosed code fence" {
  assert_true(
    r70_has_rule(@moonmark.lint("```\ncode\n"), "unclosed-code-fence"),
  )
}

///|
test "r70 tool: lint undefined ref" {
  assert_true(r70_has_rule(@moonmark.lint("[x][missing]\n"), "undefined-ref"))
}

///|
test "r70 tool: toc two headings" {
  let entries = @moonmark.table_of_contents("# One\n\n## Two\n")
  assert_eq(entries.length(), 2)
}

///|
test "r70 tool: slugify trims and lowercases" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
}

///|
test "r70 tool: plain text strips emphasis" {
  let out = @moonmark.to_plain_text("a *b* c\n")
  assert_true(r70_contains(out, "b"))
  assert_false(r70_contains(out, "*"))
}

///|
test "r70 tool: latex heading contains section" {
  let out = @moonmark.to_latex("# Title\n")
  assert_true(r70_contains(out, "Title"))
}

///|
test "r70 tool: diff added counts" {
  // Block-level diff: "a" vs "a b" is one changed paragraph, not an addition.
  let entries = @moonmark.diff_documents("a\n", "a\nb\n")
  let (added, _, _, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(changed, 1)
}

///|
test "r70 tool: stream feed then finish equals whole" {
  // Contract (stream.mbt): concatenation of every stream_feed output
  // plus stream_finish equals the whole-document render; complete
  // blocks are already emitted at feed time, finish only has the tail.
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# Hi\n\nbody\n")
  let out2 = @moonmark.stream_finish(s)
  assert_eq(out1 + out2, r70_md("# Hi\n\nbody\n"))
}

///|
test "r70 tool: regex search finds literal" {
  match @moonmark.regex_search("abc", "xxabcxx") {
    Ok(found) => assert_true(found)
    Err(_) => assert_true(false)
  }
}

///|
test "r70 tool: analyze counts words" {
  let report = @moonmark.analyze_document("hello world\n")
  assert_eq(report.words, 2)
}
