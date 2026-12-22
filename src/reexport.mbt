///|
/// Backward-compatible facade for the whole library.
///
/// The implementation lives in subpackages — `src/core`
/// (Markdown), `src/config` (JSON/TOML/YAML, conversion,
/// JSON Schema), `src/regex` (the regex engine), `src/site`
/// (documentation-site generation) and `src/internal`
/// (shared helpers) — which can be imported on their own.
/// This package re-exports every public type and function
/// from them, so existing code importing
/// `yuxuan-fan/moonmark/src` keeps working unchanged. The
/// command-line interface (`cli_run` and friends) is defined
/// in `cli.mbt` in this package.
///
/// The wrappers below are mechanical: each one forwards to
/// the subpackage function of the same name, where the real
/// documentation lives.

///|
pub using @core {
  type Block,
  type DiffEntry,
  type DiffKind,
  type DocAnalysis,
  type Inline,
  type LinkCheck,
  type LinkRef,
  type LintIssue,
  type Options,
  type SitePage,
  type Stats,
  type Stream,
  type TocEntry,
}

///|
pub using @config {
  type ConfigFormat,
  type JsonCase,
  type JsonValue,
  type SchemaOptions,
  type SchemaRegistry,
  type TomlCase,
  type TomlValue,
  type TomlVersion,
}

///|
pub using @regex {type RegexExec, type RegexMatch}

///|
pub using @site {
  type BrokenLink,
  type DocPage,
  type DocSiteConfig,
  type SiteManifest,
  type SitePageReport,
  type SiteValidationReport,
}

///|
// ---- re-exported from src/core ----

///|
pub fn analyze_document(arg0 : String) -> DocAnalysis {
  @core.analyze_document(arg0)
}

///|
pub fn analyze_document_with_options(
  arg0 : String,
  arg1 : Options,
) -> DocAnalysis {
  @core.analyze_document_with_options(arg0, arg1)
}

///|
pub fn analyze_report(arg0 : DocAnalysis) -> String {
  @core.analyze_report(arg0)
}

///|
pub fn analyze_report_json(arg0 : DocAnalysis) -> String {
  @core.analyze_report_json(arg0)
}

///|
pub fn apply_gfm_inline(
  arg0 : Array[Inline],
  arg1 : Options,
  arg2 : Array[String],
) -> Array[Inline] {
  @core.apply_gfm_inline(arg0, arg1, arg2)
}

///|
pub fn bench_html_to_markdown_ms(arg0 : String, arg1 : Int32) -> Double {
  @core.bench_html_to_markdown_ms(arg0, arg1)
}

///|
pub fn bench_parse_ms(arg0 : String, arg1 : Options, arg2 : Int32) -> Double {
  @core.bench_parse_ms(arg0, arg1, arg2)
}

///|
pub fn bench_render_ms(arg0 : String, arg1 : Options, arg2 : Int32) -> Double {
  @core.bench_render_ms(arg0, arg1, arg2)
}

///|
pub fn check_links_with_statuses(
  arg0 : String,
  arg1 : Map[String, Int32],
) -> Array[LintIssue] {
  @core.check_links_with_statuses(arg0, arg1)
}

///|
pub fn collect_http_links(arg0 : String) -> Array[LinkCheck] {
  @core.collect_http_links(arg0)
}

///|
pub fn commonmark_options() -> Options {
  @core.commonmark_options()
}

///|
pub fn debug_ast(arg0 : String, arg1 : Options) -> String {
  @core.debug_ast(arg0, arg1)
}

///|
pub fn decode_entities(arg0 : String) -> String {
  @core.decode_entities(arg0)
}

///|
pub fn diff_block_lists(
  arg0 : Array[Block],
  arg1 : Array[Block],
) -> Array[DiffEntry] {
  @core.diff_block_lists(arg0, arg1)
}

///|
pub fn diff_counts(arg0 : Array[DiffEntry]) -> (Int32, Int32, Int32, Int32) {
  @core.diff_counts(arg0)
}

///|
pub fn diff_documents(arg0 : String, arg1 : String) -> Array[DiffEntry] {
  @core.diff_documents(arg0, arg1)
}

///|
pub fn diff_documents_with_options(
  arg0 : String,
  arg1 : String,
  arg2 : Options,
) -> Array[DiffEntry] {
  @core.diff_documents_with_options(arg0, arg1, arg2)
}

///|
pub fn diff_html(arg0 : String, arg1 : String) -> String {
  @core.diff_html(arg0, arg1)
}

///|
pub fn diff_html_with_options(
  arg0 : String,
  arg1 : String,
  arg2 : Options,
) -> String {
  @core.diff_html_with_options(arg0, arg1, arg2)
}

///|
pub fn diff_report(arg0 : String, arg1 : String) -> String {
  @core.diff_report(arg0, arg1)
}

///|
pub fn diff_report_with_options(
  arg0 : String,
  arg1 : String,
  arg2 : Options,
) -> String {
  @core.diff_report_with_options(arg0, arg1, arg2)
}

///|
pub fn editor_state_json(arg0 : String) -> String {
  @core.editor_state_json(arg0)
}

///|
pub fn escape_latex(arg0 : String) -> String {
  @core.escape_latex(arg0)
}

///|
pub fn escape_text_chars(arg0 : Array[Char]) -> String {
  @core.escape_text_chars(arg0)
}

///|
pub fn escape_text_str(arg0 : String) -> String {
  @core.escape_text_str(arg0)
}

///|
pub fn escape_url(arg0 : String) -> String {
  @core.escape_url(arg0)
}

///|
pub fn extra_options() -> Options {
  @core.extra_options()
}

///|
pub fn extract_footnotes(arg0 : String) -> (String, Map[String, String]) {
  @core.extract_footnotes(arg0)
}

///|
pub fn extract_front_matter(arg0 : String) -> (Map[String, String], String) {
  @core.extract_front_matter(arg0)
}

///|
pub fn filter_disallowed_html(arg0 : Array[Char]) -> String {
  @core.filter_disallowed_html(arg0)
}

///|
pub fn find_ignore_case(
  arg0 : Array[Char],
  arg1 : String,
  arg2 : Int32,
) -> Int32? {
  @core.find_ignore_case(arg0, arg1, arg2)
}

///|
pub fn gfm_options() -> Options {
  @core.gfm_options()
}

///|
pub fn gfm_spec_cases() -> Array[(String, String, String)] {
  @core.gfm_spec_cases()
}

///|
pub fn highlight_code(arg0 : Array[Char], arg1 : String) -> String {
  @core.highlight_code(arg0, arg1)
}

///|
pub fn highlight_code_block(arg0 : Array[Char], arg1 : String) -> String {
  @core.highlight_code_block(arg0, arg1)
}

///|
pub fn highlight_css() -> String {
  @core.highlight_css()
}

///|
pub fn highlight_language(arg0 : String) -> String? {
  @core.highlight_language(arg0)
}

///|
pub fn highlight_languages() -> Array[String] {
  @core.highlight_languages()
}

///|
pub fn html_tag_name(arg0 : Array[Char], arg1 : Int32) -> Array[Char]? {
  @core.html_tag_name(arg0, arg1)
}

///|
pub fn html_to_markdown(arg0 : String) -> String {
  @core.html_to_markdown(arg0)
}

///|
pub fn http_links_report(arg0 : String) -> String {
  @core.http_links_report(arg0)
}

///|
pub fn is_block_tag_name(arg0 : Array[Char]) -> Bool {
  @core.is_block_tag_name(arg0)
}

///|
pub fn is_math_block_start(arg0 : Array[Char], arg1 : Int32) -> Bool {
  @core.is_math_block_start(arg0, arg1)
}

///|
pub fn is_punct(arg0 : Char) -> Bool {
  @core.is_punct(arg0)
}

///|
pub fn link_check_report(arg0 : String, arg1 : Map[String, Int32]) -> String {
  @core.link_check_report(arg0, arg1)
}

///|
pub fn link_status_label(arg0 : Int32) -> String {
  @core.link_status_label(arg0)
}

///|
pub fn lint(arg0 : String) -> Array[LintIssue] {
  @core.lint(arg0)
}

///|
pub fn lint_report(arg0 : String) -> String {
  @core.lint_report(arg0)
}

///|
pub fn lint_report_with_options(arg0 : String, arg1 : Options) -> String {
  @core.lint_report_with_options(arg0, arg1)
}

///|
pub fn lint_with_options(arg0 : String, arg1 : Options) -> Array[LintIssue] {
  @core.lint_with_options(arg0, arg1)
}

///|
pub fn lookup_entity(arg0 : String) -> String? {
  @core.lookup_entity(arg0)
}

///|
pub fn math_options() -> Options {
  @core.math_options()
}

///|
pub fn parse(arg0 : String) -> (Array[Block], Map[String, LinkRef]) {
  @core.parse(arg0)
}

///|
pub fn parse_blocks(
  arg0 : Array[Array[Char]],
  arg1 : Int32,
  arg2 : Int32,
  arg3 : Map[String, LinkRef],
  arg4 : Array[Bool]?,
) -> (Array[Block], Bool) {
  @core.parse_blocks(arg0, arg1, arg2, arg3, arg4)
}

///|
pub fn parse_blocks_with_options(
  arg0 : Array[Array[Char]],
  arg1 : Int32,
  arg2 : Int32,
  arg3 : Map[String, LinkRef],
  arg4 : Array[Bool]?,
  arg5 : Options,
) -> (Array[Block], Bool) {
  @core.parse_blocks_with_options(arg0, arg1, arg2, arg3, arg4, arg5)
}

///|
pub fn parse_document(arg0 : String) -> (Array[Block], Map[String, LinkRef]) {
  @core.parse_document(arg0)
}

///|
pub fn parse_document_with_options(
  arg0 : String,
  arg1 : Options,
) -> (Array[Block], Map[String, LinkRef]) {
  @core.parse_document_with_options(arg0, arg1)
}

///|
pub fn parse_html(arg0 : String) -> Array[Block] {
  @core.parse_html(arg0)
}

///|
pub fn parse_html_tag(arg0 : Array[Char], arg1 : Int32) -> Int32? {
  @core.parse_html_tag(arg0, arg1)
}

///|
pub fn parse_inline(
  arg0 : Array[Char],
  arg1 : Map[String, LinkRef],
) -> Array[Inline] {
  @core.parse_inline(arg0, arg1)
}

///|
pub fn parse_inline_text(arg0 : String) -> Array[Inline] {
  @core.parse_inline_text(arg0)
}

///|
pub fn parse_inline_with_options(
  arg0 : Array[Char],
  arg1 : Map[String, LinkRef],
  arg2 : Options,
  arg3 : Array[String],
) -> Array[Inline] {
  @core.parse_inline_with_options(arg0, arg1, arg2, arg3)
}

///|
pub fn parse_link_destination(
  arg0 : Array[Char],
  arg1 : Int32,
) -> (String, Int32)? {
  @core.parse_link_destination(arg0, arg1)
}

///|
pub fn parse_link_label(
  arg0 : Array[Char],
  arg1 : Int32,
) -> (Array[Char], Int32)? {
  @core.parse_link_label(arg0, arg1)
}

///|
pub fn parse_link_title(arg0 : Array[Char], arg1 : Int32) -> (String, Int32)? {
  @core.parse_link_title(arg0, arg1)
}

///|
pub fn parse_task_marker(arg0 : Array[Char]) -> (Bool, Array[Char])? {
  @core.parse_task_marker(arg0)
}

///|
pub fn parse_with_options(
  arg0 : String,
  arg1 : Options,
) -> (Array[Block], Map[String, LinkRef]) {
  @core.parse_with_options(arg0, arg1)
}

///|
pub fn render(arg0 : String) -> String {
  @core.render(arg0)
}

///|
pub fn render_ast(arg0 : Array[Block], arg1 : Map[String, LinkRef]) -> String {
  @core.render_ast(arg0, arg1)
}

///|
pub fn render_chat(arg0 : String) -> String {
  @core.render_chat(arg0)
}

///|
pub fn render_document(
  arg0 : Array[Block],
  arg1 : Map[String, LinkRef],
) -> String {
  @core.render_document(arg0, arg1)
}

///|
pub fn render_document_sanitized(
  arg0 : Array[Block],
  arg1 : Map[String, LinkRef],
  arg2 : Options,
  arg3 : Map[String, String],
) -> String {
  @core.render_document_sanitized(arg0, arg1, arg2, arg3)
}

///|
pub fn render_document_stats(
  arg0 : Array[Block],
  arg1 : Map[String, LinkRef],
) -> (String, Stats) {
  @core.render_document_stats(arg0, arg1)
}

///|
pub fn render_document_stats_with_options(
  arg0 : Array[Block],
  arg1 : Map[String, LinkRef],
  arg2 : Options,
  arg3 : Map[String, String],
) -> (String, Stats) {
  @core.render_document_stats_with_options(arg0, arg1, arg2, arg3)
}

///|
pub fn render_document_with_options(
  arg0 : Array[Block],
  arg1 : Map[String, LinkRef],
  arg2 : Options,
  arg3 : Map[String, String],
) -> String {
  @core.render_document_with_options(arg0, arg1, arg2, arg3)
}

///|
pub fn render_gfm(arg0 : String) -> String {
  @core.render_gfm(arg0)
}

///|
pub fn render_inline_html(arg0 : Array[Inline]) -> String {
  @core.render_inline_html(arg0)
}

///|
pub fn render_inline_nodes(
  arg0 : Array[Inline],
  arg1 : Map[String, LinkRef],
) -> String {
  @core.render_inline_nodes(arg0, arg1)
}

///|
pub fn render_markdown(arg0 : Array[Block]) -> String {
  @core.render_markdown(arg0)
}

///|
pub fn render_math(arg0 : String) -> String {
  @core.render_math(arg0)
}

///|
pub fn render_page(arg0 : String, arg1 : String) -> String {
  @core.render_page(arg0, arg1)
}

///|
pub fn render_page_with_options(
  arg0 : String,
  arg1 : String,
  arg2 : Options,
) -> String {
  @core.render_page_with_options(arg0, arg1, arg2)
}

///|
pub fn render_search_index_json(arg0 : Array[TocEntry]) -> String {
  @core.render_search_index_json(arg0)
}

///|
pub fn render_site(arg0 : Array[SitePage]) -> Array[(String, String)] {
  @core.render_site(arg0)
}

///|
pub fn render_site_with_options(
  arg0 : Array[SitePage],
  arg1 : Options,
) -> Array[(String, String)] {
  @core.render_site_with_options(arg0, arg1)
}

///|
pub fn render_slides(arg0 : String, arg1 : Options) -> Array[String] {
  @core.render_slides(arg0, arg1)
}

///|
pub fn render_toc(arg0 : Array[TocEntry]) -> String {
  @core.render_toc(arg0)
}

///|
pub fn render_toc_markdown(arg0 : Array[TocEntry]) -> String {
  @core.render_toc_markdown(arg0)
}

///|
pub fn render_with_options(arg0 : String, arg1 : Options) -> String {
  @core.render_with_options(arg0, arg1)
}

///|
pub fn render_with_options_and_stats(
  arg0 : String,
  arg1 : Options,
) -> (String, Stats) {
  @core.render_with_options_and_stats(arg0, arg1)
}

///|
pub fn render_with_stats(arg0 : String) -> (String, Stats) {
  @core.render_with_stats(arg0)
}

///|
pub fn search_index(arg0 : String) -> Array[TocEntry] {
  @core.search_index(arg0)
}

///|
pub fn skip_spaces(arg0 : Array[Char], arg1 : Int32) -> Int32 {
  @core.skip_spaces(arg0, arg1)
}

///|
pub fn skip_ws_no_blank(arg0 : Array[Char], arg1 : Int32) -> Int32? {
  @core.skip_ws_no_blank(arg0, arg1)
}

///|
pub fn slugify(arg0 : String) -> String {
  @core.slugify(arg0)
}

///|
pub fn spec_cases() -> Array[(String, String)] {
  @core.spec_cases()
}

///|
pub fn spec_version() -> String {
  @core.spec_version()
}

///|
pub fn split_lines(arg0 : String) -> Array[Array[Char]] {
  @core.split_lines(arg0)
}

///|
pub fn stream_feed(arg0 : Stream, arg1 : String) -> String {
  @core.stream_feed(arg0, arg1)
}

///|
pub fn stream_finish(arg0 : Stream) -> String {
  @core.stream_finish(arg0)
}

///|
pub fn stream_new(arg0 : Options) -> Stream {
  @core.stream_new(arg0)
}

///|
pub fn stream_new_gfm() -> Stream {
  @core.stream_new_gfm()
}

///|
pub fn stream_pending(arg0 : Stream) -> String {
  @core.stream_pending(arg0)
}

///|
pub fn table_of_contents(arg0 : String) -> Array[TocEntry] {
  @core.table_of_contents(arg0)
}

///|
pub fn to_latex(arg0 : String) -> String {
  @core.to_latex(arg0)
}

///|
pub fn to_latex_with_options(arg0 : String, arg1 : Options) -> String {
  @core.to_latex_with_options(arg0, arg1)
}

///|
pub fn to_plain_text(arg0 : String) -> String {
  @core.to_plain_text(arg0)
}

///|
pub fn to_plain_text_with_options(arg0 : String, arg1 : Options) -> String {
  @core.to_plain_text_with_options(arg0, arg1)
}

///|
pub fn try_definition_list(
  arg0 : Array[Array[Char]],
  arg1 : Int32,
  arg2 : Int32,
) -> (Block, Int32)? {
  @core.try_definition_list(arg0, arg1, arg2)
}

///|
pub fn try_math_block(
  arg0 : Array[Array[Char]],
  arg1 : Int32,
  arg2 : Int32,
  arg3 : Int32,
) -> (Block, Int32)? {
  @core.try_math_block(arg0, arg1, arg2, arg3)
}

///|
pub fn try_table(
  arg0 : Array[Array[Char]],
  arg1 : Int32,
  arg2 : Int32,
) -> (Block, Int32)? {
  @core.try_table(arg0, arg1, arg2)
}

///|
pub fn unescape_string(arg0 : String) -> String {
  @core.unescape_string(arg0)
}

///|
pub fn version() -> String {
  @core.version()
}

///|
pub fn with_definition_lists(arg0 : Options) -> Options {
  @core.with_definition_lists(arg0)
}

///|
pub fn with_highlight(arg0 : Options) -> Options {
  @core.with_highlight(arg0)
}

///|
pub fn with_math(arg0 : Options) -> Options {
  @core.with_math(arg0)
}

///|
pub fn with_subscript(arg0 : Options) -> Options {
  @core.with_subscript(arg0)
}

///|
pub fn with_superscript(arg0 : Options) -> Options {
  @core.with_superscript(arg0)
}

///|
pub fn word_diff_html(arg0 : String, arg1 : String) -> String {
  @core.word_diff_html(arg0, arg1)
}

///|
pub fn word_diff_text(arg0 : String, arg1 : String) -> String {
  @core.word_diff_text(arg0, arg1)
}

///|
// ---- re-exported from src/config ----

///|
pub fn base64_decode(arg0 : String) -> Result[Array[Int32], String] {
  @config.base64_decode(arg0)
}

///|
pub fn base64_is_valid(arg0 : String) -> Bool {
  @config.base64_is_valid(arg0)
}

///|
pub fn bench_json_parse_ms(arg0 : String, arg1 : Int32) -> Double {
  @config.bench_json_parse_ms(arg0, arg1)
}

///|
pub fn bench_json_serialize_ms(arg0 : JsonValue, arg1 : Int32) -> Double {
  @config.bench_json_serialize_ms(arg0, arg1)
}

///|
pub fn bench_toml_parse_ms(
  arg0 : String,
  arg1 : TomlVersion,
  arg2 : Int32,
) -> Double {
  @config.bench_toml_parse_ms(arg0, arg1, arg2)
}

///|
pub fn bench_toml_serialize_ms(
  arg0 : Map[String, TomlValue],
  arg1 : Int32,
) -> Double {
  @config.bench_toml_serialize_ms(arg0, arg1)
}

///|
pub fn config_convert(
  arg0 : String,
  arg1 : String,
  arg2 : String,
) -> Result[(ConfigFormat, String), String] {
  @config.config_convert(arg0, arg1, arg2)
}

///|
pub fn config_format_of_name(arg0 : String) -> ConfigFormat? {
  @config.config_format_of_name(arg0)
}

///|
pub fn config_parse(
  arg0 : String,
  arg1 : ConfigFormat,
) -> Result[JsonValue, String] {
  @config.config_parse(arg0, arg1)
}

///|
pub fn config_serialize(
  arg0 : JsonValue,
  arg1 : ConfigFormat,
) -> Result[String, String] {
  @config.config_serialize(arg0, arg1)
}

///|
pub fn config_validate(
  arg0 : String,
  arg1 : String,
  arg2 : String?,
) -> Result[(ConfigFormat, Array[String]), String] {
  @config.config_validate(arg0, arg1, arg2)
}

///|
pub fn detect_config_format(arg0 : String) -> ConfigFormat {
  @config.detect_config_format(arg0)
}

///|
pub fn format_value_is_valid(arg0 : String, arg1 : String) -> Bool {
  @config.format_value_is_valid(arg0, arg1)
}

///|
pub fn json_equal(arg0 : JsonValue, arg1 : JsonValue) -> Bool {
  @config.json_equal(arg0, arg1)
}

///|
pub fn json_parse(arg0 : String) -> Result[JsonValue, String] {
  @config.json_parse(arg0)
}

///|
pub fn json_schema_is_valid(arg0 : JsonValue, arg1 : JsonValue) -> Bool {
  @config.json_schema_is_valid(arg0, arg1)
}

///|
pub fn json_schema_is_valid_with_options(
  arg0 : JsonValue,
  arg1 : JsonValue,
  arg2 : SchemaOptions,
) -> Bool {
  @config.json_schema_is_valid_with_options(arg0, arg1, arg2)
}

///|
pub fn json_schema_validate(
  arg0 : JsonValue,
  arg1 : JsonValue,
) -> Array[String] {
  @config.json_schema_validate(arg0, arg1)
}

///|
pub fn json_schema_validate_text(
  arg0 : String,
  arg1 : String,
) -> Result[Array[String], String] {
  @config.json_schema_validate_text(arg0, arg1)
}

///|
pub fn json_schema_validate_text_with_options(
  arg0 : String,
  arg1 : String,
  arg2 : SchemaOptions,
) -> Result[Array[String], String] {
  @config.json_schema_validate_text_with_options(arg0, arg1, arg2)
}

///|
pub fn json_schema_validate_with_options(
  arg0 : JsonValue,
  arg1 : JsonValue,
  arg2 : SchemaOptions,
) -> Array[String] {
  @config.json_schema_validate_with_options(arg0, arg1, arg2)
}

///|
pub fn json_serialize(arg0 : JsonValue) -> String {
  @config.json_serialize(arg0)
}

///|
pub fn json_serialize_pretty(arg0 : JsonValue) -> String {
  @config.json_serialize_pretty(arg0)
}

///|
pub fn json_spec_cases() -> Array[JsonCase] {
  @config.json_spec_cases()
}

///|
pub fn json_to_toml(arg0 : JsonValue) -> Result[Map[String, TomlValue], String] {
  @config.json_to_toml(arg0)
}

///|
pub fn json_to_toml_text(arg0 : String) -> Result[String, String] {
  @config.json_to_toml_text(arg0)
}

///|
pub fn quoted_printable_decode(arg0 : String) -> Result[Array[Int32], String] {
  @config.quoted_printable_decode(arg0)
}

///|
pub fn toml_parse(arg0 : String) -> Result[Map[String, TomlValue], String] {
  @config.toml_parse(arg0)
}

///|
pub fn toml_parse_11(arg0 : String) -> Result[Map[String, TomlValue], String] {
  @config.toml_parse_11(arg0)
}

///|
pub fn toml_parse_version(
  arg0 : String,
  arg1 : TomlVersion,
) -> Result[Map[String, TomlValue], String] {
  @config.toml_parse_version(arg0, arg1)
}

///|
pub fn toml_schema_validate_text(
  arg0 : String,
  arg1 : String,
  arg2 : TomlVersion,
) -> Result[Array[String], String] {
  @config.toml_schema_validate_text(arg0, arg1, arg2)
}

///|
pub fn toml_schema_validate_text_with_options(
  arg0 : String,
  arg1 : String,
  arg2 : TomlVersion,
  arg3 : SchemaOptions,
) -> Result[Array[String], String] {
  @config.toml_schema_validate_text_with_options(arg0, arg1, arg2, arg3)
}

///|
pub fn toml_serialize(arg0 : Map[String, TomlValue]) -> String {
  @config.toml_serialize(arg0)
}

///|
pub fn toml_serialize_value(arg0 : TomlValue) -> String {
  @config.toml_serialize_value(arg0)
}

///|
pub fn toml_spec_cases() -> Array[TomlCase] {
  @config.toml_spec_cases()
}

///|
pub fn toml_spec_cases_11() -> Array[TomlCase] {
  @config.toml_spec_cases_11()
}

///|
pub fn toml_table_to_json(arg0 : Map[String, TomlValue]) -> String {
  @config.toml_table_to_json(arg0)
}

///|
pub fn toml_to_json(arg0 : TomlValue) -> String {
  @config.toml_to_json(arg0)
}

///|
pub fn toml_to_json_text(
  arg0 : String,
  arg1 : TomlVersion,
) -> Result[String, String] {
  @config.toml_to_json_text(arg0, arg1)
}

///|
pub fn toml_value_to_json(arg0 : TomlValue) -> Result[JsonValue, String] {
  @config.toml_value_to_json(arg0)
}

///|
pub fn utf8_bytes_to_string(arg0 : Array[Int32]) -> Result[String, String] {
  @config.utf8_bytes_to_string(arg0)
}

///|
pub fn yaml_parse(arg0 : String) -> Result[JsonValue, String] {
  @config.yaml_parse(arg0)
}

///|
pub fn yaml_parse_all(arg0 : String) -> Result[Array[JsonValue], String] {
  @config.yaml_parse_all(arg0)
}

///|
pub fn yaml_serialize(arg0 : JsonValue) -> String {
  @config.yaml_serialize(arg0)
}

///|
pub fn yaml_to_json(arg0 : JsonValue) -> String {
  @config.yaml_to_json(arg0)
}

///|
// ---- re-exported from src/regex ----

///|
pub fn regex_exec(
  arg0 : String,
  arg1 : String,
  arg2 : String,
  arg3 : Int32,
) -> Result[RegexExec, String] {
  @regex.regex_exec(arg0, arg1, arg2, arg3)
}

///|
pub fn regex_is_valid(arg0 : String) -> Bool {
  @regex.regex_is_valid(arg0)
}

///|
pub fn regex_is_valid_with_flags(arg0 : String, arg1 : String) -> Bool {
  @regex.regex_is_valid_with_flags(arg0, arg1)
}

///|
pub fn regex_match_all(
  arg0 : String,
  arg1 : String,
  arg2 : String,
) -> Result[Array[RegexMatch], String] {
  @regex.regex_match_all(arg0, arg1, arg2)
}

///|
pub fn regex_search(arg0 : String, arg1 : String) -> Result[Bool, String] {
  @regex.regex_search(arg0, arg1)
}

///|
pub fn regex_search_with_flags(
  arg0 : String,
  arg1 : String,
  arg2 : String,
) -> Result[Bool, String] {
  @regex.regex_search_with_flags(arg0, arg1, arg2)
}

///|
// ---- re-exported from src/site ----

///|
pub fn doc_page_title(arg0 : DocPage) -> String {
  @site.doc_page_title(arg0)
}

///|
pub fn doc_search_index_json(
  arg0 : Array[DocPage],
  arg1 : DocSiteConfig,
) -> String {
  @site.doc_search_index_json(arg0, arg1)
}

///|
pub fn doc_site_config(arg0 : String, arg1 : String) -> DocSiteConfig {
  @site.doc_site_config(arg0, arg1)
}

///|
pub fn generate_doc_site(
  arg0 : Array[DocPage],
  arg1 : DocSiteConfig,
) -> Array[(String, String)] {
  @site.generate_doc_site(arg0, arg1)
}

///|
pub fn generate_doc_site_with_validation(
  arg0 : Array[DocPage],
  arg1 : DocSiteConfig,
) -> Array[(String, String)] {
  @site.generate_doc_site_with_validation(arg0, arg1)
}

///|
pub fn parse_site_manifest(arg0 : String) -> Result[SiteManifest, String] {
  @site.parse_site_manifest(arg0)
}

///|
pub fn site_validation_report_json(arg0 : SiteValidationReport) -> String {
  @site.site_validation_report_json(arg0)
}

///|
pub fn site_validation_report_md(arg0 : SiteValidationReport) -> String {
  @site.site_validation_report_md(arg0)
}

///|
pub fn sort_doc_pages(arg0 : Array[DocPage]) -> Array[DocPage] {
  @site.sort_doc_pages(arg0)
}

///|
pub fn validate_doc_site(
  arg0 : Array[DocPage],
  arg1 : DocSiteConfig,
) -> SiteValidationReport {
  @site.validate_doc_site(arg0, arg1)
}

///|
// ---- re-exported from src/internal ----

///|
pub fn ascii_lower(arg0 : Array[Char]) -> Array[Char] {
  @internal.ascii_lower(arg0)
}

///|
pub fn chars_equal(arg0 : Array[Char], arg1 : Array[Char]) -> Bool {
  @internal.chars_equal(arg0, arg1)
}

///|
pub fn chars_start_with_at(
  arg0 : Array[Char],
  arg1 : Int32,
  arg2 : String,
) -> Bool {
  @internal.chars_start_with_at(arg0, arg1, arg2)
}

///|
pub fn chars_to_string(arg0 : Array[Char]) -> String {
  @internal.chars_to_string(arg0)
}

///|
pub fn count_leading_spaces(arg0 : Array[Char]) -> Int32 {
  @internal.count_leading_spaces(arg0)
}

///|
pub fn int_to_char(arg0 : Int32) -> Char {
  @internal.int_to_char(arg0)
}

///|
pub fn is_alnum(arg0 : Char) -> Bool {
  @internal.is_alnum(arg0)
}

///|
pub fn is_alpha(arg0 : Char) -> Bool {
  @internal.is_alpha(arg0)
}

///|
pub fn is_ascii_punct(arg0 : Char) -> Bool {
  @internal.is_ascii_punct(arg0)
}

///|
pub fn is_blank_char(arg0 : Char) -> Bool {
  @internal.is_blank_char(arg0)
}

///|
pub fn is_blank_line(arg0 : Array[Char]) -> Bool {
  @internal.is_blank_line(arg0)
}

///|
pub fn is_digit(arg0 : Char) -> Bool {
  @internal.is_digit(arg0)
}

///|
pub fn is_space(arg0 : Char) -> Bool {
  @internal.is_space(arg0)
}

///|
pub fn is_unicode_ws(arg0 : Char) -> Bool {
  @internal.is_unicode_ws(arg0)
}

///|
pub fn normalize_label(arg0 : Array[Char]) -> Array[Char] {
  @internal.normalize_label(arg0)
}

///|
pub fn push_chars(arg0 : Array[Char], arg1 : Array[Char]) -> Unit {
  @internal.push_chars(arg0, arg1)
}

///|
pub fn starts_with_ignore_case(arg0 : Array[Char], arg1 : String) -> Bool {
  @internal.starts_with_ignore_case(arg0, arg1)
}

///|
pub fn sub_chars(arg0 : Array[Char], arg1 : Int32, arg2 : Int32) -> Array[Char] {
  @internal.sub_chars(arg0, arg1, arg2)
}

///|
pub fn trim_chars(arg0 : Array[Char]) -> Array[Char] {
  @internal.trim_chars(arg0)
}

///|
pub fn trim_end_chars(arg0 : Array[Char]) -> Array[Char] {
  @internal.trim_end_chars(arg0)
}

///|
pub fn trim_start_chars(arg0 : Array[Char]) -> Array[Char] {
  @internal.trim_start_chars(arg0)
}

///|
pub fn unicode_lowercase(arg0 : Char) -> Char {
  @internal.unicode_lowercase(arg0)
}
