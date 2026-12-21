///|
/// Tests: the single-pass JSON serialiser
/// (`json_write_value` / `json_write_escaped_string` in
/// `json.mbt`), plus parse/serialise round-trips and
/// JSON<->TOML conversion through the new serialiser.
///
/// These lock the exact output spelling of the new writer:
/// short escape forms, lowercase `\u00xx` for other
/// controls, unicode passed through unescaped, keys sorted
/// lexicographically at every level, `Int`/`Float` spelling
/// kept distinct. Run `moon test` to execute.
fn json_serializer_ser(s : String) -> String {
  @moonmark.json_serialize(@moonmark.json_parse(s).unwrap())
}

///|
fn json_serializer_prefix(s : String, n : Int32) -> String {
  let chars = s.to_array()
  let out = []
  let mut i = 0
  while i < n && i < chars.length() {
    out.push(chars[i])
    i += 1
  }
  String::from_array(out)
}

///|
fn json_serializer_nested_arrays(depth : Int32) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < depth {
    sb.write_string("[")
    i += 1
  }
  sb.write_string("1")
  i = 0
  while i < depth {
    sb.write_string("]")
    i += 1
  }
  sb.to_string()
}

///|
test "r15: serialise escapes all short-form control characters" {
  assert_eq(json_serializer_ser("\"\\b\\f\\n\\r\\t\""), "\"\\b\\f\\n\\r\\t\"")
}

///|
test "r15: serialise escapes NUL and other controls as lowercase hex" {
  assert_eq(json_serializer_ser("\"\\u0000\""), "\"\\u0000\"")
  assert_eq(json_serializer_ser("\"\\u0001\""), "\"\\u0001\"")
  assert_eq(json_serializer_ser("\"\\u001f\""), "\"\\u001f\"")
  assert_eq(json_serializer_ser("\"a\\u000b\\u0007b\""), "\"a\\u000b\\u0007b\"")
}

///|
test "r15: serialise escapes quote and backslash, leaves slash alone" {
  assert_eq(json_serializer_ser("\"\\\"\\\\/\""), "\"\\\"\\\\/\"")
  assert_eq(json_serializer_ser("\"a/b\""), "\"a/b\"")
}

///|
test "r15: serialise passes unicode through unescaped" {
  assert_eq(json_serializer_ser("\"é€𝄞\""), "\"é€𝄞\"")
  assert_eq(json_serializer_ser("\"中文测试\""), "\"中文测试\"")
  assert_eq(json_serializer_ser("\"\\u00e9\""), "\"é\"")
}

///|
test "r15: serialise empty string and empty containers" {
  assert_eq(json_serializer_ser("\"\""), "\"\"")
  assert_eq(json_serializer_ser("[]"), "[]")
  assert_eq(json_serializer_ser("{}"), "{}")
  assert_eq(json_serializer_ser("[\"\", [], {}]"), "[\"\",[],{}]")
}

///|
test "r15: serialise sorts object keys lexicographically" {
  assert_eq(json_serializer_ser("{\"b\": 1, \"a\": 2}"), "{\"a\":2,\"b\":1}")
  assert_eq(
    json_serializer_ser("{\"b\": 1, \"ab\": 2, \"a\": 3, \"aa\": 4}"),
    "{\"a\":3,\"aa\":4,\"ab\":2,\"b\":1}",
  )
  assert_eq(
    json_serializer_ser("{\"z\": 1, \"A\": 2, \"a\": 3}"),
    "{\"A\":2,\"a\":3,\"z\":1}",
  )
}

///|
test "r15: serialise sorts keys at every nesting level" {
  assert_eq(
    json_serializer_ser(
      "{\"z\": {\"y\": 1, \"x\": 2}, \"a\": [{\"d\": 1, \"c\": 2}]}",
    ),
    "{\"a\":[{\"c\":2,\"d\":1}],\"z\":{\"x\":2,\"y\":1}}",
  )
}

///|
test "r15: serialise keeps Int and Float spelling distinct" {
  assert_eq(json_serializer_ser("1"), "1")
  assert_eq(json_serializer_ser("1.0"), "1.0")
  assert_eq(json_serializer_ser("-0"), "0")
  assert_eq(json_serializer_ser("-0.0"), "-0.0")
  assert_eq(json_serializer_ser("1E+2"), "100.0")
  assert_eq(json_serializer_ser("0.5"), "0.5")
  assert_eq(json_serializer_ser("-9223372036854775808"), "-9223372036854775808")
  assert_eq(json_serializer_ser("9223372036854775807"), "9223372036854775807")
}

///|
test "r15: serialise spells non-finite floats as null" {
  assert_eq(json_serializer_ser("1e999"), "null")
  assert_eq(json_serializer_ser("-1e999"), "null")
  assert_eq(json_serializer_ser("[1e999, 2]"), "[null,2]")
}

///|
test "r15: serialise is deterministic across repeated calls" {
  let doc = "{\"z\": [3, 1, 2], \"a\": {\"m\": \"x\", \"b\": true}}"
  let v = @moonmark.json_parse(doc).unwrap()
  assert_eq(@moonmark.json_serialize(v), @moonmark.json_serialize(v))
  assert_eq(
    @moonmark.json_serialize(v),
    "{\"a\":{\"b\":true,\"m\":\"x\"},\"z\":[3,1,2]}",
  )
}

///|
test "r15: serialise duplicate keys keep the last value" {
  assert_eq(json_serializer_ser("{\"a\": 1, \"a\": 2}"), "{\"a\":2}")
}

///|
test "r15: serialise mixed-type arrays preserve order" {
  assert_eq(
    json_serializer_ser("[null, true, 1, 1.5, \"x\", [1], {\"k\": 1}]"),
    "[null,true,1,1.5,\"x\",[1],{\"k\":1}]",
  )
}

///|
test "r15: serialise deeply nested arrays round-trips" {
  let doc = json_serializer_nested_arrays(200)
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_eq(s, doc)
}

///|
test "r15: serialise 1000-key object sorts and round-trips" {
  let sb = StringBuilder()
  sb.write_string("{")
  let mut i = 999
  while i >= 0 {
    if i < 999 {
      sb.write_string(", ")
    }
    let key = if i < 10 {
      "k000" + i.to_string()
    } else if i < 100 {
      "k00" + i.to_string()
    } else {
      "k0" + i.to_string()
    }
    sb.write_string("\"" + key + "\": " + i.to_string())
    i -= 1
  }
  sb.write_string("}")
  let doc = sb.to_string()
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_eq(json_serializer_prefix(s, 12), "{\"k0000\":0,\"")
  assert_true(s.contains("\"k0999\":999"))
  assert_true(@moonmark.json_equal(@moonmark.json_parse(s).unwrap(), v))
}

///|
test "r15: serialise long plain string round-trips" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 5000 {
    sb.write_string("ab")
    i += 1
  }
  let inner = sb.to_string()
  let doc = "\"" + inner + "\""
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_eq(s.length(), 10002)
  assert_eq(s, doc)
}

///|
test "r15: serialise string of only escapes round-trips" {
  let doc = "\"\\\"\\\\\\/\\b\\f\\n\\r\\t\\u0041\""
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_true(@moonmark.json_equal(@moonmark.json_parse(s).unwrap(), v))
  assert_eq(s, "\"\\\"\\\\/\\b\\f\\n\\r\\tA\"")
}

///|
test "r15: round-trip object with every JSON value kind" {
  let doc = "{\"n\": null, \"b\": true, \"i\": -7, \"f\": 2.5, \"s\": \"x\", \"a\": [1, \"y\"], \"o\": {\"k\": false}}"
  let v = @moonmark.json_parse(doc).unwrap()
  let v2 = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
  assert_true(@moonmark.json_equal(v, v2))
}

///|
test "r15: round-trip nested arrays with mixed content" {
  let doc = "[[1, [2, [3, [4, [5]]]]], \"a\", {\"b\": [true, null]}]"
  let v = @moonmark.json_parse(doc).unwrap()
  let v2 = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
  assert_true(@moonmark.json_equal(v, v2))
}

///|
test "r15: round-trip number table" {
  let docs = [
    "0", "-0", "1e-10", "123456789012345678", "3.141592653589793", "1.0e+28", "-1.0e+28",
    "0.1", "100", "1e3",
  ]
  for doc in docs {
    let v = @moonmark.json_parse(doc).unwrap()
    let v2 = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
    assert_true(@moonmark.json_equal(v, v2))
  }
}

///|
test "r15: round-trip unicode strings" {
  let docs = [
    "\"中文\"", "\"😀\"", "\"é\"", "\"€𝄞\"", "\"\\u00e9\\u4e2d\"",
  ]
  for doc in docs {
    let v = @moonmark.json_parse(doc).unwrap()
    let v2 = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
    assert_true(@moonmark.json_equal(v, v2))
  }
}

///|
test "r15: round-trip 100 generated objects" {
  let mut i = 0
  while i < 100 {
    let doc = "{\"n\": " +
      i.to_string() +
      ", \"s\": \"v" +
      i.to_string() +
      "\", \"arr\": [" +
      i.to_string() +
      ", 1.5, true, null]}"
    let v = @moonmark.json_parse(doc).unwrap()
    let v2 = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
    assert_true(@moonmark.json_equal(v, v2))
    i += 1
  }
}

///|
test "r15: round-trip float exponent spellings stay Float" {
  let docs = ["1e-7", "1.5e10", "2.5E-2", "0.000001"]
  for doc in docs {
    let v = @moonmark.json_parse(doc).unwrap()
    match v {
      @moonmark.JsonValue::Float(_) => ()
      _ => assert_true(false)
    }
    let v2 = @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap()
    match v2 {
      @moonmark.JsonValue::Float(_) => ()
      _ => assert_true(false)
    }
    assert_true(@moonmark.json_equal(v, v2))
  }
}

///|
test "r15: parse 500-deep nested arrays is ok" {
  let doc = json_serializer_nested_arrays(500)
  match @moonmark.json_parse(doc) {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
}

///|
test "r15: parse 1001-deep nested arrays is rejected" {
  let doc = json_serializer_nested_arrays(1001)
  match @moonmark.json_parse(doc) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse NUL key round-trips through serialise" {
  let v = @moonmark.json_parse("{\"\\u0000\": 1}").unwrap()
  let s = @moonmark.json_serialize(v)
  assert_eq(s, "{\"\\u0000\":1}")
  let v2 = @moonmark.json_parse(s).unwrap()
  assert_true(@moonmark.json_equal(v, v2))
}

///|
test "r15: parse exact small values" {
  assert_eq(
    @moonmark.json_parse("[true, false, null]"),
    Ok(
      @moonmark.JsonValue::Array([
        @moonmark.JsonValue::Bool(true),
        @moonmark.JsonValue::Bool(false),
        @moonmark.JsonValue::Null,
      ]),
    ),
  )
  assert_eq(@moonmark.json_parse("  7  "), Ok(@moonmark.JsonValue::Int(7L)))
}

///|
test "r15: parse rejects trailing comma in object" {
  match @moonmark.json_parse("{\"a\": 1,}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse rejects single-quoted strings" {
  match @moonmark.json_parse("{'a': 1}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("'hello'") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse rejects unquoted keys" {
  match @moonmark.json_parse("{a: 1}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse rejects bad numbers" {
  let bad = [
    "01", "+1", ".5", "1.", "1e", "0x10", "NaN", "Infinity", "--1", "1..2",
  ]
  for doc in bad {
    match @moonmark.json_parse(doc) {
      Err(_) => ()
      Ok(_) => assert_true(false)
    }
  }
}

///|
test "r15: parse rejects comments" {
  match @moonmark.json_parse("// comment\n{}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("/* comment */ {}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse accepts all four JSON whitespaces" {
  assert_eq(
    @moonmark.json_parse(" \t\n\r 42 \t\n\r "),
    Ok(@moonmark.JsonValue::Int(42L)),
  )
}

///|
test "r15: parse rejects raw control character in string" {
  match @moonmark.json_parse("\"a\u{1}b\"") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("\"a\u{1F}b\"") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse rejects incomplete literals" {
  let bad = ["tru", "fals", "nul", "nulll", "truex", "nulL"]
  for doc in bad {
    match @moonmark.json_parse(doc) {
      Err(_) => ()
      Ok(_) => assert_true(false)
    }
  }
}

///|
test "r15: parse rejects trailing content after top-level value" {
  let bad = ["{} {}", "[] []", "1 2", "\"a\" \"b\"", "true false", "null null"]
  for doc in bad {
    match @moonmark.json_parse(doc) {
      Err(_) => ()
      Ok(_) => assert_true(false)
    }
  }
}

///|
test "r15: parse empty input and whitespace-only input are errors" {
  match @moonmark.json_parse("") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("   ") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: toml_to_json_text sorts keys" {
  assert_eq(
    @moonmark.toml_to_json_text("b = 1\na = 2\n", @moonmark.TomlVersion::V10),
    Ok("{\"a\":2,\"b\":1}"),
  )
}

///|
test "r15: toml_to_json_text nested table" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "[t]\nb = 1\na = \"x\"\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"t\":{\"a\":\"x\",\"b\":1}}"),
  )
}

///|
test "r15: toml_to_json_text datetime becomes string" {
  assert_eq(
    @moonmark.toml_to_json_text("d = 1979-05-27\n", @moonmark.TomlVersion::V10),
    Ok("{\"d\":\"1979-05-27\"}"),
  )
}

///|
test "r15: toml_to_json_text array of tables" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "[[p]]\nname = \"a\"\n[[p]]\nname = \"b\"\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"p\":[{\"name\":\"a\"},{\"name\":\"b\"}]}"),
  )
}

///|
test "r15: json_to_toml_text then toml_to_json_text round-trips" {
  let json = "{\"a\": 1, \"b\": [true, \"x\"], \"c\": {\"d\": 2.5}}"
  let toml = @moonmark.json_to_toml_text(json).unwrap()
  let back = @moonmark.toml_to_json_text(toml, @moonmark.TomlVersion::V10).unwrap()
  assert_eq(back, "{\"a\":1,\"b\":[true,\"x\"],\"c\":{\"d\":2.5}}")
}

///|
test "r15: json_to_toml_text rejects null naming the path" {
  match @moonmark.json_to_toml_text("{\"a\": {\"b\": null}}") {
    Err(msg) => assert_true(msg.contains("a.b"))
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_to_toml_text("{\"a\": [1, null]}") {
    Err(msg) => assert_true(msg.contains("a[1]"))
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: toml_to_json_text rejects inf float" {
  match @moonmark.toml_to_json_text("x = inf\n", @moonmark.TomlVersion::V10) {
    Err(msg) => assert_true(msg.contains("inf"))
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: toml_to_json_text unicode keys survive" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "\"键\" = \"值\"\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"键\":\"值\"}"),
  )
}

///|
test "r15: serialise MB document output is complete and re-parses" {
  let sb = StringBuilder()
  sb.write_string("{\"items\": [")
  let mut i = 0
  while i < 20000 {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(
      "{\"id\": " +
      i.to_string() +
      ", \"name\": \"item " +
      i.to_string() +
      "\", \"score\": 1.5, \"ok\": true, \"tags\": [\"a\", \"b\"]}",
    )
    i += 1
  }
  sb.write_string("], \"total\": 20000}")
  let doc = sb.to_string()
  assert_true(doc.length() > 1000000)
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_true(s.length() > 1000000)
  assert_true(s.contains("\"id\":19999"))
  assert_true(@moonmark.json_equal(@moonmark.json_parse(s).unwrap(), v))
}

///|
test "r15: serialise string with every escape round-trips" {
  let doc = "\"\\\"\\\\\\/\\b\\f\\n\\r\\t\\u0041\\u00e9\""
  let v = @moonmark.json_parse(doc).unwrap()
  let s = @moonmark.json_serialize(v)
  assert_true(@moonmark.json_equal(@moonmark.json_parse(s).unwrap(), v))
}

///|
test "r15: parse object with whitespace-only body" {
  assert_eq(
    @moonmark.json_parse("{ \n\t }"),
    Ok(@moonmark.JsonValue::Object(Map([]))),
  )
}

///|
test "r15: parse rejects vertical tab and form feed as whitespace" {
  match @moonmark.json_parse("\u{B}{}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("\u{C}{}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: parse rejects BOM at the start" {
  match @moonmark.json_parse("\u{FEFF}{}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "r15: serialise preserves int64 extremes" {
  assert_eq(json_serializer_ser("-9223372036854775808"), "-9223372036854775808")
  assert_eq(json_serializer_ser("9223372036854775807"), "9223372036854775807")
  assert_eq(
    json_serializer_ser("[-9223372036854775808, 9223372036854775807]"),
    "[-9223372036854775808,9223372036854775807]",
  )
}

///|
test "r15: json_equal ignores object key order" {
  let a = @moonmark.json_parse("{\"a\": 1, \"b\": 2}").unwrap()
  let b = @moonmark.json_parse("{\"b\": 2, \"a\": 1}").unwrap()
  assert_true(@moonmark.json_equal(a, b))
  assert_eq(@moonmark.json_serialize(a), @moonmark.json_serialize(b))
}

///|
test "r15: json_equal distinguishes array order" {
  let a = @moonmark.json_parse("[1, 2]").unwrap()
  let b = @moonmark.json_parse("[2, 1]").unwrap()
  assert_true(!@moonmark.json_equal(a, b))
}

///|
test "r15: parse number with capital E and plus exponent" {
  assert_eq(@moonmark.json_parse("1E+2"), Ok(@moonmark.JsonValue::Float(100.0)))
  assert_eq(
    @moonmark.json_parse("[0e+1]"),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::Float(0.0)])),
  )
}

///|
test "r15: parse lonely top-level values" {
  assert_eq(@moonmark.json_parse("true"), Ok(@moonmark.JsonValue::Bool(true)))
  assert_eq(@moonmark.json_parse("\"x\""), Ok(@moonmark.JsonValue::String("x")))
  assert_eq(@moonmark.json_parse("[]"), Ok(@moonmark.JsonValue::Array([])))
  assert_eq(
    @moonmark.json_parse("{}"),
    Ok(@moonmark.JsonValue::Object(Map([]))),
  )
}
