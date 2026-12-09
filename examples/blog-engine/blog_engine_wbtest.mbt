///|
/// Tests for the blog-engine downstream example: it must sort,
/// render and feed real posts through moonmark's public API,
/// and nothing else.

// Run `moon test` to execute.

///|
/// Position of `needle` in `hay` (character index), or -1.
fn find_sub(hay : String, needle : String) -> Int32 {
  let h = hay.to_array()
  let n = needle.to_array()
  if n.length() == 0 {
    return 0
  }
  let mut i = 0
  while i + n.length() <= h.length() {
    let mut j = 0
    while j < n.length() && h[i + j] == n[j] {
      j += 1
    }
    if j == n.length() {
      return i
    }
    i += 1
  }
  -1
}

///|
test "blog engine sorts newest first" {
  let sorted = sort_posts(sample_posts())
  assert_eq(sorted[0].slug, "reading-time")
  assert_eq(sorted[1].slug, "gfm-tables")
  assert_eq(sorted[2].slug, "hello-moonmark")
}

///|
test "blog engine date comparison" {
  assert_eq(date_cmp("2026-12-09", "2026-12-01"), 1)
  assert_eq(date_cmp("2026-12-01", "2026-12-09"), -1)
  assert_eq(date_cmp("2026-12-05", "2026-12-05"), 0)
}

///|
test "blog engine post page renders markdown" {
  let html = render_post_page(sample_posts()[0])
  assert_true(html.contains("<title>你好，moonmark</title>"))
  assert_true(html.contains("<h1>你好，moonmark</h1>"))
  assert_true(html.contains("<strong>moonmark</strong>"))
  assert_true(html.contains("<li>规范：CommonMark 0.31.2</li>"))
}

///|
test "blog engine index lists posts newest first" {
  let index = render_index(sample_posts(), "moonmark 博客")
  assert_true(index.contains("<h1>moonmark 博客</h1>"))
  assert_true(index.contains("reading-time.html"))
  assert_true(index.contains("gfm-tables.html"))
  assert_true(index.contains("hello-moonmark.html"))
  assert_true(index.contains("2026-12-09"))
  // Reading time comes from moonmark's analysis.
  assert_true(index.contains("约 1 分钟"))
  // Newest post comes before older ones in the list.
  let pos_new = find_sub(index, "reading-time.html")
  let pos_old = find_sub(index, "hello-moonmark.html")
  assert_true(pos_new < pos_old)
}

///|
test "blog engine excerpt truncates" {
  let post = sample_posts()[2]
  let short = post_excerpt(post, 10)
  assert_true(short.has_suffix("…"))
  let full = post_excerpt(post, 10000)
  assert_true(!full.has_suffix("…"))
  assert_true(full.contains("阅读时长"))
}

///|
test "blog engine tag page filters" {
  let page = render_tag_page("gfm", sample_posts())
  assert_true(page.contains("GFM 表格怎么写"))
  assert_true(!page.contains("阅读时长是怎么算的"))
  assert_true(!page.contains("你好，moonmark"))
}

///|
test "blog engine all tags in first-seen order" {
  let tags = all_tags(sample_posts())
  assert_eq(tags, ["moonmark", "markdown", "gfm"])
}

///|
test "blog engine rss feed" {
  let rss = render_rss(
    sample_posts(),
    "moonmark 博客",
    "https://example.com/blog",
  )
  assert_true(rss.contains("<rss version=\"2.0\">"))
  assert_true(rss.contains("<title>阅读时长是怎么算的</title>"))
  assert_true(
    rss.contains("<link>https://example.com/blog/reading-time.html</link>"),
  )
  // Newest item first.
  let pos_new = find_sub(rss, "reading-time")
  let pos_old = find_sub(rss, "hello-moonmark")
  assert_true(pos_new < pos_old)
}

///|
test "blog engine rss escapes xml" {
  let posts = [
    Post::{
      slug: "x",
      title: "A & B <C>",
      date: "2026-12-09",
      tags: [],
      markdown: "# A & B <C>\n",
    },
  ]
  let rss = render_rss(posts, "T & U", "https://example.com")
  assert_true(rss.contains("A &amp; B &lt;C&gt;"))
  assert_true(rss.contains("<title>T &amp; U</title>"))
  assert_true(!rss.contains("A & B"))
}

///|
test "blog engine empty blog" {
  let empty : Array[Post] = []
  let index = render_index(empty, "空博客")
  assert_true(index.contains("<h1>空博客</h1>"))
  assert_true(!index.contains("<li>"))
  let rss = render_rss(empty, "空博客", "https://example.com")
  assert_true(rss.contains("<channel>"))
  assert_true(!rss.contains("<item>"))
}
