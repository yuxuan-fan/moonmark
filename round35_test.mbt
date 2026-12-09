///|
/// Round-35 tests: JSONTestSuite expansion only (283 -> 286
/// unique cases). No new features; every test pins behaviour
/// that already exists. Only 3 new must-fail cases could be
/// embedded this round: the remaining unembedded n_* cases
/// are either gone upstream (n_structure_trailing_hash and
/// n_structure_null_byte_outside_string both 404 on master),
/// too large to embed verbatim (n_structure_open_array_object,
/// 250001 bytes; n_structure_100000_opening_arrays, 100000
/// `[`), or contain invalid UTF-8 / NUL / control bytes that
/// cannot be represented as a MoonBit `String` (same as the
/// 13 i_* cases recorded by name only). The 3 new cases were
/// fetched one at a time via the browser from
/// raw.githubusercontent.com (nst/JSONTestSuite master,
/// `test_parsing`, all n_structure) and embedded verbatim in
/// `json_spec_data.mbt` (Round 35 block).
///
/// Run `moon test` to execute.

///|
fn r35_json_err(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn r35_count_name(cases : Array[@moonmark.JsonCase], name : String) -> Int32 {
  let mut n = 0
  for c in cases {
    if c.name == name {
      n += 1
    }
  }
  n
}

///|
test "round35: json spec cases total 287 unique" {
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
test "round35: new must-fail cases appear exactly once" {
  let cases = @moonmark.json_spec_cases()
  let names = [
    "n_structure_single_eacute", "n_structure_uescaped_LF_before_string", "n_structure_open_open",
  ]
  assert_eq(names.length(), 3)
  for name in names {
    assert_eq(r35_count_name(cases, name), 1)
  }
}

///|
test "round35: new must-fail structure cases are rejected" {
  assert_true(r35_json_err("é"))
  assert_true(r35_json_err("[\\u000A\"\"]"))
  assert_true(r35_json_err("[\"\\{[\"\\{[\"\\{[\"\\{"))
}
