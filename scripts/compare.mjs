#!/usr/bin/env node
// Conformance / security / size / speed comparison behind
// demo/compare.html. Everything printed here is measured locally;
// nothing is copied from other projects' marketing pages.
//
// Setup (throwaway dir, keeps the repo dependency-free):
//   mkdir -p /tmp/compare && cd /tmp/compare && npm init -y
//   npm install markdown-it marked commonmark pulldown-cmark
// Run:
//   COMPARE_DEPS=/tmp/compare/node_modules node scripts/compare.mjs
//
// Method:
// - CommonMark: the 655 official spec 0.31.2 examples embedded in
//   src/core/spec_data.mbt, byte-exact HTML comparison (trailing
//   newline added to the expected output, as in spec_wbtest.mbt).
//   Each library runs in its default configuration, except
//   markdown-it which is also run with { html: true } because its
//   default disables raw HTML and would fail those examples by
//   design rather than by parsing. Both numbers are printed.
// - GFM: feature probes (table / strikethrough / task list /
//   autolink literal / footnote) in each library's default or
//   documented GFM configuration.
// - XSS: raw-HTML and dangerous-URL probes in default config and,
//   where the library offers one, its safe/chat configuration.
// - Size: published entry file(s) of each npm package (raw+gzip);
//   moonmark core-only JS probe from scripts/measure_bundles.sh and
//   the demo wasm are measured separately and stated on the page.
// - Speed: same ~100 KB Markdown input, median of 31 runs after
//   3 warmups, default configuration.
import { readFileSync, statSync } from "node:fs";
import { gzipSync } from "node:zlib";
import { createRequire } from "node:module";
import { pathToFileURL } from "node:url";

const deps = process.env.COMPARE_DEPS || "/tmp/compare/node_modules";
const require = createRequire(deps + "/x.js");
const root = new URL("..", import.meta.url).pathname;

// --- extract the 655 spec cases from the MoonBit data file ---
function specCases() {
  const src = readFileSync(root + "src/core/spec_data.mbt", "utf8");
  const strings = [];
  let i = src.indexOf("pub fn spec_cases");
  while (i < src.length) {
    if (src[i] === '"') {
      let j = i + 1, out = "";
      while (src[j] !== '"') {
        if (src[j] === "\\") {
          const c = src[j + 1];
          const map = { n: "\n", t: "\t", r: "\r", '"': '"', "\\": "\\" };
          if (c === "u" && src[j + 2] === "{") {
            const end = src.indexOf("}", j);
            out += String.fromCodePoint(parseInt(src.slice(j + 3, end), 16));
            j = end + 1;
          } else if (c in map) { out += map[c]; j += 2; }
          else throw new Error("unknown escape \\" + c);
        } else { out += src[j]; j++; }
      }
      strings.push(out);
      i = j + 1;
    } else i++;
  }
  const cases = [];
  for (let k = 0; k + 1 < strings.length; k += 2)
    cases.push([strings[k], strings[k + 1]]);
  return cases;
}

const cases = specCases();
console.log("spec cases extracted:", cases.length);

const moonmark = await import(pathToFileURL(root + "npm/moonmark.mjs"));
const MarkdownIt = require("markdown-it");
const { marked } = require("marked");
const commonmark = require("commonmark");
const pulldown = await import(pathToFileURL(deps + "/pulldown-cmark/dist/index.js"));

const cmParser = new commonmark.Parser();
const cmRenderer = new commonmark.HtmlRenderer();
const mdItDefault = new MarkdownIt();
const mdItHtml = new MarkdownIt({ html: true });

const engines = {
  "moonmark render": (md) => moonmark.render(md),
  "markdown-it (default)": (md) => mdItDefault.render(md),
  "markdown-it (html:true)": (md) => mdItHtml.render(md),
  "marked (default)": (md) => marked.parse(md),
  "commonmark.js": (md) => cmRenderer.render(cmParser.parse(md)),
  "pulldown-cmark (wasm pkg)": (md) => pulldown.parse(md),
};

console.log("\n== CommonMark 0.31.2 spec, byte-exact ==");
for (const [name, fn] of Object.entries(engines)) {
  let pass = 0;
  for (const [md, expected] of cases) {
    const want = expected === "" ? "" : expected + "\n";
    let got;
    try { got = fn(md); } catch { got = null; }
    if (got === want) pass++;
  }
  console.log(`${name}: ${pass}/${cases.length}`);
}

// --- GFM feature probes ---
const gfmProbes = {
  table: "| a | b |\n| - | - |\n| 1 | 2 |\n",
  strikethrough: "~~gone~~\n",
  tasklist: "- [ ] todo\n- [x] done\n",
  autolink: "visit www.example.com now\n",
  footnote: "text[^1]\n\n[^1]: note\n",
};
const gfmCheck = {
  table: (h) => h.includes("<table"),
  strikethrough: (h) => h.includes("<del>") || h.includes("<s>"),
  tasklist: (h) => h.includes('type="checkbox"'),
  autolink: (h) => h.includes('href="http://www.example.com"') || h.includes('href="https://www.example.com"'),
  footnote: (h) => h.includes("footnote") || h.includes('href="#fn'),
};
const gfmEngines = {
  "moonmark renderGfm": (md) => moonmark.renderGfm(md),
  "markdown-it (default)": (md) => mdItDefault.render(md),
  "marked (gfm default on)": (md) => marked.parse(md),
  "commonmark.js": (md) => cmRenderer.render(cmParser.parse(md)),
  "pulldown-cmark (wasm pkg)": (md) => pulldown.parse(md),
};
console.log("\n== GFM feature probes (default/documented config) ==");
for (const [name, fn] of Object.entries(gfmEngines)) {
  const row = Object.entries(gfmProbes).map(([k, md]) => {
    let ok = false;
    try { ok = gfmCheck[k](fn(md)); } catch {}
    return `${k}=${ok ? "yes" : "no"}`;
  });
  console.log(`${name}: ${row.join(" ")}`);
}

// --- XSS / raw HTML probes ---
const xssProbes = {
  scriptTag: "hi <script>alert(1)</script> bye\n",
  imgOnerror: '<img src=x onerror="alert(1)">\n',
  jsLink: "[click](javascript:alert(1))\n",
  dataLink: "[click](data:text/html;base64,PHNjcmlwdD5hbGVydCgxKTwvc2NyaXB0Pg==)\n",
};
function xssVerdict(html) {
  const live = [];
  if (/<script[\s>]/.test(html)) live.push("script");
  if (/<img[^>]+onerror/.test(html)) live.push("onerror");
  if (/href="javascript:/.test(html)) live.push("javascript:");
  if (/href="data:text\/html/.test(html)) live.push("data:");
  return live.length ? "LIVE:" + live.join(",") : "inert";
}
const chatFn = moonmark.renderChat || moonmark.render_chat;
const xssEngines = {
  "moonmark render (default)": (md) => moonmark.render(md),
  ...(chatFn ? { "moonmark renderChat": (md) => chatFn(md) } : {}),
  "markdown-it (default)": (md) => mdItDefault.render(md),
  "marked (default)": (md) => marked.parse(md),
  "commonmark.js (default)": (md) => cmRenderer.render(cmParser.parse(md)),
  "commonmark.js (safe:true)": (md) =>
    new commonmark.HtmlRenderer({ safe: true }).render(cmParser.parse(md)),
  "pulldown-cmark (wasm pkg)": (md) => pulldown.parse(md),
};
console.log("\n== XSS probes ==");
for (const [name, fn] of Object.entries(xssEngines)) {
  const row = Object.entries(xssProbes).map(([k, md]) => {
    let v;
    try { v = xssVerdict(fn(md)); } catch { v = "error"; }
    return `${k}=${v}`;
  });
  console.log(`${name}: ${row.join(" ")}`);
}
console.log("moonmark exports with chat/safe:", Object.keys(moonmark).filter(k => /chat|safe/i.test(k)).join(",") || "(none)");

// --- sizes of published entry files ---
console.log("\n== published entry sizes (raw / gzip) ==");
function sizeOf(label, paths) {
  let raw = 0, gz = 0;
  for (const p of paths) {
    const buf = readFileSync(p);
    raw += buf.length;
    gz += gzipSync(buf).length;
  }
  console.log(`${label}: ${raw} / ${gz}`);
}
sizeOf("moonmark npm moonmark.mjs (all features)", [root + "npm/moonmark.mjs"]);
sizeOf("moonmark demo wasm (all features)", [root + "demo/moonmark.wasm"]);
sizeOf("markdown-it dist/markdown-it.min.js", [deps + "/markdown-it/dist/browser/markdown-it.umd.min.js"]);
sizeOf("marked lib/marked.umd.js", [deps + "/marked/lib/marked.umd.js"]);
sizeOf("commonmark dist/commonmark.min.js", [deps + "/commonmark/dist/commonmark.min.js"]);
sizeOf("pulldown-cmark wasm+js glue", [
  deps + "/pulldown-cmark/dist/index_bg.wasm",
  deps + "/pulldown-cmark/dist/index_bg.js",
]);
for (const p of ["markdown-it", "marked", "commonmark", "pulldown-cmark"]) {
  const pkg = JSON.parse(readFileSync(`${deps}/${p}/package.json`, "utf8"));
  console.log(`version ${p}: ${pkg.version}`);
}

// --- speed: same ~100 KB input, median of 31 ---
const chunk = [
  "# Heading *emphasis*\n",
  "A paragraph with [a link](https://example.com), `code`, **bold** and ~~strike~~ text that keeps going for a while.\n",
  "- item one\n- item two\n  - nested\n",
  "| col a | col b |\n| ----- | ----- |\n| 1 | 2 |\n",
  "> a blockquote with *emphasis*\n",
  "```js\nconst x = 1 + 2;\n```\n",
].join("\n");
let big = "";
while (big.length < 100 * 1024) big += chunk;
console.log(`\n== speed, ${big.length} bytes input, median of 31 ==`);
const speedEngines = {
  "moonmark render": (md) => moonmark.render(md),
  "moonmark renderGfm": (md) => moonmark.renderGfm(md),
  "markdown-it (default)": (md) => mdItDefault.render(md),
  "marked (default)": (md) => marked.parse(md),
  "commonmark.js": (md) => cmRenderer.render(cmParser.parse(md)),
  "pulldown-cmark (wasm pkg)": (md) => pulldown.parse(md),
};
for (const [name, fn] of Object.entries(speedEngines)) {
  for (let w = 0; w < 3; w++) fn(big);
  const times = [];
  for (let r = 0; r < 31; r++) {
    const t0 = performance.now();
    fn(big);
    times.push(performance.now() - t0);
  }
  times.sort((a, b) => a - b);
  console.log(`${name}: median ${times[15].toFixed(2)} ms (min ${times[0].toFixed(2)}, max ${times[30].toFixed(2)})`);
}
