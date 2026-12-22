# moonmark — contributor / agent notes

moonmark is a CommonMark Markdown parser + HTML renderer in
MoonBit, with GFM extensions, TOML/JSON/YAML parsers, a JSON
Schema validator and related tools. Main package: `src/`
(import `yuxuan-fan/moonmark/src`), a facade re-exporting
the subpackages `src/core`, `src/config`, `src/regex`,
`src/site` (shared helpers in `src/internal`); the CLI
logic and blackbox tests live in `src/` itself.

- Verify before committing: `moon check --deny-warn`,
  `moon test`, `python3 scripts/check_readme.py --verify-tests`.
- `README.md` and `README.mbt.md` must stay byte-identical;
  conformance numbers in the README are measured, never claimed.
- Embedded third-party test data and data tables are attributed
  in `THIRD_PARTY_NOTICES.md`; any new embedded material needs an
  entry there plus a header comment in the data file.
- The browser demo is built by `sh demo/build.sh`: wasm-gc
  release (`demo/moonmark.wasm`, primary) plus a JS build
  (`demo/moonmark.js`, fallback); `demo/engine.js` picks at load
  time. It also syncs `docs/` for GitHub Pages. Do not hand-edit
  the generated `moonmark.wasm` / `moonmark.js` in `demo/` or
  `docs/`.
- Delivery goals are full standard compatibility (CommonMark,
  GFM, TOML, JSON, YAML 1.2, JSON Schema draft 2020-12,
  ECMA-262 regex); state gaps as not-yet-implemented items on
  that path, with suite accounting kept in the test files.

The generic MoonBit project guide follows.

---

# Project Agents.md Guide

This is a [MoonBit](https://docs.moonbitlang.com) project.

You can browse and install extra skills here:
<https://github.com/moonbitlang/skills>

## Project Structure

- MoonBit packages are organized per directory; each directory contains a
  `moon.pkg` file listing its dependencies. Each package has its files and
  blackbox test files (ending in `_test.mbt`) and whitebox test files (ending in
  `_wbtest.mbt`).

- In the toplevel directory, there is a `moon.mod` file listing module
  metadata.

## Coding convention

- MoonBit code is organized in block style, each block is separated by `///|`,
  the order of each block is irrelevant. In some refactorings, you can process
  block by block independently.

- Try to keep deprecated blocks in file called `deprecated.mbt` in each
  directory.

## Tooling

- `moon fmt` is used to format your code properly.

- `moon ide` provides project navigation helpers like `peek-def`, `outline`, and
  `find-references`. See $moonbit-agent-guide for details.

- `moon info` is used to update the generated interface of the package, each
  package has a generated interface file `.mbti`, it is a brief formal
  description of the package. If nothing in `.mbti` changes, this means your
  change does not bring the visible changes to the external package users, it is
  typically a safe refactoring.

- In the last step, run `moon info && moon fmt` to update the interface and
  format the code. Check the diffs of `.mbti` file to see if the changes are
  expected.

- Run `moon test` to check tests pass. MoonBit supports snapshot testing; when
  changes affect outputs, run `moon test --update` to refresh snapshots.

- Prefer `assert_eq` or `assert_true(pattern is Pattern(...))` for results that
  are stable or very unlikely to change. For snapshot tests that record
  structured debugging output, derive `Debug` and use `debug_inspect`, rather
  than deriving `Show` for debugging. For solid, well-defined results (e.g.
  scientific computations), prefer assertion tests. You can use
  `moon coverage analyze > uncovered.log` to see which parts of your code are
  not covered by tests.
