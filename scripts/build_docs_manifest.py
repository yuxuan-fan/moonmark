#!/usr/bin/env python3
"""Build a moonmark site manifest from a directory of .md files.

Usage: python3 scripts/build_docs_manifest.py INPUT_DIR [TITLE]

An optional `site.toml` in INPUT_DIR configures the site:
`title`, `base_url`, `gfm`, `highlight`, `definition_lists`,
`subscript`, `superscript`, `footer` (booleans;
`footer` defaults to true, false removes the
"Powered by moonmark" link) and `nav` (array of
slugs, sidebar order). A TITLE argument overrides the
config title. Example site.toml:

    title = "我的文档"
    base_url = "https://example.com/docs"
    highlight = true
    nav = ["intro", "guide", "api"]

Reads every *.md file in INPUT_DIR (sorted by name), takes the
slug from the file name, and reads `title` / `section` / `order`
from the YAML-lite front matter when present (same front matter
`extract_front_matter` understands). Defaults: section "文档",
order = the file's position in sorted order (1-based). Prints
one JSON object: {"title": ..., "pages": [{"slug", "section",
"order", "markdown"}]}.

The `title` front-matter key is not needed in the manifest:
`doc_page_title` reads it from the Markdown itself.
"""

import json
import sys
import tomllib
from pathlib import Path


def read_front_matter(text):
    """Return (front-matter dict, body) for a leading --- block."""
    if not text.startswith("---\n"):
        return {}, text
    end = text.find("\n---", 4)
    if end < 0:
        return {}, text
    fm = {}
    for line in text[4:end].splitlines():
        if ":" in line:
            key, _, value = line.partition(":")
            fm[key.strip()] = value.strip().strip("\"'")
    return fm, text


def main():
    if len(sys.argv) < 2:
        print("usage: build_docs_manifest.py INPUT_DIR [TITLE]",
              file=sys.stderr)
        return 1
    input_dir = Path(sys.argv[1])
    title = sys.argv[2] if len(sys.argv) > 2 else ""
    if not input_dir.is_dir():
        print(f"build_docs_manifest: no such directory: {input_dir}",
              file=sys.stderr)
        return 1
    config = {}
    site_toml = input_dir / "site.toml"
    if site_toml.is_file():
        try:
            config = tomllib.loads(
                site_toml.read_text(encoding="utf-8"))
        except tomllib.TOMLDecodeError as e:
            print(f"build_docs_manifest: bad site.toml: {e}",
                  file=sys.stderr)
            return 1
    if not title:
        title = str(config.get("title", ""))
    pages = []
    files = sorted(input_dir.glob("*.md"))
    for pos, path in enumerate(files, start=1):
        text = path.read_text(encoding="utf-8")
        fm, _ = read_front_matter(text)
        order = pos
        if "order" in fm:
            try:
                order = int(fm["order"])
            except ValueError:
                print(f"build_docs_manifest: {path.name}: bad order "
                      f"'{fm['order']}', using {pos}", file=sys.stderr)
        pages.append({
            "slug": path.stem,
            "section": fm.get("section", "文档"),
            "order": order,
            "markdown": text,
        })
    manifest = {"title": title, "pages": pages}
    for key in ("base_url", "gfm", "highlight",
                "definition_lists", "subscript",
                "superscript", "footer", "nav"):
        if key in config:
            manifest[key] = config[key]
    print(json.dumps(manifest, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
