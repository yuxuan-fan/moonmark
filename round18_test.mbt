///|
/// Round-18 tests: the one-click documentation-site workflow —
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
fn r18_pages() -> Array[@moonmark.DocPage] {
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
fn r18_config() -> @moonmark.DocSiteConfig {
  @moonmark.doc_site_config("测试站", "")
}

///|
test "round18: clean site validates ok with no findings" {
  let report = @moonmark.validate_doc_site(r18_pages(), r18_config())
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
test "round18: link to a missing page is broken" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n见[失踪页](missing.md)。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, r18_config())
  assert_true(!report.ok)
  assert_eq(report.total_broken_links, 1)
  assert_eq(report.pages[0].broken_links[0].url, "missing.md")
  assert_eq(report.pages[0].broken_links[0].line, 3)
  assert_true(report.pages[0].broken_links[0].reason.contains("不在本站中"))
  assert_true(
    @moonmark.site_validation_report_md(report).contains("结论：未通过"),
  )
}

///|
test "round18: missing anchors are broken, on the page and cross-page" {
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
  let report = @moonmark.validate_doc_site(pages, r18_config())
  assert_eq(report.total_broken_links, 2)
  assert_true(report.pages[0].broken_links[0].reason.contains("在本页不存在"))
  assert_true(report.pages[0].broken_links[1].reason.contains("没有锚点"))
}

///|
test "round18: external links are listed, not broken" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n见[官网](https://example.com)和[邮件](mailto:a@example.com)。\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, r18_config())
  assert_true(report.ok)
  assert_eq(report.total_external_links, 2)
  assert_eq(report.total_broken_links, 0)
}

///|
test "round18: asset destinations are skipped" {
  let pages = [
    @moonmark.DocPage::{
      slug: "intro",
      section: "入门",
      order: 1,
      markdown: "# 介绍\n\n![图](pic.png)\n\n[手册](doc.pdf)\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, r18_config())
  assert_true(report.ok)
  assert_eq(report.total_broken_links, 0)
  assert_eq(report.total_external_links, 0)
}

///|
test "round18: reference-style internal links resolve through defs" {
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
  let report = @moonmark.validate_doc_site(pages, r18_config())
  assert_eq(report.total_broken_links, 1)
  assert_eq(report.pages[0].broken_links[0].url, "missing.md")
}

///|
test "round18: lint issues and heading jumps surface in the report" {
  let pages = [
    @moonmark.DocPage::{
      slug: "bad",
      section: "入门",
      order: 1,
      markdown: "# 标题\n\n[空链接]()\n\n### 跳级标题\n",
    },
  ]
  let report = @moonmark.validate_doc_site(pages, r18_config())
  assert_true(!report.ok)
  assert_true(report.total_lint_issues >= 1)
  assert_true(report.pages[0].heading_issues.length() >= 1)
  let md = @moonmark.site_validation_report_md(report)
  assert_true(md.contains("empty-link"))
  assert_true(md.contains("标题结构"))
}

///|
test "round18: empty site validates ok, duplicate slugs dedup" {
  let empty = @moonmark.validate_doc_site([], r18_config())
  assert_true(empty.ok)
  assert_eq(empty.total_pages, 0)
  assert_true(@moonmark.site_validation_report_md(empty).contains("未发现问题。"))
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
  let report = @moonmark.validate_doc_site(dup, r18_config())
  assert_eq(report.total_pages, 1)
  assert_eq(report.pages[0].title, "一")
}

///|
test "round18: generate_doc_site_with_validation adds both reports" {
  let files = @moonmark.generate_doc_site_with_validation(
    r18_pages(),
    r18_config(),
  )
  assert_eq(files.length(), @moonmark.generate_doc_site(r18_pages(), r18_config()).length() + 2)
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
test "round18: manifest parses with defaults" {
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
test "round18: manifest errors are specific" {
  let bad = [
    ("not json", "清单不是合法 JSON"),
    ("[]", "顶层必须是对象"),
    ("{}", "缺少 pages"),
    ("{\"pages\": {}}", "必须是数组"),
    ("{\"pages\": [{\"markdown\": \"# A\\n\"}]}", "缺少 slug"),
    ("{\"pages\": [{\"slug\": \"\", \"markdown\": \"# A\\n\"}]}", "slug 为空"),
    ("{\"pages\": [{\"slug\": \"a\"}]}", "缺少 markdown"),
    ("{\"pages\": [{\"slug\": \"a\", \"markdown\": \"# A\\n\", \"order\": 1.5}]}", "order 必须是整数"),
    ("{\"title\": 3, \"pages\": []}", "title 必须是字符串"),
  ]
  for (input, needle) in bad {
    match @moonmark.parse_site_manifest(input) {
      Ok(_) => assert_true(false)
      Err(msg) => assert_true(msg.contains(needle))
    }
  }
  // An empty page list is valid: an empty site.
  match @moonmark.parse_site_manifest("{\"title\": \"空站\", \"pages\": []}") {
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
test "round18: manifest to validated site end to end" {
  let json = "{\"title\": \"示例站\", \"pages\": [" +
    "{\"slug\": \"intro\", \"section\": \"入门\", \"markdown\": \"# 介绍\\n\\n见[指南](guide.md)。\\n\"}, " +
    "{\"slug\": \"guide\", \"section\": \"入门\", \"markdown\": \"# 指南\\n\\n见[失踪](gone.md)。\\n\"}]}"
  let manifest = match @moonmark.parse_site_manifest(json) {
    Ok(m) => m
    Err(_) => {
      assert_true(false)
      @moonmark.SiteManifest::{ title: "", pages: [] }
    }
  }
  let config = @moonmark.doc_site_config(manifest.title, "")
  let files = @moonmark.generate_doc_site_with_validation(manifest.pages, config)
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
/// `y_structure_whitespace_array` was re-pulled one at a time
/// via the browser in round 18 (raw.githubusercontent.com /
/// nst/JSONTestSuite, `test_parsing/y_structure_whitespace_array.json`):
/// the official file is exactly `[]`, matching the embedded
/// case. Pin both facts: the embedded case exists with input
/// `[]`, and `[]` parses to an empty JSON array.
test "round18: y_structure_whitespace_array is [] and parses" {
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
