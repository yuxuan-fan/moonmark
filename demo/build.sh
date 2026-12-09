#!/bin/sh
# Build the MoonBit demo module (JS backend) and copy it next to the
# demo page, so the page works from any static file server, offline.
# Usage: sh demo/build.sh   (run from the project root)
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.moon/bin:$PATH"
moon build --target js demo
cp _build/js/debug/build/demo/demo.js demo/moonmark.js
echo "demo built: demo/moonmark.js"
echo "serve it with: cd demo && python3 -m http.server 8000"
