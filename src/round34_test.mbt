///|
/// Round-34 tests: JSONTestSuite expansion only (273 -> 283
/// unique cases). No new features; every test pins behaviour
/// that already exists. The 10 new must-fail cases were
/// fetched one at a time via the browser from
/// raw.githubusercontent.com (nst/JSONTestSuite master,
/// `test_parsing`, all n_structure) and embedded verbatim in
/// `json_spec_data.mbt` (Round 34 block). Two candidates were
/// not embedded: n_string_backslash_00 and
/// n_string_unescaped_ctrl_char (fetch returned no readable
/// text — both contain control/NUL bytes — as with
/// n_multidigit_number_then_00 in earlier rounds).
///
/// Run `moon test` to execute.

///|
fn r34_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn r34_count_name(cases : Array[@moonmark.JsonCase], name : String) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

///|
test "round34: json spec cases total 287 unique" {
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
test "round34: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_structure_object_with_trailing_garbage", "n_structure_open_array_apostrophe",
    "n_structure_open_array_open_string", "n_structure_open_array_string", "n_structure_open_object_close_array",
    "n_structure_open_object_comma", "n_structure_open_object_open_array", "n_structure_open_object_open_string",
    "n_structure_open_object_string_with_apostrophes", "n_structure_single_star",
  ]
  assert_eq(names.length(), 10)
  for name in names {
    assert_eq(r34_count_name(cases, name), 1)
  }
}

///|
test "round34: new must-fail structure cases are rejected" {
  assert_true(r34_json_err("{\"a\": true} \"x\""))
  assert_true(r34_json_err("['"))
  assert_true(r34_json_err("[\"a"))
  assert_true(r34_json_err("[\"a\""))
  assert_true(r34_json_err("{]"))
  assert_true(r34_json_err("{,"))
  assert_true(r34_json_err("{["))
  assert_true(r34_json_err("{\"a"))
  assert_true(r34_json_err("{'a'"))
  assert_true(r34_json_err("*"))
}
