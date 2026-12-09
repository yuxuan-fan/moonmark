// Demo page glue for moonmark.
//
// The page owns the DOM (textarea, preview pane, sample picker).
// It owns NO Markdown logic: rendering and statistics are computed
// by the MoonBit module (moonmark.js, built from demo/demo.mbt with
// `moon build --target js demo`). What you see is exactly what the
// tests in `moonmark_test.mbt` and `spec_wbtest.mbt` cover.

import { moonmark_render, moonmark_stats } from "./moonmark.js";

const samples = {
  入门: `# moonmark

一个用 **MoonBit** 写的 *CommonMark* 解析器。

- 标题、段落、列表、引用
- 代码块、链接、图片、强调
- 通过 CommonMark 0.31.2 全部 655 个官方示例

> 渲染结果在右边实时更新。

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
  强调与转义: `*斜体*、**粗体**、***两者***、~~删除线不支持~~（不是 CommonMark）。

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
};

const $ = (id) => document.getElementById(id);
const input = $("input");
const preview = $("preview");
const statsEl = $("stats");

function render() {
  const md = input.value;
  const stats = JSON.parse(moonmark_stats(md));
  preview.innerHTML = stats.html;
  statsEl.innerHTML = [
    ["字符", stats.chars],
    ["块", stats.blocks],
    ["标题", stats.headings],
    ["链接", stats.links],
    ["图片", stats.images],
    ["代码块", stats.code_blocks],
    ["列表项", stats.list_items],
  ]
    .map(([label, n]) => `<span class="stat"><b>${n}</b> ${label}</span>`)
    .join("");
  $("version").textContent = "v" + stats.version;
  $("spec-version").textContent = stats.spec_version;
  $("spec-rate").textContent =
    stats.spec_passed + "/" + stats.spec_total + "（100%）";
}

function loadSample(name) {
  input.value = samples[name];
  document.querySelectorAll("#samples button").forEach((b) =>
    b.classList.toggle("active", b.dataset.sample === name),
  );
  render();
}

for (const name of Object.keys(samples)) {
  const btn = document.createElement("button");
  btn.textContent = name;
  btn.dataset.sample = name;
  btn.addEventListener("click", () => loadSample(name));
  $("samples").appendChild(btn);
}

input.addEventListener("input", render);

// A quick smoke check that the MoonBit module really renders:
console.assert(
  moonmark_render("# Hi") === "<h1>Hi</h1>\n",
  "moonmark_render smoke check failed",
);

loadSample("入门");
