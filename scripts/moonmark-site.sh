#!/bin/sh
# moonmark-site — tiny static site generator on top of moonmark.
#
# Usage:
#   sh scripts/moonmark-site.sh INPUT_DIR OUTPUT_DIR [--gfm]
#
# Every *.md file in INPUT_DIR becomes OUTPUT_DIR/<slug>.html
# (a full HTML document, title taken from the first `# ` heading
# or the front-matter `title`), and an index.html is generated
# linking all pages. Run from anywhere; the script cds to the
# project root first.
#
# Example:
#   mkdir -p /tmp/site-src
#   printf '# Hello\n\nWorld.\n' > /tmp/site-src/hello.md
#   sh scripts/moonmark-site.sh /tmp/site-src /tmp/site-out --gfm
#   open /tmp/site-out/index.html

set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

if [ "$#" -lt 2 ]; then
  echo "usage: sh scripts/moonmark-site.sh INPUT_DIR OUTPUT_DIR [--gfm]" >&2
  exit 1
fi
INPUT_DIR=$1
OUTPUT_DIR=$2
GFM=${3:-}

if [ ! -d "$INPUT_DIR" ]; then
  echo "moonmark-site: no such directory: $INPUT_DIR" >&2
  exit 1
fi
mkdir -p "$OUTPUT_DIR"

# Collect pages first (slug + title) for the index.
index_items=""
for f in "$INPUT_DIR"/*.md; do
  [ -e "$f" ] || continue
  base=$(basename "$f" .md)
  title=$(sed -n 's/^# \(.*\)$/\1/p' "$f" | head -n 1)
  # Front-matter title wins over the first heading.
  fm_title=$(awk '/^---$/{c++; next} c==1 && /^title:/{sub(/^title:[[:space:]]*/, ""); gsub(/["'\'']/, ""); print; exit}' "$f")
  if [ -n "$fm_title" ]; then
    title=$fm_title
  fi
  if [ -z "$title" ]; then
    title=$base
  fi
  content=$(cat "$f")
  if [ "$GFM" = "--gfm" ]; then
    moon run cmd/main -- --page --gfm -- "$content" > "$OUTPUT_DIR/$base.html"
  else
    moon run cmd/main -- --page -- "$content" > "$OUTPUT_DIR/$base.html"
  fi
  echo "wrote $OUTPUT_DIR/$base.html ($title)"
  index_items="$index_items<li><a href=\"$base.html\">$title</a></li>
"
done

cat > "$OUTPUT_DIR/index.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Index</title>
<style>body{font-family:system-ui,sans-serif;max-width:760px;margin:0 auto;padding:24px;line-height:1.6}</style>
</head>
<body>
<h1>Index</h1>
<ul>
$index_items</ul>
</body>
</html>
EOF
echo "wrote $OUTPUT_DIR/index.html"
