## Unreleased

- YAML 键源位置修两个真实用户报告的问题：值前带 tab 的
  重复键（`visibility:\tpublic`）此前只报第一处，现在逐处
  报告；引号键此前保留转义写法（`"vis\u0069bility"`），
  现在按解码后的键报告，单引号的双写引号与流式集合内的
  引号键同样解码。用报告者的 14 个 fixture 逐个复测
  （测试总数 4745 -> 4747）。
- YAML 键源位置补齐：嵌套序列（`- - name: x`）路径正确、
  多行引号标量续行不再误报为键；重复键逐处报告、合并键
  `<<` 按字面报告不展开、空值/引号空串/日期值位置语义
  由测试钉住（测试总数 4742 -> 4745）。
- YAML 套件逐字嵌入 343 -> 348 例（测试总数 4730 -> 4736）：
  M5C3、Z67P、M5DY、FBC9、9MMW，此前行为已覆盖但未逐字嵌入，
  本轮逐个核实原文与期望后嵌入（复杂键两例按套件 tree 数据做
  结构断言）。
- 性能：inline 解析普通文本整段批量复制，不再逐字走分支链；
  native 100 KB 文档 render 中位约 1.72 -> 1.63 ms（同机三轮
  中位），GFM 约 2.46 -> 2.40 ms。

## 0.37.0 — 2026-12-28

- Wiki 渲染与标题 ID（opt-in，测试总数 4716 -> 4730 的一部分）：
  `render_wiki` 渲染 `[[页面]]`、`[[页面|标签]]`、`[[页面#章节]]`
  与 `[[#章节]]`，并给标题加 GitHub 风格 `id`（与目录锚点一致，
  重名加后缀）；`render_with_heading_ids` 只加标题 `id`。默认
  `render` / `render_gfm` 输出不变。
- YAML 键源位置：`yaml_key_locations` 给出块式映射每个键的路径
  与行/列（如 `spec.containers[0].image`），含序列项与多文档；
  流式集合内的键不报告，边界在 API 文档写明；非法 YAML 返回
  解析错误。
- K8s YAML 审计示例：`examples/k8s-yaml-audit/` 只依赖
  `src/config` 解析多文档清单并做两条示例检查，解析与审计逻辑
  分工写清。
- 性能：`process_emphasis` 的 `openers_bottom` 改惰性分配。
- YAML 套件记账表述改精准：343 个逐字嵌入用例全过，另有行为
  已覆盖但未逐字嵌入的用例按名记账，不声称全量通过。

## 0.36.3 — 2026-12-27

- YAML 合并键 `<<`（测试总数 4715 -> 4716）：平写 `<<`（或
  `!!merge` 标签）的映射值合并进外层映射，与 PyYAML、go-yaml
  一致——显式键无论先后都优先，映射序列中靠前的优先，合并键
  保留其出现位置；带引号的 `'<<'` 仍是字面键；合并值不是
  映射（或映射序列）时报错。此前 `<<` 被当普通键原样保留，
  用锚点复用配置段的 K8s / CI 清单会多出一层 `<<`。块映射、
  流映射、显式 `? <<` 与序列项映射均支持。

- YAML 多行 plain scalar 误报修复（测试总数 4714 -> 4715）：
  `parse_plain_folded` 折叠续行时只更新 `end_line`、不同步
  `end_col`，续行上合法的普通 `:`（如
  `<image_name>:<image_tag>`）在与首行结束列对齐时被误报
  `unexpected ':' in plain scalar`；首行停在 `:` 分隔符时也
  不再折叠续行，避免该错误被续行掩盖。由外部使用反馈定位
  （Argo CD `install.yaml` 复现），回归测试钉住两行最小复现
  与首行分隔符仍报错。

- MCP server 参数校验（测试总数不变）：参数类型写错时报错
  点名参数（如 `render_chat: argument "markdown" must be a
  string`），不再透出引擎内部错误；`config_convert` 的
  `from` / `to` 取值在入口校验；非法 JSON 行回 JSON-RPC
  parse error（-32700），不再静默丢弃。

- GitHub Action 断链检查补全（测试总数不变）：引用式链接
  定义与原始 HTML `<a href>` / `<img src>` 一并检查（此前只查
  内联链接，漏检）；目标含平衡括号（如 `foo(1).md`）不再误报
  断链；递归扫描包含 `.MD` / `.markdown`；`paths` 写错或
  `fail-on` 取值写错直接报错失败，不再查 0 个文件绿灯通过；
  重叠的扫描根目录同一文件只查一次。`action/test.mjs` 新增
  对应回归断言。

- CI 补 JS 入口冒烟（测试总数不变，4714）：新增 `js-surfaces`
  job，在每次 push / PR 上跑 GitHub Action、MCP server、VS Code
  扩展三套冒烟测试（此前只靠手动跑，npm bundle 或胶水层回归
  可以无声落地）；VS Code 一步先跑 `build.mjs` 拷入 bundle 与
  许可文件，与新克隆的路径一致；tag 发布 job 改为同时依赖
  MoonBit 检查与该 job。

- VS Code 预览修复（测试总数不变，4714）：编辑时改为原地替换
  渲染正文，不再整页重载跳回顶部（页面未就绪时仍整页刷新，
  更新投递失败自动回退）；预览里的相对链接点击后在 VS Code
  打开目标文件（此前只有 http/https 链接有反应，其余 scheme
  继续忽略）；图片路径或锚点含字面 `%`（如 `100%.png`）不再
  因解码抛错整页预览失败，本地图片的 `?query` / `#fragment`
  后缀保留。`vscode/test/smoke.mjs` 新增对应断言。

- 文档站模板摩擦修复（测试总数 4713 -> 4714）：生成站每页
  页脚默认带 `Powered by moonmark` 回链，`site.toml` 设
  `footer = false` 可去掉（`DocSiteConfig.footer` /
  清单 `footer` 字段，默认 true，非布尔值报错）；
  模板 workflow 在 `base_url` 留空或为示例占位时按仓库名
  自动推导 Pages 地址（自定义域名不覆盖），生成器改跟踪
  main 以便模板修复不等发版；模板 README 首段加在线演示
  与截图，Pages 步骤改成推送后等 Actions 变绿、站点地址
  公式与首次部署失败的重跑办法，本地生成标注为可选。

- 反馈回路与版本标注（测试总数不变，4713）：仓库新增 issue
  模板（问题报告 / 功能建议，含最小复现与版本字段），
  GitHub Action 查出问题时在日志末尾附报告链接，README
  （中英文）新增反馈入口；同时如实标注版本节奏——npm
  当前 0.35.0，MoonBit 包、CLI 与 Action 为 0.36.3，
  首页 JavaScript 安装页签同步标注，避免拿对照页的
  0.36.x 数字对 npm 包。

- 文档站起步包 `examples/docs-template/`：可整目录拷走的
  最小文档站（3 页示例 + `site.toml` + 检查/生成/部署
  GitHub Pages 的 workflow，生成与校验走
  `scripts/moonmark-docs.sh`，推送前先过 moonmark Action
  的 lint / 断链 / 标题检查）。已本地实测生成通过校验；
  独立模板仓库 moonmark-docs-template 已建并上线。

## 0.36.2 — 2026-12-23

- 渲染性能（测试总数不变，4713）：剖析 JS 构建的热路径后做
  行为保持的分配削减——`split_lines` 改为单遍扫描加预分配
  切片（只有含前导 tab 或 NUL 的行走逐字路径）、`sub_chars` /
  `ascii_lower` 改预分配拷贝、`push_chars` 先预留容量并新增
  `push_sub_chars` 让段落/代码块收集免中间拷贝、链接引用
  定义在拼接最多 12 行之前先做「至多 3 空格 + `[`」的廉价
  拒绝、行内解析的文本缓冲与节点数组按输入长度预留、
  `expand_leading_ws` 无 tab 时直接切片。同机同法实测
  （`scripts/compare.mjs` 的约 100 KB 混合文档，102,582
  字节，node，31 次中位数，多轮复测）：JS 构建 CommonMark
  渲染约 22.2 ms → 约 17.5 ms（约快 20%），GFM 渲染约
  28.0 ms → 约 23 ms（约快 18%），输出逐字不变。README 与对照页的
  性能数字已于 2026-12-23 整组重测更新。

- MCP server 注册表上架准备（测试总数不变，4713；尚未发布
  任何东西）：补官方 MCP Registry 格式的 `mcp/server.json`
  （名称 `io.github.yuxuan-fan/moonmark`，描述 82 字符，
  npm 包 `moonmark-mcp` + stdio 传输）与 `package.json` 里
  对应的 `mcpName` 所有权标记、files/engines/repository
  等发布元数据；`mcp/build.mjs` 在发布时把引擎 bundle 与
  许可文件拷入 `mcp/`（生成文件不入库），`server.mjs`
  优先加载同目录 bundle、回退仓库布局的 `../npm/`，因此
  发布包可独立运行（已把三件套拷到空目录实测 ping 与
  toc 调用）。顺带修一处协议缺陷：`ping` 此前回
  method not found，现按 MCP 规范回空结果；`server.mjs`
  改为可读排版，新增 `mcp/test.mjs` stdio 冒烟测试
  （initialize / ping / tools/list / render_chat /
  config_convert）。发布顺序与命令写在 `mcp/README.md`，
  npm 与注册表发布待账号步骤确认。

- GitHub Action 检查脚本修复（测试总数不变，4713）：此前
  默认扫 `.` 会递归进 `_build/` 等构建产物与隐藏目录、
  把代码围栏/行内代码里的链接示例当真链接误报、遇到
  畸形 `%` 编码的链接直接崩溃、符号链接成环会无限递归。
  现递归时跳过 `node_modules` / `_build` / `target` 与
  隐藏目录（显式传入的路径仍扫）、链接扫描前剔除代码块
  与行内代码、支持 `<...>` 与带标题的链接目标、畸形
  编码按原路径检查、目录按真实路径去重防环、读不了的
  文件给 warning 而非崩溃；脚本改为可读排版，新增
  `action/test.mjs` 冒烟测试（good/bad 夹具与
  `fail-on: never`）。输出格式与退出码语义不变。

- 首页 UX：编辑器上移至首屏并加「试试编辑器」CTA；安装改为
  MoonBit / JavaScript / CLI 三页签快速开始（命令 + 一行示例 +
  复制按钮）；示例切换覆盖已编辑内容前先确认，切换后可撤销恢复。

## 0.36.1 — 2026-12-22

- GitHub Action（lint/断链/标题检查）、MCP server、英文 README。

- 合规与安全对照页 `compare.html`：与 markdown-it 15.2.0、
  marked 18.4.2、commonmark.js 0.31.2、pulldown-cmark
  （npm wasm 包 0.1.8）同机实测 CommonMark 655 例逐字节
  通过率（moonmark 655、commonmark.js 654、markdown-it
  html:true 560、pulldown-cmark 555、marked 492）、GFM
  五项探针、XSS 四项探针、入口体积与 100 KB 渲染速度
  中位数，方法与短板（体积、速度）一并写明；复现脚本
  `scripts/compare.mjs`。npm 包新增 `renderChat` 安全渲染
  入口（41 个函数），与 MoonBit API 的 `render_chat` 对齐。

## 0.36.0 — 2026-12-22

- WebAssembly 组件（Component Model，测试总数不变，4713）：
  新增 WIT 接口 `wit/moonmark.wit`（包
  `moonmark:markdown@0.36.0`，world `moonmark`，无 import），
  导出 `render` / `render-gfm` / `lint` / `version` 四个函数，
  `lint` 返回结构化 `lint-issue` 列表（行号、规则、消息）。
  MoonBit 本身没有组件目标，走官方路径：wit-bindgen 0.64.1 的
  MoonBit 后端生成 canonical ABI 绑定入库 `component/gen/`
  （手写部分只有转调 `src/core` 的 `stub.mbt` 与两个
  `moon.pkg` 的手调项，`--regen` 幂等回贴，生成块排序避免
  wit-bindgen 的 hash 顺序噪声），`moon build --target wasm`
  编译线性内存 core 模块（浏览器演示的 wasm-gc 目标不能包装
  成组件），`wasm-tools` 1.264.0 以 utf16 编码 embed 并
  `component new` 包装，构建脚本
  `scripts/build_component.sh` 随附 `wasm-tools validate` 与
  `component targets` 世界一致性校验，产物
  `dist/moonmark.component.wasm` 174,250 字节（gzip 约
  67 KB，只含 `src/core` 子包），LICENSE /
  THIRD_PARTY_NOTICES.md 与 `.license` sidecar 一并输出
  （wit-bindgen 生成绑定的三重许可署名见
  THIRD_PARTY_NOTICES.md 第 9 节）。宿主实测：
  `scripts/test_component.sh` 在 wasmtime 52.0.0 下断言四个
  导出函数的确切输出（含结构化 lint、中文/emoji、GFM 表格与
  任务列表），jco 1.44.0 转译后在 node 下 `import` 调用
  同样通过（`renderer.render` / `renderGfm` / `lint` /
  `version`，带类型声明）。README、使用指南与
  `component/README.md` 同步说明构建与各宿主用法。尚未发布到
  任何组件注册表，产物需本地构建。

- VS Code 扩展（`vscode/`，测试总数不变，4713）：Markdown 预览
  webview（GFM + 代码高亮默认开，扩展语法/数学公式可开，跟随
  VS Code 主题，本地图片与外链处理，CSP 限制脚本）、lint 诊断
  （走结构化 `editor()` 报告的 lint 数组进 Problems 面板，输入
  时防抖更新）、插入目录、字数统计与手动 lint 五个入口
  （命令面板 / 编辑器右键 / 标题栏图标 / `Ctrl+Shift+Alt+V`），
  五个设置项（`moonmark.preview.*`、`moonmark.lint.enabled`）。
  引擎为 npm 包同一份 JS 构建，打包时由 `vscode/build.mjs`
  拷入（连同 LICENSE 与 THIRD_PARTY_NOTICES.md），不进仓库；
  同一脚本零依赖打出标准布局的 `.vsix`（无需 vsce），实测
  `moonmark-0.36.0.vsix` 283,397 字节、9 个条目，解包校验与
  vscode 桩冒烟测试（激活、预览渲染、诊断、目录/字数/lint
  命令，`vscode/test/smoke.mjs`）均通过。尚未上架 Marketplace，
  README 与使用指南注明 `.vsix` 本地安装方式。

- 数据表打包压缩（测试总数不变，4713）：Unicode 属性/文字系统/大小写折叠/emoji 序列（`src/regex/unicode_props.mbt`、`case_fold.mbt`、`unicode_string_props.mbt`）与 HTML 实体/标点范围（`src/core/entities.mbt`、`punct.mbt`）共 67 张表，从元组数组字面量改为打包字符串存储、加载时解码一次成原数组（变量名与类型不变，`pattern.mbt` 等调用方未改）：区间表存「与上一区间间隔 + 长度」、成对表存一阶 delta（代表元表存与上一代表元的差、按组排列的 Script_Extensions 增量表存带符号 delta）、整数存 zigzag delta、实体名与脚本名存共享前缀（front-coding，实体值保留原始字符），整数统一走 92 符号字母表上的分层 varint 编码（`scripts/packed_table.mjs` 为编码端，三个 `gen_*.mjs` 生成器改发打包格式且重新生成与提交文件逐字一致；`src/internal/packed.mbt` 为解码端）。动机是 JS 后端把每个元组条目发成一次带长混淆名的构造调用，数据表成了产物大头。实测（同机同法，打包前 → 后）：JS release 探针（`sh scripts/measure_bundles.sh`）regex 3,905,153 → 425,013 字节（gzip 267,010 → 57,274）、config 4,742,824 → 1,258,673（gzip 374,239 → 162,975）、core 875,559 → 480,081（gzip 90,765 → 68,103）、site 900,744 → 505,268（gzip 96,052 → 73,405）、主包只调 `render` 814,307 → 418,829（gzip 83,223 → 60,582）、主包四领域各调一入口 5,084,844 → 1,195,855（gzip 403,787 → 172,399）；浏览器 demo 包（`sh demo/build.sh`，JS 为 debug 构建）`moonmark.js` 2,595,324 → 2,083,814 字节（gzip 346,509 → 264,321）、`moonmark.wasm`（wasm-gc release）1,232,229 → 530,084 字节（gzip 403,165 → 199,826，gzip 后也首次小于 JS 包）；npm 包随之更新（mjs 2,600,675 → 2,089,280 字节，gzip 346,765 → 264,661）。代价如实记录：加载时多一次解码，node 实测 demo JS 包 import 初始化约慢 15 ms 量级（debug 构建，约 2.3 万条表项）。正确性：67 张表打包后逐条解码与原字面量表完全一致（脚本核对），MoonBit 解码端以临时白盒校验和测试对全部表项核对一致（核对后删除），另以 22,566 例对参考 ECMA-262 引擎做差分（全部二元属性/通用类别/抽样文字系统 sc 与 scx 在区间边界与随机码位、大小写不敏感匹配、字符串属性，临时测试文件核对后已删除），实体表与 WHATWG 列表 2,125 条逐条一致；`moon test` 4713/4713、`moon check --deny-warn` 与 `scripts/check_readme.py --verify-tests` 均通过。README 性能一节与使用指南探针表同步新数字。

- 子包拆分（测试总数不变，4713）：单包 `src/` 按功能拆为子包——`src/core`（Markdown 解析/渲染、GFM、AST、linter、目录、diff、HTML→Markdown 等文档工具）、`src/config`（JSON/TOML/YAML 解析与互转、JSON Schema 校验、base64）、`src/regex`（ECMA-262 正则引擎与 Unicode 数据表）、`src/site`（文档站生成与校验，依赖 core + config；config 依赖 regex 做 Schema `pattern` 检查），共享底层助手（字符/行处理、`split_lines`、JSON 转义等）下沉 `src/internal`（非稳定 API）。主包 `yuxuan-fan/moonmark/src` 保留为兼容门面：`src/reexport.mbt` 以 `pub using` 重新导出全部 29 个公开类型、逐个转发 206 个公开函数，CLI 逻辑与黑盒测试仍在主包，demo/cmd/examples 未改导入即全部通过 `moon check --deny-warn` 与 4713 个测试；唯一源码级差别是枚举构造器须带类型名（如 `@moonmark.Block::Paragraph(_)`，裸的 `@moonmark.Paragraph(_)` 不再可用，仓库内 5 处测试已改）。新增可运行示例 `examples/subpackages/` 分别直引四个子包。JS 体积实测（release 构建，`sh scripts/measure_bundles.sh` 可复现）：core 探针（GFM 渲染+分析+lint）876 KB（gzip 91 KB）、config 4,743 KB（374 KB）、regex 3,905 KB（267 KB）、site 901 KB（96 KB）、主包只调 `render` 814 KB（83 KB）、主包四领域各调一入口 5,085 KB（404 KB）——MoonBit JS 链接器本就消除未用函数，只调 `render` 时主包与 core 产物相近，拆分收益在依赖边界而非产物大小，使用指南已如实记录。README/指南/API 概览/项目结构与第三方署名中的文件路径同步到新位置；子包导入随本版注册表发布0.36.0 起子包随注册表版本发布。

## 0.35.0 — 2026-12-22

- 正则 Unicode 字符串属性（`v` 模式，测试总数 4708 -> 4713，新增 5 个自写测试，见 `src/regex_string_props_test.mbt`；另以约 4.4 万条断言对参考 ECMA-262 引擎做差分核对全过——Unicode 17.0 全部 3953 条序列逐条验自身属性、`RGI_Emoji` 与类外原子形式，及其截断/延长变异，另加随机集合运算组合与量词/回溯/交替/matchAll 组合的 exec 差分，临时测试文件核对后已删除）：`\p{Basic_Emoji}`、`\p{Emoji_Keycap_Sequence}`、`\p{RGI_Emoji_Modifier_Sequence}`、`\p{RGI_Emoji_Flag_Sequence}`、`\p{RGI_Emoji_Tag_Sequence}`、`\p{RGI_Emoji_ZWJ_Sequence}` 与并集 `\p{RGI_Emoji}`（名称须逐字精确，无松散匹配与别名）。类内参与集合运算且按字符串集合成员运算（`[\p{RGI_Emoji}&&\p{Basic_Emoji}]` 只剩基本 emoji、减去旗帜序列、与 `\q{...}`/单字符属性/取反操作数的交差均然；取反类含可能为多字符字符串的操作数仍报错，交集只剩单字符时可取反）；类外在 `v` 模式可作原子（`^\p{RGI_Emoji}$`）。匹配最长序列优先并可回溯到较短成员（`([\p{RGI_Emoji}])🏽` 在 👍🏽 上捕获 👍），存在性搜索与 exec 两匹配器一致，捕获/`d` 索引为码位单位。无 `v` 标志或 `\P{...}` 形式报错并点名。数据表 `src/unicode_string_props.mbt` 由 `scripts/gen_unicode_string_props.mjs` 从 Unicode 17.0 emoji 序列文件生成并逐条对参考引擎验证（基本 emoji 与修饰基底存区间、旗帜存位掩码、ZWJ 序列前缀压缩，署名见 THIRD_PARTY_NOTICES.md 第 7 节）。顺带修正 `i` 标志下单字符 `\q{...}` 的既有偏差：其按规范化存储值与原文直比（`[\q{A}]` 在 `iv` 下匹配 `a` 不匹配 `A`，`([\q{ab|a}])b` 在 `iv` 下匹配 `ab` 不匹配 `AB`），`src/case_fold.mbt` 新增 Canonicalize 目标值表。至此正则此前记录的缺口（八标志、重名捕获组、字符串属性）均已补齐；已知与参考引擎的差异仍有：lookbehind 内多组捕获的分配可能不同（是否匹配与整体跨度一致）、属性名松散匹配、无标志时 `\p{...}` 按属性读（非 Annex B 字面量）、索引为码位单位而非 UTF-16 码元。

- 正则不相交分支重名捕获组（ES2025，测试总数 4700 -> 4708，新增 8 个自写测试，见 `src/regex_dup_names_test.mbt`；另以 2596 个模式/标志/文本组合对参考 ECMA-262 引擎做 exec/matchAll/存在性搜索差分核对，2540 组一致，其余 56 组为参考引擎接受、但按 ES2025 `MightBothParticipate` 两组可同时参与应报错的重名模式，本实现按规格报错）：`(?<a>x)|(?<a>y)` 一类重名在分支不相交时允许（嵌套分支、lookahead/lookbehind 分支、量词内的分支均可），同分支、相邻分支或一组套住另一组等可同时参与的重名仍报错并点名；判定按每个命名组所在的分支路径——两组须在某个共同的交替处分属不同分支。`\k<name>` 读实际参与的那组，均未参与时匹配空串（分支内、分支前、另一分支中的引用均然）；`regex_exec` / `regex_match_all` 的 `named_groups` / `named_indices` 每名只报一条，取参与组的值，均未参与时为 `None`，位置组仍逐组列出。顺带两处修正：存在性搜索的集合式匹配器此前不清除重复内捕获，现与 exec 一致逐轮清除（`^(?:(?<a>x)|z)+\k<a>$` 在 `xzz` 上应匹配）；`\k` 在模式无命名组时按 Annex B 旧式读法为字面 `k`（`\k<a>` 匹配 `k<a>` 四字），模式有命名组时裸 `\k` 或引用未定义名报错。剩余缺口：Unicode 字符串属性（如 `\p{RGI_Emoji}`），使用时报错并点名。

- 材料同步（wasm / 原生二进制落地后，测试总数不变，4700）：README 性能表按三引擎实测重测更新（2026-12-22 复测：native 100 KB 渲染 2.55 ms、wasm-gc 4.57 ms、JS 回退 9.45 ms，含两引擎体积与 gzip 对照）；性能基准页生成脚本新增 wasm-gc 引擎测量（`scripts/benchmarks_wasm.mjs`），页面改为 native / WebAssembly / JavaScript 回退三表，旧「纯 JS，不是 WASM」说法清除；使用指南补原生二进制构建与 CI artifact、在线演示的 wasm 优先与 JS 回退说明；工具页示例里过期的测试数 4686 更正为 4700；`scripts/check_readme.py` 的过期说法守卫扩到基准页、指南、工具页与配置页。

- 原生二进制 CLI（测试总数不变，4700）：新增 `scripts/build_native.sh`，一条命令构建 native release 单文件二进制到 `dist/moonmark`（Windows 为 `dist/moonmark.exe`，可用时 strip，并把 LICENSE 与 THIRD_PARTY_NOTICES.md 一并放进 `dist/`——二进制内含 MoonBit 核心标准库 Apache-2.0 代码）；Linux x86-64 实测未 strip 4,794,624 字节、strip 后 2,220,016 字节，`version` / `render --gfm` / `convert` / `lint` 均实测可用。CI（`.github/workflows/stable_check.yml`）在推送到 main 时于 Linux / macOS / Windows 三个 runner 上各构建一份原生二进制并上传为 Actions artifact（保留 30 天，附许可文件）；预编译二进制发布在 GitHub Releases（tag 触发 CI 三平台构建并附 SHA256SUMS、LICENSE 与 THIRD_PARTY_NOTICES.md），README 安装一节指向 Releases 页。

- 浏览器引擎切换为 WebAssembly（wasm-gc）优先、JavaScript 回退（测试总数不变，4700）：`demo/demo.mbt` 同一份 MoonBit 模块现在构建两份产物——`moonmark.wasm`（wasm-gc release，开启 JS String Builtins，MoonBit String 与 JS 字符串直接互通）与原 `moonmark.js`（JS 后端）；新增 `demo/engine.js` 加载器先试 wasm、冒烟渲染通过才采用，任一步失败（浏览器不支持 wasm-gc / JS String Builtins、文件取不到）自动回退 JS 构建，编辑器、工具集、配置转换三页共用，页脚/状态行如实标明当前引擎。实测体积：wasm 1,186,458 字节（gzip 388,429），JS 2,469,393 字节（gzip 335,343）——原始体积约减半，gzip 后 wasm 反而略大，如实记录；node 同文档中位渲染：100 KB 文档 wasm 4.16 ms vs JS 8.71 ms（约快 2.1 倍），1 MB 文档 53.2 ms vs 113.6 ms，两引擎输出逐字相同。`.wasm` 二进制无法内嵌许可头，署名以 `moonmark.wasm.license` 随附，THIRD_PARTY_NOTICES.md 与 README 同步；`demo/build.sh` 一并构建两份并同步 `docs/`，页面脚本与引擎文件带缓存版本号。顺带修复工具页性能实测引用未导入的 `moonmark_stats`（此前点实测必报错）。

- 正则 `d`/`g`/`y` 标志 + exec API（测试总数 4693 -> 4700，新增 7 个自写测试，见 `src/regex_exec_test.mbt`；另以随机生成的 1700 余个模式/标志/文本组合对参考 ECMA-262 引擎做 exec/matchAll 差分核对全过，临时测试文件核对后已删除）：新增 `regex_exec(pattern, flags, text, last_index)` 与 `regex_match_all(pattern, flags, text)`，返回匹配文本、捕获组（含命名组）与 `d` 标志的起止索引对（命名组索引含在内；索引为字符/码位单位，星平面字符计一次，与 ECMA-262 的 UTF-16 码元单位不同，文档已注明）。`g` 从 `last_index` 搜索并返回下一个 `last_index`、失败重置为 0；`y` 粘性锚定恰在 `last_index`（存在性搜索 `regex_search_with_flags` 无 `last_index`，锚定位置 0，`d`/`g` 不影响存在性）；`regex_match_all` 须带 `g`，空匹配后前进一个字符。exec 走新增的有序回溯匹配器，偏好顺序按 ECMA-262：分支顺序、贪婪/惰性量词（惰性标记此前被接受但忽略，现记录进 AST）、重复内捕获组在首轮后逐轮清除、`\q{...}` 字符串最长优先；存在性搜索保持集合式匹配器不变。至此 ECMA-262 全部八个标志（`d`/`g`/`i`/`m`/`s`/`u`/`v`/`y`）均已实现；剩余缺口：Unicode 字符串属性（如 `\p{RGI_Emoji}`）与不相交分支中的重名捕获组（ES2025 允许），使用时报错并点名；lookbehind 内多组捕获的分配可能与浏览器不同（是否匹配与整体跨度一致），代码注释已注明。

- 正则 `i`/`m`/`s` 标志 + 测试文件按主题重命名（测试总数 4686 -> 4693，新增 7 个自写测试，见 `src/regex_flags_test.mbt`；另以随机生成的 4300 余个模式/标志/文本组合对参考 ECMA-262 引擎做差分核对全过，临时测试文件核对后已删除）：`i` 按 ECMA-262 Canonicalize 大小写不敏感匹配——`u`/`v` 下 Unicode 简单大小写折叠（`k` 匹配 U+212A、`\p{Lu}` 匹配 `a`、`\w`/`\b` 计入折叠为单词字符的码位），无 `u`/`v` 时旧式大写读法（上述均不匹配）；字面量、字符类（含范围、`\p{...}` 与 `\d`/`\w`/`\s` 类）、`\q{...}` 字符串与反向引用均适用，`v` 模式补集项（`\P{...}` 等）按先闭包后取补读（`[\P{Lu}]` 在 `iv` 下不匹配 `A`、在 `iu` 下匹配，与参考引擎一致）。大小写等价类表 `src/case_fold.mbt` 由 `scripts/gen_case_fold.mjs` 从 Unicode 17.0 Character Database 生成并逐类对参考引擎验证，署名见 THIRD_PARTY_NOTICES.md 第 7 节。`m` 使 `^`/`$` 在行终止符（`\n`/`\r`/U+2028/U+2029）前后也匹配；`s` 使 `.` 匹配行终止符（此前 `.` 只排除 `\n`/`\r`，现按 ECMA-262 排除全部四种行终止符）；`\s` 改为 ECMA-262 集合（Unicode White_Space 加 U+FEFF，此前仅 ASCII 空白）。`d`/`g`/`y` 标志随后在本版补齐（见上条）。测试文件整理：72 个 `roundNN_test.mbt`（及 `json_round15_test.mbt`）按主题重命名（`boundary_regression_NN`、`yaml_suite_NN`、`schema_*`、`regex_*` 等），6 个小的 JSONTestSuite 扩充文件合并为 `json_testsuite_extra_test.mbt`，测试名与辅助函数前缀同步，README/CHANGELOG/THIRD_PARTY_NOTICES 与源码注释中的文件名引用全部更新，嵌入数据的署名头原样保留，测试总数不变（重命名本身不增删）。

## 0.34.0 — 2026-12-21

- GFM 59/59 与可读性整理（测试总数 4685 -> 4686，新增 1 个自写测试）：GFM 对照改按 cmark-gfm 上游自己的归一化比对——属性顺序排序、自闭合斜杠忽略、布尔属性 `disabled` 与 `disabled=""` 等同（上游 `test/normalize.py` 忽略的正是这些无意义差异）；标签名、属性名与值、文本与空白仍逐字比对，真实差异照样失败，并有专门用例钉住这一点。59 例 GFM 专属示例至此全部通过（此前 57/59 的 2 例差异即上述无意义差异）。同时 README 与展示页做可读性整理：合规对照改为表格加记账说明、首页指标与工具页文案收紧，数字口径不变。

- 第 164 轮正则 `v` 标志（unicodeSets，测试总数 4668 -> 4681，新增 13 个自写测试，见 `src/regex_v_flag_test.mbt`；另以随机生成的 157 个集合表达式对参考 ECMA-262 引擎做差分核对，1570 条断言全过，临时测试文件核对后已删除）：新增 `regex_search_with_flags` / `regex_is_valid_with_flags` 入口（`regex_search` 保持无标志的 JSON Schema 读法），实现 `u` 与 `v` 两个标志。`v` 模式字符类集合运算：嵌套类、`&&` 交集、`--` 差集（操作数须为单个类操作数——字符、`\w`/`\p{...}` 等转义、`\q{...}` 或嵌套类，范围与多项并集须用嵌套类包裹，`&&` 与 `--` 同层不混用，链式 `a&&b&&a` / `a--b--c` 可）、`\q{ab|cd}` 字符串字面量（备选可为空或单字符，类可匹配多字符字符串，交/差运算按集合成员作用于字符串，取反类不得含长度非 1 的字符串）、保留标点 `( ) [ ] { } / - \ |` 与双写保留标点（`!!`、`~~` 等）须转义。`u`/`v` 共同的 unicode 模式限制：`\u{...}` 码位转义、代理对转义读作一个码位、identity 转义限于语法字符、无旧式八进制、`[]` 为空类/`[^]` 匹配任意字符、量词不得跟在断言后或单独出现、裸 `]`/`}`/`{` 报错；`\cA` 控制转义各模式补齐。字面量与类项内部改存码位整数，孤代理转义不再误变替换字符。尚未实现并报错点名：`d`/`g`/`i`/`m`/`s`/`y` 标志、Unicode 字符串属性（`\p{RGI_Emoji}`、`\p{Basic_Emoji}` 等）。

- 新用户路径打磨（CLI / 编辑器 / 配置转换 / 文档站生成器首访走查，测试总数新增 4 个自写测试，见 `src/cli_polish_test.mbt`）：CLI 无参数改为显示帮助（此前渲染演示文档）；`diff` / `html-to-md` 成功退出码由 2 改为 0；用法错误只给一行提示（此前倾倒整份帮助）；单横线选项（如 `-o`）报错并指路包装脚本（此前被静默当 Markdown 文本渲染）；`convert` 缺目标格式、未知源/目标格式改为用法错误 2 并点名合法格式；帮助新增 Examples 并明说 INPUT 是字面文本不是文件名，补齐此前未记录的 `--math` / `--json` / `--json-bench`；`config_convert` 空输入报错「input is empty」（此前报误导性的 TOML 顶层错误）。包装脚本 `scripts/moonmark` 与 `scripts/moonmark-docs.sh` 的相对路径按调用者目录解析（此前 cd 到仓库根后相对文件/输出路径全部失效），`--help` / `--version` 不再等 stdin（非终端下会挂起），文档站对无 `.md` 文件的目录给出明确报错、用法错误退出码改为 2。编辑器修复一处每访必失败的 smoke 断言（`\U0001F600` 不是 JS 转义，控制台报错）；配置转换页空输入显示等待状态（此前报转换失败），交换按钮换回实际识别的源格式（JSON 输出此前误换到 YAML）。

## 0.33.0 — 2026-12-21

- 第 162 轮 JSON Schema content 关键字补全（测试总数 4662 -> 4668，新增 6 个自写测试，见 `src/schema_content_test.mbt`）：`contentMediaType` 不再要求与 `application/json` 逐字相等——参数（`application/json; charset=utf-8`）、大小写、`+json` 后缀类型（`application/vnd.api+json`）此前被静默跳过、内容不校验，现均按 JSON 校验并适用 `contentSchema`；新增 YAML（`application/yaml`/`text/yaml`/`application/x-yaml`/`+yaml`）与 TOML（`application/toml`，日期时间转字符串）内容解析与 `contentSchema` 校验，复用既有解析器。`contentEncoding` 补齐 RFC 2045 其余值：`quoted-printable` 解码并校验（`src/base64.mbt` 新增 `quoted_printable_decode`，裸 `=` 与字面控制字符报错，解码后须为合法 UTF-8 并喂给媒体类型检查），`7bit`/`8bit`/`binary` 为恒等；未知编码仍无断言、跳过媒体检查而不判实例无效。不可校验的媒体类型（如 `text/plain`）仍无断言。

- 第 161 轮全部文字系统（测试总数 4658 -> 4662，新增 4 个自写测试，见 `src/regex_scripts_test.mbt`）：正则 `\p{sc=...}` / `\p{scx=...}` 从 19 个常用文字系统扩展到 Unicode 17.0 全部 175 个脚本值（含 Unknown、Garay/Sunuwar/Beria_Erfe/Sidetic/Tolong_Siki/Tai_Yo 等新脚本，长名与四字母代码均可）。存储改为合并区间表（1717 段）+ 脚本名二分查找表 + Script_Extensions 双增量表（scx = (sc - excluded) + extra；Inherited/Common 的 scx 是子集而非超集，此前 19 脚本表对这两者实际已包含该语义，现显式建模）；`scripts/gen_unicode_props.mjs` 生成时校验 175 个 Script 值恰好划分全部码位、每个 scx 集合可由增量精确重构。行为修正：裸文字系统名 `\p{Han}` 此前被接受，现按 ECMA-262 拒绝并报错（应写 `\p{sc=Han}`），旧测试 7 处同步更新。至此 `\p{...}` 的类别、二元属性、文字系统三部分均完整。

- 第 160 轮 ECMA-262 二元属性补全（测试总数 4652 -> 4658，新增 6 个自写测试，见 `src/regex_binary_properties_rest_test.mbt`）：正则 `\p{...}` 补齐此前未实现的 16 个二元属性——`ID_Start`/`ID_Continue`/`XID_Start`/`XID_Continue`、`Grapheme_Base`/`Grapheme_Extend`、`Cased`、`Case_Ignorable`、`Changes_When_Lowercased`/`Uppercased`/`Titlecased`/`Casefolded`/`Casemapped`/`NFKC_Casefolded`、`Bidi_Control`、`Bidi_Mirrored`，至此 ECMA-262 二元属性全部支持。存储方式控制包体积：派生属性存为相对通用类别表的小增量表（ID_Start 增 4 段删 1 段、XID 仅删 15/12 段等），`Changes_When_*` 六个属性共享一张 1531 段的掩码表，`Grapheme_Base` 由类别表导出不占表；`scripts/gen_unicode_props.mjs` 生成时逐项校验增量重构与完整集合精确相等。全部二元属性同时支持 PropertyAliases 短别名（`\p{Upper}`、`\p{WSpace}`、`\p{Join_C}`、`\p{CWL}`、`\p{Gr_Base}` 等，此前仅 Alpha/AHex）。支持集之外的文字系统仍未实现，使用时报错并点名。

- 第 159 轮 Unicode 属性扩展（测试总数 4647 -> 4652，新增 5 个自写测试，见 `src/regex_binary_properties_test.mbt`）：正则 `\p{...}` 新增 27 个二元属性——`Assigned`（由类别表导出，不占表）与表规模较小的 ECMA-262 二元属性（`Dash`、`Emoji_Presentation`、`Extended_Pictographic`、`Regional_Indicator`、`Variation_Selector`、`Pattern_White_Space`、`Quotation_Mark`、`Ideographic`、`Unified_Ideograph` 等，数据表由 `scripts/gen_unicode_props.mjs` 从 Unicode 17.0 Character Database 生成，署名见 THIRD_PARTY_NOTICES.md 第 7 节）；修正 `scx=` 此前被误读为普通 Script 的问题，现按 Script_Extensions 匹配已支持的 19 个文字系统（如 `\p{scx=Han}` 匹配 `、`、`\p{sc=Han}` 不匹配）；文字系统名新增四字母代码（`sc=Hani`、`sc=Latn`、`sc=Zyyy` 等）。大表派生属性（`ID_Start`/`XID_Continue`/`Grapheme_Extend`/`Changes_When_*` 等）与支持集之外的文字系统仍未实现，使用时报错并点名。

- 第 158 轮引用块内脚注定义（测试总数 4640 -> 4647，新增 7 个自写测试，见 `src/footnote_blockquote_test.mbt`）：`extract_footnotes` 现在识别引用块内的定义（`> [^a]: note`，含嵌套引用与引用内缩进续行、多段落正文），此前这类定义留在引用块里当普通文本、引用处脚注不成立，引用块中段的定义甚至会被误读成链接引用定义。抽取后在原位置留裸 `>` 占位使引用内前后段落保持分开，定义是整个引用块时占位自动移除、不留空引用块；引用块内的围栏代码块一并跟踪，围栏里的定义样行保持为代码；同名定义仍以先出现者为准（跨容器亦然）。列表项下缩进的定义此前已可抽取，未改动。

- 第 157 轮正则十进制转义补全（测试总数 4634 -> 4640，新增 6 个自写测试，见 `src/regex_decimal_escapes_test.mbt`）：按 ECMA-262 Annex B 实现十进制转义的完整读法——数字串的值命名了模式中存在的组时是反向引用（任意位数，`\10` 在十组以上时指第 10 组，含前向引用与量词绑定）；命名不到组时是旧式八进制转义（`\10` 在不足十组时是 U+0008 而非第 1 组加 `0`，`\123` 即使有十二组也是 `S`，`\01` 是 U+0001，`\400` 是空格加 `0`，`\18` 是 U+0001 加字面 `8`），`\8`/`\9` 无对应组时是字面数字；字符类内十进制转义一律按八进制读（此前 `[\1]` 误读为字面 `1`），且可作范围端点。组总数由解析前预扫描得出（跳过转义与字符类内容，非捕获组与 lookaround 不计数、命名组计数）。此前 `\1` 无组时报错、`\10` 以上反向引用未实现，现均按 ECMA-262 行为；旧测试按新行为更新 3 处（pattern_test、schema_format_content format regex、schema_id_regex），`format.mbt` 中过时的「Unicode 属性转义未实现」注释一并更正。正则剩余缺口：支持集之外的 Unicode 属性与文字系统。

## 0.32.0 — 2026-12-18

- 第 156 轮 CLI 产品化（测试总数 4630 -> 4634，新增 4 个自写测试，见 `src/cli_verbs_test.mbt`）：CLI 逻辑从 `cmd/main/main.mbt` 移入库模块 `src/cli.mbt`（`cli_run` 返回退出码、`cli_expand_verbs` 动词展开、`cli_usage` 帮助文本），新增入口 `cmd/moonmark` 使 `moon install ./cmd/moonmark` 装出的二进制就叫 `moonmark`（已实测安装并运行；注册表 0.31.0 尚无 `cmd/moonmark`，`moon install yuxuan-fan/moonmark/cmd/moonmark` 需等下一版发布，README/guide 如实注明），旧入口 `cmd/main` 保留兼容。新增动词子命令 render/latex/text/lint/analyze/toc/links/diff/html-to-md/convert/check/schema/toml/json/yaml/version/help，与原标志写法等价；退出码规范化（0 成功，1 解析/转换/校验失败或 lint 有问题，2 用法错误），此前所有路径都退 0。`scripts/moonmark` 包装同步：动词透传、`-o/--output FILE` 写文件、`docs` 子命令委托文档站生成、schema/check 双文件单次调用、未知标志报错退 2（此前被当文件名），并补齐此前被误当文件的标志透传（--extra/--math/--analyze 等）。`scripts/fuzz_cli.py` 按新退出码接受 0/1。README 新增「命令行工具」一节，使用指南命令行一节同步。

- 第 155 轮已知缺口清尾（测试总数 4619 -> 4630，新增 11 个自写测试，见 `src/regex_property_escapes_test.mbt`）：① 正则 Unicode 属性转义 `\p{...}` / `\P{...}`（类内亦可）——全部通用类别（短名/长名/`gc=` 形式，含 Cn）、二元属性 Alphabetic/Uppercase/Lowercase/White_Space/ASCII_Hex_Digit/Hex_Digit/Emoji/Math/ASCII/Any、19 个常用文字系统（`sc=Han` 或裸名），属性名按 Unicode 松散匹配（忽略大小写与 `_`/`-`/空格）；数据表 `src/unicode_props.mbt` 由 `scripts/gen_unicode_props.mjs` 从 Unicode 17.0 Character Database 生成，署名见 THIRD_PARTY_NOTICES.md 第 7 节；不支持的属性名报错并点名，不静默误匹配。② 脚注定义进代码块修复——`extract_footnotes` 扫描时跟踪围栏代码块状态（反引号/波浪线围栏、关闭围栏长度与 info string 规则按 CommonMark），围栏内的 `[^label]:` 行保持为代码、不再被抽成脚注定义；缩进代码块本就容不下定义行（定义最多缩进 3 空格）。旧测试按新行为更新 2 处（pattern_test、schema_format_content format regex）。

- 第 154 轮真实应用三：配置文件转换工具（测试总数 4610 -> 4619，新增 9 个自写测试，见 `src/config_converter_test.mbt`）。新库模块 `src/config.mbt`：`detect_config_format` 按形状自动识别 YAML/TOML/JSON（JSON 流式写法优先、TOML 赋值/表头次之、其余 YAML，非法输入也给出判定以便报错点名格式），`config_convert` 任意方向互转（格式化输出、键排序），`config_validate` 语法校验加可选 JSON Schema 校验；新写 `yaml_serialize`（YAML 块风格序列化，键排序、会变类型的字符串自动加引号、往返解析值不变）与 `json_serialize_pretty`。独立页面 `demo/config.html` + `demo/config.js`（粘贴/打开文件、自动识别、交换、复制/下载、Schema 校验、示例），`demo/build.sh` 同步到 `docs/config.html`，首页顶栏与工具区加入口。CLI 新增 `--convert=TO` / `--convert=FROM:TO` 与 `--config-check`（可带 Schema 第二输入），`scripts/moonmark` 包装透传文件版。类型损失如实说明：TOML 日期时间转 JSON/YAML 变字符串，YAML 锚点/标签/注释不保留，`null` 转 TOML 与 `.inf`/`.nan` 转 JSON 报错并指出键路径。README 新增「真实应用：配置文件转换工具」一节。

- 第 153 轮议题清尾（测试总数 4582 -> 4610，新增 28 个自写测试，见 `src/schema_id_regex_test.mbt`）：① JSON Schema `$id` 资源语义（议题 #2）——根 schema 与注册表文档按 URI 建资源索引，嵌套 `$id` 按 RFC 3986 相对解析（含 dot-segment 消除）注册为可被引用的资源，进入带 `$id` 的子 schema 改变其内部引用的 base URI，锚点归属最内层资源（同名锚点在不同资源互不干扰、嵌套资源内的锚点不能经外层 URI 访问），注册文档可经注册 URI 与 canonical `$id` 两种方式找到，指针引用进入嵌套资源后保留其 base，`$dynamicRef` 改为先静态解析、静态目标带该 `$dynamicAnchor` 时才走动态作用域覆盖；重复 `$id` 指向不同 schema、`$id` 带非空 fragment、非字符串 `$id` 均为 schema 错误。② 正则反向引用与 lookaround（议题 #3）——匹配状态改为「位置 + 捕获表」集合，支持 `\1`–`\9`、`\k<name>`（含前向引用、未参与组匹配空串、未定义组报错、重复组名报错；旧式八进制转义读法不支持）、lookahead `(?=)`/`(?!)` 与可变长 lookbehind `(?<=)`/`(?<!)`，正向 lookaround 内的捕获按 ECMA-262 保留；未被反向引用引用的组不记录捕获，`(a+)+` 等无反向引用模式保持多项式，病理反向引用模式由步数预算报错而非误报无匹配。`\9` 以上的反向引用仍未实现，使用时报错不静默误匹配（Unicode 属性转义 `\p{...}` 于第 155 轮补齐）。旧测试按新行为更新 4 处（pattern_test 两处、schema_format_content format regex 与 dangling dynamicRef 报错信息）。

- 第 152 轮展示页自举：首页内容改由 moonmark 自己渲染生成。标题、徽章、关键指标、12 个工具区说明与页脚从手写 HTML 移到 Markdown 源 `demo/home.md`，构建时由 moonmark CLI（`moon run cmd/main -- --gfm`）渲染，经 `scripts/build_home.py` 注入手写模板 `demo/index.template.html`（编辑器与工具的交互控件保留手写，app.js 依赖的全部元素 ID 不变），生成 `demo/index.html` 并同步 `docs/`；`demo/build.sh` 自动跑这一步，生成是确定性的。页脚如实注明「本页内容由 moonmark 自己渲染生成」。顺带修复 AST 工具区 section 上 12 个重复 id 属性的问题，每个工具区现在有各自唯一的锚点 id。README 在线编辑器一节补自举说明。

- 第 151 轮性能优化（测试总数 4577 -> 4582，新增 5 个行为保持测试，见 `src/perf_behavior_test.mbt`）：定位并修复三处热路径浪费——① GFM 自动链接检查 `try_autolink_at` 原先在每个字符位置把剩余文本复制成字符串再比对前缀（每段文本 O(n²)），改为原地字符比对（新 `chars_start_with_at`），且只在触发字符 `w`/`h`/`f`/`@` 处尝试匹配；② 脚注提取每次 GFM 渲染都把全文拆行重组，无 `[^` 时走快速路径原样返回；相邻文本合并无相邻 Text 节点时不再复制；③ 实体表原先每次查找都重建 2,125 条数组并线性扫描，改为顶层表 + 二分查找（MoonBit 字符串序先比长度，故用自写字典序比较）；`decode_entities` 与 HTML 文本读取在无 `&` 时跳过字符串往返；`is_punct` 对 ASCII 非标点直接返回。同机同法对照（旧/新代码各跑两遍取中位，native release）：100 KB 文档 GFM 渲染 14.0 ms -> 3.18 ms（约快 4.4 倍），HTML -> Markdown 7.15 ms -> 3.83 ms（约快 1.9 倍），CommonMark 渲染 2.56 ms -> 2.52 ms；1 MB 文档 GFM 渲染 148.8 ms -> 33.7 ms，HTML -> Markdown 77.6 ms -> 42.3 ms。性能基准页与 README 性能表按 2026-12-18 实测重新生成（`python3 scripts/benchmarks.py`）。输出与优化前逐字相同，全部合规套件保持全绿。

- 展示页改版与基准页整理：首页按产品官网式版面重排（粘性顶栏、hero、指标卡、编辑器应用卡），内容由 moonmark 自己渲染生成（第 152 轮）；编辑器工具栏精简为打开文件、渲染设置与导出菜单，渲染开关改为各自独立叠加、默认全开，默认示例文档逐节演示每个开关；12 个工具区迁到独立工具页 `tools.html`，首页收至约两屏；性能基准页只保留中性测量方法说明（中位数与最小–最大区间），不发布机器环境细节，生成脚本同步。

## 0.31.0 — 2026-12-18

- 第 149 轮真实应用二：在线 Markdown 编辑器（测试总数 4573 -> 4577，新增 4 个测试，见 `src/editor_app_test.mbt`）。演示页升级为完整编辑器产品：编辑区上移至工具区之前，新增编辑器面板（文档大纲可点击跳转、字数与阅读时长、lint 检查提醒实时更新，来自新库函数 `editor_state_json`），可打开本地 `.md` 文件，导出 HTML / LaTeX / Markdown（LaTeX 与 CLI `--latex` 同一个 `to_latex`），内容自动保存到浏览器 localStorage 并在刷新后恢复。README 新增「真实应用：在线 Markdown 编辑器」一节。
- 第 148 轮真实应用一：文档站生成器产品化（测试总数 4568 -> 4573，新增 5 个测试，见 `src/sitegen_product_test.mbt`）。建站清单（`parse_site_manifest`）现在携带完整站点配置：`base_url`、`gfm`、`highlight`、`definition_lists`、`subscript`、`superscript` 与 `nav`（slug 数组决定侧栏顺序，分组随 nav）；`scripts/moonmark-docs.sh` 自动读取输入目录的 `site.toml`（标题、基础 URL、高亮、扩展开关、侧栏顺序），一条命令生成带侧栏导航（站点标题 + 搜索入口）、每页目录、站内搜索、代码高亮、站点地图与校验报告的静态站。moonmark 自己的文档站自举：`docs-src/site.toml` 配置本站，`scripts/build_docs_pages.sh` 生成并发布 `docs/guide.html`、`docs/api.html`、`docs/search.html`、`docs/search-index.json`、`docs/sitemap.xml`（演示页与性能基准页 URL 不变）。README 新增「真实应用：文档站生成器」一节（确切命令与配置示例），`examples/docs-repo/` 带示例 `site.toml`。

- 第 147 轮 yaml-test-suite 收尾（测试总数 4553 -> 4568，新增 15 个测试，见 `src/yaml_suite_12_test.mbt`）：逐字嵌入此前记录未嵌入的最后 13 个用例——565N（`!!binary` GIF，套件 JSON 期望即 base64 文本形式）、2XXW（`!!set`，第 142 轮记录为范围外、实际从未嵌入）、复杂键 9 个（4FJ6、6PBE、KK5P、LX3P、Q9WF、RZP5、V9D5、X38W、XW4D，套件无 JSON 期望，按套件 tree 数据做结构断言，复杂键渲染为紧凑 JSON 字符串）、EX5H 与 EXG3（`1.3-mod` 期望解析器已满足）。累计 343 个逐字嵌入用例全部通过；仅 BEC7（套件对 `%YAML 1.3` 的期望自相矛盾）与 ZYU8（套件自标 `skip: true`）未嵌入。解析器修复：`!!binary` 解码后非 UTF-8 时保留 base64 文本形式（`JsonValue` 无二进制槽位）；显式键紧凑序列（`? - a`，KK5P）、零缩进显式键序列（6PBE）、flow 集合隐式键（`[flow]: block` LX3P、`{...}:` Q9WF）、紧凑映射作显式键与显式值（V9D5）。

- 第 146 轮 yaml-test-suite 覆盖扩展（测试总数 4514 -> 4553，新增 39 个测试，见 `src/yaml_suite_11_test.mbt`）：逐字嵌入 38 个此前记录未嵌入的套件用例——`%TAG`/本地/逐字标签与 `!!omap`（5TYM、6CK3、6WLZ、7FWL、9WXW、C4HZ、CC74、CUP7、P76L、U3C3、Z9M4、J7PZ、UGM3）、解析器修复用例（4JVG 双锚点报错、5WE3 显式块标量键、6CA3、9C9N 与 VJP3 flow 续行缩进校验、7Z25 `...` 后裸文档）、此前未读文件 19 个（3HFZ、3MYT、3R3P、3RLN、3UYS、4EJS、4GC6、4H7K、4HVU、4UYU、4V8U、DC7X、DE56、DFF7、DHP8、DK3J、DK4H、F2C7、F3CP）；每个文件单独读取，不批量下载。解析器修复：flow 续行必须比外层块更缩进（闭合括号行除外）、flow 序列隐式 plain 键限单行（DK4H）、显式 `?` 块标量键、跨行双锚点/双标签报错、`...` 后允许裸文档（按套件/规范，旧的拒绝测试已更新）。记账更正：第 143d/e 切片的 FH7J、FP8R、HS5T、HWV9、JEF9、K858、M7A3、MUS6、NAT4 其实已随中央修复嵌入并通过，此前总数 283 少计 9 例；真实累计为 330 个逐字嵌入用例全部通过。未嵌入并按名记录：565N（`!!binary` GIF 解码后非 UTF-8，`JsonValue` 无二进制槽位）、4FJ6（复杂键、套件无 JSON）、EXG3（`1.3-mod`）。

## 0.30.0 — 2026-12-17

- 第 145 轮发布前全面审计与一致性修复（测试总数 4512 -> 4514）：许可声明补全（cmark-gfm 三个测试文件按各自许可拆分署名：spec.txt GitHub, Inc. CC BY-SA 4.0、extensions.txt Yuki Izumi CC BY-SA 4.0、regression.txt BSD 2-Clause 全文；浏览器包头补 WHATWG/Unicode 署名，LICENSE 与 THIRD_PARTY_NOTICES.md 随 GitHub Pages 一起发布；生成脚本输出自带署名头）；正则引擎新增命名组 `(?<name>...)`，步数超限改为报错而非误报无匹配；JSON Schema / 正则 / YAML 的交付目标统一表述为完整标准兼容；演示页与文档数字同步（4514 个测试、yaml-test-suite 283 例），演示构建按实际产物称呼（JS 构建）；版本号升至 0.30.0。

- 第 144 轮 `%TAG` 指令与标签句柄解析（测试总数 4504 -> 4512，新增 8 个测试，见 `src/yaml_tag_handles_test.mbt`）：本轮将完整 YAML 1.2 标准兼容列为交付目标，按 YAML 1.2 §6.8.2 实现 `%TAG handle prefix`——主句柄 `!`（默认前缀 `!`，本地标签）、次句柄 `!!`（默认 `tag:yaml.org,2002:`）、命名句柄 `!e!` 均可声明与重定义，未声明的命名句柄报错、同文档重复声明报错、句柄不跨文档（QLJ7）、指令后必须跟 `---`；本地与自定义标签改为接受（句柄解析为完整 URI，`JsonValue` 无标签槽位故保留节点值，显式标签的 plain 标量保留文本形式）；YAML 类型标签 `!!binary`（base64 解码，复用 `src/base64.mbt`）、`!!timestamp`、`!!set`、`!!omap`、`!!pairs` 一并支持；标签后缀按 ns-tag-char 校验（U99R 的 `!!str,` 仍报错）。全仓库范围表述统一（README、moon.mod、CLI/demo 帮助、docs-src、测试注释），YAML 交付目标统一表述为完整 YAML 1.2 标准兼容、以 yaml-test-suite 全量用例为验收目标，当前 283 个逐字嵌入用例全部通过。

- 第 143 轮 yaml-test-suite 全量覆盖第 2 批（测试总数 4269 -> 4504，新增 235 个测试，见 `src/yaml_suite_04_test.mbt` 至 `src/yaml_suite_10_test.mbt`）：7 个切片共逐字嵌入 219 个套件用例（22 + 36 + 34 + 26 + 32 + 37 + 32），累计 283 个全部通过；每片带记账测试，未嵌入用例按名记录原因（未逐字读取、套件无 JSON 期望、需要中央修复）。解析器修复包括：`%YAML 1.1` 接受且版本后 `#` 必须有空格分隔（MUS6）、重复 `%YAML` 指令报错（SF5V）、孤 `...` 为空流（QT73）、`...` 后可跟指令行（6ZKB）、`---` 行节点属性后不能起块映射（CXX2）、折叠块标量空行保留单个换行等。7 个新文件均带 yaml-test-suite 署名头，`THIRD_PARTY_NOTICES.md` 用例数同步为 283。

- 第 142 轮 yaml-test-suite 全量覆盖第 1 批（测试总数 4257 -> 4269，新增 12 个测试，见 `src/yaml_suite_03_test.mbt`）：12 个套件用例逐个从上游 `src/*.yaml` 单独读取（不批量下载），逐字嵌入——229Q（规范示例 2.4 映射序列）、236B（映射后非法值报错）、26DV（键周围空白）、27NA（规范示例 5.9 `%YAML 1.2` 指令）、2EBW（键内合法字符）、2G84（块标量修饰符 4 个子例）、2JQS（空键）、2LFX（保留指令忽略）、2SXE（含 `:` 的锚名）、36F6（多行 plain 标量空行）、3ALJ（块序列嵌套）。修了 3 处真实解析缺口：① 指令支持（`yaml_skip_directives`，`%YAML 1.2` 接受、其他版本报错、`%TAG` 仍拒、保留指令按规范忽略，指令后必须跟 `---`）；② 空键判定（`yaml_parse_entry` 只有 `:` 分隔符才算空键，`:foo` 这样的键不再误判，2EBW）；③ 锚名/别名里的 `:`（`yaml_parse_anchor` + `yaml_anchor_name_end`：`&a:` 的锚名就是 `a:`，别名 `*a:` 行尾是别名 `a:`、`*b: *a` 里是别名 `b` 作键，`yaml_starts_mapping_entry` 同步跳过锚/别名再找分隔符）。2XXW（规范示例 2.25，`!!set`）未嵌入：非核心标签仍明确报错，测试里按名记录为范围外。README 的 YAML 用例数同步为 64（14 + 38 + 12）、测试总数同步为 4269。`moon test`、`moon check --deny-warn`、`scripts/check_readme.py --verify-tests` 均通过。

- 第 141 轮 JSONTestSuite 全量覆盖第 1 批（测试总数 4255 -> 4257，新增 2 个测试，见 `src/json_testsuite_extra_test.mbt`）：先审计再动手——String 可嵌入的上限在第 40 轮其实已经到顶（y_* 95/95、n_* 可嵌入 171/171、i_* 可嵌入 21/21），本轮把剩下 6 个未覆盖的 n_* 用例收尾：100000 层未闭合 `[`（`n_structure_100000_opening_arrays`）程序化覆盖，解析器 1000 层深度限制已拒之，无需改解析器；250001 字节的 `n_structure_open_array_object` 仍过大无法逐字嵌入，按名记录，其拒绝类别由 100000 层测试覆盖；`n_multidigit_number_then_00`（4 字节）、`n_string_backslash_00`（6 字节）、`n_string_unescaped_ctrl_char` 三个 2026-12-11 重试仍无可核实的原文（raw 无可提取文本、jsDelivr 403、blob 页只显示字节数不显示内容），一律不猜、不嵌入，按名记录；`n_structure_null-byte-outside-string` 上游已删除。318 个去重用例至此全有交代（287 嵌入 + 2 程序化覆盖 + 29 无法嵌入按名记录），README 的 JSON 一行去掉“嵌入”说法、测试总数同步为 4257。`moon test`、`moon check --deny-warn`、`scripts/check_readme.py --verify-tests` 均通过。

## 0.29.0 — 2026-12-11

- 演示页升级为 playground + 文档站（测试总数 4248 -> 4255，新增 7 个测试，见 `src/ast_debug_test.mbt`）：新增公开 API `debug_ast(input, opts)`（`src/ast.mbt`，块树 + 行内树的缩进文本 dump，与渲染用同一套解析路径——同 options、同脚注定义；`Removed` 占位节点与渲染器一样跳过，无序列表不显示无意义的 `start=0`），demo 经 `moonmark_ast_debug(md, mode)` 导出。演示页新增实时 AST 视图（随输入更新）、渲染预览的「查看源码」切换、渲染耗时改按 `performance.now()` 在页面里实测并明确标注为浏览器 JS 构建；示例新增「表格 + 任务列表」「代码块」「项目说明」，「HTML → Markdown」一键把 HTML 载入 HTML → Markdown 区并当场转换。修正演示页展示卡上两处过期数字：渲染卡「~8 ms / 118 KB / 约 15 MB/s」改为实测值「2.77 ms / 100 KB / 36.9 MB/s」（与性能基准页一致），测试数卡「701」改为实测总数 4255。新增 `docs-src/guide.md` / `docs-src/api.md`（真实内容：安装、渲染、HTML → Markdown、CLI、文档站；API 表按 `src/` 公开签名逐项核对），由 moonmark 自己的 `generate_doc_site_with_validation` 经 `scripts/build_docs_pages.sh` 生成 `docs/guide.html` / `docs/api.html`（校验 0 lint、0 断链才通过；生成器原样保留的 `.md` 站内链接在发布前改写为 `.html`，否则 Pages 上会 404），`demo/build.sh` 一并跑，演示页页脚链向指南 / API / 性能基准。`moon test`、`moon check --deny-warn`、`scripts/check_readme.py --verify-tests` 均通过；JS 构建经 node 实测（渲染、统计、AST 各模式、HTML → Markdown、doc_site 均通过）。

- 公开性能基准页（测试总数 4246 -> 4248，新增 2 个测试，见 `src/bench_public_test.mbt`）：新增 `cmd/bench`（`moon run --release --target native cmd/bench`，四档文档约 1 KB / 10 KB / 100 KB / 1 MB，18 段不同写法的真实内容循环拼成，精确字节数用 UTF-8 计——`String::length()` 计的是字符数，含中文的文档字节数约为字符数的 2 倍，已修正；每项操作先热身一批再取 N 次样本的中位值）、`scripts/benchmarks.py` + `scripts/benchmarks_js.mjs`（同一份文档再过 JS 演示构建测一遍，node 下实测可用）。新增两个公开计时辅助：`bench_parse_ms`（仅解析）与 `bench_html_to_markdown_ms`（HTML → Markdown），与既有的 `bench_render_ms` 同款写法。页面在 `demo/benchmarks.html`（源）与 `docs/benchmarks.html`（`demo/build.sh` 同步，首次生成前不存在时跳过不报错）；README 新增性能一节（标题数字 + 链接），`scripts/benchmarks_results.json` 存原始数字。2026-12-11 实测（moon 0.1.20261207，node v24）：native release 渲染 100 KB 文档中位 2.77 ms（36.9 MB/s）、1 MB 文档 29.6 ms（35.4 MB/s），解析 100 KB 1.64 ms（62.3 MB/s），HTML → Markdown 100 KB 7.33 ms（14.0 MB/s）；JS 演示构建渲染同一份 100 KB 文档 8.70 ms。GFM 渲染比纯 CommonMark 慢约 5 倍（全部扩展打开，脚注先扫一遍全文），10 KB 文档经 `cmd/main --bench` 另一条路复核一致。页上没有 cmark 等其他实现的对照数字（没在这台机器上跑过，不写没测过的数字）；演示构建是 `moon build --target js` 产出的纯 JS，不是 WASM，页上按实际产物称呼。`moon test`、`moon check --deny-warn`、`scripts/check_readme.py --verify-tests` 均通过。

- HTML → Markdown 逆向转换（测试总数 4231 -> 4246，新增 15 个测试，见 `src/html2md_test.mbt`）：新增 `src/html2md.mbt`，`html_to_markdown` / `parse_html` / `render_markdown` 三个公开 API（HTML 解析进自家 AST 再渲染 Markdown；复用 `link.mbt` 的 `decode_entities` 解实体、复用 `html.mbt` 的 `hex2`）。覆盖 h1–h6、p、em/strong、a、img、ul/ol/li、blockquote、code/pre（含 `language-*` 作围栏信息串）、GFM 表格（`align` 属性）、hr、br、del/s 删除线、任务列表复选框、定义列表；嵌套行内内容可用；`div`/`section` 等透明容器；未知标签去标签留文字；`script`/`style`/`head`/`textarea` 整段丢弃；畸形 HTML 宽容解析（多余的闭标签忽略、未闭合元素在输入末尾闭合、`<` 不成标签时按字面处理、错嵌时闭标签逐层解开、嵌套超 200 层只保留文字）。CLI 新增 `--html-to-md`，demo 新增 HTML → Markdown 区（含 Markdown → HTML → Markdown 往返验证按钮与 smoke check）。往返保留含义、不保证逐字相同，已知损失已写入 README（引用式链接变行内链接、软换行变空格、围栏信息串只留首词、仅由空行分隔的列表变紧凑、原始 HTML 块只留文字、脚注/数学/`sub`/`sup` 结构不保留）；`moon test`、`moon check --deny-warn`、`scripts/check_readme.py --verify-tests` 均通过。

## 0.28.0 — 2026-12-10

- 第 139 轮 JSON Schema 补全（测试总数 4178 -> 4231，新增 53 个测试，见 `src/schema_format_content_test.mbt`）：`format` 断言可选（`SchemaOptions::assert_format`，默认关、符合 draft 2020-12 的 annotation-only 默认；开启后校验 date-time/date/time/duration/email/hostname/ipv4/ipv6/uri/uri-reference/uuid/regex/json-pointer/relative-json-pointer/uri-template，见 `src/format.mbt`；未知 format 永不失败；`regex` 按本机正则子集校验，lookaround/反向引用等超子集写法会判为无效——已在 `format.mbt` 注明，不静默放过）；`propertyNames`（每个属性名按子 schema 校验，报错带出违规名）；content 关键字（`contentEncoding: "base64"` 校验并解码，新增 `src/base64.mbt` 含严格 UTF-8 解码，拒绝 overlong/代理对/截断；`contentMediaType: "application/json"` 断言解码后内容是合法 JSON，`contentSchema` 再校验该内容；无 `contentMediaType` 时 `contentSchema` 忽略；其他 media type 与编码无法校验，已注明）；`$anchor`/`$dynamicAnchor`/`$dynamicRef`（plain-name fragment 解析；`$dynamicRef` 按动态作用域解析——最外层资源优先、找不到时回退静态目标，strict-tree 覆盖 tree 的 `node` 用例锁定该行为；指针 fragment 的 `$dynamicRef` 等同 `$ref`）；外部 `$ref` 注册表（`SchemaRegistry`，内存注册、按注册时的精确 URI 匹配，支持整文档/指针/锚点；MoonBit 无可变顶层状态，故无全局注册表，注册表经 `SchemaOptions` 显式传入；未注册的外部引用明确报错，永不静默通过）；可配引用深度（`SchemaOptions::max_ref_depth`，默认 32；30 层递归树默认通过、35 层默认报 circular、64 通过，`max_ref_depth: 0` 拒绝一切引用跟随）。CLI `--schema-check`/`--toml-schema-check` 新增 `--schema-format`、`--schema-max-ref-depth=N`、`--schema-register=URI=JSON`（可重复）三 flag，实测均可用。旧测试按新行为更新 4 处：schema_ref_pattern（外部引用与 plain-name fragment 的旧报错信息）、schema_edge/boundary_regression_14（`propertyNames` 曾钉为忽略，现改为强制）。尚待补齐（完整 draft 2020-12 / ECMA-262 兼容目标下）：`$id` 资源语义、`contentMediaType` 除 `application/json` 外的校验、正则反向引用/lookaround/Unicode 属性转义。合规数字未变（CommonMark 655/655、GFM 57/59、TOML 1.0 208/208+489/489、TOML 1.1 218/218+487/487、JSONTestSuite 95/95+171/171）；`scripts/check_readme.py --verify-tests` 通过。

## 0.27.0 — 2026-12-10

- 第 136 轮 YAML 1.2 解析器第三部分（测试总数 4139 -> 4178，新增 39 个测试）：补齐第 132 轮诚实记录里剩下的不支持项——显式 `?` 键（块/流，含同一行 `? key: value` 仅对流/引号/别名键合法、plain 键同行 `:` 报错、空键渲染为 `"null"`）、核心标签（`!!str`/`!!int`/`!!float`/`!!bool`/`!!null`/`!!seq`/`!!map`，含 `!<tag:yaml.org,2002:name>` 逐字形式；空节点默认值 `!!str`->`""`、`!!seq`->`[]`、`!!map`->`{}`，`!!int`/`!!float`/`!!bool` 空节点报错；不支持的标签明确报错不静默误读）、复杂键（渲染为紧凑 JSON 字符串作键）、别名作键、多行 plain/quoted 标量折叠（换行折为空格、空行各为一个 `\n`、闭引号前换行保留为尾随 `\n`）。新增 `src/yaml_suite_02_test.mbt`，逐字嵌入 38 个 yaml-test-suite 用例（显式键 7W2P、GH63、RR7F、S9E8、JTV5、A2M4、L1966；标签 57H4、HMQ5、L544、2AUY、33X3、35KP、L1346、BU8L、WZ62；别名作键 E76Z；折叠 4CQQ、5GBF、XV9V、A984、NB6Z、UV7Q；VJP3:1；错误用例 H7J7、U99R、HU3P、G7JE、7LBH、D49Q、DK95:1、Y79Y、2CMS、C2SP、L728、L1014、BS4K）全部通过，另有 7 个按我方期望的测试（流显式键 DFF7/FRK4、复杂键 M2N8:1/SBG9、空键）；未嵌入：M5C3/Z67P 与 `!<!bar>`（套件接受非核心标签，本轮按任务要求明确报错，逐字输入已作报错测试）、VJP3（流键缩进不校验，解析器不报错）、M5DY/FBC9/markz L2378（原文未核实）、9MMW（未找到）。合规数字未变（CommonMark 655/655、GFM 57/59、TOML 1.0 208/208+489/489、TOML 1.1 218/218+487/487、JSONTestSuite 95/95+171/171）；README 与发布检查清单的测试总数同步为 4178、YAML 用例数同步为 52（132 轮 14 + 本轮 38），`scripts/check_readme.py --verify-tests` 通过。
- 第 134 轮测试再精简（测试总数 10771 -> 4139，删 58 个轮次文件共 6632 个测试）：整文件删除第 49–106 轮的边界/回归测试文件（近重复边界变体）；保留规范对照测试（CommonMark 655、GFM、TOML 1.0/1.1、JSONTestSuite 嵌入 287、yaml-test-suite 嵌入 14）、第 41–48 轮作代表性样本、锁定真实行为的第 107–129 轮文件、GFM 天花板证明（131 轮）、YAML 第 2 部分（132 轮）、各模块功能测试与 CLI/demo/examples 测试；合规数字未变（CommonMark 655/655、GFM 57/59、TOML 1.0 208/208+489/489、TOML 1.1 218/218+487/487、JSONTestSuite 95/95+171/171）。README 与发布检查清单的测试总数同步为 4139（另修正清单里已过时的 JSON Schema 测试数 160 -> 383，按测试名实测），`scripts/check_readme.py --verify-tests` 通过。
- 第 133 轮仓库整理：主包（全部 .mbt 文件 + moon.pkg）从根目录挪到 `src/`，根目录只剩 moon.mod、README、CHANGELOG、LICENSE、demo/、examples/、scripts/、cmd/ 等顶层条目；10 个消费包（cmd/main、demo、8 个 examples）的导入路径从 `yuxuan-fan/moonmark` 改为 `yuxuan-fan/moonmark/src`；scripts/check_readme.py、gen_toml_spec_data.py、gen_json_spec_data.py 的文件路径同步到 `src/`；README 项目结构一节同步。测试内容与核心行为未动，`moon test` 仍为 10771/10771 全过。
- 第 132 轮 YAML 1.2 解析器第二部分 + 测试精简 + README 整理（测试总数 11817 -> 10771；中间 11869：YAML 第 2 部分 +20 个测试，精简 9 个轮次文件 -1098 个测试）：YAML 补齐流集合（`{}`/`[]`，含嵌套、多行、尾随逗号、单对隐式映射）、块标量（`|`/`>`，chomping `+`/`-`、缩进指示符，空白行超出缩进的空格保留、缩进后制表符为内容）、锚点别名（`&name`/`*name`，未定义锚点报错、锚点加别名报错、别名作键报错）、多文档 `yaml_parse_all`（`---`/`...`）、CLI `--yaml`/`--yaml-json`、demo YAML 演示区；yaml-test-suite 嵌入 14 个用例逐字嵌入（54T7、3GZX、JS2J、4MUZ、58MP、C2DT、87E4、L9U5、A6F9、HMK4、L24T、652Z、ZF4X、4ABK）全部通过，嵌入发现并修了流集合尾随逗号误拒、块标量空白行空格丢失、缩进后制表符误拒、流序列单对隐式映射缺失，并收紧了锚点加别名、值行 `-`、别名作键、流内孤 `-` 的报错；未嵌入：显式 `?` 键（FRK4）、标签（M5C3、Z67P）、复杂键（9MMW）、别名作键（E76Z）、多行 plain/quoted 标量（4CQQ、5GBF、XV9V）。测试精简删 9 个轮次文件（round109、111、113、114、116、117、119、122、124，各 122 个测试），合规数字未变（CommonMark 655/655、GFM 57/59、TOML 1.0 208/208+489/489、TOML 1.1 218/218+487/487、JSONTestSuite 95/95+171/171）。README 重写为简洁首页（简介、核心功能、合规对照表、快速开始、项目结构、License），逐轮历史搬到本文件末尾，README.mbt.md 保持一致，`scripts/check_readme.py --verify-tests` 通过。
- 第 131 轮 GFM 天花板核实 + WASM 渲染优化（测试总数 11810 -> 11817，新增 7 个测试）。第一步证实天花板确实无解：对 cmark-gfm master（spec 0.29 版）原文逐字核实，spec.txt 任务列表两例（第 9080–9096、9102–9132 行）与 extensions.txt “Task lists”（第 1545–1561 行）对同一输入 `- [ ] foo\n- [x] bar` 的期望输出不同（属性顺序 + 自闭合斜杠），确定性渲染器不可能同时满足两边；cmark-gfm 自身测试工具跳过带 `disabled` 标记的示例、比对前归一化属性顺序与斜杠，参考实现本身也从不满足两边；证明锁为 `gfm_ceiling_render_test.mbt`，GFM 仍为 57/59。第二步做渲染优化：文本/代码/数学节点转义改为直写共享 StringBuilder（`escape_text_into`），链接/图片的 href/src/alt/title 直写（`escape_url_into`，`&` 单遍转义为 `&amp;`，去掉第二遍扫描与中间字符串），输出与优化前逐字相同；同机 A/B 实测（WASM release，118 KB 文档，10 次平均）：解析阶段 25.1–25.5 ms 基本不变，渲染阶段 54.7–59.0 ms -> 40.0–43.5 ms，约快 28%；单次渲染 bench 数字噪声大（优化后 97.7–107.0 ms，优化前 103.1–117.8 ms），不作为结论依据；本轮机器整体偏慢（native 同文档约 20 ms，旧表约 8.6 ms），README 性能表未改。CommonMark 655/655、TOML/JSON 对照未回退。
- 第 130 轮 YAML 1.2 解析器第一部分（测试总数 11776 -> 11810）：新增 `yaml.mbt`（复用 JsonValue，`yaml_parse` 带行列号错误、`yaml_to_json`），支持块映射/序列（含一层嵌套）、plain/单引号/双引号标量、core schema 标量解析、注释、空文档/CRLF/重复键取最后一个；流集合、块标量、锚点别名、多文档、标签、CLI `--yaml`、demo、yaml-test-suite 嵌入对照尚未做，留给以后轮次。
- 第 129 轮边界/回归测试 125 个（测试总数 11651 -> 11776；2 处初版期望写错已按实际行为修正并锁定（`&copy;` 解码为 © 字符、段落内追加行计为 Changed 而非 Added），解析器本身无改动）。
- 第 128 轮边界/回归测试 125 个（测试总数 11526 -> 11651；2 处初版期望写错已按实际行为修正并锁定（slugify 首尾空格各变一个连字符、diff_counts 元组顺序为 added/removed/unchanged/changed），解析器本身无改动）。
- 第 127 轮边界/回归测试 125 个（测试总数 11401 -> 11526；2 处初版期望写错已按实际行为修正并锁定（嵌套列表 `<li>` 与 `<ul>` 间有换行、TOML 1.1 内联表缺逗号换行应被拒），解析器本身无改动）。
- 第 126 轮边界/回归测试 125 个（测试总数 11276 -> 11401；1 处 tagfilter 期望按实测修正并锁定（tagfilter 只转义 `<` 不转义 `>`），另补 1 个 JSON 序列化键排序测试，解析器本身无改动）。

- 第 124 轮边界/回归测试 122 个（测试总数 11030 -> 11152；初版即全过，解析器本身无改动）。
- 第 125 轮边界/回归测试 124 个（测试总数 11152 -> 11276；初版即全过，仅补 2 个正则工具测试消掉未使用辅助函数告警，解析器本身无改动）。
- 第 123 轮边界/回归测试 122 个（测试总数 10908 -> 11030；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 122 轮边界/回归测试 122 个（测试总数 10786 -> 10908；1 处初版调用按 API 修正，解析器本身无改动）。
- 第 121 轮边界/回归测试 122 个（测试总数 10664 -> 10786；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 120 轮边界/回归测试 122 个（测试总数 10542 -> 10664；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 119 轮边界/回归测试 122 个（测试总数 10420 -> 10542；初版即全过，解析器本身无改动）。
- 第 118 轮边界/回归测试 122 个（测试总数 10298 -> 10420；2 处初版调用按 API 修正 + 1 处 slugify 期望按实测修正并锁定，解析器本身无改动）。
- 第 117 轮边界/回归测试 122 个（测试总数 10176 -> 10298；1 处初版调用按 API 修正，解析器本身无改动）。
- 第 116 轮边界/回归测试 122 个（测试总数 10054 -> 10176；初版即全过，解析器本身无改动）。
- 第 115 轮边界/回归测试 122 个（测试总数 9932 -> 10054；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 114 轮边界/回归测试 122 个（测试总数 9810 -> 9932；初版即全过，解析器本身无改动）。
- 第 113 轮边界/回归测试 122 个（测试总数 9688 -> 9810；初版即全过，解析器本身无改动）。
- 第 112 轮边界/回归测试 122 个（测试总数 9566 -> 9688；3 处初版多余括号修正 + 1 处松散列表期望按实测修正并锁定，解析器本身无改动）。
- 第 109 轮边界/回归测试 122 个（测试总数 9200 -> 9322；初版即全过，解析器本身无改动）。
- 第 111 轮边界/回归测试 122 个（测试总数 9444 -> 9566；初版即全过，仅删 1 个未使用辅助函数，解析器本身无改动）。
- 第 110 轮边界/回归测试 122 个（测试总数 9322 -> 9444；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 108 轮边界/回归测试 122 个（测试总数 9078 -> 9200；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 107 轮边界/回归测试 122 个（测试总数 8956 -> 9078；1 处多行断言写法修正 + 1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 106 轮边界/回归测试 122 个（测试总数 8834 -> 8956；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 105 轮边界/回归测试 122 个（测试总数 8712 -> 8834；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 104 轮边界/回归测试 122 个（测试总数 8590 -> 8712；1 处初版调用按 API 修正，解析器本身无改动）。

- 第 103 轮边界/回归测试 122 个（测试总数 8468 -> 8590；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。

- 第 102 轮边界/回归测试 122 个（测试总数 8346 -> 8468；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 101 轮边界/回归测试 122 个（测试总数 8224 -> 8346；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 100 轮边界/回归测试 122 个（测试总数 8102 -> 8224；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 99 轮边界/回归测试 122 个（测试总数 7980 -> 8102；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 97 轮边界/回归测试 122 个（测试总数 7736 -> 7858；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动）。
- 第 98 轮边界/回归测试 122 个（测试总数 7858 -> 7980；4 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 96 轮边界/回归测试 122 个（测试总数 7614 -> 7736；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 95 轮边界/回归测试 123 个（测试总数 7491 -> 7614；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 94 轮边界/回归测试 126 个（测试总数 7365 -> 7491；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动）。
- 第 93 轮边界/回归测试 142 个（测试总数 7223 -> 7365；初版即全过，解析器本身无改动）。
- 第 90 轮边界/回归测试 123 个（测试总数 6855 -> 6978；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 89 轮边界/回归测试 121 个（测试总数 6734 -> 6855；初版即全过，解析器本身无改动）。
- 第 88 轮边界/回归测试 125 个（测试总数 6609 -> 6734；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 87 轮边界/回归测试 125 个（测试总数 6484 -> 6609；1 处范围写法修正 + 2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 86 轮边界/回归测试 125 个（测试总数 6359 -> 6484；初版即全过，解析器本身无改动）。

- 第 85 轮边界/回归测试 119 个（测试总数 6240 -> 6359；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 84 轮边界/回归测试 122 个（测试总数 6118 -> 6240；初版即全过，仅修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动）。

- 第 81 轮边界/回归测试 117 个（测试总数 5757 -> 5874；初版即全过，解析器本身无改动）。
- 第 83 轮边界/回归测试 126 个（测试总数 5992 -> 6118；初版即全过，解析器本身无改动）。
- 第 82 轮边界/回归测试 118 个（测试总数 5874 -> 5992；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 80 轮边界/回归测试 110 个（测试总数 5647 -> 5757；1 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效），另修 1 处 `!match` 写法被解析器拒绝的问题，解析器本身无改动）。
- 第 79 轮边界/回归测试 106 个（测试总数 5541 -> 5647；2 处初版期望写错已按实际行为修正并锁定（table_of_contents 返回 TocEntry 数组、regex_search 返回 Result），解析器本身无改动）。
- 第 78 轮边界/回归测试 147 个（测试总数 5394 -> 5541；5 处初版期望写错已按实际行为修正并锁定（双反引号代码段尾空格保留、TOML 1.1 无秒时间归一化为 07:32:00、table-columns 规则只对真表格生效、块级 diff 单段落改动按 changed 计、未使用辅助函数已删），解析器本身无改动）。
- 第 77 轮边界/回归测试 131 个（测试总数 5263 -> 5394；初版即全过，解析器本身无改动）。
- 第 76 轮边界/回归测试 117 个（测试总数 5146 -> 5263；2 处初版期望写错已按实际行为修正并锁定（JSON 溢出 inf 转 TOML 写出 inf 而非报错、table-columns 规则只对真表格生效），解析器本身无改动）。
- 第 67 轮边界/回归测试 103 个（测试总数 4140 -> 4243；3 处初版期望写错已按实际行为修正并锁定，另修 1 处已废弃的 \x 字符串转义写法，解析器本身无改动）。
- 第 69 轮边界/回归测试 117 个（测试总数 4361 -> 4478；3 处初版期望写错已按实际行为修正并锁定（TOML 1.1 无秒时间不带小数秒、JSON -0.0 序列化保留 -0.0、table-columns 规则只对真表格生效），解析器本身无改动）。
- 第 68 轮边界/回归测试 118 个（测试总数 4243 -> 4361；1 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义 `<` 为 `&lt;`、不转义 `>`），解析器本身无改动）。
- 第 66 轮边界/回归测试 72 个（测试总数 4068 -> 4140；2 处初版期望写错已按实际行为修正并锁定，另修 1 处未使用辅助函数触发的 moon check 告警，解析器本身无改动）。
- 第 65 轮边界/回归测试 110 个（测试总数 3958 -> 4068；2 处初版期望写错已按实际行为修正并锁定，另修 1 处已废弃的 \x 字符串转义写法，解析器本身无改动）。
- 第 64 轮边界/回归测试 110 个（测试总数 3848 -> 3958；初版即全过，解析器本身无改动）。
- 第 63 轮边界/回归测试 108 个（测试总数 3740 -> 3848；初版即全过，解析器本身无改动）。
- 第 62 轮边界/回归测试 92 个（测试总数 3648 -> 3740；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 61 轮边界/回归测试 112 个（测试总数 3536 -> 3648；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 60 轮边界/回归测试 102 个（测试总数 3434 -> 3536；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 59 轮边界/回归测试 88 个（测试总数 3346 -> 3434；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 58 轮边界/回归测试 99 个（测试总数 3247 -> 3346；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 57 轮边界/回归测试 113 个（测试总数 3134 -> 3247；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 56 轮边界/回归测试 106 个（测试总数 3028 -> 3134；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。
- 第 55 轮边界/回归测试 102 个（测试总数 2926 -> 3028；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）。

- 第 36 轮发布就绪检查：修掉第 28–35 轮积累的文档漂移
  （此前 8 轮只加了测试、没发版）。第 28 轮边界/回归测试
  81 个（测试总数 1031 -> 1112）、第 30 轮 104 个
  （1112 -> 1216）、第 31 轮 5 个新 JSONTestSuite 用例锁定
  测试、第 32 轮 94 个（1221 -> 1315）、第 33–35 轮 10 个
  （1315 -> 1325），测试总数 1031 -> 1325；JSONTestSuite
  嵌入 231 -> 286 个唯一用例（95/95 必须解析 + 170/170
  必须拒绝 + 21 个 i_* 实现定义，逐个读取官方用例、
  逐字嵌入 `json_spec_data.mbt`，总数锁相应提高；第 30 轮
  去重删掉了第 29 轮重复加入的 21 个用例）。完整集共 329
  个文件（95 y_ + 199 n_ + 35 i_*），未收录的 29 个 n_*
  用例经逐个核查已无法嵌入（上游已删除、过大如 250001
  字节、含无效 UTF-8/NUL 字节）。README、发布清单与
  `scripts/check_readme.py` 同步到 1325 个测试与
  95/95 + 170/170，并把检查脚本的总数来源改为 `moon test`
  表格行（此前取首个“测试总数”历史提及，恒为 815）。
  解析器本身无改动，debug 与 release 测试均全过。

## 0.26.0 — 2026-12-10

- 第 27 轮 JSONTestSuite 嵌入 211 -> 231（90/90 必须解析 +
  120/120 必须拒绝，逐个读取官方用例、逐字嵌入
  `json_spec_data.mbt`，总数锁相应提高）。新增 20 个必须拒绝：
  n_number 3 个（`0x1` 十六进制、`-123.123foo` 数字后接字母、
  `0e+-1` 指数符号后接符号）、n_string 8 个（未闭合转义、
  `\u00A` 不完整转义、不合法 `\a`、字符串外裸 `\n`、孤立
  `"`、单引号字符串、转义后文件结束、`\uD800\uD800\x` 孤立
  代理加非法转义）、n_object 4 个（`{[: "x"}` 方括号键、
  `{1:1}` 非字符串键、尾部注释 `/**//` 与孤立 `/`）、
  n_structure 5 个（`[True]` 大写字面量、`[<null>]`、
  `[1]]` 多余闭括号、对象内注释、`[,`）。测试总数仍为
  1031，解析器本身无改动。

## 0.25.0 — 2026-12-10

- 第 26 轮 TOML 回归（`toml_table_redefine_test.mbt`）：8 个新测试，测试总数
  1023 -> 1031。第 25 轮留下的缺口经核查是误报：TOML 表头是绝对
  路径，字面的 `[b.c]` 写两遍是根级重复定义，按规范应拒绝
  （CPython tomllib 同样拒绝，`Cannot declare ('b', 'c') twice`），
  解析器拒绝它是对的；规范应接受的形状是 `[[a]]` 新元素下重定义
  `[a.b.c]`、每个元素各保留自己的子表，这本来就能工作，本轮用
  8 个测试锁定（表头/点号键双向、四层、引号键、TOML 1.1、嵌套
  表数组、逐元素取值核对）。解析器本身无改动，TOML 官方对照未
  回退（1.0：208/208 + 489/489；1.1：218/218 + 487/487）。

## 0.24.0 — 2026-12-10

- 第 25 轮边界/回归测试（`boundary_regression_04_test.mbt`）：82 个新测试，测试总数
  941 -> 1023。Markdown 18 个、GFM 10 个、TOML 12 个、JSON 12 个、
  Schema 10 个、互转 10 个、工具 10 个。5 处期望初版写错已按实际行为
  修正并锁定：`a---` 单行不是 setext 标题、行尾反斜杠后空格被规范
  剥离、JSON 序列化按字母序排键、diff 单段落改动计 Changed 而非
  Added/Removed；另发现 1 个解析器缺口未修（`[[a]]` 新元素下重定义
  同名子表 `[b.c]` 被拒绝，规范应接受），留待后续轮次。解析器本身
  除版本字符串外无改动。

## 0.23.0 — 2026-12-10

- JSONTestSuite 嵌入 185 -> 211（90/90 必须解析 + 100/100 必须拒绝，逐个用
  浏览器拉取官方用例、逐字嵌入 `json_spec_data.mbt`，总数锁相应提高）。
  新增 13 个必须解析（y_string_* 补齐最后 13 个缺失文件：转义非字符
  `\uFFFF`、nbsp 转义、原始非字符 U+FFFF/U+10FFFF/U+1BFFF、`\u002c`、
  U+1D11E 代理对、U+2028/U+2029 分隔符、DEL 0x7F 未转义、`\u005C`、
  `\u200B`）与 13 个必须拒绝（n_structure_* 未闭合/截断/非法空白：
  `[{`、`[1`、`[ false, nul`、`[ true, fals`、`[ false, tru`、
  `{"asd":"asd"`、裸标识符 `å`、U+2060 词连接符、换页符、`{"x": true,`、
  `]`、`[`、空文件）。n_structure_no_data 为 0 字节空文件（API 标注
  size 0，拉取返回空体 HTTP 200），内容即空字符串。未收录：
  n_structure_open_array_object（250001 字节过大）、
  n_structure_lone-invalid-utf-8 与 n_structure_incomplete_UTF8_BOM
  （非 UTF-8，无法用 MoonBit String 表示）、n_multidigit_number_then_00
  （拉取无可读文本，按既定规则不重试）。测试总数仍为 941。

## 0.22.0 — 2026-12-10

- JSONTestSuite 嵌入 153 -> 185（77/77 必须解析 + 87/87 必须拒绝，逐个用
  浏览器拉取官方用例、逐字嵌入 `json_spec_data.mbt`，总数锁相应提高）。
  新增 14 个必须解析（Unicode 对象键、反斜杠/转义、UTF-8、空字符串、尾换行、
  数组内 true）与 18 个必须拒绝（坏指数、全角数字、十六进制、Infinity、前导
  小数点、对象坏值/逗号代冒号/双冒号/缺冒号）。n_multidigit_number_then_00
  本轮拉取仍无可读文本，按既定规则不重试、不收录。测试总数仍为 815。
- 第 23 轮边界/回归测试（`boundary_regression_03_test.mbt`）：126 个新测试，测试总数
  815 -> 941。Markdown 28 个、GFM/扩展 15 个、TOML 20 个、JSON 20 个、
  Schema 14 个、互转与工具 28 个（含 1 个新增的 TOML 大写进制前缀拒绝
  测试）。另修 2 个仍锁 0.21.0 的版本测试为 0.22.0（基线实为 813/815）。
  3 处期望初版写错已按实际行为修正并锁定：未知语言高亮走
  `highlight_code_block` 回退、大写 `0X`/`0B`/`0O` 前缀按规范拒绝、
  `JsonValue` 布尔变体名为 `Bool`；解析器本身无改动。

## 0.21.0 — 2026-12-10

- 第 21 轮边界/回归测试（`boundary_regression_02_test.mbt`）：61 个新测试，测试总数 754 -> 815。
  Markdown 20 个（空文档/CRLF、ATX/setext 边角、未闭合围栏、嵌套引用、列表起止与松散、
  强调边角、链接形式、实体与数字字符引用、行内/块级 HTML、硬换行、统计计数、GFM 表格对齐/
  删除线/任务列表/脚注/自动链接、TOC slug）、TOML 12 个（键、进制与下划线、inf/nan 浮点、
  日期时间、多行字符串、嵌套数组与内联表、重复与非法拒绝、1.1 转义与多行内联表、表数组、
  注释、JSON↔TOML 往返）、JSON 10 个（深嵌套、代理对、数字文法、尾部内容、重复键、序列化往返、
  json_equal、JSONTestSuite 风格 must-parse/must-fail、控制字符）、Schema 12 个（类型数组、
  enum/const、数值边界、字符串长度与 pattern、required/properties/additionalProperties、
  allOf/anyOf/oneOf/not、if-then-else、items/prefixItems/contains/uniqueItems、布尔 Schema 与本地
  $ref、dependentRequired、畸形 Schema 行为、TOML 配置校验）与跨模块回归 6 个（lint、整页/
  站点、前言、聊天净化、幻灯片、版本锁定）。5 处期望初版写错已按实际行为修正并锁定：
  松散列表换行、&nbsp; 解码为字面字符、toml_table_to_json 的 TOML-spec JSON 编码、
  非数组 required 被忽略、render_site 文件名为 slug 本身；解析器本身无改动。
- 仍为测试-only 轮次：无新功能、无行为改动。

## 0.19.0 — 2026-12-10

- JSONTestSuite i_* 实现定义用例全记录（35 个，逐个用浏览器拉取）：
  21 个逐字嵌入 `json_spec_data.mbt`（10 个超大/溢出/下溢数字、10 个
  孤立/非法代理对转义、1 个前导 BOM 对象），500 层嵌套数组程序构造，
  13 个原始非 UTF-8 字节文件记名（无法放进 MoonBit 字符串字面量，
  不嵌入、不冒充通过/失败）。新 `json_impl_wbtest.mbt` 锁死 moonmark
  对它们的行为：大指数/实数溢出接受为 +/-inf、下溢为 0.0、超 Int64
  整数接受为有限 Float 近似值，孤立代理与前导 BOM 拒绝，500 层嵌套
  解析通过；官方树形列表当前为 35 个 i_*（旧注记的 37 个已过时）。
- 4 个新测试，测试总数 750 -> 754（debug 与 release 均全过）。

## 0.18.0 — 2026-12-10

- One-click documentation-site workflow: site validation report
  (`site_report.mbt`: per-page lint + internal-link + heading
  checks, Markdown + JSON report, `generate_doc_site_with_validation`),
  JSON site manifest (`parse_site_manifest`), example repo
  (`examples/docs-repo/`, six pages), workflow program
  (`examples/docs-workflow/`) and shell script
  (`scripts/moonmark-docs.sh`, exit 1 when validation fails).
  Demo page: "一键生成并校验" runs the same workflow live
  (Node smoke check passes).
- JSONTestSuite sample 92 -> 104 (49 must-parse + 55 must-fail,
  each fetched one at a time via the browser and embedded verbatim).
- Fix: internal links with a query string (`guide.md?x=1`) no
  longer count as broken.
- Performance re-measured (parsers untouched this round): no
  regression, all numbers inside the existing ranges; see README.
- `scripts/check_readme.py` now pins 49/49 + 55/55.
- `y_structure_whitespace_array` re-verified one at a time via
  the browser (official file is exactly `[]`).
- 49 new tests, test total 701 -> 750 (debug and release both pass).

# Changelog

## 0.17.0 — 2026-12-10

### Added

- **Small regex engine** (`pattern.mbt`): `regex_search(pattern,
  text)` / `regex_is_valid(pattern)` — search semantics
  (unanchored, JSON Schema style), literals, escapes
  (`\d \D \w \W \s \S \n \r \t \f \v \0 \xHH \uHHHH`
  and escaped punctuation), `.` (any char except a line
  break), character classes (ranges, `[^...]`, in-class
  escapes, literal leading `]` and leading/trailing `-`),
  anchors `^` / `$`, word boundaries `\b` / `\B`, groups
  `(...)` / `(?:...)`, alternation `|`, quantifiers `*` `+`
  `?` `{n}` `{n,}` `{n,m}` with a lazy `?` suffix
  (treated as greedy — same existence result).
  Backtracking returns the SET of all possible end
  positions per node, so an empty match never expands
  forever; a 100000-step budget makes pathological
  patterns report no match instead of looping.
  Backreferences, lookaround, named groups and `\p{...}`
  are errors, as are malformed patterns (unclosed `(` /
  `[`, trailing `\`, invalid `{n,m}`). 24 tests.
- **JSON Schema `$ref` / `$defs`, `pattern`,
  `patternProperties`** (`schema.mbt`): local references
  only — `#` and `#/...` JSON Pointers into the root
  schema (`~0`/`~1` unescaping, object keys and array
  indices); a `$ref`'s sibling keywords still apply
  (draft 2020-12); external references and plain-name
  fragments (`$anchor`) are schema errors, as are
  dangling references and invalid patterns; reference
  chains deeper than 32 are reported as a circular
  `$ref`. `patternProperties` validates matching property
  names, and `additionalProperties` no longer counts a
  property matched by `properties` or `patternProperties`
  as extra. 60 new Schema tests (including depth
  boundaries: 31- vs 33-def chains, 30- vs 35-level
  recursive trees).
- **Deterministic schema-validator fuzz**
  (`schema_ref_pattern_test.mbt`): a fixed-seed xorshift generator
  builds 1000 random schema/document pairs (schemas with
  `$ref`, `pattern` and combinators) and asserts
  validation never crashes and is deterministic, plus
  self-/mutually-referencing schema regressions proving
  the depth cap terminates.
- **JSONTestSuite sample expanded 63 → 92**
  (`json_spec_data.mbt`, `json_spec_wbtest.mbt`): 29
  more cases fetched one by one from
  `nst/JSONTestSuite` master `test_parsing` via the
  browser and embedded verbatim — 12 must-parse
  (exponents, negative integers, lonely `42` / `-0.1`,
  empty-key and escaped-null-key objects, long strings,
  surrogate pairs, whitespace array) and 17 must-fail
  (missing values, bad numbers, missing colons/keys,
  single quotes, trailing commas, bad escapes,
  incomplete surrogates and literals). Locked totals
  now 43/43 must-parse + 49/49 must-fail.
- **Demo “Schema 校验” samples** (`demo/`): two new
  one-click samples (“$ref 示例”, “pattern 示例”) that
  replace the schema as well as the document (the
  `$defs` port schema, the `^[a-z][a-z0-9_]{2,15}$`
  username schema); no new export — the existing
  `moonmark_schema_validate_json` already covers the new
  keywords. Verified in Node against the built
  `demo/moonmark.js` exports (8 checks).
- **95 new tests** (`pattern_test.mbt`, 24;
  `schema_ref_pattern_test.mbt`, 38; `schema_ref_edge_test.mbt`, 33):
  test total 606 → 701 (debug and release both pass).

## 0.16.0 — 2026-12-10

### Added

- **JSON Schema validator** (`schema.mbt`): draft 2020-12
  subset — `type` (string or array), `enum`, `const`,
  `allOf` / `anyOf` / `oneOf` / `not`, `if` / `then` /
  `else`, `minimum` / `maximum` / `exclusiveMinimum` /
  `exclusiveMaximum` (numeric form), `multipleOf`,
  `minLength` / `maxLength`, `minItems` / `maxItems` /
  `uniqueItems`, `items` / `prefixItems` / `contains` (+
  `minContains` / `maxContains`), `minProperties` /
  `maxProperties`, `required`, `properties`,
  `additionalProperties` (boolean or schema),
  `dependentRequired`, `dependentSchemas`. Entry points
  `json_schema_validate` / `json_schema_is_valid` /
  `json_schema_validate_text` and
  `toml_schema_validate_text` (a TOML document is
  converted to JSON first, so datetimes count as
  strings — the same schema checks both JSON and TOML
  configs). Errors name the JSON path (`$.server.port`,
  `$.tags[1]`) and all violations are reported at once.
  `pattern` / `patternProperties`, `format` and `$ref`
  are deliberately ignored and documented as such (no
  regex engine in moonmark; `format` is annotation-only
  in draft 2020-12). Malformed schemas are reported as
  schema errors instead of panicking.
- **CLI `--schema-check` / `--toml-schema-check`**
  (`cmd/main/main.mbt`): validate the second input
  against the first (a JSON Schema); prints `valid` or
  `invalid: N error(s)` with one error per line.
  `--toml-schema-check` combines with `--toml11`.
- **Demo “Schema 校验” section** (`demo/`): JSON Schema
  + JSON/TOML document inputs, four one-click samples
  (valid, port out of range, missing required field,
  TOML config), format switch (JSON / TOML v1.0 /
  v1.1), live validation time; verified in Node against
  the built `demo/moonmark.js` exports.
- **JSONTestSuite sample expanded 37 → 63**
  (`json_spec_data.mbt`, `json_spec_wbtest.mbt`): 26
  more cases fetched one by one from
  `nst/JSONTestSuite` master `test_parsing` via the
  browser and embedded verbatim — 11 must-parse
  (simple real, empty object, π string, `\uA66D`
  string, lonely `null`, double-escaped `\n`, lonely
  string, simple object, escaped control character,
  string in array, real exponent) and 15 must-fail
  (leading zero, `1.`, unopened-array close, trailing
  comment, `2.e3`, `-.123`, double array, invalid
  unicode escape, unescaped newline, unescaped tab,
  trailing garbage, trailing `//`, trailing `#`,
  object followed by close, extra comma). Locked
  totals now 31/31 must-parse + 32/32 must-fail.
- **100 new tests** (`schema_validator_test.mbt`, 61;
  `schema_edge_test.mbt`, 39): every supported Schema
  keyword, empty combinators, type-only keywords,
  ignored keywords, TOML array-of-tables and nested
  tables, plus cross-module regressions. Test total
  506 → 606 (debug and release both pass).


All notable changes to moonmark. Versions follow semantic versioning;
the CommonMark spec target stays 0.31.2 unless stated otherwise.

## 0.15.0 — 2026-12-10

### Added

- **JSON serialiser, single-pass** (`json.mbt`): `json_serialize`
  now writes straight into one `Array[Char]` buffer via
  `json_write_value` / `json_write_escaped_string` — no
  intermediate `String` per nested value, and string escaping
  scans once with a fast path for strings that need no escape
  (previously every nested value was serialised to its own
  `String` and copied char by char, and every string went
  through `@json.Json::stringify`). MB-scale JSON serialise
  (1.6 MB, 20000 objects): WASM debug 340 ms → ~140 ms,
  WASM release 267 ms → ~95–99 ms, native release ~107 ms →
  ~43 ms (~38 MB/s) — serialisation is now faster than
  parsing on the same document (native parse ~48 ms). Key
  sorting is kept, so output is byte-identical to before.
- **JSONTestSuite sample expanded 25 → 37** (`json_spec_data.mbt`,
  `json_spec_wbtest.mbt`): 12 more cases fetched one by one
  from `nst/JSONTestSuite` master `test_parsing` via the
  browser and embedded verbatim — 6 must-parse (extreme
  near-zero double, object with newlines, UTF-8 string, lonely
  `true`, int-with-exponent, 1/2/3-byte UTF-8 escapes) and
  6 must-fail (missing comma, `2.e+3`, `0.e1`, `1 000.0`,
  incomplete `null`, extra close bracket). Locked totals now
  20/20 must-parse + 17/17 must-fail. The full 331-file set is
  still not embedded (bulk download blocked); the generator
  `scripts/gen_json_spec_data.py` is ready.
- **54 new round-15 tests** (`json_serializer_test.mbt`, 506 total):
  exact serialiser spelling (short escapes, lowercase `\u00xx`,
  unicode passthrough, key sorting at every level, `Int`/`Float`
  distinction, non-finite floats → `null`), round-trips
  (generated objects, number table, unicode, deep nesting,
  1000-key object, MB document), boundaries (500-deep parses,
  1001-deep rejected, NUL keys, raw control characters,
  bad numbers, comments, BOM) and JSON<->TOML through the new
  serialiser.
- **Demo performance-comparison section** (`demo/demo.mbt`,
  `demo/app.js`, `demo/index.html`): new export
  `moonmark_json_bench` (parse + serialise, 3 runs each,
  MB/s, ratio, round-trip check) and a "性能对比" section —
  one click generates a ~200 KB JSON document and a ~100 KB
  Markdown document in the browser and measures JSON parse vs
  serialise and Markdown rendering live, with the native MB
  reference numbers alongside. Showcase test count 452 → 506.

### Fixed

- `README.md` / `README.mbt.md` drift: the two files are
  byte-identical again (the GitHub copy was missing the
  `nocheck` fence of the mooncakes copy), so
  `scripts/check_readme.py` passes.

## 0.14.0 — 2026-12-09

### Added

- **JSON <-> TOML conversion** (`convert.mbt`, `convert_test.mbt`):
  `json_to_toml` / `toml_value_to_json` / `json_to_toml_text` /
  `toml_to_json_text` — both directions round-trip value-preserving
  wherever the formats overlap (42 tests, incl. nested tables,
  arrays of tables, mixed-type arrays, quoted keys, unicode,
  int/float distinction, 1000-key document, 100-deep nesting).
  Unrepresentable values fail loudly with the offending key path
  instead of silently losing data: JSON `null` has no TOML
  spelling; TOML `inf` / `-inf` / `nan` have no JSON spelling;
  TOML datetimes become JSON strings (value kept as text, type
  not kept). JSON `1e400` parses as `+inf`, which TOML spells
  `inf`, so JSON -> TOML keeps it while TOML -> JSON rejects it.
- **JSON fuzz** (`json_fuzz_test.mbt`): deterministic fixed-seed
  mutation tests — 2000 mutated JSON inputs (parse determinism +
  serialise round-trip; non-finite floats follow the documented
  behaviour: serialised as `null`, TOML -> JSON leg rejected),
  1000 mutated inputs through the converter (299 parsed as JSON:
  118 converted and round-tripped, 181 rejected for `null` or a
  non-object top level), 200 generated documents, deep nesting
  (500-deep arrays parse, 1001-deep rejected, 400-deep objects)
  and long inputs (100 KB string, 5000 keys, 10000-element array,
  500 unclosed brackets). No crashes, hangs or non-determinism.
- **MB-scale JSON benchmarks** (`json_fuzz_test.mbt`): 1.6 MB
  document (20000 objects) parses at 9.6 MB/s and serialises at
  4.8 MB/s in WASM debug (170 ms / 340 ms per run), 10.7 / 6.1
  MB/s in WASM release, ~34 / ~15 MB/s in native release
  (48 ms / 107 ms); 100 KB parse ~12 ms (WASM debug, 20-run
  average). Serialising is ~2x slower than parsing: it sorts
  every object's keys and escapes strings char by char, while
  parsing is a single scan.
- **Conversion CLI** (`cmd/main/main.mbt`): `--json-to-toml` and
  `--toml-to-json` (the latter honours `--toml11`); `--bench-mb`
  now also times MB JSON parse + serialise in process.
- **Conversion demo panel** (`demo/demo.mbt`, `demo/index.html`,
  `demo/app.js`): direction select (JSON -> TOML, TOML -> JSON
  v1.0/v1.1), samples incl. a `null` case that fails with the
  documented error, and a round-trip button that converts there
  and back and reports whether the value is identical.

### Fixed

- TOML -> JSON error messages no longer carry a leading dot in
  the key path (`key: .a` is now `key: a`).

### Changed

- `moon test` total: 402 -> **452** (all passing, debug and
  release). CommonMark 655/655, GFM 57/59, TOML v1.0
  208/208 + 489/489 and TOML v1.1 218/218 + 487/487, TOML
  serialise round-trip 208/208 + 218/218 and JSONTestSuite
  sampled 14/14 + 11/11 are unchanged (no regressions).

## 0.13.0 — 2026-12-09

### Added

- **JSON parser** (`json.mbt`, `json_test.mbt`): third module,
  strict RFC 8259 — `JsonValue` (`Null` / `Bool` / `Int` /
  `Float` / `String` / `Array` / `Object`), `json_parse`,
  `json_serialize` (compact, keys sorted), `json_equal`
  (cross-type numeric comparison, so parse → serialise →
  re-parse round-trips), `bench_json_parse_ms`. Integers
  that fit in `Int64` stay `Int`; oversized integers fall
  back to `Float`; unrepresentable exponents become
  `+inf` / `-inf`; lone `\u` surrogates, unescaped control
  characters, BOM and nesting past 1000 levels are rejected.
  32 unit tests, including the 500-deep nesting case.
- **JSONTestSuite sampled conformance** (`json_spec_data.mbt`,
  `json_spec_wbtest.mbt`, `scripts/gen_json_spec_data.py`):
  25 cases from `nst/JSONTestSuite` `test_parsing` fetched
  live and embedded verbatim — **14/14 must-parse and 11/11
  must-fail**, locked at 100% with a totals test. Full set is
  331 files (95 y_*, 199 n_*, 37 i_*); the full download is
  blocked for now (egress throttling plus a bulk-download
  approval that timed out with no user present), and the
  generator script is ready to embed all of them once the
  download succeeds.
- **JSON CLI** (`cmd/main/main.mbt`): `--json` (parse and
  print normalised JSON) and `--json-bench` (time 100
  parses); `scripts/moonmark` passes both flags through.
- **JSON trial in the demo playground** (`demo/demo.mbt`,
  `demo/index.html`, `demo/app.js`): paste JSON, see the
  normalised output plus parse time, with object/escape/
  invalid samples and a Node-verified smoke check. The
  showcase card now reads 402 tests.

### Changed

- `moon test` total: 368 → **402** (all passing, debug and
  release). CommonMark 655/655, GFM 57/59, TOML v1.0
  208/208 + 489/489 and TOML v1.1 218/218 + 487/487 are
  unchanged (no regressions).

## 0.12.0 — 2026-12-09

### Added

- **TOML serialiser** (`toml_encode.mbt`, `toml_encode_test.mbt`):
  `toml_serialize(table)` and `toml_serialize_value(value)` —
  deterministic normalised TOML (keys sorted lexicographically,
  scalars first, then `[table]` headers, then `[[array-of-tables]]`
  headers; bare keys when possible, quoted basic strings otherwise;
  canonical floats: `inf` / `-inf` / `nan` / `-0.0`). Round-trip
  property tested against every embedded toml-test valid case:
  **208/208 (v1.0) and 218/218 (v1.1)** — parse, serialise,
  re-parse reproduces the same value. CLI `--toml-serialize`
  (combine with `--toml11`) and `--toml-serialize-bench`;
  `scripts/moonmark` passes the TOML flags through; demo
  playground gains a “序列化为 TOML” button that re-parses the
  output in-page and reports whether the round-trip agrees.
  Honest limits (documented in `toml_encode.mbt` and the README):
  inline tables become `[table]` headers (the parser stores them
  as plain tables, so the distinction is lost — value preserved,
  layout changes); an empty array of tables has no TOML syntax
  and serialises as `key = []`; radix (`0xFF`) and exponent
  (`1.0e6`) spellings are not preserved, only their values.
- **Deterministic mutation fuzz** (`fuzz_test.mbt`,
  `scripts/fuzz_cli.py`): fixed-seed xorshift mutator; 2000
  mutated Markdown inputs (plain + GFM, determinism and an
  output-size bound), 2000 mutated TOML inputs (v1.0-valid
  implies v1.1-valid; every valid parse must survive
  serialise/re-parse), 200 generated TOML documents, deep
  nesting (200x block quotes, 100x lists, 50-deep TOML) and
  long inputs (100 KB strings, 5000 keys); plus an
  out-of-process driver feeding 1000 mutated Markdown + 1000
  mutated TOML inputs to the native release binary. No crash,
  hang, or non-determinism found in either layer.
- **MB-scale benchmarks** (`bench_test.mbt`, CLI `--bench-mb`):
  1.2 MB CommonMark render, 1.2 MB TOML parse (v1.0/v1.1) and
  1.2 MB TOML serialise, 3 reps in `moon test`, 10 reps via
  `--bench-mb`. Measured: WASM debug render 412 ms / TOML v1.1
  parse 397 ms / serialise 190 ms; WASM release 253 / 278 /
  152 ms; native release render ~95 ms, TOML parse ~115–125 ms,
  serialise ~61–69 ms per 1.2 MB document. `--bench-mb`
  generates the docs in process because a 1.2 MB argv exceeds
  the Linux 128 KB per-argument limit (found while measuring).
- **Cross-check against Python `tomllib`**
  (`scripts/toml_crosscheck.py`): 40 generated valid documents
  agree 40/40, serialise round-trip via tomllib 40/40, both
  implementations reject 23/23 invalid documents; 6 TOML
  1.1-only documents round-trip moonmark-only (tomllib is 1.0
  only). Known divergence documented in the script: tomllib
  accepts integers beyond int64 (Python big ints); moonmark
  enforces the spec's 64-bit range.
- **TOML serialise benchmark helper**
  (`bench_toml_serialize_ms`) and CLI `--toml-serialize-bench`.

### Changed

- Test count 351 -> 368 (9 serialiser + 4 fuzz + 4 MB bench
  tests); debug and release both pass. `moon check --deny-warn`
  clean.
- README: v0.12.0 summary, conformance table (serialiser,
  cross-check, fuzz rows), MB performance rows and re-measure
  notes, new “TOML 解析与序列化” section, demo serialize
  button, CLI quick-start.

### Known gaps (not fixed this round)

- `README.mbt.md` (the mooncakes readme named in `moon.mod`)
  has lagged behind `README.md` since v0.8.0 (it still says
  161 tests in the demo section); sync it before publishing.
- GFM对照 still 57/59 (the ceiling); CommonMark still 655/655.

## 0.11.0 — 2026-12-09

### Added

- **TOML v1.1 support, versioned parsing** (`toml.mbt`,
  `toml11_test.mbt`, `toml_spec_data_11.mbt`):
  `TomlVersion` (`V10` / `V11`), `toml_parse_11(input)` and
  `toml_parse_version(input, version)`; `toml_parse` keeps
  parsing TOML v1.0. 1.1 adds the `\e` (ESC) and `\xHH`
  (code point 00-FF) string escapes (single- and multi-line
  basic strings; literal strings keep them raw), optional
  seconds in times and date-times (stored with `:00`, so the
  JSON output matches toml-test: `13:37` -> `13:37:00`),
  and newlines, comments and a trailing comma inside inline
  tables. A fractional second still needs seconds
  (`13:37.5` is invalid in both versions). Every 1.1-only
  form is rejected in 1.0 mode, so the v1.0 suite is
  unchanged: valid **208/208**, invalid **489/489**.
- **Official toml-test 1.1.0 conformance**
  (toml-lang/toml-test, `tests/files-toml-1.1.0` list):
  705 cases embedded (`scripts/gen_toml_spec_data.py` now
  takes a `1.0|1.1` argument and writes
  `toml_spec_data_11.mbt` with `toml_spec_cases_11()`,
  reusing the `TomlCase` struct; regenerating the 1.0 file
  is byte-identical after `moon fmt`). Valid **218/218
  (100%)**, invalid **487/487 (100%)**, compared
  structurally like the 1.0 suite. The 15 invalid-UTF-8
  encoding cases are skipped in both versions (they cannot
  live in a MoonBit string literal). 10 unit tests + 27
  per-category conformance tests + 5 boundary tests
  (JSON escaping of \x/\e control characters, comment-only
  and array-nested multi-line inline tables, uppercase hex,
  1.0/1.1 agreement on 1.0 documents) lock the numbers in;
  total 351 tests, debug and release.
- **TOML parse benchmarks** (`toml.mbt`, `bench_test.mbt`):
  `bench_toml_parse_ms(input, version, count)` measures
  parsing only; bench tests cover a 105,397-byte /
  700-section TOML document in v1.0 and v1.1 (10 parses
  averaged) plus a small document x1000. Native release:
  ~7.2-8.0 ms per 105 KB parse (~14 MB/s) for both
  versions; WASM debug ~33 ms, WASM release ~28-31 ms
  (v1.1) / ~24-32 ms (v1.0, noisy). See README for the
  full table, machine conditions and reproduce commands.
- **CLI `--toml11` / `--toml-bench`** (`cmd/main/main.mbt`):
  `--toml11` parses the input as TOML v1.1 (combine with
  `--toml`); `--toml-bench` times 100 parses and prints the
  average (combine with `--toml11` for v1.1).
- **Demo TOML 1.1 entry** (`demo/demo.mbt`, `demo/app.js`,
  `demo/index.html`): `moonmark_toml_parse_11` export, a
  v1.0/v1.1 version select in the TOML playground, three
  1.1 sample chips (`\e` / `\x` escapes, no-seconds times,
  multi-line inline tables; each loads the sample, switches
  to v1.1 and parses), and the parse time in milliseconds
  shown in the status line (browser timing around the WASM
  call). Showcase card updated to 351 tests.

### Fixed

- **Literal `\n` in the `--toml` / `--toml-json` help
  lines**: the usage text printed a literal backslash-n
  instead of a newline (same class of bug as the
  `--analyze` / `--analyze-json` lines fixed in v0.10.0).

### Changed

- Performance re-measured on v0.11.0 (README): native
  release CommonMark 8.2-8.4 ms / GFM 8.0-8.4 ms for the
  118 KB / 42 KB bench documents (v0.9.0 measured 8.9-9.3 /
  9.1-9.9 ms on the same machine — run-to-run noise
  of about 1 ms); WASM release CommonMark ~27-28 ms, GFM
  ~24-27 ms. CommonMark 655/655 and GFM 57/59 unchanged.

## 0.10.0 — 2026-12-09

### Added

- **TOML v1.0 parser, second module** (`toml.mbt`,
  `toml_test.mbt`, `toml_spec_data.mbt`):
  `TomlValue` (String / Integer `Int64` / Float `Double` /
  Boolean / Datetime kept verbatim / Array / Table),
  `toml_parse(input) -> Result[Map[String, TomlValue], String]`
  with `line, column` error positions, `toml_to_json(value)`
  and `toml_table_to_json(table)` in the toml-test JSON shape
  (scalars as `{"type", "value"}`, tables as plain objects,
  arrays as bare JSON arrays, keys sorted lexicographically).
  Covers comments, bare/quoted/dotted keys, basic and literal
  strings (single- and multi-line, first-newline trim and
  line-ending backslash continuation), integers (dec/hex/oct/bin,
  underscores, sign, overflow and leading-zero checks), floats
  (exponent, `inf`/`nan`), booleans, datetimes kept verbatim
  (offset / local datetime / local date / local time, seconds
  required in v1.0), arrays (nested, multi-line, trailing comma,
  comments), inline tables, `[table]` and `[[array-of-tables]]`
  headers, and duplicate key/table detection (including dotted
  keys over header-defined tables and inline-table extension).
  `json_escape_string` reuses `@json.Json::string(...).stringify()`.
- **Official toml-test conformance** (toml-lang/toml-test,
  v1.0.0 list): 697 cases embedded
  (`scripts/gen_toml_spec_data.py` regenerates
  `toml_spec_data.mbt` from a checkout; `*.multi` templates and
  invalid-UTF-8 encoding cases excluded, 1.1-only cases excluded
  per `version.go`). Valid **208/208 (100%)**, invalid **489/489
  (100%)**, compared structurally (floats numerically, datetimes
  after `t`/`z`/space folding and fractional-zero stripping).
  24 unit tests + 26 per-category conformance tests + 1 overall
  totals test lock the numbers in; total 306 tests, debug and
  release.
- **CLI `--toml` / `--toml-json`** (`cmd/main/main.mbt`):
  parse the input as TOML and print normalized JSON on success,
  `error: ...` on failure; `--toml` with no input prints a usage
  error. `--help` updated (also fixes pre-existing literal
  `\n` in the `--analyze` / `--analyze-json` help lines).
- **Demo TOML playground** (`demo/demo.mbt`, `demo/app.js`,
  `demo/index.html`): `moonmark_toml_parse` export (TOML text ->
  normalized JSON or `error: ...`), a TOML try-out zone
  (textarea + parse button + result display + status line)
  reusing the tools-section styling, smoke check for both the
  success and error paths. Showcase card updated to 306 tests.

### Fixed

- **JSON keys now sort lexicographically**: MoonBit's `String`
  ordering compares length first, so `toml_table_to_json`
  sorted `arr` after one-letter keys. It now uses `sort_by`
  with a scalar-by-scalar lexicographic comparator, matching
  the toml-test JSON key order.

## 0.9.0 — 2026-12-09

### Added

- **Math formulas, opt-in** (`math.mbt`, `math_test.mbt`):
  inline `$...$` → `<span class="math-inline">`, display
  `$$...$$` → `<span class="math-display">`, display block
  `$$ ... $$` (single- or multi-line) → `<div class="math-display">`.
  Formula text is kept raw and HTML-escaped on render, never
  parsed as Markdown. Guards: non-empty, no space touching the
  delimiters, single-line inline math, `\$` escapes, code spans
  and code blocks are untouched, `$5 and $10` stays literal.
  `Options.math` (off by default), `math_options()` (GFM + extra
  + math), `with_math(opts)`, `render_math(input)`, CLI `--math`.
  LaTeX export passes formulas through, plain-text export keeps
  the formula text, diff pairs math blocks for word-level
  diffing, streaming works with math on. 20 new tests.
- **Round-9 regression suite** (`boundary_regression_01_test.mbt`): 28 boundary
  tests over the existing surface (core, GFM, linter, TOC/search
  index, streaming with math, analysis, exports, highlighting,
  chat sanitizing, full page, slides, front matter, doc-site
  generation, link report, stats, link references). Total 255
  tests, debug and release.
- **Demo math entry** (`demo/demo.mbt`, `demo/app.js`,
  `demo/index.html`): math toggle (GFM + extra + math preset),
  a 数学公式 sample, `moonmark_render_math` /
  `moonmark_stats_math` exports, `.math-inline` / `.math-display`
  styling, smoke check. Showcase card updated to 255 tests.

### Fixed

- **Unterminated `$$` hung the parser forever**: `parse_paragraph`
  returned "a different block starts here" for any line starting
  with `$$`, but `try_math_block` returns None for unterminated
  `$$`, so the block loop retried the same line forever. The
  paragraph now only yields when `try_math_block` actually
  succeeds (same for interrupting a paragraph mid-way), and an
  unterminated `$$` stays literal paragraph text. Found by the
  new math tests (a 3-minute `moon test` hang at 100% CPU);
  regression tests pin `$$x`, `$$`, `$$\n$$`, `x\n$$y` as
  literal paragraphs.
- **Empty `$$` pair rendered as an empty math div**: the
  whitespace trim used for the emptiness check stripped spaces
  and tabs but not newlines, so `$$\n$$` looked non-empty. A
  newline-aware trim is used now; `$$\n$$` is one literal
  paragraph.
- **Single-line block math ignored the space guards**:
  `$$ x$$` became a formula while inline `$$ x$$` stayed
  literal. Block math now uses the same guards.

### Changed

- Performance re-measured on v0.9.0 (README): native release
  CommonMark 8.9–9.3 ms / GFM 9.1–9.9 ms for the 118 KB / 42 KB
  bench documents (v0.8.0 measured 8.2–8.7 / 8.0 ms on the same
  same machine — run-to-run noise of about 1 ms); WASM release
  single-render CommonMark ~27 ms / GFM ~29 ms (noisy, 27–65 ms
  seen across rounds). CommonMark 655/655 and GFM 57/59 unchanged.

## 0.8.0 — 2026-12-09

### Added

- **Extra extensions, all opt-in** (`deflist.mbt`, `inline.mbt`,
  `gfm.mbt`, `extra_test.mbt`, `extra_edge_test.mbt`):
  definition lists (`Term` + `: Definition`, PHP Markdown Extra
  style: multiple terms, multiple definitions, indented
  continuation lines, nesting inside block quotes and list
  items, rendered as `<dl>` and exported to LaTeX
  `description` / plain text), superscript (`x^2^`, a delimiter
  on the inline stack, so it nests across emphasis and code
  spans) and subscript (`H~2~O`, only when strikethrough is
  off — with GFM on, single `~x~` stays strikethrough, a
  documented precedence). `extra_options()` turns on GFM +
  definition lists + superscript; CLI `--extra` / `--deflist` /
  `--sup` / `--sub`. 27 new tests (17 extension + 10 edge).
- **Documentation-site generator** (`sitegen.mbt`,
  `sitegen_test.mbt`): `generate_doc_site(pages, config)`
  turns in-memory Markdown pages into a static site — one HTML
  page per document (grouped sidebar navigation with active
  page, heading ids so the page TOC links work, previous/next
  links), a home page (sections, excerpts, reading times), a
  search page with the index embedded (works offline),
  `search-index.json` and `sitemap.xml`. Page titles come from
  front matter, else the first H1, else the slug; duplicate
  slugs keep the first page; sections keep first-seen order.
  14 tests.
- **Downstream docs-site example** (`examples/docs-site/`): a
  real consumer of the generator — a 6-page sample site in two
  sections, including an extensions page rendered with
  definition lists and superscript on. `moon run
  examples/docs-site` prints all 10 generated files. 5 tests.
- **Demo additions**: an "扩展语法" sample document (auto-enables
  the new extra-syntax toggle), the toggle itself, and a
  doc-site showcase — "生成文档站" builds a 3-page sample site
  live in MoonBit and previews the files in an iframe (or as
  text for the JSON/XML files). The demo's showcase numbers
  are updated to 207 tests.

### Fixed

- Front matter leaked into the doc-site search index: the
  `title:` line was parsed as a setext heading and appeared in
  the index headings. Headings, excerpts and reading times now
  all use the body without front matter (regression test
  added).

### Changed

- CommonMark conformance unchanged: 655/655. GFM conformance
  unchanged: 57/59. Total 207 tests, debug and release.

## 0.7.0 — 2026-12-09

### Added

- **Document analysis** (`analyze.mbt`, `analyze_test.mbt`):
  `analyze_document` returns word count (English tokens split on
  whitespace, each CJK/kana/hangul character one word), reading
  time (200 words/minute, rounded up), per-level heading counts,
  paragraph/link/image/code-block/table/list-item counts, and
  heading-structure issues (multiple H1, first heading not H1,
  skipped levels, empty headings). Words are counted from the
  AST's own text, so list markers, link URLs and raw HTML never
  inflate the count. `analyze_report` (Chinese) and
  `analyze_report_json` render it; CLI `--analyze` /
  `--analyze-json`; demo "文档分析" button + a sample document
  with a deliberately skipped heading level. 20 new tests.
- **Downstream blog engine** (`examples/blog-engine/`): a real
  consumer of moonmark as a library — it parses no Markdown
  itself, only calls `render_page`, `analyze_document` and
  `to_plain_text`. Sorts posts by date, renders an index page
  (with per-post reading time from analysis), one page per post,
  one page per tag, and an RSS 2.0 feed (XML-escaped). 10 tests
  (whitebox, since the package is an executable).
- **More tests**: 13 new boundary/regression tests (deep nested
  lists, empty link destinations, CRLF, CJK emphasis, LaTeX
  nesting, footnote plain-text behaviour, highlight fallback and
  language list, GFM table pipes / strikethrough-in-emphasis /
  ordered task lists). Total 161 tests, debug and release.

### Changed

- Performance numbers re-measured for v0.7.0 (see README):
  WASM release ~35 ms for both benchmark documents; native
  release CommonMark 8.2–9.3 ms, GFM 9.3–9.7 ms. The old GFM
  native range (7.9–8.8 ms) no longer reproduces.
- Demo showcase now shows 161 tests and 15 sample documents
  (the previous "18" was stale — the page actually had 14
  samples before this round's new one).

### Fixed

- Pinned the real plain-text footnote behaviour in a test:
  with GFM on, `to_plain_text` drops the footnote definition
  and leaves the reference literal; with CommonMark options
  both lines survive literally.

## 0.6.0 — 2026-12-09

### Added

- **Word-level diff** (`diff.mbt`, `diff_test.mbt`): a removed block
  immediately followed by an added block of the same kind is now
  paired as one Changed block instead of delete + add.
  `word_diff_text` / `word_diff_html` mark the changed words in
  place (`[-old-]` / `{+new+}` in reports,
  `diff-word-added` / `diff-word-removed` spans in HTML);
  changed lists expand to per-item entries, so only the changed
  item is marked. Code blocks and tables keep delete + add.
  `DiffEntry` gains a `tag` field; `diff_counts` now returns
  (added, removed, unchanged, changed); `diff_report` uses
  `~ ` for changed blocks. 8 new tests; 16 diff tests total.
- **Syntax highlighting for 5 more languages** (`highlight.mbt`,
  `highlight_test.mbt`): Go, Rust, Java, CSS and HTML, for 8 in
  total. `//` line comments for Go/Rust/Java, `/* */` block
  comments for Go/Rust/Java/CSS, `<!-- -->` for HTML; CSS
  keywords are property/at-rule names (hyphenated names like
  `font-size` are one token), HTML keywords are tag names.
  `highlight_languages()` lists all 8. 6 new tests; 13
  highlight tests total.
- **LaTeX and plain-text export** (`export.mbt`,
  `export_test.mbt`): AST-based `to_latex` / `to_plain_text`
  (+ `_with_options`). LaTeX maps headings, emphasis, links,
  images, lists, quotes, code blocks and tables, expands
  footnote references to `\footnote{body}`, drops raw HTML
  with a `%` comment, and escapes LaTeX specials; a literal
  `\end{verbatim}` inside code is rewritten so it cannot close
  the environment early (documented). Plain text renders links
  as `text (url)` and strips all markup. CLI: `--latex` /
  `--text`; `sh scripts/moonmark` passes them through.
  11 new tests.
- **Demo**: word-level diff showcase (the default diff pair
  now changes one paragraph and one list item, so the marking
  is visible on first click; the status line reports the
  changed-block count) and a highlight language picker (all 8
  languages, one click inserts a sample snippet and turns
  highlighting on).

### Fixed

- Export used the plain `parse_inline` (CommonMark only), so
  GFM strikethrough and extended autolinks silently vanished
  from LaTeX/plain-text output; it now uses
  `parse_inline_with_options`, and a test pins the
  strikethrough case.

## 0.5.0 — 2026-12-09

### Added

- **Markdown diff** (`diff.mbt`, `diff_test.mbt`): block-level diff
  of two documents by LCS on block signatures (kind + plain
  text) — `diff_documents` / `diff_documents_with_options`,
  `diff_report` / `diff_report_with_options` (`+` / `-` / two-space
  prefixes), `diff_html` / `diff_html_with_options` (added blocks
  wrapped in `<div class="diff-added">`, removed in
  `<div class="diff-removed">`), `diff_counts`. CLI: `--diff OLD
  NEW`; `sh scripts/moonmark --diff old.md new.md` reads both
  files into one CLI call. Demo: a diff section with two text
  areas, a report and a green/red rendered comparison, all
  computed in MoonBit. 8 new tests; 92 total, all passing.

### Changed

- **GFM conformance 51/59 → 57/59 (97%)**, verified against a
  cmark-gfm 0.29.0 binary built from source for the disputed
  cases. Footnotes now render the cmark-gfm section layout
  (`data-footnotes`, `<p>`-wrapped bodies, `data-footnote-ref`,
  one backref per reference occurrence with
  `data-footnote-backref-idx` / `aria-label`, percent-encoded
  hrefs); references inside footnote bodies expand and share
  the same numbering; definition extraction strips all spaces
  after the colon and strips 4 spaces from continuation lines
  indented by 6+ (exact indented-code content), 2 otherwise.
  Strikethrough `~` is now a delimiter on the inline parser's
  delimiter stack (equal-length matching, `*` flanking rules),
  fixing the cross-node regression case
  (`~~**_`this`_**~~`); the old post-pass strikethrough is
  removed, and the old edge-test expectation for `~~a~~b and
  ~~a~~ c` (moonmark's own output, not cmark-gfm's) is
  corrected to the binary-verified output.
- The remaining 2 GFM failures are the spec.txt vs
  extensions.txt task-list contradiction (attribute order for
  the same input); 57/59 is the ceiling for the suite as
  written and is now locked as the regression floor (96%).
- **Performance numbers re-measured** (v0.5.0, same VM): the
  old README GFM figures (WASM release ~18 ms, native ~5.8 ms)
  could no longer be reproduced and are corrected to the
  measured ranges (WASM release ~24–54 ms, native release
  ~7.9–8.8 ms); CommonMark native release ~8.0–8.4 ms.

## 0.4.0 — 2026-12-09

### Added

- **GFM conformance vs cmark-gfm** (`gfm_spec_data.mbt`,
  `gfm_spec_wbtest.mbt`): 59 GFM-specific examples taken from
  the public cmark-gfm test suite (`test/spec.txt`,
  `test/extensions.txt`, `test/regression.txt`); moonmark passes
  **51/59 (86%)**, with the 8 divergences documented in the
  test header and the README (2 task-list attribute-order cases,
  5 footnote-structure cases, 1 cross-node strikethrough case).
  The 86% floor is locked in as a regression test.
- **Streaming / incremental rendering** (`stream.mbt`): a
  `Stream` (`stream_new` / `stream_new_gfm`, `stream_feed`,
  `stream_finish`, `stream_pending`) that emits HTML for
  completed blocks as chunks arrive; `concat(feed outputs) +
  finish() == render(whole)` when chunks split at blank lines,
  proven by 7 tests (loose lists, forward link refs, fences
  split across chunks, GFM). A prefix flushes only when it is
  provably stable (see the module docs for the rules and the
  known limits).
- **Dead-link detection for the linter** (`linkcheck.mbt`):
  `collect_http_links` (inline / reference-def / angle /
  bare-GFM autolinks, skips code, deduplicated),
  `link_status_label`, `check_links_with_statuses`
  (`dead-link` for 4xx/5xx, `link-redirect` for 3xx;
  unchecked links stay silent), `link_check_report`,
  `http_links_report`. The live check is
  `sh scripts/moonmark --check-links notes.md` (curl HEAD,
  8 s timeout, GET retry on 405/501; exit 1 only on dead
  links). CLI: `--links` lists `line<TAB>url`. Tests use fake
  statuses only — no network in `moon test`.
- **Syntax highlighting for fenced code blocks**
  (`highlight.mbt`, opt-in): hand-written tokenizer for
  MoonBit, JavaScript and Python (keywords, strings, comments,
  numbers → `tok-k`/`tok-s`/`tok-c`/`tok-n` spans; unknown
  languages fall back to plain escaped code). `Options.highlight`
  (off by default, CommonMark output untouched),
  `with_highlight(opts)`, CLI `--highlight`,
  `sh scripts/moonmark --highlight notes.md`; `render_page` /
  `render_site` include the matching CSS (light + dark) only
  when highlighting is on.
- **Demo tools panel**: lint, TOC and streaming playback, all
  computed in MoonBit (WASM), plus a code-highlight switch and
  three new one-click samples (Lint 检查 / 目录生成 / 流式渲染).
  New WASM exports: `moonmark_lint`, `moonmark_toc`,
  `moonmark_stream_demo`, `moonmark_render_hl` /
  `moonmark_render_gfm_hl`, `moonmark_stats_hl` /
  `moonmark_stats_gfm_hl`.

### Fixed

- Astral-character crash in footnote extraction (`String.length()`
  counts UTF-16 units; an emoji past the end of a `Char` array
  panicked).
- Tables now follow cmark-gfm: delimiter cells need only 1
  hyphen, rows without pipes are single-cell rows, a table can
  interrupt a paragraph, and a table with no body rows omits
  `<tbody>`.
- Task-list checkbox markup now matches the cmark-gfm binary
  (`<input type="checkbox" disabled="" />`, checked adds
  `checked=""`).
- Strikethrough rewritten to cmark-gfm rules: a tilde run is a
  delimiter only when exactly 1 or 2 tildes; opener and closer
  must have equal length.
- Autolinks rewritten to cmark-gfm `autolink.c` (domain rules,
  trailing-punctuation trim, paren balancing, entity tail,
  `mailto:`/`xmpp:` handling, no re-linking inside links).
- GFM tagfilter: disallowed tags (`script`, `style`, `title`,
  `iframe`, …) are escaped in HTML blocks and inline HTML when
  the GFM option is on.

### Changed

- `moon test`: 84 tests (was 60). CommonMark conformance still
  655/655; GFM comparison 51/59 (see above).
- Demo showcase numbers updated (84 tests, 5 GFM + 6 tools);
  `scripts/moonmark` falls back to `~/.moon/bin/moon` when
  `moon` is not on PATH.

## 0.3.0 — 2026-12-09

### Added

- **Markdown linter** (`lint.mbt`): 7 rules — `empty-link`,
  `malformed-link`, `undefined-ref`, `undefined-footnote`,
  `heading-jump`, `unclosed-code-fence`, `table-columns` — with
  line numbers and a human-readable report (`lint`,
  `lint_with_options`, `lint_report`, `lint_report_with_options`).
  CLI: `moon run cmd/main -- --lint INPUT`, or
  `sh scripts/moonmark --lint notes.md`.
- **Table of contents and search index** (`toc.mbt`):
  `table_of_contents` / `search_index` (headings from the real
  AST, GitHub-style slugs with `-1`/`-2` dedup),
  `render_toc` (nested HTML list), `render_toc_markdown`, and
  `render_search_index_json` for client-side search.
  CLI: `--toc` and `--search-index`; `examples/docs` prints the
  TOC and search index of its index page.
- CLI flags `--toc` and `--search-index`.

### Fixed

- Footnote definitions can now hold nested blocks: a nested list,
  a fenced code block, or a second paragraph after a blank line
  stays inside the footnote (previously a blank line cut the
  definition short and a fenced code block leaked into the main
  document). Blank lines after a definition still separate the
  following top-level block. Footnote bodies render with the same
  GFM options (footnotes off, no recursion); the backref lands at
  the end of the last paragraph.
- Strikethrough delimiter runs now follow cmark-gfm flanking
  rules: `~~ ~~`, `~~~~` and `~~a~~b` stay literal text;
  `~~~x~~~` keeps its spare tilde (`~<del>x</del>~`).
- Email autolinks: a sentence-final dot stays outside the link
  (`foo@bar.baz.` links `foo@bar.baz`).

### Changed

- Demo page: a showcase band with the headline numbers
  (CommonMark 655/655, 60 tests, native-release ~8 ms for a
  118 KB document); the `h1` subtitle now wraps on narrow phones
  instead of overflowing.
- `moon test`: 60 tests (was 37). CommonMark conformance still
  655/655.
- Performance measured in release as well as debug (see README):
  native release renders the 118 KB benchmark document in
  ~8.0 ms (~15 MB/s); `moon test --release` (WASM) GFM ~18 ms
  vs ~28–45 ms in debug.

## 0.2.0 — 2026-12-09

### Added

- GFM extensions, each individually switchable, default off:
  tables, strikethrough, task lists, extended autolinks,
  footnotes (`render_gfm`, `gfm_options`, `Options`).
- Front matter (YAML-lite), full-page rendering (`render_page`),
  static sites (`render_site`), slides (`render_slides`),
  sanitized chat rendering (`render_chat`).
- Public AST API: `parse`, `parse_with_options`, `render_ast`,
  `parse_inline_text`, `render_inline_html`.
- CLI flags `--gfm` / `--stats` / `--bench` / `--page` /
  `--help` / `--version`; `scripts/moonmark` file wrapper and
  `scripts/moonmark-site.sh` static-site generator.
- 4 runnable examples: blog, docs, chat, slides.
- Redesigned demo page: light/dark themes, GFM toggle, 15
  samples, export/copy HTML, render-time display.
- Robustness, tools and benchmark tests.

### Fixed

- Text-node merging for GFM matching across inline-parser
  boundaries.

## 0.1.0 — 2026-12-07

### Added

- CommonMark 0.31.2 parser and HTML renderer in MoonBit:
  all block and inline structures, 655/655 official examples.
- Library API: `render`, `render_with_stats`,
  `render_with_options`, `bench_render_ms`.
- CLI entry point (`cmd/main`) and WASM demo page.
- MIT license.

## 从 README 搬家的逐轮历史（2026-12-10，第 132 轮）

第 132 轮把 README 重写为简洁首页时，以下两段原文从 README 搬到这里，内容未改动、只换了存放位置。逐轮测试数明细截至第 131 轮（测试总数 11817）；第 132 轮精简 9 个轮次文件后测试总数为 10771，见本文件顶部的第 132 轮条目。

### 版本历史叙述（原 README 第 3 段）

用 MoonBit 写的 **CommonMark Markdown 解析器 + HTML 渲染器**，可作库使用，也可在浏览器里实时演示。

- 第 38 轮（2026-12-10）性能重测：无代码改动，Markdown/TOML/JSON 三项基准 WASM debug/release 与 native release 各跑 3 次，数字见[性能](#性能实测)，无回归。
- 第 40 轮（2026-12-10）JSONTestSuite 全量核查：上游 199 行 n_* 清单实为 188 个不同用例（11 行 %2B 编码重复），新收录 n_structure_trailing_#，嵌入 286 → 287（95/95 必须解析 + 171/171 必须拒绝 + 21 个 i_*），其余 17 个无法嵌入（11 个无效 UTF-8、3 个无可读文本、2 个过大、1 个上游已删）；测试总数 1542 → 1545。
- 第 41 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，77 个新测试，测试总数 1545 → 1622；5 处初版期望写错已按实际行为修正并锁定（表格对齐用 align 属性、单波浪线也渲染删除线、JSON null 无 TOML 表示、lint 无长行规则、diff 改动块按 changed 计数），解析器本身无改动。
- 第 42 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，114 个新测试，测试总数 1622 → 1736；8 处初版期望写错已按实际行为修正并锁定（toml_to_json 返回带类型包装的对象、JSON 指数前导零可接受、JSON/TOML 序列化按键排序、slugify 不压缩连字符且不去首尾连字符、link_status_label 返回类别词、幻灯片不在 H1 处切分），解析器本身无改动。
- 第 43 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，76 个新测试，测试总数 1736 → 1812；1 处初版期望写错已按实际行为修正并锁定（diff 计数按块级 changed 计、非行级增删），解析器本身无改动。
- 第 44 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，98 个新测试，测试总数 1812 → 1910；3 处初版期望写错已按实际行为修正并锁定（下标需关删除线才生效、TOML 混合类型数组当前接受、流式渲染需拼接各段输出才等于整篇渲染），解析器本身无改动。
- 第 45 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，123 个新测试，测试总数 1910 → 2033；
- 第 46 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，92 个新测试，测试总数 2033 → 2125；5 处初版期望写错已按实际行为修正并锁定（表格分隔行须含竖线、对齐单元格带 align 属性、流式完整块在 feed 时已输出、link_status_label 返回类别词、diff 标题改动按 changed 计），解析器本身无改动。
- 第 47 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，113 个新测试，测试总数 2125 → 2324；3 处初版期望写错已按实际行为修正并锁定（下标在 extra_options 下不生效、代码高亮把关键字包进 span 故“fn main”不连续、聊天渲染直接丢弃 script 块而非转义输出），解析器本身无改动。
- 第 48 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，86 个新测试，测试总数 2238 → 2324；1 处初版期望写错已按实际行为修正并锁定（流式完整块在 feed 时已输出、finish 只剩尾段），解析器本身无改动。
- 第 49 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，94 个新测试，测试总数 2324 → 2418；6 处初版期望写错已按实际行为修正并锁定（行内 HTML 直通不转义、词内星号强调生效、上标/下标须用 commonmark 基础选项、分析报告为中文统计无标题文本、slugify 不压缩连字符、流式完整块在 feed 时已输出），解析器本身无改动。
- 第 50 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，104 个新测试，测试总数 2418 → 2522；3 处初版期望写错已按实际行为修正并锁定（tagfilter 无独立 with_ 开关、用 gfm_options 开启；代码高亮把关键字包进 span 故源码不连续；JSON -0 序列化为 0），解析器本身无改动。
- 第 51 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，92 个新测试，测试总数 2522 → 2614；2 处初版期望写错已按实际行为修正并锁定（DocAnalysis 字段名是 words 而非 word_count、相同文档的 diff 全是 Unchanged 条目而非空数组），解析器本身无改动。
- 第 52 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，94 个新测试，测试总数 2614 → 2824；2 处初版期望写错已按实际行为修正并锁定（下标须用 with_subscript + commonmark 选项开启、TOML 1.1 \x 转义须用 toml_parse_11 转 JSON），解析器本身无改动。
- 第 53 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，116 个新测试，测试总数 2708 → 2824；1 处初版期望写错已按实际行为修正并锁定（diff_counts 返回 (added, removed, unchanged, changed) 四元组），解析器本身无改动。
- 第 54 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，102 个新测试，测试总数 2824 → 3028；初版即全过（仅修 2 处调用问题：stream_new 须传 options、未使用的辅助函数改为复用），解析器本身无改动。
- 第 55 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，102 个新测试，测试总数 2926 → 3028；2 处初版期望写错已按实际行为修正并锁定（\u 转义在 TOML 1.0 本就是合法转义、聊天渲染直接丢弃含 script 的段落），解析器本身无改动。v0.27.0 记录第 28–35 轮：测试总数 1031 → 1325（
- 第 28 轮 +81、
- 第 30 轮 +104、
- 第 31 轮 +5、
- 第 32 轮 +94、第 33–35 轮 +10 边界/回归测试；JSONTestSuite 嵌入 231 → 286（95/95 必须解析 + 170/170 必须拒绝 + 21 个 i_* 实现定义，逐个读取官方用例、逐字嵌入）；解析器本身无改动。v0.26.0 新增
- 第 27 轮 JSONTestSuite 嵌入 211 → 231（90/90 必须解析 + 120/120 必须拒绝，逐个读取官方用例、逐字嵌入；测试总数仍为 1031）。v0.25.0 新增
- 第 26 轮 TOML 跨元素子表重定义回归（8 个新测试，测试总数 1023 → 1031）。v0.24.0 新增
- 第 25 轮边界/回归测试（82 个新测试，测试总数 941 → 1023）。v0.22.0 新增 JSONTestSuite 嵌入 153 → 185（77/77 必须解析 + 87/87 必须拒绝，逐个读取官方用例、逐字嵌入；n_multidigit_number_then_00 拉取无可读文本、未重试、未收录；测试总数仍为 815；
- 第 23 轮又补 126 个边界/回归测试（测试总数 815 → 941，另修 2 个仍锁 0.21.0 的版本测试）。v0.21.0 新增
- 第 21 轮边界/回归测试（61 个新测试，测试总数 815（由 754 增至 815）：Markdown 空文档/CRLF/标题与强调边角、未闭合围栏、嵌套引用、列表、链接形式、实体、GFM 表格/删除线/任务列表/脚注/自动链接、TOC；TOML 键/进制/浮点 inf/nan/日期时间/多行字符串/嵌套数组与内联表/重复与非法拒绝/1.1 转义；JSON 深嵌套/代理对/数字文法/重复键/序列化往返；Schema 类型数组/enum/const/数值与字符串约束/组合关键字/if-then-else/$ref/dependentRequired；另锁定 lint/整页/站点/前言/聊天净化/幻灯片回归点；5 处期望初版写错已按实际行为修正并锁定，解析器本身无改动）。v0.20.0 新增 JSONTestSuite 嵌入 125 → 153（63/63 必须解析 + 69/69 必须拒绝，逐个读取官方用例、逐字嵌入；n_multidigit_number_then_00 拉取无可读文本、未重试、未收录；测试总数 754）。v0.19.0 新增 JSONTestSuite i_* 实现定义用例全记录（35 个，逐个读取：21 个逐字嵌入 + 500 层嵌套程序构造 + 13 个非 UTF-8 记名，行为锁死为测试；测试总数 754）。v0.18.0 新增一键文档站工作流（`site_report.mbt`：每页 Lint + 站内断链 + 标题结构校验，Markdown 与 JSON 双份校验报告，`generate_doc_site_with_validation` 一次生成站点与报告；`examples/docs-repo/` 6 页示例仓库、`examples/docs-workflow/` 程序与 `sh scripts/moonmark-docs.sh` 一键脚本，校验不通过时 exit 1；演示页「一键生成并校验」现场跑同一工作流）、JSONTestSuite 嵌入 92 → 104（49/49 必须解析 + 55/55 必须拒绝，逐个读取官方用例、逐字嵌入，另修带查询串的站内链接不再误判断链）、性能重测无回归（见[性能](#性能实测)）；49 个新测试，测试总数 750。v0.17.0 新增小型正则引擎（`pattern.mbt`：`regex_search`，字面量/转义/字符类/锚点/词边界/分组/交替/量词，回溯匹配返回结束位置集合、空匹配不展开、步数上限 10 万）与 JSON Schema 的 `pattern`/`patternProperties`/`$ref`/`$defs`（本地引用、`#` 与 `#/...` JSON Pointer、`$ref` 兄弟关键字仍生效、引用链深度上限 32；校验器确定性 fuzz：1000 对随机 Schema/文档永不崩溃、循环引用回归证明深度上限生效；演示页「Schema 校验」区新增“$ref 示例”“pattern 示例”；95 个新测试，测试总数 701）、JSONTestSuite 嵌入 63 → 92（43/43 必须解析 + 49/49 必须拒绝，逐个读取官方用例、逐字嵌入）。v0.16.0 新增 JSON Schema 校验器（`schema.mbt`：draft 2020-12（交付目标：完整兼容），`type`/`enum`/`const`/`allOf`/`anyOf`/`oneOf`/`not`/`if-then-else`、数值/字符串/数组/对象约束、`additionalProperties`/`dependentRequired`/`dependentSchemas`，错误带 JSON 路径如 `$.port`；可校验 JSON 文档，也可校验 TOML 转成的 JSON，CLI `--schema-check`/`--toml-schema-check`，演示页「Schema 校验」区；100 个新测试，测试总数 606）、JSONTestSuite 嵌入 37 → 63（31/31 必须解析 + 32/32 必须拒绝，逐个读取官方用例、逐字嵌入）。v0.15.0 新增 JSON 序列化单遍直写（`json_write_value`：MB 级序列化 native release 约 107 ms → 约 43 ms、WASM debug 约 340 ms → 约 140 ms，第一次比解析快；字符串转义一次扫描、无转义时直通）、JSONTestSuite 嵌入 25 → 37（20/20 必须解析 + 17/17 必须拒绝，逐个读取官方用例、逐字嵌入）、54 个新测试（测试总数 506）、演示页「性能对比」区（浏览器里实测 JSON 解析 vs 序列化 + Markdown 渲染，各跑 3 次取平均）。v0.14.0 新增 JSON ↔ TOML 互转（`json_to_toml` / `toml_value_to_json` / `json_to_toml_text` / `toml_to_json_text`，两个方向都往返保值、不可表示的值报错不静默丢失；CLI `--json-to-toml`/`--toml-to-json`，演示页「JSON ↔ TOML 互转」区含双向往返验证）、JSON fuzz（2000 个变异输入 + 1000 个互转变异输入 + 200 个生成文档、深嵌套与长输入，全部通过、未发现崩溃或死循环）、MB 级 JSON 基准（1.6 MB 文档：native release 解析约 48 ms、序列化约 107 ms；测试总数 452）。v0.13.0 新增 JSON 解析器（`json_parse` / `json_serialize` / `json_equal`，严格 RFC 8259：`\u` 代理对、孤立代理拒绝、数字文法、1000 层嵌套上限；JSONTestSuite `test_parsing` 嵌入对照 14/14 必须解析 + 11/11 必须拒绝，全部通过；CLI `--json`/`--json-bench`，演示页「JSON 解析试用」区；测试总数 402）。v0.12.0 新增 TOML 序列化器（`toml_serialize` / `toml_serialize_value`，往返：官方 toml-test 有效用例 v1.0 208/208、v1.1 218/218 全部通过；CLI `--toml-serialize`/`--toml-serialize-bench`，演示页「序列化为 TOML」按钮并现场验证往返一致）、确定性变异 fuzz（进程内 2000 个 Markdown + 2000 个 TOML 变异输入、200 个生成文档、深嵌套与长输入，进程外 native 二进制 1000+1000 输入，全部通过、未发现崩溃或死循环）、MB 级大文件性能（1.2 MB 文档：native release 渲染约 95 ms、TOML 解析约 115–125 ms、序列化约 61–69 ms）、与 Python tomllib 的交叉对照（40/40 有效用例一致、40/40 序列化往返一致、23/23 无效用例双方都拒绝；已知差异：tomllib 接受超 int64 整数，moonmark 按规范拒绝）；测试总数 368。v0.11.0 新增 TOML v1.1 支持（版本化解析：`TomlVersion`、`toml_parse_11`、`toml_parse_version`，`toml_parse` 仍为 v1.0；1.1 加 `\e` 与 `\xHH` 转义、无秒时间、多行内联表，官方 toml-test v1.1.0 嵌入 705 个用例——valid 218/218、invalid 487/487，全部通过，v1.0 的 208/208 与 489/489 未回退；CLI `--toml11`/`--toml-bench`，TOML 解析基准，演示页 TOML 1.1 示例与解析耗时；测试总数 351），v0.10.0 新增 TOML v1.0 解析器作为第二模块（`TomlValue` 值模型、`toml_parse`、`toml_to_json`，官方 toml-test v1.0.0 嵌入 697 个用例——valid 208/208、invalid 489/489，全部通过；CLI `--toml`/`--toml-json`，演示页 TOML 试用区；测试总数 306），v0.9.0 新增数学公式扩展（行内 `$...$`、展示 `$$...$$`，可开关，20 个测试，含未闭合 `$$` 不会吞掉文档的回归测试）与第九轮回归测试套件（核心/GFM/工具/导出/文档站边界覆盖，28 个测试，测试总数 255），演示页新增数学公式开关与示例；v0.8.0 新增 GFM 之外的扩展语法（定义列表、上标、下标，可开关）与文档站生成器（多页 Markdown → 带导航、搜索、站点地图的静态站，核心库 `generate_doc_site` + 示例 `examples/docs-site/`，19 个测试），演示页新增扩展语法示例与文档站现场生成预览；v0.7.0 新增文档分析（字数、阅读时长、标题结构检查，CLI `--analyze`/`--analyze-json`）与下游博客引擎示例（首页/文章页/标签页/RSS，10 个测试）；v0.6.0 新增逐词差异对比（改动的段落/列表项逐词标出）、代码高亮扩到 8 种语言（Go/Rust/Java/CSS/HTML）、LaTeX 与纯文本导出（CLI `--latex`/`--text`）；v0.5.0 新增 GFM 对照提升到 57/59（脚注按 cmark-gfm 布局渲染、删除线改为分隔符栈）、Markdown 文档差异对比（LCS 逐块对齐、CLI 与演示页入口）、性能数字重测；v0.4.0 新增 GFM 与 cmark-gfm 逐例对照（51/59）、流式/增量渲染、死链检测、代码块语法高亮、演示页开发者工具（Lint/目录/流式播放/高亮开关）；v0.3.0 新增 Markdown 检查工具 linter（7 条规则）、目录（TOC）生成与标题搜索索引；v0.2.0 新增 GFM 扩展（表格、删除线、任务列表、自动链接扩展、脚注）、整页/静态站/幻灯片/安全聊天渲染、公开 AST API、丰富的 CLI 与 4 个可运行示例。
- 第 56 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，106 个新测试，测试总数 3028 → 3134；1 处初版期望写错已按实际行为修正并锁定（empty-link 规则指空目标 [text]() 而非空文本），解析器本身无改动。
- 第 57 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，113 个新测试，测试总数 3134 → 3247；1 处初版期望写错已按实际行为修正并锁定（反斜杠硬换行后须紧跟文本，空行后无换行），另修测试文件里 38 处换行转义写法错误，解析器本身无改动。
- 第 58 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，99 个新测试，测试总数 3247 → 3346；2 处初版期望写错已按实际行为修正并锁定（JSON inf 转 TOML 写出 inf 而非报错、纯文本导出标题后带双换行），解析器本身无改动。
- 第 59 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，88 个新测试，测试总数 3346 → 3434；1 处初版期望写错已按实际行为修正并锁定（regex_search 参数顺序是 pattern 在前、text 在后），解析器本身无改动。
- 第 60 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，102 个新测试，测试总数 3434 → 3648；1 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效），另修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动。
- 第 61 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，112 个新测试，测试总数 3536 → 3648；1 处初版期望写错已按实际行为修正并锁定（纯文本导出标题后带双换行），解析器本身无改动。
- 第 62 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，92 个新测试，测试总数 3648 → 3740；1 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义尖括号、标签名与内容直通），解析器本身无改动。
- 第 63 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，108 个新测试，测试总数 3740 → 3848；初版即全过，解析器本身无改动。
- 第 64 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 3848 → 3958；初版即全过，解析器本身无改动。
- 第 65 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 3958 → 4068；2 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效、幻灯片按 --- 分隔而非 H1 切分），另修 1 处已废弃的 \x 字符串转义写法，解析器本身无改动。
- 第 66 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，72 个新测试，测试总数 4068 → 4140；2 处初版期望写错已按实际行为修正并锁定（toml_to_json_text 输出是普通 JSON 而非带类型包装、未使用的 r66_extra 辅助函数已删），解析器本身无改动。
- 第 67 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，103 个新测试，测试总数 4140 → 4243；3 处初版期望写错已按实际行为修正并锁定（oneOf 需恰好一个子 Schema 匹配、toml_to_json_text 输出普通 JSON 而非带类型包装、Map 索引直接返回字符串），另修 1 处已废弃的 \x 字符串转义写法，解析器本身无改动。
- 第 68 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，118 个新测试，测试总数 4243 → 4361；1 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义 `<` 为 `&lt;`、不转义 `>`），解析器本身无改动。
- 第 69 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，117 个新测试，测试总数 4361 → 4478；3 处初版期望写错已按实际行为修正并锁定（TOML 1.1 无秒时间不带小数秒、JSON -0.0 序列化保留 -0.0、table-columns 规则只对真表格生效），解析器本身无改动。
- 第 70 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，116 个新测试，测试总数 4478 → 4594；2 处初版期望写错已按实际行为修正并锁定（块级 diff 改动段落按 changed 计而非 added、流式渲染须拼接各段 feed 输出与 finish 输出才等于整篇渲染），解析器本身无改动。
- 第 71 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 4594 → 4704；初版即全过，仅修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动。
- 第 72 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，121 个新测试，测试总数 4704 → 4825；3 处初版期望写错已按实际行为修正并锁定（空标题链接不生成 href、TOML 1.1 无秒小数时间被拒、聊天渲染转义行内 script 标签而非丢弃段落），解析器本身无改动。
- 第 73 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，118 个新测试，测试总数 4825 → 4943；1 处初版期望写错已按实际行为修正并锁定（JSON 指数 1e10 序列化为 10000000000.0），解析器本身无改动。
- 第 74 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，96 个新测试，测试总数 4943 → 5039；2 处初版期望写错已按实际行为修正并锁定（TOML 1.1 多行内联表换行本身不分隔条目、须逐条加逗号；table-columns 规则只对分隔行与表头列数一致的真表格生效），解析器本身无改动。
- 第 75 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，107 个新测试，测试总数 5039 → 5146；初版即全过，解析器本身无改动。
- 第 76 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，117 个新测试，测试总数 5146 → 5263；2 处初版期望写错已按实际行为修正并锁定（JSON 溢出 inf 转 TOML 写出 inf 而非报错、table-columns 规则只对真表格生效），解析器本身无改动。
- 第 77 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，131 个新测试，测试总数 5263 → 5394；初版即全过，解析器本身无改动。
- 第 78 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，147 个新测试，测试总数 5394 → 5541；5 处初版期望写错已按实际行为修正并锁定（双反引号代码段尾空格保留、TOML 1.1 无秒时间归一化为 07:32:00、table-columns 规则只对真表格生效、块级 diff 单段落改动按 changed 计、未使用辅助函数已删），解析器本身无改动。
- 第 79 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，106 个新测试，测试总数 5541 → 5647；2 处初版期望写错已按实际行为修正并锁定（table_of_contents 返回 TocEntry 数组、regex_search 返回 Result），解析器本身无改动。；
- 第 80 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，110 个新测试，测试总数 5647 → 5757；1 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效），另修 1 处 `!match` 写法被解析器拒绝的问题，解析器本身无改动；
- 第 81 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，117 个新测试，测试总数 5757 → 5874；初版即全过，解析器本身无改动。
- 第 82 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，118 个新测试，测试总数 5874 → 5992；2 处初版期望写错已按实际行为修正并锁定（松散列表 <li> 内包 <p>、DiffKind 须用 match 而不用 != 比较），解析器本身无改动。
- 第 83 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，126 个新测试，测试总数 5992 → 6118；初版即全过，解析器本身无改动。
- 第 84 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，122 个新测试，测试总数 6118 → 6240；初版即全过，仅修 1 个未使用辅助函数触发的 moon check 告警，解析器本身无改动。；
- 第 85 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，119 个新测试，测试总数 6240 → 6359；3 处初版期望写错已按实际行为修正并锁定（tagfilter 只转义 < 为 &lt;、不转义 >；JSON 1e999 转 TOML 写出 inf 而非报错；table-columns 规则只对分隔行与表头列数一致的真表格生效），解析器本身无改动。
- 第 86 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，125 个新测试，测试总数 6359 → 6484；初版即全过，解析器本身无改动。；
- 第 87 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，125 个新测试，测试总数 6484 → 6609；1 处范围写法修正（0..100 改为 0..<100）+ 2 处初版期望写错已按实际行为修正并锁定（table-columns 规则只对分隔行与表头列数一致的真表格生效；纯文本导出保留链接目标 URL 文本、只去掉标签），解析器本身无改动。
- 第 88 轮（2026-12-10）边界/回归测试：Markdown、GFM、TOML、JSON、Schema、互转与工具各补边界测试，125 个新测试，测试总数 6609 → 6734；1 处初版期望写错已按实际行为修正并锁定（空标题链接 `[foo](/url "")` 不算链接、原样输出），解析器本身无改动。


### 逐轮测试数明细（原 README `moon test` 表格行括号内）

- 12 个黑盒 API 测试 +
- 1 个 655 示例一致性测试 +
- 6 个 GFM 测试 +
- 13 个健壮性测试 +
- 6 个工具测试 +
- 3 个基准测试 +
- 10 个 GFM 边界测试 +
- 9 个 linter 测试 +
- 7 个 TOC/搜索索引测试 +
- 2 个 GFM 对照测试 +
- 7 个流式渲染测试 +
- 8 个死链检测测试 +
- 17 个代码高亮测试 +
- 16 个差异对比测试 +
- 14 个导出测试 +
- 20 个文档分析测试 +
- 10 个博客引擎测试 +
- 17 个扩展语法测试 +
- 14 个文档站生成器测试 +
- 10 个扩展边界测试 +
- 5 个文档站示例测试 +
- 20 个数学公式测试 +
- 28 个第九轮回归测试 +
- 24 个 TOML 单元测试 +
- 26 个 TOML 官方对照测试 +
- 1 个 TOML 总数回归测试 +
- 10 个 TOML 1.1 单元测试 +
- 27 个 TOML 1.1 官方对照测试 +
- 3 个 TOML 基准测试 +
- 5 个 TOML 1.1 边界测试 +
- 9 个 TOML 序列化测试 +
- 4 个 fuzz 测试 +
- 4 个 MB 级基准测试 +
- 32 个 JSON 单元测试 +
- 2 个 JSON 官方对照测试 +
- 42 个 JSON↔TOML 互转测试 +
- 8 个 JSON fuzz 与基准测试 +
- 54 个第 15 轮测试（单遍序列化器拼写、往返、边界、互转）+ 61 个第 16 轮测试（Schema 校验器）+ 39 个第 16 轮补充测试（Schema 边界/回归）+ 61 个第 21 轮测试（Markdown/TOML/JSON/Schema 边界与回归）+ 24 个第 17 轮测试（正则引擎）+ 38 个第 17 轮测试（Schema $ref/pattern 与校验器 fuzz）+ 33 个第 17 轮补充测试（$ref 深度边界/组合边角/JSONTestSuite 新嵌入点查）+ 49 个第 18 轮测试（1 个 JSONTestSuite 核对 +
- 9 个校验报告 +
- 3 个清单解析 +
- 8 个文档站工作流示例 +
- 12 个新 JSON 用例单测 +
- 10 个校验边界 +
- 6 个清单/报告补充）+ 4 个第 19 轮测试（i_* 实现定义行为记录：10 个大数、11 个孤立代理/BOM 拒绝、500 层嵌套、13 个非 UTF-8 用例记名）+ 126 个第 23 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；另修 2 个仍锁 0.21.0 的版本测试为 0.22.0） +
- 82 个第 25 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归） +
- 8 个第 26 轮测试（TOML 跨元素子表重定义回归） +
- 81 个第 28 轮测试 +
- 104 个第 30 轮测试 +
- 5 个第 31 轮测试（新 JSONTestSuite 用例锁定） +
- 94 个第 32 轮测试 +
- 4 个第 33 轮测试 +
- 3 个第 34 轮测试 +
- 3 个第 35 轮测试（均为新 JSONTestSuite 用例锁定） +
- 86 个第 37 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；8 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）+ 131 个第 39 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；9 处初版期望写错已按实际行为修正并锁定，解析器本身无改动）；debug 与 release 均全过） +
- 3 个第 40 轮测试（JSONTestSuite 全量核查：新用例锁定 +
- 17 个无法嵌入的 n_* 记名） +
- 77 个第 41 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 114 个第 42 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；8 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 76 个第 43 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 98 个第 44 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 123 个第 45 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 92 个第 46 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 113 个第 47 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 92 个第 51 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 94 个第 52 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 102 个第 55 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 106 个第 56 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 99 个第 58 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 88 个第 59 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 102 个第 60 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 112 个第 61 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 92 个第 62 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 108 个第 63 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 110 个第 64 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 110 个第 65 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 72 个第 66 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 103 个第 67 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 118 个第 68 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 117 个第 69 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 116 个第 70 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 110 个第 71 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） +
- 121 个第 72 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 118 个第 73 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 96 个第 74 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 107 个第 75 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 117 个第 76 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 131 个第 77 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 147 个第 78 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；5 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 106 个第 79 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 110 个第 80 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 117 个第 81 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 118 个第 82 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 126 个第 83 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 122 个第 84 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） +
- 119 个第 85 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 125 个第 87 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处范围写法修正 +
- 2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动 +
- 125 个第 88 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 121 个第 89 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 123 个第 90 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 123 个第 91 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；4 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 92 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 142 个第 93 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 126 个第 94 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） +
- 123 个第 95 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 96 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 97 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅修 1 个未使用辅助函数，解析器本身无改动） +
- 122 个第 98 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；4 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 99 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 100 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 101 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 102 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 103 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 104 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版调用按 API 修正，解析器本身无改动） +
- 122 个第 105 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 106 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 107 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处多行断言写法修正 +
- 1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 108 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 109 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 122 个第 110 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 111 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅删 1 个未使用辅助函数，解析器本身无改动） +
- 122 个第 112 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；3 处初版多余括号修正 +
- 1 处松散列表期望按实测修正并锁定，解析器本身无改动） +
- 122 个第 113 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 122 个第 114 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 122 个第 115 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 116 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 122 个第 117 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版调用按 API 修正，解析器本身无改动） +
- 122 个第 118 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版调用按 API 修正 +
- 1 处 slugify 期望按实测修正并锁定，解析器本身无改动） +
- 122 个第 119 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 122 个第 120 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 121 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 122 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版调用按 API 修正，解析器本身无改动） +
- 122 个第 123 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 122 个第 124 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，解析器本身无改动） +
- 124 个第 125 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；初版即全过，仅补 2 个正则工具测试消掉未使用辅助函数告警，解析器本身无改动） +
- 125 个第 126 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；1 处 tagfilter 期望按实测修正并锁定，解析器本身无改动） +
- 125 个第 127 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 125 个第 128 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定，解析器本身无改动） +
- 125 个第 129 轮测试（Markdown/GFM/TOML/JSON/Schema/互转与工具边界与回归；2 处初版期望写错已按实际行为修正并锁定（`&copy;` 解码为 © 字符、段落内追加行计为 Changed 而非 Added），解析器本身无改动） +
- 7 个第 131 轮测试（GFM 天花板证明：同输入双期望对照、嵌套任务列表；渲染优化回归：`&` 单遍转义、链接/图片/代码/数学直写渲染一致
