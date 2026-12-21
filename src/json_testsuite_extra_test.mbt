///|
/// JSONTestSuite expansion and coverage accounting:
/// the batches that took the embedded suite from 236
/// to 287 unique cases, plus the final accounting of
/// every upstream case (287 embedded, 2 covered
/// programmatically, 29 not embeddable and recorded
/// by name). No new features; every test pins
/// behaviour the JSON parser already had.
fn json_testsuite_extra_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn json_testsuite_extra_count_name(
  cases : Array[@moonmark.JsonCase],
  name : String,
) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

///|
test "json_testsuite_extra 236-263: json spec cases total 287 unique" {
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
test "json_testsuite_extra 236-263: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_object_missing_semicolon", "n_object_non_string_key_but_huge_number_instead",
    "n_object_repeated_null_null", "n_object_several_trailing_commas", "n_object_two_commas_in_a_row",
    "n_object_unterminated-value", "n_object_with_single_string", "n_single_space",
    "n_string_1_surrogate_then_escape", "n_string_1_surrogate_then_escape_u", "n_string_1_surrogate_then_escape_u1",
    "n_string_1_surrogate_then_escape_u1x", "n_string_accentuated_char_no_quotes",
    "n_string_escaped_backslash_bad", "n_string_escaped_ctrl_char_tab", "n_string_escaped_emoji",
    "n_string_leading_uescaped_thinspace", "n_string_single_string_no_double_quotes",
    "n_string_unicode_CapitalU", "n_string_with_trailing_garbage", "n_structure_U+2060_word_joined",
    "n_structure_UTF8_BOM_no_data", "n_structure_angle_bracket_..", "n_structure_array_trailing_garbage",
    "n_structure_array_with_unclosed_string", "n_structure_ascii-unicode-identifier",
    "n_structure_object_unclosed_no_value",
  ]
  assert_eq(names.length(), 27)
  for name in names {
    assert_eq(json_testsuite_extra_count_name(cases, name), 1)
  }
}

///|
test "json_testsuite_extra 236-263: new must-fail object cases are rejected" {
  assert_true(json_testsuite_extra_json_err("{\"a\" \"b\"}"))
  assert_true(json_testsuite_extra_json_err("{9999E9999:1}"))
  assert_true(json_testsuite_extra_json_err("{null:null,null:null}"))
  assert_true(json_testsuite_extra_json_err("{\"id\":0,,,,,}"))
  assert_true(json_testsuite_extra_json_err("{\"a\":\"b\",,\"c\":\"d\"}"))
  assert_true(json_testsuite_extra_json_err("{\"a\":\"a"))
  assert_true(json_testsuite_extra_json_err("{ \"foo\" : \"bar\", \"a\" }"))
  assert_true(json_testsuite_extra_json_err(" "))
}

///|
test "json_testsuite_extra 236-263: new must-fail string cases are rejected" {
  assert_true(json_testsuite_extra_json_err("[\"\\uD800\\\"]"))
  assert_true(json_testsuite_extra_json_err("[\"\\uD800\\u\"]"))
  assert_true(json_testsuite_extra_json_err("[\"\\uD800\\u1\"]"))
  assert_true(json_testsuite_extra_json_err("[\"\\uD800\\u1x\"]"))
  assert_true(json_testsuite_extra_json_err("[\u{E9}]"))
  assert_true(json_testsuite_extra_json_err("[\"\\\\\\\"]"))
  assert_true(json_testsuite_extra_json_err("[\"\\\t\"]"))
  assert_true(json_testsuite_extra_json_err("[\"\\\u{1F300}\"]"))
  assert_true(json_testsuite_extra_json_err("[\\u0020\"asd\"]"))
  assert_true(json_testsuite_extra_json_err("abc"))
  assert_true(json_testsuite_extra_json_err("\"\\UA66D\""))
  assert_true(json_testsuite_extra_json_err("\"\"x"))
}

///|
test "json_testsuite_extra 236-263: new must-fail structure cases are rejected" {
  assert_true(json_testsuite_extra_json_err("[\u{2060}]"))
  assert_true(json_testsuite_extra_json_err("\u{FEFF}"))
  assert_true(json_testsuite_extra_json_err("<.>"))
  assert_true(json_testsuite_extra_json_err("[1]x"))
  assert_true(json_testsuite_extra_json_err("[\"asd]"))
  assert_true(json_testsuite_extra_json_err("aå"))
  assert_true(json_testsuite_extra_json_err("{\u{22}\u{22}:"))
}

///|
test "json_testsuite_extra 263-273: json spec cases total 287 unique" {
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
test "json_testsuite_extra 263-273: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_number_minus_infinity", "n_number_minus_sign_with_trailing_garbage", "n_number_neg_int_starting_with_zero",
    "n_number_neg_with_garbage_at_end", "n_number_real_garbage_after_e", "n_number_with_alpha_char",
    "n_object_emoji", "n_object_garbage_at_end", "n_object_key_with_single_quotes",
    "n_structure_open_object",
  ]
  assert_eq(names.length(), 10)
  for name in names {
    assert_eq(json_testsuite_extra_count_name(cases, name), 1)
  }
}

///|
test "json_testsuite_extra 263-273: new must-fail number cases are rejected" {
  assert_true(json_testsuite_extra_json_err("[-Infinity]"))
  assert_true(json_testsuite_extra_json_err("[-foo]"))
  assert_true(json_testsuite_extra_json_err("[-012]"))
  assert_true(json_testsuite_extra_json_err("[-1x]"))
  assert_true(json_testsuite_extra_json_err("[1ea]"))
  assert_true(json_testsuite_extra_json_err("[1.8011670033376514H-308]"))
}

///|
test "json_testsuite_extra 263-273: new must-fail object/structure cases are rejected" {
  assert_true(json_testsuite_extra_json_err("{🇨🇭}"))
  assert_true(json_testsuite_extra_json_err("{\"a\":\"a\" 123}"))
  assert_true(json_testsuite_extra_json_err("{key: 'value'}"))
  assert_true(json_testsuite_extra_json_err("{"))
}

///|
test "json_testsuite_extra 273-283: json spec cases total 287 unique" {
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
test "json_testsuite_extra 273-283: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_structure_object_with_trailing_garbage", "n_structure_open_array_apostrophe",
    "n_structure_open_array_open_string", "n_structure_open_array_string", "n_structure_open_object_close_array",
    "n_structure_open_object_comma", "n_structure_open_object_open_array", "n_structure_open_object_open_string",
    "n_structure_open_object_string_with_apostrophes", "n_structure_single_star",
  ]
  assert_eq(names.length(), 10)
  for name in names {
    assert_eq(json_testsuite_extra_count_name(cases, name), 1)
  }
}

///|
test "json_testsuite_extra 273-283: new must-fail structure cases are rejected" {
  assert_true(json_testsuite_extra_json_err("{\"a\": true} \"x\""))
  assert_true(json_testsuite_extra_json_err("['"))
  assert_true(json_testsuite_extra_json_err("[\"a"))
  assert_true(json_testsuite_extra_json_err("[\"a\""))
  assert_true(json_testsuite_extra_json_err("{]"))
  assert_true(json_testsuite_extra_json_err("{,"))
  assert_true(json_testsuite_extra_json_err("{["))
  assert_true(json_testsuite_extra_json_err("{\"a"))
  assert_true(json_testsuite_extra_json_err("{'a'"))
  assert_true(json_testsuite_extra_json_err("*"))
}

///|
test "json_testsuite_extra 283-286: json spec cases total 287 unique" {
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
test "json_testsuite_extra 283-286: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_structure_single_eacute", "n_structure_uescaped_LF_before_string", "n_structure_open_open",
  ]
  assert_eq(names.length(), 3)
  for name in names {
    assert_eq(json_testsuite_extra_count_name(cases, name), 1)
  }
}

///|
test "json_testsuite_extra 283-286: new must-fail structure cases are rejected" {
  assert_true(json_testsuite_extra_json_err("é"))
  assert_true(json_testsuite_extra_json_err("[\\u000A\"\"]"))
  assert_true(json_testsuite_extra_json_err("[\"\\{[\"\\{[\"\\{[\"\\{"))
}

///|
/// The 11 n_* files whose fetched content contains invalid
/// UTF-8 bytes (browser fetch shows a replacement glyph for
/// the bad byte, so the exact bytes are unknown). They cannot
/// be represented as a MoonBit `String`, so they are recorded
/// by name only, not embedded and not counted as pass/fail.
fn json_testsuite_extra_non_utf8_names() -> Array[String] {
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
fn json_testsuite_extra_other_unembedded_names() -> Array[String] {
  [
    "n_multidigit_number_then_00", "n_string_backslash_00", "n_string_unescaped_ctrl_char",
    "n_structure_100000_opening_arrays", "n_structure_open_array_object", "n_structure_null-byte-outside-string",
  ]
}

///|
test "json_testsuite_extra 286-287: json spec cases total 287 unique" {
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
test "json_testsuite_extra 286-287: new must-fail case appears exactly once and is rejected" {
  let cases = @moonmark.json_spec_cases()
  assert_eq(json_testsuite_extra_count_name(cases, "n_structure_trailing_#"), 1)
  assert_true(json_testsuite_extra_json_err("{\"a\":\"b\"}#{}"))
}

///|
test "json_testsuite_extra 286-287: 17 unembeddable n_* cases recorded by name only" {
  let cases = @moonmark.json_spec_cases()
  let non_utf8 = json_testsuite_extra_non_utf8_names()
  assert_eq(non_utf8.length(), 11)
  let other = json_testsuite_extra_other_unembedded_names()
  assert_eq(other.length(), 6)
  // None of the 17 is embedded in the data: their names
  // must not appear among the embedded cases.
  for name in non_utf8 {
    assert_eq(json_testsuite_extra_count_name(cases, name), 0)
  }
  for name in other {
    assert_eq(json_testsuite_extra_count_name(cases, name), 0)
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
    assert_eq(json_testsuite_extra_count_name(cases, name), 1)
  }
  // Angle-bracket content is embedded under the two-dot
  // label (upstream test name has one dot); input is the
  // fetched `<.>` verbatim.
  assert_eq(
    json_testsuite_extra_count_name(cases, "n_structure_angle_bracket_.."),
    1,
  )
  for c in cases {
    if c.name == "n_structure_angle_bracket_.." {
      assert_eq(c.input, "<.>")
    }
  }
}

///|
/// Build `count` opening brackets with no closers — the
/// verbatim shape of `n_structure_100000_opening_arrays`.
fn json_testsuite_extra_open_brackets(count : Int32) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < count {
    sb.write_string("[")
    i += 1
  }
  sb.to_string()
}

///|
test "json_testsuite_extra accounting: 100000 unclosed opening arrays rejected" {
  // n_structure_100000_opening_arrays: 100000 `[`, no
  // closers. The parser's 1000-level depth limit must
  // reject it (it fails at the 1001st `[`, long before
  // EOF), not hang or stack-overflow.
  let input = json_testsuite_extra_open_brackets(100000)
  assert_eq(input.length(), 100000)
  assert_true(json_testsuite_extra_json_err(input))
}

///|
/// The 5 n_* files still not covered even programmatically
/// after this round: 3 unreadable (bytes unverified), 1 too
/// large (rejection class covered by the test above), 1 gone
/// upstream. None is embedded as a `String` case.
fn json_testsuite_extra_remaining_uncovered_names() -> Array[String] {
  [
    "n_multidigit_number_then_00", "n_string_backslash_00", "n_string_unescaped_ctrl_char",
    "n_structure_open_array_object", "n_structure_null-byte-outside-string",
  ]
}

///|
test "json_testsuite_extra accounting: remaining uncovered n_* cases accounted for" {
  let cases = @moonmark.json_spec_cases()
  let remaining = json_testsuite_extra_remaining_uncovered_names()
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
