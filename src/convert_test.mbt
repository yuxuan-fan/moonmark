///|
/// Tests for JSON <-> TOML conversion (`convert.mbt`).
///
/// Two layers: focused unit tests for each direction and each
/// documented limit (null has no TOML spelling, non-finite
/// floats have no JSON spelling, datetimes become strings),
/// and round-trip tests — JSON -> TOML -> JSON and
/// TOML -> JSON -> TOML — that must reproduce the same value
/// (`json_equal` on the JSON side, `toml_table_to_json` on the
/// TOML side).
///
/// Run `moon test` to execute.
fn convert_json_ok(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn convert_toml_ok(s : String) -> Map[String, @moonmark.TomlValue] {
  @moonmark.toml_parse(s).unwrap()
}

///|
test "convert: json object scalars to toml" {
  let table = @moonmark.json_to_toml(
    convert_json_ok("{\"s\": \"hi\", \"n\": 42, \"f\": 2.5, \"b\": true}"),
  ).unwrap()
  assert_eq(table["s"], @moonmark.TomlValue::String("hi"))
  assert_eq(table["n"], @moonmark.TomlValue::Integer(42L))
  assert_eq(table["f"], @moonmark.TomlValue::Float(2.5))
  assert_eq(table["b"], @moonmark.TomlValue::Boolean(true))
}

///|
test "convert: json_to_toml_text sorts keys and writes scalars" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"b\": 1, \"a\": \"x\"}"),
    Ok("a = \"x\"\nb = 1\n"),
  )
}

///|
test "convert: nested json objects become toml tables" {
  let text = @moonmark.json_to_toml_text(
    "{\"owner\": {\"name\": \"fan\", \"age\": 30}}",
  ).unwrap()
  assert_eq(text, "[owner]\nage = 30\nname = \"fan\"\n")
  // And the text re-parses to the same table.
  assert_eq(
    @moonmark.toml_table_to_json(convert_toml_ok(text)),
    @moonmark.toml_table_to_json(
      convert_toml_ok("owner = { name = \"fan\", age = 30 }\n"),
    ),
  )
}

///|
test "convert: json arrays of scalars to toml arrays" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"tags\": [\"a\", \"b\"], \"ns\": [1, 2, 3]}"),
    Ok("ns = [1, 2, 3]\ntags = [\"a\", \"b\"]\n"),
  )
}

///|
test "convert: json nested arrays" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"a\": [[1, 2], [3]]}"),
    Ok("a = [[1, 2], [3]]\n"),
  )
}

///|
test "convert: json array of objects becomes array of tables" {
  let text = @moonmark.json_to_toml_text(
    "{\"items\": [{\"name\": \"a\"}, {\"name\": \"b\"}]}",
  ).unwrap()
  assert_true(text.contains("[[items]]"))
  assert_true(text.contains("name = \"a\""))
  assert_true(text.contains("name = \"b\""))
  // Re-parse: two table elements, in order.
  match convert_toml_ok(text)["items"] {
    @moonmark.TomlValue::Array(items) => {
      assert_eq(items.length(), 2)
      match items[0] {
        @moonmark.TomlValue::Table(t) =>
          assert_eq(t["name"], @moonmark.TomlValue::String("a"))
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
}

///|
test "convert: json mixed-type array converts as-is" {
  // Both this TOML parser and CPython tomllib accept mixed-type
  // arrays, so no homogeneity check is applied.
  let text = @moonmark.json_to_toml_text("{\"a\": [1, \"x\", true]}").unwrap()
  assert_eq(text, "a = [1, \"x\", true]\n")
  match convert_toml_ok(text)["a"] {
    @moonmark.TomlValue::Array(items) => assert_eq(items.length(), 3)
    _ => assert_true(false)
  }
}

///|
test "convert: empty json object converts to empty toml" {
  assert_eq(@moonmark.json_to_toml_text("{}"), Ok(""))
  assert_eq(
    @moonmark.json_to_toml(@moonmark.JsonValue::Object(Map([]))),
    Ok(Map([])),
  )
}

///|
test "convert: empty arrays and objects survive" {
  let text = @moonmark.json_to_toml_text(
    "{\"empty_arr\": [], \"empty_obj\": {}}",
  ).unwrap()
  assert_true(text.contains("empty_arr = []"))
  assert_true(text.contains("[empty_obj]"))
  let back = @moonmark.toml_to_json_text(text, @moonmark.TomlVersion::V10).unwrap()
  assert_eq(back, "{\"empty_arr\":[],\"empty_obj\":{}}")
}

///|
test "convert: json keys needing quotes are quoted" {
  assert_eq(
    @moonmark.json_to_toml_text("{\"my key\": 1, \"a.b\": 2, \"\": 3}"),
    Ok("\"\" = 3\n\"a.b\" = 2\n\"my key\" = 1\n"),
  )
}

///|
test "convert: unicode keys and values survive" {
  let text = @moonmark.json_to_toml_text("{\"café\": \"北京\"}").unwrap()
  assert_eq(text, "\"café\" = \"北京\"\n")
  let back = @moonmark.toml_to_json_text(text, @moonmark.TomlVersion::V10).unwrap()
  assert_eq(back, "{\"café\":\"北京\"}")
}

///|
test "convert: string escapes round-trip" {
  let text = @moonmark.json_to_toml_text("{\"s\": \"a\\nb\\t\\\"q\\\"\\\\\"}").unwrap()
  let back = @moonmark.toml_to_json_text(text, @moonmark.TomlVersion::V10).unwrap()
  assert_eq(
    @moonmark.json_parse(back).unwrap(),
    @moonmark.json_parse("{\"s\": \"a\\nb\\t\\\"q\\\"\\\\\"}").unwrap(),
  )
}

///|
test "convert: json null at a key is an error naming the key" {
  match @moonmark.json_to_toml_text("{\"a\": null}") {
    Err(msg) => assert_true(msg.contains("a"))
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: json null nested in an object names the full path" {
  match @moonmark.json_to_toml_text("{\"a\": {\"b\": null}}") {
    Err(msg) => assert_true(msg.contains("a.b"))
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: json null nested in an array names the index path" {
  match @moonmark.json_to_toml_text("{\"a\": [1, 2, null]}") {
    Err(msg) => assert_true(msg.contains("a[2]"))
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: json top-level array is an error" {
  match @moonmark.json_to_toml(convert_json_ok("[1, 2]")) {
    Err(msg) => assert_true(msg.contains("object"))
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: json top-level string is an error" {
  match @moonmark.json_to_toml(convert_json_ok("\"hi\"")) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: json top-level number is an error" {
  match @moonmark.json_to_toml(convert_json_ok("42")) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: json_to_toml_text rejects invalid json" {
  match @moonmark.json_to_toml_text("{\"a\": 1,}") {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: int and float stay distinct through toml" {
  let table = @moonmark.json_to_toml(
    convert_json_ok("{\"i\": 1, \"f\": 1.0, \"neg\": -0.0, \"exp\": 1e3}"),
  ).unwrap()
  assert_eq(table["i"], @moonmark.TomlValue::Integer(1L))
  assert_eq(table["f"], @moonmark.TomlValue::Float(1.0))
  assert_eq(table["neg"], @moonmark.TomlValue::Float(-0.0))
  assert_eq(table["exp"], @moonmark.TomlValue::Float(1000.0))
}

///|
test "convert: json duplicate keys keep the last value" {
  assert_eq(@moonmark.json_to_toml_text("{\"a\": 1, \"a\": 2}"), Ok("a = 2\n"))
}

///|
test "convert: huge exponent becomes toml inf" {
  // json_parse spells 1e400 as Float(+inf); TOML has an `inf`
  // literal, so the value survives in this direction.
  assert_eq(@moonmark.json_to_toml_text("{\"x\": 1e400}"), Ok("x = inf\n"))
  assert_eq(@moonmark.json_to_toml_text("{\"x\": -1e400}"), Ok("x = -inf\n"))
}

///|
test "convert: nan float becomes toml nan" {
  let v = @moonmark.JsonValue::Object(
    Map([("x", @moonmark.JsonValue::Float(0.0 / 0.0))]),
  )
  match @moonmark.json_to_toml(v) {
    Ok(table) => assert_eq(@moonmark.toml_serialize(table), "x = nan\n")
    Err(_) => assert_true(false)
  }
}

///|
test "convert: toml scalars to plain json" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "s = \"hi\"\nn = 42\nf = 2.5\nb = true\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"b\":true,\"f\":2.5,\"n\":42,\"s\":\"hi\"}"),
  )
}

///|
test "convert: toml output keys are sorted" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "z = 1\na = 2\nm = 3\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"a\":2,\"m\":3,\"z\":1}"),
  )
}

///|
test "convert: toml offset datetime becomes a json string" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "when = 1979-05-27T07:32:00Z\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"when\":\"1979-05-27T07:32:00Z\"}"),
  )
}

///|
test "convert: toml local date becomes a json string" {
  assert_eq(
    @moonmark.toml_to_json_text("d = 1979-05-27\n", @moonmark.TomlVersion::V10),
    Ok("{\"d\":\"1979-05-27\"}"),
  )
}

///|
test "convert: toml local time becomes a json string" {
  assert_eq(
    @moonmark.toml_to_json_text("t = 07:32:00\n", @moonmark.TomlVersion::V10),
    Ok("{\"t\":\"07:32:00\"}"),
  )
}

///|
test "convert: toml inf and nan are errors, not silent nulls" {
  match @moonmark.toml_to_json_text("x = inf\n", @moonmark.TomlVersion::V10) {
    Err(msg) => assert_true(msg.contains("x"))
    Ok(_) => assert_true(false)
  }
  match @moonmark.toml_to_json_text("x = nan\n", @moonmark.TomlVersion::V10) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  match @moonmark.toml_to_json_text("x = -inf\n", @moonmark.TomlVersion::V10) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: toml negative zero float becomes json -0.0" {
  assert_eq(
    @moonmark.toml_to_json_text("x = -0.0\n", @moonmark.TomlVersion::V10),
    Ok("{\"x\":-0.0}"),
  )
}

///|
test "convert: toml v1.1 document converts with the v1.1 version" {
  // \e is a 1.1-only escape; the converted string holds ESC.
  let json = @moonmark.toml_to_json_text(
    "a = \"\\e\"\n",
    @moonmark.TomlVersion::V11,
  ).unwrap()
  match @moonmark.json_parse(json) {
    Ok(v) =>
      match v {
        @moonmark.JsonValue::Object(m) =>
          assert_eq(m.get("a"), Some(@moonmark.JsonValue::String("\u{1B}")))
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}

///|
test "convert: toml v1.1-only document fails under v1.0" {
  match
    @moonmark.toml_to_json_text("a = \"\\e\"\n", @moonmark.TomlVersion::V10) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: toml_to_json_text rejects invalid toml" {
  match @moonmark.toml_to_json_text("a = \n", @moonmark.TomlVersion::V10) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}

///|
test "convert: toml hex octal binary ints become decimal json" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "a = 0xFF\nb = 0o17\nc = 0b101\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"a\":255,\"b\":15,\"c\":5}"),
  )
}

///|
test "convert: toml literal and multiline strings to json" {
  let json = @moonmark.toml_to_json_text(
    "a = 'C:\\path'\nb = \"\"\"\nline one\nline two\n\"\"\"\n",
    @moonmark.TomlVersion::V10,
  ).unwrap()
  match @moonmark.json_parse(json) {
    Ok(@moonmark.JsonValue::Object(m)) => {
      assert_eq(m.get("a"), Some(@moonmark.JsonValue::String("C:\\path")))
      assert_eq(
        m.get("b"),
        Some(@moonmark.JsonValue::String("line one\nline two\n")),
      )
    }
    _ => assert_true(false)
  }
}

///|
test "convert: toml dotted keys and inline tables to json" {
  assert_eq(
    @moonmark.toml_to_json_text(
      "a.b.c = 1\npoint = { x = 1, y = 2 }\n",
      @moonmark.TomlVersion::V10,
    ),
    Ok("{\"a\":{\"b\":{\"c\":1}},\"point\":{\"x\":1,\"y\":2}}"),
  )
}

///|
test "convert: json round-trip through toml preserves value" {
  let doc = "{\"title\": \"moonmark\", \"version\": 14, \"ratio\": 0.5, \"tags\": [\"a\", \"b\"], \"owner\": {\"name\": \"fan\", \"admin\": true}, \"matrix\": [[1, 2], [3, 4]], \"mixed\": [1, \"x\", false]}"
  let original = convert_json_ok(doc)
  let toml_text = @moonmark.json_to_toml_text(doc).unwrap()
  let back_text = @moonmark.toml_to_json_text(
    toml_text,
    @moonmark.TomlVersion::V10,
  ).unwrap()
  let back = @moonmark.json_parse(back_text).unwrap()
  assert_true(@moonmark.json_equal(original, back))
}

///|
test "convert: toml round-trip through json preserves value" {
  let doc = "title = \"moonmark\"\nversion = 14\nratio = 0.5\ntags = [\"a\", \"b\"]\n\n[owner]\nname = \"fan\"\nadmin = true\n\n[[products]]\nname = \"Hammer\"\nsku = 738594937\n\n[[products]]\nname = \"Nail\"\nsku = 738594938\n"
  let original = convert_toml_ok(doc)
  let json_text = @moonmark.toml_to_json_text(doc, @moonmark.TomlVersion::V10).unwrap()
  let toml_text = @moonmark.json_to_toml_text(json_text).unwrap()
  let back = convert_toml_ok(toml_text)
  assert_eq(
    @moonmark.toml_table_to_json(original),
    @moonmark.toml_table_to_json(back),
  )
}

///|
test "convert: toml array of tables round-trips through json" {
  let doc = "[[a]]\nx = 1\n\n[[a]]\nx = 2\n"
  let json_text = @moonmark.toml_to_json_text(doc, @moonmark.TomlVersion::V10).unwrap()
  assert_eq(json_text, "{\"a\":[{\"x\":1},{\"x\":2}]}")
  let toml_text = @moonmark.json_to_toml_text(json_text).unwrap()
  assert_eq(
    @moonmark.toml_table_to_json(convert_toml_ok(toml_text)),
    @moonmark.toml_table_to_json(convert_toml_ok(doc)),
  )
}

///|
test "convert: deep nesting converts without crashing" {
  // 100 nested objects: {"k0": {"k1": ... {"k99": 1} ... }}.
  let mut doc = "1"
  let mut i = 99
  while i >= 0 {
    doc = "{\"k" + i.to_string() + "\": " + doc + "}"
    i -= 1
  }
  let toml_text = @moonmark.json_to_toml_text(doc).unwrap()
  let back_text = @moonmark.toml_to_json_text(
    toml_text,
    @moonmark.TomlVersion::V10,
  ).unwrap()
  assert_true(
    @moonmark.json_equal(
      @moonmark.json_parse(back_text).unwrap(),
      convert_json_ok(doc),
    ),
  )
}

///|
test "convert: large document converts and round-trips" {
  let sb = StringBuilder()
  sb.write_string("{")
  let mut i = 0
  while i < 1000 {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string("\"k" + i.to_string() + "\": " + i.to_string())
    i += 1
  }
  sb.write_string("}")
  let doc = sb.to_string()
  let toml_text = @moonmark.json_to_toml_text(doc).unwrap()
  let back_text = @moonmark.toml_to_json_text(
    toml_text,
    @moonmark.TomlVersion::V10,
  ).unwrap()
  assert_true(
    @moonmark.json_equal(
      @moonmark.json_parse(back_text).unwrap(),
      convert_json_ok(doc),
    ),
  )
  println("convert: 1000-key document round-tripped through TOML")
}

///|
test "convert: toml_value_to_json converts a single value" {
  assert_eq(
    @moonmark.toml_value_to_json(@moonmark.TomlValue::Integer(7L)),
    Ok(@moonmark.JsonValue::Int(7L)),
  )
  assert_eq(
    @moonmark.toml_value_to_json(
      @moonmark.TomlValue::Array([@moonmark.TomlValue::String("x")]),
    ),
    Ok(@moonmark.JsonValue::Array([@moonmark.JsonValue::String("x")])),
  )
  match @moonmark.toml_value_to_json(@moonmark.TomlValue::Float(1.0 / 0.0)) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
}
