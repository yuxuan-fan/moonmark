///|
/// Tests for `%TAG` directives and tag-handle resolution
/// (`yaml.mbt`, round 144), following YAML 1.2 section
/// 6.8.2: `%TAG handle prefix` declares a handle for one
/// document; the primary handle `!` defaults to the prefix
/// `!` (local tags), the secondary handle `!!` defaults to
/// `tag:yaml.org,2002:`, and a named handle `!e!` must be
/// declared before use. These are this project's own tests
/// (the yaml-test-suite `%TAG` cases 5TYM, 6CK3, 6WLZ,
/// 9WXW, C4HZ, CC74, P76L, U3C3, Z9M4 were not fetched
/// verbatim, so they are not claimed as embedded; QLJ7 and
/// 9HCY are embedded in round143f / round143c).
///
/// Run `moon test` to execute.
fn t144_is_err(s : String) -> Bool {
  match @moonmark.yaml_parse(s) {
    Ok(_) => false
    Err(_) => true
  }
}

///|
fn t144_err_msg(s : String) -> String {
  match @moonmark.yaml_parse(s) {
    Ok(_) => ""
    Err(m) => m
  }
}

///|
test "yaml144: %TAG named handle resolves a custom tag" {
  // Spec example 6.8 shape: the handle expands to the
  // declared prefix; the node value is kept as parsed and
  // an explicitly tagged plain scalar keeps its text form.
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !e! tag:example.com,2000:app/\n---\na: !e!foo bar\nb: !e!num 42\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("bar")),
          ("b", @moonmark.JsonValue::String("42")),
        ]),
      ),
    ),
  )
  // A named handle can also point at the YAML core prefix,
  // which makes `!e!str` behave as `!!str`.
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !e! tag:yaml.org,2002:\n---\na: !e!str 42\nb: !e!int \"42\"\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          ("a", @moonmark.JsonValue::String("42")),
          ("b", @moonmark.JsonValue::Int(42L)),
        ]),
      ),
    ),
  )
}

///|
test "yaml144: %TAG secondary handle redefinition" {
  // Redefining `!!` moves `!!str` off the core prefix: it
  // becomes a custom tag, so the scalar keeps its text
  // form instead of the core `!!str` conversion (the two
  // agree here), and `!!int` no longer converts.
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !! tag:example.com,2000:app/\n---\na: !!int \"42\"\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("42"))]),
      ),
    ),
  )
  // Without the redefinition the same input converts.
  assert_eq(
    @moonmark.yaml_parse("a: !!int \"42\"\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::Int(42L))]),
      ),
    ),
  )
}

///|
test "yaml144: %TAG primary handle redefinition" {
  // `%TAG !` redefines the local-tag prefix; `!foo` then
  // expands to the declared URI. Pointing it at the core
  // prefix makes `!str` a core tag.
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG ! tag:yaml.org,2002:\n---\na: !int \"42\"\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::Int(42L))]),
      ),
    ),
  )
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG ! tag:example.com,2000:app/\n---\na: !foo bar\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
}

///|
test "yaml144: undefined named handle is an error" {
  assert_eq(
    t144_err_msg("a: !e!foo bar\n"),
    "undefined tag handle '!e!' (line 1, column 4)",
  )
  // A handle declared in one document does not carry into
  // the next (yaml-test-suite QLJ7 shape).
  assert_true(
    match
      @moonmark.yaml_parse_all(
        "%TAG !e! tag:example.com,2000:app/\n---\na: !e!foo bar\n---\nb: !e!foo baz\n",
      ) {
      Ok(_) => false
      Err(_) => true
    },
  )
}

///|
test "yaml144: duplicate %TAG handle is an error" {
  assert_eq(
    t144_err_msg(
      "%TAG !e! tag:example.com,2000:app/\n%TAG !e! tag:example.com,2000:other/\n---\na: 1\n",
    ),
    "duplicate %TAG handle '!e!' (line 2, column 6)",
  )
  assert_true(
    t144_is_err(
      "%TAG !! tag:example.com,2000:app/\n%TAG !! tag:yaml.org,2002:\n---\na: 1\n",
    ),
  )
  // The same handle in two different documents is fine.
  assert_eq(
    @moonmark.yaml_parse_all(
      "%TAG !e! tag:example.com,2000:app/\n---\na: !e!foo bar\n...\n%TAG !e! tag:example.com,2000:app/\n---\nb: !e!foo baz\n",
    ),
    Ok([
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("bar"))]),
      ),
      @moonmark.JsonValue::Object(
        Map([("b", @moonmark.JsonValue::String("baz"))]),
      ),
    ]),
  )
}

///|
test "yaml144: %TAG syntax errors" {
  // Missing prefix, invalid handle, junk after the prefix.
  assert_true(t144_is_err("%TAG !e!\n---\na: 1\n"))
  assert_true(t144_is_err("%TAG e! tag:example.com,2000:app/\n---\na: 1\n"))
  assert_true(
    t144_is_err("%TAG !e! tag:example.com,2000:app/ junk\n---\na: 1\n"),
  )
  // Directives must be followed by `---`: a `%TAG` line
  // after `---` is document content, and a bare directive
  // block with no marker is an error.
  assert_true(t144_is_err("%TAG !e! tag:example.com,2000:app/\na: 1\n"))
  assert_true(t144_is_err("---\n%TAG !e! tag:example.com,2000:app/\n"))
  // A comment may follow the prefix.
  assert_eq(
    @moonmark.yaml_parse(
      "%TAG !e! tag:example.com,2000:app/ # comment\n---\na: !e!foo bar\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
}

///|
test "yaml144: %TAG with %YAML and reserved directives together" {
  assert_eq(
    @moonmark.yaml_parse(
      "%YAML 1.2\n%TAG !e! tag:example.com,2000:app/\n%FOO bar\n---\na: !e!foo bar\n",
    ),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("bar"))]),
      ),
    ),
  )
}

///|
test "yaml144: YAML type tags binary, timestamp, set, omap, pairs" {
  // `!!binary` base64-decodes (whitespace ignored).
  assert_eq(
    @moonmark.yaml_parse("a: !!binary |\n  aGVs\n  bG8=\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([("a", @moonmark.JsonValue::String("hello"))]),
      ),
    ),
  )
  assert_true(t144_is_err("a: !!binary not!base64\n"))
  // `!!set` requires a mapping, `!!omap` / `!!pairs` a
  // sequence.
  assert_true(t144_is_err("a: !!set [x]\n"))
  assert_eq(
    @moonmark.yaml_parse("a: !!omap [{x: 1}, {y: 2}]\n"),
    Ok(
      @moonmark.JsonValue::Object(
        Map([
          (
            "a",
            @moonmark.JsonValue::Array([
              @moonmark.JsonValue::Object(
                Map([("x", @moonmark.JsonValue::Int(1L))]),
              ),
              @moonmark.JsonValue::Object(
                Map([("y", @moonmark.JsonValue::Int(2L))]),
              ),
            ]),
          ),
        ]),
      ),
    ),
  )
  assert_true(t144_is_err("a: !!pairs {x: 1}\n"))
}
