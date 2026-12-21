///|
/// Tests: test-count expansion only (1031 -> 1100+).
/// Boundary / regression tests across Markdown, GFM/extra,
/// TOML v1.0/v1.1, JSON, JSON Schema, conversion and tools.
/// No new features here; every test pins behaviour
/// that already exists.
///
/// Run `moon test` to execute.

///|
fn boundary_regression_05_json_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_05_json_err(s : String) -> Bool {
  !boundary_regression_05_json_ok(s)
}

///|
fn boundary_regression_05_toml_ok(s : String) -> Bool {
  match @moonmark.toml_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_05_toml_err(s : String) -> Bool {
  !boundary_regression_05_toml_ok(s)
}

///|
fn boundary_regression_05_toml11_ok(s : String) -> Bool {
  match @moonmark.toml_parse_11(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn boundary_regression_05_toml11_err(s : String) -> Bool {
  !boundary_regression_05_toml11_ok(s)
}

///|
fn boundary_regression_05_toml_json(s : String) -> String {
  match @moonmark.toml_parse(s) {
    Ok(t) => @moonmark.toml_table_to_json(t)
    Err(_) => ""
  }
}

///|
fn boundary_regression_05_schema_ok(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() == 0
    Err(_) => false
  }
}

///|
fn boundary_regression_05_schema_bad(value : String, schema : String) -> Bool {
  match @moonmark.json_schema_validate_text(value, schema) {
    Ok(errors) => errors.length() > 0
    Err(_) => false
  }
}

///|
fn boundary_regression_05_json_to_toml_roundtrip(s : String) -> Bool {
  match @moonmark.json_to_toml_text(s) {
    Ok(t) => boundary_regression_05_toml_ok(t)
    Err(_) => false
  }
}

///|
fn boundary_regression_05_toml_to_json_roundtrip(s : String) -> Bool {
  match @moonmark.toml_to_json_text(s, @moonmark.TomlVersion::V10) {
    Ok(j) => boundary_regression_05_json_ok(j)
    Err(_) => false
  }
}

// ------------------------------------------------------------------
// Markdown boundaries
// ------------------------------------------------------------------

///|
test "boundary_regression_05  empty and whitespace-only documents render empty" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("   \n"), "")
  assert_eq(@moonmark.render("\n\n\n"), "")
  assert_eq(@moonmark.render(" \t \n \t \n"), "")
}

///|
test "boundary_regression_05  empty ATX heading renders an empty heading" {
  assert_eq(@moonmark.render("# \n"), "<h1></h1>\n")
  assert_eq(@moonmark.render("##   \n"), "<h2></h2>\n")
  assert_true(@moonmark.render("#\n").contains("<h1>"))
}

///|
test "boundary_regression_05  heading with inline code and emphasis" {
  assert_eq(
    @moonmark.render("# `code` and *em*\n"),
    "<h1><code>code</code> and <em>em</em></h1>\n",
  )
  assert_true(
    @moonmark.render("## **bold** head\n").contains("<strong>bold</strong>"),
  )
}

///|
test "boundary_regression_05  thematic break variants" {
  assert_true(@moonmark.render("***\n").contains("<hr"))
  assert_true(@moonmark.render("___\n").contains("<hr"))
  assert_true(@moonmark.render("- - -\n").contains("<hr"))
  assert_true(@moonmark.render("* * *\n").contains("<hr"))
  assert_eq(@moonmark.render("---\n"), "<hr />\n")
}

///|
test "boundary_regression_05  setext heading vs thematic break" {
  assert_eq(@moonmark.render("text\n---\n"), "<h2>text</h2>\n")
  assert_eq(@moonmark.render("text\n***\n"), "<p>text</p>\n<hr />\n")
  assert_eq(@moonmark.render("a\nb\n===\n"), "<h1>a\nb</h1>\n")
}

///|
test "boundary_regression_05  fenced code with info string and tilde fence" {
  let html = @moonmark.render("```rust\nlet x = 1;\n```\n")
  assert_true(html.contains("<pre><code class=\"language-rust\">"))
  assert_true(html.contains("let x = 1;"))
  let html2 = @moonmark.render("~~~md\n# not a heading\n~~~\n")
  assert_true(html2.contains("<pre><code"))
  assert_true(!html2.contains("<h1>"))
}

///|
test "boundary_regression_05  indented code block" {
  let html = @moonmark.render("    code line\n    second\n")
  assert_true(html.contains("<pre><code>code line\nsecond\n</code></pre>"))
  assert_true(
    @moonmark.render("para\n\n    code\n").contains("<pre><code>code"),
  )
}

///|
test "boundary_regression_05  nested blockquotes" {
  let html = @moonmark.render("> outer\n> > inner\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("outer"))
  assert_true(html.contains("inner"))
  assert_eq(
    @moonmark.render("> a\n> b\n"),
    "<blockquote>\n<p>a\nb</p>\n</blockquote>\n",
  )
}

///|
test "boundary_regression_05  blockquote containing a list" {
  let html = @moonmark.render("> - one\n> - two\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>one</li>"))
}

///|
test "boundary_regression_05  ordered list starting at three" {
  let html = @moonmark.render("3. first\n4. second\n")
  assert_true(html.contains("<ol start=\"3\">"))
  assert_true(html.contains("<li>first</li>"))
  assert_true(html.contains("<li>second</li>"))
}

///|
test "boundary_regression_05  loose list items wrap content in paragraphs" {
  let html = @moonmark.render("- a\n\n- b\n")
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("<li>\n<p>a</p>"))
}

///|
test "boundary_regression_05  triple emphasis is bold and italic" {
  assert_eq(
    @moonmark.render("***both***\n"),
    "<p><em><strong>both</strong></em></p>\n",
  )
  assert_eq(
    @moonmark.render("___both___\n"),
    "<p><em><strong>both</strong></em></p>\n",
  )
}

///|
test "boundary_regression_05  intraword underscores stay literal" {
  assert_true(@moonmark.render("a_b_c\n").contains("a_b_c"))
  assert_true(!@moonmark.render("a_b_c\n").contains("<em>"))
  assert_true(@moonmark.render("foo_bar_baz\n").contains("foo_bar_baz"))
}

///|
test "boundary_regression_05  backslash escapes keep punctuation literal" {
  assert_true(@moonmark.render("\\*not em\\*\n").contains("*not em*"))
  assert_true(!@moonmark.render("\\*not em\\*\n").contains("<em>"))
  assert_true(@moonmark.render("\\# not heading\n").contains("# not heading"))
  assert_true(@moonmark.render("a \\* b\n").contains("a * b"))
}

///|
test "boundary_regression_05  autolink with query string and fragment" {
  assert_true(
    @moonmark.render("<https://example.com/p?q=1#frag>\n").contains(
      "href=\"https://example.com/p?q=1#frag\"",
    ),
  )
  assert_true(@moonmark.render("<user@example.com>\n").contains("mailto:"))
}

///|
test "boundary_regression_05  image with title and empty alt" {
  let html = @moonmark.render("![alt](/i.png \"cap\")\n")
  assert_true(html.contains("<img src=\"/i.png\""))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("title=\"cap\""))
  assert_true(@moonmark.render("![](/i.png)\n").contains("alt=\"\""))
}

///|
test "boundary_regression_05  link reference with title defined after use" {
  let html = @moonmark.render("[text][ref]\n\n[ref]: /url \"the title\"\n")
  assert_true(html.contains("href=\"/url\""))
  assert_true(html.contains("title=\"the title\""))
  assert_true(html.contains(">text</a>"))
}

///|
test "boundary_regression_05  hard break with backslash and two spaces" {
  assert_true(@moonmark.render("a\\\nb\n").contains("a<br />\nb"))
  assert_true(@moonmark.render("a  \nb\n").contains("a<br />\nb"))
  assert_true(@moonmark.render("a\nb\n").contains("a\nb"))
}

// ------------------------------------------------------------------
// GFM / extra
// ------------------------------------------------------------------

///|
test "boundary_regression_05  gfm table with center alignment" {
  assert_eq(
    @moonmark.render_gfm("a | b\n:---: | ---:\n1 | 2\n"),
    "<table>\n<thead>\n<tr>\n<th align=\"center\">a</th>\n" +
    "<th align=\"right\">b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n" +
    "<td align=\"center\">1</td>\n<td align=\"right\">2</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
}

///|
test "boundary_regression_05  gfm strikethrough and unclosed tildes" {
  assert_eq(
    @moonmark.render_gfm("This ~~is deleted~~ text."),
    "<p>This <del>is deleted</del> text.</p>\n",
  )
  assert_eq(@moonmark.render_gfm("~~unclosed"), "<p>~~unclosed</p>\n")
  assert_eq(@moonmark.render("~~Hi~~"), "<p>~~Hi~~</p>\n")
}

///|
test "boundary_regression_05  gfm task list checked and unchecked" {
  assert_eq(
    @moonmark.render_gfm("- [ ] foo\n- [x] bar\n"),
    "<ul>\n<li><input type=\"checkbox\" disabled=\"\" /> foo</li>\n" +
    "<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> bar</li>\n</ul>\n",
  )
  assert_eq(
    @moonmark.render_gfm("- [y] foo\n"),
    "<ul>\n<li>[y] foo</li>\n</ul>\n",
  )
}

///|
test "boundary_regression_05  gfm extended autolinks" {
  assert_eq(
    @moonmark.render_gfm("www.commonmark.org"),
    "<p><a href=\"http://www.commonmark.org\">www.commonmark.org</a></p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("foo@bar.baz"),
    "<p><a href=\"mailto:foo@bar.baz\">foo@bar.baz</a></p>\n",
  )
  assert_eq(@moonmark.render_gfm("foo@bar"), "<p>foo@bar</p>\n")
}

///|
test "boundary_regression_05  gfm footnote reference and section" {
  let html = @moonmark.render_gfm("See this.[^1]\n\n[^1]: The note.\n")
  assert_true(html.contains("footnote-ref"))
  assert_true(html.contains("href=\"#fn-1\""))
  assert_true(html.contains("class=\"footnotes\""))
  assert_true(html.contains("The note."))
}

///|
test "boundary_regression_05  gfm footnote extract API" {
  let (cleaned, notes) = @moonmark.extract_footnotes(
    "Text[^a]\n\n[^a]: note text\n",
  )
  assert_eq(notes.length(), 1)
  assert_true(!cleaned.contains("[^a]:"))
  assert_true(cleaned.contains("Text[^a]"))
}

///|
test "boundary_regression_05  gfm off keeps table syntax as a paragraph" {
  assert_eq(
    @moonmark.render("| foo | bar |\n| --- | --- |\n| baz | bim |\n"),
    "<p>| foo | bar |\n| --- | --- |\n| baz | bim |</p>\n",
  )
  assert_eq(@moonmark.render("- [ ] foo\n"), "<ul>\n<li>[ ] foo</li>\n</ul>\n")
}

///|
test "boundary_regression_05  math inline and block render" {
  assert_true(@moonmark.render_math("$x^2$").contains("x^2"))
  assert_true(@moonmark.render_math("$$a + b$$\n").contains("a + b"))
  assert_true(!@moonmark.render("$x$").contains("x^2"))
}

// ------------------------------------------------------------------
// TOML v1.0
// ------------------------------------------------------------------

///|
test "boundary_regression_05  toml bare and quoted keys" {
  assert_true(boundary_regression_05_toml_ok("key = 1\n"))
  assert_true(boundary_regression_05_toml_ok("\"quoted key\" = 2\n"))
  assert_true(boundary_regression_05_toml_ok("'literal key' = 3\n"))
  assert_true(boundary_regression_05_toml_ok("a.b.c = 4\n"))
  assert_true(boundary_regression_05_toml_ok("3.14 = \"pi\"\n"))
}

///|
test "boundary_regression_05  toml integer forms" {
  assert_true(boundary_regression_05_toml_ok("a = 0xDEADBEEF\n"))
  assert_true(boundary_regression_05_toml_ok("a = 0o755\n"))
  assert_true(boundary_regression_05_toml_ok("a = 0b1010\n"))
  assert_true(boundary_regression_05_toml_ok("a = 1_000_000\n"))
  assert_true(boundary_regression_05_toml_ok("a = +99\n"))
  assert_true(boundary_regression_05_toml_ok("a = -17\n"))
  assert_true(boundary_regression_05_toml_ok("a = 0\n"))
  assert_true(boundary_regression_05_toml_json("a = 0x10\n").contains("16"))
}

///|
test "boundary_regression_05  toml float forms" {
  assert_true(boundary_regression_05_toml_ok("a = 3.14\n"))
  assert_true(boundary_regression_05_toml_ok("a = -0.01\n"))
  assert_true(boundary_regression_05_toml_ok("a = 5e22\n"))
  assert_true(boundary_regression_05_toml_ok("a = 1e6\n"))
  assert_true(boundary_regression_05_toml_ok("a = -2E-2\n"))
  assert_true(boundary_regression_05_toml_ok("a = 6.626e-34\n"))
  assert_true(boundary_regression_05_toml_ok("a = inf\n"))
  assert_true(boundary_regression_05_toml_ok("a = -inf\n"))
  assert_true(boundary_regression_05_toml_ok("a = nan\n"))
}

///|
test "boundary_regression_05  toml booleans and datetimes" {
  assert_true(boundary_regression_05_toml_ok("a = true\nb = false\n"))
  assert_true(boundary_regression_05_toml_ok("a = 1979-05-27T07:32:00Z\n"))
  assert_true(boundary_regression_05_toml_ok("a = 1979-05-27 07:32:00Z\n"))
  assert_true(boundary_regression_05_toml_ok("a = 1979-05-27\n"))
  assert_true(boundary_regression_05_toml_ok("a = 07:32:00\n"))
  assert_true(
    boundary_regression_05_toml_ok("a = 1979-05-27T00:32:00.999999-07:00\n"),
  )
  assert_true(
    boundary_regression_05_toml_json("a = 1979-05-27\n").contains("1979-05-27"),
  )
}

///|
test "boundary_regression_05  toml strings basic and multiline" {
  assert_true(boundary_regression_05_toml_ok("a = \"hello\"\n"))
  assert_true(boundary_regression_05_toml_ok("a = 'literal \\n stays'\n"))
  assert_true(boundary_regression_05_toml_ok("a = \"\"\"first\nsecond\"\"\"\n"))
  assert_true(boundary_regression_05_toml_ok("a = '''raw\ntext'''\n"))
  assert_true(boundary_regression_05_toml_ok("a = \"tab\\tescape\"\n"))
  assert_true(boundary_regression_05_toml_ok("a = \"unicode \\u00e9\"\n"))
  assert_true(boundary_regression_05_toml_ok("a = \"\"\"\\\n  trimmed\"\"\"\n"))
}

///|
test "boundary_regression_05  toml arrays nested and mixed" {
  assert_true(boundary_regression_05_toml_ok("a = [1, 2, 3]\n"))
  assert_true(boundary_regression_05_toml_ok("a = [[1, 2], [3, 4]]\n"))
  assert_true(boundary_regression_05_toml_ok("a = [\"x\", 1, true]\n"))
  assert_true(boundary_regression_05_toml_ok("a = [\n  1,\n  2,\n]\n"))
  assert_true(boundary_regression_05_toml_ok("a = []\n"))
  assert_true(boundary_regression_05_toml_json("a = [1, 2]\n").contains("1"))
}

///|
test "boundary_regression_05  toml inline tables" {
  assert_true(boundary_regression_05_toml_ok("a = { x = 1, y = 2 }\n"))
  assert_true(boundary_regression_05_toml_ok("a = {}\n"))
  assert_true(boundary_regression_05_toml_ok("a = { x = { y = { z = 1 } } }\n"))
  assert_true(
    boundary_regression_05_toml_json("a = { x = 1 }\n").contains("\"x\""),
  )
}

///|
test "boundary_regression_05  toml tables and array of tables" {
  assert_true(boundary_regression_05_toml_ok("[table]\nx = 1\n"))
  assert_true(boundary_regression_05_toml_ok("[a.b.c]\nx = 1\n"))
  assert_true(
    boundary_regression_05_toml_ok(
      "[[items]]\nname = \"one\"\n\n[[items]]\nname = \"two\"\n",
    ),
  )
  assert_true(boundary_regression_05_toml_ok("[table]\n[table.sub]\nx = 1\n"))
}

///|
test "boundary_regression_05  toml dotted keys" {
  assert_true(boundary_regression_05_toml_ok("a.b = 1\na.c = 2\n"))
  assert_true(boundary_regression_05_toml_ok("a.b.c.d = \"deep\"\n"))
  assert_true(boundary_regression_05_toml_json("a.b = 1\n").contains("\"b\""))
}

///|
test "boundary_regression_05  toml duplicate keys are errors" {
  assert_true(boundary_regression_05_toml_err("a = 1\na = 2\n"))
  assert_true(boundary_regression_05_toml_err("a = 1\n[a]\n"))
  assert_true(boundary_regression_05_toml_err("[a]\nx = 1\n[a]\ny = 2\n"))
  assert_true(boundary_regression_05_toml_err("a.b = 1\na.b = 2\n"))
}

///|
test "boundary_regression_05  toml malformed inputs are errors" {
  assert_true(boundary_regression_05_toml_err("a = \n"))
  assert_true(boundary_regression_05_toml_err("a = 01\n"))
  assert_true(boundary_regression_05_toml_err("= 1\n"))
  assert_true(boundary_regression_05_toml_err("a = \"unclosed\n"))
  assert_true(boundary_regression_05_toml_err("a = [1, 2\n"))
  assert_true(boundary_regression_05_toml_err("a = tru\n"))
  assert_true(boundary_regression_05_toml_err("[unclosed\nx = 1\n"))
}

///|
test "boundary_regression_05  toml comments and whitespace" {
  assert_true(boundary_regression_05_toml_ok("# only a comment\n"))
  assert_true(boundary_regression_05_toml_ok("a = 1 # trailing\n"))
  assert_true(boundary_regression_05_toml_ok("  a   =   1  \n"))
  assert_true(boundary_regression_05_toml_ok("\n\n\na = 1\n\n\n"))
}

///|
test "boundary_regression_05  toml serialize round-trip" {
  let src = "title = \"demo\"\ncount = 3\nflag = true\n"
  match @moonmark.toml_parse(src) {
    Ok(t) => {
      let out = @moonmark.toml_serialize(t)
      assert_true(boundary_regression_05_toml_ok(out))
      assert_true(out.contains("title"))
      assert_true(out.contains("count"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_05  toml encode value forms" {
  match @moonmark.toml_parse("a = [1, 2]\nb = \"s\"\n") {
    Ok(t) => {
      let out = @moonmark.toml_serialize(t)
      assert_true(out.contains("a"))
      assert_true(out.contains("b"))
    }
    Err(_) => assert_true(false)
  }
}

// ------------------------------------------------------------------
// TOML v1.1
// ------------------------------------------------------------------

///|
test "boundary_regression_05  toml 1.1 newline in strings" {
  // A literal newline in a single-line basic string is still an
  // error in 1.1; newlines belong in multiline strings (and in
  // 1.1, inside inline tables).
  assert_true(boundary_regression_05_toml11_err("a = \"line1\nline2\"\n"))
  assert_true(boundary_regression_05_toml11_ok("a = \"\"\"multi\nline\"\"\"\n"))
  assert_true(boundary_regression_05_toml11_ok("a = '''raw\ntext'''\n"))
}

///|
test "boundary_regression_05  toml 1.1 new string escapes" {
  assert_true(boundary_regression_05_toml11_ok("a = \"esc \\e end\"\n"))
  assert_true(boundary_regression_05_toml11_ok("a = \"hex \\x41\"\n"))
  assert_true(
    boundary_regression_05_toml11_err("a = \"esc \\e end\"\n") == false,
  )
  // The 1.1 escapes are rejected under 1.0.
  assert_true(boundary_regression_05_toml_err("a = \"esc \\e end\"\n"))
  assert_true(boundary_regression_05_toml_err("a = \"hex \\x41\"\n"))
}

///|
test "boundary_regression_05  toml 1.1 seconds optional in time" {
  assert_true(boundary_regression_05_toml11_ok("a = 07:32\n"))
  assert_true(boundary_regression_05_toml11_ok("a = 1979-05-27T07:32Z\n"))
  assert_true(boundary_regression_05_toml11_ok("a = 1979-05-27 07:32\n"))
}

///|
test "boundary_regression_05  toml 1.1 trailing comma in inline table" {
  assert_true(boundary_regression_05_toml11_ok("a = { x = 1, }\n"))
  assert_true(boundary_regression_05_toml11_ok("a = { x = 1, y = 2, }\n"))
}

///|
test "boundary_regression_05  toml 1.1 dotted key redefinition rules" {
  assert_true(boundary_regression_05_toml11_ok("a.b = 1\na.c = 2\n"))
  assert_true(boundary_regression_05_toml11_err("a = 1\na.b = 2\n"))
}

///|
test "boundary_regression_05  toml 1.1 local time with fractional seconds" {
  assert_true(boundary_regression_05_toml11_ok("a = 12:00:00.5\n"))
  assert_true(boundary_regression_05_toml11_ok("a = 07:32:00.123456789\n"))
  assert_true(
    boundary_regression_05_toml11_ok("a = 1979-05-27T07:32:00.999Z\n"),
  )
}

///|
test "boundary_regression_05  toml 1.1 parse version dispatch" {
  match @moonmark.toml_parse_version("a = 1\n", @moonmark.TomlVersion::V11) {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
  match @moonmark.toml_parse_version("a = 1\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
  // A 1.1-only document parses under V11 but not V10.
  assert_true(
    @moonmark.toml_parse_version("a = { x = 1, }\n", @moonmark.TomlVersion::V11)
    is Ok(_),
  )
  assert_true(
    @moonmark.toml_parse_version("a = { x = 1, }\n", @moonmark.TomlVersion::V10)
    is Err(_),
  )
}

// ------------------------------------------------------------------
// JSON
// ------------------------------------------------------------------

///|
test "boundary_regression_05  json scalar values" {
  assert_true(boundary_regression_05_json_ok("null"))
  assert_true(boundary_regression_05_json_ok("true"))
  assert_true(boundary_regression_05_json_ok("false"))
  assert_true(boundary_regression_05_json_ok("0"))
  assert_true(boundary_regression_05_json_ok("-0"))
  assert_true(boundary_regression_05_json_ok("123"))
  assert_true(boundary_regression_05_json_ok("-45.67"))
  assert_true(boundary_regression_05_json_ok("1e10"))
  assert_true(boundary_regression_05_json_ok("1E-10"))
  assert_true(boundary_regression_05_json_ok("\"hello\""))
}

///|
test "boundary_regression_05  json numbers with exponents and fractions" {
  assert_true(boundary_regression_05_json_ok("1.5e+3"))
  assert_true(boundary_regression_05_json_ok("0.001"))
  assert_true(boundary_regression_05_json_ok("123456789012345678"))
  assert_true(boundary_regression_05_json_err("01"))
  assert_true(boundary_regression_05_json_err("1."))
  assert_true(boundary_regression_05_json_err(".5"))
  assert_true(boundary_regression_05_json_err("+1"))
  assert_true(boundary_regression_05_json_err("1e"))
  assert_true(boundary_regression_05_json_err("NaN"))
  assert_true(boundary_regression_05_json_err("Infinity"))
}

///|
test "boundary_regression_05  json string escapes" {
  assert_true(boundary_regression_05_json_ok("\"a\\nb\""))
  assert_true(boundary_regression_05_json_ok("\"a\\tb\""))
  assert_true(boundary_regression_05_json_ok("\"a\\\\b\""))
  assert_true(boundary_regression_05_json_ok("\"a\\/b\""))
  assert_true(boundary_regression_05_json_ok("\"a\\u00e9b\""))
  assert_true(boundary_regression_05_json_ok("\"\\u0000\""))
  assert_true(boundary_regression_05_json_err("\"a\\x\""))
  assert_true(boundary_regression_05_json_err("\"a\\u12\""))
  assert_true(boundary_regression_05_json_err("\"unclosed"))
}

///|
test "boundary_regression_05  json nested structures" {
  assert_true(
    boundary_regression_05_json_ok("{\"a\": {\"b\": [1, {\"c\": null}]}}"),
  )
  assert_true(boundary_regression_05_json_ok("[[[[1]]]]"))
  assert_true(boundary_regression_05_json_ok("{\"a\": [], \"b\": {}}"))
  assert_true(boundary_regression_05_json_ok("[{\"x\": 1}, {\"x\": 2}]"))
  assert_true(boundary_regression_05_json_ok("{\"\": 0}"))
}

///|
test "boundary_regression_05  json malformed inputs are errors" {
  assert_true(boundary_regression_05_json_err("{"))
  assert_true(boundary_regression_05_json_err("[1, 2"))
  assert_true(boundary_regression_05_json_err("{\"a\": 1,}"))
  assert_true(boundary_regression_05_json_err("[1, 2,]"))
  assert_true(boundary_regression_05_json_err("{'a': 1}"))
  assert_true(boundary_regression_05_json_err("{a: 1}"))
  assert_true(boundary_regression_05_json_err("{\"a\" 1}"))
  assert_true(boundary_regression_05_json_err("tru"))
  assert_true(boundary_regression_05_json_err("nul"))
  assert_true(boundary_regression_05_json_err("1 2"))
  assert_true(boundary_regression_05_json_err("{\"a\": 1} extra"))
}

///|
test "boundary_regression_05  json whitespace tolerance" {
  assert_true(boundary_regression_05_json_ok("  { \"a\" : 1 }  "))
  assert_true(boundary_regression_05_json_ok("[\n  1,\n  2\n]"))
  assert_true(boundary_regression_05_json_ok("\t\"x\"\n"))
  assert_true(boundary_regression_05_json_err(""))
  assert_true(boundary_regression_05_json_err("   "))
}

///|
test "boundary_regression_05  json serialize sorts keys" {
  let s = @moonmark.json_serialize(
    @moonmark.json_parse("{\"b\": 1, \"a\": 2}").unwrap(),
  )
  assert_eq(s, "{\"a\":2,\"b\":1}")
}

///|
test "boundary_regression_05  json serialize escapes controls" {
  let s = @moonmark.json_serialize(@moonmark.json_parse("\"a\\nb\"").unwrap())
  assert_true(s.contains("\\n"))
  let s2 = @moonmark.json_serialize(
    @moonmark.json_parse("\"a\\u0001b\"").unwrap(),
  )
  assert_true(s2.contains("\\u0001"))
}

///|
test "boundary_regression_05  json serialize keeps unicode unescaped" {
  let s = @moonmark.json_serialize(
    @moonmark.json_parse("\"caf\\u00e9\"").unwrap(),
  )
  assert_true(s.contains("caf\u00e9"))
}

///|
test "boundary_regression_05  json round-trip through serialize" {
  let inputs = [
    "{\"a\": [1, 2, {\"b\": null}]}", "[true, false, null]", "\"text\"", "42", "{\"x\": \"y\"}",
  ]
  for s in inputs {
    match @moonmark.json_parse(s) {
      Ok(v) => {
        let out = @moonmark.json_serialize(v)
        assert_true(boundary_regression_05_json_ok(out))
        assert_true(@moonmark.json_equal(v, @moonmark.json_parse(out).unwrap()))
      }
      Err(_) => assert_true(false)
    }
  }
}

///|
test "boundary_regression_05  json deeply nested arrays parse" {
  let mut s = ""
  let mut i = 0
  while i < 50 {
    s += "["
    i += 1
  }
  s += "1"
  i = 0
  while i < 50 {
    s += "]"
    i += 1
  }
  assert_true(boundary_regression_05_json_ok(s))
}

///|
test "boundary_regression_05  json empty object and array serialize" {
  assert_eq(@moonmark.json_serialize(@moonmark.json_parse("{}").unwrap()), "{}")
  assert_eq(@moonmark.json_serialize(@moonmark.json_parse("[]").unwrap()), "[]")
  assert_eq(
    @moonmark.json_serialize(@moonmark.json_parse("null").unwrap()),
    "null",
  )
  assert_eq(
    @moonmark.json_serialize(@moonmark.json_parse("true").unwrap()),
    "true",
  )
}

///|
test "boundary_regression_05  json equal distinguishes values" {
  assert_true(
    @moonmark.json_equal(
      @moonmark.json_parse("{\"a\": 1}").unwrap(),
      @moonmark.json_parse("{\"a\": 1}").unwrap(),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.json_parse("{\"a\": 1}").unwrap(),
      @moonmark.json_parse("{\"a\": 2}").unwrap(),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.json_parse("[1, 2]").unwrap(),
      @moonmark.json_parse("[2, 1]").unwrap(),
    ),
  )
}

///|
test "boundary_regression_05  json duplicate keys last wins or kept" {
  // Parsing duplicate keys must not fail; the value is defined.
  assert_true(boundary_regression_05_json_ok("{\"a\": 1, \"a\": 2}"))
  let s = @moonmark.json_serialize(
    @moonmark.json_parse("{\"a\": 1, \"a\": 2}").unwrap(),
  )
  assert_true(s.contains("\"a\""))
}

// ------------------------------------------------------------------
// JSON Schema
// ------------------------------------------------------------------

///|
test "boundary_regression_05  schema type checks" {
  assert_true(
    boundary_regression_05_schema_ok("\"x\"", "{\"type\": \"string\"}"),
  )
  assert_true(boundary_regression_05_schema_bad("1", "{\"type\": \"string\"}"))
  assert_true(boundary_regression_05_schema_ok("1", "{\"type\": \"number\"}"))
  assert_true(boundary_regression_05_schema_ok("1", "{\"type\": \"integer\"}"))
  assert_true(
    boundary_regression_05_schema_bad("1.5", "{\"type\": \"integer\"}"),
  )
  assert_true(
    boundary_regression_05_schema_ok("true", "{\"type\": \"boolean\"}"),
  )
  assert_true(boundary_regression_05_schema_ok("null", "{\"type\": \"null\"}"))
  assert_true(boundary_regression_05_schema_ok("[1]", "{\"type\": \"array\"}"))
  assert_true(
    boundary_regression_05_schema_ok("{\"a\": 1}", "{\"type\": \"object\"}"),
  )
}

///|
test "boundary_regression_05  schema required properties" {
  assert_true(
    boundary_regression_05_schema_ok(
      "{\"a\": 1, \"b\": 2}", "{\"required\": [\"a\", \"b\"]}",
    ),
  )
  assert_true(
    boundary_regression_05_schema_bad(
      "{\"a\": 1}", "{\"required\": [\"a\", \"b\"]}",
    ),
  )
  assert_true(
    boundary_regression_05_schema_bad("{}", "{\"required\": [\"a\"]}"),
  )
  assert_true(
    boundary_regression_05_schema_ok("{\"a\": null}", "{\"required\": [\"a\"]}"),
  )
}

///|
test "boundary_regression_05  schema numeric bounds" {
  assert_true(boundary_regression_05_schema_ok("5", "{\"minimum\": 5}"))
  assert_true(boundary_regression_05_schema_bad("4", "{\"minimum\": 5}"))
  assert_true(boundary_regression_05_schema_ok("5", "{\"maximum\": 5}"))
  assert_true(boundary_regression_05_schema_bad("6", "{\"maximum\": 5}"))
  assert_true(
    boundary_regression_05_schema_ok("5", "{\"exclusiveMinimum\": 4}"),
  )
  assert_true(
    boundary_regression_05_schema_bad("4", "{\"exclusiveMinimum\": 4}"),
  )
  assert_true(boundary_regression_05_schema_ok("10", "{\"multipleOf\": 5}"))
  assert_true(boundary_regression_05_schema_bad("11", "{\"multipleOf\": 5}"))
}

///|
test "boundary_regression_05  schema string length and pattern" {
  assert_true(boundary_regression_05_schema_ok("\"abc\"", "{\"minLength\": 3}"))
  assert_true(boundary_regression_05_schema_bad("\"ab\"", "{\"minLength\": 3}"))
  assert_true(boundary_regression_05_schema_ok("\"abc\"", "{\"maxLength\": 3}"))
  assert_true(
    boundary_regression_05_schema_bad("\"abcd\"", "{\"maxLength\": 3}"),
  )
  assert_true(
    boundary_regression_05_schema_ok(
      "\"abc123\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
  assert_true(
    boundary_regression_05_schema_bad(
      "\"123abc\"", "{\"pattern\": \"^[a-z]+[0-9]+$\"}",
    ),
  )
}

///|
test "boundary_regression_05  schema enum and const" {
  assert_true(
    boundary_regression_05_schema_ok(
      "\"red\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(
    boundary_regression_05_schema_bad(
      "\"blue\"", "{\"enum\": [\"red\", \"green\"]}",
    ),
  )
  assert_true(boundary_regression_05_schema_ok("42", "{\"enum\": [42, 43]}"))
  assert_true(boundary_regression_05_schema_bad("44", "{\"enum\": [42, 43]}"))
  assert_true(boundary_regression_05_schema_ok("\"a\"", "{\"const\": \"a\"}"))
  assert_true(boundary_regression_05_schema_bad("\"b\"", "{\"const\": \"a\"}"))
}

///|
test "boundary_regression_05  schema array items and counts" {
  assert_true(
    boundary_regression_05_schema_ok(
      "[1, 2]", "{\"items\": {\"type\": \"number\"}}",
    ),
  )
  assert_true(
    boundary_regression_05_schema_bad(
      "[1, \"x\"]", "{\"items\": {\"type\": \"number\"}}",
    ),
  )
  assert_true(boundary_regression_05_schema_ok("[1, 2]", "{\"minItems\": 2}"))
  assert_true(boundary_regression_05_schema_bad("[1]", "{\"minItems\": 2}"))
  assert_true(boundary_regression_05_schema_ok("[1]", "{\"maxItems\": 1}"))
  assert_true(boundary_regression_05_schema_bad("[1, 2]", "{\"maxItems\": 1}"))
  assert_true(
    boundary_regression_05_schema_ok("[1, 2]", "{\"uniqueItems\": true}"),
  )
  assert_true(
    boundary_regression_05_schema_bad("[1, 1]", "{\"uniqueItems\": true}"),
  )
}

///|
test "boundary_regression_05  schema object properties" {
  let schema = "{\"properties\": {\"name\": {\"type\": \"string\"}, \"age\": {\"type\": \"integer\", \"minimum\": 0}}}"
  assert_true(
    boundary_regression_05_schema_ok("{\"name\": \"a\", \"age\": 3}", schema),
  )
  assert_true(
    boundary_regression_05_schema_bad("{\"name\": 1, \"age\": 3}", schema),
  )
  assert_true(
    boundary_regression_05_schema_bad("{\"name\": \"a\", \"age\": -1}", schema),
  )
  assert_true(boundary_regression_05_schema_ok("{}", schema))
  assert_true(
    boundary_regression_05_schema_bad(
      "{\"name\": \"a\", \"extra\": 1}", "{\"properties\": {\"name\": {\"type\": \"string\"}}, \"additionalProperties\": false}",
    ),
  )
}

///|
test "boundary_regression_05  schema nested and invalid schema text" {
  let schema = "{\"type\": \"object\", \"properties\": {\"a\": {\"type\": \"object\", \"properties\": {\"b\": {\"type\": \"string\"}}}}}"
  assert_true(
    boundary_regression_05_schema_ok("{\"a\": {\"b\": \"x\"}}", schema),
  )
  assert_true(boundary_regression_05_schema_bad("{\"a\": {\"b\": 1}}", schema))
  match @moonmark.json_schema_validate_text("1", "{bad") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.json_schema_validate_text("{bad", "{}") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

// ------------------------------------------------------------------
// Conversion
// ------------------------------------------------------------------

///|
test "boundary_regression_05  json to toml round-trip basic" {
  assert_true(
    boundary_regression_05_json_to_toml_roundtrip(
      "{\"a\": 1, \"b\": \"x\", \"c\": true}",
    ),
  )
  assert_true(
    boundary_regression_05_json_to_toml_roundtrip("{\"nested\": {\"x\": 1}}"),
  )
  assert_true(
    boundary_regression_05_json_to_toml_roundtrip("{\"arr\": [1, 2, 3]}"),
  )
  assert_true(boundary_regression_05_json_to_toml_roundtrip("{}"))
}

///|
test "boundary_regression_05  json to toml rejects non-object top level" {
  match @moonmark.json_to_toml_text("[1, 2]") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.json_to_toml_text("\"str\"") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.json_to_toml_text("42") {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_05  toml to json round-trip basic" {
  assert_true(
    boundary_regression_05_toml_to_json_roundtrip("a = 1\nb = \"x\"\n"),
  )
  assert_true(
    boundary_regression_05_toml_to_json_roundtrip("[t]\nx = [1, 2]\n"),
  )
  assert_true(boundary_regression_05_toml_to_json_roundtrip("a = 1979-05-27\n"))
  assert_true(boundary_regression_05_toml_to_json_roundtrip(""))
}

///|
test "boundary_regression_05  toml to json exact output" {
  match @moonmark.toml_to_json_text("a = 1\n", @moonmark.TomlVersion::V10) {
    Ok(j) => assert_eq(j, "{\"a\":1}")
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_to_json_text(
      "a = \"s\"\nb = true\n",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(j) => {
      assert_true(j.contains("\"a\":\"s\""))
      assert_true(j.contains("\"b\":true"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "boundary_regression_05  toml to json rejects non-finite floats" {
  match @moonmark.toml_to_json_text("a = inf\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.toml_to_json_text("a = nan\n", @moonmark.TomlVersion::V10) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

///|
test "boundary_regression_05  json toml round-trip preserves values" {
  let json = "{\"title\": \"demo\", \"count\": 3, \"tags\": [\"a\", \"b\"]}"
  match @moonmark.json_to_toml_text(json) {
    Ok(toml) =>
      match @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10) {
        Ok(back) => {
          assert_true(boundary_regression_05_json_ok(back))
          assert_true(back.contains("\"title\":\"demo\""))
          assert_true(back.contains("\"count\":3"))
        }
        Err(_) => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

// ------------------------------------------------------------------
// Tools: TOC, export, analysis, diff, streaming
// ------------------------------------------------------------------

///|
test "boundary_regression_05  toc slugify boundaries" {
  assert_eq(@moonmark.slugify("Hello World"), "hello-world")
  assert_eq(@moonmark.slugify("A_B C"), "a_b-c")
  assert_eq(@moonmark.slugify("C++ Guide!"), "c-guide")
  assert_eq(@moonmark.slugify(""), "")
  assert_eq(@moonmark.slugify("already-slug"), "already-slug")
}

///|
test "boundary_regression_05  toc entries and markdown rendering" {
  let entries = @moonmark.table_of_contents("# A\n## B\n# C\n")
  assert_eq(entries.length(), 3)
  assert_eq(entries[1].level, 2)
  assert_eq(entries[2].anchor, "c")
  let md = @moonmark.render_toc_markdown(entries)
  assert_true(md.contains("# A") || md.contains("A"))
  let html = @moonmark.render_toc(entries)
  assert_true(html.contains("<ul>"))
  assert_true(html.contains("href=\"#a\""))
}

///|
test "boundary_regression_05  plain text export strips markup" {
  let text = @moonmark.to_plain_text("# Hi\n\nSome *em* and **strong** text.\n")
  assert_true(text.contains("Hi"))
  assert_true(text.contains("Some em and strong text."))
  assert_true(!text.contains("<h1>"))
  assert_true(!text.contains("*em*"))
}

///|
test "boundary_regression_05  latex export keeps content" {
  let latex = @moonmark.to_latex("# Title\n\nA paragraph.\n")
  assert_true(latex.contains("Title"))
  assert_true(latex.contains("A paragraph."))
  assert_true(@moonmark.escape_latex("a_b").contains("a\\_b"))
}

///|
test "boundary_regression_05  analyze counts for a mixed document" {
  let a = @moonmark.analyze_document("# T\n\nHello world.\n\n- one\n- two\n")
  assert_eq(a.headings, 1)
  // The paragraph plus each list item counts as a paragraph.
  assert_eq(a.paragraphs, 3)
  // Heading (1) + paragraph (2) + list items (2) = 5 words.
  assert_eq(a.words, 5)
  assert_true(a.reading_minutes >= 1)
  let report = @moonmark.analyze_report(a)
  assert_true(
    report.contains("T") || report.contains("word") || report.contains("5"),
  )
}

///|
test "boundary_regression_05  diff finds added and removed blocks" {
  let entries = @moonmark.diff_documents("# A\n\nold\n", "# A\n\nnew\n")
  assert_true(entries.length() > 0)
  // diff_counts returns (added, removed, unchanged, changed);
  // a same-kind replacement is a Changed entry.
  let (added, removed, _, changed) = @moonmark.diff_counts(entries)
  assert_true(added + removed + changed > 0)
  let report = @moonmark.diff_report("# A\n\nold\n", "# A\n\nnew\n")
  assert_true(report.contains("old") || report.contains("new"))
}
