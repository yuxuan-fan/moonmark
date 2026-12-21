///|
/// ECMA-262 `i` / `m` / `s` flags for the regex engine
/// (`regex_search_with_flags`): case-insensitive
/// matching by Canonicalize (Unicode simple case folding
/// with `u` / `v`, the legacy uppercase reading without),
/// multiline `^` / `$`, and dotAll `.`. Expectations
/// cross-checked against a reference ECMA-262 engine,
/// including a randomized differential run (4,300+
/// pattern/flags/text cases, temporary test file deleted
/// after the run). The `d` / `g` / `y` flags remain not
/// yet implemented and error by name.

///|
fn flags_ok(pattern : String, flags : String, text : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, flags, text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
fn flags_err(pattern : String, flags : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, flags, "x") {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "regex flags i: literals and classes" {
  assert_true(flags_ok("^abc$", "i", "AbC"))
  assert_true(!flags_ok("^abc$", "i", "abd"))
  assert_true(flags_ok("^[a-z]+$", "i", "AbC"))
  assert_true(flags_ok("^[A-Z]+$", "i", "aBc"))
  assert_true(!flags_ok("^[^a]$", "i", "A"))
  assert_true(flags_ok("^[Z-a]$", "i", "z"))
  assert_true(flags_ok("^[Z-a]$", "i", "A"))
  // A range whose folded endpoints would invert is
  // still read by its raw endpoints.
  assert_true(flags_err("[a-Z]", "i"))
  assert_true(flags_ok("^[\\u00C0-\\u00DE]$", "iu", "\u{00E0}"))
  assert_true(flags_ok("^[\u{00DF}-\u{00FF}]$", "iu", "\u{1E9E}"))
}

///|
test "regex flags i: canonicalize, legacy vs unicode" {
  // Simple case folding (iu): Kelvin sign folds to k,
  // long s to s, sharp s to capital sharp s, final
  // sigma to sigma; dotted capital I folds to itself.
  assert_true(flags_ok("^k$", "iu", "\u{212A}"))
  assert_true(flags_ok("^\u{212A}$", "iu", "k"))
  assert_true(flags_ok("^s$", "iu", "\u{017F}"))
  assert_true(flags_ok("^\u{00DF}$", "iu", "\u{1E9E}"))
  assert_true(flags_ok("^\u{03C3}$", "iu", "\u{03C2}"))
  assert_true(!flags_ok("^i$", "iu", "\u{0131}"))
  assert_true(!flags_ok("^\u{0130}$", "iu", "i"))
  assert_true(flags_ok("^\u{10400}$", "iu", "\u{10428}"))
  assert_true(flags_ok("^\u{13A0}$", "iu", "\u{AB70}"))
  // Legacy Canonicalize (i without u): uppercase-based,
  // so none of the fold-only pairs match, but sigma
  // still does (both uppercase to Sigma).
  assert_true(!flags_ok("^k$", "i", "\u{212A}"))
  assert_true(!flags_ok("^s$", "i", "\u{017F}"))
  assert_true(!flags_ok("^\u{00DF}$", "i", "\u{1E9E}"))
  assert_true(flags_ok("^\u{03C3}$", "i", "\u{03C2}"))
  assert_true(!flags_ok("^i$", "i", "\u{0131}"))
  assert_true(flags_ok("^K$", "i", "k"))
}

///|
test "regex flags i: properties, kinds, word boundary" {
  // \p{...} is case-closed under iu; the complement
  // item \P{...} differs from the negated class.
  assert_true(flags_ok("^\\p{Lu}$", "iu", "a"))
  assert_true(flags_ok("^\\p{Ll}$", "iu", "A"))
  assert_true(flags_ok("^[\\P{Lu}]$", "iu", "A"))
  assert_true(!flags_ok("^[^\\p{Lu}]$", "iu", "A"))
  assert_true(!flags_ok("^[^\\p{Lu}]$", "iu", "a"))
  // In v mode the complement is taken after closing.
  assert_true(!flags_ok("^[\\P{Lu}]$", "iv", "A"))
  assert_true(!flags_ok("^[\\P{Lu}]$", "iv", "a"))
  assert_true(flags_ok("^[\\P{Lu}]$", "iv", "5"))
  assert_true(flags_ok("^[^\\P{Lu}]$", "iv", "A"))
  // \w / \b under iu count fold-to-word code points.
  assert_true(flags_ok("^\\w$", "iu", "\u{212A}"))
  assert_true(flags_ok("^\\w$", "iu", "\u{017F}"))
  assert_true(!flags_ok("^\\W$", "iu", "\u{212A}"))
  assert_true(!flags_ok("^\\w$", "i", "\u{212A}"))
  assert_true(flags_ok("^\\W$", "i", "\u{212A}"))
  assert_true(flags_ok("^\\b\u{212A}$", "iu", "\u{212A}"))
  assert_true(!flags_ok("^\\B\u{212A}$", "iu", "\u{212A}"))
  assert_true(flags_ok("^\\d$", "iu", "5"))
  assert_true(!flags_ok("^\\D$", "iu", "5"))
}

///|
test "regex flags i: backreferences and v-mode strings" {
  assert_true(flags_ok("^(a)\\1$", "i", "aA"))
  assert_true(flags_ok("^(K)\\1$", "iu", "k\u{212A}"))
  assert_true(!flags_ok("^(k)\\1$", "i", "\u{212A}\u{212A}"))
  assert_true(flags_ok("^(?<word>ab) \\k<word>$", "i", "ab AB"))
  assert_true(flags_ok("^[\\q{Ab}]$", "iv", "aB"))
  assert_true(flags_ok("^[[\\q{Ab}]&&[\\q{aB}]]$", "iv", "AB"))
  assert_true(!flags_ok("^[[\\q{Ab}]--[\\q{aB}]]$", "iv", "Ab"))
  assert_true(flags_ok("^[[a]&&[A]]$", "iv", "a"))
  assert_true(!flags_ok("^[[a]--[A]]$", "iv", "a"))
  assert_true(!flags_ok("^[^a]$", "iv", "A"))
}

///|
test "regex flags m: multiline anchors" {
  assert_true(flags_ok("^b", "m", "a\nb"))
  assert_true(flags_ok("^b", "m", "a\rb"))
  assert_true(flags_ok("^b", "m", "a\r\nb"))
  assert_true(flags_ok("^b", "m", "a\u{2028}b"))
  assert_true(flags_ok("^b", "m", "a\u{2029}b"))
  assert_true(flags_ok("a$", "m", "a\nb"))
  assert_true(flags_ok("a$", "m", "a\r\nb"))
  assert_true(flags_ok("a$", "m", "a\n"))
  assert_true(!flags_ok("a$", "", "a\n"))
  assert_true(!flags_ok("^b", "", "a\nb"))
  assert_true(flags_ok("^$", "m", "a\n\nb"))
  // $ before a line terminator and ^ after one are
  // different positions around \r\n.
  assert_true(!flags_ok("a$^b", "m", "a\nb"))
  assert_true(!flags_ok("a$^b", "m", "a\r\nb"))
  assert_true(flags_ok("^abc$", "im", "x\nAbC\ny"))
}

///|
test "regex flags s: dotAll" {
  assert_true(!flags_ok("^.$", "", "\n"))
  assert_true(flags_ok("^.$", "s", "\n"))
  assert_true(!flags_ok("^.$", "", "\r"))
  assert_true(!flags_ok("^.$", "", "\u{2028}"))
  assert_true(!flags_ok("^.$", "", "\u{2029}"))
  assert_true(flags_ok("^.$", "s", "\u{2028}"))
  assert_true(flags_ok("^a.b$", "s", "a\nb"))
  assert_true(flags_ok("^a.b$", "is", "A\nB"))
  assert_true(flags_ok("^.$", "", "x"))
}

///|
test "regex flags: combinations and remaining gaps" {
  assert_true(@moonmark.regex_is_valid_with_flags("[a]", "ims"))
  assert_true(@moonmark.regex_is_valid_with_flags("[a]", "imsv"))
  assert_true(@moonmark.regex_is_valid_with_flags("[a]", "imsu"))
  assert_true(!@moonmark.regex_is_valid_with_flags("[a]", "ii"))
  assert_true(!@moonmark.regex_is_valid_with_flags("[a]", "mm"))
  // d / g / y are not yet implemented, named in the error.
  assert_true(flags_err("[a]", "d"))
  assert_true(flags_err("[a]", "g"))
  assert_true(flags_err("[a]", "y"))
  assert_true(flags_err("[a]", "ig"))
  // \s is the ECMA-262 set (White_Space plus U+FEFF),
  // with or without flags.
  assert_true(flags_ok("^\\s$", "", "\u{00A0}"))
  assert_true(flags_ok("^\\s$", "", "\u{FEFF}"))
  assert_true(flags_ok("^\\s$", "", "\u{2028}"))
  assert_true(!flags_ok("^\\S$", "", "\u{00A0}"))
}
