///|
/// Round-31 tests: JSONTestSuite expansion only (236 -> 263
/// unique cases). No new features; every test pins behaviour
/// that already exists. The 27 new must-fail cases were
/// fetched one at a time via the browser from
/// raw.githubusercontent.com (nst/JSONTestSuite master,
/// `test_parsing`) and embedded verbatim in
/// `json_spec_data.mbt` (Round 31 block).
///
/// Run `moon test` to execute.

///|
fn r31_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn r31_count_name(cases : Array[@moonmark.JsonCase], name : String) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

///|
test "round31: json spec cases total 273 unique" {
  let cases = @moonmark.json_spec_cases()
  assert_eq(cases.length(), 273)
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
  assert_eq(must_fail, 157)
  assert_eq(impl_defined, 21)
}

///|
test "round31: new must-fail cases appear exactly once" {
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
    assert_eq(r31_count_name(cases, name), 1)
  }
}

///|
test "round31: new must-fail object cases are rejected" {
  assert_true(r31_json_err("{\"a\" \"b\"}"))
  assert_true(r31_json_err("{9999E9999:1}"))
  assert_true(r31_json_err("{null:null,null:null}"))
  assert_true(r31_json_err("{\"id\":0,,,,,}"))
  assert_true(r31_json_err("{\"a\":\"b\",,\"c\":\"d\"}"))
  assert_true(r31_json_err("{\"a\":\"a"))
  assert_true(r31_json_err("{ \"foo\" : \"bar\", \"a\" }"))
  assert_true(r31_json_err(" "))
}

///|
test "round31: new must-fail string cases are rejected" {
  assert_true(r31_json_err("[\"\\uD800\\\"]"))
  assert_true(r31_json_err("[\"\\uD800\\u\"]"))
  assert_true(r31_json_err("[\"\\uD800\\u1\"]"))
  assert_true(r31_json_err("[\"\\uD800\\u1x\"]"))
  assert_true(r31_json_err("[\u{E9}]"))
  assert_true(r31_json_err("[\"\\\\\\\"]"))
  assert_true(r31_json_err("[\"\\\t\"]"))
  assert_true(r31_json_err("[\"\\\u{1F300}\"]"))
  assert_true(r31_json_err("[\\u0020\"asd\"]"))
  assert_true(r31_json_err("abc"))
  assert_true(r31_json_err("\"\\UA66D\""))
  assert_true(r31_json_err("\"\"x"))
}

///|
test "round31: new must-fail structure cases are rejected" {
  assert_true(r31_json_err("[\u{2060}]"))
  assert_true(r31_json_err("\u{FEFF}"))
  assert_true(r31_json_err("<.>"))
  assert_true(r31_json_err("[1]x"))
  assert_true(r31_json_err("[\"asd]"))
  assert_true(r31_json_err("aå"))
  assert_true(r31_json_err("{\u{22}\u{22}:"))
}
