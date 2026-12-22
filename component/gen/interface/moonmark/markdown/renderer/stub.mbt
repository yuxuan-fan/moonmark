///|
/// Hand-written implementation of the `renderer` interface
/// declared in `top.mbt` (generated from `wit/moonmark.wit` by
/// wit-bindgen). Everything else in this directory is
/// generated; this file and the `src/core` import in
/// `moon.pkg` are the only manual parts, and
/// `scripts/build_component.sh --regen` preserves both.
///
/// The component is a thin shell over `src/core`: the same
/// parser and renderer the library, CLI and browser demo use,
/// with no host imports.

///|
/// Render Markdown to HTML (CommonMark 0.31.2).
pub fn render(markdown : String) -> String {
  @core.render(markdown)
}

///|
/// Render Markdown to HTML with the GFM extensions on.
pub fn render_gfm(markdown : String) -> String {
  @core.render_gfm(markdown)
}

///|
/// Lint Markdown (GFM extensions on). The library's
/// `LintIssue` line is a signed 32-bit integer; the WIT
/// record carries it as `u32` (lines are 1-based, so the
/// conversion never wraps in practice).
pub fn lint(markdown : String) -> Array[LintIssue] {
  @core.lint(markdown).map(fn(issue) {
    {
      line: issue.line.to_int().reinterpret_as_uint(),
      rule: issue.rule,
      message: issue.message,
    }
  })
}

///|
/// The moonmark library version, e.g. "0.36.0".
pub fn version() -> String {
  @core.version()
}
