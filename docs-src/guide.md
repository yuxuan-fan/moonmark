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

### 只导入需要的子包

库内部按功能拆成子包，也可以只导入其中一个
（0.36.0 起子包随注册表版本发布，也可继续用
主包；以下写法适用于拆分后的版本）：

| 子包 | 内容 | 依赖 |
| --- | --- | --- |
| `yuxuan-fan/moonmark/src/core` | Markdown 解析/渲染、GFM、AST、linter、目录、diff、HTML→Markdown | 无（仅内部助手） |
| `yuxuan-fan/moonmark/src/config` | JSON / TOML / YAML、互转、JSON Schema | regex（Schema 的 `pattern` 检查） |
| `yuxuan-fan/moonmark/src/regex` | ECMA-262 正则引擎 | 无（仅内部助手） |
| `yuxuan-fan/moonmark/src/site` | 文档站生成与校验 | core + config |

```moonbit
// moon.pkg: "yuxuan-fan/moonmark/src/core" @core
@core.render("# Hello")
```

主包 `yuxuan-fan/moonmark/src` 重新导出全部子包的
公开类型与函数，旧代码无需改动；唯一差别是枚举
构造器要带类型名写，如 `@moonmark.Block::Paragraph(_)`
（不能再写裸的 `@moonmark.Paragraph(_)`）。可运行
示例见仓库 `examples/subpackages/`。

体积上要如实说明：MoonBit 的 JS 链接器本来就会
消除未用函数，所以只调 `render` 时导入主包与只导入
core 的产物差不多大。实测（JS release 构建，
`sh scripts/measure_bundles.sh` 可复现；每行是一个
只调用该领域代表入口的小程序）：

| 探针 | 原始 | gzip |
| --- | ---: | ---: |
| core（GFM 渲染 + 分析 + lint） | 480 KB | 68 KB |
| config（TOML/YAML 解析 + Schema 校验） | 1,259 KB | 163 KB |
| regex（`\p{...}` 搜索） | 425 KB | 57 KB |
| site（生成文档站） | 505 KB | 73 KB |
| 主包只调 `render` | 419 KB | 61 KB |
| 主包四领域各调一个入口 | 1,196 KB | 172 KB |

数据表（Unicode 属性、文字系统、大小写折叠、emoji
序列、HTML 实体、标点范围）以打包字符串存储：
区间表存 delta、实体名存共享前缀，整数走 varint
编码，加载时解码一次成原来的数组（编码见
`scripts/packed_table.mjs`，解码在
`src/internal/packed.mbt`）。打包前同一组探针是
core 876 KB、config 4,743 KB、regex 3,905 KB、
主包四领域 5,085 KB（gzip 分别 91 / 374 / 267 /
404 KB）——元组数组字面量在 JS 产物里每个条目都
是一次带长混淆名的构造调用，是体积大头。代价是
加载时多一次解码（node 实测 demo JS 包 import
初始化约慢 15 ms 量级，debug 构建）。
子包拆分的主要收益是依赖边界清楚、只用 Markdown
时不必把配置与正则的 API 和数据表纳入自己的
依赖图；最终产物大小仍取决于实际调用了什么。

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

## VS Code 扩展

仓库 `vscode/` 目录里有一个 VS Code 扩展，引擎是 npm 包的同一份
JS 构建，全部本地运行：

- **预览**：`moonmark: Open Preview to the Side`
  （`Ctrl+Shift+Alt+V` / `Cmd+Shift+Alt+V`），GFM 表格、删除线、
  任务列表、脚注与代码高亮，跟随编辑器主题，随输入更新；
  GFM / 高亮 / 扩展语法 / 数学公式可在设置里逐项开关
  （`moonmark.preview.*`）。
- **lint 诊断**：空链接、标题跳级等问题随输入进 Problems 面板，
  与命令行 `moonmark lint` 同一 linter；`moonmark.lint.enabled`
  可关。
- **插入目录 / 字数统计**：`moonmark: Insert Table of Contents`
  在光标处插入带链接的标题目录，`moonmark: Word Count` 报字数、
  字符数与预计阅读时长。

扩展尚未上架 Marketplace，先用 `.vsix` 本地安装（打包零依赖，
不需要 vsce）：

```sh
cd vscode
node build.mjs --vsix
code --install-extension moonmark-0.36.2.vsix
```

## WebAssembly 组件（Component Model）

moonmark 也可以打包成 WebAssembly 组件，供任何支持 Component
Model 的宿主调用（wasmtime、jco 转译后的 JavaScript 等），
不需要宿主有 MoonBit 或 WASI 运行时。接口用 WIT 定义在
`wit/moonmark.wit`（包 `moonmark:markdown@0.36.2`）：

- `render(markdown) -> string`：CommonMark 渲染为 HTML
- `render-gfm(markdown) -> string`：GFM 扩展开启的渲染
- `lint(markdown) -> list<lint-issue>`：结构化 lint 问题
  （`line` / `rule` / `message`），空列表表示无问题
- `version() -> string`：库版本号

组件没有任何 import（不读文件、不看时钟、不联网），宿主可以
零权限运行；只编译 `src/core` 子包。构建需要 MoonBit 工具链
与 `wasm-tools`：

```sh
sh scripts/build_component.sh   # 产物 dist/moonmark.component.wasm
sh scripts/test_component.sh    # wasmtime 宿主实测

wasmtime run --invoke 'moonmark:markdown/renderer.render@0.36.2("# Hello *world*")' \
  dist/moonmark.component.wasm
```

原理：MoonBit 本身没有组件目标，走官方路径——wit-bindgen 的
MoonBit 后端从 WIT 生成 canonical ABI 绑定（在 `component/gen/`，
已入库，普通构建不需要 wit-bindgen；改 WIT 后跑
`sh scripts/build_component.sh --regen`），`moon build --target wasm`
编译线性内存 core 模块（浏览器演示用的 wasm-gc 目标不能包装成
组件），再由 `wasm-tools component new` 包装成组件并校验。
JavaScript 宿主用法与许可说明见仓库 `component/README.md`。

## 生成文档站

`generate_doc_site` 把一组 Markdown 页面变成带导航、搜索、站点地图的静态站；本页和 [API 概览](api.md)就是用它生成的，源文件在仓库的 `docs-src/`，构建步骤在 `scripts/build_docs_pages.sh`，`demo/build.sh` 会一起跑：

```sh
sh scripts/moonmark-docs.sh docs-src /tmp/my-docs "moonmark 文档"
```

不想从零搭，用模板仓库一键复制：[moonmark-docs-template](https://github.com/yuxuan-fan/moonmark-docs-template)（[在线演示](https://yuxuan-fan.github.io/moonmark-docs-template/)），改 `docs/` 推送即自动检查并部署到 GitHub Pages；`base_url` 留空会自动推导，每页页脚的 `Powered by moonmark` 可用 `footer = false` 去掉。

这条命令还会出一份校验报告：断链、标题跳级、lint 问题都会被抓出来，报告不通过时退出码为 1。
