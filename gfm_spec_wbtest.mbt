///|
/// GFM conformance against the cmark-gfm public test suite
/// (github/cmark-gfm: test/spec.txt GFM-tagged examples,
/// test/extensions.txt, test/regression.txt GFM-tagged examples
/// — 59 examples in `gfm_spec_cases()`).
///
/// The comparison is honest, not a vanity metric: the test prints
/// the pass count per section and the failing indexes, and the
/// regression floor below is the measured value, not 100%.
/// Known divergences (deliberate, documented in the README):
/// - Footnotes: moonmark renders a simpler footnote section than
///   cmark-gfm (no `data-footnote-*` attributes, no backref index
///   / aria-label, definition bodies are not wrapped in `<p>`,
///   footnote labels are not percent-encoded in hrefs, repeated
///   references share one backref); the cmark-gfm footnote
///   examples therefore fail on exact byte comparison.
/// - Task-list checkboxes in spec.txt: the GFM spec text shows
///   `<input disabled="" type="checkbox">` (attributes in that
///   order, no self-closing slash), while the cmark-gfm binary
///   emits `<input type="checkbox" disabled="" />` — which is
///   what moonmark renders, and what the extensions.txt task-list
///   examples assert. Those 2 spec.txt examples fail only on
///   attribute order and the trailing `/>`; cmark-gfm's own test
///   harness normalises both differences away.
/// - Strikethrough across parsed nodes: `~~**_`this`_**~~`
///   (a strikethrough span whose inside is already emphasis /
///   code) is not recognised, because moonmark applies GFM
///   strikethrough to plain-text runs after CommonMark inline
///   parsing, and the two `~~` end up in different text runs
///   separated by a Strong node. cmark-gfm handles `~` in its
///   delimiter stack, so it matches across the emphasis.
///
/// `render_gfm` is used for every case (all GFM extensions on),
/// exactly as a GFM user would call it. The 648 CommonMark
/// examples in spec.txt and the 15 untagged regression tests are
/// NOT re-run here — they check CommonMark core behaviour and
/// are covered by spec_cases() (655/655 on CommonMark 0.31.2);
/// one of them (`</script>` HTML blocks passing through) is
/// *supposed* to differ under GFM+tagfilter.

///|
test "gfm conformance vs cmark-gfm test suite" {
  let cases = gfm_spec_cases()
  let mut passed = 0
  let failed = []
  let mut idx = 0
  for triple in cases {
    // triple.0 is the section, triple.1 the input, triple.2 expected
    let got = render_gfm(triple.1)
    let want = if triple.2 == "" { "" } else { triple.2 + "\n" }
    if got == want {
      passed += 1
    } else {
      failed.push(idx)
    }
    idx += 1
  }
  println(
    "gfm-spec: " +
    passed.to_string() +
    "/" +
    cases.length().to_string() +
    " passed",
  )
  // Per-section counts.
  let sections = []
  for triple in cases {
    let sec = triple.0
    let mut found = false
    for s in sections {
      if s == sec {
        found = true
      }
    }
    if !found {
      sections.push(sec)
    }
  }
  for sec in sections {
    let mut total = 0
    let mut ok = 0
    for triple in cases {
      if triple.0 == sec {
        total += 1
        let want = if triple.2 == "" { "" } else { triple.2 + "\n" }
        if render_gfm(triple.1) == want {
          ok += 1
        }
      }
    }
    println("  " + sec + ": " + ok.to_string() + "/" + total.to_string())
  }
  let mut shown = 0
  for f in failed {
    if shown >= 40 {
      break
    }
    let triple = cases[f]
    println("--- gfm example " + f.to_string() + " [" + triple.0 + "] ---")
    println("input: " + triple.1)
    println("expected: " + triple.2)
    println("got: " + render_gfm(triple.1))
    shown += 1
  }
  assert_eq(cases.length(), 59)
  // Regression guard: measured floor is 51/59 (86%). The 8
  // failures are the documented divergences above (2 spec.txt
  // task-list examples, 5 footnote-format examples, 1
  // cross-node strikethrough). Raise the floor only when the
  // parser genuinely improves; never lower it to hide a
  // regression.
  assert_true(passed * 100 / cases.length() >= 86)
}
