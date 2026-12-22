// Demo page glue for moonmark.
//
// The page owns the DOM (textarea, preview pane, sample picker).
// It owns NO Markdown logic: rendering and statistics are computed
// by the MoonBit module (demo/demo.mbt, loaded by engine.js as
// WebAssembly where supported, JavaScript otherwise). What you see
// is exactly what the tests in `moonmark_test.mbt` and
// `spec_wbtest.mbt` cover.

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
  moonmark_engine_kind,
} from "./engine.js?v=20261221";

const samples = {
  入门: `# moonmark

一个用 **MoonBit** 写的 *CommonMark* 解析器，通过官方全部 655 个示例。左边写 Markdown，右边实时预览——表格、代码高亮、定义列表、数学公式默认全部开启。

## 表格与任务列表

| 功能 | 状态 |
| --- | --- |
| CommonMark 655/655 | ✓ |
| ~~旧价格~~ 现价 | GFM 删除线 |

- [x] 任务列表已完成
- [ ] 试试改左边任意一处，右边立刻变

## 代码高亮

\`\`\`moonbit
fn main {
  let html = moonmark.render_gfm("# Hi")
  println(html)
}
\`\`\`

## 定义列表与上标

定义列表
:   这一行是上面术语的释义，面积可以写 x^2^ 平方米。

## 数学公式

质能方程 $E = mc^2$，块公式也支持：

$$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}$$

> 点上方示例还能载入更多专题文档；渲染选项在工具栏右侧的齿轮里。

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
  代码高亮: "# 代码高亮\n\n8 种语言自动着色：\n\n```rust\nfn main() {\n  let mut x = 1; // note\n  println!(\"{}\", x);\n}\n```\n\n```python\ndef greet(name): # 问候\n    return f\"hi {name}\"\n```\n\n```javascript\nconst add = (a, b) => a + b; /* note */\n```\n",
  强调与转义: `*斜体*、**粗体**、***两者***。

GFM 默认开启，删除线直接生效：~~被删掉的文字~~。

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

> 提示：删除线是 GFM 扩展，在工具栏齿轮的渲染设置里关掉 GFM 后会恢复成字面上的 ~~~~。
`,
  博客文章: `# 为什么我选择用 MoonBit 写解析器

*2026-12-09*

写解析器最难的不是语法，而是**标准**。CommonMark 有 655 个官方例子，每一个都是外部裁判：过了就是过了，没过就是没过。

## 三个理由

1. **可验证**：规格测试就是验收标准
2. **可复用**：库给别的 MoonBit 开发者调用
3. **可测量**：性能数字来自真实基准测试

| 指标 | 数值 |
| --- | ---: |
| CommonMark 例子 | 655/655 |
| 100 KB 文档渲染（native release） | 2.52 ms（2026-12-18 实测） |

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
| 解析（CommonMark） | 1.59 ms | 16.7 ms |
| 渲染（CommonMark） | 2.52 ms | 28.9 ms |
| 渲染（GFM，全部扩展） | 3.23 ms | 33.2 ms |
| HTML → Markdown | 3.77 ms | 40.3 ms |

数字是 2026-12-18 实测的中位值（native release），完整表格见[性能基准页](benchmarks.html)。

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
  inputMetaEl.textContent = stats.chars + " 字符";
  $("version").textContent = "v" + stats.version;
  $("spec-version").textContent = stats.spec_version;
  $("spec-rate").textContent =
    stats.spec_passed + "/" + stats.spec_total + "（100%）";
  $("version-badge").textContent = stats.version;
  $("engine-kind").textContent =
    moonmark_engine_kind === "wasm"
      ? "引擎：WebAssembly（wasm-gc）"
      : "引擎：JavaScript（此浏览器不支持 wasm-gc，已回退）";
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

let undoSnapshot = null;
let undoTimer = null;
function isDirty() {
  const cur = samples[currentSample];
  return input.value.trim() !== "" && input.value !== cur;
}
function loadSample(name, skipConfirm) {
  if (name === "HTML \u2192 Markdown") {
    window.location.href = "./tools.html#tool-html2md";
    return;
  }
  if (!skipConfirm && name !== currentSample && isDirty()) {
    if (!window.confirm("当前内容会被示例「" + name + "」覆盖，确定切换吗？切换后仍可撤销。")) return;
  }
  undoSnapshot = { text: input.value, sample: currentSample };
  currentSample = name;
  document.querySelectorAll("#samples button").forEach((b) =>
    b.classList.toggle("active", b.dataset.sample === name),
  );
  input.value = samples[name];
  gfmToggle.checked = true;
  highlightToggle.checked = true;
  extraToggle.checked = true;
  mathToggle.checked = true;
  render();
  const bar = $("undo-bar");
  if (bar && undoSnapshot.text !== input.value) {
    $("undo-text").textContent = "已切换到示例「" + name + "」";
    bar.classList.add("show");
    clearTimeout(undoTimer);
    undoTimer = setTimeout(() => bar.classList.remove("show"), 12000);
  }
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
$("view-source").addEventListener("click", toggleSource);
$("export-html").addEventListener("click", exportHtml);
$("export-latex").addEventListener("click", exportLatex);
$("export-md").addEventListener("click", exportMarkdown);
$("open-md").addEventListener("click", () => $("open-md-file").click());
$("open-md-file").addEventListener("change", (ev) => openMarkdownFile(ev.target.files[0]));
$("copy-html").addEventListener("click", copyHtml);
$("theme-toggle").addEventListener("click", toggleTheme);
const popovers = [$("render-settings"), $("export-menu")];
document.addEventListener("click", (ev) => {
  for (const pop of popovers) {
    if (pop.open && !pop.contains(ev.target)) pop.open = false;
  }
});
document.addEventListener("keydown", (ev) => {
  if (ev.key === "Escape") for (const pop of popovers) pop.open = false;
});
$("export-menu").addEventListener("click", (ev) => {
  if (ev.target.closest("button")) $("export-menu").open = false;
});


// UX: undo sample switch, install tabs, copy buttons.
$("undo-sample")?.addEventListener("click", () => {
  if (!undoSnapshot) return;
  input.value = undoSnapshot.text;
  currentSample = undoSnapshot.sample;
  document.querySelectorAll("#samples button").forEach((b) =>
    b.classList.toggle("active", b.dataset.sample === currentSample),
  );
  undoSnapshot = null;
  $("undo-bar").classList.remove("show");
  render();
});
input.addEventListener("input", () => {
  if (currentSample && input.value !== samples[currentSample]) {
    document.querySelectorAll("#samples button").forEach((b) =>
      b.classList.remove("active"),
    );
  }
});
document.querySelectorAll(".install-tabs [role=tab]").forEach((tab) => {
  tab.addEventListener("click", () => {
    document.querySelectorAll(".install-tabs [role=tab]").forEach((t) =>
      t.setAttribute("aria-selected", String(t === tab)),
    );
    document.querySelectorAll(".install-panel").forEach((panel) => {
      panel.hidden = panel.id !== tab.getAttribute("aria-controls");
    });
  });
});
document.querySelectorAll(".copy-cmd").forEach((btn) => {
  btn.addEventListener("click", async () => {
    try {
      await navigator.clipboard.writeText(btn.dataset.copy);
      btn.textContent = "已复制 \u2713";
    } catch (e) { btn.textContent = "复制失败"; }
    setTimeout(() => { btn.textContent = "复制"; }, 1500);
  });
});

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
    moonmark_json_parse('"\\uD83D\\uDE00"') === '"\u{1F600}"',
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
const isOldIntro =
  restored === OLD_INTRO_SAMPLE ||
  (restored !== null &&
    restored.startsWith("# moonmark") &&
    restored.includes("工具栏的一个开关"));
if (restored && !isOldIntro) {
  input.value = restored;
  render();
} else {
  loadSample("入门");
}
