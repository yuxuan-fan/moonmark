# moonmark 🌙

用 MoonBit 写的 **CommonMark Markdown 解析器 + HTML 渲染器**，可作库使用，也可在浏览器里实时演示。当前版本 v0.33.0。

## 核心功能

- **Markdown**：CommonMark 0.31.2 解析与 HTML 渲染；GFM 扩展（表格、删除线、任务列表、自动链接、脚注、tagfilter）；定义列表、上标、下标、数学公式扩展
- **HTML → Markdown**：`html_to_markdown` 把 HTML 转回 Markdown（标题、段落、强调、链接、图片、列表、引用、代码、GFM 表格、删除线、任务列表），`parse_html` / `render_markdown` 暴露中间步骤；往返保留含义、不保证逐字相同（损失清单见下）
- **工具**：公开 AST API、linter（7 条规则）、目录与搜索索引、流式/增量渲染、8 种语言代码高亮、文档差异对比、LaTeX/纯文本导出、文档分析、死链检测
- **站点**：整页/静态站/幻灯片/安全聊天渲染、文档站生成器（一键生成并校验）、博客引擎示例
- **TOML**：1.0/1.1 解析与序列化、JSON ↔ TOML 互转
- **JSON**：严格 RFC 8259 解析与序列化、JSON Schema 校验（交付目标：完整 draft 2020-12 兼容；已实现 `$ref`/`$defs`/`$id` 资源语义（嵌套 `$id`、相对 URI 解析、锚点归属最内层资源）/`$anchor`/`$dynamicRef`、外部 `$ref` 注册表、`format` 断言可选、`propertyNames`、`content*`（base64/quoted-printable 解码、JSON/YAML/TOML 媒体类型含 `+json` 后缀与参数）、可配引用深度等关键字）、正则引擎（交付目标：完整 ECMA-262 兼容；已支持命名组、反向引用（任意位数，`\10` 可指第 10 组）/`\k<name>`、旧式八进制转义、lookahead/lookbehind 等语法；Unicode 属性转义 `\p{...}`（全部通用类别、ECMA-262 全部二元属性（含 ID_Start/XID/Grapheme/Changes_When_*，含短别名）与全部 175 个文字系统（`sc=`/`scx=`，长名与四字母代码））；`regex_search_with_flags` 支持 `u`（unicode）与 `v`（unicodeSets）标志——`v` 模式字符类集合运算：嵌套类、`&&` 交集、`--` 差集（如 `[[a-z]--[aeiou]]`）、`\q{...}` 字符串字面量（集合运算同样作用于字符串）、保留标点须转义；`d`/`g`/`i`/`m`/`s`/`y` 标志与 Unicode 字符串属性（`\p{RGI_Emoji}` 等）尚未实现，使用时报错并点名）
- **YAML**：1.2 解析器（`yaml_parse` / `yaml_parse_all` / `yaml_to_json`），交付目标是完整 YAML 1.2 标准兼容，以 yaml-test-suite 全量用例为验收目标；支持块/流集合、块标量、锚点别名、多文档、显式 `?` 键、复杂键、多行标量折叠、`%YAML`/`%TAG`/保留指令、标签句柄解析（主句柄 `!`、次句柄 `!!`、命名句柄 `!e!`、逐字标签 `!<...>`）、核心标签与 `!!binary`/`!!timestamp`/`!!set`/`!!omap`/`!!pairs`、本地与自定义标签
- **CLI 与演示**：`cmd/main` 命令行（渲染、统计、lint、TOC、diff、TOML/JSON/YAML 转换）；浏览器演示页（MoonBit 编译为 JS）实时渲染，[工具集页](https://yuxuan-fan.github.io/moonmark/tools.html)含 AST 视图、差异对比、各格式解析试用与 HTML → Markdown

## 合规对照

| 项目 | 对照结果 |
| --- | --- |
| CommonMark 0.31.2 | **655 / 655（100%）** |
| GFM（cmark-gfm 公开测试集的 GFM 专属示例） | **57 / 59（97%）**，仅剩 2 例为测试集自相矛盾（见下） |
| TOML v1.0（toml-test 1.0.0） | 有效 **208 / 208**、无效 **489 / 489**；序列化往返 208/208 |
| TOML v1.1（toml-test 1.1.0） | 有效 **218 / 218**、无效 **487 / 487**；序列化往返 218/218 |
| JSON（JSONTestSuite `test_parsing`） | 必须解析 **95 / 95**、必须拒绝 **171 / 171**；318 个去重用例全有交代（287 嵌入 + 2 程序化覆盖，其余为无效 UTF-8 / 过大 / 已删除） |
| YAML 1.2（yaml-test-suite） | 343 个逐字嵌入用例全部通过，覆盖率持续向全量套件扩展（流集合、块标量、锚点别名、多文档、显式 `?` 键、核心标签、复杂键、多行标量折叠、指令、含 `:` 的锚名/别名） |
| `moon test` | **4681 个测试全部通过** |
| `moon check --deny-warn` | 0 错误，0 警告 |

通过率是实测的，不是宣称的：`spec_wbtest.mbt` 把官方 `spec.txt` 的 655 个示例全部跑一遍，逐个比对输出 HTML；`gfm_spec_wbtest.mbt` 用 cmark-gfm 公开测试集的 59 个 GFM 专属示例逐例比对；`toml_test.mbt` / `toml11_test.mbt` 跑两个版本的官方清单（另有 20 / 15 例因无效 UTF-8 无法嵌入为字符串、按名记录在数据文件头，嵌入的用例全部通过）；`json_spec_wbtest.mbt` 跑 287 个逐字嵌入的官方用例，另有 2 个用例程序化覆盖（100000 层未闭合数组、`round141_test.mbt`；500 层嵌套数组、`json_impl_wbtest.mbt`）；其余 29 个去重用例无法嵌入为字符串（无效 UTF-8 24 个、过大 1 个、原文无法核实 3 个、上游已删除 1 个），已在测试里按名记录；`round132_test.mbt` 跑 14 个逐字嵌入的 yaml-test-suite 用例，`round136_test.mbt` 再跑 38 个逐字嵌入的用例（显式 `?` 键、核心标签、复杂键、多行标量折叠），`round142_test.mbt` 再跑 12 个逐字嵌入的用例（规范示例、指令、键字符、块标量修饰符、含 `:` 的锚名/别名），`round143a_test.mbt` 至 `round143g_test.mbt` 再跑 228 个逐字嵌入的用例（全量覆盖第 2 批，逐片记账），`round146_test.mbt` 再跑 38 个（此前记录未嵌入的 `%TAG`/本地标签用例、解析器修复用例与未读文件，逐个读取后嵌入），`round147_test.mbt` 再跑 13 个（`!!binary`、`!!set`、复杂键结构断言与已满足期望的 `1.3-mod` 用例），合计 343 个；仅 BEC7（套件对 `%YAML 1.3` 的期望自相矛盾）与 ZYU8（套件自标 `skip: true`）未嵌入；`round144_test.mbt` 是本项目自写的 `%TAG` 指令与标签句柄解析测试。GFM 的 2 例未通过是测试集本身对同一输入的期望输出自相矛盾（spec.txt 与 extensions.txt 的任务列表属性顺序与自闭合斜杠不同），cmark-gfm 自身测试工具也跳过这两例，详见 [CHANGELOG.md](CHANGELOG.md)。YAML 的交付目标是完整 YAML 1.2 标准兼容，以 yaml-test-suite 全量用例为验收目标；当前 343 个逐字嵌入用例全部通过，覆盖率持续扩展中（未嵌入用例在各轮次测试文件里按名记账）。现已支持显式 `?` 键、核心标签（`!!str`/`!!int`/`!!float`/`!!bool`/`!!null`/`!!seq`/`!!map`）、YAML 类型标签（`!!binary` base64 解码（非 UTF-8 字节保留 base64 文本形式）、`!!timestamp`、`!!set`、`!!omap`、`!!pairs`）、本地与自定义标签、复杂键（渲染为紧凑 JSON 字符串作键）、别名作键、多行 plain/quoted 标量折叠、指令（`%YAML 1.1`/`1.2` 接受、其他版本报错；`%TAG` 声明标签句柄，主句柄/次句柄可重定义，命名句柄未声明或同文档重复声明报错，句柄不跨文档；保留指令按规范忽略；指令后必须跟 `---`）、含 `:` 的锚名/别名。

## 性能

实测数字（2026-12-18，本机，native release，各操作的中位值；完整表格与测量方法见 [性能基准页](docs/benchmarks.html)，在线版：https://yuxuan-fan.github.io/moonmark/benchmarks.html）：

| 操作 | 100 KB 文档（102,417 字节） | 1 MB 文档（1,048,864 字节） |
| --- | --- | --- |
| 解析（CommonMark） | 1.59 ms（64.2 MB/s） | 16.7 ms（62.8 MB/s） |
| 渲染（CommonMark） | 2.52 ms（40.7 MB/s） | 28.9 ms（36.3 MB/s） |
| 渲染（GFM，全部扩展） | 3.23 ms（31.7 MB/s） | 33.2 ms（31.6 MB/s） |
| HTML → Markdown | 3.77 ms（27.2 MB/s） | 40.3 ms（26.0 MB/s） |

JS 演示构建（node，同一份文档）渲染 100 KB 约 8.80 ms，比 native 慢约 3–4 倍。2026-12-18 第 151 轮性能优化（自动链接检查改为原地比对、脚注提取与实体解码加快速路径、实体表二分查找）后，同机同法对照：100 KB 文档 GFM 渲染 14.0 ms → 3.18 ms（约快 4.4 倍），HTML → Markdown 7.15 ms → 3.83 ms（约快 1.9 倍）；数字为多次运行的中位数，附最小 – 最大区间；不同机器上重测数字会变，量级一般不变。数字随机器而变；复现方法：`python3 scripts/benchmarks.py`。本页没有其他实现的对照数字——cmark、pulldown-cmark 等没有在这台机器上跑过。

## 安装

```sh
moon add yuxuan-fan/moonmark
```

在你的 `moon.pkg` 里导入主包 `yuxuan-fan/moonmark/src`，即可用
`@moonmark.render(...)` 等 API（见
[使用指南](https://yuxuan-fan.github.io/moonmark/guide.html) 与
[API 概览](https://yuxuan-fan.github.io/moonmark/api.html)）。
也可以克隆仓库直接跑测试与演示：

## 快速开始

```sh
moon test        # 全部测试
moon check       # 类型检查
moon fmt         # 格式化

# 命令行渲染
moon run cmd/main -- "# Hello *world*"
moon run cmd/main -- --gfm $'| a |\n| --- |\n| 1 |'   # GFM 渲染（bash 换行写法）
moon run cmd/main -- --toml 'a = 1'     # TOML v1.0 → 规范化 JSON
moon run cmd/main -- --json '{"a": 1}'  # JSON → 规范化 JSON（键已排序）
moon run cmd/main -- --yaml 'a: [1, 2]' # YAML → 规范化 JSON
moon run cmd/main -- --html-to-md "<h1>Hi</h1>"  # HTML → Markdown
moon run cmd/main                        # 渲染内置示例

# 在线演示：https://yuxuan-fan.github.io/moonmark/
# 文档：https://yuxuan-fan.github.io/moonmark/guide.html（使用指南）· https://yuxuan-fan.github.io/moonmark/api.html（API 概览）
# （GitHub Pages，源为 main 分支 /docs 目录）
#
# 本地演示：
sh demo/build.sh && cd demo && python3 -m http.server 8000
# 打开 http://localhost:8000/
```

## 命令行工具

moonmark 自带一个命令行工具，动词子命令与标志两种写法等价，退出码：0 成功，1 输入解析/转换/校验失败或 lint 有问题，2 用法错误。直接运行 `moonmark`（无参数）显示帮助；注意二进制的输入参数是字面文本、不是文件名（`moonmark render notes.md` 渲染的是这串文字本身），渲染文件或读 stdin 请用下面的包装脚本。

```sh
# 注册表安装（0.32.0 起；装到 ~/.moon/bin/moonmark）
moon install yuxuan-fan/moonmark/cmd/moonmark
# 或克隆仓库后本地安装：moon install ./cmd/moonmark

moonmark render --gfm "# Hello *world*"   # Markdown → HTML
moonmark latex "# Hi"                     # Markdown → LaTeX
moonmark text "# Hi"                      # Markdown → 纯文本
moonmark lint "# Hi"                      # lint（有问题退出码 1）
moonmark convert yaml 'a = 1'             # 配置互转（自动识别输入）
moonmark check 'a: 1'                     # 配置语法校验
moonmark toml 'a = 1'                     # TOML → 规范化 JSON
moonmark help                             # 全部动词与标志

# 文件与 stdin 经包装脚本（MoonBit 无同步文件 IO；可在任意目录运行，
# 相对路径按当前目录解析）：
sh scripts/moonmark render --gfm notes.md -o notes.html
cat notes.md | sh scripts/moonmark render --gfm -
sh scripts/moonmark convert yaml app.toml
sh scripts/moonmark docs docs-src /tmp/my-docs   # 文档站生成
```

不安装也能跑：`moon run cmd/moonmark -- render "# Hi"`（旧入口 `moon run cmd/main -- ...` 同样可用）。CLI 逻辑在库模块 `src/cli.mbt`（`cli_run` 返回退出码），两个入口共用。

## 真实应用：文档站生成器

moonmark 不只是库：仓库里带一个可直接用的文档站生成器，一条命令把一个 Markdown 目录变成带侧栏导航、每页目录、站内搜索、代码高亮和站点地图的静态站，并附带校验报告（lint、断链、标题跳级，校验不过时脚本以非零码退出，可进 CI）。moonmark 自己的文档站就是用它生成的（源在 `docs-src/`，配置在 `docs-src/site.toml`；在线版：[使用指南](https://yuxuan-fan.github.io/moonmark/guide.html) · [API 概览](https://yuxuan-fan.github.io/moonmark/api.html) · [搜索](https://yuxuan-fan.github.io/moonmark/search.html)）。

```sh
# 用自带示例文档仓库试跑（6 页，含一页故意留的问题，校验报告会报出）
sh scripts/moonmark-docs.sh examples/docs-repo /tmp/my-docs

# 生成你自己的文档站：输入目录放 *.md，可选 site.toml 配置
sh scripts/moonmark-docs.sh path/to/your-docs path/to/output
```

输入约定：文件名就是 slug（`intro.md` → `intro.html`）；front matter 的 `title` / `section` / `order` 决定标题、侧栏分组与顺序；`site.toml` 可选，配置站点标题、sitemap 基础 URL、GFM/高亮/扩展开关与侧栏顺序：

```toml
title = "我的文档"
base_url = "https://example.com/docs"
highlight = true
nav = ["intro", "guide", "api"]
```

输出：`index.html`、每页一个 HTML、`search.html` + `search-index.json`（离线可搜）、`sitemap.xml`、`validation-report.md` / `.json`。生成核心是库函数 `generate_doc_site_with_validation`，也可从自己的 MoonBit 项目直接调用。

## 真实应用：在线 Markdown 编辑器

演示页本身就是一个可直接用的在线 Markdown 编辑器（[打开编辑器](https://yuxuan-fan.github.io/moonmark/)）：分栏编辑与实时预览（GFM / 代码高亮 / 扩展语法 / 数学公式默认全部开启，工具栏齿轮里可逐项关掉看差别），文档大纲可点击跳转，字数与阅读时长、lint 检查提醒随输入实时更新，可打开本地 `.md` 文件，导出 HTML / LaTeX / Markdown，内容自动保存到浏览器本地（不上传）。解析、统计、大纲与检查全部由 MoonBit 编译的 JavaScript 在浏览器本地计算（JS 构建，不是 WASM），页面不重新实现解析逻辑；编辑器状态来自库函数 `editor_state_json`，LaTeX 导出与 CLI 的 `--latex` 用的是同一个 `to_latex`。展示页本身也自举：标题、指标、应用与工具说明、页脚写在 `demo/home.md` 里，构建时由 moonmark 自己渲染注入首页与工具集页（`scripts/build_home.py`，`demo/build.sh` 自动跑），指南 / API / 搜索页由文档站生成器生成。

## 真实应用：配置文件转换工具

第三个可直接用的应用：[配置转换工具](https://yuxuan-fan.github.io/moonmark/config.html)——粘贴或打开 YAML / TOML / JSON 配置文件，自动识别输入格式，任意互转并格式化输出（键已排序），可复制/下载结果，并可顺带做语法校验与 JSON Schema 校验。全部由 MoonBit 编译的 JavaScript 在浏览器本地计算，内容不上传。

命令行同款（文件版经 `scripts/moonmark` 包装读文件）：

```sh
moon run cmd/main -- --convert=yaml 'a = 1'        # 自动识别输入，输出 YAML
moon run cmd/main -- --convert=toml:yaml 'a = 1'   # 显式指定输入格式
moon run cmd/main -- --config-check 'a: 1'         # 语法校验（自动识别）
sh scripts/moonmark --convert=yaml app.toml        # 转换文件
sh scripts/moonmark --config-check app.yaml        # 校验文件
```

库函数是 `config_convert` / `config_validate` / `detect_config_format`（`src/config.mbt`），YAML 输出由新写的 `yaml_serialize` 生成（块风格、键排序、会变类型的字符串自动加引号，往返解析值不变），JSON 输出由 `json_serialize_pretty` 美化。类型损失如实说明：TOML 日期时间转到 JSON/YAML 变成字符串；YAML 锚点、标签、注释不保留；`null` 没有 TOML 写法，转换报错并指出键路径；`.inf` / `.nan` 没有 JSON 写法，报错而不是悄悄变成 `null`。

## HTML → Markdown 往返说明

`Markdown → HTML → Markdown` 保留含义，但不保证逐字相同。已知的损失（测试里逐项钉住，见 `src/html2md_test.mbt` 的 roundtrip known losses 一节）：

- 引用式链接变行内链接（`[a][ref]` + 定义 → `[a](url)`）
- 软换行变空格（段落内换行在 HTML 里只是空白）
- 代码围栏信息串只留首词（` ```rust ignore` → ` ```rust`；`language-*` 类只带首词）
- 仅由空行分隔的列表变紧凑列表（HTML 不保留空行信息；一项含两个段落时仍判为松散列表）
- 原始 HTML 块只保留文字内容（标签去掉）
- 脚注、数学公式、`sub` / `sup` 没有 Markdown 写法：文字保留，结构不保留
- `script` / `style` / `head` 内容直接丢弃；未知标签去掉、文字保留；畸形 HTML 按宽容规则解析（见 `src/html2md.mbt` 模块注释）

## 项目结构

```
src/                                               # 主包：解析器、渲染器与工具
  moonmark.mbt / block.mbt / inline.mbt / html.mbt # CommonMark 解析与渲染
  gfm.mbt / math.mbt / deflist.mbt                 # GFM 与扩展语法
  toml.mbt / toml_encode.mbt / json.mbt / yaml.mbt # TOML / JSON / YAML
  html2md.mbt / format.mbt / base64.mbt            # HTML→Markdown、format 校验、base64
  schema.mbt / pattern.mbt                         # JSON Schema / 正则引擎
  lint.mbt / analyze.mbt / diff.mbt / export.mbt   # 工具：检查、分析、差异、导出
  sitegen.mbt / site_report.mbt / stream.mbt / toc.mbt  # 文档站、流式渲染、目录
  spec data: spec_data.mbt / gfm_spec_data.mbt / toml_spec_data*.mbt / json_spec_data.mbt
cmd/main/                                          # CLI
cmd/bench/                                         # 性能基准
demo/                                              # 浏览器演示页（JS 构建）
docs-src/                                          # 文档站 Markdown 源（指南 + API 概览，由 moonmark 自己生成）
docs/                                              # GitHub Pages 发布副本（与 demo/ 同步，见 demo/build.sh；含生成的 guide.html / api.html）
examples/                                          # 可运行示例（博客、文档站、聊天、幻灯片）
scripts/                                           # 脚本（check_readme.py 等）
```

## 变更记录

逐轮更新历史见 [CHANGELOG.md](CHANGELOG.md)。

## License

moonmark 自有代码采用 MIT 许可，见 [LICENSE](LICENSE)。

## Third-party test data / licenses（第三方测试资料与许可）

本仓库内嵌了第三方规范与测试套件的资料作为合规测试数据，以及解析器
自用的字符引用与标点数据表；浏览器分发文件（`demo/moonmark.js`、
`docs/moonmark.js`）还编译进了 MoonBit 核心标准库代码。moonmark 的
MIT 许可仅覆盖自有代码，**不替代、也不重新授权**这些资料与代码；
它们仍遵循各自的原始许可，完整署名与许可文本见
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)：

- **CommonMark 规范示例**（`src/spec_data.mbt`，655 例）：Copyright (C)
  2014-16 John MacFarlane，Creative Commons Attribution-ShareAlike 4.0
  International（CC BY-SA 4.0，
  https://creativecommons.org/licenses/by-sa/4.0/）
- **GitHub Flavored Markdown / cmark-gfm 示例**
  （`src/gfm_spec_data.mbt`，59 例）：`test/spec.txt` 24 例为
  GitHub, Inc.（基于 John MacFarlane 的 CommonMark 规范），
  CC BY-SA 4.0；`test/extensions.txt` 29 例为
  Copyright (c) 2016 Yuki Izumi，CC BY-SA 4.0；
  `test/regression.txt` 6 例为 Copyright (c) 2014 John MacFarlane，
  BSD 2-Clause License
- **toml-test**（`src/toml_spec_data.mbt`、`src/toml_spec_data_11.mbt`）：
  Copyright (c) 2018 TOML authors，MIT License
- **JSONTestSuite**（`src/json_spec_data.mbt`）：Copyright (c) 2016
  Nicolas Seriot，MIT License
- **yaml-test-suite**（`src/round132_test.mbt`、`src/round136_test.mbt`、
  `src/round142_test.mbt`、`src/round143a_test.mbt`–`src/round143g_test.mbt`、
  `src/round146_test.mbt`、`src/round147_test.mbt`，共 343 例）：Copyright (c) 2016-2020 Ingy döt Net，MIT License
- **WHATWG HTML 命名字符引用**（`src/entities.mbt`，2,125 个分号结尾
  名称）：Copyright © WHATWG (Apple, Google, Mozilla, Microsoft)，
  HTML Standard 为 Creative Commons Attribution 4.0 International
  （CC BY 4.0，https://creativecommons.org/licenses/by/4.0/），并入
  源码的部分为 BSD 3-Clause License
- **Unicode Character Database 通用类别 P 与 S**（`src/punct.mbt`，
  334 个码点范围）：Copyright © 1991-2026 Unicode, Inc.，
  Unicode License v3（https://www.unicode.org/license.txt）
- **MoonBit 核心标准库**（编译进浏览器分发文件 `demo/moonmark.js`、
  `docs/moonmark.js`）：Copyright 2025 International Digital Economy
  Academy，Apache License 2.0
  （http://www.apache.org/licenses/LICENSE-2.0），许可全文与上游
  NOTICE 署名见 THIRD_PARTY_NOTICES.md 第 8 节
