// Demo page glue for moonmark.
//
// The page owns the DOM (textarea, preview pane, sample picker).
// It owns NO Markdown logic: rendering and statistics are computed
// by the MoonBit module (moonmark.js, built from demo/demo.mbt with
// `moon build --target js demo`). What you see is exactly what the
// tests in `moonmark_test.mbt` and `spec_wbtest.mbt` cover.

import {
  moonmark_render,
  moonmark_render_gfm,
  moonmark_render_hl,
  moonmark_render_gfm_hl,
  moonmark_render_extra,
  moonmark_render_math,
  moonmark_stats,
  moonmark_stats_math,
  moonmark_stats_gfm,
  moonmark_stats_hl,
  moonmark_stats_gfm_hl,
  moonmark_stats_extra,
  moonmark_render_options,
  moonmark_stats_options,
  moonmark_lint,
  moonmark_toc,
  moonmark_stream_demo,
  moonmark_diff,
  moonmark_analyze,
  moonmark_editor,
  moonmark_latex,
  moonmark_ast_debug,
  moonmark_doc_site,
  moonmark_toml_parse,
  moonmark_toml_parse_11,
  moonmark_toml_serialize,
  moonmark_toml_serialize_11,
  moonmark_json_parse,
  moonmark_json_bench,
  moonmark_yaml_parse,
  moonmark_json_to_toml,
  moonmark_toml_to_json,
  moonmark_toml_to_json_11,
  moonmark_html_to_markdown,
  moonmark_schema_validate_json,
  moonmark_schema_validate_toml,
  moonmark_schema_validate_toml_11,
} from "./moonmark.js";

// TOML 1.1 showcase samples for the playground (each exercises
// one 1.1 addition; the v1.0 parser rejects all three).
const toml11Samples = {
  转义: `esc = "\\e There is no escape! \\e"
hex = "\\x48\\x65\\x6c\\x6c\\x6f"
nul = "\\x00"
`,
  无秒时间: `# 秒数在 TOML 1.1 里可选（输出会补上 :00）
t1 = 13:37
t2 = 1979-05-27 07:32Z
t3 = 1979-05-27T07:32
`,
  多行内联表: `# 内联表里可以换行、写注释、留尾随逗号
point = {
  x = 1, # 注释
  y = 2,
}
`,
};

const samples = {
  入门: `# moonmark

一个用 **MoonBit** 写的 *CommonMark* 解析器，通过官方全部 655 个示例。右边实时预览，下面每一节对应工具栏的一个开关，拨动开关就能看到差别。

## GFM 开关（默认开）

| 功能 | 语法 |
| --- | --- |
| 表格 | 就是这一张 |
| 删除线 | ~~旧价格~~ |

- [x] 任务列表已完成
- [ ] 关掉 GFM 开关，表格和删除线会变回字面文本

## 代码高亮开关（默认关，打开试试）

\`\`\`moonbit
fn main {
  let html = moonmark.render_gfm("# Hi")
  println(html)
}
\`\`\`

## 扩展语法开关（默认关，打开试试）

定义列表
:   打开「扩展语法」后，这一行会变成定义列表的释义。

上标也一样：面积是 x^2^ 平方米。

## 数学公式开关（默认关，打开试试）

质能方程 $E = mc^2$，打开「数学公式」后会渲染成公式样式。

> 渲染结果在右边实时更新。点下方示例 chips 还能载入更多专题示例。

[了解 CommonMark](https://spec.commonmark.org/)
`,
  列表与引用: `# 购物清单

- 牛奶
- 面包
  - 全麦
  - 白面包
- 鸡蛋

> 引用里的列表：
>
> 1. 第一步
> 2. 第二步

1. 有序列表
2. 第二项
   - 嵌套无序项
`,
  代码与链接: "```moonbit\nfn main {\n  println(moonmark.render(\"# Hi\"))\n}\n```\n\n行内代码 `render` 和 [链接](https://moonbitlang.com) 都支持。\n\n    缩进代码块\n    第二行\n",
  强调与转义: `*斜体*、**粗体**、***两者***。

打开 GFM 后删除线也生效：~~被删掉的文字~~。

转义：\\*不是强调\\*，\\[不是链接\\[。

自动链接：<https://example.com> 和 <user@example.com>。
`,
  标题与分隔线: `# 一级标题

## 二级标题

正文段落。

---

### 三级标题

分隔线下面是 setext 标题：

Setext 一级
===========

Setext 二级
-----------
`,
  表格: `# 成绩单

| 姓名 | 语文 | 数学 | 英语 |
| :--- | ---: | ---: | ---: |
| 小明 | 92 | 88 | 95 |
| 小红 | 85 | 96 | 90 |
| 小刚 | 78 | 84 | 88 |

表格支持左对齐、右对齐和居中对齐，单元格里也可以用 *强调* 和 \`代码\`。
`,
  任务列表: `# 本周待办

- [x] 完成 CommonMark 655/655
- [x] 实现 GFM 表格
- [ ] 写 README 对比表
- [ ] 发布到 mooncakes

松散任务列表（段落之间有空行）：

- [ ] 第一项

- [x] 第二项
`,
  脚注: `这里有一个脚注引用[^1]，还有另一个[^longnote]。

[^1]: 这是脚注的内容。

[^longnote]: 脚注也可以是多段的。

    后续段落缩进两个空格，就属于同一个脚注。
`,
  删除线: `# 删除线

~~旧价格 ¥199~~ **现价 ¥99**

~~已完成~~ 的任务就这样划掉：

- ~~买牛奶~~
- ~~写草稿~~
- 发布文章

> 提示：删除线是 GFM 扩展，关掉 GFM 开关后会恢复成字面上的 ~~~~。
`,
  博客文章: `# 为什么我选择用 MoonBit 写解析器

*2026-12-09 · moonmark 团队*

写解析器最难的不是语法，而是**标准**。CommonMark 有 655 个官方例子，每一个都是外部裁判：过了就是过了，没过就是没过。

## 三个理由

1. **可验证**：规格测试就是验收标准
2. **可复用**：库给别的 MoonBit 开发者调用
3. **可测量**：性能数字来自真实基准测试

| 指标 | 数值 |
| --- | ---: |
| CommonMark 例子 | 655/655 |
| 小文档单次渲染 | 约 0.02 ms |
| 117 KB 文档渲染 | 约 65 ms |

> 解析器不是玩具，是基础设施。
`,
  文档页: `# API 参考

## 渲染

| 函数 | 说明 |
| --- | --- |
| \`render(md)\` | CommonMark 渲染 |
| \`render_gfm(md)\` | GFM 渲染（表格、删除线、任务列表、脚注） |
| \`render_page(md, title)\` | 完整 HTML 文档 |
| \`render_site(pages)\` | 静态站点 |
| \`render_slides(md, opts)\` | 幻灯片 |
| \`render_chat(md)\` | 安全聊天渲染 |

## 示例

\`\`\`moonbit
let html = moonmark.render_gfm("| a |\\n| --- |\\n| 1 |\\n")
\`\`\`

更多用法见 \`examples/\`：博客、文档站、聊天、幻灯片。
`,
  聊天消息: `你好！今天的 **进度** 怎么样？

我完成了 ~~旧方案~~ 新方案，见 www.example.com/docs

- [x] 修好表格渲染
- [ ] 写测试

> 提示：聊天渲染会转义原始 HTML，\`javascript:\` 链接也不会变成可点击链接。
`,
  代码文档: `# render 函数

\`\`\`moonbit
/// Render Markdown to HTML (CommonMark 0.31.2).
pub fn render(input : String) -> String {
  render_with_options(input, commonmark_options())
}
\`\`\`

## 参数

- \`input\`：Markdown 源码
- 返回：HTML 字符串

行内用法：\`render("# Hi")\` 得到 \`"<h1>Hi</h1>\\n"\`。

> 源码在 \`moonmark.mbt\`，测试在 \`moonmark_test.mbt\`。
`,
  长文: `# 一篇稍长的文章

第一段：Markdown 是一种轻量级标记语言，2004 年由 John Gruber 设计。它的目标是让纯文本既易读易写，又能转换成结构化的 HTML。

第二段：CommonMark 在 2014 年出现，给 Markdown 定了明确的规格。规格附带 655 个例子，任何声称兼容 CommonMark 的实现都必须通过这些例子——moonmark 全部通过。

## 中间的小标题

列表、引用、代码都可以混用：

- 这一点很重要
- 这一点也很重要

> 引用里也可以有 **强调** 和 [链接](https://example.com)。

### 更深一层

| 语言 | 年份 |
| --- | ---: |
| Markdown | 2004 |
| CommonMark | 2014 |
| MoonBit | 2023 |

最后一段：解析器写完之后，工作才刚刚开始——GFM 扩展、性能、文档、示例、演示页，每一项都要能验证。
`,
  混合大杂烩: `# 混合大杂烩

**粗体**、*斜体*、~~删除线~~、\`行内代码\`、[链接](https://moonbitlang.com)、<https://example.com>。

## 表格 + 任务

| 任务 | 状态 |
| --- | --- |
| 表格 | ✅ |
| 任务列表 | ✅ |

- [x] 表格
- [x] 任务列表
- [ ] 脚注[^1]

[^1]: 脚注也在这里。

\`\`\`moonbit
fn main {
  println("hello, moonmark")
}
\`\`\`

> 引用、分隔线、标题——都在一篇文档里。

---

结束。
`,
  "Lint 检查": `# Lint 检查示例

下面这篇文档故意留了几个问题，点「检查 Lint」试试。

## 空链接

[点这里]()

## 未定义的引用

[去这里][missing]

## 标题跳级

#### 这里直接跳到了四级标题

\`\`\`moonbit
fn unclosed() {
  println("这个代码围栏没有闭合")
`,
  "目录生成": `# moonmark 使用指南

## 安装

### 从源码构建

### 安装 MoonBit 工具链

## 渲染

### 基础渲染

### GFM 扩展

## 开发者工具

### Linter

### 目录与搜索索引

### 流式渲染

## 发布

点「生成目录」看看上面这些标题的目录。
`,
  "文档分析": `# 一份需要分析的文档

这篇文档故意留了一个标题结构问题，点「文档分析」试试。

## 背景

Markdown 写好之后，作者常想知道：这篇文档多长？读完要几分钟？标题结构有没有问题？moonmark 的文档分析就是回答这些问题的。

#### 跳过的层级

上面从二级标题直接跳到了四级标题，分析会把它报出来。

## 内容统计

文档里有一个[链接](https://example.com)，一张图片 ![示意图](diagram.png)，还有一个代码块：

\`\`\`moonbit
fn main {
  println("hello, moonmark")
}
\`\`\`

- 第一点
- 第二点

最后一段：字数按中英文分别计数，中文每个字算一个词，阅读时长按每分钟 200 词估算。
`,
  扩展语法: `# 扩展语法

除了 GFM，moonmark 还有两个可选扩展，打开「扩展语法」开关后生效。

定义列表
:   术语加一行 \`: 定义\`，渲染为 \`<dl>\`。
:   一个术语可以有多个定义。

上标
:   \`x^2^\` 是上标，\`E=mc^2^\` 也是。

下标
:   下标用 \`~x~\`，但要关掉删除线才生效——GFM 开着时，\`~x~\` 是删除线。

> 提示：这个示例文档加载时会自动打开「扩展语法」开关。
`,
  数学公式: `# 数学公式

行内公式 $E = mc^2$ 和行内公式 $a^2 + b^2 = c^2$。

展示公式：

$$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}$$

多行展示公式：

$$
\\sum_{i=1}^{n} i = \\frac{n(n+1)}{2}
$$

公式里的内容不解析为 Markdown：$x * y$ 里的星号不会变成斜体。

不是公式的美元符号会原样保留：这件衣服 $5，那件 $10。

> 提示：这个示例文档加载时会自动打开「数学公式」开关；关掉开关后，美元符号全部按普通文本渲染。
`,
  "流式渲染": `# 流式渲染

第一段：流式渲染把 Markdown 按空行切成块，一块一块地喂给解析器。

第二段：已经稳定的块会立刻输出 HTML，还没稳定的部分留在缓冲区。

\`\`\`moonbit
fn main {
  println("围栏里的代码不会中途输出")
}
\`\`\`

- 松散列表的第一项

- 松散列表的第二项

最后一段：点「流式播放」，看预览区一块一块出现，最后拼出的结果和整篇渲染完全一致。
`,
  "表格 + 任务列表": `# 本周进度

| 任务 | 负责人 | 状态 |
| :--- | :---: | ---: |
| 表格渲染 | 小明 | ✅ |
| 任务列表 | 小红 | 🔄 |
| 脚注 | 小刚 | ⏳ |

- [x] 表格对齐（左 / 居中 / 右）
- [x] 单元格里用 *强调* 和 \`代码\`
- [ ] 空表格（只有表头、没有数据行）
- [ ] 表格里的任务列表
`,
  "代码块": `# 代码块示例

\`\`\`moonbit
fn main {
  let xs = [1, 2, 3]
  println(xs.length())
}
\`\`\`

\`\`\`javascript
function greet(name) {
  return \`Hello, \${name}!\`;
}
\`\`\`

\`\`\`python
def fib(n):
    a, b = 0, 1
    for _ in range(n):
        a, b = b, a + b
    return a
\`\`\`

行内代码 \`render\` 和围栏代码块都会高亮（打开「代码高亮」开关）。
`,
  "项目说明": `# moonmark 项目说明

moonmark 是用 MoonBit 写的 CommonMark 解析器 + HTML 渲染器，可作库使用，也可在浏览器里实时演示。

## 核心能力

- **解析**：CommonMark 0.31.2 官方示例 655/655 全部通过
- **扩展**：GFM（表格、删除线、任务列表、自动链接、脚注）、定义列表、上标、下标、数学公式
- **逆向**：HTML → Markdown（\`html_to_markdown\`），往返保留含义
- **工具**：linter、目录、文档分析、差异对比、流式渲染、代码高亮

## 性能

| 操作 | 100 KB 文档 | 1 MB 文档 |
| --- | --- | --- |
| 渲染（CommonMark） | 2.63 ms | 30.0 ms |
| 渲染（GFM） | 14.5 ms | 151.5 ms |
| HTML → Markdown | 7.56 ms | 82.0 ms |

数字是 2026-12-11 在本机实测的中位值，完整表格见[性能基准页](benchmarks.html)。

## 快速开始

\`\`\`sh
moon test        # 全部测试
moon run cmd/main -- "# Hello *world*"
sh demo/build.sh && cd demo && python3 -m http.server 8000
\`\`\`

> 解析器不是玩具，是基础设施：别的 MoonBit 项目可以直接依赖它做内容渲染，而不用自己再写一个解析器。

更多用法见[使用指南](guide.html)与 [API 概览](api.html)。
`,
  // Special value: loading this sample does not fill the main
  // editor — it loads HTML into the HTML → Markdown section
  // below and runs the conversion there.
  "HTML → Markdown": "HTML2MD",
};

const $ = (id) => document.getElementById(id);
const input = $("input");
const preview = $("preview");
const statsEl = $("stats");
const gfmToggle = $("gfm-toggle");
const highlightToggle = $("highlight-toggle");
const extraToggle = $("extra-toggle");
const mathToggle = $("math-toggle");
const renderMsEl = $("render-ms");
const inputMetaEl = $("input-meta");

let currentSample = "入门";
let streamTimer = null;
// The preview's current HTML, kept so the view-source toggle
// can show it without re-rendering.
let lastHtml = "";
let showSource = false;

function setSource(on) {
  showSource = on;
  $("view-source").textContent = on ? "查看渲染" : "查看源码";
  preview.classList.toggle("source", on);
  if (on) {
    preview.textContent = lastHtml;
  } else {
    preview.innerHTML = lastHtml;
  }
}

function toggleSource() {
  setSource(!showSource);
}

// The AST mode mirrors the render toggles, so the AST view
// always shows the tree the preview renders.
function astMode() {
  if (mathToggle.checked) return "math";
  if (extraToggle.checked) return "extra";
  if (gfmToggle.checked) return "gfm";
  return "commonmark";
}

// The four toggles compose independently (moonmark_*_options):
// each switch controls only its own feature group, so flipping
// one never silently drops another (the old preset functions
// bundled groups — e.g. turning math on dropped highlighting,
// and turning GFM off did nothing while extra/math was on).
function statsFor(md) {
  return JSON.parse(
    moonmark_stats_options(
      md,
      gfmToggle.checked,
      highlightToggle.checked,
      extraToggle.checked,
      mathToggle.checked,
    ),
  );
}

function htmlFor(md) {
  return moonmark_render_options(
    md,
    gfmToggle.checked,
    highlightToggle.checked,
    extraToggle.checked,
    mathToggle.checked,
  );
}

function render() {
  const md = input.value;
  // Measured here in the page with performance.now(), around
  // one full page render (MoonBit render + stats + DOM
  // update), using this page's JS build — not the native
  // release numbers quoted on the benchmarks page.
  const t0 = performance.now();
  const stats = statsFor(md);
  lastHtml = stats.html;
  if (showSource) {
    preview.textContent = lastHtml;
  } else {
    preview.innerHTML = lastHtml;
  }
  const rows = [
    ["字符", stats.chars],
    ["块", stats.blocks],
    ["标题", stats.headings],
    ["链接", stats.links],
    ["图片", stats.images],
    ["代码块", stats.code_blocks],
    ["列表项", stats.list_items],
  ];
  if (gfmToggle.checked || extraToggle.checked) rows.push(["表格", stats.tables]);
  statsEl.innerHTML = rows
    .map(([label, n]) => `<span class="stat"><b>${n}</b>${label}</span>`)
    .join("");
  renderMsEl.textContent = (performance.now() - t0).toFixed(2) + " ms";
  $("ast-output").textContent = moonmark_ast_debug(md, astMode());
  inputMetaEl.textContent = stats.chars + " 字符";
  $("version").textContent = "v" + stats.version;
  $("spec-version").textContent = stats.spec_version;
  $("spec-rate").textContent =
    stats.spec_passed + "/" + stats.spec_total + "（100%）";
  $("version-badge").textContent = stats.version;
  updateEditorPanel(md);
  try { localStorage.setItem("moonmark-editor-doc", md); } catch (e) { /* private mode */ }
}

// Editor panel: outline, word count / reading time and lint
// warnings, all computed in MoonBit (moonmark_editor).
function updateEditorPanel(md) {
  const state = JSON.parse(moonmark_editor(md));
  $("editor-meta").textContent =
    "字数 " + state.words + " · 阅读时长约 " + state.reading_minutes +
    " 分钟 · 自动保存到浏览器本地";
  const outline = $("editor-outline");
  if (state.outline.length === 0) {
    outline.textContent = "（暂无标题）";
  } else {
    outline.innerHTML = "";
    state.outline.forEach((h, idx) => {
      const row = document.createElement("div");
      row.style.marginLeft = (h.level - 1) * 14 + "px";
      const link = document.createElement("a");
      link.href = "#" + h.anchor;
      link.textContent = h.text || "（空标题）";
      link.addEventListener("click", (ev) => {
        ev.preventDefault();
        const heads = preview.querySelectorAll("h1,h2,h3,h4,h5,h6");
        if (heads[idx]) heads[idx].scrollIntoView({ behavior: "smooth", block: "start" });
      });
      row.appendChild(link);
      outline.appendChild(row);
    });
  }
  const lintEl = $("editor-lint");
  const warnings = state.lint.map(
    (w) => "第 " + w.line + " 行 [" + w.rule + "] " + w.message,
  ).concat(state.issues);
  lintEl.textContent = warnings.length === 0
    ? "✓ 没有发现问题"
    : warnings.join("\n");
  lintEl.style.whiteSpace = "pre-wrap";
}

function downloadText(name, text, type) {
  const blob = new Blob([text], { type: type + ";charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = name;
  a.click();
  URL.revokeObjectURL(url);
}

function exportLatex() {
  downloadText("moonmark-export.tex", moonmark_latex(input.value), "text/x-tex");
}

function exportMarkdown() {
  downloadText("moonmark-export.md", input.value, "text/markdown");
}

function openMarkdownFile(file) {
  if (!file) return;
  file.text().then((text) => {
    input.value = text;
    currentSample = "";
    document.querySelectorAll("#samples button").forEach((b) =>
      b.classList.remove("active"),
    );
    render();
  });
}

function loadSample(name) {
  currentSample = name;
  document.querySelectorAll("#samples button").forEach((b) =>
    b.classList.toggle("active", b.dataset.sample === name),
  );
  // The HTML → Markdown sample is a direction switch, not a
  // document: it loads HTML into the HTML → Markdown section
  // and runs the conversion there, in one click.
  if (name === "HTML → Markdown") {
    $("html2md-input").value = html2mdSamples["表格与任务列表"];
    runHtml2md();
    document
      .querySelector('[aria-label="HTML 转 Markdown"]')
      .scrollIntoView({ behavior: "smooth", block: "start" });
    return;
  }
  input.value = samples[name];
  // The extensions sample needs the extra switch on, the math
  // sample needs the math switch on; every other sample turns
  // both back off.
  extraToggle.checked = name === "扩展语法";
  mathToggle.checked = name === "数学公式";
  render();
}

function exportHtml() {
  const md = input.value;
  const html = htmlFor(md);
  const doc =
    "<!DOCTYPE html>\n<html lang=\"zh-CN\">\n<head>\n<meta charset=\"utf-8\">\n" +
    "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n" +
    "<title>moonmark 导出</title>\n" +
    "<style>body{font-family:system-ui,sans-serif;max-width:760px;margin:0 auto;" +
    "padding:24px;line-height:1.6}pre{background:#8882;padding:12px;border-radius:8px;" +
    "overflow-x:auto}code{background:#8882;padding:1px 5px;border-radius:4px}" +
    "pre code{background:none;padding:0}blockquote{border-left:3px solid #888;" +
    "margin-left:0;padding-left:12px;color:#888}img{max-width:100%}" +
    "table{border-collapse:collapse}th,td{border:1px solid #888;padding:6px 12px}</style>\n" +
    "</head>\n<body>\n" +
    html +
    "</body>\n</html>\n";
  const blob = new Blob([doc], { type: "text/html;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = "moonmark-export.html";
  a.click();
  URL.revokeObjectURL(url);
}

async function copyHtml() {
  const md = input.value;
  const html = htmlFor(md);
  const btn = $("copy-html");
  try {
    await navigator.clipboard.writeText(html);
    btn.textContent = "已复制 ✓";
  } catch (e) {
    btn.textContent = "复制失败";
  }
  setTimeout(() => { btn.textContent = "复制 HTML"; }, 1500);
}

function applyTheme(theme) {
  document.documentElement.setAttribute("data-theme", theme);
  $("theme-toggle").textContent = theme === "dark" ? "☀️ 浅色" : "🌙 深色";
  try { localStorage.setItem("moonmark-theme", theme); } catch (e) { /* ignore */ }
}

function toggleTheme() {
  const next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
  applyTheme(next);
}

// ---------- developer tools (all computed in MoonBit) ----------

function showToolsOutput(text, status) {
  const out = $("tools-output");
  out.hidden = false;
  out.textContent = text;
  $("tools-status").textContent = status || "";
}

function stopStream() {
  if (streamTimer !== null) {
    clearTimeout(streamTimer);
    streamTimer = null;
  }
}

function runLint() {
  stopStream();
  showToolsOutput(moonmark_lint(input.value).trimEnd(), "Lint：GFM 规则检查");
}

function runToc() {
  stopStream();
  const toc = moonmark_toc(input.value);
  showToolsOutput(
    toc === "" ? "（本文档没有标题）" : toc.trimEnd(),
    "目录：从标题自动生成",
  );
}

function runAnalyze() {
  stopStream();
  showToolsOutput(
    moonmark_analyze(input.value).trimEnd(),
    "文档分析：字数 / 阅读时长 / 标题结构",
  );
}

function runStream() {
  stopStream();
  // Streaming appends HTML chunk by chunk; the source view
  // would show escaped text instead, so switch back to render.
  if (showSource) setSource(false);
  const demo = JSON.parse(moonmark_stream_demo(input.value));
  const parts = [...demo.chunks, demo.finish];
  const total = parts.length;
  let shown = 0;
  preview.innerHTML = "";
  showToolsOutput("", "流式渲染进行中…");
  const statusEl = $("tools-status");
  function step() {
    if (shown < total) {
      preview.innerHTML += parts[shown];
      shown += 1;
      statusEl.textContent =
        `流式渲染：已输出第 ${shown}/${total} 块` +
        (shown < total ? "…" : "");
      streamTimer = setTimeout(step, 350);
    } else {
      streamTimer = null;
      showToolsOutput(
        `分块数：${total}（按空行切分输入）\n` +
        `分块拼接 == 整篇渲染：${demo.equal ? "✓ 一致" : "✗ 不一致"}\n` +
        `（流式渲染由 MoonBit 的 Stream 实现：只输出已证明稳定的前缀，未完成的部分留在缓冲区。）`,
        demo.equal ? "流式渲染完成 · 结果与整篇渲染一致 ✓" : "流式渲染完成 · 结果不一致 ✗",
      );
    }
  }
  step();
}

const codeSamples = {
  moonbit: "# 代码高亮示例\n\n```moonbit\nfn main {\n  let x = 42 // 答案\n  println(\"hi\")\n}\n```\n",
  javascript: "# 代码高亮示例\n\n```javascript\nconst s = `tpl ${x}`; /* note */\nfunction add(a, b) {\n  return a + b;\n}\n```\n",
  python: "# 代码高亮示例\n\n```python\ndef greet(name): # 问候\n    s = '''multi\nline'''\n    return 3.14\n```\n",
  go: "# 代码高亮示例\n\n```go\npackage main\n\nfunc add(a int, b int) int {\n  // sum\n  return a + b + 42\n}\n```\n",
  rust: "# 代码高亮示例\n\n```rust\nfn main() {\n  let mut x = 1;\n  // note\n  let c = 'a';\n}\n```\n",
  java: "# 代码高亮示例\n\n```java\npublic class Hello {\n  /* greet */\n  public static void main(String[] args) {\n    System.out.println(\"hi\");\n  }\n}\n```\n",
  css: "# 代码高亮示例\n\n```css\n/* theme */\nbody {\n  color: #333;\n  font-size: 16px;\n  display: flex;\n}\n```\n",
  html: "# 代码高亮示例\n\n```html\n<!-- nav -->\n<div class=\"box\">\n  <a href=\"https://example.com\">hi</a>\n</div>\n```\n",
};

function loadHighlightSample() {
  const lang = $("highlight-lang").value;
  input.value = codeSamples[lang];
  highlightToggle.checked = true;
  render();
}

function runDiff() {
  const a = $("diff-a").value;
  const b = $("diff-b").value;
  const result = JSON.parse(moonmark_diff(a, b));
  const report = $("diff-report");
  report.hidden = false;
  report.textContent = result.report.trimEnd();
  const previewEl = $("diff-preview");
  previewEl.hidden = false;
  previewEl.innerHTML = result.html;
  $("diff-status").textContent =
    `差异对比：${result.added} 个新增块、${result.removed} 个删除块、` +
    `${result.changed} 个改动块、${result.unchanged} 个未变块` +
    `（改动的段落逐词标出：绿色为新增词，红色带删除线为删除词；列表只标改动的那一项）`;
}

function runToml() {
  const src = $("toml-input").value;
  const version = $("toml-version").value;
  const parse = version === "1.1" ? moonmark_toml_parse_11 : moonmark_toml_parse;
  const t0 = performance.now();
  const result = parse(src);
  const ms = performance.now() - t0;
  const out = $("toml-output");
  out.hidden = false;
  out.textContent = result;
  const timing = `（解析耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 解析）`;
  if (result.startsWith("error:")) {
    $("toml-status").textContent = `解析失败：输入不是合法的 TOML v${version}${timing}`;
  } else {
    const keys = Object.keys(JSON.parse(result)).length;
    $("toml-status").textContent =
      `解析成功（TOML v${version}）：顶层 ${keys} 个键` +
      `（规范化 JSON，键已排序）${timing}`;
  }
}

function runTomlSerialize() {
  const src = $("toml-input").value;
  const version = $("toml-version").value;
  const serialize =
    version === "1.1" ? moonmark_toml_serialize_11 : moonmark_toml_serialize;
  const parse = version === "1.1" ? moonmark_toml_parse_11 : moonmark_toml_parse;
  const t0 = performance.now();
  const result = serialize(src);
  const ms = performance.now() - t0;
  const out = $("toml-output");
  out.hidden = false;
  out.textContent = result;
  const timing = `（序列化耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 计算）`;
  if (result.startsWith("error:")) {
    $("toml-status").textContent = `序列化失败：输入不是合法的 TOML v${version}${timing}`;
    return;
  }
  // Verify the round-trip in the page: re-parse the serialised
  // text and compare with the first parse's JSON.
  const roundtrip = parse(result) === parse(src) ? "往返一致" : "往返不一致";
  $("toml-status").textContent =
    `序列化成功（TOML v${version}）：规范化 TOML，键已排序，${roundtrip}${timing}`;
}

// JSON showcase samples for the playground.
const jsonSamples = {
  对象: `{
  "title": "moonmark",
  "tags": ["markdown", "toml", "json"],
  "stats": { "spec": 655, "tests": 4514 }
}`,
  转义: `"\\uD83D\\uDE00 \\"hi\\" \\n \\u0041"`,
  非法: `{"a": 1,}`,
};

function runJson() {
  const src = $("json-input").value;
  const t0 = performance.now();
  const result = moonmark_json_parse(src);
  const ms = performance.now() - t0;
  const out = $("json-output");
  out.hidden = false;
  out.textContent = result;
  const timing = `（解析耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 解析）`;
  if (result.startsWith("error:")) {
    $("json-status").textContent = `解析失败：输入不是合法的 JSON${timing}`;
  } else {
    $("json-status").textContent = `解析成功：规范化 JSON，键已排序${timing}`;
  }
}

const schemaSamples = {
  通过: `{"name": "moonmark", "port": 8080, "tags": ["markdown", "toml"]}`,
  端口越界: `{"name": "moonmark", "port": 70000, "tags": ["markdown"]}`,
  缺字段: `{"port": 8080}`,
  "TOML 配置": `name = "moonmark"\nport = 8080\ntags = ["markdown", "toml"]\n`,
  // Samples that also replace the schema (an object with
  // both sides); plain-string samples keep the default
  // schema below and only replace the document.
  "$ref 示例": {
    schema: `{"$defs": {"port": {"type": "integer", "minimum": 1, "maximum": 65535}}, "type": "object", "required": ["port"], "properties": {"port": {"$ref": "#/$defs/port"}}}`,
    doc: `{"port": 8080}`,
  },
  "pattern 示例": {
    schema: `{"type": "object", "required": ["username"], "properties": {"username": {"type": "string", "pattern": "^[a-z][a-z0-9_]{2,15}$"}}}`,
    doc: `{"username": "moon_mark1"}`,
  },
};

// The schema the page ships with (the textarea's initial
// content); plain-string samples restore it.
const defaultSchema = $("schema-input").value;

function runSchema() {
  const schema = $("schema-input").value;
  const doc = $("schema-doc").value;
  const format = $("schema-format").value;
  const t0 = performance.now();
  const result =
    format === "toml"
      ? moonmark_schema_validate_toml(doc, schema)
      : format === "toml-11"
        ? moonmark_schema_validate_toml_11(doc, schema)
        : moonmark_schema_validate_json(doc, schema);
  const ms = performance.now() - t0;
  const out = $("schema-output");
  out.hidden = false;
  out.textContent = result;
  const timing = `（校验耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 校验）`;
  if (result.startsWith("error:")) {
    $("schema-status").textContent = `校验出错：Schema 或文档解析失败${timing}`;
  } else if (result === "valid") {
    $("schema-status").textContent = `校验通过：文档符合 Schema${timing}`;
  } else {
    $("schema-status").textContent = `校验不通过：文档违反了 Schema${timing}`;
  }
}

function loadSchemaSample(name) {
  document
    .querySelectorAll("#schema-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  const sample = schemaSamples[name];
  if (typeof sample === "object") {
    $("schema-input").value = sample.schema;
    $("schema-doc").value = sample.doc;
  } else {
    $("schema-input").value = defaultSchema;
    $("schema-doc").value = sample;
  }
  $("schema-format").value = name === "TOML 配置" ? "toml" : "json";
  runSchema();
}

function loadJsonSample(name) {
  document
    .querySelectorAll("#json-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  $("json-input").value = jsonSamples[name];
  runJson();
}

const yamlSamples = {
  块标量: `description: |\n  moonmark 是用 MoonBit 写的\n  Markdown 解析器。\nsummary: >\n  支持 CommonMark 与 GFM\n  还有 TOML、JSON、YAML\n`,
  流集合: `matrix: {os: [linux, macos], arch: [x64, arm64]}\nports: [80, 443]\nempty: {}\n`,
  锚点: `defaults: &d\n  retries: 3\n  timeout: 30\nserver: *d\n`,
  文档标记: `---\nname: moonmark\nversion: 0.27\n`,
  非法: `a: *undef\n`,
};

function runYaml() {
  const src = $("yaml-input").value;
  const t0 = performance.now();
  const result = moonmark_yaml_parse(src);
  const ms = performance.now() - t0;
  const out = $("yaml-output");
  out.hidden = false;
  out.textContent = result;
  const timing = `（解析耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 解析）`;
  if (result.startsWith("error:")) {
    $("yaml-status").textContent = `解析失败：输入不是合法的 YAML${timing}`;
  } else {
    $("yaml-status").textContent = `解析成功：规范化 JSON，键已排序${timing}`;
  }
}

function loadYamlSample(name) {
  document
    .querySelectorAll("#yaml-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  $("yaml-input").value = yamlSamples[name];
  runYaml();
}

// Performance comparison: generate a ~200 KB JSON document and a
// ~100 KB Markdown document in JS, then measure JSON parse vs
// serialise (MoonBit, 3 runs each, via moonmark_json_bench) and
// Markdown rendering (via moonmark_stats, which reports one
// render's MoonBit-measured time). All numbers are measured live
// in this browser, on this machine — nothing here is hard-coded.
function runPerf() {
  const btn = $("perf-run");
  btn.disabled = true;
  $("perf-status").textContent = "实测中……（各跑 3 次取平均）";
  setTimeout(() => {
    try {
      const items = [];
      for (let i = 0; i < 2500; i++) {
        items.push(
          `{"id": ${i}, "name": "item ${i}", "score": 1.5, "ok": true, "tags": ["a", "b"]}`,
        );
      }
      const jsonDoc = `{"items": [${items.join(", ")}], "total": 2500}`;
      const bench = JSON.parse(moonmark_json_bench(jsonDoc));
      if (bench.error) throw new Error(bench.error);
      const mdDoc =
        "# 性能测试文档\n\n" +
        "这是一段示例文字，用于测量渲染耗时。\n\n".repeat(1200);
      const mdStats = JSON.parse(moonmark_stats(mdDoc));
      const kb = (n) => (n / 1024).toFixed(1) + " KB";
      const faster =
        bench.ratio >= 1
          ? `序列化比解析快 ${bench.ratio.toFixed(2)} 倍`
          : `解析比序列化快 ${(1 / bench.ratio).toFixed(2)} 倍`;
      $("perf-rows").innerHTML = [
        `<tr><td><b>JSON 解析</b></td><td>${kb(bench.bytes)}</td><td>${bench.parse_ms.toFixed(2)} ms</td><td>${bench.parse_mbps.toFixed(1)} MB/s</td><td>—</td></tr>`,
        `<tr><td><b>JSON 序列化</b></td><td>${kb(bench.bytes)}</td><td>${bench.serialize_ms.toFixed(2)} ms</td><td>${bench.serialize_mbps.toFixed(1)} MB/s</td><td>${faster}</td></tr>`,
        `<tr><td><b>Markdown 渲染</b></td><td>${kb(mdStats.chars)}</td><td>${mdStats.ms.toFixed(2)} ms</td><td>${((mdStats.chars / mdStats.ms) * 1000 / 1000000).toFixed(1)} MB/s</td><td>单次渲染，MoonBit 内计时</td></tr>`,
      ].join("");
      $("perf-result").hidden = false;
      $("perf-note").textContent =
        `往返验证：${bench.roundtrip ? "解析 → 序列化 → 再解析，值完全相同 ✓" : "往返不一致 ✗"}。` +
        "小文档上解析和序列化的差距在噪声范围内；MB 级文档的数字见下方参考值和 README（v0.15.0 单遍直写序列化之后，MB 级序列化比解析快）。";
      $("perf-status").textContent = "实测完成。换台机器、换个浏览器再点一次，数字会跟着变。";
    } catch (e) {
      $("perf-status").textContent = `实测失败：${e.message}`;
    } finally {
      btn.disabled = false;
    }
  }, 30);
}

// JSON <-> TOML conversion samples for the playground.
const convertSamples = {
  "JSON 配置": `{
  "title": "moonmark",
  "version": 14,
  "tags": ["markdown", "toml"],
  "owner": { "name": "fan", "admin": true }
}`,
  "TOML 配置": `title = "moonmark"
version = 14
tags = ["markdown", "toml"]

[owner]
name = "fan"
admin = true
`,
  "含 null": `{"a": null, "b": 1}`,
};

function convertFn() {
  const dir = $("convert-direction").value;
  if (dir === "json-to-toml") return moonmark_json_to_toml;
  if (dir === "toml-to-json-11") return moonmark_toml_to_json_11;
  return moonmark_toml_to_json;
}

function convertLabel() {
  const dir = $("convert-direction").value;
  if (dir === "json-to-toml") return "JSON → TOML";
  if (dir === "toml-to-json-11") return "TOML v1.1 → JSON";
  return "TOML v1.0 → JSON";
}

function runConvert() {
  const src = $("convert-input").value;
  const t0 = performance.now();
  const result = convertFn()(src);
  const ms = performance.now() - t0;
  const out = $("convert-output");
  out.hidden = false;
  out.textContent = result;
  const timing = `（转换耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 计算）`;
  if (result.startsWith("error:")) {
    $("convert-status").textContent =
      `转换失败：${convertLabel()}，${result.slice(7)}${timing}`;
  } else {
    $("convert-status").textContent =
      `转换成功：${convertLabel()}（规范化输出，键已排序）${timing}`;
  }
}

function runConvertRoundtrip() {
  const src = $("convert-input").value;
  const dir = $("convert-direction").value;
  const t0 = performance.now();
  const first = convertFn()(src);
  const out = $("convert-output");
  out.hidden = false;
  if (first.startsWith("error:")) {
    out.textContent = first;
    $("convert-status").textContent =
      `往返验证：第一次转换就失败了，${first.slice(7)}`;
    return;
  }
  // Convert back the other way.
  let back;
  let backLabel;
  if (dir === "json-to-toml") {
    back = moonmark_toml_to_json(first);
    backLabel = "TOML → JSON";
  } else {
    back = moonmark_json_to_toml(first);
    backLabel = "JSON → TOML";
  }
  const ms = performance.now() - t0;
  const timing = `（耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 计算）`;
  if (back.startsWith("error:")) {
    out.textContent = first + "\n\n# 往返的第二步失败了：" + back;
    $("convert-status").textContent =
      `往返不一致：${backLabel} 失败，${back.slice(7)}` +
      `（日期时间、无穷大在 JSON 里没有对应写法，见 README 的已知局限）${timing}`;
    return;
  }
  // Compare the round-tripped value with the normalised input:
  // normalised JSON on the JSON side, normalised TOML on the
  // TOML side (both computed by MoonBit, so the comparison
  // itself is value equality, not text equality of the raw input).
  let same;
  if (dir === "json-to-toml") {
    same = moonmark_json_parse(back) === moonmark_json_parse(src);
  } else {
    const norm =
      dir === "toml-to-json-11"
        ? moonmark_toml_serialize_11(src)
        : moonmark_toml_serialize(src);
    same = !norm.startsWith("error:") && back === norm;
  }
  out.textContent = first + "\n\n# 往返结果：\n" + back;
  $("convert-status").textContent = same
    ? `往返一致：转过去再转回来，值完全相同${timing}`
    : `往返不一致：转回来之后值变了` +
      `（日期时间在 JSON 里只是字符串，类型不保留）${timing}`;
}

function loadConvertSample(name) {
  document
    .querySelectorAll("#convert-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  $("convert-input").value = convertSamples[name];
  $("convert-direction").value =
    name === "TOML 配置" ? "toml-to-json" : "json-to-toml";
  runConvert();
}

function loadToml11Sample(name) {
  document
    .querySelectorAll("#toml-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  $("toml-version").value = "1.1";
  $("toml-input").value = toml11Samples[name];
  runToml();
}

// ---------- HTML -> Markdown conversion showcase ----------

// HTML -> Markdown samples for the playground.
const html2mdSamples = {
  文章: `<h1>你好</h1>\n<p>一段 <em>强调</em> 和 <strong>加粗</strong>，还有一个 <a href="https://example.com">链接</a>。</p>\n<ul>\n<li>第一项</li>\n<li>第二项</li>\n</ul>\n`,
  表格与任务列表: `<table>\n<thead>\n<tr><th align="left">任务</th><th align="right">状态</th></tr>\n</thead>\n<tbody>\n<tr><td>写文档</td><td>完成</td></tr>\n</tbody>\n</table>\n<ul>\n<li><input type="checkbox" disabled="" /> 待办</li>\n<li><input type="checkbox" checked="" disabled="" /> 已完成</li>\n</ul>\n`,
};

function runHtml2md() {
  const src = $("html2md-input").value;
  const t0 = performance.now();
  const result = moonmark_html_to_markdown(src);
  const ms = performance.now() - t0;
  const out = $("html2md-output");
  out.hidden = false;
  out.textContent = result;
  $("html2md-status").textContent =
    `转换成功：${result.length} 字符（转换耗时 ${ms.toFixed(2)} ms，浏览器内 MoonBit 计算）`;
}

function runHtml2mdRoundtrip() {
  // Main editor's Markdown -> HTML (GFM) -> Markdown, then
  // compare by re-rendering both: the Markdown text itself
  // is normalised on the way (reference links become inline
  // links, soft breaks become spaces), so equality is checked
  // on the re-rendered HTML, not on the text.
  const md = input.value;
  const t0 = performance.now();
  const html = gfmToggle.checked ? moonmark_render_gfm(md) : moonmark_render(md);
  const back = moonmark_html_to_markdown(html);
  const htmlBack = gfmToggle.checked
    ? moonmark_render_gfm(back)
    : moonmark_render(back);
  const ms = performance.now() - t0;
  const out = $("html2md-output");
  out.hidden = false;
  out.textContent = back;
  $("html2md-status").textContent =
    htmlBack === html
      ? `往返一致：转过去再转回来，渲染出的 HTML 完全相同（耗时 ${ms.toFixed(2)} ms）`
      : `往返不一致：转回来之后渲染出的 HTML 变了（耗时 ${ms.toFixed(2)} ms）——可能的原因见 README 的往返损失说明`;
}

function loadHtml2mdSample(name) {
  document
    .querySelectorAll("#html2md-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  $("html2md-input").value = html2mdSamples[name];
  runHtml2md();
}

// ---------- documentation-site generator showcase ----------

let docSiteFiles = null;

function showDocSiteFile(path) {
  document
    .querySelectorAll("#docsite-files button")
    .forEach((b) => b.classList.toggle("active", b.dataset.path === path));
  const file = docSiteFiles.find((f) => f.path === path);
  if (!file) return;
  const frame = $("docsite-frame");
  const source = $("docsite-source");
  if (path.endsWith(".html")) {
    source.hidden = true;
    frame.hidden = false;
    frame.srcdoc = file.content;
  } else {
    frame.hidden = true;
    source.hidden = false;
    source.textContent = file.content;
  }
}

function runDocSite() {
  const data = JSON.parse(moonmark_doc_site());
  docSiteFiles = data.files;
  const chips = $("docsite-files");
  chips.innerHTML = "";
  docSiteFiles.forEach((f) => {
    const btn = document.createElement("button");
    btn.textContent = f.path;
    btn.className = "chip";
    btn.dataset.path = f.path;
    btn.addEventListener("click", () => showDocSiteFile(f.path));
    chips.appendChild(btn);
  });
  $("docsite-report").hidden = true;
  $("docsite-status").textContent =
    `已生成 ${data.files.length} 个文件（首页、3 个文档页、搜索页、搜索索引、站点地图），全部由 MoonBit 的 generate_doc_site 现场生成。`;
  showDocSiteFile("index.html");
}

function runDocSiteWorkflow() {
  const data = JSON.parse(moonmark_doc_site_workflow());
  docSiteFiles = data.files;
  const chips = $("docsite-files");
  chips.innerHTML = "";
  docSiteFiles.forEach((f) => {
    const btn = document.createElement("button");
    btn.textContent = f.path;
    btn.className = "chip";
    btn.dataset.path = f.path;
    btn.addEventListener("click", () => showDocSiteFile(f.path));
    chips.appendChild(btn);
  });
  const report = $("docsite-report");
  report.hidden = false;
  report.textContent = data.report_md;
  $("docsite-status").textContent =
    `一键工作流：${data.pages} 个页面，${data.files.length} 个文件，` +
    `Lint 问题 ${data.lint_issues} 个，断链 ${data.broken_links} 个，外链 ${data.external_links} 个，` +
    `结论：${data.ok ? "通过" : "未通过（故障排查页的断链和跳级标题被抓出来了）"}。` +
    `校验报告见下方，点 validation-report.md 也能看。`;
  showDocSiteFile("validation-report.md");
}

for (const name of Object.keys(samples)) {
  const btn = document.createElement("button");
  btn.textContent = name;
  btn.className = "chip";
  btn.dataset.sample = name;
  btn.addEventListener("click", () => loadSample(name));
  $("samples").appendChild(btn);
}

input.addEventListener("input", render);
gfmToggle.addEventListener("change", render);
highlightToggle.addEventListener("change", render);
extraToggle.addEventListener("change", render);
mathToggle.addEventListener("change", render);
$("docsite-run").addEventListener("click", runDocSite);
$("docsite-workflow-run").addEventListener("click", runDocSiteWorkflow);
$("lint-run").addEventListener("click", runLint);
$("toc-run").addEventListener("click", runToc);
$("analyze-run").addEventListener("click", runAnalyze);
$("stream-run").addEventListener("click", runStream);
$("diff-run").addEventListener("click", runDiff);
$("toml-run").addEventListener("click", runToml);
$("toml-serialize").addEventListener("click", runTomlSerialize);
$("json-run").addEventListener("click", runJson);
$("yaml-run").addEventListener("click", runYaml);
document.querySelectorAll("#yaml-samples button").forEach((b) =>
  b.addEventListener("click", () => loadYamlSample(b.dataset.sample)),
);
$("schema-run").addEventListener("click", runSchema);
$("schema-format").addEventListener("change", runSchema);
document.querySelectorAll("#schema-samples button").forEach((b) =>
  b.addEventListener("click", () => loadSchemaSample(b.dataset.sample)),
);
$("perf-run").addEventListener("click", runPerf);
document.querySelectorAll("#json-samples button").forEach((b) =>
  b.addEventListener("click", () => loadJsonSample(b.dataset.sample)),
);
$("convert-run").addEventListener("click", runConvert);
$("convert-roundtrip").addEventListener("click", runConvertRoundtrip);
document.querySelectorAll("#convert-samples button").forEach((b) =>
  b.addEventListener("click", () => loadConvertSample(b.dataset.sample)),
);
$("html2md-run").addEventListener("click", runHtml2md);
$("html2md-roundtrip").addEventListener("click", runHtml2mdRoundtrip);
document.querySelectorAll("#html2md-samples button").forEach((b) =>
  b.addEventListener("click", () => loadHtml2mdSample(b.dataset.sample)),
);
$("convert-direction").addEventListener("change", runConvert);
$("toml-version").addEventListener("change", runToml);
document.querySelectorAll("#toml-samples button").forEach((b) =>
  b.addEventListener("click", () => loadToml11Sample(b.dataset.sample)),
);
$("highlight-sample").addEventListener("click", loadHighlightSample);
$("view-source").addEventListener("click", toggleSource);
$("export-html").addEventListener("click", exportHtml);
$("export-latex").addEventListener("click", exportLatex);
$("export-md").addEventListener("click", exportMarkdown);
$("open-md").addEventListener("click", () => $("open-md-file").click());
$("open-md-file").addEventListener("change", (ev) => openMarkdownFile(ev.target.files[0]));
$("copy-html").addEventListener("click", copyHtml);
$("theme-toggle").addEventListener("click", toggleTheme);

// Sync the theme button label with the theme applied before paint.
applyTheme(document.documentElement.getAttribute("data-theme") || "light");

// A quick smoke check that the MoonBit module really renders:
console.assert(
  moonmark_render("# Hi") === "<h1>Hi</h1>\n",
  "moonmark_render smoke check failed",
);
console.assert(
  moonmark_render_gfm("| a |\n| --- |\n| 1 |\n").includes("<table>"),
  "moonmark_render_gfm smoke check failed",
);
console.assert(
  // Toggles compose: math + highlight together keep both, and
  // GFM off really turns the table off even with math on.
  moonmark_render_options("```rust\nfn f() {}\n```\n\n$x^2$\n", true, true, false, true)
    .includes("tok-k") &&
    moonmark_render_options("```rust\nfn f() {}\n```\n\n$x^2$\n", true, true, false, true)
      .includes("math-inline") &&
    !moonmark_render_options("| a |\n| --- |\n| 1 |\n", false, false, false, true)
      .includes("<table>"),
  "moonmark_render_options composition smoke check failed",
);
console.assert(
  JSON.parse(moonmark_diff("# A\n\nOld.\n", "# A\n\nNew.\n")).changed === 1,
  "moonmark_diff smoke check failed",
);
console.assert(
  moonmark_analyze("# T\n\nHello world.\n").includes("字数：3"),
  "moonmark_analyze smoke check failed",
);
console.assert(
  moonmark_render_extra("Term\n:   Definition\n\nx^2^\n").includes("<dl>") &&
    moonmark_render_extra("Term\n:   Definition\n\nx^2^\n").includes("<sup>2</sup>"),
  "moonmark_render_extra smoke check failed",
);
console.assert(
  moonmark_render_math("The value $E = mc^2$.\n\n$$x^2$$\n").includes(
    "<span class=\"math-inline\">E = mc^2</span>",
  ) &&
    moonmark_render_math("The value $E = mc^2$.\n\n$$x^2$$\n").includes(
      "<div class=\"math-display\">x^2</div>",
    ),
  "moonmark_render_math smoke check failed",
);
console.assert(
  JSON.parse(moonmark_doc_site()).files.length === 7,
  "moonmark_doc_site smoke check failed",
);
console.assert(
  JSON.parse(moonmark_toml_parse('a = 1\n')).a.value === "1" &&
    moonmark_toml_parse("a = \n").startsWith("error:"),
  "moonmark_toml_parse smoke check failed",
);
console.assert(
  // TOML 1.1: \e escape, no-seconds time, multi-line inline table.
  JSON.parse(moonmark_toml_parse_11('a = "\\e"\nb = 13:37\nc = { d = 1,\n}\n'))
    .b.value === "13:37:00" &&
    moonmark_toml_parse_11('a = "\\e"\n').startsWith('{"a"') &&
    moonmark_toml_parse('a = "\\e"\n').startsWith("error:"),
  "moonmark_toml_parse_11 smoke check failed",
);
console.assert(
  moonmark_toml_serialize('[b]\ny = 2\n[a]\nx = 1\n') ===
    "[a]\nx = 1\n[b]\ny = 2\n" &&
    moonmark_toml_serialize_11('a = { b = 1,\n}') === "[a]\nb = 1\n" &&
    moonmark_toml_serialize("a = \n").startsWith("error:"),
  "moonmark_toml_serialize smoke check failed",
);
console.assert(
  moonmark_json_parse('{"b": 1, "a": [true, null]}') ===
    '{"a":[true,null],"b":1}' &&
    moonmark_json_parse('{"a": 1,}').startsWith("error:") &&
    moonmark_json_parse('"\\uD83D\\uDE00"') === '"\U0001F600"',
  "moonmark_json_parse smoke check failed",
);
console.assert(
  JSON.parse(moonmark_json_bench('{"b": 1, "a": [true, null]}')).roundtrip ===
    true,
  "moonmark_json_bench smoke check failed",
);
console.assert(
  moonmark_schema_validate_json(
    '{"name": "moonmark", "port": 8080}',
    '{"type": "object", "required": ["name", "port"], "properties": {"port": {"type": "integer", "minimum": 1, "maximum": 65535}}}',
  ) === "valid" &&
    moonmark_schema_validate_json(
      '{"name": "moonmark", "port": 0}',
      '{"properties": {"port": {"minimum": 1}}}',
    ).startsWith("invalid: 1 error(s)") &&
    moonmark_schema_validate_toml(
      'name = "moonmark"\nport = 8080\n',
      '{"required": ["name", "port"]}',
    ) === "valid" &&
    moonmark_schema_validate_toml_11(
      'a = "\\\\e"\n',
      '{"properties": {"a": {"type": "string"}}}',
    ) === "valid" &&
    moonmark_schema_validate_json("not json", "{}").startsWith("error:") &&
    // Round 17: $ref / $defs and pattern go through the
    // same exported validator, no new export needed.
    moonmark_schema_validate_json(
      '{"port": 8080}',
      '{"$defs": {"port": {"type": "integer", "minimum": 1, "maximum": 65535}}, "properties": {"port": {"$ref": "#/$defs/port"}}}',
    ) === "valid" &&
    moonmark_schema_validate_json(
      '{"port": 0}',
      '{"$defs": {"port": {"type": "integer", "minimum": 1, "maximum": 65535}}, "properties": {"port": {"$ref": "#/$defs/port"}}}',
    ).startsWith("invalid: 1 error(s)") &&
    moonmark_schema_validate_json(
      '{"username": "moon_mark1"}',
      '{"properties": {"username": {"pattern": "^[a-z][a-z0-9_]{2,15}$"}}}',
    ) === "valid" &&
    moonmark_schema_validate_json(
      '{"username": "1bad"}',
      '{"properties": {"username": {"pattern": "^[a-z][a-z0-9_]{2,15}$"}}}',
    ).includes("does not match pattern"),
  "moonmark_schema_validate smoke check failed",
);
console.assert(
  moonmark_json_to_toml('{"b": 1, "a": "x"}') === 'a = "x"\nb = 1\n' &&
    moonmark_json_to_toml('{"a": null}').startsWith("error:") &&
    moonmark_toml_to_json("a = 1\n") === '{"a":1}' &&
    moonmark_toml_to_json_11('a = "\\e"\n') === '{"a":"\\u001b"}' &&
    moonmark_toml_to_json("x = inf\n").startsWith("error:"),
  "moonmark convert smoke check failed",
);
console.assert(
  moonmark_html_to_markdown(
    "<h1>Hi</h1>\n<p>A <em>brave</em> new world.</p>\n",
  ) === "# Hi\n\nA *brave* new world.\n",
  "moonmark_html_to_markdown smoke check failed",
);
console.assert(
  moonmark_ast_debug("# Hi\n\nHello *world*.\n", "commonmark") ===
    "Document\n" +
      "  Heading(1)\n" +
      "    Text(\"Hi\")\n" +
      "  Paragraph\n" +
      "    Text(\"Hello \")\n" +
      "    Emph\n" +
      "      Text(\"world\")\n" +
      "    Text(\".\")\n" &&
    moonmark_ast_debug("| a |\n| --- |\n| 1 |\n", "gfm").includes(
      "Table(cols=1, rows=1)",
    ) &&
    moonmark_ast_debug("| a |\n| --- |\n| 1 |\n", "commonmark").includes(
      "Paragraph",
    ),
  "moonmark_ast_debug smoke check failed",
);

console.assert(
  JSON.parse(moonmark_editor("# T\n\nHello world.\n")).outline[0].text === "T" &&
    moonmark_latex("# Hi\n").includes("\\section{Hi}"),
  "moonmark editor smoke check failed",
);

// Restore the autosaved document if there is one; otherwise
// start from the intro sample. An autosave that is exactly the
// old intro sample (which contained none of the toggle
// features, so the switches looked broken) is treated as no
// autosave, so returning visitors get the new intro.
const OLD_INTRO_SAMPLE = `# moonmark

一个用 **MoonBit** 写的 *CommonMark* 解析器。

- 标题、段落、列表、引用
- 代码块、链接、图片、强调
- 通过 CommonMark 0.31.2 全部 655 个官方示例

> 渲染结果在右边实时更新。

[了解 CommonMark](https://spec.commonmark.org/)
`;
let restored = null;
try { restored = localStorage.getItem("moonmark-editor-doc"); } catch (e) { /* ignore */ }
if (restored && restored !== OLD_INTRO_SAMPLE) {
  input.value = restored;
  render();
} else {
  loadSample("入门");
}
