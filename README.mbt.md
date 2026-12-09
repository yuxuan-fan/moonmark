# moonmark 🌙

用 MoonBit 写的 **CommonMark Markdown 解析器 + HTML 渲染器**，可作库使用，也可在浏览器里实时演示。v0.3.0 新增 Markdown 检查工具 linter（7 条规则）、目录（TOC）生成与标题搜索索引；v0.2.0 新增 GFM 扩展（表格、删除线、任务列表、自动链接扩展、脚注）、整页/静态站/幻灯片/安全聊天渲染、公开 AST API、丰富的 CLI 与 4 个可运行示例。

## 目标

Markdown 是开发者每天都在用的格式，但 MoonBit 生态里还没有一个完整、经过官方测试集验证的 CommonMark 解析器。moonmark 填补这个空缺：

- **完整**：覆盖 CommonMark 0.31.2 规范的全部块级与行内结构。
- **可验证**：官方 655 个示例全部通过（`moon test` 实测，见下）；GFM 扩展逐项有对照测试。
- **可复用**：一个干净的库 API（`render` / `render_gfm` / `render_page` / `render_site` / `render_slides` / `render_chat`），其他 MoonBit 项目可以直接依赖。
- **可演示**：浏览器里实时渲染，渲染与统计都由 MoonBit（WebAssembly）计算；另有博客、文档站、聊天、幻灯片四个可运行示例。

## 为什么用 MoonBit

- **类型安全**：解析器是状态机密集的代码，MoonBit 的代数数据类型（`Block` / `Inline` 枚举）让 AST 和错误分支在编译期就被检查。
- **性能**：解析是纯计算，MoonBit 编译到原生/WASM 都很快，适合在浏览器里实时渲染大文档（实测见下）。
- **可移植**：同一份代码既能跑在命令行（`moon run cmd/main`），又能编译成 JS/WASM 在浏览器里用，demo 就是这么来的。
- **生态贡献**：MoonBit 2026 黑客松的主题是“用 MoonBit 造出真正能用的东西”——一个规范级的 Markdown 解析器是基础设施，别的 MoonBit 项目（文档工具、笔记应用、静态站生成器）都能复用。

## CommonMark 通过率

| 指标 | 数值 |
|---|---|
| 官方示例（CommonMark 0.31.2） | **655 / 655（100%）** |
| `moon test` | **60 个测试全部通过**（12 个黑盒 API 测试 + 1 个 655 示例一致性测试 + 6 个 GFM 测试 + 9 个健壮性测试 + 6 个工具测试 + 3 个基准测试 + 7 个 GFM 边界测试 + 9 个 linter 测试 + 7 个 TOC/搜索索引测试） |
| `moon check --deny-warn` | 0 错误，0 警告 |

通过率是实测的，不是宣称的：`spec_wbtest.mbt` 把官方 `spec.txt` 的 655 个示例全部跑一遍，逐个比对输出 HTML，失败的会打印出来；阈值锁死在 100%，回归会直接让测试失败。GFM 开关默认关闭，CommonMark 路径不受扩展影响——`render` 的输出与 v0.1.0 完全一致。

## 性能（实测）

在开发虚拟机（1.5 核共享 CPU）上实测。`bench_test.mbt` 每次运行
`moon test` 都会打印 WASM 的数字；native release 的数字来自
`moon build --release --target native cmd/main` 构建的二进制
（`--bench` 测 100 次渲染取平均，每种场景各跑 3 次，数字稳定）：

| 场景 | 文档大小 | WASM debug（`moon test`） | WASM release（`moon test --release`） | native release |
|---|---|---|---|---|
| CommonMark 渲染 | 117,802 字节（1500 段） | 约 **45–90 ms** | 约 **30–67 ms** | 约 **8.0 ms**（约 15 MB/s） |
| GFM 渲染（含 200 行表格） | 42,414 字节 | 约 **28–45 ms** | 约 **18 ms** | 约 **5.8 ms** |
| 小文档单次渲染 | 1 段 | 约 **0.02 ms**（1000 次约 19–35 ms） | 约 **0.013 ms**（1000 次约 13–16 ms） | — |

说明：共享 CPU 上单次测量的波动较大（debug 下 CommonMark
首次运行曾测到 278 ms，属预热/调度噪声），上面是多次运行的
常见范围；release 构建稳定地快于 debug，native 又快于 WASM。
演示页右上角也会显示每次渲染的实测耗时（MoonBit 单调时钟，
WASM 内测量）。

复现：

```sh
moon test               # WASM debug 数字（bench_test.mbt 打印）
moon test --release     # WASM release 数字
moon build --release --target native cmd/main
./_build/native/release/build/cmd/main/main.exe --bench "$(cat /tmp/bench-doc.md)"
```

## 与其他 Markdown 库对比

| | moonmark | cmark / cmark-gfm | pulldown-cmark | marked | markdown-it |
|---|---|---|---|---|---|
| 语言 | MoonBit | C | Rust | JavaScript | JavaScript |
| CommonMark 规格 | 0.31.2，655/655 实测 | 0.31.2，参考实现 | 0.31.2 | CommonMark + GFM | CommonMark + 插件 |
| GFM 扩展 | ✅ 可开关（表格、删除线、任务列表、自动链接、脚注） | ✅（cmark-gfm） | 部分（表格、删除线、任务列表等） | ✅ | 插件 |
| 输出目标 | 原生 + WASM（同一份代码） | 原生 | 原生 + WASM | JS/浏览器 | JS/浏览器 |
| AST API | ✅ 公开 `Block`/`Inline`，可自定义渲染 | ✅ | ✅ 事件流 | ✅ 词法器 | ✅ 词法器 |
| 安全聊天渲染 | ✅ 内置（转义 HTML、中和 `javascript:`） | 需调用方处理 | 需调用方处理 | 需 `sanitize` | 需插件 |
| 静态站 / 幻灯片 | ✅ 内置纯函数 | 需自写 | 需自写 | 需自写 | 需自写 |
| MoonBit 生态 | ✅ 原生 MoonBit 包 | ❌ | ❌ | ❌ | ❌ |

moonmark 的定位不是“比 C/Rust 更快”，而是 **MoonBit 生态里的规范级解析器**：别的语言的库再好，MoonBit 项目也用不上；moonmark 让 MoonBit 项目第一次有了 655/655 的 Markdown 解析能力。

## 快速开始

```sh
# 构建与测试
moon test        # 60 个测试，含 655 个官方示例
moon test --release  # release 构建的测试与性能数字
moon check       # 类型检查
moon fmt         # 格式化

# 命令行渲染
moon run cmd/main -- "# Hello *world*"
moon run cmd/main -- --stats "# Hi"     # 附带统计
moon run cmd/main -- --gfm "| a |\n| --- |\n| 1 |"   # GFM 渲染
moon run cmd/main -- --page "# Hi"      # 完整 HTML 文档
moon run cmd/main -- --bench "# Hi"     # 计时 100 次渲染
moon run cmd/main -- --lint "# A\n\n### C\n"  # 检查：标题跳级等
moon run cmd/main -- --toc "# T\n\n## A\n"     # 目录（Markdown 列表）
moon run cmd/main -- --search-index "# T\n\n## A\n"  # 标题搜索索引（JSON）
moon run cmd/main                        # 渲染内置示例
```

### 文件转换（shell 包装）

MoonBit 目前没有同步文件 IO，所以文件读取由 shell 包装脚本完成（脚本里如实注明了这一点）：

```sh
sh scripts/moonmark --gfm notes.md > notes.html     # 单个文件
sh scripts/moonmark --gfm a.md b.md                 # 批量，每个文件单独渲染
sh scripts/moonmark --page --gfm a.md > a.html      # 完整 HTML 文档
sh scripts/moonmark --lint notes.md                 # 检查文件
sh scripts/moonmark --toc notes.md                  # 打印目录
cat a.md | sh scripts/moonmark --gfm -              # 从 stdin 读取
```

### 静态站生成

```sh
sh scripts/moonmark-site.sh src/ out/ --gfm
# 每个 src/*.md 生成 out/<slug>.html（标题取自 front matter 或首个 # 标题），
# 并生成 out/index.html 导航页
```

## 库 API

```moonbit nocheck
// 渲染 Markdown 为 HTML
moonmark.render("# Hello\n\nA *brave* new world.")
// "<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n"

// GFM 渲染（表格、删除线、任务列表、自动链接扩展、脚注）
moonmark.render_gfm("| a | b |\n| --- | --- |\n| 1 | 2 |\n")

// 渲染 + 统计（块数、标题、链接、图片、代码块、列表项、表格）
let (html, stats) = moonmark.render_with_stats(md)

// 自定义选项：每个扩展可单独开关
let opts = moonmark.Options::{ gfm: true, tables: true, strikethrough: false,
  task_lists: false, autolinks: false, footnotes: false }
moonmark.render_with_options(md, opts)
```

`render` 是纯函数，无副作用、无 IO；输入是普通字符串，输出是 HTML 字符串。

### AST API（自定义渲染器）

```moonbit nocheck
// 解析成 AST，不渲染
let (blocks, refs) = moonmark.parse(md)
// 遍历 blocks（Block / Inline 都是公开枚举），再渲染
let html = moonmark.render_ast(blocks, refs)
// 行内解析与渲染也可单独用
let nodes = moonmark.parse_inline_text("a *b* c")
moonmark.render_inline_html(nodes)  // "a <em>b</em> c"
```

### 整页、静态站、幻灯片、聊天

```moonbit nocheck
// 完整 HTML 文档（front matter 的 title/description 会生效；
// 没有 front matter 时用首个 # 标题作标题）
moonmark.render_page(md, "我的标题")

// 静态站：输入 (slug, 标题, Markdown)，输出 (slug, 完整 HTML)，
/// 带导航栏；纯函数，可测试
moonmark.render_site([ moonmark.SitePage::{ slug: "index", title: "首页", markdown: "# 首页\n" } ])

// 幻灯片：按顶层 --- 切分，每张幻灯片一个 HTML 字符串
moonmark.render_slides("# 第一张\n\n---\n\n# 第二张\n", moonmark.gfm_options())

// 聊天消息：GFM 开启，但原始 HTML 被转义、javascript: 链接被中和
moonmark.render_chat("你好 <script>alert(1)</script> **世界**")
```

### Front matter

文档开头的 `---` 围栏内是 YAML-lite front matter（`key: value`，值可加引号）：

```markdown
---
title: 我的文章
description: 一篇用 moonmark 渲染的文章
---

# 正文……
```

`extract_front_matter(md)` 返回 `(Map[String, String], 剩余 Markdown)`；没有合法 front matter 时原样返回。`render_page` 会优先使用 front matter 的标题。

### Markdown 检查工具（linter）

`lint(md)` 返回按行排序的 `LintIssue`（`line` / `rule` / `message`），`lint_report(md)` 渲染成可读报告：

```moonbit nocheck
moonmark.lint("# A\n\n### C\n\n[empty]()\n")
// [LintIssue::{ line: 3, rule: "heading-jump", ... },
//  LintIssue::{ line: 5, rule: "empty-link", ... }]
moonmark.lint_report("# A\n\n### C\n")
// "moonmark lint: 1 issue(s)\nline 3 [heading-jump] Heading jumps from H1 to H3 (skips H2)\n"
```

7 条规则：

| 规则 | 检查内容 |
|---|---|
| `empty-link` | 行内链接/图片目标为空：`[text]()` |
| `malformed-link` | 目标里有未加引号的空格（`[a](foo bar)`），或 `(` 未闭合 |
| `undefined-ref` | `[text][label]` / `[text][]` 的 label 没有定义 |
| `undefined-footnote` | `[^label]` 引用没有 `[^label]:` 定义（仅 footnotes 开启时） |
| `heading-jump` | ATX 标题跳级（`#` 后直接 `###`） |
| `unclosed-code-fence` | 围栏代码块没有闭合 |
| `table-columns` | 表格行的单元格数与表头不一致（仅 tables 开启时） |

围栏代码块和行内代码里的内容不检查。裸快捷引用（`[text]` 后面不跟括号/方括号）有意不报——否则 `[see note]` 这类普通方括号文字会误报。`lint_with_options` 可传 `Options`（如只用 CommonMark 时不检查脚注和表格）。

### 目录与搜索索引

标题取自真实 AST（代码块、引用里的 `#` 不会被误认为标题），锚点按 GitHub 规则生成（小写、空格变连字符、标点去掉、重名加 `-1`/`-2`）：

```moonbit nocheck
let toc = moonmark.table_of_contents("# Title\n\n## Section\n")
moonmark.render_toc_markdown(toc)
// "- [Title](#title)\n  - [Section](#section)\n"
moonmark.render_toc(toc)  // 嵌套的 HTML <ul>，每项链接到锚点
moonmark.render_search_index_json(moonmark.search_index(md))
// [{"level":1,"text":"Title","anchor":"title"}, ...]，可供前端搜索
```

CLI：`moon run cmd/main -- --toc 输入` / `--search-index 输入`；`examples/docs` 会打印其首页的目录与搜索索引。

## GFM 扩展说明

默认关闭（`render` 是纯 CommonMark）。`render_gfm` 或 `gfm_options()` 全部开启；`Options` 里的每个字段可单独开关。

| 扩展 | 语法 | 输出 | 说明 |
|---|---|---|---|
| 表格 | `\| a \| b \|` + `\| --- \| :---: \|` 分隔行 | `<table><thead>…` | 对齐：`---` 默认、` :---` 左、`---: ` 右、` :---: ` 居中；不能打断段落；行单元格不足补空、多余丢弃 |
| 删除线 | `~~文字~~` | `<del>文字</del>` | 需成对出现 |
| 任务列表 | `- [ ] 待办` / `- [x] 已完成` | `<input disabled type="checkbox">` | 紧凑与松散列表都支持；`[X]` 也可以 |
| 自动链接扩展 | `www.example.com`、`https://…`、`foo@bar.baz` | `<a href="http://…">` / `mailto:` | 末尾标点、未配对括号会被剥离；域名无点号的邮箱不链接 |
| 脚注 | 正文 `[^1]` + 定义 `[^1]: 内容` | `<sup class="footnote-ref">` + 文末 `<section class="footnotes">` | 按首次引用顺序编号；未定义的引用保持原样；定义体可含嵌套列表、围栏代码块、多段落（续行需缩进 ≥ 2 空格，空行后仍可续）；定义不支持代码块内识别（见局限） |

对照标准：表格/删除线/任务列表/自动链接的期望输出与 cmark-gfm 一致（`gfm_test.mbt` 逐项断言）；脚注的 HTML 结构与 cmark-gfm 相同，定义体外层 `<p>` 被省略以保持列表项简洁。

## 在线演示（WASM）

```sh
sh demo/build.sh                 # 构建 demo/moonmark.js
cd demo && python3 -m http.server 8000
# 打开 http://localhost:8000/
```

演示页重新设计过：现代干净的界面，深色/浅色主题可切换（跟随系统，可记忆），卡片、圆角按钮、排版与间距都按桌面与手机分别调过；顶部有一组关键指标（CommonMark 655/655、60 个测试、native release 性能、GFM 扩展数），一目了然。功能一个不少：左边输入、右边实时渲染、**GFM 开关**、15 个示例文档（表格、任务列表、脚注、删除线、博客文章、文档页、聊天消息、代码文档、长文、混合大杂烩……）、**一键导出 HTML**、复制 HTML、统计（字符、块、标题、链接、图片、代码块、列表项、表格）和**渲染耗时显示**（MoonBit 实测）。手机上是单列布局，无横向溢出（代码块与表格内部可横向滚动；标题副文案在窄屏会换行）。

页面离线可用，只依赖本地的 `moonmark.js`；渲染与统计都由 MoonBit 计算，JS 只负责 DOM。演示页自查：15 个示例全部用真实 WASM 构建跑过，表格/任务列表/脚注/删除线均正确渲染，GFM 关闭后删除线恢复字面量；页面与脚本均可正常通过 HTTP 访问（`python3 -m http.server` 实测三者均为 200；重建后的 `moonmark.js` 还在 Node 里直接 import 跑过渲染，包括嵌套脚注）；本机无无头浏览器，未做像素级截图检查。

## 示例（都能跑）

```sh
moon run examples/blog    # 博客文章：front matter + GFM → 完整 HTML 页
moon run examples/docs    # 文档站：3 页静态站，带导航
moon run examples/chat    # 聊天渲染：GFM 开启、XSS 注入被中和
moon run examples/slides  # 幻灯片：按 --- 切分，4 张幻灯片
```

## 实现的功能

**块级**：ATX 标题、setext 标题、段落、围栏代码块、缩进代码块、块引用（支持懒延续与嵌套）、有序/无序列表（含嵌套、松散/紧凑）、主题分隔线、HTML 块（7 种类型）、链接引用定义。

**行内**：强调、加粗、行内代码、链接（行内/引用/快捷/折叠）、图片、自动链接（URI 与邮箱）、转义、实体（命名与数字）、硬换行（反斜杠与行尾双空格）、软换行。

**GFM**：表格、删除线、任务列表、自动链接扩展、脚注（见上表）。

**细节**（这些是做到 100% 的关键）：

- 制表符按列处理（容器标记后的部分消费制表符、列表 padding 的列计算）。
- 链接标签按原始文本匹配（大小写折叠含 Unicode，如 ß/ẞ → ss；不允许嵌套括号）。
- 链接引用定义：第一个定义获胜，标题可跨行，标题丢弃回退。
- 强调分隔符的左右邻接规则（Unicode 标点 P∪S 类别）。
- 懒延续行：可穿透嵌套容器，但不能是 setext 下划线、不能跨越空行、不能在代码块后。
- URL 百分比编码（mdurl 规则）与 HTML 标签的严格解析。
- GFM 行内扩展在 CommonMark 行内解析之后做后处理，并先合并相邻 Text 节点——否则 `[^1]`、`path_(x)` 这类被分隔符拆散的文本无法识别（`gfm.mbt: merge_adjacent_text`）。

## 验收清单（MoonBit 黑客松官方 6 项标准）

| 标准 | 状态 |
|---|---|
| MoonBit 为主要语言 | ✅ 全部核心代码为 MoonBit；JS 只做 demo 的 DOM 胶水 |
| 公开仓库 + 持续提交 | ⏳ 本地 git 已有多次提交；待推送到 GitHub 公开仓库 |
| 可运行，有 README 与测试 | ✅ `moon test`（60 个）/ `moon run cmd/main` / demo / 4 个示例均可运行；本 README；60 个测试 |
| 开源协议 | ✅ MIT（`LICENSE`） |
| AI 协助可解释 | ✅ 本项目由 AI 辅助开发；实现思路与规范对照见源码注释与 `spec_wbtest.mbt` |
| 可演示 | ✅ 浏览器 demo（WASM）+ 命令行 + 示例 |

## 发布到 mooncakes（步骤，未执行）

> 以下只是步骤说明，**没有真的发布**。完整的检查清单见
> `PUBLISH_CHECKLIST.md`；发布需要 fan 回来后确认。

```sh
# 1. 检查包信息（moon.mod：名称 yuxuan-fan/moonmark、版本、描述、关键词、许可证）
cat moon.mod

# 2. 确认测试与检查全部通过
moon test && moon check --deny-warn && moon fmt

# 3. 登录 mooncakes（需要 MoonBit 账号，浏览器里完成一次授权）
moon login

# 4. 发布当前版本
moon publish

# 5. 发布后，其他 MoonBit 项目可以用以下方式依赖：
#    moon add yuxuan-fan/moonmark
#    然后在代码里用 @moonmark.render(...) 调用
```

注意：`moon publish` 会把包推到公开的 mooncakes 注册表，版本号在 `moon.mod` 里管理，发布后不可覆盖同一版本；发版前请先确认 README 里的数字都是实测的。连 `moon publish --dry-run` 也需要先 `moon login`（2026-12-09 实测：未登录时直接报错要求登录），所以元数据校验也得等 fan 登录后做。

## 已知局限

- **脚注定义识别有限**：脚注定义是在解析前按行提取的，代码块里的 `[^x]:` 不会被误识别为定义（这是有意的）；定义体本身已支持嵌套列表、围栏代码块和多段落。脚注体内的 `[^y]` 引用不会再展开（不递归），会保持原样。
- **删除线用 flanking 规则**：与 cmark-gfm 一致，`~~ ~~`、`~~~~`、`~~a~~b` 保持字面量；三连 `~~~` 的多余波浪线保留为字面量。
- **linter 是启发式检查**：裸快捷引用（`[text]`）有意不报；setext 标题和引用/列表内的标题不参与跳级检查；链接目标里带括号的标题等极端写法可能误报或漏报。
- **无流式解析**：整个文档一次性读入内存，超大文档（数十 MB）会占用较多内存。
- **无增量渲染**：demo 每次按键都全量重新渲染；对普通文档足够快，但不适合超大文档的实时编辑。
- **HTML 块不做净化**：`render`/`render_gfm` 的输出原样保留输入中的 HTML 标签（与 CommonMark 规范一致）；展示不可信内容请用 `render_chat`（转义原始 HTML，中和 `javascript:`/`data:`/`vbscript:` 链接）。
- **CLI 不直接读文件**：MoonBit 没有同步文件 IO，`moon run cmd/main` 只能接受命令行参数；文件输入请用 `scripts/moonmark` 包装脚本（cat 后作为参数传入），超大文件（接近系统参数长度上限）需要先切分。
- **仅支持 UTF-16 代码单元内的字符处理**：MoonBit 的 `Char` 是 UTF-16 代码单元，超出 BMP 的字符（如 emoji）按代理对处理，渲染结果正确，但内部按代码单元计数。

## 项目结构

```
moonmark/
├── moonmark.mbt        # 公开 API：render / render_gfm / render_page / render_site /
│                       #   render_slides / render_chat / AST API / front matter / bench
├── gfm.mbt             # GFM 扩展：Options、表格、删除线、任务列表、自动链接、脚注
├── lint.mbt            # Markdown 检查工具：7 条规则 + 可读报告
├── toc.mbt             # 目录（TOC）生成 + 标题搜索索引（JSON）
├── block.mbt           # 块级解析（第一阶段）
├── inline.mbt          # 行内解析（第二阶段，含强调与链接）
├── html.mbt            # HTML 渲染（第三阶段）+ Stats（含表格计数与净化渲染）
├── ast.mbt             # Block / Inline 枚举（含 Table / Strikethrough / FootnoteRef）
├── link.mbt            # 链接标签、目标、标题、实体解码
├── htmltag.mbt         # HTML 标签解析
├── util.mbt            # 字符/行工具
├── punct.mbt           # Unicode 标点表（P∪S 类别）
├── entities.mbt        # HTML5 实体表（2125 条）
├── spec_data.mbt       # 官方 655 个示例（生成）
├── spec_wbtest.mbt     # 一致性测试（655/655）
├── moonmark_test.mbt   # 黑盒 API 测试（12 个）
├── gfm_test.mbt        # GFM 对照测试（6 个）
├── gfm_edge_test.mbt   # GFM 边界测试（7 个：脚注嵌套、表格列数、删除线、任务列表、自动链接）
├── robust_test.mbt     # 健壮性测试（9 个：空输入、超长行、深嵌套、畸形 HTML…）
├── tools_test.mbt      # 工具测试（6 个：front matter、页面、站点、幻灯片、聊天、AST）
├── lint_test.mbt       # linter 测试（9 个）
├── toc_test.mbt        # TOC/搜索索引测试（7 个）
├── bench_test.mbt      # 基准测试（3 个，打印实测耗时）
├── cmd/main/           # 命令行入口（--gfm/--stats/--bench/--page/--lint/--toc/--search-index/--help/--version）
├── scripts/            # moonmark（文件转换）、moonmark-site.sh（静态站生成）
├── examples/           # blog / docs / chat / slides（4 个可运行示例）
├── CHANGELOG.md        # 版本更新记录
├── PUBLISH_CHECKLIST.md  # mooncakes 发布检查清单（只准备，不发布）
└── demo/               # WASM 演示页（index.html + app.js + demo.mbt）
```

## License

MIT
