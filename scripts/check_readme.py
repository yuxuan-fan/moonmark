#!/usr/bin/env python3
"""Verify the release docs agree with each other and with the code.

Checks (all must pass, exit code 0):
  1. README.md and README.mbt.md (the mooncakes readme named by
     moon.mod) are byte-identical.
  2. The version in moon.mod, src/core/moonmark.mbt version(), README.md,
     README.mbt.md, CHANGELOG.md (latest entry),
     PUBLISH_CHECKLIST.md, demo/home.md (badge),
     demo/benchmarks.html and docs-src/api.md all agree.
  3. The key conformance numbers appear in both READMEs and agree
     with each other: CommonMark 655/655, GFM 59/59, TOML v1.0
     208/208 valid + 489/489 invalid, TOML v1.1 218/218 valid +
     487/487 invalid, TOML serialise round-trip 208/208 + 218/218,
     JSONTestSuite sampled must-parse 95/95 + must-fail 171/171.
  4. The test total quoted in the READMEs (the `moon test` table
     row, the canonical current total — not the first historical
     "测试总数" mention in the version-history paragraph) and in
     PUBLISH_CHECKLIST.md agrees across the files.
  5. The demo page and API doc quote the same test total and
     yaml-test-suite count, and no public page carries stale
     scope wording ("抽样", "子集", or the pre-wasm claim that
     the browser build is "不是 WASM" / JS-only). The browser
     engine is wasm-gc first with a JS fallback, and the README
     must say so.
  6. With --verify-tests, run `moon test` and check the reported
     total equals the quoted test total (this is slow, ~10 s).

Usage: python3 scripts/check_readme.py [--verify-tests]
Run from the repository root.
"""

import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# (label, regex) for numbers that must appear in both READMEs.
KEY_NUMBERS = [
    ("CommonMark 655/655", r"655\s*/\s*655"),
    ("GFM 59/59", r"59\s*/\s*59"),
    ("TOML v1.0 valid 208/208", r"208\s*/\s*208"),
    ("TOML v1.0 invalid 489/489", r"489\s*/\s*489"),
    ("TOML v1.1 valid 218/218", r"218\s*/\s*218"),
    ("TOML v1.1 invalid 487/487", r"487\s*/\s*487"),
    ("JSONTestSuite must-parse 95/95", r"95\s*/\s*95"),
    ("JSONTestSuite must-fail 171/171", r"171\s*/\s*171"),
    ("yaml-test-suite 343 embedded", r"343"),
]

failures = []


def check(cond, msg):
    print(("ok   " if cond else "FAIL ") + msg)
    if not cond:
        failures.append(msg)


def read(name):
    return (ROOT / name).read_text(encoding="utf-8")


def main():
    verify_tests = "--verify-tests" in sys.argv

    readme = read("README.md")
    readme_mbt = read("README.mbt.md")
    check(readme == readme_mbt, "README.md == README.mbt.md (byte-identical)")

    moon_mod = read("moon.mod")
    m = re.search(r'version\s*=\s*"([0-9]+\.[0-9]+\.[0-9]+)"', moon_mod)
    version = m.group(1) if m else None
    check(version is not None, "moon.mod has a version")
    if version is None:
        print("FAILED")
        return 1

    code = read("src/core/moonmark.mbt")
    m = re.search(r'fn version\(\) -> String \{\s*"([0-9]+\.[0-9]+\.[0-9]+)"', code)
    check(m is not None and m.group(1) == version,
          f"src/core/moonmark.mbt version() == {version}")

    for name, text in [("README.md", readme), ("README.mbt.md", readme_mbt)]:
        check(f"v{version}" in text, f"{name} mentions v{version}")

    changelog = read("CHANGELOG.md")
    m = re.search(r"^## ([0-9]+\.[0-9]+\.[0-9]+)\b", changelog, re.M)
    check(m is not None and m.group(1) == version,
          f"CHANGELOG.md latest entry == {version}")

    checklist = read("PUBLISH_CHECKLIST.md")
    check(f"`{version}`" in checklist,
          f"PUBLISH_CHECKLIST.md mentions version {version}")

    # Every other place the version is quoted must agree too;
    # a stale badge is exactly what a reviewer screenshots.
    home = read("demo/home.md")
    check(f'id="version-badge">{version}<' in home,
          f"demo/home.md badge == {version}")
    bench = read("demo/benchmarks.html")
    check(bench.count(f"v{version}") >= 2,
          f"demo/benchmarks.html quotes v{version} (badge + footer)")
    api_doc = read("docs-src/api.md")
    check(f'"{version}"' in api_doc,
          f"docs-src/api.md version() example == {version}")

    for label, pat in KEY_NUMBERS:
        in_readme = re.search(pat, readme) is not None
        in_mbt = re.search(pat, readme_mbt) is not None
        check(in_readme and in_mbt, f"key number present in both READMEs: {label}")

    # Canonical current total: the `moon test` table row. Do NOT
    # match the first "测试总数" occurrence — that is a historical
    # mention in the version-history paragraph (stuck at 815).
    m = re.search(r"\| `moon test` \| \*\*(\d+) 个测试全部通过", readme)
    m2 = re.search(r"\| `moon test` \| \*\*(\d+) 个测试全部通过", readme_mbt)
    total = m.group(1) if m else None
    check(total is not None and total == (m2.group(1) if m2 else None),
          f"test total quoted in both READMEs: {total}")
    m3 = re.search(r"当前\s*(\d+)\s*个测试", checklist)
    check(m3 is not None and m3.group(1) == total,
          f"PUBLISH_CHECKLIST.md test total == {total}")

    # Demo page + API doc must quote the same totals; stale
    # numbers there are exactly what a reviewer screenshots.
    demo = read("demo/index.html")
    check(f'<strong>{total}</strong>' in demo,
          f"demo/index.html test total == {total}")
    api = read("docs-src/api.md")
    check("343" in api, "docs-src/api.md quotes yaml-test-suite 343")
    for name, text in [("README.md", readme), ("demo/index.html", demo),
                       ("docs-src/api.md", api),
                       ("docs-src/guide.md", read("docs-src/guide.md")),
                       ("demo/benchmarks.html", read("demo/benchmarks.html")),
                       ("demo/tools.html", read("demo/tools.html")),
                       ("demo/config.html", read("demo/config.html")),
                       ("demo/home.md", read("demo/home.md"))]:
        for bad in ["抽样", "子集", "不是 WASM", "JS 构建，不是",
                    "纯 JS", "纯 JavaScript"]:
            check(bad not in text, f"{name} has no stale wording: {bad}")
    # Browser engine: wasm-gc primary + JS fallback, in both the
    # demo/ tree and the docs/ GitHub Pages copy, byte-identical.
    check("WebAssembly" in readme and "回退" in readme,
          "README.md states wasm engine with JS fallback")
    for name in ["moonmark.wasm", "moonmark.wasm.license",
                 "engine.js", "moonmark.js"]:
        demo_bytes = (ROOT / "demo" / name).read_bytes() \
            if (ROOT / "demo" / name).exists() else None
        docs_bytes = (ROOT / "docs" / name).read_bytes() \
            if (ROOT / "docs" / name).exists() else None
        check(demo_bytes is not None and demo_bytes == docs_bytes,
              f"demo/{name} == docs/{name} (browser engine files)")

    if verify_tests and total is not None:
        moon = shutil.which("moon") or os.path.expanduser("~/.moon/bin/moon")
        proc = subprocess.run(
            [moon, "test"], cwd=ROOT, capture_output=True, text=True,
            timeout=600,
        )
        m4 = re.search(r"Total tests:\s*(\d+)", proc.stdout)
        actual = m4.group(1) if m4 else None
        check(actual == total,
              f"moon test total ({actual}) == quoted total ({total})")
        if proc.returncode != 0:
            check(False, "moon test exit code 0")

    if failures:
        print(f"\nFAILED: {len(failures)} check(s)")
        return 1
    print("\nAll README checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
