# moonmark 🌙

用 MoonBit 写的 **CommonMark Markdown 解析器 + HTML 渲染器**，可作库使用，也可在浏览器里实时演示。当前版本 v0.28.0。

## 核心功能

- **Markdown**：CommonMark 0.31.2 解析与 HTML 渲染；GFM 扩展（表格、删除线、任务列表、自动链接、脚注、tagfilter）；定义列表、上标、下标、数学公式扩展
- **工具**：公开 AST API、linter（7 条规则）、目录与搜索索引、流式/增量渲染、8 种语言代码高亮、文档差异对比、LaTeX/纯文本导出、文档分析、死链检测
- **站点**：整页/静态站/幻灯片/安全聊天渲染、文档站生成器（一键生成并校验）、博客引擎示例
- **TOML**：1.0/1.1 解析与序列化、JSON ↔ TOML 互转
- **JSON**：严格 RFC 8259 解析与序列化、JSON Schema 校验（draft 2020-12：`$ref`/`$defs`/`$anchor`/`$dynamicRef`、外部 `$ref` 注册表、`format` 断言可选、`propertyNames`、`content*`、可配引用深度）、小型正则引擎
- **YAML**：1.2 核心子集解析器（`yaml_parse` / `yaml_parse_all` / `yaml_to_json`），支持块/流集合、块标量、锚点别名、多文档、显式 `?` 键、核心标签、复杂键、多行标量折叠
- **CLI 与演示**：`cmd/main` 命令行（渲染、统计、lint、TOC、diff、TOML/JSON/YAML 转换）；WASM 演示页，浏览器里实时渲染

## 合规对照

| 项目 | 对照结果 |
| --- | --- |
| CommonMark 0.31.2 | **655 / 655（100%）** |
| GFM（cmark-gfm 公开测试集） | **57 / 59（97%）**，仅剩 2 例为测试集自相矛盾、已证实无解的天花板 |
| TOML v1.0（toml-test 1.0.0） | 有效 **208 / 208**、无效 **489 / 489**；序列化往返 208/208 |
| TOML v1.1（toml-test 1.1.0） | 有效 **218 / 218**、无效 **487 / 487**；序列化往返 218/218 |
| JSON（JSONTestSuite `test_parsing`，抽样） | 必须解析 **95 / 95**、必须拒绝 **171 / 171**；抽样 287 个用例 |
| YAML 1.2 核心子集（yaml-test-suite，抽样） | 52 个逐字嵌入用例全部通过（流集合、块标量、锚点别名、多文档、显式 `?` 键、核心标签、复杂键、多行标量折叠） |
| `moon test` | **4231 个测试全部通过** |
| `moon check --deny-warn` | 0 错误，0 警告 |

通过率是实测的，不是宣称的：`spec_wbtest.mbt` 把官方 `spec.txt` 的 655 个示例全部跑一遍，逐个比对输出 HTML；`gfm_spec_wbtest.mbt` 用 cmark-gfm 公开测试集的 59 个 GFM 专属示例逐例比对；`toml_test.mbt` / `toml11_test.mbt` 跑两个版本的官方清单；`json_spec_wbtest.mbt` 跑 287 个现场拉取的官方用例；`round132_test.mbt` 跑 14 个逐字嵌入的 yaml-test-suite 用例，`round136_test.mbt` 再跑 38 个逐字嵌入的用例（显式 `?` 键、核心标签、复杂键、多行标量折叠）。GFM 的 2 例未通过是测试集本身对同一输入的期望输出自相矛盾（spec.txt 与 extensions.txt 的任务列表属性顺序与自闭合斜杠不同），cmark-gfm 自身测试工具也跳过这两例，详见 [CHANGELOG.md](CHANGELOG.md)。YAML 现已支持显式 `?` 键、核心标签（`!!str`/`!!int`/`!!float`/`!!bool`/`!!null`/`!!seq`/`!!map`）、复杂键（渲染为紧凑 JSON 字符串作键）、别名作键、多行 plain/quoted 标量折叠；非核心标签与指令仍明确报错、不静默误读。

## 快速开始

```sh
moon test        # 全部测试
moon check       # 类型检查
moon fmt         # 格式化

# 命令行渲染
moon run cmd/main -- "# Hello *world*"
moon run cmd/main -- --gfm "| a |\n| --- |\n| 1 |"   # GFM 渲染
moon run cmd/main -- --toml 'a = 1'     # TOML v1.0 → 规范化 JSON
moon run cmd/main -- --json '{"a": 1}'  # JSON → 规范化 JSON（键已排序）
moon run cmd/main -- --yaml 'a: [1, 2]' # YAML → 规范化 JSON
moon run cmd/main                        # 渲染内置示例

# 在线演示：https://yuxuan-fan.github.io/moonmark/
# （GitHub Pages；需先在仓库 Settings → Pages 开启：源选 main 分支 /docs 目录）
#
# 本地演示：
sh demo/build.sh && cd demo && python3 -m http.server 8000
# 打开 http://localhost:8000/
```

## 项目结构

```
src/                                               # 主包：解析器、渲染器与工具
  moonmark.mbt / block.mbt / inline.mbt / html.mbt # CommonMark 解析与渲染
  gfm.mbt / math.mbt / deflist.mbt                 # GFM 与扩展语法
  toml.mbt / toml11.mbt / json.mbt / yaml.mbt      # TOML / JSON / YAML
  schema.mbt / pattern.mbt                         # JSON Schema / 正则引擎
  lint.mbt / analyze.mbt / diff.mbt / export.mbt   # 工具：检查、分析、差异、导出
  sitegen.mbt / site_report.mbt / stream.mbt / toc.mbt  # 文档站、流式渲染、目录
  spec data: spec_data.mbt / gfm_spec_data.mbt / toml_spec_data*.mbt / json_spec_data.mbt
cmd/main/                                          # CLI
demo/                                              # WASM 演示页
docs/                                              # GitHub Pages 发布副本（与 demo/ 同步，见 demo/build.sh）
examples/                                          # 可运行示例（博客、文档站、聊天、幻灯片）
scripts/                                           # 脚本（check_readme.py 等）
```

## 变更记录

逐轮更新历史见 [CHANGELOG.md](CHANGELOG.md)。

## License

MIT，见 [LICENSE](LICENSE)。
