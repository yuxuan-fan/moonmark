///|
/// more Unicode property escapes — the
/// ECMA-262 binary properties whose tables stay small
/// (plus `Assigned`, derived from the category table),
/// correct `scx=` Script_Extensions (previously read as
/// plain Script), and four-letter script codes.
/// Expectations cross-checked against a reference
/// ECMA-262 engine.

///|
fn regex_binary_properties_pat(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
test "regex_binary_properties regex: Assigned and small binary properties" {
  assert_true(regex_binary_properties_pat("^\\p{Assigned}$", "A"))
  assert_true(!regex_binary_properties_pat("^\\p{Assigned}$", "\u{378}"))
  assert_true(regex_binary_properties_pat("^\\p{Dash}$", "-"))
  assert_true(!regex_binary_properties_pat("^\\p{Dash}$", "a"))
  assert_true(regex_binary_properties_pat("^\\p{Pattern_White_Space}$", "\t"))
  assert_true(regex_binary_properties_pat("^\\p{Pattern_Syntax}$", "+"))
  assert_true(regex_binary_properties_pat("^\\p{Quotation_Mark}$", "\""))
  assert_true(regex_binary_properties_pat("^\\p{Join_Control}$", "\u{200d}"))
  assert_true(
    regex_binary_properties_pat("^\\p{Variation_Selector}$", "\u{fe0f}"),
  )
  assert_true(
    regex_binary_properties_pat("^\\p{Noncharacter_Code_Point}$", "\u{fdd0}"),
  )
  assert_true(
    regex_binary_properties_pat("^\\p{Default_Ignorable_Code_Point}$", "\u{ad}"),
  )
  assert_true(regex_binary_properties_pat("^\\p{Deprecated}$", "\u{149}"))
}

///|
test "regex_binary_properties regex: emoji and CJK binary properties" {
  assert_true(regex_binary_properties_pat("^\\p{Emoji_Presentation}$", "😀"))
  assert_true(!regex_binary_properties_pat("^\\p{Emoji_Presentation}$", "#"))
  assert_true(
    regex_binary_properties_pat("^\\p{Extended_Pictographic}$", "😀"),
  )
  assert_true(regex_binary_properties_pat("^\\p{Emoji_Modifier}$", "\u{1f3fd}"))
  assert_true(regex_binary_properties_pat("^\\p{Emoji_Component}$", "#"))
  assert_true(
    regex_binary_properties_pat("^\\p{Regional_Indicator}$", "\u{1f1e6}"),
  )
  assert_true(regex_binary_properties_pat("^\\p{Ideographic}$", "漢"))
  assert_true(regex_binary_properties_pat("^\\p{Unified_Ideograph}$", "漢"))
  assert_true(regex_binary_properties_pat("^\\p{Radical}$", "\u{2f00}"))
  assert_true(
    regex_binary_properties_pat("^\\p{IDS_Binary_Operator}$", "\u{2ff0}"),
  )
  assert_true(regex_binary_properties_pat("^\\p{Extender}$", "々"))
}

///|
test "regex_binary_properties regex: punctuation and mark binary properties" {
  assert_true(regex_binary_properties_pat("^\\p{Terminal_Punctuation}$", "."))
  assert_true(regex_binary_properties_pat("^\\p{Sentence_Terminal}$", "."))
  assert_true(regex_binary_properties_pat("^\\p{Diacritic}$", "\u{301}"))
  assert_true(regex_binary_properties_pat("^\\p{Soft_Dotted}$", "i"))
  assert_true(
    regex_binary_properties_pat("^\\p{Logical_Order_Exception}$", "\u{e40}"),
  )
  // Loose name matching applies to the new names too.
  assert_true(regex_binary_properties_pat("^\\p{emoji-presentation}$", "😀"))
  assert_true(regex_binary_properties_pat("^[\\p{Dash}]$", "—"))
}

///|
test "regex_binary_properties regex: scx is Script_Extensions, not Script" {
  // U+3001 is used with Han but its Script value is
  // Common, so only scx matches it.
  assert_true(regex_binary_properties_pat("^\\p{scx=Han}$", "、"))
  assert_true(!regex_binary_properties_pat("^\\p{sc=Han}$", "、"))
  assert_true(
    regex_binary_properties_pat("^\\p{Script_Extensions=Latin}$", "\u{301}"),
  )
  assert_true(!regex_binary_properties_pat("^\\p{sc=Latin}$", "\u{301}"))
  assert_true(regex_binary_properties_pat("^\\p{scx=Han}$", "漢"))
}

///|
test "regex_binary_properties regex: four-letter script codes" {
  assert_true(regex_binary_properties_pat("^\\p{sc=Hani}$", "漢"))
  assert_true(regex_binary_properties_pat("^\\p{sc=Latn}$", "a"))
  assert_true(regex_binary_properties_pat("^\\p{scx=Hani}$", "、"))
  assert_true(regex_binary_properties_pat("^\\p{sc=Zyyy}$", "、"))
  assert_true(!regex_binary_properties_pat("^\\p{sc=Hani}$", "a"))
}
