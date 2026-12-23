# moonmark as a WebAssembly component 🌙

moonmark packaged as a [WebAssembly component](https://component-model.bytecodealliance.org/):
the same CommonMark/GFM parser and linter as the library, CLI and
npm package, behind a typed [WIT](https://component-model.bytecodealliance.org/design/wit.html)
interface that any component-model host can call — no MoonBit,
JavaScript or WASI runtime required on the host side.

The component is a pure export with **no imports**: it needs no
filesystem, clock or network, so hosts can run it with zero
capabilities granted.

## Interface

Defined in [`wit/moonmark.wit`](../wit/moonmark.wit)
(package `moonmark:markdown@0.36.2`, world `moonmark`):

| Function | Signature | Notes |
| --- | --- | --- |
| `render` | `func(markdown: string) -> string` | CommonMark 0.31.2 → HTML |
| `render-gfm` | `func(markdown: string) -> string` | GFM extensions on (tables, strikethrough, task lists, autolinks, footnotes, tagfilter) |
| `lint` | `func(markdown: string) -> list<lint-issue>` | Structured issues (`line: u32`, `rule: string`, `message: string`), document order; empty list = clean |
| `version` | `func() -> string` | Library version, e.g. `"0.36.2"` |

Only the `src/core` subpackage is compiled in — the config,
regex and site subpackages are not part of the component.

## Build

Prerequisites: the MoonBit toolchain (`moon`) and
[`wasm-tools`](https://github.com/bytecodealliance/wasm-tools)
(prebuilt binaries on its releases page, or
`cargo install wasm-tools`).

```sh
sh scripts/build_component.sh
# -> dist/moonmark.component.wasm (174,250 bytes at 0.36.2,
#    gzip ≈ 67 KB), plus LICENSE / THIRD_PARTY_NOTICES.md and a
#    moonmark.component.wasm.license sidecar
sh scripts/test_component.sh   # host test under wasmtime
```

MoonBit has no component target of its own; this uses the
official path — `wit-bindgen`'s MoonBit backend for the
canonical-ABI bindings plus `wasm-tools component new` to wrap
the core module:

1. `wit/moonmark.wit` defines the interface.
2. `wit-bindgen moonbit` generates bindings into `component/gen/`
   (checked in, so a normal build does not need wit-bindgen).
   The hand-written part is
   `component/gen/interface/moonmark/markdown/renderer/stub.mbt`,
   a thin shell over `src/core`. After editing the WIT, run
   `sh scripts/build_component.sh --regen` (needs
   [`wit-bindgen`](https://github.com/bytecodealliance/wit-bindgen));
   regeneration is idempotent and preserves the stub.
3. `moon build --target wasm --release component/gen` compiles
   the linear-memory core module. (`wasm-gc`, which the browser
   demo uses, cannot be wrapped into a component: the canonical
   ABI needs linear memory and `cabi_realloc`.)
4. `wasm-tools component embed --encoding utf16` (MoonBit
   strings are UTF-16) and `wasm-tools component new` produce
   the component; the script then runs `wasm-tools validate`
   and `wasm-tools component targets` against the WIT world.

Tested with moon 0.1.20261207, wit-bindgen 0.64.1,
wasm-tools 1.264.0, wasmtime 52.0.0 and jco 1.44.0.

## Use from a host

### wasmtime (CLI)

```sh
wasmtime run --invoke 'moonmark:markdown/renderer.render@0.36.2("# Hello *world*")' \
  dist/moonmark.component.wasm
# "<h1>Hello <em>world</em></h1>\n"

wasmtime run --invoke 'moonmark:markdown/renderer.lint@0.36.2("# Hi\n\n### Jump")' \
  dist/moonmark.component.wasm
# [{line: 3, rule: "heading-jump", message: "Heading jumps from H1 to H3 (skips H2)"}]
```

`scripts/test_component.sh` runs the full assertion set this way.

### JavaScript / TypeScript (jco)

Transpile the component to JS + core wasm with
[jco](https://github.com/bytecodealliance/jco), then import it
like any ES module (types included):

```sh
npx @bytecodealliance/jco transpile dist/moonmark.component.wasm \
  --out-dir moonmark-component --name moonmark
```

```js
import { renderer } from "./moonmark-component/moonmark.js";

renderer.version();                    // "0.36.2"
renderer.render("# Hello *world*");    // "<h1>Hello <em>world</em></h1>\n"
renderer.renderGfm("~~gone~~");        // "<p><del>gone</del></p>\n"
renderer.lint("# Hi\n\n### Jump");     // [{ line: 3, rule: "heading-jump", message: "…" }]
```

### Other hosts

Any component-model host works the same way: load
`moonmark.component.wasm`, instantiate the `moonmark` world
(it imports nothing), and call the exported
`moonmark:markdown/renderer@0.36.2` interface. Generate host
bindings from `wit/moonmark.wit` with your host language's
usual tooling (e.g. `wasmtime`'s `bindgen!` in Rust).

## Licensing

The component binary contains moonmark (MIT), parts of the
MoonBit core standard library (Apache-2.0), the wit-bindgen
generated bindings (Apache-2.0 WITH LLVM-exception OR
Apache-2.0 OR MIT) and the WHATWG/Unicode data tables the
parser embeds. The build script ships `LICENSE`,
`THIRD_PARTY_NOTICES.md` and a `.license` sidecar next to the
`.wasm`; see section 9 of
[`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md).
