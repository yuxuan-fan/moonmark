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
