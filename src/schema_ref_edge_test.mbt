///|
/// Tests: more `$ref` / `pattern` edge cases —
/// reference-chain depth boundaries, `$ref` inside the
/// array/dependency keywords, `pattern` combined with
/// other keywords, and overlapping `properties` /
/// `patternProperties` / `additionalProperties`.
/// Run `moon test` to execute.
fn schema_ref_edge_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn schema_ref_edge_errors(schema : String, value : String) -> Array[String] {
  @moonmark.json_schema_validate(
    schema_ref_edge_v(value),
    schema_ref_edge_v(schema),
  )
}

///|
fn schema_ref_edge_ok(schema : String, value : String) -> Bool {
  schema_ref_edge_errors(schema, value).length() == 0
}

///|
fn schema_ref_edge_has_error(
  schema : String,
  value : String,
  needle : String,
) -> Bool {
  let errors = schema_ref_edge_errors(schema, value)
  if errors.length() == 0 {
    return false
  }
  let mut found = false
  for e in errors {
    if e.contains(needle) {
      found = true
    }
  }
  found
}

///|
/// Build a `$ref` chain: `d0 -> d1 -> ... -> d(n-1)`,
/// where the last def is `{"type": "string"}` and the
/// root is `{"$ref": "#/$defs/d0"}`. Following the chain
/// takes `n - 1` follows (root -> d0 is the first), so a
/// chain of 32 defs is the deepest that still resolves
/// under the depth cap of 32.
fn schema_ref_edge_chain(n : Int32) -> String {
  let sb = StringBuilder()
  sb.write_string("{\"$defs\": {")
  let mut i = 0
  while i < n {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string("\"d" + i.to_string() + "\": ")
    if i + 1 < n {
      sb.write_string("{\"$ref\": \"#/$defs/d" + (i + 1).to_string() + "\"}")
    } else {
      sb.write_string("{\"type\": \"string\"}")
    }
    i += 1
  }
  sb.write_string("}, \"$ref\": \"#/$defs/d0\"}")
  sb.to_string()
}

///|
test "r17b: ref chain of 30 defs resolves" {
  assert_true(schema_ref_edge_ok(schema_ref_edge_chain(30), "\"x\""))
  assert_true(!schema_ref_edge_ok(schema_ref_edge_chain(30), "1"))
}

///|
test "r17b: ref chain of 31 defs still resolves" {
  assert_true(schema_ref_edge_ok(schema_ref_edge_chain(31), "\"x\""))
}

///|
test "r17b: ref chain of 33 defs hits the depth cap" {
  assert_true(
    schema_ref_edge_has_error(
      schema_ref_edge_chain(33),
      "\"x\"",
      "circular $ref",
    ),
  )
}

///|
test "r17b: 30-level recursive tree validates, 33-level hits the cap" {
  let schema = "{\"$defs\": {\"node\": {\"type\": \"object\", \"required\": [\"v\"], \"properties\": {\"v\": {\"type\": \"integer\"}, \"next\": {\"$ref\": \"#/$defs/node\"}}}}, \"$ref\": \"#/$defs/node\"}"
  let mut doc30 = "{\"v\": 0}"
  let mut i = 0
  while i < 30 {
    doc30 = "{\"v\": " + i.to_string() + ", \"next\": " + doc30 + "}"
    i += 1
  }
  assert_true(schema_ref_edge_ok(schema, doc30))
  let mut doc35 = "{\"v\": 0}"
  i = 0
  while i < 35 {
    doc35 = "{\"v\": " + i.to_string() + ", \"next\": " + doc35 + "}"
    i += 1
  }
  assert_true(schema_ref_edge_has_error(schema, doc35, "circular $ref"))
}

///|
test "r17b: ref inside prefixItems" {
  let schema = "{\"$defs\": {\"s\": {\"type\": \"string\"}}, \"prefixItems\": [{\"$ref\": \"#/$defs/s\"}, {\"type\": \"integer\"}]}"
  assert_true(schema_ref_edge_ok(schema, "[\"a\", 1]"))
  assert_true(!schema_ref_edge_ok(schema, "[1, 1]"))
  assert_true(!schema_ref_edge_ok(schema, "[\"a\", \"b\"]"))
}

///|
test "r17b: ref inside items and contains" {
  let schema = "{\"$defs\": {\"n\": {\"type\": \"integer\"}}, \"items\": {\"$ref\": \"#/$defs/n\"}, \"contains\": {\"$ref\": \"#/$defs/n\"}}"
  assert_true(schema_ref_edge_ok(schema, "[1, 2]"))
  assert_true(!schema_ref_edge_ok(schema, "[1, \"x\"]"))
  assert_true(!schema_ref_edge_ok(schema, "[]"))
}

///|
test "r17b: ref inside dependentSchemas" {
  let schema = "{\"$defs\": {\"needs_b\": {\"required\": [\"b\"]}}, \"dependentSchemas\": {\"a\": {\"$ref\": \"#/$defs/needs_b\"}}}"
  assert_true(schema_ref_edge_ok(schema, "{\"a\": 1, \"b\": 2}"))
  assert_true(!schema_ref_edge_ok(schema, "{\"a\": 1}"))
  assert_true(schema_ref_edge_ok(schema, "{\"c\": 1}"))
}

///|
test "r17b: ref inside not" {
  let schema = "{\"$defs\": {\"s\": {\"type\": \"string\"}}, \"not\": {\"$ref\": \"#/$defs/s\"}}"
  assert_true(schema_ref_edge_ok(schema, "1"))
  assert_true(!schema_ref_edge_ok(schema, "\"x\""))
}

///|
test "r17b: ref inside oneOf branches" {
  let schema = "{\"$defs\": {\"s\": {\"type\": \"string\"}, \"n\": {\"type\": \"integer\"}}, \"oneOf\": [{\"$ref\": \"#/$defs/s\"}, {\"$ref\": \"#/$defs/n\"}]}"
  assert_true(schema_ref_edge_ok(schema, "\"x\""))
  assert_true(schema_ref_edge_ok(schema, "3"))
  assert_true(!schema_ref_edge_ok(schema, "2.5"))
}

///|
test "r17b: dangling ref inside items is a schema error" {
  assert_true(
    schema_ref_edge_has_error(
      "{\"items\": {\"$ref\": \"#/nope\"}}", "[1]", "cannot be resolved",
    ),
  )
}

///|
test "r17b: defs may be defined after their use" {
  // Order inside the object does not matter: the root
  // is the whole schema either way.
  let schema = "{\"$ref\": \"#/$defs/later\", \"$defs\": {\"later\": {\"type\": \"integer\"}}}"
  assert_true(schema_ref_edge_ok(schema, "3"))
  assert_true(!schema_ref_edge_ok(schema, "\"x\""))
}

///|
test "r17b: def inside a def resolves against the root" {
  let schema = "{\"$defs\": {\"outer\": {\"$defs\": {\"inner\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/outer/$defs/inner\"}}, \"$ref\": \"#/$defs/outer\"}"
  assert_true(schema_ref_edge_ok(schema, "\"x\""))
  assert_true(!schema_ref_edge_ok(schema, "1"))
}

///|
test "r17b: pattern with alternation and groups in a schema" {
  let schema = "{\"pattern\": \"^(cat|dog)s?$\"}"
  assert_true(schema_ref_edge_ok(schema, "\"cats\""))
  assert_true(schema_ref_edge_ok(schema, "\"dog\""))
  assert_true(!schema_ref_edge_ok(schema, "\"bird\""))
  assert_true(!schema_ref_edge_ok(schema, "\"catsx\""))
}

///|
test "r17b: pattern with word boundary and class in a schema" {
  let schema = "{\"pattern\": \"\\\\b\\\\d{4}\\\\b\"}"
  assert_true(schema_ref_edge_ok(schema, "\"year 2026 ok\""))
  assert_true(!schema_ref_edge_ok(schema, "\"year 20261 ok\""))
}

///|
test "r17b: pattern plus minLength both apply" {
  let schema = "{\"type\": \"string\", \"minLength\": 3, \"pattern\": \"^[a-z]+$\"}"
  assert_true(schema_ref_edge_ok(schema, "\"abc\""))
  assert_true(!schema_ref_edge_ok(schema, "\"ab\""))
  assert_true(!schema_ref_edge_ok(schema, "\"ABC\""))
}

///|
test "r17b: pattern and type failures are both reported" {
  let errors = schema_ref_edge_errors(
    "{\"properties\": {\"a\": {\"type\": \"integer\", \"minimum\": 10}, \"b\": {\"pattern\": \"^x+$\"}}}",
    "{\"a\": 1, \"b\": \"yyy\"}",
  )
  assert_eq(errors.length(), 2)
}

///|
test "r17b: empty pattern matches every string" {
  assert_true(schema_ref_edge_ok("{\"pattern\": \"\"}", "\"anything\""))
  assert_true(schema_ref_edge_ok("{\"pattern\": \"\"}", "\"\""))
}

///|
test "r17b: empty patternProperties has no effect" {
  assert_true(schema_ref_edge_ok("{\"patternProperties\": {}}", "{\"a\": 1}"))
}

///|
test "r17b: properties and patternProperties overlap" {
  // "ab" is named in `properties` AND matches `^a`:
  // both subschemas apply.
  let schema = "{\"properties\": {\"ab\": {\"type\": \"integer\"}}, \"patternProperties\": {\"^a\": {\"minimum\": 10}}}"
  assert_true(schema_ref_edge_ok(schema, "{\"ab\": 20}"))
  assert_true(!schema_ref_edge_ok(schema, "{\"ab\": 5}"))
  assert_true(!schema_ref_edge_ok(schema, "{\"ab\": \"s\"}"))
}

///|
test "r17b: additionalProperties false with all three matchers" {
  let schema = "{\"properties\": {\"a\": {}}, \"patternProperties\": {\"^x-\": {}}, \"additionalProperties\": false}"
  assert_true(schema_ref_edge_ok(schema, "{\"a\": 1, \"x-9\": 2}"))
  assert_true(!schema_ref_edge_ok(schema, "{\"a\": 1, \"x-9\": 2, \"zz\": 3}"))
}

///|
test "r17b: pattern with a literal unicode character" {
  assert_true(
    schema_ref_edge_ok("{\"pattern\": \"^caf\\\\u00e9$\"}", "\"café\""),
  )
  assert_true(
    !schema_ref_edge_ok("{\"pattern\": \"^caf\\\\u00e9$\"}", "\"cafe\""),
  )
}

///|
test "r17b: pattern date shape" {
  let schema = "{\"pattern\": \"^\\\\d{4}-\\\\d{2}-\\\\d{2}$\"}"
  assert_true(schema_ref_edge_ok(schema, "\"2026-12-10\""))
  assert_true(!schema_ref_edge_ok(schema, "\"2026-1-10\""))
  assert_true(!schema_ref_edge_ok(schema, "\"10-12-2026\""))
}

// ---------------------------------------------------------------------
// New JSONTestSuite cases embedded in round 17 (92 total)
// ---------------------------------------------------------------------

///|
fn schema_ref_edge_parse_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn schema_ref_edge_parse_err(s : String) -> Bool {
  !schema_ref_edge_parse_ok(s)
}

///|
test "r17b: new JSONTestSuite y number cases parse" {
  assert_true(schema_ref_edge_parse_ok("[0e1]"))
  assert_true(schema_ref_edge_parse_ok("[-1]"))
  assert_true(schema_ref_edge_parse_ok("[-123]"))
  assert_true(schema_ref_edge_parse_ok("[1E22]"))
}

///|
test "r17b: new JSONTestSuite y lonely and whitespace cases parse" {
  assert_true(schema_ref_edge_parse_ok("42"))
  assert_true(schema_ref_edge_parse_ok("-0.1"))
  assert_true(schema_ref_edge_parse_ok("[]"))
}

///|
test "r17b: new JSONTestSuite y object cases parse" {
  assert_true(schema_ref_edge_parse_ok("{\"\":0}"))
  assert_true(schema_ref_edge_parse_ok("{\"foo\\u0000bar\": 42}"))
  assert_true(
    schema_ref_edge_parse_ok(
      "{\"x\":[{\"id\": \"xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\"}], \"id\": \"xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx\"}",
    ),
  )
}

///|
test "r17b: new JSONTestSuite y surrogate pair cases parse" {
  assert_true(schema_ref_edge_parse_ok("[\"\\ud83d\\ude39\\ud83d\\udc8d\"]"))
  assert_true(schema_ref_edge_parse_ok("[\"\\uDBFF\\uDFFF\"]"))
}

///|
test "r17b: new JSONTestSuite n array cases are rejected" {
  assert_true(schema_ref_edge_parse_err("[,1]"))
  assert_true(schema_ref_edge_parse_err("[,]"))
  assert_true(schema_ref_edge_parse_err("[-]"))
  assert_true(schema_ref_edge_parse_err("[ , \"\"]"))
  assert_true(schema_ref_edge_parse_err("[1,"))
}

///|
test "r17b: new JSONTestSuite n number cases are rejected" {
  assert_true(schema_ref_edge_parse_err("[1+2]"))
  assert_true(schema_ref_edge_parse_err("[- 1]"))
  assert_true(schema_ref_edge_parse_err("[1.2a-3]"))
}

///|
test "r17b: new JSONTestSuite n object cases are rejected" {
  assert_true(schema_ref_edge_parse_err("{\"a\" b}"))
  assert_true(schema_ref_edge_parse_err("{:\"b\"}"))
  assert_true(schema_ref_edge_parse_err("{\"a\":"))
  assert_true(schema_ref_edge_parse_err("{'a':0}"))
  assert_true(schema_ref_edge_parse_err("{\"id\":0,}"))
  assert_true(schema_ref_edge_parse_err("{a: \"b\"}"))
}

///|
test "r17b: new JSONTestSuite n string and literal cases are rejected" {
  assert_true(schema_ref_edge_parse_err("[\"\\x00\"]"))
  assert_true(schema_ref_edge_parse_err("[\"\\uD834\\uDd\"]"))
  assert_true(schema_ref_edge_parse_err("[tru]"))
}

///|
test "r17b: new JSONTestSuite y cases round-trip through serialise" {
  match @moonmark.json_parse("{\"\":0}") {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "{\"\":0}")
    Err(_) => assert_true(false)
  }
  match @moonmark.json_parse("[\"\\uDBFF\\uDFFF\"]") {
    Ok(v) =>
      assert_true(
        @moonmark.json_equal(
          v,
          @moonmark.json_parse(@moonmark.json_serialize(v)).unwrap(),
        ),
      )
    Err(_) => assert_true(false)
  }
}

///|
test "r17b: new JSONTestSuite n cases fail with a position" {
  match @moonmark.json_parse("[1+2]") {
    Err(msg) => assert_true(msg.contains("line"))
    Ok(_) => assert_true(false)
  }
  match @moonmark.json_parse("{\"a\" b}") {
    Err(msg) => assert_true(msg.contains("line"))
    Ok(_) => assert_true(false)
  }
}

///|
test "r17b: JSONTestSuite sample now totals 287 unique cases" {
  // 95 must-parse + 171 must-fail + 21 impl-defined.
  // Round 29 had claimed 257, but 21 of its re-added cases
  // were already embedded; round 30 removed the duplicates.
  // Round 31 added 27 more must-fail cases.
  // Round 33 added 10 more must-fail cases.
  // Round 34 added 10 more must-fail cases.
  // Round 35 added 3 more must-fail cases.
  // Round 40 added 1 more must-fail case.
  assert_eq(@moonmark.json_spec_cases().length(), 287)
}
