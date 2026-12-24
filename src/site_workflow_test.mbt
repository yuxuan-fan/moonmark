///|
/// Tests: the one-click documentation-site workflow —
/// site validation report (lint + internal-link + heading
/// checks per page, Markdown + JSON report), a JSON manifest
/// for building a site from a Markdown file collection, and
/// `generate_doc_site_with_validation` (site files plus the
/// validation report). Plus a regression pin for the
/// re-verified JSONTestSuite case below.
///
/// Run `moon test` to execute.

///|
/// Two-page fixture for the site-validation tests: `intro`
/// links to `guide` by file name and by anchor; `guide` has
/// two headings so anchor checks have something to hit.
fn site_workflow_pages() -> Array[@moonmark.DocPage] {
  [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n见[指南](guide.md)和[安装](guide.md#安装)。\n",
    },
    @moonmark.DocPage::{
      slug: "guide",
      section: "入门",
      order: 2,
      markdown: "# 指南\n\n## 安装\n\n按步骤安装。\n",
    },
  ]
}

///|
fn site_workflow_config() -> @moonmark.DocSiteConfig {
  @moonmark.doc_site_config("测试站", "")
}

///|
test "site_workflow  clean site validates ok with no findings" {
  let report = @moonmark.validate_doc_site(
    site_workflow_pages(),
    site_workflow_config(),
  )
  assert_true(report.ok)
  assert_eq(report.total_pages, 2)
  assert_eq(report.total_broken_links, 0)
  assert_eq(report.total_lint_issues, 0)
  assert_eq(report.pages[0].title, "介绍")
  assert_true(report.pages[0].words > 0)
  let md = @moonmark.site_validation_report_md(report)
  assert_true(md.contains("# 文档站校验报告"))
  assert_true(md.contains("结论：通过"))
  assert_true(md.contains("未发现问题。"))
  let json = @moonmark.site_validation_report_json(report)
  match @moonmark.json_parse(json) {
    Ok(@moonmark.JsonValue::Object(m)) => {
      match m.get("ok") {
        Some(@moonmark.JsonValue::Bool(true)) => ()
        _ => assert_true(false)
      }
      match m.get("total_pages") {
        Some(@moonmark.JsonValue::Int(2)) => ()
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
}

///|
test "site_workflow  link to a missing page is broken" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n见[失踪页](missing.md)。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(!report.ok)
  assert_eq(report.total_broken_links, 1)
  assert_eq(report.pages[0].broken_links[0].url, "missing.md")
  assert_eq(report.pages[0].broken_links[0].line, 3)
  assert_true(
    report.pages[0].broken_links[0].reason.contains("不在本站中"),
  )
  assert_true(
    @moonmark.site_validation_report_md(report).contains("结论：未通过"),
  )
}

///|
test "site_workflow  missing anchors are broken, on the page and cross-page" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[本页锚](#不存在)[指南锚](guide.md#也不存在)。\n",
    },
    @moonmark.DocPage::{
      slug: "guide",
      section: "入门",
      order: 2,
      markdown: "# 指南\n\n## 安装\n\n按步骤安装。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_eq(report.total_broken_links, 2)
  assert_true(
    report.pages[0].broken_links[0].reason.contains("在本页不存在"),
  )
  assert_true(report.pages[0].broken_links[1].reason.contains("没有锚点"))
}

///|
test "site_workflow  external links are listed, not broken" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n见[官网](https://example.com)和[邮件](mailto:a@example.com)。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
  assert_eq(report.total_external_links, 2)
  assert_eq(report.total_broken_links, 0)
}

///|
test "site_workflow  asset destinations are skipped" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n![图](pic.png)\n\n[手册](doc.pdf)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
  assert_eq(report.total_broken_links, 0)
  assert_eq(report.total_external_links, 0)
}

///|
test "site_workflow  reference-style internal links resolve through defs" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n见[指南][g]和[失踪][m]。\n\n[g]: guide.md\n[m]: missing.md\n",
    },
    @moonmark.DocPage::{
      slug: "guide",
      section: "入门",
      order: 2,
      markdown: "# 指南\n\n内容。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_eq(report.total_broken_links, 1)
  assert_eq(report.pages[0].broken_links[0].url, "missing.md")
}

///|
test "site_workflow  lint issues and heading jumps surface in the report" {
  let pages = [
    @moonmark.DocPage::{
      slug: "bad",
      section: "入门",
      order: 1,
      markdown: "# 标题\n\n[空链接]()\n\n### 跳级标题\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(!report.ok)
  assert_true(report.total_lint_issues >= 1)
  assert_true(report.pages[0].heading_issues.length() >= 1)
  let md = @moonmark.site_validation_report_md(report)
  assert_true(md.contains("empty-link"))
  assert_true(md.contains("标题结构"))
}

///|
test "site_workflow  empty site validates ok, duplicate slugs dedup" {
  let empty = @moonmark.validate_doc_site([], site_workflow_config())
  assert_true(empty.ok)
  assert_eq(empty.total_pages, 0)
  assert_true(
    @moonmark.site_validation_report_md(empty).contains("未发现问题。"),
  )
  let dup = [
    @moonmark.DocPage::{
      slug: "same",
      section: "入门",
      order: 1,
      markdown: "# 一\n",
    },
    @moonmark.DocPage::{
      slug: "same",
      section: "入门",
      order: 2,
      markdown: "# 二\n",
    },
  ]
  let report = @moonmark.validate_doc_site(dup, site_workflow_config())
  assert_eq(report.total_pages, 1)
  assert_eq(report.pages[0].title, "一")
}

///|
test "site_workflow  generate_doc_site_with_validation adds both reports" {
  let files = @moonmark.generate_doc_site_with_validation(
    site_workflow_pages(),
    site_workflow_config(),
  )
  assert_eq(
    files.length(),
    @moonmark.generate_doc_site(site_workflow_pages(), site_workflow_config()).length() +
    2,
  )
  let mut found_md = false
  let mut found_json = false
  for (path, content) in files {
    if path == "validation-report.md" {
      found_md = true
      assert_true(content.contains("结论：通过"))
    }
    if path == "validation-report.json" {
      found_json = true
      assert_true(content.contains("\"ok\":true"))
    }
  }
  assert_true(found_md)
  assert_true(found_json)
}

///|
/// Manifest: a minimal valid manifest parses, defaults apply.
test "site_workflow  manifest parses with defaults" {
  let json = "{\"pages\": [{\"slug\": \"a\", \"markdown\": \"# A\\n\"}, " +
    "{\"slug\": \"b\", \"section\": \"参考\", \"order\": 5, \"markdown\": \"# B\\n\"}]}"
  match @moonmark.parse_site_manifest(json) {
    Ok(m) => {
      assert_eq(m.title, "")
      assert_eq(m.pages.length(), 2)
      assert_eq(m.pages[0].slug, "a")
      assert_eq(m.pages[0].section, "文档")
      assert_eq(m.pages[0].order, 1)
      assert_eq(m.pages[1].section, "参考")
      assert_eq(m.pages[1].order, 5)
    }
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  manifest errors are specific" {
  let bad = [
    ("not json", "清单不是合法 JSON"),
    ("[]", "顶层必须是对象"),
    ("{}", "缺少 pages"),
    ("{\"pages\": {}}", "必须是数组"),
    ("{\"pages\": [{\"markdown\": \"# A\\n\"}]}", "缺少 slug"),
    ("{\"pages\": [{\"slug\": \"\", \"markdown\": \"# A\\n\"}]}", "slug 为空"),
    ("{\"pages\": [{\"slug\": \"a\"}]}", "缺少 markdown"),
    (
      "{\"pages\": [{\"slug\": \"a\", \"markdown\": \"# A\\n\", \"order\": 1.5}]}",
      "order 必须是整数",
    ),
    ("{\"title\": 3, \"pages\": []}", "title 必须是字符串"),
  ]
  for (input, needle) in bad {
    match @moonmark.parse_site_manifest(input) {
      Ok(_) => assert_true(false)
      Err(msg) => assert_true(msg.contains(needle))
    }
  }
  // An empty page list is valid: an empty site.
  match
    @moonmark.parse_site_manifest("{\"title\": \"空站\", \"pages\": []}") {
    Ok(m) => {
      assert_eq(m.title, "空站")
      assert_eq(m.pages.length(), 0)
    }
    Err(_) => assert_true(false)
  }
}

///|
/// A manifest round-trips through the workflow: parse it,
/// generate the site with validation, and the report agrees
/// with the pages (one clean page, one page with a broken
/// link the report catches).
test "site_workflow  manifest to validated site end to end" {
  let json = "{\"title\": \"示例站\", \"pages\": [" +
    "{\"slug\": \"intro\", \"section\": \"入门\", \"markdown\": \"# 介绍\\n\\n见[指南](guide.md)。\\n\"}, " +
    "{\"slug\": \"guide\", \"section\": \"入门\", \"markdown\": \"# 指南\\n\\n见[失踪](gone.md)。\\n\"}]}"
  let manifest = match @moonmark.parse_site_manifest(json) {
    Ok(m) => m
    Err(_) => {
      assert_true(false)
      @moonmark.SiteManifest::{
        title: "",
        pages: [],
        config: @moonmark.doc_site_config("", ""),
      }
    }
  }
  let config = @moonmark.doc_site_config(manifest.title, "")
  let files = @moonmark.generate_doc_site_with_validation(
    manifest.pages,
    config,
  )
  let mut report = ""
  for (path, content) in files {
    if path == "validation-report.json" {
      report = content
    }
  }
  assert_true(report.contains("\"broken_links\":1"))
  assert_true(report.contains("\"total_pages\":2"))
  assert_true(report.contains("\"ok\":false"))
}

///|
/// One test per newly embedded JSONTestSuite case (round 18:
/// 6 must-parse + 6 must-fail, each fetched one at a time
/// from raw.githubusercontent.com and embedded verbatim), so
/// a future parser change that breaks one of them names the
/// case instead of hiding inside the conformance total.
test "site_workflow  json y_array_arraysWithSpaces parses" {
  match @moonmark.json_parse("[[] ]") {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  json y_array_null parses" {
  match @moonmark.json_parse("[null]") {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 1)
    _ => assert_true(false)
  }
}

///|
test "site_workflow  json y_number_real_neg_exp parses" {
  match @moonmark.json_parse("[1e-2]") {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  json y_object_duplicated_key_and_value parses" {
  // Duplicate keys keep the last value (documented in json.mbt).
  match @moonmark.json_parse("{\"a\":\"b\",\"a\":\"b\"}") {
    Ok(@moonmark.JsonValue::Object(m)) =>
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::String("b")))
    _ => assert_true(false)
  }
}

///|
test "site_workflow  json y_string_null_escape parses" {
  match @moonmark.json_parse("[\"\\u0000\"]") {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  json y_string_uEscape decodes to aクリス" {
  match @moonmark.json_parse("[\"\\u0061\\u30af\\u30EA\\u30b9\"]") {
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String(s)])) =>
      assert_eq(s, "aクリス")
    _ => assert_true(false)
  }
}

///|
test "site_workflow  json n_array_inner_array_no_comma fails" {
  match @moonmark.json_parse("[3[4]]") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "site_workflow  json n_number_0e fails" {
  match @moonmark.json_parse("[0e]") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "site_workflow  json n_number_0e+ fails" {
  match @moonmark.json_parse("[0e+]") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "site_workflow  json n_number_1.0e+ fails" {
  match @moonmark.json_parse("[1.0e+]") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "site_workflow  json n_array_colon_instead_of_comma fails" {
  match @moonmark.json_parse("[\"\": 1]") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "site_workflow  json n_array_double_extra_comma fails" {
  match @moonmark.json_parse("[\"x\",,]") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
/// `.html`, bare-slug and subdirectory link forms all resolve
/// to the same page; a query string does not change the target.
test "site_workflow  link forms resolve (.html, bare slug, subdir, query)" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[一](guide.html)\n\n[二](guide)\n\n[三](docs/guide.md)\n\n[四](guide.md?x=1)\n",
    },
    @moonmark.DocPage::{
      slug: "guide",
      section: "入门",
      order: 2,
      markdown: "# 指南\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
  assert_eq(report.total_broken_links, 0)
}

///|
test "site_workflow  same broken link twice is one finding" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[一](gone.md)\n\n[二](gone.md)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_eq(report.total_broken_links, 1)
}

///|
test "site_workflow  percent-encoded anchor is reported broken" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[锚](#%E4%BB%8B%E7%BB%8D)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_eq(report.total_broken_links, 1)
  assert_true(
    report.pages[0].broken_links[0].reason.contains("在本页不存在"),
  )
}

///|
test "site_workflow  absolute path is external, not broken" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[绝对](/docs/guide.md)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
  assert_eq(report.total_external_links, 1)
  assert_eq(report.total_broken_links, 0)
}

///|
test "site_workflow  link with a title still resolves" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[指南](guide.md \"指南页\")\n",
    },
    @moonmark.DocPage::{
      slug: "guide",
      section: "入门",
      order: 2,
      markdown: "# 指南\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
}

///|
test "site_workflow  angle and bare autolinks are external" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n<https://example.com> 和 https://example.org 都在这里。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
  assert_eq(report.total_external_links, 2)
}

///|
test "site_workflow  same external link twice is listed once" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[一](https://example.com)\n\n[二](https://example.com)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_eq(report.total_external_links, 1)
}

///|
test "site_workflow  bad table row is flagged only with GFM on" {
  let md = "# 表格\n\n| A | B |\n| --- | --- |\n| 只有一格 |\n"
  let pages = [
    @moonmark.DocPage::{ slug: "t", section: "入门", order: 1, markdown: md, },
  ]
  let gfm = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(gfm.total_lint_issues >= 1)
  let plain_config = @moonmark.DocSiteConfig::{
    title: "测试站",
    base_url: "",
    gfm: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    footer: true,
  }
  let plain = @moonmark.validate_doc_site(pages, plain_config)
  assert_eq(plain.total_lint_issues, 0)
}

///|
test "site_workflow  front-matter title wins, empty page is ok" {
  let pages = [
    @moonmark.DocPage::{
      slug: "fm",
      section: "入门",
      order: 1,
      markdown: "---\ntitle: 前言标题\n---\n\n# 正文标题\n",
    },
    @moonmark.DocPage::{
      slug: "empty",
      section: "入门",
      order: 2,
      markdown: "",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  assert_true(report.ok)
  assert_eq(report.pages[0].title, "前言标题")
  assert_eq(report.pages[1].words, 0)
}

///|
test "site_workflow  report md lists every page, json parses back" {
  let report = @moonmark.validate_doc_site(
    site_workflow_pages(),
    site_workflow_config(),
  )
  let md = @moonmark.site_validation_report_md(report)
  assert_true(md.contains("| `intro` | 介绍 |"))
  assert_true(md.contains("| `guide` | 指南 |"))
  assert_true(md.contains("## 页面总览"))
  match @moonmark.json_parse(@moonmark.site_validation_report_json(report)) {
    Ok(@moonmark.JsonValue::Object(m)) =>
      match m.get("total_words") {
        Some(@moonmark.JsonValue::Int(_)) => ()
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "site_workflow  manifest rejects non-object pages and bad fields" {
  let bad = [
    ("{\"pages\": [42]}", "不是对象"),
    ("{\"pages\": null}", "必须是数组"),
    (
      "{\"pages\": [{\"slug\": \"a\", \"markdown\": \"# A\\n\", \"order\": \"1\"}]}",
      "order 必须是整数",
    ),
    (
      "{\"pages\": [{\"slug\": \"a\", \"markdown\": \"# A\\n\", \"section\": 3}]}",
      "section 必须是字符串",
    ),
  ]
  for (input, needle) in bad {
    match @moonmark.parse_site_manifest(input) {
      Ok(_) => assert_true(false)
      Err(msg) => assert_true(msg.contains(needle))
    }
  }
}

///|
test "site_workflow  manifest ignores unknown fields" {
  let json = "{\"pages\": [{\"slug\": \"a\", \"markdown\": \"# A\\n\", \"note\": \"extra\", \"draft\": true}]}"
  match @moonmark.parse_site_manifest(json) {
    Ok(m) => assert_eq(m.pages.length(), 1)
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  manifest negative order sorts first" {
  let json = "{\"pages\": [" +
    "{\"slug\": \"b\", \"markdown\": \"# B\\n\"}, " +
    "{\"slug\": \"a\", \"markdown\": \"# A\\n\", \"order\": -1}]}"
  match @moonmark.parse_site_manifest(json) {
    Ok(m) => {
      let report = @moonmark.validate_doc_site(m.pages, site_workflow_config())
      assert_eq(report.pages[0].slug, "a")
      assert_eq(report.pages[1].slug, "b")
    }
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  manifest duplicate slugs dedup in validation" {
  let json = "{\"pages\": [" +
    "{\"slug\": \"same\", \"markdown\": \"# 一\\n\"}, " +
    "{\"slug\": \"same\", \"markdown\": \"# 二\\n\"}]}"
  match @moonmark.parse_site_manifest(json) {
    Ok(m) => {
      let report = @moonmark.validate_doc_site(m.pages, site_workflow_config())
      assert_eq(report.total_pages, 1)
    }
    Err(_) => assert_true(false)
  }
}

///|
test "site_workflow  report json carries broken-link reasons" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n[失踪](gone.md)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, site_workflow_config())
  let json = @moonmark.site_validation_report_json(report)
  assert_true(json.contains("目标页面 gone 不在本站中"))
  assert_true(json.contains("\"slug\":\"intro\""))
}

///|
test "site_workflow  empty site report json is ok" {
  let report = @moonmark.validate_doc_site([], site_workflow_config())
  let json = @moonmark.site_validation_report_json(report)
  assert_true(json.contains("\"ok\":true"))
  assert_true(json.contains("\"total_pages\":0"))
}

///|
/// `y_structure_whitespace_array` was re-pulled one at a time
/// via the browser in round 18 (raw.githubusercontent.com /
/// nst/JSONTestSuite, `test_parsing/y_structure_whitespace_array.json`):
/// the official file is exactly `[]`, matching the embedded
/// case. Pin both facts: the embedded case exists with input
/// `[]`, and `[]` parses to an empty JSON array.
test "site_workflow  y_structure_whitespace_array is [] and parses" {
  let mut found = 0
  for c in @moonmark.json_spec_cases() {
    if c.name == "y_structure_whitespace_array" {
      assert_eq(c.input, "[]")
      assert_eq(c.kind, "must_parse")
      found += 1
    }
  }
  assert_eq(found, 1)
  match @moonmark.json_parse("[]") {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 0)
    _ => assert_true(false)
  }
}
