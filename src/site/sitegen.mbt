///|
/// Documentation-site generator: a downstream tool built on
/// moonmark as a library. It turns in-memory Markdown pages
/// into a small static site — one HTML page per document, a
/// home page, a client-side search page, a search index and a
/// sitemap — with no file IO of its own, so it is testable and
/// reusable from any MoonBit project. A CLI wrapper that prints
/// the generated files lives in `examples/docs-site/`; the
/// shell wrapper `scripts/moonmark-site.sh` writes the older,
/// simpler `render_site` output to disk.
///
/// ```moonbit
/// let pages = [
///   DocPage::{ slug: "intro", section: "入门", order: 1,
///              markdown: "# 介绍\n\n欢迎。\n" },
///   DocPage::{ slug: "api", section: "参考", order: 1,
///              markdown: "# API\n\n……\n" },
/// ]
/// let files = generate_doc_site(pages, doc_site_config("我的文档", ""))
/// // files: index.html, intro.html, api.html, search.html,
/// //        search-index.json, sitemap.xml
/// ```

///|
/// One documentation page: its URL slug (without `.html`),
/// the section it belongs to in the sidebar, its order inside
/// that section, and its Markdown source. The page title comes
/// from front matter (`title:`), else the first `# ` heading,
/// else the slug.
pub(all) struct DocPage {
  slug : String
  section : String
  order : Int32
  markdown : String
}

///|
/// Site configuration: the site title shown on every page,
/// the base URL used in the sitemap (empty means relative
/// URLs), and the render options (GFM on by default, so
/// tables and task lists work in docs; highlighting off).
pub(all) struct DocSiteConfig {
  title : String
  base_url : String
  gfm : Bool
  highlight : Bool
  // Extra (non-GFM) extensions for the site's pages: definition
  // lists, subscript and superscript (see `Options`).
  definition_lists : Bool
  subscript : Bool
  superscript : Bool
  // Show the "Powered by moonmark" footer link on every page
  // (default on; set false in site.toml to remove it).
  footer : Bool
}

///|
/// Default configuration: GFM on, highlighting and extra
/// extensions off.
pub fn doc_site_config(title : String, base_url : String) -> DocSiteConfig {
  DocSiteConfig::{
    title,
    base_url,
    gfm: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    footer: true,
  }
}

///|
/// Options for the site's page rendering.
fn doc_site_options(config : DocSiteConfig) -> Options {
  let mut opts = if config.gfm {
    @core.gfm_options()
  } else {
    @core.commonmark_options()
  }
  if config.definition_lists {
    opts = @core.with_definition_lists(opts)
  }
  if config.subscript {
    opts = @core.with_subscript(opts)
  }
  if config.superscript {
    opts = @core.with_superscript(opts)
  }
  if config.highlight {
    opts = @core.with_highlight(opts)
  }
  opts
}

///|
/// Title of one page: front-matter `title`, else the first
/// `# ` heading, else the slug.
pub fn doc_page_title(page : DocPage) -> String {
  let (fm, body) = @core.extract_front_matter(page.markdown)
  match fm.get("title") {
    Some(t) => t
    None =>
      match @core.first_heading(body) {
        Some(h) => h
        None => page.slug
      }
  }
}

///|
/// Pages in site order: sections in first-seen order, pages
/// inside a section by `order`, then by slug. The first page
/// with a given slug wins; later duplicates are dropped.
pub fn sort_doc_pages(pages : Array[DocPage]) -> Array[DocPage] {
  let seen = []
  let deduped = []
  for page in pages {
    if !seen.contains(page.slug) {
      seen.push(page.slug)
      deduped.push(page)
    }
  }
  let sections = []
  for page in deduped {
    if !sections.contains(page.section) {
      sections.push(page.section)
    }
  }
  let out = []
  for section in sections {
    let group = []
    for page in deduped {
      if page.section == section {
        group.push(page)
      }
    }
    // Insertion sort by (order, slug).
    let mut i = 1
    while i < group.length() {
      let cur = group[i]
      let mut j = i - 1
      while j >= 0 &&
            (
              group[j].order > cur.order ||
              (group[j].order == cur.order && group[j].slug > cur.slug)
            ) {
        group[j + 1] = group[j]
        j -= 1
      }
      group[j + 1] = cur
      i += 1
    }
    for page in group {
      out.push(page)
    }
  }
  out
}

///|
/// Sections of `pages` in first-seen order (after sorting).
fn doc_sections(pages : Array[DocPage]) -> Array[String] {
  let sections = []
  for page in pages {
    if !sections.contains(page.section) {
      sections.push(page.section)
    }
  }
  sections
}

///|
/// A page's Markdown without its front-matter block (the
/// front matter is metadata, never page content: it must not
/// leak into excerpts, search text or reading times).
fn doc_body(page : DocPage) -> String {
  let (_, body) = @core.extract_front_matter(page.markdown)
  body
}

///|
/// One-line excerpt of a page: plain text with newlines folded
/// to spaces, cut to `max_chars` characters (with "…" when cut).
fn doc_excerpt(page : DocPage, opts : Options, max_chars : Int32) -> String {
  let plain = @core.to_plain_text_with_options(doc_body(page), opts)
  let chars = plain.to_array()
  let sb = StringBuilder()
  let mut prev_space = true
  let mut n = 0
  let mut i = 0
  while i < chars.length() && n < max_chars {
    let c = if chars[i] == '\n' { ' ' } else { chars[i] }
    if c == ' ' || c == '\t' {
      if !prev_space {
        sb.write_char(' ')
        n += 1
      }
      prev_space = true
    } else {
      sb.write_char(c)
      n += 1
      prev_space = false
    }
    i += 1
  }
  let out = sb.to_string().trim_end().to_owned()
  if i < chars.length() {
    out + "…"
  } else {
    out
  }
}

///|
/// Add `id` attributes to the headings of `html`, in document
/// order, using the anchors from `table_of_contents` (same
/// slug rules, so the page TOC links land on the headings).
/// The renderer emits bare `<h1>` … `<h6>` tags, so a plain
/// scan for those exact tags is enough.
fn add_heading_ids(html : String, entries : Array[TocEntry]) -> String {
  if entries.length() == 0 {
    return html
  }
  let chars = html.to_array()
  let sb = StringBuilder()
  let mut e = 0
  let mut i = 0
  while i < chars.length() {
    if e < entries.length() &&
      i + 3 < chars.length() &&
      chars[i] == '<' &&
      chars[i + 1] == 'h' &&
      chars[i + 2].to_int() >= '1'.to_int() &&
      chars[i + 2].to_int() <= '6'.to_int() &&
      chars[i + 3] == '>' &&
      chars[i + 2].to_int() - '0'.to_int() == entries[e].level {
      sb.write_string(
        "<h" +
        entries[e].level.to_string() +
        " id=\"" +
        entries[e].anchor +
        "\">",
      )
      e += 1
      i += 4
    } else {
      sb.write_char(chars[i])
      i += 1
    }
  }
  sb.to_string()
}

///|
/// Shared stylesheet for the generated site: sidebar layout,
/// readable type, active-page highlight, tables and code.
fn doc_site_css() -> String {
  "body{font-family:system-ui,sans-serif;margin:0;line-height:1.6;" +
  "color:#1a1a1a}.layout{display:flex;min-height:100vh}" +
  "nav.sidebar{width:240px;flex-shrink:0;background:#f6f6f6;" +
  "padding:20px 16px;border-right:1px solid #ddd}" +
  "nav.sidebar .site-title{font-weight:700;font-size:17px;margin:0 0 12px}" +
  "nav.sidebar .site-title a{color:inherit;text-decoration:none;padding:0}" +
  "nav.sidebar .search-link{margin-top:16px}" +
  "nav.sidebar h2{font-size:13px;text-transform:uppercase;" +
  "letter-spacing:.05em;color:#666;margin:20px 0 6px}" +
  "nav.sidebar h2:first-child{margin-top:0}" +
  "nav.sidebar ul{list-style:none;margin:0;padding:0}" +
  "nav.sidebar a{display:block;padding:4px 8px;border-radius:6px;" +
  "color:#1a1a1a;text-decoration:none}" +
  "nav.sidebar a.active{background:#5b4bd6;color:#fff}" +
  "main{flex:1;max-width:760px;padding:24px 32px}" +
  "main a{color:#5b4bd6}.prevnext{display:flex;" +
  "justify-content:space-between;margin-top:32px;" +
  "border-top:1px solid #ddd;padding-top:16px}" +
  "pre{background:#8882;padding:12px;border-radius:8px;overflow-x:auto}" +
  "code{background:#8882;padding:1px 5px;border-radius:4px}" +
  "pre code{background:none;padding:0}" +
  "blockquote{border-left:3px solid #888;margin-left:0;" +
  "padding-left:12px;color:#666}" +
  "img{max-width:100%}table{border-collapse:collapse;display:block;overflow-x:auto}" +
  ".site-footer{margin-top:40px;border-top:1px solid #ddd;padding-top:12px;" +
  "font-size:13px;color:#666}.site-footer a{color:#666}" +
  "main h1{font-size:2rem;line-height:1.25}main h2{font-size:1.45rem;margin-top:1.6em}" +
  "main h3{font-size:1.15rem}" +
  "th,td{border:1px solid #888;padding:6px 12px}" +
  "@media (max-width:700px){.layout{flex-direction:column}" +
  "nav.sidebar{width:auto;border-right:none;border-bottom:1px solid #ddd}" +
  "main{padding:16px}}"
}

///|
/// Sidebar navigation for the site. The current page's link
/// gets class `active`; pages are grouped under their section
/// headings, in site order.
fn doc_site_nav(
  config : DocSiteConfig,
  pages : Array[DocPage],
  current : String,
) -> String {
  let sb = StringBuilder()
  sb.write_string("<nav class=\"sidebar\">\n")
  if config.title != "" {
    sb.write_string(
      "<p class=\"site-title\"><a href=\"index.html\">" +
      @core.escape_text_str(config.title) +
      "</a></p>\n",
    )
  }
  for section in doc_sections(pages) {
    sb.write_string("<h2>" + @core.escape_text_str(section) + "</h2>\n<ul>\n")
    for page in pages {
      if page.section == section {
        let cls = if page.slug == current { " class=\"active\"" } else { "" }
        sb.write_string(
          "<li><a href=\"" +
          @core.escape_text_str(page.slug) +
          ".html\"" +
          cls +
          ">" +
          @core.escape_text_str(doc_page_title(page)) +
          "</a></li>\n",
        )
      }
    }
    sb.write_string("</ul>\n")
  }
  let search_cls = if current == "search" { " class=\"active\"" } else { "" }
  sb.write_string(
    "<p class=\"search-link\"><a href=\"search.html\"" +
    search_cls +
    ">搜索文档</a></p>\n",
  )
  sb.write_string("</nav>\n")
  sb.to_string()
}

///|
/// Previous / next page links for `page` inside `pages`
/// (site order). The first page has no previous link, the
/// last page has no next link.
fn doc_prev_next(pages : Array[DocPage], page : DocPage) -> String {
  let mut idx = -1
  let mut i = 0
  while i < pages.length() {
    if pages[i].slug == page.slug {
      idx = i
    }
    i += 1
  }
  if idx < 0 {
    return ""
  }
  let sb = StringBuilder()
  sb.write_string("<div class=\"prevnext\">\n")
  if idx > 0 {
    sb.write_string(
      "<a href=\"" +
      @core.escape_text_str(pages[idx - 1].slug) +
      ".html\">← " +
      @core.escape_text_str(doc_page_title(pages[idx - 1])) +
      "</a>\n",
    )
  } else {
    sb.write_string("<span></span>\n")
  }
  if idx + 1 < pages.length() {
    sb.write_string(
      "<a href=\"" +
      @core.escape_text_str(pages[idx + 1].slug) +
      ".html\">" +
      @core.escape_text_str(doc_page_title(pages[idx + 1])) +
      " →</a>\n",
    )
  }
  sb.write_string("</div>\n")
  sb.to_string()
}

///|
/// Wrap `body` in the site's HTML shell (sidebar + main).
fn doc_site_page_shell(
  config : DocSiteConfig,
  pages : Array[DocPage],
  current : String,
  title : String,
  body : String,
) -> String {
  "<!DOCTYPE html>\n<html lang=\"zh-CN\">\n<head>\n<meta charset=\"utf-8\">\n" +
  "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n" +
  "<title>" +
  @core.escape_text_str(title) +
  " — " +
  @core.escape_text_str(config.title) +
  "</title>\n<style>" +
  doc_site_css() +
  "</style>\n</head>\n<body>\n<div class=\"layout\">\n" +
  doc_site_nav(config, pages, current) +
  "<main>\n" +
  body +
  (if config.footer {
    "<footer class=\"site-footer\">Powered by " +
    "<a href=\"https://github.com/yuxuan-fan/moonmark\">moonmark</a>" +
    "</footer>\n"
  } else {
    ""
  }) +
  "</main>\n</div>\n</body>\n</html>\n"
}

///|
/// The search index as JSON: one object per page with its slug,
/// title, heading texts and a plain-text excerpt.
pub fn doc_search_index_json(
  pages : Array[DocPage],
  config : DocSiteConfig,
) -> String {
  let opts = doc_site_options(config)
  let sb = StringBuilder()
  sb.write_string("[")
  let mut first = true
  for page in pages {
    if !first {
      sb.write_string(",")
    }
    first = false
    sb.write_string(
      "{\"slug\":\"" +
      @internal.json_escape(page.slug) +
      "\",\"title\":\"" +
      @internal.json_escape(doc_page_title(page)) +
      "\",\"headings\":[",
    )
    let mut hfirst = true
    // Headings come from the body, not the raw page: the
    // front-matter `title:` line would otherwise be read as a
    // setext heading (a paragraph line followed by `---`).
    for entry in @core.table_of_contents(doc_body(page)) {
      if !hfirst {
        sb.write_string(",")
      }
      hfirst = false
      sb.write_string("\"" + @internal.json_escape(entry.text) + "\"")
    }
    sb.write_string(
      "],\"text\":\"" +
      @internal.json_escape(doc_excerpt(page, opts, 200)) +
      "\"}",
    )
  }
  sb.write_string("]")
  sb.to_string()
}

///|
/// The search page: a standalone HTML page with the search
/// index embedded, so searching works offline with no server.
/// Typing filters pages by title, headings and excerpt text.
fn doc_search_page(config : DocSiteConfig, pages : Array[DocPage]) -> String {
  let index = doc_search_index_json(pages, config)
  let body = "<h1>搜索</h1>\n" +
    "<p><input id=\"q\" type=\"search\" placeholder=\"输入关键词搜索文档…\" " +
    "style=\"width:100%;padding:10px;font-size:16px\" autofocus></p>\n" +
    "<ul id=\"results\"></ul>\n" +
    "<script>\nvar INDEX = " +
    index +
    ";\nvar q = document.getElementById('q');\n" +
    "var out = document.getElementById('results');\n" +
    "function render() {\n" +
    "  var needle = q.value.trim().toLowerCase();\n" +
    "  var html = '';\n" +
    "  INDEX.forEach(function (page) {\n" +
    "    var hay = (page.title + ' ' + page.headings.join(' ') + ' ' + page.text).toLowerCase();\n" +
    "    if (!needle || hay.indexOf(needle) >= 0) {\n" +
    "      html += '<li><a href=\"' + page.slug + '.html\">' + page.title + '</a> — ' + page.text + '</li>';\n" +
    "    }\n" +
    "  });\n" +
    "  out.innerHTML = html || '<li>没有找到匹配的页面。</li>';\n" +
    "}\n" +
    "q.addEventListener('input', render);\nrender();\n</script>\n"
  doc_site_page_shell(
    config,
    pages,
    "search",
    config.title + " · 搜索",
    body,
  )
}

///|
/// The sitemap: one `<url>` per page (plus the home page),
/// with the configured base URL, or relative URLs when the
/// base URL is empty.
fn doc_sitemap(pages : Array[DocPage], config : DocSiteConfig) -> String {
  // Strip one trailing slash from the base URL (if any), so it
  // is never doubled in the locations below.
  let base_chars = config.base_url.to_array()
  let base = if base_chars.length() > 0 &&
    base_chars[base_chars.length() - 1] == '/' {
    @internal.chars_to_string(
      @internal.sub_chars(base_chars, 0, base_chars.length() - 1),
    )
  } else {
    config.base_url
  }
  let prefix = if base == "" { "" } else { base + "/" }
  let sb = StringBuilder()
  sb.write_string(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
    "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n" +
    "<url><loc>" +
    prefix +
    "index.html</loc></url>\n",
  )
  for page in pages {
    sb.write_string(
      "<url><loc>" +
      prefix +
      @core.escape_text_str(page.slug) +
      ".html</loc></url>\n",
    )
  }
  sb.write_string("</urlset>\n")
  sb.to_string()
}

///|
/// Generate the whole site. Returns (path, content) pairs:
/// `index.html`, one `<slug>.html` per page, `search.html`,
/// `search-index.json` and `sitemap.xml`. Paths are relative;
/// a caller writes each pair to disk (see
/// `examples/docs-site/`).
pub fn generate_doc_site(
  pages : Array[DocPage],
  config : DocSiteConfig,
) -> Array[(String, String)] {
  let pages = sort_doc_pages(pages)
  let opts = doc_site_options(config)
  let out = []
  // Home page: sections with their pages, excerpts and
  // reading times.
  let home = StringBuilder()
  home.write_string("<h1>" + @core.escape_text_str(config.title) + "</h1>\n")
  if pages.length() == 0 {
    home.write_string("<p>暂无页面。</p>\n")
  }
  for section in doc_sections(pages) {
    home.write_string("<h2>" + @core.escape_text_str(section) + "</h2>\n<ul>\n")
    for page in pages {
      if page.section == section {
        let mins = @core.analyze_document_with_options(doc_body(page), opts).reading_minutes
        home.write_string(
          "<li><a href=\"" +
          @core.escape_text_str(page.slug) +
          ".html\">" +
          @core.escape_text_str(doc_page_title(page)) +
          "</a> — 约 " +
          mins.to_string() +
          " 分钟 · " +
          @core.escape_text_str(doc_excerpt(page, opts, 120)) +
          "</li>\n",
        )
      }
    }
    home.write_string("</ul>\n")
  }
  home.write_string("<p><a href=\"search.html\">搜索文档 →</a></p>\n")
  out.push(
    (
      "index.html",
      doc_site_page_shell(config, pages, "", config.title, home.to_string()),
    ),
  )
  // One page per document, with sidebar, page TOC and
  // previous/next links.
  for page in pages {
    let (fm, body_md) = @core.extract_front_matter(page.markdown)
    ignore(fm)
    let entries = @core.table_of_contents(body_md)
    let body_html = add_heading_ids(
      @core.render_with_options(body_md, opts),
      entries,
    )
    let toc_html = if entries.length() == 0 {
      ""
    } else {
      "<aside>\n<h2>本页目录</h2>\n" +
      @core.render_toc(entries) +
      "</aside>\n"
    }
    let body = toc_html + body_html + doc_prev_next(pages, page)
    out.push(
      (
        page.slug + ".html",
        doc_site_page_shell(
          config,
          pages,
          page.slug,
          doc_page_title(page),
          body,
        ),
      ),
    )
  }
  out.push(("search.html", doc_search_page(config, pages)))
  out.push(("search-index.json", doc_search_index_json(pages, config)))
  out.push(("sitemap.xml", doc_sitemap(pages, config)))
  out
}
