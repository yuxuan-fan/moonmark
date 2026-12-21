// Node harness for the public benchmarks page (wasm-gc engine).
//
// Measures the demo WebAssembly build (demo/moonmark.wasm,
// produced by `sh demo/build.sh` — the wasm-gc release build the
// browser pages load first, with JS String Builtins) under node,
// on byte-identical documents dumped by
// `moon run --release cmd/bench -- --docs` into a directory.
//
// Usage: node scripts/benchmarks_wasm.mjs <docs-dir>
// Prints one JSON object: {"engine": "wasm", "docs": [...]}.
// Same shape, batch sizes and run counts as benchmarks_js.mjs,
// so the tables on the page are directly comparable.

import { readFileSync } from "node:fs";
import { join } from "node:path";

const buf = readFileSync(new URL("../demo/moonmark.wasm", import.meta.url));
const { instance } = await WebAssembly.instantiate(
  buf,
  {
    __moonbit_time_unstable: {
      instant_now: () => performance.now(),
      instant_elapsed_as_secs_f64: (start) =>
        (performance.now() - start) / 1000,
    },
  },
  { builtins: ["js-string"], importedStringConstants: "_" },
);
const {
  moonmark_render,
  moonmark_render_gfm,
  moonmark_html_to_markdown,
} = instance.exports;

// (batch per sample, samples) — same as cmd/bench/main.mbt.
const PLAN = {
  "1 KB": [200, 21],
  "10 KB": [50, 21],
  "100 KB": [5, 11],
  "1 MB": [1, 7],
};

const OPS = [
  ["render", (doc) => moonmark_render(doc)],
  ["render_gfm", (doc) => moonmark_render_gfm(doc)],
  ["html_to_markdown", (doc, html) => moonmark_html_to_markdown(html)],
];

function medianMinMax(samples) {
  const sorted = [...samples].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  return [sorted[mid], sorted[0], sorted[sorted.length - 1]];
}

function measure(fn, batch, runs) {
  for (let i = 0; i < batch; i++) fn();
  const samples = [];
  for (let r = 0; r < runs; r++) {
    const start = performance.now();
    for (let i = 0; i < batch; i++) fn();
    samples.push((performance.now() - start) / batch);
  }
  return medianMinMax(samples);
}

const docsDir = process.argv[2];
if (!docsDir) {
  console.error("usage: node scripts/benchmarks_wasm.mjs <docs-dir>");
  process.exit(1);
}

const docs = [];
for (const label of Object.keys(PLAN)) {
  const file = join(docsDir, "doc_" + label.replace(" ", "") + ".md");
  const doc = readFileSync(file, "utf-8");
  const bytes = Buffer.byteLength(doc, "utf-8");
  const html = moonmark_render(doc);
  const [batch, runs] = PLAN[label];
  const ops = [];
  for (const [name, fn] of OPS) {
    const [median, min, max] = measure(() => fn(doc, html), batch, runs);
    ops.push({
      op: name,
      median_ms: median,
      min_ms: min,
      max_ms: max,
      runs,
      batch,
      throughput_mbs: bytes / (median / 1000) / 1e6,
    });
  }
  docs.push({ label, bytes, ops });
}

console.log(JSON.stringify({ engine: "wasm", docs }));
