///|
/// Docs-site example: render a small static site from in-memory
/// Markdown pages (`render_site`), with a navigation bar linking
/// every page.
///
/// Run: `moon run examples/docs`
/// Each page is printed as `--- slug.html (N bytes) ---` followed
/// by its HTML. A shell wrapper (`scripts/moonmark-site.sh`)
/// can write the same pairs to real files.
fn main {
  let pages = [
    @lib.SitePage::{
      slug: "index",
      title: "首页",
      markdown: "# 文档站\n\n欢迎使用本产品。\n\n- [快速开始](start.html)\n- [API 参考](api.html)\n",
    },
    @lib.SitePage::{
      slug: "start",
      title: "快速开始",
      markdown: "# 快速开始\n\n```sh\nmoon run examples/docs\n```\n\n三步上手：\n\n1. 写 Markdown\n2. 调用 `render_site`\n3. 得到完整 HTML 页面\n",
    },
    @lib.SitePage::{
      slug: "api",
      title: "API 参考",
      markdown: "# API 参考\n\n| 函数 | 说明 |\n| --- | --- |\n| `render` | CommonMark 渲染 |\n| `render_gfm` | GFM 渲染 |\n| `render_page` | 完整 HTML 文档 |\n| `render_site` | 静态站点 |\n| `render_slides` | 幻灯片 |\n| `render_chat` | 安全聊天渲染 |\n",
    },
  ]
  let site = @lib.render_site_with_options(pages, @lib.gfm_options())
  for (slug, html) in site {
    println(
      "--- " + slug + ".html (" + html.length().to_string() + " bytes) ---",
    )
    println(html)
  }
  // The index page also demonstrates the table of contents and
  // the JSON search index for its headings.
  println("--- TOC (index page, Markdown) ---")
  println(@lib.render_toc_markdown(@lib.table_of_contents(pages[0].markdown)))
  println("--- search index (index page, JSON) ---")
  println(@lib.render_search_index_json(@lib.search_index(pages[0].markdown)))
}
