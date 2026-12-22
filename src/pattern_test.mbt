///|
/// Tests: the regex engine (`pattern.mbt`) that
/// backs JSON Schema `pattern` / `patternProperties`.
/// Black-box tests through `@moonmark.regex_search`.
/// Run `moon test` to execute.
fn pat_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn pat_err(pattern : String) -> Bool {
  match @moonmark.regex_search(pattern, "x") {
    Err(_) => true
    Ok(_) => false
  }
}

///|
fn pat_err_msg(pattern : String) -> String {
  match @moonmark.regex_search(pattern, "x") {
    Err(msg) => msg
    Ok(_) => ""
  }
}

///|
test "r17 pattern: literal match and search semantics" {
  assert_true(pat_ok("abc", "abc"))
  assert_true(pat_ok("abc", "xxabcxx"))
  assert_true(!pat_ok("abc", "abx"))
  assert_true(!pat_ok("abc", ""))
  assert_true(pat_ok("", "anything"))
  assert_true(pat_ok("", ""))
}

///|
test "r17 pattern: dot matches any char except newline" {
  assert_true(pat_ok("a.c", "abc"))
  assert_true(pat_ok("a.c", "a c"))
  assert_true(!pat_ok("a.c", "ac"))
  assert_true(!pat_ok("a.c", "a\nc"))
  assert_true(!pat_ok(".", "\n"))
  assert_true(pat_ok(".", "x"))
}

///|
test "r17 pattern: escaped punctuation is literal" {
  assert_true(pat_ok("\\.", "a.b"))
  assert_true(!pat_ok("\\.", "axb"))
  assert_true(pat_ok("a\\*b", "a*b"))
  assert_true(!pat_ok("a\\*b", "aaab"))
  assert_true(pat_ok("\\(", "(x"))
  assert_true(pat_ok("\\\\", "a\\b"))
  assert_true(pat_ok("\\/", "a/b"))
}

///|
test "r17 pattern: digit word and space classes" {
  assert_true(pat_ok("\\d+", "abc123"))
  assert_true(!pat_ok("\\d+", "abc"))
  assert_true(pat_ok("\\D+", "abc"))
  assert_true(!pat_ok("^\\D+$", "ab1"))
  assert_true(pat_ok("\\w+", "hello_world-1"))
  assert_true(pat_ok("\\s", "a b"))
  assert_true(!pat_ok("^\\s+$", "ab"))
  assert_true(pat_ok("\\S+", "abc"))
}

///|
test "r17 pattern: escape sequences n r t f v 0 x u" {
  assert_true(pat_ok("\\n", "a\nb"))
  assert_true(pat_ok("\\t", "a\tb"))
  assert_true(pat_ok("\\r", "a\rb"))
  assert_true(pat_ok("\\f", "a\u{C}b"))
  assert_true(pat_ok("\\v", "a\u{B}b"))
  assert_true(pat_ok("\\0", "a\u{0}b"))
  assert_true(pat_ok("\\x41", "A"))
  assert_true(!pat_ok("\\x41", "B"))
  assert_true(pat_ok("\\u0041", "A"))
  assert_true(pat_ok("\\u00e9", "é"))
}

///|
test "r17 pattern: character class ranges and negation" {
  assert_true(pat_ok("[a-z]+", "hello"))
  assert_true(!pat_ok("^[a-z]+$", "Hello"))
  assert_true(pat_ok("[^a-z]+", "123"))
  assert_true(!pat_ok("[^a-z]", "b"))
  assert_true(pat_ok("[0-9a-f]+", "deadbeef"))
  assert_true(pat_ok("[abc]", "xby"))
  assert_true(!pat_ok("[abc]", "xyz"))
}

///|
test "r17 pattern: character class escapes and literal brackets" {
  assert_true(pat_ok("[\\d]+", "123"))
  assert_true(!pat_ok("^[\\d]+$", "12a"))
  assert_true(pat_ok("[\\w-]+", "a-b_c"))
  assert_true(pat_ok("[\\s]", " "))
  assert_true(pat_ok("[]a]", "]"))
  assert_true(pat_ok("[]a]", "a"))
  assert_true(!pat_ok("[]a]", "b"))
  assert_true(pat_ok("[-a]+", "-a-"))
  assert_true(pat_ok("[a-]+", "a-a"))
  assert_true(pat_ok("[\\]]", "]"))
  assert_true(pat_ok("[\\-]", "-"))
}

///|
test "r17 pattern: anchors" {
  assert_true(pat_ok("^abc", "abcdef"))
  assert_true(!pat_ok("^abc", "xabc"))
  assert_true(pat_ok("abc$", "xxabc"))
  assert_true(!pat_ok("abc$", "abcx"))
  assert_true(pat_ok("^abc$", "abc"))
  assert_true(!pat_ok("^abc$", "abcd"))
  assert_true(pat_ok("^$", ""))
  assert_true(!pat_ok("^$", "x"))
  assert_true(pat_ok("^a", "a"))
}

///|
test "r17 pattern: word boundaries" {
  assert_true(pat_ok("\\bfoo\\b", "a foo b"))
  assert_true(!pat_ok("\\bfoo\\b", "a foobar"))
  assert_true(!pat_ok("\\bfoo\\b", "a xfoo b"))
  assert_true(pat_ok("\\bfoo", "foobar"))
  assert_true(pat_ok("foo\\B", "foobar"))
  assert_true(!pat_ok("foo\\B", "a foo b"))
  assert_true(pat_ok("\\Bfoo", "xfoo"))
}

///|
test "r17 pattern: groups and alternation" {
  assert_true(pat_ok("(ab|cd)+", "abcdab"))
  assert_true(!pat_ok("^(ab|cd)+$", "abce"))
  assert_true(pat_ok("cat|dog", "I have a dog"))
  assert_true(pat_ok("cat|dog", "a cat"))
  assert_true(!pat_ok("cat|dog", "a bird"))
  assert_true(pat_ok("(?:ab)+", "abab"))
  assert_true(!pat_ok("^(?:ab)+$", "aba"))
  assert_true(pat_ok("a(bc)d", "abcd"))
  assert_true(pat_ok("(a)(b)", "ab"))
  assert_true(pat_ok("()", "anything"))
}

///|
test "r17 pattern: quantifiers star plus question" {
  assert_true(pat_ok("a*b", "aaab"))
  assert_true(pat_ok("a*b", "b"))
  assert_true(!pat_ok("a*b", "c"))
  assert_true(pat_ok("a+b", "aaab"))
  assert_true(!pat_ok("a+b", "b"))
  assert_true(pat_ok("colou?r", "color"))
  assert_true(pat_ok("colou?r", "colour"))
  assert_true(!pat_ok("colou?r", "colouur"))
}

///|
test "r17 pattern: counted quantifiers" {
  assert_true(pat_ok("a{3}", "aaa"))
  assert_true(!pat_ok("^a{3}$", "aa"))
  assert_true(!pat_ok("^a{3}$", "aaaa"))
  assert_true(pat_ok("a{2,4}", "aaa"))
  assert_true(!pat_ok("^a{2,4}$", "a"))
  assert_true(!pat_ok("^a{2,4}$", "aaaaa"))
  assert_true(pat_ok("a{2,}", "aaaaaa"))
  assert_true(!pat_ok("^a{2,}$", "a"))
  assert_true(pat_ok("[a-z]{2,3}", "abcd"))
  assert_true(pat_ok("(ab){2}", "abab"))
}

///|
test "r17 pattern: lazy quantifier suffix accepted" {
  assert_true(pat_ok("a+?", "aaa"))
  assert_true(pat_ok("a*?", "aaa"))
  assert_true(pat_ok("a??", "a"))
  assert_true(pat_ok("a{2,3}?", "aaa"))
  assert_true(pat_ok(".*?b", "axxb"))
}

///|
test "r17 pattern: counted quantifier on groups and classes" {
  assert_true(pat_ok("^[a-z][a-z0-9_]{2,15}$", "moon_mark1"))
  assert_true(!pat_ok("^[a-z][a-z0-9_]{2,15}$", "1abc"))
  assert_true(!pat_ok("^[a-z][a-z0-9_]{2,15}$", "ab"))
  assert_true(!pat_ok("^[a-z][a-z0-9_]{2,15}$", "a1234567890123456"))
  assert_true(pat_ok("^\\d{4}-\\d{2}-\\d{2}$", "2026-12-10"))
  assert_true(!pat_ok("^\\d{4}-\\d{2}-\\d{2}$", "2026-1-10"))
}

///|
test "r17 pattern: empty match does not loop forever" {
  assert_true(pat_ok("(a*)*", "aaa"))
  assert_true(pat_ok("(a*)*", "bbb"))
  assert_true(pat_ok("(a?)*", ""))
  assert_true(pat_ok("(|a)*", "aa"))
  assert_true(pat_ok("x*", ""))
}

///|
test "r17 pattern: invalid patterns are errors" {
  assert_true(pat_err("("))
  assert_true(pat_err("(ab"))
  assert_true(pat_err("[abc"))
  assert_true(pat_err("[a-"))
  assert_true(pat_err("a\\"))
  assert_true(pat_err("a{2"))
  assert_true(pat_err("a{3,2}"))
  assert_true(pat_err("a{,3}"))
  assert_true(pat_err("a{2,3"))
  assert_true(pat_err("a)"))
  assert_true(pat_err("[z-a]"))
}

///|
test "r17 pattern: unsupported syntax is an error" {
  // Backreferences and lookaround are supported since
  // round 153, Unicode property escapes since round 155;
  // unsupported property names are still errors.
  assert_true(pat_err("\\p{Foo}"))
  assert_true(pat_err("a{2,1}"))
}

///|
test "r17 pattern: invalid pattern error messages name the problem" {
  assert_true(pat_err_msg("(").contains("unclosed group"))
  assert_true(pat_err_msg("[ab").contains("unclosed character class"))
  assert_true(pat_err_msg("x\\").contains("trailing backslash"))
  assert_true(pat_err_msg("a{3,2}").contains("invalid quantifier"))
}

///|
test "r17 pattern: regex_is_valid helper" {
  assert_true(@moonmark.regex_is_valid("^[a-z]+$"))
  assert_true(!@moonmark.regex_is_valid("(unclosed"))
  // `\1` with no group is a legacy octal escape (round
  // 157), so it is a valid pattern.
  assert_true(@moonmark.regex_is_valid("\\1"))
  assert_true(@moonmark.regex_is_valid(""))
}

///|
test "r17 pattern: search finds a match in the middle" {
  assert_true(pat_ok("port", "server port 8080"))
  assert_true(pat_ok("\\d+", "abc 42 def"))
  assert_true(!pat_ok("\\d+", "no digits here"))
  assert_true(pat_ok("b", "abc"))
}

///|
test "r17 pattern: nested groups and alternation" {
  assert_true(pat_ok("((a|b)c)+", "acbc"))
  assert_true(!pat_ok("^((a|b)c)+$", "acbd"))
  assert_true(pat_ok("(foo|bar)+baz", "foobarbarbaz"))
  assert_true(pat_ok("a(b(c))d", "abcd"))
}

///|
test "r17 pattern: dot and class do not cross newlines for dot" {
  assert_true(pat_ok("a.b", "a b"))
  assert_true(!pat_ok("a.b", "a\nb"))
  assert_true(pat_ok("[\\s\\S]", "\n"))
}

///|
test "r17 pattern: star over a long string finishes" {
  let mut long = ""
  let mut i = 0
  while i < 200 {
    long += "a"
    i += 1
  }
  assert_true(pat_ok("a*", long))
  assert_true(pat_ok("^a+$", long))
  assert_true(!pat_ok("^a+b$", long))
}

///|
test "r17 pattern: pathological nested quantifier stays bounded" {
  // (a+)+ on a long run of 'a's followed by a 'b' is the
  // classic catastrophic case for naive backtracking; the
  // step budget must make this return instead of hanging.
  let mut long = ""
  let mut i = 0
  while i < 40 {
    long += "a"
    i += 1
  }
  long += "b"
  match @moonmark.regex_search("^(a+)+$", long) {
    Ok(b) => assert_true(!b)
    Err(_) => assert_true(false)
  }
}

///|
test "pattern: named groups match like plain groups" {
  assert_true(pat_ok("^(?<word>[a-z]+)-(?<num>[0-9]+)$", "abc-123"))
  assert_true(!pat_ok("^(?<word>[a-z]+)-(?<num>[0-9]+)$", "abc-"))
  assert_true(pat_ok("(?<a>x)|(?<b>y)", "y"))
  assert_true(pat_ok("^(?<_$a1>ab)+$", "abab"))
}

///|
test "pattern: malformed named groups are errors" {
  assert_true(pat_err("(?<>a)"))
  assert_true(pat_err("(?<1a>a)"))
  assert_true(pat_err("(?<a b>a)"))
  assert_true(pat_err("(?<abc"))
  // Lookaround is supported since round 153 (see
  // schema_id_regex_test.mbt); a duplicate group name
  // in one branch is an error (disjoint alternatives
  // may repeat a name — see regex_dup_names_test.mbt).
  assert_true(pat_err("(?<a>x)(?<a>y)"))
}
