// Third-party test data: yaml-test-suite cases embedded verbatim below, Copyright (c) 2016-2020 Ingy döt Net, MIT License — see THIRD_PARTY_NOTICES.md.

///|
/// Tests for the YAML 1.2 parser, part 6 (`yaml.mbt`,
/// round 146): yaml-test-suite coverage expansion.
///
/// This round embeds, verbatim, the cases earlier slices
/// recorded as not yet embedded: the `%TAG` / local-tag /
/// verbatim-tag cases that round 144 made parseable (5TYM,
/// 6CK3, 6WLZ, 7FWL, 9WXW, C4HZ, CC74, CUP7, P76L, U3C3,
/// Z9M4, J7PZ `!!omap`, UGM3 verbatim invoice tag), the
/// parser-fix cases 4JVG, 5WE3, 6CA3, 9C9N, 7Z25 and VJP3,
/// and the not-yet-read files from slices A and D (3HFZ,
/// 3MYT, 3R3P, 3RLN, 3UYS, 4EJS, 4GC6, 4H7K, 4HVU, 4UYU,
/// 4V8U, DC7X, DE56, DFF7, DHP8, DK3J, DK4H, F2C7, F3CP).
/// Each file was fetched individually from the
/// yaml-test-suite repository (`src/*.yaml` on main, each
/// file read on its own — no bulk download).
///
/// Not embedded, recorded honestly: 565N (`!!binary` GIF —
/// the decoded bytes are not valid UTF-8 text and
/// `JsonValue` has no binary slot, so the suite's base64
/// string expectation cannot be represented), 4FJ6 (nested
/// implicit complex keys, no JSON in the suite), EXG3
/// (`1.3-mod` expectation, not YAML 1.2).
///
/// In the suite's `src/*.yaml` files the marker `␣` means a
/// trailing space, `∎` means no final newline, `—` is a
/// visible space and `»` a tab; all are applied verbatim
/// below.
///
/// Run `moon test` to execute.
fn s146_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "yaml146: suite 5TYM spec example 6.21 local tag prefix" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "%TAG !m! !my-\n--- # Bulb here\n!m!light fluorescent\n...\n%TAG !m! !my-\n--- # Color here\n!m!light green\n",
    ),
    Ok([
      @moonmark.JsonValue::String("fluorescent"),
      @moonmark.JsonValue::String("green"),
    ]),
  )
}

///|
test "yaml146: suite 6CK3 spec example 6.26 tag shorthands" {
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !e! tag:example.com,2000:app/\n---\n- !local foo\n- !!str bar\n- !e!tag%21 baz\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("foo"),
        @moonmark.JsonValue::String("bar"),
        @moonmark.JsonValue::String("baz"),
      ]),
    ),
  )
}

///|
test "yaml146: suite 6WLZ spec example 6.18 primary tag handle" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "# Private\n---\n!foo \"bar\"\n...\n# Global\n%TAG ! tag:example.com,2000:app/\n---\n!foo \"bar\"\n",
    ),
    Ok([@moonmark.JsonValue::String("bar"), @moonmark.JsonValue::String("bar")]),
  )
}

///|
test "yaml146: suite 7FWL spec example 6.24 verbatim tags" {
  assert_eq(
    @moonmark.yaml_parse("!<tag:yaml.org,2002:str> foo :\n  !<!bar> baz\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("foo", @moonmark.JsonValue::String("baz"))]),
      ),
    ),
  )
}

///|
test "yaml146: suite 9WXW spec example 6.18 primary tag handle" {
  assert_eq(
    @moonmark.yaml_parse_all(
      "# Private\n!foo \"bar\"\n...\n# Global\n%TAG ! tag:example.com,2000:app/\n---\n!foo \"bar\"\n",
    ),
    Ok([@moonmark.JsonValue::String("bar"), @moonmark.JsonValue::String("bar")]),
  )
}

///|
test "yaml146: suite C4HZ spec example 2.24 global tags" {
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG ! tag:clarkevans.com,2002:\n--- !shape\n  # Use the ! handle for presenting\n  # tag:clarkevans.com,2002:circle\n- !circle\n  center: &ORIGIN {x: 73, y: 129}\n  radius: 7\n- !line\n  start: *ORIGIN\n  finish: { x: 89, y: 102 }\n- !label\n  start: *ORIGIN\n  color: 0xFFEEBB\n  text: Pretty vector drawing.\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            (
              "center",
              @moonmark.JsonValue::Object(
                Map([
                  ("x", @moonmark.JsonValue::Int(73L)),
                  ("y", @moonmark.JsonValue::Int(129L)),
                ]),
              ),
            ),
            ("radius", @moonmark.JsonValue::Int(7L)),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            (
              "start",
              @moonmark.JsonValue::Object(
                Map([
                  ("x", @moonmark.JsonValue::Int(73L)),
                  ("y", @moonmark.JsonValue::Int(129L)),
                ]),
              ),
            ),
            (
              "finish",
              @moonmark.JsonValue::Object(
                Map([
                  ("x", @moonmark.JsonValue::Int(89L)),
                  ("y", @moonmark.JsonValue::Int(102L)),
                ]),
              ),
            ),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            (
              "start",
              @moonmark.JsonValue::Object(
                Map([
                  ("x", @moonmark.JsonValue::Int(73L)),
                  ("y", @moonmark.JsonValue::Int(129L)),
                ]),
              ),
            ),
            ("color", @moonmark.JsonValue::Int(16772795L)),
            ("text", @moonmark.JsonValue::String("Pretty vector drawing.")),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yaml146: suite CC74 spec example 6.20 tag handles" {
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !e! tag:example.com,2000:app/\n---\n!e!foo \"bar\"\n",
    ),
    Ok(@moonmark.JsonValue::String("bar")),
  )
}

///|
test "yaml146: suite CUP7 spec example 5.6 node property indicators" {
  assert_eq(
    @moonmark.yaml_parse("anchored: !local &anchor value\nalias: *anchor\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("anchored", @moonmark.JsonValue::String("value")),
          ("alias", @moonmark.JsonValue::String("value")),
        ]),
      ),
    ),
  )
}

///|
test "yaml146: suite P76L spec example 6.19 secondary tag handle" {
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !! tag:example.com,2000:app/\n---\n!!int 1 - 3 # Interval, not integer\n",
    ),
    Ok(@moonmark.JsonValue::String("1 - 3")),
  )
}

///|
test "yaml146: suite U3C3 spec example 6.16 TAG directive" {
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !yaml! tag:yaml.org,2002:\n---\n!yaml!str \"foo\"\n",
    ),
    Ok(@moonmark.JsonValue::String("foo")),
  )
}

///|
test "yaml146: suite Z9M4 spec example 6.22 global tag prefix" {
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !e! tag:example.com,2000:app/\n---\n- !e!foo \"bar\"\n",
    ),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("bar")])),
  )
}

///|
test "yaml146: suite J7PZ spec example 2.26 ordered mappings" {
  assert_eq(
    @moonmark.yaml_parse(
      "# The !!omap tag is one of the optional types\n# introduced for YAML 1.1. In 1.2, it is not\n# part of the standard tags and should not be\n# enabled by default.\n# Ordered maps are represented as\n# A sequence of mappings, with\n# each mapping having one key\n--- !!omap\n- Mark McGwire: 65\n- Sammy Sosa: 63\n- Ken Griffy: 58\n",
    ),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([("Mark McGwire", @moonmark.JsonValue::Int(65L))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("Sammy Sosa", @moonmark.JsonValue::Int(63L))]),
        ),
        @moonmark.JsonValue::Object(
          Map([("Ken Griffy", @moonmark.JsonValue::Int(58L))]),
        ),
      ]),
    ),
  )
}

///|
test "yaml146: suite UGM3 spec example 2.27 invoice" {
  let bill_to = @moonmark.JsonValue::Object(
    Map([
      ("given", @moonmark.JsonValue::String("Chris")),
      ("family", @moonmark.JsonValue::String("Dumars")),
      (
        "address",
        @moonmark.JsonValue::Object(
          Map([
            (
              "lines",
              @moonmark.JsonValue::String("458 Walkman Dr.\nSuite #292\n"),
            ),
            ("city", @moonmark.JsonValue::String("Royal Oak")),
            ("state", @moonmark.JsonValue::String("MI")),
            ("postal", @moonmark.JsonValue::Int(48046L)),
          ]),
        ),
      ),
    ]),
  )
  assert_eq(
    @moonmark.yaml_parse(
      "--- !<tag:clarkevans.com,2002:invoice>\ninvoice: 34843\ndate   : 2001-01-23\nbill-to: &id001\n    given  : Chris\n    family : Dumars\n    address:\n        lines: |\n            458 Walkman Dr.\n            Suite #292\n        city    : Royal Oak\n        state   : MI\n        postal  : 48046\nship-to: *id001\nproduct:\n    - sku         : BL394D\n      quantity    : 4\n      description : Basketball\n      price       : 450.00\n    - sku         : BL4438H\n      quantity    : 1\n      description : Super Hoop\n      price       : 2392.00\ntax  : 251.42\ntotal: 4443.52\ncomments:\n    Late afternoon is best.\n    Backup contact is Nancy\n    Billsmer @ 338-4338.\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("invoice", @moonmark.JsonValue::Int(34843L)),
          ("date", @moonmark.JsonValue::String("2001-01-23")),
          ("bill-to", bill_to),
          ("ship-to", bill_to),
          (
            "product",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Object(
                Map([
                  ("sku", @moonmark.JsonValue::String("BL394D")),
                  ("quantity", @moonmark.JsonValue::Int(4L)),
                  ("description", @moonmark.JsonValue::String("Basketball")),
                  ("price", @moonmark.JsonValue::Float(450.0)),
                ]),
              ),
              @moonmark.JsonValue::Object(
                Map([
                  ("sku", @moonmark.JsonValue::String("BL4438H")),
                  ("quantity", @moonmark.JsonValue::Int(1L)),
                  ("description", @moonmark.JsonValue::String("Super Hoop")),
                  ("price", @moonmark.JsonValue::Float(2392.0)),
                ]),
              ),
            ]),
          ),
          ("tax", @moonmark.JsonValue::Float(251.42)),
          ("total", @moonmark.JsonValue::Float(4443.52)),
          (
            "comments",
            @moonmark.JsonValue::String(
              "Late afternoon is best. Backup contact is Nancy Billsmer @ 338-4338.",
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml146: suite 4JVG scalar value with two anchors is an error" {
  assert_eq(
    s146_is_err("top1: &node1\n  &k1 key1: val1\ntop2: &node2\n  &v2 val2\n"),
    true,
  )
}

///|
test "yaml146: suite 5WE3 spec example 8.17 explicit block mapping entries" {
  assert_eq(
    @moonmark.yaml_parse(
      "? explicit key # Empty value\n? |\n  block key\n: - one # Explicit compact\n  - two # block value\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("explicit key", @moonmark.JsonValue::Null),
          (
            "block key\n",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("one"),
              @moonmark.JsonValue::String("two"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml146: suite 6CA3 tab indented top flow" {
  // `————»` is four spaces and a tab: separation whitespace
  // before a flow collection at the document root.
  assert_eq(
    @moonmark.yaml_parse("    \t[\n    \t]\n"),
    Ok(@moonmark.JsonValue::Array([])),
  )
}

///|
test "yaml146: suite 9C9N wrong indented flow sequence is an error" {
  assert_eq(s146_is_err("---\nflow: [a,\nb,\nc]\n"), true)
}

///|
test "yaml146: suite 7Z25 bare document after document end marker" {
  assert_eq(
    @moonmark.yaml_parse_all("---\nscalar1\n...\nkey: value\n"),
    Ok([
      @moonmark.JsonValue::String("scalar1"),
      @moonmark.JsonValue::Object(
        Map([("key", @moonmark.JsonValue::String("value"))]),
      ),
    ]),
  )
}

///|
test "yaml146: suite VJP3 flow collections over many lines" {
  // Subtest 1: flow continuation lines at column 0 inside a
  // block mapping are an error. Subtest 2 (properly
  // indented) parses.
  assert_eq(s146_is_err("k: {\nk\n:\nv\n}\n"), true)
  assert_eq(
    @moonmark.yaml_parse("k: {\n k\n :\n v\n }\n"),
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

///|
test "yaml146: suite 3HFZ invalid content after document end marker is an error" {
  assert_eq(s146_is_err("---\nkey: value\n... invalid\n"), true)
}

///|
test "yaml146: suite 3MYT plain scalar looking like key comment anchor tag" {
  assert_eq(
    @moonmark.yaml_parse("---\nk:#foo\n &a !t s\n"),
    Ok(@moonmark.JsonValue::String("k:#foo &a !t s")),
  )
}

///|
test "yaml146: suite 3R3P single block sequence with anchor" {
  assert_eq(
    @moonmark.yaml_parse("&sequence\n- a\n"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("a")])),
  )
}

///|
test "yaml146: suite 3RLN leading tabs in double quoted" {
  assert_eq(
    @moonmark.yaml_parse("\"1 leading\n        \\ttab\"\n"),
    Ok(@moonmark.JsonValue::String("1 leading \ttab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"2 leading\n        \\\ttab\"\n"),
    Ok(@moonmark.JsonValue::String("2 leading \ttab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"3 leading\n        \ttab\"\n"),
    Ok(@moonmark.JsonValue::String("3 leading tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"4 leading\n        \\t  tab\"\n"),
    Ok(@moonmark.JsonValue::String("4 leading \t  tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"5 leading\n        \\\t  tab\"\n"),
    Ok(@moonmark.JsonValue::String("5 leading \t  tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"6 leading\n        \t  tab\"\n"),
    Ok(@moonmark.JsonValue::String("6 leading tab")),
  )
}

///|
test "yaml146: suite 3UYS escaped slash in double quotes" {
  assert_eq(
    @moonmark.yaml_parse("escaped slash: \"a\\/b\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("escaped slash", @moonmark.JsonValue::String("a/b"))]),
      ),
    ),
  )
}

///|
test "yaml146: suite 4EJS invalid tabs as indentation in a mapping is an error" {
  assert_eq(s146_is_err("---\na:\n\tb:\n\t\tc: value\n"), true)
}

///|
test "yaml146: suite 4GC6 spec example 7.7 single quoted characters" {
  assert_eq(
    @moonmark.yaml_parse("'here''s to \"quotes\"'\n"),
    Ok(@moonmark.JsonValue::String("here's to \"quotes\"")),
  )
}

///|
test "yaml146: suite 4H7K flow sequence with invalid extra closing bracket is an error" {
  assert_eq(s146_is_err("---\n[ a, b, c ] ]\n"), true)
}

///|
test "yaml146: suite 4HVU wrong indentation in sequence is an error" {
  assert_eq(s146_is_err("key:\n   - ok\n   - also ok\n  - wrong\n"), true)
}

///|
test "yaml146: suite 4UYU colon in double quoted string" {
  assert_eq(
    @moonmark.yaml_parse("\"foo: bar\\\": baz\"\n"),
    Ok(@moonmark.JsonValue::String("foo: bar\": baz")),
  )
}

///|
test "yaml146: suite 4V8U plain scalar with backslashes" {
  assert_eq(
    @moonmark.yaml_parse("---\nplain\\value\\with\\backslashes\n"),
    Ok(@moonmark.JsonValue::String("plain\\value\\with\\backslashes")),
  )
}

///|
test "yaml146: suite DC7X various trailing tabs" {
  assert_eq(
    @moonmark.yaml_parse("a: b\t\nseq:\t\n - a\t\nc: d\t#X\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("b")),
          (
            "seq",
            @moonmark.JsonValue::Array([@moonmark.JsonValue::String("a")]),
          ),
          ("c", @moonmark.JsonValue::String("d")),
        ]),
      ),
    ),
  )
}

///|
test "yaml146: suite DE56 trailing tabs in double quoted" {
  assert_eq(
    @moonmark.yaml_parse("\"1 trailing\\t\n        tab\"\n"),
    Ok(@moonmark.JsonValue::String("1 trailing\t tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"2 trailing\\t  \n        tab\"\n"),
    Ok(@moonmark.JsonValue::String("2 trailing\t tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"3 trailing\\\t\n        tab\"\n"),
    Ok(@moonmark.JsonValue::String("3 trailing\t tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"4 trailing\\\t  \n        tab\"\n"),
    Ok(@moonmark.JsonValue::String("4 trailing\t tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"5 trailing\t\n        tab\"\n"),
    Ok(@moonmark.JsonValue::String("5 trailing tab")),
  )
  assert_eq(
    @moonmark.yaml_parse("\"6 trailing\t  \n        tab\"\n"),
    Ok(@moonmark.JsonValue::String("6 trailing tab")),
  )
}

///|
test "yaml146: suite DFF7 spec example 7.16 flow mapping entries" {
  // The suite gives no JSON; the tree has an empty key with
  // an empty value, rendered "null": null per the round 136
  // convention.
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
}

///|
test "yaml146: suite DHP8 flow sequence" {
  assert_eq(
    @moonmark.yaml_parse("[foo, bar, 42]\n"),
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
test "yaml146: suite DK3J zero indented block scalar with comment-like line" {
  assert_eq(
    @moonmark.yaml_parse("--- >\nline1\n# no comment\nline3\n"),
    Ok(@moonmark.JsonValue::String("line1 # no comment line3\n")),
  )
}

///|
test "yaml146: suite DK4H implicit key followed by newline is an error" {
  assert_eq(s146_is_err("---\n[ key\n  : value ]\n"), true)
}

///|
test "yaml146: suite F2C7 anchors and tags" {
  assert_eq(
    @moonmark.yaml_parse(" - &a !!str a\n - !!int 2\n - !!int &c 4\n - &d d\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("a"),
        @moonmark.JsonValue::Int(2L),
        @moonmark.JsonValue::Int(4L),
        @moonmark.JsonValue::String("d"),
      ]),
    ),
  )
}

///|
test "yaml146: suite F3CP nested flow collections on one line" {
  assert_eq(
    @moonmark.yaml_parse("---\n{ a: [b, c, { d: [e, f] } ] }\n"),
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
test "yaml146: round 146 accounting" {
  // Embedded before this round, counted honestly: round
  // 132 (14) + round 136 (38) + round 142 (12) + round
  // 143a-g (22 + 36 + 34 + 30 + 37 + 37 + 32 = 228). The
  // round 143d/e accounting tests understated their slices
  // by 4 and 5: FH7J, FP8R, HS5T, HWV9 (slice D) and
  // JEF9, K858, M7A3, MUS6, NAT4 (slice E) were embedded
  // with the central parser fixes and pass, so the true
  // pre-round-146 total is 292, not the 283 previously
  // stated.
  // This round embeds 38 more files (13 tag cases, 6
  // parser-fix cases, 19 not-yet-read files). Not
  // embedded: 565N (binary not representable), 4FJ6
  // (complex keys, no JSON), EXG3 (1.3-mod).
  let embedded_before = 292
  let embedded_now = 38
  assert_eq(embedded_before + embedded_now, 330)
}
