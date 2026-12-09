# moonmark 🌙

用 MoonBit 写的 **CommonMark Markdown 解析器 + HTML 渲染器**，可作库使用，也可在浏览器里实时演示。

## 目标

Markdown 是开发者每天都在用的格式，但 MoonBit 生态里还没有一个完整、经过官方测试集验证的 CommonMark 解析器。moonmark 填补这个空缺：

- **完整**：覆盖 CommonMark 0.31.2 规范的全部块级与行内结构。
- **可验证**：官方 655 个示例全部通过（`moon test` 实测，见下）。
- **可复用**：一个干净的库 API（`render` / `render_with_stats`），其他 MoonBit 项目可以直接依赖。
- **可演示**：浏览器里实时渲染，渲染与统计都由 MoonBit（WebAssembly）计算。

## 为什么用 MoonBit

- **类型安全**：解析器是状态机密集的代码，MoonBit 的代数数据类型（`Block` / `Inline` 枚举）让 AST 和错误分支在编译期就被检查。
- **性能**：解析是纯计算，MoonBit 编译到原生/WASM 都很快，适合在浏览器里实时渲染大文档。
- **可移植**：同一份代码既能跑在命令行（`moon run cmd/main`），又能编译成 JS/WASM 在浏览器里用，demo 就是这么来的。
- **生态贡献**：MoonBit 2026 黑客松的主题是“用 MoonBit 造出真正能用的东西”——一个规范级的 Markdown 解析器是基础设施，别的 MoonBit 项目（文档工具、笔记应用、静态站生成器）都能复用。

## CommonMark 通过率

| 指标 | 数值 |
|---|---|
| 官方示例（CommonMark 0.31.2） | **655 / 655（100%）** |
| `moon test` | **13 个测试全部通过**（12 个黑盒 API 测试 + 1 个 655 示例一致性测试） |
| `moon check` | 0 错误，1 个无害警告（仅测试数据文件） |

通过率是实测的，不是宣称的：`spec_wbtest.mbt` 把官方 `spec.txt` 的 655 个示例全部跑一遍，逐个比对输出 HTML，失败的会打印出来；阈值锁死在 100%，回归会直接让测试失败。

## 快速开始

```sh
# 构建与测试
moon test        # 13 个测试，含 655 个官方示例
moon check       # 类型检查
moon fmt         # 格式化

# 命令行渲染
moon run cmd/main -- "# Hello *world*"
moon run cmd/main -- --stats "# Hi"     # 附带统计
moon run cmd/main                        # 渲染内置示例
```

## 库 API

```moonbit nocheck
// 渲染 Markdown 为 HTML
moonmark.render("# Hello\n\nA *brave* new world.")
// "<h1>Hello</h1>\n<p>A <em>brave</em> new world.</p>\n"

// 渲染 + 统计（块数、标题、链接、图片、代码块、列表项）
let (html, stats) = moonmark.render_with_stats(md)
```

`render` 是纯函数，无副作用、无 IO；输入是普通字符串，输出是 HTML 字符串。

## 在线演示（WASM）

```sh
sh demo/build.sh                 # 构建 demo/moonmark.js
cd demo && python3 -m http.server 8000
# 打开 http://localhost:8000/
```

左边输入 Markdown，右边实时渲染 HTML，附带 5 个示例文档和统计（字符、块、标题、链接、图片、代码块、列表项）。页面离线可用，只依赖本地的 `moonmark.js`；渲染与统计都由 MoonBit 计算，JS 只负责 DOM。

## 实现的功能

**块级**：ATX 标题、setext 标题、段落、围栏代码块、缩进代码块、块引用（支持懒延续与嵌套）、有序/无序列表（含嵌套、松散/紧凑）、主题分隔线、HTML 块（7 种类型）、链接引用定义。

**行内**：强调、加粗、行内代码、链接（行内/引用/快捷/折叠）、图片、自动链接（URI 与邮箱）、转义、实体（命名与数字）、硬换行（反斜杠与行尾双空格）、软换行。

**细节**（这些是做到 100% 的关键）：

- 制表符按列处理（容器标记后的部分消费制表符、列表 padding 的列计算）。
- 链接标签按原始文本匹配（大小写折叠含 Unicode，如 ß/ẞ → ss；不允许嵌套括号）。
- 链接引用定义：第一个定义获胜，标题可跨行，标题丢弃回退。
- 强调分隔符的左右邻接规则（Unicode 标点 P∪S 类别）。
- 懒延续行：可穿透嵌套容器，但不能是 setext 下划线、不能跨越空行、不能在代码块后。
- URL 百分比编码（mdurl 规则）与 HTML 标签的严格解析。

## 验收清单（MoonBit 黑客松官方 6 项标准）

| 标准 | 状态 |
|---|---|
| MoonBit 为主要语言 | ✅ 全部核心代码为 MoonBit；JS 只做 demo 的 DOM 胶水 |
| 公开仓库 + 持续提交 | ⏳ 本地 git 已有多次提交；待推送到 GitHub 公开仓库 |
| 可运行，有 README 与测试 | ✅ `moon test` / `moon run cmd/main` / demo 均可运行；本 README；13 个测试 |
| 开源协议 | ✅ MIT（`LICENSE`） |
| AI 协助可解释 | ✅ 本项目由 AI 辅助开发；实现思路与规范对照见源码注释与 `spec_wbtest.mbt` |
| 可演示 | ✅ 浏览器 demo（WASM）+ 命令行 |

## 已知局限

- **仅支持 CommonMark 0.31.2**：GitHub Flavored Markdown 的扩展（表格、删除线、任务列表、自动链接扩展）不在范围内，输入这些语法会按普通文本处理。
- **无流式解析**：整个文档一次性读入内存，超大文档（数十 MB）会占用较多内存。
- **无增量渲染**：demo 每次按键都全量重新渲染；对普通文档足够快，但不适合超大文档的实时编辑。
- **HTML 块不做净化**：输出的 HTML 原样保留输入中的 HTML 标签（与 CommonMark 规范一致）；若要展示不可信内容，调用方需要自行做 XSS 过滤。
- **仅支持 UTF-16 代码单元内的字符处理**：MoonBit 的 `Char` 是 UTF-16 代码单元，超出 BMP 的字符（如 emoji）按代理对处理，渲染结果正确，但内部按代码单元计数。

## 项目结构

```
moonmark/
├── moonmark.mbt        # 公开 API：render / render_with_stats
├── block.mbt           # 块级解析（第一阶段）
├── inline.mbt          # 行内解析（第二阶段，含强调与链接）
├── html.mbt            # HTML 渲染（第三阶段）+ Stats
├── ast.mbt             # Block / Inline 枚举
├── link.mbt            # 链接标签、目标、标题、实体解码
├── htmltag.mbt         # HTML 标签解析
├── util.mbt            # 字符/行工具
├── punct.mbt           # Unicode 标点表（P∪S 类别）
├── entities.mbt        # HTML5 实体表（2125 条）
├── spec_data.mbt       # 官方 655 个示例（生成）
├── spec_wbtest.mbt     # 一致性测试（655/655）
├── moonmark_test.mbt   # 黑盒 API 测试（12 个）
├── cmd/main/           # 命令行入口
└── demo/               # WASM 演示页（index.html + app.js + demo.mbt）
```

## License

MIT
