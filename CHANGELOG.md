# Changelog

All notable changes to moonmark. Versions follow semantic versioning;
the CommonMark spec target stays 0.31.2 unless stated otherwise.

## 0.4.0 — 2026-12-09

### Added

- **GFM conformance vs cmark-gfm** (`gfm_spec_data.mbt`,
  `gfm_spec_wbtest.mbt`): 59 GFM-specific examples taken from
  the public cmark-gfm test suite (`test/spec.txt`,
  `test/extensions.txt`, `test/regression.txt`); moonmark passes
  **51/59 (86%)**, with the 8 divergences documented in the
  test header and the README (2 task-list attribute-order cases,
  5 footnote-structure cases, 1 cross-node strikethrough case).
  The 86% floor is locked in as a regression test.
- **Streaming / incremental rendering** (`stream.mbt`): a
  `Stream` (`stream_new` / `stream_new_gfm`, `stream_feed`,
  `stream_finish`, `stream_pending`) that emits HTML for
  completed blocks as chunks arrive; `concat(feed outputs) +
  finish() == render(whole)` when chunks split at blank lines,
  proven by 7 tests (loose lists, forward link refs, fences
  split across chunks, GFM). A prefix flushes only when it is
  provably stable (see the module docs for the rules and the
  known limits).
- **Dead-link detection for the linter** (`linkcheck.mbt`):
  `collect_http_links` (inline / reference-def / angle /
  bare-GFM autolinks, skips code, deduplicated),
  `link_status_label`, `check_links_with_statuses`
  (`dead-link` for 4xx/5xx, `link-redirect` for 3xx;
  unchecked links stay silent), `link_check_report`,
  `http_links_report`. The live check is
  `sh scripts/moonmark --check-links notes.md` (curl HEAD,
  8 s timeout, GET retry on 405/501; exit 1 only on dead
  links). CLI: `--links` lists `line<TAB>url`. Tests use fake
  statuses only — no network in `moon test`.
- **Syntax highlighting for fenced code blocks**
  (`highlight.mbt`, opt-in): hand-written tokenizer for
  MoonBit, JavaScript and Python (keywords, strings, comments,
  numbers → `tok-k`/`tok-s`/`tok-c`/`tok-n` spans; unknown
  languages fall back to plain escaped code). `Options.highlight`
  (off by default, CommonMark output untouched),
  `with_highlight(opts)`, CLI `--highlight`,
  `sh scripts/moonmark --highlight notes.md`; `render_page` /
  `render_site` include the matching CSS (light + dark) only
  when highlighting is on.
- **Demo tools panel**: lint, TOC and streaming playback, all
  computed in MoonBit (WASM), plus a code-highlight switch and
  three new one-click samples (Lint 检查 / 目录生成 / 流式渲染).
  New WASM exports: `moonmark_lint`, `moonmark_toc`,
  `moonmark_stream_demo`, `moonmark_render_hl` /
  `moonmark_render_gfm_hl`, `moonmark_stats_hl` /
  `moonmark_stats_gfm_hl`.

### Fixed

- Astral-character crash in footnote extraction (`String.length()`
  counts UTF-16 units; an emoji past the end of a `Char` array
  panicked).
- Tables now follow cmark-gfm: delimiter cells need only 1
  hyphen, rows without pipes are single-cell rows, a table can
  interrupt a paragraph, and a table with no body rows omits
  `<tbody>`.
- Task-list checkbox markup now matches the cmark-gfm binary
  (`<input type="checkbox" disabled="" />`, checked adds
  `checked=""`).
- Strikethrough rewritten to cmark-gfm rules: a tilde run is a
  delimiter only when exactly 1 or 2 tildes; opener and closer
  must have equal length.
- Autolinks rewritten to cmark-gfm `autolink.c` (domain rules,
  trailing-punctuation trim, paren balancing, entity tail,
  `mailto:`/`xmpp:` handling, no re-linking inside links).
- GFM tagfilter: disallowed tags (`script`, `style`, `title`,
  `iframe`, …) are escaped in HTML blocks and inline HTML when
  the GFM option is on.

### Changed

- `moon test`: 84 tests (was 60). CommonMark conformance still
  655/655; GFM comparison 51/59 (see above).
- Demo showcase numbers updated (84 tests, 5 GFM + 6 tools);
  `scripts/moonmark` falls back to `~/.moon/bin/moon` when
  `moon` is not on PATH.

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
