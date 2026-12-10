///|
/// One-click documentation-site workflow: the executable half
/// of `generate_doc_site_with_validation`.
///
/// Run with no arguments to build the bundled sample site —
/// the six pages of `examples/docs-repo/` (including the
/// troubleshooting page, which deliberately carries one broken
/// link and one heading jump so the validation report has
/// something to catch). Run with one argument, a site-manifest
/// JSON string (see `parse_site_manifest`), to build a site
/// from your own Markdown collection instead; that is what
/// `scripts/moonmark-docs.sh` does after it reads a directory
/// of `.md` files.
///
/// Output is `--- <path> ---` followed by that file's content,
/// one file after another (the same framing as
/// `examples/docs-site/`), so a caller can split it into real
/// files: index, one page per document, search page, search
/// index, sitemap, `validation-report.md` and
/// `validation-report.json`.
///
/// Run: `moon run examples/docs-workflow`
///      `moon run examples/docs-workflow -- '{"title": "T", "pages": [...]}'`

///|
/// The sample site: the six pages of `examples/docs-repo/`,
/// embedded here so the workflow runs with no arguments.
fn sample_pages() -> Array[@lib.DocPage] {
  [
    @lib.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "---\ntitle: 介绍\nsection: 入门\norder: 1\n---\n\n# 介绍\n\n这是一份示例文档仓库，用来演示 moonmark 的一键文档站工作流：把一个 Markdown 文件集合变成带导航、搜索、站点地图和校验报告的静态文档站。\n\n## 它能做什么\n\n- 解析 Markdown，输出 HTML\n- 生成文档站、博客、幻灯片\n- 检查、对比、导出文档\n\n先看[快速开始](quickstart.md)，再读[指南](guide.md#安装)。\n",
    },
    @lib.DocPage::{
      slug: "quickstart",
      section: "入门",
      order: 2,
      markdown: "---\ntitle: 快速开始\nsection: 入门\norder: 2\n---\n\n# 快速开始\n\n安装 MoonBit 工具链，然后运行：\n\n```sh\nmoon add yuxuan-fan/moonmark\n```\n\n然后调用 `render`：\n\n```moonbit\n// moon.pkg: \"yuxuan-fan/moonmark/src\" @moonmark\n@moonmark.render(\"# Hello\")\n```\n\n装好之后按[安装](install.md)继续。\n",
    },
    @lib.DocPage::{
      slug: "install",
      section: "入门",
      order: 3,
      markdown: "---\ntitle: 安装\nsection: 入门\norder: 3\n---\n\n# 安装\n\n需要 MoonBit 工具链。安装后运行 `moon test`，655 个官方示例应该全部通过。\n\n| 步骤 | 命令 |\n| --- | --- |\n| 安装工具链 | 见 MoonBit 官网 |\n| 添加依赖 | `moon add yuxuan-fan/moonmark` |\n| 跑测试 | `moon test` |\n",
    },
    @lib.DocPage::{
      slug: "api",
      section: "参考",
      order: 1,
      markdown: "---\ntitle: API 参考\nsection: 参考\norder: 1\n---\n\n# API 参考\n\n`render` 是最常用的入口。\n\n| 函数 | 用途 |\n| --- | --- |\n| `render` | CommonMark 渲染 |\n| `render_gfm` | GFM 渲染 |\n| `generate_doc_site` | 生成文档站 |\n| `validate_doc_site` | 校验文档站 |\n| `parse_site_manifest` | 解析建站清单 |\n\n细节见[指南](guide.md)。\n",
    },
    @lib.DocPage::{
      slug: "guide",
      section: "参考",
      order: 2,
      markdown: "---\ntitle: 使用指南\nsection: 参考\norder: 2\n---\n\n# 使用指南\n\n## 安装\n\n先完成[安装](install.md)。\n\n## 用法\n\n- [ ] 写 Markdown\n- [x] 运行一键建站\n- [ ] 打开生成的 `index.html`\n\n渲染、校验、建站都由同一个库完成，不需要再写解析器。\n",
    },
    @lib.DocPage::{
      slug: "troubleshooting",
      section: "参考",
      order: 3,
      markdown: "---\ntitle: 故障排查\nsection: 参考\norder: 3\n---\n\n# 故障排查\n\n### 常见问题\n\n如果页面打不开，先确认输出目录里有 `index.html`。\n\n更多背景见[缺失页](missing-page.md)，也可以去 [MoonBit 官网](https://moonbitlang.com) 查工具链文档。\n",
    },
  ]
}

///|
/// Build the sample site with its validation report.
fn generated_files() -> Array[(String, String)] {
  let config = @lib.DocSiteConfig::{
    title: "示例文档站",
    base_url: "",
    gfm: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
  }
  @lib.generate_doc_site_with_validation(sample_pages(), config)
}

///|
/// Build a site from a manifest JSON string. Returns
/// `Err(message)` when the manifest does not parse.
fn generated_files_from_manifest(
  json : String,
) -> Result[Array[(String, String)], String] {
  match @lib.parse_site_manifest(json) {
    Ok(manifest) => {
      let config = @lib.doc_site_config(manifest.title, "")
      Ok(@lib.generate_doc_site_with_validation(manifest.pages, config))
    }
    Err(msg) => Err(msg)
  }
}

///|
fn print_files(files : Array[(String, String)]) -> Unit {
  for (path, content) in files {
    println("--- " + path + " ---")
    println(content)
  }
}

///|
fn main {
  let args = @env.args()
  if args.length() > 1 {
    match generated_files_from_manifest(args[1]) {
      Ok(files) => print_files(files)
      Err(msg) => println("error: " + msg)
    }
  } else {
    print_files(generated_files())
  }
}
