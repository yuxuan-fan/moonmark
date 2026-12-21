///|
/// ECMA-262 `d` / `g` / `y` flags and the exec API
/// (`regex_exec` / `regex_match_all`): global iteration
/// through `last_index`, sticky anchoring, hasIndices
/// start/end pairs (named groups included), and the
/// preference order exec must honour (alternation order,
/// greedy vs lazy quantifiers, capture clearing inside
/// repetitions). Expectations cross-checked against a
/// reference ECMA-262 engine, including a randomized
/// differential run over exec/matchAll (temporary test
/// file deleted after the run). Positions are character
/// (code point) indices, as documented on `RegexMatch`.

///|
fn exec_ok(
  pattern : String,
  flags : String,
  text : String,
  last_index : Int32,
) -> @moonmark.RegexExec {
  match @moonmark.regex_exec(pattern, flags, text, last_index) {
    Ok(exec) => exec
    Err(msg) => abort("regex_exec error: " + msg)
  }
}

///|
test "regex exec: match text, groups, preference order" {
  let e = exec_ok("(a|ab)(c|bcd)", "", "abcd", 0)
  let m = e.match_.unwrap()
  assert_eq(m.text, "abcd")
  assert_eq(m.index, 0)
  assert_eq(m.end_index, 4)
  assert_eq(m.groups, [Some("a"), Some("bcd")])
  // Without g/y, last_index is ignored and returned
  // unchanged.
  assert_eq(e.last_index, 0)
  let e2 = exec_ok("b", "", "ab", 5)
  assert_eq(e2.match_.unwrap().index, 1)
  assert_eq(e2.last_index, 5)
  // Greedy vs lazy.
  assert_eq(exec_ok("a+", "", "aaa", 0).match_.unwrap().text, "aaa")
  assert_eq(exec_ok("a+?", "", "aaa", 0).match_.unwrap().text, "a")
  assert_eq(exec_ok("<(.*?)>", "", "<a><b>", 0).match_.unwrap().groups, [
    Some("a"),
  ])
  assert_eq(exec_ok("<(.*)>", "", "<a><b>", 0).match_.unwrap().groups, [
    Some("a><b"),
  ])
  // Leftmost match wins over a longer later one.
  assert_eq(exec_ok("b|ab", "", "ab", 0).match_.unwrap().index, 0)
  // Non-participating group is None; named groups map.
  let n = exec_ok("(?<word>[a-z]+)([0-9]+)?", "", "abc", 0).match_.unwrap()
  assert_eq(n.groups, [Some("abc"), None])
  assert_eq(n.named_groups["word"], Some("abc"))
  // Backreference into the lookahead capture.
  let l = exec_ok("(?=(a+))\\1b", "", "aab", 0).match_.unwrap()
  assert_eq(l.text, "aab")
  assert_eq(l.groups, [Some("aa")])
}

///|
test "regex exec: capture clearing inside repetitions" {
  // ECMA-262 clears captures of groups inside a repeated
  // atom before each iteration after the first.
  assert_eq(exec_ok("(?:(a)|b)+", "", "ab", 0).match_.unwrap().groups, [None])
  assert_eq(exec_ok("(?:(a)|b)*", "", "ba", 0).match_.unwrap().groups, [
    Some("a"),
  ])
  assert_eq(exec_ok("((a)|b)+", "", "ab", 0).match_.unwrap().groups, [
    Some("b"),
    None,
  ])
  assert_eq(exec_ok("(a*)*b", "", "b", 0).match_.unwrap().groups, [None])
  assert_eq(exec_ok("(a*)+b", "", "aaab", 0).match_.unwrap().groups, [
    Some("aaa"),
  ])
}

///|
test "regex exec g: last_index iteration and reset" {
  let text = "a1 b22 c333"
  let e1 = exec_ok("[0-9]+", "g", text, 0)
  assert_eq(e1.match_.unwrap().text, "1")
  assert_eq(e1.last_index, 2)
  let e2 = exec_ok("[0-9]+", "g", text, e1.last_index)
  assert_eq(e2.match_.unwrap().text, "22")
  assert_eq(e2.match_.unwrap().index, 4)
  let e3 = exec_ok("[0-9]+", "g", text, e2.last_index)
  assert_eq(e3.match_.unwrap().text, "333")
  let e4 = exec_ok("[0-9]+", "g", text, e3.last_index)
  assert_true(e4.match_ is None)
  assert_eq(e4.last_index, 0)
  // Past the end fails and resets; negative reads as 0.
  let past = exec_ok("a", "g", "ab", 5)
  assert_true(past.match_ is None)
  assert_eq(past.last_index, 0)
  assert_eq(exec_ok("a", "g", "ab", -3).match_.unwrap().index, 0)
  // An empty match does not advance last_index by itself.
  let empty = exec_ok("a*", "g", "b", 0)
  assert_eq(empty.match_.unwrap().text, "")
  assert_eq(empty.last_index, 0)
}

///|
test "regex exec y: sticky anchoring" {
  assert_true(exec_ok("b", "y", "ab", 0).match_ is None)
  let hit = exec_ok("b", "y", "ab", 1)
  assert_eq(hit.match_.unwrap().index, 1)
  assert_eq(hit.last_index, 2)
  // Failure resets last_index, with or without g.
  let miss = exec_ok("a", "y", "ab", 1)
  assert_true(miss.match_ is None)
  assert_eq(miss.last_index, 0)
  assert_eq(exec_ok("a", "gy", "aa", 1).match_.unwrap().index, 1)
  // Sticky at the very end can match empty.
  assert_eq(exec_ok("a*", "y", "aa", 2).match_.unwrap().text, "")
  // Existence search with y anchors at 0.
  assert_eq(@moonmark.regex_search_with_flags("b", "y", "ab").unwrap(), false)
  assert_eq(@moonmark.regex_search_with_flags("a", "y", "ab").unwrap(), true)
  assert_eq(@moonmark.regex_search_with_flags("b", "gd", "ab").unwrap(), true)
}

///|
test "regex exec d: indices, named groups, unicode" {
  let m = exec_ok("(?<word>[a-z]+)([0-9]+)?", "d", "abc123", 0).match_.unwrap()
  assert_eq(m.indices.unwrap(), [Some((0, 6)), Some((0, 3)), Some((3, 6))])
  assert_eq(m.named_indices.unwrap()["word"], Some((0, 3)))
  // Non-participating group: None in both.
  let n = exec_ok("(a)(b)?", "d", "a", 0).match_.unwrap()
  assert_eq(n.indices.unwrap(), [Some((0, 1)), Some((0, 1)), None])
  // Without d, indices are absent.
  let plain = exec_ok("(a)", "", "a", 0).match_.unwrap()
  assert_true(plain.indices is None)
  assert_true(plain.named_indices is None)
  // Astral characters count once (code point indices);
  // the v-mode class with a \q string matches longest.
  let u = exec_ok("(?<e>\\p{Emoji}+)x", "du", "\u{1F600}\u{1F601}x", 0).match_.unwrap()
  assert_eq(u.indices.unwrap(), [Some((0, 3)), Some((0, 2))])
  assert_eq(exec_ok("[\\q{a|ab}]", "v", "ab", 0).match_.unwrap().text, "ab")
  assert_eq(exec_ok("[\\q{a|ab}]b", "v", "ab", 0).match_.unwrap().text, "ab")
}

///|
test "regex match_all: iteration and empty advancement" {
  let all = @moonmark.regex_match_all("[0-9]+", "g", "a1 b22").unwrap()
  assert_eq(all.length(), 2)
  assert_eq(all[0].text, "1")
  assert_eq(all[1].index, 4)
  // Empty matches advance by one character.
  let empties = @moonmark.regex_match_all("a*", "g", "baab").unwrap()
  let texts = []
  let starts = []
  for m in empties {
    texts.push(m.text)
    starts.push(m.index)
  }
  assert_eq(texts, ["", "aa", "", ""])
  assert_eq(starts, [0, 1, 3, 4])
  // Sticky iteration stops at the first non-match.
  let sticky = @moonmark.regex_match_all("[a-z]", "gy", "ab1c").unwrap()
  assert_eq(sticky.length(), 2)
  // g is required.
  match @moonmark.regex_match_all("a", "", "a") {
    Ok(_) => fail("match_all without g must error")
    Err(_) => ()
  }
  // d combines with g.
  let with_d = @moonmark.regex_match_all("(\\w)(\\d)", "gd", "a1b2").unwrap()
  assert_eq(with_d.length(), 2)
  assert_eq(with_d[1].indices.unwrap(), [
    Some((2, 4)),
    Some((2, 3)),
    Some((3, 4)),
  ])
}

///|
test "regex exec: flag errors" {
  match @moonmark.regex_exec("a", "gg", "a", 0) {
    Ok(_) => fail("duplicate flag must error")
    Err(_) => ()
  }
  match @moonmark.regex_exec("a", "uv", "a", 0) {
    Ok(_) => fail("u with v must error")
    Err(_) => ()
  }
  assert_true(@moonmark.regex_is_valid_with_flags("a", "dgimsuvy") == false)
  assert_true(@moonmark.regex_is_valid_with_flags("a", "dgimsy"))
  assert_true(@moonmark.regex_is_valid_with_flags("a", "dgimsuy"))
  assert_true(@moonmark.regex_is_valid_with_flags("a", "dgimsvy"))
}
