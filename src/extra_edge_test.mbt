///|
/// Extra boundary and cross-feature tests for the v0.8.0
/// extensions: definition lists, subscript and superscript
/// combined with headings, links, exports, streaming, diff
/// and the full-page renderer.

///|
test "extra extensions in headings and links" {
  let sup = @moonmark.with_superscript(@moonmark.commonmark_options())
  assert_eq(
    @moonmark.render_with_options("# x^2^", sup),
    "<h1>x<sup>2</sup></h1>\n",
  )
  let sub = @moonmark.with_subscript(@moonmark.commonmark_options())
  assert_eq(
    @moonmark.render_with_options("[H~2~O](https://example.com)", sub),
    "<p><a href=\"https://example.com\">H<sub>2</sub>O</a></p>\n",
  )
  // Superscript inside a link label works too.
  assert_eq(
    @moonmark.render_with_options("[x^2^](https://example.com)", sup),
    "<p><a href=\"https://example.com\">x<sup>2</sup></a></p>\n",
  )
}

///|
test "extra extensions with unicode terms" {
  let opts = @moonmark.with_definition_lists(@moonmark.commonmark_options())
  assert_eq(
    @moonmark.render_with_options("苹果\n:   一种水果\n", opts),
    "<dl>\n<dt>苹果</dt>\n<dd>一种水果</dd>\n</dl>\n",
  )
}

///|
test "extra extensions in full page rendering" {
  let html = @moonmark.render_page_with_options(
    "# Glossary\n\nTerm\n:   Definition\n\nx^2^\n",
    "",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("<sup>2</sup>"))
  assert_true(html.contains("<title>Glossary</title>"))
}

///|
test "definition list diff" {
  let opts = @moonmark.with_definition_lists(@moonmark.commonmark_options())
  // A definition list is not word-diffable (only paragraphs,
  // headings, quotes and lists are), so a changed definition
  // counts as one removed + one added block.
  let (added, removed, unchanged, changed) = @moonmark.diff_counts(
    @moonmark.diff_documents_with_options(
      "Term\n:   Old\n", "Term\n:   New\n", opts,
    ),
  )
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 0)
  assert_eq(changed, 0)
}

///|
test "definition list streams like the whole document" {
  let opts = @moonmark.extra_options()
  let md = "Term\n:   Definition\n\nx^2^\n"
  // Feeding the document in two chunks and finishing must
  // equal the one-shot render.
  let s = @moonmark.stream_new(opts)
  let a = @moonmark.stream_feed(s, "Term\n:   Definition\n\n")
  let b = @moonmark.stream_feed(s, "x^2^\n")
  let c = @moonmark.stream_finish(s)
  assert_eq(a + b + c, @moonmark.render_with_options(md, opts))
  assert_true(a.contains("<dl>"))
  // The superscript paragraph only completes at `finish`:
  // the second feed holds it back.
  assert_true((b + c).contains("<sup>2</sup>"))
}

///|
test "superscript with highlight combined" {
  let opts = @moonmark.with_highlight(
    @moonmark.with_superscript(@moonmark.commonmark_options()),
  )
  assert_eq(
    @moonmark.render_with_options(
      "x^2^\n\n```moonbit\nfn main() {}\n```\n", opts,
    ),
    "<p>x<sup>2</sup></p>\n<pre><code class=\"language-moonbit\">" +
    "<span class=\"tok-k\">fn</span> main() {}\n</code></pre>\n",
  )
}

///|
test "definition list with link in definition" {
  let opts = @moonmark.with_definition_lists(@moonmark.commonmark_options())
  assert_eq(
    @moonmark.render_with_options(
      "Term\n:   See [docs](https://example.com)\n", opts,
    ),
    "<dl>\n<dt>Term</dt>\n<dd>See <a href=\"https://example.com\">docs</a></dd>\n</dl>\n",
  )
}

///|
test "extra options render gfm and extensions together" {
  let md = "| a |\n| --- |\n| 1 |\n\nTerm\n:   Definition\n\n- [x] done\n\nx^2^ ~~gone~~\n"
  let html = @moonmark.render_with_options(md, @moonmark.extra_options())
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("checked"))
  assert_true(html.contains("<sup>2</sup>"))
  assert_true(html.contains("<del>gone</del>"))
}

///|
test "definition list after code block and heading" {
  let opts = @moonmark.with_definition_lists(@moonmark.commonmark_options())
  assert_eq(
    @moonmark.render_with_options(
      "# Glossary\n\n```\ncode\n```\n\nTerm\n:   Definition\n", opts,
    ),
    "<h1>Glossary</h1>\n<pre><code>code\n</code></pre>\n" +
    "<dl>\n<dt>Term</dt>\n<dd>Definition</dd>\n</dl>\n",
  )
}

///|
test "subscript inside emphasis" {
  let opts = @moonmark.with_subscript(@moonmark.commonmark_options())
  assert_eq(
    @moonmark.render_with_options("*H~2~O*", opts),
    "<p><em>H<sub>2</sub>O</em></p>\n",
  )
}
