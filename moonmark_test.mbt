///|
/// Blackbox tests for the moonmark public API (`render`,
/// `render_with_stats`). Each test pins a concrete Markdown input
/// to its exact HTML output, so a regression in any feature is
/// caught here as well as by the spec conformance test.

// Run `moon test` to execute.

///|
test "render headings" {
  assert_eq(@moonmark.render("# Title"), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("## Sub"), "<h2>Sub</h2>\n")
  assert_eq(@moonmark.render("Title\n====="), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("Title\n-----"), "<h2>Title</h2>\n")
  assert_eq(@moonmark.render("### Closed ###"), "<h3>Closed</h3>\n")
  assert_eq(@moonmark.render("#no space"), "<p>#no space</p>\n")
}

///|
test "render paragraphs and breaks" {
  assert_eq(@moonmark.render("one\ntwo"), "<p>one\ntwo</p>\n")
  assert_eq(@moonmark.render("one  \ntwo"), "<p>one<br />\ntwo</p>\n")
  assert_eq(@moonmark.render("one\n\ntwo"), "<p>one</p>\n<p>two</p>\n")
  assert_eq(@moonmark.render("a\\\nb"), "<p>a<br />\nb</p>\n")
}

///|
test "render code blocks" {
  assert_eq(
    @moonmark.render("```rust\nlet x = 1;\n```"),
    "<pre><code class=\"language-rust\">let x = 1;\n</code></pre>\n",
  )
  assert_eq(
    @moonmark.render("    code\n    more"),
    "<pre><code>code\nmore\n</code></pre>\n",
  )
  assert_eq(@moonmark.render("`inline`"), "<p><code>inline</code></p>\n")
  assert_eq(@moonmark.render("`` ` ``"), "<p><code>`</code></p>\n")
}

///|
test "render emphasis and strong" {
  assert_eq(@moonmark.render("*em*"), "<p><em>em</em></p>\n")
  assert_eq(@moonmark.render("_em_"), "<p><em>em</em></p>\n")
  assert_eq(@moonmark.render("**strong**"), "<p><strong>strong</strong></p>\n")
  assert_eq(@moonmark.render("__strong__"), "<p><strong>strong</strong></p>\n")
  assert_eq(
    @moonmark.render("***both***"),
    "<p><em><strong>both</strong></em></p>\n",
  )
  assert_eq(@moonmark.render("a*b*c"), "<p>a<em>b</em>c</p>\n")
}

///|
test "render links and images" {
  assert_eq(
    @moonmark.render("[text](https://example.com)"),
    "<p><a href=\"https://example.com\">text</a></p>\n",
  )
  assert_eq(
    @moonmark.render("[text](https://example.com \"title\")"),
    "<p><a href=\"https://example.com\" title=\"title\">text</a></p>\n",
  )
  assert_eq(
    @moonmark.render("![alt](img.png)"),
    "<p><img src=\"img.png\" alt=\"alt\" /></p>\n",
  )
  assert_eq(
    @moonmark.render("[foo]: /url\n\n[foo]"),
    "<p><a href=\"/url\">foo</a></p>\n",
  )
  assert_eq(
    @moonmark.render("<https://example.com>"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
}

///|
test "render lists" {
  assert_eq(
    @moonmark.render("- one\n- two"),
    "<ul>\n<li>one</li>\n<li>two</li>\n</ul>\n",
  )
  assert_eq(
    @moonmark.render("1. one\n2. two"),
    "<ol>\n<li>one</li>\n<li>two</li>\n</ol>\n",
  )
  assert_eq(
    @moonmark.render("- one\n\n- two"),
    "<ul>\n<li>\n<p>one</p>\n</li>\n<li>\n<p>two</p>\n</li>\n</ul>\n",
  )
  assert_eq(
    @moonmark.render("- one\n  - nested"),
    "<ul>\n<li>one\n<ul>\n<li>nested</li>\n</ul>\n</li>\n</ul>\n",
  )
}

///|
test "render block quotes and thematic breaks" {
  assert_eq(
    @moonmark.render("> quote\n> more"),
    "<blockquote>\n<p>quote\nmore</p>\n</blockquote>\n",
  )
  assert_eq(@moonmark.render("---"), "<hr />\n")
  assert_eq(@moonmark.render("***"), "<hr />\n")
  assert_eq(@moonmark.render("a\n\n---\n\nb"), "<p>a</p>\n<hr />\n<p>b</p>\n")
}

///|
test "render escapes and entities" {
  assert_eq(@moonmark.render("\\*not em\\*"), "<p>*not em*</p>\n")
  assert_eq(@moonmark.render("&amp; &lt; &gt;"), "<p>&amp; &lt; &gt;</p>\n")
  assert_eq(@moonmark.render("&#65;"), "<p>A</p>\n")
  assert_eq(@moonmark.render("&copy;"), "<p>©</p>\n")
}

///|
test "render html blocks and inline html" {
  assert_eq(@moonmark.render("<div>\nhello\n</div>"), "<div>\nhello\n</div>\n")
  assert_eq(@moonmark.render("a <b>bold</b> c"), "<p>a <b>bold</b> c</p>\n")
}

///|
test "render empty and whitespace input" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("   \n\n  "), "")
}

///|
test "render_with_stats" {
  let (html, stats) = @moonmark.render_with_stats("# Hi\n\n- a\n- b\n")
  assert_eq(stats.headings, 1)
  assert_eq(stats.list_items, 2)
  assert_eq(stats.code_blocks, 0)
  assert_eq(stats.links, 0)
  assert_eq(html, "<h1>Hi</h1>\n<ul>\n<li>a</li>\n<li>b</li>\n</ul>\n")
  let (_, s2) = @moonmark.render_with_stats("para\n\n    code\n")
  assert_eq(s2.blocks, 2)
  assert_eq(s2.code_blocks, 1)
  let (_, s3) = @moonmark.render_with_stats("[a](/u) ![i](/i.png)")
  assert_eq(s3.links, 1)
  assert_eq(s3.images, 1)
}

///|
test "version and spec_version" {
  assert_eq(@moonmark.version(), "0.18.0")
  assert_eq(@moonmark.spec_version(), "0.31.2")
}
