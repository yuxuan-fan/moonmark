# moonmark 🌙

A **CommonMark Markdown parser and HTML renderer** written in
[MoonBit](https://www.moonbitlang.com/), compiled to JavaScript.
No dependencies; works in Node.js (≥ 18) and in the browser.

- Online editor: https://yuxuan-fan.github.io/moonmark/
- Source and full documentation: https://github.com/yuxuan-fan/moonmark
- MoonBit package: `moon add yuxuan-fan/moonmark`

## Install

```sh
npm install moonmark
```

## Usage

ES modules:

```js
import { render, renderGfm } from "moonmark";

render("# Hello *world*");
// "<h1>Hello <em>world</em></h1>\n"

renderGfm("| a | b |\n|---|---|\n| 1 | 2 |");
// "<table>\n<thead>…</table>\n"
```

CommonJS:

```js
const { render, render_gfm } = require("moonmark");
```

Every function is exported under three names — camelCase
(`renderGfm`), snake_case (`render_gfm`) and the raw bundle name
(`moonmark_render_gfm`). They are the same function. TypeScript
definitions are included.

All functions are string-in / string-out. Structured results
(statistics, editor state, diff, config conversion, …) come back
as JSON strings; parse helpers return `"error: …"` instead of
throwing on invalid input.

## What's inside

### Markdown

| Function | What it does |
| --- | --- |
| `render(md)` | CommonMark 0.31.2 → HTML |
| `renderGfm(md)` | + GFM: tables, strikethrough, task lists, autolinks, footnotes, tagfilter |
| `renderHl` / `renderGfmHl` | + syntax highlighting for fenced code |
| `renderExtra(md)` | + definition lists, superscript, subscript |
| `renderMath(md)` | + math |
| `renderOptions(md, gfm, highlight, extra, math)` | the four toggles, composed independently |
| `htmlToMarkdown(html)` | HTML → Markdown (preserves meaning, not byte-for-byte text) |
| `lint(md)` | lint report as plain text (7 rules) |
| `toc(md)` | table of contents as Markdown |
| `analyze(md)` | document analysis report as plain text |
| `editor(md)` | editor state (outline, links, diagnostics) as JSON |
| `latex(md)` | LaTeX export |
| `astDebug(md, mode)` | AST debug dump (`mode`: `"gfm"`, `"extra"`, `"math"`, else CommonMark) |
| `streamDemo(md)` | streaming/incremental render check as JSON |
| `diff(a, b)` | document diff (report + HTML) as JSON |
| `stats*` variants | render statistics as JSON, matching each render flavour |
| `docSite()` / `docSiteWorkflow()` | sample generated documentation site as JSON |

### Config formats

| Function | What it does |
| --- | --- |
| `tomlParse` / `tomlParse11` | TOML v1.0 / v1.1 → JSON string |
| `tomlSerialize` / `tomlSerialize11` | TOML → normalized TOML text |
| `jsonParse(json)` | strict RFC 8259 JSON parse → serialized JSON |
| `yamlParse(yaml)` | YAML 1.2 → JSON string |
| `jsonToToml`, `tomlToJson`, `tomlToJson11` | format conversion |
| `configConvert(input, from, to)` | YAML / TOML / JSON conversion (`from` may be `"auto"`), JSON envelope out |
| `configValidate(input, from, schema)` | syntax check, plus JSON Schema when `schema` is non-empty |
| `schemaValidateJson` / `…Toml` / `…Toml11` | JSON Schema (draft 2020-12) validation; returns `"valid"` or `"invalid: …"` |

## Conformance

Measured, with the test suites in the repository (`moon test`):

| Suite | Result |
| --- | --- |
| CommonMark 0.31.2 | **655 / 655 (100%)** |
| GFM (cmark-gfm GFM-specific examples) | **59 / 59 (100%)**, compared with upstream-style normalization (attribute order, self-closing slashes and boolean attributes — the differences upstream's own `test/normalize.py` ignores; tag names, attribute names/values, text and whitespace are still compared verbatim) |
| TOML v1.0 (toml-test 1.0.0) | valid **208 / 208**, invalid **489 / 489** |
| TOML v1.1 (toml-test 1.1.0) | valid **218 / 218**, invalid **487 / 487** |
| JSON (JSONTestSuite `test_parsing`) | must-parse **95 / 95**, must-reject **171 / 171** |
| YAML 1.2 (yaml-test-suite) | 343 verbatim embedded cases, all passing; coverage keeps expanding toward the full suite |
| `moon test` | **4714 tests, all passing** |

## Notes

- The package ships both an ES module (`moonmark.mjs`) and a
  CommonJS build (`moonmark.cjs`), each about 2.1 MB uncompressed
  (about 265 KB gzipped) because the full parser, config-format
  engines, JSON Schema validator and regex engine are compiled
  into one file. The Unicode/entity data tables are stored as
  packed strings and decoded once at load. There are no runtime
  dependencies.
- The bundles are generated from the MoonBit source; see
  `npm/build.mjs` in the repository.

## License

MIT (see `LICENSE`). The compiled bundle also contains parts of
the MoonBit core standard library (Apache License 2.0) and
WHATWG / Unicode data tables; their license texts and attribution
ship in `THIRD_PARTY_NOTICES.md`.
