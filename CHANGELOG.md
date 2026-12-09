# Changelog

All notable changes to moonmark. Versions follow semantic versioning;
the CommonMark spec target stays 0.31.2 unless stated otherwise.

## 0.3.0 — 2026-12-09

### Added

- **Markdown linter** (`lint.mbt`): 7 rules — `empty-link`,
  `malformed-link`, `undefined-ref`, `undefined-footnote`,
  `heading-jump`, `unclosed-code-fence`, `table-columns` — with
  line numbers and a human-readable report (`lint`,
  `lint_with_options`, `lint_report`, `lint_report_with_options`).
  CLI: `moon run cmd/main -- --lint INPUT`, or
  `sh scripts/moonmark --lint notes.md`.
- **Table of contents and search index** (`toc.mbt`):
  `table_of_contents` / `search_index` (headings from the real
  AST, GitHub-style slugs with `-1`/`-2` dedup),
  `render_toc` (nested HTML list), `render_toc_markdown`, and
  `render_search_index_json` for client-side search.
  CLI: `--toc` and `--search-index`; `examples/docs` prints the
  TOC and search index of its index page.
- CLI flags `--toc` and `--search-index`.

### Fixed

- Footnote definitions can now hold nested blocks: a nested list,
  a fenced code block, or a second paragraph after a blank line
  stays inside the footnote (previously a blank line cut the
  definition short and a fenced code block leaked into the main
  document). Blank lines after a definition still separate the
  following top-level block. Footnote bodies render with the same
  GFM options (footnotes off, no recursion); the backref lands at
  the end of the last paragraph.
- Strikethrough delimiter runs now follow cmark-gfm flanking
  rules: `~~ ~~`, `~~~~` and `~~a~~b` stay literal text;
  `~~~x~~~` keeps its spare tilde (`~<del>x</del>~`).
- Email autolinks: a sentence-final dot stays outside the link
  (`foo@bar.baz.` links `foo@bar.baz`).

### Changed

- Demo page: a showcase band with the headline numbers
  (CommonMark 655/655, 60 tests, native-release ~8 ms for a
  118 KB document); the `h1` subtitle now wraps on narrow phones
  instead of overflowing.
- `moon test`: 60 tests (was 37). CommonMark conformance still
  655/655.
- Performance measured in release as well as debug (see README):
  native release renders the 118 KB benchmark document in
  ~8.0 ms (~15 MB/s); `moon test --release` (WASM) GFM ~18 ms
  vs ~28–45 ms in debug.

## 0.2.0 — 2026-12-09

### Added

- GFM extensions, each individually switchable, default off:
  tables, strikethrough, task lists, extended autolinks,
  footnotes (`render_gfm`, `gfm_options`, `Options`).
- Front matter (YAML-lite), full-page rendering (`render_page`),
  static sites (`render_site`), slides (`render_slides`),
  sanitized chat rendering (`render_chat`).
- Public AST API: `parse`, `parse_with_options`, `render_ast`,
  `parse_inline_text`, `render_inline_html`.
- CLI flags `--gfm` / `--stats` / `--bench` / `--page` /
  `--help` / `--version`; `scripts/moonmark` file wrapper and
  `scripts/moonmark-site.sh` static-site generator.
- 4 runnable examples: blog, docs, chat, slides.
- Redesigned demo page: light/dark themes, GFM toggle, 15
  samples, export/copy HTML, render-time display.
- Robustness, tools and benchmark tests.

### Fixed

- Text-node merging for GFM matching across inline-parser
  boundaries.

## 0.1.0 — 2026-12-07

### Added

- CommonMark 0.31.2 parser and HTML renderer in MoonBit:
  all block and inline structures, 655/655 official examples.
- Library API: `render`, `render_with_stats`,
  `render_with_options`, `bench_render_ms`.
- CLI entry point (`cmd/main`) and WASM demo page.
- MIT license.
