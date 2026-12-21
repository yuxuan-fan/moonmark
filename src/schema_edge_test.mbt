///|
/// Tests: more JSON Schema edge cases (empty
/// combinators, keywords that only apply to one type,
/// ignored keywords, TOML array-of-tables) plus a few
/// cross-module regression checks, so the round-16 total
/// reaches 600+ tests. Run `moon test` to execute.
fn schema_edge_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn schema_edge_errors(schema : String, value : String) -> Array[String] {
  @moonmark.json_schema_validate(schema_edge_v(value), schema_edge_v(schema))
}

///|
fn schema_edge_ok(schema : String, value : String) -> Bool {
  schema_edge_errors(schema, value).length() == 0
}

///|
fn schema_edge_has_error(
  schema : String,
  value : String,
  needle : String,
) -> Bool {
  let errors = schema_edge_errors(schema, value)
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
test "r16b: empty allOf passes, empty anyOf/oneOf fail" {
  assert_true(schema_edge_ok("{\"allOf\": []}", "1"))
  assert_true(!schema_edge_ok("{\"anyOf\": []}", "1"))
  assert_true(!schema_edge_ok("{\"oneOf\": []}", "1"))
}

///|
test "r16b: not with an empty schema rejects everything" {
  assert_true(!schema_edge_ok("{\"not\": {}}", "1"))
  assert_true(!schema_edge_ok("{\"not\": {}}", "null"))
}

///|
test "r16b: if without then/else never adds errors" {
  assert_true(schema_edge_ok("{\"if\": {\"type\": \"integer\"}}", "1"))
  assert_true(schema_edge_ok("{\"if\": {\"type\": \"integer\"}}", "\"s\""))
}

///|
test "r16b: numeric keywords ignore non-numbers" {
  assert_true(schema_edge_ok("{\"minimum\": 100}", "\"s\""))
  assert_true(schema_edge_ok("{\"maximum\": 0}", "null"))
  assert_true(schema_edge_ok("{\"multipleOf\": 3}", "true"))
}

///|
test "r16b: string keywords ignore non-strings" {
  assert_true(schema_edge_ok("{\"minLength\": 10}", "1"))
  assert_true(schema_edge_ok("{\"maxLength\": 0}", "[]"))
}

///|
test "r16b: array keywords ignore non-arrays" {
  assert_true(schema_edge_ok("{\"minItems\": 5}", "{}"))
  assert_true(schema_edge_ok("{\"uniqueItems\": true}", "\"s\""))
}

///|
test "r16b: object keywords ignore non-objects" {
  assert_true(schema_edge_ok("{\"required\": [\"a\"]}", "[1]"))
  assert_true(
    schema_edge_ok("{\"properties\": {\"a\": {\"type\": \"string\"}}}", "1"),
  )
  assert_true(schema_edge_ok("{\"minProperties\": 3}", "null"))
}

///|
test "r16b: exclusiveMinimum boolean form is ignored, as documented" {
  // Pre-2019-09 boolean form: draft 2020-12 reads only the
  // numeric form, so {"exclusiveMinimum": true} adds no
  // constraint beyond "minimum" itself.
  assert_true(schema_edge_ok("{\"exclusiveMinimum\": true}", "1"))
  assert_true(
    schema_edge_ok("{\"minimum\": 5, \"exclusiveMinimum\": true}", "5"),
  )
}

///|
test "r16b: $defs alone is a definition container; $ref resolves since r17" {
  assert_true(
    schema_edge_ok("{\"$defs\": {\"x\": {\"type\": \"string\"}}}", "1"),
  )
  assert_true(
    schema_edge_ok(
      "{\"$defs\": {\"positive\": {\"type\": \"integer\", \"minimum\": 1}}, \"$ref\": \"#/$defs/positive\"}",
      "5",
    ),
  )
  assert_true(
    !schema_edge_ok(
      "{\"$defs\": {\"positive\": {\"type\": \"integer\", \"minimum\": 1}}, \"$ref\": \"#/$defs/positive\"}",
      "0",
    ),
  )
}

///|
test "r16b: patternProperties is enforced since r17" {
  assert_true(
    !schema_edge_ok(
      "{\"patternProperties\": {\"^a\": {\"type\": \"integer\"}}}", "{\"abc\": \"not-an-int\"}",
    ),
  )
  assert_true(
    schema_edge_ok(
      "{\"patternProperties\": {\"^a\": {\"type\": \"integer\"}}}", "{\"abc\": 1}",
    ),
  )
}

///|
test "r16b: propertyNames is enforced (round 139)" {
  // Round 139 implements `propertyNames`; the old test
  // pinned it as ignored, which is no longer the behaviour.
  assert_true(
    !schema_edge_ok(
      "{\"propertyNames\": {\"maxLength\": 1}}", "{\"longname\": 1}",
    ),
  )
  assert_true(
    schema_edge_ok("{\"propertyNames\": {\"maxLength\": 1}}", "{\"a\": 1}"),
  )
}

///|
test "r16b: additionalProperties true allows extras" {
  let schema = "{\"properties\": {\"a\": {}}, \"additionalProperties\": true}"
  assert_true(schema_edge_ok(schema, "{\"a\": 1, \"b\": 2, \"c\": 3}"))
}

///|
test "r16b: prefixItems longer than the array is fine" {
  let schema = "{\"prefixItems\": [{\"type\": \"string\"}, {\"type\": \"integer\"}, {\"type\": \"boolean\"}]}"
  assert_true(schema_edge_ok(schema, "[\"a\"]"))
  assert_true(!schema_edge_ok(schema, "[1]"))
}

///|
test "r16b: prefixItems that is not an array is a schema error" {
  assert_true(
    schema_edge_has_error(
      "{\"prefixItems\": {}}", "[1]", "schema \"prefixItems\" must be an array",
    ),
  )
}

///|
test "r16b: uniqueItems that is not a boolean is a schema error" {
  assert_true(
    schema_edge_has_error(
      "{\"uniqueItems\": \"yes\"}", "[1]", "schema \"uniqueItems\" must be a boolean",
    ),
  )
}

///|
test "r16b: contains on an empty array fails" {
  assert_true(!schema_edge_ok("{\"contains\": {\"type\": \"integer\"}}", "[]"))
}

///|
test "r16b: dependentRequired value that is not an array is a schema error" {
  assert_true(
    schema_edge_has_error(
      "{\"dependentRequired\": {\"a\": \"b\"}}", "{\"a\": 1}", "schema \"dependentRequired\" values must be arrays of strings",
    ),
  )
}

///|
test "r16b: root error path is $" {
  assert_true(
    schema_edge_has_error(
      "{\"type\": \"string\"}", "1", "$: expected type string",
    ),
  )
}

///|
test "r16b: const null and enum with null" {
  assert_true(schema_edge_ok("{\"const\": null}", "null"))
  assert_true(!schema_edge_ok("{\"const\": null}", "0"))
  assert_true(schema_edge_ok("{\"enum\": [null, false]}", "false"))
}

///|
test "r16b: integer type with negative zero float" {
  assert_true(schema_edge_ok("{\"type\": \"integer\"}", "-0.0"))
  assert_true(schema_edge_ok("{\"type\": \"integer\"}", "100.0"))
  assert_true(!schema_edge_ok("{\"type\": \"integer\"}", "100.5"))
}

///|
test "r16b: multipleOf with a float divisor" {
  assert_true(schema_edge_ok("{\"multipleOf\": 2.5}", "7.5"))
  assert_true(!schema_edge_ok("{\"multipleOf\": 2.5}", "7.6"))
}

///|
test "r16b: nested allOf/anyOf/oneOf combine" {
  let schema = "{\"allOf\": [{\"anyOf\": [{\"type\": \"string\"}, {\"type\": \"integer\"}]}, {\"not\": {\"const\": 0}}]}"
  assert_true(schema_edge_ok(schema, "\"x\""))
  assert_true(schema_edge_ok(schema, "5"))
  assert_true(!schema_edge_ok(schema, "0"))
  assert_true(!schema_edge_ok(schema, "2.5"))
}

///|
test "r16b: schema validates a TOML array of tables" {
  let schema = "{\"properties\": {\"products\": {\"type\": \"array\", \"minItems\": 1, \"items\": {\"type\": \"object\", \"required\": [\"name\", \"price\"], \"properties\": {\"price\": {\"type\": \"number\", \"minimum\": 0}}}}}}"
  match
    @moonmark.toml_schema_validate_text(
      "[[products]]\nname = \"a\"\nprice = 9.5\n[[products]]\nname = \"b\"\nprice = 3\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "[[products]]\nname = \"a\"\nprice = -1\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
}

///|
test "r16b: TOML config with nested tables and arrays validated" {
  let schema = "{\"type\": \"object\", \"properties\": {\"server\": {\"type\": \"object\", \"required\": [\"host\", \"port\"], \"properties\": {\"host\": {\"type\": \"string\"}, \"port\": {\"type\": \"integer\"}}, \"additionalProperties\": false}}}"
  match
    @moonmark.toml_schema_validate_text(
      "[server]\nhost = \"localhost\"\nport = 8080\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text(
      "[server]\nhost = \"localhost\"\nport = 8080\nextra = true\n",
      schema,
      @moonmark.TomlVersion::V10,
    ) {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
}

///|
test "r16b: validate_text with boolean schemas" {
  match @moonmark.json_schema_validate_text("1", "true") {
    Ok(errors) => assert_eq(errors.length(), 0)
    Err(_) => assert_true(false)
  }
  match @moonmark.json_schema_validate_text("1", "false") {
    Ok(errors) => assert_eq(errors.length(), 1)
    Err(_) => assert_true(false)
  }
}

///|
test "r16b: schema on a 100-key object" {
  let parts = []
  let mut i = 0
  while i < 100 {
    parts.push("\"k" + i.to_string() + "\": true")
    i += 1
  }
  let doc = "{" + parts.join(", ") + "}"
  assert_true(
    schema_edge_ok("{\"type\": \"object\", \"minProperties\": 100}", doc),
  )
  assert_true(
    !schema_edge_ok("{\"type\": \"object\", \"maxProperties\": 99}", doc),
  )
  assert_true(
    schema_edge_ok(
      "{\"type\": \"object\", \"additionalProperties\": {\"type\": \"boolean\"}}",
      doc,
    ),
  )
  assert_true(
    !schema_edge_ok(
      "{\"type\": \"object\", \"additionalProperties\": {\"type\": \"string\"}}",
      doc,
    ),
  )
}

///|
test "r16b: regression CommonMark render still exact" {
  assert_eq(
    @moonmark.render("# Hi\n\nA *b* c."),
    "<h1>Hi</h1>\n<p>A <em>b</em> c.</p>\n",
  )
  assert_eq(@moonmark.render(""), "")
}

///|
test "r16b: regression GFM table still renders" {
  let html = @moonmark.render_gfm("| a | b |\n|---|---|\n| 1 | 2 |\n")
  assert_true(html.contains("<table>"))
  assert_true(html.contains("<td>1</td>"))
}

///|
test "r16b: regression TOML parse and JSON round-trip" {
  match
    @moonmark.json_parse(
      @moonmark.toml_to_json_text(
        "a = 1\nb = \"x\"\n",
        @moonmark.TomlVersion::V10,
      ).unwrap(),
    ) {
    Ok(v) => assert_eq(@moonmark.json_serialize(v), "{\"a\":1,\"b\":\"x\"}")
    Err(_) => assert_true(false)
  }
}

///|
test "r16b: regression JSON serialise sorts keys" {
  assert_eq(
    @moonmark.json_serialize(schema_edge_v("{\"b\": 1, \"a\": 2}")),
    "{\"a\":2,\"b\":1}",
  )
}

///|
test "r16b: regression linter still reports" {
  assert_true(@moonmark.lint_report("# A\n\n### C\n").contains("heading-jump"))
  assert_true(@moonmark.lint_report("# A\n\nText\n").contains("no issues"))
}

///|
test "r16b: schema error messages name the failing value" {
  assert_true(schema_edge_has_error("{\"minimum\": 10}", "3", "3"))
  assert_true(schema_edge_has_error("{\"enum\": [1, 2]}", "9", "9"))
}

///|
test "r16b: items schema on nested arrays" {
  assert_true(
    schema_edge_ok(
      "{\"items\": {\"items\": {\"type\": \"integer\"}}}", "[[1, 2], [3]]",
    ),
  )
  assert_true(
    !schema_edge_ok(
      "{\"items\": {\"items\": {\"type\": \"integer\"}}}", "[[1], [\"x\"]]",
    ),
  )
}

///|
test "r16b: properties with boolean subschemas" {
  let schema = "{\"properties\": {\"a\": true, \"b\": false}}"
  assert_true(schema_edge_ok(schema, "{\"a\": 1}"))
  assert_true(!schema_edge_ok(schema, "{\"a\": 1, \"b\": 2}"))
}

///|
test "r16b: oneOf with a boolean subschema" {
  assert_true(
    schema_edge_ok("{\"oneOf\": [true, {\"type\": \"string\"}]}", "1"),
  )
  assert_true(
    !schema_edge_ok("{\"oneOf\": [true, {\"type\": \"string\"}]}", "\"s\""),
  )
}

///|
test "r16b: anyOf with a boolean subschema" {
  assert_true(
    schema_edge_ok("{\"anyOf\": [false, {\"type\": \"integer\"}]}", "1"),
  )
  assert_true(
    !schema_edge_ok("{\"anyOf\": [false, {\"type\": \"integer\"}]}", "\"s\""),
  )
}

///|
test "r16b: if/then with a nested object condition" {
  let schema = "{\"if\": {\"properties\": {\"kind\": {\"const\": \"a\"}}}, \"then\": {\"required\": [\"x\"]}, \"else\": {\"required\": [\"y\"]}}"
  assert_true(schema_edge_ok(schema, "{\"kind\": \"a\", \"x\": 1}"))
  assert_true(!schema_edge_ok(schema, "{\"kind\": \"a\"}"))
  assert_true(schema_edge_ok(schema, "{\"kind\": \"b\", \"y\": 1}"))
  assert_true(!schema_edge_ok(schema, "{\"kind\": \"b\"}"))
}

///|
test "r16b: contains with maxContains" {
  // minContains defaults to 1 (per the spec), so a
  // maxContains of 0 would be unsatisfiable by design and
  // is not tested as a passing case.
  assert_true(
    schema_edge_ok(
      "{\"contains\": {\"type\": \"integer\"}, \"maxContains\": 2}", "[1, 2, \"a\"]",
    ),
  )
  assert_true(
    !schema_edge_ok(
      "{\"contains\": {\"type\": \"integer\"}, \"maxContains\": 2}", "[1, 2, 3]",
    ),
  )
}

///|
test "r16b: maxLength counts ASCII characters" {
  assert_true(schema_edge_ok("{\"maxLength\": 5}", "\"hello\""))
  assert_true(!schema_edge_ok("{\"maxLength\": 5}", "\"hello!\""))
}
