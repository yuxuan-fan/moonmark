///|
/// Tests for the JSON parser (`json.mbt`).
///
/// Two layers: focused unit tests for the public API and the
/// tricky corners (surrogate pairs, lone surrogates, number
/// grammar, depth limit, duplicate keys, serialiser spelling),
/// and a conformance layer that runs every embedded
/// JSONTestSuite `test_parsing` case (`json_spec_data.mbt`)
/// and checks `y_*` files parse and `n_*` files fail (see
/// `json_spec_wbtest.mbt`).
///
/// Run `moon test` to execute.
fn json_is_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn json_is_err(s : String) -> Bool {
  !json_is_ok(s)
}

///|
test "json: parse null, booleans and integers" {
  assert_eq(@moonmark.json_parse("null"), Ok(@moonmark.JsonValue::Null))
  assert_eq(@moonmark.json_parse("true"), Ok(@moonmark.JsonValue::Bool(true)))
  assert_eq(@moonmark.json_parse("false"), Ok(@moonmark.JsonValue::Bool(false)))
  assert_eq(@moonmark.json_parse("0"), Ok(@moonmark.JsonValue::Int(0L)))
  assert_eq(@moonmark.json_parse("-42"), Ok(@moonmark.JsonValue::Int(-42L)))
  assert_eq(
    @moonmark.json_parse("9223372036854775807"),
    Ok(@moonmark.JsonValue::Int(9223372036854775807L)),
  )
  assert_eq(@moonmark.json_parse("  7  "), Ok(@moonmark.JsonValue::Int(7L)))
}

///|
test "json: parse floats" {
  assert_eq(@moonmark.json_parse("1.5"), Ok(@moonmark.JsonValue::Float(1.5)))
  assert_eq(
    @moonmark.json_parse("-0.25"),
    Ok(@moonmark.JsonValue::Float(-0.25)),
  )
  assert_eq(@moonmark.json_parse("1e3"), Ok(@moonmark.JsonValue::Float(1000.0)))
  assert_eq(
    @moonmark.json_parse("2.5E-2"),
    Ok(@moonmark.JsonValue::Float(0.025)),
  )
  assert_eq(@moonmark.json_parse("0.1"), Ok(@moonmark.JsonValue::Float(0.1)))
}

///|
test "json: integer too big for Int64 falls back to Float" {
  // 2^63: one more than Int64 max.
  assert_eq(
    @moonmark.json_parse("9223372036854775808"),
    Ok(@moonmark.JsonValue::Float(9223372036854775808.0)),
  )
  assert_eq(
    @moonmark.json_parse("-9223372036854775809"),
    Ok(@moonmark.JsonValue::Float(-9223372036854775809.0)),
  )
}

///|
test "json: huge exponent becomes infinity, not an error" {
  assert_eq(
    @moonmark.json_parse("1e400"),
    Ok(@moonmark.JsonValue::Float(1.0 / 0.0)),
  )
  assert_eq(
    @moonmark.json_parse("-1e400"),
    Ok(@moonmark.JsonValue::Float(-1.0 / 0.0)),
  )
  assert_eq(@moonmark.json_parse("1e-400"), Ok(@moonmark.JsonValue::Float(0.0)))
}

///|
test "json: parse strings and escapes" {
  assert_eq(@moonmark.json_parse("\"\""), Ok(@moonmark.JsonValue::String("")))
  assert_eq(
    @moonmark.json_parse("\"hello\""),
    Ok(@moonmark.JsonValue::String("hello")),
  )
  assert_eq(
    @moonmark.json_parse("\"a\\nb\\t\\\"q\\\"\\\\\\/\""),
    Ok(@moonmark.JsonValue::String("a\nb\t\"q\"\\/")),
  )
  assert_eq(
    @moonmark.json_parse("\"\\u0041\\u00e9\""),
    Ok(@moonmark.JsonValue::String("Aé")),
  )
  // Surrogate pair: U+1F600 grinning face.
  assert_eq(
    @moonmark.json_parse("\"\\uD83D\\uDE00\""),
    Ok(@moonmark.JsonValue::String("😀")),
  )
  // DEL and slash escapes.
  assert_eq(
    @moonmark.json_parse("\"\\u007f\""),
    Ok(@moonmark.JsonValue::String("\u{7F}")),
  )
}

///|
test "json: lone surrogates are rejected" {
  assert_true(json_is_err("\"\\uD83D\""))
  assert_true(json_is_err("\"\\uD83D\\u0041\""))
  assert_true(json_is_err("\"\\uDE00\""))
  assert_true(json_is_err("\"\\uD83D\\uD83D\\uDE00\""))
}

///|
test "json: invalid escapes and control characters are rejected" {
  assert_true(json_is_err("\"\\x\""))
  assert_true(json_is_err("\"\\u00\""))
  assert_true(json_is_err("\"\\u00g1\""))
  assert_true(json_is_err("\"\\uD800\\uD800\""))
  // Unescaped newline / tab inside a string.
  assert_true(json_is_err("\"a\nb\""))
  assert_true(json_is_err("\"a\tb\""))
  assert_true(json_is_err("\"unterminated"))
}

///|
test "json: parse arrays" {
  assert_eq(@moonmark.json_parse("[]"), Ok(@moonmark.JsonValue::Array([])))
  assert_eq(
    @moonmark.json_parse("[1, \"two\", true, null]"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Int(1L),
        @moonmark.JsonValue::String("two"),
        @moonmark.JsonValue::Bool(true),
        @moonmark.JsonValue::Null,
      ]),
    ),
  )
  assert_eq(
    @moonmark.json_parse("[[1, 2], [3]]"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Array([
          @moonmark.JsonValue::Int(1L),
          @moonmark.JsonValue::Int(2L),
        ]),
        @moonmark.JsonValue::Array([@moonmark.JsonValue::Int(3L)]),
      ]),
    ),
  )
  assert_true(json_is_err("[1,]"))
  assert_true(json_is_err("[1 2]"))
  assert_true(json_is_err("["))
  assert_true(json_is_err("[1,"))
}

///|
test "json: parse objects" {
  assert_eq(
    @moonmark.json_parse("{}"),
    Ok(@moonmark.JsonValue::Object(Map([]))),
  )
  let v = @moonmark.json_parse("{\"a\": 1, \"b\": [true]}").unwrap()
  match v {
    @moonmark.JsonValue::Object(m) => {
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::Int(1L)))
      assert_eq(
        m.get("b"),
        Some(@moonmark.JsonValue::Array([@moonmark.JsonValue::Bool(true)])),
      )
    }
    _ => assert_true(false)
  }
  assert_true(json_is_err("{\"a\":}"))
  assert_true(json_is_err("{\"a\"}"))
  assert_true(json_is_err("{a: 1}"))
  assert_true(json_is_err("{\"a\": 1,}"))
  assert_true(json_is_err("{\"a\": 1 \"b\": 2}"))
  assert_true(json_is_err("{'a': 1}"))
}

///|
test "json: duplicate keys keep the last value" {
  let v = @moonmark.json_parse("{\"a\": 1, \"a\": 2}").unwrap()
  match v {
    @moonmark.JsonValue::Object(m) =>
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::Int(2L)))
    _ => assert_true(false)
  }
}

///|
test "json: number grammar is strict" {
  assert_true(json_is_err("01"))
  assert_true(json_is_err("-01"))
  assert_true(json_is_err("+1"))
  assert_true(json_is_err(".5"))
  assert_true(json_is_err("1."))
  assert_true(json_is_err("1e"))
  assert_true(json_is_err("1e+"))
  assert_true(json_is_err("0x10"))
  assert_true(json_is_err("NaN"))
  assert_true(json_is_err("Infinity"))
  assert_true(json_is_err("-Infinity"))
  assert_true(json_is_err("1_000"))
  assert_true(json_is_err("--1"))
  assert_true(json_is_err("-"))
  assert_true(json_is_ok("0"))
  assert_true(json_is_ok("-0"))
  assert_true(json_is_ok("0e0"))
  assert_true(json_is_ok("123.456e-789"))
}

///|
test "json: top-level structure errors" {
  assert_true(json_is_err(""))
  assert_true(json_is_err("   "))
  assert_true(json_is_err("1 2"))
  assert_true(json_is_err("{} {}"))
  assert_true(json_is_err("{\"a\": 1} x"))
  assert_true(json_is_err("tru"))
  assert_true(json_is_err("nul"))
  assert_true(json_is_err("fals"))
  assert_true(json_is_err("True"))
  assert_true(json_is_err("Null"))
  assert_true(json_is_err("undefined"))
  assert_true(json_is_ok("[]"))
  assert_true(json_is_ok("\"x\""))
}

///|
test "json: whitespace rules" {
  // Only space/tab/LF/CR count as whitespace.
  assert_true(json_is_ok(" \t\r\n[1]\n"))
  assert_true(json_is_err("\u{B}[1]"))
  assert_true(json_is_err("\u{C}[1]"))
  assert_true(json_is_err("[1,\u{B}2]"))
}

///|
test "json: serialise scalars" {
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Null), "null")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Bool(true)), "true")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Bool(false)), "false")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Int(-7L)), "-7")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Float(1.5)), "1.5")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Float(1.0)), "1.0")
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Float(-0.0)), "-0.0")
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::Float(1.0 / 0.0)),
    "null",
  )
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::Float(0.0 / 0.0)),
    "null",
  )
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::String("a\"b")),
    "\"a\\\"b\"",
  )
}

///|
test "json: serialise objects with sorted keys" {
  assert_eq(
    @moonmark.json_serialize(
      @moonmark.JsonValue::Object(
        Map([
          ("b", @moonmark.JsonValue::Int(2L)),
          ("a", @moonmark.JsonValue::Int(1L)),
          ("c", @moonmark.JsonValue::Array([])),
        ]),
      ),
    ),
    "{\"a\":1,\"b\":2,\"c\":[]}",
  )
  assert_eq(
    @moonmark.json_serialize(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Null,
        @moonmark.JsonValue::String("x"),
      ]),
    ),
    "[null,\"x\"]",
  )
}

///|
test "json: serialise escapes control characters" {
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::String("a\nb\t\"q\"")),
    "\"a\\nb\\t\\\"q\\\"\"",
  )
}

///|
test "json: round-trip parse, serialise, re-parse" {
  let docs = [
    "{\"a\": [1, 2.5, \"x\", true, null]}", "[{\"k\": \"v\"}, [], {}, 0, -0.5e10]",
    "\"\\uD83D\\uDE00\"", "{\"deep\": {\"deeper\": [1, {\"x\": \"y\"}]}}", "[[[[\"nested\"]]]]",
  ]
  for doc in docs {
    let v = @moonmark.json_parse(doc).unwrap()
    let s = @moonmark.json_serialize(v)
    let v2 = @moonmark.json_parse(s).unwrap()
    assert_true(@moonmark.json_equal(v, v2))
  }
}

///|
test "json: @moonmark.json_equal compares numbers across Int/Float" {
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::Int(1L),
      @moonmark.JsonValue::Float(1.0),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::Int(1L),
      @moonmark.JsonValue::Float(1.5),
    ),
  )
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::String("a"),
      @moonmark.JsonValue::String("a"),
    ),
  )
  assert_true(
    !@moonmark.json_equal(
      @moonmark.JsonValue::Array([@moonmark.JsonValue::Int(1L)]),
      @moonmark.JsonValue::Array([]),
    ),
  )
  assert_true(
    @moonmark.json_equal(
      @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Int(1L))])),
      @moonmark.JsonValue::Object(Map([("a", @moonmark.JsonValue::Float(1.0))])),
    ),
  )
}

///|
test "json: deep nesting parses to 500, fails past 1000" {
  let mut doc500 = ""
  let mut i = 0
  while i < 500 {
    doc500 += "["
    i += 1
  }
  doc500 += "1"
  i = 0
  while i < 500 {
    doc500 += "]"
    i += 1
  }
  assert_true(json_is_ok(doc500))
  let mut doc1001 = ""
  i = 0
  while i < 1001 {
    doc1001 += "["
    i += 1
  }
  doc1001 += "1"
  i = 0
  while i < 1001 {
    doc1001 += "]"
    i += 1
  }
  assert_true(json_is_err(doc1001))
}

///|
test "json: unicode strings round-trip" {
  let v = @moonmark.json_parse("\"héllo 🌍\"").unwrap()
  assert_eq(@moonmark.json_serialize(v), "\"héllo 🌍\"")
  assert_true(json_is_ok("\"\\u0000\""))
  assert_true(json_is_ok("\"\\u001f\""))
}

///|
test "json: BOM is rejected" {
  assert_true(json_is_err("\u{FEFF}{}"))
  assert_true(json_is_err("\u{FEFF}[]"))
}

///|
test "json: bench helper runs without error" {
  let ms = @moonmark.bench_json_parse_ms("{\"a\": [1, 2, 3]}", 10)
  assert_true(ms >= 0.0)
  println(
    "bench: JSON parse of 17 bytes took " + ms.to_string() + " ms for 10 parses",
  )
}

///|
test "json: error messages carry line and column" {
  match @moonmark.json_parse("[1,\n2,\n@]") {
    Err(msg) => {
      assert_true(msg.contains("line 3"))
      assert_true(msg.contains("column"))
    }
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("") {
    Err(msg) => assert_true(msg.contains("line 1"))
    Ok(_) => assert_true(false)
  }
}

///|
test "json: nested duplicate keys keep the last value" {
  let v = @moonmark.json_parse("{\"o\": {\"a\": 1, \"a\": 2}, \"a\": 3}").unwrap()
  match v {
    @moonmark.JsonValue::Object(m) => {
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::Int(3L)))
      match m.get("o") {
        Some(@moonmark.JsonValue::Object(inner)) =>
          assert_eq(inner.get("a"), Some(@moonmark.JsonValue::Int(2L)))
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
}

///|
test "json: serialise empty containers" {
  assert_eq(
    @moonmark.json_serialize(@moonmark.JsonValue::Object(Map([]))),
    "{}",
  )
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Array([])), "[]")
  assert_eq(
    @moonmark.json_parse("{}").unwrap() |> @moonmark.json_serialize,
    "{}",
  )
}

///|
test "json: minus zero parses as Int 0" {
  assert_eq(@moonmark.json_parse("-0"), Ok(@moonmark.JsonValue::Int(0L)))
  assert_eq(@moonmark.json_serialize(@moonmark.JsonValue::Int(0L)), "0")
  assert_eq(@moonmark.json_parse("-0.0"), Ok(@moonmark.JsonValue::Float(-0.0)))
}

///|
test "json: whitespace-only containers parse" {
  assert_true(json_is_ok("[ ]"))
  assert_true(json_is_ok("{ }"))
  assert_true(json_is_ok("[\n  1,\n  2\n]"))
  assert_true(json_is_ok("{\n  \"a\" : 1\n}"))
}

///|
test "json: lonely top-level values" {
  assert_eq(@moonmark.json_parse("true"), Ok(@moonmark.JsonValue::Bool(true)))
  assert_eq(@moonmark.json_parse("123"), Ok(@moonmark.JsonValue::Int(123L)))
  assert_eq(
    @moonmark.json_parse("\"lonely\""),
    Ok(@moonmark.JsonValue::String("lonely")),
  )
  assert_eq(@moonmark.json_parse("  null  "), Ok(@moonmark.JsonValue::Null))
}

///|
test "json: float spellings" {
  assert_eq(@moonmark.json_parse("1e+2"), Ok(@moonmark.JsonValue::Float(100.0)))
  assert_eq(@moonmark.json_parse("1E2"), Ok(@moonmark.JsonValue::Float(100.0)))
  assert_eq(
    @moonmark.json_parse("0.5e-1"),
    Ok(@moonmark.JsonValue::Float(0.05)),
  )
  assert_eq(
    @moonmark.json_parse("1.0e+28"),
    Ok(@moonmark.JsonValue::Float(1.0e28)),
  )
  assert_eq(
    @moonmark.json_parse("-1.0e+28"),
    Ok(@moonmark.JsonValue::Float(-1.0e28)),
  )
}

///|
test "json: all escapes round-trip" {
  let doc = "\"\\\"\\\\\\/\\b\\f\\n\\r\\t\\u0041\""
  let v = @moonmark.json_parse(doc).unwrap()
  assert_eq(v, @moonmark.JsonValue::String("\"\\/\u{8}\u{C}\n\r\tA"))
  assert_true(
    @moonmark.json_equal(
      @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap(),
      v,
    ),
  )
}

///|
test "json: large mixed document round-trips" {
  let mut doc = "{\"items\": ["
  let mut i = 0
  while i < 100 {
    if i > 0 {
      doc += ","
    }
    doc += "{\"id\": " + i.to_string() + ", \"ok\": true}"
    i += 1
  }
  doc += "], \"total\": 100}"
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_true(@moonmark.json_equal(@moonmark.json_parse(s).unwrap(), v))
  let ms = @moonmark.bench_json_parse_ms(doc, 100)
  assert_true(ms >= 0.0)
  println(
    "bench: JSON parse of " +
    doc.length().to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 100 parses",
  )
}

///|
test "json: object key with escaped null parses" {
  let v = @moonmark.json_parse("{\"\\u0000\": 1}").unwrap()
  match v {
    @moonmark.JsonValue::Object(m) =>
      assert_eq(m.get("\u{0}"), Some(@moonmark.JsonValue::Int(1L)))
    _ => assert_true(false)
  }
}
