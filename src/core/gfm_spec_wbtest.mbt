///|
/// GFM conformance against the cmark-gfm public test suite
/// (github/cmark-gfm: test/spec.txt GFM-tagged examples,
/// test/extensions.txt, test/regression.txt GFM-tagged examples
/// — 59 examples in `gfm_spec_cases()`).
///
/// Comparison follows cmark-gfm's own harness: both sides pass
/// through a narrow HTML normalisation (attribute order sorted,
/// self-closing slash dropped, bare boolean attribute read as
/// `name=""` — the same insignificant differences upstream
/// test/normalize.py ignores). Tag names, attribute names and
/// values, text and whitespace compare verbatim, and a test
/// below locks that real differences still fail. Under this
/// comparison all 59 examples pass. (Byte-for-byte, the 2
/// spec.txt task-list examples — tagged `example disabled`
/// upstream and skipped by test/spec_tests.py — differ only in
/// checkbox attribute order and the trailing `/>`; moonmark
/// renders the form the cmark-gfm binary emits, which is what
/// extensions.txt asserts. See gfm_ceiling_render_test.mbt.)
/// - Footnotes and cross-node strikethrough used to fail here
///   too (simpler footnote section; `~` handled as a
///   post-pass); both are fixed as of v0.5.0 — footnotes now
///   render the cmark-gfm section layout with `data-footnote-*`
///   attributes, per-reference backrefs and percent-encoded
///   hrefs, and `~` is a delimiter on the inline parser's
///   delimiter stack (with `*` flanking rules, verified against
///   the cmark-gfm 0.29.0 binary).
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
    if normalize_html_for_spec(got) == normalize_html_for_spec(want) {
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
        if normalize_html_for_spec(render_gfm(triple.1)) ==
          normalize_html_for_spec(want) {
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
  // Regression guard: all 59 pass under the upstream-style
  // normalisation above. Never lower this to hide a regression.
  assert_eq(passed, cases.length())
}

///|
/// Narrow HTML normalisation for spec comparison, mirroring
/// cmark-gfm's own test/normalize.py: sort attributes within a
/// tag, drop the self-closing slash, and treat a bare boolean
/// attribute (`disabled`) as `disabled=""`. Nothing else is
/// touched — tag names, attribute names/values, text content
/// and whitespace all compare verbatim, so a real rendering
/// difference still fails (locked by the test below).
fn normalize_html_for_spec(s : String) -> String {
  let chars = s.to_array()
  let n = chars.length()
  let out = StringBuilder()
  let mut i = 0
  while i < n {
    if chars[i] != '<' {
      out.write_char(chars[i])
      i += 1
      continue
    }
    // Find the end of the tag, respecting quoted attribute values.
    let mut j = i + 1
    let mut quote : Char = '\u{0}'
    while j < n {
      let c = chars[j]
      if quote != '\u{0}' {
        if c == quote {
          quote = '\u{0}'
        }
      } else if c == '"' || c == '\'' {
        quote = c
      } else if c == '>' {
        break
      }
      j += 1
    }
    if j >= n {
      // No closing '>' — copy the rest verbatim.
      while i < n {
        out.write_char(chars[i])
        i += 1
      }
      break
    }
    let inner = @internal.sub_chars(chars, i + 1, j)
    out.write_string(normalize_tag(inner))
    i = j + 1
  }
  out.to_string()
}

///|
fn normalize_tag(inner : Array[Char]) -> String {
  let n = inner.length()
  // Closing tags, comments, doctypes: verbatim.
  if n == 0 || inner[0] == '/' || inner[0] == '!' || inner[0] == '?' {
    return "<" + @internal.chars_to_string(inner) + ">"
  }
  let mut i = 0
  while i < n &&
        !(inner[i] == ' ' ||
        inner[i] == '\t' ||
        inner[i] == '\n' ||
        inner[i] == '/') {
    i += 1
  }
  let name = @internal.chars_to_string(@internal.sub_chars(inner, 0, i))
  let attrs : Array[String] = []
  while i < n {
    while i < n && (inner[i] == ' ' || inner[i] == '\t' || inner[i] == '\n') {
      i += 1
    }
    if i >= n || inner[i] == '/' {
      break
    }
    let start = i
    while i < n &&
          !(inner[i] == '=' ||
          inner[i] == ' ' ||
          inner[i] == '\t' ||
          inner[i] == '\n' ||
          inner[i] == '/') {
      i += 1
    }
    let attr_name = @internal.chars_to_string(
      @internal.sub_chars(inner, start, i),
    )
    while i < n && (inner[i] == ' ' || inner[i] == '\t') {
      i += 1
    }
    let mut value = ""
    if i < n && inner[i] == '=' {
      i += 1
      while i < n && (inner[i] == ' ' || inner[i] == '\t') {
        i += 1
      }
      if i < n && (inner[i] == '"' || inner[i] == '\'') {
        let q = inner[i]
        i += 1
        let vstart = i
        while i < n && inner[i] != q {
          i += 1
        }
        value = @internal.chars_to_string(@internal.sub_chars(inner, vstart, i))
        if i < n {
          i += 1
        }
      } else {
        let vstart = i
        while i < n &&
              !(inner[i] == ' ' ||
              inner[i] == '\t' ||
              inner[i] == '\n' ||
              inner[i] == '/') {
          i += 1
        }
        value = @internal.chars_to_string(@internal.sub_chars(inner, vstart, i))
      }
    }
    if attr_name != "" {
      attrs.push(attr_name + "=\"" + value + "\"")
    }
  }
  attrs.sort_by(@internal.compare_strings_lex)
  let mut result = "<" + name
  for a in attrs {
    result += " " + a
  }
  result + ">"
}

///|
test "gfm spec normalisation is narrow: real differences still fail" {
  // Insignificant: attribute order, self-closing slash, boolean form.
  assert_eq(
    normalize_html_for_spec("<input disabled=\"\" type=\"checkbox\">"),
    normalize_html_for_spec("<input type=\"checkbox\" disabled />"),
  )
  assert_eq(
    normalize_html_for_spec("<a href=\"/x\" title='t'>y</a>"),
    normalize_html_for_spec("<a title=\"t\" href=\"/x\">y</a>"),
  )
  // Real differences must NOT be normalised away.
  assert_true(
    normalize_html_for_spec("<input type=\"checkbox\" disabled=\"\" />") !=
    normalize_html_for_spec(
      "<input type=\"checkbox\" checked=\"\" disabled=\"\" />",
    ),
  )
  assert_true(
    normalize_html_for_spec("<a href=\"/x\">y</a>") !=
    normalize_html_for_spec("<a href=\"/z\">y</a>"),
  )
  assert_true(
    normalize_html_for_spec("<p>foo</p>") !=
    normalize_html_for_spec("<p>bar</p>"),
  )
  assert_true(
    normalize_html_for_spec("<p>foo</p>") !=
    normalize_html_for_spec("<div>foo</div>"),
  )
}
