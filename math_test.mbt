///|
/// Blackbox tests for the math extension: inline `$...$`,
/// display `$$...$$` and display math blocks. Math is opt-in
/// (`Options.math`, `render_math`, `math_options`); with it off
/// every `$` stays literal text, pinned here so the CommonMark
/// path cannot regress.

///|
fn math_opts() -> @moonmark.Options {
  @moonmark.with_math(@moonmark.commonmark_options())
}

///|
test "math inline basic" {
  assert_eq(
    @moonmark.render_math("The value $E = mc^2$ is famous.\n"),
    "<p>The value <span class=\"math-inline\">E = mc^2</span> is famous.</p>\n",
  )
  assert_eq(
    @moonmark.render_math("$a$ and $b$ and $c$\n"),
    "<p><span class=\"math-inline\">a</span> and <span class=\"math-inline\">b</span> and <span class=\"math-inline\">c</span></p>\n",
  )
  // A formula at the very start and end of a paragraph.
  assert_eq(
    @moonmark.render_math("$x^2$\n"),
    "<p><span class=\"math-inline\">x^2</span></p>\n",
  )
}

///|
test "math display inline" {
  assert_eq(
    @moonmark.render_math("See $$x^2 + y^2 = z^2$$ below.\n"),
    "<p>See <span class=\"math-display\">x^2 + y^2 = z^2</span> below.</p>\n",
  )
  // Display math inside emphasis still renders.
  assert_eq(
    @moonmark.render_math("*a $$b$$ c*\n"),
    "<p><em>a <span class=\"math-display\">b</span> c</em></p>\n",
  )
}

///|
test "math block single line" {
  assert_eq(
    @moonmark.render_math("$$E = mc^2$$\n"),
    "<div class=\"math-display\">E = mc^2</div>\n",
  )
  // Text after the closing $$ on the same line is ignored.
  assert_eq(
    @moonmark.render_math("$$x$$ trailing\n"),
    "<div class=\"math-display\">x</div>\n",
  )
}

///|
test "math block multi-line" {
  assert_eq(
    @moonmark.render_math("$$\nE = mc^2\n$$\n"),
    "<div class=\"math-display\">E = mc^2</div>\n",
  )
  assert_eq(
    @moonmark.render_math("$$\n\\frac{a}{b}\n+ c\n$$\n"),
    "<div class=\"math-display\">\\frac{a}{b}\n+ c</div>\n",
  )
  // Content on the opening line is kept.
  assert_eq(
    @moonmark.render_math("$$x + y\n+ z\n$$\n"),
    "<div class=\"math-display\">x + y\n+ z</div>\n",
  )
}

///|
test "math block interrupts paragraph" {
  assert_eq(
    @moonmark.render_math("Intro text\n$$x^2$$\n"),
    "<p>Intro text</p>\n<div class=\"math-display\">x^2</div>\n",
  )
  assert_eq(
    @moonmark.render_math("Para\n\n$$x$$\n\nAfter\n"),
    "<p>Para</p>\n<div class=\"math-display\">x</div>\n<p>After</p>\n",
  )
}

///|
test "math off by default" {
  assert_eq(@moonmark.render("$x$\n"), "<p>$x$</p>\n")
  assert_eq(@moonmark.render("$$x$$\n"), "<p>$$x$$</p>\n")
  assert_eq(
    @moonmark.render("$$\nE = mc^2\n$$\n"),
    "<p>$$\nE = mc^2\n$$</p>\n",
  )
}

///|
test "math unmatched dollars stay literal" {
  assert_eq(
    @moonmark.render_math("$x and more\n"),
    "<p>$x and more</p>\n",
  )
  assert_eq(
    @moonmark.render_math("No closing $$\n"),
    "<p>No closing $$</p>\n",
  )
  // An unterminated math block never swallows the document.
  assert_eq(
    @moonmark.render_math("$$\nx + y\n"),
    "<p>$$\nx + y</p>\n",
  )
}

///|
test "math price-like text stays literal" {
  assert_eq(
    @moonmark.render_math("It costs $5 and $10.\n"),
    "<p>It costs $5 and $10.</p>\n",
  )
  assert_eq(
    @moonmark.render_math("$5\n"),
    "<p>$5</p>\n",
  )
}

///|
test "math space guards stay literal" {
  // Space right after the opening $ or before the closing $.
  assert_eq(@moonmark.render_math("$ x$\n"), "<p>$ x$</p>\n")
  assert_eq(@moonmark.render_math("$x $\n"), "<p>$x $</p>\n")
  assert_eq(@moonmark.render_math("$$ x$$\n"), "<p>$$ x$$</p>\n")
  // Empty math is literal.
  assert_eq(@moonmark.render_math("$$\n"), "<p>$$</p>\n")
  assert_eq(@moonmark.render_math("$$$$\n"), "<p>$$$$</p>\n")
  // An empty `$$` pair is not a math block: the lines stay one
  // paragraph, dollars literal.
  assert_eq(
    @moonmark.render_math("$$\n$$\n"),
    "<p>$$\n$$</p>\n",
  )
}

///|
test "math escaped dollar stays literal" {
  assert_eq(
    @moonmark.render_math("\\$x$ not math\n"),
    "<p>$x$ not math</p>\n",
  )
}

///|
test "math inside code span is not math" {
  assert_eq(
    @moonmark.render_math("`$x$` and $y$\n"),
    "<p><code>$x$</code> and <span class=\"math-inline\">y</span></p>\n",
  )
  assert_eq(
    @moonmark.render_math("```\n$x$\n```\n"),
    "<pre><code>$x$\n</code></pre>\n",
  )
}

///|
test "math in heading list and quote" {
  assert_eq(
    @moonmark.render_math("# $E = mc^2$\n"),
    "<h1><span class=\"math-inline\">E = mc^2</span></h1>\n",
  )
  assert_eq(
    @moonmark.render_math("- $a$ and $b$\n"),
    "<ul>\n<li><span class=\"math-inline\">a</span> and <span class=\"math-inline\">b</span></li>\n</ul>\n",
  )
  assert_eq(
    @moonmark.render_math("> $E$\n"),
    "<blockquote>\n<p><span class=\"math-inline\">E</span></p>\n</blockquote>\n",
  )
}

///|
test "math content is escaped" {
  assert_eq(
    @moonmark.render_math("$a < b$ and $x & y$\n"),
    "<p><span class=\"math-inline\">a &lt; b</span> and <span class=\"math-inline\">x &amp; y</span></p>\n",
  )
  assert_eq(
    @moonmark.render_math("$$<script>alert(1)</script>$$\n"),
    "<div class=\"math-display\">&lt;script&gt;alert(1)&lt;/script&gt;</div>\n",
  )
}

///|
test "math does not parse markdown inside" {
  assert_eq(
    @moonmark.render_math("$x * y$ and *em*\n"),
    "<p><span class=\"math-inline\">x * y</span> and <em>em</em></p>\n",
  )
  assert_eq(
    @moonmark.render_math("$a [b](c)$\n"),
    "<p><span class=\"math-inline\">a [b](c)</span></p>\n",
  )
}

///|
test "math indented dollars are code" {
  assert_eq(
    @moonmark.render_math("    $$x$$\n"),
    "<pre><code>$$x$$\n</code></pre>\n",
  )
}

///|
test "math with gfm options" {
  // math_options(): GFM + extra + math.
  assert_eq(
    @moonmark.render_with_options(
      "| $x$ |\n| --- |\n| $y$ |\n",
      @moonmark.math_options(),
    ),
    "<table>\n<thead>\n<tr>\n<th><span class=\"math-inline\">x</span></th>\n</tr>\n</thead>\n<tbody>\n<tr>\n<td><span class=\"math-inline\">y</span></td>\n</tr>\n</tbody>\n</table>\n",
  )
  assert_eq(
    @moonmark.render_with_options(
      "~~gone~~ and $kept$\n",
      @moonmark.math_options(),
    ),
    "<p><del>gone</del> and <span class=\"math-inline\">kept</span></p>\n",
  )
}

///|
test "math with_math helper preserves other options" {
  let opts = @moonmark.with_math(@moonmark.gfm_options())
  assert_eq(
    @moonmark.render_with_options("$x$ and ~~y~~\n", opts),
    "<p><span class=\"math-inline\">x</span> and <del>y</del></p>\n",
  )
  // with_math on CommonMark options is render_math.
  assert_eq(
    @moonmark.render_with_options("$x$\n", math_opts()),
    @moonmark.render_math("$x$\n"),
  )
}

///|
test "math latex export passes formulas through" {
  let latex = @moonmark.to_latex_with_options(
    "Value $E = mc^2$.\n\n$$x^2$$\n",
    math_opts(),
  )
  assert_true(latex.contains("$E = mc^2$"))
  assert_true(latex.contains("$$x^2$$"))
  // Plain text keeps the formula text, without delimiters.
  let text = @moonmark.to_plain_text_with_options(
    "Value $E = mc^2$.\n\n$$x^2$$\n",
    math_opts(),
  )
  assert_true(text.contains("E = mc^2"))
  assert_true(text.contains("x^2"))
}

///|
test "math diff sees formula blocks" {
  let entries = @moonmark.diff_documents_with_options(
    "$$x$$\n",
    "$$y$$\n",
    math_opts(),
  )
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 0)
  assert_eq(changed, 1)
  let same = @moonmark.diff_documents_with_options(
    "$$x$$\n",
    "$$x$$\n",
    math_opts(),
  )
  let (_, _, unchanged2, _) = @moonmark.diff_counts(same)
  assert_eq(unchanged2, 1)
}

///|
test "math ast nodes are public" {
  let (blocks, _) = @moonmark.parse_with_options("$$x$$\n", math_opts())
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0] is @moonmark.MathBlock(_))
  let (blocks2, _) = @moonmark.parse_with_options("$x$\n", math_opts())
  assert_eq(blocks2.length(), 1)
  assert_true(blocks2[0] is @moonmark.Paragraph(_))
  let inlines = @moonmark.parse_inline_text("$x$")
  // Without options, parse_inline_text is CommonMark: no math.
  assert_true(inlines[0] is @moonmark.Text(_))
}
