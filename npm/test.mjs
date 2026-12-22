// Smoke tests for the npm package: ESM import and CJS require must
// both load and render. Run with `npm test` (node test.mjs).
import assert from "node:assert/strict";
import { createRequire } from "node:module";
import * as esm from "./moonmark.mjs";

const require = createRequire(import.meta.url);
const cjs = require("./moonmark.cjs");

const TABLE = "| a | b |\n|---|---|\n| 1 | 2 |\n";

for (const [label, m] of [["esm", esm], ["cjs", cjs]]) {
  // 41 functions x (camelCase + snake_case + raw), minus duplicates
  // where camelCase == snake_case.
  assert.equal(Object.keys(m).length, 115, `${label}: export count`);
  for (const fn of Object.values(m)) assert.equal(typeof fn, "function");

  assert.equal(m.render("# Hello *world*"), "<h1>Hello <em>world</em></h1>\n", label);
  assert.equal(m.render_gfm(TABLE).includes("<table>"), true, label);
  assert.equal(m.renderGfm("~~gone~~").includes("<del>gone</del>"), true, label);
  assert.equal(m.renderChat("<script>alert(1)</script> **hi**").includes("<script>"), false, label);
  assert.equal(m.moonmark_render_gfm, m.renderGfm, `${label}: aliases are identical`);
  assert.equal(m.renderOptions("# Hi", true, false, false, false), "<h1>Hi</h1>\n", label);

  const stats = JSON.parse(m.stats("# Hi\n\ntext"));
  assert.equal(stats.spec_passed, 655, label);
  assert.equal(stats.version, "0.36.1", label);

  assert.equal(m.yamlParse("a: 1\n"), '{"a":1}', label);
  assert.match(m.yamlParse("a: ["), /^error: /, label);
  assert.equal(m.tomlToJson("a = 1\n"), '{"a":1}', label);
  assert.equal(m.htmlToMarkdown("<h1>Hi</h1>"), "# Hi\n", label);
  assert.equal(
    m.schemaValidateJson('{"a":1}', '{"type":"object"}'),
    "valid",
    label,
  );
  const converted = JSON.parse(m.configConvert("a: 1\n", "auto", "json"));
  assert.equal(converted.ok, true, label);
  assert.equal(converted.from, "yaml", label);
}

console.log("moonmark npm smoke tests passed (esm + cjs)");
