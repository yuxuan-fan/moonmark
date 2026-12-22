import { readFileSync, existsSync, statSync, readdirSync } from "node:fs";
import { join, dirname, resolve } from "node:path";
import { lint } from "../npm/moonmark.mjs";
const failOn = process.env.MOONMARK_FAIL_ON || "any";
let files = [];
function collect(p){ if(!existsSync(p)) return; const s=statSync(p);
  if(s.isDirectory()){ for(const e of readdirSync(p)) if(e!=="node_modules"&&e!==".git") collect(join(p,e)); }
  else if(/\.mdx?$/.test(p)) files.push(p); }
(process.argv.slice(2).length?process.argv.slice(2):["."]).forEach(collect);
let problems={lint:0,links:0,headings:0};
for(const f of files){ const md=readFileSync(f,"utf8");
  const report=lint(md);
  if(!report.includes("no issues")){ console.log(`::warning file=${f}::${report.split("\n").slice(1).join(" ")}`);
    problems.lint++; if(report.includes("heading-jump")) problems.headings++; }
  for(const m of md.matchAll(/\[[^\]]*\]\(([^)\s]+)\)/g)){ const href=m[1];
    if(/^(https?:|mailto:|#)/.test(href)) continue;
    const target=resolve(dirname(f), decodeURIComponent(href.split("#")[0]));
    if(href.split("#")[0] && !existsSync(target)){ console.log(`::error file=${f}::broken link ${href}`); problems.links++; } }
}
console.log(`moonmark: checked ${files.length} file(s), lint=${problems.lint} links=${problems.links} headings=${problems.headings}`);
const fail = failOn==="any" ? (problems.lint+problems.links>0)
  : failOn==="never" ? false : problems[failOn]>0;
process.exit(fail?1:0);
