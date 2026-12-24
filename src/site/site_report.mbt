///|
/// Documentation-site validation report: the "one-click
/// workflow" half of `generate_doc_site`.
///
/// A generated site is only useful if its pages are actually
/// sound, so `validate_doc_site` checks every page before the
/// site ships: the linter (empty/malformed links, undefined
/// references, heading jumps, unclosed fences, table columns),
/// internal links (a link to another page must name a page that
/// exists; a `#anchor` must exist on its target page), and the
/// heading-outline issues from `analyze_document`. External
/// http/https links are listed, not checked live — MoonBit has
/// no synchronous HTTP client, so a live check belongs to the
/// shell wrapper (`scripts/moonmark-docs.sh` hands the list to
/// curl via `moon run cmd/main -- --links` / `--check-links`).
/// `generate_doc_site_with_validation` returns the usual site
/// files plus `validation-report.md` and
/// `validation-report.json`, so one command produces a site
/// and its proof.
///
/// Deliberate limits (documented, not bugs):
/// - Links inside fenced code blocks and inline code spans are
///   never collected: the AST only yields links the renderer
///   would actually turn into `<a>` / `<img>` tags.
/// - Asset destinations (`.png`, `.jpg`, `.svg`, `.pdf`, …)
///   are skipped: the site generator copies no assets, so it
///   cannot know whether they exist.
/// - Anchor comparison is exact against the anchors from
///   `table_of_contents` (GitHub slug rules). A percent-encoded
///   anchor (`#%E4%BB%8B%E7%BB%8D`) does not match its decoded
///   form and is reported broken; write anchors as they appear
///   in the heading text.
/// - The line number on a broken link is the first source line
///   containing the destination text — the AST carries no line
///   numbers, so this is an approximation, not a parser
///   position.

///|
/// One broken internal link: its destination, the source line
/// it was found on (first line containing the destination), and
/// why it is broken.
pub(all) struct BrokenLink {
  url : String
  line : Int32
  reason : String
}

///|
/// Validation result for one page of a site.
pub(all) struct SitePageReport {
  slug : String
  title : String
  words : Int32
  reading_minutes : Int32
  headings : Int32
  lint_issues : Array[LintIssue]
  broken_links : Array[BrokenLink]
  external_links : Array[String]
  heading_issues : Array[String]
}

///|
/// Validation result for a whole site: one report per page (in
/// site order) plus totals. `ok` is true only when there are no
/// lint issues and no broken internal links anywhere.
pub(all) struct SiteValidationReport {
  pages : Array[SitePageReport]
  total_pages : Int32
  total_words : Int32
  total_lint_issues : Int32
  total_broken_links : Int32
  total_external_links : Int32
  ok : Bool
}

///|
/// Collect every link/image destination in `blocks` (already
/// parsed with the site's options, so GFM autolinks are
/// included). Reference links are resolved through `refs`,
/// because `parse_inline_with_options` gets the same map the
/// renderer uses.
fn collect_block_dests(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  out : Array[String],
) -> Unit {
  for b in blocks {
    match b {
      Heading(_, text) =>
        collect_inline_dests(
          @core.parse_inline_with_options(text, refs, opts, []),
          out,
        )
      Paragraph(text) =>
        collect_inline_dests(
          @core.parse_inline_with_options(text, refs, opts, []),
          out,
        )
      BlockQuote(inner) => collect_block_dests(inner, refs, opts, out)
      List(_, _, items, _) =>
        for item in items {
          collect_block_dests(item, refs, opts, out)
        }
      Table(header, _, rows) => {
        for cell in header {
          collect_inline_dests(
            @core.parse_inline_with_options(cell, refs, opts, []),
            out,
          )
        }
        for row in rows {
          for cell in row {
            collect_inline_dests(
              @core.parse_inline_with_options(cell, refs, opts, []),
              out,
            )
          }
        }
      }
      DefinitionList(terms, defs) => {
        for t in terms {
          collect_inline_dests(
            @core.parse_inline_with_options(t, refs, opts, []),
            out,
          )
        }
        for d in defs {
          collect_inline_dests(
            @core.parse_inline_with_options(d, refs, opts, []),
            out,
          )
        }
      }
      _ => ()
    }
  }
}

///|
/// Collect link/image destinations from inline nodes, recursing
/// into emphasis/strong/strikethrough/sub/superscript.
fn collect_inline_dests(nodes : Array[Inline], out : Array[String]) -> Unit {
  for n in nodes {
    match n {
      Link(children, dest, _) => {
        out.push(dest)
        collect_inline_dests(children, out)
      }
      Image(children, dest, _) => {
        out.push(dest)
        collect_inline_dests(children, out)
      }
      Emph(children) => collect_inline_dests(children, out)
      Strong(children) => collect_inline_dests(children, out)
      Strikethrough(children) => collect_inline_dests(children, out)
      Subscript(children) => collect_inline_dests(children, out)
      Superscript(children) => collect_inline_dests(children, out)
      _ => ()
    }
  }
}

///|
/// First 1-based line of `body` whose text contains `dest`, or
/// 0 when no line contains it (should not happen for a dest
/// taken from the same document).
fn find_dest_line(body : String, dest : String) -> Int32 {
  let mut i = 0
  for line in body.split("\n") {
    if line.to_owned().contains(dest) {
      return i + 1
    }
    i += 1
  }
  0
}

///|
/// True when `dest` names an asset file the site generator does
/// not copy (image, PDF, archive, stylesheet, script).

///|
/// Strip a `?query` suffix from a link path
/// (`guide.md?x=1` → `guide.md`); the query does not change
/// which page a link points at.
fn strip_query(path : String) -> String {
  let mut out = path
  for part in path.split("?") {
    out = part.to_owned()
    break
  }
  out
}

///|
fn is_asset_dest(dest : String) -> Bool {
  // The path part is the segment before the first '#', and
  // before any `?query`.
  let mut path = dest
  for part in dest.split("#") {
    path = part.to_owned()
    break
  }
  path = strip_query(path)
  for
    ext in [
      ".png", ".jpg", ".jpeg", ".gif", ".svg", ".webp", ".ico", ".pdf", ".zip", ".css",
      ".js",
    ] {
    if path.has_suffix(ext) {
      return true
    }
  }
  false
}

///|
/// True when `dest` is an external destination: an absolute URL
/// with a scheme, or an absolute path (not resolvable against
/// the flat generated site).
fn is_external_dest(dest : String) -> Bool {
  dest.has_prefix("http://") ||
  dest.has_prefix("https://") ||
  dest.has_prefix("mailto:") ||
  dest.has_prefix("ftp://") ||
  dest.has_prefix("/") ||
  dest.contains("://")
}

///|
/// Slug of a link path: the last `/`-separated segment, with a
/// trailing `.md` / `.html` stripped. `"guide.md"` → `"guide"`,
/// `"docs/guide.html"` → `"guide"`, `"guide"` → `"guide"`.
fn link_path_slug(path : String) -> String {
  let mut last = ""
  for part in path.split("/") {
    last = part.to_owned()
  }
  if last.has_suffix(".md") {
    last = last[0:last.length() - 3].to_owned()
  } else if last.has_suffix(".html") {
    last = last[0:last.length() - 5].to_owned()
  }
  last
}

///|
/// Split a destination into its path part and its `#anchor`
/// part ("" when there is no anchor).
fn split_dest_anchor(dest : String) -> (String, String) {
  let mut path = dest
  let mut anchor = ""
  let mut first = true
  for part in dest.split("#") {
    if first {
      path = part.to_owned()
      first = false
    } else if anchor == "" {
      anchor = part.to_owned()
    }
  }
  (path, anchor)
}

///|
/// Validate one page against the site's slug set and per-page
/// anchor sets. `anchors_by_slug` maps each slug to its page's
/// TOC anchors.
fn validate_doc_page(
  page : DocPage,
  slugs : Array[String],
  anchors_by_slug : Map[String, Array[String]],
  opts : Options,
) -> SitePageReport {
  let (_, body) = @core.extract_front_matter(page.markdown)
  let analysis = @core.analyze_document_with_options(body, opts)
  let lint_issues = @core.lint_with_options(body, opts)
  let (blocks, refs) = @core.parse_document_with_options(body, opts)
  let dests = []
  collect_block_dests(blocks, refs, opts, dests)
  let own_anchors = match anchors_by_slug.get(page.slug) {
    Some(a) => a
    None => []
  }
  let broken = []
  let external = []
  let seen_dest = Map([])
  for dest in dests {
    if dest == "" {
      continue
    }
    // Deduplicate: the same destination twice is one finding.
    match seen_dest.get(dest) {
      Some(_) => continue
      None => seen_dest.set(dest, true)
    }
    if is_asset_dest(dest) {
      continue
    }
    if is_external_dest(dest) {
      external.push(dest)
      continue
    }
    let (raw_path, anchor) = split_dest_anchor(dest)
    let path = strip_query(raw_path)
    if path == "" {
      // Same-page anchor link.
      if anchor != "" && !own_anchors.contains(anchor) {
        broken.push(BrokenLink::{
          url: dest,
          line: find_dest_line(body, dest),
          reason: "锚点 #" + anchor + " 在本页不存在",
        })
      }
      continue
    }
    let target = link_path_slug(path)
    if !slugs.contains(target) {
      broken.push(BrokenLink::{
        url: dest,
        line: find_dest_line(body, dest),
        reason: "目标页面 " + target + " 不在本站中",
      })
      continue
    }
    if anchor != "" {
      let target_anchors = match anchors_by_slug.get(target) {
        Some(a) => a
        None => []
      }
      if !target_anchors.contains(anchor) {
        broken.push(BrokenLink::{
          url: dest,
          line: find_dest_line(body, dest),
          reason: "目标页面 " + target + " 没有锚点 #" + anchor,
        })
      }
    }
  }
  SitePageReport::{
    slug: page.slug,
    title: doc_page_title(page),
    words: analysis.words,
    reading_minutes: analysis.reading_minutes,
    headings: analysis.headings,
    lint_issues,
    broken_links: broken,
    external_links: external,
    heading_issues: analysis.issues,
  }
}

///|
/// Validate every page of a site (in site order, duplicates
/// dropped by `sort_doc_pages`, same as `generate_doc_site`).
pub fn validate_doc_site(
  pages : Array[DocPage],
  config : DocSiteConfig,
) -> SiteValidationReport {
  let pages = sort_doc_pages(pages)
  let opts = doc_site_options(config)
  let slugs = []
  for p in pages {
    slugs.push(p.slug)
  }
  let anchors_by_slug = Map([])
  for p in pages {
    let (_, body) = @core.extract_front_matter(p.markdown)
    let anchors = []
    for e in @core.table_of_contents(body) {
      anchors.push(e.anchor)
    }
    anchors_by_slug.set(p.slug, anchors)
  }
  let reports = []
  let mut total_words = 0
  let mut total_lint = 0
  let mut total_broken = 0
  let mut total_external = 0
  for p in pages {
    let r = validate_doc_page(p, slugs, anchors_by_slug, opts)
    total_words += r.words
    total_lint += r.lint_issues.length()
    total_broken += r.broken_links.length()
    total_external += r.external_links.length()
    reports.push(r)
  }
  SiteValidationReport::{
    pages: reports,
    total_pages: reports.length(),
    total_words,
    total_lint_issues: total_lint,
    total_broken_links: total_broken,
    total_external_links: total_external,
    ok: total_lint == 0 && total_broken == 0,
  }
}

///|
/// Escape a string for the JSON report (same rules as the
/// other JSON builders in this codebase).
fn site_report_json_escape(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    if c == '"' {
      sb.write_string("\\\"")
    } else if c == '\\' {
      sb.write_string("\\\\")
    } else if c == '\n' {
      sb.write_string("\\n")
    } else if c == '\r' {
      sb.write_string("\\r")
    } else if c == '\t' {
      sb.write_string("\\t")
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// The validation report as Markdown: a summary line, a
/// per-page table, then every finding with its page, line and
/// rule. A clean site says so explicitly instead of printing
/// an empty section.
pub fn site_validation_report_md(report : SiteValidationReport) -> String {
  let verdict = if report.ok {
    "通过"
  } else {
    "未通过，见下方问题清单"
  }
  let sb = StringBuilder()
  sb.write_string("# 文档站校验报告\n\n")
  sb.write_string(
    "- 页面：" +
    report.total_pages.to_string() +
    " · 总字数：" +
    report.total_words.to_string() +
    " · Lint 问题：" +
    report.total_lint_issues.to_string() +
    " · 断链：" +
    report.total_broken_links.to_string() +
    " · 外链（未联网校验）：" +
    report.total_external_links.to_string() +
    "\n- 结论：" +
    verdict +
    "\n\n## 页面总览\n\n" +
    "| 页面 | 标题 | 字数 | 阅读 | Lint | 断链 | 外链 |\n" +
    "| --- | --- | --- | --- | --- | --- | --- |\n",
  )
  for p in report.pages {
    sb.write_string(
      "| `" +
      p.slug +
      "` | " +
      p.title +
      " | " +
      p.words.to_string() +
      " | 约 " +
      p.reading_minutes.to_string() +
      " 分钟 | " +
      p.lint_issues.length().to_string() +
      " | " +
      p.broken_links.length().to_string() +
      " | " +
      p.external_links.length().to_string() +
      " |\n",
    )
  }
  sb.write_string("\n## 问题清单\n\n")
  let mut any = false
  for p in report.pages {
    for issue in p.lint_issues {
      any = true
      sb.write_string(
        "- `" +
        p.slug +
        "` 第 " +
        issue.line.to_string() +
        " 行：[" +
        issue.rule +
        "] " +
        issue.message +
        "\n",
      )
    }
    for issue in p.heading_issues {
      any = true
      sb.write_string("- `" + p.slug + "`：标题结构：" + issue + "\n")
    }
    for b in p.broken_links {
      any = true
      sb.write_string(
        "- `" +
        p.slug +
        "` 第 " +
        b.line.to_string() +
        " 行：断链 `" +
        b.url +
        "`（" +
        b.reason +
        "）\n",
      )
    }
  }
  if !any {
    sb.write_string("未发现问题。\n")
  }
  sb.to_string()
}

///|
/// The validation report as JSON: totals plus one object per
/// page (slug, title, words, reading minutes, lint issues with
/// line/rule/message, broken links with line/url/reason,
/// external links). Keys are sorted by construction, so the
/// output is deterministic.
pub fn site_validation_report_json(report : SiteValidationReport) -> String {
  let ok_text = if report.ok { "true" } else { "false" }
  let sb = StringBuilder()
  sb.write_string(
    "{\"broken_links\":" +
    report.total_broken_links.to_string() +
    ",\"external_links\":" +
    report.total_external_links.to_string() +
    ",\"lint_issues\":" +
    report.total_lint_issues.to_string() +
    ",\"ok\":" +
    ok_text +
    ",\"pages\":[",
  )
  let mut first_page = true
  for p in report.pages {
    if !first_page {
      sb.write_string(",")
    }
    first_page = false
    sb.write_string("{\"broken_links\":[")
    let mut first = true
    for b in p.broken_links {
      if !first {
        sb.write_string(",")
      }
      first = false
      sb.write_string(
        "{\"line\":" +
        b.line.to_string() +
        ",\"reason\":\"" +
        site_report_json_escape(b.reason) +
        "\",\"url\":\"" +
        site_report_json_escape(b.url) +
        "\"}",
      )
    }
    sb.write_string("],\"external_links\":[")
    first = true
    for url in p.external_links {
      if !first {
        sb.write_string(",")
      }
      first = false
      sb.write_string("\"" + site_report_json_escape(url) + "\"")
    }
    sb.write_string(
      "],\"headings\":" + p.headings.to_string() + ",\"lint_issues\":[",
    )
    first = true
    for issue in p.lint_issues {
      if !first {
        sb.write_string(",")
      }
      first = false
      sb.write_string(
        "{\"line\":" +
        issue.line.to_string() +
        ",\"message\":\"" +
        site_report_json_escape(issue.message) +
        "\",\"rule\":\"" +
        site_report_json_escape(issue.rule) +
        "\"}",
      )
    }
    sb.write_string(
      "],\"reading_minutes\":" +
      p.reading_minutes.to_string() +
      ",\"slug\":\"" +
      site_report_json_escape(p.slug) +
      "\",\"title\":\"" +
      site_report_json_escape(p.title) +
      "\",\"words\":" +
      p.words.to_string() +
      "}",
    )
  }
  sb.write_string(
    "],\"total_pages\":" +
    report.total_pages.to_string() +
    ",\"total_words\":" +
    report.total_words.to_string() +
    "}",
  )
  sb.to_string()
}

///|
/// A documentation-site manifest: the site title plus its
/// pages. This is the input format of the one-click workflow
/// (`scripts/moonmark-docs.sh` builds one from a directory of
/// `.md` files; `examples/docs-workflow/` consumes it):
///
/// ```json
/// {"title": "我的文档", "pages": [
///   {"slug": "intro", "section": "入门", "order": 1,
///    "markdown": "# 介绍\n\n……\n"},
///   {"slug": "api", "section": "参考",
///    "markdown": "# API\n\n……\n"}
/// ]}
/// ```
///
/// Optional site fields: `base_url` (string, sitemap base),
/// `gfm` / `highlight` / `definition_lists` / `subscript` /
/// `superscript` / `footer` (booleans; `footer` defaults
/// to true and controls the "Powered by moonmark" link),
/// and `nav` (array of slugs giving
/// the sidebar order; listed pages sort first in that order).
/// `title` is optional (default ""); `section` is optional
/// (default "文档"); `order` is optional (default: the page's
/// position in the list, 1-based). `slug` and `markdown` are
/// required; `slug` must be non-empty. Unknown fields are
/// ignored, so a manifest can carry extra metadata.
pub(all) struct SiteManifest {
  title : String
  pages : Array[DocPage]
  // Full site configuration carried by the manifest: render
  // options and base URL come from the optional manifest
  // fields (`base_url`, `gfm`, `highlight`,
  // `definition_lists`, `subscript`, `superscript`), so a
  // `site.toml` next to the Markdown sources can drive the
  // whole build. Defaults match `doc_site_config`.
  config : DocSiteConfig
}

///|
/// Read an integer field of a manifest page: a JSON integer
/// that fits in `Int32`, nothing else.
fn manifest_order(v : JsonValue) -> Int32? {
  match v {
    Int(n) => Some(n.to_int())
    _ => None
  }
}

///|
/// Parse a site manifest (see `SiteManifest`). Returns
/// `Err(message)` in Chinese when the JSON is malformed, the
/// top level is not an object, `pages` is missing or not an
/// array, or a page is missing its `slug` / `markdown` or has
/// an empty slug / a non-integer `order`.
pub fn parse_site_manifest(json : String) -> Result[SiteManifest, String] {
  let value = match @config.json_parse(json) {
    Ok(v) => v
    Err(msg) => return Err("清单不是合法 JSON：" + msg)
  }
  let obj = match value {
    Object(m) => m
    _ => return Err("清单顶层必须是对象")
  }
  let title = match obj.get("title") {
    Some(String(t)) => t
    Some(_) => return Err("清单的 title 必须是字符串")
    None => ""
  }
  let pages_value = match obj.get("pages") {
    Some(v) => v
    None => return Err("清单缺少 pages")
  }
  let page_list = match pages_value {
    Array(items) => items
    _ => return Err("清单的 pages 必须是数组")
  }
  let pages = []
  let mut pos = 0
  for item in page_list {
    pos += 1
    let page_obj = match item {
      Object(m) => m
      _ => return Err("清单第 " + pos.to_string() + " 页不是对象")
    }
    let slug = match page_obj.get("slug") {
      Some(String(s)) => s
      _ => return Err("清单第 " + pos.to_string() + " 页缺少 slug")
    }
    if slug == "" {
      return Err("清单第 " + pos.to_string() + " 页的 slug 为空")
    }
    let markdown = match page_obj.get("markdown") {
      Some(String(s)) => s
      _ => return Err("清单第 " + pos.to_string() + " 页缺少 markdown")
    }
    let section = match page_obj.get("section") {
      Some(String(s)) => s
      Some(_) =>
        return Err(
          "清单第 " + pos.to_string() + " 页的 section 必须是字符串",
        )
      None => "文档"
    }
    let order = match page_obj.get("order") {
      Some(v) =>
        match manifest_order(v) {
          Some(n) => n
          None =>
            return Err(
              "清单第 " + pos.to_string() + " 页的 order 必须是整数",
            )
        }
      None => pos
    }
    pages.push(DocPage::{ slug, section, order, markdown, })
  }
  let base_url = match obj.get("base_url") {
    Some(String(u)) => u
    Some(_) => return Err("清单的 base_url 必须是字符串")
    None => ""
  }
  fn bool_field(
    obj : Map[String, JsonValue],
    key : String,
    default : Bool,
  ) -> Result[Bool, String] {
    match obj.get(key) {
      Some(Bool(b)) => Ok(b)
      Some(_) => Err("清单的 " + key + " 必须是布尔值")
      None => Ok(default)
    }
  }
  let gfm = match bool_field(obj, "gfm", true) {
    Ok(b) => b
    Err(msg) => return Err(msg)
  }
  let highlight = match bool_field(obj, "highlight", false) {
    Ok(b) => b
    Err(msg) => return Err(msg)
  }
  let definition_lists = match bool_field(obj, "definition_lists", false) {
    Ok(b) => b
    Err(msg) => return Err(msg)
  }
  let subscript = match bool_field(obj, "subscript", false) {
    Ok(b) => b
    Err(msg) => return Err(msg)
  }
  let superscript = match bool_field(obj, "superscript", false) {
    Ok(b) => b
    Err(msg) => return Err(msg)
  }
  let footer = match bool_field(obj, "footer", true) {
    Ok(b) => b
    Err(msg) => return Err(msg)
  }
  // `nav`: explicit sidebar order by slug. Listed pages move
  // to the front in nav sequence (so section grouping follows
  // the nav too) and get order 1..n; unlisted pages keep
  // their own order after them.
  let mut ordered_pages = pages
  match obj.get("nav") {
    Some(Array(items)) => {
      let front = []
      let mut nav_pos = 0
      for item in items {
        nav_pos += 1
        match item {
          String(slug) =>
            for page in pages {
              if page.slug == slug {
                front.push(DocPage::{
                  slug: page.slug,
                  section: page.section,
                  order: nav_pos - 1000,
                  markdown: page.markdown,
                })
              }
            }
          _ => return Err("清单的 nav 必须是字符串数组")
        }
      }
      let rest = []
      for page in pages {
        let mut listed = false
        for item in items {
          match item {
            String(slug) => if slug == page.slug { listed = true }
            _ => ()
          }
        }
        if !listed {
          rest.push(page)
        }
      }
      ordered_pages = front + rest
    }
    Some(_) => return Err("清单的 nav 必须是字符串数组")
    None => ()
  }
  let config = DocSiteConfig::{
    title,
    base_url,
    gfm,
    highlight,
    definition_lists,
    subscript,
    superscript,
    footer,
  }
  Ok(SiteManifest::{ title, pages: ordered_pages, config, })
}

///|
/// Generate the whole site and append the validation report:
/// the usual files from `generate_doc_site` plus
/// `validation-report.md` and `validation-report.json`.
pub fn generate_doc_site_with_validation(
  pages : Array[DocPage],
  config : DocSiteConfig,
) -> Array[(String, String)] {
  let files = generate_doc_site(pages, config)
  let report = validate_doc_site(pages, config)
  files.push(("validation-report.md", site_validation_report_md(report)))
  files.push(("validation-report.json", site_validation_report_json(report)))
  files
}
