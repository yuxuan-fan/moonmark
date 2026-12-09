///|
/// Tests for the documentation-site downstream example: the
/// sample site must generate a complete site through moonmark's
/// public API, and nothing else.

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
test "docs site sample has six pages in two sections" {
  let pages = sample_pages()
  assert_eq(pages.length(), 6)
  let sections = []
  for page in pages {
    if !sections.contains(page.section) {
      sections.push(page.section)
    }
  }
  assert_eq(sections, ["入门", "参考"])
}

///|
test "docs site example generates ten files" {
  let files = generated_files()
  assert_eq(files.length(), 10)
  assert_true(find_file(files, "index.html").contains("moonmark 文档站"))
  assert_true(find_file(files, "sitemap.xml").contains("extensions.html"))
}

///|
test "docs site example extensions page renders deflist and superscript" {
  let files = generated_files()
  let ext = find_file(files, "extensions.html")
  assert_true(ext.contains("<dl>"))
  assert_true(ext.contains("<dt>定义列表</dt>"))
  assert_true(ext.contains("<sup>2</sup>"))
  // The extensions page's own table of contents links work.
  assert_true(ext.contains("href=\"#扩展语法\""))
}

///|
test "docs site example search index covers all pages" {
  let files = generated_files()
  let index = find_file(files, "search-index.json")
  for slug in ["intro", "quickstart", "install", "api", "extensions", "faq"] {
    assert_true(index.contains("\"slug\":\"" + slug + "\""))
  }
  assert_true(index.contains("快速开始"))
}

///|
test "docs site example home lists every page" {
  let files = generated_files()
  let home = find_file(files, "index.html")
  for slug in ["intro", "quickstart", "install", "api", "extensions", "faq"] {
    assert_true(home.contains("href=\"" + slug + ".html\""))
  }
  assert_true(home.contains("搜索文档"))
}
