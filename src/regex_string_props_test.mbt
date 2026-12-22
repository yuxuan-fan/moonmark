///|
/// ECMA-262 Unicode properties of strings — the
/// `v`-mode `\p{Basic_Emoji}`, `\p{RGI_Emoji}` and kin
/// (Unicode 17.0 emoji sequences; tables in
/// `unicode_string_props.mbt`). Inside classes they
/// take part in set operations as sets of strings;
/// standing alone they are atoms matching any of
/// their sequences. Without the `v` flag, and under
/// `\P{...}`, they error by name. Expectations
/// cross-checked against a reference ECMA-262 engine,
/// including every one of the 3953 sequences, their
/// truncations and extensions, and generated
/// set-operation combinations (temporary differential
/// test, removed after passing).

///|
fn regex_string_props_v(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, "v", text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
fn regex_string_props_err(pattern : String, flags : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, flags, "x") {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn regex_string_props_exec_len(
  pattern : String,
  flags : String,
  text : String,
) -> Int32 {
  match @moonmark.regex_exec(pattern, flags, text, 0) {
    Err(_) => -1
    Ok(exec) =>
      match exec.match_ {
        None => -2
        Some(m) => m.text.to_array().length()
      }
  }
}

///|
test "regex string props: the seven properties" {
  // Basic_Emoji: single code points and U+FE0F
  // presentation sequences, not the bare base.
  assert_true(regex_string_props_v("^[\\p{Basic_Emoji}]$", "😀"))
  assert_true(regex_string_props_v("^[\\p{Basic_Emoji}]$", "❤️"))
  assert_true(!regex_string_props_v("^[\\p{Basic_Emoji}]$", "❤"))
  assert_true(regex_string_props_v("^[\\p{Basic_Emoji}]$", "©️"))
  assert_true(!regex_string_props_v("^[\\p{Basic_Emoji}]$", "👍🏽"))
  assert_true(!regex_string_props_v("^[\\p{Basic_Emoji}]$", "1️⃣"))
  assert_true(!regex_string_props_v("^[\\p{Basic_Emoji}]$", "🇺🇸"))
  // Emoji_Keycap_Sequence: [#*0-9] U+FE0F U+20E3.
  assert_true(regex_string_props_v("^[\\p{Emoji_Keycap_Sequence}]$", "1️⃣"))
  assert_true(regex_string_props_v("^[\\p{Emoji_Keycap_Sequence}]$", "#️⃣"))
  assert_true(regex_string_props_v("^[\\p{Emoji_Keycap_Sequence}]$", "*️⃣"))
  assert_true(!regex_string_props_v("^[\\p{Emoji_Keycap_Sequence}]$", "1"))
  assert_true(
    !regex_string_props_v("^[\\p{Emoji_Keycap_Sequence}]$", "a️⃣"),
  )
  // RGI_Emoji_Modifier_Sequence: base + skin tone.
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji_Modifier_Sequence}]$", "👍🏽"),
  )
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji_Modifier_Sequence}]$", "👍"),
  )
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji_Modifier_Sequence}]$", "😀🏽"),
  )
  // RGI_Emoji_Flag_Sequence: regional-indicator pairs
  // for assigned region codes only.
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji_Flag_Sequence}]$", "🇺🇸"),
  )
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji_Flag_Sequence}]$", "🇨🇦"),
  )
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji_Flag_Sequence}]$", "🇺"))
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji_Flag_Sequence}]$", "🇦🇦"),
  )
  // RGI_Emoji_Tag_Sequence: England / Scotland / Wales.
  assert_true(
    regex_string_props_v(
      "^[\\p{RGI_Emoji_Tag_Sequence}]$", "🏴\u{E0067}\u{E0062}\u{E0065}\u{E006E}\u{E0067}\u{E007F}",
    ),
  )
  assert_true(
    regex_string_props_v(
      "^[\\p{RGI_Emoji_Tag_Sequence}]$", "🏴\u{E0067}\u{E0062}\u{E0073}\u{E0063}\u{E0074}\u{E007F}",
    ),
  )
  assert_true(
    !regex_string_props_v(
      "^[\\p{RGI_Emoji_Tag_Sequence}]$", "🏴\u{E0067}\u{E0062}\u{E0075}\u{E0073}\u{E0061}\u{E007F}",
    ),
  )
  // RGI_Emoji_ZWJ_Sequence.
  assert_true(
    regex_string_props_v(
      "^[\\p{RGI_Emoji_ZWJ_Sequence}]$", "👨‍👩‍👧",
    ),
  )
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji_ZWJ_Sequence}]$", "🏳️‍🌈"),
  )
  assert_true(
    regex_string_props_v(
      "^[\\p{RGI_Emoji_ZWJ_Sequence}]$", "🧑‍🧑‍🧒",
    ),
  )
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji_ZWJ_Sequence}]$", "👨"))
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji_ZWJ_Sequence}]$", "😀‍😀"),
  )
  // RGI_Emoji is the union of the six.
  for
    text in [
      "😀", "❤️", "1️⃣", "👍🏽", "🇺🇸", "👨‍👩‍👧",
    ] {
    assert_true(regex_string_props_v("^[\\p{RGI_Emoji}]$", text))
  }
  assert_true(
    regex_string_props_v(
      "^[\\p{RGI_Emoji}]$", "🏴\u{E0067}\u{E0062}\u{E0077}\u{E006C}\u{E0073}\u{E007F}",
    ),
  )
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}]$", "❤"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}]$", "a"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}]$", ""))
}

///|
test "regex string props: standalone atoms and longest match" {
  assert_true(regex_string_props_v("^\\p{RGI_Emoji}$", "🇺🇸"))
  assert_true(regex_string_props_v("^\\p{Basic_Emoji}$", "❤️"))
  assert_true(regex_string_props_v("^\\p{RGI_Emoji}+$", "😀🇺🇸👍🏽"))
  assert_true(regex_string_props_v("^(\\p{RGI_Emoji})\\1$", "🇺🇸🇺🇸"))
  assert_true(regex_string_props_v("^(?:\\p{Basic_Emoji}|x)$", "❤️"))
  assert_true(regex_string_props_v("(?<=\\p{RGI_Emoji})x", "🇺🇸x"))
  // The longest sequence wins, in a class union too,
  // whichever order the properties are written in.
  assert_eq(
    regex_string_props_exec_len(
      "^([\\p{Basic_Emoji}\\p{RGI_Emoji}])$", "v", "👍🏽",
    ),
    2,
  )
  assert_eq(
    regex_string_props_exec_len(
      "^([\\p{RGI_Emoji}\\p{Basic_Emoji}])$", "v", "👨‍👩‍👧",
    ),
    5,
  )
  assert_eq(
    regex_string_props_exec_len("^[\\p{RGI_Emoji}]", "v", "🇺🇸x"),
    2,
  )
  // A shorter member stays available when the longest
  // leads nowhere.
  assert_true(regex_string_props_v("^([\\p{RGI_Emoji}])🏽$", "👍🏽"))
  assert_true(regex_string_props_v("^[[\\p{RGI_Emoji}]🇺]🇸$", "🇺🇸"))
  assert_true(regex_string_props_v("^([\\p{RGI_Emoji}]+)(😀)$", "😀😀"))
  assert_true(regex_string_props_v("^([\\p{RGI_Emoji}]+?)(😀)$", "😀😀"))
  assert_true(regex_string_props_v("^[\\p{RGI_Emoji}]{2}$", "🇺🇸🇨🇦"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}]+$", "🇺🇸🇨"))
  // Captures and `d` indices are code-point units.
  match @moonmark.regex_exec("^([\\p{RGI_Emoji}])(x)$", "vd", "🇺🇸x", 0) {
    Ok(exec) =>
      match exec.match_ {
        Some(m) => {
          assert_eq(m.index, 0)
          assert_eq(m.end_index, 3)
          assert_eq(m.groups[0], Some("🇺🇸"))
          match m.indices {
            Some(indices) => {
              assert_eq(indices[0], Some((0, 3)))
              assert_eq(indices[1], Some((0, 2)))
              assert_eq(indices[2], Some((2, 3)))
            }
            None => assert_true(false)
          }
        }
        None => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  // matchAll iterates whole sequences.
  match @moonmark.regex_match_all("[\\p{RGI_Emoji}]", "vg", "a😀b🇺🇸c") {
    Ok(matches) => {
      assert_eq(matches.length(), 2)
      assert_eq(matches[0].index, 1)
      assert_eq(matches[1].index, 3)
      assert_eq(matches[1].text, "🇺🇸")
    }
    Err(_) => assert_true(false)
  }
}

///|
test "regex string props: set operations" {
  // Intersection keeps the sequences both sides hold.
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji}&&\\p{Basic_Emoji}]$", "😀"),
  )
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji}&&\\p{Basic_Emoji}]$", "❤️"),
  )
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji}&&\\p{Basic_Emoji}]$", "🇺🇸"),
  )
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji}&&\\p{Basic_Emoji}]$", "👍🏽"),
  )
  assert_true(
    regex_string_props_v(
      "^[[\\p{RGI_Emoji}]&&[\\p{RGI_Emoji_Flag_Sequence}]]$", "🇺🇸",
    ),
  )
  // Subtraction removes sequences.
  assert_true(
    !regex_string_props_v("^[\\p{RGI_Emoji}--\\p{Basic_Emoji}]$", "😀"),
  )
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji}--\\p{Basic_Emoji}]$", "🇺🇸"),
  )
  assert_true(
    regex_string_props_v("^[\\p{RGI_Emoji}--\\p{Basic_Emoji}]$", "👍🏽"),
  )
  assert_true(
    !regex_string_props_v(
      "^[[\\p{RGI_Emoji}]--[\\p{RGI_Emoji_Flag_Sequence}]]$", "🇺🇸",
    ),
  )
  assert_true(
    !regex_string_props_v("^[\\p{Basic_Emoji}--\\p{RGI_Emoji}]$", "😀"),
  )
  // With \q strings and single characters.
  assert_true(regex_string_props_v("^[\\p{RGI_Emoji}&&\\q{😀}]$", "😀"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}--\\q{😀}]$", "😀"))
  assert_true(regex_string_props_v("^[\\p{RGI_Emoji}--\\q{😀}]$", "🇺🇸"))
  assert_true(regex_string_props_v("^[[\\p{RGI_Emoji}a]--[a]]$", "🇺🇸"))
  assert_true(!regex_string_props_v("^[[\\p{RGI_Emoji}a]--[a]]$", "a"))
  assert_true(regex_string_props_v("^[[a\\p{RGI_Emoji}]&&[a😀]]$", "a"))
  assert_true(
    !regex_string_props_v("^[[a\\p{RGI_Emoji}]&&[a😀]]$", "🇺🇸"),
  )
  // With single-character properties: only the
  // single-character sequences can survive an
  // intersection, and subtraction removes just those.
  assert_true(regex_string_props_v("^[\\p{Basic_Emoji}&&\\p{Emoji}]$", "😀"))
  assert_true(
    !regex_string_props_v("^[\\p{Basic_Emoji}&&\\p{Emoji}]$", "❤️"),
  )
  assert_true(
    regex_string_props_v("^[\\p{Basic_Emoji}--\\p{Emoji}]$", "❤️"),
  )
  assert_true(!regex_string_props_v("^[\\p{Basic_Emoji}--\\p{Emoji}]$", "😀"))
  assert_true(regex_string_props_v("^[\\p{RGI_Emoji}--\\P{Emoji}]$", "😀"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}&&\\P{Emoji}]$", "😀"))
  // With negated operands: a negated class holds only
  // single characters, so multi-character sequences
  // never intersect it and always survive subtracting
  // it.
  assert_true(regex_string_props_v("^[\\p{RGI_Emoji}&&[^a]]$", "😀"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}&&[^a]]$", "🇺🇸"))
  assert_true(regex_string_props_v("^[\\p{RGI_Emoji}--[^a]]$", "🇺🇸"))
  assert_true(!regex_string_props_v("^[\\p{RGI_Emoji}--[^a]]$", "😀"))
  assert_true(regex_string_props_v("^[[\\p{RGI_Emoji}]--[^😀]]$", "😀"))
  assert_true(!regex_string_props_v("^[[\\p{RGI_Emoji}]--[^😀]]$", "👍"))
  // Nested and chained operations, union of classes.
  assert_true(
    regex_string_props_v(
      "^[[\\p{RGI_Emoji}--\\p{Basic_Emoji}]--\\p{RGI_Emoji_Flag_Sequence}]$", "👍🏽",
    ),
  )
  assert_true(
    !regex_string_props_v(
      "^[[\\p{RGI_Emoji}--\\p{Basic_Emoji}]--\\p{RGI_Emoji_Flag_Sequence}]$", "🇺🇸",
    ),
  )
  assert_true(
    regex_string_props_v(
      "^[[\\p{Basic_Emoji}][\\p{RGI_Emoji_Flag_Sequence}]]$", "🇺🇸",
    ),
  )
  assert_true(regex_string_props_v("^[[^a]\\p{RGI_Emoji}]$", "🇺🇸"))
  assert_true(!regex_string_props_v("^[[^a]\\p{RGI_Emoji}]$", "a"))
  // A negated class whose operand may contain strings
  // is an error, even when the result could not; one
  // whose intersection is single characters only is
  // fine.
  assert_true(regex_string_props_err("^[^\\p{RGI_Emoji}]$", "v"))
  assert_true(regex_string_props_err("^[^\\p{Basic_Emoji}]$", "v"))
  assert_true(
    regex_string_props_err("^[^[\\p{RGI_Emoji}&&\\p{Basic_Emoji}]]$", "v"),
  )
  assert_true(
    regex_string_props_err("^[^[\\p{Basic_Emoji}--\\p{RGI_Emoji}]]$", "v"),
  )
  assert_true(regex_string_props_v("^[^[\\p{RGI_Emoji}&&[😀]]]$", "a"))
  assert_true(!regex_string_props_v("^[^[\\p{RGI_Emoji}&&[😀]]]$", "😀"))
}

///|
test "regex string props: errors and exact names" {
  // Only the v flag admits them, in a class or alone;
  // the error names the property.
  for flags in ["u", "", "i", "iu"] {
    assert_true(regex_string_props_err("[\\p{RGI_Emoji}]", flags))
    assert_true(regex_string_props_err("\\p{Basic_Emoji}", flags))
  }
  match @moonmark.regex_search_with_flags("[\\p{RGI_Emoji}]", "u", "😀") {
    Err(msg) => assert_true(msg.contains("RGI_Emoji") && msg.contains("v flag"))
    Ok(_) => assert_true(false)
  }
  // \P{...} of a string property is never valid.
  assert_true(regex_string_props_err("[\\P{RGI_Emoji}]", "v"))
  assert_true(regex_string_props_err("\\P{Basic_Emoji}", "v"))
  // Exact names only: no loose matching, no key=value.
  assert_true(regex_string_props_err("[\\p{rgi_emoji}]", "v"))
  assert_true(regex_string_props_err("[\\p{RGIEmoji}]", "v"))
  assert_true(regex_string_props_err("[\\p{RGI-Emoji}]", "v"))
  assert_true(regex_string_props_err("[\\p{gc=RGI_Emoji}]", "v"))
  assert_true(regex_string_props_err("[\\p{RGI_Emoji=x}]", "v"))
  // Not a range endpoint.
  assert_true(regex_string_props_err("[\\p{RGI_Emoji}-a]", "v"))
  assert_true(regex_string_props_err("[a-\\p{RGI_Emoji}]", "v"))
}

///|
test "regex string props: i flag" {
  // The one cased sequence, U+24C2 U+FE0F, matches
  // its fold variant under `iv` only.
  assert_true(regex_string_props_v("^[\\p{Basic_Emoji}]$", "Ⓜ️"))
  assert_true(!regex_string_props_v("^[\\p{Basic_Emoji}]$", "ⓜ️"))
  match
    @moonmark.regex_search_with_flags("^[\\p{Basic_Emoji}]$", "vi", "ⓜ️") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.regex_search_with_flags(
      "^[[\\p{Basic_Emoji}]--[\\q{ⓜ\\u{FE0F}}]]$", "vi", "Ⓜ️",
    ) {
    Ok(matched) => assert_true(!matched)
    Err(_) => assert_true(false)
  }
  // A single-character \q string is stored
  // canonicalized and compared raw: [\q{A}] under
  // `iv` matches `a`, not `A` (a plain [a] matches
  // both), so the shorter string in [\q{ab|a}]b does
  // not rescue `AB`.
  match @moonmark.regex_search_with_flags("^[\\q{A}]$", "vi", "a") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
  match @moonmark.regex_search_with_flags("^[\\q{A}]$", "vi", "A") {
    Ok(matched) => assert_true(!matched)
    Err(_) => assert_true(false)
  }
  match @moonmark.regex_search_with_flags("^([\\q{ab|a}])b$", "vi", "ab") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
  match @moonmark.regex_search_with_flags("^([\\q{ab|a}])b$", "vi", "AB") {
    Ok(matched) => assert_true(!matched)
    Err(_) => assert_true(false)
  }
}
