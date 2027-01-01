<!--
  Homepage content source. scripts/build_home.py renders this file
  with moonmark itself (moon run cmd/main -- --gfm) and injects each
  section into demo/index.template.html at the matching
  {{home:NAME}} placeholder, producing demo/index.html.
  Interactive editor/tool widgets stay hand-written in the template.
-->

<!-- section:hero -->

# 文档 + 配置 + 工具<br><span class="grad">一库全包</span>

不只是 Markdown 解析器：CommonMark 655/655 全过，YAML / TOML / JSON
解析互转与键位置，CLI / Action / MCP 工具链。下面就是它本身：
在浏览器里实时运行，文档不上传。

<!-- section:badges -->

- v<span id="version-badge">0.37.0</span>
- 文档：CommonMark 655/655 · GFM
- 配置：YAML · TOML · JSON · Schema
- 工具：CLI · Action · MCP · 文档站

<!-- section:metrics -->

- **655/655**

  CommonMark 0.31.2 官方示例 · 100% 通过

- **4747**

  moon test 全部通过（main 未发布；含 TOML、JSONTestSuite、
  yaml-test-suite 348 例。已发布 v0.37.0 为 4730 测试 / 343 例）

- **1.63 ms**

  native release 渲染 100 KB 文档（62.7 MB/s，2026-12-28 实测）

- **59/59**

  GFM 对照 cmark-gfm 公开测试集 · 按上游归一化比对（属性顺序/自闭合忽略）

<!-- section:story -->

## 真实用户在用

外部项目 [latticelog](https://github.com/wehhew/latticelog)
用 moonmark 的 YAML 解析做离线 K8s 清单审计。

据其作者实测：Argo CD 官方清单 59/59 文档跑通；
ingress-nginx 与 cert-manager 与 PyYAML 对拍 0 差异；
体积增量约 17 KB。[读完整故事](./story.html)

<!-- section:apps-intro -->

## 不只是解析器

同一个库长出的真实应用，每一个都能直接用。

<!-- section:tools-intro -->

## 工具集

同一个库的其它能力，全部在浏览器里由 MoonBit 现场计算。

<!-- section:tool-ast -->

### AST 视图

解析出的抽象语法树，随输入实时更新 · 与渲染用的是同一棵树（与编辑器的渲染设置一致）

<!-- section:tool-dev -->

### 开发者工具

由 MoonBit 实时计算 · 作用于上方输入框里的文档

<!-- section:tool-diff -->

### 文档差异对比

两个版本的 Markdown，逐块对比，改动的块逐词标出 · 由 MoonBit 计算（GFM 开启）

<!-- section:tool-toml -->

### TOML 解析试用

输入 TOML 文本，MoonBit 现场解析并输出规范化 JSON · 与 `moon run cmd/main -- --toml` 相同；v1.1 加 `--toml11`

<!-- section:tool-json -->

### JSON 解析试用

输入 JSON 文本，MoonBit 现场解析并输出规范化 JSON（键已排序） · 与 `moon run cmd/main -- --json` 相同

<!-- section:tool-yaml -->

### YAML 解析试用

输入 YAML 文本，MoonBit 现场解析并输出规范化 JSON（键已排序） · 与 `moon run cmd/main -- --yaml` 相同；支持块/流集合、块标量、锚点别名、多文档、显式 `?` 键、核心标签、复杂键、多行标量折叠

<!-- section:tool-convert -->

### 配置文件转换

YAML / TOML / JSON 任意互转，自动识别输入格式，语法与 JSON Schema 校验，由 MoonBit 现场计算 · [打开配置转换工具](./config.html) · 命令行同款 `moon run cmd/main -- --convert=yaml 'a = 1'`；下方小工具是 JSON ↔ TOML 快速版

<!-- section:tool-html2md -->

### HTML → Markdown

把 HTML 转回 Markdown，由 MoonBit 现场计算 · 与 `moon run cmd/main -- --html-to-md` 相同；往返保留含义、不保证逐字相同（引用式链接变行内链接、软换行变空格、代码围栏信息串只留首词，见 README）

<!-- section:tool-schema -->

### Schema 校验

用 JSON Schema 校验 JSON 或 TOML 配置，由 MoonBit 现场计算 · 与 `moon run cmd/main -- --schema-check` / `--toml-schema-check` 相同；TOML 会先转成 JSON（日期时间算字符串）

<!-- section:tool-perf -->

### 性能对比

点「在浏览器里实测」，MoonBit 现场生成约 200 KB 的 JSON 文档和约 100 KB 的 Markdown 文档，各跑 3 次取平均 · 数字来自你这台机器、这个浏览器，不是写死的

<!-- section:tool-perf-note -->

参考值（2026-12-10 实测，1.6 MB JSON 文档，native release，10 次平均）：解析约 48 ms（约 34 MB/s），序列化约 43 ms（约 38 MB/s）。Markdown 渲染的完整基准见性能基准页。

<!-- section:tool-blog -->

### 下游项目：博客引擎

一个真正用 moonmark 当库的项目 · 不是演示用的假数据

<!-- section:tool-blog-body -->

博客引擎在 `examples/blog-engine/`：它自己不解析 Markdown，只调用 moonmark 的公开 API（`render_page`、`analyze_document`、`to_plain_text`），把 3 篇示例文章变成首页、文章页、标签页和 RSS 订阅源。运行它：

```
moon run examples/blog-engine
moon test   # 博客引擎有 10 个测试，含排序、标签页、RSS 转义
```

它证明 moonmark 是基础设施：别的 MoonBit 项目可以直接依赖它做内容渲染，而不用自己再写一个解析器。

<!-- section:tool-docsite -->

### 下游项目：文档站生成器

多页 Markdown → 带导航、搜索、站点地图的静态站 · 由 MoonBit 现场生成

<!-- section:tool-docsite-body -->

点「生成文档站」，MoonBit 会现场生成一个 3 页的示例站（首页、3 个文档页、搜索页、搜索索引、站点地图）。生成的文件列在下面，点文件名可以在下方预览；站内链接在 iframe 预览里无法跳转（没有真实的服务器路径），想看完整站点可以运行 `moon run examples/docs-site`。

点「一键生成并校验」，MoonBit 会现场跑完整的一键工作流：6 页示例站（`examples/docs-repo/` 的内容）+ 校验报告。示例站的故障排查页故意留了一个断链和一个跳级标题，报告会当场把它们抓出来；本地跑同样的工作流用 `sh scripts/moonmark-docs.sh examples/docs-repo /tmp/my-docs`。

<!-- section:footer -->

文档：[使用指南](./guide.html) · [API 概览](./api.html) · [工具集](./tools.html) · [配置转换](./config.html) · [性能基准](./benchmarks.html) · [合规对照](./compare.html)

moonmark <span id="version"></span> · CommonMark <span id="spec-version"></span>
官方示例通过率 <b id="spec-rate"></b>（`moon test` 实测）。

离线可用：本页只依赖本地引擎文件
（`moonmark.wasm`，不支持时回退 `moonmark.js`），不需要联网。
<span id="engine-kind"></span>

命令行：`moon run cmd/main -- "# Hello"` · 文档站：`sh scripts/moonmark-docs.sh examples/docs-repo /tmp/my-docs` · 配置转换：`moon run cmd/main -- --convert=yaml 'a = 1'`
