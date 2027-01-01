# moonmark 🌙

[中文](README.md) · **English**

**Documents + config + tools, in one MoonBit library.**

Not just a Markdown parser: the same library handles documents,
config files, and developer tools. Version v0.37.0.

| Documents | Config | Tools |
| --- | --- | --- |
| CommonMark **655/655**, GFM, safe rendering | YAML / TOML / JSON parse & convert, key locations, JSON Schema | CLI, GitHub Action, MCP, doc sites, online editor, config converter |

- Online editor: https://yuxuan-fan.github.io/moonmark/
- Comparison (measured): https://yuxuan-fan.github.io/moonmark/compare.html
- Guide / API: https://yuxuan-fan.github.io/moonmark/guide.html

[![moonmark online editor: type Markdown on the left, live preview on the right](assets/editor-demo.gif)](https://yuxuan-fan.github.io/moonmark/)

## GitHub Action: check Markdown in CI

Listed on the [GitHub Marketplace](https://github.com/marketplace/actions/moonmark-markdown-check).
Lint, broken relative links, and heading jumps — copy the full workflow:

```yaml
name: markdown check
on: [push, pull_request]
jobs:
  markdown:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: yuxuan-fan/moonmark@v0.37.0
        with:
          paths: docs README.md   # space-separated files/dirs, default "."
          fail-on: any            # any | lint | links | headings | never
```

Failure output (job exits 1, problems annotated on the file):

```text
::warning file=docs/bad.md::line 3 [heading-jump] Heading jumps from H1 to H3 (skips H2)
::error file=docs/bad.md::broken link nope.md
moonmark: checked 1 file(s), lint=1 links=1 headings=1
```

## Install

```sh
moon add yuxuan-fan/moonmark     # MoonBit (subpackages: src/core, src/config, src/regex, src/site)
npm install moonmark             # JavaScript / TypeScript (currently 0.35.0; MoonBit/CLI/Action are 0.37.0)
moon install yuxuan-fan/moonmark/cmd/moonmark   # CLI
```

Prebuilt binaries for Linux / macOS / Windows are on
[GitHub Releases](https://github.com/yuxuan-fan/moonmark/releases).

## Conformance (measured, reproducible with `moon test`)

| Suite | Result |
| --- | --- |
| CommonMark 0.31.2 | **655 / 655** |
| GFM | **59 / 59** (upstream-style normalization) |
| TOML 1.0 / 1.1 | valid 208/208, 218/218; invalid 489/489, 487/487 |
| JSONTestSuite | must-parse 95/95, must-reject 171/171 |
| yaml-test-suite | 348 embedded cases, all passing |
| Tests | **4747 passing** |

Note: the 348-case / 4747-test figures and the notes-graph,
incremental-rendering and flow-collection YAML key-location
features are unreleased main-branch work, not in the published
v0.37.0 (343 cases / 4730 tests).

## Features

- CommonMark + GFM (tables, strikethrough, task lists, autolinks,
  footnotes), definition lists, super/subscript, math
- Safe rendering for untrusted input (`renderChat`), HTML → Markdown,
  AST API, linter, TOC, streaming, highlighting, diff, LaTeX/text export
- TOML / JSON / YAML parsing and conversion, JSON Schema validation,
  ECMA-262 regex engine (all eight flags)
- Doc-site generator, online editor, VS Code extension, WIT component
- GitHub Action (`action.yml`: lint + broken links + heading checks)
  and MCP server (`mcp/`: render_chat, lint, toc, html_to_markdown,
  config_convert)

Want your own doc site? Copy the template repo: [moonmark-docs-template](https://github.com/yuxuan-fan/moonmark-docs-template) (Use this template, edit `docs/`, push to deploy on GitHub Pages).

Feedback welcome: [report a problem](https://github.com/yuxuan-fan/moonmark/issues/new?template=bug_report.yml)
(a minimal input plus expected output helps most) or
[suggest a feature](https://github.com/yuxuan-fan/moonmark/issues/new?template=feature_request.yml).

MIT licensed. Third-party material is credited in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
