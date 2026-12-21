///|
/// Round 162: JSON Schema content keywords completed —
/// `contentMediaType` parameters and `+json` suffix types
/// (previously silently unchecked), YAML / TOML content
/// with `contentSchema`, and the remaining RFC 2045
/// `contentEncoding` values (`quoted-printable` decoded
/// and validated, `7bit` / `8bit` / `binary` identity).

///|
fn r162_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn r162_ok(schema : String, value : String) -> Bool {
  @moonmark.json_schema_validate(r162_v(value), r162_v(schema)).length() == 0
}

///|
test "r162: contentMediaType parameters and +json suffix" {
  let with_charset = "{\"contentMediaType\": \"application/json; charset=utf-8\"}"
  assert_true(r162_ok(with_charset, "\"{\\\"a\\\": 1}\""))
  assert_true(!r162_ok(with_charset, "\"not json\""))
  let suffix = "{\"contentMediaType\": \"application/vnd.api+json\"}"
  assert_true(r162_ok(suffix, "\"{\\\"a\\\": 1}\""))
  assert_true(!r162_ok(suffix, "\"not json\""))
  let upper = "{\"contentMediaType\": \"Application/JSON\"}"
  assert_true(!r162_ok(upper, "\"not json\""))
  let schema = "{\"contentMediaType\": \"application/ld+json\", \"contentSchema\": {\"type\": \"object\", \"required\": [\"a\"]}}"
  assert_true(r162_ok(schema, "\"{\\\"a\\\": 1}\""))
  assert_true(!r162_ok(schema, "\"{\\\"b\\\": 1}\""))
}

///|
test "r162: YAML content with contentSchema" {
  let schema = "{\"contentMediaType\": \"application/yaml\", \"contentSchema\": {\"type\": \"object\", \"required\": [\"a\"]}}"
  assert_true(r162_ok(schema, "\"a: 1\\n\""))
  assert_true(!r162_ok(schema, "\"b: 2\\n\""))
  assert_true(!r162_ok(schema, "\"a: [1,\\n\""))
  let text_yaml = "{\"contentMediaType\": \"text/yaml; charset=utf-8\"}"
  assert_true(r162_ok(text_yaml, "\"a: 1\\n\""))
}

///|
test "r162: TOML content with contentSchema" {
  let schema = "{\"contentMediaType\": \"application/toml\", \"contentSchema\": {\"type\": \"object\", \"required\": [\"a\"]}}"
  assert_true(r162_ok(schema, "\"a = 1\\n\""))
  assert_true(!r162_ok(schema, "\"b = 2\\n\""))
  assert_true(!r162_ok(schema, "\"a = \\n\""))
}

///|
test "r162: quoted-printable contentEncoding" {
  let schema = "{\"contentEncoding\": \"quoted-printable\"}"
  assert_true(r162_ok(schema, "\"hello=20world\""))
  assert_true(r162_ok(schema, "\"soft=\\nbreak\""))
  assert_true(r162_ok(schema, "\"caf=C3=A9\""))
  assert_true(!r162_ok(schema, "\"bare=equals\""))
  assert_true(!r162_ok(schema, "\"trailing=\""))
  assert_true(!r162_ok(schema, "\"bad=ZZ\""))
  // Decoded content feeds the media-type check:
  // "=7B=22a=22=3A=201=7D" is {"a": 1}.
  let json_schema = "{\"contentEncoding\": \"quoted-printable\", \"contentMediaType\": \"application/json\", \"contentSchema\": {\"type\": \"object\", \"required\": [\"a\"]}}"
  assert_true(r162_ok(json_schema, "\"=7B=22a=22=3A=201=7D\""))
  assert_true(!r162_ok(json_schema, "\"not json\""))
}

///|
test "r162: identity and unknown contentEncoding" {
  let seven = "{\"contentEncoding\": \"7bit\", \"contentMediaType\": \"application/json\"}"
  assert_true(r162_ok(seven, "\"{\\\"a\\\": 1}\""))
  assert_true(!r162_ok(seven, "\"not json\""))
  // Unknown encodings carry no assertion and skip the
  // media-type check rather than failing the instance.
  let unknown = "{\"contentEncoding\": \"x-unknown\", \"contentMediaType\": \"application/json\"}"
  assert_true(r162_ok(unknown, "\"anything\""))
  // Uncheckable media types still carry no assertion.
  let plain = "{\"contentMediaType\": \"text/plain\", \"contentSchema\": {\"type\": \"object\"}}"
  assert_true(r162_ok(plain, "\"anything\""))
}

///|
test "r162: quoted_printable_decode" {
  assert_eq(@moonmark.quoted_printable_decode("a=20b").unwrap(), [97, 32, 98])
  assert_eq(@moonmark.quoted_printable_decode("a=\r\nb").unwrap(), [97, 98])
  assert_true(
    match @moonmark.quoted_printable_decode("a=b") {
      Ok(_) => false
      Err(_) => true
    },
  )
}
