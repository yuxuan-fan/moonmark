///|
/// Round-19 tests: recorded behaviour for the JSONTestSuite
/// i_* (implementation-defined) files.
///
/// The suite's `test_parsing` tree on master lists 35 i_*
/// files (the 37 in the old header count is stale — see
/// `json_spec_data.mbt`). Each was fetched one at a time
/// via the browser in round 19:
///
/// - 21 are embedded verbatim in `json_spec_data.mbt` with
///   kind `impl_defined`: 10 huge/overflow/underflow
///   numbers, 10 lone/invalid-surrogate escapes, and 1
///   leading-BOM object.
/// - 1 (`i_structure_500_nested_arrays`) is built
///   programmatically here: the fetched file is 500 `[`
///   followed by 500 `]` (1000 characters).
/// - 13 are raw bytes that are not valid UTF-8, so they
///   cannot be represented as a MoonBit `String` at all and
///   are recorded by name only below, not embedded and not
///   counted as pass/fail.
///
/// i_* cases are implementation-defined by the suite, so
/// they lock no y/n threshold. These tests lock moonmark's
/// *documented* behaviour instead: if a future parser
/// change flips any of them (for example, accepting a lone
/// surrogate, or rejecting a huge exponent), a test here
/// fails and the change has to be a deliberate, documented
/// decision — not a silent drift.
///
/// Recorded behaviour, all measured with `json_parse`:
/// - Huge exponents and real overflow are accepted as
///   `Float(+inf)` / `Float(-inf)`; real underflow is
///   accepted as `Float(0.0)`; integers too big for `Int64`
///   are accepted as a finite `Float` approximation.
/// - Every lone/invalid surrogate escape (high without a
///   low, low without a high, high followed by a non-low,
///   inverted pair) is rejected, in values and in keys.
/// - A leading byte-order mark is rejected.
/// - 500 nested arrays parse (the 1000-level depth limit
///   is not hit).

///|
/// The 13 i_* files whose raw bytes are not valid UTF-8.
/// They cannot be embedded as a MoonBit `String`, so they
/// are recorded by name only: the browser fetch of each
/// one shows replacement characters (or, for the two
/// UTF-16 files with no BOM, no extractable text at all),
/// which is itself the evidence that the file is not
/// UTF-8 text. moonmark's parser takes a `String`
/// (UTF-8); feeding it these bytes is out of scope for a
/// String parser, so no accept/reject is claimed for them.
fn json_impl_non_utf8_names() -> Array[String] {
  [
    "i_string_UTF-16LE_with_BOM", "i_string_UTF-8_invalid_sequence", "i_string_UTF8_surrogate_U+D800",
    "i_string_invalid_utf-8", "i_string_iso_latin_1", "i_string_lone_utf8_continuation_byte",
    "i_string_not_in_unicode_range", "i_string_overlong_sequence_2_bytes", "i_string_overlong_sequence_6_bytes",
    "i_string_overlong_sequence_6_bytes_null", "i_string_truncated-utf-8", "i_string_utf16BE_no_BOM",
    "i_string_utf16LE_no_BOM",
  ]
}

///|
/// Expected shape of the single number in an i_* number
/// case: "zero" (underflow to 0.0), "pos_inf" / "neg_inf"
/// (overflow to infinity), "finite_neg" / "finite_pos"
/// (too big for Int64, kept as a finite Double
/// approximation). Anything else is not a number case.
fn impl_number_expectation(name : String) -> String {
  match name {
    "i_number_double_huge_neg_exp" => "zero"
    "i_number_huge_exp" => "pos_inf"
    "i_number_neg_int_huge_exp" => "neg_inf"
    "i_number_pos_double_huge_exp" => "pos_inf"
    "i_number_real_neg_overflow" => "neg_inf"
    "i_number_real_pos_overflow" => "pos_inf"
    "i_number_real_underflow" => "zero"
    "i_number_too_big_neg_int" => "finite_neg"
    "i_number_too_big_pos_int" => "finite_pos"
    "i_number_very_big_negative_int" => "finite_neg"
    _ => "not_a_number_case"
  }
}

///|
/// Build `depth` nested empty arrays: `depth` `[` followed
/// by `depth` `]`. (Same shape as the fetched
/// `i_structure_500_nested_arrays.json`.)
fn impl_nested_arrays(depth : Int32) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < depth {
    sb.write_string("[")
    i += 1
  }
  i = 0
  while i < depth {
    sb.write_string("]")
    i += 1
  }
  sb.to_string()
}

///|
test "json impl-defined: huge/overflow numbers accepted as Float" {
  let mut checked = 0
  let failed = []
  for c in json_spec_cases() {
    if c.kind != "impl_defined" {
      continue
    }
    let want = impl_number_expectation(c.name)
    if want == "not_a_number_case" {
      continue
    }
    checked += 1
    match json_parse(c.input) {
      Ok(JsonValue::Array(items)) => {
        if items.length() != 1 {
          failed.push(c.name + ": expected 1-element array")
          continue
        }
        match items[0] {
          JsonValue::Float(f) => {
            let ok = match want {
              "zero" => f == 0.0
              "pos_inf" => f == 1.0 / 0.0
              "neg_inf" => f == -1.0 / 0.0
              "finite_neg" => f < 0.0 && f > -1.0 / 0.0
              "finite_pos" => f > 0.0 && f < 1.0 / 0.0
              _ => false
            }
            if !ok {
              failed.push(
                c.name + ": expected Float " + want + ", got " + f.to_string(),
              )
            }
          }
          _ => failed.push(c.name + ": expected Float value")
        }
      }
      Ok(_) => failed.push(c.name + ": expected top-level array")
      Err(e) => failed.push(c.name + ": expected parse ok, got " + e)
    }
  }
  println("json impl-defined numbers checked: " + checked.to_string())
  for f in failed {
    println("FAILED: " + f)
  }
  assert_eq(checked, 10)
  assert_eq(failed.length(), 0)
}

///|
test "json impl-defined: lone/invalid surrogates and BOM rejected" {
  let mut checked = 0
  let failed = []
  for c in json_spec_cases() {
    if c.kind != "impl_defined" {
      continue
    }
    if impl_number_expectation(c.name) != "not_a_number_case" {
      continue
    }
    // The 10 surrogate cases and the leading-BOM case:
    // every remaining impl_defined entry in the data file.
    checked += 1
    match json_parse(c.input) {
      Err(_) => ()
      Ok(_) => failed.push(c.name + ": expected parse error, parsed ok")
    }
  }
  println("json impl-defined rejections checked: " + checked.to_string())
  for f in failed {
    println("FAILED: " + f)
  }
  assert_eq(checked, 11)
  assert_eq(failed.length(), 0)
}

///|
test "json impl-defined: 500 nested arrays parse" {
  let input = impl_nested_arrays(500)
  assert_eq(input.length(), 1000)
  match json_parse(input) {
    Ok(JsonValue::Array(_)) => assert_true(true)
    _ => assert_true(false)
  }
}

///|
test "json impl-defined: totals locked (21 embedded + 1 built + 13 non-UTF-8 = 35)" {
  let mut embedded = 0
  for c in json_spec_cases() {
    if c.kind == "impl_defined" {
      embedded += 1
    }
  }
  assert_eq(embedded, 21)
  let non_utf8 = json_impl_non_utf8_names()
  assert_eq(non_utf8.length(), 13)
  // None of the non-UTF-8 files is embedded in the data:
  // their names must not appear among the embedded cases.
  for name in non_utf8 {
    let mut found = false
    for c in json_spec_cases() {
      if c.name == name {
        found = true
      }
    }
    assert_eq(found, false)
  }
  // 21 embedded + 1 built (500 nested arrays) + 13
  // non-UTF-8 = 35 i_* files on master.
  assert_eq(embedded + 1 + non_utf8.length(), 35)
}
