///|
/// Blackbox tests for the table of contents and search index
/// (`toc.mbt`).

// Run `moon test` to execute.

///|
test "toc basic" {
  let entries = @moonmark.table_of_contents(
    "# Title\n\n## Section One\n\n### Deep Dive\n\n## Section Two\n",
  )
  assert_eq(entries.length(), 4)
  assert_eq(entries[0].level, 1)
  assert_eq(entries[0].text, "Title")
  assert_eq(entries[0].anchor, "title")
  assert_eq(entries[1].level, 2)
  assert_eq(entries[1].text, "Section One")
  assert_eq(entries[1].anchor, "section-one")
  assert_eq(entries[2].level, 3)
  assert_eq(entries[2].text, "Deep Dive")
  assert_eq(entries[2].anchor, "deep-dive")
  assert_eq(entries[3].level, 2)
  assert_eq(entries[3].text, "Section Two")
  assert_eq(entries[3].anchor, "section-two")
  // A document without headings has an empty TOC.
  assert_eq(@moonmark.table_of_contents("Just text.\n").length(), 0)
}

///|
test "toc anchors" {
  // Inline markup is stripped from the text; the anchor is the
  // slug of the plain text.
  let entries = @moonmark.table_of_contents("# Hello *World* `code`\n")
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].text, "Hello World code")
  assert_eq(entries[0].anchor, "hello-world-code")
  // Punctuation is dropped; spaces become hyphens.
  let punct = @moonmark.table_of_contents("# Hello, World! (2026)\n")
  assert_eq(punct[0].anchor, "hello-world-2026")
  // Duplicate headings get -1, -2 suffixes (GitHub's rule).
  let dups = @moonmark.table_of_contents("# Same\n\n# Same\n\n# Same\n")
  assert_eq(dups[0].anchor, "same")
  assert_eq(dups[1].anchor, "same-1")
  assert_eq(dups[2].anchor, "same-2")
  // Non-ASCII letters are kept in the anchor.
  let zh = @moonmark.table_of_contents("# 你好世界\n")
  assert_eq(zh[0].anchor, "你好世界")
  assert_eq(zh[0].text, "你好世界")
  // A link inside a heading contributes its label text.
  let linked = @moonmark.table_of_contents("# See [the docs](x.md)\n")
  assert_eq(linked[0].text, "See the docs")
  assert_eq(linked[0].anchor, "see-the-docs")
}

///|
test "toc ignores non-headings" {
  // A `#` line inside a code block is not a heading.
  let entries = @moonmark.table_of_contents(
    "```\n# Not a heading\n```\n\n# Real\n",
  )
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].text, "Real")
  // A heading inside a block quote is not a top-level heading.
  let quoted = @moonmark.table_of_contents("> # Quoted\n\n# Real\n")
  assert_eq(quoted.length(), 1)
  assert_eq(quoted[0].text, "Real")
  // Setext headings count too.
  let setext = @moonmark.table_of_contents("Title\n=====\n\nSub\n---\n")
  assert_eq(setext.length(), 2)
  assert_eq(setext[0].level, 1)
  assert_eq(setext[1].level, 2)
}

///|
test "toc render html" {
  assert_eq(@moonmark.render_toc([]), "")
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n## C\n\n# D\n")
  assert_eq(
    @moonmark.render_toc(entries),
    "<ul>\n<li><a href=\"#a\">A</a>\n<ul>\n" +
    "<li><a href=\"#b\">B</a></li>\n<li><a href=\"#c\">C</a></li>\n</ul>\n" +
    "</li>\n<li><a href=\"#d\">D</a></li>\n</ul>\n",
  )
  // Three levels deep, then back to the top.
  let deep = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n\n# D\n")
  assert_eq(
    @moonmark.render_toc(deep),
    "<ul>\n<li><a href=\"#a\">A</a>\n<ul>\n" +
    "<li><a href=\"#b\">B</a>\n<ul>\n<li><a href=\"#c\">C</a></li>\n" +
    "</ul>\n</li>\n</ul>\n</li>\n<li><a href=\"#d\">D</a></li>\n</ul>\n",
  )
  // Text is HTML-escaped in links.
  let esc = @moonmark.table_of_contents("# A & B\n")
  assert_true(@moonmark.render_toc(esc).contains(">A &amp; B</a>"))
}

///|
test "toc render markdown" {
  let entries = @moonmark.table_of_contents("# A\n\n## B\n\n## C\n\n# D\n")
  assert_eq(
    @moonmark.render_toc_markdown(entries),
    "- [A](#a)\n  - [B](#b)\n  - [C](#c)\n- [D](#d)\n",
  )
  // Indentation is relative to the shallowest heading present.
  let h2 = @moonmark.table_of_contents("## A\n\n### B\n")
  assert_eq(@moonmark.render_toc_markdown(h2), "- [A](#a)\n  - [B](#b)\n")
  assert_eq(@moonmark.render_toc_markdown([]), "")
}

///|
test "search index json" {
  let entries = @moonmark.search_index("# Title\n\n## A & \"B\"\n")
  assert_eq(entries.length(), 2)
  assert_eq(
    @moonmark.render_search_index_json(entries),
    "[{\"level\":1,\"text\":\"Title\",\"anchor\":\"title\"}," +
    "{\"level\":2,\"text\":\"A & \\\"B\\\"\",\"anchor\":\"a--b\"}]",
  )
  // An empty index is an empty JSON array.
  assert_eq(@moonmark.render_search_index_json([]), "[]")
  // search_index and table_of_contents agree.
  let md = "# A\n\n## B\n\n### C\n"
  let toc = @moonmark.table_of_contents(md)
  let idx = @moonmark.search_index(md)
  assert_eq(idx.length(), toc.length())
  assert_eq(idx[2].anchor, toc[2].anchor)
}

///|
test "toc slugify edge cases" {
  // Every space becomes one hyphen (GitHub's rule).
  assert_eq(@moonmark.slugify("Hello   World"), "hello---world")
  assert_eq(@moonmark.slugify("a_b-c d"), "a_b-c-d")
  assert_eq(@moonmark.slugify(""), "")
  // Non-ASCII letters are kept and lowercased.
  assert_eq(@moonmark.slugify("Café au lait"), "café-au-lait")
  // Punctuation is dropped, digits are kept.
  assert_eq(@moonmark.slugify("v2.0 (beta)!"), "v20-beta")
}
