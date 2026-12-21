///|
/// Tests: JSON Schema `$ref` / `$defs`,
/// `pattern` / `patternProperties` (see `schema.mbt` and
/// `pattern.mbt`), plus a deterministic mutation fuzz over
/// the schema validator itself: random schemas (with
/// `$ref`, `pattern` and combinators) against random
/// documents must never crash, hang, or return a
/// non-deterministic result. Run `moon test` to execute.
fn schema_ref_pattern_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn schema_ref_pattern_errors(schema : String, value : String) -> Array[String] {
  @moonmark.json_schema_validate(
    schema_ref_pattern_v(value),
    schema_ref_pattern_v(schema),
  )
}

///|
fn schema_ref_pattern_ok(schema : String, value : String) -> Bool {
  schema_ref_pattern_errors(schema, value).length() == 0
}

///|
fn schema_ref_pattern_has_error(
  schema : String,
  value : String,
  needle : String,
) -> Bool {
  let errors = schema_ref_pattern_errors(schema, value)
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

// ---------------------------------------------------------------------
// $ref / $defs
// ---------------------------------------------------------------------

///|
test "r17: ref to a def in $defs" {
  let schema = "{\"$defs\": {\"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}, \"$ref\": \"#/$defs/port\"}"
  assert_true(schema_ref_pattern_ok(schema, "8080"))
  assert_true(!schema_ref_pattern_ok(schema, "0"))
  assert_true(!schema_ref_pattern_ok(schema, "\"x\""))
}

///|
test "r17: ref to the whole root with #" {
  // "#" is referenced from inside `properties`, so each
  // follow consumes one document level and terminates.
  let schema = "{\"type\": \"object\", \"required\": [\"a\"], \"properties\": {\"a\": {\"type\": \"integer\"}, \"b\": {\"$ref\": \"#\"}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"a\": 1, \"b\": {\"a\": 2}}"))
  assert_true(
    !schema_ref_pattern_ok(schema, "{\"a\": 1, \"b\": {\"a\": \"x\"}}"),
  )
  assert_true(!schema_ref_pattern_ok(schema, "{\"a\": 1, \"b\": {}}"))
}

///|
test "r17: ref sibling keywords still apply" {
  // $ref says integer, the sibling says minimum 10:
  // both must hold.
  let schema = "{\"$defs\": {\"n\": {\"type\": \"integer\"}}, \"$ref\": \"#/$defs/n\", \"minimum\": 10}"
  assert_true(schema_ref_pattern_ok(schema, "20"))
  assert_true(!schema_ref_pattern_ok(schema, "5"))
  assert_true(!schema_ref_pattern_ok(schema, "\"s\""))
}

///|
test "r17: ref inside properties and items" {
  let schema = "{\"$defs\": {\"name\": {\"type\": \"string\", \"minLength\": 1}}, \"properties\": {\"name\": {\"$ref\": \"#/$defs/name\"}, \"tags\": {\"type\": \"array\", \"items\": {\"$ref\": \"#/$defs/name\"}}}}"
  assert_true(
    schema_ref_pattern_ok(schema, "{\"name\": \"x\", \"tags\": [\"a\", \"b\"]}"),
  )
  assert_true(
    !schema_ref_pattern_ok(schema, "{\"name\": \"\", \"tags\": [\"a\"]}"),
  )
  assert_true(
    !schema_ref_pattern_ok(schema, "{\"name\": \"x\", \"tags\": [\"\"]}"),
  )
}

///|
test "r17: ref into a nested pointer path" {
  let schema = "{\"properties\": {\"server\": {\"$ref\": \"#/definitions/server\"}}, \"definitions\": {\"server\": {\"type\": \"object\", \"required\": [\"port\"], \"properties\": {\"port\": {\"type\": \"integer\"}}}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"server\": {\"port\": 80}}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"server\": {}}"))
}

///|
test "r17: ref pointer unescapes tilde and slash" {
  // Keys "a~b" and "a/b" need ~0 and ~1 in the pointer.
  let schema = "{\"$defs\": {\"a~b\": {\"const\": 1}, \"a/b\": {\"const\": 2}}, \"properties\": {\"x\": {\"$ref\": \"#/$defs/a~0b\"}, \"y\": {\"$ref\": \"#/$defs/a~1b\"}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"x\": 1, \"y\": 2}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"x\": 2, \"y\": 2}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"x\": 1, \"y\": 1}"))
}

///|
test "r17: ref to an array index" {
  let schema = "{\"allOf\": [{\"type\": \"string\"}, {\"minLength\": 2}], \"$ref\": \"#/allOf/0\"}"
  assert_true(schema_ref_pattern_ok(schema, "\"ab\""))
  assert_true(!schema_ref_pattern_ok(schema, "1"))
}

///|
test "r17: ref inside combinators" {
  let schema = "{\"$defs\": {\"s\": {\"type\": \"string\"}}, \"anyOf\": [{\"$ref\": \"#/$defs/s\"}, {\"type\": \"integer\"}]}"
  assert_true(schema_ref_pattern_ok(schema, "\"x\""))
  assert_true(schema_ref_pattern_ok(schema, "3"))
  assert_true(!schema_ref_pattern_ok(schema, "2.5"))
}

///|
test "r17: ref inside if-then" {
  let schema = "{\"$defs\": {\"big\": {\"minimum\": 10}}, \"if\": {\"type\": \"integer\"}, \"then\": {\"$ref\": \"#/$defs/big\"}}"
  assert_true(schema_ref_pattern_ok(schema, "20"))
  assert_true(!schema_ref_pattern_ok(schema, "5"))
  assert_true(schema_ref_pattern_ok(schema, "\"s\""))
}

///|
test "r17: dangling ref is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": \"#/definitions/missing\"}", "1", "cannot be resolved",
    ),
  )
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": \"#/a/b/c\"}", "1", "cannot be resolved",
    ),
  )
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": \"#/allOf/9\"}", "1", "cannot be resolved",
    ),
  )
}

///|
test "r17: unregistered external ref is a schema error, not a silent pass" {
  // External references resolve through a SchemaRegistry
  // (round 139); a document that was never registered is
  // still a schema error — the validator never pretends an
  // unfetched schema passed.
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": \"https://example.com/schema.json\"}", "1", "is not registered",
    ),
  )
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": \"other.json#/defs/x\"}", "1", "is not registered",
    ),
  )
}

///|
test "r17: dangling plain-name fragment ref is a schema error" {
  // Plain-name fragments resolve to $anchor (round 139);
  // a name nothing defines is still a dangling reference.
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": \"#foo\"}", "1", "no $anchor \"foo\"",
    ),
  )
}

///|
test "r17: invalid pointer escape in ref is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$defs\": {}, \"$ref\": \"#/$defs/a~2b\"}", "1", "invalid JSON Pointer escape",
    ),
  )
}

///|
test "r17: non-string ref is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"$ref\": 3}", "1", "schema \"$ref\" must be a string",
    ),
  )
}

///|
test "r17: ref to a boolean subschema" {
  assert_true(
    schema_ref_pattern_ok(
      "{\"$defs\": {\"never\": false}, \"$ref\": \"#/$defs/never\"}", "1",
    ) ==
    false,
  )
  assert_true(
    schema_ref_pattern_ok(
      "{\"$defs\": {\"any\": true}, \"$ref\": \"#/$defs/any\"}", "1",
    ),
  )
}

///|
test "r17: recursive tree schema validates nested documents" {
  let schema = "{\"$defs\": {\"node\": {\"type\": \"object\", \"required\": [\"v\"], \"properties\": {\"v\": {\"type\": \"integer\"}, \"next\": {\"$ref\": \"#/$defs/node\"}}}}, \"$ref\": \"#/$defs/node\"}"
  assert_true(schema_ref_pattern_ok(schema, "{\"v\": 1}"))
  assert_true(
    schema_ref_pattern_ok(
      schema, "{\"v\": 1, \"next\": {\"v\": 2, \"next\": {\"v\": 3}}}",
    ),
  )
  assert_true(
    !schema_ref_pattern_ok(
      schema, "{\"v\": 1, \"next\": {\"v\": \"not-an-int\"}}",
    ),
  )
  assert_true(!schema_ref_pattern_ok(schema, "{\"v\": 1, \"next\": {}}"))
}

///|
test "r17: ten-level recursive tree still validates" {
  let schema = "{\"$defs\": {\"node\": {\"type\": \"object\", \"required\": [\"v\"], \"properties\": {\"v\": {\"type\": \"integer\"}, \"next\": {\"$ref\": \"#/$defs/node\"}}}}, \"$ref\": \"#/$defs/node\"}"
  let mut doc = "{\"v\": 0}"
  let mut i = 0
  while i < 10 {
    doc = "{\"v\": " + i.to_string() + ", \"next\": " + doc + "}"
    i += 1
  }
  assert_true(schema_ref_pattern_ok(schema, doc))
}

///|
test "r17: self-referencing schema reports circular ref and ends" {
  // {"$ref": "#"} follows itself forever without
  // consuming any document depth; the depth cap must
  // stop it with a schema error, and this test finishing
  // proves it terminates.
  assert_true(
    schema_ref_pattern_has_error("{\"$ref\": \"#\"}", "1", "circular $ref"),
  )
  assert_true(
    schema_ref_pattern_has_error(
      "{\"type\": \"integer\", \"$ref\": \"#\"}", "1", "circular $ref",
    ),
  )
}

///|
test "r17: mutually referencing defs report circular ref and end" {
  let schema = "{\"$defs\": {\"a\": {\"$ref\": \"#/$defs/b\"}, \"b\": {\"$ref\": \"#/$defs/a\"}}, \"$ref\": \"#/$defs/a\"}"
  assert_true(schema_ref_pattern_has_error(schema, "1", "circular $ref"))
  assert_true(schema_ref_pattern_has_error(schema, "\"s\"", "circular $ref"))
}

///|
test "r17: ref pointing at its own property hits the cap on deep docs" {
  // Each level consumes one document level, so a shallow
  // document ends naturally; a 40-level document follows
  // the same `$ref` 40 times and must hit the depth cap
  // instead of recursing to the bottom.
  let schema = "{\"properties\": {\"child\": {\"$ref\": \"#\"}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"child\": {\"child\": 1}}"))
  let mut doc = "1"
  let mut i = 0
  while i < 40 {
    doc = "{\"child\": " + doc + "}"
    i += 1
  }
  assert_true(schema_ref_pattern_has_error(schema, doc, "circular $ref"))
}

///|
test "r17: ref chain of defs resolves through several hops" {
  let schema = "{\"$defs\": {\"a\": {\"$ref\": \"#/$defs/b\"}, \"b\": {\"$ref\": \"#/$defs/c\"}, \"c\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/a\"}"
  assert_true(schema_ref_pattern_ok(schema, "\"x\""))
  assert_true(!schema_ref_pattern_ok(schema, "1"))
}

// ---------------------------------------------------------------------
// pattern / patternProperties
// ---------------------------------------------------------------------

///|
test "r17: pattern enforces a username shape" {
  let schema = "{\"type\": \"string\", \"pattern\": \"^[a-z][a-z0-9_]{2,15}$\"}"
  assert_true(schema_ref_pattern_ok(schema, "\"moon_mark1\""))
  assert_true(!schema_ref_pattern_ok(schema, "\"1abc\""))
  assert_true(!schema_ref_pattern_ok(schema, "\"ab\""))
  assert_true(!schema_ref_pattern_ok(schema, "\"Moon\""))
}

///|
test "r17: pattern is a search, not an implicit full match" {
  assert_true(schema_ref_pattern_ok("{\"pattern\": \"b\"}", "\"abc\""))
  assert_true(!schema_ref_pattern_ok("{\"pattern\": \"z\"}", "\"abc\""))
  assert_true(schema_ref_pattern_ok("{\"pattern\": \"\\\\d+\"}", "\"abc42\""))
}

///|
test "r17: pattern mismatch error names the path and the pattern" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"properties\": {\"name\": {\"pattern\": \"^a+$\"}}}", "{\"name\": \"bbb\"}",
      "$.name",
    ),
  )
  assert_true(
    schema_ref_pattern_has_error(
      "{\"properties\": {\"name\": {\"pattern\": \"^a+$\"}}}", "{\"name\": \"bbb\"}",
      "^a+$",
    ),
  )
}

///|
test "r17: invalid pattern is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"pattern\": \"(\"}", "\"x\"", "not a valid regular expression",
    ),
  )
  assert_true(
    schema_ref_pattern_has_error(
      "{\"pattern\": \"a{3,2}\"}", "\"x\"", "not a valid regular expression",
    ),
  )
}

///|
test "r17: pattern that is not a string is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"pattern\": 3}", "\"x\"", "schema \"pattern\" must be a string",
    ),
  )
}

///|
test "r17: pattern ignores non-strings" {
  assert_true(schema_ref_pattern_ok("{\"pattern\": \"^a+$\"}", "1"))
  assert_true(schema_ref_pattern_ok("{\"pattern\": \"^a+$\"}", "null"))
  assert_true(schema_ref_pattern_ok("{\"pattern\": \"^a+$\"}", "[\"aaa\"]"))
}

///|
test "r17: patternProperties validates matching names" {
  let schema = "{\"patternProperties\": {\"^x-\": {\"type\": \"integer\"}, \"^s-\": {\"type\": \"string\"}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"x-a\": 1, \"s-b\": \"v\"}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"x-a\": \"not-an-int\"}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"s-b\": 2}"))
  assert_true(schema_ref_pattern_ok(schema, "{\"other\": true}"))
}

///|
test "r17: patternProperties property may match several patterns" {
  let schema = "{\"patternProperties\": {\"^a\": {\"type\": \"integer\"}, \"b$\": {\"minimum\": 10}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"ab\": 20}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"ab\": 5}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"ab\": \"s\"}"))
}

///|
test "r17: additionalProperties ignores patternProperties matches" {
  let schema = "{\"properties\": {\"a\": {}}, \"patternProperties\": {\"^x-\": {}}, \"additionalProperties\": false}"
  assert_true(schema_ref_pattern_ok(schema, "{\"a\": 1, \"x-1\": 2}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"a\": 1, \"y\": 2}"))
  assert_true(
    schema_ref_pattern_has_error(
      schema, "{\"y\": 2}", "additional property \"y\"",
    ),
  )
}

///|
test "r17: additionalProperties schema skips patternProperties matches" {
  let schema = "{\"patternProperties\": {\"^x-\": {\"type\": \"integer\"}}, \"additionalProperties\": {\"type\": \"string\"}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"x-1\": 5, \"other\": \"s\"}"))
  assert_true(
    !schema_ref_pattern_ok(schema, "{\"x-1\": \"s\", \"other\": \"s\"}"),
  )
  assert_true(!schema_ref_pattern_ok(schema, "{\"x-1\": 5, \"other\": 1}"))
}

///|
test "r17: invalid patternProperties pattern is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"patternProperties\": {\"(\": {}}}", "{\"a\": 1}", "not a valid regular expression",
    ),
  )
}

///|
test "r17: patternProperties that is not an object is a schema error" {
  assert_true(
    schema_ref_pattern_has_error(
      "{\"patternProperties\": []}", "{\"a\": 1}", "schema \"patternProperties\" must be an object",
    ),
  )
}

///|
test "r17: pattern and ref combine" {
  let schema = "{\"$defs\": {\"name\": {\"type\": \"string\", \"pattern\": \"^[a-z]+$\"}}, \"properties\": {\"name\": {\"$ref\": \"#/$defs/name\"}}}"
  assert_true(schema_ref_pattern_ok(schema, "{\"name\": \"abc\"}"))
  assert_true(!schema_ref_pattern_ok(schema, "{\"name\": \"ABC\"}"))
}

// ---------------------------------------------------------------------
// Deterministic fuzz over the schema validator
// ---------------------------------------------------------------------

///|
struct R17Rng {
  mut state : Int32
}

///|
fn R17Rng::new(seed : Int32) -> R17Rng {
  R17Rng::{ state: if seed == 0 { 0x17 } else { seed }, }
}

///|
fn R17Rng::next(self : R17Rng) -> Int32 {
  let mut x = self.state
  x = x ^ (x << 13)
  x = x ^ (x >> 17)
  x = x ^ (x << 5)
  self.state = x
  x
}

///|
fn R17Rng::below(self : R17Rng, n : Int32) -> Int32 {
  (self.next() & 0x7FFFFFFF) % n
}

///|
fn schema_ref_pattern_pick(rng : R17Rng, options : Array[String]) -> String {
  options[rng.below(options.length())]
}

///|
/// A random schema fragment, depth-capped so generation
/// always terminates. Includes `$ref` (valid, dangling,
/// external, circular), `pattern` (valid and invalid),
/// combinators, and nested `properties` / `items`.
fn schema_ref_pattern_gen_schema(rng : R17Rng, depth : Int32) -> String {
  if depth <= 0 {
    return schema_ref_pattern_pick(rng, [
      "{\"type\": \"string\"}", "{\"type\": \"integer\"}", "{\"type\": \"number\", \"minimum\": 0}",
      "{\"type\": \"boolean\"}", "{\"type\": \"null\"}", "{\"type\": \"array\"}",
      "{\"type\": \"object\"}", "{\"const\": 1}", "{\"enum\": [1, \"a\", null]}",
      "{\"minLength\": 2}", "{\"pattern\": \"^[a-z]+$\"}", "{\"pattern\": \"\\\\d+\"}",
      "{\"pattern\": \"(\"}", "{\"pattern\": \"a{3,2}\"}", "{\"$ref\": \"#/$defs/x\"}",
      "{\"$ref\": \"#/nope\"}", "{\"$ref\": \"https://example.com/s.json\"}", "true",
      "false", "{}",
    ])
  }
  match rng.below(8) {
    0 =>
      "{\"allOf\": [" +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "]}"
    1 =>
      "{\"anyOf\": [" +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "]}"
    2 =>
      "{\"oneOf\": [" +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "]}"
    3 => "{\"not\": " + schema_ref_pattern_gen_schema(rng, depth - 1) + "}"
    4 =>
      "{\"type\": \"object\", \"properties\": {\"a\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", \"x-1\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "}, \"patternProperties\": {\"^x-\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "}, \"additionalProperties\": " +
      schema_ref_pattern_pick(rng, ["false", "true", "{\"type\": \"string\"}"]) +
      "}"
    5 =>
      "{\"type\": \"array\", \"items\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", \"minItems\": " +
      rng.below(3).to_string() +
      "}"
    6 =>
      "{\"$defs\": {\"x\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "}, \"$ref\": \"#/$defs/x\"}"
    _ =>
      "{\"if\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", \"then\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      ", \"else\": " +
      schema_ref_pattern_gen_schema(rng, depth - 1) +
      "}"
  }
}

///|
/// A random JSON document as text: scalars, arrays and
/// objects, depth capped at 3. Keys are drawn from the
/// same pool the generated schemas use, so properties and
/// patterns actually meet the document sometimes.
fn schema_ref_pattern_gen_doc(rng : R17Rng, depth : Int32) -> String {
  if depth <= 0 {
    return schema_ref_pattern_pick(rng, [
      "null", "true", "false", "0", "1", "42", "3.5", "-7", "\"\"", "\"a\"", "\"abc\"",
      "\"ABC\"", "\"a1\"", "\"hello world\"", "\"123\"", "\"x-1\"",
    ])
  }
  match rng.below(3) {
    0 => {
      let sb = StringBuilder()
      sb.write_string("[")
      let n = rng.below(4)
      let mut i = 0
      while i < n {
        if i > 0 {
          sb.write_string(", ")
        }
        sb.write_string(schema_ref_pattern_gen_doc(rng, depth - 1))
        i += 1
      }
      sb.write_string("]")
      sb.to_string()
    }
    1 => {
      let sb = StringBuilder()
      sb.write_string("{")
      let n = rng.below(4)
      let keys = ["a", "x-1", "x-2", "name", "port", "v", "s-b"]
      let mut i = 0
      while i < n {
        if i > 0 {
          sb.write_string(", ")
        }
        sb.write_string("\"" + keys[rng.below(keys.length())] + "\": ")
        sb.write_string(schema_ref_pattern_gen_doc(rng, depth - 1))
        i += 1
      }
      sb.write_string("}")
      sb.to_string()
    }
    _ => schema_ref_pattern_gen_doc(rng, 0)
  }
}

///|
/// Validate one generated pair and check only the
/// contract the fuzz owns: it returns (no crash, no
/// hang), every error is a non-empty string naming a
/// path, and running it twice gives the same errors.
fn schema_ref_pattern_fuzz_check(
  schema_text : String,
  doc_text : String,
) -> Unit raise {
  let schema = @moonmark.json_parse(schema_text).unwrap()
  let doc = @moonmark.json_parse(doc_text).unwrap()
  let first = @moonmark.json_schema_validate(doc, schema)
  let second = @moonmark.json_schema_validate(doc, schema)
  assert_eq(first.length(), second.length())
  let mut i = 0
  while i < first.length() {
    assert_eq(first[i], second[i])
    assert_true(first[i].length() > 0)
    assert_true(first[i].contains("$") || first[i].contains("circular"))
    i += 1
  }
}

///|
test "schema_ref_pattern fuzz: 500 random schemas x random docs never crash" {
  let rng = R17Rng::new(0x17E017)
  let mut i = 0
  while i < 500 {
    let schema = schema_ref_pattern_gen_schema(rng, 2)
    let doc = schema_ref_pattern_gen_doc(rng, 3)
    schema_ref_pattern_fuzz_check(schema, doc)
    i += 1
  }
  println("r17 fuzz: 500 random schema/document pairs validated")
}

///|
test "schema_ref_pattern fuzz: 500 more pairs with a different seed" {
  let rng = R17Rng::new(0xC17C1E)
  let mut i = 0
  while i < 500 {
    let schema = schema_ref_pattern_gen_schema(rng, 3)
    let doc = schema_ref_pattern_gen_doc(rng, 2)
    schema_ref_pattern_fuzz_check(schema, doc)
    i += 1
  }
  println("r17 fuzz: 500 more random schema/document pairs validated")
}

///|
test "schema_ref_pattern fuzz: self-referencing schemas terminate" {
  // Schemas that reference themselves through $defs:
  // validation must end at the depth cap, never loop.
  let schemas = [
    "{\"$defs\": {\"a\": {\"$ref\": \"#/$defs/a\"}}, \"$ref\": \"#/$defs/a\"}", "{\"$defs\": {\"a\": {\"allOf\": [{\"$ref\": \"#/$defs/a\"}]}}, \"$ref\": \"#/$defs/a\"}",
    "{\"$ref\": \"#\"}", "{\"type\": \"integer\", \"$ref\": \"#\"}", "{\"$defs\": {\"a\": {\"$ref\": \"#/$defs/b\"}, \"b\": {\"$ref\": \"#/$defs/a\"}}, \"$ref\": \"#/$defs/a\"}",
  ]
  for schema in schemas {
    let errors = schema_ref_pattern_errors(schema, "{\"x\": 1}")
    assert_true(errors.length() > 0)
    let mut found = false
    for e in errors {
      if e.contains("circular $ref") {
        found = true
      }
    }
    assert_true(found)
  }
  println("r17 fuzz: 5 self-referencing schemas all terminated at the cap")
}

///|
test "schema_ref_pattern fuzz: deeply nested documents validate without a ref cap hit" {
  // 50 levels of nesting with no $ref at all: the
  // $ref depth cap must not fire on plain nesting.
  let schema = "{\"type\": \"object\", \"properties\": {\"x\": {\"type\": \"object\"}}}"
  let mut doc = "1"
  let mut i = 0
  while i < 50 {
    doc = "{\"x\": " + doc + "}"
    i += 1
  }
  let errors = schema_ref_pattern_errors(schema, doc)
  for e in errors {
    assert_true(!e.contains("circular"))
  }
}
