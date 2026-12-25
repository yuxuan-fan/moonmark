# moonmark for VS Code 🌙

Markdown preview and lint diagnostics powered by
[moonmark](https://github.com/yuxuan-fan/moonmark) — a CommonMark /
GitHub Flavored Markdown parser written in MoonBit (655/655 CommonMark
spec examples, 59/59 GFM examples). Everything runs locally inside
VS Code: no network access, no telemetry.

> **Not on the Marketplace yet.** Install from the `.vsix` file (see
> below), or build it yourself from this repository.

## Features

- **Preview** — `moonmark: Open Preview to the Side`
  (`Ctrl+Shift+Alt+V` / `Cmd+Shift+Alt+V`, or the editor title icon).
  GFM tables, strikethrough, task lists, autolinks and footnotes,
  syntax-highlighted code blocks, local images, and styling that
  follows your VS Code theme. Updates in place as you type (scroll
  position is kept); relative links open the target file in VS Code,
  web links open in your browser.
- **Lint diagnostics** — problems such as empty link/image
  destinations and heading-level jumps appear in the Problems panel
  and inline, as you type. This is the same linter as
  `moonmark lint` on the command line.
- **Insert Table of Contents** — `moonmark: Insert Table of Contents`
  inserts a linked outline of the document's headings at the cursor.
- **Word Count** — `moonmark: Word Count` reports words, characters,
  estimated reading time and heading count.
- **Lint Current File** — re-run the linter on demand and report the
  issue count.

## Settings

| Setting | Default | What it does |
| --- | --- | --- |
| `moonmark.preview.gfm` | `true` | GFM extensions in the preview |
| `moonmark.preview.highlight` | `true` | Syntax-highlight fenced code blocks |
| `moonmark.preview.extra` | `false` | Definition lists, superscript, subscript |
| `moonmark.preview.math` | `false` | Mark up `$...$` math (not typeset) |
| `moonmark.lint.enabled` | `true` | Lint diagnostics for Markdown files |

## Install from .vsix

```sh
code --install-extension moonmark-0.36.2.vsix
```

Or in VS Code: Extensions view → `...` menu → **Install from VSIX...**

## Build it yourself

The extension bundles the same JavaScript build as the
[npm package](https://www.npmjs.com/package/moonmark); the bundle and
license files are copied in at build time rather than committed:

```sh
cd vscode
node build.mjs          # copy engine bundle + LICENSE + notices
node test/smoke.mjs     # smoke test (stubbed vscode API)
node build.mjs --vsix   # pack moonmark-<version>.vsix
```

No dependencies and no `vsce` needed: the `.vsix` is a plain zip in
the standard layout. To debug, open this folder in VS Code and press
`F5` (Extension Development Host).

## License

MIT — see `LICENSE.txt`. The bundled engine includes parts of the
MoonBit core standard library (Apache-2.0) and Unicode / WHATWG data
tables; full attribution is in `THIRD_PARTY_NOTICES.md`.
