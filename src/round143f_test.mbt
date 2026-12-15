// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 5 (`yaml.mbt`,
/// round 143F): yaml-test-suite full-coverage batch, slice F.
///
/// Slice F covers 40 suite cases fetched individually from the
/// yaml-test-suite repository (`src/*.yaml` on main, each file
/// read on its own — no bulk download). In the suite's `src/*.yaml`
/// files the markers `␣` (trailing space), `∎` (no final newline),
/// `↵` (empty line) and `»` (tab) are applied verbatim below;
/// `—` is the suite's visible-space marker (one `—` = one space,
/// e.g. Q5MG, PRH3, R4YG).
///
/// Not embedded verbatim (recorded in the accounting test):
/// P76L (`%TAG` directive — supported since round 144, but
/// not fetched verbatim), Q9WF (complex key is a mapping)
/// and RZP5 (complex key is a sequence); `JsonValue` object keys
/// are strings, so a mapping or sequence key cannot be
/// represented.
///
/// Fixes landed in this round (see `yaml.mbt`): trailing
/// whitespace is stripped before a quoted-scalar line break
/// (NP9H, Q8AD, PRH3); a lone document-end marker is an empty
/// stream (QT73); blank lines in folded block scalars keep
/// their whitespace beyond the content indent (R4YG); a tab
/// in the leading separation before a flow collection at the
/// document root is allowed (Q5MG); quoted-scalar continuation
/// content must be more indented than the enclosing block,
/// and a document marker inside a quoted scalar is an error
/// (QB6E, RXY3); an anchor/tag alone on a sequence-item line
/// does not swallow the following sibling sequence (PW8X); a
/// duplicate `%YAML` directive is an error (SF5V).
///
/// Run `moon test` to execute.
fn sf_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yamlF: suite NHX8 empty lines at end of document" {
  // The suite gives no JSON for this case; the tree is a map
  // with an empty key and an empty value. Per the round 136
  // convention an empty key renders as the string "null" and
  // an empty value is Null.
  assert_eq(
    @moonmark.yaml_parse(":\n\n\n"),
    Ok(@moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)]))),
  )
}

///|
test "yamlF: suite NJ66 multiline plain flow mapping key" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n- { single line: value}\n- { multi\n  line: value}\n",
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
test "yamlF: suite NKF9 empty keys in block and flow mapping" {
  // The suite gives no JSON for this case; the tree has empty
  // keys and empty values in four documents. Per the round 136
  // convention an empty key renders as the string "null" and
  // an empty value is Null.
  assert_eq(
    @moonmark.yaml_parse_all(
      "---\nkey: value\n: empty key\n---\n{\n key: value, : empty key\n}\n---\n# empty key and value\n:\n---\n# empty key and value\n{ : }\n",
    ),
    Ok([
      @moonmark.JsonValue::Object(
        Map([
          ("key", @moonmark.JsonValue::String("value")),
          ("null", @moonmark.JsonValue::String("empty key")),
        ]),
      ),
      @moonmark.JsonValue::Object(
        Map([
          ("key", @moonmark.JsonValue::String("value")),
          ("null", @moonmark.JsonValue::String("empty key")),
        ]),
      ),
      @moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)])),
      @moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)])),
    ]),
  )
}

///|
test "yamlF: suite NP9H spec example 7.5 double quoted line breaks" {
  assert_eq(
    @moonmark.yaml_parse(
      "\"folded \nto a space,\t\n \nto a line feed, or \t\\\n \\ \tnon-content\"",
    ),
    Ok(
      @moonmark.JsonValue::String(
        "folded to a space,\nto a line feed, or \t \tnon-content",
      ),
    ),
  )
}

///|
test "yamlF: suite P2AD spec example 8.1 block scalar header" {
  assert_eq(
    @moonmark.yaml_parse(
      "- | # Empty header\n literal\n- >1 # Indentation indicator\n  folded\n- |+ # Chomping indicator\n keep\n\n- >1- # Both indicators\n  strip\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("literal\n"),
        @moonmark.JsonValue::String(" folded\n"),
        @moonmark.JsonValue::String("keep\n\n"),
        @moonmark.JsonValue::String(" strip"),
      ]),
    ),
  )
}

///|
test "yamlF: suite P2EQ invalid sequence item on same line is an error" {
  assert_eq(sf_is_err("---\n- { y: z }- invalid\n"), true)
}

///|
test "yamlF: suite P94K spec example 6.11 multi-line comments" {
  assert_eq(
    @moonmark.yaml_parse("key:    # Comment\n        # lines\n  value\n\n\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("key", @moonmark.JsonValue::String("value"))]),
      ),
    ),
  )
}

///|
test "yamlF: suite PBJ2 spec example 2.3 mapping scalars to sequences" {
  assert_eq(
    @moonmark.yaml_parse(
      "american:\n  - Boston Red Sox\n  - Detroit Tigers\n  - New York Yankees\nnational:\n  - New York Mets\n  - Chicago Cubs\n  - Atlanta Braves\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "american",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("Boston Red Sox"),
              @moonmark.JsonValue::String("Detroit Tigers"),
              @moonmark.JsonValue::String("New York Yankees"),
            ]),
          ),
          (
            "national",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("New York Mets"),
              @moonmark.JsonValue::String("Chicago Cubs"),
              @moonmark.JsonValue::String("Atlanta Braves"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yamlF: suite PRH3 spec example 7.9 single quoted lines" {
  assert_eq(
    @moonmark.yaml_parse(
      "' 1st non-empty\n\n 2nd non-empty \n   \t3rd non-empty '\n",
    ),
    Ok(
      @moonmark.JsonValue::String(
        " 1st non-empty\n2nd non-empty 3rd non-empty ",
      ),
    ),
  )
}

///|
test "yamlF: suite PUW8 document start on last line" {
  assert_eq(
    @moonmark.yaml_parse_all("---\na: b\n---\n"),
    Ok([
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("b"))]),
      ),
      @moonmark.JsonValue::Null,
    ]),
  )
}

///|
test "yamlF: suite PW8X anchors on empty scalars" {
  // The suite gives no JSON for this case; the tree anchors
  // empty scalars and aliases them. Per the round 136
  // convention an empty key renders as the string "null", an
  // empty value (and an alias of an anchored empty scalar) is
  // Null.
  assert_eq(
    @moonmark.yaml_parse(
      "- &a\n- a\n-\n  &a : a\n  b: &b\n-\n  &c : &a\n-\n  ? &d\n-\n  ? &e\n  : &a\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::Object(
          Map([
            ("null", @moonmark.JsonValue::String("a")),
            ("b", @moonmark.JsonValue::Null),
          ]),
        ),
        @moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)])),
        @moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)])),
        @moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)])),
      ]),
    ),
  )
}

///|
test "yamlF: suite Q4CL trailing content after quoted value is an error" {
  assert_eq(
    sf_is_err(
      "key1: \"quoted1\"\nkey2: \"quoted2\" trailing content\nkey3: \"quoted3\"\n",
    ),
    true,
  )
}

///|
test "yamlF: suite Q5MG tab at beginning of line before flow mapping" {
  assert_eq(
    @moonmark.yaml_parse("   \t{}\n"),
    Ok(@moonmark.JsonValue::Object(Map([]))),
  )
}

///|
test "yamlF: suite Q88A spec example 7.23 flow content" {
  assert_eq(
    @moonmark.yaml_parse("- [ a, b ]\n- { a: b }\n- \"a\"\n- 'b'\n- c\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("a"),
          @moonmark.JsonValue::String("b"),
        ]),
        @moonmark.JsonValue::Object(
          Map([("a", @moonmark.JsonValue::String("b"))]),
        ),
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::String("b"),
        @moonmark.JsonValue::String("c"),
      ]),
    ),
  )
}

///|
test "yamlF: suite Q8AD spec example 7.5 double quoted line breaks 1.3" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n\"folded \nto a space,\n \nto a line feed, or \t\\\n \\ \tnon-content\"",
    ),
    Ok(
      @moonmark.JsonValue::String(
        "folded to a space,\nto a line feed, or \t \tnon-content",
      ),
    ),
  )
}

///|
test "yamlF: suite QB6E wrong indented multiline quoted scalar is an error" {
  assert_eq(sf_is_err("---\nquoted: \"a\nb\nc\"\n"), true)
}

///|
test "yamlF: suite QF4Y spec example 7.19 single pair flow mappings" {
  assert_eq(
    @moonmark.yaml_parse("[\nfoo: bar\n]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("foo", @moonmark.JsonValue::String("bar"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlF: suite QLJ7 tag shorthand only defined in first doc is an error" {
  assert_eq(
    sf_is_err(
      "%TAG !prefix! tag:example.com,2011:\n--- !prefix!A\na: b\n--- !prefix!B\nc: d\n--- !prefix!C\ne: f\n",
    ),
    true,
  )
}

///|
test "yamlF: suite QT73 comment and document-end marker" {
  // The suite's tree is an empty stream (no documents) for a
  // lone `...` end marker after a comment.
  assert_eq(@moonmark.yaml_parse_all("# comment\n...\n"), Ok([]))
}

///|
test "yamlF: suite R4YG spec example 8.2 block indentation indicator" {
  assert_eq(
    @moonmark.yaml_parse(
      "- |\n detected\n- >\n \n  \n  # detected\n- |1\n  explicit\n- >\n \t\n detected\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("detected\n"),
        @moonmark.JsonValue::String("\n\n# detected\n"),
        @moonmark.JsonValue::String(" explicit\n"),
        @moonmark.JsonValue::String("\t\ndetected\n"),
      ]),
    ),
  )
}

///|
test "yamlF: suite R52L nested flow mapping sequence and mappings" {
  assert_eq(
    @moonmark.yaml_parse(
      "---\n{ top1: [item1, {key2: value2}, item3], top2: value2 }\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "top1",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("item1"),
              @moonmark.JsonValue::Object(
                Map([("key2", @moonmark.JsonValue::String("value2"))]),
              ),
              @moonmark.JsonValue::String("item3"),
            ]),
          ),
          ("top2", @moonmark.JsonValue::String("value2")),
        ]),
      ),
    ),
  )
}

///|
test "yamlF: suite RHX7 YAML directive without document end is an error" {
  assert_eq(sf_is_err("---\nkey: value\n%YAML 1.2\n---\n"), true)
}

///|
test "yamlF: suite RLU9 sequence indent" {
  assert_eq(
    @moonmark.yaml_parse("foo:\n- 42\nbar:\n  - 44\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("foo", @moonmark.JsonValue::Array([@moonmark.JsonValue::Int(42L)])),
          ("bar", @moonmark.JsonValue::Array([@moonmark.JsonValue::Int(44L)])),
        ]),
      ),
    ),
  )
}

///|
test "yamlF: suite RTP8 spec example 9.2 document markers" {
  assert_eq(
    @moonmark.yaml_parse("%YAML 1.2\n---\nDocument\n... # Suffix\n"),
    Ok(@moonmark.JsonValue::String("Document")),
  )
}

///|
test "yamlF: suite RXY3 document-end marker in quoted string is an error" {
  assert_eq(sf_is_err("---\n'\n...\n'\n"), true)
}

///|
test "yamlF: suite RZT7 spec example 2.28 log file" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "---\nTime: 2001-11-23 15:01:42 -5\nUser: ed\nWarning:\n  This is an error message\n  for the log file\n---\nTime: 2001-11-23 15:02:31 -5\nUser: ed\nWarning:\n  A slightly different error\n  message.\n---\nDate: 2001-11-23 15:03:17 -5\nUser: ed\nFatal:\n  Unknown variable \"bar\"\nStack:\n  - file: TopClass.py\n    line: 23\n    code: |\n      x = MoreObject(\"345\\n\")\n  - file: MoreClass.py\n    line: 58\n    code: |-\n      foo = bar\n",
    ),
    Ok([
      @moonmark.JsonValue::Object(
        Map([
          ("Time", @moonmark.JsonValue::String("2001-11-23 15:01:42 -5")),
          ("User", @moonmark.JsonValue::String("ed")),
          (
            "Warning",
            @moonmark.JsonValue::String(
              "This is an error message for the log file",
            ),
          ),
        ]),
      ),
      @moonmark.JsonValue::Object(
        Map([
          ("Time", @moonmark.JsonValue::String("2001-11-23 15:02:31 -5")),
          ("User", @moonmark.JsonValue::String("ed")),
          (
            "Warning",
            @moonmark.JsonValue::String("A slightly different error message."),
          ),
        ]),
      ),
      @moonmark.JsonValue::Object(
        Map([
          ("Date", @moonmark.JsonValue::String("2001-11-23 15:03:17 -5")),
          ("User", @moonmark.JsonValue::String("ed")),
          ("Fatal", @moonmark.JsonValue::String("Unknown variable \"bar\"")),
          (
            "Stack",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Object(
                Map([
                  ("file", @moonmark.JsonValue::String("TopClass.py")),
                  ("line", @moonmark.JsonValue::Int(23L)),
                  (
                    "code",
                    @moonmark.JsonValue::String("x = MoreObject(\"345\\n\")\n"),
                  ),
                ]),
              ),
              @moonmark.JsonValue::Object(
                Map([
                  ("file", @moonmark.JsonValue::String("MoreClass.py")),
                  ("line", @moonmark.JsonValue::Int(58L)),
                  ("code", @moonmark.JsonValue::String("foo = bar")),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    ]),
  )
}

///|
test "yamlF: suite S3PD spec example 8.18 implicit block mapping entries" {
  // The suite gives no JSON for this case; the tree has an
  // empty key with an empty value. Per the round 136
  // convention an empty key renders as the string "null" and
  // an empty value is Null.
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
test "yamlF: suite S4GJ invalid text after block scalar indicator is an error" {
  assert_eq(sf_is_err("---\nfolded: > first line\n  second line\n"), true)
}

///|
test "yamlF: suite S4JQ spec example 6.28 non-specific tags" {
  assert_eq(
    @moonmark.yaml_parse(
      "# Assuming conventional resolution:\n- \"12\"\n- 12\n- ! 12\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("12"),
        @moonmark.JsonValue::Int(12L),
        @moonmark.JsonValue::String("12"),
      ]),
    ),
  )
}

///|
test "yamlF: suite S4T7 document with footer" {
  assert_eq(
    @moonmark.yaml_parse("aaa: bbb\n...\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("aaa", @moonmark.JsonValue::String("bbb"))]),
      ),
    ),
  )
}

///|
test "yamlF: suite S7BG colon followed by comma" {
  assert_eq(
    @moonmark.yaml_parse("---\n- :,\n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String(":,")])),
  )
}

///|
test "yamlF: suite SF5V duplicate YAML directive is an error" {
  assert_eq(sf_is_err("%YAML 1.2\n%YAML 1.2\n---\n"), true)
}

///|
test "yamlF: suite SKE5 anchor before zero indented sequence" {
  assert_eq(
    @moonmark.yaml_parse("---\nseq:\n &anchor\n- a\n- b\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "seq",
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
test "yamlF: suite SM9W single character streams" {
  // Two cases in one file, no trailing newline in either
  // (the suite's `∎` marker). The second case gives no JSON;
  // its tree is a map with an empty key and an empty value,
  // which per the round 136 convention renders as the string
  // "null" key with a Null value.
  assert_eq(
    @moonmark.yaml_parse("-"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::Null])),
  )
  assert_eq(
    @moonmark.yaml_parse(":"),
    Ok(@moonmark.JsonValue::Object(Map([("null", @moonmark.JsonValue::Null)]))),
  )
}

///|
test "yamlF: suite SSW6 spec example 7.7 single quoted characters 1.3" {
  assert_eq(
    @moonmark.yaml_parse("---\n'here''s to \"quotes\"'\n"),
    Ok(@moonmark.JsonValue::String("here's to \"quotes\"")),
  )
}

///|
test "yamlF: suite SU5Z comment without whitespace after quoted scalar is an error" {
  assert_eq(sf_is_err("key: \"value\"# invalid comment\n"), true)
}

///|
test "yamlF: suite SYW4 spec example 2.2 mapping scalars to scalars" {
  assert_eq(
    @moonmark.yaml_parse(
      "hr:  65    # Home runs\navg: 0.278 # Batting average\nrbi: 147   # Runs Batted In\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("hr", @moonmark.JsonValue::Int(65L)),
          ("avg", @moonmark.JsonValue::Float(0.278)),
          ("rbi", @moonmark.JsonValue::Int(147L)),
        ]),
      ),
    ),
  )
}

///|
test "yamlF: suite slice F accounting" {
  // Round 142 embedded 64 cases in total before this slice.
  // This slice embeds 37 cases (SM9W counts once: 2 subtests,
  // 1 file). P76L (`%TAG` directive, supported since round
  // 144 but not fetched verbatim), Q9WF (complex key is a
  // mapping) and RZP5 (complex key is a sequence) are
  // recorded here, not embedded as passing tests.
  let embedded_before = 64
  let embedded_now = 37
  let out_of_scope = 3
  assert_eq(embedded_before + embedded_now, 101)
  assert_eq(embedded_before + embedded_now + out_of_scope, 104)
}
