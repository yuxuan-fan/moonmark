///|
/// Blackbox tests for the documentation-site generator
/// (`sitegen.mbt`): page ordering, navigation, previous/next
/// links, search index, sitemap, heading ids and titles. The
/// generator is pure (no file IO), so every test builds the
/// site in memory and inspects the returned (path, content)
/// pairs.

///|
fn site_pages() -> Array[@moonmark.DocPage] {
  [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n欢迎使用 moonmark。\n\n## 快速上手\n\n三步即可。\n",
    },
    @moonmark.DocPage::{
      slug: "install",
      section: "入门",
      order: 2,
      markdown: "# 安装\n\n`moon add yuxuan-fan/moonmark`。\n",
    },
    @moonmark.DocPage::{
      slug: "api",
      section: "参考",
      order: 1,
      markdown: "---\ntitle: API 参考\n---\n\n# API\n\n`render` 是入口。\n",
    },
  ]
}

///|
fn site_config() -> @moonmark.DocSiteConfig {
  @moonmark.doc_site_config("测试文档", "https://example.com/docs")
}

///|
fn find_file(files : Array[(String, String)], path : String) -> String {
  for (p, c) in files {
    if p == path {
      return c
    }
  }
  ""
}

///|
fn file_paths(files : Array[(String, String)]) -> Array[String] {
  let out = []
  for (p, _) in files {
    out.push(p)
  }
  out
}

///|
test "doc site file list" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  assert_eq(file_paths(files), [
    "index.html", "intro.html", "install.html", "api.html", "search.html", "search-index.json",
    "sitemap.xml",
  ])
}

///|
test "doc site navigation and active page" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let intro = find_file(files, "intro.html")
  assert_true(
    intro.contains("<a href=\"intro.html\" class=\"active\">介绍</a>"),
  )
  assert_true(intro.contains("<a href=\"install.html\">安装</a>"))
  assert_true(intro.contains("<a href=\"api.html\">API 参考</a>"))
  // Sections appear as headings, in first-seen order.
  assert_true(intro.contains("<h2>入门</h2>"))
  assert_true(intro.contains("<h2>参考</h2>"))
  let api = find_file(files, "api.html")
  assert_true(
    api.contains("<a href=\"api.html\" class=\"active\">API 参考</a>"),
  )
  assert_true(!api.contains("class=\"active\">介绍</a>"))
}

///|
test "doc site previous and next links" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let intro = find_file(files, "intro.html")
  assert_true(!intro.contains("←"))
  assert_true(intro.contains("安装 →"))
  let install = find_file(files, "install.html")
  assert_true(install.contains("← 介绍"))
  assert_true(install.contains("API 参考 →"))
  let api = find_file(files, "api.html")
  assert_true(api.contains("← 安装"))
  assert_true(!api.contains("→"))
}

///|
test "doc site single page has no prev or next" {
  let files = @moonmark.generate_doc_site(
    [
      @moonmark.DocPage::{
        slug: "only",
        section: "入门",
        order: 1,
        markdown: "# 唯一\n\n内容。\n",
      },
    ],
    site_config(),
  )
  let only = find_file(files, "only.html")
  assert_true(!only.contains("←"))
  assert_true(!only.contains("→"))
}

///|
test "doc site ordering by order then slug" {
  let pages = [
    @moonmark.DocPage::{ slug: "b", section: "S", order: 2, markdown: "# B\n", },
    @moonmark.DocPage::{ slug: "a", section: "S", order: 2, markdown: "# A\n", },
    @moonmark.DocPage::{ slug: "c", section: "S", order: 1, markdown: "# C\n", },
  ]
  let sorted = @moonmark.sort_doc_pages(pages)
  assert_eq(sorted[0].slug, "c")
  assert_eq(sorted[1].slug, "a")
  assert_eq(sorted[2].slug, "b")
  // Sections keep first-seen order, not alphabetical order.
  let mixed = [
    @moonmark.DocPage::{
      slug: "x",
      section: "乙",
      order: 1,
      markdown: "# X\n",
    },
    @moonmark.DocPage::{
      slug: "y",
      section: "甲",
      order: 1,
      markdown: "# Y\n",
    },
  ]
  let sorted_mixed = @moonmark.sort_doc_pages(mixed)
  assert_eq(sorted_mixed[0].section, "乙")
  assert_eq(sorted_mixed[1].section, "甲")
}

///|
test "doc site duplicate slug keeps first" {
  let pages = [
    @moonmark.DocPage::{
      slug: "dup",
      section: "S",
      order: 1,
      markdown: "# First\n",
    },
    @moonmark.DocPage::{
      slug: "dup",
      section: "S",
      order: 2,
      markdown: "# Second\n",
    },
  ]
  let files = @moonmark.generate_doc_site(pages, site_config())
  assert_true(
    find_file(files, "dup.html").contains("<h1 id=\"first\">First</h1>"),
  )
  assert_true(!find_file(files, "dup.html").contains("Second"))
}

///|
test "doc page titles" {
  // Front matter wins over the heading.
  assert_eq(
    @moonmark.doc_page_title(@moonmark.DocPage::{
      slug: "x",
      section: "S",
      order: 1,
      markdown: "---\ntitle: 前置标题\n---\n\n# 标题\n",
    }),
    "前置标题",
  )
  // No front matter: first H1.
  assert_eq(
    @moonmark.doc_page_title(@moonmark.DocPage::{
      slug: "x",
      section: "S",
      order: 1,
      markdown: "# 标题\n",
    }),
    "标题",
  )
  // No heading at all: the slug.
  assert_eq(
    @moonmark.doc_page_title(@moonmark.DocPage::{
      slug: "plain",
      section: "S",
      order: 1,
      markdown: "正文。\n",
    }),
    "plain",
  )
}

///|
test "doc site heading ids and page toc" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let intro = find_file(files, "intro.html")
  assert_true(intro.contains("<h1 id=\"介绍\">介绍</h1>"))
  assert_true(intro.contains("<h2 id=\"快速上手\">快速上手</h2>"))
  assert_true(intro.contains("本页目录"))
  assert_true(intro.contains("href=\"#快速上手\""))
}

///|
test "doc site search index" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let index = find_file(files, "search-index.json")
  assert_true(index.contains("\"slug\":\"intro\""))
  assert_true(index.contains("\"title\":\"介绍\""))
  assert_true(index.contains("\"headings\":[\"介绍\",\"快速上手\"]"))
  assert_true(index.contains("\"slug\":\"api\""))
  assert_true(index.contains("\"title\":\"API 参考\""))
  assert_true(index.contains("欢迎使用 moonmark"))
  // Front matter never leaks into the index text.
  assert_true(!index.contains("title:"))
  // The search page embeds the same index and a search box.
  let search = find_file(files, "search.html")
  assert_true(search.contains("id=\"q\""))
  assert_true(search.contains("\"slug\":\"intro\""))
}

///|
test "doc site sitemap" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let sitemap = find_file(files, "sitemap.xml")
  assert_true(
    sitemap.contains("<loc>https://example.com/docs/index.html</loc>"),
  )
  assert_true(
    sitemap.contains("<loc>https://example.com/docs/intro.html</loc>"),
  )
  assert_true(sitemap.contains("<loc>https://example.com/docs/api.html</loc>"))
  // No base URL: relative locations.
  let relative = @moonmark.generate_doc_site(
    site_pages(),
    @moonmark.doc_site_config("测试文档", ""),
  )
  let rel_sitemap = find_file(relative, "sitemap.xml")
  assert_true(rel_sitemap.contains("<loc>index.html</loc>"))
  assert_true(rel_sitemap.contains("<loc>intro.html</loc>"))
  // A trailing slash on the base URL is not doubled.
  let slashed = @moonmark.generate_doc_site(
    site_pages(),
    @moonmark.doc_site_config("测试文档", "https://example.com/docs/"),
  )
  assert_true(
    find_file(slashed, "sitemap.xml").contains(
      "<loc>https://example.com/docs/intro.html</loc>",
    ),
  )
}

///|
test "doc site home page" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let home = find_file(files, "index.html")
  assert_true(home.contains("<h1>测试文档</h1>"))
  assert_true(home.contains("<a href=\"intro.html\">介绍</a>"))
  assert_true(home.contains("分钟"))
  assert_true(home.contains("<a href=\"search.html\">搜索文档 →</a>"))
}

///|
test "doc site gfm on by default" {
  let files = @moonmark.generate_doc_site(site_pages(), site_config())
  let table_page = @moonmark.generate_doc_site(
    [
      @moonmark.DocPage::{
        slug: "t",
        section: "S",
        order: 1,
        markdown: "# 表格\n\n| a |\n| --- |\n| 1 |\n",
      },
    ],
    site_config(),
  )
  assert_true(find_file(table_page, "t.html").contains("<table>"))
  // GFM off: the same table stays literal text.
  let plain_config = @moonmark.DocSiteConfig::{
    title: "测试文档",
    base_url: "",
    gfm: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    footer: true,
  }
  let plain = @moonmark.generate_doc_site(
    [
      @moonmark.DocPage::{
        slug: "t",
        section: "S",
        order: 1,
        markdown: "# 表格\n\n| a |\n| --- |\n| 1 |\n",
      },
    ],
    plain_config,
  )
  assert_true(!find_file(plain, "t.html").contains("<table>"))
  ignore(files)
}

///|
test "doc site empty pages" {
  let files = @moonmark.generate_doc_site([], site_config())
  assert_true(find_file(files, "index.html").contains("暂无页面"))
  assert_eq(find_file(files, "search-index.json"), "[]")
  assert_true(
    find_file(files, "sitemap.xml").contains(
      "<loc>https://example.com/docs/index.html</loc>",
    ),
  )
  assert_true(
    !find_file(files, "sitemap.xml").contains(
      ".html</loc>\n<url><loc>https://example.com/docs/intro",
    ),
  )
}

///|
test "doc site excerpt truncation" {
  let long_md = "# 长文\n\n" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。" +
    "这是一段很长的中文内容，用来测试摘要截断。\n"
  let files = @moonmark.generate_doc_site(
    [
      @moonmark.DocPage::{
        slug: "long",
        section: "S",
        order: 1,
        markdown: long_md,
      },
    ],
    site_config(),
  )
  let index = find_file(files, "search-index.json")
  assert_true(index.contains("…"))
}
