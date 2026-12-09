///|
/// Round-33 tests: JSONTestSuite expansion only (263 -> 273
/// unique cases). No new features; every test pins behaviour
/// that already exists. The 10 new must-fail cases were
/// fetched one at a time via the browser from
/// raw.githubusercontent.com (nst/JSONTestSuite master,
/// `test_parsing`) and embedded verbatim in
/// `json_spec_data.mbt` (Round 33 block).
///
/// Run `moon test` to execute.

///|
fn r33_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn r33_count_name(cases : Array[@moonmark.JsonCase], name : String) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

///|
test "round33: json spec cases total 287 unique" {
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
test "round33: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_number_minus_infinity", "n_number_minus_sign_with_trailing_garbage", "n_number_neg_int_starting_with_zero",
    "n_number_neg_with_garbage_at_end", "n_number_real_garbage_after_e", "n_number_with_alpha_char",
    "n_object_emoji", "n_object_garbage_at_end", "n_object_key_with_single_quotes",
    "n_structure_open_object",
  ]
  assert_eq(names.length(), 10)
  for name in names {
    assert_eq(r33_count_name(cases, name), 1)
  }
}

///|
test "round33: new must-fail number cases are rejected" {
  assert_true(r33_json_err("[-Infinity]"))
  assert_true(r33_json_err("[-foo]"))
  assert_true(r33_json_err("[-012]"))
  assert_true(r33_json_err("[-1x]"))
  assert_true(r33_json_err("[1ea]"))
  assert_true(r33_json_err("[1.8011670033376514H-308]"))
}

///|
test "round33: new must-fail object/structure cases are rejected" {
  assert_true(r33_json_err("{🇨🇭}"))
  assert_true(r33_json_err("{\"a\":\"a\" 123}"))
  assert_true(r33_json_err("{key: 'value'}"))
  assert_true(r33_json_err("{"))
}
