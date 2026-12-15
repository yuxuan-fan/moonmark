// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 3 (`yaml.mbt`,
/// round 136): explicit `?` keys, core-schema tags, complex
/// keys, aliases as keys, and multi-line plain / quoted scalar
/// folding. yaml-test-suite cases embedded here are verbatim
/// (input and expected JSON copied from the suite); cases the
/// suite gives no JSON for are marked "my expectation", and
/// cases that could not be embedded are listed at the end of
/// this file instead of being claimed as covered.
///
/// Run `moon test` to execute.
fn y3_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn y3_all(s : String) -> Result[Array[@moonmark.JsonValue], String] {
  @moonmark.yaml_parse_all(s)
}

// ---------------------------------------------------------------------
// Explicit `?` keys (block)
// ---------------------------------------------------------------------

///|
test "yaml3: explicit keys, yaml-test-suite 7W2P" {
  assert_eq(
    @moonmark.yaml_parse("? a\n? b\nc:\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Null),
          ("b", @moonmark.JsonValue::Null),
          ("c", @moonmark.JsonValue::Null),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys, yaml-test-suite GH63" {
  assert_eq(
    @moonmark.yaml_parse("? a\n: 1.3\nfifteen: d\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Float(1.3)),
          ("fifteen", @moonmark.JsonValue::String("d")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys, yaml-test-suite RR7F" {
  assert_eq(
    @moonmark.yaml_parse("a: 4.2\n? d\n: 23\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("d", @moonmark.JsonValue::Int(23L)),
          ("a", @moonmark.JsonValue::Float(4.2)),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys, yaml-test-suite S9E8 (spec example 5.3)" {
  // The `?` / `:` / `sea` lines are all at indent 2 under
  // `mapping:` (verified against the suite data branch).
  assert_eq(
    @moonmark.yaml_parse(
      "sequence:\n- one\n- two\nmapping:\n  ? sky\n  : blue\n  sea : green\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "sequence",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("one"),
              @moonmark.JsonValue::String("two"),
            ]),
          ),
          (
            "mapping",
            @moonmark.JsonValue::Object(
              Map([
                ("sky", @moonmark.JsonValue::String("blue")),
                ("sea", @moonmark.JsonValue::String("green")),
              ]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys, yaml-test-suite JTV5 (multi-line plain key)" {
  // A plain explicit key folds across lines (`a true`) and
  // its value folds too (`null d`); the second key folds as
  // well (`e 42`).
  assert_eq(
    @moonmark.yaml_parse("? a\n true\n: null\n d\n? e\n 42\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a true", @moonmark.JsonValue::String("null d")),
          ("e 42", @moonmark.JsonValue::Null),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys, yaml-test-suite A2M4 (spec example 6.2)" {
  // A sequence starting on the `:` line, with a nested
  // sequence on a dash line. The tabs are separators after
  // the `-` items.
  assert_eq(
    @moonmark.yaml_parse("? a\n: -\tb\n - -\tc\n - d\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("b"),
              @moonmark.JsonValue::Array([
                @moonmark.JsonValue::String("c"),
                @moonmark.JsonValue::String("d"),
              ]),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys with tags, yaml-test-suite (markz L1966)" {
  // Tags on explicit keys and values: `!!str a` stays the
  // string "a", `!!int 47` is the integer 47, `!!str d` is
  // the string "d".
  assert_eq(
    @moonmark.yaml_parse("?!!str a\n:!!int 47\n? c\n:!!str d\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(47L)),
          ("c", @moonmark.JsonValue::String("d")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: explicit keys in flow, spec examples 7.16 and 7.3 (my expectation)" {
  // The suite gives no JSON for these two flow cases; the
  // expectations below are this parser's (an empty `?` key
  // renders as the string "null", the way an empty block key
  // does).
  assert_eq(
    @moonmark.yaml_parse("{\n? explicit: entry,\nimplicit: entry,\n?\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("explicit", @moonmark.JsonValue::String("entry")),
          ("implicit", @moonmark.JsonValue::String("entry")),
          ("null", @moonmark.JsonValue::Null),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("{\n? foo:,\n: bar,\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo", @moonmark.JsonValue::Null),
          ("null", @moonmark.JsonValue::String("bar")),
        ]),
      ),
    ),
  )
}

// ---------------------------------------------------------------------
// Core-schema tags
// ---------------------------------------------------------------------

///|
test "yaml3: tags, yaml-test-suite 57H4 (spec example 8.22)" {
  assert_eq(
    @moonmark.yaml_parse(
      "sequence:!!seq\n- entry\n-!!seq\n - nested\nmapping:!!map\n foo: bar\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "sequence",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("entry"),
              @moonmark.JsonValue::Array([@moonmark.JsonValue::String("nested")]),
            ]),
          ),
          (
            "mapping",
            @moonmark.JsonValue::Object(
              Map([("foo", @moonmark.JsonValue::String("bar"))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, yaml-test-suite HMQ5 (spec example 6.23)" {
  assert_eq(
    @moonmark.yaml_parse("!!str &a1 \"foo\":\n!!str bar\n&a2 baz: *a1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo", @moonmark.JsonValue::String("bar")),
          ("baz", @moonmark.JsonValue::String("foo")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, yaml-test-suite (markz L544)" {
  assert_eq(
    @moonmark.yaml_parse(
      "!!str a: b\nc:!!int 42\ne:!!str f\ng: h\n!!str 23:!!bool false\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("b")),
          ("c", @moonmark.JsonValue::Int(42L)),
          ("e", @moonmark.JsonValue::String("f")),
          ("g", @moonmark.JsonValue::String("h")),
          ("23", @moonmark.JsonValue::Bool(false)),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, yaml-test-suite 2AUY and 33X3" {
  assert_eq(
    @moonmark.yaml_parse("-!!str a\n- b\n-!!int 42\n- d\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::String("b"),
        @moonmark.JsonValue::Int(42L),
        @moonmark.JsonValue::String("d"),
      ]),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("---\n-!!int 1\n-!!int -2\n-!!int 33\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Int(1L),
        @moonmark.JsonValue::Int(-2L),
        @moonmark.JsonValue::Int(33L),
      ]),
    ),
  )
}

///|
test "yaml3: tags, yaml-test-suite 35KP (multi-document, tagged)" {
  assert_eq(
    y3_all("---!!map\n? a\n: b\n---!!seq\n-!!str c\n---!!str\nd\ne\n"),
    Ok([
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("b"))]),
      ),
      @moonmark.JsonValue::Array([@moonmark.JsonValue::String("c")]),
      @moonmark.JsonValue::String("d e"),
    ]),
  )
}

///|
test "yaml3: tags, yaml-test-suite (markz L1346)" {
  assert_eq(
    @moonmark.yaml_parse("!!map {\n k:!!seq\n [ a,!!str b]\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "k",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("a"),
              @moonmark.JsonValue::String("b"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, yaml-test-suite BU8L (anchor then tag on next line)" {
  // The tag line is one space in (more indented than `key`),
  // and the mapping content is two spaces in (verified
  // against the suite data branch).
  assert_eq(
    @moonmark.yaml_parse("key: &anchor\n !!map\n  a: b\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "key",
            @moonmark.JsonValue::Object(
              Map([("a", @moonmark.JsonValue::String("b"))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, yaml-test-suite WZ62 (spec example 7.2, empty tagged node)" {
  // `foo:!!str,` is an empty node tagged `!!str` (""), and
  // `!!str:` is an empty key tagged `!!str` ("").
  assert_eq(
    @moonmark.yaml_parse("{\n foo:!!str,\n!!str: bar,\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo", @moonmark.JsonValue::String("")),
          ("", @moonmark.JsonValue::String("bar")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, verbatim core tags and tag validation" {
  assert_eq(
    @moonmark.yaml_parse("!<tag:yaml.org,2002:str> foo: bar\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
  // `!!int` re-reads the text: `42` is an integer, `4.2`
  // is not an integer.
  assert_eq(
    @moonmark.yaml_parse("a: !!int 42\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(42L))]))),
  )
  assert_true(y3_is_err("a: !!int 4.2\n"))
  assert_true(y3_is_err("a: !!bool yes\n"))
  assert_eq(
    @moonmark.yaml_parse("a: !!float 1.5\nb: !!null ~\nc: !!bool True\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Float(1.5)),
          ("b", @moonmark.JsonValue::Null),
          ("c", @moonmark.JsonValue::Bool(true)),
        ]),
      ),
    ),
  )
  // A tag on a collection checks the kind.
  assert_true(y3_is_err("a: !!seq 1\n"))
  assert_true(y3_is_err("a: !!map [1]\n"))
  assert_eq(
    @moonmark.yaml_parse("a: !!seq [1, 2]\nb: !!map {x: 1}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Int(1L),
              @moonmark.JsonValue::Int(2L),
            ]),
          ),
          (
            "b",
            @moonmark.JsonValue::Object(
              Map([("x", @moonmark.JsonValue::Int(1L))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: tags, local and type tags are accepted (round 144)" {
  // yaml-test-suite M5C3 / Z67P expect `!foo` to be accepted;
  // since round 144 it is, along with the YAML type tags.
  assert_eq(
    @moonmark.yaml_parse("!foo bar\n"),
    Ok(@moonmark.JsonValue::String("bar")),
  )
  assert_eq(
    @moonmark.yaml_parse("a: !!binary aGk=\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("hi"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: !!timestamp 2026-12-10\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("2026-12-10"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: !!set {x: null}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Object(
              Map([("x", @moonmark.JsonValue::Null)]),
            ),
          ),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: !<!bar> b\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("b"))]),
      ),
    ),
  )
  // An undefined named handle is still an error.
  assert_true(y3_is_err("a: !e!x b\n"))
  // A tag on an alias, and an anchor on an alias, are errors.
  assert_true(y3_is_err("a: !!str *x\n"))
  assert_true(y3_is_err("key1: &a value\nkey2: &b *a\n"))
}

// ---------------------------------------------------------------------
// Alias as key, complex keys
// ---------------------------------------------------------------------

///|
test "yaml3: alias as key, yaml-test-suite E76Z" {
  assert_eq(
    @moonmark.yaml_parse("&a a: &b b\n*b: *a\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("b")),
          ("b", @moonmark.JsonValue::String("a")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: complex keys, yaml-test-suite M2N8:1 and SBG9 (my expectation)" {
  // The suite gives no JSON for complex keys; this parser
  // renders a complex key as its compact JSON serialization.
  assert_eq(
    @moonmark.yaml_parse("? []: x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("[]", @moonmark.JsonValue::String("x"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("{a: [b, c], [d, e]: f}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("b"),
              @moonmark.JsonValue::String("c"),
            ]),
          ),
          ("[\"d\",\"e\"]", @moonmark.JsonValue::String("f")),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("? [a, b]: value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("[\"a\",\"b\"]", @moonmark.JsonValue::String("value"))]),
      ),
    ),
  )
}

// ---------------------------------------------------------------------
// Multi-line plain and quoted scalar folding
// ---------------------------------------------------------------------

///|
test "yaml3: folding, yaml-test-suite 4CQQ (spec example 2.18)" {
  assert_eq(
    @moonmark.yaml_parse(
      "plain:\n This unquoted scalar\n spans many lines.\nquoted: \"So does this\n quoted scalar.\\n\"\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "plain",
            @moonmark.JsonValue::String(
              "This unquoted scalar spans many lines.",
            ),
          ),
          (
            "quoted",
            @moonmark.JsonValue::String("So does this quoted scalar.\n"),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: folding, yaml-test-suite 5GBF and XV9V (spec example 6.5)" {
  // One blank line between the quoted lines folds to one
  // line feed; the block scalar clips its trailing blank
  // line to one line feed.
  assert_eq(
    @moonmark.yaml_parse(
      "Folding:\n \"Empty line\n \n as a line feed\"\nChomping: |\n Clipped empty lines\n \n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("Folding", @moonmark.JsonValue::String("Empty line\nas a line feed")),
          ("Chomping", @moonmark.JsonValue::String("Clipped empty lines\n")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: folding, yaml-test-suite A984" {
  assert_eq(
    @moonmark.yaml_parse("a: b\n c\nd:\n e\n f\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("b c")),
          ("d", @moonmark.JsonValue::String("e f")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: folding, yaml-test-suite NB6Z (blank line with a tab)" {
  assert_eq(
    @moonmark.yaml_parse("key:\n value\n with\n \t\n tabs\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("key", @moonmark.JsonValue::String("value with\ntabs"))]),
      ),
    ),
  )
}

///|
test "yaml3: folding, yaml-test-suite UV7Q (tab after spaces in a continuation)" {
  assert_eq(
    @moonmark.yaml_parse("x:\n - x\n  \tx\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "x",
            @moonmark.JsonValue::Array([@moonmark.JsonValue::String("x x")]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: folding, plain scalars with special characters" {
  // A plain scalar may contain most punctuation; a `#` only
  // starts a comment after a space, and `:` only separates
  // when followed by a space or the end of the line.
  assert_eq(
    @moonmark.yaml_parse("safe: a!\"#$%&'()*+,-./09:;<=>?@AZ[\\]^_`az{|}~\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "safe",
            @moonmark.JsonValue::String(
              "a!\"#$%&'()*+,-./09:;<=>?@AZ[\\]^_`az{|}~",
            ),
          ),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: ?foo\nb: :foo\nc: -foo\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("?foo")),
          ("b", @moonmark.JsonValue::String(":foo")),
          ("c", @moonmark.JsonValue::String("-foo")),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: folding, double-quoted escaped line break" {
  assert_eq(
    @moonmark.yaml_parse("a: \"foo\\\n  bar\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("foobar"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: 'foo\n  bar'\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("foo bar"))]),
      ),
    ),
  )
}

// ---------------------------------------------------------------------
// Empty keys and my-expectation cases
// ---------------------------------------------------------------------

///|
test "yaml3: empty keys (my expectation)" {
  // The suite gives no JSON for these; an empty key renders
  // as the string "null", the way an empty flow key does.
  assert_eq(
    @moonmark.yaml_parse(":\n"),
    Ok(@moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)]))),
  )
  assert_eq(
    @moonmark.yaml_parse(
      "plain key: in-line value\n: # Both empty\n\"quoted key\":\n- entry\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("plain key", @moonmark.JsonValue::String("in-line value")),
          ("null", @moonmark.JsonValue::Null),
          (
            "quoted key",
            @moonmark.JsonValue::Array([@moonmark.JsonValue::String("entry")]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml3: flow explicit key with a properly indented nested mapping (VJP3:1)" {
  assert_eq(
    @moonmark.yaml_parse("k: {\n  k\n  :\n  v\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "k",
            @moonmark.JsonValue::Object(
              Map([("k", @moonmark.JsonValue::String("v"))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

// ---------------------------------------------------------------------
// Error cases
// ---------------------------------------------------------------------

///|
test "yaml3: errors, yaml-test-suite H7J7 (tag line not more indented)" {
  // The tag line is at the same indent as `key` (verified
  // against the suite data branch), so it is an error.
  assert_true(y3_is_err("key: &x\n!!map\n  a: b\n"))
}

///|
test "yaml3: errors, yaml-test-suite U99R (comma attached to a tag in block context)" {
  assert_true(y3_is_err("-!!str, xxx\n"))
}

///|
test "yaml3: errors, yaml-test-suite HU3P (mapping separator on a continuation line)" {
  assert_true(y3_is_err("key:\n word1 word2\n no: key\n"))
}

///|
test "yaml3: errors, yaml-test-suite G7JE (multi-line implicit keys)" {
  assert_true(y3_is_err("a\nb: 1\nc\n d: 1\n"))
}

///|
test "yaml3: errors, yaml-test-suite 7LBH and D49Q (multi-line quoted implicit keys)" {
  assert_true(y3_is_err("\"a\nb\": 1\n\"c\n d\": 1\n"))
  assert_true(y3_is_err("'a\nb': 1\n'c\n d': 1\n"))
}

///|
test "yaml3: errors, yaml-test-suite DK95:1 (tab first in a quoted continuation)" {
  assert_true(y3_is_err("foo: \"bar\n\tbaz\"\n"))
}

///|
test "yaml3: errors, yaml-test-suite Y79Y (tabs around explicit keys)" {
  assert_true(y3_is_err("?\t-\n"))
  assert_true(y3_is_err("? -\n:\t-\n"))
  assert_true(y3_is_err("?\tkey:\n"))
  assert_true(y3_is_err("? key:\n:\tkey:\n"))
}

///|
test "yaml3: errors, yaml-test-suite 2CMS and C2SP (split keys)" {
  assert_true(y3_is_err("this\n is\n invalid: x\n"))
  assert_true(y3_is_err("[23\n]: 42\n"))
}

///|
test "yaml3: errors, comment lines inside plain scalars (L728, L1014, BS4K)" {
  assert_true(y3_is_err("key: word1\n# xxx\n word2\n"))
  assert_true(y3_is_err("word1 # comment\nword2\n"))
  assert_true(y3_is_err("word1 # comment\n\nword2\n"))
}

///|
test "yaml3: errors, a colon after a plain explicit key on the same line" {
  assert_true(y3_is_err("? a: 1\n"))
  assert_true(y3_is_err("a: b: c: d\n"))
}

// ---------------------------------------------------------------------
// Cases NOT embedded (recorded honestly, not claimed as covered)
// ---------------------------------------------------------------------
//
// - VJP3 (flow key at the wrong indent): the suite says it is an
//   error, but this parser does not check flow indentation, so it
//   is not embedded. VJP3:1 (properly indented) is embedded above.
// - M5C3 / Z67P (a `!foo` local tag): not embedded verbatim;
//   local-tag acceptance (the suite's expectation) is tested
//   above since round 144.
// - `!<!bar>` (a verbatim local tag): same as above; only the
//   verbatim core-tag form (`!<tag:yaml.org,2002:str>`) is
//   embedded above.
// - M5DY (spec example 2.11, complex keys): the suite gives no
//   JSON and the exact input was not re-verified this round;
//   complex keys are covered by M2N8:1 and SBG9 above instead.
// - FBC9 (plain scalar with many special characters): the exact
//   input was not re-verified this round; the same characters
//   are covered by "plain scalars with special characters" above.
// - The markz L2378 case (multi-line quoted/plain with comments,
//   explicit `?`/`:` with comments, anchor, block scalar): no
//   suite header or JSON, so it is not embedded; its shapes are
//   covered by the cases above.
// - 9MMW (single-pair implicit entries): not found on the markz
//   page; already covered by 87E4 / L9U5 in round 132.
