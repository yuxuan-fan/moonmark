// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 5 (`yaml.mbt`,
/// round 143e): yaml-test-suite full-coverage batch 2, slice E.
///
/// Batch 2 slice E covers 40 suite cases fetched individually
/// from the yaml-test-suite repository (`src/*.yaml` on main,
/// each file read on its own — no bulk download). 37 are
/// embedded here as passing tests; 3 are recorded, not
/// embedded here (see the accounting test at the end of
/// this file). The 5 cases once recorded as awaiting
/// parser fixes (JEF9, K858, M7A3, MUS6, NAT4) were
/// embedded with the central fixes and are counted:
///
/// - J7PZ (`!!omap`, Spec Example 2.26) is not embedded
///   here; `!!omap` support landed in round 144 and the
///   case was embedded verbatim in round 146.
/// - JEF9 and K858 once awaited parser fixes: a block scalar whose
///   content is only blank lines returns `""` for every
///   chomping mode, but keep (`|+`) must preserve one `\n`
///   per blank line (JEF9: `"\n\n"` and `"\n"`; K858 keep:
///   `"\n"`). The gap is the `!found_content` early return
///   in `parse_block_scalar` (`src/yaml.mbt`); a correct fix
///   must also tell a trailing spaces-only line with no
///   final newline (JEF9 subtest 3, `""`) from one with a
///   newline (JEF9 subtest 2, `"\n"`), which the parser's
///   line array does not record.
/// - M7A3 once awaited a parser fix: a `...` end marker that ends
///   an empty (comment-only) document after a previous
///   document's `...` is rejected as "unexpected document
///   end marker" by `yaml_parse_all`.
/// - MUS6 is embedded below: `%YAML 1.1` is accepted
///   (subtest 3, `null`) and a `#` glued to the version
///   (`%YAML 1.1#...`, subtest 1) is still an error.
/// - NAT4 once awaited a parser fix: `parse_quoted_block` keeps
///   trailing whitespace before a line break as content and
///   folds a break before the closing quote to `\n` even
///   when the scalar has no non-whitespace content, so
///   cases a-d give `"\n"` / `"  \n"` instead of `" "`.
/// - KK5P and LX3P are ambiguous: the suite gives no JSON
///   and both use complex keys (a sequence key, a flow
///   sequence key) with no canonical JSON form, so no
///   spec-correct expectation can be written down.
///
/// In the suite's `src/*.yaml` files the marker `␣` means a
/// trailing space, `∎` means no final newline, `↵` marks a
/// trailing newline (a line holding only `↵` is an empty
/// line), and `—»` / `——»` / `———»` mean one tab; all are
/// applied verbatim below.
///
/// Verified by running `moon test` when this batch was
/// committed (round 143).
///
/// Run `moon test` to execute.
fn se_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yamlE: suite J5UC multiple pair block mapping" {
  assert_eq(
    @moonmark.yaml_parse("foo: blue\nbar: arrr\nbaz: jazz\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo", @moonmark.JsonValue::String("blue")),
          ("bar", @moonmark.JsonValue::String("arrr")),
          ("baz", @moonmark.JsonValue::String("jazz")),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite J7VC empty lines between mapping elements" {
  assert_eq(
    @moonmark.yaml_parse("one: 2\n\nthree: 4\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("one", @moonmark.JsonValue::Int(2L)),
          ("three", @moonmark.JsonValue::Int(4L)),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite J9HZ spec example 2.9 single document with two comments" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nhr: # 1998 hr ranking\n  - Mark McGwire\n  - Sammy Sosa\nrbi:\n  # 1998 rbi ranking\n  - Sammy Sosa\n  - Ken Griffey\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "hr",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("Mark McGwire"),
              @moonmark.JsonValue::String("Sammy Sosa"),
            ]),
          ),
          (
            "rbi",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("Sammy Sosa"),
              @moonmark.JsonValue::String("Ken Griffey"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite JHB9 spec example 2.7 two documents in a stream" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "# Ranking of 1998 home runs\n---\n- Mark McGwire\n- Sammy Sosa\n- Ken Griffey\n\n# Team ranking\n---\n- Chicago Cubs\n- St Louis Cardinals\n",
    ),
    Ok([
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("Mark McGwire"),
        @moonmark.JsonValue::String("Sammy Sosa"),
        @moonmark.JsonValue::String("Ken Griffey"),
      ]),
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("Chicago Cubs"),
        @moonmark.JsonValue::String("St Louis Cardinals"),
      ]),
    ]),
  )
}

///|
test "yamlE: suite JKF3 multiline unindented double quoted block key is an error" {
  // A multi-line quoted implicit key is an error (the
  // continuation line is not indented past the block).
  assert_eq(se_is_err("- - \"bar\nbar\": x\n"), true)
}

///|
test "yamlE: suite JQ4R spec example 8.14 block sequence" {
  assert_eq(
    @moonmark.yaml_parse("block sequence:\n  - one\n  - two : three\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "block sequence",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("one"),
              @moonmark.JsonValue::Object(
                Map([("two", @moonmark.JsonValue::String("three"))]),
              ),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite JR7V question marks in scalars" {
  assert_eq(
    @moonmark.yaml_parse(
      "- a?string\n- another ? string\n- key: value?\n- [a?string]\n- [another ? string]\n- {key: value? }\n- {key: value?}\n- {key?: value }\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("a?string"),
        @moonmark.JsonValue::String("another ? string"),
        @moonmark.JsonValue::Object(
          Map([("key", @moonmark.JsonValue::String("value?"))]),
        ),
        @moonmark.JsonValue::Array([@moonmark.JsonValue::String("a?string")]),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("another ? string"),
        ]),
        @moonmark.JsonValue::Object(
          Map([("key", @moonmark.JsonValue::String("value?"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("key", @moonmark.JsonValue::String("value?"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("key?", @moonmark.JsonValue::String("value"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlE: suite JY7Z trailing content that looks like a mapping is an error" {
  assert_eq(
    se_is_err(
      "key1: \"quoted1\"\nkey2: \"quoted2\" no key: nor value\nkey3: \"quoted3\"\n",
    ),
    true,
  )
}

///|
test "yamlE: suite K3WX colon and adjacent value after comment on next line" {
  assert_eq(
    @moonmark.yaml_parse("---\n{ \"foo\" # comment\n  :bar }\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
}

///|
test "yamlE: suite K4SU multiple entry block sequence" {
  assert_eq(
    @moonmark.yaml_parse("- foo\n- bar\n- 42\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("foo"),
        @moonmark.JsonValue::String("bar"),
        @moonmark.JsonValue::Int(42L),
      ]),
    ),
  )
}

///|
test "yamlE: suite K527 spec example 6.6 line folding" {
  // `␣␣` / `␣` are spaces-only lines, then one empty line;
  // the folded scalar folds to three line feeds.
  assert_eq(
    @moonmark.yaml_parse(">-\n  trimmed\n  \n \n\n  as\n  space\n"),
    Ok(@moonmark.JsonValue::String("trimmed\n\n\nas space")),
  )
}

///|
test "yamlE: suite K54U tab after document header" {
  // `»` in the suite file is a tab; a tab separates `---`
  // from the scalar.
  assert_eq(
    @moonmark.yaml_parse("---\tscalar\n"),
    Ok(@moonmark.JsonValue::String("scalar")),
  )
}

///|
test "yamlE: suite KH5V inline tabs in double quoted" {
  // Subtest 1: `\t` escape. Subtest 2: a backslash followed
  // by a real tab. Subtest 3: a literal tab in the quotes.
  // All three give a tab in the value.
  assert_eq(
    @moonmark.yaml_parse("\"1 inline\\ttab\""),
    Ok(@moonmark.JsonValue::String("1 inline\ttab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"2 inline\\\ttab\""),
    Ok(@moonmark.JsonValue::String("2 inline\ttab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"3 inline\ttab\""),
    Ok(@moonmark.JsonValue::String("3 inline\ttab")),
  )
}

///|
test "yamlE: suite KMK3 block submapping" {
  assert_eq(
    @moonmark.yaml_parse("foo:\n  bar: 1\nbaz: 2\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "foo",
            @moonmark.JsonValue::Object(
              Map([("bar", @moonmark.JsonValue::Int(1L))]),
            ),
          ),
          ("baz", @moonmark.JsonValue::Int(2L)),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite KS4U invalid item after end of flow sequence is an error" {
  assert_eq(se_is_err("---\n[\nsequence item\n]\ninvalid item\n"), true)
}

///|
test "yamlE: suite KSS4 scalars on --- line" {
  assert_eq(
    @moonmark.yaml_parse_all("--- \"quoted\nstring\"\n--- &node foo\n"),
    Ok([
      @moonmark.JsonValue::String("quoted string"),
      @moonmark.JsonValue::String("foo"),
    ]),
  )
}

///|
test "yamlE: suite L383 two scalar docs with trailing comments" {
  assert_eq(
    @moonmark.yaml_parse_all("--- foo  # comment\n--- foo  # comment\n"),
    Ok([@moonmark.JsonValue::String("foo"), @moonmark.JsonValue::String("foo")]),
  )
}

///|
test "yamlE: suite L94M tags in explicit mapping" {
  assert_eq(
    @moonmark.yaml_parse("? !!str a\n: !!int 47\n? c\n: !!str d\n"),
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
test "yamlE: suite LE5A spec example 7.24 flow nodes" {
  // A bare `!!str` tag with no node is the empty string.
  assert_eq(
    @moonmark.yaml_parse(
      "- !!str \"a\"\n- 'b'\n- &anchor \"c\"\n- *anchor\n- !!str\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::String("b"),
        @moonmark.JsonValue::String("c"),
        @moonmark.JsonValue::String("c"),
        @moonmark.JsonValue::String(""),
      ]),
    ),
  )
}

///|
test "yamlE: suite LHL4 invalid tag is an error" {
  assert_eq(se_is_err("---\n!invalid{}tag scalar\n"), true)
}

///|
test "yamlE: suite LP6E whitespace after scalars in flow" {
  assert_eq(
    @moonmark.yaml_parse(
      "- [a, b , c ]\n- { \"a\"  : b\n   , c : 'd' ,\n   e   : \"f\"\n  }\n- [      ]\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("a"),
          @moonmark.JsonValue::String("b"),
          @moonmark.JsonValue::String("c"),
        ]),
        @moonmark.JsonValue::Object(
          Map([
            ("a", @moonmark.JsonValue::String("b")),
            ("c", @moonmark.JsonValue::String("d")),
            ("e", @moonmark.JsonValue::String("f")),
          ]),
        ),
        @moonmark.JsonValue::Array([]),
      ]),
    ),
  )
}

///|
test "yamlE: suite LQZ7 spec example 7.4 double quoted implicit keys" {
  assert_eq(
    @moonmark.yaml_parse(
      "\"implicit block key\" : [\n  \"implicit flow key\" : value,\n ]\n",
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
test "yamlE: suite M29M literal block scalar" {
  // The `␣` lines are spaces-only lines; the blank line
  // before `...` is a second trailing empty line. Clip
  // chomping keeps exactly one trailing newline.
  assert_eq(
    @moonmark.yaml_parse("a: |\n ab\n \n cd\n ef\n \n\n...\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("ab\n\ncd\nef\n"))]),
      ),
    ),
  )
}

///|
test "yamlE: suite M6YH block sequence indentation" {
  assert_eq(
    @moonmark.yaml_parse("- |\n x\n-\n  foo: bar\n-\n  - 42\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("x\n"),
        @moonmark.JsonValue::Object(
          Map([("foo", @moonmark.JsonValue::String("bar"))]),
        ),
        @moonmark.JsonValue::Array([@moonmark.JsonValue::Int(42L)]),
      ]),
    ),
  )
}

///|
test "yamlE: suite M7NX nested flow collections" {
  assert_eq(
    @moonmark.yaml_parse("---\n{\n a: [\n  b, c, {\n   d: [e, f]\n  }\n ]\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("b"),
              @moonmark.JsonValue::String("c"),
              @moonmark.JsonValue::Object(
                Map([
                  (
                    "d",
                    @moonmark.JsonValue::Array([
                      @moonmark.JsonValue::String("e"),
                      @moonmark.JsonValue::String("f"),
                    ]),
                  ),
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
test "yamlE: suite M9B4 spec example 8.7 literal scalar" {
  // `——»` is one tab; it sits after the content indent, so
  // it is content (`\ttext`), not indentation.
  assert_eq(
    @moonmark.yaml_parse("|\n literal\n \ttext\n\n\n"),
    Ok(@moonmark.JsonValue::String("literal\n\ttext\n")),
  )
}

///|
test "yamlE: suite MJS9 spec example 6.7 block folding" {
  // `␣` lines are spaces-only lines; `—»` is one tab. The
  // folded scalar keeps the trailing space after `foo` and
  // the tab before `bar`.
  assert_eq(
    @moonmark.yaml_parse(">\n  foo \n \n  \t bar\n\n  baz\n"),
    Ok(@moonmark.JsonValue::String("foo \n\n\t bar\n\nbaz\n")),
  )
}

///|
test "yamlE: suite MXS3 flow mapping in block sequence" {
  assert_eq(
    @moonmark.yaml_parse("- {a: b}\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("a", @moonmark.JsonValue::String("b"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlE: suite MYW6 block scalar strip" {
  assert_eq(
    @moonmark.yaml_parse("|-\n ab\n \n \n...\n"),
    Ok(@moonmark.JsonValue::String("ab")),
  )
}

///|
test "yamlE: suite MZX3 non-specific tags on scalars" {
  assert_eq(
    @moonmark.yaml_parse(
      "- plain\n- \"double quoted\"\n- 'single quoted'\n- >\n  block\n- plain again\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("plain"),
        @moonmark.JsonValue::String("double quoted"),
        @moonmark.JsonValue::String("single quoted"),
        @moonmark.JsonValue::String("block\n"),
        @moonmark.JsonValue::String("plain again"),
      ]),
    ),
  )
}

///|
test "yamlE: suite N4JP bad indentation in mapping is an error" {
  assert_eq(
    se_is_err("map:\n  key1: \"quoted1\"\n key2: \"bad indentation\"\n"),
    true,
  )
}

///|
test "yamlE: suite N782 invalid document markers in flow style is an error" {
  assert_eq(se_is_err("[\n--- ,\n...\n]\n"), true)
}

///|
test "yamlE: suite M7A3 spec example 9.3 bare documents" {
  // Two bare documents separated by `...` markers; the
  // second `...` ends an empty comment-only document, and
  // the second document is a literal block scalar.
  assert_eq(
    @moonmark.yaml_parse_all(
      "Bare\ndocument\n...\n# No document\n...\n|\n%!PS-Adobe-2.0 # Not the first line\n",
    ),
    Ok([
      @moonmark.JsonValue::String("Bare document"),
      @moonmark.JsonValue::String("%!PS-Adobe-2.0 # Not the first line\n"),
    ]),
  )
}

///|
test "yamlE: suite NAT4 various empty or newline only quoted strings" {
  // Quoted scalars holding only whitespace fold to a
  // single space; blank lines inside them fold to one
  // `\n` each.
  assert_eq(
    @moonmark.yaml_parse(
      "---\na: '\n      '\nb: '  \n      '\nc: \"\n      \"\nd: \"  \n      \"\ne: '\n\n      '\nf: \"\n\n      \"\ng: '\n\n\n      '\nh: \"\n\n\n      \"\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String(" ")),
          ("b", @moonmark.JsonValue::String(" ")),
          ("c", @moonmark.JsonValue::String(" ")),
          ("d", @moonmark.JsonValue::String(" ")),
          ("e", @moonmark.JsonValue::String("\n")),
          ("f", @moonmark.JsonValue::String("\n")),
          ("g", @moonmark.JsonValue::String("\n\n")),
          ("h", @moonmark.JsonValue::String("\n\n")),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite MUS6 directive variants" {
  // `%YAML 1.1#...` is an error: a comment glued to the
  // version is not separated by whitespace.
  assert_eq(se_is_err("%YAML 1.1#...\n---\n"), true)
  // A `%YAML` directive after a document without a `...`
  // end marker is an error.
  assert_eq(se_is_err("%YAML 1.2\n---\n%YAML 1.2\n---\n"), true)
  // `%YAML 1.1` (extra spaces, tab separation, trailing
  // comment) is accepted and gives an empty document.
  assert_eq(
    @moonmark.yaml_parse("%YAML  1.1\n---\n"),
    Ok(@moonmark.JsonValue::Null),
  )
  assert_eq(
    @moonmark.yaml_parse("%YAML   \t 1.1\n---\n"),
    Ok(@moonmark.JsonValue::Null),
  )
  assert_eq(
    @moonmark.yaml_parse("%YAML 1.1  # comment\n---\n"),
    Ok(@moonmark.JsonValue::Null),
  )
  // Reserved directives are ignored.
  assert_eq(
    @moonmark.yaml_parse("%YAM 1.1\n---\n"),
    Ok(@moonmark.JsonValue::Null),
  )
  assert_eq(
    @moonmark.yaml_parse("%YAMLL 1.1\n---\n"),
    Ok(@moonmark.JsonValue::Null),
  )
}

///|
test "yamlE: suite JEF9 trailing whitespace in streams" {
  // A block scalar whose content is only blank lines:
  // keep (`|+`) preserves one `\n` per blank line.
  assert_eq(
    @moonmark.yaml_parse("- |+\n\n\n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("\n\n")])),
  )
  // A spaces-only line terminated by a newline counts.
  assert_eq(
    @moonmark.yaml_parse("- |+\n   \n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("\n")])),
  )
  // The same line with no final newline is not a complete
  // line and contributes nothing.
  assert_eq(
    @moonmark.yaml_parse("- |+\n   "),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("")])),
  )
}

///|
test "yamlE: suite K858 spec example 8.6 empty scalar chomping" {
  assert_eq(
    @moonmark.yaml_parse("strip: >-\n\nclip: >\n\nkeep: |+\n\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("strip", @moonmark.JsonValue::String("")),
          ("clip", @moonmark.JsonValue::String("")),
          ("keep", @moonmark.JsonValue::String("\n")),
        ]),
      ),
    ),
  )
}

///|
test "yamlE: suite batch 2 slice E accounting" {
  // Round 142 ended with 64 embedded cases and 1
  // out-of-scope case (2XXW, `!!set`), 65 cases accounted.
  // This slice covers 40 more files: 37 embedded here
  // (including JEF9, K858, M7A3, MUS6 and NAT4, embedded
  // with the central parser fixes), 1 not embedded here
  // (J7PZ, `!!omap`, embedded in round 146), and 2
  // ambiguous (KK5P, LX3P: complex keys, no JSON).
  let embedded_before = 64
  let embedded_now = 37
  let out_of_scope_before = 1
  let out_of_scope_now = 1
  let needs_central_fix = 0
  let ambiguous = 2
  assert_eq(embedded_before + embedded_now, 101)
  assert_eq(out_of_scope_before + out_of_scope_now, 2)
  assert_eq(
    embedded_before +
    embedded_now +
    out_of_scope_before +
    out_of_scope_now +
    needs_central_fix +
    ambiguous,
    105,
  )
}
