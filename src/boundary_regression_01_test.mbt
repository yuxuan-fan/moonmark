///|
/// Boundary / regression tests: more coverage of the
/// existing surface (core, GFM, tools, exports, site generator)
/// so the total keeps growing without touching the spec path.
/// Each test pins a concrete behaviour; `contains` is used where
/// the exact wrapper is incidental, `assert_eq` where the output
/// is the contract.

///|
/// Count non-overlapping occurrences of `needle` in `haystack`.
fn count_occurrences(haystack : String, needle : String) -> Int32 {
  let h = haystack.to_array()
  let n = needle.to_array()
  let mut count = 0
  let mut i = 0
  while i + n.length() <= h.length() {
    let mut ok = true
    let mut k = 0
    while k < n.length() {
      if h[i + k] != n[k] {
        ok = false
        break
      }
      k += 1
    }
    if ok {
      count += 1
      i += n.length()
    } else {
      i += 1
    }
  }
  count
}

///|
test "boundary_regression_01 empty and whitespace documents" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("\n\n"), "")
  assert_eq(@moonmark.render("   \n"), "")
  let (html, stats) = @moonmark.render_with_stats("# T\n\nHi.\n")
  assert_eq(stats.headings, 1)
  assert_eq(stats.blocks, 2)
  assert_true(html.contains("<h1>T</h1>"))
}

///|
test "boundary_regression_01 setext headings" {
  assert_eq(@moonmark.render("Title\n=====\n"), "<h1>Title</h1>\n")
  assert_eq(@moonmark.render("Sub\n---\n"), "<h2>Sub</h2>\n")
  assert_eq(
    @moonmark.render("# H1\n\n## H2\n\n###### H6\n"),
    "<h1>H1</h1>\n<h2>H2</h2>\n<h6>H6</h6>\n",
  )
}

///|
test "boundary_regression_01 autolinks entities and escapes" {
  assert_eq(
    @moonmark.render("<https://example.com>\n"),
    "<p><a href=\"https://example.com\">https://example.com</a></p>\n",
  )
  assert_eq(@moonmark.render("&copy; 2026\n"), "<p>© 2026</p>\n")
  assert_eq(@moonmark.render("\\*not em\\*\n"), "<p>*not em*</p>\n")
  assert_eq(
    @moonmark.render("[a](https://example.com \"T\")\n"),
    "<p><a href=\"https://example.com\" title=\"T\">a</a></p>\n",
  )
}

///|
test "boundary_regression_01 images and nested quotes" {
  let html = @moonmark.render("![alt](img.png \"T\")\n")
  assert_true(html.contains("src=\"img.png\""))
  assert_true(html.contains("alt=\"alt\""))
  assert_true(html.contains("title=\"T\""))
  let quote = @moonmark.render("> > deep\n")
  assert_true(quote.contains("<blockquote>"))
  assert_true(quote.contains("deep"))
}

///|
test "boundary_regression_01 hundred item list" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 100 {
    sb.write_string("- item " + i.to_string() + "\n")
    i += 1
  }
  let html = @moonmark.render(sb.to_string())
  assert_true(html.contains("item 99"))
  assert_eq(count_occurrences(html, "<li>"), 100)
}

///|
test "boundary_regression_01 nested emphasis and lists" {
  assert_true(@moonmark.render("***bold italic***\n").contains("<em>"))
  assert_true(@moonmark.render("***bold italic***\n").contains("<strong>"))
  let nested = @moonmark.render("- a\n  - b\n")
  assert_true(nested.contains("b"))
  assert_eq(count_occurrences(nested, "<ul>"), 2)
}

///|
test "boundary_regression_01 gfm table alignment and task lists" {
  let table = @moonmark.render_gfm(
    "| l | c | r |\n| :--- | :---: | ---: |\n| a | b | c |\n",
  )
  assert_true(table.contains("align="))
  assert_true(table.contains("<th"))
  assert_true(table.contains("<td"))
  let tasks = @moonmark.render_gfm("- [x] done\n- [ ] todo\n")
  assert_true(tasks.contains("checked=\"\""))
  assert_true(tasks.contains("type=\"checkbox\""))
}

///|
test "boundary_regression_01 gfm strikethrough and autolinks" {
  assert_eq(@moonmark.render_gfm("~~gone~~\n"), "<p><del>gone</del></p>\n")
  let auto = @moonmark.render_gfm("Visit www.example.com now.\n")
  assert_true(auto.contains("<a href=\"http://www.example.com\">"))
}

///|
test "boundary_regression_01 gfm footnotes render" {
  let html = @moonmark.render_gfm("Text[^1].\n\n[^1]: Note.\n")
  assert_true(html.contains("footnotes"))
  assert_true(html.contains("fn-1"))
  assert_true(html.contains("Note."))
}

///|
test "boundary_regression_01 extra options deflist and superscript" {
  let html = @moonmark.render_with_options(
    "Term\n:   Def\n\nx^2^\n",
    @moonmark.extra_options(),
  )
  assert_true(html.contains("<dl>"))
  assert_true(html.contains("<sup>2</sup>"))
}

///|
test "boundary_regression_01 version and spec version" {
  assert_eq(@moonmark.version(), "0.36.2")
  assert_eq(@moonmark.spec_version(), "0.31.2")
}

///|
test "boundary_regression_01 lint on clean and math documents" {
  assert_eq(
    @moonmark.lint_report("# Clean\n\nNo problems here.\n"),
    "moonmark lint: no issues found\n",
  )
  // Math formulas are not lint issues (math off: dollars are
  // plain text; math on: formulas are not links).
  assert_true(
    @moonmark.lint_report_with_options(
      "$E = mc^2$\n",
      @moonmark.with_math(@moonmark.commonmark_options()),
    ).contains("no issues"),
  )
}

///|
test "boundary_regression_01 toc and search index agree" {
  let toc = @moonmark.table_of_contents("# A\n\n## B\n\n### C\n")
  assert_eq(toc.length(), 3)
  assert_eq(toc[0].text, "A")
  assert_eq(toc[2].level, 3)
  assert_true(toc[0].anchor != "")
  let idx = @moonmark.search_index("# A\n\n## B\n")
  assert_eq(idx.length(), 2)
  assert_true(@moonmark.render_search_index_json(idx).contains("A"))
}

///|
test "boundary_regression_01 stream with math equals render" {
  let doc = "# Math\n\n$E = mc^2$\n\n$$x^2$$\n"
  let whole = @moonmark.render_math(doc)
  let s = @moonmark.stream_new(
    @moonmark.with_math(@moonmark.commonmark_options()),
  )
  let out = @moonmark.stream_feed(s, doc)
  let rest = @moonmark.stream_finish(s)
  assert_eq(out + rest, whole)
  assert_true(whole.contains("math-inline"))
  assert_true(whole.contains("math-display"))
}

///|
test "boundary_regression_01 analyze math document" {
  let a = @moonmark.analyze_document_with_options(
    "# T\n\n$$x^2$$\n",
    @moonmark.with_math(@moonmark.commonmark_options()),
  )
  assert_eq(a.headings, 1)
  assert_eq(a.code_blocks, 0)
  let report = @moonmark.analyze_report(a)
  assert_true(report.contains("H1 1"))
}

///|
test "boundary_regression_01 latex and plain text exports" {
  let latex = @moonmark.to_latex("# T\n\nHi *there*.\n")
  assert_true(latex.contains("\\section{T}"))
  assert_true(latex.contains("Hi"))
  let text = @moonmark.to_plain_text("# T\n\nHi.\n")
  assert_true(text.contains("T"))
  assert_true(text.contains("Hi."))
}

///|
test "boundary_regression_01 code highlighting" {
  let html = @moonmark.render_with_options(
    "```moonbit\nfn main() {\n  let x = 1\n}\n```\n",
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
  assert_true(html.contains("<span class=\"tok-k\">fn</span>"))
  assert_true(html.contains("<span class=\"tok-n\">1</span>"))
}

///|
test "boundary_regression_01 chat rendering escapes html" {
  // A whole <script> block is dropped outright by sanitized
  // rendering; inline tags inside a paragraph are escaped.
  assert_eq(@moonmark.render_chat("<script>alert(1)</script>\n"), "")
  let inline = @moonmark.render_chat("a <b>c</b> d\n")
  assert_true(inline.contains("&lt;b&gt;"))
  assert_true(!inline.contains("<b>c</b>"))
  // Chat still renders Markdown and math is off there.
  assert_true(
    @moonmark.render_chat("**bold** $x$\n").contains("<strong>bold</strong>"),
  )
}

///|
test "boundary_regression_01 full page and slides" {
  let page = @moonmark.render_page("# Hi\n\nBody.\n", "")
  assert_true(page.contains("<!DOCTYPE html>"))
  assert_true(page.contains("<title>Hi</title>"))
  let slides = @moonmark.render_slides(
    "# A\n\n---\n\n# B\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 2)
  assert_true(slides[0].contains("<h1>A</h1>"))
  assert_true(slides[1].contains("<h1>B</h1>"))
}

///|
test "boundary_regression_01 front matter title" {
  let page = @moonmark.render_page("---\ntitle: My Doc\n---\n\n# Body\n", "")
  assert_true(page.contains("<title>My Doc</title>"))
  assert_true(page.contains("<h1>Body</h1>"))
}

///|
test "boundary_regression_01 doc site generation" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "Guide",
      order: 1,
      markdown: "# Intro\n\nHello.\n",
    },
    @moonmark.DocPage::{
      slug: "usage",
      section: "Guide",
      order: 2,
      markdown: "# Usage\n\nHow to.\n",
    },
  ]
  let config = @moonmark.DocSiteConfig::{
    title: "Test Site",
    base_url: "",
    gfm: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    footer: true,
  }
  let out = @moonmark.generate_doc_site(pages, config)
  // index + 2 pages + search page + search index + sitemap.
  assert_eq(out.length(), 6)
  assert_eq(out[0].0, "index.html")
  assert_true(out[0].1.contains("Test Site"))
  assert_true(out[0].1.contains("intro.html"))
}

///|
test "boundary_regression_01 link report" {
  let report = @moonmark.http_links_report(
    "See [a](https://example.com) and [b](/local).\n",
  )
  assert_true(report.contains("https://example.com"))
  assert_true(!report.contains("/local"))
}

///|
test "boundary_regression_01 stats count tables" {
  let (_, stats) = @moonmark.render_with_options_and_stats(
    "| a |\n| --- |\n| 1 |\n",
    @moonmark.gfm_options(),
  )
  assert_eq(stats.tables, 1)
  assert_eq(stats.blocks, 1)
}

///|
test "boundary_regression_01 code block info and hr" {
  let html = @moonmark.render("```python\nprint(1)\n```\n\n---\n")
  assert_true(html.contains("language-python"))
  assert_true(html.contains("<hr />"))
}

///|
test "boundary_regression_01 link reference definitions" {
  assert_eq(
    @moonmark.render("[a][ref]\n\n[ref]: https://example.com \"T\"\n"),
    "<p><a href=\"https://example.com\" title=\"T\">a</a></p>\n",
  )
  // First definition wins.
  assert_eq(
    @moonmark.render(
      "[a][r]\n\n[r]: https://one.example\n[r]: https://two.example\n",
    ),
    "<p><a href=\"https://one.example\">a</a></p>\n",
  )
}

///|
test "boundary_regression_01 blockquote lazy continuation" {
  let html = @moonmark.render("> one\ntwo\n")
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("one"))
  assert_true(html.contains("two"))
}

///|
test "boundary_regression_01 ordered list start number" {
  let html = @moonmark.render("3. three\n4. four\n")
  assert_true(html.contains("<ol start=\"3\">"))
  assert_true(html.contains("three"))
}

///|
test "boundary_regression_01 html block passthrough" {
  let html = @moonmark.render("<div>\nhello\n</div>\n")
  assert_true(html.contains("<div>"))
  assert_true(html.contains("hello"))
}
