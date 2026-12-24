#!/usr/bin/env node
// Smoke test for check.mjs against the fixtures in action/test/:
// good.md passes, bad.md fails with one of each problem, and
// MOONMARK_FAIL_ON=never reports without failing.
import { spawnSync } from "node:child_process";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));

function run(args, env = {}) {
  const r = spawnSync(process.execPath, [join(here, "check.mjs"), ...args], {
    encoding: "utf8",
    env: { ...process.env, ...env },
  });
  return { status: r.status, out: r.stdout + r.stderr };
}

function check(cond, what, detail) {
  if (!cond) {
    console.error("FAIL:", what);
    console.error(detail);
    process.exit(1);
  }
}

const good = run([join(here, "test", "good.md")]);
check(good.status === 0, "good.md passes", good.out);
check(good.out.includes("lint=0 links=0 headings=0"), "good.md clean", good.out);

const bad = run([join(here, "test", "bad.md")]);
check(bad.status === 1, "bad.md fails", bad.out);
check(bad.out.includes("lint=1 links=1 headings=1"), "bad.md counts", bad.out);
check(bad.out.includes("broken link missing.md"), "bad.md link", bad.out);

const never = run([join(here, "test", "bad.md")], {
  MOONMARK_FAIL_ON: "never",
});
check(never.status === 0, "fail-on=never passes", never.out);
check(bad.out.includes("issues/new?template=bug_report.yml"), "bad.md feedback link", bad.out);
check(!good.out.includes("issues/new"), "good.md no feedback link", good.out);

console.log("action smoke tests passed");
