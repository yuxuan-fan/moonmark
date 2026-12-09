///|
/// Tests for the tools built on the parser: front matter,
/// full-page rendering, static sites, slides, chat rendering,
/// and the public AST API.

// Run `moon test` to execute.

///|
test "tools front matter" {
  let (fm, rest) = @moonmark.extract_front_matter(
    "---\ntitle: Hello World\ndescription: 'A test page'\ndate: 2026-12-09\n---\n\n# Body\n",
  )
  assert_eq(fm.get("title"), Some("Hello World"))
  assert_eq(fm.get("description"), Some("A test page"))
  assert_eq(fm.get("date"), Some("2026-12-09"))
  assert_eq(rest, "\n# Body\n")
  // No front matter: unchanged input, empty map.
  let (fm2, rest2) = @moonmark.extract_front_matter("# No FM\n")
  assert_eq(rest2, "# No FM\n")
  assert_eq(fm2.get("title"), None)
  // Unterminated fence: not front matter.
  let (fm3, rest3) = @moonmark.extract_front_matter("---\ntitle: Nope\n")
  assert_eq(rest3, "---\ntitle: Nope\n")
  assert_eq(fm3.get("title"), None)
  // Double-quoted value.
  let (fm4, _) = @moonmark.extract_front_matter(
    "---\ntitle: \"Quoted Title\"\n---\nBody\n",
  )
  assert_eq(fm4.get("title"), Some("Quoted Title"))
}

///|
test "tools render page" {
  let html = @moonmark.render_page("# Hello\n\nWorld.\n", "My Page")
  assert_true(html.has_prefix("<!DOCTYPE html>"))
  assert_true(html.contains("<title>My Page</title>"))
  assert_true(html.contains("<h1>Hello</h1>"))
  assert_true(html.contains("<p>World.</p>"))
  // Front-matter title wins when the argument is empty.
  let html2 = @moonmark.render_page(
    "---\ntitle: FM Title\ndescription: Desc here\n---\n\nText.\n", "",
  )
  assert_true(html2.contains("<title>FM Title</title>"))
  assert_true(html2.contains("name=\"description\" content=\"Desc here\""))
  assert_true(!html2.contains("---"))
  // Explicit title wins over front matter.
  let html3 = @moonmark.render_page(
    "---\ntitle: FM Title\n---\n\nText.\n", "Arg Title",
  )
  assert_true(html3.contains("<title>Arg Title</title>"))
}

///|
test "tools render site" {
  let pages = [
    @moonmark.SitePage::{ slug: "index", title: "Home", markdown: "# Home\n", },
    @moonmark.SitePage::{
      slug: "about",
      title: "About",
      markdown: "# About\n\nUs.\n",
    },
  ]
  let site = @moonmark.render_site(pages)
  assert_eq(site.length(), 2)
  assert_eq(site[0].0, "index")
  assert_true(site[0].1.contains("<a href=\"about.html\">About</a>"))
  assert_true(site[0].1.contains("<h1>Home</h1>"))
  assert_eq(site[1].0, "about")
  assert_true(site[1].1.contains("<a href=\"index.html\">Home</a>"))
  assert_true(site[1].1.contains("<p>Us.</p>"))
}

///|
test "tools render slides" {
  let slides = @moonmark.render_slides(
    "# Slide 1\n\nIntro.\n\n---\n\n# Slide 2\n\n- a\n- b\n\n---\n\n# Slide 3\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides.length(), 3)
  assert_true(slides[0].contains("<h1>Slide 1</h1>"))
  assert_true(slides[1].contains("<li>a</li>"))
  assert_true(slides[2].contains("<h1>Slide 3</h1>"))
  // Leading / trailing / doubled separators do not create empty slides.
  let slides2 = @moonmark.render_slides(
    "---\n\n# Only\n\n---\n\n---\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides2.length(), 1)
  // No separator at all: one slide.
  let slides3 = @moonmark.render_slides(
    "# Just one\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(slides3.length(), 1)
  // GFM works inside slides.
  let slides4 = @moonmark.render_slides(
    "| a |\n| --- |\n| 1 |\n\n---\n\n~~gone~~\n",
    @moonmark.gfm_options(),
  )
  assert_eq(slides4.length(), 2)
  assert_true(slides4[0].contains("<table>"))
  assert_true(slides4[1].contains("<del>gone</del>"))
}

///|
test "tools render chat is safe" {
  // Script and raw HTML are escaped, never emitted.
  let html = @moonmark.render_chat(
    "Hello <script>alert(1)</script> **world**\n",
  )
  assert_true(!html.contains("<script>"))
  assert_true(html.contains("&lt;script&gt;"))
  assert_true(html.contains("<strong>world</strong>"))
  // An injected link with a javascript: href is neutralised by
  // the normal link parser (only safe schemes are linked).
  let html2 = @moonmark.render_chat("[click](javascript:alert(1))")
  assert_true(!html2.contains("javascript:"))
  // GFM still works in chat.
  let html3 = @moonmark.render_chat(
    "~~done~~\n\n- [x] task\n\nwww.example.com\n",
  )
  assert_true(html3.contains("<del>done</del>"))
  assert_true(html3.contains("type=\"checkbox\""))
  assert_true(html3.contains("href=\"http://www.example.com\""))
  // An HTML block is dropped entirely in chat.
  let html4 = @moonmark.render_chat("<div onclick=\"x()\">hi</div>\n\nok\n")
  assert_true(!html4.contains("onclick"))
  assert_true(html4.contains("<p>ok</p>"))
}

///|
test "tools ast api round trip" {
  let (blocks, refs) = @moonmark.parse("# Title\n\nText *em*.\n")
  assert_true(blocks.length() == 2)
  let html = @moonmark.render_ast(blocks, refs)
  assert_eq(html, @moonmark.render("# Title\n\nText *em*.\n"))
  // Inline API: parse then render.
  let nodes = @moonmark.parse_inline_text("a *b* c")
  assert_eq(@moonmark.render_inline_html(nodes), "a <em>b</em> c")
  // parse_with_options + render_ast with GFM.
  let (blocks2, refs2) = @moonmark.parse_with_options(
    "| a |\n| --- |\n| 1 |\n",
    @moonmark.gfm_options(),
  )
  assert_true(@moonmark.render_ast(blocks2, refs2).contains("<table>"))
  // render_with_stats counts tables too.
  let (_, stats) = @moonmark.render_with_stats("# H\n\npara\n")
  assert_eq(stats.headings, 1)
  let (_, stats2) = @moonmark.render_with_options_and_stats(
    "| a |\n| --- |\n| 1 |\n",
    @moonmark.gfm_options(),
  )
  assert_eq(stats2.tables, 1)
}
