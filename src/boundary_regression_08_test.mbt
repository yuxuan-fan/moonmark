///|
/// Tests: scale the suite past 1400 by adding
/// boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools (lint, TOC,
/// plain-text/LaTeX export, diff, analysis, chat).
/// No parser changes here; every test pins
/// current behaviour so a later regression is caught.
/// Run `moon test` to execute.
fn boundary_regression_08_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_08_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_08_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_08_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_08_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(j) => j
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_08_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_08_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_08_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_08_schema_errs(
  value : String,
  schema : String,
) -> Array[String] {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors
    Err(e) => [e]
  }
}

///|
fn boundary_regression_08_is_err(res : Result[String, String]) -> Bool {
  match res {
    Ok(_) => false
    Err(_) => true
  }
}

// ---------------------------------------------------------------------
// Markdown boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 md: empty and whitespace-only documents" {
  assert_eq(boundary_regression_08_md(""), "")
  assert_eq(boundary_regression_08_md("\n"), "")
  assert_eq(boundary_regression_08_md("   \n\n  \n"), "")
  assert_eq(boundary_regression_08_md(" \t "), "")
}

///|
test "boundary_regression_08 md: CRLF and CR line endings render the same" {
  assert_eq(
    boundary_regression_08_md("# Hi\r\n\r\npara\r\n"),
    "<h1>Hi</h1>\n<p>para</p>\n",
  )
  assert_eq(boundary_regression_08_md("a\r\nb\r\n"), "<p>a\nb</p>\n")
  assert_eq(boundary_regression_08_md("a\rb\r"), "<p>a\nb</p>\n")
}

///|
test "boundary_regression_08 md: seven hashes is a paragraph, not a heading" {
  assert_eq(boundary_regression_08_md("####### x\n"), "<p>####### x</p>\n")
  assert_eq(boundary_regression_08_md("#x\n"), "<p>#x</p>\n")
  // A bare "##" is an empty level-2 heading, not a paragraph.
  assert_eq(boundary_regression_08_md("##\n"), "<h2></h2>\n")
}

///|
test "boundary_regression_08 md: heading with closing hashes and trailing spaces" {
  assert_eq(boundary_regression_08_md("## Hi ##\n"), "<h2>Hi</h2>\n")
  assert_eq(boundary_regression_08_md("## Hi ##   \n"), "<h2>Hi</h2>\n")
  assert_eq(boundary_regression_08_md("# Hi # #\n"), "<h1>Hi #</h1>\n")
}

///|
test "boundary_regression_08 md: setext headings and setext under emphasis" {
  assert_eq(boundary_regression_08_md("Hi\n==\n"), "<h1>Hi</h1>\n")
  assert_eq(boundary_regression_08_md("Hi\n--\n"), "<h2>Hi</h2>\n")
  assert_eq(boundary_regression_08_md("Hi\n===\n"), "<h1>Hi</h1>\n")
  assert_true(boundary_regression_08_md("a *b*\n===\n").contains("<h1>"))
}

///|
test "boundary_regression_08 md: hard break from two trailing spaces" {
  assert_eq(boundary_regression_08_md("a  \nb\n"), "<p>a<br />\nb</p>\n")
  assert_eq(boundary_regression_08_md("a \nb\n"), "<p>a\nb</p>\n")
  assert_true(boundary_regression_08_md("a\\\nb\n").contains("<br />"))
}

///|
test "boundary_regression_08 md: nested block quotes and lazy continuation" {
  let html = boundary_regression_08_md("> > deep\n> still\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("deep"))
  assert_true(html.contains("still"))
  assert_eq(
    boundary_regression_08_md("> a\nb\n"),
    "<blockquote>\n<p>a\nb</p>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_08 md: indented code block needs a blank line after a paragraph" {
  assert_eq(
    boundary_regression_08_md("para\n    code\n"),
    "<p>para\ncode</p>\n",
  )
  assert_eq(
    boundary_regression_08_md("para\n\n    code\n"),
    "<p>para</p>\n<pre><code>code\n</code></pre>\n",
  )
}

///|
test "boundary_regression_08 md: fenced code with info string and tilde fences" {
  assert_true(
    boundary_regression_08_md("```rust\nlet x = 1;\n```\n").contains(
      "<pre><code class=\"language-rust\">",
    ),
  )
  assert_true(
    boundary_regression_08_md("~~~py\nprint(1)\n~~~\n").contains(
      "<pre><code class=\"language-py\">",
    ),
  )
  assert_true(
    boundary_regression_08_md("```\nunclosed\n").contains("<pre><code>unclosed"),
  )
}

///|
test "boundary_regression_08 md: list start numbers and tight vs loose" {
  assert_true(
    boundary_regression_08_md("3. three\n4. four\n").contains(
      "<ol start=\"3\">",
    ),
  )
  assert_true(
    boundary_regression_08_md("0. zero\n").contains("<ol start=\"0\">"),
  )
  assert_true(
    boundary_regression_08_md("- a\n\n- b\n").contains("<li>\n<p>a</p>"),
  )
  assert_true(boundary_regression_08_md("- a\n- b\n").contains("<li>a</li>"))
}

///|
test "boundary_regression_08 md: nested lists keep nesting" {
  let html = boundary_regression_08_md("- a\n  - b\n    - c\n")
  assert_true(html.contains("<li>a"))
  assert_true(html.contains("<li>b"))
  assert_true(html.contains("<li>c</li>"))
}

///|
test "boundary_regression_08 md: link reference definitions are case-insensitive" {
  assert_eq(
    boundary_regression_08_md("[TEXT][Label]\n\n[LABEL]: /url\n"),
    "<p><a href=\"/url\">TEXT</a></p>\n",
  )
  assert_eq(
    boundary_regression_08_md("[a][]\n\n[A]: /u \"t\"\n"),
    "<p><a href=\"/u\" title=\"t\">a</a></p>\n",
  )
}

///|
test "boundary_regression_08 md: first link definition wins" {
  assert_eq(
    boundary_regression_08_md("[a][x]\n\n[x]: /first\n[x]: /second\n"),
    "<p><a href=\"/first\">a</a></p>\n",
  )
}

///|
test "boundary_regression_08 md: image alt text and empty alt" {
  assert_true(
    boundary_regression_08_md("![alt text](img.png)\n").contains(
      "<img src=\"img.png\" alt=\"alt text\" />",
    ),
  )
  assert_true(
    boundary_regression_08_md("![](img.png)\n").contains(
      "<img src=\"img.png\" alt=\"\" />",
    ),
  )
}

///|
test "boundary_regression_08 md: entities named, decimal and hex" {
  // Named entities resolve to the character itself: &copy; -> ©.
  assert_eq(
    boundary_regression_08_md("&amp; &copy; &lt;\n"),
    "<p>&amp; © &lt;</p>\n",
  )
  assert_true(boundary_regression_08_md("&#65; &#x41;\n").contains("A"))
  assert_true(
    boundary_regression_08_md("&nosuchentity;\n").contains("&amp;nosuchentity;"),
  )
}

///|
test "boundary_regression_08 md: code span with backticks inside" {
  assert_eq(
    boundary_regression_08_md("`` `code` ``\n"),
    "<p><code>`code`</code></p>\n",
  )
  assert_eq(boundary_regression_08_md("` a `\n"), "<p><code>a</code></p>\n")
}

///|
test "boundary_regression_08 md: emphasis edges do not over-match" {
  assert_true(
    boundary_regression_08_md("**a**b\n").contains("<strong>a</strong>b"),
  )
  assert_true(boundary_regression_08_md("*a* b\n").contains("<em>a</em>"))
  assert_true(boundary_regression_08_md("a_b_c\n").contains("a_b_c"))
  assert_true(
    boundary_regression_08_md("***a***\n").contains(
      "<em><strong>a</strong></em>",
    ),
  )
}

///|
test "boundary_regression_08 md: autolinks and email" {
  assert_true(
    boundary_regression_08_md("<https://example.com>\n").contains(
      "<a href=\"https://example.com\">https://example.com</a>",
    ),
  )
  assert_true(
    boundary_regression_08_md("<user@example.com>\n").contains(
      "mailto:user@example.com",
    ),
  )
  // "<not a link>" is raw HTML, so it passes through unchanged.
  assert_true(
    boundary_regression_08_md("<not a link>\n").contains("<not a link>"),
  )
}

///|
test "boundary_regression_08 md: raw HTML block types pass through" {
  assert_true(
    boundary_regression_08_md("<div>\nhello\n</div>\n").contains(
      "<div>\nhello\n</div>",
    ),
  )
  assert_true(
    boundary_regression_08_md("<!-- comment -->\n").contains("<!-- comment -->"),
  )
}

///|
test "boundary_regression_08 md: thematic break variants" {
  assert_eq(boundary_regression_08_md("***\n"), "<hr />\n")
  assert_eq(boundary_regression_08_md("___\n"), "<hr />\n")
  assert_eq(boundary_regression_08_md("- - -\n"), "<hr />\n")
  assert_eq(boundary_regression_08_md(" * * * \n"), "<hr />\n")
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 gfm: table alignment classes" {
  let html = boundary_regression_08_gfm(
    "| l | c | r |\n| :--- | :---: | ---: |\n| a | b | c |\n",
  )
  assert_true(html.contains("align=\"left\""))
  assert_true(html.contains("align=\"center\""))
  assert_true(html.contains("align=\"right\""))
}

///|
test "boundary_regression_08 gfm: table row with too few cells still renders" {
  let html = boundary_regression_08_gfm("| a | b |\n| --- | --- |\n| 1 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td>1</td>"))
}

///|
test "boundary_regression_08 gfm: strikethrough with nested emphasis" {
  assert_true(
    boundary_regression_08_gfm("~~*gone*~~\n").contains(
      "<del><em>gone</em></del>",
    ),
  )
  assert_true(boundary_regression_08_gfm("~~a~~b\n").contains("<del>a</del>b"))
}

///|
test "boundary_regression_08 gfm: task lists checked, unchecked and nested" {
  let html = boundary_regression_08_gfm("- [x] done\n- [ ] todo\n  - [x] sub\n")
  assert_true(html.contains("checked"))
  assert_true(html.contains("type=\"checkbox\""))
  assert_true(html.contains("todo"))
}

///|
test "boundary_regression_08 gfm: extended autolink www and email" {
  assert_true(
    boundary_regression_08_gfm("see www.example.com now\n").contains(
      "<a href=\"http://www.example.com\">",
    ),
  )
  assert_true(
    boundary_regression_08_gfm("mail me@example.com\n").contains(
      "mailto:me@example.com",
    ),
  )
}

///|
test "boundary_regression_08 gfm: footnote renders definition and backlink" {
  let html = boundary_regression_08_gfm("text[^1]\n\n[^1]: note here\n")
  assert_true(html.contains("note here"))
  assert_true(html.contains("fnref") || html.contains("footnote"))
}

///|
test "boundary_regression_08 gfm: definition list renders term and definition" {
  let opts = @moonmark.Options::{
    gfm: true,
    tables: false,
    strikethrough: false,
    task_lists: false,
    autolinks: false,
    footnotes: false,
    tagfilter: false,
    highlight: false,
    definition_lists: true,
    subscript: false,
    superscript: false,
    math: false,
  }
  let html = @moonmark.render_with_options("Term\n:   Definition\n", opts)
  assert_true(html.contains("Term"))
  assert_true(html.contains("Definition"))
}

///|
test "boundary_regression_08 gfm: subscript and superscript switches" {
  let opts = @moonmark.Options::{
    gfm: true,
    tables: false,
    strikethrough: false,
    task_lists: false,
    autolinks: false,
    footnotes: false,
    tagfilter: false,
    highlight: false,
    definition_lists: false,
    subscript: true,
    superscript: true,
    math: false,
  }
  let html = @moonmark.render_with_options("H~2~O and x^2^\n", opts)
  assert_true(html.contains("<sub>2</sub>"))
  assert_true(html.contains("<sup>2</sup>"))
}

///|
test "boundary_regression_08 gfm: unclosed math does not swallow the document" {
  let opts = @moonmark.Options::{
    gfm: false,
    tables: false,
    strikethrough: false,
    task_lists: false,
    autolinks: false,
    footnotes: false,
    tagfilter: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: true,
  }
  let html = @moonmark.render_with_options("$$ unclosed\n\nnext para\n", opts)
  assert_true(html.contains("next para"))
  assert_true(
    @moonmark.render_with_options("$x+1$\n", opts).contains("math") ||
    @moonmark.render_with_options("$x+1$\n", opts).contains("x+1"),
  )
}

///|
test "boundary_regression_08 gfm: tagfilter blocks dangerous tags" {
  let opts = @moonmark.Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: false,
    tagfilter: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: false,
  }
  let html = @moonmark.render_with_options("<script>alert(1)</script>\n", opts)
  assert_true(!html.contains("<script>"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 toml: bare, quoted and dotted keys" {
  assert_eq(boundary_regression_08_toml_json("a = 1\n"), "{\"a\":1}")
  assert_eq(boundary_regression_08_toml_json("\"a b\" = 2\n"), "{\"a b\":2}")
  assert_eq(
    boundary_regression_08_toml_json("a.b.c = 3\n"),
    "{\"a\":{\"b\":{\"c\":3}}}",
  )
  assert_eq(
    boundary_regression_08_toml_json("'literal key' = 4\n"),
    "{\"literal key\":4}",
  )
}

///|
test "boundary_regression_08 toml: integer bases and underscores" {
  assert_eq(
    boundary_regression_08_toml_json("a = 0xDEADBEEF\n"),
    "{\"a\":3735928559}",
  )
  assert_eq(boundary_regression_08_toml_json("a = 0o777\n"), "{\"a\":511}")
  assert_eq(boundary_regression_08_toml_json("a = 0b1010\n"), "{\"a\":10}")
  assert_eq(
    boundary_regression_08_toml_json("a = 1_000_000\n"),
    "{\"a\":1000000}",
  )
  assert_eq(
    boundary_regression_08_toml_json("a = -9223372036854775808\n"),
    "{\"a\":-9223372036854775808}",
  )
}

///|
test "boundary_regression_08 toml: integer overflow is rejected" {
  assert_true(!boundary_regression_08_toml_ok("a = 9223372036854775808\n"))
  assert_true(!boundary_regression_08_toml_ok("a = 0xFFFFFFFFFFFFFFFFFF\n"))
}

///|
test "boundary_regression_08 toml: floats, exponents, inf and nan" {
  assert_true(boundary_regression_08_toml_ok("a = 3.14\n"))
  assert_true(boundary_regression_08_toml_ok("a = 1e10\n"))
  assert_true(boundary_regression_08_toml_ok("a = -0.0\n"))
  assert_true(boundary_regression_08_toml_ok("a = inf\n"))
  assert_true(boundary_regression_08_toml_ok("a = -inf\n"))
  assert_true(boundary_regression_08_toml_ok("a = nan\n"))
  assert_true(boundary_regression_08_toml_ok("a = +nan\n"))
}

///|
test "boundary_regression_08 toml: datetimes in all four shapes" {
  assert_true(boundary_regression_08_toml_ok("a = 1979-05-27T07:32:00Z\n"))
  assert_true(boundary_regression_08_toml_ok("a = 1979-05-27 07:32:00+08:00\n"))
  assert_true(boundary_regression_08_toml_ok("a = 1979-05-27\n"))
  assert_true(boundary_regression_08_toml_ok("a = 07:32:00\n"))
  assert_eq(
    boundary_regression_08_toml_json("a = 1979-05-27\n"),
    "{\"a\":\"1979-05-27\"}",
  )
}

///|
test "boundary_regression_08 toml: multiline basic and literal strings" {
  assert_true(boundary_regression_08_toml_ok("a = \"\"\"line1\nline2\"\"\"\n"))
  assert_true(boundary_regression_08_toml_ok("a = '''line1\nline2'''\n"))
  assert_true(
    boundary_regression_08_toml_ok("a = \"\"\"\\\n  continued\"\"\"\n"),
  )
  assert_eq(
    boundary_regression_08_toml_json("a = \"\"\"x\"\"\"\n"),
    "{\"a\":\"x\"}",
  )
}

///|
test "boundary_regression_08 toml: nested arrays and inline tables" {
  assert_eq(
    boundary_regression_08_toml_json("a = [[1, 2], [3]]\n"),
    "{\"a\":[[1,2],[3]]}",
  )
  assert_eq(
    boundary_regression_08_toml_json("a = { b = 1, c = { d = 2 } }\n"),
    "{\"a\":{\"b\":1,\"c\":{\"d\":2}}}",
  )
  assert_eq(boundary_regression_08_toml_json("a = []\n"), "{\"a\":[]}")
  assert_eq(boundary_regression_08_toml_json("a = {}\n"), "{\"a\":{}}")
}

///|
test "boundary_regression_08 toml: duplicate keys and tables are rejected" {
  assert_true(!boundary_regression_08_toml_ok("a = 1\na = 2\n"))
  assert_true(!boundary_regression_08_toml_ok("[t]\na = 1\n[t]\n"))
  assert_true(!boundary_regression_08_toml_ok("a.b = 1\na = 2\n"))
  assert_true(!boundary_regression_08_toml_ok("a = 1\na.b = 2\n"))
}

///|
test "boundary_regression_08 toml: malformed documents are rejected" {
  assert_true(!boundary_regression_08_toml_ok("a = \n"))
  assert_true(!boundary_regression_08_toml_ok("= 1\n"))
  assert_true(!boundary_regression_08_toml_ok("a = 01\n"))
  assert_true(!boundary_regression_08_toml_ok("a = 'unclosed\n"))
  assert_true(!boundary_regression_08_toml_ok("[unclosed\n"))
  assert_true(!boundary_regression_08_toml_ok("a = [1, 2\n"))
}

///|
test "boundary_regression_08 toml: comments and trailing commas" {
  assert_eq(
    boundary_regression_08_toml_json("# comment\na = 1 # trailing\n"),
    "{\"a\":1}",
  )
  assert_eq(boundary_regression_08_toml_json("a = [1, 2,]\n"), "{\"a\":[1,2]}")
  assert_true(boundary_regression_08_toml_ok("a = 1\n# only a comment\n"))
}

///|
test "boundary_regression_08 toml11: escape and multiline inline tables" {
  assert_true(boundary_regression_08_toml11_ok("a = \"\\e\"\n"))
  assert_true(boundary_regression_08_toml11_ok("a = \"\\x41\"\n"))
  assert_true(boundary_regression_08_toml11_ok("a = { b = 1,\n c = 2 }\n"))
  assert_true(
    boundary_regression_08_toml11_ok("a = { b = 1, } # trailing comma\n"),
  )
  assert_true(!boundary_regression_08_toml_ok("a = \"\\e\"\n"))
  assert_true(!boundary_regression_08_toml_ok("a = { b = 1,\n c = 2 }\n"))
}

///|
test "boundary_regression_08 toml11: time without seconds" {
  assert_true(boundary_regression_08_toml11_ok("a = 07:32\n"))
  assert_true(boundary_regression_08_toml11_ok("a = 1979-05-27T07:32Z\n"))
  assert_true(!boundary_regression_08_toml_ok("a = 07:32\n"))
}

///|
test "boundary_regression_08 toml: serialize round-trip preserves values" {
  let cases = [
    "a = 1\nb = \"x\"\n", "a = [1, 2.5, true]\n", "[t]\nx = 1\ny = [\"a\", \"b\"]\n",
    "a = 1979-05-27\n", "a = { b = 1 }\n",
  ]
  for src in cases {
    match @moonmark.toml_parse(src) {
      Ok(table) => {
        let text = @moonmark.toml_serialize(table)
        match @moonmark.toml_parse(text) {
          Ok(table2) =>
            assert_eq(
              @moonmark.toml_serialize(table),
              @moonmark.toml_serialize(table2),
            )
          Err(_) => assert_true(false)
        }
      }
      Err(_) => assert_true(false)
    }
  }
}

///|
test "boundary_regression_08 toml: dotted table redefinition across elements" {
  assert_true(boundary_regression_08_toml_ok("[a.b]\nx = 1\n[a]\ny = 2\n"))
  assert_true(boundary_regression_08_toml_ok("a.b = 1\n[a.c]\nd = 2\n"))
  assert_true(!boundary_regression_08_toml_ok("[a]\n[a.b]\n[a.b]\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 json: top-level scalars and empties" {
  assert_eq(boundary_regression_08_json_text("null"), "null")
  assert_eq(boundary_regression_08_json_text("true"), "true")
  assert_eq(boundary_regression_08_json_text("42"), "42")
  assert_eq(boundary_regression_08_json_text("\"hi\""), "\"hi\"")
  assert_eq(boundary_regression_08_json_text("[]"), "[]")
  assert_eq(boundary_regression_08_json_text("{}"), "{}")
}

///|
test "boundary_regression_08 json: number grammar edges" {
  assert_true(boundary_regression_08_json_ok("-0"))
  assert_true(boundary_regression_08_json_ok("1e10"))
  assert_true(boundary_regression_08_json_ok("1E-10"))
  assert_true(boundary_regression_08_json_ok("0.5"))
  assert_true(boundary_regression_08_json_ok("-123.456e+789"))
  assert_true(!boundary_regression_08_json_ok("01"))
  assert_true(!boundary_regression_08_json_ok("1."))
  assert_true(!boundary_regression_08_json_ok(".5"))
  assert_true(!boundary_regression_08_json_ok("1e"))
  assert_true(!boundary_regression_08_json_ok("+1"))
  assert_true(!boundary_regression_08_json_ok("NaN"))
  assert_true(!boundary_regression_08_json_ok("Infinity"))
}

///|
test "boundary_regression_08 json: unicode escapes and surrogate pairs" {
  assert_eq(boundary_regression_08_json_text("\"中\""), "\"中\"")
  assert_eq(boundary_regression_08_json_text("\"\\u4e2d\""), "\"中\"")
  assert_true(boundary_regression_08_json_ok("\"\\ud83d\\ude00\""))
  assert_true(!boundary_regression_08_json_ok("\"\\ud800\""))
  assert_true(!boundary_regression_08_json_ok("\"\\udc00\""))
  assert_true(!boundary_regression_08_json_ok("\"\\u00zz\""))
}

///|
test "boundary_regression_08 json: structural rejects" {
  assert_true(!boundary_regression_08_json_ok("{\"a\": 1,}"))
  assert_true(!boundary_regression_08_json_ok("[1, 2,]"))
  assert_true(!boundary_regression_08_json_ok("{'a': 1}"))
  assert_true(!boundary_regression_08_json_ok("{\"a\" 1}"))
  assert_true(!boundary_regression_08_json_ok("[1 2]"))
  assert_true(!boundary_regression_08_json_ok("{\"a\": 1"))
  assert_true(!boundary_regression_08_json_ok("tru"))
  assert_true(!boundary_regression_08_json_ok("nul"))
  assert_true(!boundary_regression_08_json_ok("1 2"))
  assert_true(!boundary_regression_08_json_ok(""))
  assert_true(!boundary_regression_08_json_ok("   "))
}

///|
test "boundary_regression_08 json: control characters must be escaped" {
  assert_true(!boundary_regression_08_json_ok("\"a\tb\""))
  assert_true(boundary_regression_08_json_ok("\"a\\tb\""))
  assert_true(boundary_regression_08_json_ok("\"a\\nb\""))
  assert_true(boundary_regression_08_json_ok("\"a\\/b\""))
  assert_true(boundary_regression_08_json_ok("\"a\\\\b\""))
}

///|
test "boundary_regression_08 json: deep nesting is accepted up to the limit" {
  let mut doc = "1"
  let mut i = 0
  while i < 100 {
    doc = "[" + doc + "]"
    i += 1
  }
  assert_true(boundary_regression_08_json_ok(doc))
  assert_eq(boundary_regression_08_json_text(doc), doc)
}

///|
test "boundary_regression_08 json: serialize round-trip is stable" {
  let cases = [
    "{\"b\":1,\"a\":[true,null,\"x\"]}", "[1,2.5,-3e2]", "\"s\\n\\t\"", "{\"nested\":{\"deep\":[{},[]]}}",
  ]
  for src in cases {
    let once = boundary_regression_08_json_text(src)
    assert_true(!once.has_prefix("ERR:"))
    assert_eq(boundary_regression_08_json_text(once), once)
  }
}

///|
test "boundary_regression_08 json: json_serialize sorts object keys" {
  // Serialisation emits keys in sorted order, not input order.
  assert_eq(
    boundary_regression_08_json_text("{\"z\":1,\"a\":2}"),
    "{\"a\":2,\"z\":1}",
  )
}

///|
test "boundary_regression_08 json: json_equal ignores key order" {
  let a = @moonmark.json_parse("{\"x\":1,\"y\":2}").unwrap()
  let b = @moonmark.json_parse("{\"y\":2,\"x\":1}").unwrap()
  assert_true(@moonmark.json_equal(a, b))
  let c = @moonmark.json_parse("{\"x\":1,\"y\":3}").unwrap()
  assert_true(!@moonmark.json_equal(a, c))
  assert_true(
    @moonmark.json_equal(
      @moonmark.json_parse("[1,[2,3]]").unwrap(),
      @moonmark.json_parse("[1,[2,3]]").unwrap(),
    ),
  )
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 schema: type as an array of types" {
  assert_true(
    boundary_regression_08_schema_ok(
      "\"x\"", "{\"type\": [\"string\", \"null\"]}",
    ),
  )
  assert_true(
    boundary_regression_08_schema_ok(
      "null", "{\"type\": [\"string\", \"null\"]}",
    ),
  )
  assert_true(
    !boundary_regression_08_schema_ok("1", "{\"type\": [\"string\", \"null\"]}"),
  )
}

///|
test "boundary_regression_08 schema: enum and const" {
  assert_true(
    boundary_regression_08_schema_ok("\"a\"", "{\"enum\": [\"a\", \"b\", 1]}"),
  )
  assert_true(
    !boundary_regression_08_schema_ok("\"c\"", "{\"enum\": [\"a\", \"b\", 1]}"),
  )
  assert_true(
    boundary_regression_08_schema_ok("{\"x\":1}", "{\"const\": {\"x\":1}}"),
  )
  assert_true(
    !boundary_regression_08_schema_ok("{\"x\":2}", "{\"const\": {\"x\":1}}"),
  )
}

///|
test "boundary_regression_08 schema: numeric bounds are inclusive" {
  assert_true(
    boundary_regression_08_schema_ok("5", "{\"minimum\": 5, \"maximum\": 5}"),
  )
  assert_true(!boundary_regression_08_schema_ok("4.9", "{\"minimum\": 5}"))
  assert_true(!boundary_regression_08_schema_ok("5.1", "{\"maximum\": 5}"))
  assert_true(
    boundary_regression_08_schema_ok("6", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(
    !boundary_regression_08_schema_ok("5", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(boundary_regression_08_schema_ok("5", "{\"multipleOf\": 5}"))
  assert_true(!boundary_regression_08_schema_ok("7", "{\"multipleOf\": 5}"))
}

///|
test "boundary_regression_08 schema: string length counts characters" {
  assert_true(
    boundary_regression_08_schema_ok(
      "\"ab\"", "{\"minLength\": 2, \"maxLength\": 2}",
    ),
  )
  assert_true(!boundary_regression_08_schema_ok("\"a\"", "{\"minLength\": 2}"))
  assert_true(
    boundary_regression_08_schema_ok("\"中文\"", "{\"minLength\": 2}"),
  )
}

///|
test "boundary_regression_08 schema: array and object size bounds" {
  assert_true(
    boundary_regression_08_schema_ok(
      "[1,2]", "{\"minItems\": 2, \"maxItems\": 2}",
    ),
  )
  assert_true(!boundary_regression_08_schema_ok("[1]", "{\"minItems\": 2}"))
  assert_true(
    boundary_regression_08_schema_ok(
      "{\"a\":1}", "{\"minProperties\": 1, \"maxProperties\": 1}",
    ),
  )
  assert_true(!boundary_regression_08_schema_ok("{}", "{\"minProperties\": 1}"))
  assert_true(
    boundary_regression_08_schema_ok("[1,2,1]", "{\"uniqueItems\": false}"),
  )
  assert_true(
    !boundary_regression_08_schema_ok("[1,2,1]", "{\"uniqueItems\": true}"),
  )
}

///|
test "boundary_regression_08 schema: required and additionalProperties" {
  assert_true(
    boundary_regression_08_schema_ok(
      "{\"a\":1,\"b\":2}", "{\"required\": [\"a\"], \"additionalProperties\": false, \"properties\": {\"a\": {}, \"b\": {}}}",
    ),
  )
  assert_true(
    !boundary_regression_08_schema_ok(
      "{\"a\":1,\"c\":2}", "{\"additionalProperties\": false, \"properties\": {\"a\": {}}}",
    ),
  )
  // The required-property error names the property, at path $.
  let req_errs = boundary_regression_08_schema_errs(
    "{\"a\":1}", "{\"required\": [\"b\"]}",
  )
  assert_true(req_errs.length() > 0)
  assert_true(req_errs[0].contains("missing required property"))
  assert_true(req_errs[0].contains("\"b\""))
}

///|
test "boundary_regression_08 schema: combinators allOf anyOf oneOf not" {
  assert_true(
    boundary_regression_08_schema_ok(
      "5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
  assert_true(
    boundary_regression_08_schema_ok(
      "\"x\"", "{\"anyOf\": [{\"type\": \"integer\"}, {\"type\": \"string\"}]}",
    ),
  )
  assert_true(
    !boundary_regression_08_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"number\"}, {\"minimum\": 1}]}",
    ),
  )
  assert_true(
    boundary_regression_08_schema_ok(
      "5", "{\"oneOf\": [{\"type\": \"string\"}, {\"minimum\": 1}]}",
    ),
  )
  assert_true(
    boundary_regression_08_schema_ok("5", "{\"not\": {\"type\": \"string\"}}"),
  )
  assert_true(
    !boundary_regression_08_schema_ok(
      "\"s\"", "{\"not\": {\"type\": \"string\"}}",
    ),
  )
}

///|
test "boundary_regression_08 schema: if-then-else" {
  let schema = "{\"if\": {\"type\": \"integer\"}, \"then\": {\"minimum\": 10}, \"else\": {\"minLength\": 3}}"
  assert_true(boundary_regression_08_schema_ok("20", schema))
  assert_true(!boundary_regression_08_schema_ok("5", schema))
  assert_true(boundary_regression_08_schema_ok("\"abc\"", schema))
  assert_true(!boundary_regression_08_schema_ok("\"ab\"", schema))
}

///|
test "boundary_regression_08 schema: errors name the failing path" {
  let errs = boundary_regression_08_schema_errs(
    "{\"user\": {\"age\": -1}}", "{\"properties\": {\"user\": {\"properties\": {\"age\": {\"minimum\": 0}}}}}",
  )
  assert_true(errs.length() > 0)
  assert_true(errs[0].contains("$.user.age"))
}

///|
test "boundary_regression_08 schema: boolean schemas" {
  assert_true(boundary_regression_08_schema_ok("1", "true"))
  assert_true(!boundary_regression_08_schema_ok("1", "false"))
  assert_true(
    boundary_regression_08_schema_ok(
      "{\"a\": 1}", "{\"properties\": {\"a\": false}}",
    ) ==
    false,
  )
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 convert: json to toml round-trip" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"a\": 1, \"b\": [true, \"x\"]}").unwrap(),
    "a = 1\nb = [true, \"x\"]\n",
  )
  assert_eq(@moonmark.json_to_toml_text("{}").unwrap(), "")
}

///|
test "boundary_regression_08 convert: json null has no TOML representation" {
  assert_true(
    boundary_regression_08_is_err(@moonmark.json_to_toml_text("{\"a\": null}")),
  )
  assert_true(
    boundary_regression_08_is_err(@moonmark.json_to_toml_text("null")),
  )
  assert_true(boundary_regression_08_is_err(@moonmark.json_to_toml_text("[1]")))
}

///|
test "boundary_regression_08 convert: toml datetime becomes a JSON string" {
  assert_eq(
    @moonmark.toml_to_json_text("a = 1979-05-27\n", @moonmark.TomlVersion::V10).unwrap(),
    "{\"a\":\"1979-05-27\"}",
  )
  assert_eq(
    @moonmark.toml_to_json_text("a = 07:32:00\n", @moonmark.TomlVersion::V10).unwrap(),
    "{\"a\":\"07:32:00\"}",
  )
}

///|
test "boundary_regression_08 convert: toml inf cannot become JSON" {
  assert_true(
    boundary_regression_08_is_err(
      @moonmark.toml_to_json_text("a = inf\n", @moonmark.TomlVersion::V10),
    ),
  )
  assert_true(
    boundary_regression_08_is_err(
      @moonmark.toml_to_json_text("a = nan\n", @moonmark.TomlVersion::V10),
    ),
  )
}

///|
test "boundary_regression_08 convert: keys with spaces and dots survive" {
  let text = @moonmark.json_to_toml_text("{\"a b\": 1, \"c.d\": 2}").unwrap()
  assert_true(text.contains("\"a b\""))
  assert_true(text.contains("\"c.d\""))
  match @moonmark.toml_parse(text) {
    Ok(table) => assert_eq(@moonmark.toml_serialize(table), text)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_08 convert: mixed-type arrays convert as-is" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"a\": [1, \"x\", true]}").unwrap(),
    "a = [1, \"x\", true]\n",
  )
}

///|
test "boundary_regression_08 convert: toml to json and back preserves numbers" {
  let back = @moonmark.json_to_toml_text(
    @moonmark.toml_to_json_text(
      "a = 1\nb = 1.5\nc = true\n",
      @moonmark.TomlVersion::V10,
    ).unwrap(),
  ).unwrap()
  assert_true(back.contains("a = 1"))
  assert_true(back.contains("b = 1.5"))
  assert_true(back.contains("c = true"))
}

///|
test "boundary_regression_08 convert: nested tables round-trip through JSON" {
  let json = @moonmark.toml_to_json_text(
    "[server]\nport = 8080\n[server.tls]\nenabled = true\n",
    @moonmark.TomlVersion::V10,
  ).unwrap()
  assert_eq(json, "{\"server\":{\"port\":8080,\"tls\":{\"enabled\":true}}}")
}

// ---------------------------------------------------------------------
// Tools: lint, TOC, export, diff, analysis, chat
// ---------------------------------------------------------------------

///|
test "boundary_regression_08 tools: lint flags empty links and heading jumps" {
  let issues = @moonmark.lint("# A\n\n### C\n\n[text]()\n")
  let rules = []
  for issue in issues {
    rules.push(issue.rule)
  }
  assert_true(rules.contains("heading-jump"))
  assert_true(rules.contains("empty-link"))
}

///|
test "boundary_regression_08 tools: lint flags unclosed fence and undefined ref" {
  // An unclosed fence swallows the rest of the document, so the
  // reference link inside it is never seen: check the two rules
  // on separate inputs.
  let fence_issues = @moonmark.lint("```\ncode\n")
  let fence_rules = []
  for issue in fence_issues {
    fence_rules.push(issue.rule)
  }
  assert_true(fence_rules.contains("unclosed-code-fence"))
  let ref_issues = @moonmark.lint("[a][missing]\n")
  let ref_rules = []
  for issue in ref_issues {
    ref_rules.push(issue.rule)
  }
  assert_true(ref_rules.contains("undefined-ref"))
}

///|
test "boundary_regression_08 tools: lint is quiet on clean input" {
  assert_eq(@moonmark.lint("# Title\n\nSome text.\n").length(), 0)
  assert_eq(@moonmark.lint("").length(), 0)
}

///|
test "boundary_regression_08 tools: TOC duplicate headings get numbered anchors" {
  let entries = @moonmark.table_of_contents("# Same\n\n## Same\n\n# Same\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[0].anchor, "same")
  assert_eq(entries[1].anchor, "same-1")
  assert_eq(entries[2].anchor, "same-2")
}

///|
test "boundary_regression_08 tools: TOC ignores headings in code blocks" {
  let entries = @moonmark.table_of_contents(
    "```\n# Not a heading\n```\n\n# Real\n",
  )
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].text, "Real")
  assert_eq(entries[0].level, 1)
}

///|
test "boundary_regression_08 tools: slugify keeps Chinese and drops punctuation" {
  assert_eq(@moonmark.slugify("Hello World!"), "hello-world")
  assert_eq(@moonmark.slugify("你好世界"), "你好世界")
  assert_eq(@moonmark.slugify("A  B"), "a--b")
}

///|
test "boundary_regression_08 tools: plain-text export strips markup" {
  let text = @moonmark.to_plain_text("# Hi\n\nA *brave* [link](/u).\n")
  assert_true(text.contains("Hi"))
  assert_true(text.contains("brave"))
  assert_true(text.contains("link"))
  assert_true(!text.contains("<h1>"))
  assert_true(!text.contains("<em>"))
}

///|
test "boundary_regression_08 tools: latex export escapes specials" {
  let latex = @moonmark.to_latex("# T & 100%\n\n$x^2$\n")
  assert_true(latex.contains("\\&"))
  assert_true(latex.contains("\\%"))
}

///|
test "boundary_regression_08 tools: diff of identical documents is all unchanged" {
  // diff_documents returns one entry per block, including
  // Unchanged ones: identical input is 0 added / 0 removed /
  // 0 changed / 2 unchanged.
  // Order is (added, removed, unchanged, changed).
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n\nb\n", "a\n\nb\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_eq(unchanged, 2)
  let (a2, _, _, c2) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n", "# B\n"),
  )
  assert_true(a2 + c2 > 0)
}

///|
test "boundary_regression_08 tools: analysis counts words and headings" {
  let a = @moonmark.analyze_document("# Title\n\nHello world foo bar.\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_true(a.words >= 5)
  assert_true(a.reading_minutes >= 1)
  let empty = @moonmark.analyze_document("")
  assert_eq(empty.words, 0)
  assert_eq(empty.headings, 0)
}

///|
test "boundary_regression_08 tools: chat rendering escapes raw HTML" {
  // A paragraph that is only a script tag is dropped entirely
  // by chat rendering (no markup, no text survives).
  let html = @moonmark.render_chat("<script>alert(1)</script> hi\n")
  assert_eq(html, "")
  assert_true(!html.contains("<script>"))
  assert_true(
    @moonmark.render_chat("**bold**\n").contains("<strong>bold</strong>"),
  )
}

///|
test "boundary_regression_08 tools: full page has doctype, title and body" {
  let page = @moonmark.render_page("# Hello\n", "My Title")
  assert_true(page.has_prefix("<!DOCTYPE html>"))
  assert_true(page.contains("<title>My Title</title>"))
  assert_true(page.contains("<h1>Hello</h1>"))
}

///|
test "boundary_regression_08 tools: front matter title wins over the argument" {
  let page = @moonmark.render_page("---\ntitle: FM Title\n---\n\n# Body\n", "")
  assert_true(page.contains("<title>FM Title</title>"))
  assert_true(!page.contains("<title>Body</title>"))
}

///|
test "boundary_regression_08 tools: slides split on thematic breaks" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[0].contains("One"))
  assert_true(slides[1].contains("Two"))
}

///|
test "boundary_regression_08 tools: version and spec version are pinned" {
  assert_eq(@moonmark.version(), "0.35.0")
  assert_eq(@moonmark.spec_version(), "0.31.2")
}
