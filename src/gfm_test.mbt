///|
/// Blackbox tests for the GFM extensions (`render_gfm` and
/// `render_with_options`). Expected outputs follow cmark-gfm /
/// the GFM spec examples. The CommonMark path is deliberately
/// re-checked here too: with GFM off, GFM syntax must render as
/// plain CommonMark text.

// Run `moon test` to execute.

///|
test "gfm tables" {
  assert_eq(
    @moonmark.render_gfm("| foo | bar |\n| --- | --- |\n| baz | bim |\n"),
    "<table>\n<thead>\n<tr>\n<th>foo</th>\n<th>bar</th>\n</tr>\n" +
    "</thead>\n<tbody>\n<tr>\n<td>baz</td>\n<td>bim</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  assert_eq(
    @moonmark.render_gfm("| foo | bar |\n| :--- | ---: |\n| baz | bim |\n"),
    "<table>\n<thead>\n<tr>\n<th align=\"left\">foo</th>\n" +
    "<th align=\"right\">bar</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n" +
    "<td align=\"left\">baz</td>\n<td align=\"right\">bim</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  // Center alignment and a header without outer pipes.
  assert_eq(
    @moonmark.render_gfm("a | b\n:---: | ---:\n1 | 2\n"),
    "<table>\n<thead>\n<tr>\n<th align=\"center\">a</th>\n" +
    "<th align=\"right\">b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n" +
    "<td align=\"center\">1</td>\n<td align=\"right\">2</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  // A table CAN interrupt a paragraph: the last paragraph line
  // becomes the header (cmark-gfm, extensions.txt: "a table can
  // be recognised when separated from a paragraph of text without
  // an empty line"). Earlier paragraph lines stay a paragraph.
  assert_eq(
    @moonmark.render_gfm("para\n| a | b |\n| --- | --- |\n"),
    "<p>para</p>\n<table>\n<thead>\n<tr>\n<th>a</th>\n<th>b</th>\n" +
    "</tr>\n</thead>\n</table>\n",
  )
  // GFM off: table syntax is an ordinary paragraph.
  assert_eq(
    @moonmark.render("| foo | bar |\n| --- | --- |\n| baz | bim |\n"),
    "<p>| foo | bar |\n| --- | --- |\n| baz | bim |</p>\n",
  )
}

///|
test "gfm strikethrough" {
  assert_eq(
    @moonmark.render_gfm("~~Hi~~ Hello, world!"),
    "<p><del>Hi</del> Hello, world!</p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("This ~~is deleted~~ text."),
    "<p>This <del>is deleted</del> text.</p>\n",
  )
  // Unmatched tildes stay literal.
  assert_eq(@moonmark.render_gfm("~~unclosed"), "<p>~~unclosed</p>\n")
  // GFM off: tildes stay literal.
  assert_eq(@moonmark.render_gfm("x"), "<p>x</p>\n")
  assert_eq(@moonmark.render("~~Hi~~"), "<p>~~Hi~~</p>\n")
}

///|
test "gfm task lists" {
  assert_eq(
    @moonmark.render_gfm("- [ ] foo\n- [x] bar\n"),
    "<ul>\n<li><input type=\"checkbox\" disabled=\"\" /> foo</li>\n" +
    "<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> bar</li>\n</ul>\n",
  )
  assert_eq(
    @moonmark.render_gfm("- [ ] foo\n\n- [X] bar\n"),
    "<ul>\n<li>\n<p><input type=\"checkbox\" disabled=\"\" /> foo</p>\n" +
    "</li>\n<li>\n<p><input type=\"checkbox\" checked=\"\" disabled=\"\" /> bar</p>\n" +
    "</li>\n</ul>\n",
  )
  // `[y]` is not a task marker.
  assert_eq(
    @moonmark.render_gfm("- [y] foo\n"),
    "<ul>\n<li>[y] foo</li>\n</ul>\n",
  )
  // GFM off: markers stay literal.
  assert_eq(@moonmark.render("- [ ] foo\n"), "<ul>\n<li>[ ] foo</li>\n</ul>\n")
}

///|
test "gfm extended autolinks" {
  assert_eq(
    @moonmark.render_gfm("www.commonmark.org"),
    "<p><a href=\"http://www.commonmark.org\">www.commonmark.org</a></p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("Visit www.commonmark.org/a.b."),
    "<p>Visit <a href=\"http://www.commonmark.org/a.b\">www.commonmark.org/a.b</a>.</p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("Visit https://example.com/path_(x)."),
    "<p>Visit <a href=\"https://example.com/path_(x)\">https://example.com/path_(x)</a>.</p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("foo@bar.baz"),
    "<p><a href=\"mailto:foo@bar.baz\">foo@bar.baz</a></p>\n",
  )
  // Not an email: no dot in the domain.
  assert_eq(@moonmark.render_gfm("foo@bar"), "<p>foo@bar</p>\n")
  // GFM off: bare URLs stay literal.
  assert_eq(@moonmark.render_gfm("x"), "<p>x</p>\n")
  assert_eq(
    @moonmark.render("www.commonmark.org"),
    "<p>www.commonmark.org</p>\n",
  )
}

///|
test "gfm footnotes" {
  let got = @moonmark.render_gfm(
    "Here is a footnote reference,[^1] and another.[^longnote]\n\n" +
    "[^1]: Here is the footnote.\n\n" +
    "[^longnote]: Here's one with multiple blocks.\n",
  )
  assert_eq(
    got,
    "<p>Here is a footnote reference," +
    "<sup class=\"footnote-ref\"><a href=\"#fn-1\" id=\"fnref-1\" data-footnote-ref>1</a></sup>" +
    " and another." +
    "<sup class=\"footnote-ref\"><a href=\"#fn-longnote\" id=\"fnref-longnote\" data-footnote-ref>2</a></sup></p>\n" +
    "<section class=\"footnotes\" data-footnotes>\n<ol>\n" +
    "<li id=\"fn-1\">\n<p>Here is the footnote. " +
    "<a href=\"#fnref-1\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"1\" aria-label=\"Back to reference 1\">↩</a></p>\n</li>\n" +
    "<li id=\"fn-longnote\">\n<p>Here's one with multiple blocks. " +
    "<a href=\"#fnref-longnote\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"2\" aria-label=\"Back to reference 2\">↩</a></p>\n</li>\n" +
    "</ol>\n</section>\n",
  )
  // A reference to an undefined footnote stays literal text.
  assert_eq(
    @moonmark.render_gfm("See [^missing].\n"),
    "<p>See [^missing].</p>\n",
  )
  // GFM off: `[^1]: Note.` is an ordinary CommonMark link
  // reference definition, so `Text[^1]` becomes a link.
  assert_eq(
    @moonmark.render("Text[^1].\n\n[^1]: Note.\n"),
    "<p>Text<a href=\"Note.\">^1</a>.</p>\n",
  )
}

///|
test "gfm options are individually switchable" {
  let tables_only = @moonmark.Options::{
    gfm: true,
    tables: true,
    strikethrough: false,
    task_lists: false,
    autolinks: false,
    footnotes: false,
    tagfilter: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: false,
  }
  assert_eq(
    @moonmark.render_with_options(
      "| a |\n| --- |\n| b |\n\n~~x~~\n", tables_only,
    ),
    "<table>\n<thead>\n<tr>\n<th>a</th>\n</tr>\n</thead>\n" +
    "<tbody>\n<tr>\n<td>b</td>\n</tr>\n</tbody>\n</table>\n" +
    "<p>~~x~~</p>\n",
  )
  // render_gfm and render_with_options(gfm_options()) agree.
  let md = "# T\n\n| a | b |\n| --- | --- |\n| 1 | 2 |\n\n- [x] done\n\n~~gone~~ www.example.com\n"
  assert_eq(
    @moonmark.render_gfm(md),
    @moonmark.render_with_options(md, @moonmark.gfm_options()),
  )
}

///|
test "gfm tagfilter escapes disallowed tags" {
  // Disallowed tags (GFM spec list) are escaped, allowed tags
  // pass through — both inline and in HTML blocks, and with any
  // casing.
  assert_eq(
    @moonmark.render_gfm("<strong> <title> <style> <em>\n"),
    "<p><strong> &lt;title> &lt;style> <em></p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("a <script>alert(1)</script> b\n"),
    "<p>a &lt;script>alert(1)&lt;/script> b</p>\n",
  )
  // A line starting with `<SCRIPT>` is an HTML block (type 1),
  // so there is no `<p>` wrapper — only the tags are filtered.
  assert_eq(
    @moonmark.render_gfm("<SCRIPT>caps</SCRIPT>\n"),
    "&lt;SCRIPT>caps&lt;/SCRIPT>\n",
  )
  // A tag whose name merely starts with a disallowed one is fine.
  assert_eq(
    @moonmark.render_gfm("<scriptx>ok</scriptx>\n"),
    "<p><scriptx>ok</scriptx></p>\n",
  )
  // Plain CommonMark does not filter: `render` keeps the tags.
  assert_eq(@moonmark.render("<title>x</title>\n"), "<title>x</title>\n")
  // The filter is individually switchable off inside GFM options.
  let no_filter = @moonmark.Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: false,
  }
  assert_eq(
    @moonmark.render_with_options("<title>x</title>\n", no_filter),
    "<title>x</title>\n",
  )
}
