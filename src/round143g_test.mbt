// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 5 (`yaml.mbt`,
/// round 143g): yaml-test-suite full-coverage batch G.
///
/// Batch G covers 39 suite files fetched individually from the
/// yaml-test-suite repository (`src/*.yaml` on main, each file
/// read on its own — no bulk download). 32 files are embedded
/// below (UKK6 counts once: 3 subtests, 1 file). The other 7
/// are recorded in the accounting test instead:
/// - UGM3 (`!<tag:clarkevans.com,2002:invoice>` verbatim
///   non-core tag) is not embedded here; it was embedded
///   verbatim in round 146. ZYU8 (the suite itself marks
///   it `skip: true`) is out of scope.
/// - U3C3 and Z9M4 are not embedded here; both use `%TAG`
///   directives and were embedded verbatim in round 146.
/// - V9D5, X38W and XW4D are ambiguous: the suite gives no
///   JSON and each has a complex key (a mapping or a sequence)
///   that cannot be represented in `JsonValue::Object`
///   (string keys only), so no expectation is guessed.
///
/// In the suite's `src/*.yaml` files the marker `␣` means a
/// trailing space and `∎` means no final newline; both are
/// applied verbatim below. The marker `—»` is a tab and `↵`
/// is an empty line (T5N4, TL85).
///
/// Run `moon test` to execute.
fn sg_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yamlG: suite T26H spec example 8.8 literal content" {
  assert_eq(
    @moonmark.yaml_parse(
      "--- |\n \n  \n  literal\n   \n  \n  text\n\n # Comment\n",
    ),
    Ok(@moonmark.JsonValue::String("\n\nliteral\n \n\ntext\n")),
  )
}

///|
test "yamlG: suite T4YY spec example 7.9 single quoted lines" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n' 1st non-empty\n\n 2nd non-empty \n 3rd non-empty '\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        " 1st non-empty\n2nd non-empty 3rd non-empty ",
      ),
    ),
  )
}

///|
test "yamlG: suite T5N4 spec example 8.7 literal scalar with tab" {
  assert_eq(
    @moonmark.yaml_parse("--- |\n literal\n \ttext\n\n\n"),
    Ok(@moonmark.JsonValue::String("literal\n\ttext\n")),
  )
}

///|
test "yamlG: suite T833 flow mapping missing separating comma is an error" {
  assert_eq(sg_is_err("---\n{\n foo: 1\n bar: 2 }\n"), true)
}

///|
test "yamlG: suite TD5N invalid scalar after sequence is an error" {
  assert_eq(sg_is_err("- item1\n- item2\ninvalid\n"), true)
}

///|
test "yamlG: suite TE2A spec example 8.16 block mappings" {
  assert_eq(
    @moonmark.yaml_parse("block mapping:\n key: value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "block mapping",
            @moonmark.JsonValue::Object(
              Map([("key", @moonmark.JsonValue::String("value"))]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlG: suite TL85 spec example 6.8 flow folding" {
  assert_eq(
    @moonmark.yaml_parse("\"\n  foo \n \n  \t bar\n\n  baz\n\"\n"),
    Ok(@moonmark.JsonValue::String(" foo\nbar\nbaz ")),
  )
}

///|
test "yamlG: suite TS54 folded block scalar" {
  // The suite file has two empty lines between `ef` and
  // `gh` (verified from the file bytes): two empty lines
  // are two line breaks, while the single whitespace-only
  // line between `cd` and `ef` is one.
  assert_eq(
    @moonmark.yaml_parse(">\n ab\n cd\n \n ef\n\n\n gh\n"),
    Ok(@moonmark.JsonValue::String("ab cd\nef\n\ngh\n")),
  )
}

///|
test "yamlG: suite U3XV node and mapping key anchors" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\ntop1: &node1\n  &k1 key1: one\ntop2: &node2 # comment\n  key2: two\ntop3:\n  &k3 key3: three\ntop4:\n  &node4\n  &k4 key4: four\ntop5:\n  &node5\n  key5: five\ntop6: &val6\n  six\ntop7:\n  &val7 seven\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "top1",
            @moonmark.JsonValue::Object(
              Map([("key1", @moonmark.JsonValue::String("one"))]),
            ),
          ),
          (
            "top2",
            @moonmark.JsonValue::Object(
              Map([("key2", @moonmark.JsonValue::String("two"))]),
            ),
          ),
          (
            "top3",
            @moonmark.JsonValue::Object(
              Map([("key3", @moonmark.JsonValue::String("three"))]),
            ),
          ),
          (
            "top4",
            @moonmark.JsonValue::Object(
              Map([("key4", @moonmark.JsonValue::String("four"))]),
            ),
          ),
          (
            "top5",
            @moonmark.JsonValue::Object(
              Map([("key5", @moonmark.JsonValue::String("five"))]),
            ),
          ),
          ("top6", @moonmark.JsonValue::String("six")),
          ("top7", @moonmark.JsonValue::String("seven")),
        ]),
      ),
    ),
  )
}

///|
test "yamlG: suite U44R bad indentation in mapping is an error" {
  assert_eq(
    sg_is_err("map:\n  key1: \"quoted1\"\n   key2: \"bad indentation\"\n"),
    true,
  )
}

///|
test "yamlG: suite U9NS spec example 2.8 play by play feed" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "---\ntime: 20:03:20\nplayer: Sammy Sosa\naction: strike (miss)\n...\n---\ntime: 20:03:47\nplayer: Sammy Sosa\naction: grand slam\n...\n",
    ),
    Ok([
      @moonmark.JsonValue::Object(
        Map([
          ("time", @moonmark.JsonValue::String("20:03:20")),
          ("player", @moonmark.JsonValue::String("Sammy Sosa")),
          ("action", @moonmark.JsonValue::String("strike (miss)")),
        ]),
      ),
      @moonmark.JsonValue::Object(
        Map([
          ("time", @moonmark.JsonValue::String("20:03:47")),
          ("player", @moonmark.JsonValue::String("Sammy Sosa")),
          ("action", @moonmark.JsonValue::String("grand slam")),
        ]),
      ),
    ]),
  )
}

///|
test "yamlG: suite UDM2 plain URL in flow mapping" {
  assert_eq(
    @moonmark.yaml_parse("- { url: http://example.org }\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("url", @moonmark.JsonValue::String("http://example.org"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlG: suite UDR7 spec example 5.4 flow collection indicators" {
  assert_eq(
    @moonmark.yaml_parse(
      "sequence: [ one, two, ]\nmapping: { sky: blue, sea: green }\n",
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
test "yamlG: suite UKK6 syntax character edge cases" {
  // `- :`: an empty key and an empty value. The suite gives
  // no JSON for this subcase; an empty key renders as the
  // string "null" (round 136) and the value is null.
  assert_eq(
    @moonmark.yaml_parse("- :\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)])),
      ]),
    ),
  )
  // `::`: the key is the plain scalar ":" and the value null.
  assert_eq(
    @moonmark.yaml_parse("::\n"),
    Ok(@moonmark.JsonValue::Object(Map([(":", @moonmark.JsonValue::Null)]))),
  )
  // `!` alone is the non-specific tag on an empty node: null.
  assert_eq(@moonmark.yaml_parse("!\n"), Ok(@moonmark.JsonValue::Null))
}

///|
test "yamlG: suite UT92 spec example 9.4 explicit documents" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "---\n{ matches\n% : 20 }\n...\n---\n# Empty\n...\n",
    ),
    Ok([
      @moonmark.JsonValue::Object(
        Map([("matches %", @moonmark.JsonValue::Int(20L))]),
      ),
      @moonmark.JsonValue::Null,
    ]),
  )
}

///|
test "yamlG: suite V55R aliases in block sequence" {
  assert_eq(
    @moonmark.yaml_parse("- &a a\n- &b b\n- *a\n- *b\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::String("b"),
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::String("b"),
      ]),
    ),
  )
}

///|
test "yamlG: suite W42U spec example 8.15 block sequence entry types" {
  assert_eq(
    @moonmark.yaml_parse(
      "- # Empty\n- |\n block node\n- - one # Compact\n  - two # sequence\n- one: two # Compact mapping\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::String("block node\n"),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("one"),
          @moonmark.JsonValue::String("two"),
        ]),
        @moonmark.JsonValue::Object(
          Map([("one", @moonmark.JsonValue::String("two"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlG: suite W4TN spec example 9.5 directives documents" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "%YAML 1.2\n--- |\n%!PS-Adobe-2.0\n...\n%YAML 1.2\n---\n# Empty\n...\n",
    ),
    Ok([
      @moonmark.JsonValue::String("%!PS-Adobe-2.0\n"),
      @moonmark.JsonValue::Null,
    ]),
  )
}

///|
test "yamlG: suite W5VH allowed characters in alias" {
  assert_eq(
    @moonmark.yaml_parse("a: &:@*!$\"<foo>: scalar a\nb: *:@*!$\"<foo>:\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("scalar a")),
          ("b", @moonmark.JsonValue::String("scalar a")),
        ]),
      ),
    ),
  )
}

///|
test "yamlG: suite W9L4 literal block scalar more spaces in first line is an error" {
  assert_eq(
    sg_is_err(
      "---\nblock scalar: |\n     \n  more spaces at the beginning\n  are invalid\n",
    ),
    true,
  )
}

///|
test "yamlG: suite X4QW comment without whitespace after block scalar indicator is an error" {
  assert_eq(sg_is_err("block: ># comment\n  scalar\n"), true)
}

///|
test "yamlG: suite X8DW explicit key and value separated by comment" {
  assert_eq(
    @moonmark.yaml_parse("---\n? key\n# comment\n: value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("key", @moonmark.JsonValue::String("value"))]),
      ),
    ),
  )
}

///|
test "yamlG: suite XLQ9 multiline scalar that looks like a YAML directive" {
  assert_eq(
    @moonmark.yaml_parse("---\nscalar\n%YAML 1.2\n"),
    Ok(@moonmark.JsonValue::String("scalar %YAML 1.2")),
  )
}

///|
test "yamlG: suite Y2GN anchor with colon in the middle" {
  assert_eq(
    @moonmark.yaml_parse("---\nkey: &an:chor value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("key", @moonmark.JsonValue::String("value"))]),
      ),
    ),
  )
}

///|
test "yamlG: suite YD5X spec example 2.5 sequence of sequences" {
  assert_eq(
    @moonmark.yaml_parse(
      "- [name        , hr, avg  ]\n- [Mark McGwire, 65, 0.278]\n- [Sammy Sosa  , 63, 0.288]\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("name"),
          @moonmark.JsonValue::String("hr"),
          @moonmark.JsonValue::String("avg"),
        ]),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("Mark McGwire"),
          @moonmark.JsonValue::Int(65L),
          @moonmark.JsonValue::Float(0.278),
        ]),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("Sammy Sosa"),
          @moonmark.JsonValue::Int(63L),
          @moonmark.JsonValue::Float(0.288),
        ]),
      ]),
    ),
  )
}

///|
test "yamlG: suite ZCZ6 invalid mapping in plain single line value is an error" {
  assert_eq(sg_is_err("a: b: c: d\n"), true)
}

///|
test "yamlG: suite ZH7C anchors in mapping" {
  assert_eq(
    @moonmark.yaml_parse("&a a: b\nc: &d d\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("b")),
          ("c", @moonmark.JsonValue::String("d")),
        ]),
      ),
    ),
  )
}

///|
test "yamlG: suite ZK9H nested top level flow mapping" {
  assert_eq(
    @moonmark.yaml_parse("{ key: [[[\n  value\n ]]]\n}\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "key",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Array([
                @moonmark.JsonValue::Array([
                  @moonmark.JsonValue::String("value"),
                ]),
              ]),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlG: suite ZL4Z invalid nested mapping is an error" {
  assert_eq(sg_is_err("---\na: 'b': c\n"), true)
}

///|
test "yamlG: suite ZVH3 wrong indented sequence item is an error" {
  assert_eq(sg_is_err("- key: value\n - item1\n"), true)
}

///|
test "yamlG: suite ZWK4 key with anchor after missing explicit mapping value" {
  assert_eq(
    @moonmark.yaml_parse("---\na: 1\n? b\n&anchor c: 3\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(1L)),
          ("b", @moonmark.JsonValue::Null),
          ("c", @moonmark.JsonValue::Int(3L)),
        ]),
      ),
    ),
  )
}

///|
test "yamlG: suite ZXT5 implicit key followed by newline and adjacent value is an error" {
  assert_eq(sg_is_err("[ \"key\"\n  :value ]\n"), true)
}

///|
test "yamlG: suite batch G accounting" {
  // Round 142 embedded 64 cases; this round embeds 32 more
  // (UKK6 counts once: 3 subtests, 1 file). Out of scope: 2
  // (UGM3 verbatim non-core tag, ZYU8 suite-skipped).
  // Not embedded: 2 (U3C3, Z9M4 — `%TAG`, supported since round 144).
  // Ambiguous, not embedded: 3 (V9D5, X38W, XW4D — complex
  // keys with no suite JSON, unrepresentable in JsonValue).
  let embedded_before = 64
  let embedded_now = 32
  let out_of_scope = 2
  let needs_central_fix = 2
  let ambiguous = 3
  assert_eq(embedded_before + embedded_now, 96)
  assert_eq(
    embedded_before +
    embedded_now +
    out_of_scope +
    needs_central_fix +
    ambiguous,
    103,
  )
}
