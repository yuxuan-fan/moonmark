///|
/// JSON bridge between the browser demo page and the moonmark core.
///
/// The demo page owns the DOM (textarea, preview pane, sample
/// picker). It owns NO rendering logic: every HTML string and every
/// statistic on the page is computed here, in MoonBit, through the
/// exported functions below. The page never re-implements Markdown
/// parsing in JavaScript, so what you see in the demo is exactly
/// what the tests in `moonmark_test.mbt` and the spec conformance
/// test in `spec_wbtest.mbt` cover.

///|
/// Render Markdown to HTML. This is the whole parser + renderer,
/// running in the browser as WebAssembly (wasm-gc) where
/// supported, compiled JavaScript otherwise.
#export_name("moonmark_render")
pub fn render_html(md : String) -> String {
  @lib.render(md)
}

///|
/// Render Markdown to HTML with all GFM extensions on.
#export_name("moonmark_render_gfm")
pub fn render_html_gfm(md : String) -> String {
  @lib.render_gfm(md)
}

///|
/// Render a chat message safely: GFM on, raw HTML escaped,
/// dangerous link schemes dropped. The untrusted-input entry
/// point (see `render_chat` in the core package).
#export_name("moonmark_render_chat")
pub fn render_html_chat(md : String) -> String {
  @lib.render_chat(md)
}

///|
/// Render Markdown and return document statistics as a JSON string.
/// Shape: { "html", "blocks", "headings", "links", "images",
///          "code_blocks", "list_items", "tables", "chars", "ms",
///          "spec_passed", "spec_total", "version", "spec_version" }
///
/// `ms` is the wall-clock time of one render, measured here in
/// MoonBit with the monotonic clock — the number the demo page
/// shows as "渲染耗时". `spec_passed` / `spec_total` are the
/// CommonMark conformance measured by `moon test`
/// (spec_wbtest.mbt runs all official examples); they are a
/// property of this library version, not of the input document,
/// so they are reported as constants here and must be updated
/// together with the test if the parser changes.
#export_name("moonmark_stats")
pub fn stats_json(md : String) -> String {
  stats_json_with(md, @lib.commonmark_options())
}

///|
/// Same as `stats_json`, but with GFM extensions on.
#export_name("moonmark_stats_gfm")
pub fn stats_json_gfm(md : String) -> String {
  stats_json_with(md, @lib.gfm_options())
}

///|
/// Render Markdown to HTML with code highlighting on
/// (MoonBit, JavaScript, Python, Go, Rust, Java, CSS and HTML
/// keywords, strings, comments and numbers get `tok-*` spans).
#export_name("moonmark_render_hl")
pub fn render_html_hl(md : String) -> String {
  @lib.render_with_options(md, @lib.with_highlight(@lib.commonmark_options()))
}

///|
/// Same as `render_html_hl`, but with GFM extensions on.
#export_name("moonmark_render_gfm_hl")
pub fn render_html_gfm_hl(md : String) -> String {
  @lib.render_with_options(md, @lib.with_highlight(@lib.gfm_options()))
}

///|
/// Same as `stats_json`, but with code highlighting on.
#export_name("moonmark_stats_hl")
pub fn stats_json_hl(md : String) -> String {
  stats_json_with(md, @lib.with_highlight(@lib.commonmark_options()))
}

///|
/// Same as `stats_json_gfm`, but with code highlighting on.
#export_name("moonmark_stats_gfm_hl")
pub fn stats_json_gfm_hl(md : String) -> String {
  stats_json_with(md, @lib.with_highlight(@lib.gfm_options()))
}

///|
/// Lint the input and return the human-readable lint report
/// (the same text `moon run cmd/main -- --lint` prints).
#export_name("moonmark_lint")
pub fn lint_report_json(md : String) -> String {
  @lib.lint_report(md)
}

///|
/// Table of contents of the input, as a Markdown list.
#export_name("moonmark_toc")
pub fn toc_markdown(md : String) -> String {
  @lib.render_toc_markdown(@lib.table_of_contents(md))
}

///|
/// Analyse the input document and return the human-readable
/// report (word count, reading time, heading levels and
/// heading-structure issues) computed by
/// `analyze_document` in the core library.
#export_name("moonmark_analyze")
pub fn analyze_report_text(md : String) -> String {
  @lib.analyze_report(@lib.analyze_document(md))
}

///|
/// Editor state JSON for the online editor: word count,
/// reading time, heading outline and lint warnings in one
/// call, computed by `editor_state_json` in the core library.
#export_name("moonmark_editor")
pub fn editor_state_text(md : String) -> String {
  @lib.editor_state_json(md)
}

///|
/// Export Markdown to a LaTeX fragment (the editor's
/// "导出 LaTeX" download; same `to_latex` as the CLI).
#export_name("moonmark_latex")
pub fn latex_text(md : String) -> String {
  @lib.to_latex(md)
}

///|
/// Parse TOML (v1.0) text and return the document as normalized
/// JSON (the same shape `moon run cmd/main -- --toml` prints:
/// scalars as {"type", "value"} objects, tables as plain objects,
/// arrays as bare JSON arrays, keys sorted). On a parse error it
/// returns "error: ..." instead, so the demo page can show it.
#export_name("moonmark_toml_parse")
pub fn toml_parse_json(toml : String) -> String {
  match @lib.toml_parse(toml) {
    Ok(table) => @lib.toml_table_to_json(table)
    Err(msg) => "error: " + msg
  }
}

///|
/// Parse TOML (v1.1) text and return the document as normalized
/// JSON, the same shape as `toml_parse_json` but with the v1.1
/// additions (`\e` / `\xHH` escapes, optional seconds, newlines
/// and a trailing comma in inline tables). On a parse error it
/// returns "error: ..." instead.
#export_name("moonmark_toml_parse_11")
pub fn toml_parse_json_11(toml : String) -> String {
  match @lib.toml_parse_11(toml) {
    Ok(table) => @lib.toml_table_to_json(table)
    Err(msg) => "error: " + msg
  }
}

///|
/// Parse TOML (v1.0) text and return it re-serialised as
/// normalised TOML (sorted keys, canonical layout — the same
/// text `moon run cmd/main -- --toml-serialize` prints). On a
/// parse error it returns "error: ..." instead.
#export_name("moonmark_toml_serialize")
pub fn toml_serialize_text(toml : String) -> String {
  match @lib.toml_parse(toml) {
    Ok(table) => @lib.toml_serialize(table)
    Err(msg) => "error: " + msg
  }
}

///|
/// Same as `toml_serialize_text` but for TOML v1.1.
#export_name("moonmark_toml_serialize_11")
pub fn toml_serialize_text_11(toml : String) -> String {
  match @lib.toml_parse_11(toml) {
    Ok(table) => @lib.toml_serialize(table)
    Err(msg) => "error: " + msg
  }
}

///|
/// Parse JSON text and return it as normalised compact JSON
/// (keys sorted — the same text `moon run cmd/main -- --json`
/// prints). On a parse error it returns "error: ..." instead,
/// so the demo page can show it.
#export_name("moonmark_json_parse")
pub fn json_parse_text(json : String) -> String {
  match @lib.json_parse(json) {
    Ok(v) => @lib.json_serialize(v)
    Err(msg) => "error: " + msg
  }
}

///|
/// Parse YAML 1.2 text and return it as
/// normalised compact JSON (keys sorted — the same text
/// `moon run cmd/main -- --yaml` prints). On a parse error it
/// returns "error: ..." instead, so the demo page can show it.
#export_name("moonmark_yaml_parse")
pub fn yaml_parse_text(yaml : String) -> String {
  match @lib.yaml_parse(yaml) {
    Ok(v) => @lib.yaml_to_json(v)
    Err(msg) => "error: " + msg
  }
}

///|
/// Benchmark JSON parsing vs serialisation on `json` and
/// return the result as a JSON string:
/// `{ "bytes", "parse_ms", "serialize_ms",
///    "parse_mbps", "serialize_mbps", "ratio",
///    "roundtrip" }` — times are the average of 3 runs
/// each, measured here in MoonBit with the monotonic
/// clock (the same `bench_json_parse_ms` /
/// `bench_json_serialize_ms` the `moon test` MB benchmark
/// uses). `ratio` is parse_ms / serialize_ms, so a value
/// above 1 means serialisation is faster than parsing
/// (true since the v0.15.0 single-pass serialiser). On a
/// parse error it returns "error: ..." instead. The demo
/// page's performance-comparison section calls this on a
/// generated ~200 KB document, live in the browser.
#export_name("moonmark_json_bench")
pub fn json_bench_json(json : String) -> String {
  match @lib.json_parse(json) {
    Err(msg) => "error: " + msg
    Ok(v) => {
      let bytes = json.length()
      let parse_ms = @lib.bench_json_parse_ms(json, 3) / 3.0
      let serialize_ms = @lib.bench_json_serialize_ms(v, 3) / 3.0
      let roundtrip = match @lib.json_parse(@lib.json_serialize(v)) {
        Ok(v2) => @lib.json_equal(v, v2)
        Err(_) => false
      }
      let out : @json.Json = {
        "bytes": bytes.to_double(),
        "parse_ms": parse_ms,
        "serialize_ms": serialize_ms,
        "parse_mbps": bytes.to_double() / parse_ms * 1000.0 / 1000000.0,
        "serialize_mbps": bytes.to_double() / serialize_ms * 1000.0 / 1000000.0,
        "ratio": parse_ms / serialize_ms,
        "roundtrip": roundtrip,
      }
      out.stringify()
    }
  }
}

///|
/// Convert JSON text to normalised TOML text (sorted keys,
/// canonical layout — the same text `moon run cmd/main --
/// --json-to-toml` prints). On an error it returns "error: ..."
/// instead: invalid JSON, or a `null` value, which has no TOML
/// spelling.
#export_name("moonmark_json_to_toml")
pub fn json_to_toml_text(json : String) -> String {
  match @lib.json_to_toml_text(json) {
    Ok(toml) => toml
    Err(msg) => "error: " + msg
  }
}

///|
/// Convert TOML (v1.0) text to plain JSON (compact, keys
/// sorted — the same text `moon run cmd/main -- --toml-to-json`
/// prints). Datetimes become strings; a non-finite float
/// (`inf` / `-inf` / `nan`) has no JSON spelling and returns
/// "error: ..." instead. On a parse error it returns
/// "error: ..." as well.
#export_name("moonmark_toml_to_json")
pub fn toml_to_json_text(toml : String) -> String {
  match @lib.toml_to_json_text(toml, @lib.TomlVersion::V10) {
    Ok(json) => json
    Err(msg) => "error: " + msg
  }
}

///|
/// Same as `toml_to_json_text`, but for TOML v1.1.
#export_name("moonmark_toml_to_json_11")
pub fn toml_to_json_text_11(toml : String) -> String {
  match @lib.toml_to_json_text(toml, @lib.TomlVersion::V11) {
    Ok(json) => json
    Err(msg) => "error: " + msg
  }
}

///|
/// Convert HTML to Markdown (the reverse of `render_html`):
/// the same text `moon run cmd/main -- --html-to-md` prints.
/// The round-trip is meaning-preserving, not lossless — see
/// the `html2md` module doc for the known losses (reference
/// links become inline links, soft breaks become spaces,
/// fenced-code info keeps only the first word, raw HTML blocks
/// keep only their text).
#export_name("moonmark_html_to_markdown")
pub fn html_to_markdown_text(html : String) -> String {
  @lib.html_to_markdown(html)
}

///|
/// Validate a JSON document against a JSON Schema and
/// return the result as text: `valid`, or `invalid: N
/// error(s)` followed by one error per line (each naming
/// its JSON path). On a parse error it returns
/// `error: ...` instead. The demo page's schema section
/// calls this, and the TOML variant below.
#export_name("moonmark_schema_validate_json")
pub fn schema_validate_json_text(json : String, schema : String) -> String {
  match @lib.json_schema_validate_text(json, schema) {
    Ok(errors) =>
      if errors.length() == 0 {
        "valid"
      } else {
        let sb = StringBuilder()
        sb.write_string(
          "invalid: " + errors.length().to_string() + " error(s)\n",
        )
        for e in errors {
          sb.write_string("  " + e + "\n")
        }
        sb.to_string()
      }
    Err(msg) => "error: " + msg
  }
}

///|
/// Validate a TOML (v1.0) document against a JSON Schema:
/// the TOML is converted to JSON first (datetimes become
/// strings), then validated the same way as
/// `schema_validate_json_text`.
#export_name("moonmark_schema_validate_toml")
pub fn schema_validate_toml_text(toml : String, schema : String) -> String {
  match @lib.toml_schema_validate_text(toml, schema, @lib.TomlVersion::V10) {
    Ok(errors) =>
      if errors.length() == 0 {
        "valid"
      } else {
        let sb = StringBuilder()
        sb.write_string(
          "invalid: " + errors.length().to_string() + " error(s)\n",
        )
        for e in errors {
          sb.write_string("  " + e + "\n")
        }
        sb.to_string()
      }
    Err(msg) => "error: " + msg
  }
}

///|
/// Same as `schema_validate_toml_text`, but for TOML v1.1.
#export_name("moonmark_schema_validate_toml_11")
pub fn schema_validate_toml_text_11(toml : String, schema : String) -> String {
  match @lib.toml_schema_validate_text(toml, schema, @lib.TomlVersion::V11) {
    Ok(errors) =>
      if errors.length() == 0 {
        "valid"
      } else {
        let sb = StringBuilder()
        sb.write_string(
          "invalid: " + errors.length().to_string() + " error(s)\n",
        )
        for e in errors {
          sb.write_string("  " + e + "\n")
        }
        sb.to_string()
      }
    Err(msg) => "error: " + msg
  }
}

///|
/// Render Markdown to HTML with the extra extensions on
/// (GFM + definition lists + superscript).
#export_name("moonmark_render_extra")
pub fn render_html_extra(md : String) -> String {
  @lib.render_with_options(md, @lib.extra_options())
}

///|
/// Same as `stats_json`, but with the extra extensions on.
#export_name("moonmark_stats_extra")
pub fn stats_json_extra(md : String) -> String {
  stats_json_with(md, @lib.extra_options())
}

///|
/// Render Markdown to HTML with math formulas on (GFM + extra
/// extensions + `$...$` / `$$...$$`). The "everything on"
/// preset, driven by the demo page's math toggle.
#export_name("moonmark_render_math")
pub fn render_html_math(md : String) -> String {
  @lib.render_with_options(md, @lib.math_options())
}

///|
/// Same as `stats_json`, but with math formulas on.
#export_name("moonmark_stats_math")
pub fn stats_json_math(md : String) -> String {
  stats_json_with(md, @lib.math_options())
}

///|
/// Compose render options from the demo page's four independent
/// toggles. Each toggle controls only its own feature group, so
/// flipping one switch never silently drops another feature
/// (the preset functions above bundle groups: e.g. the math
/// preset turns highlighting back off).
fn toggle_options(
  gfm : Bool,
  highlight : Bool,
  extra : Bool,
  math : Bool,
) -> @lib.Options {
  let mut opts = if gfm {
    @lib.gfm_options()
  } else {
    @lib.commonmark_options()
  }
  if extra {
    opts = @lib.with_superscript(@lib.with_definition_lists(opts))
  }
  if math {
    opts = @lib.with_math(opts)
  }
  if highlight {
    opts = @lib.with_highlight(opts)
  }
  opts
}

///|
/// Render with the four demo toggles composed independently.
#export_name("moonmark_render_options")
pub fn render_html_options(
  md : String,
  gfm : Bool,
  highlight : Bool,
  extra : Bool,
  math : Bool,
) -> String {
  @lib.render_with_options(md, toggle_options(gfm, highlight, extra, math))
}

///|
/// Same as `stats_json`, with the four demo toggles composed
/// independently.
#export_name("moonmark_stats_options")
pub fn stats_json_options(
  md : String,
  gfm : Bool,
  highlight : Bool,
  extra : Bool,
  math : Bool,
) -> String {
  stats_json_with(md, toggle_options(gfm, highlight, extra, math))
}

///|
/// Generate a three-page sample documentation site and return
/// it as JSON: `{ "files": [{ "path", "content" }] }`. The
/// site is built by `generate_doc_site` in the core library,
/// with definition lists and superscript on, so the demo page
/// can show a real generated site (not hand-written HTML).
#export_name("moonmark_doc_site")
pub fn doc_site_json() -> String {
  let config = @lib.DocSiteConfig::{
    title: "moonmark 文档站示例",
    base_url: "",
    gfm: true,
    highlight: false,
    definition_lists: true,
    subscript: false,
    superscript: true,
    footer: true,
  }
  let pages = [
    @lib.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\nmoonmark 是用 MoonBit 写的 CommonMark 解析器。\n\n## 它能做什么\n\n- 解析 Markdown，输出 HTML\n- 生成文档站、博客、幻灯片\n",
    },
    @lib.DocPage::{
      slug: "api",
      section: "参考",
      order: 1,
      markdown: "# API\n\n`render` 是最常用的入口。\n\n| 函数 | 用途 |\n| --- | --- |\n| `render` | CommonMark 渲染 |\n| `render_gfm` | GFM 渲染 |\n",
    },
    @lib.DocPage::{
      slug: "extensions",
      section: "参考",
      order: 2,
      markdown: "# 扩展语法\n\n定义列表\n:   术语加一行 `: 定义`，渲染为 `<dl>`。\n\n二次方\n:   `x^2^` 是上标。\n",
    },
  ]
  let files = @lib.generate_doc_site(pages, config)
  let sb = StringBuilder()
  sb.write_string("{\"files\":[")
  let mut first = true
  for (path, content) in files {
    if !first {
      sb.write_string(",")
    }
    first = false
    sb.write_string(
      "{\"path\":\"" +
      json_escape_str(path) +
      "\",\"content\":\"" +
      json_escape_str(content) +
      "\"}",
    )
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Run the one-click documentation-site workflow in the
/// browser and return it as JSON: `{ "files": [{ "path",
/// "content" }], "report_md", "ok", "pages",
/// "broken_links", "lint_issues", "external_links" }`.
/// The site is the six-page sample from
/// `examples/docs-workflow/` (the same pages as
/// `examples/docs-repo/`), built by
/// `generate_doc_site_with_validation`, so the demo page can
/// show the validation report catching the troubleshooting
/// page's two deliberate problems live — one broken internal
/// link, one heading jump — while the other five pages pass.
#export_name("moonmark_doc_site_workflow")
pub fn doc_site_workflow_json() -> String {
  let config = @lib.DocSiteConfig::{
    title: "示例文档站",
    base_url: "",
    gfm: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    footer: true,
  }
  let pages = [
    @lib.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n这是一份示例文档仓库，用来演示 moonmark 的一键文档站工作流：把一个 Markdown 文件集合变成带导航、搜索、站点地图和校验报告的静态文档站。\n\n## 它能做什么\n\n- 解析 Markdown，输出 HTML\n- 生成文档站、博客、幻灯片\n- 检查、对比、导出文档\n\n先看[快速开始](quickstart.md)，再读[指南](guide.md#安装)。\n",
    },
    @lib.DocPage::{
      slug: "quickstart",
      section: "入门",
      order: 2,
      markdown: "# 快速开始\n\n安装 MoonBit 工具链，然后运行：\n\n```sh\nmoon add yuxuan-fan/moonmark\n```\n\n然后调用 `render`：\n\n```moonbit\n// moon.pkg: \"yuxuan-fan/moonmark/src\" @moonmark\n@moonmark.render(\"# Hello\")\n```\n\n装好之后按[安装](install.md)继续。\n",
    },
    @lib.DocPage::{
      slug: "install",
      section: "入门",
      order: 3,
      markdown: "# 安装\n\n需要 MoonBit 工具链。安装后运行 `moon test`，655 个官方示例应该全部通过。\n\n| 步骤 | 命令 |\n| --- | --- |\n| 安装工具链 | 见 MoonBit 官网 |\n| 添加依赖 | `moon add yuxuan-fan/moonmark` |\n| 跑测试 | `moon test` |\n",
    },
    @lib.DocPage::{
      slug: "api",
      section: "参考",
      order: 1,
      markdown: "# API 参考\n\n`render` 是最常用的入口。\n\n| 函数 | 用途 |\n| --- | --- |\n| `render` | CommonMark 渲染 |\n| `render_gfm` | GFM 渲染 |\n| `generate_doc_site` | 生成文档站 |\n| `validate_doc_site` | 校验文档站 |\n| `parse_site_manifest` | 解析建站清单 |\n\n细节见[指南](guide.md)。\n",
    },
    @lib.DocPage::{
      slug: "guide",
      section: "参考",
      order: 2,
      markdown: "# 使用指南\n\n## 安装\n\n先完成[安装](install.md)。\n\n## 用法\n\n- [ ] 写 Markdown\n- [x] 运行一键建站\n- [ ] 打开生成的 `index.html`\n\n渲染、校验、建站都由同一个库完成，不需要再写解析器。\n",
    },
    @lib.DocPage::{
      slug: "troubleshooting",
      section: "参考",
      order: 3,
      markdown: "# 故障排查\n\n### 常见问题\n\n如果页面打不开，先确认输出目录里有 `index.html`。\n\n更多背景见[缺失页](missing-page.md)，也可以去 [MoonBit 官网](https://moonbitlang.com) 查工具链文档。\n",
    },
  ]
  let files = @lib.generate_doc_site_with_validation(pages, config)
  let report = @lib.validate_doc_site(pages, config)
  let sb = StringBuilder()
  sb.write_string("{\"files\":[")
  let mut first = true
  for (path, content) in files {
    if !first {
      sb.write_string(",")
    }
    first = false
    sb.write_string(
      "{\"path\":\"" +
      json_escape_str(path) +
      "\",\"content\":\"" +
      json_escape_str(content) +
      "\"}",
    )
  }
  sb.write_string(
    "],\"report_md\":\"" +
    json_escape_str(@lib.site_validation_report_md(report)) +
    "\",\"ok\":" +
    (if report.ok { "true" } else { "false" }) +
    ",\"pages\":" +
    report.total_pages.to_string() +
    ",\"broken_links\":" +
    report.total_broken_links.to_string() +
    ",\"lint_issues\":" +
    report.total_lint_issues.to_string() +
    ",\"external_links\":" +
    report.total_external_links.to_string() +
    "}",
  )
  sb.to_string()
}

///|
/// Parse Markdown and return its AST as indented debug text
/// (see `debug_ast` in the core library). `mode` selects the
/// render options, mirroring the demo page's toggles: "math"
/// (everything on), "extra" (GFM + definition lists +
/// superscript), "gfm", or anything else for plain CommonMark.
/// The demo page's AST view calls this on every keystroke, so
/// the tree shown is always the tree the preview renders.
#export_name("moonmark_ast_debug")
pub fn ast_debug_text(md : String, mode : String) -> String {
  let opts = match mode {
    "math" => @lib.math_options()
    "extra" => @lib.extra_options()
    "gfm" => @lib.gfm_options()
    _ => @lib.commonmark_options()
  }
  @lib.debug_ast(md, opts)
}

///|
/// Run the incremental renderer (`Stream`) on `md` and return
/// a JSON object proving the streaming contract:
/// `{ "chunks": [html per feed...], "finish": html,
///    "whole": html, "equal": true/false }`.
/// The input is split into chunks at blank lines, exactly as a
/// live feed would deliver it; `chunks + finish` concatenated
/// must equal `whole` (the one-shot render). The demo page
/// plays the chunks back one by one and shows the check.
#export_name("moonmark_stream_demo")
pub fn stream_demo_json(md : String) -> String {
  let opts = @lib.gfm_options()
  let s = @lib.stream_new(opts)
  let chunks = []
  for chunk in split_at_blank_lines(md) {
    chunks.push(@lib.stream_feed(s, chunk))
  }
  let finish = @lib.stream_finish(s)
  let whole = @lib.render_with_options(md, opts)
  let mut joined = ""
  for html in chunks {
    joined += html
  }
  joined += finish
  let sb = StringBuilder()
  sb.write_string("{\"chunks\":[")
  let mut i = 0
  while i < chunks.length() {
    if i > 0 {
      sb.write_string(",")
    }
    sb.write_string("\"" + json_escape_str(chunks[i]) + "\"")
    i += 1
  }
  sb.write_string(
    "],\"finish\":\"" +
    json_escape_str(finish) +
    "\",\"whole\":\"" +
    json_escape_str(whole) +
    "\",\"equal\":" +
    (if joined == whole { "true" } else { "false" }) +
    "}",
  )
  sb.to_string()
}

///|
/// Diff two Markdown documents and return the result as a JSON
/// string: `{ "report", "html", "added", "removed",
/// "unchanged", "changed" }`. The diff is block-level (LCS on
/// block signatures) with word-level detail inside changed
/// blocks, computed in MoonBit with the GFM options on, so
/// tables count as blocks. The demo page shows the report and
/// renders the HTML diff side by side.
#export_name("moonmark_diff")
pub fn diff_json(a : String, b : String) -> String {
  let opts = @lib.gfm_options()
  let report = @lib.diff_report_with_options(a, b, opts)
  let html = @lib.diff_html_with_options(a, b, opts)
  let (added, removed, unchanged, changed) = @lib.diff_counts(
    @lib.diff_documents_with_options(a, b, opts),
  )
  let out : @json.Json = {
    "report": report,
    "html": html,
    "added": added.to_double(),
    "removed": removed.to_double(),
    "unchanged": unchanged.to_double(),
    "changed": changed.to_double(),
  }
  out.stringify()
}

///|
/// Split `md` into chunks at blank lines (each chunk ends with
/// the blank line that closes it), the way a live feed delivers
/// text. The split goes through `split_lines`, the same line
/// splitter the parser uses, so tabs are expanded exactly as
/// the parser would expand them.
fn split_at_blank_lines(md : String) -> Array[String] {
  let lines = @lib.split_lines(md)
  let chunks = []
  let mut cur = StringBuilder()
  for line in lines {
    cur.write_string(@lib.chars_to_string(line))
    cur.write_string("\n")
    if @lib.is_blank_line(line) {
      chunks.push(cur.to_string())
      cur = StringBuilder()
    }
  }
  let rest = cur.to_string()
  if rest != "" {
    chunks.push(rest)
  }
  chunks
}

///|
/// Escape a string for inclusion in a JSON string literal
/// (quotes, backslashes and control characters).
fn json_escape_str(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    match c.to_int() {
      34 => sb.write_string("\\\"")
      92 => sb.write_string("\\\\")
      10 => sb.write_string("\\n")
      13 => sb.write_string("\\r")
      9 => sb.write_string("\\t")
      _ =>
        if c.to_int() < 32 {
          sb.write_string("\\u" + hex4(c.to_int()))
        } else {
          sb.write_char(c)
        }
    }
  }
  sb.to_string()
}

///|
/// A code point as 4 lowercase hex digits.
fn hex4(n : Int32) -> String {
  let digits = "0123456789abcdef"
  let sb = StringBuilder()
  let mut i = 3
  while i >= 0 {
    let d = (n >> (i * 4)) & 0xF
    sb.write_char(digits.to_array()[d])
    i -= 1
  }
  sb.to_string()
}

///|
fn stats_json_with(md : String, opts : @lib.Options) -> String {
  let (html, stats) = @lib.render_with_options_and_stats(md, opts)
  let ms = @lib.bench_render_ms(md, opts, 1)
  let out : @json.Json = {
    "html": html,
    "blocks": stats.blocks.to_double(),
    "headings": stats.headings.to_double(),
    "links": stats.links.to_double(),
    "images": stats.images.to_double(),
    "code_blocks": stats.code_blocks.to_double(),
    "list_items": stats.list_items.to_double(),
    "tables": stats.tables.to_double(),
    "chars": md.length().to_double(),
    "ms": ms,
    "spec_passed": 655.0,
    "spec_total": 655.0,
    "version": @lib.version(),
    "spec_version": @lib.spec_version(),
  }
  out.stringify()
}

///|
/// Convert a config document between YAML / TOML / JSON for
/// the config converter page. `from` is "auto" or a format
/// name, `to` a format name. Returns a JSON envelope:
/// `{ "ok": true, "from": "yaml", "to": "toml", "output": ... }`
/// or `{ "ok": false, "from": "yaml", "error": "..." }` —
/// `from` is what auto-detect decided, so the page can show
/// it. Same `config_convert` as the CLI `--convert`.
#export_name("moonmark_config_convert")
pub fn config_convert_json(
  input : String,
  from : String,
  to : String,
) -> String {
  match @lib.config_convert(input, from, to) {
    Ok((source, text)) => {
      let out : @json.Json = {
        "ok": true,
        "from": source.name(),
        "to": to,
        "output": text,
      }
      out.stringify()
    }
    Err(msg) => {
      let source = if from == "auto" {
        @lib.detect_config_format(input).name()
      } else {
        from
      }
      let out : @json.Json = {
        "ok": false,
        "from": source,
        "to": to,
        "error": msg,
      }
      out.stringify()
    }
  }
}

///|
/// Validate a config document's syntax and, when `schema`
/// is non-empty, against that JSON Schema. Returns a JSON
/// envelope: `{ "ok": true, "from": "yaml", "errors": [...] }`
/// (empty `errors` means valid) or
/// `{ "ok": false, "from": "yaml", "error": "..." }` for a
/// syntax/schema parse failure. Same `config_validate` as
/// the CLI `--config-check`.
#export_name("moonmark_config_validate")
pub fn config_validate_json(
  input : String,
  from : String,
  schema : String,
) -> String {
  let schema_opt = if schema == "" { None } else { Some(schema) }
  match @lib.config_validate(input, from, schema_opt) {
    Ok((source, errors)) => {
      let errs : Array[@json.Json] = []
      for e in errors {
        errs.push(@json.Json::string(e))
      }
      let out : @json.Json = {
        "ok": true,
        "from": source.name(),
        "errors": errs,
      }
      out.stringify()
    }
    Err(msg) => {
      let source = if from == "auto" {
        @lib.detect_config_format(input).name()
      } else {
        from
      }
      let out : @json.Json = { "ok": false, "from": source, "error": msg }
      out.stringify()
    }
  }
}
