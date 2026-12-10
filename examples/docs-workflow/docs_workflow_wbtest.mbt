///|
/// Tests for the one-click documentation-site workflow: the
/// bundled sample site generates the full file set, and its
/// validation report catches exactly the two deliberate
/// problems in the troubleshooting page (one broken internal
/// link, one heading jump) while listing the external link.
///
/// Run `moon test` to execute.

///|
fn find_file(files : Array[(String, String)], path : String) -> String {
  for (p, c) in files {
    if p == path {
      return c
    }
  }
  ""
}

///|
test "docs workflow sample generates twelve files" {
  let files = generated_files()
  assert_eq(files.length(), 12)
  assert_true(find_file(files, "index.html").contains("示例文档站"))
  assert_true(find_file(files, "intro.html").contains("介绍"))
  assert_true(find_file(files, "search-index.json").contains("快速开始"))
  assert_true(find_file(files, "sitemap.xml").contains("troubleshooting.html"))
  assert_true(find_file(files, "validation-report.md") != "")
  assert_true(find_file(files, "validation-report.json") != "")
}

///|
test "docs workflow report catches the deliberate problems" {
  let files = generated_files()
  let report = find_file(files, "validation-report.json")
  assert_true(report.contains("\"broken_links\":1"))
  assert_true(report.contains("\"total_pages\":6"))
  assert_true(report.contains("\"external_links\":1"))
  assert_true(report.contains("\"ok\":false"))
  assert_true(report.contains("missing-page.md"))
  let md = find_file(files, "validation-report.md")
  assert_true(md.contains("结论：未通过"))
  assert_true(md.contains("标题结构"))
}

///|
test "docs workflow manifest builds a clean site" {
  let json = "{\"title\": \"小站\", \"pages\": [" +
    "{\"slug\": \"a\", \"markdown\": \"# A\\n\\n见[B](b.md)。\\n\"}, " +
    "{\"slug\": \"b\", \"markdown\": \"# B\\n\"}]}"
  match generated_files_from_manifest(json) {
    Ok(files) => {
      assert_true(
        find_file(files, "validation-report.json").contains("\"ok\":true"),
      )
      assert_true(find_file(files, "index.html").contains("小站"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "docs workflow sample report markdown lists the pages" {
  let files = generated_files()
  let md = find_file(files, "validation-report.md")
  assert_true(md.contains("## 页面总览"))
  assert_true(md.contains("`troubleshooting`"))
  assert_true(md.contains("总字数：356"))
}

///|
test "docs workflow manifest with a broken anchor is caught" {
  let json = "{\"title\": \"锚站\", \"pages\": [" +
    "{\"slug\": \"a\", \"markdown\": \"# A\\n\\n[锚](b.md#没有)\\n\"}, " +
    "{\"slug\": \"b\", \"markdown\": \"# B\\n\"}]}"
  match generated_files_from_manifest(json) {
    Ok(files) => {
      let report = find_file(files, "validation-report.json")
      assert_true(report.contains("\"broken_links\":1"))
      assert_true(report.contains("没有锚点"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "docs workflow sample search index covers all six slugs" {
  let files = generated_files()
  let index = find_file(files, "search-index.json")
  for
    slug in [
      "intro", "quickstart", "install", "api", "guide", "troubleshooting",
    ] {
    assert_true(index.contains("\"slug\":\"" + slug + "\""))
  }
  assert_true(find_file(files, "search.html").contains("搜索"))
}

///|
test "docs workflow manifest duplicate slugs dedup to one page" {
  let json = "{\"pages\": [" +
    "{\"slug\": \"same\", \"markdown\": \"# 一\\n\"}, " +
    "{\"slug\": \"same\", \"markdown\": \"# 二\\n\"}]}"
  match generated_files_from_manifest(json) {
    Ok(files) =>
      assert_true(
        find_file(files, "validation-report.json").contains("\"total_pages\":1"),
      )
    Err(_) => assert_true(false)
  }
}

///|
test "docs workflow manifest error is reported, not a crash" {
  match generated_files_from_manifest("{\"pages\": []}") {
    Ok(files) =>
      // An empty manifest is valid: an empty site with a clean report.
      assert_true(
        find_file(files, "validation-report.json").contains("\"ok\":true"),
      )
    Err(_) => assert_true(false)
  }
  match generated_files_from_manifest("not json") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("不是合法 JSON"))
  }
}
