///|
/// Tests for the YAML 1.2 parser, part 1 (`yaml.mbt`):
/// block mappings, block sequences with one level of nesting,
/// plain / single-quoted / double-quoted scalars, `#` comments,
/// core-schema scalar resolution, and errors with line/column
/// positions. Flow collections, block scalars, anchors/aliases,
/// tags, directives and multi-document streams are out of scope
/// for this part and are covered only by their rejection tests.
///
/// Run `moon test` to execute.
fn yaml_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn yaml_err_msg(s : String) -> String {
  match @moonmark.yaml_parse(s) {
    Ok(_) => ""
    Err(m) => m
  }
}

///|
test "yaml: empty document and comment-only document are null" {
  assert_eq(@moonmark.yaml_parse(""), Ok(@moonmark.JsonValue::Null))
  assert_eq(@moonmark.yaml_parse("\n\n"), Ok(@moonmark.JsonValue::Null))
  assert_eq(
    @moonmark.yaml_parse("# only a comment\n# another\n"),
    Ok(@moonmark.JsonValue::Null),
  )
  assert_eq(@moonmark.yaml_parse("   \n\t\n"), Ok(@moonmark.JsonValue::Null))
}

///|
test "yaml: simple mapping of strings and integers" {
  assert_eq(
    @moonmark.yaml_parse("name: moonmark\nversion: 1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("name", @moonmark.JsonValue::String("moonmark")),
          ("version", @moonmark.JsonValue::Int(1L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml: one level of nested mapping" {
  assert_eq(
    @moonmark.yaml_parse("server:\n  host: example.com\n  port: 8080\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "server",
            @moonmark.JsonValue::Object(
              Map([
                ("host", @moonmark.JsonValue::String("example.com")),
                ("port", @moonmark.JsonValue::Int(8080L)),
              ]),
            ),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml: top-level block sequence of scalars" {
  assert_eq(
    @moonmark.yaml_parse("- apple\n- banana\n- cherry\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::String("apple"),
        @moonmark.JsonValue::String("banana"),
        @moonmark.JsonValue::String("cherry"),
      ]),
    ),
  )
}

///|
test "yaml: mapping value holding a sequence" {
  assert_eq(
    @moonmark.yaml_parse("fruits:\n  - apple\n  - banana\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "fruits",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("apple"),
              @moonmark.JsonValue::String("banana"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml: indentless sequence under a mapping key" {
  assert_eq(
    @moonmark.yaml_parse("fruits:\n- apple\n- banana\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "fruits",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::String("apple"),
              @moonmark.JsonValue::String("banana"),
            ]),
          ),
        ]),
      ),
    ),
  )
}

///|
test "yaml: sequence of mappings" {
  assert_eq(
    @moonmark.yaml_parse("- name: ada\n  age: 36\n- name: grace\n  age: 28\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("name", @moonmark.JsonValue::String("ada")),
            ("age", @moonmark.JsonValue::Int(36L)),
          ]),
        ),
        @moonmark.JsonValue::Object(
          Map([
            ("name", @moonmark.JsonValue::String("grace")),
            ("age", @moonmark.JsonValue::Int(28L)),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yaml: sequence item mapping with a nested sequence value" {
  assert_eq(
    @moonmark.yaml_parse("- name: ada\n  tags:\n    - a\n    - b\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Object(
          Map([
            ("name", @moonmark.JsonValue::String("ada")),
            (
              "tags",
              @moonmark.JsonValue::Array([
                @moonmark.JsonValue::String("a"),
                @moonmark.JsonValue::String("b"),
              ]),
            ),
          ]),
        ),
      ]),
    ),
  )
}

///|
test "yaml: nested block sequence on following lines" {
  assert_eq(
    @moonmark.yaml_parse("-\n  - a\n  - b\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("a"),
          @moonmark.JsonValue::String("b"),
        ]),
      ]),
    ),
  )
}

///|
test "yaml: empty values are null" {
  assert_eq(
    @moonmark.yaml_parse("a:\nb: 1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Null),
          ("b", @moonmark.JsonValue::Int(1L)),
        ]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("- \n- a\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::String("a"),
      ]),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("-\n- a\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::String("a"),
      ]),
    ),
  )
}

///|
test "yaml: null spellings in the core schema" {
  for text in ["~", "null", "Null", "NULL"] {
    assert_eq(
      @moonmark.yaml_parse("v: " + text + "\n"),
      Ok(@moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Null)]))),
    )
  }
}

///|
test "yaml: booleans in the core schema" {
  for text in ["true", "True", "TRUE"] {
    assert_eq(
      @moonmark.yaml_parse("v: " + text + "\n"),
      Ok(
        @moonmark.JsonValue::Object(
          Map([("v", @moonmark.JsonValue::Bool(true))]),
        ),
      ),
    )
  }
  for text in ["false", "False", "FALSE"] {
    assert_eq(
      @moonmark.yaml_parse("v: " + text + "\n"),
      Ok(
        @moonmark.JsonValue::Object(
          Map([("v", @moonmark.JsonValue::Bool(false))]),
        ),
      ),
    )
  }
}

///|
test "yaml: integers decimal, hex and octal" {
  assert_eq(
    @moonmark.yaml_parse("v: 0\n"),
    Ok(@moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Int(0L))]))),
  )
  assert_eq(
    @moonmark.yaml_parse("v: -42\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Int(-42L))])),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: +7\n"),
    Ok(@moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Int(7L))]))),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 0123\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Int(123L))])),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 0x1F\n"),
    Ok(@moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Int(31L))]))),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 0o17\n"),
    Ok(@moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Int(15L))]))),
  )
}

///|
test "yaml: integer too big for Int64 falls back to Float" {
  // 2^63: one more than Int64 max.
  assert_eq(
    @moonmark.yaml_parse("v: 9223372036854775808\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::Float(9223372036854775808.0))]),
      ),
    ),
  )
}

///|
test "yaml: floats in the core schema" {
  assert_eq(
    @moonmark.yaml_parse("v: 1.5\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Float(1.5))])),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: -0.25\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::Float(-0.25))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 1e3\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::Float(1000.0))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: .5\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Float(0.5))])),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 1.\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("v", @moonmark.JsonValue::Float(1.0))])),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 2.5E-2\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::Float(0.025))]),
      ),
    ),
  )
}

///|
test "yaml: .inf and -.inf resolve to infinities" {
  assert_eq(
    @moonmark.yaml_parse("v: .inf\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::Float(1.0 / 0.0))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: -.Inf\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::Float(-1.0 / 0.0))]),
      ),
    ),
  )
}

///|
test "yaml: .nan resolves to NaN" {
  match @moonmark.yaml_parse("v: .nan\n") {
    Ok(@moonmark.JsonValue::Object(m)) =>
      match m.get("v") {
        Some(@moonmark.JsonValue::Float(f)) => assert_true(f != f)
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "yaml: non-core-schema words stay strings" {
  // In YAML 1.2 these are strings, not booleans.
  for text in ["yes", "no", "on", "off", "y", "n", "Yes", "No"] {
    assert_eq(
      @moonmark.yaml_parse("v: " + text + "\n"),
      Ok(
        @moonmark.JsonValue::Object(
          Map([("v", @moonmark.JsonValue::String(text))]),
        ),
      ),
    )
  }
  // A sexagesimal-looking value and a number with trailing junk.
  assert_eq(
    @moonmark.yaml_parse("v: 12:30\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("12:30"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: 12abc\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("12abc"))]),
      ),
    ),
  )
  // A colon not followed by a space does not split a plain scalar.
  assert_eq(
    @moonmark.yaml_parse("v: http://example.com:8080/x\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("http://example.com:8080/x"))]),
      ),
    ),
  )
}

///|
test "yaml: single-quoted scalars" {
  assert_eq(
    @moonmark.yaml_parse("v: 'hello'\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("hello"))]),
      ),
    ),
  )
  // Doubled quote is a literal quote.
  assert_eq(
    @moonmark.yaml_parse("v: 'it''s'\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("it's"))]),
      ),
    ),
  )
  // ':' and '#' inside quotes are literal, not syntax.
  assert_eq(
    @moonmark.yaml_parse("v: 'a: b # c'\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("a: b # c"))]),
      ),
    ),
  )
  // Quoted scalars are always strings, even when numeric-looking.
  assert_eq(
    @moonmark.yaml_parse("v: '42'\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("42"))]),
      ),
    ),
  )
}

///|
test "yaml: double-quoted scalars and escapes" {
  assert_eq(
    @moonmark.yaml_parse("v: \"hello\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("hello"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: \"a\\nb\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("a\nb"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: \"a\\tb\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("a\tb"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: \"a\\\"b\\\\c\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("a\"b\\c"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: \"\\x41\\u0042\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("AB"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: \"a: b # c\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("a: b # c"))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("v: \"42\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("42"))]),
      ),
    ),
  )
}

///|
test "yaml: comments" {
  assert_eq(
    @moonmark.yaml_parse("# header\na: 1 # trailing\n# middle\nb: 2\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::Int(1L)),
          ("b", @moonmark.JsonValue::Int(2L)),
        ]),
      ),
    ),
  )
  // '#' without a preceding space stays part of the scalar.
  assert_eq(
    @moonmark.yaml_parse("v: a#b\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("v", @moonmark.JsonValue::String("a#b"))]),
      ),
    ),
  )
  // A comment-only sequence item is null.
  assert_eq(
    @moonmark.yaml_parse("- # nothing here\n- a\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::String("a"),
      ]),
    ),
  )
}

///|
test "yaml: quoted keys" {
  assert_eq(
    @moonmark.yaml_parse("'a b': 1\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("a b", @moonmark.JsonValue::Int(1L))])),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("\"a: b\": 2\n"),
    Ok(
      @moonmark.JsonValue::Object(Map([("a: b", @moonmark.JsonValue::Int(2L))])),
    ),
  )
}

///|
test "yaml: duplicate keys keep the last value" {
  assert_eq(
    @moonmark.yaml_parse("a: 1\na: 2\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(2L))]))),
  )
}

///|
test "yaml: top-level scalar document" {
  assert_eq(
    @moonmark.yaml_parse("hello\n"),
    Ok(@moonmark.JsonValue::String("hello")),
  )
  assert_eq(@moonmark.yaml_parse("42\n"), Ok(@moonmark.JsonValue::Int(42L)))
  assert_eq(
    @moonmark.yaml_parse("'quoted'\n"),
    Ok(@moonmark.JsonValue::String("quoted")),
  )
}

///|
test "yaml: CRLF line endings" {
  assert_eq(
    @moonmark.yaml_parse("a: 1\r\nb: 2\r\n"),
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
test "yaml: yaml_to_json renders the parsed value" {
  match @moonmark.yaml_parse("b: 2\na: hello\n") {
    Ok(v) => assert_eq(@moonmark.yaml_to_json(v), "{\"a\":\"hello\",\"b\":2}")
    Err(_) => assert_true(false)
  }
  match @moonmark.yaml_parse("items:\n  - 1\n  - true\n  - null\n") {
    Ok(v) => assert_eq(@moonmark.yaml_to_json(v), "{\"items\":[1,true,null]}")
    Err(_) => assert_true(false)
  }
}

///|
test "yaml: missing colon in a mapping entry reports line and column" {
  assert_eq(
    yaml_err_msg("a: 1\nb\n"),
    "expected ':' in mapping entry (line 2, column 1)",
  )
}

///|
test "yaml: unterminated quoted scalars report line and column" {
  assert_eq(
    yaml_err_msg("a: 'x\n"),
    "unterminated single-quoted scalar (line 1, column 4)",
  )
  assert_eq(
    yaml_err_msg("a: \"x\n"),
    "unterminated double-quoted scalar (line 1, column 4)",
  )
}

///|
test "yaml: tab indentation is rejected with line and column" {
  assert_true(yaml_is_err("\ta: 1\n"))
  assert_eq(
    yaml_err_msg("\ta: 1\n"),
    "tab character used for indentation (line 1, column 1)",
  )
}

///|
test "yaml: unexpected indentation is rejected with line and column" {
  assert_eq(
    yaml_err_msg("a: 1\n  b: 2\n"),
    "unexpected indentation (line 2, column 3)",
  )
}

///|
test "yaml: local tags are accepted, directives are handled (round 136, 142, 144)" {
  // Round 144: a local tag is accepted (yaml-test-suite
  // M5C3 / Z67P); the explicitly tagged plain scalar keeps
  // its text form.
  assert_eq(
    @moonmark.yaml_parse("a: !tag 1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("1"))]),
      ),
    ),
  )
  // Round 142: `%YAML 1.2` is accepted (yaml-test-suite 27NA)
  // and reserved directives are ignored (2LFX); any other
  // `%YAML` version is an error. Round 144: `%TAG` declares
  // a tag handle for the document.
  assert_eq(
    @moonmark.yaml_parse("%YAML 1.2\n---\na: 1\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))]))),
  )
  assert_eq(
    yaml_err_msg("%YAML 1.3\n---\na: 1\n"),
    "unsupported YAML version '1.3' (line 1, column 7)",
  )
  assert_eq(
    @moonmark.yaml_parse("%TAG ! tag:yaml.org,2002:\n---\na: !str 1\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("1"))]),
      ),
    ),
  )
}

///|
test "yaml: document markers now start a document (round 132)" {
  assert_eq(
    @moonmark.yaml_parse("---\na: 1\n"),
    Ok(@moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))]))),
  )
}

///|
test "yaml: nested sequence on the same line is a nested sequence (round 136)" {
  // A nested sequence may start on a dash line (`- - a`).
  assert_eq(
    @moonmark.yaml_parse("- - a\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([@moonmark.JsonValue::String("a")]),
      ]),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("- - a\n- b\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([@moonmark.JsonValue::String("a")]),
        @moonmark.JsonValue::String("b"),
      ]),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse("- - a\n - b\n"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::String("a"),
          @moonmark.JsonValue::String("b"),
        ]),
      ]),
    ),
  )
}

///|
test "yaml: invalid escape and trailing junk after a quoted scalar" {
  assert_eq(
    yaml_err_msg("a: \"\\q\"\n"),
    "invalid escape in double-quoted scalar (line 1, column 6)",
  )
  assert_eq(
    yaml_err_msg("a: 'x' junk\n"),
    "unexpected characters after quoted scalar (line 1, column 8)",
  )
}

///|
test "yaml: trailing content after a scalar document is rejected" {
  // A mapping entry line after a scalar document cannot fold
  // into the scalar, so it is trailing content. (A plain
  // continuation line would fold: `hello\nworld` is one
  // scalar, "hello world", since round 136.)
  assert_eq(
    yaml_err_msg("hello\nworld: 1\n"),
    "unexpected content after document (line 2, column 1)",
  )
}
