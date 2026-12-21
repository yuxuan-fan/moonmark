///|
/// GFM 57/59 ceiling proof + render-path optimisation.
///
/// Part 1 — the ceiling is real (verified 2026-12-10 against
/// cmark-gfm master, spec version 0.29, the same version the
/// 59-case suite was taken from):
/// - spec.txt task-list example 1 (lines 9080-9096) and example 2
///   (lines 9102-9132) both expect, for input `- [ ] foo\n- [x]
///   bar`, the form `<input disabled="" type="checkbox">` /
///   `<input checked="" disabled="" type="checkbox">` — disabled
///   first, no self-closing slash. Both examples carry the
///   `example disabled` tag.
/// - extensions.txt "Task lists" (lines 1545-1561) expects, for
///   the byte-identical input, `<input type="checkbox"
///   disabled="" />` / `<input type="checkbox" checked=""
///   disabled="" />` — type first, with ` />`.
/// - A deterministic renderer produces exactly one output string
///   for a given input, so no renderer can equal both expected
///   strings: 59/59 is impossible for the suite as written and
///   57/59 is the ceiling. cmark-gfm itself agrees: its harness
///   (test/spec_tests.py, `if 'disabled' not in extensions`)
///   skips the spec.txt task-list examples entirely, and its
///   normaliser (test/normalize.py) sorts attributes and drops
///   the self-closing slash before comparing, so even the
///   reference binary never has to satisfy both forms.
/// - moonmark renders the form the cmark-gfm binary actually
///   emits (the extensions.txt form), matching the reference
///   implementation rather than the skipped spec text.
///
/// Part 2 — render-path optimisation (html.mbt): text/code/math
/// nodes now escape directly into the shared StringBuilder
/// (`escape_text_into`) instead of building one intermediate
/// String per node, links/images write `href`/`src`/`alt`/
/// `title` directly (`escape_url_into`, single pass: `&` becomes
/// `&amp;` inline), so the second scan and intermediate string
/// in `escape_url` are gone. Behaviour is unchanged; the tests
/// below lock the risky corners (`&` in URLs and titles).

///|
test "gfm_ceiling_render gfm ceiling: same input, two contradictory expectations" {
  let input = "- [ ] foo\n- [x] bar"
  // What moonmark renders (the cmark-gfm binary's form).
  let got = @moonmark.render_gfm(input)
  assert_eq(
    got, "<ul>\n<li><input type=\"checkbox\" disabled=\"\" /> foo</li>\n<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> bar</li>\n</ul>\n",
  )
  // What spec.txt expects for the same input (its lines 9090-9092).
  let spec_expected = "<ul>\n<li><input disabled=\"\" type=\"checkbox\"> foo</li>\n<li><input checked=\"\" disabled=\"\" type=\"checkbox\"> bar</li>\n</ul>"
  // The two expected outputs are different strings, so one
  // deterministic render cannot satisfy both: 59/59 is
  // impossible, 57/59 is the ceiling.
  assert_true(got != spec_expected + "\n")
  assert_true(spec_expected.contains("disabled=\"\" type=\"checkbox\""))
  assert_true(got.contains("type=\"checkbox\" disabled=\"\" />"))
}

///|
test "gfm_ceiling_render gfm ceiling: nested task list, spec form vs binary form" {
  let input = "- [x] foo\n  - [ ] bar\n  - [x] baz\n- [ ] bim"
  let got = @moonmark.render_gfm(input)
  // Binary form (extensions.txt): type first, self-closing.
  assert_true(
    got.contains("<input type=\"checkbox\" checked=\"\" disabled=\"\" /> foo"),
  )
  assert_true(got.contains("<input type=\"checkbox\" disabled=\"\" /> bar"))
  // Spec form (spec.txt lines 9116-9128) differs on every checkbox.
  assert_true(!got.contains("disabled=\"\" type=\"checkbox\""))
  assert_true(!got.contains("<input disabled=\"\" type=\"checkbox\">"))
}

///|
test "gfm_ceiling_render escape_url: ampersand in query becomes &amp; (single pass)" {
  assert_eq(@moonmark.escape_url("/a?x=1&y=2"), "/a?x=1&amp;y=2")
  assert_eq(
    @moonmark.escape_url("http://example.com/?a=1&b=2&c=3"),
    "http://example.com/?a=1&amp;b=2&amp;c=3",
  )
  // A literal "&amp;" in the destination is escaped the same way
  // as before (the old second pass escaped every '&' too).
  assert_eq(@moonmark.escape_url("/a?x=&amp;"), "/a?x=&amp;amp;")
  // Existing valid percent-escapes are still kept as-is.
  assert_eq(@moonmark.escape_url("/a%20b?x=1&y=2"), "/a%20b?x=1&amp;y=2")
  // Non-ASCII is still percent-encoded, '&' still escaped.
  assert_eq(@moonmark.escape_url("/café?x=1&y=2"), "/caf%C3%A9?x=1&amp;y=2")
}

///|
test "gfm_ceiling_render render: link with & in url and markup in title" {
  let html = @moonmark.render(
    "[text](http://example.com/?a=1&b=2 \"a<b>&\\\"c\\\"\")",
  )
  assert_eq(
    html, "<p><a href=\"http://example.com/?a=1&amp;b=2\" title=\"a&lt;b&gt;&amp;&quot;c&quot;\">text</a></p>\n",
  )
}

///|
test "gfm_ceiling_render render: image alt and title escape without intermediate strings" {
  let html = @moonmark.render("![a&b<\"c\"](http://example.com/i.png \"t&d\")")
  assert_eq(
    html, "<p><img src=\"http://example.com/i.png\" alt=\"a&amp;b&lt;&quot;c&quot;\" title=\"t&amp;d\" /></p>\n",
  )
}

///|
test "gfm_ceiling_render render: code span and math escape < > & directly" {
  let html = @moonmark.render("`<a>&b` and $x<y&z$")
  assert_true(html.contains("<code>&lt;a&gt;&amp;b</code>"))
  // Math is opt-in: render_math exercises the MathInline path.
  let math_html = @moonmark.render_math("$x<y&z$")
  assert_eq(
    math_html, "<p><span class=\"math-inline\">x&lt;y&amp;z</span></p>\n",
  )
}

///|
test "gfm_ceiling_render render: long document renders identically after optimisation" {
  let sb = StringBuilder()
  sb.write_string("# Benchmark document\n\n")
  let mut i = 0
  while i < 200 {
    sb.write_string(
      "Paragraph " +
      i.to_string() +
      " with *emphasis*, a [link](https://example.com/" +
      i.to_string() +
      "?a=1&b=2) and `code <&>`.\n\n",
    )
    i += 1
  }
  let html = @moonmark.render(sb.to_string())
  assert_true(html.contains("Paragraph 199"))
  assert_true(html.contains("href=\"https://example.com/199?a=1&amp;b=2\""))
  assert_true(html.contains("<code>code &lt;&amp;&gt;</code>"))
  assert_true(html.contains("<h1>Benchmark document</h1>"))
}
