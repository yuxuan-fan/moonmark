///|
/// Tests for the TOML serialiser (`toml_encode.mbt`).
///
/// The headline property is the round-trip: for every embedded
/// toml-test valid case (v1.0: 208, v1.1: 218),
/// `parse(serialize(parse(doc)))` must reproduce exactly the
/// same value (compared as the normalised `toml_to_json`
/// string), and the serialised text must itself parse. Exact
/// output is also locked for a small document, so the layout
/// (sorted keys, scalars first, `[table]` before `[[array]]`)
/// cannot drift silently.

// ---------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------

///|
/// Round-trip one document: parse with `version`, serialise,
/// re-parse, and compare the normalised JSON of both parses.
/// Returns `true` when the value survives the round-trip.
fn toml_roundtrip_ok(input : String, version : @moonmark.TomlVersion) -> Bool {
  match @moonmark.toml_parse_version(input, version) {
    Err(_) => false
    Ok(table) => {
      let text = @moonmark.toml_serialize(table)
      match @moonmark.toml_parse_version(text, version) {
        Err(_) => false
        Ok(table2) =>
          @moonmark.toml_table_to_json(table) ==
          @moonmark.toml_table_to_json(table2)
      }
    }
  }
}

///|
test "toml serialize exact output for a small document" {
  let doc = "title = \"x\"\n\n[owner]\nname = \"fan\"\n"
  let table = @moonmark.toml_parse(doc).unwrap()
  assert_eq(
    @moonmark.toml_serialize(table),
    "title = \"x\"\n[owner]\nname = \"fan\"\n",
  )
}

///|
test "toml serialize tables and arrays of tables layout" {
  let doc = "[database]\nserver = \"192.168.1.1\"\nports = [8000, 8001, 8002]\n" +
    "connection_max = 5000\nenabled = true\n\n[servers.alpha]\n" +
    "ip = \"10.0.0.1\"\ndc = \"eqdc10\"\n\n[servers.beta]\n" +
    "ip = \"10.0.0.2\"\ndc = \"eqdc10\"\n\n[[products]]\n" +
    "name = \"Hammer\"\nsku = 738594937\n\n[[products]]\n" +
    "name = \"Nail\"\nsku = 738594938\ncolor = \"gray\"\n"
  let table = @moonmark.toml_parse(doc).unwrap()
  assert_eq(
    @moonmark.toml_serialize(table),
    "[database]\nconnection_max = 5000\nenabled = true\n" +
    "ports = [8000, 8001, 8002]\nserver = \"192.168.1.1\"\n" +
    "[servers]\n[servers.alpha]\ndc = \"eqdc10\"\nip = \"10.0.0.1\"\n" +
    "[servers.beta]\ndc = \"eqdc10\"\nip = \"10.0.0.2\"\n" +
    "[[products]]\nname = \"Hammer\"\nsku = 738594937\n" +
    "[[products]]\ncolor = \"gray\"\nname = \"Nail\"\nsku = 738594938\n",
  )
  assert_true(toml_roundtrip_ok(doc, @moonmark.TomlVersion::V10))
}

///|
test "toml serialize scalars and escapes" {
  // Strings: quotes, backslash, tab, newline, control char,
  // unicode; keys that need quoting; all scalar types.
  let doc = "plain = \"hi\"\nquoted = \"say \\\"hi\\\" \\\\ done\"\n" +
    "tabbed = \"a\\tb\"\nctrl = \"a\\u0001b\"\nemoji = \"\\U0001F600\"\n" +
    "\"key with spaces\" = 1\nbare-key_2 = 2\nneg = -42\n" +
    "big = 9223372036854775807\nhexish = 0xFF\npi = 3.14\n" +
    "exp = 1.0e6\ninf = inf\nneg_inf = -inf\nnan = nan\n" +
    "neg_zero = -0.0\nflag = true\nwhen = 1979-05-27T07:32:00Z\n" +
    "day = 1979-05-27\ntime = 07:32:00\n"
  assert_true(toml_roundtrip_ok(doc, @moonmark.TomlVersion::V10))
  let table = @moonmark.toml_parse(doc).unwrap()
  let text = @moonmark.toml_serialize(table)
  // Escapes survive as escapes, and the quoted key stays quoted.
  assert_true(text.contains("\\\"hi\\\""))
  assert_true(text.contains("\\t"))
  assert_true(text.contains("\\u0001"))
  assert_true(text.contains("\"key with spaces\" = 1"))
  // Spelling is not preserved for radix ints / exponent floats,
  // but the value is: 0xFF -> 255, 1.0e6 -> 1000000.0.
  assert_true(text.contains("hexish = 255"))
  assert_true(text.contains("exp = 1000000.0"))
  assert_true(text.contains("neg_zero = -0.0"))
  assert_true(text.contains("inf = inf"))
  assert_true(text.contains("nan = nan"))
}

///|
test "toml serialize inline tables and nested arrays" {
  let doc = "point = { x = 1, y = 2 }\nnested = { a = { b = [1, [2, 3]] } }\n" +
    "mixed = [1, 2.5, \"three\", true, 1979-05-27]\n" +
    "empty_arr = []\nempty_inline = {}\n"
  assert_true(toml_roundtrip_ok(doc, @moonmark.TomlVersion::V10))
  let table = @moonmark.toml_parse(doc).unwrap()
  let text = @moonmark.toml_serialize(table)
  // The parser stores inline tables as plain `Table` values, so
  // the serialiser cannot tell them from header tables and
  // writes them as `[table]` headers instead — the value is
  // preserved, only the layout changes. (Inline rendering is
  // still used where headers are impossible: inside arrays,
  // see `toml_serialize_value` below.)
  assert_true(text.contains("[point]\nx = 1\ny = 2"))
  assert_true(text.contains("[nested]\n[nested.a]\nb = [1, [2, 3]]"))
  assert_true(text.contains("empty_arr = []"))
  // Same inline-table point as above: an empty inline table
  // becomes an (empty) `[empty_inline]` header.
  assert_true(text.contains("[empty_inline]\n"))
  // Tables inside an array value stay inline, and so does a
  // table passed directly to `toml_serialize_value`. (A
  // top-level array of tables is the one exception: it is
  // written with `[[rows]]` headers, as in the layout test.)
  let arr_doc = "grid = [[{ x = 1 }, { x = 2 }]]\n"
  let arr_table = @moonmark.toml_parse(arr_doc).unwrap()
  assert_true(
    @moonmark.toml_serialize(arr_table).contains(
      "grid = [[{ x = 1 }, { x = 2 }]]",
    ),
  )
  assert_true(toml_roundtrip_ok(arr_doc, @moonmark.TomlVersion::V10))
  assert_eq(
    @moonmark.toml_serialize_value(
      @moonmark.TomlValue::Table(Map([("x", @moonmark.TomlValue::Integer(1L))])),
    ),
    "{ x = 1 }",
  )
  assert_eq(
    @moonmark.toml_serialize_value(@moonmark.TomlValue::Table(Map([]))),
    "{  }",
  )
}

///|
test "toml serialize empty document and empty tables" {
  let empty = @moonmark.toml_parse("").unwrap()
  assert_eq(@moonmark.toml_serialize(empty), "")
  let doc = "[a]\n[b.c]\n"
  let table = @moonmark.toml_parse(doc).unwrap()
  assert_eq(@moonmark.toml_serialize(table), "[a]\n[b]\n[b.c]\n")
  assert_true(toml_roundtrip_ok(doc, @moonmark.TomlVersion::V10))
}

///|
test "toml serialize dotted keys become headers" {
  let doc = "a.b.c = 1\na.b.d = 2\na.e = 3\ntop = 0\n"
  let table = @moonmark.toml_parse(doc).unwrap()
  // `a.e = 3` is a scalar under `a`, so it stays a key-value
  // inside `[a]`; only the dotted table `a.b` gets a header.
  assert_eq(
    @moonmark.toml_serialize(table),
    "top = 0\n[a]\ne = 3\n[a.b]\nc = 1\nd = 2\n",
  )
  assert_true(toml_roundtrip_ok(doc, @moonmark.TomlVersion::V10))
}

///|
test "toml serialize value helper" {
  assert_eq(
    @moonmark.toml_serialize_value(@moonmark.TomlValue::String("a\"b")),
    "\"a\\\"b\"",
  )
  assert_eq(
    @moonmark.toml_serialize_value(@moonmark.TomlValue::Float(2.5)),
    "2.5",
  )
  assert_eq(
    @moonmark.toml_serialize_value(@moonmark.TomlValue::Float(-0.0)),
    "-0.0",
  )
  assert_eq(
    @moonmark.toml_serialize_value(
      @moonmark.TomlValue::Array([
        @moonmark.TomlValue::Integer(1L),
        @moonmark.TomlValue::Boolean(true),
      ]),
    ),
    "[1, true]",
  )
}

///|
/// Join failure names with ", " for printing (avoids the
/// deprecated `Show` instance for arrays).
fn join_names(names : Array[String]) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < names.length() {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(names[i])
    i += 1
  }
  sb.to_string()
}

///|
test "toml serialize round-trip all valid spec cases v1.0" {
  let mut total = 0
  let mut passed = 0
  let failed = []
  for c in @moonmark.toml_spec_cases() {
    if !c.valid {
      continue
    }
    total += 1
    if toml_roundtrip_ok(c.input, @moonmark.TomlVersion::V10) {
      passed += 1
    } else {
      failed.push(c.name)
    }
  }
  assert_eq(total, 208)
  if failed.length() > 0 {
    println("toml serialize round-trip v1.0 failed: " + join_names(failed))
  }
  println(
    "toml serialize round-trip v1.0: " +
    passed.to_string() +
    "/" +
    total.to_string(),
  )
  assert_eq(passed, total)
}

///|
test "toml serialize round-trip all valid spec cases v1.1" {
  let mut total = 0
  let mut passed = 0
  let failed = []
  for c in @moonmark.toml_spec_cases_11() {
    if !c.valid {
      continue
    }
    total += 1
    if toml_roundtrip_ok(c.input, @moonmark.TomlVersion::V11) {
      passed += 1
    } else {
      failed.push(c.name)
    }
  }
  assert_eq(total, 218)
  if failed.length() > 0 {
    println("toml serialize round-trip v1.1 failed: " + join_names(failed))
  }
  println(
    "toml serialize round-trip v1.1: " +
    passed.to_string() +
    "/" +
    total.to_string(),
  )
  assert_eq(passed, total)
}
