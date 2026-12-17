---
title: 使用指南
section: 指南
order: 1
---

# 使用指南

moonmark 是用 MoonBit 写的 CommonMark 解析器 + HTML 渲染器，也是一个工具箱：GFM 扩展、HTML → Markdown 逆向转换、linter、目录、文档站生成器、TOML / JSON / YAML 解析都在同一个库里。本页讲怎么用；函数清单见 [API 概览](api.md)。

## 安装

需要 MoonBit 工具链，然后在你的项目里添加依赖：

```sh
moon add yuxuan-fan/moonmark
```

并在你的 `moon.pkg` 里导入主包：

```
import {
  "yuxuan-fan/moonmark/src",
}
```

下文的 `@moonmark.` 即指这个包。

也可以直接克隆仓库跑测试与演示：

```sh
git clone https://github.com/yuxuan-fan/moonmark
cd moonmark
moon test
sh demo/build.sh && cd demo && python3 -m http.server 8000
```

## 渲染 Markdown

最常用的入口是 `render`（纯 CommonMark）和 `render_gfm`（GFM 扩展全开）：

```moonbit
let html = @moonmark.render("# Hello")
let gfm = @moonmark.render_gfm("| a |\n| --- |\n| 1 |\n")
```

想自己选扩展，用 `render_with_options` 配 `Options`：

```moonbit
let opts = @moonmark.gfm_options()
let html = @moonmark.render_with_options("# Hi", opts)
```

GFM 扩展包括表格、删除线、任务列表、自动链接、脚注和 tagfilter；再往上还有定义列表、上标、下标、数学公式（`$...$` / `$$...$$`），见 [API 概览](api.md)。

## HTML 转回 Markdown

`html_to_markdown` 把 HTML 转回 Markdown：

```moonbit
let md = @moonmark.html_to_markdown("<h1>Hi</h1>\n<p>A <em>brave</em> new world.</p>\n")
// "# Hi\n\nA *brave* new world.\n"
```

往返保留含义、不保证逐字相同：引用式链接变行内链接、软换行变空格、代码围栏信息串只留首词，完整损失清单见仓库 README 的「HTML → Markdown 往返说明」一节。

## 命令行

仓库自带 `cmd/main`，不用写代码也能用：

```sh
moon run cmd/main -- "# Hello *world*"
moon run cmd/main -- --gfm $'| a |\n| --- |\n| 1 |'   # bash 换行写法
moon run cmd/main -- --html-to-md "<h1>Hi</h1>"
moon run cmd/main -- --lint $'# Hi\n\ntext'   # lint 一段 Markdown 文本
sh scripts/moonmark --gfm notes.md   # 渲染文件（包装脚本读文件）
moon run cmd/main -- --toml 'a = 1'
moon run cmd/main -- --json '{"a": 1}'
```

## 在线演示

[演示页](https://yuxuan-fan.github.io/moonmark/)可以在浏览器里实时渲染：左边写 Markdown，右边看结果，还能看 AST 视图、跑 linter、生成目录、对比文档差异、试用 TOML / JSON / YAML 解析与 HTML → Markdown。性能数字见[性能基准页](https://yuxuan-fan.github.io/moonmark/benchmarks.html)。

## 生成文档站

`generate_doc_site` 把一组 Markdown 页面变成带导航、搜索、站点地图的静态站；本页和 [API 概览](api.md)就是用它生成的，源文件在仓库的 `docs-src/`，构建步骤在 `scripts/build_docs_pages.sh`，`demo/build.sh` 会一起跑：

```sh
sh scripts/moonmark-docs.sh docs-src /tmp/my-docs "moonmark 文档"
```

这条命令还会出一份校验报告：断链、标题跳级、lint 问题都会被抓出来，报告不通过时退出码为 1。
