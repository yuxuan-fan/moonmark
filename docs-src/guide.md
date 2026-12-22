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

JavaScript / TypeScript 项目也可以从 npm 安装（ESM + CJS，零依赖，
附类型声明）：

```sh
npm install moonmark
```

```js
import { render } from "moonmark";
render("# Hello *world*");
```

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

仓库自带命令行工具，不用写代码也能用。克隆后安装（装到 `~/.moon/bin/moonmark`）：

```sh
moon install ./cmd/moonmark
```

动词子命令与标志两种写法等价，退出码：0 成功，1 输入解析/转换/校验失败或 lint 有问题，2 用法错误。

```sh
# 渲染与检查
moonmark render --gfm "# Hello *world*"   # Markdown → HTML
moonmark latex "# Hi"                     # Markdown → LaTeX
moonmark lint "# Hi"                      # lint（有问题退出码 1）

# 配置格式
moonmark convert yaml 'a = 1'             # 配置互转（自动识别输入）
moonmark check 'a: 1'                     # 配置语法校验
moonmark toml 'a = 1'                     # TOML → 规范化 JSON

# 文件、stdin 与文档站（包装脚本读文件）
sh scripts/moonmark render --gfm notes.md -o notes.html
cat notes.md | sh scripts/moonmark render --gfm -
sh scripts/moonmark docs docs-src /tmp/my-docs

moonmark help                             # 全部动词与标志
```

不安装也能跑：`moon run cmd/moonmark -- render "# Hi"`（旧入口 `moon run cmd/main -- ...` 同样可用）。注册表安装（0.32.0 起）：`moon install yuxuan-fan/moonmark/cmd/moonmark`。

也可以构建原生二进制（单文件，不依赖 MoonBit 运行时）：克隆后运行 `sh scripts/build_native.sh`，产物在 `dist/moonmark`（Windows 为 `dist/moonmark.exe`）。预编译二进制（Linux / macOS / Windows）在 [GitHub Releases](https://github.com/yuxuan-fan/moonmark/releases) 下载；CI 也在推送到 main 时构建同样的二进制并上传为 Actions artifact（保留 30 天）。

## 在线演示

[演示页](https://yuxuan-fan.github.io/moonmark/)可以在浏览器里实时渲染：左边写 Markdown，右边看结果，还能看 AST 视图、跑 linter、生成目录、对比文档差异、试用 TOML / JSON / YAML 解析与 HTML → Markdown。浏览器引擎优先用 MoonBit 编译的 WebAssembly（wasm-gc），不支持时自动回退 JavaScript 构建，页脚会标明当前引擎。性能数字见[性能基准页](https://yuxuan-fan.github.io/moonmark/benchmarks.html)。

## 生成文档站

`generate_doc_site` 把一组 Markdown 页面变成带导航、搜索、站点地图的静态站；本页和 [API 概览](api.md)就是用它生成的，源文件在仓库的 `docs-src/`，构建步骤在 `scripts/build_docs_pages.sh`，`demo/build.sh` 会一起跑：

```sh
sh scripts/moonmark-docs.sh docs-src /tmp/my-docs "moonmark 文档"
```

这条命令还会出一份校验报告：断链、标题跳级、lint 问题都会被抓出来，报告不通过时退出码为 1。
