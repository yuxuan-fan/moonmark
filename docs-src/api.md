---
title: API 概览
section: 参考
order: 1
---

# API 概览

moonmark 的主包是 `yuxuan-fan/moonmark/src`，在 MoonBit 里以 `@moonmark` 引用；它重新导出全部子包的公开类型与函数。也可以只导入子包（拆分尚未随注册表版本发布，当前 0.35.0 请仍用主包）：`src/core`（Markdown 与文档工具）、`src/config`（JSON/TOML/YAML 与 JSON Schema）、`src/regex`（正则引擎）、`src/site`（文档站生成）。下面是常用入口（以主包名为准，子包里同名）；完整清单见各子包的 `pkg.generated.mbti`。用法示例见[使用指南](guide.md)。

## 渲染

| 函数 | 说明 |
| --- | --- |
| `render(input : String) -> String` | CommonMark 0.31.2 渲染 |
| `render_gfm(input : String) -> String` | GFM 渲染（表格、删除线、任务列表、自动链接、脚注） |
| `render_with_options(input, opts) -> String` | 按 `Options` 渲染 |
| `render_with_stats(input) -> (String, Stats)` | 渲染 + 文档统计（块、标题、链接、图片、代码块、列表项、表格） |
| `render_page(md, title) -> String` | 完整 HTML 文档（含样式，认 front matter 的 `title` / `description`） |
| `render_site(pages) -> Array[(String, String)]` | 简单静态站（一页一文件 + 首页） |
| `render_slides(input, opts) -> Array[String]` | 幻灯片（按 `---` 分页） |
| `render_chat(input) -> String` | 安全聊天渲染（原始 HTML 转义，`javascript:` 链接不生效） |

## 解析与 AST

| 函数 | 说明 |
| --- | --- |
| `parse(input) -> (Array[Block], Map[String, LinkRef])` | 解析成块树 + 链接引用定义 |
| `parse_with_options(input, opts)` | 按 `Options` 解析 |
| `render_ast(blocks, refs) -> String` | 把解析好的块树渲染成 HTML |
| `parse_inline_text(text) -> Array[Inline]` | 解析一段行内文本 |
| `render_inline_html(nodes) -> String` | 把行内节点渲染成 HTML |
| `debug_ast(input, opts) -> String` | 块树 + 行内树的缩进文本 dump（演示页 AST 视图用的就是它） |

## HTML → Markdown

| 函数 | 说明 |
| --- | --- |
| `html_to_markdown(html : String) -> String` | HTML 转回 Markdown |
| `parse_html(html : String) -> Array[Block]` | HTML 解析进自家 AST |
| `render_markdown(blocks : Array[Block]) -> String` | AST 渲染成 Markdown |
| `bench_html_to_markdown_ms(html, count) -> Double` | 计时辅助 |

## 文档工具

| 函数 | 说明 |
| --- | --- |
| `lint(input) -> Array[LintIssue]` | 7 条规则的 linter（空链接、未定义引用、标题跳级、未闭合围栏等） |
| `lint_report(input) -> String` | linter 的可读报告 |
| `table_of_contents(input) -> Array[TocEntry]` | 标题目录（含锚点） |
| `render_toc(entries) -> String` | 目录渲染成 HTML |
| `render_toc_markdown(entries) -> String` | 目录渲染成 Markdown 列表 |
| `analyze_document(input) -> DocAnalysis` | 字数、阅读时长、标题结构问题 |
| `diff_documents(a, b) -> Array[DiffEntry]` | 块级差异（LCS），改动块内逐词 |
| `diff_report(a, b) -> String` | 差异的可读报告 |
| `diff_html(a, b) -> String` | 差异渲染成 HTML |
| `stream_new(opts) -> Stream` | 增量渲染：`stream_feed` / `stream_finish` |
| `to_latex(input) -> String` | 导出 LaTeX |
| `generate_doc_site(pages, config)` | 文档站生成器（导航、搜索页、搜索索引、站点地图） |
| `validate_doc_site(pages, config)` | 文档站校验（断链、标题结构、lint） |

## TOML / JSON / YAML

| 函数 | 说明 |
| --- | --- |
| `toml_parse(toml) -> Result[Map[String, TomlValue], String]` | TOML v1.0 解析 |
| `toml_parse_11(toml) -> Result[Map[String, TomlValue], String]` | TOML v1.1 解析（`\e` / `\xHH` 转义、无秒时间、多行内联表） |
| `toml_serialize(table : Map[String, TomlValue]) -> String` | TOML 规范化序列化（键已排序） |
| `json_parse(json) -> Result[JsonValue, String]` | 严格 RFC 8259 JSON 解析 |
| `json_serialize(value) -> String` | JSON 序列化（键已排序） |
| `yaml_parse(yaml) -> Result[JsonValue, String]` | YAML 1.2 解析（交付目标：完整标准兼容） |
| `yaml_parse_all(yaml) -> Result[Array[JsonValue], String]` | YAML 多文档流解析（每文档一个值） |
| `yaml_to_json(value : JsonValue) -> String` | YAML 值序列化为规范化 JSON（键已排序） |
| `json_to_toml_text(json)` / `toml_to_json_text(toml, version)` | JSON ↔ TOML 互转 |
| `config_convert(input, from, to)` | YAML / TOML / JSON 任意互转；`from` 可为 `"auto"` 自动识别，返回识别出的源格式与格式化输出 |

## 校验与正则

| 函数 | 说明 |
| --- | --- |
| `json_schema_validate_text(json, schema)` | JSON Schema 校验（交付目标：完整 draft 2020-12 兼容） |
| `regex_search(pattern, text) -> Result[Bool, String]` | ECMA-262 正则搜索（无标志形式，JSON Schema `pattern` 用的就是它） |
| `regex_search_with_flags(pattern, flags, text) -> Result[Bool, String]` | 带标志的存在性搜索；全部八个 ECMA-262 标志已实现（`d`/`g`/`i`/`m`/`s`/`u`/`v`/`y`；此处 `d`/`g` 不影响结果，`y` 锚定位置 0） |
| `regex_exec(pattern, flags, text, last_index) -> Result[RegexExec, String]` | ECMA-262 exec：最左匹配的文本、捕获组（含命名组）、`d` 索引对与下一个 `last_index`（`g` 从 `last_index` 搜索、`y` 必须恰在该处匹配、失败在 `g`/`y` 下重置为 0）；索引为字符（码位）单位 |
| `regex_match_all(pattern, flags, text) -> Result[Array[RegexMatch], String]` | ECMA-262 matchAll：全部匹配依次返回（须带 `g`，可叠加 `y`；空匹配后前进一个字符） |
| `regex_is_valid(pattern)` / `regex_is_valid_with_flags(pattern, flags)` | 模式是否合法（后者按标志判断） |

正则已支持命名组（不相交分支中可重名，ES2025，如 `(?<a>x)|(?<a>y)`；`named_groups` / `named_indices` 每名一条，报实际参与的那组，均未参与时为 `None`）、反向引用（`\k<name>` 重名时读实际参与的那组，均未参与时匹配空串）、lookahead/lookbehind 与 Unicode 属性转义 `\p{...}`（全部通用类别、ECMA-262 全部二元属性、全部 175 个文字系统 `sc=`/`scx=`）。Unicode 字符串属性仅 `v` 模式可用：`\p{Basic_Emoji}`、`\p{Emoji_Keycap_Sequence}`、`\p{RGI_Emoji_Modifier_Sequence}`、`\p{RGI_Emoji_Flag_Sequence}`、`\p{RGI_Emoji_Tag_Sequence}`、`\p{RGI_Emoji_ZWJ_Sequence}` 与并集 `\p{RGI_Emoji}`（Unicode 17.0 共 3953 条序列），类内参与 `&&`/`--` 集合运算、类外作原子，最长优先并可回溯；无 `v` 或 `\P{...}` 形式报错并点名。

## 版本与规格

| 函数 | 说明 |
| --- | --- |
| `version() -> String` | 库版本，如 `"0.35.0"` |
| `spec_version() -> String` | 目标 CommonMark 规格，如 `"0.31.2"` |

合规数字（实测，详见仓库 README）：

| 项目 | 结果 |
| --- | --- |
| CommonMark 0.31.2 | 655/655 |
| GFM（cmark-gfm） | 59/59（按上游归一化比对：属性顺序/自闭合忽略） |
| TOML v1.0 | 有效 208/208、无效 489/489 |
| TOML v1.1 | 有效 218/218、无效 487/487 |
| JSONTestSuite | 必须解析 95/95、必须拒绝 171/171（318 个去重用例全有交代） |
| yaml-test-suite | 343 个逐字嵌入用例全部通过；仅 BEC7（套件对 `%YAML 1.3` 的期望自相矛盾）与 ZYU8（套件自标 `skip: true`）未嵌入，未嵌入用例按名记账 |
