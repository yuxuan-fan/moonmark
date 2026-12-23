#!/bin/sh
# Host-side test for the moonmark WebAssembly component.
#
# Usage: sh scripts/test_component.sh [path/to/moonmark.component.wasm]
# Default artifact: dist/moonmark.component.wasm (built first via
# scripts/build_component.sh if missing).
#
# Runs the component under wasmtime and asserts the exact output
# of every exported function (version, render, render-gfm, lint),
# including structured lint records and non-ASCII input. The
# component has no imports, so no host capabilities are granted.
#
# Prerequisite: wasmtime on PATH (prebuilt binaries:
# https://github.com/bytecodealliance/wasmtime/releases, or
# `cargo install wasmtime-cli`). Tested with wasmtime 52.0.0.
set -e
cd "$(dirname "$0")/.."

component="${1:-dist/moonmark.component.wasm}"
if [ ! -f "$component" ]; then
  echo "building $component first..."
  sh scripts/build_component.sh
fi
if ! command -v wasmtime >/dev/null 2>&1; then
  echo "error: wasmtime not found on PATH" >&2
  echo "install a prebuilt binary from" >&2
  echo "  https://github.com/bytecodealliance/wasmtime/releases" >&2
  echo "or: cargo install wasmtime-cli" >&2
  exit 2
fi

failures=0
check() {
  # $1 = label, $2 = wave-encoded call, $3 = expected stdout
  actual="$(wasmtime run --invoke "$2" "$component")"
  if [ "$actual" = "$3" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    echo "  call:     $2"
    echo "  expected: $3"
    echo "  actual:   $actual"
    failures=$((failures + 1))
  fi
}

iface="moonmark:markdown/renderer"
check "version" \
  "$iface.version@0.36.2()" \
  '"0.36.2"'
check "render (CommonMark)" \
  "$iface.render@0.36.2(\"# Hello *world*\")" \
  '"<h1>Hello <em>world</em></h1>\n"'
check "render-gfm (strikethrough + autolink)" \
  "$iface.render-gfm@0.36.2(\"~~gone~~ and www.example.com\")" \
  '"<p><del>gone</del> and <a href=\"http://www.example.com\">www.example.com</a></p>\n"'
check "render-gfm (table + task list + non-ASCII)" \
  "$iface.render-gfm@0.36.2(\"# 中文标题 🎉\n\n| a | b |\n|---|---|\n| 1 | 2 |\n\n- [x] done\")" \
  '"<h1>中文标题 🎉</h1>\n<table>\n<thead>\n<tr>\n<th>a</th>\n<th>b</th>\n</tr>\n</thead>\n<tbody>\n<tr>\n<td>1</td>\n<td>2</td>\n</tr>\n</tbody>\n</table>\n<ul>\n<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> done</li>\n</ul>\n"'
check "lint (structured issues)" \
  "$iface.lint@0.36.2(\"# Hi\n\n### Jump\n\n[empty]()\")" \
  '[{line: 3, rule: "heading-jump", message: "Heading jumps from H1 to H3 (skips H2)"}, {line: 5, rule: "empty-link", message: "Link \"empty\" has an empty destination"}]'
check "lint (clean document)" \
  "$iface.lint@0.36.2(\"# Clean\n\ntext\")" \
  '[]'

if [ "$failures" -ne 0 ]; then
  echo "$failures component host test(s) failed" >&2
  exit 1
fi
echo "all component host tests passed ($component)"
