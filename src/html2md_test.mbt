///|
/// Tests for the HTML → Markdown reverse converter
/// (html2md.mbt): block and inline conversion, entities,
/// malformed input, and Markdown → HTML → Markdown round-trips
/// (both exact-Markdown and same-HTML). Each test pins one
/// real behaviour; losses are asserted as losses, never
/// claimed away (see the round-trip-loss tests at the end).

// Run `moon test` to execute.

///|
test "html2md headings and paragraphs" {
  assert_eq(
    @moonmark.html_to_markdown(
      "<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n",
    ),
    "# Hello\n\nA *brave* new world.\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<h2>Sub</h2><h6>Deep</h6>"),
    "## Sub\n\n###### Deep\n",
  )
  // A whole document: doctype / head / body are skipped or
  // transparent; only the body content converts.
  assert_eq(
    @moonmark.html_to_markdown(
      "<!DOCTYPE html><html><head><title>T</title></head><body><h1>Hi</h1></body></html>",
    ),
    "# Hi\n",
  )
}

///|
test "html2md empty and whitespace-only input" {
  assert_eq(@moonmark.html_to_markdown(""), "")
  assert_eq(@moonmark.html_to_markdown("   \n  "), "")
  assert_eq(@moonmark.html_to_markdown("<!-- only a comment -->"), "")
}

///|
test "html2md emphasis strong strikethrough and nesting" {
  assert_eq(
    @moonmark.html_to_markdown("<p><em>a <strong>b</strong> c</em></p>"),
    "*a **b** c*\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p><b>bold</b> and <i>ital</i></p>"),
    "**bold** and *ital*\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p><del>gone</del> and <s>also</s></p>"),
    "~~gone~~ and ~~also~~\n",
  )
  // Empty emphasis emits nothing, not bare markers.
  assert_eq(@moonmark.html_to_markdown("<p>a<em></em>b</p>"), "ab\n")
}

///|
test "html2md links images and autolinks" {
  assert_eq(
    @moonmark.html_to_markdown(
      "<p><a href=\"https://example.com\" title=\"Ex\">click</a></p>",
    ),
    "[click](https://example.com \"Ex\")\n",
  )
  assert_eq(
    @moonmark.html_to_markdown(
      "<p><a href=\"https://example.com\">https://example.com</a></p>",
    ),
    "<https://example.com>\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p><a href=\"my page.html\">page</a></p>"),
    "[page](<my page.html>)\n",
  )
  assert_eq(
    @moonmark.html_to_markdown(
      "<p><img src=\"cat.png\" alt=\"A cat\" title=\"Cat\"></p>",
    ),
    "![A cat](cat.png \"Cat\")\n",
  )
  // A link without href is plain text; an image without src
  // is its alt text.
  assert_eq(
    @moonmark.html_to_markdown("<p><a name=\"anchor\">text</a></p>"),
    "text\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p><img alt=\"no source\"></p>"),
    "no source\n",
  )
}

///|
test "html2md code spans and fenced blocks" {
  assert_eq(
    @moonmark.html_to_markdown("<p>run <code>moon test</code> now</p>"),
    "run `moon test` now\n",
  )
  // A backtick inside needs a longer fence.
  assert_eq(@moonmark.html_to_markdown("<p><code>a`b</code></p>"), "``a`b``\n")
  assert_eq(
    @moonmark.html_to_markdown(
      "<pre><code class=\"language-moonbit\">let x = 1\n</code></pre>",
    ),
    "```moonbit\nlet x = 1\n```\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<pre><code>plain\n</code></pre>"),
    "```\nplain\n```\n",
  )
  // Whitespace inside <pre> is verbatim, not collapsed.
  assert_eq(
    @moonmark.html_to_markdown("<pre><code>a  b\n  c\n</code></pre>"),
    "```\na  b\n  c\n```\n",
  )
}

///|
test "html2md lists and task lists" {
  assert_eq(
    @moonmark.html_to_markdown("<ul><li>one</li><li>two</li></ul>"),
    "- one\n- two\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<ol start=\"3\"><li>a</li><li>b</li></ol>"),
    "3. a\n4. b\n",
  )
  assert_eq(
    @moonmark.html_to_markdown(
      "<ul><li>one<ul><li>sub</li></ul></li><li>two</li></ul>",
    ),
    "- one\n  - sub\n- two\n",
  )
  assert_eq(
    @moonmark.html_to_markdown(
      "<ul><li><input type=\"checkbox\" disabled=\"\" /> todo</li>" +
      "<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> done</li></ul>",
    ),
    "- [ ] todo\n- [x] done\n",
  )
  // An item with two blocks is loose: blank line between items.
  assert_eq(
    @moonmark.html_to_markdown(
      "<ul><li><p>first</p><p>second</p></li><li>other</li></ul>",
    ),
    "- first\n\n  second\n\n- other\n",
  )
}

///|
test "html2md blockquote hr br and definition list" {
  assert_eq(
    @moonmark.html_to_markdown(
      "<blockquote><p>quoted</p><p>more</p></blockquote>",
    ),
    "> quoted\n>\n> more\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p>a</p><hr><p>b</p>"),
    "a\n\n---\n\nb\n",
  )
  assert_eq(@moonmark.html_to_markdown("<p>one<br>two</p>"), "one  \ntwo\n")
  assert_eq(
    @moonmark.html_to_markdown("<dl><dt>Term</dt><dd>Definition</dd></dl>"),
    "Term\n:   Definition\n",
  )
}

///|
test "html2md gfm tables" {
  assert_eq(
    @moonmark.html_to_markdown(
      "<table><thead><tr><th align=\"left\">A</th>" +
      "<th align=\"right\">B</th></tr></thead><tbody>" +
      "<tr><td>1</td><td>2</td></tr></tbody></table>",
    ),
    "| A | B |\n| :--- | ---: |\n| 1 | 2 |\n",
  )
  // No <thead>: the first row is the header.
  assert_eq(
    @moonmark.html_to_markdown(
      "<table><tr><th>Name</th><th>Age</th></tr>" +
      "<tr><td>fan</td><td>7</td></tr></table>",
    ),
    "| Name | Age |\n| --- | --- |\n| fan | 7 |\n",
  )
  // A pipe inside a cell is escaped, not a new cell.
  assert_eq(
    @moonmark.html_to_markdown(
      "<table><tr><th>A</th></tr><tr><td>x | y</td></tr></table>",
    ),
    "| A |\n| --- |\n| x \\| y |\n",
  )
}

///|
test "html2md entities" {
  assert_eq(
    @moonmark.html_to_markdown("<p>Fish &amp; Chips &copy; 2026</p>"),
    "Fish & Chips © 2026\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p>&#169; and &#xA9;</p>"),
    "© and ©\n",
  )
  // An unknown entity and a bare & stay literal.
  assert_eq(
    @moonmark.html_to_markdown("<p>a & b and &nosuch; here</p>"),
    "a & b and &nosuch; here\n",
  )
  // Text that already reads as an entity is escaped, so it
  // does not decode a second time on re-parse.
  assert_eq(@moonmark.html_to_markdown("<p>A &amp;amp; B</p>"), "A \\&amp; B\n")
}

///|
test "html2md text escaping" {
  assert_eq(
    @moonmark.html_to_markdown("<p>2 * 3 = 6 and a_b and [x]</p>"),
    "2 \\* 3 = 6 and a\\_b and \\[x\\]\n",
  )
  // Line-start specials are escaped so the paragraph does not
  // turn into a heading, quote, list or thematic break.
  assert_eq(
    @moonmark.html_to_markdown("<p>#tag and - dash</p>"),
    "\\#tag and - dash\n",
  )
  assert_eq(
    @moonmark.html_to_markdown("<p>2024. was a year</p>"),
    "2024\\. was a year\n",
  )
}

///|
test "html2md unknown tags script and malformed input" {
  // Unknown tags drop; their text stays.
  assert_eq(
    @moonmark.html_to_markdown(
      "<p>Hello <span class=\"x\">world</span> and <foo>bar</foo></p>",
    ),
    "Hello world and bar\n",
  )
  // script / style content is dropped entirely.
  assert_eq(
    @moonmark.html_to_markdown(
      "<p>keep</p><script>alert(1)</script><style>p{}</style><p>also</p>",
    ),
    "keep\n\nalso\n",
  )
  // Unclosed elements close at end of input; stray close tags
  // are ignored; a < that starts no tag is literal text.
  assert_eq(@moonmark.html_to_markdown("<p>unclosed"), "unclosed\n")
  assert_eq(
    @moonmark.html_to_markdown("<div><p>one</div>two</p>"),
    "one\n\ntwo\n",
  )
  assert_eq(@moonmark.html_to_markdown("<p>a < b</p>"), "a \\< b\n")
  // Transparent containers recurse as blocks.
  assert_eq(
    @moonmark.html_to_markdown("<div><p>one</p><p>two</p></div>"),
    "one\n\ntwo\n",
  )
  // sub / sup have no CommonMark spelling: text stays.
  assert_eq(
    @moonmark.html_to_markdown("<p>x<sup>2</sup> and H<sub>2</sub>O</p>"),
    "x2 and H2O\n",
  )
}

///|
test "html2md parse_html and render_markdown api" {
  let blocks = @moonmark.parse_html("<h1>T</h1><p>body <em>text</em></p>")
  assert_eq(blocks.length(), 2)
  assert_eq(@moonmark.render_markdown(blocks), "# T\n\nbody *text*\n")
  // render_markdown also renders a tree built by the Markdown
  // parser: it is the Markdown counterpart of render_ast.
  let (md_blocks, _) = @moonmark.parse("# Hi\n\n- a\n- b\n")
  assert_eq(@moonmark.render_markdown(md_blocks), "# Hi\n\n- a\n- b\n")
}

///|
/// Exact round-trip: Markdown -> HTML (GFM) -> Markdown gives
/// back the same Markdown for canonical documents.
test "html2md roundtrip exact markdown" {
  let docs = [
    "# Title\n\nHello *world* and **bold**.\n", "## Sub\n\n- one\n- two\n- three\n",
    "1. first\n2. second\n", "> quoted\n>\n> more\n", "```moonbit\nlet x = 1\n```\n",
    "| A | B |\n| --- | ---: |\n| 1 | 2 |\n", "- [ ] todo\n- [x] done\n", "Strike ~~gone~~ and `code`.\n",
    "[click](https://example.com \"Ex\") and ![alt](cat.png).\n", "Para one.\n\nPara two.\n",
  ]
  for md in docs {
    assert_eq(@moonmark.html_to_markdown(@moonmark.render_gfm(md)), md)
  }
}

///|
/// Meaning round-trip: Markdown -> HTML (GFM) -> Markdown ->
/// HTML (GFM) gives back the same HTML, even where the
/// Markdown text itself is normalised (soft breaks, reference
/// links, extra info-string words).
test "html2md roundtrip same html" {
  let docs = [
    "# Title\n\nHello *world*.\n", "[a][ref]\n\n[ref]: https://example.com\n", "```rust ignore\nfn main() {}\n```\n",
    "Text with *em* and a [link](https://example.com).\n\n> Quote second line.\n",
    "1. one\n2. two\n\n   continued\n",
  ]
  for md in docs {
    let html = @moonmark.render_gfm(md)
    let back = @moonmark.html_to_markdown(html)
    assert_eq(@moonmark.render_gfm(back), html)
  }
  // A soft break normalises to a space: the HTML differs by
  // one newline, which browsers render identically — the
  // meaning is preserved, the byte is not.
  assert_eq(
    @moonmark.render_gfm(
      @moonmark.html_to_markdown(@moonmark.render_gfm("A soft\nbreak here.\n")),
    ),
    "<p>A soft break here.</p>\n",
  )
}

///|
/// Documented losses, asserted as losses (never claimed
/// away): reference links become inline links, soft breaks
/// become spaces, code info keeps only the first word, and
/// raw HTML blocks keep only their text.
test "html2md roundtrip known losses" {
  // Reference-style link -> inline link.
  assert_eq(
    @moonmark.html_to_markdown(
      @moonmark.render_gfm("[a][ref]\n\n[ref]: https://example.com\n"),
    ),
    "[a](https://example.com)\n",
  )
  // Soft break -> space.
  assert_eq(
    @moonmark.html_to_markdown(@moonmark.render_gfm("A soft\nbreak.\n")),
    "A soft break.\n",
  )
  // Fenced-code info string keeps only the first word.
  assert_eq(
    @moonmark.html_to_markdown(
      @moonmark.render_gfm("```rust ignore\nfn main() {}\n```\n"),
    ),
    "```rust\nfn main() {}\n```\n",
  )
  // A list separated only by blank lines comes back tight.
  assert_eq(
    @moonmark.html_to_markdown(@moonmark.render_gfm("- a\n\n- b\n")),
    "- a\n- b\n",
  )
  // Raw HTML block: tags dropped, text kept.
  assert_eq(
    @moonmark.html_to_markdown(
      @moonmark.render_gfm("<div class=\"note\">\nhello\n</div>\n"),
    ),
    "hello\n",
  )
}
