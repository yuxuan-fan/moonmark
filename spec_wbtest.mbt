///|
/// CommonMark spec conformance: run all 655 official examples from
/// spec 0.31.2 and report the honest pass count. The threshold at the
/// end is a regression guard; raise it only when the parser genuinely
/// improves, never to make a bad run look good.

///|
test "spec examples conformance" {
  let cases = spec_cases()
  let mut passed = 0
  let failed = []
  let mut idx = 0
  for pair in cases {
    let md = pair.0
    let expected = pair.1
    let got = render(md)
    let want = if expected == "" { "" } else { expected + "\n" }
    if got == want {
      passed += 1
    } else {
      failed.push(idx)
    }
    idx += 1
  }
  println(
    "spec: " + passed.to_string() + "/" + cases.length().to_string() + " passed",
  )
  let mut shown = 0
  for f in failed {
    if shown >= 10 {
      break
    }
    let pair = cases[f]
    println("--- example " + f.to_string() + " ---")
    println("input: " + pair.0)
    println("expected: " + pair.1)
    println("got: " + render(pair.0))
    shown += 1
  }
  let mut failed_str = "["
  let mut first = true
  for f in failed {
    if !first {
      failed_str += ", "
    }
    failed_str += f.to_string()
    first = false
  }
  failed_str += "]"
  println("failed indexes: " + failed_str)
  assert_eq(cases.length(), 655)
  // Regression guard: measured floor is 655/655 (100%) on CommonMark
  // 0.31.2. Do not lower this number.
  assert_true(passed * 100 / cases.length() >= 100)
}
