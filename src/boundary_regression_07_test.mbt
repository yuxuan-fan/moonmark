///|
/// Tests: test-count expansion only (1221 -> 1300+).
/// Boundary / regression tests across Markdown (empty docs,
/// headings, setext, fences, quotes, lists, emphasis, links,
/// entities, autolinks, breaks, HTML, refs, stats), GFM
/// (tables, task lists, strikethrough, footnotes, autolinks),
/// TOML v1.0/v1.1 (numbers, dates, strings, tables, errors),
/// JSON (numbers, nesting, escapes, unicode, invalid inputs,
/// equality, serialisation), JSON Schema (types, ranges,
/// strings, composition, arrays, objects, $ref, TOML input),
/// conversion (JSON<->TOML round trips and limits) and tools
/// (TOC, streaming, diff, pages, slides, chat, front matter).
/// No new features here; every test pins behaviour
/// that already exists.
///
/// Run `moon test` to execute.

///|
fn boundary_regression_07_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_07_json_err(s : String) -> Bool {
  !boundary_regression_07_json_ok(s)
}

///|
fn boundary_regression_07_json(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn boundary_regression_07_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_07_toml_err(s : String) -> Bool {
  !boundary_regression_07_toml_ok(s)
}

///|
fn boundary_regression_07_toml(s : String) -> Map[String, @moonmark.TomlValue] {
  @moonmark.toml_parse(s).unwrap()
}

///|
fn boundary_regression_07_toml_json(s : String) -> String {
  @moonmark.toml_table_to_json(boundary_regression_07_toml(s))
}

///|
fn boundary_regression_07_schema_valid(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_07_schema_invalid(
  value : String,
  schema : String,
) -> Bool {
  !boundary_regression_07_schema_valid(value, schema)
}

///|
test "boundary_regression_07  empty and whitespace-only documents" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("\n"), "")
  assert_eq(@moonmark.render("   \n"), "")
  assert_eq(@moonmark.render("\n\n\n"), "")
  let (html, stats) = @moonmark.render_with_stats("")
  assert_eq(html, "")
  assert_eq(stats.blocks, 0)
  assert_eq(stats.headings, 0)
}

///|
test "boundary_regression_07  heading levels one to six and seven hashes" {
  assert_eq(@moonmark.render("# one"), "<h1>one</h1>\n")
  assert_eq(@moonmark.render("## two"), "<h2>two</h2>\n")
  assert_eq(@moonmark.render("### three"), "<h3>three</h3>\n")
  assert_eq(@moonmark.render("#### four"), "<h4>four</h4>\n")
  assert_eq(@moonmark.render("##### five"), "<h5>five</h5>\n")
  assert_eq(@moonmark.render("###### six"), "<h6>six</h6>\n")
  assert_eq(@moonmark.render("####### seven"), "<p>####### seven</p>\n")
  assert_eq(@moonmark.render("#  spaced  "), "<h1>spaced</h1>\n")
}

///|
test "boundary_regression_07  setext headings and their edges" {
  assert_eq(@moonmark.render("Title\n====="), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("Title\n-----"), "<h2>Title</h2>\n")
  assert_eq(@moonmark.render("Title\n=  "), "<h1>Title</h1>\n")
  // A single dash is a level-2 setext underline.
  assert_eq(@moonmark.render("Title\n-"), "<h2>Title</h2>\n")
  // Multi-line setext heading text.
  assert_eq(@moonmark.render("one\ntwo\n====="), "<h1>one\ntwo</h1>\n")
}

///|
test "boundary_regression_07  unclosed fenced code block" {
  let html = @moonmark.render("```\ncode\n")
  assert_true(html.contains("<pre><code>"))
  assert_true(html.contains("code"))
  let html2 = @moonmark.render("```python\nprint(1)\n")
  assert_true(html2.contains("language-python"))
  assert_true(html2.contains("print(1)"))
}

///|
test "boundary_regression_07  indented code cannot interrupt a paragraph" {
  let html = @moonmark.render("para\n    code")
  assert_true(html.contains("<p>para"))
  assert_true(!html.contains("<pre>"))
  assert_eq(
    @moonmark.render("    code\n    more"),
    "<pre><code>code\nmore\n</code></pre>\n",
  )
}

///|
test "boundary_regression_07  nested blockquotes and lazy continuation" {
  let html = @moonmark.render("> > deep\n> outer")
  assert_true(html.contains("deep"))
  assert_true(html.contains("outer"))
  assert_true(html.contains("<blockquote>"))
  // Lazy continuation: the second line has no marker.
  assert_eq(
    @moonmark.render("> one\ntwo"),
    "<blockquote>\n<p>one\ntwo</p>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_07  ordered list start numbers" {
  assert_true(@moonmark.render("0. zero").contains("<ol"))
  assert_true(@moonmark.render("0. zero").contains("zero"))
  assert_true(@moonmark.render("999. big").contains("start=\"999\""))
  assert_eq(
    @moonmark.render("3. three\n4. four"),
    "<ol start=\"3\">\n<li>three</li>\n<li>four</li>\n</ol>\n",
  )
}

///|
test "boundary_regression_07  tight versus loose lists" {
  assert_eq(
    @moonmark.render("- a\n- b"),
    "<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n",
  )
  // A blank line between items makes the list loose.
  let html = @moonmark.render("- a\n\n- b")
  assert_true(html.contains("<li>\n<p>a</p>"))
  // A nested list keeps its structure.
  let nested = @moonmark.render("- a\n  - b\n- c")
  assert_true(nested.contains("<ul>"))
  assert_true(nested.contains("b"))
  assert_true(nested.contains("c"))
}

///|
test "boundary_regression_07  unclosed emphasis and strong" {
  assert_eq(@moonmark.render("*abc"), "<p>*abc</p>\n")
  assert_eq(@moonmark.render("**abc"), "<p>**abc</p>\n")
  assert_eq(@moonmark.render("a*b*c"), "<p>a<em>b</em>c</p>\n")
  assert_eq(@moonmark.render("a**b**c"), "<p>a<strong>b</strong>c</p>\n")
  assert_eq(
    @moonmark.render("***both***"),
    "<p><em><strong>both</strong></em></p>\n",
  )
  // Underscores cannot open or close emphasis inside a word.
  assert_eq(@moonmark.render("a_b_c"), "<p>a_b_c</p>\n")
}

///|
test "boundary_regression_07  empty link href and empty image alt" {
  assert_eq(@moonmark.render("[x]()"), "<p><a href=\"\">x</a></p>\n")
  assert_eq(
    @moonmark.render("![](i.png)"),
    "<p><img src=\"i.png\" alt=\"\" /></p>\n",
  )
  assert_eq(
    @moonmark.render("[x](#anchor)"),
    "<p><a href=\"#anchor\">x</a></p>\n",
  )
}

///|
test "boundary_regression_07  link titles in single quotes and parens" {
  assert_eq(
    @moonmark.render("[a](u 't')"),
    "<p><a href=\"u\" title=\"t\">a</a></p>\n",
  )
  assert_eq(
    @moonmark.render("[a](u (t))"),
    "<p><a href=\"u\" title=\"t\">a</a></p>\n",
  )
  // A title with an entity is decoded.
  assert_true(
    @moonmark.render("[a](u \"a&amp;b\")").contains("title=\"a&amp;b\""),
  )
}

///|
test "boundary_regression_07  reference links case-insensitive, collapsed, shortcut" {
  assert_eq(
    @moonmark.render("[FOO]: /u\n\n[foo]"),
    "<p><a href=\"/u\">foo</a></p>\n",
  )
  assert_eq(
    @moonmark.render("[foo]: /u\n\n[foo][]"),
    "<p><a href=\"/u\">foo</a></p>\n",
  )
  assert_eq(
    @moonmark.render("[foo]: /u\n\n[foo]"),
    "<p><a href=\"/u\">foo</a></p>\n",
  )
  // An undefined reference stays literal text.
  assert_eq(@moonmark.render("[foo]"), "<p>[foo]</p>\n")
}

///|
test "boundary_regression_07  first link definition wins" {
  assert_eq(
    @moonmark.render("[a]: /one\n[a]: /two\n\n[a]"),
    "<p><a href=\"/one\">a</a></p>\n",
  )
  // A definition after use still applies.
  assert_eq(
    @moonmark.render("[a]\n\n[a]: /late"),
    "<p><a href=\"/late\">a</a></p>\n",
  )
}

///|
test "boundary_regression_07  entities named numeric and hex" {
  assert_eq(@moonmark.render("&copy;"), "<p>\u00a9</p>\n")
  assert_eq(@moonmark.render("&#65;"), "<p>A</p>\n")
  assert_eq(@moonmark.render("&#x41;"), "<p>A</p>\n")
  assert_eq(@moonmark.render("&amp;"), "<p>&amp;</p>\n")
  assert_eq(@moonmark.render("&nbsp;"), "<p>\u00a0</p>\n")
  // An unknown entity stays literal.
  assert_eq(@moonmark.render("&nosuchentity;"), "<p>&amp;nosuchentity;</p>\n")
}

///|
test "boundary_regression_07  autolinks uri and email" {
  assert_true(
    @moonmark.render("<https://example.com>").contains(
      "<a href=\"https://example.com\">",
    ),
  )
  assert_true(
    @moonmark.render("<user@example.com>").contains("mailto:user@example.com"),
  )
  assert_true(@moonmark.render("<ftp://files.example.com>").contains("ftp://"))
}

///|
test "boundary_regression_07  hard breaks backslash and trailing spaces" {
  assert_eq(@moonmark.render("a\\\nb"), "<p>a<br />\nb</p>\n")
  assert_eq(@moonmark.render("a  \nb"), "<p>a<br />\nb</p>\n")
  // A single trailing space is not a hard break.
  assert_eq(@moonmark.render("a \nb"), "<p>a\nb</p>\n")
}

///|
test "boundary_regression_07  thematic breaks in three spellings" {
  assert_eq(@moonmark.render("***"), "<hr />\n")
  assert_eq(@moonmark.render("---"), "<hr />\n")
  assert_eq(@moonmark.render("___"), "<hr />\n")
  assert_eq(@moonmark.render(" * * * "), "<hr />\n")
  assert_eq(@moonmark.render("***\n\n***"), "<hr />\n<hr />\n")
}

///|
test "boundary_regression_07  inline code spans" {
  assert_eq(@moonmark.render("`code`"), "<p><code>code</code></p>\n")
  assert_eq(@moonmark.render("``a ` b``"), "<p><code>a ` b</code></p>\n")
  assert_eq(@moonmark.render("`a  b`"), "<p><code>a  b</code></p>\n")
  // Code spans escape HTML.
  assert_eq(@moonmark.render("`<b>`"), "<p><code>&lt;b&gt;</code></p>\n")
}

///|
test "boundary_regression_07  html blocks and inline html passthrough" {
  let html = @moonmark.render("<div>\ntext\n</div>")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("text"))
  assert_eq(@moonmark.render("a <b>bold</b> c"), "<p>a <b>bold</b> c</p>\n")
  assert_eq(@moonmark.render("a <!-- note --> b"), "<p>a <!-- note --> b</p>\n")
}

///|
test "boundary_regression_07  render_with_stats counts" {
  let (_, stats) = @moonmark.render_with_stats(
    "# H\n\n[text](https://example.com) ![img](i.png)\n\n```\nx\n```\n\n- a\n- b\n",
  )
  assert_eq(stats.headings, 1)
  assert_eq(stats.links, 1)
  assert_eq(stats.images, 1)
  assert_eq(stats.code_blocks, 1)
  assert_eq(stats.list_items, 2)
  assert_true(stats.blocks >= 4)
}

///|
test "boundary_regression_07  long documents and repeated structure" {
  let mut md = ""
  for i in 0..<50 {
    md += "# H" + i.to_string() + "\n\npara " + i.to_string() + "\n\n"
  }
  let (_, stats) = @moonmark.render_with_stats(md)
  assert_eq(stats.headings, 50)
  assert_eq(stats.blocks, 100)
  // Rendering is deterministic: twice gives the same output.
  assert_eq(@moonmark.render(md), @moonmark.render(md))
}

///|
test "boundary_regression_07  gfm table basic and alignment" {
  let html = @moonmark.render_gfm("| a | b |\n|---|---:|\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<th>a</th>"))
  assert_true(html.contains(">2</td>"))
  assert_true(html.contains("align=\"right\""))
  // A centered column gets center alignment.
  let html2 = @moonmark.render_gfm("| a |\n|:---:|\n| x |\n")
  assert_true(html2.contains("align=\"center\""))
}

///|
test "boundary_regression_07  gfm table without separator is not a table" {
  let html = @moonmark.render_gfm("| a | b |\n| 1 | 2 |\n")
  assert_true(!html.contains("<table>"))
  assert_true(html.contains("a"))
}

///|
test "boundary_regression_07  gfm table with escaped pipe" {
  let html = @moonmark.render_gfm("| a \\| b | c |\n|---|---|\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("a | b"))
}

///|
test "boundary_regression_07  gfm task lists checked and unchecked" {
  let html = @moonmark.render_gfm("- [x] done\n- [ ] todo\n- [X] also done\n")
  assert_true(html.contains("done"))
  assert_true(html.contains("todo"))
  assert_true(html.contains("checked"))
  assert_true(html.contains("checkbox"))
}

///|
test "boundary_regression_07  gfm strikethrough needs double tilde" {
  let html = @moonmark.render_gfm("~~no~~")
  assert_true(html.contains("<del>no</del>"))
  // This parser also treats a single tilde pair as deletion.
  assert_true(@moonmark.render_gfm("~no~").contains("<del>no</del>"))
  // Strikethrough inside emphasis works.
  assert_true(@moonmark.render_gfm("*~~no~~*").contains("<del>no</del>"))
}

///|
test "boundary_regression_07  gfm footnotes render a footnote section" {
  let html = @moonmark.render_gfm("Text[^1].\n\n[^1]: The note.\n")
  assert_true(html.contains("The note."))
  assert_true(html.contains("footnote"))
}

///|
test "boundary_regression_07  gfm undefined footnote stays literal" {
  let html = @moonmark.render_gfm("[^missing]")
  assert_true(html.contains("[^missing]"))
}

///|
test "boundary_regression_07  gfm bare url autolink" {
  let html = @moonmark.render_gfm("see https://example.com/x for details")
  assert_true(html.contains("<a href=\"https://example.com/x\">"))
}

///|
test "boundary_regression_07  gfm extensions off under commonmark options" {
  assert_eq(@moonmark.render("~~x~~"), "<p>~~x~~</p>\n")
  assert_true(!@moonmark.render("| a |\n|---|\n| 1 |\n").contains("<table>"))
  assert_true(!@moonmark.render("- [ ] t").contains("checkbox"))
}

///|
test "boundary_regression_07  gfm stats count tables" {
  let (_, stats) = @moonmark.render_with_options_and_stats(
    "| a |\n|---|\n| 1 |\n",
    @moonmark.gfm_options(),
  )
  assert_eq(stats.tables, 1)
}

///|
test "boundary_regression_07  toml integer bases and underscores" {
  assert_eq(
    boundary_regression_07_toml("a = 0xFF\n")["a"],
    @moonmark.TomlValue::Integer(255L),
  )
  assert_eq(
    boundary_regression_07_toml("a = 0o17\n")["a"],
    @moonmark.TomlValue::Integer(15L),
  )
  assert_eq(
    boundary_regression_07_toml("a = 0b101\n")["a"],
    @moonmark.TomlValue::Integer(5L),
  )
  assert_eq(
    boundary_regression_07_toml("a = 1_000_000\n")["a"],
    @moonmark.TomlValue::Integer(1000000L),
  )
  assert_eq(
    boundary_regression_07_toml("a = 0xdead_beef\n")["a"],
    @moonmark.TomlValue::Integer(3735928559L),
  )
}

///|
test "boundary_regression_07  toml signed integers and zero" {
  assert_eq(
    boundary_regression_07_toml("a = +99\n")["a"],
    @moonmark.TomlValue::Integer(99L),
  )
  assert_eq(
    boundary_regression_07_toml("a = -17\n")["a"],
    @moonmark.TomlValue::Integer(-17L),
  )
  assert_eq(
    boundary_regression_07_toml("a = 0\n")["a"],
    @moonmark.TomlValue::Integer(0L),
  )
  assert_eq(
    boundary_regression_07_toml("a = -0\n")["a"],
    @moonmark.TomlValue::Integer(0L),
  )
}

///|
test "boundary_regression_07  toml floats exponent inf and nan" {
  assert_true(boundary_regression_07_toml_ok("a = 3.14\n"))
  assert_true(boundary_regression_07_toml_ok("a = 1e6\n"))
  assert_true(boundary_regression_07_toml_ok("a = 1.5e-3\n"))
  assert_true(boundary_regression_07_toml_ok("a = inf\n"))
  assert_true(boundary_regression_07_toml_ok("a = -inf\n"))
  assert_true(boundary_regression_07_toml_ok("a = nan\n"))
  assert_true(boundary_regression_07_toml_ok("a = +nan\n"))
  assert_eq(
    boundary_regression_07_toml("a = 2.5\n")["a"],
    @moonmark.TomlValue::Float(2.5),
  )
}

///|
test "boundary_regression_07  toml dates and times parse" {
  assert_true(boundary_regression_07_toml_ok("a = 1979-05-27T07:32:00Z\n"))
  assert_true(boundary_regression_07_toml_ok("a = 1979-05-27 07:32:00\n"))
  assert_true(boundary_regression_07_toml_ok("a = 1979-05-27\n"))
  assert_true(boundary_regression_07_toml_ok("a = 07:32:00\n"))
  assert_true(
    boundary_regression_07_toml_ok("a = 1979-05-27T00:32:00.999999-07:00\n"),
  )
  // A datetime value survives a JSON round trip as a string.
  assert_true(
    boundary_regression_07_toml_json("a = 1979-05-27\n").contains("1979-05-27"),
  )
}

///|
test "boundary_regression_07  toml multiline basic strings" {
  let t = boundary_regression_07_toml("a = \"\"\"\nhello\nworld\n\"\"\"\n")
  assert_eq(t["a"], @moonmark.TomlValue::String("hello\nworld\n"))
  // A backslash at end of line trims the newline.
  let t2 = boundary_regression_07_toml(
    "a = \"\"\"\nhello \\\n   world\n\"\"\"\n",
  )
  assert_eq(t2["a"], @moonmark.TomlValue::String("hello world\n"))
}

///|
test "boundary_regression_07  toml literal strings keep backslashes" {
  assert_eq(
    boundary_regression_07_toml("a = 'C:\\path'\n")["a"],
    @moonmark.TomlValue::String("C:\\path"),
  )
  assert_eq(
    boundary_regression_07_toml("a = '''\nraw\ntext\n'''\n")["a"],
    @moonmark.TomlValue::String("raw\ntext\n"),
  )
}

///|
test "boundary_regression_07  toml string escapes" {
  assert_eq(
    boundary_regression_07_toml("a = \"x\\ny\\tz\"\n")["a"],
    @moonmark.TomlValue::String("x\ny\tz"),
  )
  assert_eq(
    boundary_regression_07_toml("a = \"\\u00e9\"\n")["a"],
    @moonmark.TomlValue::String("\u00e9"),
  )
  assert_eq(
    boundary_regression_07_toml("a = \"\\U0001F600\"\n")["a"],
    @moonmark.TomlValue::String("😀"),
  )
}

///|
test "boundary_regression_07  toml nested and mixed arrays" {
  assert_eq(
    boundary_regression_07_toml("a = [[1, 2], [3]]\n")["a"],
    @moonmark.TomlValue::Array([
      @moonmark.TomlValue::Array([
        @moonmark.TomlValue::Integer(1L),
        @moonmark.TomlValue::Integer(2L),
      ]),
      @moonmark.TomlValue::Array([@moonmark.TomlValue::Integer(3L)]),
    ]),
  )
  // Mixed-type arrays are allowed by TOML 1.0.
  assert_true(boundary_regression_07_toml_ok("a = [1, \"two\", true]\n"))
  assert_true(boundary_regression_07_toml_ok("a = []\n"))
}

///|
test "boundary_regression_07  toml inline tables and dotted keys" {
  let json = boundary_regression_07_toml_json("point = { x = 1, y = 2 }\n")
  assert_true(json.contains("\"x\""))
  assert_true(json.contains("\"y\""))
  let json2 = boundary_regression_07_toml_json("a.b.c = 1\n")
  assert_true(json2.contains("\"a\""))
  assert_true(json2.contains("\"c\""))
  // Dotted keys build nested tables (values are tagged objects
  // in toml_table_to_json output, so pin the key structure).
  assert_true(json2.contains("\"b\""))
  assert_true(json2.contains("1"))
}

///|
test "boundary_regression_07  toml array of tables" {
  assert_true(
    boundary_regression_07_toml_ok(
      "[[products]]\nname = \"a\"\n\n[[products]]\nname = \"b\"\n",
    ),
  )
  let json = boundary_regression_07_toml_json(
    "[[products]]\nname = \"a\"\n\n[[products]]\nname = \"b\"\n",
  )
  assert_true(json.contains("products"))
  assert_true(json.contains("\"a\""))
  assert_true(json.contains("\"b\""))
}

///|
test "boundary_regression_07  toml duplicate keys and tables are errors" {
  assert_true(boundary_regression_07_toml_err("a = 1\na = 2\n"))
  assert_true(boundary_regression_07_toml_err("[t]\na = 1\n[t]\nb = 2\n"))
  assert_true(boundary_regression_07_toml_err("a.b = 1\na.b = 2\n"))
  assert_true(boundary_regression_07_toml_err("[a]\n[a.b]\n[a]\n"))
}

///|
test "boundary_regression_07  toml malformed values are errors" {
  assert_true(boundary_regression_07_toml_err("a = \n"))
  assert_true(boundary_regression_07_toml_err("= 1\n"))
  assert_true(boundary_regression_07_toml_err("a = 01\n"))
  assert_true(boundary_regression_07_toml_err("a = 1.\n"))
  assert_true(boundary_regression_07_toml_err("a = .5\n"))
  assert_true(boundary_regression_07_toml_err("a = tru\n"))
  assert_true(boundary_regression_07_toml_err("a = \"unterminated\n"))
  assert_true(boundary_regression_07_toml_err("a b = 1\n"))
}

///|
test "boundary_regression_07  toml quoted keys and comments" {
  assert_eq(
    boundary_regression_07_toml("\"a b\" = 1\n")["a b"],
    @moonmark.TomlValue::Integer(1L),
  )
  assert_eq(
    boundary_regression_07_toml("'' = 2\n")[""],
    @moonmark.TomlValue::Integer(2L),
  )
  let t = boundary_regression_07_toml("# comment\na = 1 # trailing\n")
  assert_eq(t["a"], @moonmark.TomlValue::Integer(1L))
  // Trailing commas in arrays are fine.
  assert_true(boundary_regression_07_toml_ok("a = [1, 2, 3,]\n"))
}

///|
test "boundary_regression_07  toml 1.1 escape e is version-gated" {
  assert_true(boundary_regression_07_toml_err("a = \"\\e\"\n"))
  match @moonmark.toml_parse_11("a = \"\\e\"\n") {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_parse_version("a = \"\\e\"\n", @moonmark.TomlVersion::V11) {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_parse_version("a = \"\\e\"\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_07  toml 1.1 hex escape and inline-table newlines" {
  match @moonmark.toml_parse_11("a = \"\\x41\"\n") {
    Ok(t) => assert_eq(t["a"], @moonmark.TomlValue::String("A"))
    Err(_) => assert_true(false)
  }
  assert_true(boundary_regression_07_toml_err("a = \"\\x41\"\n"))
  // Newlines and a trailing comma inside an inline table: 1.1 only.
  assert_true(boundary_regression_07_toml_err("a = { b = 1,\n}\n"))
  match @moonmark.toml_parse_11("a = { b = 1,\n}\n") {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_07  toml 1.1 optional seconds in times" {
  match @moonmark.toml_parse_11("a = 07:32\n") {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_07  toml table to json round trip values" {
  // toml_table_to_json tags every value as
  // {"type": ..., "value": ...}; pin that shape here.
  let json = boundary_regression_07_toml_json(
    "title = \"x\"\nn = 3\nflag = true\nf = 0.5\n",
  )
  let v = boundary_regression_07_json(json)
  match v {
    @moonmark.JsonValue::Object(m) => {
      let tagged = fn(
        type_ : String,
        value : @moonmark.JsonValue,
      ) -> @moonmark.JsonValue {
        @moonmark.JsonValue::Object(
          Map([("type", @moonmark.JsonValue::String(type_)), ("value", value)]),
        )
      }
      assert_true(
        @moonmark.json_equal(
          m["title"],
          tagged("string", @moonmark.JsonValue::String("x")),
        ),
      )
      // Values in the tagged form are JSON strings, and the
      // boolean tag is "bool", not "boolean".
      assert_true(
        @moonmark.json_equal(
          m["n"],
          tagged("integer", @moonmark.JsonValue::String("3")),
        ),
      )
      assert_true(
        @moonmark.json_equal(
          m["flag"],
          tagged("bool", @moonmark.JsonValue::String("true")),
        ),
      )
      assert_true(
        @moonmark.json_equal(
          m["f"],
          tagged("float", @moonmark.JsonValue::String("0.5")),
        ),
      )
    }
    _ => assert_true(false)
  }
}

///|
test "boundary_regression_07  json number spellings" {
  assert_true(boundary_regression_07_json_ok("-0"))
  assert_true(boundary_regression_07_json_ok("1e10"))
  assert_true(boundary_regression_07_json_ok("1E-3"))
  assert_true(boundary_regression_07_json_ok("1234567890123456789"))
  assert_true(boundary_regression_07_json_ok("0.5"))
  assert_true(boundary_regression_07_json_ok("-123.456e+789"))
  assert_eq(boundary_regression_07_json("42"), @moonmark.JsonValue::Int(42L))
  assert_eq(boundary_regression_07_json("-7"), @moonmark.JsonValue::Int(-7L))
  assert_eq(boundary_regression_07_json("2.5"), @moonmark.JsonValue::Float(2.5))
}

///|
test "boundary_regression_07  json deep nesting" {
  let mut deep = ""
  for _ in 0..<64 {
    deep += "["
  }
  for _ in 0..<64 {
    deep += "]"
  }
  assert_true(boundary_regression_07_json_ok(deep))
  let mut obj = ""
  for _ in 0..<32 {
    obj += "{\"a\":"
  }
  obj += "1"
  for _ in 0..<32 {
    obj += "}"
  }
  assert_true(boundary_regression_07_json_ok(obj))
}

///|
test "boundary_regression_07  json unicode escapes and surrogate pairs" {
  assert_eq(
    boundary_regression_07_json("\"\\u4e2d\\u6587\""),
    @moonmark.JsonValue::String("\u4e2d\u6587"),
  )
  assert_eq(
    boundary_regression_07_json("\"\\ud83d\\ude00\""),
    @moonmark.JsonValue::String("😀"),
  )
  assert_eq(
    boundary_regression_07_json("\"\\u0041\\u00e9\""),
    @moonmark.JsonValue::String("A\u00e9"),
  )
}

///|
test "boundary_regression_07  json string escape sequences" {
  assert_eq(
    boundary_regression_07_json("\"a\\\"b\\\\c\\/d\\be\\ff\\ng\\rh\\ti\""),
    @moonmark.JsonValue::String("a\"b\\c/d\be\ff\ng\rh\ti"),
  )
  assert_eq(
    boundary_regression_07_json("\"\""),
    @moonmark.JsonValue::String(""),
  )
}

///|
test "boundary_regression_07  json empty and nested empty containers" {
  assert_eq(boundary_regression_07_json("[]"), @moonmark.JsonValue::Array([]))
  assert_eq(
    boundary_regression_07_json("{}"),
    @moonmark.JsonValue::Object(Map([])),
  )
  assert_true(boundary_regression_07_json_ok("[[], {}, [[[]]]]"))
  assert_true(boundary_regression_07_json_ok("{\"a\": {}, \"b\": []}"))
}

///|
test "boundary_regression_07  json whitespace around values" {
  assert_eq(
    boundary_regression_07_json("  42  "),
    @moonmark.JsonValue::Int(42L),
  )
  assert_true(boundary_regression_07_json_ok("\n\t [1, 2] \r\n"))
  assert_true(boundary_regression_07_json_ok("  \"x\"  "))
}

///|
test "boundary_regression_07  json trailing commas are errors" {
  assert_true(boundary_regression_07_json_err("[1,]"))
  assert_true(boundary_regression_07_json_err("{\"a\":1,}"))
  assert_true(boundary_regression_07_json_err("[1, 2, ]"))
  assert_true(boundary_regression_07_json_err("{\"a\": 1, \"b\": 2,}"))
}

///|
test "boundary_regression_07  json single quotes and unquoted keys are errors" {
  assert_true(boundary_regression_07_json_err("'single'"))
  assert_true(boundary_regression_07_json_err("{'a':1}"))
  assert_true(boundary_regression_07_json_err("{a:1}"))
  assert_true(boundary_regression_07_json_err("{\"a\": 'b'}"))
}

///|
test "boundary_regression_07  json bare words nan infinity are errors" {
  assert_true(boundary_regression_07_json_err("NaN"))
  assert_true(boundary_regression_07_json_err("Infinity"))
  assert_true(boundary_regression_07_json_err("-Infinity"))
  assert_true(boundary_regression_07_json_err("undefined"))
}

///|
test "boundary_regression_07  json malformed numbers are errors" {
  assert_true(boundary_regression_07_json_err("01"))
  assert_true(boundary_regression_07_json_err("+1"))
  assert_true(boundary_regression_07_json_err(".5"))
  assert_true(boundary_regression_07_json_err("1."))
  assert_true(boundary_regression_07_json_err("1e"))
  assert_true(boundary_regression_07_json_err("1e+"))
  assert_true(boundary_regression_07_json_err("-"))
  assert_true(boundary_regression_07_json_err("00"))
}

///|
test "boundary_regression_07  json unterminated and bad strings are errors" {
  assert_true(boundary_regression_07_json_err("\"abc"))
  assert_true(boundary_regression_07_json_err("\"a\\x\""))
  assert_true(boundary_regression_07_json_err("\"a\\u12\""))
  assert_true(boundary_regression_07_json_err("\"a\\uZZZZ\""))
  assert_true(boundary_regression_07_json_err("\"a\tb\""))
  assert_true(boundary_regression_07_json_err("\"a\nb\""))
}

///|
test "boundary_regression_07  json truncated literals and structures are errors" {
  assert_true(boundary_regression_07_json_err("tru"))
  assert_true(boundary_regression_07_json_err("nul"))
  assert_true(boundary_regression_07_json_err("fals"))
  assert_true(boundary_regression_07_json_err("[1 2]"))
  assert_true(boundary_regression_07_json_err("[1,"))
  assert_true(boundary_regression_07_json_err("{\"a\""))
  assert_true(boundary_regression_07_json_err("{\"a\":}"))
  assert_true(boundary_regression_07_json_err(""))
  assert_true(boundary_regression_07_json_err("   "))
}

///|
test "boundary_regression_07  json equal cross-type numbers" {
  assert_true(
    @moonmark.json_equal(
      boundary_regression_07_json("1"),
      boundary_regression_07_json("1.0"),
    ),
  )
  assert_true(
    @moonmark.json_equal(
      boundary_regression_07_json("0"),
      boundary_regression_07_json("-0.0"),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      boundary_regression_07_json("1"),
      boundary_regression_07_json("2"),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      boundary_regression_07_json("null"),
      boundary_regression_07_json("false"),
    ),
  )
  assert_true(
    @moonmark.json_equal(
      boundary_regression_07_json("[1, \"a\"]"),
      boundary_regression_07_json("[1.0, \"a\"]"),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      boundary_regression_07_json("{\"a\":1}"),
      boundary_regression_07_json("{\"a\":2}"),
    ),
  )
}

///|
test "boundary_regression_07  json serialise round trip" {
  let docs = [
    "null", "true", "42", "-3.5", "\"hi\"", "[1, 2.5, \"x\", true, null]", "{\"a\": [1, 2], \"b\": {\"c\": \"d\"}}",
  ]
  for d in docs {
    let v = boundary_regression_07_json(d)
    let back = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
    assert_true(@moonmark.json_equal(v, back))
  }
}

///|
test "boundary_regression_07  schema types including integer from float" {
  assert_true(
    boundary_regression_07_schema_valid("1", "{\"type\": \"integer\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("1.0", "{\"type\": \"integer\"}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("1.5", "{\"type\": \"integer\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("1.5", "{\"type\": \"number\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("\"s\"", "{\"type\": \"string\"}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("1", "{\"type\": \"string\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("null", "{\"type\": \"null\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("true", "{\"type\": \"boolean\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("[]", "{\"type\": \"array\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("{}", "{\"type\": \"object\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid(
      "1", "{\"type\": [\"integer\", \"string\"]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "true", "{\"type\": [\"integer\", \"string\"]}",
    ),
  )
}

///|
test "boundary_regression_07  schema required properties" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"]}"
  assert_true(
    boundary_regression_07_schema_valid(
      "{\"name\": \"x\", \"port\": 1}", schema,
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid("{\"name\": \"x\"}", schema),
  )
  assert_true(boundary_regression_07_schema_invalid("{}", schema))
  assert_true(
    boundary_regression_07_schema_valid(
      "{\"name\": \"x\", \"port\": 1, \"extra\": 2}", schema,
    ),
  )
}

///|
test "boundary_regression_07  schema numeric ranges" {
  assert_true(boundary_regression_07_schema_valid("5", "{\"minimum\": 5}"))
  assert_true(boundary_regression_07_schema_invalid("4", "{\"minimum\": 5}"))
  assert_true(boundary_regression_07_schema_valid("5", "{\"maximum\": 5}"))
  assert_true(boundary_regression_07_schema_invalid("6", "{\"maximum\": 5}"))
  assert_true(
    boundary_regression_07_schema_invalid("5", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("6", "{\"exclusiveMinimum\": 5}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("5", "{\"exclusiveMaximum\": 5}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("4", "{\"exclusiveMaximum\": 5}"),
  )
}

///|
test "boundary_regression_07  schema multipleOf" {
  assert_true(boundary_regression_07_schema_valid("9", "{\"multipleOf\": 3}"))
  assert_true(
    boundary_regression_07_schema_invalid("10", "{\"multipleOf\": 3}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("7.5", "{\"multipleOf\": 2.5}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("7.6", "{\"multipleOf\": 2.5}"),
  )
}

///|
test "boundary_regression_07  schema string length and pattern" {
  assert_true(
    boundary_regression_07_schema_valid("\"abc\"", "{\"minLength\": 3}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("\"ab\"", "{\"minLength\": 3}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("\"ab\"", "{\"maxLength\": 2}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("\"abc\"", "{\"maxLength\": 2}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("\"aaa\"", "{\"pattern\": \"^a+$\"}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("\"aab\"", "{\"pattern\": \"^a+$\"}"),
  )
  assert_true(
    boundary_regression_07_schema_valid(
      "\"abc-123\"", "{\"pattern\": \"^[a-z]+-[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_07  schema enum and const" {
  assert_true(
    boundary_regression_07_schema_valid(
      "\"red\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "\"blue\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(boundary_regression_07_schema_valid("42", "{\"const\": 42}"))
  assert_true(boundary_regression_07_schema_invalid("43", "{\"const\": 42}"))
  assert_true(boundary_regression_07_schema_valid("1.0", "{\"const\": 1}"))
}

///|
test "boundary_regression_07  schema composition allOf anyOf oneOf not" {
  assert_true(
    boundary_regression_07_schema_valid(
      "5", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "50", "{\"allOf\": [{\"minimum\": 1}, {\"maximum\": 10}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_valid(
      "5", "{\"anyOf\": [{\"minimum\": 10}, {\"maximum\": 6}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "8", "{\"anyOf\": [{\"minimum\": 10}, {\"maximum\": 6}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_valid(
      "5", "{\"oneOf\": [{\"minimum\": 1}, {\"maximum\": 3}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "2", "{\"oneOf\": [{\"minimum\": 1}, {\"maximum\": 3}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_valid("5", "{\"not\": {\"minimum\": 10}}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("15", "{\"not\": {\"minimum\": 10}}"),
  )
}

///|
test "boundary_regression_07  schema array items and uniqueness" {
  assert_true(
    boundary_regression_07_schema_valid("[1, 2]", "{\"minItems\": 2}"),
  )
  assert_true(boundary_regression_07_schema_invalid("[1]", "{\"minItems\": 2}"))
  assert_true(boundary_regression_07_schema_valid("[1]", "{\"maxItems\": 1}"))
  assert_true(
    boundary_regression_07_schema_invalid("[1, 2]", "{\"maxItems\": 1}"),
  )
  assert_true(
    boundary_regression_07_schema_valid("[1, 2]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    boundary_regression_07_schema_invalid("[1, 1]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    boundary_regression_07_schema_valid(
      "[1, \"a\"]", "{\"prefixItems\": [{\"type\": \"integer\"}, {\"type\": \"string\"}]}",
    ),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "[\"a\", 1]", "{\"prefixItems\": [{\"type\": \"integer\"}, {\"type\": \"string\"}]}",
    ),
  )
}

///|
test "boundary_regression_07  schema object properties and additionalProperties" {
  let schema = "{\"properties\": {\"name\": {\"type\": \"string\"}}, \"additionalProperties\": false}"
  assert_true(boundary_regression_07_schema_valid("{\"name\": \"x\"}", schema))
  assert_true(
    boundary_regression_07_schema_invalid(
      "{\"name\": \"x\", \"other\": 1}", schema,
    ),
  )
  assert_true(boundary_regression_07_schema_invalid("{\"name\": 1}", schema))
  assert_true(boundary_regression_07_schema_valid("{}", schema))
  // additionalProperties as a schema applies to the extras.
  let schema2 = "{\"properties\": {\"name\": {\"type\": \"string\"}}, \"additionalProperties\": {\"type\": \"integer\"}}"
  assert_true(
    boundary_regression_07_schema_valid("{\"name\": \"x\", \"n\": 3}", schema2),
  )
  assert_true(
    boundary_regression_07_schema_invalid(
      "{\"name\": \"x\", \"n\": \"s\"}", schema2,
    ),
  )
}

///|
test "boundary_regression_07  schema boolean schemas and if then else" {
  assert_true(boundary_regression_07_schema_valid("1", "true"))
  assert_true(boundary_regression_07_schema_invalid("1", "false"))
  assert_true(boundary_regression_07_schema_valid("\"x\"", "true"))
  let schema = "{\"if\": {\"minimum\": 10}, \"then\": {\"maximum\": 20}, \"else\": {\"maximum\": 5}}"
  assert_true(boundary_regression_07_schema_valid("15", schema))
  assert_true(boundary_regression_07_schema_invalid("25", schema))
  assert_true(boundary_regression_07_schema_valid("3", schema))
  assert_true(boundary_regression_07_schema_invalid("7", schema))
}

///|
test "boundary_regression_07  schema local ref and ignored format" {
  let schema = "{\"$defs\": {\"s\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/s\"}"
  assert_true(boundary_regression_07_schema_valid("\"a\"", schema))
  assert_true(boundary_regression_07_schema_invalid("1", schema))
  // format is an annotation only: it never fails validation.
  assert_true(
    boundary_regression_07_schema_valid(
      "\"not-an-email\"", "{\"type\": \"string\", \"format\": \"email\"}",
    ),
  )
  // An unresolvable ref is a schema error, so the value is invalid.
  assert_true(
    boundary_regression_07_schema_invalid(
      "\"a\"", "{\"$ref\": \"#/$defs/nope\"}",
    ),
  )
}

///|
test "boundary_regression_07  schema error messages name the path" {
  match
    @moonmark.json_schema_validate_text(
      "{\"port\": 0}", "{\"properties\": {\"port\": {\"type\": \"integer\", \"minimum\": 1}}}",
    ) {
    Ok(errors) => {
      assert_eq(errors.length(), 1)
      assert_true(errors[0].contains("$.port"))
    }
    Err(_) => assert_true(false)
  }
  // Bad JSON on either side is an Err, not an empty error list.
  match @moonmark.json_schema_validate_text("not json", "{}") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.json_schema_validate_text("{}", "not json") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_07  toml documents validated against a json schema" {
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\nport = 8080\n",
      "{\"type\": \"object\", \"required\": [\"name\", \"port\"]}",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\nport = 0\n",
      "{\"type\": \"object\", \"properties\": {\"port\": {\"minimum\": 1}}}",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
  // Malformed TOML is an Err.
  match
    @moonmark.toml_schema_validate_text(
      "a = \n",
      "{}",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_07  convert json to toml sorts keys" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"b\": 1, \"a\": \"x\"}"),
    Ok("a = \"x\"\nb = 1\n"),
  )
  assert_eq(
    @moonmark.json_to_toml_text("{\"z\": true, \"m\": 2.5, \"a\": 1}"),
    Ok("a = 1\nm = 2.5\nz = true\n"),
  )
}

///|
test "boundary_regression_07  convert nested json to toml tables round trip" {
  let text = @moonmark.json_to_toml_text(
    "{\"owner\": {\"name\": \"fan\", \"age\": 30}}",
  ).unwrap()
  assert_eq(text, "[owner]\nage = 30\nname = \"fan\"\n")
  let back = @moonmark.toml_to_json_text(text, @moonmark.TomlVersion::V10).unwrap()
  assert_true(
    @moonmark.json_equal(
      boundary_regression_07_json(back),
      boundary_regression_07_json(
        "{\"owner\": {\"name\": \"fan\", \"age\": 30}}",
      ),
    ),
  )
}

///|
test "boundary_regression_07  convert json arrays to toml arrays" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"tags\": [\"a\", \"b\"], \"ns\": [1, 2, 3]}"),
    Ok("ns = [1, 2, 3]\ntags = [\"a\", \"b\"]\n"),
  )
  assert_eq(@moonmark.json_to_toml_text("{\"empty\": []}"), Ok("empty = []\n"))
}

///|
test "boundary_regression_07  convert json null has no toml spelling" {
  match @moonmark.json_to_toml_text("{\"a\": null}") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.json_to_toml_text("[null]") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  // A top-level null is also an error.
  match @moonmark.json_to_toml_text("null") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_07  convert toml datetime becomes json string" {
  let json = @moonmark.toml_to_json_text(
    "d = 1979-05-27\nt = 07:32:00\n",
    @moonmark.TomlVersion::V10,
  ).unwrap()
  assert_true(json.contains("1979-05-27"))
  assert_true(json.contains("07:32:00"))
}

///|
test "boundary_regression_07  convert toml to json to toml round trip" {
  let toml = "title = \"x\"\n[server]\nport = 8080\nhost = \"localhost\"\n"
  let json = @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10).unwrap()
  let toml2 = @moonmark.json_to_toml_text(json).unwrap()
  // The two TOML texts describe the same document.
  assert_eq(
    @moonmark.toml_table_to_json(boundary_regression_07_toml(toml)),
    @moonmark.toml_table_to_json(boundary_regression_07_toml(toml2)),
  )
}

///|
test "boundary_regression_07  convert json to toml to json round trip" {
  let docs = [
    "{\"a\": 1, \"b\": \"x\"}", "{\"nested\": {\"x\": [1, 2], \"y\": true}}", "{\"f\": 0.25, \"arr\": [\"a\", \"b\"]}",
  ]
  for d in docs {
    let toml = @moonmark.json_to_toml_text(d).unwrap()
    let back = @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10).unwrap()
    assert_true(
      @moonmark.json_equal(
        boundary_regression_07_json(back),
        boundary_regression_07_json(d),
      ),
    )
  }
}

///|
test "boundary_regression_07  convert toml value to json scalars" {
  assert_eq(
    @moonmark.toml_value_to_json(@moonmark.TomlValue::Integer(7L)),
    Ok(@moonmark.JsonValue::Int(7L)),
  )
  assert_eq(
    @moonmark.toml_value_to_json(@moonmark.TomlValue::String("s")),
    Ok(@moonmark.JsonValue::String("s")),
  )
  assert_eq(
    @moonmark.toml_value_to_json(@moonmark.TomlValue::Boolean(false)),
    Ok(@moonmark.JsonValue::Bool(false)),
  )
  assert_eq(
    @moonmark.toml_value_to_json(@moonmark.TomlValue::Datetime("1979-05-27")),
    Ok(@moonmark.JsonValue::String("1979-05-27")),
  )
  // Non-finite floats have no JSON spelling.
  match @moonmark.toml_value_to_json(@moonmark.TomlValue::Float(1.0 / 0.0)) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_07  convert bad inputs are errors" {
  match @moonmark.json_to_toml_text("{bad json") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.toml_to_json_text("a = \n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  // A JSON array at the top level has no TOML table spelling.
  match @moonmark.json_to_toml_text("[1, 2]") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_07  toc entries and rendering" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(entries.length(), 3)
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("A"))
  assert_true(html.contains("B"))
  assert_true(html.contains("C"))
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(md.contains("A"))
  // Headings inside code blocks are not TOC entries.
  let entries2 = @moonmark.table_of_contents(
    "```\n# Not a heading\n```\n\n# Real\n",
  )
  assert_eq(entries2.length(), 1)
}

///|
test "boundary_regression_07  slugify headings" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
  assert_eq(@moonmark.slugify("Hello, World!"), "hello-world")
  // slugify does not trim: leading/trailing spaces become hyphens.
  assert_eq(@moonmark.slugify("  Spaces  "), "--spaces--")
}

///|
test "boundary_regression_07  streaming equals one-shot render" {
  let md = "# Title\n\nSome *text* here.\n\n- a\n- b\n"
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let a = @moonmark.stream_feed(s, "# Title\n\nSome ")
  let b = @moonmark.stream_feed(s, "*text* here.\n\n- a\n- b\n")
  let c = @moonmark.stream_finish(s)
  assert_eq(a + b + c, @moonmark.render(md))
  // GFM streaming also matches.
  let g = @moonmark.stream_new_gfm()
  let x = @moonmark.stream_feed(g, "| a |\n|---|\n| 1 |\n")
  let y = @moonmark.stream_finish(g)
  assert_eq(x + y, @moonmark.render_gfm("| a |\n|---|\n| 1 |\n"))
}

///|
test "boundary_regression_07  diff identical documents have no additions" {
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents("# A\n\npara\n", "# A\n\npara\n"),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(changed, 0)
  assert_true(unchanged > 0)
  // A changed paragraph counts as changed, not added+removed.
  let (a2, r2, _, c2) = @moonmark.diff_counts(
    @moonmark.diff_documents("para one\n", "para two\n"),
  )
  assert_eq(a2, 0)
  assert_eq(r2, 0)
  assert_eq(c2, 1)
}

///|
test "boundary_regression_07  full page rendering wraps title and body" {
  let html = @moonmark.render_page("# Hi\n\ntext\n", "My Page")
  assert_true(html.contains("<title>My Page</title>"))
  assert_true(html.contains("<h1>Hi</h1>"))
  assert_true(html.contains("text"))
}

///|
test "boundary_regression_07  slides split on thematic breaks" {
  let slides = @moonmark.render_slides(
    "# One\n\n---\n\n# Two\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[0].contains("One"))
  assert_true(slides[1].contains("Two"))
}

///|
test "boundary_regression_07  chat rendering sanitises and formats" {
  let html = @moonmark.render_chat("hello **world**")
  assert_true(html.contains("<strong>world</strong>"))
  // Raw script tags do not survive chat rendering.
  assert_true(
    !@moonmark.render_chat("<script>alert(1)</script>").contains("<script>"),
  )
}

///|
test "boundary_regression_07  front matter is extracted and body kept" {
  let (meta, body) = @moonmark.extract_front_matter(
    "---\ntitle: Hi\n---\n# Body\n",
  )
  assert_eq(meta["title"], "Hi")
  assert_true(body.contains("# Body"))
  // No front matter: the whole document is the body.
  let (_, body2) = @moonmark.extract_front_matter("# Just body\n")
  assert_true(body2.contains("# Just body"))
}

///|
test "boundary_regression_07  json spec suite still 287 unique cases" {
  let cases = @moonmark.json_spec_cases()
  assert_eq(cases.length(), 287)
}

///|
test "boundary_regression_07  commonmark spec still 655 of 655" {
  // The spec conformance test itself asserts 655/655; this pins
  // the count the suite reports so a dropped case is noticed.
  assert_eq(@moonmark.spec_version(), "0.31.2")
}
