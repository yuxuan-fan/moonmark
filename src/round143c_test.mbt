// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 5 (`yaml.mbt`,
/// round 143, slice C): yaml-test-suite full-coverage batch 2.
///
/// Slice C covers 40 suite cases fetched individually from the
/// yaml-test-suite repository (`src/*.yaml` on main, each file
/// read on its own — no bulk download). 34 files are embedded
/// below: 9BXH, 9CWY, 9DXL, 9FMG, 9HCY, 9J7A, 9JBA, 9KAX,
/// 9KBC, 9MAG, 9MMA, 9MQT (2 subtests), 9SA2, 9SHH, 9TFX,
/// 9U5K, 9YRD, AB8U, AVM7, AZ63, AZW3, B3HG, B63P, BD7L,
/// BF9H, CFD4, CML9, CN3R, CPZ3, CQ3W, CT4Q, CTN5, CVW2,
/// CXX2. Four files are not embedded here (non-core tags,
/// supported since round 144): 9WXW (`!foo` + `%TAG`),
/// C4HZ (`%TAG` +
/// `!shape`/`!circle`/`!line`/`!label`), CC74 (`%TAG !e!` +
/// `!e!foo`), CUP7 (`!local`) — all four embedded verbatim
/// in round 146. BEC7 is ambiguous, not embedded: it
/// expects `%YAML 1.3` to parse, but the parser rejects
/// any `%YAML` version but 1.2 per another suite case
/// (tag `1.3-err`), so the two cases conflict. 9C9N was
/// fixed (flow continuation indentation) and embedded in
/// round 146.
///
/// This slice drove seven parser fixes in `src/yaml.mbt`:
/// multiline quoted scalars in flow context (9BXH, 9SA2),
/// document markers inside multiline quoted scalars (9MQT),
/// `%` directives after `...` (9DXL), comments needing a
/// separation space after a flow collection or quoted scalar
/// (9JBA) and inside flow collections (CVW2), a leading comma
/// in a flow sequence (9MAG), an empty entry as the last entry
/// of a flow sequence (CTN5), trailing whitespace stripped
/// before a quoted-scalar line break folds (9TFX), a `- ` line
/// more indented than the enclosing block continuing a plain
/// scalar (AB8U), an explicit `?` key in a flow sequence
/// (CT4Q), and a block mapping after node properties on the
/// `---` line (CXX2).
///
/// In the suite's `src/*.yaml` files the marker `␣` means a
/// trailing space and `∎` means no final newline; both are
/// applied verbatim below.
///
/// Run `moon test` to execute.
fn sc_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yamlC: suite 9BXH multiline doublequoted flow mapping key without value" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n- { \"single line\", a: b}\n- { \"multi\n  line\", a: b}\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("single line", @moonmark.JsonValue::Null),
            ("a", @moonmark.JsonValue::String("b")),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            ("multi line", @moonmark.JsonValue::Null),
            ("a", @moonmark.JsonValue::String("b")),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yamlC: suite 9CWY invalid scalar at end of mapping is an error" {
  assert_eq(sc_is_err("key:\n - item1\n - item2\ninvalid\n"), true)
}

///|
test "yamlC: suite 9DXL spec example 9.6 stream" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "Mapping: Document\n---\n# Empty\n...\n%YAML 1.2\n---\nmatches %: 20\n",
    ),
    Ok([
      @moonmark.JsonValue::Object(
        Map([("Mapping", @moonmark.JsonValue::String("Document"))]),
      ),
      @moonmark.JsonValue::Null,
      @moonmark.JsonValue::Object(
        Map([("matches %", @moonmark.JsonValue::Int(20L))]),
      ),
    ]),
  )
}

///|
test "yamlC: suite 9FMG multi-level mapping indent" {
  assert_eq(
    @moonmark.yaml_parse("a:\n  b:\n    c: d\n  e:\n    f: g\nh: i\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Object(
              Map([
                (
                  "b",
                  @moonmark.JsonValue::Object(
                    Map([("c", @moonmark.JsonValue::String("d"))]),
                  ),
                ),
                (
                  "e",
                  @moonmark.JsonValue::Object(
                    Map([("f", @moonmark.JsonValue::String("g"))]),
                  ),
                ),
              ]),
            ),
          ),
          ("h", @moonmark.JsonValue::String("i")),
        ]),
      ),
    ),
  )
}

///|
test "yamlC: suite 9HCY need document footer before directives is an error" {
  assert_eq(
    sc_is_err(
      "!foo \"bar\"\n\n%TAG ! tag:example.com,2000:app/\n---\n!foo \"bar\"\n",
    ),
    true,
  )
}

///|
test "yamlC: suite 9J7A simple mapping indent" {
  assert_eq(
    @moonmark.yaml_parse("foo:\n  bar: baz\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "foo",
            @moonmark.JsonValue::Object(
              Map([("bar", @moonmark.JsonValue::String("baz"))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlC: suite 9JBA invalid comment after end of flow sequence is an error" {
  assert_eq(sc_is_err("---\n[ a, b, c, ]#invalid\n"), true)
}

///|
test "yamlC: suite 9KAX various combinations of tags and anchors" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "---\n&a1\n!!str\nscalar1\n---\n!!str\n&a2\nscalar2\n---\n&a3\n!!str scalar3\n---\n&a4 !!map\n&a5 !!str key5: value4\n---\na6: 1\n&anchor6 b6: 2\n---\n!!map\n&a8 !!str key8: value7\n---\n!!map\n!!str &a10 key10: value9\n---\n!!str &a11\nvalue11\n",
    ),
    Ok([
      @moonmark.JsonValue::String("scalar1"),
      @moonmark.JsonValue::String("scalar2"),
      @moonmark.JsonValue::String("scalar3"),
      @moonmark.JsonValue::Object(
        Map([("key5", @moonmark.JsonValue::String("value4"))]),
      ),
      @moonmark.JsonValue::Object(
        Map([
          ("a6", @moonmark.JsonValue::Int(1L)),
          ("b6", @moonmark.JsonValue::Int(2L)),
        ]),
      ),
      @moonmark.JsonValue::Object(
        Map([("key8", @moonmark.JsonValue::String("value7"))]),
      ),
      @moonmark.JsonValue::Object(
        Map([("key10", @moonmark.JsonValue::String("value9"))]),
      ),
      @moonmark.JsonValue::String("value11"),
    ]),
  )
}

///|
test "yamlC: suite 9KBC mapping starting at --- line is an error" {
  assert_eq(sc_is_err("--- key1: value1\n    key2: value2\n"), true)
}

///|
test "yamlC: suite 9MAG flow sequence with invalid comma at beginning is an error" {
  assert_eq(sc_is_err("---\n[ , a, b, c ]\n"), true)
}

///|
test "yamlC: suite 9MMA directive by itself with no document is an error" {
  assert_eq(sc_is_err("%YAML 1.2\n"), true)
}

///|
test "yamlC: suite 9MQT scalar doc with '...' in content" {
  assert_eq(
    @moonmark.yaml_parse("--- \"a\n...x\nb\"\n"),
    Ok(@moonmark.JsonValue::String("a ...x b")),
  )
  // `... x` inside the quoted scalar is a document-end marker,
  // so the second form is an error in the suite.
  assert_eq(sc_is_err("--- \"a\n... x\nb\"\n"), true)
}

///|
test "yamlC: suite 9SA2 multiline double quoted flow mapping key" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n- { \"single line\": value}\n- { \"multi\n  line\": value}\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("single line", @moonmark.JsonValue::String("value"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("multi line", @moonmark.JsonValue::String("value"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlC: suite 9SHH spec example 5.8 quoted scalar indicators" {
  assert_eq(
    @moonmark.yaml_parse("single: 'text'\ndouble: \"text\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("single", @moonmark.JsonValue::String("text")),
          ("double", @moonmark.JsonValue::String("text")),
        ]),
      ),
    ),
  )
}

///|
test "yamlC: suite 9TFX spec example 7.6 double quoted lines" {
  // The suite's `␣` on the "2nd non-empty" line is a trailing
  // space; a blank line separates the 1st and 2nd lines, so
  // that break folds to `\n`, while the break between the 2nd
  // and 3rd lines folds to a single space.
  assert_eq(
    @moonmark.yaml_parse(
      "---\n\" 1st non-empty\n\n 2nd non-empty \n 3rd non-empty \"\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        " 1st non-empty\n2nd non-empty 3rd non-empty ",
      ),
    ),
  )
}

///|
test "yamlC: suite 9U5K spec example 2.12 compact nested mapping" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n# Products purchased\n- item    : Super Hoop\n  quantity: 1\n- item    : Basketball\n  quantity: 4\n- item    : Big Shoes\n  quantity: 1\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("item", @moonmark.JsonValue::String("Super Hoop")),
            ("quantity", @moonmark.JsonValue::Int(1L)),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            ("item", @moonmark.JsonValue::String("Basketball")),
            ("quantity", @moonmark.JsonValue::Int(4L)),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            ("item", @moonmark.JsonValue::String("Big Shoes")),
            ("quantity", @moonmark.JsonValue::Int(1L)),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yamlC: suite 9YRD multiline scalar at top level" {
  // The suite's `␣␣` after `b` are two trailing spaces;
  // they fold away, and the blank line before `e` folds to `\n`.
  assert_eq(
    @moonmark.yaml_parse("a\nb  \n  c\nd\n\ne\n"),
    Ok(@moonmark.JsonValue::String("a b c d\ne")),
  )
}

///|
test "yamlC: suite AB8U sequence entry that looks like two" {
  assert_eq(
    @moonmark.yaml_parse("- single multiline\n - sequence entry\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("single multiline - sequence entry"),
      ]),
    ),
  )
}

///|
test "yamlC: suite AVM7 empty stream" {
  // The suite's yaml is `∎` (empty input, no final newline)
  // and its json is empty: zero documents.
  assert_eq(@moonmark.yaml_parse_all(""), Ok([]))
  assert_eq(@moonmark.yaml_parse(""), Ok(@moonmark.JsonValue::Null))
}

///|
test "yamlC: suite AZ63 sequence with same indentation as parent mapping" {
  assert_eq(
    @moonmark.yaml_parse("one:\n- 2\n- 3\nfour: 5\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "one",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Int(2L),
              @moonmark.JsonValue::Int(3L),
            ]),
          ),
          ("four", @moonmark.JsonValue::Int(5L)),
        ]),
      ),
    ),
  )
}

///|
test "yamlC: suite AZW3 lookahead test cases" {
  assert_eq(
    @moonmark.yaml_parse("- bla\"keks: foo\n- bla]keks: foo\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("bla\"keks", @moonmark.JsonValue::String("foo"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("bla]keks", @moonmark.JsonValue::String("foo"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlC: suite B3HG spec example 8.9 folded scalar" {
  // The suite's `↵` lines are empty lines; clip chomping
  // keeps a single trailing line feed.
  assert_eq(
    @moonmark.yaml_parse("--- >\n folded\n text\n\n\n"),
    Ok(@moonmark.JsonValue::String("folded text\n")),
  )
}

///|
test "yamlC: suite B63P directive without document is an error" {
  assert_eq(sc_is_err("%YAML 1.2\n...\n"), true)
}

///|
test "yamlC: suite BD7L invalid mapping after sequence is an error" {
  assert_eq(sc_is_err("- item1\n- item2\ninvalid: x\n"), true)
}

///|
test "yamlC: suite BF9H trailing comment in multiline plain scalar is an error" {
  assert_eq(sc_is_err("---\nplain: a\n b # end of scalar\n c\n"), true)
}

///|
test "yamlC: suite CFD4 empty implicit key in single pair flow sequences" {
  // The suite gives no JSON for this case; the tree shows an
  // empty (null) key in each single-pair flow mapping, and an
  // empty key renders as the string "null" (round 136).
  assert_eq(
    @moonmark.yaml_parse("- [ : empty key ]\n- [: another empty key]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::Object(
            Map([("null", @moonmark.JsonValue::String("empty key"))]),
          ),
        ]),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::Object(
            Map([("null", @moonmark.JsonValue::String("another empty key"))]),
          ),
        ]),
      ]),
    ),
  )
}

///|
test "yamlC: suite CML9 missing comma in flow is an error" {
  assert_eq(sc_is_err("key: [ word1\n#  xxx\n  word2 ]\n"), true)
}

///|
test "yamlC: suite CN3R various location of anchors in flow sequence" {
  assert_eq(
    @moonmark.yaml_parse(
      "&flowseq [\n a: b,\n &c c: d,\n { &e e: f },\n &g { g: h }\n]\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("a", @moonmark.JsonValue::String("b"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("c", @moonmark.JsonValue::String("d"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("e", @moonmark.JsonValue::String("f"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("g", @moonmark.JsonValue::String("h"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlC: suite CPZ3 doublequoted scalar starting with a tab" {
  assert_eq(
    @moonmark.yaml_parse("---\ntab: \"\\tstring\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("tab", @moonmark.JsonValue::String("\tstring"))]),
      ),
    ),
  )
}

///|
test "yamlC: suite CQ3W double quoted string without closing quote is an error" {
  assert_eq(sc_is_err("---\nkey: \"missing closing quote\n"), true)
}

///|
test "yamlC: suite CT4Q spec example 7.20 single pair explicit entry" {
  assert_eq(
    @moonmark.yaml_parse("[\n? foo\n bar : baz\n]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("foo bar", @moonmark.JsonValue::String("baz"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlC: suite CTN5 flow sequence with invalid extra comma is an error" {
  assert_eq(sc_is_err("---\n[ a, b, c, , ]\n"), true)
}

///|
test "yamlC: suite CVW2 invalid comment after comma is an error" {
  assert_eq(sc_is_err("---\n[ a, b, c,#invalid\n]\n"), true)
}

///|
test "yamlC: suite CXX2 mapping with anchor on document start line is an error" {
  assert_eq(sc_is_err("--- &anchor a: b\n"), true)
}

///|
test "yamlC: suite slice C accounting" {
  // Round 142 embedded 64 cases (with 1 out of scope). This
  // slice embeds 34 more files (9MQT counts once: 2 subtests,
  // 1 file). 4 files are not embedded verbatim (non-core
  // tags, supported since round 144: 9WXW, C4HZ, CC74,
  // CUP7), 1 is ambiguous
  // (BEC7: `%YAML 1.3` accepted here but rejected by another
  // suite case tagged `1.3-err`), and 1 awaits a parser fix
  // (9C9N: flow-sequence continuation lines at column 0 must
  // be rejected, which needs the enclosing block indent
  // threaded through flow parsing). 34 + 4 + 1 + 1 = 40 files.
  let embedded_before = 64
  let embedded_now = 34
  let out_of_scope = 4
  let ambiguous = 1
  let needs_central_fix = 1
  assert_eq(embedded_before + embedded_now, 98)
  assert_eq(embedded_now + out_of_scope + ambiguous + needs_central_fix, 40)
}
