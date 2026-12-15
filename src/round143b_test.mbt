// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 5 (`yaml.mbt`,
/// round 143, worker B slice): yaml-test-suite full-coverage
/// batch 2.
///
/// Batch 2 (worker B slice) covers 40 suite cases fetched
/// individually from the yaml-test-suite repository
/// (`src/*.yaml` on main, each file read on its own — no bulk
/// download): 6JQW, 6JTT, 6JWB, 6KGN, 6LVF, 6M2F, 6PBE, 6S55,
/// 6SLA, 6VJK, 6WLZ, 6WPF, 6XDY, 6ZKB, 735Y, 74H7, 753E, 7A4E,
/// 7BMT, 7BUB, 7FWL, 7MNF, 7T8X, 7TMG, 7Z25, 7ZZ5, 82AN, 8CWC,
/// 8G76, 8KB6, 8MK2, 8QBE, 8UDB, 8XDJ, 8XYN, 93JH, 93WF, 96L6,
/// 96NN, 98YD.
///
/// 6WLZ (local tag `!foo` + `%TAG` directive) and 7FWL
/// (verbatim local tag `!<!bar>`) are NOT embedded verbatim
/// (local tags and `%TAG` directives are supported since
/// round 144, but these cases were not fetched verbatim).
/// 6PBE (sequence as a mapping key) is NOT embedded: the suite
/// gives no JSON for it and the string-keyed
/// `JsonValue::Object` cannot express a sequence key, so the
/// expectation is ambiguous.
/// 7Z25 (bare document after a `...` end marker) is NOT
/// embedded: the suite expects two documents, but the parser
/// rejects a bare document after `...` — and that rejection
/// is pinned by the existing round 132 test
/// (`"a: 1\n...\nb: 2\n"` errors), while libyaml/PyYAML
/// agree with the rejection. Whether moonmark follows the
/// suite/spec or libyaml here is a central decision; see the
/// round 143 report. It is counted as "needs central fix"
/// in the accounting test below.
/// 6M2F gives no JSON either; its expectation below is "my
/// expectation", taken from the suite's event tree (empty key
/// renders as the string "null", as in round 142's 2JQS).
///
/// In the suite's `src/*.yaml` files the marker `␣` means a
/// trailing space and `∎` means no final newline; both are
/// applied verbatim below (6WPF, 753E).
///
/// Run `moon test` to execute.
fn sb_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yamlB: suite 6JQW spec example 2.13 literal newlines preserved" {
  assert_eq(
    @moonmark.yaml_parse("# ASCII Art\n\n--- |\n  \\//||\\/||\n  // ||  ||__\n"),
    Ok(@moonmark.JsonValue::String("\\//||\\/||\n// ||  ||__\n")),
  )
}

///|
test "yamlB: suite 6JTT flow sequence without closing bracket is an error" {
  assert_eq(sb_is_err("---\n[ [ a, b, c ]\n"), true)
}

///|
test "yamlB: suite 6JWB tags for block objects" {
  assert_eq(
    @moonmark.yaml_parse(
      "foo: !!seq\n  - !!str a\n  - !!map\n    key: !!str value\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "foo",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("a"),
              @moonmark.JsonValue::Object(
                Map([("key", @moonmark.JsonValue::String("value"))]),
              ),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlB: suite 6KGN anchor for empty node" {
  assert_eq(
    @moonmark.yaml_parse("---\na: &anchor\nb: *anchor\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::Null), ("b", @moonmark.JsonValue::Null)]),
      ),
    ),
  )
}

///|
test "yamlB: suite 6LVF spec example 6.13 reserved directives" {
  assert_eq(
    @moonmark.yaml_parse(
      "%FOO  bar baz # Should be ignored\n  # with a warning.\n--- \"foo\"\n",
    ),
    Ok(@moonmark.JsonValue::String("foo")),
  )
}

///|
test "yamlB: suite 6M2F aliases in explicit block mapping" {
  // No JSON in the suite; expectation from the event tree:
  // key `a` (anchored) maps to `b` (anchored), and the empty
  // key (renders as the string "null", as in 2JQS) maps to the
  // alias of `a`, i.e. "a".
  assert_eq(
    @moonmark.yaml_parse("? &a a\n: &b b\n: *a\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("b")),
          ("null", @moonmark.JsonValue::String("a")),
        ]),
      ),
    ),
  )
}

///|
test "yamlB: suite 6S55 invalid scalar at end of sequence is an error" {
  assert_eq(sb_is_err("key:\n - bar\n - baz\n invalid\n"), true)
}

///|
test "yamlB: suite 6SLA allowed characters in quoted mapping key" {
  assert_eq(
    @moonmark.yaml_parse(
      "\"foo\\nbar:baz\\tx \\\\$%^&*()x\": 23\n'x\\ny:z\\tx $%^&*()x': 24\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo\nbar:baz\tx \\$%^&*()x", @moonmark.JsonValue::Int(23L)),
          ("x\\ny:z\\tx $%^&*()x", @moonmark.JsonValue::Int(24L)),
        ]),
      ),
    ),
  )
}

///|
test "yamlB: suite 6VJK spec example 2.15 folded newlines preserved" {
  assert_eq(
    @moonmark.yaml_parse(
      ">\n Sammy Sosa completed another\n fine season with great stats.\n\n   63 Home Runs\n   0.288 Batting Average\n\n What a year!\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        "Sammy Sosa completed another fine season with great stats.\n\n  63 Home Runs\n  0.288 Batting Average\n\nWhat a year!\n",
      ),
    ),
  )
}

///|
test "yamlB: suite 6WPF spec example 6.8 flow folding" {
  // `␣` markers are trailing / lone spaces, applied verbatim.
  // (The suite file has no blank line between `baz` and the
  // closing quote; the closing quote follows `baz` directly.)
  assert_eq(
    @moonmark.yaml_parse("---\n\"\n  foo \n \n    bar\n\n  baz\n\"\n"),
    Ok(@moonmark.JsonValue::String(" foo\nbar\nbaz ")),
  )
}

///|
test "yamlB: suite 6XDY two document start markers" {
  assert_eq(
    @moonmark.yaml_parse_all("---\n---\n"),
    Ok([@moonmark.JsonValue::Null, @moonmark.JsonValue::Null]),
  )
}

///|
test "yamlB: suite 6ZKB spec example 9.6 stream" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "Document\n---\n# Empty\n...\n%YAML 1.2\n---\nmatches %: 20\n",
    ),
    Ok([
      @moonmark.JsonValue::String("Document"),
      @moonmark.JsonValue::Null,
      @moonmark.JsonValue::Object(
        Map([("matches %", @moonmark.JsonValue::Int(20L))]),
      ),
    ]),
  )
}

///|
test "yamlB: suite 735Y spec example 8.20 block node types" {
  assert_eq(
    @moonmark.yaml_parse(
      "-\n  \"flow in block\"\n- >\n  Block scalar\n- !!map # Block collection\n  foo : bar\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("flow in block"),
        @moonmark.JsonValue::String("Block scalar\n"),
        @moonmark.JsonValue::Object(
          Map([("foo", @moonmark.JsonValue::String("bar"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlB: suite 74H7 tags in implicit mapping" {
  assert_eq(
    @moonmark.yaml_parse(
      "!!str a: b\nc: !!int 42\ne: !!str f\ng: h\n!!str 23: !!bool false\n",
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
test "yamlB: suite 753E block scalar strip" {
  // `␣` markers are lone-space lines, applied verbatim; the
  // strip chomping drops them, leaving just "ab".
  assert_eq(
    @moonmark.yaml_parse("--- |-\n ab\n \n \n...\n"),
    Ok(@moonmark.JsonValue::String("ab")),
  )
}

///|
test "yamlB: suite 7A4E spec example 7.6 double quoted lines" {
  // The `———»` marker in the suite file is a hard tab (see the
  // yaml-test-suite ReadMe: hard tabs are written as `———»` /
  // `——»` / `—»` / `»`, expanding to 4 spaces); the line is
  // one space plus the tab, i.e. 5 spaces of indentation here.
  assert_eq(
    @moonmark.yaml_parse(
      "\" 1st non-empty\n\n 2nd non-empty \n     3rd non-empty \"\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        " 1st non-empty\n2nd non-empty 3rd non-empty ",
      ),
    ),
  )
}

///|
test "yamlB: suite 7BMT node and mapping key anchors" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\ntop1: &node1\n  &k1 key1: one\ntop2: &node2 # comment\n  key2: two\ntop3:\n  &k3 key3: three\ntop4: &node4\n  &k4 key4: four\ntop5: &node5\n  key5: five\ntop6: &val6\n  six\ntop7:\n  &val7 seven\n",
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
test "yamlB: suite 7BUB spec example 2.10 node appears twice" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nhr:\n  - Mark McGwire\n  # Following node labeled SS\n  - &SS Sammy Sosa\nrbi:\n  - *SS # Subsequent occurrence\n  - Ken Griffey\n",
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
test "yamlB: suite 7MNF missing colon is an error" {
  assert_eq(sb_is_err("top1:\n  key1: val1\ntop2\n"), true)
}

///|
test "yamlB: suite 7T8X spec example 8.10 folded lines" {
  assert_eq(
    @moonmark.yaml_parse(
      ">\n\n folded\n line\n\n next\n line\n   * bullet\n\n   * list\n   * lines\n\n last\n line\n\n# Comment\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        "\nfolded line\nnext line\n  * bullet\n\n  * list\n  * lines\n\nlast line\n",
      ),
    ),
  )
}

///|
test "yamlB: suite 7TMG comment in flow sequence before comma" {
  assert_eq(
    @moonmark.yaml_parse("---\n[ word1\n\n# comment\n\n, word2]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("word1"),
        @moonmark.JsonValue::String("word2"),
      ]),
    ),
  )
}

///|
test "yamlB: suite 7ZZ5 empty flow collections" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\nnested sequences:\n- - - []\n- - - {}\nkey1: []\nkey2: {}\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "nested sequences",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Array([
                @moonmark.JsonValue::Array([@moonmark.JsonValue::Array([])]),
              ]),
              @moonmark.JsonValue::Array([
                @moonmark.JsonValue::Array([
                  @moonmark.JsonValue::Object(Map([])),
                ]),
              ]),
            ]),
          ),
          ("key1", @moonmark.JsonValue::Array([])),
          ("key2", @moonmark.JsonValue::Object(Map([]))),
        ]),
      ),
    ),
  )
}

///|
test "yamlB: suite 82AN three dashes and content without space" {
  assert_eq(
    @moonmark.yaml_parse("---word1\nword2\n"),
    Ok(@moonmark.JsonValue::String("---word1 word2")),
  )
}

///|
test "yamlB: suite 8CWC plain mapping key ending with colon" {
  assert_eq(
    @moonmark.yaml_parse("---\nkey ends with two colons::: value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("key ends with two colons::", @moonmark.JsonValue::String("value")),
        ]),
      ),
    ),
  )
}

///|
test "yamlB: suite 8G76 spec example 6.10 comment lines" {
  // A comment, a whitespace-only line and blank lines: the
  // stream has no documents at all (the suite's tree is an
  // empty `+STR` and its JSON is empty). The suite file uses
  // `|2`, so the content indent is 4: the comment line keeps
  // two leading spaces and the whitespace-only line three.
  assert_eq(@moonmark.yaml_parse_all("  # Comment\n   \n\n\n"), Ok([]))
}

///|
test "yamlB: suite 8KB6 multiline plain flow mapping key without value" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n- { single line, a: b}\n- { multi\n  line, a: b}\n",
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
test "yamlB: suite 8MK2 explicit non-specific tag" {
  assert_eq(@moonmark.yaml_parse("! a\n"), Ok(@moonmark.JsonValue::String("a")))
}

///|
test "yamlB: suite 8QBE block sequence in block mapping" {
  assert_eq(
    @moonmark.yaml_parse("key:\n - item1\n - item2\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "key",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("item1"),
              @moonmark.JsonValue::String("item2"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlB: suite 8UDB spec example 7.14 flow sequence entries" {
  assert_eq(
    @moonmark.yaml_parse(
      "[\n\"double\n quoted\", 'single\n           quoted',\nplain\n text, [ nested ],\nsingle: pair,\n]\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("double quoted"),
        @moonmark.JsonValue::String("single quoted"),
        @moonmark.JsonValue::String("plain text"),
        @moonmark.JsonValue::Array([@moonmark.JsonValue::String("nested")]),
        @moonmark.JsonValue::Object(
          Map([("single", @moonmark.JsonValue::String("pair"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlB: suite 8XDJ comment in plain multiline value is an error" {
  assert_eq(sb_is_err("key: word1\n#  xxx\n  word2\n"), true)
}

///|
test "yamlB: suite 8XYN anchor with unicode character" {
  assert_eq(
    @moonmark.yaml_parse("---\n- &😁 unicode anchor\n"),
    Ok(
      @moonmark.JsonValue::Array([@moonmark.JsonValue::String("unicode anchor")]),
    ),
  )
}

///|
test "yamlB: suite 93JH block mappings in block sequence" {
  // The suite file uses `|2`, so the content indent is 4:
  // the sequence starts one space in, the mapping keys
  // three spaces in.
  assert_eq(
    @moonmark.yaml_parse(
      " - key: value\n   key2: value2\n -\n   key3: value3\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("key", @moonmark.JsonValue::String("value")),
            ("key2", @moonmark.JsonValue::String("value2")),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([("key3", @moonmark.JsonValue::String("value3"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlB: suite 93WF spec example 6.6 line folding" {
  // `␣` markers are whitespace-only lines, applied verbatim.
  assert_eq(
    @moonmark.yaml_parse("--- >-\n  trimmed\n  \n \n\n  as\n  space\n"),
    Ok(@moonmark.JsonValue::String("trimmed\n\n\nas space")),
  )
}

///|
test "yamlB: suite 96L6 spec example 2.14 folded newlines become spaces" {
  assert_eq(
    @moonmark.yaml_parse(
      "--- >\n  Mark McGwire's\n  year was crippled\n  by a knee injury.\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        "Mark McGwire's year was crippled by a knee injury.\n",
      ),
    ),
  )
}

///|
test "yamlB: suite 96NN leading tab content in literals" {
  // The suite file has two sub-documents: with and without a
  // final newline (its `∎` marker). The `——»` marker in the
  // file is a hard tab (see the yaml-test-suite ReadMe); the
  // content line is one space plus a tab, and the block
  // scalar's auto-detected indent strips the space, leaving
  // the tab as content.
  assert_eq(
    @moonmark.yaml_parse("foo: |-\n \tbar\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("\tbar"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("foo: |-\n \tbar"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("\tbar"))]),
      ),
    ),
  )
}

///|
test "yamlB: suite 98YD spec example 5.5 comment indicator" {
  // A comment-only stream has no documents at all.
  assert_eq(@moonmark.yaml_parse_all("# Comment only.\n"), Ok([]))
}

///|
test "yamlB: suite batch 2 accounting" {
  // Round 142 embedded 64 cases in total (14 + 38 + 12).
  // This round embeds 36 more (6JQW, 6JTT, 6JWB, 6KGN, 6LVF,
  // 6M2F, 6S55, 6SLA, 6VJK, 6WPF, 6XDY, 6ZKB, 735Y, 74H7,
  // 753E, 7A4E, 7BMT, 7BUB, 7MNF, 7T8X, 7TMG, 7ZZ5, 82AN,
  // 8CWC, 8G76, 8KB6, 8MK2, 8QBE, 8UDB, 8XDJ, 8XYN, 93JH,
  // 93WF, 96L6, 96NN, 98YD; 96NN counts once: 2 subtests,
  // 1 file).
  // Not embedded verbatim (supported since round 144):
  // 6WLZ (local tag `!foo` + `%TAG` directive) and 7FWL
  // (verbatim local tag `!<!bar>`).
  // Ambiguous (no JSON, unrepresentable expectation): 6PBE
  // (sequence as a mapping key).
  // Needs central fix: 7Z25 (bare document after `...`).
  let embedded_before = 64
  let embedded_now = 36
  let out_of_scope = 2
  let ambiguous = 1
  let needs_central_fix = 1
  assert_eq(embedded_before + embedded_now, 100)
  assert_eq(
    embedded_before +
    embedded_now +
    out_of_scope +
    ambiguous +
    needs_central_fix,
    104,
  )
}
