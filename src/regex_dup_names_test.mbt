///|
/// Duplicate capture-group names in disjoint
/// alternatives (ES2025): `(?<a>x)|(?<a>y)` is allowed,
/// a repeat that could participate twice in one match
/// is still an error, `\k<a>` reads whichever group
/// participated (the empty string when none did), and
/// `named_groups` / `named_indices` carry one entry per
/// name. Expectations cross-checked against a reference
/// ECMA-262 engine, including a randomized differential
/// run over exec/matchAll (temporary test file deleted
/// after the run).

///|
fn dup_exec(
  pattern : String,
  flags : String,
  text : String,
) -> @moonmark.RegexMatch? {
  match @moonmark.regex_exec(pattern, flags, text, 0) {
    Ok(exec) => exec.match_
    Err(msg) => abort("regex_exec error: " + msg)
  }
}

///|
fn dup_search(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(matched) => matched
    Err(_) => false
  }
}

///|
fn dup_err(pattern : String) -> Bool {
  match @moonmark.regex_search(pattern, "xyz") {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "regex dup names: disjoint alternatives match and report" {
  let y = dup_exec("(?<a>x)|(?<a>y)", "", "y").unwrap()
  assert_eq(y.text, "y")
  // The positional groups keep one slot per group; the
  // named map holds the name once, from the group that
  // participated.
  assert_eq(y.groups, [None, Some("y")])
  assert_eq(y.named_groups.length(), 1)
  assert_eq(y.named_groups["a"], Some("y"))
  let x = dup_exec("(?<a>x)|(?<a>y)", "", "x").unwrap()
  assert_eq(x.groups, [Some("x"), None])
  assert_eq(x.named_groups["a"], Some("x"))
  // Three branches, and a repeated name next to others.
  let z = dup_exec("(?<a>x)|(?<a>y)|(?<a>z)", "", "z").unwrap()
  assert_eq(z.groups, [None, None, Some("z")])
  assert_eq(z.named_groups["a"], Some("z"))
  let both = dup_exec("(?:(?<a>x)(?<b>1)|(?<a>y)(?<b>2))", "", "y2").unwrap()
  assert_eq(both.groups, [None, None, Some("y"), Some("2")])
  assert_eq(both.named_groups.length(), 2)
  assert_eq(both.named_groups["a"], Some("y"))
  assert_eq(both.named_groups["b"], Some("2"))
  // An empty capture participates; no capture is None,
  // with the name still present.
  let empty = dup_exec("(?:(?<a>x)|(?<a>))", "", "").unwrap()
  assert_eq(empty.named_groups["a"], Some(""))
  let none = dup_exec("(?:(?<a>x)|(?<a>y)|z)", "", "z").unwrap()
  assert_eq(none.groups, [None, None])
  assert_eq(none.named_groups.length(), 1)
  assert_eq(none.named_groups["a"], None)
}

///|
test "regex dup names: nested disjoint alternatives" {
  let m = dup_exec("(?:(?<a>x)|(?<a>y))z", "d", "yz").unwrap()
  assert_eq(m.text, "yz")
  assert_eq(m.named_groups["a"], Some("y"))
  assert_eq(m.named_indices.unwrap()["a"], Some((0, 1)))
  let outer = dup_exec("((?<a>x)|(?<a>y))(?<b>z)", "d", "yz").unwrap()
  assert_eq(outer.groups, [Some("y"), None, Some("y"), Some("z")])
  assert_eq(outer.named_groups["a"], Some("y"))
  assert_eq(outer.named_groups["b"], Some("z"))
  assert_eq(outer.indices.unwrap(), [
    Some((0, 2)),
    Some((0, 1)),
    None,
    Some((0, 1)),
    Some((1, 2)),
  ])
  assert_eq(outer.named_indices.unwrap()["a"], Some((0, 1)))
  // A branch that itself alternates, and a quantified
  // alternation next to a further branch of the name.
  let deep = dup_exec("(?<a>x)|(?:(?<a>y)|(?<a>z))", "", "z").unwrap()
  assert_eq(deep.groups, [None, None, Some("z")])
  assert_eq(deep.named_groups["a"], Some("z"))
  let quant = dup_exec("(?:(?<a>x)|(?<a>y))+|(?<a>z)", "", "z").unwrap()
  assert_eq(quant.named_groups["a"], Some("z"))
  let nested = dup_exec("(?:(?<a>x)|(?<a>y))|(?:(?<a>p)|(?<a>q))", "", "q").unwrap()
  assert_eq(nested.named_groups["a"], Some("q"))
  // Validity entry points agree, in every mode.
  assert_true(@moonmark.regex_is_valid("(?<a>x)|(?<a>y)"))
  assert_true(@moonmark.regex_is_valid_with_flags("(?<a>x)|(?<a>y)", "u"))
  assert_true(@moonmark.regex_is_valid_with_flags("(?<a>x)|(?<a>y)", "v"))
}

///|
test "regex dup names: non-disjoint repeats are errors" {
  // Same branch.
  assert_true(dup_err("(?<a>x)(?<a>y)"))
  assert_true(dup_err("(?<a>x)|(?:(?<a>y)(?<a>z))"))
  // One group next to an alternation holding the other:
  // both could participate in one match.
  assert_true(dup_err("(?<a>x)(?:(?<a>y)|z)"))
  assert_true(dup_err("(?:(?<a>x)|y)(?<a>z)"))
  assert_true(dup_err("(?:(?<a>x)|(?<a>y))(?<a>z)"))
  // Branches of different alternations along one path.
  assert_true(dup_err("(?:(?<a>x)|y)(?:(?<a>z)|w)"))
  // One group enclosing the other.
  assert_true(dup_err("(?<a>(?<a>x)|(?<a>y))"))
  assert_true(dup_err("(?<a>x|(?<a>y))"))
  // Lookaround does not separate a repeat from outside.
  assert_true(dup_err("(?=(?<a>x))(?<a>y)"))
  assert_true(dup_err("(?=(?<a>x)|y)(?<a>z)"))
  assert_true(dup_err("(?<=(?<a>x))(?<a>y)"))
  assert_true(dup_err("(?!(?<a>x))(?<a>y)"))
  // The error names the group, and exec reports it too.
  match @moonmark.regex_search("(?<a>x)(?<a>y)", "xy") {
    Err(msg) => assert_eq(msg, "duplicate group name \"a\" in pattern")
    Ok(_) => assert_true(false)
  }
  match @moonmark.regex_exec("(?<a>x)(?<a>y)", "", "xy", 0) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  assert_true(!@moonmark.regex_is_valid("(?<a>x)(?<a>y)"))
}

///|
test "regex dup names: backreference reads the participating group" {
  assert_eq(dup_exec("(?:(?<a>x)|(?<a>y))\\k<a>", "", "yy").unwrap().text, "yy")
  assert_true(dup_exec("(?:(?<a>x)|(?<a>y))\\k<a>", "", "yx") is None)
  assert_true(dup_search("^(?:(?<a>xx)|(?<a>y))\\k<a>$", "xxxx"))
  assert_true(dup_search("^(?:(?<a>xx)|(?<a>y))\\k<a>$", "yy"))
  assert_true(!dup_search("^(?:(?<a>xx)|(?<a>y))\\k<a>$", "xxy"))
  // A backreference inside each branch, and one in the
  // other branch than the group that matched.
  assert_eq(
    dup_exec("(?:(?<a>x)\\k<a>|(?<a>y)\\k<a>)", "", "yy").unwrap().text,
    "yy",
  )
  assert_eq(dup_exec("(?<a>x)|(?<a>y)\\k<a>", "", "yy").unwrap().text, "yy")
  assert_eq(dup_exec("(?<a>x)\\k<a>|(?<a>y)", "", "y").unwrap().text, "y")
  // None participated: the reference matches empty.
  assert_eq(dup_exec("(?:(?<a>x)|(?<a>y)|z)\\k<a>", "", "z").unwrap().text, "z")
  assert_eq(dup_exec("\\k<a>|(?<a>x)", "", "").unwrap().text, "")
  assert_eq(dup_exec("(?:\\k<a>z|(?<a>x))", "", "z").unwrap().text, "z")
  // Before the groups: nothing has participated yet, so
  // the reference is empty and the group then matches.
  let before = dup_exec("\\k<a>(?:(?<a>x)|(?<a>y))", "", "xx").unwrap()
  assert_eq(before.text, "x")
  assert_eq(before.named_groups["a"], Some("x"))
  // Case-insensitive under `i`, like any backreference.
  assert_eq(
    dup_exec("(?:(?<a>X)|(?<a>Y))\\k<a>", "i", "yY").unwrap().text,
    "yY",
  )
  // An undefined name is still an error.
  assert_true(dup_err("(?<a>x)|(?<a>y)\\k<b>"))
  // With no named group anywhere, `\k` is a literal
  // `k` in the legacy reading (Annex B), so `\k<a>`
  // matches those four characters; in unicode mode it
  // is an error, as is a bare `\k` in a pattern that
  // does have named groups.
  assert_true(dup_search("^\\k<a>$", "k<a>"))
  assert_true(dup_search("^\\k$", "k"))
  assert_true(!@moonmark.regex_is_valid_with_flags("\\k<a>", "u"))
  assert_true(dup_err("(?<a>x)\\k"))
  assert_true(dup_err("(?<a>x)\\k<b>"))
}

///|
test "regex dup names: quantified alternation and capture clearing" {
  // Each iteration clears the previous capture, so the
  // last branch taken is the one reported and read.
  let m = dup_exec("(?:(?<a>x)|(?<a>y))+", "d", "xyx").unwrap()
  assert_eq(m.text, "xyx")
  assert_eq(m.groups, [Some("x"), None])
  assert_eq(m.named_groups["a"], Some("x"))
  assert_eq(m.named_indices.unwrap()["a"], Some((2, 3)))
  assert_eq(
    dup_exec("(?:(?<a>x)|(?<a>y))*", "", "xy").unwrap().named_groups["a"],
    Some("y"),
  )
  assert_true(dup_search("^(?:(?<a>x)|(?<a>y)){2}\\k<a>$", "xyy"))
  assert_true(!dup_search("^(?:(?<a>x)|(?<a>y)){2}\\k<a>$", "xyx"))
  assert_true(dup_search("^(?:(?<a>x)|(?<a>y))+\\k<a>$", "xyy"))
  assert_true(!dup_search("^(?:(?<a>x)|(?<a>y))+\\k<a>$", "xyx"))
  // A last iteration that takes neither branch clears
  // the name, and the reference then matches empty —
  // in exec and in the existence search alike.
  let cleared = dup_exec("(?:(?<a>x)|(?<a>y)|z)+", "", "xz").unwrap()
  assert_eq(cleared.groups, [None, None])
  assert_eq(cleared.named_groups["a"], None)
  assert_true(dup_search("^(?:(?<a>x)|(?<a>y)|z)+\\k<a>$", "xzz"))
  assert_true(dup_search("^(?:(?<a>x)|z)+\\k<a>$", "xzz"))
  // A quantified group inside each branch.
  assert_eq(
    dup_exec("(?:(?<a>x)+|(?<a>y)+)\\k<a>", "", "yyy").unwrap().text,
    "yyy",
  )
}

///|
test "regex dup names: lookaround branches" {
  let ahead = dup_exec("(?=(?<a>x)|(?<a>y))\\w", "", "y").unwrap()
  assert_eq(ahead.text, "y")
  assert_eq(ahead.groups, [None, Some("y")])
  assert_eq(ahead.named_groups["a"], Some("y"))
  let behind = dup_exec("(?<=(?<a>x)|(?<a>y))z", "d", "yz").unwrap()
  assert_eq(behind.text, "z")
  assert_eq(behind.index, 1)
  assert_eq(behind.named_groups["a"], Some("y"))
  assert_eq(behind.named_indices.unwrap()["a"], Some((0, 1)))
  // A name inside a negative lookahead branch is
  // disjoint from the other branch, and its capture is
  // not retained.
  let neg = dup_exec("(?:(?!(?<a>x))|(?<a>y))", "", "y").unwrap()
  assert_eq(neg.text, "")
  assert_eq(neg.named_groups["a"], None)
  // Backreference to a lookahead capture of either
  // branch.
  assert_true(dup_search("^(?=(?<a>x)|(?<a>y))\\k<a>$", "y"))
  assert_true(!dup_search("^(?=(?<a>x)|(?<a>y))\\k<a>$", "yx"))
}

///|
test "regex dup names: match_all and indices" {
  match @moonmark.regex_match_all("(?<a>x)|(?<a>y)", "gd", "xyx") {
    Ok(matches) => {
      assert_eq(matches.length(), 3)
      assert_eq(matches[0].named_groups["a"], Some("x"))
      assert_eq(matches[1].named_groups["a"], Some("y"))
      assert_eq(matches[2].named_groups["a"], Some("x"))
      assert_eq(matches[1].named_indices.unwrap()["a"], Some((1, 2)))
      assert_eq(matches[1].groups, [None, Some("y")])
    }
    Err(_) => assert_true(false)
  }
  // A match where neither branch participated reports
  // the name once, as None, in both maps.
  let m = dup_exec("(?:(?<a>xx)|(?<a>y)|z)", "d", "z").unwrap()
  assert_eq(m.named_groups.length(), 1)
  assert_eq(m.named_groups["a"], None)
  assert_eq(m.named_indices.unwrap().length(), 1)
  assert_eq(m.named_indices.unwrap()["a"], None)
  // Sticky and global exec see the same reporting.
  match @moonmark.regex_exec("(?<a>x)|(?<a>y)", "gy", "xy", 1) {
    Ok(exec) => {
      assert_eq(exec.match_.unwrap().named_groups["a"], Some("y"))
      assert_eq(exec.last_index, 2)
    }
    Err(_) => assert_true(false)
  }
}

///|
test "regex dup names: existence search in every mode" {
  assert_true(dup_search("^(?<a>x)|(?<a>y)$", "y"))
  assert_true(!dup_search("^(?:(?<a>x)|(?<a>y))$", "z"))
  // Numeric backreferences still address each group.
  assert_true(dup_search("^((?<a>x)|(?<a>y))\\1$", "yy"))
  assert_true(!dup_search("^((?<a>x)|(?<a>y))\\2$", "yy"))
  assert_true(dup_search("^((?<a>x)|(?<a>y))\\3$", "yy"))
  match
    @moonmark.regex_search_with_flags("^(?:(?<a>x)|(?<a>y))\\k<a>$", "u", "yy") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.regex_search_with_flags("^(?:(?<a>x)|(?<a>y))\\k<a>$", "v", "xx") {
    Ok(matched) => assert_true(matched)
    Err(_) => assert_true(false)
  }
}
