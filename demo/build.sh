#!/bin/sh
# Build the MoonBit demo module (JS backend) and copy it next to the
# demo page, so the page works from any static file server, offline.
# Usage: sh demo/build.sh   (run from the project root)
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.moon/bin:$PATH"
moon build --target js demo
cp _build/js/debug/build/demo/demo.js demo/moonmark.js
# 同步一份到 docs/，供 GitHub Pages（源：main 分支 /docs 目录）发布；
# Pages 上的演示页与本地 demo/ 保持一致。
mkdir -p docs
cp demo/index.html demo/app.js demo/moonmark.js docs/
# 性能基准页由 scripts/benchmarks.py 生成；文件不存在时跳过
# （首次生成前 build.sh 仍可正常跑）。
if [ -f demo/benchmarks.html ]; then cp demo/benchmarks.html docs/; fi
# 文档站（指南 + API 概览）由 moonmark 自己生成，源在 docs-src/，
# 步骤见 scripts/build_docs_pages.sh；只同步 guide.html 与
# api.html，不覆盖演示页 index.html 与 benchmarks.html。
sh scripts/build_docs_pages.sh
touch docs/.nojekyll
echo "demo built: demo/moonmark.js"
echo "serve it with: cd demo && python3 -m http.server 8000"
