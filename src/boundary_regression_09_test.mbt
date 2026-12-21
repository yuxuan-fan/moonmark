///|
/// Tests (small round): push the suite past 1500 by
/// adding boundary / regression tests across every module —
/// Markdown, GFM, TOML (1.0 + 1.1), JSON, JSON Schema,
/// JSON<->TOML conversion, and the small tools (lint, TOC,
/// export, diff, analysis, streaming, highlight, regex, site).
/// No parser changes here; every test pins current
/// behaviour so a later regression is caught.
/// Run `moon test` to execute.
fn boundary_regression_09_md(s : String) -> String {
  @moonmark.render(s)
}

///|
fn boundary_regression_09_gfm(s : String) -> String {
  @moonmark.render_gfm(s)
}

///|
fn boundary_regression_09_opts(
  tables : Bool,
  strike : Bool,
  tasks : Bool,
  autos : Bool,
  footnotes : Bool,
  tagfilter : Bool,
  highlight : Bool,
  deflists : Bool,
  sub : Bool,
  sup : Bool,
  math : Bool,
) -> @moonmark.Options {
  @moonmark.Options::{
    gfm: true,
    tables,
    strikethrough: strike,
    task_lists: tasks,
    autolinks: autos,
    footnotes,
    tagfilter,
    highlight,
    definition_lists: deflists,
    subscript: sub,
    superscript: sup,
    math,
  }
}

///|
fn boundary_regression_09_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_09_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_09_toml_json(s : String) -> String {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(j) => j
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_09_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_09_json_text(s : String) -> String {
  match @moonmark.json_parse(s) {
    Ok(v) => @moonmark.json_serialize(v)
    Err(e) => "ERR:" + e
  }
}

///|
fn boundary_regression_09_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_09_schema_errs(
  value : String,
  schema : String,
) -> Array[String] {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors
    Err(e) => [e]
  }
}

// ---------------------------------------------------------------------
// Markdown boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 md: two paragraphs and trailing newline handling" {
  assert_eq(boundary_regression_09_md("a\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
  assert_eq(boundary_regression_09_md("a\n\nb"), "<p>a</p>\n<p>b</p>\n")
  assert_eq(boundary_regression_09_md("a"), "<p>a</p>\n")
  assert_eq(boundary_regression_09_md("a\n\n\n\nb\n"), "<p>a</p>\n<p>b</p>\n")
}

///|
test "boundary_regression_09 md: emphasis and strong exact output" {
  assert_eq(boundary_regression_09_md("*a*\n"), "<p><em>a</em></p>\n")
  assert_eq(boundary_regression_09_md("**a**\n"), "<p><strong>a</strong></p>\n")
  assert_eq(boundary_regression_09_md("_a_\n"), "<p><em>a</em></p>\n")
  assert_eq(boundary_regression_09_md("__a__\n"), "<p><strong>a</strong></p>\n")
  assert_eq(boundary_regression_09_md("a_b\n"), "<p>a_b</p>\n")
}

///|
test "boundary_regression_09 md: nested emphasis keeps both levels" {
  let html = boundary_regression_09_md("*a **b** c*\n")
  assert_true(html.contains("<em>"))
  assert_true(html.contains("<strong>b</strong>"))
  assert_true(
    boundary_regression_09_md("***a***\n").contains("<strong>a</strong>"),
  )
}

///|
test "boundary_regression_09 md: soft break stays a newline inside a paragraph" {
  assert_eq(boundary_regression_09_md("a\nb\n"), "<p>a\nb</p>\n")
  assert_eq(boundary_regression_09_md("a\nb\nc\n"), "<p>a\nb\nc</p>\n")
}

///|
test "boundary_regression_09 md: backslash escapes punctuation" {
  assert_eq(boundary_regression_09_md("\\*a\\*\n"), "<p>*a*</p>\n")
  assert_eq(
    boundary_regression_09_md("\\[not a link\\]\n"),
    "<p>[not a link]</p>\n",
  )
  assert_eq(boundary_regression_09_md("a \\& b\n"), "<p>a &amp; b</p>\n")
}

///|
test "boundary_regression_09 md: ampersand and angle brackets are escaped" {
  assert_eq(boundary_regression_09_md("a & b\n"), "<p>a &amp; b</p>\n")
  assert_eq(boundary_regression_09_md("a < b\n"), "<p>a &lt; b</p>\n")
  assert_eq(boundary_regression_09_md("a > b\n"), "<p>a &gt; b</p>\n")
}

///|
test "boundary_regression_09 md: setext h2 under text with trailing dashes" {
  assert_eq(boundary_regression_09_md("Hi\n---\n"), "<h2>Hi</h2>\n")
  assert_eq(boundary_regression_09_md("Hi\n--\n"), "<h2>Hi</h2>\n")
  assert_eq(boundary_regression_09_md("Hi\n===\n"), "<h1>Hi</h1>\n")
}

///|
test "boundary_regression_09 md: heading levels one to six" {
  assert_eq(boundary_regression_09_md("# a\n"), "<h1>a</h1>\n")
  assert_eq(boundary_regression_09_md("### a\n"), "<h3>a</h3>\n")
  assert_eq(boundary_regression_09_md("###### a\n"), "<h6>a</h6>\n")
  assert_eq(boundary_regression_09_md("####### a\n"), "<p>####### a</p>\n")
}

///|
test "boundary_regression_09 md: block quote with a heading inside" {
  let html = boundary_regression_09_md("> # H\n>\n> text\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<h1>H</h1>"))
  assert_true(html.contains("text"))
}

///|
test "boundary_regression_09 md: block quote with a list inside" {
  let html = boundary_regression_09_md("> - a\n> - b\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<li>a</li>"))
  assert_true(html.contains("<li>b</li>"))
}

///|
test "boundary_regression_09 md: unordered list markers all work" {
  assert_true(boundary_regression_09_md("- a\n").contains("<ul>"))
  assert_true(boundary_regression_09_md("* a\n").contains("<ul>"))
  assert_true(boundary_regression_09_md("+ a\n").contains("<ul>"))
  assert_true(boundary_regression_09_md("- a\n+ b\n").contains("<li>a</li>"))
}

///|
test "boundary_regression_09 md: ordered list with parenthesis delimiter" {
  assert_true(boundary_regression_09_md("1) one\n2) two\n").contains("<ol>"))
  assert_true(boundary_regression_09_md("1) one\n").contains("<li>one</li>"))
}

///|
test "boundary_regression_09 md: multi-paragraph list item" {
  let html = boundary_regression_09_md("- a\n\n  b\n")
  assert_true(html.contains("<li>"))
  assert_true(html.contains("<p>a</p>"))
  assert_true(html.contains("b"))
}

///|
test "boundary_regression_09 md: fenced code info string first word wins" {
  assert_true(
    boundary_regression_09_md("``` rust extra\nlet x = 1;\n```\n").contains(
      "<pre><code class=\"language-rust\">",
    ),
  )
  assert_true(
    boundary_regression_09_md("```\nplain\n```\n").contains("<pre><code>plain"),
  )
}

///|
test "boundary_regression_09 md: indented code after a list item" {
  let html = boundary_regression_09_md("- a\n\n      code\n")
  assert_true(html.contains("<pre><code>"))
  assert_true(html.contains("code"))
}

///|
test "boundary_regression_09 md: link with title in single and double quotes" {
  assert_eq(
    boundary_regression_09_md("[a](/u \"t\")\n"),
    "<p><a href=\"/u\" title=\"t\">a</a></p>\n",
  )
  assert_eq(
    boundary_regression_09_md("[a](/u 't')\n"),
    "<p><a href=\"/u\" title=\"t\">a</a></p>\n",
  )
}

///|
test "boundary_regression_09 md: link with empty destination" {
  assert_true(boundary_regression_09_md("[a]()\n").contains("href=\"\""))
  assert_true(boundary_regression_09_md("[a](<>)\n").contains("href=\"\""))
}

///|
test "boundary_regression_09 md: image with title" {
  assert_true(
    boundary_regression_09_md("![alt](img.png \"T\")\n").contains(
      "<img src=\"img.png\" alt=\"alt\" title=\"T\" />",
    ),
  )
}

///|
test "boundary_regression_09 md: shortcut reference link" {
  assert_eq(
    boundary_regression_09_md("[foo]\n\n[foo]: /url\n"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
  assert_eq(
    boundary_regression_09_md("[foo]\n\n[foo]: /url \"Title\"\n"),
    "<p><a href=\"/url\" title=\"Title\">foo</a></p>\n",
  )
}

///|
test "boundary_regression_09 md: reference definition alone renders nothing" {
  assert_eq(boundary_regression_09_md("[foo]: /url\n"), "")
  assert_eq(boundary_regression_09_md("[foo]: /url\n[bar]: /other\n"), "")
}

///|
test "boundary_regression_09 md: code span strips one surrounding space each side" {
  assert_eq(
    boundary_regression_09_md("`  code  `\n"),
    "<p><code> code </code></p>\n",
  )
  assert_eq(
    boundary_regression_09_md("``a ` b``\n"),
    "<p><code>a ` b</code></p>\n",
  )
}

///|
test "boundary_regression_09 md: code span does not parse emphasis inside" {
  assert_eq(
    boundary_regression_09_md("`*not em*`\n"),
    "<p><code>*not em*</code></p>\n",
  )
  assert_eq(
    boundary_regression_09_md("`[not a link](/u)`\n"),
    "<p><code>[not a link](/u)</code></p>\n",
  )
}

///|
test "boundary_regression_09 md: raw HTML inline passes through" {
  assert_true(
    boundary_regression_09_md("a <b>bold</b> c\n").contains("<b>bold</b>"),
  )
  assert_true(
    boundary_regression_09_md("a <span class=\"x\">y</span>\n").contains(
      "class=\"x\"",
    ),
  )
}

///|
test "boundary_regression_09 md: HTML comment inline passes through" {
  assert_true(
    boundary_regression_09_md("a <!-- note --> b\n").contains("<!-- note -->"),
  )
}

///|
test "boundary_regression_09 md: thematic break does not need blank lines around it" {
  assert_eq(boundary_regression_09_md("a\n---\n"), "<h2>a</h2>\n")
  assert_eq(
    boundary_regression_09_md("a\n\n***\n\nb\n"),
    "<p>a</p>\n<hr />\n<p>b</p>\n",
  )
}

///|
test "boundary_regression_09 md: long heading text is preserved whole" {
  let long = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  let html = boundary_regression_09_md("# " + long + "\n")
  assert_true(html.contains(long))
  assert_true(html.has_prefix("<h1>"))
}

///|
test "boundary_regression_09 md: unicode text renders unchanged" {
  assert_eq(
    boundary_regression_09_md("你好世界\n"),
    "<p>你好世界</p>\n",
  )
  assert_eq(
    boundary_regression_09_md("# 中文标题\n"),
    "<h1>中文标题</h1>\n",
  )
  assert_true(
    boundary_regression_09_md("**中文**\n").contains(
      "<strong>中文</strong>",
    ),
  )
}

///|
test "boundary_regression_09 md: tilde strikethrough is literal without GFM" {
  assert_eq(boundary_regression_09_md("~~a~~\n"), "<p>~~a~~</p>\n")
  assert_eq(boundary_regression_09_md("| a | b |\n"), "<p>| a | b |</p>\n")
}

///|
test "boundary_regression_09 md: footnote syntax is literal without GFM" {
  assert_true(boundary_regression_09_md("text[^1]\n").contains("[^1]"))
  // A footnote definition line is consumed even without GFM on.
  assert_eq(boundary_regression_09_md("[^1]: note\n"), "")
}

///|
test "boundary_regression_09 md: render_with_stats counts blocks" {
  let (html, stats) = @moonmark.render_with_stats(
    "# H\n\npara [x](/u) ![i](/p.png)\n",
  )
  assert_true(html.contains("<h1>H</h1>"))
  assert_eq(stats.headings, 1)
  assert_eq(stats.links, 1)
  assert_eq(stats.images, 1)
  assert_true(stats.blocks >= 2)
}

///|
test "boundary_regression_09 md: render_with_stats counts code blocks and list items" {
  let (_, stats) = @moonmark.render_with_stats("```\nx\n```\n\n- a\n- b\n- c\n")
  assert_eq(stats.code_blocks, 1)
  assert_eq(stats.list_items, 3)
}

// ---------------------------------------------------------------------
// GFM boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 gfm: table with header only and no body rows" {
  let html = boundary_regression_09_gfm("| a | b |\n| --- | --- |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<th>a</th>"))
  assert_true(html.contains("<th>b</th>"))
}

///|
test "boundary_regression_09 gfm: table cell with escaped pipe" {
  let html = boundary_regression_09_gfm("| a |\n| --- |\n| x \\| y |\n")
  assert_true(html.contains("x | y"))
  assert_true(!html.contains("x \\| y"))
}

///|
test "boundary_regression_09 gfm: table with inline formatting in cells" {
  let html = boundary_regression_09_gfm("| a |\n| --- |\n| **b** and `c` |\n")
  assert_true(html.contains("<strong>b</strong>"))
  assert_true(html.contains("<code>c</code>"))
}

///|
test "boundary_regression_09 gfm: table without separator is a paragraph" {
  let html = boundary_regression_09_gfm("| a | b |\n| c | d |\n")
  assert_true(!html.contains("<table>"))
  assert_true(html.contains("| a | b |"))
}

///|
test "boundary_regression_09 gfm: table alignment defaults to no align attribute" {
  let html = boundary_regression_09_gfm("| a |\n| --- |\n| 1 |\n")
  assert_true(html.contains("<th>a</th>"))
  assert_true(html.contains("<td>1</td>"))
}

///|
test "boundary_regression_09 gfm: strikethrough unclosed stays literal" {
  assert_true(boundary_regression_09_gfm("~~a\n").contains("~~a"))
  assert_true(boundary_regression_09_gfm("a ~~\n").contains("~~"))
}

///|
test "boundary_regression_09 gfm: single tilde is strikethrough, triple tilde is literal" {
  assert_true(boundary_regression_09_gfm("~a~\n").contains("<del>a</del>"))
  assert_true(boundary_regression_09_gfm("a ~~~b~~~ c\n").contains("~~~b~~~"))
}

///|
test "boundary_regression_09 gfm: task list in an ordered list" {
  let html = boundary_regression_09_gfm("1. [ ] first\n2. [x] second\n")
  assert_true(html.contains("type=\"checkbox\""))
  assert_true(html.contains("checked"))
  assert_true(html.contains("first"))
}

///|
test "boundary_regression_09 gfm: uppercase X task is checked" {
  let html = boundary_regression_09_gfm("- [X] done\n")
  assert_true(html.contains("checked"))
}

///|
test "boundary_regression_09 gfm: bracket text in a paragraph is not a task" {
  let html = boundary_regression_09_gfm("text [x] more\n")
  assert_true(html.contains("[x]"))
  assert_true(!html.contains("checkbox"))
}

///|
test "boundary_regression_09 gfm: footnote with two references to one note" {
  let html = boundary_regression_09_gfm("a[^n] b[^n]\n\n[^n]: the note\n")
  assert_true(html.contains("the note"))
  assert_true(html.contains("fnref") || html.contains("footnote"))
}

///|
test "boundary_regression_09 gfm: undefined footnote stays literal" {
  let html = boundary_regression_09_gfm("text[^missing]\n")
  assert_true(html.contains("[^missing]"))
}

///|
test "boundary_regression_09 gfm: autolink drops trailing punctuation" {
  let html = boundary_regression_09_gfm("see www.example.com.\n")
  assert_true(html.contains("href=\"http://www.example.com\""))
  assert_true(!html.contains("example.com.\""))
}

///|
test "boundary_regression_09 gfm: autolink email with plus tag" {
  assert_true(
    boundary_regression_09_gfm("mail a+b@example.com\n").contains(
      "mailto:a+b@example.com",
    ),
  )
}

///|
test "boundary_regression_09 gfm: autolink does not trigger inside a code span" {
  let html = boundary_regression_09_gfm("`www.example.com`\n")
  assert_true(html.contains("<code>www.example.com</code>"))
  assert_true(!html.contains("<a href"))
}

///|
test "boundary_regression_09 gfm: math inline and display with math option" {
  let opts = boundary_regression_09_opts(
    false, false, false, false, false, false, false, false, false, false, true,
  )
  let inline = @moonmark.render_with_options("$x+1$\n", opts)
  assert_true(inline.contains("x+1"))
  let block = @moonmark.render_with_options("$$\ny = 2\n$$\n", opts)
  assert_true(block.contains("y = 2"))
}

///|
test "boundary_regression_09 gfm: highlight wraps keywords in spans" {
  let opts = boundary_regression_09_opts(
    false, false, false, false, false, false, true, false, false, false, false,
  )
  let html = @moonmark.render_with_options("```rust\nlet x = 1;\n```\n", opts)
  assert_true(html.contains("tok-"))
  assert_true(html.contains("let"))
}

///|
test "boundary_regression_09 gfm: highlight language detection is case-insensitive" {
  assert_eq(@moonmark.highlight_language("Rust"), Some("rust"))
  assert_eq(@moonmark.highlight_language("PY"), Some("python"))
  assert_eq(@moonmark.highlight_language("unknown-lang"), None)
  assert_eq(@moonmark.highlight_language(""), None)
  assert_eq(@moonmark.highlight_languages().length(), 8)
}

///|
test "boundary_regression_09 gfm: tagfilter escapes title and style tags" {
  let opts = boundary_regression_09_opts(
    true, true, true, true, false, true, false, false, false, false, false,
  )
  let html = @moonmark.render_with_options("<title>x</title>\n", opts)
  assert_true(!html.contains("<title>"))
  assert_true(html.contains("&lt;title>"))
}

///|
test "boundary_regression_09 gfm: definition list with two definitions" {
  let opts = boundary_regression_09_opts(
    false, false, false, false, false, false, false, true, false, false, false,
  )
  let html = @moonmark.render_with_options("Term\n:   One\n:   Two\n", opts)
  assert_true(html.contains("Term"))
  assert_true(html.contains("One"))
  assert_true(html.contains("Two"))
}

///|
test "boundary_regression_09 gfm: subscript and superscript off by default" {
  assert_true(boundary_regression_09_md("H~2~O\n").contains("H~2~O"))
  assert_true(boundary_regression_09_md("x^2^\n").contains("x^2^"))
}

// ---------------------------------------------------------------------
// TOML boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 toml: arrays of tables" {
  assert_eq(
    boundary_regression_09_toml_json("[[a]]\nx = 1\n[[a]]\nx = 2\n"),
    "{\"a\":[{\"x\":1},{\"x\":2}]}",
  )
}

///|
test "boundary_regression_09 toml: super-table defined after its sub-table" {
  assert_true(boundary_regression_09_toml_ok("[a.b]\nx = 1\n[a]\ny = 2\n"))
  assert_eq(
    boundary_regression_09_toml_json("[a.b]\nx = 1\n"),
    "{\"a\":{\"b\":{\"x\":1}}}",
  )
}

///|
test "boundary_regression_09 toml: dotted keys inside an inline table" {
  assert_true(boundary_regression_09_toml_ok("a = { b.c = 1 }\n"))
  assert_eq(
    boundary_regression_09_toml_json("a = { b.c = 1 }\n"),
    "{\"a\":{\"b\":{\"c\":1}}}",
  )
}

///|
test "boundary_regression_09 toml: multiline array with comments inside" {
  assert_eq(
    boundary_regression_09_toml_json("a = [\n  1, # one\n  2, # two\n]\n"),
    "{\"a\":[1,2]}",
  )
}

///|
test "boundary_regression_09 toml: string escape sequences" {
  assert_true(
    boundary_regression_09_toml_ok("a = \"\\b\\t\\n\\f\\r\\\"\\\\\"\n"),
  )
  assert_eq(
    boundary_regression_09_toml_json("a = \"\\u00e9\"\n"),
    "{\"a\":\"é\"}",
  )
  assert_eq(
    boundary_regression_09_toml_json("a = \"\\U0001F600\"\n"),
    "{\"a\":\"😀\"}",
  )
}

///|
test "boundary_regression_09 toml: literal string keeps backslashes" {
  assert_eq(
    boundary_regression_09_toml_json("a = 'C:\\\\path'\n"),
    "{\"a\":\"C:\\\\\\\\path\"}",
  )
}

///|
test "boundary_regression_09 toml: float underscores and exponents" {
  assert_true(boundary_regression_09_toml_ok("a = 224_617.445_991_228\n"))
  assert_true(boundary_regression_09_toml_ok("a = 6.626e-34\n"))
  assert_true(boundary_regression_09_toml_ok("a = -1.5e+10\n"))
  assert_true(boundary_regression_09_toml_ok("a = 0.1\n"))
}

///|
test "boundary_regression_09 toml: largest and smallest integers" {
  assert_true(boundary_regression_09_toml_ok("a = 9223372036854775807\n"))
  assert_true(boundary_regression_09_toml_ok("a = -9223372036854775808\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 9223372036854775808\n"))
  assert_true(!boundary_regression_09_toml_ok("a = -9223372036854775809\n"))
}

///|
test "boundary_regression_09 toml: datetime with fractional seconds" {
  assert_true(boundary_regression_09_toml_ok("a = 1979-05-27T07:32:00.999Z\n"))
  assert_true(
    boundary_regression_09_toml_ok("a = 1979-05-27 00:32:00.999999-07:00\n"),
  )
  assert_true(
    boundary_regression_09_toml_ok("a = 1979-05-27T07:32:00.999999999Z\n"),
  )
}

///|
test "boundary_regression_09 toml: invalid calendar values are rejected" {
  assert_true(!boundary_regression_09_toml_ok("a = 1979-13-01\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 1979-02-30\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 25:00:00\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 07:60:00\n"))
}

///|
test "boundary_regression_09 toml: duplicate dotted keys are rejected" {
  assert_true(!boundary_regression_09_toml_ok("a.b = 1\na.b = 2\n"))
  assert_true(!boundary_regression_09_toml_ok("[a]\nb = 1\n[a.b]\n[a.b]\n"))
  assert_true(!boundary_regression_09_toml_ok("a = { b = 1, b = 2 }\n"))
}

///|
test "boundary_regression_09 toml: bare keys reject special characters" {
  assert_true(!boundary_regression_09_toml_ok("a!b = 1\n"))
  assert_true(!boundary_regression_09_toml_ok("a$b = 1\n"))
  assert_true(boundary_regression_09_toml_ok("a-b_c9 = 1\n"))
}

///|
test "boundary_regression_09 toml: number grammar rejects bad underscores" {
  assert_true(!boundary_regression_09_toml_ok("a = 1__2\n"))
  assert_true(!boundary_regression_09_toml_ok("a = _1\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 1_\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 0x_1\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 0x1__2\n"))
}

///|
test "boundary_regression_09 toml: leading zeros are rejected" {
  assert_true(!boundary_regression_09_toml_ok("a = 00\n"))
  assert_true(!boundary_regression_09_toml_ok("a = 0123\n"))
  assert_true(boundary_regression_09_toml_ok("a = 0\n"))
}

///|
test "boundary_regression_09 toml: empty document and comment-only document" {
  assert_eq(boundary_regression_09_toml_json(""), "{}")
  assert_eq(boundary_regression_09_toml_json("# just a comment\n"), "{}")
  assert_eq(boundary_regression_09_toml_json("\n\n"), "{}")
}

///|
test "boundary_regression_09 toml: nested inline tables and arrays of inline tables" {
  assert_eq(
    boundary_regression_09_toml_json("a = [{ b = 1 }, { b = 2 }]\n"),
    "{\"a\":[{\"b\":1},{\"b\":2}]}",
  )
  assert_eq(
    boundary_regression_09_toml_json("a = { b = { c = { d = 1 } } }\n"),
    "{\"a\":{\"b\":{\"c\":{\"d\":1}}}}",
  )
}

///|
test "boundary_regression_09 toml: mixed-type array values" {
  assert_eq(
    boundary_regression_09_toml_json("a = [1, \"x\", true, 1.5]\n"),
    "{\"a\":[1,\"x\",true,1.5]}",
  )
}

///|
test "boundary_regression_09 toml: CRLF line endings" {
  assert_eq(
    boundary_regression_09_toml_json("a = 1\r\nb = 2\r\n"),
    "{\"a\":1,\"b\":2}",
  )
}

///|
test "boundary_regression_09 toml11: nanosecond datetimes" {
  assert_true(
    boundary_regression_09_toml11_ok("a = 1979-05-27T07:32:00.123456789Z\n"),
  )
  assert_true(boundary_regression_09_toml11_ok("a = 1979-05-27T07:32:00.1Z\n"))
}

///|
test "boundary_regression_09 toml11: escape x and multiline inline table trailing comma" {
  assert_true(boundary_regression_09_toml11_ok("a = \"\\xFF\"\n"))
  assert_true(boundary_regression_09_toml11_ok("a = {\n b = 1,\n}\n"))
  assert_true(!boundary_regression_09_toml_ok("a = \"\\xFF\"\n"))
}

// ---------------------------------------------------------------------
// JSON boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 json: duplicate keys keep the last value" {
  assert_eq(boundary_regression_09_json_text("{\"a\":1,\"a\":2}"), "{\"a\":2}")
}

///|
test "boundary_regression_09 json: surrounding whitespace is ignored" {
  assert_eq(boundary_regression_09_json_text("  { \"a\" : 1 }  "), "{\"a\":1}")
  assert_true(boundary_regression_09_json_ok("\n\t[1,\n2]\n"))
}

///|
test "boundary_regression_09 json: all string escapes round-trip" {
  assert_eq(boundary_regression_09_json_text("\"\\u0041\""), "\"A\"")
  assert_eq(boundary_regression_09_json_text("\"\\u00e9\""), "\"é\"")
  assert_true(boundary_regression_09_json_ok("\"\\\"\\\\\\/\\b\\f\\n\\r\\t\""))
}

///|
test "boundary_regression_09 json: trailing garbage is rejected" {
  assert_true(!boundary_regression_09_json_ok("true false"))
  assert_true(!boundary_regression_09_json_ok("nulll"))
  assert_true(!boundary_regression_09_json_ok("{\"a\":1} x"))
  assert_true(!boundary_regression_09_json_ok("[1] [2]"))
}

///|
test "boundary_regression_09 json: nested empties" {
  assert_eq(
    boundary_regression_09_json_text("{\"a\":{},\"b\":[]}"),
    "{\"a\":{},\"b\":[]}",
  )
  assert_eq(
    boundary_regression_09_json_text("[[],{},[[[]]]]"),
    "[[],{},[[[]]]]",
  )
}

///|
test "boundary_regression_09 json: big and small exponents" {
  assert_true(boundary_regression_09_json_ok("1e308"))
  assert_true(boundary_regression_09_json_ok("1e-308"))
  assert_true(boundary_regression_09_json_ok("5e-324"))
  // An exponent that overflows still parses; it serialises as null.
  assert_true(boundary_regression_09_json_ok("1e99999999999999999999"))
  assert_eq(boundary_regression_09_json_text("1e99999999999999999999"), "null")
}

///|
test "boundary_regression_09 json: fifty-deep nesting round-trips" {
  let mut doc = "1"
  let mut i = 0
  while i < 50 {
    doc = "[" + doc + "]"
    i += 1
  }
  assert_true(boundary_regression_09_json_ok(doc))
  assert_eq(boundary_regression_09_json_text(doc), doc)
}

///|
test "boundary_regression_09 json: object key sorting is stable across parses" {
  assert_eq(
    boundary_regression_09_json_text("{\"z\":1,\"m\":2,\"a\":3}"),
    "{\"a\":3,\"m\":2,\"z\":1}",
  )
  assert_eq(
    boundary_regression_09_json_text("{\"b\":{\"d\":1,\"c\":2}}"),
    "{\"b\":{\"c\":2,\"d\":1}}",
  )
}

///|
test "boundary_regression_09 json: serialize escapes control characters" {
  let once = boundary_regression_09_json_text("\"a\\u0001b\"")
  assert_true(once.contains("\\u0001"))
  assert_eq(boundary_regression_09_json_text(once), once)
}

///|
test "boundary_regression_09 json: numbers keep integer form when integral" {
  assert_eq(boundary_regression_09_json_text("42"), "42")
  assert_eq(boundary_regression_09_json_text("-0"), "0")
  assert_eq(boundary_regression_09_json_text("1000000"), "1000000")
}

///|
test "boundary_regression_09 json: json_equal on nested structures" {
  let a = @moonmark.json_parse("{\"x\":[1,{\"y\":2}]}").unwrap()
  let b = @moonmark.json_parse("{\"x\":[1,{\"y\":2}]}").unwrap()
  assert_true(@moonmark.json_equal(a, b))
  let c = @moonmark.json_parse("{\"x\":[1,{\"y\":3}]}").unwrap()
  assert_true(!@moonmark.json_equal(a, c))
  assert_true(!@moonmark.json_equal(a, @moonmark.json_parse("[1]").unwrap()))
}

///|
test "boundary_regression_09 json: array order matters for equality" {
  let a = @moonmark.json_parse("[1,2]").unwrap()
  let b = @moonmark.json_parse("[2,1]").unwrap()
  assert_true(!@moonmark.json_equal(a, b))
}

///|
test "boundary_regression_09 json: empty string and empty array inputs fail" {
  assert_true(!boundary_regression_09_json_ok(""))
  assert_true(!boundary_regression_09_json_ok(" "))
  assert_true(boundary_regression_09_json_ok("[]"))
  assert_true(boundary_regression_09_json_ok("{}"))
}

///|
test "boundary_regression_09 json: lone surrogates are rejected" {
  assert_true(!boundary_regression_09_json_ok("\"\\ud800\\u0041\""))
  assert_true(!boundary_regression_09_json_ok("\"\\udfff\""))
  assert_true(boundary_regression_09_json_ok("\"\\ud83d\\ude00\""))
}

// ---------------------------------------------------------------------
// JSON Schema boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 schema: pattern keyword" {
  assert_true(
    boundary_regression_09_schema_ok("\"aaa\"", "{\"pattern\": \"^a+$\"}"),
  )
  assert_true(
    !boundary_regression_09_schema_ok("\"ab\"", "{\"pattern\": \"^a+$\"}"),
  )
  assert_true(
    boundary_regression_09_schema_ok("\"a1b2\"", "{\"pattern\": \"[0-9]\"}"),
  )
}

///|
test "boundary_regression_09 schema: prefixItems and items" {
  let schema = "{\"prefixItems\": [{\"type\": \"integer\"}, {\"type\": \"string\"}], \"items\": false}"
  assert_true(boundary_regression_09_schema_ok("[1, \"a\"]", schema))
  assert_true(!boundary_regression_09_schema_ok("[\"a\", \"b\"]", schema))
  assert_true(!boundary_regression_09_schema_ok("[1, \"a\", true]", schema))
}

///|
test "boundary_regression_09 schema: contains and minContains" {
  assert_true(
    boundary_regression_09_schema_ok(
      "[1, 2, 3]", "{\"contains\": {\"const\": 2}}",
    ),
  )
  assert_true(
    !boundary_regression_09_schema_ok(
      "[1, 3]", "{\"contains\": {\"const\": 2}}",
    ),
  )
  assert_true(
    boundary_regression_09_schema_ok(
      "[2, 2, 3]", "{\"contains\": {\"const\": 2}, \"minContains\": 2}",
    ),
  )
  assert_true(
    !boundary_regression_09_schema_ok(
      "[2, 3]", "{\"contains\": {\"const\": 2}, \"minContains\": 2}",
    ),
  )
}

///|
test "boundary_regression_09 schema: dependentRequired" {
  let schema = "{\"dependentRequired\": {\"a\": [\"b\", \"c\"]}}"
  assert_true(
    boundary_regression_09_schema_ok("{\"a\": 1, \"b\": 2, \"c\": 3}", schema),
  )
  assert_true(!boundary_regression_09_schema_ok("{\"a\": 1, \"b\": 2}", schema))
  assert_true(boundary_regression_09_schema_ok("{\"b\": 2}", schema))
}

///|
test "boundary_regression_09 schema: nested properties and error paths" {
  let errs = boundary_regression_09_schema_errs(
    "{\"a\": {\"b\": {\"c\": \"x\"}}}", "{\"properties\": {\"a\": {\"properties\": {\"b\": {\"properties\": {\"c\": {\"type\": \"integer\"}}}}}}}",
  )
  assert_true(errs.length() > 0)
  assert_true(errs[0].contains("$.a.b.c"))
}

///|
test "boundary_regression_09 schema: array items with a failing index" {
  let errs = boundary_regression_09_schema_errs(
    "[1, \"s\", 3]", "{\"items\": {\"type\": \"integer\"}}",
  )
  assert_true(errs.length() > 0)
  assert_true(errs[0].contains("$[1]"))
}

///|
test "boundary_regression_09 schema: additionalProperties as a schema" {
  let schema = "{\"properties\": {\"a\": {}}, \"additionalProperties\": {\"type\": \"integer\"}}"
  assert_true(
    boundary_regression_09_schema_ok("{\"a\": \"x\", \"b\": 2}", schema),
  )
  assert_true(
    !boundary_regression_09_schema_ok("{\"a\": \"x\", \"b\": \"y\"}", schema),
  )
}

///|
test "boundary_regression_09 schema: invalid JSON value or schema is an error" {
  match @moonmark.json_schema_validate_text("not json", "{}") {
    Ok(_) => assert_true(false)
    Err(e) => assert_true(e.contains("not valid JSON"))
  }
  match @moonmark.json_schema_validate_text("1", "also not json") {
    Ok(_) => assert_true(false)
    Err(e) => assert_true(e.contains("not valid JSON"))
  }
}

///|
test "boundary_regression_09 schema: empty schema accepts everything" {
  assert_true(boundary_regression_09_schema_ok("1", "{}"))
  assert_true(boundary_regression_09_schema_ok("\"s\"", "{}"))
  assert_true(boundary_regression_09_schema_ok("{\"a\": [1, 2]}", "{}"))
  assert_true(boundary_regression_09_schema_ok("null", "{}"))
}

///|
test "boundary_regression_09 schema: exclusiveMinimum and exclusiveMaximum as numbers" {
  assert_true(
    boundary_regression_09_schema_ok(
      "6", "{\"exclusiveMinimum\": 5, \"exclusiveMaximum\": 7}",
    ),
  )
  assert_true(
    !boundary_regression_09_schema_ok("5", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(
    !boundary_regression_09_schema_ok("7", "{\"exclusiveMaximum\": 7}"),
  )
}

///|
test "boundary_regression_09 schema: multipleOf with floats" {
  assert_true(boundary_regression_09_schema_ok("7.5", "{\"multipleOf\": 2.5}"))
  assert_true(!boundary_regression_09_schema_ok("7.6", "{\"multipleOf\": 2.5}"))
}

///|
test "boundary_regression_09 schema: minLength counts unicode characters not bytes" {
  assert_true(
    boundary_regression_09_schema_ok("\"中文中\"", "{\"minLength\": 3}"),
  )
  assert_true(
    !boundary_regression_09_schema_ok("\"中文\"", "{\"minLength\": 3}"),
  )
}

// ---------------------------------------------------------------------
// JSON <-> TOML conversion boundaries
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 convert: json nested objects become nested tables" {
  let text = @moonmark.json_to_toml_text(
    "{\"server\": {\"port\": 8080, \"host\": \"x\"}}",
  ).unwrap()
  assert_true(text.contains("[server]"))
  assert_true(text.contains("port = 8080"))
  match @moonmark.toml_parse(text) {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_09 convert: json float values convert" {
  let text = @moonmark.json_to_toml_text("{\"a\": 1.5}").unwrap()
  assert_true(text.contains("a = 1.5"))
}

///|
test "boundary_regression_09 convert: json empty nested object becomes empty table" {
  let text = @moonmark.json_to_toml_text("{\"a\": {}}").unwrap()
  assert_true(text.contains("[a]") || text.contains("a = {}"))
}

///|
test "boundary_regression_09 convert: toml string with quotes survives to JSON" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "a = \"say \\\"hi\\\"\"\n",
      @moonmark.TomlVersion::V10,
    ).unwrap(),
    "{\"a\":\"say \\\"hi\\\"\"}",
  )
}

///|
test "boundary_regression_09 convert: toml array of tables to JSON" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "[[p]]\nx = 1\n[[p]]\nx = 2\n",
      @moonmark.TomlVersion::V10,
    ).unwrap(),
    "{\"p\":[{\"x\":1},{\"x\":2}]}",
  )
}

///|
test "boundary_regression_09 convert: toml boolean and float round-trip through JSON" {
  let back = @moonmark.json_to_toml_text(
    @moonmark.toml_to_json_text(
      "a = true\nb = false\nc = 2.5\nd = -3\n",
      @moonmark.TomlVersion::V10,
    ).unwrap(),
  ).unwrap()
  assert_true(back.contains("a = true"))
  assert_true(back.contains("b = false"))
  assert_true(back.contains("c = 2.5"))
  assert_true(back.contains("d = -3"))
}

// ---------------------------------------------------------------------
// Tools: lint, TOC, export, diff, analysis, streaming, highlight,
// regex, site
// ---------------------------------------------------------------------

///|
test "boundary_regression_09 tools: lint reports line numbers" {
  let issues = @moonmark.lint("# A\n\n### C\n")
  assert_true(issues.length() > 0)
  assert_eq(issues[0].line, 3)
  assert_eq(issues[0].rule, "heading-jump")
}

///|
test "boundary_regression_09 tools: lint_report is a readable string" {
  let report = @moonmark.lint_report("# A\n\n### C\n")
  assert_true(report.contains("heading-jump"))
  assert_true(@moonmark.lint_report("# T\n\nok\n").contains("no issues found"))
}

///|
test "boundary_regression_09 tools: TOC renders to HTML and Markdown" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n")
  assert_eq(entries.length(), 2)
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("href=\"#a\""))
  assert_true(html.contains("B"))
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(md.contains("[A](#a)"))
  assert_true(md.contains("[B](#b)"))
}

///|
test "boundary_regression_09 tools: search index JSON lists headings" {
  let json = @moonmark.render_search_index_json(
    @moonmark.table_of_contents("# Hello\n\n## World\n"),
  )
  assert_true(json.contains("\"Hello\""))
  assert_true(json.contains("\"World\""))
  assert_true(json.has_prefix("["))
}

///|
test "boundary_regression_09 tools: plain-text export of a table and list" {
  let text = @moonmark.to_plain_text(
    "| a | b |\n| - | - |\n| 1 | 2 |\n\n- x\n- y\n",
  )
  assert_true(text.contains("a"))
  assert_true(text.contains("1"))
  assert_true(text.contains("x"))
  assert_true(!text.contains("<table>"))
}

///|
test "boundary_regression_09 tools: latex export of a list and code" {
  let latex = @moonmark.to_latex("- a\n- b\n\n`code`\n")
  assert_true(latex.contains("a"))
  assert_true(latex.contains("b"))
  assert_true(latex.contains("code"))
}

///|
test "boundary_regression_09 tools: diff counts added and removed blocks" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("a\n", "a\n\nb\n"),
  )
  assert_eq(added, 1)
  assert_eq(removed, 0)
  assert_eq(unchanged, 1)
  assert_eq(changed, 0)
}

///|
test "boundary_regression_09 tools: diff report mentions the change" {
  let report = @moonmark.diff_report("# A\n", "# B\n")
  assert_true(report.length() > 0)
  assert_true(report.contains("A") || report.contains("B"))
}

///|
test "boundary_regression_09 tools: analysis report JSON is valid JSON" {
  let json = @moonmark.analyze_report_json(
    @moonmark.analyze_document("# T\n\nword word.\n"),
  )
  assert_true(json.has_prefix("{"))
  assert_true(json.contains("words"))
  match @moonmark.json_parse(json) {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_09 tools: analysis counts heading levels separately" {
  let a = @moonmark.analyze_document("# A\n## B\n## C\n### D\n")
  assert_eq(a.headings, 4)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 2)
  assert_eq(a.h3, 1)
  assert_eq(a.h6, 0)
}

///|
test "boundary_regression_09 tools: streaming feed plus finish equals render" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let first = @moonmark.stream_feed(s, "# Title\n\nfirst para\n\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(first + rest, @moonmark.render("# Title\n\nfirst para\n"))
}

///|
test "boundary_regression_09 tools: streaming holds an unclosed fence until finish" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let fed = @moonmark.stream_feed(s, "```\ncode\n")
  assert_eq(fed, "")
  assert_true(@moonmark.stream_pending(s).contains("code"))
  let done = @moonmark.stream_finish(s)
  assert_true(done.contains("<pre><code>"))
}

///|
test "boundary_regression_09 tools: streaming an empty document yields nothing" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  assert_eq(@moonmark.stream_feed(s, ""), "")
  assert_eq(@moonmark.stream_finish(s), "")
  assert_eq(@moonmark.stream_pending(s), "")
}

///|
test "boundary_regression_09 tools: highlight unknown language is plain escaped code" {
  let html = @moonmark.highlight_code_block("<a>&".to_array(), "brainfuck")
  assert_true(html.contains("&lt;a&gt;"))
  assert_true(html.contains("&amp;"))
  assert_true(!html.contains("tok-"))
}

///|
test "boundary_regression_09 tools: highlight python keywords and strings" {
  let html = @moonmark.highlight_code(
    "def f():\n  return \"x\"\n".to_array(),
    "python",
  )
  assert_true(html.contains("tok-k") || html.contains("tok-s"))
  assert_true(html.contains("def"))
}

///|
test "boundary_regression_09 tools: regex search finds literals and classes" {
  assert_eq(@moonmark.regex_search("hello", "say hello").unwrap(), true)
  assert_eq(@moonmark.regex_search("hello", "goodbye").unwrap(), false)
  assert_eq(@moonmark.regex_search("[0-9]+", "abc123").unwrap(), true)
  assert_eq(@moonmark.regex_search("^abc", "abcdef").unwrap(), true)
  assert_eq(@moonmark.regex_search("z$", "abz").unwrap(), true)
}

///|
test "boundary_regression_09 tools: regex validity rejects a bad pattern" {
  assert_true(@moonmark.regex_is_valid("abc"))
  assert_true(@moonmark.regex_is_valid("[a-z]+"))
  assert_true(!@moonmark.regex_is_valid("["))
  match @moonmark.regex_search("[", "x") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_09 tools: collect_http_links finds links in a document" {
  let links = @moonmark.collect_http_links(
    "[a](https://example.com) and [b](/local)\n",
  )
  assert_true(links.length() >= 1)
  assert_true(links[0].url.contains("example.com"))
}

///|
test "boundary_regression_09 tools: front matter with description becomes a meta tag" {
  let page = @moonmark.render_page(
    "---\ntitle: T\ndescription: D here\n---\n\n# Body\n", "",
  )
  assert_true(page.contains("<title>T</title>"))
  assert_true(page.contains("D here"))
}

///|
test "boundary_regression_09 tools: front matter without a closing fence is not stripped" {
  let (fm, rest) = @moonmark.extract_front_matter("---\ntitle: T\n\n# Body\n")
  assert_eq(fm.length(), 0)
  assert_true(rest.contains("title: T"))
}

///|
test "boundary_regression_09 tools: site render links every page in the nav" {
  let pages = [
    @moonmark.SitePage::{ slug: "a", title: "A", markdown: "# A\n", },
    @moonmark.SitePage::{ slug: "b", title: "B", markdown: "# B\n", },
  ]
  let out = @moonmark.render_site(pages)
  assert_eq(out.length(), 2)
  assert_eq(out[0].0, "a")
  assert_true(out[0].1.contains("b.html"))
  assert_true(out[1].1.contains("a.html"))
}

///|
test "boundary_regression_09 tools: slides skip empty slides" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
}

///|
test "boundary_regression_09 tools: chat renders GFM but escapes script tags" {
  let html = @moonmark.render_chat("~~gone~~ and **bold**\n")
  assert_true(html.contains("<del>gone</del>"))
  assert_true(html.contains("<strong>bold</strong>"))
  // The tag is escaped, so "onclick" survives only as escaped text.
  assert_true(
    @moonmark.render_chat("<b onclick=\"x()\">y</b>\n").contains("&lt;b"),
  )
  assert_true(
    !@moonmark.render_chat("<b onclick=\"x()\">y</b>\n").contains("<b "),
  )
}

///|
test "boundary_regression_09 tools: decode_entities and lookup_entity agree" {
  assert_eq(@moonmark.decode_entities("&amp;"), "&")
  assert_eq(@moonmark.decode_entities("&lt;"), "<")
  assert_eq(@moonmark.lookup_entity("copy"), Some("©"))
  assert_eq(@moonmark.lookup_entity("nosuchentity"), None)
}

///|
test "boundary_regression_09 tools: escape_text_str escapes markup characters" {
  assert_eq(
    @moonmark.escape_text_str("a<b>&\"c\""),
    "a&lt;b&gt;&amp;&quot;c&quot;",
  )
}

///|
test "boundary_regression_09 tools: parse and render_ast round-trip" {
  let (blocks, refs) = @moonmark.parse("# Hi\n\npara\n")
  assert_eq(@moonmark.render_ast(blocks, refs), "<h1>Hi</h1>\n<p>para</p>\n")
}

///|
test "boundary_regression_09 tools: parse_inline_text and render_inline_html round-trip" {
  let nodes = @moonmark.parse_inline_text("a *b* c")
  assert_true(@moonmark.render_inline_html(nodes).contains("<em>b</em>"))
}
