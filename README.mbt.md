# moonmark 🌙

[![CI](https://github.com/yuxuan-fan/moonmark/actions/workflows/stable_check.yml/badge.svg)](https://github.com/yuxuan-fan/moonmark/actions/workflows/stable_check.yml)
[![mooncakes](https://img.shields.io/badge/mooncakes-v0.37.0-blue)](https://mooncakes.io/docs/yuxuan-fan/moonmark)
[![CommonMark](https://img.shields.io/badge/CommonMark-655%2F655-brightgreen)](#先看实测)
[![tests](https://img.shields.io/badge/tests-4747%20passing-brightgreen)](#先看实测)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**文档 + 配置 + 工具，一库全包。**

不只是 Markdown 解析器：同一套 MoonBit 库同时处理文档、配置文件
与开发者工具。当前版本 v0.37.0。

| 文档 | 配置 | 工具 |
| --- | --- | --- |
| CommonMark **655/655**、GFM、安全渲染 | YAML / TOML / JSON 解析互转、键源位置、JSON Schema | CLI、GitHub Action、MCP、文档站、在线编辑器、配置转换 |

[在线编辑器](https://yuxuan-fan.github.io/moonmark/) ·
[使用指南](https://yuxuan-fan.github.io/moonmark/guide.html) ·
[API 概览](https://yuxuan-fan.github.io/moonmark/api.html) ·
[配置转换](https://yuxuan-fan.github.io/moonmark/config.html) ·
[工具集](https://yuxuan-fan.github.io/moonmark/tools.html) ·
[用户故事](https://yuxuan-fan.github.io/moonmark/story.html) ·
[English](README.en.md)

安装：`moon add yuxuan-fan/moonmark`

三种直接用法：在线编辑器、GitHub Action、命令行；
作库则供开发者集成。

[![moonmark 在线编辑器：左侧输入 Markdown，右侧实时预览](assets/editor-demo.gif)](https://yuxuan-fan.github.io/moonmark/)

## 先看实测

数字都是实测的，测试都在仓库里，可以自己跑（`moon test`）；
比对方法与记账细节见下文「合规对照」。

| 证据 | 结果 |
| --- | --- |
| CommonMark 0.31.2 | **655 / 655（100%）** |
| GFM 专属示例 | **59 / 59**，按上游归一化比对（方法见下） |
| TOML / JSON | TOML 1.0 与 1.1、JSONTestSuite 嵌入用例全部通过（逐项数字见下） |
| YAML 1.2 | yaml-test-suite **348 个逐字嵌入用例全部通过**（边界见下） |
| 测试与检查 | `moon test` **4747 个测试全部通过**；`moon check --deny-warn` 0 警告 |
| 真实使用 | 外部项目 latticelog 用它做离线 K8s YAML 审计；据其作者实测，Argo CD 官方清单 59/59 文档、ingress-nginx 与 cert-manager 清单均与 PyYAML 对拍 0 差异 |
| 性能 | native release 渲染 100 KB 文档约 1.63 ms（2026-12-28 中位值，方法见「性能」） |

输入 Markdown，输出 HTML（`moonmark render --gfm` 实测）：

```markdown
# Hello *world*

- [x] done
- [ ] todo
```

```html
<h1>Hello <em>world</em></h1>
<ul>
<li><input type="checkbox" checked="" disabled="" /> done</li>
<li><input type="checkbox" disabled="" /> todo</li>
</ul>
```

> **能力边界，先说清**
>
> - YAML 的交付目标是完整 1.2 兼容，但当前是 348 个嵌入用例全过，
>   不声称 yaml-test-suite 全量通过；未嵌入用例在下文按名记账。
> - npm 包停在 0.35.0，落后于 MoonBit 包 / CLI / GitHub Action 的
>   0.37.0，各处数字以对应版本为准。
> - 笔记图谱、增量渲染、流式集合内的 YAML 键位置，以及
>   348 例 / 4747 测试的数字，是 main 分支未发布内容，
>   不在已发布的 0.37.0 里（0.37.0 为 343 例 / 4730 测试）。
> - VS Code 扩展尚未上架 Marketplace，先用 `.vsix` 本地安装。
> - HTML → Markdown 与配置格式互转保留含义、不保证无损，
>   损失清单见下文对应小节。
> - 速度不是最快：[对照页](https://yuxuan-fan.github.io/moonmark/compare.html)
>   同条件实测里慢于 pulldown-cmark 与 commonmark.js，数字如实列在那里。

## GitHub Action：CI 里查 Markdown

已上架 [GitHub Marketplace](https://github.com/marketplace/actions/moonmark-markdown-check)。
查 lint、相对链接断链、标题跳级，完整 workflow 直接复制：

```yaml
name: markdown check
on: [push, pull_request]
jobs:
  markdown:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: yuxuan-fan/moonmark@v0.37.0
        with:
          paths: docs README.md   # 空格分隔的文件或目录，默认 "."
          fail-on: any            # any | lint | links | headings | never，默认 any
```

失败时长这样（job 退出码 1，问题标注在对应文件行上）：

```text
::warning file=docs/bad.md::line 3 [heading-jump] Heading jumps from H1 to H3 (skips H2)
::error file=docs/bad.md::broken link nope.md
moonmark: checked 1 file(s), lint=1 links=1 headings=1
```

MCP server（render_chat/lint/toc/html_to_markdown/config_convert）见
`mcp/README.md`。

## 安装

```sh
moon add yuxuan-fan/moonmark
```

在 `moon.pkg` 里导入主包 `yuxuan-fan/moonmark/src`，即可用
`@moonmark.render(...)` 等 API。

也可以只导入需要的子包（0.36.0 起随注册表版本发布；
拆分细节见 CHANGELOG 的
0.36.0 一节）：

| 子包 | 内容 |
| --- | --- |
| `yuxuan-fan/moonmark/src/core` | Markdown 解析/渲染、GFM、AST、linter、目录、diff、HTML→Markdown 等 |
| `yuxuan-fan/moonmark/src/config` | JSON / TOML / YAML 解析与互转、JSON Schema 校验 |
| `yuxuan-fan/moonmark/src/regex` | ECMA-262 正则引擎 |
| `yuxuan-fan/moonmark/src/site` | 文档站生成与校验（建在 core + config 之上） |

主包 `src` 重新导出全部子包的公开类型与函数，旧代码
无需改动。示例见 `examples/subpackages/`。

JavaScript / TypeScript 项目也可以从 npm 安装（ESM + CJS，零依赖，
附类型声明）。注意版本节奏不同：npm 当前是 **0.35.0**，
MoonBit 包、CLI 与 GitHub Action 是 **0.37.0**；对照页的
合规与性能数字按 0.36.x 实测，npm 包以 0.35.0 为准：

```sh
npm install moonmark
```

```js
import { render } from "moonmark";
render("# Hello *world*");
```

命令行工具：

```sh
moon install yuxuan-fan/moonmark/cmd/moonmark
moonmark render --gfm "# Hello *world*"
```

也可以从源码构建原生二进制（单文件，不依赖 MoonBit 运行时；
Linux x86-64 实测 strip 后约 2.2 MB）：

```sh
git clone https://github.com/yuxuan-fan/moonmark
cd moonmark
sh scripts/build_native.sh   # 产物 dist/moonmark（Windows 为 .exe）
./dist/moonmark render --gfm "# Hello *world*"
```

预编译二进制：Linux / macOS / Windows 三平台单文件包在
[GitHub Releases](https://github.com/yuxuan-fan/moonmark/releases)
下载（附 SHA256SUMS.txt 校验和与许可文件）；CI 也在每次推送到
main 时构建同样的二进制并上传为 Actions artifact（保留 30 天）。

## 合规对照

数字都是实测的，测试都在仓库里，可以自己跑（`moon test`）。

| 项目 | 对照结果 |
| --- | --- |
| CommonMark 0.31.2 | **655 / 655（100%）** |
| GFM（cmark-gfm 公开测试集的 GFM 专属示例） | **59 / 59（100%）**，按上游归一化比对（见下） |
| TOML v1.0（toml-test 1.0.0） | 有效 **208 / 208**、无效 **489 / 489**；序列化往返 208/208 |
| TOML v1.1（toml-test 1.1.0） | 有效 **218 / 218**、无效 **487 / 487**；序列化往返 218/218 |
| JSON（JSONTestSuite `test_parsing`） | 必须解析 **95 / 95**、必须拒绝 **171 / 171** |
| YAML 1.2（yaml-test-suite） | 348 个逐字嵌入用例全部通过，覆盖率持续向全量套件扩展 |
| `moon test` | **4747 个测试全部通过** |
| `moon check --deny-warn` | 0 错误，0 警告 |

比对方式与记账，如实说明：

- **GFM**：与 cmark-gfm 自己的测试工具一致，比对前做窄归一化——
  属性顺序排序、自闭合斜杠忽略、布尔属性 `disabled` 与 `disabled=""`
  等同（上游 `test/normalize.py` 忽略的正是这些无意义差异）。
  标签名、属性名与值、文本与空白仍逐字比对，真实差异照样会失败，
  测试里有专门用例钉住这一点。
- **TOML**：另有 20 / 15 例因无效 UTF-8 无法嵌入为字符串，
  已按名记录在数据文件头；嵌入的用例全部通过。
- **JSON**：318 个去重用例全有交代——287 个逐字嵌入、
  2 个程序化覆盖（100000 层未闭合数组、500 层嵌套数组），
  其余 29 个无法嵌入为字符串（无效 UTF-8 24 个、过大 1 个、
  原文无法核实 3 个、上游已删除 1 个），已在测试里按名记录。
- **YAML**：交付目标是完整 YAML 1.2 标准兼容，以 yaml-test-suite
  全量用例为验收目标。当前 348 个逐字嵌入用例全部通过；
  BEC7（套件对 `%YAML 1.3` 的期望自相矛盾）与
  ZYU8（套件自标 `skip: true`）不嵌入；其余未嵌入用例
  逐个按名记账在各轮次测试文件里，不冒充逐字覆盖。

## 功能

### Markdown

- CommonMark 0.31.2 解析与 HTML 渲染
- GFM 扩展：表格、删除线、任务列表、自动链接、脚注、tagfilter
- 另外还有定义列表、上标、下标、数学公式
- HTML → Markdown：`html_to_markdown` 转回 Markdown，
  `parse_html` / `render_markdown` 暴露中间步骤；
  往返保留含义、不保证逐字相同（损失清单见下）
- 工具：公开 AST API、linter（7 条规则）、目录与搜索索引、
  流式/增量渲染、8 种语言代码高亮、文档差异对比、
  LaTeX/纯文本导出、文档分析、死链检测
- 站点：整页/静态站/幻灯片/安全聊天渲染、文档站生成器、博客引擎示例
- Wiki 渲染（opt-in）：`render_wiki` 给标题加 GitHub 风格 `id`
  （与目录锚点一致），并把 `[[页面]]` / `[[页面|标签]]` /
  `[[页面#章节]]` 渲染为链接；默认渲染输出不变
- 附带 wikilink 图谱工具（main 未发布）：`extract_wikilinks` /
  `note_backlinks` / `search_notes` 等，示例 `examples/notes/`
- 增量渲染：`incremental_new` / `incremental_render` 按块缓存，
  编辑后只重渲染变化的块（`incremental_stats` 报复用数）；
  脚注/链接引用/松散列表跨块交互时自动回退整篇渲染并如实报告

### 配置格式

- **TOML** 1.0/1.1：解析与序列化、JSON ↔ TOML 互转
- **JSON**：严格 RFC 8259 解析与序列化
- **YAML** 1.2：`yaml_parse` / `yaml_parse_all` / `yaml_to_json`；
  支持块/流集合、块标量、锚点别名、多文档、显式 `?` 键、复杂键、
  多行标量折叠、合并键 `<<`、`%YAML`/`%TAG`/保留指令与标签句柄解析、
  核心标签及 `!!binary`/`!!timestamp`/`!!set`/`!!omap`/`!!pairs`、
  本地与自定义标签
- YAML / TOML / JSON 任意互转（见配置转换工具）
- YAML 键源位置：`yaml_key_locations` 给出映射键的路径与行/列
  （如 `spec.containers[0].image`），含单行流式集合
  `{a: 1}` / `[{b: 2}]` 内的键；重复键逐处报告（含值前带
  tab 的写法），引号键按解码后报告，供审计/lint 工具定位
- 离线 K8s 清单审计示例：`moon run examples/k8s-yaml-audit`
  （只依赖 `src/config`，解析与审计规则分工写清）

> 真实使用：外部项目 [latticelog](https://github.com/wehhew/latticelog)
> 用 `src/config` 的 `yaml_parse_all` 解析多文档 Kubernetes YAML，
> 配合其自身的 RBAC 审计规则，做成离线审计示例
> [k8s_yaml_audit](https://github.com/wehhew/latticelog/tree/main/examples/k8s_yaml_audit)
> （纯 MoonBit、单 Wasm-GC 二进制）。据其作者实测，Argo CD v2.13.3
> 官方 install.yaml 59/59 文档、ingress-nginx 与 cert-manager 清单
> 均与 PyYAML 对拍 0 差异（[issue #4](https://github.com/yuxuan-fan/moonmark/issues/4)）。
> 完整过程见[用户故事](https://yuxuan-fan.github.io/moonmark/story.html)。

### 校验与正则

- **JSON Schema**：交付目标为完整 draft 2020-12 兼容。
  已实现 `$ref`/`$defs`/`$id` 资源语义（嵌套 `$id`、相对 URI 解析、
  锚点归属最内层资源）、`$anchor`/`$dynamicRef`、外部 `$ref` 注册表、
  `format` 断言可选、`propertyNames`、`content*`（base64/
  quoted-printable 解码、JSON/YAML/TOML 媒体类型含 `+json` 后缀与参数）、
  可配引用深度等关键字
- **正则引擎**：交付目标为完整 ECMA-262 兼容（八个标志、命名组、
  Unicode 属性与字符串属性等）。

<details>
<summary>正则引擎细节</summary>

- **正则引擎**：交付目标为完整 ECMA-262 兼容。已支持：
  - 命名组（不相交分支中可重名，ES2025，如
    `(?<a>x)|(?<a>y)`；同分支或可同时参与的重名仍报错）、
    反向引用（任意位数，`\10` 可指第 10 组）/`\k<name>`
    （重名时读实际参与的那组，均未参与时匹配空串）、
    旧式八进制转义、lookahead/lookbehind
  - Unicode 属性转义 `\p{...}`：全部通用类别、ECMA-262 全部二元属性、
    全部 175 个文字系统（`sc=`/`scx=`）
  - 全部八个 ECMA-262 标志 `d`/`g`/`i`/`m`/`s`/`u`/`v`/`y`：
    `i` 按 ECMA-262 Canonicalize 大小写不敏感匹配（`u`/`v` 下
    Unicode 简单大小写折叠，如 `k` 匹配 U+212A；无 `u`/`v` 时
    旧式大写读法），`m` 多行 `^`/`$`，`s` 让 `.` 匹配行终止符，
    `v`（unicodeSets）含字符类集合运算（嵌套类、`&&` 交集、
    `--` 差集、`\q{...}` 字符串字面量）
  - `regex_exec` / `regex_match_all`：ECMA-262 exec 语义——
    匹配文本、捕获组（含命名组）、`d` 的起止索引对、
    `g` 的 `last_index` 迭代与失败重置、`y` 粘性锚定，
    偏好顺序（分支顺序、贪婪/惰性、重复内捕获清除）与
    参考引擎差分核对一致；索引为字符（码位）单位
  - Unicode 字符串属性（仅 `v` 模式）：`\p{Basic_Emoji}`、
    `\p{Emoji_Keycap_Sequence}`、`\p{RGI_Emoji_Modifier_Sequence}`、
    `\p{RGI_Emoji_Flag_Sequence}`、`\p{RGI_Emoji_Tag_Sequence}`、
    `\p{RGI_Emoji_ZWJ_Sequence}` 与其并集 `\p{RGI_Emoji}`
    （Unicode 17.0 共 3953 条序列）；类内可参与 `&&`/`--`
    集合运算（按字符串集合成员运算），类外可作原子，
    最长序列优先并可回溯到较短成员；无 `v` 标志或
    `\P{...}` 形式使用时报错并点名

</details>

## 真实应用

### 文档站生成器

一条命令把一个 Markdown 目录变成带侧栏导航、每页目录、站内搜索、
代码高亮和站点地图的静态站，并附校验报告（lint、断链、标题跳级；
校验不过时以非零码退出，可进 CI）。moonmark 自己的文档站就是用它
生成的（源在 `docs-src/`，配置在 `docs-src/site.toml`）。

```sh
# 用自带示例试跑（6 页，含一页故意留的问题，校验报告会报出）
sh scripts/moonmark-docs.sh examples/docs-repo /tmp/my-docs

# 生成你自己的文档站：输入目录放 *.md，可选 site.toml 配置
sh scripts/moonmark-docs.sh path/to/your-docs path/to/output
```

输入约定：文件名就是 slug（`intro.md` → `intro.html`）；
front matter 的 `title` / `section` / `order` 决定标题、侧栏分组与顺序；
`site.toml` 可选，配置站点标题、sitemap 基础 URL、GFM/高亮/扩展开关
与侧栏顺序。输出 `index.html`、每页一个 HTML、`search.html` +
`search-index.json`、`sitemap.xml`、`validation-report.md` / `.json`。
生成核心是库函数 `generate_doc_site_with_validation`。

### 在线 Markdown 编辑器

[打开编辑器](https://yuxuan-fan.github.io/moonmark/)：分栏编辑与实时预览
（GFM / 代码高亮 / 扩展语法 / 数学公式默认全部开启，工具栏齿轮里可逐项
关掉），大纲可点击跳转，字数、阅读时长与 lint 提醒随输入更新，
可打开本地 `.md`，导出 HTML / LaTeX / Markdown，内容自动保存到浏览器
本地、不上传。解析全部在浏览器本地完成：优先用 MoonBit 编译的
WebAssembly（wasm-gc，`demo/moonmark.wasm`），浏览器不支持时自动
回退到 JavaScript 构建（`demo/moonmark.js`），页脚会标明当前引擎。
展示页本身也自举：内容写在 `demo/home.md`，
构建时由 moonmark 自己渲染注入。

### 配置文件转换工具

[打开工具](https://yuxuan-fan.github.io/moonmark/config.html)：粘贴或打开
YAML / TOML / JSON，自动识别输入格式，任意互转并格式化输出，
可复制/下载，并可做语法校验与 JSON Schema 校验。浏览器本地计算，
内容不上传。

类型损失如实说明：TOML 日期时间转到 JSON/YAML 变成字符串；
YAML 锚点、标签、注释不保留；`null` 没有 TOML 写法，转换报错并指出
键路径；`.inf` / `.nan` 没有 JSON 写法，报错而不是悄悄变成 `null`。

### VS Code 扩展

`vscode/` 里有一个 VS Code 扩展：Markdown 预览（GFM + 代码高亮，
跟随编辑器主题，随输入更新）、lint 诊断（空链接、标题跳级等进
Problems 面板，与命令行 `moonmark lint` 同一 linter），外加插入
目录与字数统计命令。引擎就是 npm 包的同一份 JS 构建，本地运行、
不联网。**尚未上架 Marketplace**，先用 `.vsix` 本地安装：

```sh
cd vscode
node build.mjs --vsix   # 打包 moonmark-0.37.0.vsix（零依赖，无需 vsce）
code --install-extension moonmark-0.37.0.vsix
```

细节与设置项见 [vscode/README.md](vscode/README.md)。

### WebAssembly 组件（Component Model）

moonmark 也可以打包成 WebAssembly 组件：接口用 WIT 定义
（`wit/moonmark.wit`，包 `moonmark:markdown@0.37.0`），导出
`render` / `render-gfm` / `lint` / `version` 四个函数，
`lint` 返回结构化问题列表（行号、规则、消息）。组件没有任何
import，不需要文件系统、时钟或网络，任何支持 Component Model
的宿主都能以零权限运行；只编译 `src/core` 子包，产物
151,981 字节（gzip 约 55 KB）。

```sh
sh scripts/build_component.sh   # 产物 dist/moonmark.component.wasm（需 wasm-tools）
sh scripts/test_component.sh    # wasmtime 宿主实测四个导出函数

wasmtime run --invoke 'moonmark:markdown/renderer.render@0.37.0("# Hello *world*")' \
  dist/moonmark.component.wasm
```

JavaScript 宿主可用 jco 转译后直接 `import`（带类型声明）。
构建原理（wit-bindgen 生成绑定 + `wasm-tools component new`
包装线性内存 core 模块；浏览器演示用的 wasm-gc 目标不能包装
成组件）与各宿主用法见 [component/README.md](component/README.md)。

## 命令行工具

动词子命令与标志两种写法等价。退出码：0 成功，
1 输入解析/转换/校验失败或 lint 有问题，2 用法错误。
无参数运行 `moonmark` 显示帮助。注意二进制的输入参数是字面文本、
不是文件名；渲染文件或读 stdin 请用包装脚本 `scripts/moonmark`。

```sh
moonmark render --gfm "# Hello *world*"   # Markdown → HTML
moonmark latex "# Hi"                     # Markdown → LaTeX
moonmark text "# Hi"                      # Markdown → 纯文本
moonmark lint "# Hi"                      # lint（有问题退出码 1）
moonmark convert yaml 'a = 1'             # 配置互转（自动识别输入）
moonmark check 'a: 1'                     # 配置语法校验
moonmark toml 'a = 1'                     # TOML → 规范化 JSON
moonmark help                             # 全部动词与标志

# 文件与 stdin 经包装脚本（可在任意目录运行，相对路径按当前目录解析）
sh scripts/moonmark render --gfm notes.md -o notes.html
cat notes.md | sh scripts/moonmark render --gfm -
sh scripts/moonmark docs docs-src /tmp/my-docs   # 文档站生成
```

不安装也能跑：`moon run cmd/moonmark -- render "# Hi"`
（旧入口 `moon run cmd/main -- ...` 同样可用）。
CLI 逻辑在库模块 `src/cli.mbt`，两个入口共用。

克隆仓库后复现（需要 MoonBit 工具链，`moonc` 不低于 v1.0.0-rc3；
`moon version --all` 可查）：

```sh
moon check --deny-warn   # 类型检查，0 错误 0 警告
moon test                # 全部测试（4747 个）
moon run cmd/moonmark -- render --gfm "# Hello *world*"   # 最小示例
sh demo/build.sh && cd demo && python3 -m http.server 8000   # 本地演示
```

CI（`.github/workflows/stable_check.yml`）在 Linux / macOS / Windows
三平台跑同样的 check、格式检查与测试（含 release 模式），并构建
原生 CLI 二进制；JS 入口（Action / MCP / VS Code）另有冒烟测试 job。

## 性能

实测（2026-12-28，native release，中位值；完整表格与测量方法见
[性能基准页](https://yuxuan-fan.github.io/moonmark/benchmarks.html)）：

| 操作 | 100 KB 文档 | 1 MB 文档 |
| --- | --- | --- |
| 解析（CommonMark） | 0.82 ms（125.6 MB/s） | 8.74 ms（120.0 MB/s） |
| 渲染（CommonMark） | 1.63 ms（62.7 MB/s） | 17.2 ms（60.9 MB/s） |
| 渲染（GFM，全部扩展） | 2.35 ms（43.7 MB/s） | 25.4 ms（41.3 MB/s） |
| HTML → Markdown | 3.65 ms（28.1 MB/s） | 41.4 ms（25.3 MB/s） |

浏览器引擎（node，同一份 100 KB 文档）：WebAssembly 构建
（wasm-gc）渲染约 3.03 ms，JavaScript 回退构建约 5.91 ms，
wasm 约快 1.9 倍；体积上 wasm 536,960 字节（gzip 203,179），
JS 2,188,466 字节（gzip 274,477，debug 构建）——wasm 原始
体积约为 JS 的四分之一，gzip 后也更小。Unicode 属性/
大小写折叠/emoji 序列与 HTML 实体等数据表以打包字符串
（delta/varint 编码）存储、加载时解码一次，不再以元组
数组字面量进入产物；JS release 探针实测 regex 子包
3,905 KB → 425 KB（gzip 267 KB → 57 KB），主包四领域
5,085 KB → 1,196 KB（gzip 404 KB → 172 KB），复现：
`sh scripts/measure_bundles.sh`。数字随机器而变，量级一般不变；
复现：`python3 scripts/benchmarks.py`。与其他实现
（markdown-it、marked、commonmark.js、pulldown-cmark）的合规、
安全、体积与速度对照见
[合规与安全对照页](https://yuxuan-fan.github.io/moonmark/compare.html)，
复现：`node scripts/compare.mjs`（文件头有说明）。

## HTML → Markdown 往返说明

`Markdown → HTML → Markdown` 保留含义，但不保证逐字相同。
已知损失（测试里逐项钉住，见 `src/html2md_test.mbt`）：

- 引用式链接变行内链接
- 软换行变空格
- 代码围栏信息串只留首词
- 仅由空行分隔的列表变紧凑列表（一项含两个段落时仍判为松散列表）
- 原始 HTML 块只保留文字内容
- 脚注、数学公式、`sub` / `sup`：文字保留，结构不保留
- `script` / `style` / `head` 内容丢弃；未知标签去掉、文字保留；
  畸形 HTML 按宽容规则解析

## 项目结构

```
src/          主包：重新导出全部子包 + CLI 逻辑与黑盒测试
src/core/     Markdown 解析/渲染与文档工具
src/config/   JSON / TOML / YAML、互转、JSON Schema
src/regex/    ECMA-262 正则引擎与 Unicode 数据表
src/site/     文档站生成与校验
src/internal/ 子包共享的底层助手（非稳定 API）
cmd/moonmark/ CLI 入口（cmd/main/ 为旧入口）
cmd/bench/    性能基准
demo/         浏览器演示页（wasm-gc 构建 + JS 回退）
docs-src/     文档站 Markdown 源（由 moonmark 自己生成）
docs/         GitHub Pages 发布副本（与 demo/ 同步，见 demo/build.sh）
examples/     可运行示例（博客、文档站、聊天、幻灯片、K8s YAML 审计）
scripts/      脚本（check_readme.py 等）
vscode/       VS Code 扩展（预览 + lint 诊断，.vsix 本地安装）
wit/          WebAssembly 组件的 WIT 接口定义
component/    组件绑定（wit-bindgen 生成）与说明
```

逐轮更新历史见 [CHANGELOG.md](CHANGELOG.md)。

## 反馈

解析结果不对、API 不顺手、Action 误报，都欢迎开 issue：
[报告问题](https://github.com/yuxuan-fan/moonmark/issues/new?template=bug_report.yml)
（附最小复现输入和期望输出最好）·
[提建议](https://github.com/yuxuan-fan/moonmark/issues/new?template=feature_request.yml)。
想先自己搭个文档站试试，用模板仓库一键复制：[moonmark-docs-template](https://github.com/yuxuan-fan/moonmark-docs-template)（点 Use this template，改 `docs/` 推送即部署到 GitHub Pages；源码也在 `examples/docs-template/`）。

## License

moonmark 自有代码采用 MIT 许可，见 [LICENSE](LICENSE)。

## Third-party test data / licenses（第三方测试资料与许可）

本仓库内嵌了第三方规范与测试套件的资料作为合规测试数据，以及解析器
自用的字符引用与 Unicode 数据表（标点、通用类别、派生属性与文字系统）；浏览器分发文件（`demo/moonmark.wasm`、
`docs/moonmark.wasm`、`demo/moonmark.js`、`docs/moonmark.js`）还编译进了
MoonBit 核心标准库代码。moonmark 的
MIT 许可仅覆盖自有代码，**不替代、也不重新授权**这些资料与代码；
它们仍遵循各自的原始许可，完整署名与许可文本见
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)：

- **CommonMark 规范示例**（`src/core/spec_data.mbt`，655 例）：Copyright (C)
  2014-16 John MacFarlane，Creative Commons Attribution-ShareAlike 4.0
  International（CC BY-SA 4.0，
  https://creativecommons.org/licenses/by-sa/4.0/）
- **GitHub Flavored Markdown / cmark-gfm 示例**
  （`src/core/gfm_spec_data.mbt`，59 例）：`test/spec.txt` 24 例为
  GitHub, Inc.（基于 John MacFarlane 的 CommonMark 规范），
  CC BY-SA 4.0；`test/extensions.txt` 29 例为
  Copyright (c) 2016 Yuki Izumi，CC BY-SA 4.0；
  `test/regression.txt` 6 例为 Copyright (c) 2014 John MacFarlane，
  BSD 2-Clause License
- **toml-test**（`src/config/toml_spec_data.mbt`、`src/config/toml_spec_data_11.mbt`）：
  Copyright (c) 2018 TOML authors，MIT License
- **JSONTestSuite**（`src/config/json_spec_data.mbt`）：Copyright (c) 2016
  Nicolas Seriot，MIT License
- **yaml-test-suite**（逐轮测试文件 `src/yaml_suite_*_test.mbt`，共 348 例，
  文件清单见 THIRD_PARTY_NOTICES.md）：Copyright (c) 2016-2020
  Ingy döt Net，MIT License
- **WHATWG HTML 命名字符引用**（`src/core/entities.mbt`，2,125 个分号结尾
  名称）：Copyright © WHATWG (Apple, Google, Mozilla, Microsoft)，
  HTML Standard 为 Creative Commons Attribution 4.0 International
  （CC BY 4.0，https://creativecommons.org/licenses/by/4.0/），并入
  源码的部分为 BSD 3-Clause License
- **Unicode Character Database**（Unicode 17.0）：通用类别 P 与 S
  （`src/core/punct.mbt`，334 个码点范围），以及正则 `\p{...}` 用的
  通用类别区间、派生属性与文字系统范围（`src/regex/unicode_props.mbt`，
  由 `scripts/gen_unicode_props.mjs` 生成）：Copyright © 1991-2026
  Unicode, Inc.，Unicode License v3
  （https://www.unicode.org/license.txt），见
  THIRD_PARTY_NOTICES.md 第 7 节
- **MoonBit 核心标准库**（编译进浏览器分发文件 `demo/moonmark.wasm`、
  `docs/moonmark.wasm`、`demo/moonmark.js`、`docs/moonmark.js`）：
  Copyright 2025 International Digital Economy
  Academy，Apache License 2.0
  （http://www.apache.org/licenses/LICENSE-2.0），许可全文与上游
  NOTICE 署名见 THIRD_PARTY_NOTICES.md 第 8 节
