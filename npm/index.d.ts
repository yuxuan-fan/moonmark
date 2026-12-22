// Type definitions for moonmark.
// Every function is a thin string-in/string-out wrapper over the
// MoonBit library compiled to JavaScript. Functions whose result
// is structured data return it as a JSON string; parse helpers
// return "error: ..." instead of throwing on invalid input.
// Each function is exported under three names: camelCase
// (renderGfm), snake_case (render_gfm) and the raw bundle name
// (moonmark_render_gfm). They are the same function.

/** Render Markdown to HTML (CommonMark 0.31.2). */
export declare function render(md: string): string;
export declare function moonmark_render(md: string): string;

/** Render Markdown to HTML with GitHub Flavored Markdown extensions (tables, strikethrough, task lists, autolinks, footnotes, tagfilter). */
export declare function renderGfm(md: string): string;
export declare function render_gfm(md: string): string;
export declare function moonmark_render_gfm(md: string): string;
/** Safe chat rendering: GFM on, raw HTML escaped, dangerous link schemes dropped. Use for untrusted input. */
export declare function renderChat(md: string): string;
export declare function render_chat(md: string): string;
export declare function moonmark_render_chat(md: string): string;

/** CommonMark render with syntax highlighting for fenced code blocks. */
export declare function renderHl(md: string): string;
export declare function render_hl(md: string): string;
export declare function moonmark_render_hl(md: string): string;

/** GFM render with syntax highlighting for fenced code blocks. */
export declare function renderGfmHl(md: string): string;
export declare function render_gfm_hl(md: string): string;
export declare function moonmark_render_gfm_hl(md: string): string;

/** GFM render plus definition lists, superscript, subscript and related extras. */
export declare function renderExtra(md: string): string;
export declare function render_extra(md: string): string;
export declare function moonmark_render_extra(md: string): string;

/** Render with math support enabled. */
export declare function renderMath(md: string): string;
export declare function render_math(md: string): string;
export declare function moonmark_render_math(md: string): string;

/** Render with the four option toggles composed independently. */
export declare function renderOptions(md: string, gfm: boolean, highlight: boolean, extra: boolean, math: boolean): string;
export declare function render_options(md: string, gfm: boolean, highlight: boolean, extra: boolean, math: boolean): string;
export declare function moonmark_render_options(md: string, gfm: boolean, highlight: boolean, extra: boolean, math: boolean): string;

/** Render statistics as a JSON string (CommonMark options). */
export declare function stats(md: string): string;
export declare function moonmark_stats(md: string): string;

/** Render statistics as a JSON string (GFM options). */
export declare function statsGfm(md: string): string;
export declare function stats_gfm(md: string): string;
export declare function moonmark_stats_gfm(md: string): string;

/** Render statistics as a JSON string (CommonMark + highlighting). */
export declare function statsHl(md: string): string;
export declare function stats_hl(md: string): string;
export declare function moonmark_stats_hl(md: string): string;

/** Render statistics as a JSON string (GFM + highlighting). */
export declare function statsGfmHl(md: string): string;
export declare function stats_gfm_hl(md: string): string;
export declare function moonmark_stats_gfm_hl(md: string): string;

/** Render statistics as a JSON string (extra options). */
export declare function statsExtra(md: string): string;
export declare function stats_extra(md: string): string;
export declare function moonmark_stats_extra(md: string): string;

/** Render statistics as a JSON string (math options). */
export declare function statsMath(md: string): string;
export declare function stats_math(md: string): string;
export declare function moonmark_stats_math(md: string): string;

/** Render statistics as a JSON string, with the four option toggles composed independently. */
export declare function statsOptions(md: string, gfm: boolean, highlight: boolean, extra: boolean, math: boolean): string;
export declare function stats_options(md: string, gfm: boolean, highlight: boolean, extra: boolean, math: boolean): string;
export declare function moonmark_stats_options(md: string, gfm: boolean, highlight: boolean, extra: boolean, math: boolean): string;

/** Lint report as plain text (7 rules), e.g. "moonmark lint: no issues found". */
export declare function lint(md: string): string;
export declare function moonmark_lint(md: string): string;

/** Table of contents rendered as Markdown. */
export declare function toc(md: string): string;
export declare function moonmark_toc(md: string): string;

/** Document analysis report as plain text (labels in Chinese). */
export declare function analyze(md: string): string;
export declare function moonmark_analyze(md: string): string;

/** Editor state (outline, links, diagnostics) as a JSON string. */
export declare function editor(md: string): string;
export declare function moonmark_editor(md: string): string;

/** Export the document as LaTeX. */
export declare function latex(md: string): string;
export declare function moonmark_latex(md: string): string;

/** Debug dump of the parsed AST. mode is "math", "extra", "gfm", or anything else for plain CommonMark. */
export declare function astDebug(md: string, mode: string): string;
export declare function ast_debug(md: string, mode: string): string;
export declare function moonmark_ast_debug(md: string, mode: string): string;

/** Incremental/streaming render check as a JSON string: { chunks, finish, whole, equal }. */
export declare function streamDemo(md: string): string;
export declare function stream_demo(md: string): string;
export declare function moonmark_stream_demo(md: string): string;

/** Document diff (report + HTML) as a JSON string. */
export declare function diff(a: string, b: string): string;
export declare function moonmark_diff(a: string, b: string): string;

/** Convert HTML back to Markdown. Round-trips preserve meaning, not byte-for-byte text. */
export declare function htmlToMarkdown(html: string): string;
export declare function html_to_markdown(html: string): string;
export declare function moonmark_html_to_markdown(html: string): string;

/** Parse TOML v1.0 and return it as a JSON string, or "error: ..." on failure. */
export declare function tomlParse(toml: string): string;
export declare function toml_parse(toml: string): string;
export declare function moonmark_toml_parse(toml: string): string;

/** Parse TOML v1.1 and return it as a JSON string, or "error: ..." on failure. */
export declare function tomlParse11(toml: string): string;
export declare function toml_parse_11(toml: string): string;
export declare function moonmark_toml_parse_11(toml: string): string;

/** Parse TOML v1.0 and serialize it back to TOML text, or "error: ..." on failure. */
export declare function tomlSerialize(toml: string): string;
export declare function toml_serialize(toml: string): string;
export declare function moonmark_toml_serialize(toml: string): string;

/** Parse TOML v1.1 and serialize it back to TOML text, or "error: ..." on failure. */
export declare function tomlSerialize11(toml: string): string;
export declare function toml_serialize_11(toml: string): string;
export declare function moonmark_toml_serialize_11(toml: string): string;

/** Parse JSON (strict RFC 8259) and return it serialized, or "error: ..." on failure. */
export declare function jsonParse(json: string): string;
export declare function json_parse(json: string): string;
export declare function moonmark_json_parse(json: string): string;

/** Parse YAML 1.2 and return it as a JSON string, or "error: ..." on failure. */
export declare function yamlParse(yaml: string): string;
export declare function yaml_parse(yaml: string): string;
export declare function moonmark_yaml_parse(yaml: string): string;

/** JSON parse benchmark details as a JSON string. */
export declare function jsonBench(json: string): string;
export declare function json_bench(json: string): string;
export declare function moonmark_json_bench(json: string): string;

/** Convert JSON to TOML text, or "error: ..." on failure. */
export declare function jsonToToml(json: string): string;
export declare function json_to_toml(json: string): string;
export declare function moonmark_json_to_toml(json: string): string;

/** Convert TOML v1.0 to a JSON string, or "error: ..." on failure. */
export declare function tomlToJson(toml: string): string;
export declare function toml_to_json(toml: string): string;
export declare function moonmark_toml_to_json(toml: string): string;

/** Convert TOML v1.1 to a JSON string, or "error: ..." on failure. */
export declare function tomlToJson11(toml: string): string;
export declare function toml_to_json_11(toml: string): string;
export declare function moonmark_toml_to_json_11(toml: string): string;

/** Convert a config document between YAML / TOML / JSON. from is "auto" or a format name, to is a format name. Returns a JSON envelope string: { ok, from, to, output } or { ok: false, from, error }. */
export declare function configConvert(input: string, from: string, to: string): string;
export declare function config_convert(input: string, from: string, to: string): string;
export declare function moonmark_config_convert(input: string, from: string, to: string): string;

/** Validate a config document's syntax and, when schema is non-empty, against that JSON Schema. from is "auto" or a format name. Returns a JSON envelope string: { ok, from, errors } or { ok: false, from, error }. */
export declare function configValidate(input: string, from: string, schema: string): string;
export declare function config_validate(input: string, from: string, schema: string): string;
export declare function moonmark_config_validate(input: string, from: string, schema: string): string;

/** Validate a JSON document against a JSON Schema (draft 2020-12). Returns "valid", or "invalid: N error(s)" followed by one line per error. */
export declare function schemaValidateJson(json: string, schema: string): string;
export declare function schema_validate_json(json: string, schema: string): string;
export declare function moonmark_schema_validate_json(json: string, schema: string): string;

/** Validate a TOML v1.0 document against a JSON Schema. Returns "valid" or "invalid: ..." with one line per error. */
export declare function schemaValidateToml(toml: string, schema: string): string;
export declare function schema_validate_toml(toml: string, schema: string): string;
export declare function moonmark_schema_validate_toml(toml: string, schema: string): string;

/** Validate a TOML v1.1 document against a JSON Schema. Returns "valid" or "invalid: ..." with one line per error. */
export declare function schemaValidateToml11(toml: string, schema: string): string;
export declare function schema_validate_toml_11(toml: string, schema: string): string;
export declare function moonmark_schema_validate_toml_11(toml: string, schema: string): string;

/** Generate a sample three-page documentation site as a JSON string: { files: [{ path, content }] }. */
export declare function docSite(): string;
export declare function doc_site(): string;
export declare function moonmark_doc_site(): string;

/** Generate a sample documentation site (workflow variant) as a JSON string. */
export declare function docSiteWorkflow(): string;
export declare function doc_site_workflow(): string;
export declare function moonmark_doc_site_workflow(): string;
