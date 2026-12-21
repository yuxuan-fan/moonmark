///|
/// Round 164: ECMA-262 `v` flag (unicodeSets mode) —
/// character-class set operations — plus the `u` flag
/// and the flags entry points they arrive through
/// (`regex_search_with_flags` /
/// `regex_is_valid_with_flags`; `regex_search` stays the
/// flagless form). Nested classes, `&&` intersection,
/// `--` subtraction, `\q{...}` string literals and their
/// set algebra, `v`-mode reserved punctuators, and the
/// unicode-mode restrictions both flags share.
/// Expectations cross-checked against a reference
/// ECMA-262 engine. The `d`/`g`/`i`/`m`/`s`/`y` flags
/// and the Unicode properties of strings are not yet
/// implemented and error by name.

///|
fn r164_v(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, "v", text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
fn r164_u(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, "u", text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
fn r164_err(pattern : String, flags : String) -> Bool {
  match @moonmark.regex_search_with_flags(pattern, flags, "x") {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "r164 regex flags: parsing" {
  assert_true(@moonmark.regex_is_valid_with_flags("[a]", "v"))
  assert_true(@moonmark.regex_is_valid_with_flags("[a]", "u"))
  assert_true(@moonmark.regex_is_valid_with_flags("[a]", ""))
  assert_true(!@moonmark.regex_is_valid_with_flags("[a]", "uv"))
  assert_true(!@moonmark.regex_is_valid_with_flags("[a]", "vu"))
  assert_true(!@moonmark.regex_is_valid_with_flags("[a]", "vv"))
  assert_true(!@moonmark.regex_is_valid_with_flags("[a]", "x"))
  // Not yet implemented, and named in the error.
  assert_true(r164_err("[a]", "i"))
  assert_true(r164_err("[a]", "m"))
  assert_true(r164_err("[a]", "s"))
  assert_true(r164_err("[a]", "g"))
  assert_true(r164_err("[a]", "y"))
  assert_true(r164_err("[a]", "d"))
  // Empty flags are the legacy reading.
  match @moonmark.regex_search_with_flags("[a&&b]", "", "&") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
}

///|
test "r164 regex v: intersection" {
  assert_true(r164_v("^[[a-z]&&[^aeiou]]$", "b"))
  assert_true(!r164_v("^[[a-z]&&[^aeiou]]$", "e"))
  assert_true(!r164_v("^[[a-z]&&[^aeiou]]$", "B"))
  assert_true(r164_v("^[a&&a]$", "a"))
  assert_true(!r164_v("^[a&&b]$", "a"))
  assert_true(!r164_v("^[a&&b]$", "b"))
  assert_true(r164_v("^[\\w&&\\S]$", "a"))
  assert_true(!r164_v("^[\\w&&\\S]$", " "))
  assert_true(r164_v("^[\\d&&[0-5]]$", "3"))
  assert_true(!r164_v("^[\\d&&[0-5]]$", "7"))
  assert_true(r164_v("^[[a-z]&&[^aeiou]&&[b-d]]$", "c"))
  assert_true(!r164_v("^[[a-z]&&[^aeiou]&&[b-d]]$", "f"))
  assert_true(r164_v("^[[ab]&&[bc]]$", "b"))
  assert_true(!r164_v("^[[ab]&&[bc]]$", "a"))
}

///|
test "r164 regex v: subtraction" {
  assert_true(r164_v("^[[a-z]--[aeiou]]$", "b"))
  assert_true(!r164_v("^[[a-z]--[aeiou]]$", "e"))
  assert_true(r164_v("^[a--b]$", "a"))
  assert_true(!r164_v("^[a--a]$", "a"))
  assert_true(r164_v("^[\\w--\\d]$", "a"))
  assert_true(!r164_v("^[\\w--\\d]$", "1"))
  assert_true(r164_v("^[[abc]--[b]--[c]]$", "a"))
  assert_true(!r164_v("^[[abc]--[b]--[c]]$", "b"))
  assert_true(!r164_v("^[[abc]--[b]--[c]]$", "c"))
  assert_true(r164_v("^[[^a]--[b]]$", "c"))
  assert_true(!r164_v("^[[^a]--[b]]$", "b"))
  assert_true(!r164_v("^[[^a]--[b]]$", "a"))
}

///|
test "r164 regex v: nesting, union, negation" {
  assert_true(r164_v("^[[ab][cd]]$", "c"))
  assert_true(r164_v("^[[ab]c]$", "c"))
  assert_true(r164_v("^[^a]$", "b"))
  assert_true(!r164_v("^[^a]$", "a"))
  assert_true(r164_v("^[[^a]&&[b]]$", "b"))
  // Negation applies to the whole set expression.
  assert_true(r164_v("^[^a&&b]$", "c"))
  assert_true(r164_v("^[^a--b]$", "c"))
  assert_true(!r164_v("^[^a--b]$", "a"))
  // `[]` is the empty class, `[^]` any character.
  assert_true(!r164_v("^[]$", "a"))
  assert_true(r164_v("^[^]$", "\n"))
  assert_true(r164_v("^[[]a]$", "a"))
  assert_true(!r164_v("^[[]a]$", "["))
  assert_true(r164_v("^[[^]&&[a]]$", "a"))
  assert_true(!r164_v("^[[]&&[a]]$", "a"))
  assert_true(r164_v("^[[a]--[]]$", "a"))
}

///|
test "r164 regex v: intersection and subtraction with \\p{}" {
  assert_true(r164_v("^[\\p{L}&&[a-z]]$", "a"))
  assert_true(!r164_v("^[\\p{L}&&[a-z]]$", "é"))
  assert_true(r164_v("^[\\P{L}&&[0-9]]$", "1"))
  assert_true(!r164_v("^[\\P{L}&&[0-9]]$", "a"))
  assert_true(r164_v("^[\\p{L}--\\p{Lu}]$", "a"))
  assert_true(!r164_v("^[\\p{L}--\\p{Lu}]$", "A"))
  assert_true(r164_v("^[\\w&&\\p{L}]$", "a"))
  assert_true(!r164_v("^[\\w&&\\p{L}]$", "1"))
  assert_true(r164_v("^[^\\p{L}]$", "1"))
  assert_true(r164_v("^[[\\p{sc=Han}]--[\\p{sc=Hiragana}]]$", "漢"))
}

///|
test "r164 regex v: \\q string literals" {
  assert_true(r164_v("^[\\q{ab|cd}]$", "ab"))
  assert_true(r164_v("^[\\q{ab|cd}]$", "cd"))
  assert_true(!r164_v("^[\\q{ab|cd}]$", "a"))
  assert_true(r164_v("^[\\q{ab}c]$", "c"))
  assert_true(r164_v("^[\\q{}]$", ""))
  assert_true(r164_v("^[\\q{|a}]$", ""))
  assert_true(r164_v("^[\\q{ab|}]$", ""))
  // A shorter alternative stays available when the
  // longer one leads nowhere.
  assert_true(r164_v("^[\\q{ab|a}]x$", "ax"))
  assert_true(r164_v("^[\\q{ab|a}]x$", "abx"))
  assert_true(r164_v("^[\\q{a}]$", "a"))
  assert_true(r164_v("^[\\q{a\\|b}]$", "a|b"))
  assert_true(r164_v("^[\\q{a\\}b}]$", "a}b"))
  assert_true(r164_v("^[\\q{\\n}]$", "\n"))
  assert_true(r164_v("^[\\q{a\\-b}]$", "a-b"))
  assert_true(r164_v("^[\\q{\\u{41}}]$", "A"))
  assert_true(r164_v("^[\\q{😀|ab}]$", "😀"))
  assert_true(r164_v("^[\\q{ab}]+$", "ababab"))
  assert_true(!r164_v("^[\\q{ab}]+$", "aba"))
}

///|
test "r164 regex v: set operations on \\q strings" {
  assert_true(r164_v("^[[\\q{ab|a}]--[a]]x$", "abx"))
  assert_true(!r164_v("^[[\\q{ab|a}]--[a]]x$", "ax"))
  assert_true(!r164_v("^[\\q{ab}&&[a]]$", "a"))
  assert_true(!r164_v("^[\\q{ab}&&[a]]$", "ab"))
  assert_true(r164_v("^[[\\q{a|ab}]&&[a]]$", "a"))
  assert_true(!r164_v("^[[a]--\\q{a}]$", "a"))
  assert_true(!r164_v("^[\\q{a}&&[b]]$", "a"))
  assert_true(r164_v("^[a&&\\q{a}]$", "a"))
  assert_true(r164_v("^[\\d&&\\q{1}]$", "1"))
  assert_true(r164_v("^[[\\q{ab}]&&[\\q{ab|cd}]]$", "ab"))
  assert_true(!r164_v("^[[\\q{ab}]&&[\\q{ab|cd}]]$", "cd"))
  assert_true(!r164_v("^[\\q{ab}--\\q{ab}]$", "ab"))
  assert_true(r164_v("^[[\\q{ab}]--[a]]$", "ab"))
  // A negated class may hold single-character strings.
  assert_true(r164_v("^[^\\q{a|b}]$", "c"))
  assert_true(!r164_v("^[^\\q{a|b}]$", "a"))
}

///|
test "r164 regex v: ranges and literal punctuators" {
  assert_true(r164_v("^[a-z]$", "m"))
  assert_true(r164_v("^[\\--0]$", "-"))
  assert_true(r164_v("^[\\--0]$", "."))
  assert_true(r164_v("^[\\-]$", "-"))
  assert_true(r164_v("^[a\\-z]$", "-"))
  assert_true(r164_v("^[&a]$", "&"))
  assert_true(r164_v("^[!]$", "!"))
  assert_true(r164_v("^[~]$", "~"))
  assert_true(r164_v("^[\\(]$", "("))
  assert_true(r164_v("^[\\[]$", "["))
  assert_true(r164_v("^[\\]]$", "]"))
  assert_true(r164_v("^[\\!]$", "!"))
  assert_true(r164_v("^[\\&]$", "&"))
  assert_true(r164_v("^[\\u{41}-Z]$", "B"))
  assert_true(r164_v("^[😀-😃]$", "😁"))
  assert_true(r164_v("^[\\b-\\r]$", "\n"))
}

///|
test "r164 regex v: invalid class syntax" {
  assert_true(r164_err("[a-]", "v"))
  assert_true(r164_err("[-a]", "v"))
  assert_true(r164_err("[(]", "v"))
  assert_true(r164_err("[{]", "v"))
  assert_true(r164_err("[|]", "v"))
  assert_true(r164_err("[/]", "v"))
  assert_true(r164_err("[}]", "v"))
  assert_true(r164_err("[!!]", "v"))
  assert_true(r164_err("[~~]", "v"))
  assert_true(r164_err("[a^^b]", "v"))
  assert_true(r164_err("[a&&b--c]", "v"))
  assert_true(r164_err("[a--b&&c]", "v"))
  assert_true(r164_err("[ab--b]", "v"))
  assert_true(r164_err("[a--bc]", "v"))
  assert_true(r164_err("[a-z&&[^aeiou]]", "v"))
  assert_true(r164_err("[a-z--b]", "v"))
  assert_true(r164_err("[a&&]", "v"))
  assert_true(r164_err("[&&a]", "v"))
  assert_true(r164_err("[a&&&b]", "v"))
  assert_true(r164_err("[a-b-c]", "v"))
  assert_true(r164_err("[\\d-z]", "v"))
  assert_true(r164_err("[a-\\d]", "v"))
  assert_true(r164_err("[[a]-z]", "v"))
  assert_true(r164_err("[]]", "v"))
  assert_true(r164_err("[\\q{ab}", "v"))
  assert_true(r164_err("[\\q]", "v"))
  assert_true(r164_err("\\q{ab}", "v"))
  assert_true(r164_err("[\\q{a-b}]", "v"))
  assert_true(r164_err("[\\q{a&&b}]", "v"))
  assert_true(r164_err("[\\q{\\d}]", "v"))
  assert_true(r164_err("[\\q{\\p{L}}]", "v"))
  assert_true(r164_err("[^\\q{ab}]", "v"))
  assert_true(r164_err("[^[\\q{ab}]]", "v"))
  assert_true(r164_err("[[^\\q{ab}]]", "v"))
  assert_true(r164_err("[^\\q{}]", "v"))
}

///|
test "r164 regex v: unicode-mode restrictions outside classes" {
  assert_true(r164_v("^\\u{1F600}$", "😀"))
  assert_true(r164_v("^\\u{41}$", "A"))
  assert_true(r164_v("^\\uD83D\\uDE00$", "😀"))
  assert_true(r164_v("^\\p{Emoji}$", "😀"))
  assert_true(r164_v("^\\/$", "/"))
  assert_true(r164_v("^(a)\\1$", "aa"))
  assert_true(r164_v("^\\cA$", "\u{1}"))
  assert_true(r164_err("\\a", "v"))
  assert_true(r164_err("\\-", "v"))
  assert_true(r164_err("\\!", "v"))
  assert_true(r164_err("\\8", "v"))
  assert_true(r164_err("\\01", "v"))
  assert_true(r164_err("[\\1]", "v"))
  assert_true(r164_err("\\k", "v"))
  assert_true(r164_err("\\u{110000}", "v"))
  assert_true(r164_err("\\u{}", "v"))
  assert_true(r164_err("a{", "v"))
  assert_true(r164_err("{a}", "v"))
  assert_true(r164_err("a{,2}", "v"))
  assert_true(r164_err("(?=a)*", "v"))
  assert_true(r164_err("^*", "v"))
  assert_true(r164_err("*a", "v"))
  assert_true(r164_err("]", "v"))
  assert_true(r164_err("}", "v"))
  // Properties of strings are not yet implemented.
  assert_true(r164_err("[\\p{RGI_Emoji}]", "v"))
  assert_true(r164_err("[\\p{Basic_Emoji}]", "v"))
}

///|
test "r164 regex u: unicode mode without set operations" {
  assert_true(r164_u("^\\u{1F600}$", "😀"))
  assert_true(r164_u("^[\\uD83D\\uDE00]$", "😀"))
  assert_true(r164_u("^[a&&b]$", "&"))
  assert_true(r164_u("^[[a]$", "["))
  assert_true(r164_u("^[a-]$", "-"))
  assert_true(r164_u("^[\\-]$", "-"))
  assert_true(!r164_u("^[]$", "a"))
  assert_true(r164_u("^[^]$", "\n"))
  assert_true(r164_u("^\\p{L}$", "a"))
  assert_true(r164_err("\\a", "u"))
  assert_true(r164_err("[\\!]", "u"))
  assert_true(r164_err("[\\q{ab}]", "u"))
  assert_true(r164_err("[]]", "u"))
  assert_true(r164_err("\\8", "u"))
  assert_true(r164_err("a{", "u"))
}

///|
test "r164 regex v: classes with quantifiers, groups, lookaround" {
  assert_true(r164_v("^[[a-z]--[aeiou]]+$", "bcdfg"))
  assert_true(!r164_v("^[[a-z]--[aeiou]]+$", "bcde"))
  assert_true(r164_v("^([\\q{ab}])\\1$", "abab"))
  assert_true(!r164_v("^([\\q{ab}])\\1$", "ab"))
  assert_true(r164_v("^(?=[\\q{ab}])ab$", "ab"))
  assert_true(r164_v("^[[\\q{ab|a}]]{2}$", "aba"))
  assert_true(r164_v("^[^[aeiou]]+$", "bcdfg"))
  assert_true(!r164_v("^[^[aeiou]]+$", "bcde"))
}

///|
test "r164 regex: legacy readings unchanged without flags" {
  match @moonmark.regex_search("^[a&&b]$", "&") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
  match @moonmark.regex_search("^[]]$", "]") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
  match @moonmark.regex_search("^[\\q]$", "q") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
}
