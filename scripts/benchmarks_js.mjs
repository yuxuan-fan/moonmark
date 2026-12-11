// Node harness for the public benchmarks page.
//
// Measures the demo JS build (demo/moonmark.js, produced by
// `sh demo/build.sh` — a JS-backend build, not WebAssembly)
// under node, on byte-identical documents dumped by
// `moon run --release cmd/bench -- --docs` into a directory.
//
// Usage: node scripts/benchmarks_js.mjs <docs-dir>
// Prints one JSON object: {"engine": "js", "docs": [...]}.
// Same shape, batch sizes and run counts as the native runner
// in cmd/bench/main.mbt, so the two tables on the page are
// directly comparable. Parse-only is not measured here: the
// demo package does not export a parse-only entry point.

import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import {
  moonmark_render,
  moonmark_render_gfm,
  moonmark_html_to_markdown,
} from "../demo/moonmark.js";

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
  // One untimed warmup batch first.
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
  console.error("usage: node scripts/benchmarks_js.mjs <docs-dir>");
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

console.log(JSON.stringify({ engine: "js", docs }));
