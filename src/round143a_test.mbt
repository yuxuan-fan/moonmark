// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 5 (`yaml.mbt`,
/// round 143a): yaml-test-suite full-coverage batch 2, slice A.
///
/// Slice A covers 40 suite cases fetched individually from the
/// yaml-test-suite repository (`src/*.yaml` on main, each file
/// read on its own — no bulk download).
///
/// STATUS: 28 of the 40 files were read; 22 cases are
/// embedded below as passing tests (see the accounting
/// test). Not embedded: 3 non-core-tag / `%TAG` cases
/// (565N `!!binary`, 5TYM `%TAG` + `!m!`, 6CK3 `%TAG` +
/// `!local` / `!e!` — `%TAG` and `!!binary` are supported
/// since round 144, but these cases were not fetched
/// verbatim, so they stay unembedded), 3 cases awaiting
/// parser fixes (4JVG, 5WE3, 6CA3), and 12 files not yet
/// read (3HFZ, 3MYT, 3R3P, 3RLN, 3UYS, 4EJS, 4FJ6,
/// 4GC6, 4H7K, 4HVU, 4UYU, 4V8U). Verified by running
/// `moon test` when this batch was committed (round 143).
///
/// In the suite's `src/*.yaml` files the marker `␣` means a
/// trailing space and `∎` means no final newline; both are
/// applied verbatim below (4Q9F, 4QFQ, 4RWC, 5LLU, 6FWR).
/// In 4ZYM, 6BCT and 6HB6 the markers `—` and `»` mean a
/// space and a tab (verified against each case's JSON).
///
/// Run `moon test` to execute.
fn sa_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yamlA: suite 4Q9F folded block scalar 1.3" {
  // The `␣` line is a line holding a single space: a blank
  // line inside the folded scalar, so the break is kept.
  // The suite file has TWO empty lines between `ef` and
  // `gh` (verified from the file bytes): two empty lines
  // are two line breaks.
  assert_eq(
    @moonmark.yaml_parse("--- >\n ab\n cd\n \n ef\n\n\n gh\n"),
    Ok(@moonmark.JsonValue::String("ab cd\nef\n\ngh\n")),
  )
}

///|
test "yamlA: suite 4QFQ spec example 8.2 block indentation indicator" {
  // `␣` / `␣␣` are one- and two-space blank lines; the
  // folded scalar keeps them as line breaks, and `|1`
  // keeps one leading space of content (` explicit`).
  assert_eq(
    @moonmark.yaml_parse(
      "- |\n detected\n- >\n \n  \n  # detected\n- |1\n  explicit\n- >\n detected\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("detected\n"),
        @moonmark.JsonValue::String("\n\n# detected\n"),
        @moonmark.JsonValue::String(" explicit\n"),
        @moonmark.JsonValue::String("detected\n"),
      ]),
    ),
  )
}

///|
test "yamlA: suite 4WA9 literal scalars" {
  // `|2` takes its content indent from the mapping indent
  // (2 + 2 = 4); the plain `|` auto-detects the same indent.
  assert_eq(
    @moonmark.yaml_parse("- aaa: |2\n    xxx\n  bbb: |\n    xxx\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("aaa", @moonmark.JsonValue::String("xxx\n")),
            ("bbb", @moonmark.JsonValue::String("xxx\n")),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yamlA: suite 4ZYM spec example 6.4 line prefixes" {
  // `—` is a space and `»` is a tab: the quoted scalar folds
  // its continuation to a space, and the block scalar keeps
  // one space plus the tab after the content indent.
  assert_eq(
    @moonmark.yaml_parse(
      "plain: text\n  lines\nquoted: \"text\n   \tlines\"\nblock: |\n  text\n   \tlines\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("plain", @moonmark.JsonValue::String("text lines")),
          ("quoted", @moonmark.JsonValue::String("text lines")),
          ("block", @moonmark.JsonValue::String("text\n \tlines\n")),
        ]),
      ),
    ),
  )
}

///|
test "yamlA: suite 52DL explicit non-specific tag 1.3" {
  // The non-specific tag `!` leaves the scalar a string.
  assert_eq(
    @moonmark.yaml_parse("---\n! a\n"),
    Ok(@moonmark.JsonValue::String("a")),
  )
}

///|
test "yamlA: suite 55WF invalid escape in double quoted string" {
  // `\.` is not a valid double-quoted escape.
  assert_eq(sa_is_err("---\n\"\\.\"\n"), true)
}

///|
test "yamlA: suite 5BVJ spec example 5.7 block scalar indicators" {
  assert_eq(
    @moonmark.yaml_parse(
      "literal: |\n  some\n  text\nfolded: >\n  some\n  text\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("literal", @moonmark.JsonValue::String("some\ntext\n")),
          ("folded", @moonmark.JsonValue::String("some text\n")),
        ]),
      ),
    ),
  )
}

///|
test "yamlA: suite 5C5M spec example 7.15 flow mappings" {
  assert_eq(
    @moonmark.yaml_parse(
      "- { one : two , three: four , }\n- {five: six,seven : eight}\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("one", @moonmark.JsonValue::String("two")),
            ("three", @moonmark.JsonValue::String("four")),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            ("five", @moonmark.JsonValue::String("six")),
            ("seven", @moonmark.JsonValue::String("eight")),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yamlA: suite 5KJE spec example 7.13 flow sequence" {
  assert_eq(
    @moonmark.yaml_parse("- [ one, two, ]\n- [three ,four]\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("one"),
          @moonmark.JsonValue::String("two"),
        ]),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("three"),
          @moonmark.JsonValue::String("four"),
        ]),
      ]),
    ),
  )
}

///|
test "yamlA: suite 5LLU block scalar with wrong indented line after spaces only" {
  // The three-space blank line is more indented than the
  // first content line (` invalid`, indent 1): an error.
  assert_eq(sa_is_err("block scalar: >\n \n  \n   \n invalid\n"), true)
}

///|
test "yamlA: suite 5MUD colon and adjacent value on next line" {
  // The `:` of a flow mapping may sit at the start of the
  // next line, adjacent to its value.
  assert_eq(
    @moonmark.yaml_parse("---\n{ \"foo\"\n  :bar }\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
}

///|
test "yamlA: suite 5NYZ spec example 6.9 separated comment" {
  // A comment after `key:` does not stop the value on the
  // next line from belonging to the key.
  assert_eq(
    @moonmark.yaml_parse("key:    # Comment\n  value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("key", @moonmark.JsonValue::String("value"))]),
      ),
    ),
  )
}

///|
test "yamlA: suite 5T43 colon at the beginning of adjacent flow scalar" {
  // `{ "key":value }` is `value`; `{ "key"::value }` keeps
  // the second colon as part of the scalar (`:value`).
  assert_eq(
    @moonmark.yaml_parse("- { \"key\":value }\n- { \"key\"::value }\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("key", @moonmark.JsonValue::String("value"))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("key", @moonmark.JsonValue::String(":value"))]),
        ),
      ]),
    ),
  )
}

///|
test "yamlA: suite 62EZ invalid block mapping key on same line as previous key" {
  // Junk after a flow collection on a mapping value line is
  // an error (`}in: valid` after `{ y: z }`).
  assert_eq(sa_is_err("---\nx: { y: z }in: valid\n"), true)
}

///|
test "yamlA: suite 65WH single entry block sequence" {
  assert_eq(
    @moonmark.yaml_parse("- foo\n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("foo")])),
  )
}

///|
test "yamlA: suite 6BCT spec example 6.3 separation spaces" {
  // `—` is a space and `»` is a tab: both are separation
  // whitespace after `:` and after `-`.
  assert_eq(
    @moonmark.yaml_parse("- foo: \t bar\n- - baz\n  -\tbaz\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("foo", @moonmark.JsonValue::String("bar"))]),
        ),
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("baz"),
          @moonmark.JsonValue::String("baz"),
        ]),
      ]),
    ),
  )
}

///|
test "yamlA: suite 6BFJ mapping key and flow sequence item anchors" {
  // The suite gives no JSON for this case (complex keys have
  // no canonical JSON form). My expectation: the key is the
  // flow sequence, rendered the way `yaml_key_string`
  // documents — any non-string key becomes compact JSON.
  // The anchors (`&mapping`, `&key`, `&item`) do not change
  // the parsed value.
  assert_eq(
    @moonmark.yaml_parse("---\n&mapping\n&key [ &item a, b, c ]: value\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("[\"a\",\"b\",\"c\"]", @moonmark.JsonValue::String("value"))]),
      ),
    ),
  )
}

///|
test "yamlA: suite 6FWR block scalar keep" {
  // `|+` keeps all trailing line breaks, and space-only
  // blank lines keep the spaces past the content indent.
  assert_eq(
    @moonmark.yaml_parse("--- |+\n ab\n \n  \n...\n"),
    Ok(@moonmark.JsonValue::String("ab\n\n \n")),
  )
}

///|
test "yamlA: suite 6H3V backslashes in singlequotes" {
  // A backslash is literal inside single quotes, so the
  // closing quote is the one after it, not the escaped one.
  assert_eq(
    @moonmark.yaml_parse("'foo: bar\\': baz'\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo: bar\\", @moonmark.JsonValue::String("baz'"))]),
      ),
    ),
  )
}

///|
test "yamlA: suite 6HB6 spec example 6.1 indentation spaces" {
  // Leading comment lines and space-only lines are neither
  // content nor indentation; the flow sequence spans
  // comment lines, and `—»` is a space plus a tab.
  assert_eq(
    @moonmark.yaml_parse(
      "  # Leading comment line spaces are\n   # neither content nor indentation.\n    \nNot indented:\n By one space: |\n    By four\n      spaces\n Flow style: [    # Leading spaces\n   By two,        # in flow style\n  Also by two,    # are neither\n   \tStill by two   # content nor\n    ]             # indentation.\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "Not indented",
            @moonmark.JsonValue::Object(
              Map([
                (
                  "By one space",
                  @moonmark.JsonValue::String("By four\n  spaces\n"),
                ),
                (
                  "Flow style",
                  @moonmark.JsonValue::Array([
                    @moonmark.JsonValue::String("By two"),
                    @moonmark.JsonValue::String("Also by two"),
                    @moonmark.JsonValue::String("Still by two"),
                  ]),
                ),
              ]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|

///|
test "yamlA: suite 4RWC trailing spaces after flow collection" {
  // An indented flow collection at the document root parses
  // (the old top-indent check rejected it); trailing spaces
  // and the space-only last line (no final newline) are
  // ignored.
  assert_eq(
    @moonmark.yaml_parse("  [1, 2, 3]  \n  "),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Int(1),
        @moonmark.JsonValue::Int(2),
        @moonmark.JsonValue::Int(3),
      ]),
    ),
  )
}

///|
test "yamlA: suite 5TRB invalid document-start marker in doublequoted string" {
  // A `---` line inside a double-quoted scalar ends the
  // document, leaving the scalar unterminated (an error).
  assert_eq(sa_is_err("---\n\"\n---\n\"\n"), true)
}

///|
test "yamlA: suite batch 2 slice A accounting" {
  // Round 142 embedded 64 cases in total (14 + 38 + 12).
  // This slice embeds 22 so far (4Q9F, 4QFQ, 4WA9, 4ZYM,
  // 52DL, 55WF, 5BVJ, 5C5M, 5KJE, 5LLU, 5MUD, 5NYZ, 5T43,
  // 62EZ, 65WH, 6BCT, 6BFJ, 6FWR, 6H3V, 6HB6, 4RWC, 5TRB);
  // 3 read cases are not embedded (565N `!!binary`, 5TYM
  // `%TAG` + `!m!`, 6CK3 `%TAG` + `!local` / `!e!` — all
  // supported since round 144, awaiting verbatim embedding);
  // 3 read cases await parser fixes and are not embedded (4JVG:
  // two anchors on one scalar are accepted; 5WE3: `? |`
  // block scalar keys are not handled; 6CA3: tab after
  // spaces at line start is rejected); 12 files are not
  // yet read (3HFZ, 3MYT, 3R3P, 3RLN, 3UYS, 4EJS, 4FJ6,
  // 4GC6, 4H7K, 4HVU, 4UYU, 4V8U).
  let embedded_before = 64
  let embedded_now = 22
  let out_of_scope = 3
  let needs_central_fix = 3
  let not_yet_read = 12
  assert_eq(embedded_before + embedded_now, 86)
  assert_eq(
    embedded_before +
    embedded_now +
    out_of_scope +
    needs_central_fix +
    not_yet_read,
    104,
  )
}
