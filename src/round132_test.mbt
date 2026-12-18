// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 2 (`yaml.mbt`,
/// round 132): flow collections, block scalars, anchors and
/// aliases, and multi-document streams. Tags, directives and
/// explicit `?` keys are still rejected; yaml-test-suite
/// sampled cases are at the end of this file.
///
/// Run `moon test` to execute.
fn y2_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn y2_err_msg(s : String) -> String {
  match @moonmark.yaml_parse(s) {
    Ok(_) => ""
    Err(m) => m
  }
}

///|
fn y2_all(s : String) -> Result[Array[@moonmark.JsonValue], String] {
  @moonmark.yaml_parse_all(s)
}

///|
fn y2_all_err_msg(s : String) -> String {
  match @moonmark.yaml_parse_all(s) {
    Ok(_) => ""
    Err(m) => m
  }
}

// ---------------------------------------------------------------------
// Flow collections
// ---------------------------------------------------------------------

///|
test "yaml2: flow mapping and sequence" {
  assert_eq(
    @moonmark.yaml_parse("{a: 1, b: two}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(1L)),
          ("b", @moonmark.JsonValue::String("two")),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("[1, 2, 3]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Int(1L),
        @moonmark.JsonValue::Int(2L),
        @moonmark.JsonValue::Int(3L),
      ]),
    ),
  )
}

///|
test "yaml2: nested flow collections" {
  assert_eq(
    @moonmark.yaml_parse("{a: [1, {b: 2}], c: {}}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Int(1L),
              @moonmark.JsonValue::Object(
                Map([("b", @moonmark.JsonValue::Int(2L))]),
              ),
            ]),
          ),
          ("c", @moonmark.JsonValue::Object(Map([]))),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: empty flow collections" {
  assert_eq(
    @moonmark.yaml_parse("{}\n"),
    Ok(@moonmark.JsonValue::Object(Map([]))),
  )
  assert_eq(@moonmark.yaml_parse("[]\n"), Ok(@moonmark.JsonValue::Array([])))
  assert_eq(
    @moonmark.yaml_parse("a: {}\nb: []\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Object(Map([]))),
          ("b", @moonmark.JsonValue::Array([])),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: flow in mapping values and sequence items" {
  assert_eq(
    @moonmark.yaml_parse("a: [1, 2]\nb: {x: true}\n"),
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
              Map([("x", @moonmark.JsonValue::Bool(true))]),
            ),
          ),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("- {a: 1}\n- [2, 3]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))])),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::Int(2L),
          @moonmark.JsonValue::Int(3L),
        ]),
      ]),
    ),
  )
}

///|
test "yaml2: flow quoted keys and scalar types" {
  assert_eq(
    @moonmark.yaml_parse("{\"a b\": 'x', \"c\": 3}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a b", @moonmark.JsonValue::String("x")),
          ("c", @moonmark.JsonValue::Int(3L)),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("[true, false, null, ~, 1.5, 0x10]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Bool(true),
        @moonmark.JsonValue::Bool(false),
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::Float(1.5),
        @moonmark.JsonValue::Int(16L),
      ]),
    ),
  )
}

///|
test "yaml2: flow collections may span lines" {
  assert_eq(
    @moonmark.yaml_parse("a: [\n  1,\n  2\n]\n"),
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
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("{\n  a: 1,\n  b: 2\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(1L)),
          ("b", @moonmark.JsonValue::Int(2L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: flow comments are skipped" {
  assert_eq(
    @moonmark.yaml_parse("{a: 1, # comment\n b: 2}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(1L)),
          ("b", @moonmark.JsonValue::Int(2L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: flow plain scalar with colon" {
  assert_eq(
    @moonmark.yaml_parse("{url: http://example.com:8080/x}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("url", @moonmark.JsonValue::String("http://example.com:8080/x"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("{http://x: 1}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("http://x", @moonmark.JsonValue::Int(1L))]),
      ),
    ),
  )
}

///|
test "yaml2: flow empty values are null" {
  assert_eq(
    @moonmark.yaml_parse("{a:, b: 2}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Null),
          ("b", @moonmark.JsonValue::Int(2L)),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("{a}\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Null)]))),
  )
}

///|
test "yaml2: flow errors report line and column" {
  assert_eq(
    y2_err_msg("{a: 1\n"),
    "unexpected end of input in flow collection (line 1, column 1)",
  )
  assert_eq(
    y2_err_msg("{a [1]}\n"),
    "expected ':' in flow mapping (line 1, column 4)",
  )
  assert_eq(
    y2_err_msg("[1 [2]]\n"),
    "expected ',' or ']' in flow sequence (line 1, column 4)",
  )
  assert_eq(
    y2_err_msg("{a: 1} junk\n"),
    "unexpected characters after flow collection (line 1, column 8)",
  )
  assert_true(y2_is_err("[1, 2\n"))
  assert_true(y2_is_err("{a: [1, 2}\n"))
}

///|
test "yaml2: flow plain scalar may contain spaces" {
  // A plain scalar with a space is one scalar, so a bare key
  // with a space and a two-word sequence item are both valid.
  assert_eq(
    @moonmark.yaml_parse("{a 1}\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a 1", @moonmark.JsonValue::Null)]))),
  )
  assert_eq(
    @moonmark.yaml_parse("[1 2]\n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("1 2")])),
  )
}

// ---------------------------------------------------------------------
// Block scalars
// ---------------------------------------------------------------------

///|
test "yaml2: literal block scalar" {
  assert_eq(
    @moonmark.yaml_parse("a: |\n  line1\n  line2\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("line1\nline2\n"))]),
      ),
    ),
  )
}

///|
test "yaml2: folded block scalar" {
  assert_eq(
    @moonmark.yaml_parse("a: >\n  one\n  two\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("one two\n"))]),
      ),
    ),
  )
  // A blank line between folded lines keeps one line feed
  // (the break is preserved, not doubled).
  assert_eq(
    @moonmark.yaml_parse("a: >\n  one\n\n  two\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("one\ntwo\n"))]),
      ),
    ),
  )
  // More-indented lines are not folded.
  assert_eq(
    @moonmark.yaml_parse("a: >\n  one\n    two\n  three\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("one\n  two\nthree\n"))]),
      ),
    ),
  )
}

///|
test "yaml2: block scalar chomping" {
  assert_eq(
    @moonmark.yaml_parse("a: |-\n  x\n  y\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("x\ny"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: |+\n  x\n\n\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("x\n\n\n"))]),
      ),
    ),
  )
  // Clip (default) keeps exactly one trailing newline.
  assert_eq(
    @moonmark.yaml_parse("a: |\n  x\n\n\nb: 1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("x\n")),
          ("b", @moonmark.JsonValue::Int(1L)),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: >-\n  one\n  two\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("one two"))]),
      ),
    ),
  )
}

///|
test "yaml2: block scalar indent indicator" {
  assert_eq(
    @moonmark.yaml_parse("a: |2\n  x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("x\n"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: |1\n x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("x\n"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: |-2\n  x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("x"))]),
      ),
    ),
  )
  assert_eq(
    y2_err_msg("a: |2\n x\n"),
    "block scalar content is less indented than the declared indent (line 2, column 2)",
  )
}

///|
test "yaml2: block scalar in a sequence item and empty scalar" {
  assert_eq(
    @moonmark.yaml_parse("- |\n  x\n  y\n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("x\ny\n")])),
  )
  assert_eq(
    @moonmark.yaml_parse("a: |\nb: 1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("")),
          ("b", @moonmark.JsonValue::Int(1L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: block scalar hash is literal text, bad header errors" {
  assert_eq(
    @moonmark.yaml_parse("a: |\n  # not a comment\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("# not a comment\n"))]),
      ),
    ),
  )
  assert_eq(
    y2_err_msg("a: |x\n  y\n"),
    "unexpected characters after block scalar header (line 1, column 5)",
  )
}

// ---------------------------------------------------------------------
// Anchors and aliases
// ---------------------------------------------------------------------

///|
test "yaml2: anchor and alias in a mapping" {
  assert_eq(
    @moonmark.yaml_parse("a: &x 1\nb: *x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(1L)),
          ("b", @moonmark.JsonValue::Int(1L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: anchor on a nested mapping and an indentless sequence" {
  assert_eq(
    @moonmark.yaml_parse("a: &x\n  k: 1\nb: *x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Object(
              Map([("k", @moonmark.JsonValue::Int(1L))]),
            ),
          ),
          (
            "b",
            @moonmark.JsonValue::Object(
              Map([("k", @moonmark.JsonValue::Int(1L))]),
            ),
          ),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("key: &a\n- 1\n- 2\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "key",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Int(1L),
              @moonmark.JsonValue::Int(2L),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: anchor on flow and block scalar values" {
  assert_eq(
    @moonmark.yaml_parse("a: &x [1, 2]\nb: *x\n"),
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
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Int(1L),
              @moonmark.JsonValue::Int(2L),
            ]),
          ),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: &x |\n  hi\nb: *x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("hi\n")),
          ("b", @moonmark.JsonValue::String("hi\n")),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("a: &x {k: 1}\nb: *x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Object(
              Map([("k", @moonmark.JsonValue::Int(1L))]),
            ),
          ),
          (
            "b",
            @moonmark.JsonValue::Object(
              Map([("k", @moonmark.JsonValue::Int(1L))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: anchor and alias in sequence items" {
  assert_eq(
    @moonmark.yaml_parse("- &x 1\n- *x\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Int(1L),
        @moonmark.JsonValue::Int(1L),
      ]),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("- &x\n  k: 1\n- *x\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(Map([("k", @moonmark.JsonValue::Int(1L))])),
        @moonmark.JsonValue::Object(Map([("k", @moonmark.JsonValue::Int(1L))])),
      ]),
    ),
  )
}

///|
test "yaml2: undefined alias and forward reference are errors" {
  assert_eq(y2_err_msg("a: *x\n"), "undefined anchor 'x' (line 1, column 4)")
  assert_eq(
    y2_err_msg("a: *x\nb: &x 1\n"),
    "undefined anchor 'x' (line 1, column 4)",
  )
  assert_eq(
    y2_err_msg("a: *x junk\n"),
    "unexpected characters after alias (line 1, column 7)",
  )
}

///|
test "yaml2: anchor on a mapping key is dropped" {
  assert_eq(
    @moonmark.yaml_parse("&a k: 1\n"),
    Ok(@moonmark.JsonValue::Object(Map([("k", @moonmark.JsonValue::Int(1L))]))),
  )
}

// ---------------------------------------------------------------------
// Multi-document streams
// ---------------------------------------------------------------------

///|
test "yaml2: yaml_parse_all with document markers" {
  assert_eq(
    y2_all("---\na: 1\n---\nb: 2\n"),
    Ok([
      @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))])),
      @moonmark.JsonValue::Object(Map([("b", @moonmark.JsonValue::Int(2L))])),
    ]),
  )
  assert_eq(
    y2_all("hello\n---\nworld\n"),
    Ok([
      @moonmark.JsonValue::String("hello"),
      @moonmark.JsonValue::String("world"),
    ]),
  )
}

///|
test "yaml2: yaml_parse_all with end markers" {
  assert_eq(
    y2_all("a: 1\n...\n---\nb: 2\n"),
    Ok([
      @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))])),
      @moonmark.JsonValue::Object(Map([("b", @moonmark.JsonValue::Int(2L))])),
    ]),
  )
  assert_eq(
    y2_all("---\na: 1\n...\n"),
    Ok([@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))]))]),
  )
}

///|
test "yaml2: yaml_parse_all with content on the marker line" {
  assert_eq(
    y2_all("--- a: 1\n--- b: 2\n"),
    Ok([
      @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))])),
      @moonmark.JsonValue::Object(Map([("b", @moonmark.JsonValue::Int(2L))])),
    ]),
  )
  assert_eq(
    y2_all("--- {a: 1}\n"),
    Ok([@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))]))]),
  )
  assert_eq(
    y2_all("--- - x\n--- - y\n"),
    Ok([
      @moonmark.JsonValue::Array([@moonmark.JsonValue::String("x")]),
      @moonmark.JsonValue::Array([@moonmark.JsonValue::String("y")]),
    ]),
  )
}

///|
test "yaml2: yaml_parse_all empty stream and empty documents" {
  assert_eq(y2_all(""), Ok([]))
  assert_eq(
    y2_all("---\n---\n"),
    Ok([@moonmark.JsonValue::Null, @moonmark.JsonValue::Null]),
  )
  assert_eq(y2_all("---\n...\n"), Ok([@moonmark.JsonValue::Null]))
  // A comment-only stream has no documents at all.
  assert_eq(y2_all("# only a comment\n"), Ok([]))
}

///|
test "yaml2: yaml_parse_all anchors do not cross documents" {
  assert_eq(
    y2_all_err_msg("---\na: &x 1\n---\nb: *x\n"),
    "undefined anchor 'x' (line 4, column 4)",
  )
}

///|
test "yaml2: yaml_parse_all errors" {
  // A lone `...` is an empty stream, not an error
  // (yaml-test-suite QT73).
  assert_eq(@moonmark.yaml_parse_all("...\n"), Ok([]))
  assert_eq(
    y2_all_err_msg("hello\nworld: 1\n"),
    "unexpected content after document (line 2, column 1)",
  )
  // A bare document may follow a `...` end marker
  // (yaml-test-suite 7Z25, embedded in round 146).
  assert_eq(
    y2_all("a: 1\n...\nb: 2\n"),
    Ok([
      @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))])),
      @moonmark.JsonValue::Object(Map([("b", @moonmark.JsonValue::Int(2L))])),
    ]),
  )
}

///|
test "yaml2: yaml_parse rejects multiple documents" {
  assert_eq(
    y2_err_msg("a: 1\n---\nb: 2\n"),
    "multiple documents in input; use yaml_parse_all",
  )
  assert_eq(
    @moonmark.yaml_parse("---\na: 1\n...\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))]))),
  )
}

// ---------------------------------------------------------------------
// yaml_to_json with the new constructs
// ---------------------------------------------------------------------

///|
test "yaml2: yaml_to_json renders flow and block scalar values" {
  match @moonmark.yaml_parse("a: [1, 2]\n") {
    Ok(v) => assert_eq(@moonmark.yaml_to_json(v), "{\"a\":[1,2]}")
    Err(_) => assert_true(false)
  }
  match @moonmark.yaml_parse("a: |\n  x\n") {
    Ok(v) => assert_eq(@moonmark.yaml_to_json(v), "{\"a\":\"x\\n\"}")
    Err(_) => assert_true(false)
  }
  match y2_all("---\na: 1\n---\nb: 2\n") {
    Ok(docs) => {
      assert_eq(docs.length(), 2)
      assert_eq(@moonmark.yaml_to_json(docs[1]), "{\"b\":2}")
    }
    Err(_) => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Round 132 fixes found by yaml-test-suite sampling
// ---------------------------------------------------------------------

///|
test "yaml2: trailing comma is allowed in flow collections" {
  // yaml-test-suite 87E4 and L9U5: a trailing comma before
  // the closing bracket is valid YAML.
  assert_eq(
    @moonmark.yaml_parse("[1, 2,]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Int(1L),
        @moonmark.JsonValue::Int(2L),
      ]),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("{a: 1,}\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))]))),
  )
}

///|
test "yaml2: literal block scalar keeps blank-line spaces" {
  // A blank line with 4 spaces at content indent 2 keeps
  // 2 spaces (yaml-test-suite L24T shows the same rule
  // with 3 spaces keeping 1).
  assert_eq(
    @moonmark.yaml_parse("a: |\n  x\n    \n  y\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("x\n  \ny\n"))]),
      ),
    ),
  )
}

///|
test "yaml2: tab after the indent is literal block scalar content" {
  // yaml-test-suite J3BT (Spec Example 5.12): a tab after
  // the indentation spaces is content, not an indentation
  // error.
  assert_eq(
    @moonmark.yaml_parse("block: |\n  void main() {\n  \tprintf(\"x\");\n  }\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "block",
            @moonmark.JsonValue::String("void main() {\n\tprintf(\"x\");\n}\n"),
          ),
        ]),
      ),
    ),
  )
  // A tab-only line before any content is an indentation
  // error (yaml-test-suite Y79Y).
  assert_true(y2_is_err("foo: |\n\t\nbar: 1\n"))
}

///|
test "yaml2: leading blank lines cannot exceed the first content line" {
  // yaml-test-suite S98Z: blank lines with 2 and 3 spaces
  // before a first content line at indent 1 are an error.
  assert_true(y2_is_err("empty block scalar: >\n \n  \n   \n # comment\n"))
}

///|
test "yaml2: anchor on an alias and alias as a key are errors" {
  // yaml-test-suite SR86: an alias node cannot carry an
  // anchor, in block or flow context.
  assert_true(y2_is_err("key1: &a value\nkey2: &b *a\n"))
  assert_true(y2_is_err("key1: &a value\nkey2: [&b *a]\n"))
  // yaml-test-suite SU74: an anchor on an alias is an error,
  // with the anchor defined so the error is the anchor, not
  // an undefined alias. A bare alias as a key is valid since
  // round 136 (yaml-test-suite E76Z).
  assert_true(y2_is_err("key1: &alias value1\n&b *alias: value2\n"))
}

///|
test "yaml2: block sequence entry on a value line is an error" {
  // yaml-test-suite 5U3A and SY6V: a `-` item cannot start
  // on the same line as a mapping value or an anchor.
  assert_true(y2_is_err("key: - a\n"))
  assert_true(y2_is_err("&anchor - sequence entry\n"))
  // yaml-test-suite YJV2: a lone `-` is not a plain scalar
  // in flow context.
  assert_true(y2_is_err("a: [-]\n"))
}

// ---------------------------------------------------------------------
// yaml-test-suite sampled cases
//
// Each case is verbatim from the suite (input between the
// `---` markers and the expected JSON, read one by one from
// the yaml-test-suite repository and its mirror at
// markz.amitkaps.com). This is a sample, not full coverage:
// the suite has hundreds of cases; explicit `?` keys, tags,
// complex keys, aliases as keys, and multi-line plain/quoted
// scalars are covered by the later YAML test files
// (round136, round142, round143a-g, round144).
// ---------------------------------------------------------------------

///|
test "yaml2: suite 54T7 flow mapping" {
  assert_eq(
    @moonmark.yaml_parse("---\n{foo: you, bar: far}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo", @moonmark.JsonValue::String("you")),
          ("bar", @moonmark.JsonValue::String("far")),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite 3GZX alias nodes and anchor override" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nFirst occurrence: &anchor Foo\nSecond occurrence: *anchor\nOverride anchor: &anchor Bar\nReuse anchor: *anchor\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("First occurrence", @moonmark.JsonValue::String("Foo")),
          ("Second occurrence", @moonmark.JsonValue::String("Foo")),
          ("Override anchor", @moonmark.JsonValue::String("Bar")),
          ("Reuse anchor", @moonmark.JsonValue::String("Bar")),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite JS2J node anchors" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nFirst occurrence: &anchor Value\nSecond occurrence: *anchor\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("First occurrence", @moonmark.JsonValue::String("Value")),
          ("Second occurrence", @moonmark.JsonValue::String("Value")),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite 4MUZ flow mapping colon on the next line" {
  assert_eq(
    @moonmark.yaml_parse("---\n{\"foo\"\n: \"bar\"}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
}

///|
test "yaml2: suite 58MP flow mapping edge case" {
  assert_eq(
    @moonmark.yaml_parse("---\n{x: :x}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("x", @moonmark.JsonValue::String(":x"))]),
      ),
    ),
  )
}

///|
test "yaml2: suite C2DT flow mapping adjacent values" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n{\n\"adjacent\":value,\n\"readable\": value,\n\"empty\":\n}\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("adjacent", @moonmark.JsonValue::String("value")),
          ("readable", @moonmark.JsonValue::String("value")),
          ("empty", @moonmark.JsonValue::Null),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite 87E4 single quoted implicit keys" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n'implicit block key' : [\n  'implicit flow key' : value,\n ]\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "implicit block key",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Object(
                Map([
                  ("implicit flow key", @moonmark.JsonValue::String("value")),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite L9U5 plain implicit keys" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nimplicit block key : [\n  implicit flow key : value,\n ]\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "implicit block key",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Object(
                Map([
                  ("implicit flow key", @moonmark.JsonValue::String("value")),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite A6F9 chomping final line break" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nstrip: |-\n  text\nclip: |\n  text\nkeep: |+\n  text\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("strip", @moonmark.JsonValue::String("text")),
          ("clip", @moonmark.JsonValue::String("text\n")),
          ("keep", @moonmark.JsonValue::String("text\n")),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite HMK4 indentation determines scope" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nname: Mark McGwire\naccomplishment: >\n  Mark set a major league home run record in 1998.\nstats: |\n  65 Home Runs\n  0.278 Batting Average\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("name", @moonmark.JsonValue::String("Mark McGwire")),
          (
            "accomplishment",
            @moonmark.JsonValue::String(
              "Mark set a major league home run record in 1998.\n",
            ),
          ),
          (
            "stats",
            @moonmark.JsonValue::String("65 Home Runs\n0.278 Batting Average\n"),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite L24T trailing line of spaces" {
  assert_eq(
    @moonmark.yaml_parse("---\nfoo: |\n  x\n   \n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("x\n \n"))]),
      ),
    ),
  )
}

///|
test "yaml2: suite 652Z question mark at the start of a flow key" {
  assert_eq(
    @moonmark.yaml_parse("---\n{?foo: bar,\nbar: 42\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("?foo", @moonmark.JsonValue::String("bar")),
          ("bar", @moonmark.JsonValue::Int(42L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite ZF4X mapping of mappings" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nMark McGwire: {hr: 65, avg: 0.278}\nSammy Sosa: {\n  hr: 63,\n  avg: 0.288\n}\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "Mark McGwire",
            @moonmark.JsonValue::Object(
              Map([
                ("hr", @moonmark.JsonValue::Int(65L)),
                ("avg", @moonmark.JsonValue::Float(0.278)),
              ]),
            ),
          ),
          (
            "Sammy Sosa",
            @moonmark.JsonValue::Object(
              Map([
                ("hr", @moonmark.JsonValue::Int(63L)),
                ("avg", @moonmark.JsonValue::Float(0.288)),
              ]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml2: suite 4ABK flow mapping separate values" {
  // Input and event tree from the suite matrix; the
  // expected JSON follows the tree (a bare key and an
  // empty value are both null, and the trailing comma is
  // allowed).
  assert_eq(
    @moonmark.yaml_parse(
      "---\n{ unquoted : \"separate\", http://foo.com, omitted value:, }\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("unquoted", @moonmark.JsonValue::String("separate")),
          ("http://foo.com", @moonmark.JsonValue::Null),
          ("omitted value", @moonmark.JsonValue::Null),
        ]),
      ),
    ),
  )
}
