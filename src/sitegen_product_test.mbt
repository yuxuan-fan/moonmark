///|
/// doc-site generator as a complete product.
/// The manifest now carries the full site configuration
/// (base URL, GFM/highlight/extension toggles, explicit nav
/// order — what `site.toml` next to the Markdown sources
/// feeds through `scripts/moonmark-docs.sh`), and every
/// generated page's sidebar carries the site title and a
/// search link. moonmark's own docs site (docs-src/site.toml)
/// is generated this way.

///|
fn sitegen_product_manifest() -> String {
  "{\"title\":\"我的文档\",\"base_url\":\"https://example.com/docs\"," +
  "\"highlight\":true,\"definition_lists\":true," +
  "\"nav\":[\"guide\",\"intro\"],\"pages\":[" +
  "{\"slug\":\"intro\",\"section\":\"入门\",\"order\":1," +
  "\"markdown\":\"# 介绍\\n\\n```moonbit\\nfn main { println(1) }\\n```\\n\"}," +
  "{\"slug\":\"guide\",\"section\":\"指南\",\"order\":1," +
  "\"markdown\":\"# 指南\\n\\n## 安装\\n\\n术语\\n:   定义一\\n\"}," +
  "{\"slug\":\"api\",\"section\":\"参考\",\"order\":1," +
  "\"markdown\":\"# API\\n\\n入口。\\n\"}]}"
}

///|
test "sitegen_product manifest carries full site config" {
  match @moonmark.parse_site_manifest(sitegen_product_manifest()) {
    Ok(m) => {
      assert_eq(m.title, "我的文档")
      assert_eq(m.config.base_url, "https://example.com/docs")
      assert_true(m.config.gfm)
      assert_true(m.config.highlight)
      assert_true(m.config.definition_lists)
      assert_false(m.config.subscript)
      assert_true(m.config.footer)
    }
    Err(msg) => fail(msg)
  }
}

///|
test "sitegen_product manifest nav orders pages and sections" {
  match @moonmark.parse_site_manifest(sitegen_product_manifest()) {
    Ok(m) => {
      // Nav-listed pages come first, in nav order; the
      // unlisted page keeps its place after them.
      assert_eq(m.pages[0].slug, "guide")
      assert_eq(m.pages[1].slug, "intro")
      assert_eq(m.pages[2].slug, "api")
      let files = @moonmark.generate_doc_site(m.pages, m.config)
      let mut guide_html = ""
      for (path, content) in files {
        if path == "guide.html" {
          guide_html = content
        }
      }
      // Sidebar sections follow the nav: 指南 before 入门.
      let guide_at = guide_html.find("<h2>指南</h2>")
      let intro_at = guide_html.find("<h2>入门</h2>")
      assert_true(guide_at is Some(_))
      assert_true(intro_at is Some(_))
      match (guide_at, intro_at) {
        (Some(g), Some(i)) => assert_true(g < i)
        _ => fail("sidebar sections missing")
      }
    }
    Err(msg) => fail(msg)
  }
}

///|
test "sitegen_product manifest rejects bad config types" {
  match @moonmark.parse_site_manifest("{\"highlight\":\"yes\",\"pages\":[]}") {
    Ok(_) => fail("string highlight must be rejected")
    Err(msg) => assert_true(msg.contains("highlight"))
  }
  match @moonmark.parse_site_manifest("{\"nav\":[1],\"pages\":[]}") {
    Ok(_) => fail("non-string nav must be rejected")
    Err(msg) => assert_true(msg.contains("nav"))
  }
  match @moonmark.parse_site_manifest("{\"base_url\":3,\"pages\":[]}") {
    Ok(_) => fail("non-string base_url must be rejected")
    Err(msg) => assert_true(msg.contains("base_url"))
  }
}

///|
test "sitegen_product generated site: sidebar, toc, search, highlight" {
  match @moonmark.parse_site_manifest(sitegen_product_manifest()) {
    Ok(m) => {
      let files = @moonmark.generate_doc_site(m.pages, m.config)
      let mut intro_html = ""
      let mut guide_html = ""
      let mut search_index = ""
      let mut sitemap = ""
      for (path, content) in files {
        if path == "intro.html" {
          intro_html = content
        }
        if path == "guide.html" {
          guide_html = content
        }
        if path == "search-index.json" {
          search_index = content
        }
        if path == "sitemap.xml" {
          sitemap = content
        }
      }
      // Sidebar: site title links home, search link present,
      // current page marked active.
      assert_true(intro_html.contains("class=\"site-title\""))
      assert_true(intro_html.contains("href=\"index.html\">我的文档</a>"))
      assert_true(intro_html.contains("href=\"search.html\">搜索文档</a>"))
      assert_true(intro_html.contains("href=\"intro.html\" class=\"active\""))
      // Per-page TOC on the guide page.
      assert_true(guide_html.contains("本页目录"))
      // Definition lists on via config.
      assert_true(guide_html.contains("<dl>"))
      // Syntax highlighting on via config.
      assert_true(intro_html.contains("class=\"tok-"))
      // Search index carries every page.
      assert_true(search_index.contains("\"slug\":\"guide\""))
      assert_true(search_index.contains("\"slug\":\"api\""))
      // Sitemap uses the configured base URL.
      assert_true(sitemap.contains("https://example.com/docs/guide.html"))
    }
    Err(msg) => fail(msg)
  }
}

///|
test "sitegen_product manifest defaults match doc_site_config" {
  match @moonmark.parse_site_manifest("{\"pages\":[]}") {
    Ok(m) => {
      assert_eq(m.title, "")
      assert_eq(m.config.base_url, "")
      assert_true(m.config.gfm)
      assert_false(m.config.highlight)
    }
    Err(msg) => fail(msg)
  }
}

///|
test "sitegen_product footer on by default, removable via manifest" {
  let page = @moonmark.DocPage::{
    slug: "intro",
    section: "入门",
    order: 1,
    markdown: "# 介绍\n\n正文。\n",
  }
  let files = @moonmark.generate_doc_site(
    [page],
    @moonmark.doc_site_config("我的文档", ""),
  )
  let mut index_html = ""
  for (path, content) in files {
    if path == "index.html" {
      index_html = content
    }
  }
  assert_true(index_html.contains("Powered by"))
  assert_true(index_html.contains("https://github.com/yuxuan-fan/moonmark"))
  match
    @moonmark.parse_site_manifest(
      "{\"footer\":false,\"pages\":[{\"slug\":\"intro\"," +
      "\"markdown\":\"# 介绍\\n\"}]}",
    ) {
    Ok(m) => {
      assert_false(m.config.footer)
      let files2 = @moonmark.generate_doc_site(m.pages, m.config)
      for (_, content) in files2 {
        assert_false(content.contains("Powered by"))
      }
    }
    Err(msg) => fail(msg)
  }
  match @moonmark.parse_site_manifest("{\"footer\":\"no\",\"pages\":[]}") {
    Ok(_) => fail("string footer must be rejected")
    Err(msg) => assert_true(msg.contains("footer"))
  }
}
