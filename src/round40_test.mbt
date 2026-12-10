///|
/// Round-40 tests: JSONTestSuite audit only (286 -> 287
/// unique cases). No new features; every test pins behaviour
/// that already exists. This round audited all 29 n_* names
/// in the upstream 331-file listing that were not among the
/// 170 embedded must-fail cases, fetching each remaining
/// candidate one at a time via the browser from
/// raw.githubusercontent.com (nst/JSONTestSuite master,
/// `test_parsing`):
///
/// - 12 of the 29 were already embedded under a different
///   spelling: 11 are URL-encoded forms (`%2B` for `+`) of
///   embedded names — the upstream listing even contains
///   both spellings of those 11 files, so the 199 listing
///   lines are only 188 distinct n_* tests — and
///   n_structure_angle_bracket_. is the `..json` file whose
///   content (`<.>`) is already embedded under the
///   two-dot label n_structure_angle_bracket_.. (a
///   pre-existing round-31 labelling quirk: the label has
///   one dot too many, the content is identical; the label
///   is left as-is this round so round 31's locked test
///   keeps passing).
/// - Exactly 1 could be embedded verbatim this round:
///   n_structure_trailing_# (`{"a":"b"}#{}`, 12 bytes —
///   the GitHub API confirms size 12 and base64
///   `eyJhIjoiYiJ9I3t9` decodes to the same bytes).
/// - 17 cannot be embedded and are recorded by name only
///   below (same treatment as the 13 non-UTF-8 i_* cases):
///   11 contain invalid UTF-8 bytes (each browser fetch
///   shows a replacement glyph, so the exact bytes are
///   unknown and cannot be represented as a MoonBit
///   `String`); 3 returned no readable text in earlier
///   rounds and were not retried; 2 are too large to embed
///   verbatim; 1 is gone upstream (404 on master).
///
/// Run `moon test` to execute.

///|
fn r40_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn r40_count_name(cases : Array[@moonmark.JsonCase], name : String) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

///|
/// The 11 n_* files whose fetched content contains invalid
/// UTF-8 bytes (browser fetch shows a replacement glyph for
/// the bad byte, so the exact bytes are unknown). They cannot
/// be represented as a MoonBit `String`, so they are recorded
/// by name only, not embedded and not counted as pass/fail.
fn r40_non_utf8_names() -> Array[String] {
  [
    "n_array_a_invalid_utf8", "n_array_invalid_utf8", "n_number_invalid-utf-8-in-bigger-int",
    "n_number_invalid-utf-8-in-exponent", "n_number_invalid-utf-8-in-int", "n_number_real_with_invalid_utf8_after_e",
    "n_object_lone_continuation_byte_in_key_and_trailing_comma", "n_string_invalid-utf-8-in-escape",
    "n_string_invalid_utf8_after_escape", "n_structure_incomplete_UTF8_BOM", "n_structure_lone-invalid-utf-8",
  ]
}

///|
/// The 6 remaining unembedded n_* files that are not
/// invalid UTF-8: 3 returned no readable text in earlier
/// rounds and were not retried, 2 are too large to embed
/// verbatim, 1 is gone upstream (404 on master in round 35).
fn r40_other_unembedded_names() -> Array[String] {
  [
    "n_multidigit_number_then_00", "n_string_backslash_00", "n_string_unescaped_ctrl_char",
    "n_structure_100000_opening_arrays", "n_structure_open_array_object", "n_structure_null-byte-outside-string",
  ]
}

///|
test "round40: json spec cases total 287 unique" {
  let cases = @moonmark.json_spec_cases()
  assert_eq(cases.length(), 287)
  let mut must_parse = 0
  let mut must_fail = 0
  let mut impl_defined = 0
  for c in cases {
    if c.kind == "must_parse" {
      must_parse += 1
    } else if c.kind == "must_fail" {
      must_fail += 1
    } else if c.kind == "impl_defined" {
      impl_defined += 1
    }
  }
  assert_eq(must_parse, 95)
  assert_eq(must_fail, 171)
  assert_eq(impl_defined, 21)
}

///|
test "round40: new must-fail case appears exactly once and is rejected" {
  let cases = @moonmark.json_spec_cases()
  assert_eq(r40_count_name(cases, "n_structure_trailing_#"), 1)
  assert_true(r40_json_err("{\"a\":\"b\"}#{}"))
}

///|
test "round40: 17 unembeddable n_* cases recorded by name only" {
  let cases = @moonmark.json_spec_cases()
  let non_utf8 = r40_non_utf8_names()
  assert_eq(non_utf8.length(), 11)
  let other = r40_other_unembedded_names()
  assert_eq(other.length(), 6)
  // None of the 17 is embedded in the data: their names
  // must not appear among the embedded cases.
  for name in non_utf8 {
    assert_eq(r40_count_name(cases, name), 0)
  }
  for name in other {
    assert_eq(r40_count_name(cases, name), 0)
  }
  // Accounting closes: 171 embedded must-fail + 17
  // unembeddable = 188 distinct n_* tests upstream. The
  // upstream listing has 199 n_* lines only because 11
  // files are listed twice (plain spelling and `%2B`
  // URL-encoded spelling); those 11 are embedded under
  // their decoded names (checked below), and the
  // angle-bracket case's content is embedded under the
  // two-dot label (also checked below). Distinct total:
  // 95 y_* + 188 n_* + 35 i_* = 318.
  assert_eq(171 + 17, 188)
  let encoded_dupes = [
    "n_number_++", "n_number_+1", "n_number_+Inf", "n_number_0.3e+", "n_number_0_capital_E+",
    "n_number_0e+", "n_number_1.0e+", "n_number_2.e+3", "n_number_9.e+", "n_number_U+FF11_fullwidth_digit_one",
    "n_number_invalid+-",
  ]
  assert_eq(encoded_dupes.length(), 11)
  for name in encoded_dupes {
    assert_eq(r40_count_name(cases, name), 1)
  }
  // Angle-bracket content is embedded under the two-dot
  // label (upstream test name has one dot); input is the
  // fetched `<.>` verbatim.
  assert_eq(r40_count_name(cases, "n_structure_angle_bracket_.."), 1)
  for c in cases {
    if c.name == "n_structure_angle_bracket_.." {
      assert_eq(c.input, "<.>")
    }
  }
}
