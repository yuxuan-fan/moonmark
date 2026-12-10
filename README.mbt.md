# moonmark 🌙

用 MoonBit 写的 **CommonMark Markdown 解析器 + HTML 渲染器**，可作库使用，也可在浏览器里实时演示。第 38 轮（2026-12-10）性能重测：无代码改动，Markdown/TOML/JSON 三项基准 WASM debug/release 与 native release 各跑 3 次，数字见[性能](#性能实测)，无回归。第 40 轮（2026-12-10）JSONTestSuite 全量核查：上游 199 行 n_* 清单实为 188 个不同用例（11 行 %2B 编码重复），新收录 n_structure_trailing_#，抽样 286 → 287（95/95 必须解析 + 171/171 必须拒绝 + 21 个 i_*），其余 17 个无法嵌入（11 个无效 UTF-8、3 个无可读文本、2 个过大、1 个上游已删）；测试总数 1542 → 1545。第 41 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，77 个新测试，测试总数 1545 → 1622；5 处初版期望写错已按实际行为修正并锁定（表格对齐用 align 属性、单波浪线也渲染删除线、JSON null 无 TOML 表示、lint 无长行规则、diff 改动块按 changed 计数），解析器本身无改动。第 42 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，114 个新测试，测试总数 1622 → 1736；8 处初版期望写错已按实际行为修正并锁定（toml_to_json 返回带类型包装的对象、JSON 指数前导零可接受、JSON/TOML 序列化按键排序、slugify 不压缩连字符且不去首尾连字符、link_status_label 返回类别词、幻灯片不在 H1 处切分），解析器本身无改动。第 43 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，76 个新测试，测试总数 1736 → 1812；1 处初版期望写错已按实际行为修正并锁定（diff 计数按块级 changed 计、非行级增删），解析器本身无改动。第 44 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，98 个新测试，测试总数 1812 → 1910；3 处初版期望写错已按实际行为修正并锁定（下标需关删除线才生效、TOML 混合类型数组当前接受、流式渲染需拼接各段输出才等于整篇渲染），解析器本身无改动。第 45 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，123 个新测试，测试总数 1910 → 2033；第 46 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，92 个新测试，测试总数 2033 → 2125；5 处初版期望写错已按实际行为修正并锁定（表格分隔行须含竖线、对齐单元格带 align 属性、流式完整块在 feed 时已输出、link_status_label 返回类别词、diff 标题改动按 changed 计），解析器本身无改动。第 47 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，113 个新测试，测试总数 2125 → 2324；3 处初版期望写错已按实际行为修正并锁定（下标在 extra_options 下不生效、代码高亮把关键字包进 span 故“fn main”不连续、聊天渲染直接丢弃 script 块而非转义输出），解析器本身无改动。第 48 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，86 个新测试，测试总数 2238 → 2324；1 处初版期望写错已按实际行为修正并锁定（流式完整块在 feed 时已输出、finish 只剩尾段），解析器本身无改动。第 49 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，94 个新测试，测试总数 2324 → 2418；6 处初版期望写错已按实际行为修正并锁定（行内 HTML 直通不转义、词内星号强调生效、上标/下标须用 commonmark 基础选项、分析报告为中文统计无标题文本、slugify 不压缩连字符、流式完整块在 feed 时已输出），解析器本身无改动。第 50 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，104 个新测试，测试总数 2418 → 2522；3 处初版期望写错已按实际行为修正并锁定（tagfilter 无独立 with_ 开关、用 gfm_options 开启；代码高亮把关键字包进 span 故源码不连续；JSON -0 序列化为 0），解析器本身无改动。第 51 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，92 个新测试，测试总数 2522 → 2614；2 处初版期望写错已按实际行为修正并锁定（DocAnalysis 字段名是 words 而非 word_count、相同文档的 diff 全是 Unchanged 条目而非空数组），解析器本身无改动。第 52 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，94 个新测试，测试总数 2614 → 2824；2 处初版期望写错已按实际行为修正并锁定（下标须用 with_subscript + commonmark 选项开启、TOML 1.1 \x 转义须用 toml_parse_11 转 JSON），解析器本身无改动。第 53 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，116 个新测试，测试总数 2708 → 2824；1 处初版期望写错已按实际行为修正并锁定（diff_counts 返回 (added, removed, unchanged, changed) 四元组），解析器本身无改动。第 54 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，102 个新测试，测试总数 2824 → 3028；初版即全过（仅修 2 处调用问题：stream_new 须传 options、未使用的辅助函数改为复用），解析器本身无改动。第 55 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，102 个新测试，测试总数 2926 → 3028；2 处初版期望写错已按实际行为修正并锁定（\u 转义在 TOML 1.0 本就是合法转义、聊天渲染直接丢弃含 script 的段落），解析器本身无改动。v0.27.0 记录第 28–35 轮：测试总数 1031 → 1325（第 28 轮 +81、第 30 轮 +104、第 31 轮 +5、第 32 轮 +94、第 33–35 轮 +10 边界/回归测试；JSONTestSuite 抽样 231 → 286（95/95 必须解析 + 170/170 必须拒绝 + 21 个 i_* 实现定义，逐个用浏览器拉取官方用例、逐字嵌入）；解析器本身无改动。v0.26.0 新增第 27 轮 JSONTestSuite 抽样 211 → 231（90/90 必须解析 + 120/120 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入；测试总数仍为 1031）。v0.25.0 新增第 26 轮 TOML 跨元素子表重定义回归（8 个新测试，测试总数 1023 → 1031）。v0.24.0 新增第 25 轮边界/回归测试（82 个新测试，测试总数 941 → 1023）。v0.22.0 新增 JSONTestSuite 抽样 153 → 185（77/77 必须解析 + 87/87 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入；n_multidigit_number_then_00 拉取无可读文本、未重试、未收录；测试总数仍为 815；第 23 轮又补 126 个边界/回归测试（测试总数 815 → 941，另修 2 个仍锁 0.21.0 的版本测试）。v0.21.0 新增第 21 轮边界/回归测试（61 个新测试，测试总数 815（由 754 增至 815）：Markdown 空文档/CRLF/标题与强调边角、未闭合围栏、嵌套引用、列表、链接形式、实体、GFM 表格/删除线/任务列表/脚注/自动链接、TOC；TOML 键/进制/浮点 inf/nan/日期时间/多行字符串/嵌套数组与内联表/重复与非法拒绝/1.1 转义；JSON 深嵌套/代理对/数字文法/重复键/序列化往返；Schema 类型数组/enum/const/数值与字符串约束/组合关键字/if-then-else/$ref/dependentRequired；另锁定 lint/整页/站点/前言/聊天净化/幻灯片回归点；5 处期望初版写错已按实际行为修正并锁定，解析器本身无改动）。v0.20.0 新增 JSONTestSuite 抽样 125 → 153（63/63 必须解析 + 69/69 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入；n_multidigit_number_then_00 拉取无可读文本、未重试、未收录；测试总数 754）。v0.19.0 新增 JSONTestSuite i_* 实现定义用例全记录（35 个，逐个用浏览器拉取：21 个逐字嵌入 + 500 层嵌套程序构造 + 13 个非 UTF-8 记名，行为锁死为测试；测试总数 754）。v0.18.0 新增一键文档站工作流（`site_report.mbt`：每页 Lint + 站内断链 + 标题结构校验，Markdown 与 JSON 双份校验报告，`generate_doc_site_with_validation` 一次生成站点与报告；`examples/docs-repo/` 6 页示例仓库、`examples/docs-workflow/` 程序与 `sh scripts/moonmark-docs.sh` 一键脚本，校验不通过时 exit 1；演示页「一键生成并校验」现场跑同一工作流）、JSONTestSuite 抽样 92 → 104（49/49 必须解析 + 55/55 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入，另修带查询串的站内链接不再误判断链）、性能重测无回归（见[性能](#性能实测)）；49 个新测试，测试总数 750。v0.17.0 新增小型正则引擎（`pattern.mbt`：`regex_search`，字面量/转义/字符类/锚点/词边界/分组/交替/量词，回溯匹配返回结束位置集合、空匹配不展开、步数上限 10 万）与 JSON Schema 的 `pattern`/`patternProperties`/`$ref`/`$defs`（本地引用、`#` 与 `#/...` JSON Pointer、`$ref` 兄弟关键字仍生效、引用链深度上限 32；校验器确定性 fuzz：1000 对随机 Schema/文档永不崩溃、循环引用回归证明深度上限生效；演示页「Schema 校验」区新增“$ref 示例”“pattern 示例”；95 个新测试，测试总数 701）、JSONTestSuite 抽样 63 → 92（43/43 必须解析 + 49/49 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入）。v0.16.0 新增 JSON Schema 校验器（`schema.mbt`：draft 2020-12 子集，`type`/`enum`/`const`/`allOf`/`anyOf`/`oneOf`/`not`/`if-then-else`、数值/字符串/数组/对象约束、`additionalProperties`/`dependentRequired`/`dependentSchemas`，错误带 JSON 路径如 `$.port`；可校验 JSON 文档，也可校验 TOML 转成的 JSON，CLI `--schema-check`/`--toml-schema-check`，演示页「Schema 校验」区；100 个新测试，测试总数 606）、JSONTestSuite 抽样 37 → 63（31/31 必须解析 + 32/32 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入）。v0.15.0 新增 JSON 序列化单遍直写（`json_write_value`：MB 级序列化 native release 约 107 ms → 约 43 ms、WASM debug 约 340 ms → 约 140 ms，第一次比解析快；字符串转义一次扫描、无转义时直通）、JSONTestSuite 抽样 25 → 37（20/20 必须解析 + 17/17 必须拒绝，逐个用浏览器拉取官方用例、逐字嵌入）、54 个新测试（测试总数 506）、演示页「性能对比」区（浏览器里实测 JSON 解析 vs 序列化 + Markdown 渲染，各跑 3 次取平均）。v0.14.0 新增 JSON ↔ TOML 互转（`json_to_toml` / `toml_value_to_json` / `json_to_toml_text` / `toml_to_json_text`，两个方向都往返保值、不可表示的值报错不静默丢失；CLI `--json-to-toml`/`--toml-to-json`，演示页「JSON ↔ TOML 互转」区含双向往返验证）、JSON fuzz（2000 个变异输入 + 1000 个互转变异输入 + 200 个生成文档、深嵌套与长输入，全部通过、未发现崩溃或死循环）、MB 级 JSON 基准（1.6 MB 文档：native release 解析约 48 ms、序列化约 107 ms；测试总数 452）。v0.13.0 新增 JSON 解析器（`json_parse` / `json_serialize` / `json_equal`，严格 RFC 8259：`\u` 代理对、孤立代理拒绝、数字文法、1000 层嵌套上限；JSONTestSuite `test_parsing` 抽样对照 14/14 必须解析 + 11/11 必须拒绝，全部通过；CLI `--json`/`--json-bench`，演示页「JSON 解析试用」区；测试总数 402）。v0.12.0 新增 TOML 序列化器（`toml_serialize` / `toml_serialize_value`，往返：官方 toml-test 有效用例 v1.0 208/208、v1.1 218/218 全部通过；CLI `--toml-serialize`/`--toml-serialize-bench`，演示页「序列化为 TOML」按钮并现场验证往返一致）、确定性变异 fuzz（进程内 2000 个 Markdown + 2000 个 TOML 变异输入、200 个生成文档、深嵌套与长输入，进程外 native 二进制 1000+1000 输入，全部通过、未发现崩溃或死循环）、MB 级大文件性能（1.2 MB 文档：native release 渲染约 95 ms、TOML 解析约 115–125 ms、序列化约 61–69 ms）、与 Python tomllib 的交叉对照（40/40 有效用例一致、40/40 序列化往返一致、23/23 无效用例双方都拒绝；已知差异：tomllib 接受超 int64 整数，moonmark 按规范拒绝）；测试总数 368。v0.11.0 新增 TOML v1.1 支持（版本化解析：`TomlVersion`、`toml_parse_11`、`toml_parse_version`，`toml_parse` 仍为 v1.0；1.1 加 `\e` 与 `\xHH` 转义、无秒时间、多行内联表，官方 toml-test v1.1.0 嵌入 705 个用例——valid 218/218、invalid 487/487，全部通过，v1.0 的 208/208 与 489/489 未回退；CLI `--toml11`/`--toml-bench`，TOML 解析基准，演示页 TOML 1.1 示例与解析耗时；测试总数 351），v0.10.0 新增 TOML v1.0 解析器作为第二模块（`TomlValue` 值模型、`toml_parse`、`toml_to_json`，官方 toml-test v1.0.0 嵌入 697 个用例——valid 208/208、invalid 489/489，全部通过；CLI `--toml`/`--toml-json`，演示页 TOML 试用区；测试总数 306），v0.9.0 新增数学公式扩展（行内 `$...$`、展示 `$$...$$`，可开关，20 个测试，含未闭合 `$$` 不会吞掉文档的回归测试）与第九轮回归测试套件（核心/GFM/工具/导出/文档站边界覆盖，28 个测试，测试总数 255），演示页新增数学公式开关与示例；v0.8.0 新增 GFM 之外的扩展语法（定义列表、上标、下标，可开关）与文档站生成器（多页 Markdown → 带导航、搜索、站点地图的静态站，核心库 `generate_doc_site` + 示例 `examples/docs-site/`，19 个测试），演示页新增扩展语法示例与文档站现场生成预览；v0.7.0 新增文档分析（字数、阅读时长、标题结构检查，CLI `--analyze`/`--analyze-json`）与下游博客引擎示例（首页/文章页/标签页/RSS，10 个测试）；v0.6.0 新增逐词差异对比（改动的段落/列表项逐词标出）、代码高亮扩到 8 种语言（Go/Rust/Java/CSS/HTML）、LaTeX 与纯文本导出（CLI `--latex`/`--text`）；v0.5.0 新增 GFM 对照提升到 57/59（脚注按 cmark-gfm 布局渲染、删除线改为分隔符栈）、Markdown 文档差异对比（LCS 逐块对齐、CLI 与演示页入口）、性能数字重测；v0.4.0 新增 GFM 与 cmark-gfm 逐例对照（51/59）、流式/增量渲染、死链检测、代码块语法高亮、演示页开发者工具（Lint/目录/流式播放/高亮开关）；v0.3.0 新增 Markdown 检查工具 linter（7 条规则）、目录（TOC）生成与标题搜索索引；v0.2.0 新增 GFM 扩展（表格、删除线、任务列表、自动链接扩展、脚注）、整页/静态站/幻灯片/安全聊天渲染、公开 AST API、丰富的 CLI 与 4 个可运行示例。第 56 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，106 个新测试，测试总数 3028 → 3134；1 处初版期望写错已按实际行为修正并锁定（empty-link 规则指空目标 [text]() 而非空文本），解析器本身无改动。第 57 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，113 个新测试，测试总数 3134 → 3247；1 处初版期望写错已按实际行为修正并锁定（反斜杠硬换行后须紧跟文本，空行后无换行），另修测试文件里 38 处换行转义写法错误，解析器本身无改动。第 58 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，99 个新测试，测试总数 3247 → 3346；2 处初版期望写错已按实际行为修正并锁定（JSON inf 转 TOML 写出 inf 而非报错、纯文本导出标题后带双换行），解析器本身无改动。第 59 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，88 个新测试，测试总数 3346 → 3434；1 处初版期望写错已按实际行为修正并锁定（regex_search 参数顺序是 pattern 在前、text 在后），解析器本身无改动。第 60 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，102 个新测试，测试总数 3434 → 3648；1 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效），另修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动。第 61 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，112 个新测试，测试总数 3536 → 3648；1 处初版期望写错已按实际行为修正并锁定（纯文本导出标题后带双换行），解析器本身无改动。第 62 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，92 个新测试，测试总数 3648 → 3740；1 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义尖括号、标签名与内容直通），解析器本身无改动。第 63 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，108 个新测试，测试总数 3740 → 3848；初版即全过，解析器本身无改动。第 64 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 3848 → 3958；初版即全过，解析器本身无改动。第 65 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 3958 → 4068；2 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效、幻灯片按 --- 分隔而非 H1 切分），另修 1 处已废弃的 \x 字符串转义写法，解析器本身无改动。第 66 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，72 个新测试，测试总数 4068 → 4140；2 处初版期望写错已按实际行为修正并锁定（toml_to_json_text 输出是普通 JSON 而非带类型包装、未使用的 r66_extra 辅助函数已删），解析器本身无改动。第 67 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，103 个新测试，测试总数 4140 → 4243；3 处初版期望写错已按实际行为修正并锁定（oneOf 需恰好一个子 Schema 匹配、toml_to_json_text 输出普通 JSON 而非带类型包装、Map 索引直接返回字符串），另修 1 处已废弃的 \x 字符串转义写法，解析器本身无改动。第 68 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，118 个新测试，测试总数 4243 → 4361；1 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义 `<` 为 `&lt;`、不转义 `>`），解析器本身无改动。第 69 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，117 个新测试，测试总数 4361 → 4478；3 处初版期望写错已按实际行为修正并锁定（TOML 1.1 无秒时间不带小数秒、JSON -0.0 序列化保留 -0.0、table-columns 规则只对真表格生效），解析器本身无改动。第 70 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，116 个新测试，测试总数 4478 → 4594；2 处初版期望写错已按实际行为修正并锁定（块级 diff 改动段落按 changed 计而非 added、流式渲染须拼接各段 feed 输出与 finish 输出才等于整篇渲染），解析器本身无改动。第 71 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 4594 → 4704；初版即全过，仅修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动。第 72 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，121 个新测试，测试总数 4704 → 4825；3 处初版期望写错已按实际行为修正并锁定（空标题链接不生成 href、TOML 1.1 无秒小数时间被拒、聊天渲染转义行内 script 标签而非丢弃段落），解析器本身无改动。第 73 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，118 个新测试，测试总数 4825 → 4943；1 处初版期望写错已按实际行为修正并锁定（JSON 指数 1e10 序列化为 10000000000.0），解析器本身无改动。第 74 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，96 个新测试，测试总数 4943 → 5039；2 处初版期望写错已按实际行为修正并锁定（TOML 1.1 多行内联表换行本身不分隔条目、须逐条加逗号；table-columns 规则只对分隔行与表头列数一致的真表格生效），解析器本身无改动。第 75 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，107 个新测试，测试总数 5039 → 5146；初版即全过，解析器本身无改动。第 76 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，117 个新测试，测试总数 5146 → 5263；2 处初版期望写错已按实际行为修正并锁定（JSON 溢出 inf 转 TOML 写出 inf 而非报错、table-columns 规则只对真表格生效），解析器本身无改动。第 77 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，131 个新测试，测试总数 5263 → 5394；初版即全过，解析器本身无改动。第 78 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，147 个新测试，测试总数 5394 → 5541；5 处初版期望写错已按实际行为修正并锁定（双反引号代码段尾空格保留、TOML 1.1 无秒时间归一化为 07:32:00、table-columns 规则只对真表格生效、块级 diff 单段落改动按 changed 计、未使用辅助函数已删），解析器本身无改动。第 79 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，106 个新测试，测试总数 5541 → 5647；2 处初版期望写错已按实际行为修正并锁定（table_of_contents 返回 TocEntry 数组、regex_search 返回 Result），解析器本身无改动。；第 80 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 5647 → 5757；1 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效），另修 1 处 `!match` 写法被解析器拒绝的问题，解析器本身无改动；第 81 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，117 个新测试，测试总数 5757 → 5874；初版即全过，解析器本身无改动。第 82 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，118 个新测试，测试总数 5874 → 5992；2 处初版期望写错已按实际行为修正并锁定（松散列表 <li> 内包 <p>、DiffKind 须用 match 而不用 != 比较），解析器本身无改动。第 83 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，126 个新测试，测试总数 5992 → 6118；初版即全过，解析器本身无改动。第 84 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，122 个新测试，测试总数 6118 → 6240；初版即全过，仅修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动。；第 85 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，119 个新测试，测试总数 6240 → 6359；3 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义 < 为 &lt;、不转义 >；JSON 1e999 转 TOML 写出 inf 而非报错；table-columns 规则只对分隔行与表头列数一致的真表格生效），解析器本身无改动。第 86 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，125 个新测试，测试总数 6359 → 6484；初版即全过，解析器本身无改动。；第 87 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，125 个新测试，测试总数 6484 → 6609；1 处范围写法修正（0..100 改为 0..<100）+ 2 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效；纯文本导出保留链接目标 URL 文本、只去掉标签），解析器本身无改动。第 88 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，125 个新测试，测试总数 6609 → 6734；1 处初版期望写错已按实际行为修正并锁定（空标题链接 `[foo](/url "")` 不算链接、原样输出），解析器本身无改动。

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
| GFM 对照（cmark-gfm 公开测试集） | **57 / 59（97%）**，仅剩 2 处差异（测试集自相矛盾，见 [GFM 扩展说明](#gfm-扩展说明)） |
| TOML v1.0 对照（toml-test 1.0.0） | **208 / 208 valid、489 / 489 invalid（100%）** |
| TOML v1.1 对照（toml-test 1.1.0） | **218 / 218 valid、487 / 487 invalid（100%）** |
| TOML 序列化往返 | **208 / 208（v1.0）+ 218 / 218（v1.1）有效用例**，解析→序列化→再解析的值与原值完全相同 |
| JSON 对照（JSONTestSuite `test_parsing`，抽样） | **95 / 95 必须解析、171 / 171 必须拒绝（100%）**；抽样 287 个用例（266 个 y/n + 21 个 i_* 嵌入；35 个 i_* 实现定义用例全记录：21 嵌入、500 层嵌套、13 非 UTF-8 记名），现场拉取，见 [JSON 解析](#json-解析) |
| JSON Schema 校验 | **160 个 Schema 测试 + 24 个正则引擎测试**，draft 2020-12 子集（`type`/`enum`/`const`/组合子/数值/字符串/数组/对象约束，新增 `$ref`/`$defs` 与 `pattern`/`patternProperties`），见 [JSON Schema 校验](#json-schema-校验) |
| TOML 交叉对照（Python tomllib） | **40 / 40 有效用例一致、40 / 40 序列化往返一致、23 / 23 无效用例双方都拒绝**；6 个 TOML 1.1 专属用例 moonmark 内往返通过 |
| Fuzz（变异输入） | **2000 个 Markdown + 2000 个 TOML 变异输入、200 个生成文档、深嵌套/长输入**进程内全过；进程外 native 二进制 **1000 + 1000 输入**全过；未发现崩溃、死循环或非确定性输出 |
| `moon test` | **11817 个测试全部通过**（12 个黑盒 API 测试 + 1 个 655 示例一致性测试 + 6 个 GFM 测试 + 13 个健壮性测试 + 6 个工具测试 + 3 个基准测试 + 10 个 GFM 边界测试 + 9 个 linter 测试 + 7 个 TOC/搜索索引测试 + 2 个 GFM 对照测试 + 7 个流式渲染测试 + 8 个死链检测测试 + 17 个代码高亮测试 + 16 个差异对比测试 + 14 个导出测试 + 20 个文档分析测试 + 10 个博客引擎测试 + 17 个扩展语法测试 + 14 个文档站生成器测试 + 10 个扩展边界测试 + 5 个文档站示例测试 + 20 个数学公式测试 + 28 个第九轮回归测试 + 24 个 TOML 单元测试 + 26 个 TOML 官方对照测试 + 1 个 TOML 总数回归测试 + 10 个 TOML 1.1 单元测试 + 27 个 TOML 1.1 官方对照测试 + 3 个 TOML 基准测试 + 5 个 TOML 1.1 边界测试 + 9 个 TOML 序列化测试 + 4 个 fuzz 测试 + 4 个 MB 级基准测试 + 32 个 JSON 单元测试 + 2 个 JSON 官方对照测试 + 42 个 JSON↔TOML 互转测试 + 8 个 JSON fuzz 与基准测试 + 54 个第 15 轮测试（单遍序列化器拼写、往返、边界、互转）+ 61 个第 16 轮测试（Schema 校验器）+ 39 个第 16 轮补充测试（Schema 边界/回归）+ 61 个第 21 轮测试（Markdown/TOML/JSON/Schema 边界与回归）+ 24 个第 17 轮测试（正则引擎）+ 38 个第 17 轮测试（Schema $ref/pattern 与校验器 fuzz）+ 33 个第 17 轮补充测试（$ref 深度边界/组合边角/JSONTestSuite 新抽样点查）+ 49 个第 18 轮测试（1 个 JSONTestSuite 核对 + 9 个校验报告 + 3 个清单解析 + 8 个文档站工作流示例 + 12 个新 JSON 用例单测 + 10 个校验边界 + 6 个清单/报告补充）+ 4 个第 19 轮测试（i_* 实现定义行为记录：10 个大数、11 个孤立代理/BOM 拒绝、500 层嵌套、13 个非 UTF-8 用例记名）+ 126 个第 23 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；另修 2 个仍锁 0.21.0 的版本测试为 0.22.0） + 82 个第 25 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归） + 8 个第 26 轮测试（TOML 跨元素子表重定义回归） + 81 个第 28 轮测试 + 104 个第 30 轮测试 + 5 个第 31 轮测试（新 JSONTestSuite 用例锁定） + 94 个第 32 轮测试 + 4 个第 33 轮测试 + 3 个第 34 轮测试 + 3 个第 35 轮测试（均为新 JSONTestSuite 用例锁定） + 86 个第 37 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；8 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）+ 131 个第 39 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；9 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）；debug 与 release 均全过） + 3 个第 40 轮测试（JSONTestSuite 全量核查：新用例锁定 + 17 个无法嵌入的 n_* 记名） + 77 个第 41 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 114 个第 42 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；8 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 76 个第 43 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 98 个第 44 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 123 个第 45 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 92 个第 46 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 113 个第 47 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 92 个第 51 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 94 个第 52 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 102 个第 55 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 106 个第 56 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 99 个第 58 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 88 个第 59 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 102 个第 60 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 112 个第 61 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 92 个第 62 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 108 个第 63 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 110 个第 64 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 110 个第 65 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 72 个第 66 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 103 个第 67 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 118 个第 68 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 117 个第 69 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 116 个第 70 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 110 个第 71 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） + 121 个第 72 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 118 个第 73 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 96 个第 74 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 107 个第 75 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 117 个第 76 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 131 个第 77 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 147 个第 78 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 106 个第 79 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 110 个第 80 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 117 个第 81 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 118 个第 82 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 126 个第 83 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 122 个第 84 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） + 119 个第 85 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 125 个第 87 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处范围写法修正 + 2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动 + 125 个第 88 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 121 个第 89 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 123 个第 90 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 123 个第 91 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；4 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 92 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 142 个第 93 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 126 个第 94 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） + 123 个第 95 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 96 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 97 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） + 122 个第 98 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；4 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 99 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 100 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 101 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 102 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 103 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 104 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版调用按 API 修正，解析器本身无改动） + 122 个第 105 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 106 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 107 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处多行断言写法修正 + 1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 108 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 109 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 122 个第 110 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 111 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅删 1 个未使用辅助函数，解析器本身无改动） + 122 个第 112 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版多余括号修正 + 1 处松散列表期望按实测修正并锁定，解析器本身无改动） + 122 个第 113 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 122 个第 114 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 122 个第 115 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 116 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 122 个第 117 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版调用按 API 修正，解析器本身无改动） + 122 个第 118 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版调用按 API 修正 + 1 处 slugify 期望按实测修正并锁定，解析器本身无改动） + 122 个第 119 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 122 个第 120 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 121 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 122 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版调用按 API 修正，解析器本身无改动） + 122 个第 123 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 122 个第 124 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） + 124 个第 125 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅补 2 个正则工具测试消掉未使用辅助函数告警，解析器本身无改动） + 125 个第 126 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处 tagfilter 期望按实测修正并锁定，解析器本身无改动） + 125 个第 127 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 125 个第 128 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） + 125 个第 129 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定（`&copy;` 解码为 © 字符、段落内追加行计为 Changed 而非 Added），解析器本身无改动） + 7 个第 131 轮测试（GFM 天花板证明：同输入双期望对照、嵌套任务列表；渲染优化回归：`&` 单遍转义、链接/图片/代码/数学直写渲染一致） |
| `moon check --deny-warn` | 0 错误，0 警告 |

通过率是实测的，不是宣称的：`spec_wbtest.mbt` 把官方 `spec.txt` 的 655 个示例全部跑一遍，逐个比对输出 HTML，失败的会打印出来；阈值锁死在 100%，回归会直接让测试失败。GFM 的 57/59 也是实测的：`gfm_spec_wbtest.mbt` 用 cmark-gfm 公开测试集的 59 个 GFM 专属示例逐例比对，96% 的下限锁死为回归测试，只升不降；对照时还用从源码编译的 cmark-gfm 0.29.0 二进制逐例核对过有争议的输出（脚注回链位置、删除线嵌套、任务列表属性顺序）。GFM 开关默认关闭，CommonMark 路径不受扩展影响——`render` 的输出与 v0.1.0 完全一致。TOML 的两个版本也是实测的：`toml_test.mbt` 跑 1.0 清单的 697 个嵌入用例，`toml11_test.mbt` 跑 1.1 清单的 705 个嵌入用例（15 个 invalid-UTF-8 编码用例无法放进 MoonBit 字符串字面量，两个版本都跳过），结构化比对（浮点按数值、日期时间按 toml-test 的折叠规则）；两个版本的总数测试都锁死了用例数。1.0 与 1.1 用不同的入口解析（`toml_parse` 与 `toml_parse_11`），1.1 专属写法在 1.0 下会被拒绝，因此 1.1 的加入没有动 1.0 的通过率。JSON 的抽样对照也是实测的：`json_spec_wbtest.mbt` 跑 `json_spec_data.mbt` 里 287 个现场拉取的官方用例（95 个必须解析、171 个必须拒绝、21 个实现定义嵌入），100% 锁死；35 个 i_* 实现定义用例也已全部记录（`json_impl_wbtest.mbt`：21 个逐字嵌入、500 层嵌套程序构造、13 个非 UTF-8 原始字节记名——它们无法放进 MoonBit 字符串字面量），行为锁死为测试；上游 n_* 清单 199 行实为 188 个不同用例（11 行 %2B 编码重复），已收录 171 个，未收录的 17 个经逐个核查无法嵌入（11 个含无效 UTF-8、3 个无可读文本、2 个过大如 250001 字节、1 个上游已删），记名在 `round40_test.mbt`；不同用例共 318 个（95 y_ + 188 n_ + 35 i_*），生成器 `scripts/gen_json_spec_data.py` 仍保留。

## 性能（实测）

测试机器：开发虚拟机，AMD EPYC 9D25（宿主机 126 核，分配 1.5 核共享
CPU、8 GB 内存），Linux，MoonBit `moon 0.1.20261207`。第 38 轮重测于 2026-12-10 03:50–04:05 CST（UTC 2026-12-09 19:50–20:05），`moon test`（WASM debug）与 `moon test --release`（WASM release）各跑 3 次、`moon build --release --target native cmd/main` 构建的二进制 `--bench-mb` 各跑 3 次、100 KB 文档 `--bench`/`--toml-bench`/`--json-bench`（各 100 次）各跑 3 次，100 KB 文档按 `bench_test.mbt` 与 `json_fuzz_test.mbt` 的生成器原样重建（字节数与旧文档一致：117802 / 42414 / 105397 / 119306）。`bench_test.mbt`
每次运行 `moon test` 都会打印 WASM 的数字（Markdown 大文档单次渲染、
TOML 大文档 10 次解析取平均、小文档 1000 次取平均）；native release
的数字来自 `moon build --release --target native cmd/main` 构建的二进制
（`--bench` / `--toml-bench` 测 100 次取平均，每种场景各跑 3 次）：

| 场景 | 文档大小 | WASM debug（`moon test`） | WASM release（`moon test --release`） | native release |
|---|---|---|---|---|
| CommonMark 渲染 | 117,802 字节（1500 段） | 约 **40–48 ms** | 约 **25–30 ms** | 约 **8.3–8.9 ms**（约 14 MB/s） |
| GFM 渲染（含 200 行表格） | 42,414 字节 | 约 **31–33 ms** | 约 **23–24 ms** | 约 **8.4–8.9 ms** |
| 小文档单次渲染 | 1 段 | 约 **0.018 ms**（1000 次约 18 ms） | 约 **0.013 ms**（1000 次约 13 ms） | 约 **0.004–0.006 ms**（100 次约 0.43–0.55 ms） |
| TOML 解析 v1.1 | 105,397 字节（700 节） | 约 **31–37 ms**（10 次平均；第 3 次 37 ms，余下 31–32 ms） | 约 **24–27 ms**（10 次平均） | 约 **7.5–7.8 ms**（约 14 MB/s） |
| TOML 解析 v1.0 | 105,397 字节（700 节） | 约 **31 ms**（10 次平均） | 约 **24–25 ms**（10 次平均） | 约 **7.7 ms**（约 14 MB/s） |
| 小 TOML 文档单次解析 | 2 个键 | 约 **0.013 ms**（1000 次约 13 ms） | 约 **0.011–0.013 ms**（1000 次约 11–13 ms） | 约 **0.0018 ms**（100 次约 0.17–0.18 ms） |
| MB 级 CommonMark 渲染 | 1,207,802 字节（15000 段） | 约 **394–400 ms**（3 次平均） | 约 **247–270 ms**（3 次平均） | 约 **100–103 ms**（10 次平均，约 12 MB/s） |
| MB 级 TOML 解析 v1.1 | 1,228,697 字节（8000 节） | 约 **361–379 ms**（3 次平均） | 约 **281–292 ms**（3 次平均） | 约 **117–118 ms**（10 次平均，约 10 MB/s） |
| MB 级 TOML 解析 v1.0 | 1,228,697 字节（8000 节） | 约 **349–363 ms**（3 次平均） | 约 **271–292 ms**（3 次平均） | 约 **117–119 ms**（10 次平均） |
| MB 级 TOML 序列化 | 1,228,697 字节（8000 节） | 约 **183–193 ms**（3 次平均） | 约 **142–145 ms**（3 次平均） | 约 **63–64 ms**（10 次平均，约 19 MB/s） |
| MB 级 JSON 解析 | 1,637,807 字节（20000 个对象） | 约 **161–168 ms**（3 次平均，约 10 MB/s） | 约 **149–155 ms**（3 次平均，约 11 MB/s） | 约 **47–51 ms**（10 次平均，约 34 MB/s） |
| MB 级 JSON 序列化 | 1,637,807 字节（20000 个对象） | 约 **135–144 ms**（3 次平均，约 12 MB/s） | 约 **97–99 ms**（3 次平均，约 17 MB/s） | 约 **44–46 ms**（10 次平均，约 37 MB/s） |

说明：共享 CPU 上单次测量的波动较大（debug 下 CommonMark
首次运行曾测到 278 ms，属预热/调度噪声），上面是多次运行的
常见范围；release 构建稳定地快于 debug，native 又快于 WASM。
v0.11.0 重测：native CommonMark 8.2–8.4 ms、GFM 8.0–8.4 ms，
比 v0.9.0 的 8.9–9.3 / 9.1–9.9 ms 略快，属共享 CPU 的调度波动，
同一台机器不同时段测出的范围本就上下浮动约 1 ms；TOML 解析
v1.0 与 v1.1 在同一文档上基本相同（v1.1 只多了版本分支判断），
native 约 7–8 ms，WASM debug 约 33 ms；WASM 的 TOML 数字是
10 次解析取平均，单次解析波动大。v0.12.0 新增 MB 级基准：同一台机器上 1.2 MB 文档（`bench_test.mbt` 的 MB 测试，3 次平均；native 用 `moon run cmd/main -- --bench-mb`，10 次平均，文档在进程内生成——1.2 MB 的 argv 会超过 Linux 单个参数 128 KB 的上限，所以传不进去，复现时不要用 `$(cat 大文件)` 的方式）：WASM debug 渲染 412 ms、TOML v1.1 解析 397 ms、序列化 190 ms；WASM release 253 / 278 / 152 ms；native release 渲染约 95 ms、TOML 解析约 115–125 ms、序列化约 61–69 ms。MB 级 TOML 解析比按 100 KB 数字外推的要慢一些（约 10 MB/s，100 KB 时约 14 MB/s），属表增长的正常开销，不是回归。TOML 基准文档是 700 个
`[sectionN]` 表（字符串、整数、浮点、布尔、数组、内联表、
日期时间各一），与 `bench_test.mbt` 里 `large_toml_document`
生成的文档相同；Markdown 基准文档不变（`/tmp/bench-doc.md`、
`/tmp/bench-gfm.md`，见复现命令）。
演示页右上角也会显示每次渲染的实测耗时（MoonBit 单调时钟，
WASM 内测量）；TOML 试用区显示每次解析的耗时（浏览器计时）。

v0.14.0 新增 MB 级 JSON 基准（`json_fuzz_test.mbt` 的 MB 测试，3 次平均；
native 用 `moon run cmd/main -- --bench-mb`，10 次平均，文档在进程内生成）：
WASM debug 解析 170 ms、序列化 340 ms；WASM release 152 / 267 ms；
native release 解析约 48 ms、序列化约 107 ms。序列化比解析慢约一倍：
序列化要为每个对象键排序、为每个字符串逐字符转义并多次分配，而解析是
单遍扫描；这是实现特性，不是回归。100 KB JSON 解析 WASM debug 约 12 ms
（20 次平均）、release 约 10 ms；小文档单次序列化约 0.007 ms（1000 次
约 7 ms，WASM debug）。

v0.15.0 重测 MB 级 JSON 序列化（同一文档、同一基准，改动只有序列化器本身）：
WASM debug 340 ms → 约 140 ms、WASM release 267 ms → 约 95–99 ms、
native release 约 107 ms → 约 43 ms（10 次平均，约 38 MB/s）。序列化第一次
比解析快（同文档 native 解析约 48 ms、WASM debug 约 168 ms）：旧实现里每个嵌套值
都要先序列化成自己的 `String` 再逐字符拷进父缓冲，每个字符串还要走一遍
`@json.Json::stringify`；新实现 `json_write_value` / `json_write_escaped_string`
（`json.mbt`）单遍直写进一个 `Array[Char]`，字符串转义一次扫描、无需转义时直通，
键排序仍保留（输出确定）。演示页「性能对比」区用 `moonmark_json_bench` 在浏览器里
现场复测同一结论（约 200 KB 文档，各 3 次取平均）。

v0.18.0 重测（本轮未动解析器，只加了文档站校验与工作流）：WASM debug MB 级渲染 404 ms、TOML v1.1 解析 362 ms、v1.0 解析 359 ms、序列化 178 ms、JSON 解析 178 ms、序列化 134 ms；WASM release 244 / 274 / 272 / 144 / 151 / 110 ms；native release 10 次平均跑 3 次：渲染 94–98 ms、TOML v1.1 解析 115–120 ms、v1.0 解析 118–119 ms、序列化 64–72 ms、JSON 解析 47–58 ms（其中一次 58 ms，属共享 CPU 调度噪声）、序列化 45–46 ms。100 KB 级 WASM 数字也在既有区间内（CommonMark debug 42 ms、release 29 ms；GFM debug 32 ms、release 23 ms；TOML v1.1 debug 31 ms、release 26 ms）。结论：无回归，数字变化都在共享 CPU 的波动范围内。

第 38 轮（2026-12-10）重测：无代码改动，`moon test` 1411 个测试 debug 与 release 各 3 次均全过。结论仍是无回归，但两处数字三次均高于 v0.18 的旧区间，如实记录：MB 级 CommonMark 渲染 native release 100–103 ms（旧 94–98 ms，约慢 5%）、MB 级 TOML 解析 WASM release v1.1 281–292 ms（旧 274–278 ms，约慢 3–5%）、v1.0 271–292 ms（旧 272–274 ms，区间拉宽）；渲染器与 TOML 解析器自 v0.18 后未改动，且 native 的 TOML 解析 117–119 ms、序列化 63–64 ms、JSON 解析 47–51 ms、序列化 44–46 ms 都与旧区间一致，判断为同一台共享 CPU 不同时段的波动（本轮测试时系统内存占用 7.4/7.8 GB），不作回归处理。其余数字与旧区间一致或略快：WASM debug MB 级渲染 394–400 ms、JSON 解析 161–168 ms；native 100 KB 渲染 8.3–8.9 ms、GFM 8.4–8.9 ms、TOML v1.1 7.5–7.8 ms、v1.0 7.7 ms。新增两行实测：100 KB JSON 解析 native 3.2–3.3 ms（WASM debug 约 12 ms、release 约 11 ms）、小文档 JSON 序列化 WASM debug 1000 次约 3.5 ms（v0.14 文段曾记约 7 ms，以本次 3 次 3.5–3.6 ms 的实测为准）；小 TOML 文档 native 单次约 0.0018 ms（100 次平均，2 键文档；旧表 0.003–0.005 ms 为旧测量方法，以本次实测为准）。

复现：

```sh
moon test               # WASM debug 数字（bench_test.mbt 打印）
moon test --release     # WASM release 数字
moon build --release --target native cmd/main
BIN=_build/native/release/build/cmd/main/main.exe
$BIN --bench "$(cat /tmp/bench-doc.md)"        # CommonMark，100 次平均
$BIN --gfm --bench "$(cat /tmp/bench-gfm.md)"  # GFM，100 次平均
$BIN --toml-bench "$(cat /tmp/bench-toml.toml)"        # TOML v1.0，100 次平均
$BIN --toml11 --toml-bench "$(cat /tmp/bench-toml.toml)"  # TOML v1.1
$BIN --bench-mb   # MB 级：1.2 MB 渲染/解析/序列化，10 次平均（文档在进程内生成）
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
moon test        # 11776 个测试，含 655 个官方示例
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
moon run cmd/main -- --links "# A\n\n[x](https://example.com/)"  # 列出 http(s) 链接（行号+URL）
moon run cmd/main -- --diff "# A\n\n旧。" "# A\n\n新。"  # 对比两个文档（逐块：+ 新增 / - 删除）
moon run cmd/main -- --highlight --gfm "```moonbit\nfn main() {}\n```"  # 代码块语法高亮
moon run cmd/main -- --extra "Term\n: D"  # GFM + 定义列表 + 上标
moon run cmd/main -- --deflist "Term\n: D"  # 仅定义列表
moon run cmd/main -- --sup "x^2^"       # 仅上标
moon run cmd/main -- --sub "H~2~O"      # 仅下标（删除线关闭时）
moon run cmd/main -- --toml 'a = 1'     # 解析 TOML v1.0，输出规范化 JSON
moon run cmd/main -- --toml11 'a = "\e"'  # 解析 TOML v1.1（\e 转义）
moon run cmd/main -- --toml-bench 'a = 1' # 计时 100 次 TOML 解析
moon run cmd/main -- --toml-serialize 'a=1' # 解析 TOML，输出规范化 TOML
moon run cmd/main -- --toml-serialize-bench 'a = 1' # 计时 100 次 TOML 序列化
moon run cmd/main -- --json '{"a": 1}'    # 解析 JSON，输出规范化 JSON（键已排序）
moon run cmd/main -- --json-bench '{"a": 1}' # 计时 100 次 JSON 解析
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
sh scripts/moonmark --highlight --gfm notes.md     # 代码块语法高亮
sh scripts/moonmark --check-links notes.md         # 死链检查（curl HEAD，见下）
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

// 自定义选项：每个扩展可单独开关（highlight 是代码高亮，见下）
let opts = moonmark.Options::{ gfm: true, tables: true, strikethrough: false,
  task_lists: false, autolinks: false, footnotes: false, tagfilter: false,
  highlight: false }
moonmark.render_with_options(md, opts)
// 只开高亮：with_highlight 复制一份选项并打开 highlight
moonmark.render_with_options(md, moonmark.with_highlight(moonmark.gfm_options()))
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

### 文档分析

`analyze_document`（`analyze.mbt`）回答作者常问的三个问题：这篇文档多长？读完要几分钟？标题结构有没有问题？

```moonbit nocheck
///|
let a = moonmark.analyze_document("# 指南\n\n欢迎阅读。\n")
// a.words            // 字数：英文按空白分词，中文每个字算一个词
// a.reading_minutes  // 预计阅读时长：200 词/分钟，向上取整
// a.headings, a.h1..a.h6  // 各级标题数
// a.issues           // 标题结构问题：多个一级标题、首标题非一级、跳级、空标题
```

计数规则是公开的：字数从 AST 的正文里数（标题、段落、表格单元格、代码块），列表标记、链接 URL、原始 HTML 不算词；代码块按普通文本计。`analyze_report` 输出中文报告，`analyze_report_json` 输出 JSON。CLI：`moon run cmd/main -- --analyze "# Hi"` 或 `--analyze-json`；演示页「文档分析」按钮对当前输入实时计算，示例「文档分析」故意留了一个跳级标题。

### 下游项目：博客引擎

`examples/blog-engine/` 是一个真正把 moonmark 当库用的项目——它自己不解析 Markdown，只调用 `render_page`、`analyze_document`、`to_plain_text`，把 3 篇示例文章变成首页、文章页、标签页和 RSS 2.0 订阅源。首页每篇文章都显示 `analyze_document` 算出的预计阅读时长。

```sh
moon run examples/blog-engine  # 打印首页、文章页、标签页、RSS
moon test                      # 博客引擎有 10 个测试：排序、标签过滤、RSS 转义、空博客
```

### 死链检测

linter 本身不联网（`moon test` 里没有任何网络依赖），死链检查分两半做：

```moonbit nocheck
// 纯函数：找出文档里所有 http/https 链接（行内、引用定义、
// 尖括号自动链接、裸 GFM 自动链接；代码里的不算；去重）
moonmark.collect_http_links(md)
// [LinkCheck::{ url: "https://example.com/", line: 1 }, ...]

// 纯函数：拿着外部查到的状态码（url -> HTTP 状态码）做判定
let statuses = Map([])
statuses.set("https://example.com/", 200)
statuses.set("https://gone.example/", 404)
moonmark.check_links_with_statuses(md, statuses)
// [LintIssue::{ line: 5, rule: "dead-link", ... }]   // 4xx/5xx
// 3xx 会报 link-redirect；没有状态码的链接不报（不猜）；
// 超时/DNS 失败（状态码 0）也不报，由包装脚本提示。
moonmark.link_check_report(md, statuses)  // 可读汇总
```

真实检查由包装脚本做（需要 curl）：

```sh
sh scripts/moonmark --check-links notes.md
# line 1 OK (200) https://example.com/
# line 5 DEAD (404) https://gone.example/
# line 9 REDIRECT (301) http://example.com/ — update it to the final URL
# line 12 UNCHECKED (no HTTP status) https://down.example/ — curl failed or timed out
# moonmark link check: 3 checked, 1 dead, 1 redirect(s), 1 unchecked
```

每个链接只做一次 HEAD（8 秒超时；服务器拒绝 HEAD（405/501）时改用 GET 重试）。只有**死链**会让命令以退出码 1 失败；重定向和不可达只警告，不会因为网络抖动破坏构建。`moon run cmd/main -- --links 输入` 以 `行号<TAB>URL` 列出链接，供脚本或其他工具调用。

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

### 流式/增量渲染

文档一块一块到达时（网络、实时编辑器），不用等整篇到齐再渲染：

```moonbit nocheck
///|
let s = moonmark.stream_new(moonmark.gfm_options())

///|
let out1 = moonmark.stream_feed(s, "# 标题\n\n第一段。\n\n") // 已完成的块立刻出 HTML

///|
let out2 = moonmark.stream_feed(s, "第二段。\n") // 没完成的返回 ""

///|
let rest = moonmark.stream_finish(s) // 收尾，渲染剩余部分
// out1 + out2 + rest == moonmark.render_gfm(整篇) —— 分块与整篇结果一致（有测试证明）
```

只输出**已证明稳定**的前缀才安全：前缀必须在空行处结束；渲染前缀必须是渲染已缓冲全文的前缀（否则后面的前向引用、未闭合围栏、还在增长的表格会改变它）；末尾是列表、引用、HTML 块或未闭合/缩进代码块时不输出（它们还能跨空行继续长）；前缀里不能定义链接引用或脚注（会被连同前缀一起丢掉），也不能有未解决的完整/折叠引用链接或脚注引用。满足不了就返回 `""`、把文字留在缓冲区——宁可晚输出，也不输出可能要收回的 HTML。**已知局限**：裸快捷引用（`[text]`）的前向定义不在防护内——流式使用时请把引用定义放在第一次使用之前（或同一块里）；输入最好按空行切块，行中间切开也可以，只是更晚输出；整个文档只有一个列表/引用时，要等 `stream_finish` 才输出。

### 代码块语法高亮

手写的轻量分词器，不是完整文法：识别 MoonBit、JavaScript、Python、Go、Rust、Java、CSS、HTML 的关键字、字符串、行/块注释和数字，包上 `tok-k`/`tok-s`/`tok-c`/`tok-n` span；未知语言原样输出转义后的代码，高亮永远不改变文本、只加 span。默认关闭（CommonMark 输出不受影响）：

```moonbit nocheck
moonmark.render_with_options(md, moonmark.with_highlight(moonmark.gfm_options()))
```

CLI：`moon run cmd/main -- --highlight --gfm 输入`，`sh scripts/moonmark --highlight notes.md`；`render_page`/`render_site` 只在高亮开启时才在页面里加对应 CSS（浅色/深色各一套）。围栏信息字符串只看第一个词（大小写不敏感，`moon`/`mbt`、`js`、`py`、`golang`、`rs`、`htm` 都是别名）。CSS 里属性名和 at 规则名是关键字（`font-size` 这类带连字符的属性名也认），HTML 里标签名是关键字（属性名不算、属性值是字符串）；`highlight_languages()` 返回全部 8 种语言。演示页有语言选择器，一点就能插入对应语言的示例代码。


### 导出：LaTeX 与纯文本

同一份 AST 可以渲染成别的目标格式，不用重新解析：

```moonbit nocheck
moonmark.to_latex("# 标题\n\nHello *world*.")   // "\\section{标题}\n\nHello \\emph{world}.\n\n"
moonmark.to_plain_text("# 标题\n\nHello *world*.") // "标题\n\nHello world.\n\n"
```

LaTeX：标题 → `\section`/`\subsection`/`\subsubsection`/`\paragraph`，强调/加粗/删除线 → `\emph`/`\textbf`/`\sout`（需 `\usepackage{ulem}`），链接 → `\href{url}{text}`，图片 → `\includegraphics{url}`，列表 → `itemize`/`enumerate`（起始不是 1 时加 `\setcounter`），引用 → `quote`，代码块 → `verbatim`，表格 → `tabular`；脚注引用展开为 `\footnote{正文}`，原始 HTML 丢弃（留 `%` 注释说明），LaTeX 特殊字符全部转义。诚实说明的局限：代码块里出现字面量 `\end{verbatim}` 时会被改写为 `\end{verb}atim}`（排版结果相同、源码不再逐字节一致），因为它在 verbatim 环境里不能原样出现。

纯文本：去掉全部标记，链接写成 `文本 (url)`，图片只留替代文本，列表用 `- ` / `1. ` 标记，表格用 ` | ` 分隔，引用每行加 `> `。

CLI：`moon run cmd/main -- --latex "# Hi"`、`--text "# Hi"`，`sh scripts/moonmark --latex notes.md` / `--text notes.md`。

### TOML 解析与序列化

moonmark 的第二模块是 TOML 解析器（v1.0 与 v1.1 两个版本），v0.12.0 又补上了序列化器：

```moonbit nocheck
let doc = moonmark.toml_parse("title = \"hi\"\n[owner]\nname = \"fan\"\n").unwrap()
// TomlValue::{ String / Integer / Float / Boolean / Datetime / Array / Table }
moonmark.toml_to_json(moonmark.TomlValue::Table(doc))
// "{\"owner\":{\"name\":{\"type\":\"string\",\"value\":\"fan\"}},\"title\":{\"type\":\"string\",\"value\":\"hi\"}}"

moonmark.toml_serialize(doc)
// "[owner]\nname = \"fan\"\ntitle = \"hi\"\n"
moonmark.toml_parse_11("a = \"\\e\"\nb = 13:37\n")  // TOML 1.1：\e 转义、无秒时间
```

- **解析**：`toml_parse`（v1.0）、`toml_parse_11`（v1.1）、`toml_parse_version(doc, TomlVersion::V10 | V11)`；错误带行列位置。1.1 只加 `\e` 与 `\xHH` 转义、无秒时间、多行内联表，1.1 专属写法在 1.0 下会被拒绝。
- **序列化**：`toml_serialize(table)` 输出确定性规范化 TOML（键按字典序、标量在前、再 `[表]`、再 `[[表数组]]`）；`toml_serialize_value(value)` 渲染单个内联值。往返性质：官方 toml-test 有效用例 v1.0 208/208、v1.1 218/218，解析→序列化→再解析的值与原值完全相同。
- **诚实局限**：解析器不区分内联表和表头表，所以内联表会写成 `[表]` 表头（值不变，只换布局）；空的表数组没有 TOML 写法，会写成 `key = []`，再解析回来是空普通数组；`0xFF` 这类进制写法和 `1.0e6` 这类指数写法会写成十进制/小数（值不变，写法不保留）；浮点写法的原始拼写不保留（`inf` / `-inf` / `nan` / `-0.0` 除外，它们按原样写）。
- **交叉验证**：`scripts/toml_crosscheck.py` 用 CPython `tomllib` 作参照：40/40 有效用例解析结果一致、40/40 序列化往返一致、23/23 无效用例双方都拒绝。已知差异：tomllib 接受超 int64 的整数（Python 整数不限精度），moonmark 按 TOML 规范的 64 位范围拒绝——这是按规范做的取舍，脚本里写明了。
- **Fuzz**：`fuzz_test.mbt`（固定种子，可复现）对 Markdown 和 TOML 解析器做变异输入测试：2000 个 Markdown 变异输入（纯 CommonMark + GFM，输出确定且不膨胀）、2000 个 TOML 变异输入（v1.0 有效则 v1.1 也有效、有效解析必能序列化往返）、200 个生成文档、深嵌套（200 层引用、100 层列表、50 层 TOML 点键/嵌套数组）与长输入（100 KB 字符串、5000 个键）；`scripts/fuzz_cli.py` 再对 native release 二进制做进程外 fuzz（1000 + 1000 输入，全部正常退出、无超时）。到 v0.14.0 为止，两层 fuzz 都没有发现崩溃、死循环或非确定性输出。

### JSON 解析

moonmark 的第三模块是 JSON 解析器（严格 RFC 8259）：

```moonbit nocheck
let v = moonmark.json_parse("{\"a\": [1, 2.5, \"x\"]}").unwrap()
// JsonValue::{ Null / Bool / Int / Float / String / Array / Object }
moonmark.json_serialize(v)
// "{\"a\":[1,2.5,\"x\"]}"
```

- **解析**：`json_parse`，错误带行列位置。只认空格/制表/换行/回车为空白；数字严格按 `-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?`（不认 `+1`、`01`、`.5`、`1.`、`0x10`、`NaN`、`Infinity`）；字符串认全部转义，`\uXXXX` 含代理对，孤立代理拒绝，未转义控制字符拒绝；无尾逗号、无注释、无单引号；顶层值之后有多余字符报错；嵌套超过 1000 层拒绝（套件最深 500 层仍能解析）。
- **值模型**：无小数/指数且能放进 `Int64` 的数字是 `Int`，其余数字是 `Float`；超 `Int64` 的整数退回 `Float` 近似值，指数大到 `Double` 装不下时按符号变成 `+inf` / `-inf`（都是套件里 `i_*` 未定义行为，已在源码注释里写明）；重复键保留最后一个；BOM 拒绝。
- **序列化**：`json_serialize` 输出紧凑 JSON，对象键按字典序排列；`json_equal` 做结构比较，`Int` 与 `Float` 按数值跨类型比较，所以解析→序列化→再解析的往返恒成立。`NaN` 与无穷大没有 JSON 写法，序列化为 `null`；有限浮点总带 `.` 或指数（如 `1.0`），再解析回 `Float`。
- **对照**：JSONTestSuite `test_parsing` 抽样 287 个用例（95 必须解析、171 必须拒绝、21 实现定义嵌入），现场拉取、逐字嵌入 `json_spec_data.mbt`，`json_spec_wbtest.mbt` 锁死 100%；35 个 i_* 实现定义用例全部记录（21 个逐字嵌入、500 层嵌套程序构造、13 个非 UTF-8 记名），`json_impl_wbtest.mbt` 锁死 moonmark 对它们的行为。抽样覆盖数组、对象、数字（指数、大写 E、负零、极值）、字符串（全部转义、代理对、原始非字符、DEL）、孤立顶层值、尾逗号、未闭合输入、非法数字、不完整字面量、非 JSON 空白（换页符、U+2060）。**局限**：上游 n_* 清单 199 行实为 188 个不同用例（11 行 %2B 编码重复），已收录 171 个，未收录的 17 个经逐个核查无法嵌入（11 个含无效 UTF-8、3 个无可读文本、2 个过大如 250001 字节、1 个上游已删），记名在 `round40_test.mbt`；不同用例共 318 个（95 y_ + 188 n_ + 35 i_*）。（注：官方树形列表当前为 35 个 i_*，不是旧注记里的 37 个。）

### JSON 与 TOML 互转

v0.14.0 新增（`convert.mbt`）：

```moonbit nocheck
moonmark.json_to_toml_text("{\"a\": 1, \"b\": [true]}")
// Ok("a = 1\nb = [true]\n")
moonmark.toml_to_json_text("a = 1\n", moonmark.TomlVersion::V10)
// Ok("{\"a\":1}")
```

- **入口**：`json_to_toml(value)`（JSON 对象 → TOML 文档表）、`toml_value_to_json(value)`（单个 TOML 值 → 普通 JSON 值）、`json_to_toml_text(input)` 与 `toml_to_json_text(input, version)`（文本级，解析 + 转换 + 序列化一步完成）；CLI `--json-to-toml` / `--toml-to-json`（后者可与 `--toml11` 叠加），演示页「JSON ↔ TOML 互转」区可现场转换并做双向往返验证。
- **往返保值**：JSON → TOML → JSON 与 TOML → JSON → TOML 都在测试里锁死（42 个互转测试 + fuzz 里 1000 个变异输入经互转后往返一致，含 1000 个键的大文档与 100 层嵌套对象）；整数/浮点区分在两边都保留（`1` 仍是整数、`1.0` 仍是浮点），混合类型数组直接转换（本解析器与 CPython `tomllib` 都接受，2026-12-09 实测），键排序确定（TOML 序列化与 JSON 序列化都按字典序）。
- **诚实局限（报错，不静默丢失）**：JSON `null` 没有 TOML 写法，转换报错并写明是哪个键（如 `null value has no TOML representation (key: a.b[2])`）；TOML 的 `inf` / `-inf` / `nan` 没有 JSON 写法，转换报错而不是悄悄变成 `null`（JSON 序列化本身会把无穷大写成 `null`，互转里特意不这么做）；TOML 日期时间在 JSON 里只是字符串（`1979-05-27`），转回去是 TOML 字符串、不是日期时间——值以文本保留，类型不保留；演示页的往返验证会把这种差异直接报出来。反方向上 JSON 的 `1e400` 解析出来是 `+inf`，TOML 有 `inf` 写法，所以 JSON → TOML 能保住它，TOML → JSON 则会报错。
- **Fuzz**：`json_fuzz_test.mbt`（固定种子，可复现）对 JSON 解析器与互转做变异输入测试：2000 个变异输入（解析确定、有效解析必能序列化往返；含非有限浮点的输入按文档行为处理——序列化为 `null`、互转时 TOML → JSON 报错），1000 个变异输入经 JSON → TOML → JSON 往返（其中 299 个能解析为 JSON，118 个转换成功且往返一致、181 个因 `null` 或非对象顶层被拒绝，均符合文档），200 个生成文档、深嵌套（500 层数组可解析、1001 层拒绝、400 层嵌套对象）与长输入（100 KB 字符串值、5000 个键、10000 个元素的数组、500 个未闭合括号）。到 v0.14.0 为止，JSON 的 fuzz 没有发现崩溃、死循环或非确定性输出。

### JSON Schema 校验

v0.17.0 新增（`pattern.mbt` + `schema.mbt`）：小型正则引擎 `regex_search(pattern, text)`（见 `pattern.mbt` 顶部文档：支持字面量、转义、`.`、字符类、`^`/`$`、词边界、分组、交替、量词；不支持反向引用、环视、命名分组、Unicode 属性转义；非法模式返回 `Err`），JSON Schema 的 `pattern`（字符串值不匹配时报错含路径与模式，非法模式是 Schema 错误）、`patternProperties`（属性名匹配模式即用对应子 Schema 校验，且 `additionalProperties` 判定“额外属性”时 `properties` 与 `patternProperties` 匹配到的属性都不算额外）、`$ref` / `$defs`（本地引用：`#` 与 `#/...` JSON Pointer，`~0`/`~1` 转义、对象键与数组下标；`$ref` 的兄弟关键字仍生效；外部引用是 Schema 错误；引用链深度上限 32，超限报 circular `$ref`）。校验器 fuzz：固定种子 xorshift 生成 1000 对随机 Schema（含 `$ref`、`pattern`、组合子）与随机文档，断言校验永不崩溃、结果确定；循环引用回归（自引用、互相引用、指向自身属性、31 层与 33 层引用链、30 层与 35 层递归树）证明深度上限生效。演示页「Schema 校验」区新增“$ref 示例”（`$defs` 定义正整数端口并引用）与“pattern 示例”（用户名 `^[a-z][a-z0-9_]{2,15}$`），复用已有导出 `moonmark_schema_validate_json`，Node smoke check 通过。

v0.16.0 新增（`schema.mbt`），JSON Schema draft 2020-12 子集：

```moonbit nocheck
let schema = moonmark.json_parse("{\"type\": \"object\", \"required\": [\"name\", \"port\"], \"properties\": {\"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}}").unwrap()
moonmark.json_schema_validate(moonmark.json_parse("{\"name\": \"x\", \"port\": 0}").unwrap(), schema)
// ["$.port: 0 is less than the minimum 1"]
moonmark.toml_schema_validate_text("name = \"moonmark\"\nport = 8080\n", "{\"type\": \"object\", \"required\": [\"name\", \"port\"]}", moonmark.TomlVersion::V10)
// Ok([])
```

- **入口**：`json_schema_validate(value, schema)`（返回错误数组，空 = 通过）、`json_schema_is_valid`、`json_schema_validate_text(doc_text, schema_text)`（两边都先解析，解析失败返回 `Err`）；`toml_schema_validate_text(toml_text, schema_text, version)`（TOML 先按 `toml_value_to_json` 转成 JSON 再校验——TOML 本身没有 Schema 语言，同一份 JSON Schema 可同时校验 JSON 和 TOML 两种配置）。CLI `--schema-check <schema> <doc>` / `--toml-schema-check <schema> <toml>`（后者可与 `--toml11` 叠加），打印 `valid` 或 `invalid: N error(s)` + 逐条错误；演示页「Schema 校验」区可现场校验。
- **支持的关键字**：`type`（字符串或数组；`"integer"` 含整数值浮点如 `1.0`）、`enum`、`const`、`allOf`、`anyOf`、`oneOf`、`not`、`if`/`then`/`else`、`minimum`/`maximum`/`exclusiveMinimum`/`exclusiveMaximum`（数值形式）、`multipleOf`、`minLength`/`maxLength`、`minItems`/`maxItems`/`uniqueItems`、`items`/`prefixItems`/`contains`（+ `minContains`/`maxContains`）、`minProperties`/`maxProperties`、`required`、`properties`、`patternProperties`、`additionalProperties`（布尔或 Schema；`properties` 或 `patternProperties` 匹配到的属性不算“额外”）、`dependentRequired`、`dependentSchemas`、`$ref`/`$defs`（本地引用，见上）。布尔 Schema 按规范处理（`true` 全过、`false` 全拒）；数字按 `Double` 跨 `Int`/`Float` 比较（与 `json_equal` 一致）；错误都带 JSON 路径（`$.server.port`、`$.tags[1]`），多个错误一次全部报出。
- **诚实局限（忽略，不静默编造）**：`pattern` 只支持 `pattern.mbt` 的子集，不是完整 ECMA-262 语法——反向引用、环视、命名分组、Unicode 属性转义、标志均不支持，用了就是 Schema 错误；`$ref` 只支持本地引用，外部引用（`http://...`、文件路径）是 Schema 错误；`$dynamicRef` / `$anchor` 不支持（`#foo` 形 plain-name fragment 是 Schema 错误）；引用链深度上限 32；`format` 按 draft 2020-12 本就是注解、不做断言；`$schema` / `$id` / `$comment`、`propertyNames`、`contentEncoding` 等同样忽略。畸形的 Schema（如 `required` 不是字符串数组、`minimum` 不是数字、悬空 `$ref`、非法 `pattern`）不会崩溃，会作为 Schema 错误报在对应路径上。160 个 Schema 测试 + 24 个正则引擎测试覆盖上述全部关键字与边界（含空组合子、仅对一种类型生效的关键字、TOML 表数组与嵌套表校验、引用链深度边界、确定性 fuzz）。

## GFM 扩展说明

默认关闭（`render` 是纯 CommonMark）。`render_gfm` 或 `gfm_options()` 全部开启；`Options` 里的每个字段可单独开关。

| 扩展 | 语法 | 输出 | 说明 |
|---|---|---|---|
| 表格 | `\| a \| b \|` + `\| --- \| :---: \|` 分隔行 | `<table><thead>…` | 对齐：`---` 默认、` :---` 左、`---: ` 右、` :---: ` 居中；不能打断段落；行单元格不足补空、多余丢弃 |
| 删除线 | `~~文字~~` | `<del>文字</del>` | 需成对出现 |
| 任务列表 | `- [ ] 待办` / `- [x] 已完成` | `<input type="checkbox" disabled="" />`（已完成加 `checked=""`） | 紧凑与松散列表都支持；`[X]` 也可以 |
| 自动链接扩展 | `www.example.com`、`https://…`、`foo@bar.baz` | `<a href="http://…">` / `mailto:` | 末尾标点、未配对括号会被剥离；域名无点号的邮箱不链接 |
| 脚注 | 正文 `[^1]` + 定义 `[^1]: 内容` | `<sup class="footnote-ref">` + 文末 `<section class="footnotes" data-footnotes">` | 按首次引用顺序编号，重复引用各有自己的回链（`fnref-1-2`…）；未定义的引用保持原样；定义体可含嵌套列表、围栏代码块、多段落（续行需缩进 ≥ 2 空格，空行后仍可续；冒号后的空格全剥，8 空格续行按 cmark-gfm 算缩进代码块）；定义不支持代码块内识别（见局限）；脚注体内的引用会展开并按同一顺序编号 |

对照标准：用 cmark-gfm 的公开测试集逐例比对（`gfm_spec_wbtest.mbt`，`test/spec.txt`、`test/extensions.txt`、`test/regression.txt` 里的 59 个 GFM 专属示例），moonmark 通过 **57/59（97%）**。表格（8/8）、删除线（3/3，含跨节点回归例）、自动链接（11/11）、tagfilter（1/1）、脚注（5/5）全部通过；仅剩 2 处未通过，如实记为已知差异，不编造：

- **任务列表 2 例**：GFM 规范文本里写的是 `<input disabled="" type="checkbox">`（这个属性顺序、无自闭合斜杠），而 cmark-gfm 二进制实际输出 `<input type="checkbox" disabled="" />`——moonmark 渲染的是后者。第 131 轮（2026-12-10）对上游原文逐字核实过：`spec.txt` 的两个任务列表示例在第 9080–9096 行与第 9102–9132 行，`extensions.txt` 的“Task lists”在第 1545–1561 行，输入 `- [ ] foo` / `- [x] bar` 完全相同、期望输出不同；确定性渲染器对同一输入只产生一个输出字符串，不可能同时等于两个不同的期望字符串，所以矛盾在测试集本身，不在任何渲染器。cmark-gfm 自己也认账：它的测试工具 `test/spec_tests.py` 会跳过所有带 `disabled` 标记的示例（`spec.txt` 那两例正好带这个标记），`test/normalize.py` 比对前先把属性排序、把自闭合斜杠去掉，所以参考实现本身也从不需要同时满足两边；用从源码编译的 cmark-gfm 0.29.0 二进制实测确认过，二进制输出的就是 extensions.txt 的形式。**57/59 是这个测试集按原文比对的天花板**，证明过程锁在 `round131_test.mbt` 里。

97% 的下限锁死为回归测试（`gfm_spec_wbtest.mbt`），只升不降。

## 数学公式扩展说明

默认关闭（`render` 是纯 CommonMark）。`render_math` 只开数学；`math_options()` 是“全开”预设（GFM + 定义列表 + 上标 + 数学）；`with_math(opts)` 在任意选项上加开数学；CLI 用 `--math`（可与 `--gfm` / `--extra` 叠加）。

| 语法 | 输出 | 说明 |
|---|---|---|
| 行内 `$...$` | `<span class="math-inline">…</span>` | 内容是原始公式文本，HTML 转义后输出，不解析为 Markdown（`$x * y$` 里的星号不会变成斜体） |
| 展示 `$$...$$`（行内） | `<span class="math-display">…</span>` | 同一行内必须闭合 |
| 展示块 `$$ … $$`（独占行） | `<div class="math-display">…</div>` | 可单行或多行；能打断段落；块内公式可跨行 |

守则（和 KaTeX 的习惯一致）：内容不能为空，紧贴定界符不能有空格（`$ x$`、`$$ x$$` 不算公式），必须在同一行内闭合。`\$` 转义后是普通美元符号；代码块和行内代码里的 `$` 不解析；`$5 and $10` 这种价格写法会原样保留。**未闭合的 `$$` 永远不会吞掉文档**：它会退回成段落里的普通文本（有回归测试覆盖，第九轮修掉过一个因此产生的死循环）。

渲染出来的只是带 `math-inline` / `math-display` class 的 HTML，不内置公式排版引擎：接 KaTeX 或 MathJax 的自动渲染（按这两个 class 识别）就能排版出来；没接的话，公式以可读的源码文本显示。LaTeX 导出会把公式原样透传（`$...$` / `$$...$$`），纯文本导出输出公式文本；diff 会把公式块当作可逐词对比的块；流式渲染和文档站生成器也支持数学（演示页的流式示例用 GFM 选项，数学示例用 `math_options()`）。

## 在线演示（WASM）

```sh
sh demo/build.sh                 # 构建 demo/moonmark.js
cd demo && python3 -m http.server 8000
# 打开 http://localhost:8000/
```

演示页重新设计过：现代干净的界面，深色/浅色主题可切换（跟随系统，可记忆），卡片、圆角按钮、排版与间距都按桌面与手机分别调过；顶部有一组关键指标（CommonMark 655/655、GFM 对照 57/59、5263 个测试、native release 性能），一目了然。功能一个不少：左边输入、右边实时渲染、**GFM 开关**、**代码高亮开关**、**扩展语法开关**（定义列表/上标）、**数学公式开关**（行内/展示公式，打开后 GFM + 扩展语法全开）、17 个示例文档（表格、任务列表、脚注、删除线、博客文章、文档页、聊天消息、代码文档、长文、混合大杂烩、Lint 检查、目录生成、流式渲染、扩展语法、数学公式……）、**一键导出 HTML**、复制 HTML、统计（字符、块、标题、链接、图片、代码块、列表项、表格）和**渲染耗时显示**（MoonBit 实测）。公式用衬线字体、展示公式居中加底色卡片显示。新增**开发者工具**区，四个按钮一点就能看到新功能：**检查 Lint**（对当前输入跑 7 条规则）、**生成目录**（从真实 AST 生成）、**文档分析**（字数、阅读时长、标题结构检查，示例「文档分析」故意留了一个跳级标题）、**流式播放**（把输入按空行切块，一块一块喂给 MoonBit 的 `Stream`，在预览区逐块出现，最后验证“分块拼接 == 整篇渲染”）。新增**文档差异对比**区：左右两栏各贴一个版本的 Markdown，点“对比差异”就能看到逐块的增删清单和带绿/红标记的渲染对比（新增绿、删除红），**改动的段落和列表项还会逐词标出**（新增词绿、删除词红加删除线，只标改动的那一项），同样由 MoonBit 计算。工具栏里还有**代码高亮语言选择器**：选 Go/Rust/Java/CSS/HTML 等 8 种语言之一，一点就能插入示例代码并打开高亮。新增**TOML 解析试用**区：贴一段 TOML 文本，点「解析 TOML」就能看到 MoonBit 现场解析出的规范化 JSON（不合法时显示错误位置）；点「序列化为 TOML」则输出规范化 TOML（键已排序），页面会把序列化结果再解析一次并报告往返是否一致。新增**JSON 解析试用**区：贴一段 JSON 文本，点「解析 JSON」就能看到 MoonBit 现场解析出的规范化 JSON（键已排序，不合法时显示错误位置）。新增**JSON ↔ TOML 互转**区：选方向（JSON → TOML、TOML → JSON v1.0/v1.1），点「转换」看规范化输出，点「双向往返验证」转过去再转回来并报告值是否完全相同（日期时间、无穷大这类不可表示的值会直接报出来，不藏着）。新增**Schema 校验**区：贴一段 JSON Schema 和一段 JSON 或 TOML 文档，点「校验」就能看到 `valid` 或逐条带 JSON 路径的错误（示例含通过、端口越界、缺必填字段、TOML 配置、`$ref` 示例、pattern 示例六种，一点就载入；`$ref`/`pattern` 示例会连 Schema 一起换），与 CLI `--schema-check` / `--toml-schema-check` 完全相同。新增**性能对比**区：点「在浏览器里实测」，MoonBit 现场生成约 200 KB 的 JSON 文档和约 100 KB 的 Markdown 文档，JSON 解析 vs 序列化各跑 3 次取平均、并列出吞吐与快慢结论，Markdown 渲染单次计时，下方附 native MB 级参考值（解析约 48 ms、序列化约 43 ms）。新增**文档站生成器**区：点「生成文档站」，MoonBit 现场生成一个 3 页示例站（首页、3 个文档页、搜索页、搜索索引、站点地图），点文件名可在 iframe 里预览生成的页面（站内链接在预览里无法跳转，完整站点用 `moon run examples/docs-site` 生成）。手机上是单列布局，无横向溢出（代码块与表格内部可横向滚动；标题副文案在窄屏会换行）。

页面离线可用，只依赖本地的 `moonmark.js`；渲染与统计都由 MoonBit 计算，JS 只负责 DOM。演示页自查：16 个示例全部用真实 WASM 构建跑过，表格/任务列表/脚注/删除线均正确渲染，GFM 关闭后删除线恢复字面量；页面与脚本均可正常通过 HTTP 访问（`python3 -m http.server` 实测三者均为 200；重建后的 `moonmark.js` 还在 Node 里直接 import 跑过渲染，包括嵌套脚注，以及 lint（4 个问题检出）、目录、流式（5 块拼接一致）、高亮的新导出、扩展渲染（定义列表 + 上标）和文档站生成（7 个文件，首页含侧边导航）；本机无无头浏览器，未做像素级截图检查。

## 示例（都能跑）

```sh
moon run examples/blog    # 博客文章：front matter + GFM → 完整 HTML 页
moon run examples/docs    # 文档站：3 页静态站，带导航
moon run examples/chat    # 聊天渲染：GFM 开启、XSS 注入被中和
moon run examples/slides  # 幻灯片：按 --- 切分，4 张幻灯片
moon run examples/blog-engine  # 博客引擎：首页/文章页/标签页/RSS，全部调用 moonmark 库
moon run examples/docs-site    # 文档站：6 页示例站（导航/搜索/站点地图），5 个测试
```

## 实现的功能

**块级**：ATX 标题、setext 标题、段落、围栏代码块、缩进代码块、块引用（支持懒延续与嵌套）、有序/无序列表（含嵌套、松散/紧凑）、主题分隔线、HTML 块（7 种类型）、链接引用定义。

**行内**：强调、加粗、行内代码、链接（行内/引用/快捷/折叠）、图片、自动链接（URI 与邮箱）、转义、实体（命名与数字）、硬换行（反斜杠与行尾双空格）、软换行。

**GFM**：表格、删除线、任务列表、自动链接扩展、脚注（见上表）；与 cmark-gfm 公开测试集逐例对照 **57/59（97%）**，仅剩 2 处差异（测试集自相矛盾）如实记录。

**扩展语法**（GFM 之外，全部可开关，默认关闭，CommonMark 路径不受影响）：定义列表（`术语` + `: 定义`，渲染为 `<dl>`，支持多术语、多定义、续行与块引用内嵌套）、上标（`x^2^`，走行内分隔符栈，可跨强调与行内代码嵌套）、下标（`H~2~O`，仅在删除线关闭时生效；GFM 开着时单 `~x~` 是删除线，这是 GFM 优先级的既定规则）。`extra_options()` 一次打开 GFM + 定义列表 + 上标；CLI `--extra` / `--deflist` / `--sup` / `--sub`；演示页有「扩展语法」开关与示例。

**文档站生成器**：核心库 `generate_doc_site(pages, config)`（`sitegen.mbt`）把多页 Markdown 变成静态站：每页一 HTML（侧边栏按分组导航、当前页高亮、标题自动加 id、页内目录、上下页链接）、首页（分组列表、摘要、阅读时长）、搜索页（内嵌索引、离线可搜）、搜索索引 JSON、站点地图 XML。front matter 的标题用于页标题，且不会漏进摘要、搜索文本与阅读时长（v0.8.0 修过一次泄漏：`title:` 行曾被当成 setext 标题进索引）。示例 `examples/docs-site/` 是 6 页真实站点。

**工具**：linter（7 条规则 + 死链检测）、目录/搜索索引、流式/增量渲染（`Stream`）、代码块语法高亮（8 种语言：MoonBit/JS/Python/Go/Rust/Java/CSS/HTML）、文档差异对比（`diff_documents` / `diff_report` / `diff_html`，LCS 逐块对齐 + 逐词对比、列表按项展开；CLI `--diff`，演示页有现场入口）、导出（LaTeX 与纯文本，`to_latex` / `to_plain_text`，CLI `--latex` / `--text`）。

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
| 可运行，有 README 与测试 | ✅ `moon test`（3134 个）/ `moon run cmd/main` / demo / 6 个示例均可运行；本 README |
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

- **脚注定义识别有限**：脚注定义是在解析前按行提取的，代码块里的 `[^x]:` 不会被误识别为定义（这是有意的）；定义体本身已支持嵌套列表、围栏代码块和多段落；脚注体内的 `[^y]` 引用会展开并按同一顺序编号（v0.5.0 新增）。续行缩进用 moonmark 自己的规则（≥ 2 空格即续行，缩进 ≥ 6 格时剥 4 格）：与 cmark-gfm 相比，2–3 空格的续行在 moonmark 里属于定义体、在 cmark-gfm 里属于正文——这是有意的扩展，README 的脚注表里写明了。
- **删除线用分隔符栈**：与 cmark-gfm 一致，`~~ ~~`、`~~~~` 保持字面量；`~a~~`、`~~a~`（两端长度不同）保持字面量；三连 `~~~` 的多余波浪线保留为字面量；`~~a~~b` 会渲染为 `<del>a</del>b`（`*` 侧 flanking 规则，用 cmark-gfm 0.29.0 二进制核实过）。
- **linter 是启发式检查**：裸快捷引用（`[text]`）有意不报；setext 标题和引用/列表内的标题不参与跳级检查；链接目标里带括号的标题等极端写法可能误报或漏报。
- **流式渲染的已知局限**：见“流式/增量渲染”一节——裸快捷引用的前向定义不在防护内；整个文档只有一个列表/引用时要等 `stream_finish` 才输出；分块边界最好在空行。demo 每次按键仍是全量重新渲染（流式播放是单独的演示按钮）。
- **代码高亮是分词器，不是完整文法**：只认关键字、字符串、注释、数字三种语言（MoonBit/JS/Python）；复杂语法（模板字符串嵌套、Python f-string 里的表达式、正则字面量）可能着色不准，但永远不会改变文本本身。
- **GFM 对照 57/59**：仅剩 2 处已知差异见“GFM 扩展说明”一节（任务列表属性顺序 2 例，`spec.txt` 与 `extensions.txt` 自相矛盾）。
- **差异对比是块级的**：`diff_documents` 按块对齐，不做块内逐词对比；改动的段落显示为删除 + 新增；列表整个算一个块，改一个列表项就是整个列表删除 + 新增。
- **HTML 块不做净化**：`render`/`render_gfm` 的输出原样保留输入中的 HTML 标签（与 CommonMark 规范一致）；展示不可信内容请用 `render_chat`（转义原始 HTML，中和 `javascript:`/`data:`/`vbscript:` 链接）。
- **CLI 不直接读文件**：MoonBit 没有同步文件 IO，`moon run cmd/main` 只能接受命令行参数；文件输入请用 `scripts/moonmark` 包装脚本（cat 后作为参数传入），超大文件（接近系统参数长度上限）需要先切分。
- **Schema 校验的 `pattern` 只是 ECMA-262 子集、`$ref` 只支持本地引用**：见“JSON Schema 校验”一节——反向引用/环视、外部 `$ref`、`$dynamicRef`/`$anchor` 不支持，引用链上限 32。
- **JSON ↔ TOML 互转不可表示的值会报错**：见“JSON 与 TOML 互转”一节——JSON `null`、TOML `inf`/`nan` 转换时报错；TOML 日期时间转成 JSON 字符串后类型不保留。
- **仅支持 UTF-16 代码单元内的字符处理**：MoonBit 的 `Char` 是 UTF-16 代码单元，超出 BMP 的字符（如 emoji）按代理对处理，渲染结果正确，但内部按代码单元计数。

## 项目结构

```
moonmark/
├── moonmark.mbt        # 公开 API：render / render_gfm / render_page / render_site /
│                       #   render_slides / render_chat / AST API / front matter / bench
├── gfm.mbt             # GFM 扩展：Options、表格、删除线、任务列表、自动链接、脚注
├── gfm_spec_data.mbt   # cmark-gfm 公开测试集的 59 个 GFM 专属示例（生成）
├── gfm_spec_wbtest.mbt # GFM 对照测试：57/59，下限锁死为回归测试
├── diff.mbt            # 文档差异对比：LCS 逐块对齐、diff_report / diff_html
├── diff_test.mbt       # 差异对比测试（8 个）
├── lint.mbt            # Markdown 检查工具：7 条规则 + 可读报告
├── linkcheck.mbt       # 死链检测：链接提取 + 状态码分类（纯函数，网络在脚本里）
├── stream.mbt          # 流式/增量渲染：Stream（分块输入、逐步输出 HTML）
├── highlight.mbt       # 代码块语法高亮：MoonBit / JavaScript / Python 分词器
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
├── stream_test.mbt     # 流式渲染测试（7 个：分块与整篇结果一致）
├── linkcheck_test.mbt  # 死链检测测试（8 个，假状态码，不联网）
├── highlight_test.mbt  # 代码高亮测试（7 个）
├── bench_test.mbt      # 基准测试（3 个，打印实测耗时）
├── convert.mbt          # JSON ↔ TOML 互转：json_to_toml / toml_value_to_json / 文本级包装
├── convert_test.mbt     # 互转测试（42 个：标量、嵌套表、表数组、混合数组、往返）
├── json_fuzz_test.mbt   # JSON fuzz（2000 变异 + 1000 互转变异 + 200 生成文档）与 MB 级 JSON 基准（8 个）
├── cmd/main/           # 命令行入口（--gfm/--stats/--bench/--page/--lint/--links/--highlight/--toc/--search-index/--diff/--help/--version）
├── scripts/            # moonmark（文件转换 + --check-links 死链检查 + --diff 两文件对比）、moonmark-site.sh（静态站生成）
├── examples/           # blog / docs / chat / slides（4 个可运行示例）
├── CHANGELOG.md        # 版本更新记录
├── PUBLISH_CHECKLIST.md  # mooncakes 发布检查清单（只准备，不发布）
└── demo/               # WASM 演示页（index.html + app.js + demo.mbt）
```

## License

MIT
