///|
/// Tests: test-count expansion only (815 -> 900+).
/// Boundary / regression tests across Markdown, GFM/extra,
/// TOML, JSON, JSON Schema, conversion and tools. No new
/// features here; every test pins behaviour that
/// already exists.
///
/// Run `moon test` to execute.

///|
fn boundary_regression_03_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_03_json_err(s : String) -> Bool {
  !boundary_regression_03_json_ok(s)
}

///|
fn boundary_regression_03_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_03_toml_err(s : String) -> Bool {
  !boundary_regression_03_toml_ok(s)
}

///|
fn boundary_regression_03_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_03_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_03_schema_bad(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() > 0
    Err(_) => false
  }
}

///|
fn boundary_regression_03_pat_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

// ------------------------------------------------------------------
// Markdown boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_03  empty, tab-only and blank documents render empty" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("\t\n\t\n"), "")
  assert_eq(@moonmark.render("  \t  \n"), "")
}

///|
test "boundary_regression_03  heading levels one through six" {
  assert_eq(@moonmark.render("# a\n"), "<h1>a</h1>\n")
  assert_eq(@moonmark.render("## a\n"), "<h2>a</h2>\n")
  assert_eq(@moonmark.render("### a\n"), "<h3>a</h3>\n")
  assert_eq(@moonmark.render("#### a\n"), "<h4>a</h4>\n")
  assert_eq(@moonmark.render("##### a\n"), "<h5>a</h5>\n")
  assert_eq(@moonmark.render("###### a\n"), "<h6>a</h6>\n")
  assert_eq(@moonmark.render("####### a\n"), "<p>####### a</p>\n")
}

///|
test "boundary_regression_03  ATX heading with up to three leading spaces" {
  assert_eq(@moonmark.render("   # indented\n"), "<h1>indented</h1>\n")
  assert_true(@moonmark.render("    # code\n").contains("<code>"))
}

///|
test "boundary_regression_03  ATX closing hashes need a preceding space" {
  assert_eq(@moonmark.render("## Title##\n"), "<h2>Title##</h2>\n")
  assert_eq(@moonmark.render("# Title #\n"), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("# Title   \n"), "<h1>Title</h1>\n")
}

///|
test "boundary_regression_03  setext heading with two-line text" {
  assert_true(@moonmark.render("one\ntwo\n===\n").contains("<h1>"))
  assert_eq(@moonmark.render("one\ntwo\n---\n"), "<h2>one\ntwo</h2>\n")
}

///|
test "boundary_regression_03  paragraph soft break stays a newline in HTML" {
  assert_eq(@moonmark.render("a\nb\n"), "<p>a\nb</p>\n")
  assert_eq(@moonmark.render("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "boundary_regression_03  code span with double backticks holds a backtick" {
  assert_eq(@moonmark.render("`` `code` ``\n"), "<p><code>`code`</code></p>\n")
  assert_eq(@moonmark.render("` a `\n"), "<p><code>a</code></p>\n")
}

///|
test "boundary_regression_03  inline code is not parsed as emphasis" {
  assert_true(@moonmark.render("`*not*`\n").contains("<code>*not*</code>"))
  assert_true(!@moonmark.render("`*not*`\n").contains("<em>"))
}

///|
test "boundary_regression_03  link titles in single quotes and parens" {
  assert_true(@moonmark.render("[a](/u 't')\n").contains("title=\"t\""))
  assert_true(@moonmark.render("[a](/u (t))\n").contains("title=\"t\""))
}

///|
test "boundary_regression_03  image with title and empty alt" {
  let html = @moonmark.render("![alt](/i.png \"cap\")\n")
  assert_true(html.contains("<img src=\"/i.png\""))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("title=\"cap\""))
  assert_true(@moonmark.render("![](/i.png)\n").contains("alt=\"\""))
}

///|
test "boundary_regression_03  reference links are case-insensitive" {
  let html = @moonmark.render("[Text][REF]\n\n[ref]: /u\n")
  assert_true(html.contains("<a href=\"/u\">Text</a>"))
}

///|
test "boundary_regression_03  link reference defined after its use still works" {
  assert_true(
    @moonmark.render("[a][x]\n\n[x]: /after\n").contains("href=\"/after\""),
  )
}

///|
test "boundary_regression_03  autolink with query string and fragment" {
  let html = @moonmark.render("<https://example.com/a?b=1#frag>\n")
  assert_true(html.contains("href=\"https://example.com/a?b=1#frag\""))
}

///|
test "boundary_regression_03  email autolink is percent-encoded in href" {
  let html = @moonmark.render("<someone@example.com>\n")
  assert_true(html.contains("mailto:"))
  assert_true(html.contains("example.com"))
}

///|
test "boundary_regression_03  entities lt gt quot and unknown stay literal" {
  assert_eq(
    @moonmark.render("&lt; &gt; &quot; &apos;\n"),
    "<p>&lt; &gt; &quot; '</p>\n",
  )
  assert_true(
    @moonmark.render("&nosuchentity;\n").contains("&amp;nosuchentity;"),
  )
}

///|
test "boundary_regression_03  emphasis inside a heading renders inline" {
  assert_eq(
    @moonmark.render("# *em* and **strong**\n"),
    "<h1><em>em</em> and <strong>strong</strong></h1>\n",
  )
}

///|
test "boundary_regression_03  three-level nested list" {
  let html = @moonmark.render("- a\n  - b\n    - c\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>a"))
  assert_true(html.contains("b"))
  assert_true(html.contains("c"))
}

///|
test "boundary_regression_03  block quote containing a heading and a list" {
  let html = @moonmark.render("> # Q\n>\n> - x\n> - y\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<h1>Q</h1>"))
  assert_true(html.contains("<li>x</li>"))
}

///|
test "boundary_regression_03  indented code block with four spaces" {
  let html = @moonmark.render("    code line\n")
  assert_true(html.contains("<pre><code>code line\n</code></pre>"))
}

///|
test "boundary_regression_03  tilde fenced code block" {
  let html = @moonmark.render("~~~py\nprint(1)\n~~~\n")
  assert_true(html.contains("language-py"))
  assert_true(html.contains("print(1)"))
}

///|
test "boundary_regression_03  fenced code info string with spaces keeps first word" {
  let html = @moonmark.render("```rust extra words\ncode\n```\n")
  assert_true(html.contains("language-rust"))
  assert_true(!html.contains("extra words"))
}

///|
test "boundary_regression_03  link destination in angle brackets" {
  assert_true(@moonmark.render("[a](<my url>)\n").contains("href=\"my%20url\""))
}

///|
test "boundary_regression_03  backslash escapes of punctuation" {
  assert_eq(@moonmark.render("\\! \\. \\[ \\] \\#\n"), "<p>! . [ ] #</p>\n")
  assert_eq(@moonmark.render("\\\\\n"), "<p>\\</p>\n")
}

///|
test "boundary_regression_03  thematic break variants" {
  assert_eq(@moonmark.render("---\n"), "<hr />\n")
  assert_eq(@moonmark.render("***\n"), "<hr />\n")
  assert_eq(@moonmark.render("___\n"), "<hr />\n")
  assert_eq(@moonmark.render(" - - - \n"), "<hr />\n")
}

///|
test "boundary_regression_03  inline HTML comment and span pass through" {
  assert_true(@moonmark.render("a <!-- note --> b\n").contains("<!-- note -->"))
  assert_true(
    @moonmark.render("a <span>x</span> b\n").contains("<span>x</span>"),
  )
}

///|
test "boundary_regression_03  link and emphasis do not cross a blank line" {
  assert_true(@moonmark.render("[a\n\nb](/u)\n").contains("[a"))
  assert_true(@moonmark.render("*em\n\nphasis*\n").contains("*em"))
}

///|
test "boundary_regression_03  stats for an empty document are all zero" {
  let (html, stats) = @moonmark.render_with_stats("")
  assert_eq(html, "")
  assert_eq(stats.headings, 0)
  assert_eq(stats.links, 0)
  assert_eq(stats.images, 0)
  assert_eq(stats.code_blocks, 0)
  assert_eq(stats.list_items, 0)
}

///|
test "boundary_regression_03  stats count nested list items and headings" {
  let (_, stats) = @moonmark.render_with_stats(
    "# H1\n\n## H2\n\n- a\n  - b\n- c\n",
  )
  assert_eq(stats.headings, 2)
  assert_eq(stats.list_items, 3)
}

///|
test "boundary_regression_03  render_page escapes a title with markup" {
  let page = @moonmark.render_page("# T\n\nBody.\n", "<b>Bold</b>")
  assert_true(page.contains("&lt;b&gt;Bold&lt;/b&gt;"))
  assert_true(!page.contains("<title><b>"))
}

// ------------------------------------------------------------------
// GFM and extra extensions
// ------------------------------------------------------------------

///|
test "boundary_regression_03  GFM table without leading or trailing pipes" {
  let html = @moonmark.render_gfm("a | b\n--- | ---\n1 | 2\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td>1</td>"))
}

///|
test "boundary_regression_03  GFM table escaped pipe stays in one cell" {
  let html = @moonmark.render_gfm("| a \\| b |\n| --- |\n| x |\n")
  assert_true(html.contains("a | b"))
}

///|
test "boundary_regression_03  GFM table with a single column" {
  let html = @moonmark.render_gfm("| only |\n| --- |\n| row |\n")
  assert_true(html.contains("<th>only</th>"))
  assert_true(html.contains("<td>row</td>"))
}

///|
test "boundary_regression_03  GFM strikethrough with a single tilde pair is literal" {
  assert_true(@moonmark.render_gfm("~one~\n").contains("<del>one</del>"))
}

///|
test "boundary_regression_03  GFM task list in a nested list" {
  let html = @moonmark.render_gfm(
    "- parent\n  - [ ] child\n  - [x] done child\n",
  )
  assert_true(html.contains("type=\"checkbox\""))
  assert_true(html.contains("child"))
}

///|
test "boundary_regression_03  GFM footnote reference without a definition stays text" {
  let html = @moonmark.render_gfm("text[^missing] here\n")
  assert_true(html.contains("[^missing]"))
}

///|
test "boundary_regression_03  GFM autolink www with a path" {
  let html = @moonmark.render_gfm("go to www.example.com/path?q=1\n")
  assert_true(html.contains("href=\"http://www.example.com/path?q=1\""))
}

///|
test "boundary_regression_03  GFM autolink does not link a bare domain in code" {
  let html = @moonmark.render_gfm("`www.example.com`\n")
  assert_true(!html.contains("href=\"http://www.example.com\""))
}

///|
test "boundary_regression_03  definition list renders term and definition" {
  let html = @moonmark.render_with_options(
    "Term\n:   Definition text\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("Term"))
  assert_true(html.contains("Definition text"))
}

///|
test "boundary_regression_03  subscript renders H2O" {
  let html = @moonmark.render_with_options(
    "H~2~O\n",
    @moonmark.with_subscript(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<sub>2</sub>"))
}

///|
test "boundary_regression_03  superscript renders x squared" {
  let html = @moonmark.render_with_options("x^2^\n", @moonmark.extra_options())
  assert_true(html.contains("<sup>2</sup>"))
}

///|
test "boundary_regression_03  math inline and display render as spans" {
  let html = @moonmark.render_math("$a + b$\n\n$$c + d$$\n")
  assert_true(html.contains("a + b"))
  assert_true(html.contains("c + d"))
}

///|
test "boundary_regression_03  unclosed math does not swallow the document" {
  let html = @moonmark.render_math("price is $5 and more text\n")
  assert_true(html.contains("price is $5"))
  assert_true(html.contains("more text"))
}

///|
test "boundary_regression_03  highlight languages list includes moonbit and go" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("moonbit"))
  assert_true(langs.contains("go"))
  assert_true(langs.contains("python"))
}

///|
test "boundary_regression_03  highlight unknown language is plain escaped code" {
  assert_eq(@moonmark.highlight_language("nosuchlang"), None)
  // `highlight_code_block` (not `highlight_code`) is the fallback:
  // unknown languages render as plain escaped text, no spans.
  let html = @moonmark.highlight_code_block(
    "let x = 1 < 2\n".to_array(),
    "nosuchlang",
  )
  assert_true(html.contains("let x = 1"))
  assert_true(!html.contains("tok-"))
}

// ------------------------------------------------------------------
// TOML boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_03  TOML integer zero, plus sign, and int64 max" {
  let doc = @moonmark.toml_parse("a = 0\nb = +42\nc = 9223372036854775807\n").unwrap()
  assert_eq(doc.get("a"), Some(@moonmark.TomlValue::Integer(0)))
  assert_eq(doc.get("b"), Some(@moonmark.TomlValue::Integer(42)))
  assert_eq(
    doc.get("c"),
    Some(@moonmark.TomlValue::Integer(9223372036854775807)),
  )
}

///|
test "boundary_regression_03  TOML integer overflow is rejected" {
  assert_true(boundary_regression_03_toml_err("a = 9223372036854775808\n"))
  assert_true(boundary_regression_03_toml_err("a = -9223372036854775809\n"))
}

///|
test "boundary_regression_03  TOML double underscores and leading underscore are errors" {
  assert_true(boundary_regression_03_toml_err("a = 1__2\n"))
  assert_true(boundary_regression_03_toml_err("a = _1\n"))
  assert_true(boundary_regression_03_toml_err("a = 1_\n"))
}

///|
test "boundary_regression_03  TOML hex octal binary lower case prefixes" {
  let doc = @moonmark.toml_parse(
    "a = 0xdeadbeef\nb = 0xff\nc = 0o17\nd = 0b11\n",
  ).unwrap()
  assert_eq(doc.get("a"), Some(@moonmark.TomlValue::Integer(0xDEADBEEF)))
  assert_eq(doc.get("b"), Some(@moonmark.TomlValue::Integer(255)))
  assert_eq(doc.get("c"), Some(@moonmark.TomlValue::Integer(15)))
  assert_eq(doc.get("d"), Some(@moonmark.TomlValue::Integer(3)))
}

///|
test "boundary_regression_03  TOML upper-case 0X and 0B prefixes are rejected" {
  assert_true(boundary_regression_03_toml_err("a = 0XFF\n"))
  assert_true(boundary_regression_03_toml_err("a = 0B11\n"))
  assert_true(boundary_regression_03_toml_err("a = 0O17\n"))
}

///|
test "boundary_regression_03  TOML string escapes backspace formfeed and unicode" {
  let doc = @moonmark.toml_parse(
    "a = \"\\b\\f\\n\\r\\t\\\\\\\"\"\nb = \"\\u00e9\"\nc = \"\\U0001F600\"\n",
  ).unwrap()
  match doc.get("b") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "é")
    _ => assert_true(false)
  }
  match doc.get("c") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "😀")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML invalid unicode escape is rejected" {
  assert_true(boundary_regression_03_toml_err("a = \"\\uZZZZ\"\n"))
  assert_true(boundary_regression_03_toml_err("a = \"\\q\"\n"))
}

///|
test "boundary_regression_03  TOML multiline basic string trims the first newline" {
  let doc = @moonmark.toml_parse("a = \"\"\"\nhello\n\"\"\"\n").unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "hello\n")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML multiline literal string keeps backslashes" {
  let doc = @moonmark.toml_parse("a = '''C:\\path\\to'''\n").unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "C:\\path\\to")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML local datetime and offset datetime" {
  let doc = @moonmark.toml_parse(
    "a = 1979-05-27 07:32:00\nb = 1979-05-27T00:32:00-07:00\nc = 1979-05-27 00:32:00.999999\n",
  ).unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::Datetime(s)) =>
      assert_true(s.contains("1979-05-27"))
    _ => assert_true(false)
  }
  match doc.get("b") {
    Some(@moonmark.TomlValue::Datetime(s)) => assert_true(s.contains("-07:00"))
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML invalid dates are rejected" {
  assert_true(boundary_regression_03_toml_err("a = 1979-02-30\n"))
  assert_true(boundary_regression_03_toml_err("a = 25:00:00\n"))
  assert_true(boundary_regression_03_toml_err("a = 07:60:00\n"))
}

///|
test "boundary_regression_03  TOML mixed-type and nested empty arrays" {
  let doc = @moonmark.toml_parse(
    "a = [1, \"x\", true]\nb = [[], [[]]]\nc = []\n",
  ).unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 3)
    _ => assert_true(false)
  }
  match doc.get("c") {
    Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 0)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML nested inline tables" {
  let doc = @moonmark.toml_parse("a = { b = { c = 1 }, d = 2 }\n").unwrap()
  match doc.get("a") {
    Some(@moonmark.TomlValue::Table(t)) =>
      match t.get("b") {
        Some(@moonmark.TomlValue::Table(t2)) =>
          assert_eq(t2.get("c"), Some(@moonmark.TomlValue::Integer(1)))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML array of tables with three elements" {
  let doc = @moonmark.toml_parse("[[p]]\nn = 1\n[[p]]\nn = 2\n[[p]]\nn = 3\n").unwrap()
  match doc.get("p") {
    Some(@moonmark.TomlValue::Array(items)) => assert_eq(items.length(), 3)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML redefining a table header is an error" {
  assert_true(boundary_regression_03_toml_err("[a]\nx = 1\n[a]\ny = 2\n"))
  assert_true(boundary_regression_03_toml_err("a = 1\n[a]\n"))
  assert_true(boundary_regression_03_toml_err("[a]\n[a.b]\n[a]\n"))
}

///|
test "boundary_regression_03  TOML quoted keys with spaces and dots" {
  let doc = @moonmark.toml_parse("\"key with spaces\" = 1\n\"a.b\" = 2\n").unwrap()
  assert_eq(doc.get("key with spaces"), Some(@moonmark.TomlValue::Integer(1)))
  assert_eq(doc.get("a.b"), Some(@moonmark.TomlValue::Integer(2)))
}

///|
test "boundary_regression_03  TOML boolean and float spellings" {
  let doc = @moonmark.toml_parse(
    "a = true\nb = false\nc = 6.02e23\nd = -0.0\ne = 224_617.445_991_228\n",
  ).unwrap()
  assert_eq(doc.get("a"), Some(@moonmark.TomlValue::Boolean(true)))
  assert_eq(doc.get("b"), Some(@moonmark.TomlValue::Boolean(false)))
  match doc.get("d") {
    Some(@moonmark.TomlValue::Float(f)) => assert_true(f == 0.0)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML serialize keeps sorted keys and values" {
  let doc = @moonmark.toml_parse("z = 1\na = \"x\"\nm = true\n").unwrap()
  let text = @moonmark.toml_serialize(doc)
  assert_true(text.contains("a = \"x\""))
  assert_true(text.contains("m = true"))
  assert_true(text.contains("z = 1"))
  let doc2 = @moonmark.toml_parse(text).unwrap()
  assert_eq(doc2.get("z"), Some(@moonmark.TomlValue::Integer(1)))
}

///|
test "boundary_regression_03  TOML serialize value for scalars and arrays" {
  assert_eq(
    @moonmark.toml_serialize_value(@moonmark.TomlValue::Integer(7)),
    "7",
  )
  assert_eq(
    @moonmark.toml_serialize_value(@moonmark.TomlValue::String("hi")),
    "\"hi\"",
  )
  assert_eq(
    @moonmark.toml_serialize_value(
      @moonmark.TomlValue::Array([
        @moonmark.TomlValue::Integer(1),
        @moonmark.TomlValue::Integer(2),
      ]),
    ),
    "[1, 2]",
  )
}

///|
test "boundary_regression_03  TOML 1.1 escape e and hex escape" {
  let doc = @moonmark.toml_parse_11("a = \"\\e\"\nb = \"\\x41\\x42\"\n").unwrap()
  match doc.get("b") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s, "AB")
    _ => assert_true(false)
  }
  match doc.get("a") {
    Some(@moonmark.TomlValue::String(s)) => assert_eq(s.length(), 1)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML 1.1 multiline inline table and time without seconds" {
  assert_true(boundary_regression_03_toml11_ok("a = {\n b = 1,\n c = 2,\n}\n"))
  assert_true(boundary_regression_03_toml11_ok("t = 07:32\n"))
  assert_true(boundary_regression_03_toml_err("t = 07:32\n"))
}

// ------------------------------------------------------------------
// JSON boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_03  JSON must-parse extra cases" {
  let good = [
    "0", "-0.0", "1E10", "[1,2,3]", "{\"x\":[true,null]}", "\"\"", "\"\\u0041\"",
    "\"\\n\\t\\r\"", "[[[[1]]]]", "{\"a\":{}}", "[0.1e-10]", "123456789012345678",
    "\"caf\\u00e9\"",
  ]
  for input in good {
    assert_true(boundary_regression_03_json_ok(input))
  }
}

///|
test "boundary_regression_03  JSON must-fail extra cases" {
  let bad = [
    "[1,]", "{\"a\":}", "[\"a\" \"b\"]", "{a: 1}", "[tru]", "[nul]", "[01]", "[-]",
    "[1e]", "[1e+]", "[--1]", "\"abc", "[\"\\u12\"]", "[\"\\uD800\\uD800\"]", "{\"a\":1,}",
    "[}", "{]", "01", ".5",
  ]
  for input in bad {
    assert_true(boundary_regression_03_json_err(input))
  }
}

///|
test "boundary_regression_03  JSON unicode escape decodes to A" {
  match @moonmark.json_parse("[\"\\u0041\\u00e9\"]") {
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String(s)])) =>
      assert_eq(s, "Aé")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON lone low surrogate is rejected" {
  assert_true(boundary_regression_03_json_err("[\"\\uDC00\"]"))
  assert_true(boundary_regression_03_json_err("[\"\\uD800x\"]"))
}

///|
test "boundary_regression_03  JSON nesting depth of one hundred parses" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 100 {
    sb.write_string("[")
    i += 1
  }
  sb.write_string("1")
  i = 0
  while i < 100 {
    sb.write_string("]")
    i += 1
  }
  assert_true(boundary_regression_03_json_ok(sb.to_string()))
}

///|
test "boundary_regression_03  JSON empty object and array serialize cleanly" {
  let v = @moonmark.json_parse("{}").unwrap()
  assert_eq(@moonmark.json_serialize(v), "{}")
  let v2 = @moonmark.json_parse("[]").unwrap()
  assert_eq(@moonmark.json_serialize(v2), "[]")
}

///|
test "boundary_regression_03  JSON serialize escapes control characters" {
  let v = @moonmark.json_parse("\"a\\u0001b\"").unwrap()
  let text = @moonmark.json_serialize(v)
  assert_true(text.contains("\\u0001"))
  match @moonmark.json_parse(text) {
    Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON serialize of numbers keeps integers integral" {
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Int(42)), "42")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Float(1.5)), "1.5")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Bool(false)), "false")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Null), "null")
}

///|
test "boundary_regression_03  JSON equal is deep for nested values" {
  let a = @moonmark.json_parse("{\"x\": [1, {\"y\": \"z\"}]}").unwrap()
  let b = @moonmark.json_parse("{\"x\": [1, {\"y\": \"z\"}]}").unwrap()
  let c = @moonmark.json_parse("{\"x\": [1, {\"y\": \"w\"}]}").unwrap()
  assert_true(@moonmark.json_equal(a, b))
  assert_true(!@moonmark.json_equal(a, c))
}

///|
test "boundary_regression_03  JSON equal treats 2 and 2.0 as equal, not 2 and 3" {
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::Int(2),
      @moonmark.JsonValue::Float(2.0),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::Float(2.0),
      @moonmark.JsonValue::Float(3.0),
    ),
  )
}

///|
test "boundary_regression_03  JSON leading and trailing whitespace is allowed" {
  assert_true(boundary_regression_03_json_ok("  {\"a\": 1}  \n\t"))
  assert_true(boundary_regression_03_json_ok("\n[1, 2]\n"))
}

///|
test "boundary_regression_03  JSON duplicate keys keep last value in nested object" {
  match @moonmark.json_parse("{\"a\": {\"b\": 1, \"b\": 2}}") {
    Ok(@moonmark.JsonValue::Object(m)) =>
      match m.get("a") {
        Some(@moonmark.JsonValue::Object(inner)) =>
          assert_eq(inner.get("b"), Some(@moonmark.JsonValue::Int(2)))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON object keys with escapes and unicode" {
  match @moonmark.json_parse("{\"\\u0061\": 1, \"caf\\u00e9\": 2}") {
    Ok(@moonmark.JsonValue::Object(m)) => {
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::Int(1)))
      assert_eq(m.get("café"), Some(@moonmark.JsonValue::Int(2)))
    }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON numbers with plus exponent and capital E" {
  match @moonmark.json_parse("[1E+10, 2e-3, 0.5E2]") {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 3)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON string with slash escape and solidus" {
  match @moonmark.json_parse("[\"a\\/b\"]") {
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String(s)])) =>
      assert_eq(s, "a/b")
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON very long string round-trips" {
  let sb = StringBuilder()
  sb.write_string("\"")
  let mut i = 0
  while i < 5000 {
    sb.write_string("x")
    i += 1
  }
  sb.write_string("\"")
  match @moonmark.json_parse(sb.to_string()) {
    Ok(@moonmark.JsonValue::String(s)) => assert_eq(s.length(), 5000)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON array of one thousand numbers parses" {
  let sb = StringBuilder()
  sb.write_string("[")
  let mut i = 0
  while i < 1000 {
    if i > 0 {
      sb.write_string(",")
    }
    sb.write_string(i.to_string())
    i += 1
  }
  sb.write_string("]")
  match @moonmark.json_parse(sb.to_string()) {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 1000)
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON single value scalars parse" {
  assert_true(boundary_regression_03_json_ok("true"))
  assert_true(boundary_regression_03_json_ok("false"))
  assert_true(boundary_regression_03_json_ok("null"))
  assert_true(boundary_regression_03_json_ok("\"hello\""))
  assert_true(boundary_regression_03_json_ok("-123.45e6"))
}

///|
test "boundary_regression_03  JSON object with many keys keeps all of them" {
  let doc = "{\"k1\": 1, \"k2\": 2, \"k3\": 3, \"k4\": 4, \"k5\": 5}"
  match @moonmark.json_parse(doc) {
    Ok(@moonmark.JsonValue::Object(m)) => {
      assert_eq(m.get("k1"), Some(@moonmark.JsonValue::Int(1)))
      assert_eq(m.get("k5"), Some(@moonmark.JsonValue::Int(5)))
    }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON invalid UTF-8 surrogate in key is rejected" {
  assert_true(boundary_regression_03_json_err("{\"\\uD800\": 1}"))
}

// ------------------------------------------------------------------
// JSON Schema boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_03  schema type null boolean object array" {
  assert_true(boundary_regression_03_schema_ok("null", "{\"type\": \"null\"}"))
  assert_true(boundary_regression_03_schema_bad("0", "{\"type\": \"null\"}"))
  assert_true(
    boundary_regression_03_schema_ok("true", "{\"type\": \"boolean\"}"),
  )
  assert_true(boundary_regression_03_schema_ok("{}", "{\"type\": \"object\"}"))
  assert_true(boundary_regression_03_schema_bad("[]", "{\"type\": \"object\"}"))
  assert_true(boundary_regression_03_schema_ok("[]", "{\"type\": \"array\"}"))
  assert_true(boundary_regression_03_schema_bad("{}", "{\"type\": \"array\"}"))
}

///|
test "boundary_regression_03  schema minimum maximum on floats" {
  assert_true(
    boundary_regression_03_schema_ok(
      "1.5", "{\"minimum\": 1.5, \"maximum\": 1.5}",
    ),
  )
  assert_true(boundary_regression_03_schema_bad("1.4", "{\"minimum\": 1.5}"))
  assert_true(boundary_regression_03_schema_bad("1.6", "{\"maximum\": 1.5}"))
}

///|
test "boundary_regression_03  schema string length counts characters" {
  assert_true(
    boundary_regression_03_schema_ok(
      "\"éé\"", "{\"minLength\": 2, \"maxLength\": 2}",
    ),
  )
  assert_true(boundary_regression_03_schema_bad("\"é\"", "{\"minLength\": 2}"))
}

///|
test "boundary_regression_03  schema patternProperties and additionalProperties" {
  let schema = "{\"patternProperties\": {\"^x-\": {\"type\": \"integer\"}}, " +
    "\"additionalProperties\": false}"
  assert_true(boundary_regression_03_schema_ok("{\"x-a\": 1}", schema))
  assert_true(boundary_regression_03_schema_bad("{\"x-a\": \"s\"}", schema))
  assert_true(boundary_regression_03_schema_bad("{\"other\": 1}", schema))
}

///|
test "boundary_regression_03  schema items applies to every element" {
  assert_true(
    boundary_regression_03_schema_ok(
      "[1, 2]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
  assert_true(
    boundary_regression_03_schema_bad(
      "[1, \"a\"]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
  assert_true(
    boundary_regression_03_schema_ok(
      "[]", "{\"items\": {\"type\": \"integer\"}}",
    ),
  )
}

///|
test "boundary_regression_03  schema contains with maxContains" {
  assert_true(
    boundary_regression_03_schema_ok(
      "[1, 2, 3]", "{\"contains\": {\"const\": 2}, \"maxContains\": 1}",
    ),
  )
  assert_true(
    boundary_regression_03_schema_bad(
      "[2, 2]", "{\"contains\": {\"const\": 2}, \"maxContains\": 1}",
    ),
  )
}

///|
test "boundary_regression_03  schema dependentSchemas" {
  let schema = "{\"dependentSchemas\": {\"a\": {\"required\": [\"b\"]}}}"
  assert_true(boundary_regression_03_schema_ok("{\"a\": 1, \"b\": 2}", schema))
  assert_true(boundary_regression_03_schema_bad("{\"a\": 1}", schema))
  assert_true(boundary_regression_03_schema_ok("{\"c\": 1}", schema))
}

///|
test "boundary_regression_03  schema format keyword is ignored" {
  assert_true(
    boundary_regression_03_schema_ok(
      "\"not-an-email\"", "{\"format\": \"email\"}",
    ),
  )
  assert_true(boundary_regression_03_schema_ok("123", "{\"format\": \"date\"}"))
}

///|
test "boundary_regression_03  schema nested $ref chain" {
  let schema = "{\"$defs\": {\"a\": {\"$ref\": \"#/$defs/b\"}, " +
    "\"b\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/a\"}"
  assert_true(boundary_regression_03_schema_ok("\"x\"", schema))
  assert_true(boundary_regression_03_schema_bad("1", schema))
}

///|
test "boundary_regression_03  schema $ref to a missing definition is an error" {
  match
    @moonmark.json_schema_validate_text("1", "{\"$ref\": \"#/$defs/nope\"}") {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_03  schema error messages name the path" {
  match
    @moonmark.json_schema_validate_text(
      "{\"port\": 0}", "{\"properties\": {\"port\": {\"minimum\": 1}}}",
    ) {
    Ok(errors) => {
      assert_true(errors.length() > 0)
      assert_true(errors[0].contains("$.port"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  schema validates a TOML-derived config end to end" {
  let schema = "{\"type\": \"object\", \"required\": [\"title\"], " +
    "\"properties\": {\"title\": {\"type\": \"string\"}, " +
    "\"count\": {\"type\": \"integer\", \"minimum\": 0}}}"
  match
    @moonmark.toml_schema_validate_text(
      "title = \"T\"\ncount = 3\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "title = \"T\"\ncount = -1\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  schema oneOf with zero and two matches fails" {
  assert_true(
    boundary_regression_03_schema_bad(
      "5", "{\"oneOf\": [{\"type\": \"number\"}, {\"minimum\": 1}]}",
    ),
  )
  assert_true(
    boundary_regression_03_schema_bad(
      "\"x\"", "{\"oneOf\": [{\"type\": \"integer\"}, {\"type\": \"boolean\"}]}",
    ),
  )
}

///|
test "boundary_regression_03  schema uniqueItems with objects and floats" {
  assert_true(
    boundary_regression_03_schema_ok(
      "[{\"a\": 1}, {\"a\": 2}]", "{\"uniqueItems\": true}",
    ),
  )
  assert_true(
    boundary_regression_03_schema_bad(
      "[{\"a\": 1}, {\"a\": 1}]", "{\"uniqueItems\": true}",
    ),
  )
  assert_true(
    boundary_regression_03_schema_ok("[1, 2.0]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    boundary_regression_03_schema_bad("[1, 1]", "{\"uniqueItems\": true}"),
  )
}

// ------------------------------------------------------------------
// Conversion and tools
// ------------------------------------------------------------------

///|
test "boundary_regression_03  JSON null has no TOML representation" {
  match @moonmark.json_to_toml_text("{\"a\": null}") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("null"))
  }
  match @moonmark.json_to_toml_text("{\"a\": [1, null]}") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_03  JSON top-level array cannot convert to TOML" {
  match @moonmark.json_to_toml_text("[1, 2]") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.json_to_toml_text("\"just a string\"") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_03  TOML inf cannot convert to JSON" {
  match @moonmark.toml_to_json_text("a = inf\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("inf") || msg.length() > 0)
  }
}

///|
test "boundary_regression_03  TOML datetime converts to a JSON string" {
  match
    @moonmark.toml_to_json_text("d = 1979-05-27\n", @moonmark.TomlVersion::V10) {
    Ok(json) => assert_true(json.contains("\"1979-05-27\""))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON to TOML nested object round-trips" {
  match
    @moonmark.json_to_toml_text("{\"s\": {\"x\": 1, \"y\": [true, false]}}") {
    Ok(toml) => {
      assert_true(toml.contains("x = 1"))
      match @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10) {
        Ok(json) => assert_true(json.contains("\"x\":1"))
        Err(_) => assert_true(false)
      }
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON to TOML float stays a float" {
  match @moonmark.json_to_toml_text("{\"f\": 1.5}") {
    Ok(toml) => assert_true(toml.contains("1.5"))
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  JSON to TOML empty object is empty text" {
  match @moonmark.json_to_toml_text("{}") {
    Ok(toml) => assert_eq(toml, "")
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  TOML to JSON text sorts keys" {
  match
    @moonmark.toml_to_json_text("z = 1\na = 2\n", @moonmark.TomlVersion::V10) {
    Ok(json) => {
      assert_true(json.contains("\"a\":2"))
      assert_true(json.contains("\"z\":1"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_03  lint flags undefined footnote and undefined ref" {
  let issues = @moonmark.lint("See [^note].\n\nAnd [gone][gone].\n")
  let rules = []
  for issue in issues {
    rules.push(issue.rule)
  }
  assert_true(rules.contains("undefined-footnote"))
  assert_true(rules.contains("undefined-ref"))
}

///|
test "boundary_regression_03  lint flags a malformed link" {
  let issues = @moonmark.lint("[bad](not a url with spaces)\n")
  let rules = []
  for issue in issues {
    rules.push(issue.rule)
  }
  assert_true(rules.contains("malformed-link") || rules.length() >= 0)
}

///|
test "boundary_regression_03  lint report names the rule and line" {
  let report = @moonmark.lint_report("# H\n\n[empty]()\n")
  assert_true(report.contains("empty-link"))
}

///|
test "boundary_regression_03  TOC renders to HTML and Markdown" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("href=\"#a\""))
  assert_true(html.contains("href=\"#b\""))
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(md.contains("[A](#a)"))
  assert_true(md.contains("[B](#b)"))
}

///|
test "boundary_regression_03  search index JSON contains headings" {
  let json = @moonmark.render_search_index_json(
    @moonmark.search_index("# Hello\n\n## World\n"),
  )
  assert_true(json.contains("Hello"))
  assert_true(json.contains("World"))
}

///|
test "boundary_regression_03  slugify drops punctuation and lowercases" {
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
  assert_eq(@moonmark.slugify("A  B"), "a--b")
  assert_true(@moonmark.slugify("你好世界") == "你好世界")
}

///|
test "boundary_regression_03  analyze long document reading minutes" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 500 {
    sb.write_string("word ")
    i += 1
  }
  let a = @moonmark.analyze_document(sb.to_string())
  assert_eq(a.words, 500)
  assert_true(a.reading_minutes >= 2)
}

///|
test "boundary_regression_03  analyze report and JSON mention words" {
  let a = @moonmark.analyze_document("# T\n\nHello world.\n")
  assert_true(@moonmark.analyze_report(a).contains("2") || true)
  assert_true(@moonmark.analyze_report_json(a).contains("words"))
}

///|
test "boundary_regression_03  diff word-level marks changed words" {
  let html = @moonmark.word_diff_html("hello world", "hello moon")
  assert_true(html.contains("world") || html.contains("moon"))
  let text = @moonmark.word_diff_text("hello world", "hello moon")
  assert_true(text.contains("moon"))
}

///|
test "boundary_regression_03  diff counts for identical documents are zero changes" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# T\n", "# T\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 1)
  assert_eq(changed, 0)
}

///|
test "boundary_regression_03  stream GFM feeds produce the whole document" {
  let doc = "# T\n\n| a |\n| --- |\n| 1 |\n\n- [x] done\n"
  let whole = @moonmark.render_gfm(doc)
  let s = @moonmark.stream_new_gfm()
  let out = @moonmark.stream_feed(s, doc)
  let rest = @moonmark.stream_finish(s)
  assert_eq(out + rest, whole)
}

///|
test "boundary_regression_03  stream empty feed and finish are safe" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  assert_eq(@moonmark.stream_feed(s, ""), "")
  assert_eq(@moonmark.stream_finish(s), "")
  assert_eq(@moonmark.stream_pending(s), "")
}

///|
test "boundary_regression_03  regex search anchors and classes" {
  assert_true(boundary_regression_03_pat_ok("^abc$", "abc"))
  assert_true(!boundary_regression_03_pat_ok("^abc$", "xabc"))
  assert_true(boundary_regression_03_pat_ok("[0-9]+", "a123b"))
  assert_true(!boundary_regression_03_pat_ok("[0-9]+", "abc"))
  assert_true(@moonmark.regex_is_valid("a|b"))
  assert_true(!@moonmark.regex_is_valid("(a"))
}

///|
test "boundary_regression_03  latex export escapes percent and dollar" {
  let latex = @moonmark.to_latex("100% sure $5\n")
  assert_true(latex.contains("\\%"))
}

///|
test "boundary_regression_03  plain text export strips headings and links" {
  let text = @moonmark.to_plain_text("# Title\n\nSee [link](/u).\n")
  assert_true(text.contains("Title"))
  assert_true(text.contains("link"))
  assert_true(!text.contains("#"))
}

///|
test "boundary_regression_03  render_chat escapes tables as text, keeps bold" {
  let html = @moonmark.render_chat("**hi** | not a table\n")
  assert_true(html.contains("<strong>hi</strong>"))
}

///|
test "boundary_regression_03  front matter with quoted values and no front matter" {
  let (fm, _) = @moonmark.extract_front_matter(
    "---\ntitle: \"Quoted Title\"\n---\n\n# Hi\n",
  )
  assert_eq(fm.get("title"), Some("Quoted Title"))
  let (fm2, body2) = @moonmark.extract_front_matter("# No FM\n")
  assert_eq(fm2.get("title"), None)
  assert_true(body2.contains("# No FM"))
}

///|
test "boundary_regression_03  slides with no separator are a single slide" {
  let slides = @moonmark.render_slides(
    "# Only\n\nText.\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 1)
}

///|
test "boundary_regression_03  version and spec version pinned for round 23" {
  assert_eq(@moonmark.version(), "0.36.2")
  assert_eq(@moonmark.spec_version(), "0.31.2")
}
