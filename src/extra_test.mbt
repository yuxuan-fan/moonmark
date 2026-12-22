///|
/// Blackbox tests for the extra (non-GFM) extensions: definition
/// lists, subscript and superscript. Each test pins a concrete
/// input to its exact output. All three extensions are off by
/// default, so the CommonMark path is pinned literal here too.

///|
fn deflist_opts() -> @moonmark.Options {
  @moonmark.with_definition_lists(@moonmark.commonmark_options())
}

///|
fn sup_opts() -> @moonmark.Options {
  @moonmark.with_superscript(@moonmark.commonmark_options())
}

///|
fn sub_opts() -> @moonmark.Options {
  @moonmark.with_subscript(@moonmark.commonmark_options())
}

///|
test "definition list basic" {
  assert_eq(
    @moonmark.render_with_options("Term\n:   Definition\n", deflist_opts()),
    "<dl>\n<dt>Term</dt>\n<dd>Definition</dd>\n</dl>\n",
  )
  assert_eq(
    @moonmark.render_with_options(
      "Apple\nBanana\n:   Two fruits\n:   Also a company\n",
      deflist_opts(),
    ),
    "<dl>\n<dt>Apple</dt>\n<dt>Banana</dt>\n<dd>Two fruits</dd>\n" +
    "<dd>Also a company</dd>\n</dl>\n",
  )
  // Inline markup inside terms and definitions.
  assert_eq(
    @moonmark.render_with_options(
      "Term *em*\n:   Definition with `code`\n",
      deflist_opts(),
    ),
    "<dl>\n<dt>Term <em>em</em></dt>\n<dd>Definition with <code>code</code></dd>\n</dl>\n",
  )
}

///|
test "definition list continuation lines" {
  assert_eq(
    @moonmark.render_with_options(
      "Term\n:   First line\n  second line\n",
      deflist_opts(),
    ),
    "<dl>\n<dt>Term</dt>\n<dd>First line\nsecond line</dd>\n</dl>\n",
  )
  // A blank line ends the list; what follows is a paragraph.
  assert_eq(
    @moonmark.render_with_options(
      "Term\n:   Definition\n\nAfter\n",
      deflist_opts(),
    ),
    "<dl>\n<dt>Term</dt>\n<dd>Definition</dd>\n</dl>\n<p>After</p>\n",
  )
}

///|
test "definition list inside block quote" {
  assert_eq(
    @moonmark.render_with_options("> Term\n> :   In quote\n", deflist_opts()),
    "<blockquote>\n<dl>\n<dt>Term</dt>\n<dd>In quote</dd>\n</dl>\n</blockquote>\n",
  )
}

///|
test "definition list off by default" {
  assert_eq(
    @moonmark.render("Term\n:   Definition\n"),
    "<p>Term\n:   Definition</p>\n",
  )
  assert_eq(
    @moonmark.render_with_options(
      "Term\n:   Definition\n",
      @moonmark.gfm_options(),
    ),
    "<p>Term\n:   Definition</p>\n",
  )
}

///|
test "definition list needs a definition line" {
  // No definition line after the term: ordinary paragraph.
  assert_eq(
    @moonmark.render_with_options("Term\nNot a def\n", deflist_opts()),
    "<p>Term\nNot a def</p>\n",
  )
  // A blank line before the definition line: not a list.
  assert_eq(
    @moonmark.render_with_options("Term\n\n: def\n", deflist_opts()),
    "<p>Term</p>\n<p>: def</p>\n",
  )
  // `:` without a following space is not a definition line.
  assert_eq(
    @moonmark.render_with_options("Term\n:def\n", deflist_opts()),
    "<p>Term\n:def</p>\n",
  )
  // An empty definition is still a definition.
  assert_eq(
    @moonmark.render_with_options("Term\n:\n", deflist_opts()),
    "<dl>\n<dt>Term</dt>\n<dd></dd>\n</dl>\n",
  )
}

///|
test "definition list term cannot be another block" {
  assert_eq(
    @moonmark.render_with_options("# Heading\n: def\n", deflist_opts()),
    "<h1>Heading</h1>\n<p>: def</p>\n",
  )
}

///|
test "definition list inside a list item" {
  // The list item's own block parse sees the term + definition
  // lines, so the definition list nests inside the item.
  assert_eq(
    @moonmark.render_with_options("- item\n: def\n", deflist_opts()),
    "<ul>\n<li>\n<dl>\n<dt>item</dt>\n<dd>def</dd>\n</dl>\n</li>\n</ul>\n",
  )
}

///|
test "definition list does not eat link reference definitions" {
  // `[a]: /url` stays a link reference definition; `: def`
  // becomes its own paragraph.
  assert_eq(
    @moonmark.render_with_options("[a]: /url\n: def\n", deflist_opts()),
    "<p>: def</p>\n",
  )
  assert_eq(
    @moonmark.render_with_options("[a]: /url\n\n[a]\n", deflist_opts()),
    "<p><a href=\"/url\">a</a></p>\n",
  )
}

///|
test "definition list AST" {
  let (blocks, _) = @moonmark.parse_with_options(
    "Term\n:   Definition\n",
    deflist_opts(),
  )
  assert_eq(blocks.length(), 1)
  assert_true(blocks[0] is @moonmark.Block::DefinitionList(_, _))
  let (plain_blocks, _) = @moonmark.parse("Term\n:   Definition\n")
  assert_true(plain_blocks[0] is @moonmark.Block::Paragraph(_))
}

///|
test "definition list export and analysis" {
  assert_eq(
    @moonmark.to_latex_with_options("Term\n:   Definition\n", deflist_opts()),
    "\\begin{description}\n\\item[Term] Definition\n\\end{description}\n\n",
  )
  assert_eq(
    @moonmark.to_plain_text_with_options(
      "Term\n:   Definition\n",
      deflist_opts(),
    ),
    "Term\n  Definition\n\n",
  )
  // Analysis counts the words in terms and definitions.
  assert_eq(
    @moonmark.analyze_document_with_options(
      "Term\n:   Definition\n",
      deflist_opts(),
    ).words,
    2,
  )
  // Without the extension the same input is one paragraph
  // ("Term", ":" and "Definition" are three words).
  assert_eq(@moonmark.analyze_document("Term\n:   Definition\n").words, 3)
}

///|
test "superscript basic" {
  assert_eq(
    @moonmark.render_with_options("x^2^ + y^2^", sup_opts()),
    "<p>x<sup>2</sup> + y<sup>2</sup></p>\n",
  )
  assert_eq(
    @moonmark.render_with_options("E=mc^2^", sup_opts()),
    "<p>E=mc<sup>2</sup></p>\n",
  )
  // Unmatched carets stay literal.
  assert_eq(
    @moonmark.render_with_options("^a and a^^b", sup_opts()),
    "<p>^a and a^^b</p>\n",
  )
  // A caret run nests, like emphasis runs do.
  assert_eq(
    @moonmark.render_with_options("^^x^^", sup_opts()),
    "<p><sup><sup>x</sup></sup></p>\n",
  )
}

///|
test "superscript across emphasis and code" {
  assert_eq(
    @moonmark.render_with_options("*a ^b^ c*", sup_opts()),
    "<p><em>a <sup>b</sup> c</em></p>\n",
  )
  assert_eq(
    @moonmark.render_with_options("a ^`b`^ c", sup_opts()),
    "<p>a <sup><code>b</code></sup> c</p>\n",
  )
}

///|
test "superscript off by default" {
  assert_eq(@moonmark.render("x^2^"), "<p>x^2^</p>\n")
  assert_eq(
    @moonmark.render_with_options("x^2^", @moonmark.gfm_options()),
    "<p>x^2^</p>\n",
  )
}

///|
test "subscript basic" {
  assert_eq(
    @moonmark.render_with_options("H~2~O and CO~2~", sub_opts()),
    "<p>H<sub>2</sub>O and CO<sub>2</sub></p>\n",
  )
  // A single tilde can open and close across spaces, like a
  // GFM strikethrough delimiter does.
  assert_eq(
    @moonmark.render_with_options("~a and a~", sub_opts()),
    "<p><sub>a and a</sub></p>\n",
  )
  // But a tilde next to a space cannot open.
  assert_eq(@moonmark.render_with_options("~ a~", sub_opts()), "<p>~ a~</p>\n")
  // With subscript alone, a double tilde is not a delimiter.
  assert_eq(
    @moonmark.render_with_options("~~x~~", sub_opts()),
    "<p>~~x~~</p>\n",
  )
}

///|
test "subscript yields to strikethrough" {
  // GFM on: a single tilde is strikethrough, even with the
  // subscript flag set (documented precedence).
  let gfm_sub = @moonmark.with_subscript(@moonmark.gfm_options())
  assert_eq(
    @moonmark.render_with_options("H~2~O ~~gone~~", gfm_sub),
    "<p>H<del>2</del>O <del>gone</del></p>\n",
  )
  // Subscript off by default: `~` is literal text.
  assert_eq(@moonmark.render("H~2~O"), "<p>H~2~O</p>\n")
}

///|
test "extra options combine gfm definition lists superscript" {
  let opts = @moonmark.extra_options()
  assert_eq(
    @moonmark.render_with_options("Term\n:   Definition\n\nx^2^\n", opts),
    "<dl>\n<dt>Term</dt>\n<dd>Definition</dd>\n</dl>\n" +
    "<p>x<sup>2</sup></p>\n",
  )
  // GFM still works under extra options.
  assert_eq(
    @moonmark.render_with_options("| a |\n| --- |\n| 1 |\n", opts),
    "<table>\n<thead>\n<tr>\n<th>a</th>\n</tr>\n</thead>\n" +
    "<tbody>\n<tr>\n<td>1</td>\n</tr>\n</tbody>\n</table>\n",
  )
  // And subscript stays dormant while strikethrough is on.
  assert_eq(
    @moonmark.render_with_options("H~2~O", opts),
    "<p>H<del>2</del>O</p>\n",
  )
}

///|
test "subscript and superscript export" {
  assert_eq(
    @moonmark.to_latex_with_options("H~2~O", sub_opts()),
    "H\\textsubscript{2}O\n\n",
  )
  assert_eq(
    @moonmark.to_latex_with_options("x^2^", sup_opts()),
    "x\\textsuperscript{2}\n\n",
  )
  assert_eq(
    @moonmark.to_plain_text_with_options("H~2~O x^2^", sub_opts()),
    "H2O x^2^\n\n",
  )
  assert_eq(
    @moonmark.to_plain_text_with_options(
      "H~2~O x^2^",
      @moonmark.with_superscript(sub_opts()),
    ),
    "H2O x2\n\n",
  )
}
