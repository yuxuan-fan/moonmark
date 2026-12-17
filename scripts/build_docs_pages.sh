#!/bin/sh
# build_docs_pages — build the moonmark docs pages with moonmark
# itself, and sync them into docs/ for GitHub Pages.
#
# Usage: sh scripts/build_docs_pages.sh   (run from anywhere;
# the script cds to the project root first)
#
# The Markdown sources live in docs-src/ (guide.md, api.md).
# They are built by the one-click workflow
# (scripts/moonmark-docs.sh: generate_doc_site_with_validation,
# so broken links, heading jumps and lint issues fail the
# build), and only guide.html + api.html are copied into docs/
# — the playground's docs/index.html and docs/benchmarks.html
# are never touched. demo/build.sh runs this script so one
# command rebuilds everything.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

sh scripts/moonmark-docs.sh docs-src "$TMP" "moonmark 文档" > "$TMP/log.txt"
cat "$TMP/log.txt"
mkdir -p docs
# The generator keeps Markdown-style `.md` links in the HTML
# it emits (the validator resolves them by slug), but on Pages
# there are no `.md` files next to the pages — rewrite the two
# in-site links to their `.html` targets before publishing.
for f in "$TMP/guide.html" "$TMP/api.html"; do
  sed 's/href="\(guide\|api\)\.md"/href="\1.html"/g' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done
cp "$TMP/guide.html" "$TMP/api.html" docs/
echo "docs pages built: docs/guide.html docs/api.html"
