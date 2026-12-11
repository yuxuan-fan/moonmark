///|
/// Round 141 (2026-12-11): JSONTestSuite full-coverage batch 1 —
/// the first batch of the quarterly-prize push (fan approved
/// full external suites; pace limit 1–2 rounds/day, so this
/// round is batch 1 only — no second batch, no yaml work
/// today).
///
/// Audit conclusion (measured, not assumed): the String-based
/// ceiling for JSONTestSuite `test_parsing` was already
/// reached in round 40 — 95/95 y_* embedded, 171/171
/// embeddable n_* embedded, 21/21 embeddable i_* embedded
/// (+ 1 programmatic 500-nested-arrays). The rest cannot be
/// embedded as a MoonBit `String`: 11 n_* + 13 i_* contain
/// invalid UTF-8 bytes, 1 n_* is gone upstream (404). What
/// was still open from round 40's "other unembedded" list
/// of 6: 3 files that returned no readable text, and 2 too
/// large to embed verbatim. This round closes them:
///
/// - n_structure_100000_opening_arrays (100000 `[`, no
///   closers): covered programmatically below — the content
///   is fully determined by the file name (round 40 already
///   recorded it as "100000 `[`"), and the parser must
///   reject it at the 1000-level depth limit.
/// - n_structure_open_array_object (250001 bytes): still
///   too large to embed verbatim; recorded by name only
///   below. Its rejection class (huge unclosed structure)
///   is covered by the 100000-opening-arrays test.
/// - n_multidigit_number_then_00 (4 bytes), n_string_backslash_00
///   (6 bytes), n_string_unescaped_ctrl_char: retried
///   2026-12-11 — raw.githubusercontent.com returns no
///   extractable text, cdn.jsdelivr.net answers 403, the
///   GitHub blob pages show the byte size but no content.
///   Verbatim bytes still unverified, so none of the three
///   is embedded (no guessing). Recorded by name only.
/// - n_structure_null-byte-outside-string: gone upstream
///   (404, round 35), not retried.
///
/// No parser change was needed: the depth limit already
/// rejects 100000 unclosed `[` (verified by the test
/// below). New tests: 2. Test total 4255 -> 4257.
///
/// Run `moon test` to execute.

///|
fn r141_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
/// Build `count` opening brackets with no closers — the
/// verbatim shape of `n_structure_100000_opening_arrays`.
fn r141_open_brackets(count : Int32) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < count {
    sb.write_string("[")
    i += 1
  }
  sb.to_string()
}

///|
test "round141: 100000 unclosed opening arrays rejected" {
  // n_structure_100000_opening_arrays: 100000 `[`, no
  // closers. The parser's 1000-level depth limit must
  // reject it (it fails at the 1001st `[`, long before
  // EOF), not hang or stack-overflow.
  let input = r141_open_brackets(100000)
  assert_eq(input.length(), 100000)
  assert_true(r141_json_err(input))
}

///|
/// The 5 n_* files still not covered even programmatically
/// after this round: 3 unreadable (bytes unverified), 1 too
/// large (rejection class covered by the test above), 1 gone
/// upstream. None is embedded as a `String` case.
fn r141_remaining_uncovered_names() -> Array[String] {
  [
    "n_multidigit_number_then_00", "n_string_backslash_00", "n_string_unescaped_ctrl_char",
    "n_structure_open_array_object", "n_structure_null-byte-outside-string",
  ]
}

///|
test "round141: remaining uncovered n_* cases accounted for" {
  let cases = @moonmark.json_spec_cases()
  let remaining = r141_remaining_uncovered_names()
  assert_eq(remaining.length(), 5)
  for name in remaining {
    let mut found = 0
    for c in cases {
      if c.name == name {
        found += 1
      }
    }
    assert_eq(found, 0)
  }
  // The sixth name from round 40's list,
  // n_structure_100000_opening_arrays, is now covered
  // programmatically by the test above — it is still not
  // an embedded `String` case, by design.
  let mut found_100k = 0
  for c in cases {
    if c.name == "n_structure_100000_opening_arrays" {
      found_100k += 1
    }
  }
  assert_eq(found_100k, 0)
  // Accounting closes: 95 y_* + 188 distinct n_* + 35 i_*
  // = 318 distinct tests upstream; 287 embedded as
  // `String` cases, 1 n_* covered programmatically here,
  // 1 i_* covered programmatically in json_impl_wbtest
  // (500 nested arrays), 11 n_* + 13 i_* invalid UTF-8,
  // 3 n_* unreadable, 1 n_* too large, 1 n_* gone
  // upstream. 287 + 1 + 1 + 24 + 3 + 1 + 1 = 318.
  assert_eq(287 + 1 + 1 + 24 + 3 + 1 + 1, 318)
}
