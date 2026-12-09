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
  match json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

fn json_is_err(s : String) -> Bool {
  !json_is_ok(s)
}

test "json: parse null, booleans and integers" {
  assert_eq(json_parse("null"), Ok(JsonValue::Null))
  assert_eq(json_parse("true"), Ok(JsonValue::Bool(true)))
  assert_eq(json_parse("false"), Ok(JsonValue::Bool(false)))
  assert_eq(json_parse("0"), Ok(JsonValue::Int(0L)))
  assert_eq(json_parse("-42"), Ok(JsonValue::Int(-42L)))
  assert_eq(json_parse("9223372036854775807"), Ok(JsonValue::Int(9223372036854775807L)))
  assert_eq(json_parse("  7  "), Ok(JsonValue::Int(7L)))
}

test "json: parse floats" {
  assert_eq(json_parse("1.5"), Ok(JsonValue::Float(1.5)))
  assert_eq(json_parse("-0.25"), Ok(JsonValue::Float(-0.25)))
  assert_eq(json_parse("1e3"), Ok(JsonValue::Float(1000.0)))
  assert_eq(json_parse("2.5E-2"), Ok(JsonValue::Float(0.025)))
  assert_eq(json_parse("0.1"), Ok(JsonValue::Float(0.1)))
}

test "json: integer too big for Int64 falls back to Float" {
  // 2^63: one more than Int64 max.
  assert_eq(
    json_parse("9223372036854775808"),
    Ok(JsonValue::Float(9223372036854775808.0)),
  )
  assert_eq(
    json_parse("-9223372036854775809"),
    Ok(JsonValue::Float(-9223372036854775809.0)),
  )
}

test "json: huge exponent becomes infinity, not an error" {
  assert_eq(json_parse("1e400"), Ok(JsonValue::Float(1.0 / 0.0)))
  assert_eq(json_parse("-1e400"), Ok(JsonValue::Float(-1.0 / 0.0)))
  assert_eq(json_parse("1e-400"), Ok(JsonValue::Float(0.0)))
}

test "json: parse strings and escapes" {
  assert_eq(json_parse("\"\""), Ok(JsonValue::String("")))
  assert_eq(json_parse("\"hello\""), Ok(JsonValue::String("hello")))
  assert_eq(
    json_parse("\"a\\nb\\t\\\"q\\\"\\\\\\/\""),
    Ok(JsonValue::String("a\nb\t\"q\"\\/")),
  )
  assert_eq(json_parse("\"\\u0041\\u00e9\""), Ok(JsonValue::String("Aé")))
  // Surrogate pair: U+1F600 grinning face.
  assert_eq(json_parse("\"\\uD83D\\uDE00\""), Ok(JsonValue::String("😀")))
  // DEL and slash escapes.
  assert_eq(json_parse("\"\\u007f\""), Ok(JsonValue::String("\u{7F}")))
}

test "json: lone surrogates are rejected" {
  assert_true(json_is_err("\"\\uD83D\""))
  assert_true(json_is_err("\"\\uD83D\\u0041\""))
  assert_true(json_is_err("\"\\uDE00\""))
  assert_true(json_is_err("\"\\uD83D\\uD83D\\uDE00\""))
}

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

test "json: parse arrays" {
  assert_eq(json_parse("[]"), Ok(JsonValue::Array([])))
  assert_eq(
    json_parse("[1, \"two\", true, null]"),
    Ok(
      JsonValue::Array([
        JsonValue::Int(1L),
        JsonValue::String("two"),
        JsonValue::Bool(true),
        JsonValue::Null,
      ]),
    ),
  )
  assert_eq(
    json_parse("[[1, 2], [3]]"),
    Ok(
      JsonValue::Array([
        JsonValue::Array([JsonValue::Int(1L), JsonValue::Int(2L)]),
        JsonValue::Array([JsonValue::Int(3L)]),
      ]),
    ),
  )
  assert_true(json_is_err("[1,]"))
  assert_true(json_is_err("[1 2]"))
  assert_true(json_is_err("["))
  assert_true(json_is_err("[1,"))
}

test "json: parse objects" {
  assert_eq(json_parse("{}"), Ok(JsonValue::Object(Map([]))))
  let v = json_parse("{\"a\": 1, \"b\": [true]}").unwrap()
  match v {
    JsonValue::Object(m) => {
      assert_eq(m.get("a"), Some(JsonValue::Int(1L)))
      assert_eq(
        m.get("b"),
        Some(JsonValue::Array([JsonValue::Bool(true)])),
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

test "json: duplicate keys keep the last value" {
  let v = json_parse("{\"a\": 1, \"a\": 2}").unwrap()
  match v {
    JsonValue::Object(m) => assert_eq(m.get("a"), Some(JsonValue::Int(2L)))
    _ => assert_true(false)
  }
}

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

test "json: whitespace rules" {
  // Only space/tab/LF/CR count as whitespace.
  assert_true(json_is_ok(" \t\r\n[1]\n"))
  assert_true(json_is_err("\u{B}[1]"))
  assert_true(json_is_err("\u{C}[1]"))
  assert_true(json_is_err("[1,\u{B}2]"))
}

test "json: serialise scalars" {
  assert_eq(json_serialize(JsonValue::Null), "null")
  assert_eq(json_serialize(JsonValue::Bool(true)), "true")
  assert_eq(json_serialize(JsonValue::Bool(false)), "false")
  assert_eq(json_serialize(JsonValue::Int(-7L)), "-7")
  assert_eq(json_serialize(JsonValue::Float(1.5)), "1.5")
  assert_eq(json_serialize(JsonValue::Float(1.0)), "1.0")
  assert_eq(json_serialize(JsonValue::Float(-0.0)), "-0.0")
  assert_eq(json_serialize(JsonValue::Float(1.0 / 0.0)), "null")
  assert_eq(json_serialize(JsonValue::Float(0.0 / 0.0)), "null")
  assert_eq(json_serialize(JsonValue::String("a\"b")), "\"a\\\"b\"")
}

test "json: serialise objects with sorted keys" {
  assert_eq(
    json_serialize(
      JsonValue::Object(
        Map([
          ("b", JsonValue::Int(2L)),
          ("a", JsonValue::Int(1L)),
          ("c", JsonValue::Array([])),
        ]),
      ),
    ),
    "{\"a\":1,\"b\":2,\"c\":[]}",
  )
  assert_eq(
    json_serialize(JsonValue::Array([JsonValue::Null, JsonValue::String("x")])),
    "[null,\"x\"]",
  )
}

test "json: serialise escapes control characters" {
  assert_eq(
    json_serialize(JsonValue::String("a\nb\t\"q\"")),
    "\"a\\nb\\t\\\"q\\\"\"",
  )
}

test "json: round-trip parse, serialise, re-parse" {
  let docs = [
    "{\"a\": [1, 2.5, \"x\", true, null]}",
    "[{\"k\": \"v\"}, [], {}, 0, -0.5e10]",
    "\"\\uD83D\\uDE00\"",
    "{\"deep\": {\"deeper\": [1, {\"x\": \"y\"}]}}",
    "[[[[\"nested\"]]]]",
  ]
  for doc in docs {
    let v = json_parse(doc).unwrap()
    let s = json_serialize(v)
    let v2 = json_parse(s).unwrap()
    assert_true(json_equal(v, v2))
  }
}

test "json: json_equal compares numbers across Int/Float" {
  assert_true(json_equal(JsonValue::Int(1L), JsonValue::Float(1.0)))
  assert_true(!json_equal(JsonValue::Int(1L), JsonValue::Float(1.5)))
  assert_true(json_equal(JsonValue::String("a"), JsonValue::String("a")))
  assert_true(
    !json_equal(JsonValue::Array([JsonValue::Int(1L)]), JsonValue::Array([])),
  )
  assert_true(
    json_equal(
      JsonValue::Object(Map([("a", JsonValue::Int(1L))])),
      JsonValue::Object(Map([("a", JsonValue::Float(1.0))])),
    ),
  )
}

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

test "json: unicode strings round-trip" {
  let v = json_parse("\"héllo 🌍\"").unwrap()
  assert_eq(json_serialize(v), "\"héllo 🌍\"")
  assert_true(json_is_ok("\"\\u0000\""))
  assert_true(json_is_ok("\"\\u001f\""))
}

test "json: BOM is rejected" {
  assert_true(json_is_err("\u{FEFF}{}"))
  assert_true(json_is_err("\u{FEFF}[]"))
}

test "json: bench helper runs without error" {
  let ms = bench_json_parse_ms("{\"a\": [1, 2, 3]}", 10)
  assert_true(ms >= 0.0)
  println("bench: JSON parse of 17 bytes took " + ms.to_string() + " ms for 10 parses")
}
