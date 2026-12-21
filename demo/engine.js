// Engine loader for the moonmark browser pages.
//
// The same MoonBit module (demo/demo.mbt) is built two ways:
//   - moonmark.wasm — wasm-gc release build with JS String
//     Builtins, so MoonBit String values cross the boundary as
//     ordinary JavaScript strings;
//   - moonmark.js — the JavaScript-backend build, kept as the
//     fallback for browsers without wasm-gc / JS String Builtins
//     support (or where the .wasm file cannot be fetched).
//
// This module tries the WebAssembly build first, smoke-tests it,
// and falls back to the JS build on any failure. Pages import the
// moonmark_* functions from here and never care which engine
// answered; `moonmark_engine_kind` ("wasm" or "js") lets a page
// label itself truthfully. Bump CACHE_VERSION together with the
// ?v= query on the page <script> tags whenever the engine files
// change, so browsers do not serve a stale mix.

const CACHE_VERSION = "20261221";

const EXPORTS = [
  "moonmark_render",
  "moonmark_render_gfm",
  "moonmark_render_hl",
  "moonmark_render_gfm_hl",
  "moonmark_render_extra",
  "moonmark_render_math",
  "moonmark_stats",
  "moonmark_stats_gfm",
  "moonmark_stats_hl",
  "moonmark_stats_gfm_hl",
  "moonmark_stats_extra",
  "moonmark_stats_math",
  "moonmark_render_options",
  "moonmark_stats_options",
  "moonmark_lint",
  "moonmark_toc",
  "moonmark_analyze",
  "moonmark_editor",
  "moonmark_latex",
  "moonmark_ast_debug",
  "moonmark_doc_site",
  "moonmark_doc_site_workflow",
  "moonmark_stream_demo",
  "moonmark_diff",
  "moonmark_toml_parse",
  "moonmark_toml_parse_11",
  "moonmark_toml_serialize",
  "moonmark_toml_serialize_11",
  "moonmark_json_parse",
  "moonmark_json_bench",
  "moonmark_yaml_parse",
  "moonmark_json_to_toml",
  "moonmark_toml_to_json",
  "moonmark_toml_to_json_11",
  "moonmark_html_to_markdown",
  "moonmark_schema_validate_json",
  "moonmark_schema_validate_toml",
  "moonmark_schema_validate_toml_11",
  "moonmark_config_convert",
  "moonmark_config_validate",
];

// Host imports the wasm-gc build needs: the MoonBit core bench
// clock. instant_now returns a performance.now() timestamp and
// instant_elapsed_as_secs_f64 converts the difference to seconds,
// matching the JS backend's monotonic clock.
const WASM_IMPORTS = {
  __moonbit_time_unstable: {
    instant_now: () => performance.now(),
    instant_elapsed_as_secs_f64: (start) =>
      (performance.now() - start) / 1000,
  },
};

const WASM_OPTIONS = {
  builtins: ["js-string"],
  importedStringConstants: "_",
};

async function loadWasm() {
  const url = new URL(
    "./moonmark.wasm?v=" + CACHE_VERSION,
    import.meta.url,
  );
  let instance;
  try {
    // Streaming compilation needs the application/wasm MIME type;
    // static hosts that do not send it fall through to the
    // arrayBuffer path below.
    ({ instance } = await WebAssembly.instantiateStreaming(
      fetch(url),
      WASM_IMPORTS,
      WASM_OPTIONS,
    ));
  } catch (streamError) {
    const response = await fetch(url);
    if (!response.ok) {
      throw new Error("moonmark.wasm: HTTP " + response.status);
    }
    ({ instance } = await WebAssembly.instantiate(
      await response.arrayBuffer(),
      WASM_IMPORTS,
      WASM_OPTIONS,
    ));
  }
  const api = instance.exports;
  for (const name of EXPORTS) {
    if (typeof api[name] !== "function") {
      throw new Error("moonmark.wasm: missing export " + name);
    }
  }
  // Smoke test: a browser may instantiate the module yet fail on
  // string conversion; only trust the engine after a real render.
  const html = api.moonmark_render("# moonmark");
  if (typeof html !== "string" || !html.includes("<h1>moonmark</h1>")) {
    throw new Error("moonmark.wasm: smoke test failed");
  }
  return api;
}

let api;
let kind;
try {
  api = await loadWasm();
  kind = "wasm";
} catch (wasmError) {
  api = await import("./moonmark.js?v=" + CACHE_VERSION);
  kind = "js";
}

export const moonmark_engine_kind = kind;
export const moonmark_render = api.moonmark_render;
export const moonmark_render_gfm = api.moonmark_render_gfm;
export const moonmark_render_hl = api.moonmark_render_hl;
export const moonmark_render_gfm_hl = api.moonmark_render_gfm_hl;
export const moonmark_render_extra = api.moonmark_render_extra;
export const moonmark_render_math = api.moonmark_render_math;
export const moonmark_stats = api.moonmark_stats;
export const moonmark_stats_gfm = api.moonmark_stats_gfm;
export const moonmark_stats_hl = api.moonmark_stats_hl;
export const moonmark_stats_gfm_hl = api.moonmark_stats_gfm_hl;
export const moonmark_stats_extra = api.moonmark_stats_extra;
export const moonmark_stats_math = api.moonmark_stats_math;
export const moonmark_render_options = api.moonmark_render_options;
export const moonmark_stats_options = api.moonmark_stats_options;
export const moonmark_lint = api.moonmark_lint;
export const moonmark_toc = api.moonmark_toc;
export const moonmark_analyze = api.moonmark_analyze;
export const moonmark_editor = api.moonmark_editor;
export const moonmark_latex = api.moonmark_latex;
export const moonmark_ast_debug = api.moonmark_ast_debug;
export const moonmark_doc_site = api.moonmark_doc_site;
export const moonmark_doc_site_workflow = api.moonmark_doc_site_workflow;
export const moonmark_stream_demo = api.moonmark_stream_demo;
export const moonmark_diff = api.moonmark_diff;
export const moonmark_toml_parse = api.moonmark_toml_parse;
export const moonmark_toml_parse_11 = api.moonmark_toml_parse_11;
export const moonmark_toml_serialize = api.moonmark_toml_serialize;
export const moonmark_toml_serialize_11 = api.moonmark_toml_serialize_11;
export const moonmark_json_parse = api.moonmark_json_parse;
export const moonmark_json_bench = api.moonmark_json_bench;
export const moonmark_yaml_parse = api.moonmark_yaml_parse;
export const moonmark_json_to_toml = api.moonmark_json_to_toml;
export const moonmark_toml_to_json = api.moonmark_toml_to_json;
export const moonmark_toml_to_json_11 = api.moonmark_toml_to_json_11;
export const moonmark_html_to_markdown = api.moonmark_html_to_markdown;
export const moonmark_schema_validate_json =
  api.moonmark_schema_validate_json;
export const moonmark_schema_validate_toml =
  api.moonmark_schema_validate_toml;
export const moonmark_schema_validate_toml_11 =
  api.moonmark_schema_validate_toml_11;
export const moonmark_config_convert = api.moonmark_config_convert;
export const moonmark_config_validate = api.moonmark_config_validate;
