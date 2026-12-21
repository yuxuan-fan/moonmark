///|
/// Round 160: the remaining ECMA-262 binary properties
/// (ID_Start / ID_Continue / XID_*, Grapheme_Base /
/// Grapheme_Extend, Cased, Case_Ignorable, the
/// Changes_When_* family, Bidi_Control, Bidi_Mirrored),
/// completing the ECMA-262 binary-property set, plus the
/// PropertyAliases short names for every binary property.
/// Expectations cross-checked against a reference
/// ECMA-262 engine; the generated delta/mask tables are
/// verified exact at generation time
/// (scripts/gen_unicode_props.mjs).

///|
fn r160_pat(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
test "r160 regex: ID_Start / ID_Continue / XID" {
  assert_true(r160_pat("^\\p{ID_Start}$", "a"))
  assert_true(!r160_pat("^\\p{ID_Start}$", "5"))
  assert_true(!r160_pat("^\\p{ID_Start}$", "_"))
  assert_true(r160_pat("^\\p{ID_Continue}$", "5"))
  assert_true(r160_pat("^\\p{ID_Continue}$", "_"))
  assert_true(r160_pat("^\\p{ID_Continue}$", "\u{300}"))
  // U+00B7 is ID_Continue only, not ID_Start.
  assert_true(!r160_pat("^\\p{ID_Start}$", "\u{b7}"))
  assert_true(r160_pat("^\\p{ID_Continue}$", "\u{b7}"))
  // U+037A is ID_Start but excluded from XID_Start.
  assert_true(r160_pat("^\\p{ID_Start}$", "\u{37a}"))
  assert_true(!r160_pat("^\\p{XID_Start}$", "\u{37a}"))
  assert_true(r160_pat("^\\p{ID_Continue}$", "\u{37a}"))
  assert_true(!r160_pat("^\\p{XID_Continue}$", "\u{37a}"))
  assert_true(r160_pat("^\\p{XID_Start}$", "a"))
  assert_true(r160_pat("^\\p{IDS}$", "a"))
  assert_true(r160_pat("^\\p{XIDC}$", "5"))
  assert_true(r160_pat("^[\\p{ID_Start}][\\p{ID_Continue}]*$", "abc123"))
  assert_true(!r160_pat("^[\\p{ID_Start}][\\p{ID_Continue}]*$", "1abc"))
}

///|
test "r160 regex: Grapheme_Base / Grapheme_Extend" {
  assert_true(r160_pat("^\\p{Grapheme_Base}$", "a"))
  assert_true(r160_pat("^\\p{Grapheme_Base}$", " "))
  assert_true(!r160_pat("^\\p{Grapheme_Base}$", "\u{300}"))
  assert_true(r160_pat("^\\p{Grapheme_Extend}$", "\u{300}"))
  assert_true(r160_pat("^\\p{Grapheme_Extend}$", "\u{345}"))
  assert_true(!r160_pat("^\\p{Grapheme_Base}$", "\u{7f}"))
  assert_true(!r160_pat("^\\p{Grapheme_Base}$", "\u{378}"))
  assert_true(!r160_pat("^\\p{Grapheme_Base}$", "\u{ad}"))
  assert_true(r160_pat("^\\p{Gr_Base}$", "a"))
  assert_true(r160_pat("^\\p{Gr_Ext}$", "\u{300}"))
}

///|
test "r160 regex: Cased / Case_Ignorable" {
  assert_true(r160_pat("^\\p{Cased}$", "A"))
  assert_true(r160_pat("^\\p{Cased}$", "a"))
  assert_true(r160_pat("^\\p{Cased}$", "\u{345}"))
  assert_true(!r160_pat("^\\p{Cased}$", "5"))
  assert_true(r160_pat("^\\p{Case_Ignorable}$", "\u{300}"))
  assert_true(r160_pat("^\\p{Case_Ignorable}$", "\u{ad}"))
  assert_true(r160_pat("^\\p{Case_Ignorable}$", "\u{b7}"))
  assert_true(!r160_pat("^\\p{Case_Ignorable}$", "a"))
  assert_true(r160_pat("^\\p{CI}$", "\u{300}"))
}

///|
test "r160 regex: Changes_When family" {
  // 'A' changes when lowercased / casefolded, not uppercased.
  assert_true(r160_pat("^\\p{Changes_When_Lowercased}$", "A"))
  assert_true(!r160_pat("^\\p{Changes_When_Uppercased}$", "A"))
  assert_true(r160_pat("^\\p{Changes_When_Casefolded}$", "A"))
  assert_true(r160_pat("^\\p{Changes_When_Casemapped}$", "A"))
  // 'a' changes when uppercased / titlecased only.
  assert_true(r160_pat("^\\p{Changes_When_Uppercased}$", "a"))
  assert_true(r160_pat("^\\p{Changes_When_Titlecased}$", "a"))
  assert_true(!r160_pat("^\\p{Changes_When_Lowercased}$", "a"))
  assert_true(!r160_pat("^\\p{Changes_When_Casefolded}$", "a"))
  // U+00DF changes under every mapping but NFKC aside.
  assert_true(r160_pat("^\\p{Changes_When_Casefolded}$", "\u{df}"))
  assert_true(r160_pat("^\\p{Changes_When_NFKC_Casefolded}$", "\u{df}"))
  // U+00B2 changes only under NFKC casefolding.
  assert_true(!r160_pat("^\\p{Changes_When_Casemapped}$", "\u{b2}"))
  assert_true(r160_pat("^\\p{Changes_When_NFKC_Casefolded}$", "\u{b2}"))
  assert_true(r160_pat("^\\p{CWL}$", "A"))
  assert_true(r160_pat("^\\p{CWKCF}$", "\u{b2}"))
  assert_true(!r160_pat("^\\p{Changes_When_Casemapped}$", "5"))
}

///|
test "r160 regex: Bidi_Control / Bidi_Mirrored" {
  assert_true(r160_pat("^\\p{Bidi_Control}$", "\u{200e}"))
  assert_true(!r160_pat("^\\p{Bidi_Control}$", "a"))
  assert_true(r160_pat("^\\p{Bidi_Mirrored}$", "("))
  assert_true(r160_pat("^\\p{Bidi_Mirrored}$", "<"))
  assert_true(!r160_pat("^\\p{Bidi_Mirrored}$", "a"))
  assert_true(r160_pat("^\\p{Bidi_C}$", "\u{200e}"))
  assert_true(r160_pat("^\\p{Bidi_M}$", ")"))
}

///|
test "r160 regex: binary property short aliases" {
  assert_true(r160_pat("^\\p{Upper}$", "A"))
  assert_true(r160_pat("^\\p{Lower}$", "a"))
  assert_true(r160_pat("^\\p{WSpace}$", " "))
  assert_true(r160_pat("^\\p{Hex}$", "f"))
  assert_true(r160_pat("^\\p{Join_C}$", "\u{200d}"))
  assert_true(r160_pat("^\\p{VS}$", "\u{fe0f}"))
  assert_true(r160_pat("^\\p{RI}$", "\u{1f1e6}"))
  assert_true(r160_pat("^\\p{ExtPict}$", "\u{1f600}"))
  assert_true(r160_pat("^\\p{Pat_WS}$", "\t"))
  assert_true(r160_pat("^\\p{Pat_Syn}$", "+"))
  assert_true(r160_pat("^\\p{QMark}$", "\""))
  assert_true(r160_pat("^\\p{DI}$", "\u{ad}"))
  assert_true(r160_pat("^\\p{NChar}$", "\u{fdd0}"))
  assert_true(r160_pat("^\\p{EPres}$", "\u{1f600}"))
}
