///|
/// ECMA-262 Annex B decimal escapes. A decimal
/// escape naming a group the pattern defines is a
/// backreference (any number of digits, so `\10` can be
/// group 10); one naming no group is a legacy octal
/// escape, and `\8` / `\9` with no such group are the
/// literal digits. Inside a character class the octal
/// reading always applies. Expectations cross-checked
/// against a reference ECMA-262 engine.

///|
fn regex_decimal_escapes_pat(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
test "regex_decimal_escapes regex: backreferences beyond group 9" {
  let ten = "^(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)\\10$"
  assert_true(regex_decimal_escapes_pat(ten, "abcdefghijj"))
  assert_true(!regex_decimal_escapes_pat(ten, "abcdefghiji"))
  let twelve = "^(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)(l)\\12$"
  assert_true(regex_decimal_escapes_pat(twelve, "abcdefghijkll"))
  // Forward reference to a two-digit group: the group has
  // not participated yet, so the reference matches empty.
  assert_true(
    regex_decimal_escapes_pat(
      "^\\10(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)$", "abcdefghij",
    ),
  )
  // A quantifier binds to the whole backreference.
  assert_true(
    regex_decimal_escapes_pat(
      "^(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)\\10+$", "abcdefghijjjj",
    ),
  )
}

///|
test "regex_decimal_escapes regex: decimal escape naming no group is octal" {
  // Fewer than ten groups: `\10` is U+0008, not group 1
  // followed by `0`.
  assert_true(regex_decimal_escapes_pat("^(a)\\10$", "a\u{8}"))
  assert_true(!regex_decimal_escapes_pat("^(a)\\10$", "aa0"))
  assert_true(regex_decimal_escapes_pat("^\\11$", "\u{9}"))
  assert_true(regex_decimal_escapes_pat("^\\123$", "S"))
  // Even with twelve groups, 123 names no group, so the
  // octal reading wins over group 12 followed by `3`.
  assert_true(
    regex_decimal_escapes_pat(
      "^(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)(k)(l)\\123$", "abcdefghijklS",
    ),
  )
  // First digit 4-7 takes two octal digits; the rest of
  // the digit run stays in the pattern.
  assert_true(regex_decimal_escapes_pat("^\\400$", " 0"))
  assert_true(regex_decimal_escapes_pat("^\\777$", "?7"))
  assert_true(regex_decimal_escapes_pat("^\\377$", "\u{ff}"))
  // `\18`: octal U+0001, then a literal `8` the
  // quantifier binds to.
  assert_true(regex_decimal_escapes_pat("^\\18+$", "\u{1}888"))
  assert_true(regex_decimal_escapes_pat("^\\10+$", "\u{8}\u{8}"))
}

///|
test "regex_decimal_escapes regex: octal escapes starting with 0" {
  assert_true(regex_decimal_escapes_pat("^\\0$", "\u{0}"))
  assert_true(regex_decimal_escapes_pat("^\\01$", "\u{1}"))
  assert_true(regex_decimal_escapes_pat("^\\012$", "\n"))
  assert_true(regex_decimal_escapes_pat("^\\0123$", "\n3"))
  // 8 is not an octal digit: NUL, then a literal `8`.
  assert_true(regex_decimal_escapes_pat("^\\08$", "\u{0}8"))
  assert_true(regex_decimal_escapes_pat("^\\0000$", "\u{0}0"))
}

///|
test "regex_decimal_escapes regex: backslash-8 and backslash-9" {
  assert_true(regex_decimal_escapes_pat("^\\8$", "8"))
  assert_true(regex_decimal_escapes_pat("^\\9$", "9"))
  assert_true(regex_decimal_escapes_pat("^(a)\\8$", "a8"))
  // With eight groups, `\8` is a backreference again.
  assert_true(
    regex_decimal_escapes_pat("^(a)(b)(c)(d)(e)(f)(g)(h)\\8$", "abcdefghh"),
  )
  assert_true(
    !regex_decimal_escapes_pat("^(a)(b)(c)(d)(e)(f)(g)(h)\\8$", "abcdefgh8"),
  )
}

///|
test "regex_decimal_escapes regex: octal escapes inside character classes" {
  assert_true(regex_decimal_escapes_pat("^[\\1]$", "\u{1}"))
  assert_true(regex_decimal_escapes_pat("^[\\10]$", "\u{8}"))
  assert_true(regex_decimal_escapes_pat("^[\\8]$", "8"))
  assert_true(regex_decimal_escapes_pat("^[\\0]$", "\u{0}"))
  // In a class, `\18` is two members: U+0001 and `8`.
  assert_true(regex_decimal_escapes_pat("^[\\18]$", "\u{1}"))
  assert_true(regex_decimal_escapes_pat("^[\\18]$", "8"))
  // An octal escape can be a range endpoint.
  assert_true(regex_decimal_escapes_pat("^[\\101-\\103]$", "B"))
  assert_true(!regex_decimal_escapes_pat("^[\\101-\\103]$", "D"))
}

///|
test "regex_decimal_escapes regex: group pre-scan skips classes and escapes" {
  // The `(` in the class and the escaped `\(` are not
  // groups, so `\2` names no group and reads as octal.
  assert_true(regex_decimal_escapes_pat("^[(](a)\\2$", "(a\u{2}"))
  assert_true(regex_decimal_escapes_pat("^\\((a)\\2$", "(a\u{2}"))
  // Non-capturing and lookaround groups do not count.
  assert_true(regex_decimal_escapes_pat("^(?:a)(?=b)(b)\\2$", "ab\u{2}"))
  // A named group counts.
  assert_true(regex_decimal_escapes_pat("^(?<x>a)(b)\\2$", "abb"))
}
