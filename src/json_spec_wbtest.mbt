///|
/// Conformance test for the JSON parser against the
/// embedded JSONTestSuite cases (`json_spec_data.mbt`).
///
/// The embedded set is a sampled subset (287 unique cases:
/// 95 must-parse, 171 must-fail, 21 impl-defined — see the
/// header of `json_spec_data.mbt` for why the full 329-file
/// set is not embedded yet; round 30 removed 21 duplicate
/// entries that round 29 had re-added, round 31 added 27
/// more must-fail cases, round 40 added 1 more must-fail
/// case after auditing all 29 remaining n_* names). The test locks the y/n subset
/// at 100%:
/// every must-parse case must parse and every must-fail
/// case must fail; any failure prints the case name and
/// fails the test. When the full set is embedded, raise
/// the locked totals here.
test "json spec: JSONTestSuite sampled conformance" {
  let cases = json_spec_cases()
  let mut must_parse_total = 0
  let mut must_parse_passed = 0
  let mut must_fail_total = 0
  let mut must_fail_passed = 0
  let failed = []
  for c in cases {
    if c.kind == "must_parse" {
      must_parse_total += 1
      match json_parse(c.input) {
        Ok(_) => must_parse_passed += 1
        Err(e) => failed.push(c.name + ": expected parse ok, got " + e)
      }
    } else if c.kind == "must_fail" {
      must_fail_total += 1
      match json_parse(c.input) {
        Err(_) => must_fail_passed += 1
        Ok(_) => failed.push(c.name + ": expected parse error, parsed ok")
      }
    }
  }
  println(
    "json spec: must_parse " +
    must_parse_passed.to_string() +
    "/" +
    must_parse_total.to_string() +
    ", must_fail " +
    must_fail_passed.to_string() +
    "/" +
    must_fail_total.to_string(),
  )
  for f in failed {
    println("FAILED: " + f)
  }
  assert_eq(must_parse_passed, must_parse_total)
  assert_eq(must_fail_passed, must_fail_total)
}

///|
test "json spec: case totals locked" {
  // Sampled subset: 95 must-parse + 171 must-fail = 266,
  // plus 21 impl-defined (round 19) = 287 unique cases
  // (round 30 dedup removed 21 identical duplicates that
  // round 29 had re-added; round 31 added 27 must-fail
  // cases; round 33 added 10 more must-fail cases; round
  // 34 added 10 more must-fail cases; round 35 added 3
  // more must-fail cases; round 40 added 1 more must-fail
  // case, n_structure_trailing_#, after auditing all 29
  // remaining n_* names — 12 of them were already embedded
  // under a different spelling, 17 cannot be embedded, see
  // the header of `json_spec_data.mbt`). The impl-defined
  // cases are ignored by the conformance test above (they
  // lock no y/n threshold) and are covered by
  // `json_impl_wbtest.mbt`. Raise these numbers when the
  // full 329-file set is embedded.
  assert_eq(json_spec_cases().length(), 287)
}
