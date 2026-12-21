#!/bin/sh
# Build the native moonmark CLI binary (release) into dist/.
#
# Usage: sh scripts/build_native.sh
# Output: dist/moonmark (dist/moonmark.exe on Windows), plus
# LICENSE and THIRD_PARTY_NOTICES.md — the binary contains
# MoonBit core standard-library code (Apache-2.0) alongside
# moonmark's own code (MIT), so the notices ship with it.
# The binary is stripped when `strip` is available.
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.moon/bin:$PATH"
moon build --target native --release cmd/moonmark
mkdir -p dist
case "$(uname -s 2>/dev/null || echo unknown)" in
  MINGW*|MSYS*|CYGWIN*) out="dist/moonmark.exe" ;;
  *) out="dist/moonmark" ;;
esac
cp _build/native/release/build/cmd/moonmark/moonmark.exe "$out"
chmod +x "$out"
if command -v strip >/dev/null 2>&1; then
  strip "$out" 2>/dev/null || true
fi
cp LICENSE THIRD_PARTY_NOTICES.md dist/
echo "built: $out ($(wc -c < "$out" | tr -d ' ') bytes)"
"$out" version
