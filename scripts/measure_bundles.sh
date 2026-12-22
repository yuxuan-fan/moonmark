#!/bin/sh
# Measure JS bundle sizes for importing individual subpackages
# vs the whole-library facade. Creates throwaway probe
# packages under _bundle_probe/, builds each with
# `moon build --target js --release`, prints raw and gzip
# sizes, and removes the probes again.
#
# Each probe calls a representative entry point and prints
# the result, so the linker cannot drop the code as unused.
# Note the MoonBit JS linker already dead-code-eliminates
# unused functions, so a facade probe that only calls
# `render` is expected to be about the same size as the
# core-only probe; the "facade-all" probe calls one entry
# point from every area to show the cost of using (and
# therefore keeping) the whole library.
#
# Usage: sh scripts/measure_bundles.sh   (from repo root)
set -e
cd "$(dirname "$0")/.."
export PATH="$HOME/.moon/bin:$PATH"
rm -rf _bundle_probe
mkdir -p _bundle_probe/probe-core _bundle_probe/probe-config _bundle_probe/probe-regex \
  _bundle_probe/probe-site _bundle_probe/probe-facade-render _bundle_probe/probe-facade-all
trap 'rm -rf _bundle_probe' EXIT

probe_pkg() {
  # $1 = dir, $2 = import path, $3 = alias
  cat > "_bundle_probe/$1/moon.pkg" <<PKG
import {
  "$2" @$3,
}

pkgtype(kind: "executable")
PKG
}
probe_pkg probe-core yuxuan-fan/moonmark/src/core core
probe_pkg probe-config yuxuan-fan/moonmark/src/config config
probe_pkg probe-regex yuxuan-fan/moonmark/src/regex regex
probe_pkg probe-site yuxuan-fan/moonmark/src/site site
probe_pkg probe-facade-render yuxuan-fan/moonmark/src moonmark
probe_pkg probe-facade-all yuxuan-fan/moonmark/src moonmark

cat > _bundle_probe/probe-core/main.mbt <<'MBT'
fn main {
  println(@core.render_gfm("# Hi\n\n| a |\n| - |\n| 1 |\n"))
  println(@core.analyze_document("# Hi\n\nwords here\n").words)
  println(@core.lint("# Hi\n").length())
}
MBT
cat > _bundle_probe/probe-config/main.mbt <<'MBT'
fn main {
  match @config.toml_parse("a = 1\n") {
    Ok(t) => println(@config.toml_table_to_json(t))
    Err(e) => println(e)
  }
  match @config.yaml_parse("a: 1\n") {
    Ok(v) => println(@config.json_serialize(v))
    Err(e) => println(e)
  }
  match @config.json_schema_validate_text("3", "{\"type\":\"integer\"}") {
    Ok(errors) => println(errors.length())
    Err(e) => println(e)
  }
}
MBT
cat > _bundle_probe/probe-regex/main.mbt <<'MBT'
fn main {
  match @regex.regex_search("^\\p{Letter}+$", "héllo") {
    Ok(m) => println(m)
    Err(e) => println(e)
  }
}
MBT
cat > _bundle_probe/probe-site/main.mbt <<'MBT'
fn main {
  let pages : Array[@site.DocPage] = [
    { slug: "index", section: "Guide", order: 1, markdown: "# Home\n" },
  ]
  let files = @site.generate_doc_site(
    pages,
    @site.doc_site_config("Demo", "https://example.com"),
  )
  println(files.length())
}
MBT
cat > _bundle_probe/probe-facade-render/main.mbt <<'MBT'
fn main {
  println(@moonmark.render("# Hi\n"))
}
MBT
cat > _bundle_probe/probe-facade-all/main.mbt <<'MBT'
fn main {
  println(@moonmark.render_gfm("# Hi\n"))
  match @moonmark.toml_parse("a = 1\n") {
    Ok(t) => println(@moonmark.toml_table_to_json(t))
    Err(e) => println(e)
  }
  match @moonmark.regex_search("^a+$", "aaa") {
    Ok(m) => println(m)
    Err(e) => println(e)
  }
  let pages : Array[@moonmark.DocPage] = [
    { slug: "index", section: "Guide", order: 1, markdown: "# Home\n" },
  ]
  println(
    @moonmark.generate_doc_site(
      pages,
      @moonmark.doc_site_config("Demo", "https://example.com"),
    ).length(),
  )
}
MBT

printf '%-16s %10s %10s\n' probe raw gzip
for p in core config regex site facade-render facade-all; do
  moon build --target js --release "_bundle_probe/probe-$p" >/dev/null
  f="_build/js/release/build/_bundle_probe/probe-$p/probe-$p.js"
  raw=$(wc -c < "$f")
  gz=$(gzip -nc "$f" | wc -c)
  printf '%-16s %10s %10s\n' "$p" "$raw" "$gz"
done
