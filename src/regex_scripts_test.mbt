///|
/// every Unicode script value for `\p{sc=...}`
/// / `\p{scx=...}` (175 scripts, long names and
/// four-letter codes), replacing the previous 19-script
/// subset. The generated tables are verified at
/// generation time: Script values partition the code
/// space exactly and each Script_Extensions set
/// reconstructs from its stored deltas
/// (scripts/gen_unicode_props.mjs). Bare script names
/// (`\p{Han}`) are now rejected, as ECMA-262 requires.
/// Expectations cross-checked against a reference
/// ECMA-262 engine.

///|
fn regex_scripts_pat(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
fn regex_scripts_err(pattern : String) -> Bool {
  match @moonmark.regex_search(pattern, "x") {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "regex_scripts regex: scripts beyond the old subset" {
  assert_true(regex_scripts_pat("^\\p{sc=Bengali}$", "\u{995}"))
  assert_true(regex_scripts_pat("^\\p{sc=Tamil}$", "\u{b95}"))
  assert_true(regex_scripts_pat("^\\p{sc=Yi}$", "\u{a000}"))
  assert_true(regex_scripts_pat("^\\p{sc=Tangut}$", "\u{18800}"))
  assert_true(regex_scripts_pat("^\\p{sc=Egyptian_Hieroglyphs}$", "\u{13000}"))
  assert_true(regex_scripts_pat("^\\p{sc=Cuneiform}$", "\u{12000}"))
  assert_true(regex_scripts_pat("^\\p{sc=Braille}$", "\u{2800}"))
  assert_true(regex_scripts_pat("^\\p{sc=Brai}$", "\u{2800}"))
  assert_true(regex_scripts_pat("^\\p{sc=Ahom}$", "\u{11700}"))
  assert_true(!regex_scripts_pat("^\\p{sc=Bengali}$", "a"))
  assert_true(regex_scripts_pat("^\\p{sc=Latin}$", "a"))
  assert_true(regex_scripts_pat("^\\p{sc=Han}$", "\u{6f22}"))
}

///|
test "regex_scripts regex: newest scripts and Unknown" {
  assert_true(regex_scripts_pat("^\\p{sc=Garay}$", "\u{10d40}"))
  assert_true(regex_scripts_pat("^\\p{sc=Gara}$", "\u{10d40}"))
  assert_true(regex_scripts_pat("^\\p{sc=Sunuwar}$", "\u{11bc0}"))
  assert_true(regex_scripts_pat("^\\p{sc=Sunu}$", "\u{11bc0}"))
  assert_true(regex_scripts_pat("^\\p{sc=Beria_Erfe}$", "\u{16ea0}"))
  assert_true(regex_scripts_pat("^\\p{sc=Sidetic}$", "\u{10940}"))
  assert_true(regex_scripts_pat("^\\p{sc=Tolong_Siki}$", "\u{11db0}"))
  assert_true(regex_scripts_pat("^\\p{sc=Tai_Yo}$", "\u{1e6c0}"))
  assert_true(regex_scripts_pat("^\\p{sc=Khitan_Small_Script}$", "\u{16fe4}"))
  assert_true(regex_scripts_pat("^\\p{sc=Unknown}$", "\u{378}"))
  assert_true(regex_scripts_pat("^\\p{sc=Zzzz}$", "\u{10ffff}"))
  assert_true(!regex_scripts_pat("^\\p{sc=Unknown}$", "a"))
}

///|
test "regex_scripts regex: Script_Extensions deltas" {
  // U+3001 is used with Han but its Script is Common.
  assert_true(regex_scripts_pat("^\\p{scx=Han}$", "\u{3001}"))
  assert_true(!regex_scripts_pat("^\\p{sc=Han}$", "\u{3001}"))
  // Combining marks: sc=Inherited, but scx lists the
  // scripts they are used with, so scx=Inherited and
  // scx=Common are subsets, not supersets.
  assert_true(regex_scripts_pat("^\\p{sc=Inherited}$", "\u{300}"))
  assert_true(!regex_scripts_pat("^\\p{scx=Inherited}$", "\u{300}"))
  assert_true(regex_scripts_pat("^\\p{scx=Inherited}$", "\u{30f}"))
  assert_true(regex_scripts_pat("^\\p{scx=Latin}$", "\u{300}"))
  assert_true(regex_scripts_pat("^\\p{sc=Common}$", "\u{b7}"))
  assert_true(!regex_scripts_pat("^\\p{scx=Common}$", "\u{b7}"))
  assert_true(regex_scripts_pat("^\\p{sc=Common}$", "0"))
  assert_true(regex_scripts_pat("^\\p{scx=Common}$", "0"))
}

///|
test "regex_scripts regex: bare script names rejected" {
  assert_true(regex_scripts_err("^\\p{Han}$"))
  assert_true(regex_scripts_err("^\\p{Latin}$"))
  assert_true(regex_scripts_err("^\\p{sc=Nope}$"))
  assert_true(regex_scripts_err("^\\p{scx=Hrkt}$"))
  // Bare categories and binary properties still work.
  assert_true(regex_scripts_pat("^\\p{Lu}$", "A"))
  assert_true(regex_scripts_pat("^\\p{Alphabetic}$", "a"))
}
