///|
/// Blog-engine example: a real downstream consumer of moonmark.
/// It takes Markdown posts (front matter + GFM), sorts them by
/// date, and renders an index page, one HTML page per post, one
/// page per tag, and an RSS 2.0 feed — all through moonmark's
/// public library API (`render_page`, `analyze_document`,
/// `to_plain_text`). It does no Markdown parsing of its own.
///
/// Run: `moon run examples/blog-engine`
/// The index, post pages, tag page and RSS feed are printed to
/// stdout; pipe the output to files, or adapt `sample_posts`
/// to your own posts.

///|
/// One blog post. `date` is `YYYY-MM-DD` (lexicographic order
/// is chronological order); `tags` may be empty.
struct Post {
  slug : String
  title : String
  date : String
  tags : Array[String]
  markdown : String
}

///|
/// Three sample posts, so the engine runs with no input files.
fn sample_posts() -> Array[Post] {
  [
    Post::{
      slug: "hello-moonmark",
      title: "你好，moonmark",
      date: "2026-12-01",
      tags: ["moonmark", "markdown"],
      markdown: "# 你好，moonmark\n\n这是第一篇文章。**moonmark** 把 Markdown 变成 HTML。\n\n- 规范：CommonMark 0.31.2\n- 测试：655/655\n",
    },
    Post::{
      slug: "gfm-tables",
      title: "GFM 表格怎么写",
      date: "2026-12-05",
      tags: ["markdown", "gfm"],
      markdown: "# GFM 表格怎么写\n\n| 语法 | 效果 |\n| --- | --- |\n| `| a |` | 表格 |\n\n表格是 GFM 扩展，需要开启 GFM 选项。\n",
    },
    Post::{
      slug: "reading-time",
      title: "阅读时长是怎么算的",
      date: "2026-12-09",
      tags: ["moonmark"],
      markdown: "# 阅读时长是怎么算的\n\nmoonmark 的文档分析按每分钟 200 词估算阅读时长，中文每个字算一个词。\n\n## 为什么是 200\n\n这是常见的英文阅读速度；中文按字数折算后用同一速度估算。\n",
    },
  ]
}

///|
/// Compare two `YYYY-MM-DD` dates lexicographically
/// (chronological for this format): -1, 0 or 1.
fn date_cmp(a : String, b : String) -> Int32 {
  let ac = a.to_array()
  let bc = b.to_array()
  let mut i = 0
  while i < ac.length() && i < bc.length() {
    if ac[i] != bc[i] {
      if ac[i].to_int() < bc[i].to_int() {
        return -1
      }
      return 1
    }
    i += 1
  }
  if ac.length() == bc.length() {
    0
  } else if ac.length() < bc.length() {
    -1
  } else {
    1
  }
}

///|
/// Posts sorted newest first (insertion sort; blogs are small).
fn sort_posts(posts : Array[Post]) -> Array[Post] {
  let out = posts.copy()
  let mut i = 1
  while i < out.length() {
    let cur = out[i]
    let mut j = i - 1
    while j >= 0 && date_cmp(out[j].date, cur.date) < 0 {
      out[j + 1] = out[j]
      j -= 1
    }
    out[j + 1] = cur
    i += 1
  }
  out
}

///|
/// Plain-text excerpt of a post: the first `max_chars`
/// characters of the rendered plain text, with "…" appended
/// when the text is longer.
fn post_excerpt(post : Post, max_chars : Int32) -> String {
  let plain = @lib.to_plain_text(post.markdown)
  let chars = plain.to_array()
  // Drop trailing blank lines first, so the excerpt never ends
  // in whitespace (plain text ends with "\n\n").
  let mut end = chars.length()
  while end > 0 &&
        (
          chars[end - 1] == '\n' ||
          chars[end - 1] == ' ' ||
          chars[end - 1] == '\t'
        ) {
    end -= 1
  }
  // Excerpts are one line: newlines become spaces, so the
  // excerpt reads cleanly inside an index list item or an RSS
  // description.
  let sb = StringBuilder()
  let limit = if end <= max_chars { end } else { max_chars }
  let mut i = 0
  let mut prev_space = true
  while i < limit {
    let c = if chars[i] == '\n' { ' ' } else { chars[i] }
    if c == ' ' {
      if !prev_space {
        sb.write_char(' ')
      }
      prev_space = true
    } else {
      sb.write_char(c)
      prev_space = false
    }
    i += 1
  }
  if end > max_chars {
    sb.write_string("…")
  }
  sb.to_string()
}

///|
/// Escape `&`, `<`, `>`, `"` for XML (RSS) and HTML attributes.
fn escape_xml(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    match c {
      '&' => sb.write_string("&amp;")
      '<' => sb.write_string("&lt;")
      '>' => sb.write_string("&gt;")
      '"' => sb.write_string("&quot;")
      _ => sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// Render one post as a complete HTML page (GFM on). The page
/// title comes from the post, not from its first heading.
fn render_post_page(post : Post) -> String {
  @lib.render_page_with_options(post.markdown, post.title, @lib.gfm_options())
}

///|
/// Render the blog index: a complete HTML page listing every
/// post (newest first) with date, tags, estimated reading time
/// (from `analyze_document`) and excerpt.
fn render_index(posts : Array[Post], site_title : String) -> String {
  let sorted = sort_posts(posts)
  let sb = StringBuilder()
  sb.write_string(
    "<!DOCTYPE html>\n<html lang=\"zh-CN\">\n<head>\n<meta charset=\"utf-8\">\n<title>" +
    escape_xml(site_title) +
    "</title>\n</head>\n<body>\n<h1>" +
    escape_xml(site_title) +
    "</h1>\n<ul>\n",
  )
  for post in sorted {
    let mins = @lib.analyze_document(post.markdown).reading_minutes
    sb.write_string(
      "<li><a href=\"" +
      escape_xml(post.slug) +
      ".html\">" +
      escape_xml(post.title) +
      "</a> — " +
      escape_xml(post.date) +
      " · 约 " +
      mins.to_string() +
      " 分钟 · " +
      escape_xml(post_excerpt(post, 60)) +
      "</li>\n",
    )
  }
  sb.write_string("</ul>\n</body>\n</html>\n")
  sb.to_string()
}

///|
/// All tags used by the posts, in first-seen order.
fn all_tags(posts : Array[Post]) -> Array[String] {
  let tags = []
  for post in posts {
    for tag in post.tags {
      if !tags.contains(tag) {
        tags.push(tag)
      }
    }
  }
  tags
}

///|
/// Render one tag page: a complete HTML page listing only the
/// posts carrying `tag` (newest first).
fn render_tag_page(tag : String, posts : Array[Post]) -> String {
  let sb = StringBuilder()
  sb.write_string(
    "<!DOCTYPE html>\n<html lang=\"zh-CN\">\n<head>\n<meta charset=\"utf-8\">\n<title>标签：" +
    escape_xml(tag) +
    "</title>\n</head>\n<body>\n<h1>标签：" +
    escape_xml(tag) +
    "</h1>\n<ul>\n",
  )
  for post in sort_posts(posts) {
    if post.tags.contains(tag) {
      sb.write_string(
        "<li><a href=\"" +
        escape_xml(post.slug) +
        ".html\">" +
        escape_xml(post.title) +
        "</a> — " +
        escape_xml(post.date) +
        "</li>\n",
      )
    }
  }
  sb.write_string("</ul>\n</body>\n</html>\n")
  sb.to_string()
}

///|
/// Render an RSS 2.0 feed for the posts (newest first). Titles
/// and excerpts are XML-escaped; links are
/// `site_url/slug.html`.
fn render_rss(
  posts : Array[Post],
  site_title : String,
  site_url : String,
) -> String {
  let sb = StringBuilder()
  sb.write_string(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<rss version=\"2.0\">\n<channel>\n<title>" +
    escape_xml(site_title) +
    "</title>\n<link>" +
    escape_xml(site_url) +
    "</link>\n",
  )
  for post in sort_posts(posts) {
    sb.write_string(
      "<item>\n<title>" +
      escape_xml(post.title) +
      "</title>\n<link>" +
      escape_xml(site_url) +
      "/" +
      escape_xml(post.slug) +
      ".html</link>\n<pubDate>" +
      escape_xml(post.date) +
      "</pubDate>\n<description>" +
      escape_xml(post_excerpt(post, 120)) +
      "</description>\n</item>\n",
    )
  }
  sb.write_string("</channel>\n</rss>\n")
  sb.to_string()
}

///|
fn main {
  let posts = sample_posts()
  println("--- index.html ---")
  println(render_index(posts, "moonmark 博客"))
  for post in sort_posts(posts) {
    println("--- " + post.slug + ".html ---")
    println(render_post_page(post))
  }
  for tag in all_tags(posts) {
    println("--- tag-" + tag + ".html ---")
    println(render_tag_page(tag, posts))
  }
  println("--- feed.xml ---")
  println(render_rss(posts, "moonmark 博客", "https://example.com/blog"))
}
