///|
/// GFM boundary and regression tests: footnote bodies with nested
/// blocks, table column counts, strikethrough delimiter flanking,
/// and nested task lists. Expected outputs were verified against
/// the CLI (`moon run cmd/main -- --gfm ...`) before being locked
/// in here.

// Run `moon test` to execute.

///|
test "gfm footnotes nested blocks" {
  // A nested list inside a footnote body.
  assert_eq(
    @moonmark.render_gfm(
      "Text[^1].\n\n[^1]: First line\n  - item a\n  - item b\n",
    ),
    "<p>Text" +
    "<sup class=\"footnote-ref\"><a href=\"#fn-1\" id=\"fnref-1\" data-footnote-ref>1</a></sup>.</p>\n" +
    "<section class=\"footnotes\" data-footnotes>\n<ol>\n" +
    "<li id=\"fn-1\">\n<p>First line</p>\n<ul>\n<li>item a</li>\n<li>item b</li>\n</ul>\n" +
    "<a href=\"#fnref-1\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"1\" aria-label=\"Back to reference 1\">↩</a>\n</li>\n" +
    "</ol>\n</section>\n",
  )
  // A fenced code block after a blank line inside the body: the
  // blank line must not cut the definition short (regression:
  // the code block used to leak into the main document).
  let code_note = @moonmark.render_gfm(
    "Text[^1].\n\n[^1]: First line\n\n  ```\n  code here\n  ```\n",
  )
  assert_true(code_note.contains("<pre><code>code here\n</code></pre>"))
  assert_true(code_note.contains("<li id=\"fn-1\">\n<p>First line</p>"))
  assert_true(!code_note.contains("</section>\n<pre>"))
  // Two paragraphs in one footnote: the backref lands at the end
  // of the last paragraph.
  assert_eq(
    @moonmark.render_gfm("Text[^1].\n\n[^1]: Para one.\n\n  Para two.\n"),
    "<p>Text" +
    "<sup class=\"footnote-ref\"><a href=\"#fn-1\" id=\"fnref-1\" data-footnote-ref>1</a></sup>.</p>\n" +
    "<section class=\"footnotes\" data-footnotes>\n<ol>\n" +
    "<li id=\"fn-1\">\n<p>Para one.</p>\n<p>Para two. " +
    "<a href=\"#fnref-1\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"1\" aria-label=\"Back to reference 1\">↩</a></p>\n</li>\n" +
    "</ol>\n</section>\n",
  )
  // A blank line after a definition still separates the following
  // top-level paragraph (it is not swallowed by the definition).
  assert_eq(
    @moonmark.render_gfm("Para one.[^1]\n\n[^1]: The note.\n\nPara two.\n"),
    "<p>Para one." +
    "<sup class=\"footnote-ref\"><a href=\"#fn-1\" id=\"fnref-1\" data-footnote-ref>1</a></sup></p>\n" +
    "<p>Para two.</p>\n" +
    "<section class=\"footnotes\" data-footnotes>\n<ol>\n" +
    "<li id=\"fn-1\">\n<p>The note. " +
    "<a href=\"#fnref-1\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"1\" aria-label=\"Back to reference 1\">↩</a></p>\n</li>\n" +
    "</ol>\n</section>\n",
  )
  // GFM works inside a footnote body (strikethrough, code span).
  let gfm_note = @moonmark.render_gfm(
    "See[^1].\n\n[^1]: ~~gone~~ and `code`.\n",
  )
  assert_true(gfm_note.contains("<del>gone</del> and <code>code</code>"))
  // A nested list with a sub-list inside the body.
  let sublist = @moonmark.render_gfm(
    "See[^1].\n\n[^1]: Top\n  - a\n    - a1\n  - b\n",
  )
  assert_true(sublist.contains("<li>a\n<ul>\n<li>a1</li>\n</ul>\n</li>"))
  assert_true(sublist.contains("<li>b</li>"))
}

///|
test "gfm tables column boundaries" {
  // A row with fewer cells is padded; extra cells are dropped.
  assert_eq(
    @moonmark.render_gfm("| a | b |\n| --- | --- |\n| 1 |\n| 1 | 2 | 3 |\n"),
    "<table>\n<thead>\n<tr>\n<th>a</th>\n<th>b</th>\n</tr>\n</thead>\n" +
    "<tbody>\n<tr>\n<td>1</td>\n<td></td>\n</tr>\n<tr>\n<td>1</td>\n<td>2</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  // A delimiter cell needs only one hyphen (cmark-gfm accepts
  // `|-|` as a delimiter), so `--` is a delimiter: this is a
  // table, not a paragraph.
  assert_eq(
    @moonmark.render_gfm("a | b\n-- | --\n1 | 2\n"),
    "<table>\n<thead>\n<tr>\n<th>a</th>\n<th>b</th>\n</tr>\n" +
    "</thead>\n<tbody>\n<tr>\n<td>1</td>\n<td>2</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  // Likewise `:-` / `-:` are delimiters (one hyphen plus a
  // colon): left and right alignment.
  assert_eq(
    @moonmark.render_gfm("a | b\n:- | -:\n1 | 2\n"),
    "<table>\n<thead>\n<tr>\n<th align=\"left\">a</th>\n" +
    "<th align=\"right\">b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n" +
    "<td align=\"left\">1</td>\n<td align=\"right\">2</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  assert_eq(
    @moonmark.render_gfm("a | b\n:-- | --:\n1 | 2\n"),
    "<table>\n<thead>\n<tr>\n<th align=\"left\">a</th>\n" +
    "<th align=\"right\">b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n" +
    "<td align=\"left\">1</td>\n<td align=\"right\">2</td>\n</tr>\n" +
    "</tbody>\n</table>\n",
  )
  // Delimiter columns must match the header column count.
  assert_eq(
    @moonmark.render_gfm("a | b | c\n--- | ---\n1 | 2 | 3\n"),
    "<p>a | b | c\n--- | ---\n1 | 2 | 3</p>\n",
  )
  // A single-column table works.
  assert_eq(
    @moonmark.render_gfm("| a |\n| --- |\n| 1 |\n"),
    "<table>\n<thead>\n<tr>\n<th>a</th>\n</tr>\n</thead>\n<tbody>\n" +
    "<tr>\n<td>1</td>\n</tr>\n</tbody>\n</table>\n",
  )
  // A row with no pipe is still a row (cmark-gfm spec example:
  // a bare `bar` line after a table header is a single-cell row,
  // padded with empty cells). Only a blank line ends the table.
  let mixed = @moonmark.render_gfm(
    "| a | b |\n| --- | --- |\n| 1 | 2 |\nplain line\n",
  )
  assert_true(mixed.contains("</table>"))
  assert_true(mixed.contains("<td>plain line</td>"))
  assert_true(mixed.contains("<td></td>"))
}

///|
test "gfm strikethrough boundaries" {
  // Runs that cannot open or close stay literal; a run of three
  // or more tildes is never a delimiter (cmark-gfm
  // strikethrough.c), so `~~~x~~~` stays fully literal, and a
  // single tilde works too (`~a~` is a strikethrough).
  // Flanking follows the `*` rules (verified against the
  // cmark-gfm 0.29.0 binary): `~~a~~b` is `<del>a</del>b`, and
  // `~~a ~~b~~ c~~` nests as `<del>a <del>b</del> c</del>`.
  assert_eq(
    @moonmark.render_gfm(
      "~~ ~~ and ~~~~ and ~~a~~b and ~~a~~ c and ~~~x~~~ and ~~a ~~b~~ c~~",
    ),
    "<p>~~ ~~ and ~~~~ and <del>a</del>b and <del>a</del> c and " +
    "~~~x~~~ and <del>a <del>b</del> c</del></p>\n",
  )
  assert_eq(
    @moonmark.render_gfm("A proper ~strikethrough~ and ~~both~~."),
    "<p>A proper <del>strikethrough</del> and <del>both</del>.</p>\n",
  )
  // A plain pair still works, and nesting with emphasis works.
  assert_eq(
    @moonmark.render_gfm("~~gone~~ and **~~both~~**"),
    "<p><del>gone</del> and <strong><del>both</del></strong></p>\n",
  )
  // Unmatched tildes stay literal.
  assert_eq(@moonmark.render_gfm("~~unclosed"), "<p>~~unclosed</p>\n")
  assert_eq(@moonmark.render_gfm("closed~~"), "<p>closed~~</p>\n")
  // A single tilde is never a delimiter.
  assert_eq(@moonmark.render_gfm("a ~ b ~ c"), "<p>a ~ b ~ c</p>\n")
}

///|
test "gfm task lists nested" {
  assert_eq(
    @moonmark.render_gfm(
      "- [ ] outer\n  - [x] inner\n  - [ ] inner2\n- [x] done\n",
    ),
    "<ul>\n<li><input type=\"checkbox\" disabled=\"\" /> outer\n<ul>\n" +
    "<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> inner</li>\n" +
    "<li><input type=\"checkbox\" disabled=\"\" /> inner2</li>\n</ul>\n</li>\n" +
    "<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> done</li>\n</ul>\n",
  )
  // A task marker must be at the start of the item text.
  assert_eq(
    @moonmark.render_gfm("- text [ ] not a task\n"),
    "<ul>\n<li>text [ ] not a task</li>\n</ul>\n",
  )
  // `[ ]` without a following space is not a marker.
  assert_eq(@moonmark.render_gfm("- [ ]x\n"), "<ul>\n<li>[ ]x</li>\n</ul>\n")
}

///|
test "gfm autolinks boundaries" {
  // A sentence-final dot stays outside the email link.
  assert_eq(
    @moonmark.render_gfm("mail foo@bar.baz."),
    "<p>mail <a href=\"mailto:foo@bar.baz\">foo@bar.baz</a>.</p>\n",
  )
  // Trailing punctuation is stripped from bare URLs.
  assert_eq(
    @moonmark.render_gfm("See https://example.com/a, ok?"),
    "<p>See <a href=\"https://example.com/a\">https://example.com/a</a>, ok?</p>\n",
  )
  // `www.` with no dot after it is not a link.
  assert_eq(@moonmark.render_gfm("visit www."), "<p>visit www.</p>\n")
  assert_eq(@moonmark.render_gfm("visit www.a"), "<p>visit www.a</p>\n")
  // An email inside parentheses keeps the parens outside the link.
  assert_eq(
    @moonmark.render_gfm("(foo@bar.baz)"),
    "<p>(<a href=\"mailto:foo@bar.baz\">foo@bar.baz</a>)</p>\n",
  )
}

///|
test "gfm footnotes first definition wins" {
  let got = @moonmark.render_gfm(
    "Text[^a] and [^b].\n\n[^a]: First.\n\n[^a]: Second.\n\n[^b]: Bee.\n",
  )
  assert_true(got.contains("First."))
  assert_true(!got.contains("Second."))
  assert_true(got.contains("<li id=\"fn-b\">\n<p>Bee."))
}

///|
test "gfm footnotes numbering follows first use" {
  let got = @moonmark.render_gfm(
    "B[^b] then A[^a].\n\n[^a]: Aye.\n\n[^b]: Bee.\n",
  )
  // `b` is referenced first, so it is number 1 even though its
  // definition comes second.
  assert_true(
    got.contains("<a href=\"#fn-b\" id=\"fnref-b\" data-footnote-ref>1</a>"),
  )
  assert_true(
    got.contains("<a href=\"#fn-a\" id=\"fnref-a\" data-footnote-ref>2</a>"),
  )
  // The footnotes section lists them in first-use order too.
  assert_true(got.contains("<li id=\"fn-b\">\n<p>Bee."))
}

///|
test "gfm table with escaped pipe in cell" {
  let html = @moonmark.render_gfm("| a |\n| --- |\n| x \\| y |\n")
  assert_true(html.contains("x | y"))
  assert_true(html.contains("<table>"))
}

///|
test "gfm strikethrough inside emphasis" {
  let html = @moonmark.render_gfm("*a ~~b~~ c*")
  assert_true(html.contains("<em>a <del>b</del> c</em>"))
}

///|
test "gfm task list in ordered list" {
  let html = @moonmark.render_gfm("1. [x] done\n2. [ ] todo\n")
  assert_true(html.contains("checked=\"\""))
  assert_true(html.contains("done"))
  assert_true(html.contains("todo"))
}
