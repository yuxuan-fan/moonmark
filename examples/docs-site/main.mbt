///|
/// Documentation-site example: a real downstream consumer of
/// moonmark's site generator. It defines a small sample site
/// (six pages in two sections, including a page that uses the
/// new definition-list and superscript extensions) and prints
/// every generated file — index, one page per document, search
/// page, search index and sitemap — so the output can be piped
/// to files or inspected directly.
///
/// Run: `moon run examples/docs-site`
/// The output is `--- <path> ---` followed by that file's
/// content, one file after another. It parses no Markdown
/// itself: everything goes through `generate_doc_site`.

///|
/// The sample site: six pages, two sections.
fn sample_pages() -> Array[@lib.DocPage] {
  [
    @lib.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\nmoonmark 是用 MoonBit 写的 CommonMark 解析器。\n\n## 它能做什么\n\n- 解析 Markdown，输出 HTML\n- 生成文档站、博客、幻灯片\n- 检查、对比、导出文档\n",
    },
    @lib.DocPage::{
      slug: "quickstart",
      section: "入门",
      order: 2,
      markdown: "# 快速开始\n\n```sh\nmoon add yuxuan-fan/moonmark\n```\n\n然后调用 `render`：\n\n```moonbit\n// moon.pkg: \"yuxuan-fan/moonmark/src\" @moonmark\n@moonmark.render(\"# Hello\")\n```\n",
    },
    @lib.DocPage::{
      slug: "install",
      section: "入门",
      order: 3,
      markdown: "# 安装\n\n需要 MoonBit 工具链。安装后运行 `moon test`，\n655 个官方示例应该全部通过。\n",
    },
    @lib.DocPage::{
      slug: "api",
      section: "参考",
      order: 1,
      markdown: "---\ntitle: API 参考\n---\n\n# API\n\n`render` 是最常用的入口。\n\n| 函数 | 用途 |\n| --- | --- |\n| `render` | CommonMark 渲染 |\n| `render_gfm` | GFM 渲染 |\n| `generate_doc_site` | 生成文档站 |\n",
    },
    @lib.DocPage::{
      slug: "extensions",
      section: "参考",
      order: 2,
      markdown: "# 扩展语法\n\n除了 GFM，moonmark 还有两个可选扩展。\n\n定义列表\n:   术语加一行 `: 定义`，渲染为 `<dl>`。\n\n上标与下标\n:   `x^2^` 是上标，`H~2~O` 是下标（下标需要关闭删除线）。\n\n化学式\n:   水是 H2O，二次方是 x^2^。\n",
    },
    @lib.DocPage::{
      slug: "faq",
      section: "参考",
      order: 3,
      markdown: "# 常见问题\n\n## 速度怎么样\n\n原生 release 下 118 KB 文档约 8 毫秒。\n\n## 支持 GFM 吗\n\n支持：表格、删除线、任务列表、自动链接、脚注。\n",
    },
  ]
}

///|
/// Generate the sample site. Definition lists and superscript
/// are on, so the extensions page renders its `<dl>` and
/// `<sup>`; subscript stays off on purpose, because GFM
/// strikethrough is on and a single `~x~` is strikethrough
/// there (the page itself says so).
fn generated_files() -> Array[(String, String)] {
  let config = @lib.DocSiteConfig::{
    title: "moonmark 文档站",
    base_url: "https://example.com/docs",
    gfm: true,
    highlight: false,
    definition_lists: true,
    subscript: false,
    superscript: true,
    footer: true,
  }
  @lib.generate_doc_site(sample_pages(), config)
}

///|
fn main {
  for (path, content) in generated_files() {
    println("--- " + path + " ---")
    println(content)
  }
}
