///|
/// Tests: the JSON Schema validator (`schema.mbt`),
/// the JSONTestSuite expansion to 63 cases (see
/// `json_spec_data.mbt`), and TOML documents validated
/// against a JSON Schema.
///
/// The validator's delivery goal is full draft 2020-12
/// compatibility; see the module doc in `schema.mbt` for
/// the keywords implemented. Run `moon test` to execute.
fn schema_validator_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn schema_validator_parse_ok(s : String) -> Bool {
  match @moonmark.json_parse(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
fn schema_validator_parse_err(s : String) -> Bool {
  !schema_validator_parse_ok(s)
}

///|
fn schema_validator_errors(schema : String, value : String) -> Array[String] {
  @moonmark.json_schema_validate(
    schema_validator_v(value),
    schema_validator_v(schema),
  )
}

///|
fn schema_validator_ok(schema : String, value : String) -> Bool {
  schema_validator_errors(schema, value).length() == 0
}

///|
fn schema_validator_has_error(
  schema : String,
  value : String,
  needle : String,
) -> Bool {
  let errors = schema_validator_errors(schema, value)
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
test "r16: type null / boolean / string" {
  assert_true(schema_validator_ok("{\"type\": \"null\"}", "null"))
  assert_true(!schema_validator_ok("{\"type\": \"null\"}", "0"))
  assert_true(schema_validator_ok("{\"type\": \"boolean\"}", "true"))
  assert_true(!schema_validator_ok("{\"type\": \"boolean\"}", "\"true\""))
  assert_true(schema_validator_ok("{\"type\": \"string\"}", "\"hi\""))
  assert_true(!schema_validator_ok("{\"type\": \"string\"}", "1"))
}

///|
test "r16: type integer matches Int and integral Float" {
  assert_true(schema_validator_ok("{\"type\": \"integer\"}", "3"))
  assert_true(schema_validator_ok("{\"type\": \"integer\"}", "3.0"))
  assert_true(!schema_validator_ok("{\"type\": \"integer\"}", "3.5"))
  assert_true(!schema_validator_ok("{\"type\": \"integer\"}", "\"3\""))
}

///|
test "r16: type number matches Int and Float" {
  assert_true(schema_validator_ok("{\"type\": \"number\"}", "3"))
  assert_true(schema_validator_ok("{\"type\": \"number\"}", "3.5"))
  assert_true(!schema_validator_ok("{\"type\": \"number\"}", "true"))
}

///|
test "r16: type array and object" {
  assert_true(schema_validator_ok("{\"type\": \"array\"}", "[1, 2]"))
  assert_true(!schema_validator_ok("{\"type\": \"array\"}", "{}"))
  assert_true(schema_validator_ok("{\"type\": \"object\"}", "{}"))
  assert_true(!schema_validator_ok("{\"type\": \"object\"}", "[]"))
}

///|
test "r16: type as an array of types" {
  assert_true(schema_validator_ok("{\"type\": [\"string\", \"null\"]}", "null"))
  assert_true(
    schema_validator_ok("{\"type\": [\"string\", \"null\"]}", "\"x\""),
  )
  assert_true(!schema_validator_ok("{\"type\": [\"string\", \"null\"]}", "1"))
}

///|
test "r16: type error names expected and actual type" {
  assert_true(
    schema_validator_has_error(
      "{\"type\": \"string\"}", "1", "expected type string, got integer",
    ),
  )
  assert_true(
    schema_validator_has_error(
      "{\"type\": \"object\"}", "[1]", "expected type object, got array",
    ),
  )
}

///|
test "r16: unknown type name never matches" {
  assert_true(!schema_validator_ok("{\"type\": \"widget\"}", "1"))
}

///|
test "r16: non-string type keyword is a schema error" {
  assert_true(
    schema_validator_has_error(
      "{\"type\": 3}", "1", "schema \"type\" must be a string",
    ),
  )
}

///|
test "r16: enum passes and fails" {
  assert_true(schema_validator_ok("{\"enum\": [\"a\", 1, null]}", "\"a\""))
  assert_true(schema_validator_ok("{\"enum\": [\"a\", 1, null]}", "null"))
  assert_true(!schema_validator_ok("{\"enum\": [\"a\", 1, null]}", "\"b\""))
  assert_true(!schema_validator_ok("{\"enum\": [\"a\", 1, null]}", "2"))
}

///|
test "r16: enum compares numbers across Int/Float" {
  assert_true(schema_validator_ok("{\"enum\": [1]}", "1.0"))
  assert_true(schema_validator_ok("{\"enum\": [1.0]}", "1"))
}

///|
test "r16: enum that is not an array is a schema error" {
  assert_true(
    schema_validator_has_error(
      "{\"enum\": \"a\"}", "\"a\"", "schema \"enum\" must be an array",
    ),
  )
}

///|
test "r16: const passes and fails" {
  assert_true(schema_validator_ok("{\"const\": 42}", "42"))
  assert_true(!schema_validator_ok("{\"const\": 42}", "43"))
  assert_true(
    schema_validator_ok("{\"const\": {\"a\": [1, 2]}}", "{\"a\": [1, 2]}"),
  )
  assert_true(
    !schema_validator_ok("{\"const\": {\"a\": [1, 2]}}", "{\"a\": [1, 3]}"),
  )
}

///|
test "r16: allOf requires every subschema" {
  assert_true(
    schema_validator_ok(
      "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 5}]}", "7",
    ),
  )
  assert_true(
    !schema_validator_ok(
      "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 5}]}", "3",
    ),
  )
  assert_true(
    !schema_validator_ok(
      "{\"allOf\": [{\"type\": \"number\"}, {\"minimum\": 5}]}", "\"x\"",
    ),
  )
}

///|
test "r16: anyOf requires at least one subschema" {
  assert_true(
    schema_validator_ok(
      "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}", "2",
    ),
  )
  assert_true(
    schema_validator_ok(
      "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}", "\"s\"",
    ),
  )
  assert_true(
    !schema_validator_ok(
      "{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}", "2.5",
    ),
  )
  assert_true(
    schema_validator_has_error(
      "{\"anyOf\": [{\"type\": \"string\"}]}", "2", "anyOf",
    ),
  )
}

///|
test "r16: oneOf requires exactly one subschema" {
  // {"minimum": 5} on its own passes for non-numbers (numeric
  // keywords only apply to numbers), so the second subschema
  // here is {"type": "integer", "minimum": 10} to make the
  // zero-match case real: 2.5 is neither an integer nor >= 10.
  let schema = "{\"oneOf\": [{\"type\": \"integer\"}, {\"type\": \"integer\", \"minimum\": 10}]}"
  assert_true(schema_validator_ok(schema, "3"))
  assert_true(!schema_validator_ok(schema, "20"))
  assert_true(!schema_validator_ok(schema, "2.5"))
}

///|
test "r16: not rejects a matching value" {
  assert_true(schema_validator_ok("{\"not\": {\"type\": \"string\"}}", "1"))
  assert_true(
    !schema_validator_ok("{\"not\": {\"type\": \"string\"}}", "\"s\""),
  )
  assert_true(
    schema_validator_has_error(
      "{\"not\": {\"const\": 1}}", "1", "\"not\" schema",
    ),
  )
}

///|
test "r16: if/then applies then when if passes" {
  let schema = "{\"if\": {\"type\": \"integer\"}, \"then\": {\"minimum\": 10}, \"else\": {\"minimum\": 0}}"
  assert_true(schema_validator_ok(schema, "20"))
  assert_true(!schema_validator_ok(schema, "5"))
}

///|
test "r16: if/else applies else when if fails" {
  let schema = "{\"if\": {\"type\": \"integer\"}, \"then\": {\"minimum\": 10}, \"else\": {\"type\": \"string\"}}"
  assert_true(schema_validator_ok(schema, "\"ok\""))
  assert_true(!schema_validator_ok(schema, "2.5"))
}

///|
test "r16: minimum and maximum, boundary is inclusive" {
  assert_true(schema_validator_ok("{\"minimum\": 5}", "5"))
  assert_true(schema_validator_ok("{\"minimum\": 5}", "6"))
  assert_true(!schema_validator_ok("{\"minimum\": 5}", "4"))
  assert_true(schema_validator_ok("{\"maximum\": 5}", "5"))
  assert_true(!schema_validator_ok("{\"maximum\": 5}", "6"))
  assert_true(
    schema_validator_has_error("{\"minimum\": 5}", "4", "less than the minimum"),
  )
  assert_true(
    schema_validator_has_error(
      "{\"maximum\": 5}", "6", "greater than the maximum",
    ),
  )
}

///|
test "r16: minimum works on floats" {
  assert_true(schema_validator_ok("{\"minimum\": 1.5}", "1.5"))
  assert_true(!schema_validator_ok("{\"minimum\": 1.5}", "1.4"))
}

///|
test "r16: exclusiveMinimum and exclusiveMaximum" {
  assert_true(schema_validator_ok("{\"exclusiveMinimum\": 5}", "6"))
  assert_true(!schema_validator_ok("{\"exclusiveMinimum\": 5}", "5"))
  assert_true(schema_validator_ok("{\"exclusiveMaximum\": 5}", "4"))
  assert_true(!schema_validator_ok("{\"exclusiveMaximum\": 5}", "5"))
}

///|
test "r16: multipleOf passes, fails and rejects zero divisor" {
  assert_true(schema_validator_ok("{\"multipleOf\": 3}", "9"))
  assert_true(schema_validator_ok("{\"multipleOf\": 0.5}", "2.5"))
  assert_true(!schema_validator_ok("{\"multipleOf\": 3}", "10"))
  assert_true(
    schema_validator_has_error("{\"multipleOf\": 0}", "9", "must not be zero"),
  )
}

///|
test "r16: non-numeric minimum is a schema error" {
  assert_true(
    schema_validator_has_error(
      "{\"minimum\": \"5\"}", "9", "schema \"minimum\" must be a number",
    ),
  )
}

///|
test "r16: minLength and maxLength" {
  assert_true(schema_validator_ok("{\"minLength\": 2}", "\"ab\""))
  assert_true(!schema_validator_ok("{\"minLength\": 2}", "\"a\""))
  assert_true(schema_validator_ok("{\"maxLength\": 2}", "\"ab\""))
  assert_true(!schema_validator_ok("{\"maxLength\": 2}", "\"abc\""))
  assert_true(schema_validator_ok("{\"minLength\": 1}", "\"\"") == false)
}

///|
test "r16: minItems and maxItems" {
  assert_true(schema_validator_ok("{\"minItems\": 1}", "[0]"))
  assert_true(!schema_validator_ok("{\"minItems\": 1}", "[]"))
  assert_true(schema_validator_ok("{\"maxItems\": 2}", "[1, 2]"))
  assert_true(!schema_validator_ok("{\"maxItems\": 2}", "[1, 2, 3]"))
}

///|
test "r16: uniqueItems detects duplicates, including objects" {
  assert_true(schema_validator_ok("{\"uniqueItems\": true}", "[1, 2, 3]"))
  assert_true(!schema_validator_ok("{\"uniqueItems\": true}", "[1, 2, 1]"))
  assert_true(
    !schema_validator_ok("{\"uniqueItems\": true}", "[{\"a\": 1}, {\"a\": 1}]"),
  )
  assert_true(schema_validator_ok("{\"uniqueItems\": false}", "[1, 1]"))
}

///|
test "r16: items validates every item" {
  assert_true(
    schema_validator_ok("{\"items\": {\"type\": \"integer\"}}", "[1, 2, 3]"),
  )
  assert_true(
    !schema_validator_ok(
      "{\"items\": {\"type\": \"integer\"}}", "[1, \"x\", 3]",
    ),
  )
  assert_true(
    schema_validator_has_error(
      "{\"items\": {\"type\": \"integer\"}}", "[1, \"x\"]", "$[1]",
    ),
  )
}

///|
test "r16: prefixItems plus items for the rest" {
  let schema = "{\"prefixItems\": [{\"type\": \"string\"}, {\"type\": \"integer\"}], \"items\": {\"type\": \"boolean\"}}"
  assert_true(schema_validator_ok(schema, "[\"a\", 1, true, false]"))
  assert_true(!schema_validator_ok(schema, "[\"a\", \"b\", true]"))
  assert_true(!schema_validator_ok(schema, "[\"a\", 1, 2]"))
}

///|
test "r16: contains, minContains and maxContains" {
  assert_true(
    schema_validator_ok("{\"contains\": {\"type\": \"integer\"}}", "[\"a\", 2]"),
  )
  assert_true(
    !schema_validator_ok(
      "{\"contains\": {\"type\": \"integer\"}}", "[\"a\", \"b\"]",
    ),
  )
  assert_true(
    schema_validator_ok(
      "{\"contains\": {\"type\": \"integer\"}, \"minContains\": 2}", "[1, 2, \"a\"]",
    ),
  )
  assert_true(
    !schema_validator_ok(
      "{\"contains\": {\"type\": \"integer\"}, \"minContains\": 2}", "[1, \"a\"]",
    ),
  )
  assert_true(
    !schema_validator_ok(
      "{\"contains\": {\"type\": \"integer\"}, \"maxContains\": 1}", "[1, 2]",
    ),
  )
}

///|
test "r16: required reports every missing property" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"]}"
  assert_true(schema_validator_ok(schema, "{\"name\": \"x\", \"port\": 1}"))
  let errors = schema_validator_errors(schema, "{}")
  assert_eq(errors.length(), 2)
  assert_true(
    schema_validator_has_error(
      schema, "{\"name\": \"x\"}", "missing required property \"port\"",
    ),
  )
}

///|
test "r16: required that is not an array of strings is a schema error" {
  assert_true(
    schema_validator_has_error(
      "{\"required\": \"name\"}", "{}", "schema \"required\" must be an array",
    ),
  )
  assert_true(
    schema_validator_has_error(
      "{\"required\": [1]}", "{}", "schema \"required\" must be an array of strings",
    ),
  )
}

///|
test "r16: properties validates nested values with dotted paths" {
  let schema = "{\"properties\": {\"server\": {\"properties\": {\"port\": {\"type\": \"integer\", \"minimum\": 1}}}}}"
  assert_true(schema_validator_ok(schema, "{\"server\": {\"port\": 8080}}"))
  assert_true(
    schema_validator_has_error(
      schema, "{\"server\": {\"port\": 0}}", "$.server.port",
    ),
  )
  assert_true(schema_validator_ok(schema, "{\"other\": 1}"))
}

///|
test "r16: additionalProperties false rejects extras" {
  let schema = "{\"properties\": {\"a\": {}}, \"additionalProperties\": false}"
  assert_true(schema_validator_ok(schema, "{\"a\": 1}"))
  assert_true(!schema_validator_ok(schema, "{\"a\": 1, \"b\": 2}"))
  assert_true(
    schema_validator_has_error(
      schema, "{\"b\": 2}", "additional property \"b\" is not allowed",
    ),
  )
}

///|
test "r16: additionalProperties as a schema validates extras" {
  let schema = "{\"properties\": {\"a\": {}}, \"additionalProperties\": {\"type\": \"string\"}}"
  assert_true(schema_validator_ok(schema, "{\"a\": 1, \"b\": \"x\"}"))
  assert_true(!schema_validator_ok(schema, "{\"a\": 1, \"b\": 2}"))
}

///|
test "r16: minProperties and maxProperties" {
  assert_true(
    schema_validator_ok("{\"minProperties\": 2}", "{\"a\": 1, \"b\": 2}"),
  )
  assert_true(!schema_validator_ok("{\"minProperties\": 2}", "{\"a\": 1}"))
  assert_true(schema_validator_ok("{\"maxProperties\": 1}", "{\"a\": 1}"))
  assert_true(
    !schema_validator_ok("{\"maxProperties\": 1}", "{\"a\": 1, \"b\": 2}"),
  )
}

///|
test "r16: dependentRequired" {
  let schema = "{\"dependentRequired\": {\"credit_card\": [\"billing_address\"]}}"
  assert_true(
    schema_validator_ok(
      schema, "{\"credit_card\": \"x\", \"billing_address\": \"y\"}",
    ),
  )
  assert_true(!schema_validator_ok(schema, "{\"credit_card\": \"x\"}"))
  assert_true(schema_validator_ok(schema, "{\"name\": \"x\"}"))
}

///|
test "r16: dependentSchemas" {
  let schema = "{\"dependentSchemas\": {\"a\": {\"required\": [\"b\"]}}}"
  assert_true(schema_validator_ok(schema, "{\"a\": 1, \"b\": 2}"))
  assert_true(!schema_validator_ok(schema, "{\"a\": 1}"))
  assert_true(schema_validator_ok(schema, "{\"c\": 1}"))
}

///|
test "r16: boolean schemas true and false" {
  assert_true(schema_validator_ok("true", "1"))
  assert_true(schema_validator_ok("true", "\"anything\""))
  assert_true(!schema_validator_ok("false", "1"))
  assert_true(schema_validator_has_error("false", "null", "false schema"))
}

///|
test "r16: non-object non-boolean schema is an error" {
  assert_true(
    schema_validator_has_error(
      "\"just a string\"", "1", "schema must be an object or a boolean",
    ),
  )
  assert_true(
    schema_validator_has_error(
      "42", "1", "schema must be an object or a boolean",
    ),
  )
}

///|
test "r16: empty schema accepts everything" {
  assert_true(schema_validator_ok("{}", "1"))
  assert_true(schema_validator_ok("{}", "null"))
  assert_true(schema_validator_ok("{}", "{\"a\": [1, {\"b\": 2}]}"))
}

///|
test "r16: format is ignored, as documented; pattern is enforced since r17" {
  assert_true(
    schema_validator_ok(
      "{\"type\": \"string\", \"format\": \"email\"}", "\"not-an-email\"",
    ),
  )
  assert_true(
    schema_validator_ok(
      "{\"type\": \"string\", \"pattern\": \"^a+$\"}", "\"aaa\"",
    ),
  )
  assert_true(
    !schema_validator_ok(
      "{\"type\": \"string\", \"pattern\": \"^a+$\"}", "\"bbb\"",
    ),
  )
}

///|
test "r16: validate_text parses both sides" {
  match
    @moonmark.json_schema_validate_text("{\"a\": 1}", "{\"type\": \"object\"}") {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.json_schema_validate_text("{\"a\": 1}", "{\"type\": \"string\"}") {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
  match @moonmark.json_schema_validate_text("not json", "{}") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("document is not valid JSON"))
  }
  match @moonmark.json_schema_validate_text("{}", "not json") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("schema is not valid JSON"))
  }
}

///|
test "r16: is_valid helper" {
  assert_true(
    @moonmark.json_schema_is_valid(
      schema_validator_v("1"),
      schema_validator_v("{\"type\": \"integer\"}"),
    ),
  )
  assert_true(
    !@moonmark.json_schema_is_valid(
      schema_validator_v("\"x\""),
      schema_validator_v("{\"type\": \"integer\"}"),
    ),
  )
}

///|
test "r16: realistic config schema, valid document" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"], \"properties\": {\"name\": {\"type\": \"string\", \"minLength\": 1}, \"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}, \"tags\": {\"type\": \"array\", \"items\": {\"type\": \"string\"}, \"uniqueItems\": true}}, \"additionalProperties\": false}"
  assert_true(
    schema_validator_ok(
      schema, "{\"name\": \"moonmark\", \"port\": 8080, \"tags\": [\"md\", \"toml\"]}",
    ),
  )
}

///|
test "r16: realistic config schema, missing and out-of-range fields" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"], \"properties\": {\"name\": {\"type\": \"string\", \"minLength\": 1}, \"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}, \"additionalProperties\": false}"
  assert_true(
    schema_validator_has_error(
      schema, "{\"port\": 8080}", "missing required property \"name\"",
    ),
  )
  assert_true(
    schema_validator_has_error(
      schema, "{\"name\": \"x\", \"port\": 0}", "$.port",
    ),
  )
  assert_true(
    schema_validator_has_error(
      schema, "{\"name\": \"x\", \"port\": 70000}", "$.port",
    ),
  )
  assert_true(
    schema_validator_has_error(
      schema, "{\"name\": \"x\", \"port\": 80, \"debug\": true}", "additional property \"debug\"",
    ),
  )
}

///|
test "r16: TOML document validated against a JSON Schema" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"], \"properties\": {\"name\": {\"type\": \"string\"}, \"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}}"
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\nport = 8080\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\nport = 0\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
}

///|
test "r16: TOML validation reports missing required keys" {
  let schema = "{\"type\": \"object\", \"required\": [\"name\", \"port\"]}"
  match
    @moonmark.toml_schema_validate_text(
      "name = \"moonmark\"\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) =>
      assert_true(
        errors.length() == 1 &&
        errors[0].contains("missing required property \"port\""),
      )
    Err(_) => assert_true(false)
  }
}

///|
test "r16: TOML validation rejects invalid TOML and invalid schema" {
  let schema = "{\"type\": \"object\"}"
  match
    @moonmark.toml_schema_validate_text(
      "name = \n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("TOML is not valid"))
  }
  match
    @moonmark.toml_schema_validate_text(
      "name = \"x\"\n",
      "not json",
      @moonmark.TomlVersion::V10,
    ) {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("schema is not valid JSON"))
  }
}

///|
test "r16: TOML datetime converts to a string for schema checks" {
  let schema = "{\"properties\": {\"date\": {\"type\": \"string\"}}}"
  match
    @moonmark.toml_schema_validate_text(
      "date = 1979-05-27\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  let int_schema = "{\"properties\": {\"date\": {\"type\": \"integer\"}}}"
  match
    @moonmark.toml_schema_validate_text(
      "date = 1979-05-27\n",
      int_schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
}

///|
test "r16: TOML v1.1 document validated the same way" {
  let schema = "{\"type\": \"object\", \"properties\": {\"a\": {\"type\": \"integer\"}}}"
  match
    @moonmark.toml_schema_validate_text(
      "a = 0x10\n",
      schema,
      @moonmark.TomlVersion::V11,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
}

///|
test "r16: TOML null has no JSON spelling, validation reports it" {
  // A TOML document cannot contain null, but a JSON document
  // converted to TOML and back is a different story; here the
  // direct check is that a JSON null document against an
  // object schema fails with a type error, not a crash.
  assert_true(
    schema_validator_has_error(
      "{\"type\": \"object\"}", "null", "expected type object, got null",
    ),
  )
}

///|
test "r16: deep nested path in errors" {
  let schema = "{\"properties\": {\"a\": {\"properties\": {\"b\": {\"items\": {\"properties\": {\"c\": {\"type\": \"string\"}}}}}}}}"
  assert_true(
    schema_validator_has_error(
      schema, "{\"a\": {\"b\": [{\"c\": 1}]}}", "$.a.b[0].c",
    ),
  )
}

///|
test "r16: multiple errors are all reported, not just the first" {
  let errors = schema_validator_errors(
    "{\"required\": [\"a\", \"b\", \"c\"]}", "{}",
  )
  assert_eq(errors.length(), 3)
  let errors2 = schema_validator_errors(
    "{\"properties\": {\"x\": {\"minimum\": 10}, \"y\": {\"minimum\": 10}}}", "{\"x\": 1, \"y\": 2}",
  )
  assert_eq(errors2.length(), 2)
}

///|
test "r16: new JSONTestSuite y cases parse" {
  assert_true(schema_validator_parse_ok("[123.456789]"))
  assert_true(schema_validator_parse_ok("{}"))
  assert_true(schema_validator_parse_ok("[\"π\"]"))
  assert_true(schema_validator_parse_ok("[\"\\uA66D\"]"))
  assert_true(schema_validator_parse_ok("null"))
  assert_true(schema_validator_parse_ok("[\"\\\\n\"]"))
  assert_true(schema_validator_parse_ok("\"asd\""))
  assert_true(schema_validator_parse_ok("{\"a\":[]}"))
  assert_true(schema_validator_parse_ok("[\"\\u0012\"]"))
  assert_true(schema_validator_parse_ok("[\"asd\"]"))
  assert_true(schema_validator_parse_ok("[123e45]"))
}

///|
test "r16: new JSONTestSuite n cases are rejected" {
  assert_true(schema_validator_parse_err("[012]"))
  assert_true(schema_validator_parse_err("[1.]"))
  assert_true(schema_validator_parse_err("1]"))
  assert_true(schema_validator_parse_err("{\"a\":\"b\"}/**/"))
  assert_true(schema_validator_parse_err("[2.e3]"))
  assert_true(schema_validator_parse_err("[-.123]"))
  assert_true(schema_validator_parse_err("[][]"))
  assert_true(schema_validator_parse_err("[\"\\uqqqq\"]"))
  assert_true(schema_validator_parse_err("2@"))
  assert_true(schema_validator_parse_err("{\"a\":\"b\"}//"))
  assert_true(schema_validator_parse_err("{\"a\":\"b\"}#"))
  assert_true(schema_validator_parse_err("{}}"))
  assert_true(schema_validator_parse_err("[\"\",]"))
}

///|
test "r16: new JSONTestSuite control-character n cases are rejected" {
  assert_true(schema_validator_parse_err("[\"new\n\nline\"]"))
  assert_true(schema_validator_parse_err("[\"\t\"]"))
}

///|
test "r16: schema on a large generated object" {
  let parts = []
  let mut i = 0
  while i < 200 {
    parts.push("\"k" + i.to_string() + "\": " + i.to_string())
    i += 1
  }
  let doc = "{" + parts.join(", ") + "}"
  assert_true(
    schema_validator_ok("{\"type\": \"object\", \"minProperties\": 100}", doc),
  )
  assert_true(
    !schema_validator_ok("{\"type\": \"object\", \"maxProperties\": 100}", doc),
  )
}

///|
test "r16: schema with nested arrays of objects" {
  let schema = "{\"type\": \"array\", \"items\": {\"type\": \"object\", \"required\": [\"id\"], \"properties\": {\"id\": {\"type\": \"integer\"}}}}"
  assert_true(schema_validator_ok(schema, "[{\"id\": 1}, {\"id\": 2}]"))
  assert_true(schema_validator_has_error(schema, "[{\"id\": 1}, {}]", "$[1]"))
}

///|
test "r16: enum of objects and arrays" {
  assert_true(schema_validator_ok("{\"enum\": [[1, 2], {\"a\": 1}]}", "[1, 2]"))
  assert_true(
    !schema_validator_ok("{\"enum\": [[1, 2], {\"a\": 1}]}", "[1, 3]"),
  )
}

///|
test "r16: allOf with nested object schemas" {
  let schema = "{\"allOf\": [{\"required\": [\"a\"]}, {\"required\": [\"b\"]}]}"
  assert_true(schema_validator_ok(schema, "{\"a\": 1, \"b\": 2}"))
  assert_true(!schema_validator_ok(schema, "{\"a\": 1}"))
}

///|
test "r16: schema validates TOML arrays and nested tables" {
  let schema = "{\"properties\": {\"tags\": {\"type\": \"array\", \"minItems\": 1, \"items\": {\"type\": \"string\"}}, \"server\": {\"properties\": {\"port\": {\"type\": \"integer\"}}}}}"
  match
    @moonmark.toml_schema_validate_text(
      "tags = [\"a\", \"b\"]\n[server]\nport = 80\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "tags = []\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
}
