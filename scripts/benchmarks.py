#!/usr/bin/env python3
"""Measure moonmark's real performance on this machine and publish
it as docs/benchmarks.html (via demo/benchmarks.html, the source
of truth — demo/build.sh syncs it to docs/).

What it does, in order:
  1. `sh demo/build.sh` — rebuild the demo wasm-gc and JS builds
     from current source, so the node numbers measure the same
     code.
  2. `moon run --release --target native cmd/bench -- --docs` —
     dump the four benchmark documents (byte-identical for both
     engines) into a temp dir.
  3. `moon run --release --target native cmd/bench` — native
     release numbers (parse, CommonMark render, GFM render,
     HTML -> Markdown), median of N samples each.
  4. `node scripts/benchmarks_wasm.mjs <docs-dir>` and
     `node scripts/benchmarks_js.mjs <docs-dir>` — the same
     documents through the demo wasm-gc build (the browser
     pages' primary engine) and the JS fallback build, under
     node.
  5. Write scripts/benchmarks_results.json (raw numbers +
     generic environment note + commands) and
     demo/benchmarks.html. No machine-identifying details
     (CPU model, memory, kernel, hostname, local paths) are
     recorded or published.

No comparisons with other implementations are measured or
shown: cmark, pulldown-cmark and friends were not run here,
so the page only quotes moonmark's own numbers and says so.

Usage: python3 scripts/benchmarks.py
Run from the repository root. Requires moon and node on PATH
(moon is also looked up at ~/.moon/bin/moon).
"""

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from datetime import datetime, timezone, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MOON = shutil.which("moon") or os.path.expanduser("~/.moon/bin/moon")
NODE = shutil.which("node") or "node"

NATIVE_CMD = [MOON, "run", "--release", "--target", "native", "cmd/bench"]
DOCS_CMD = NATIVE_CMD + ["--", "--docs"]
JS_SCRIPT = "scripts/benchmarks_js.mjs"
WASM_SCRIPT = "scripts/benchmarks_wasm.mjs"

OP_LABELS = {
    "parse": "解析（CommonMark，仅解析）",
    "render": "渲染（CommonMark，解析 + 渲染）",
    "render_gfm": "渲染（GFM，全部扩展）",
    "html_to_markdown": "HTML → Markdown",
}


def run(cmd, cwd=ROOT, capture=True):
    proc = subprocess.run(
        cmd, cwd=cwd, capture_output=capture, text=True, timeout=900,
    )
    if proc.returncode != 0:
        print(proc.stdout)
        print(proc.stderr, file=sys.stderr)
        raise SystemExit(f"command failed ({proc.returncode}): {' '.join(cmd)}")
    return proc.stdout


def fmt_ms(x):
    if x >= 10:
        return f"{x:.1f}"
    if x >= 1:
        return f"{x:.2f}"
    return f"{x:.3f}"


def fmt_bytes(n):
    return f"{n:,}"


def find_op(docs, label, op):
    for doc in docs:
        if doc["label"] == label:
            for row in doc["ops"]:
                if row["op"] == op:
                    return doc, row
    raise KeyError(f"{label} / {op}")


def table_rows(docs):
    rows = []
    for doc in docs:
        for op in doc["ops"]:
            rows.append(
                "<tr><td>{label}</td><td>{bytes} 字节</td>"
                "<td>{name}</td><td><b>{median} ms</b></td>"
                "<td>{min_ms} – {max_ms} ms</td>"
                "<td>{runs} 次 × 每批 {batch} 次</td>"
                "<td>{tput} MB/s</td></tr>".format(
                    label=doc["label"],
                    bytes=fmt_bytes(doc["bytes"]),
                    name=OP_LABELS[op["op"]],
                    median=fmt_ms(op["median_ms"]),
                    min_ms=fmt_ms(op["min_ms"]),
                    max_ms=fmt_ms(op["max_ms"]),
                    runs=op["runs"],
                    batch=op["batch"],
                    tput=f"{op['throughput_mbs']:.1f}",
                )
            )
    return "\n".join(rows)


def main():
    print("== 1. rebuild demo wasm-gc + JS builds ==")
    run(["sh", "demo/build.sh"])
    print("== 2. dump benchmark documents ==")
    docs_out = run(DOCS_CMD)
    tmp = Path(tempfile.mkdtemp(prefix="moonmark-bench-"))
    docs = {}
    for part in docs_out.split("===DOC ")[1:]:
        label, rest = part.split("===\n", 1)
        # The "\n" before ===END DOC=== is the newline println()
        # added after the document, so the text before it is
        # exactly the document — no stripping.
        content, _ = rest.split("\n===END DOC===", 1)
        path = tmp / ("doc_" + label.replace(" ", "") + ".md")
        path.write_text(content, encoding="utf-8")
        docs[label] = path
    print("docs in", tmp, sorted(p.name for p in tmp.iterdir()))

    print("== 3. native release measurement ==")
    native = json.loads(run(NATIVE_CMD))
    print("== 4. wasm-gc demo build measurement (node) ==")
    wasm = json.loads(run([NODE, WASM_SCRIPT, str(tmp)]))
    print("== 5. JS demo build measurement (node) ==")
    js = json.loads(run([NODE, JS_SCRIPT, str(tmp)]))

    # All engines must have measured the same documents.
    for nd, wd in zip(native["docs"], wasm["docs"]):
        assert nd["label"] == wd["label"] and nd["bytes"] == wd["bytes"]
    for nd, jd in zip(native["docs"], js["docs"]):
        assert nd["label"] == jd["label"], (nd["label"], jd["label"])
        assert nd["bytes"] == jd["bytes"], (nd["label"], nd["bytes"], jd["bytes"])
        assert jd["bytes"] == docs[nd["label"]].stat().st_size, nd["label"]

    print("== 6. environment note (generic, no machine details) ==")
    # No environment characterization is published: only
    # toolchain versions (no paths) and the measurement date.
    # CPU model, memory, kernel, hostname, machine type and
    # local paths all stay out.
    moon_raw = run([MOON, "--version"]).splitlines()[0].strip()
    moon_version = re.search(r"moon\s+[\d.]+", moon_raw).group(0)
    node_raw = run([NODE, "--version"]).strip()
    node_version = re.search(r"v\d+", node_raw).group(0)
    now_utc = datetime.now(timezone.utc)
    cst = timezone(timedelta(hours=8))
    now_cst = now_utc.astimezone(cst)
    date_str = now_cst.strftime("%Y-%m-%d")
    mod_text = (ROOT / "moon.mod").read_text(encoding="utf-8")
    version = re.search(r'^version\s*=\s*"([^"]+)"', mod_text, re.M).group(1)
    env_lines = (
        "数字为多次运行的中位数，附最小 – 最大区间；"
        "不同机器上重测数字会变，量级一般不变。\n"
        f"moon：{moon_version}\n"
        f"node：{node_version}\n"
        f"测量日期：{date_str}"
    )
    print(env_lines)
    # Commands as published: generic `moon`, never a local path.
    native_cmd_str = "moon run --release --target native cmd/bench"
    docs_cmd_str = native_cmd_str + " -- --docs"

    results = {
        "date": date_str,
        "environment": {
            "moon": moon_version,
            "node": node_version,
        },
        "commands": {
            "native": native_cmd_str,
            "docs": docs_cmd_str,
            "wasm": f"node {WASM_SCRIPT} <docs-dir>",
            "js": f"node {JS_SCRIPT} <docs-dir>",
        },
        "native": native,
        "wasm": wasm,
        "js": js,
    }
    (ROOT / "scripts" / "benchmarks_results.json").write_text(
        json.dumps(results, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )

    # Headline cards (native 100 KB / 1 MB render, wasm-gc and
    # JS-fallback 100 KB render — the two browser engines).
    d100, r100 = find_op(native["docs"], "100 KB", "render")
    d1m, r1m = find_op(native["docs"], "1 MB", "render")
    _, w100 = find_op(wasm["docs"], "100 KB", "render")
    _, j100 = find_op(js["docs"], "100 KB", "render")
    showcase = (
        '<div class="card"><div class="num">{r100} ms</div>'
        '<div class="label">native release 渲染 100 KB 文档（中位，{b100} 字节）</div></div>'
        '<div class="card"><div class="num">{r1m} ms</div>'
        '<div class="label">native release 渲染 1 MB 文档（中位，{b1m} 字节，{t1m} MB/s）</div></div>'
        '<div class="card"><div class="num">{w100} ms</div>'
        '<div class="label">WebAssembly 构建（node）渲染同一份 100 KB 文档（中位）</div></div>'
        '<div class="card"><div class="num">{j100} ms</div>'
        '<div class="label">JavaScript 回退构建（node）渲染同一份 100 KB 文档（中位）</div></div>'
    ).format(
        r100=fmt_ms(r100["median_ms"]),
        b100=fmt_bytes(d100["bytes"]),
        r1m=fmt_ms(r1m["median_ms"]),
        b1m=fmt_bytes(d1m["bytes"]),
        t1m=f"{r1m['throughput_mbs']:.1f}",
        w100=fmt_ms(w100["median_ms"]),
        j100=fmt_ms(j100["median_ms"]),
    )

    html = TEMPLATE
    html = html.replace("%%DATE%%", date_str)
    html = html.replace("%%VERSION%%", version)
    html = html.replace("%%SHOWCASE%%", showcase)
    html = html.replace("%%NATIVE_ROWS%%", table_rows(native["docs"]))
    html = html.replace("%%WASM_ROWS%%", table_rows(wasm["docs"]))
    html = html.replace("%%JS_ROWS%%", table_rows(js["docs"]))
    html = html.replace("%%ENV%%", env_lines)
    html = html.replace("%%NATIVE_CMD%%", native_cmd_str)
    html = html.replace("%%DOCS_CMD%%", docs_cmd_str)
    html = html.replace("%%WASM_CMD%%", f"node {WASM_SCRIPT} <docs-dir>")
    html = html.replace("%%JS_CMD%%", f"node {JS_SCRIPT} <docs-dir>")
    (ROOT / "demo" / "benchmarks.html").write_text(html, encoding="utf-8")
    print("wrote demo/benchmarks.html")
    print("== 7. sync to docs/ (build.sh copies demo/benchmarks.html) ==")
    run(["sh", "demo/build.sh"])
    print("headline: 100 KB render native",
          fmt_ms(r100["median_ms"]), "ms;",
          "1 MB render native", fmt_ms(r1m["median_ms"]), "ms;",
          "100 KB render wasm", fmt_ms(w100["median_ms"]), "ms;",
          "100 KB render js", fmt_ms(j100["median_ms"]), "ms")


TEMPLATE = r"""<!DOCTYPE html>
<html lang="zh-CN" data-theme="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>moonmark · 性能基准</title>
<meta name="description" content="moonmark 在本机实测的性能数字：CommonMark 解析与渲染、GFM 渲染、HTML → Markdown，native release、WebAssembly（wasm-gc）与 JavaScript 回退构建。">
<style>
  :root {
    --radius: 16px;
    --radius-sm: 10px;
    --shadow: 0 1px 2px rgba(16, 24, 40, .06), 0 8px 24px rgba(16, 24, 40, .06);
  }
  html[data-theme="light"] {
    color-scheme: light;
    --bg: #f4f5f7;
    --surface: #ffffff;
    --surface-muted: #f6f7f9;
    --text: #171a1f;
    --muted: #667085;
    --border: #e4e7ec;
    --accent: #4f46e5;
    --accent-soft: #eef2ff;
    --accent-text: #ffffff;
    --code-bg: #f1f2f4;
    --quote-border: #c7d2fe;
    --good: #067647;
    --good-soft: #ecfdf3;
  }
  html[data-theme="dark"] {
    color-scheme: dark;
    --bg: #0e1116;
    --surface: #171b22;
    --surface-muted: #1e232d;
    --text: #e7e9ee;
    --muted: #98a2b3;
    --border: #262c38;
    --accent: #818cf8;
    --accent-soft: #232946;
    --accent-text: #101828;
    --code-bg: #222834;
    --quote-border: #4f46e5;
    --good: #32d583;
    --good-soft: #06281a;
  }
  * { box-sizing: border-box; }
  html, body { margin: 0; padding: 0; }
  body {
    font-family: system-ui, -apple-system, "Segoe UI", "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", "Noto Sans SC", sans-serif;
    background: var(--bg);
    color: var(--text);
    line-height: 1.6;
    min-height: 100vh;
  }
  .wrap { max-width: 960px; margin: 0 auto; padding: 20px 20px 56px; }
  header.top { display: flex; flex-wrap: wrap; gap: 16px; align-items: flex-start; justify-content: space-between; margin-bottom: 20px; }
  .brand { display: flex; gap: 14px; align-items: center; min-width: 0; }
  .logo {
    flex: 0 0 auto; width: 48px; height: 48px; border-radius: 14px;
    display: grid; place-items: center; font-size: 24px;
    background: linear-gradient(135deg, #6366f1, #8b5cf6);
    box-shadow: var(--shadow);
  }
  h1 { font-size: 1.55rem; line-height: 1.2; margin: 0; letter-spacing: -0.01em; }
  h1 small { font-weight: 500; color: var(--muted); font-size: .95rem; margin-left: 6px; white-space: nowrap; }
  .sub { margin: 4px 0 0; color: var(--muted); font-size: .92rem; max-width: 640px; }
  .badges { display: flex; gap: 8px; flex-wrap: wrap; margin-top: 10px; }
  .badge {
    font-size: .78rem; font-weight: 600; padding: 3px 10px; border-radius: 999px;
    background: var(--good-soft); color: var(--good); border: 1px solid transparent;
  }
  .badge.neutral { background: var(--surface); color: var(--muted); border-color: var(--border); }
  .header-actions { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
  button { font: inherit; cursor: pointer; color: var(--text); }
  .btn {
    display: inline-flex; align-items: center; gap: 6px;
    padding: 8px 14px; border-radius: 999px; border: 1px solid var(--border);
    background: var(--surface); font-size: .88rem; font-weight: 600;
    box-shadow: var(--shadow); transition: transform .08s ease, background .15s ease;
  }
  .btn:hover { background: var(--surface-muted); }
  .btn:active { transform: scale(.97); }
  .showcase { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 16px; }
  .showcase .card {
    background: linear-gradient(135deg, var(--accent-soft), var(--surface));
    border: 1px solid var(--border); border-radius: var(--radius);
    padding: 14px 16px; box-shadow: var(--shadow); min-width: 0;
  }
  .showcase .num { font-size: 1.5rem; font-weight: 800; line-height: 1.15; letter-spacing: -.01em; font-variant-numeric: tabular-nums; overflow-wrap: break-word; }
  .showcase .label { font-size: .82rem; color: var(--muted); margin-top: 2px; }
  .tools {
    background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius);
    box-shadow: var(--shadow); padding: 12px 16px; margin-bottom: 16px;
  }
  .tools-head { font-size: .85rem; font-weight: 700; margin-bottom: 10px; }
  .tools-head span { color: var(--muted); font-weight: 500; font-size: .8rem; }
  .hint { font-size: .82rem; color: var(--muted); }
  .perf-table { border-collapse: collapse; width: 100%; margin: 12px 0 4px; font-size: .88rem; }
  .perf-table th, .perf-table td { border: 1px solid var(--border); padding: 7px 10px; text-align: left; font-variant-numeric: tabular-nums; }
  .perf-table th { background: var(--surface-muted); font-weight: 700; }
  .perf-table td b { color: var(--text); }
  section h2 { font-size: 1.15rem; margin: 1.4em 0 .4em; }
  section p, section li { font-size: .92rem; }
  section ul { padding-left: 1.4em; }
  pre {
    background: var(--code-bg); padding: 12px 14px; border-radius: var(--radius-sm);
    overflow-x: auto; font-size: .85rem; line-height: 1.55; margin: .8em 0;
    white-space: pre-wrap; overflow-wrap: break-word;
  }
  pre code { background: none; padding: 0; }
  code { background: var(--code-bg); padding: 2px 6px; border-radius: 6px; font-size: .86em; }
  a { color: var(--accent); }
  footer { margin-top: 24px; color: var(--muted); font-size: .85rem; }
  footer p { margin: .4em 0; }
  @media (max-width: 760px) {
    .wrap { padding: 14px 12px 40px; }
    h1 { font-size: 1.3rem; }
    h1 small { display: block; margin: 2px 0 0; white-space: normal; }
    .showcase { grid-template-columns: repeat(2, 1fr); }
    .logo { width: 40px; height: 40px; font-size: 20px; }
  }
</style>
<script>
  // Theme before first paint: stored choice, else system preference.
  (function () {
    try {
      var saved = localStorage.getItem("moonmark-theme");
      var theme = saved || (window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light");
      document.documentElement.setAttribute("data-theme", theme);
    } catch (e) { /* private mode: stay on the default */ }
  })();
</script>
</head>
<body>
<div class="wrap">
  <header class="top">
    <div class="brand">
      <div class="logo" aria-hidden="true">🌙</div>
      <div>
        <h1>moonmark <small>性能基准</small></h1>
        <p class="sub">本机实测的性能数字，不是宣称值：同一份文档、同一份代码，在 native release、WebAssembly（wasm-gc，浏览器主引擎）与 JavaScript 回退构建下各跑若干次取中位。数字随机器而变，复现方法见下。</p>
        <div class="badges">
          <span class="badge">测量日期 %%DATE%%</span>
          <span class="badge neutral">v%%VERSION%%</span>
          <span class="badge neutral">native release + wasm-gc + JS 回退</span>
        </div>
      </div>
    </div>
    <div class="header-actions">
      <button class="btn" id="theme-toggle" type="button" aria-label="切换深色 / 浅色主题">🌙 深色</button>
      <a class="btn" href="./index.html">← 回到演示页</a>
    </div>
  </header>

  <section class="showcase" aria-label="关键数字">
    %%SHOWCASE%%
  </section>

  <section class="tools" aria-label="native release 实测">
    <div class="tools-head">native release <span>moon run --release --target native cmd/bench · 单调时钟计时 · 每次操作的中位耗时</span></div>
    <table class="perf-table">
      <thead><tr><th>文档</th><th>大小</th><th>操作</th><th>中位耗时</th><th>最小 – 最大</th><th>样本数</th><th>吞吐</th></tr></thead>
      <tbody>
%%NATIVE_ROWS%%
      </tbody>
    </table>
    <p class="hint" style="margin:8px 0 0">吞吐 = 文档字节数 ÷ 中位耗时（MB 按 10⁶ 字节计）。GFM 打开全部扩展（表格、删除线、任务列表、自动链接、脚注、tagfilter），比纯 CommonMark 慢约 25%（2026-12-18 性能轮优化后；优化前慢约 5 倍，原因是自动链接检查对每个字符位置都复制剩余文本，见 CHANGELOG 第 151 轮）。</p>
  </section>

  <section class="tools" aria-label="WebAssembly 构建实测">
    <div class="tools-head">WebAssembly 构建（node） <span>demo/moonmark.wasm · wasm-gc release · 演示页主引擎 · 同一份文档</span></div>
    <table class="perf-table">
      <thead><tr><th>文档</th><th>大小</th><th>操作</th><th>中位耗时</th><th>最小 – 最大</th><th>样本数</th><th>吞吐</th></tr></thead>
      <tbody>
%%WASM_ROWS%%
      </tbody>
    </table>
    <p class="hint" style="margin:8px 0 0">演示页优先加载这份 <code>moonmark.wasm</code>（wasm-gc + JS String Builtins）；浏览器不支持时自动回退到下面的 JavaScript 构建，页脚会标明当前引擎。浏览器里跑同一份构建，耗时与 node 接近但受浏览器与机器影响。解析（仅解析）没有出现在浏览器引擎的表里：演示包没有导出只解析不渲染的入口。</p>
  </section>

  <section class="tools" aria-label="JavaScript 回退构建实测">
    <div class="tools-head">JavaScript 回退构建（node） <span>demo/moonmark.js · 不支持 wasm-gc 时的回退 · 同一份文档</span></div>
    <table class="perf-table">
      <thead><tr><th>文档</th><th>大小</th><th>操作</th><th>中位耗时</th><th>最小 – 最大</th><th>样本数</th><th>吞吐</th></tr></thead>
      <tbody>
%%JS_ROWS%%
      </tbody>
    </table>
    <p class="hint" style="margin:8px 0 0">回退构建是 <code>moon build --target js</code> 产出的 JavaScript，与 wasm 构建同一份 MoonBit 源码、输出逐字相同，只是更慢。</p>
  </section>

  <section aria-label="测量方法">
    <h2>怎么测的</h2>
    <ul>
      <li><b>文档</b>：由 <code>cmd/bench</code> 在进程内生成，18 段不同写法的真实内容（标题、段落、列表、代码块、表格、引用、任务列表、链接引用、中文段落）循环拼到目标字节数；不是随机字符，也不是同一句话的重复。四个档位约 1 KB / 10 KB / 100 KB / 1 MB，表里写的是精确字节数。HTML → Markdown 的输入是同一份文档经 moonmark 自己渲染出的 HTML。</li>
      <li><b>计时</b>：每个数字是 N 次样本的中位值（1 KB 与 10 KB 各 21 次、100 KB 11 次、1 MB 7 次），每次样本测一批重复操作再除以批次数（1 KB 每批 200 次、10 KB 每批 50 次、100 KB 每批 5 次、1 MB 每批 1 次），每项操作测前先跑一批不计时的热身。计时只包住待测操作，文档在计时开始前生成；结果交给 <code>Bench</code> 保活，不会被优化掉。</li>
      <li><b>命令</b>（仓库根目录下跑）：
        <pre><code>%%NATIVE_CMD%%
%%DOCS_CMD%%
%%WASM_CMD%%
%%JS_CMD%%</code></pre>
      </li>
      <li><b>复现</b>：<code>python3 scripts/benchmarks.py</code> 会重跑上面全部步骤并重新生成本页；原始数字（含最小 / 最大、批次数）在 <code>scripts/benchmarks_results.json</code>。</li>
      <li><b>优化前后对照</b>（2026-12-18 第 151 轮，同机同法，旧代码与新代码各跑两遍取中位）：100 KB 文档 GFM 渲染 14.0 ms → 3.18 ms（约快 4.4 倍），HTML → Markdown 7.15 ms → 3.83 ms（约快 1.9 倍），CommonMark 渲染 2.56 ms → 2.52 ms；1 MB 文档 GFM 渲染 148.8 ms → 33.7 ms，HTML → Markdown 77.6 ms → 42.3 ms。数字为多次运行的中位数，附最小 – 最大区间；不同机器上重测数字会变，量级一般不变。</li>
    </ul>
    <h2>测量环境</h2>
    <pre>%%ENV%%</pre>
    <h2>没有的对照</h2>
    <p>本页没有 cmark、pulldown-cmark 或任何其他实现的数字：它们没有在这台机器上跑过，不写没测过的数字。如需对照，在同一台机器、同一份文档上实测后再加。</p>
  </section>

  <footer>
    <p>moonmark v%%VERSION%% · 性能基准 · 测量日期 %%DATE%% · <a href="./index.html">演示页</a> · <a href="https://github.com/yuxuan-fan/moonmark">GitHub</a></p>
    <p>复现：<code>python3 scripts/benchmarks.py</code>（仓库根目录）</p>
  </footer>
</div>
<script>
  (function () {
    var btn = document.getElementById("theme-toggle");
    if (!btn) return;
    function label() {
      btn.textContent = (document.documentElement.getAttribute("data-theme") === "dark" ? "☀️ 浅色" : "🌙 深色");
    }
    label();
    btn.addEventListener("click", function () {
      var next = document.documentElement.getAttribute("data-theme") === "dark" ? "light" : "dark";
      document.documentElement.setAttribute("data-theme", next);
      try { localStorage.setItem("moonmark-theme", next); } catch (e) { /* ignore */ }
      label();
    });
  })();
</script>
</body>
</html>
"""

if __name__ == "__main__":
    main()
