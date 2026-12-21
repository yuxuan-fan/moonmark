// Tools page glue for moonmark (tools.html).
//
// The 12 tool sections used to pile onto the homepage; they live
// here now so the homepage stays a focused product page. This
// file owns NO Markdown logic: every computation is the MoonBit
// module (loaded by engine.js as WebAssembly where supported,
// JavaScript otherwise). The shared Markdown input at the top
// feeds the AST view and the developer tools.

import {
  moonmark_render_gfm,
  moonmark_lint,
  moonmark_toc,
  moonmark_stream_demo,
  moonmark_diff,
  moonmark_analyze,
  moonmark_ast_debug,
  moonmark_doc_site,
  moonmark_toml_parse,
  moonmark_toml_parse_11,
  moonmark_toml_serialize,
  moonmark_toml_serialize_11,
  moonmark_json_parse,
  moonmark_json_bench,
  moonmark_stats,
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

const $ = (id) => document.getElementById(id);
$("perf-status").textContent =
  moonmark_engine_kind === "wasm"
    ? "还没测过。实测用的是 WebAssembly 构建（moonmark.wasm，wasm-gc），比 native release 慢是正常的。"
    : "还没测过。此浏览器不支持 wasm-gc，实测用的是 JavaScript 回退构建（moonmark.js），比 native release 慢是正常的。";
const input = $("input");
const preview = $("preview");
let streamTimer = null;

function applyTheme(theme) {
  document.documentElement.setAttribute("data-theme", theme);
  $("theme-toggle").textContent = theme === "dark" ? "☀️ 浅色" : "🌙 深色";
  try { localStorage.setItem("moonmark-theme", theme); } catch (e) { /* ignore */ }
}

$("theme-toggle").addEventListener("click", () => {
  const next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
  applyTheme(next);
});
applyTheme(document.documentElement.getAttribute("data-theme") || "light");

function renderInput() {
  preview.innerHTML = moonmark_render_gfm(input.value);
  $("ast-output").textContent = moonmark_ast_debug(input.value, "gfm");
}
input.addEventListener("input", renderInput);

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
  "stats": { "spec": 655, "tests": 4686 }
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
  const html = moonmark_render_gfm(md);
  const back = moonmark_html_to_markdown(html);
  const htmlBack = moonmark_render_gfm(back);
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

renderInput();
