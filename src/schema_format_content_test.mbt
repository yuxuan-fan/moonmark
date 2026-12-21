///|
/// Tests: JSON Schema completion — `format`
/// assertion (opt-in), `propertyNames`, content keywords,
/// `$anchor` / `$dynamicRef` / `$dynamicAnchor`, external
/// `$ref` via `SchemaRegistry`, and configurable
/// `max_ref_depth` (see `schema.mbt`, `format.mbt`,
/// `base64.mbt`). Run `moon test` to execute.
fn schema_format_content_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn schema_format_content_errors(
  schema : String,
  value : String,
) -> Array[String] {
  @moonmark.json_schema_validate(
    schema_format_content_v(value),
    schema_format_content_v(schema),
  )
}

///|
fn schema_format_content_ok(schema : String, value : String) -> Bool {
  schema_format_content_errors(schema, value).length() == 0
}

///|
fn schema_format_content_has_error(
  schema : String,
  value : String,
  needle : String,
) -> Bool {
  let errors = schema_format_content_errors(schema, value)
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
fn schema_format_content_opts(
  assert_format : Bool,
  max_depth : Int32,
) -> @moonmark.SchemaOptions {
  @moonmark.SchemaOptions::{
    assert_format,
    max_ref_depth: max_depth,
    registry: @moonmark.SchemaRegistry::new(),
  }
}

///|
fn schema_format_content_opts_with_registry(
  assert_format : Bool,
  max_depth : Int32,
  registry : @moonmark.SchemaRegistry,
) -> @moonmark.SchemaOptions {
  @moonmark.SchemaOptions::{
    assert_format,
    max_ref_depth: max_depth,
    registry,
  }
}

///|
fn schema_format_content_errors_with_options(
  schema : String,
  value : String,
  options : @moonmark.SchemaOptions,
) -> Array[String] {
  @moonmark.json_schema_validate_with_options(
    schema_format_content_v(value),
    schema_format_content_v(schema),
    options,
  )
}

///|
fn schema_format_content_ok_with_options(
  schema : String,
  value : String,
  options : @moonmark.SchemaOptions,
) -> Bool {
  schema_format_content_errors_with_options(schema, value, options).length() ==
  0
}

///|
fn schema_format_content_has_error_with_options(
  schema : String,
  value : String,
  needle : String,
  options : @moonmark.SchemaOptions,
) -> Bool {
  let errors = schema_format_content_errors_with_options(schema, value, options)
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
/// Build a registry from `(uri, schema_json)` pairs; a
/// failed registration fails the test.
fn schema_format_content_registry(
  pairs : Array[(String, String)],
) -> @moonmark.SchemaRegistry {
  let reg = @moonmark.SchemaRegistry::new()
  let mut i = 0
  while i < pairs.length() {
    let (uri, doc) = pairs[i]
    // A failed registration panics, failing the test.
    reg.register(uri, doc).unwrap()
    i += 1
  }
  reg
}

///|
/// A string schema asserting one `format`, for the
/// schema-level format tests below.
fn schema_format_content_format_schema(format : String) -> String {
  "{\"type\": \"string\", \"format\": \"" + format + "\"}"
}

// ---------------------------------------------------------------------
// format: off by default, on with assert_format
// ---------------------------------------------------------------------

///|
test "r139: format is annotation-only by default" {
  // draft 2020-12: without assert_format, even a value
  // that is not a date-time passes.
  let schema = schema_format_content_format_schema("date-time")
  assert_true(schema_format_content_ok(schema, "\"not-a-date\""))
  assert_true(schema_format_content_ok(schema, "\"2026-12-10T19:24:00Z\""))
  // A non-string instance is never affected by format
  // (this schema has no `type`, so 42 is otherwise fine).
  assert_true(schema_format_content_ok("{\"format\": \"date-time\"}", "42"))
}

///|
test "r139: format assertion rejects bad values when enabled" {
  let opts = schema_format_content_opts(true, 32)
  let schema = schema_format_content_format_schema("date-time")
  assert_true(
    schema_format_content_ok_with_options(
      schema, "\"2026-12-10T19:24:00Z\"", opts,
    ),
  )
  assert_true(
    !schema_format_content_ok_with_options(schema, "\"not-a-date\"", opts),
  )
  assert_true(
    schema_format_content_has_error_with_options(
      schema, "\"not-a-date\"", "date-time", opts,
    ),
  )
  // Non-string instances are still unaffected (this
  // schema has no `type`, so 42 is otherwise fine).
  assert_true(
    schema_format_content_ok_with_options(
      "{\"format\": \"date-time\"}", "42", opts,
    ),
  )
}

///|
test "r139: unknown formats never fail, even when asserting" {
  let opts = schema_format_content_opts(true, 32)
  assert_true(
    schema_format_content_ok_with_options(
      schema_format_content_format_schema("totally-made-up"),
      "\"anything\"",
      opts,
    ),
  )
  assert_true(@moonmark.format_value_is_valid("unknown-format", "x"))
}

// ---------------------------------------------------------------------
// format: date-time / date / time
// ---------------------------------------------------------------------

///|
test "r139: format date-time" {
  assert_true(
    @moonmark.format_value_is_valid("date-time", "2026-12-10T19:24:00+08:00"),
  )
  assert_true(
    @moonmark.format_value_is_valid("date-time", "2026-12-10t19:24:00z"),
  )
  assert_true(
    @moonmark.format_value_is_valid("date-time", "2016-12-31T23:59:60Z"),
  )
  assert_true(
    @moonmark.format_value_is_valid("date-time", "2026-12-10T19:24:00.123Z"),
  )
  assert_true(
    @moonmark.format_value_is_valid("date-time", "2024-02-29T00:00:00Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2023-02-29T00:00:00Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-02-30T00:00:00Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-13-10T19:24:00Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-12-10 19:24:00Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-12-10T19:24:00"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-12-10T24:00:00Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-12-10T19:24:61Z"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("date-time", "2026-12-10T19:24:00+24:00"),
  )
}

///|
test "r139: format date" {
  assert_true(@moonmark.format_value_is_valid("date", "2024-02-29"))
  assert_true(@moonmark.format_value_is_valid("date", "2026-12-10"))
  assert_true(!@moonmark.format_value_is_valid("date", "2023-02-29"))
  assert_true(!@moonmark.format_value_is_valid("date", "2026-1-1"))
  assert_true(!@moonmark.format_value_is_valid("date", "2026-12-10T00:00:00Z"))
  assert_true(!@moonmark.format_value_is_valid("date", "2026-04-31"))
}

///|
test "r139: format time" {
  assert_true(@moonmark.format_value_is_valid("time", "19:24:00Z"))
  assert_true(@moonmark.format_value_is_valid("time", "19:24:00.5+08:00"))
  assert_true(@moonmark.format_value_is_valid("time", "23:59:60Z"))
  assert_true(!@moonmark.format_value_is_valid("time", "19:24:00"))
  assert_true(!@moonmark.format_value_is_valid("time", "24:00:00Z"))
  assert_true(!@moonmark.format_value_is_valid("time", "19:60:00Z"))
  assert_true(!@moonmark.format_value_is_valid("time", "19:24:00+24:00"))
}

// ---------------------------------------------------------------------
// format: duration / email / hostname
// ---------------------------------------------------------------------

///|
test "r139: format duration" {
  assert_true(@moonmark.format_value_is_valid("duration", "P1Y"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1M"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1W"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1D"))
  assert_true(@moonmark.format_value_is_valid("duration", "PT1H"))
  assert_true(@moonmark.format_value_is_valid("duration", "PT0S"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1Y2M3DT4H5M6S"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1Y2M3DT4H5M6.7S"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1DT2H"))
  assert_true(@moonmark.format_value_is_valid("duration", "P1.5Y"))
  assert_true(!@moonmark.format_value_is_valid("duration", "P"))
  assert_true(!@moonmark.format_value_is_valid("duration", "PT"))
  assert_true(!@moonmark.format_value_is_valid("duration", "P1H"))
  assert_true(!@moonmark.format_value_is_valid("duration", "P1W2D"))
  assert_true(!@moonmark.format_value_is_valid("duration", "P1D2W"))
  assert_true(!@moonmark.format_value_is_valid("duration", "P1Y2M3D4H"))
  assert_true(!@moonmark.format_value_is_valid("duration", "1Y"))
  assert_true(!@moonmark.format_value_is_valid("duration", "P1Y2M3DT"))
  assert_true(!@moonmark.format_value_is_valid("duration", "PT1D"))
}

///|
test "r139: format email" {
  assert_true(@moonmark.format_value_is_valid("email", "joe@example.com"))
  assert_true(
    @moonmark.format_value_is_valid("email", "a.b+c@example-domain.co"),
  )
  assert_true(
    @moonmark.format_value_is_valid("email", "\"joe smith\"@example.com"),
  )
  assert_true(@moonmark.format_value_is_valid("email", "a@[127.0.0.1]"))
  assert_true(@moonmark.format_value_is_valid("email", "joe@localhost"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe@"))
  assert_true(!@moonmark.format_value_is_valid("email", "@example.com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe..a@example.com"))
  assert_true(!@moonmark.format_value_is_valid("email", ".joe@example.com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe.@example.com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe@exam ple.com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe@-example.com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe@example-.com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe@example..com"))
  assert_true(!@moonmark.format_value_is_valid("email", "joe example.com"))
}

///|
test "r139: format hostname" {
  assert_true(@moonmark.format_value_is_valid("hostname", "example.com"))
  assert_true(@moonmark.format_value_is_valid("hostname", "a"))
  assert_true(@moonmark.format_value_is_valid("hostname", "foo-bar.baz"))
  assert_true(@moonmark.format_value_is_valid("hostname", "example.com."))
  assert_true(!@moonmark.format_value_is_valid("hostname", ""))
  assert_true(!@moonmark.format_value_is_valid("hostname", "-example.com"))
  assert_true(!@moonmark.format_value_is_valid("hostname", "example-.com"))
  assert_true(!@moonmark.format_value_is_valid("hostname", "exa_mple.com"))
  assert_true(!@moonmark.format_value_is_valid("hostname", "a..b"))
  // A 64-character label is too long.
  let mut label = "a"
  let mut k = 0
  while k < 6 {
    label = label + label
    k += 1
  }
  assert_true(!@moonmark.format_value_is_valid("hostname", label + ".com"))
}

// ---------------------------------------------------------------------
// format: ipv4 / ipv6
// ---------------------------------------------------------------------

///|
test "r139: format ipv4" {
  assert_true(@moonmark.format_value_is_valid("ipv4", "192.168.0.1"))
  assert_true(@moonmark.format_value_is_valid("ipv4", "0.0.0.0"))
  assert_true(@moonmark.format_value_is_valid("ipv4", "255.255.255.255"))
  assert_true(!@moonmark.format_value_is_valid("ipv4", "256.1.1.1"))
  assert_true(!@moonmark.format_value_is_valid("ipv4", "01.2.3.4"))
  assert_true(!@moonmark.format_value_is_valid("ipv4", "1.2.3"))
  assert_true(!@moonmark.format_value_is_valid("ipv4", "1.2.3.4.5"))
  assert_true(!@moonmark.format_value_is_valid("ipv4", "1.2.3.a"))
  assert_true(!@moonmark.format_value_is_valid("ipv4", "1.2.3.4."))
  assert_true(!@moonmark.format_value_is_valid("ipv4", ""))
}

///|
test "r139: format ipv6" {
  assert_true(@moonmark.format_value_is_valid("ipv6", "::1"))
  assert_true(@moonmark.format_value_is_valid("ipv6", "::"))
  assert_true(@moonmark.format_value_is_valid("ipv6", "2001:db8::1"))
  assert_true(@moonmark.format_value_is_valid("ipv6", "1:2:3:4:5:6:7:8"))
  assert_true(@moonmark.format_value_is_valid("ipv6", "2001:db8:0:0:0:0:2:1"))
  assert_true(@moonmark.format_value_is_valid("ipv6", "::ffff:192.168.0.1"))
  assert_true(@moonmark.format_value_is_valid("ipv6", "fe80::1"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "1:2:3:4:5:6:7:8:9"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "1::2::3"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "12345::"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "1:2:3:4:5:6:7:8::"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "gggg::1"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", ":1:2:3:4:5:6:7"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "1:2:3:4:5:6:7:8:"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "::ffff:999.1.1.1"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "fe80::1%eth0"))
  assert_true(!@moonmark.format_value_is_valid("ipv6", "1:::2"))
}

// ---------------------------------------------------------------------
// format: uri / uri-reference / uuid
// ---------------------------------------------------------------------

///|
test "r139: format uri" {
  assert_true(
    @moonmark.format_value_is_valid(
      "uri", "https://example.com/foo?bar=baz#frag",
    ),
  )
  assert_true(@moonmark.format_value_is_valid("uri", "mailto:foo@bar.com"))
  assert_true(@moonmark.format_value_is_valid("uri", "urn:isbn:0451450523"))
  assert_true(
    @moonmark.format_value_is_valid("uri", "http://example.com:8080/x"),
  )
  assert_true(
    @moonmark.format_value_is_valid("uri", "http://user:pass@example.com/"),
  )
  assert_true(@moonmark.format_value_is_valid("uri", "https://example.com/%20"))
  assert_true(@moonmark.format_value_is_valid("uri", "http://[::1]/"))
  assert_true(
    !@moonmark.format_value_is_valid("uri", "http://example.com:abc/"),
  )
  assert_true(!@moonmark.format_value_is_valid("uri", "http://example.com/a b"))
  assert_true(!@moonmark.format_value_is_valid("uri", "http://example.com/%zz"))
  assert_true(!@moonmark.format_value_is_valid("uri", "://example.com"))
  assert_true(!@moonmark.format_value_is_valid("uri", "1http://example.com"))
  assert_true(!@moonmark.format_value_is_valid("uri", "http://[::1"))
  assert_true(!@moonmark.format_value_is_valid("uri", "http://[gggg::1]/"))
  assert_true(!@moonmark.format_value_is_valid("uri", "relative/path"))
  assert_true(!@moonmark.format_value_is_valid("uri", ""))
}

///|
test "r139: format uri-reference" {
  assert_true(@moonmark.format_value_is_valid("uri-reference", ""))
  assert_true(@moonmark.format_value_is_valid("uri-reference", "#frag"))
  assert_true(@moonmark.format_value_is_valid("uri-reference", "/abs/path"))
  assert_true(@moonmark.format_value_is_valid("uri-reference", "rel/path"))
  assert_true(@moonmark.format_value_is_valid("uri-reference", "../up"))
  assert_true(@moonmark.format_value_is_valid("uri-reference", "?query"))
  assert_true(
    @moonmark.format_value_is_valid("uri-reference", "http://example.com/x"),
  )
  assert_true(
    @moonmark.format_value_is_valid("uri-reference", "//example.com/path"),
  )
  assert_true(@moonmark.format_value_is_valid("uri-reference", "foo/bar:baz"))
  assert_true(!@moonmark.format_value_is_valid("uri-reference", "1foo:bar"))
  assert_true(!@moonmark.format_value_is_valid("uri-reference", "a b"))
  assert_true(
    !@moonmark.format_value_is_valid("uri-reference", "/path with space"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-reference", "http://example.com/%zz"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-reference", "//example.com:abc/"),
  )
}

///|
test "r139: format uuid" {
  assert_true(
    @moonmark.format_value_is_valid(
      "uuid", "123e4567-e89b-12d3-a456-426614174000",
    ),
  )
  assert_true(
    @moonmark.format_value_is_valid(
      "uuid", "123E4567-E89B-12D3-A456-426614174000",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uuid", "123e4567-e89b-12d3-a456-42661417400",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uuid", "123e4567e89b-12d3-a456-426614174000",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uuid", "123e4567-e89b-12d3-a456-42661417400g",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uuid", "123e4567-e89b-12d3-a456-4266141740000",
    ),
  )
}

// ---------------------------------------------------------------------
// format: regex / json-pointer / relative-json-pointer / uri-template
// ---------------------------------------------------------------------

///|
test "r139: format regex" {
  assert_true(@moonmark.format_value_is_valid("regex", "^[a-z]+$"))
  assert_true(@moonmark.format_value_is_valid("regex", "\\d{2,4}"))
  assert_true(!@moonmark.format_value_is_valid("regex", "("))
  // Lookaround and backreferences are supported since
  // round 153, Unicode property escapes since round 155,
  // and legacy octal escapes since round 157 (`\1` with
  // no group is U+0001); an unsupported property name is
  // still invalid here rather than silently passed
  // (see `format.mbt`).
  assert_true(@moonmark.format_value_is_valid("regex", "a(?=b)"))
  assert_true(@moonmark.format_value_is_valid("regex", "\\1"))
  assert_true(@moonmark.format_value_is_valid("regex", "\\p{L}"))
  assert_true(!@moonmark.format_value_is_valid("regex", "\\p{Foo}"))
}

///|
test "r139: format json-pointer" {
  assert_true(@moonmark.format_value_is_valid("json-pointer", ""))
  assert_true(@moonmark.format_value_is_valid("json-pointer", "/foo"))
  assert_true(@moonmark.format_value_is_valid("json-pointer", "/foo/0"))
  assert_true(@moonmark.format_value_is_valid("json-pointer", "/foo/bar~0baz"))
  assert_true(@moonmark.format_value_is_valid("json-pointer", "/foo/bar~1baz"))
  assert_true(!@moonmark.format_value_is_valid("json-pointer", "foo"))
  assert_true(!@moonmark.format_value_is_valid("json-pointer", "/foo/bar~"))
  assert_true(!@moonmark.format_value_is_valid("json-pointer", "/foo/bar~2"))
}

///|
test "r139: format relative-json-pointer" {
  assert_true(@moonmark.format_value_is_valid("relative-json-pointer", "0"))
  assert_true(@moonmark.format_value_is_valid("relative-json-pointer", "1#"))
  assert_true(@moonmark.format_value_is_valid("relative-json-pointer", "0/foo"))
  assert_true(
    @moonmark.format_value_is_valid("relative-json-pointer", "2/foo/bar"),
  )
  assert_true(
    @moonmark.format_value_is_valid("relative-json-pointer", "10/foo/0"),
  )
  assert_true(!@moonmark.format_value_is_valid("relative-json-pointer", "01"))
  assert_true(!@moonmark.format_value_is_valid("relative-json-pointer", "-1"))
  assert_true(!@moonmark.format_value_is_valid("relative-json-pointer", "foo"))
  assert_true(!@moonmark.format_value_is_valid("relative-json-pointer", "/foo"))
  assert_true(!@moonmark.format_value_is_valid("relative-json-pointer", "#"))
  assert_true(!@moonmark.format_value_is_valid("relative-json-pointer", "0#/"))
  assert_true(
    !@moonmark.format_value_is_valid("relative-json-pointer", "0#/foo"),
  )
}

///|
test "r139: format uri-template" {
  assert_true(
    @moonmark.format_value_is_valid("uri-template", "http://example.com/{id}"),
  )
  assert_true(@moonmark.format_value_is_valid("uri-template", "{+path}/here"))
  assert_true(@moonmark.format_value_is_valid("uri-template", "{#fragment}"))
  assert_true(
    @moonmark.format_value_is_valid(
      "uri-template", "http://example.com/{?q,lang}",
    ),
  )
  assert_true(@moonmark.format_value_is_valid("uri-template", "{/id*}"))
  assert_true(@moonmark.format_value_is_valid("uri-template", "{id:3}"))
  assert_true(
    @moonmark.format_value_is_valid("uri-template", "http://example.com/{x,y}"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-template", "http://example.com/{id"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-template", "http://example.com/{}"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-template", "http://example.com/{,}"),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-template", "http://example.com/{id,}"),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uri-template", "http://example.com/{id:0}",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uri-template", "http://example.com/{id:12345}",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-template", "http://example.com/{id}}"),
  )
  assert_true(
    !@moonmark.format_value_is_valid(
      "uri-template", "http://example.com/a b{id}",
    ),
  )
  assert_true(
    !@moonmark.format_value_is_valid("uri-template", "http://example.com/{id}{"),
  )
}

// ---------------------------------------------------------------------
// propertyNames
// ---------------------------------------------------------------------

///|
test "r139: propertyNames validates every property name" {
  let schema = "{\"propertyNames\": {\"maxLength\": 3}}"
  assert_true(schema_format_content_ok(schema, "{\"abc\": 1}"))
  assert_true(!schema_format_content_ok(schema, "{\"abcd\": 1}"))
  assert_true(schema_format_content_has_error(schema, "{\"abcd\": 1}", "abcd"))
  assert_true(schema_format_content_ok(schema, "{}"))
  // Non-objects are unaffected.
  assert_true(schema_format_content_ok(schema, "[1, 2]"))
  assert_true(schema_format_content_ok(schema, "\"s\""))
}

///|
test "r139: propertyNames with a pattern" {
  let schema = "{\"propertyNames\": {\"pattern\": \"^[a-z]+$\"}}"
  assert_true(schema_format_content_ok(schema, "{\"abc\": 1, \"def\": 2}"))
  assert_true(!schema_format_content_ok(schema, "{\"ABC\": 1}"))
  assert_true(schema_format_content_has_error(schema, "{\"ABC\": 1}", "ABC"))
}

///|
test "r139: propertyNames that is not a schema is a schema error" {
  assert_true(
    schema_format_content_has_error(
      "{\"propertyNames\": 5}", "{\"a\": 1}", "schema must be an object or a boolean",
    ),
  )
}

// ---------------------------------------------------------------------
// content keywords
// ---------------------------------------------------------------------

///|
test "r139: contentEncoding base64" {
  let schema = "{\"contentEncoding\": \"base64\"}"
  assert_true(schema_format_content_ok(schema, "\"aGVsbG8=\""))
  assert_true(schema_format_content_ok(schema, "\"\""))
  assert_true(schema_format_content_ok(schema, "\"AB==\""))
  assert_true(!schema_format_content_ok(schema, "\"aGVsbG8\""))
  assert_true(
    schema_format_content_has_error(schema, "\"aGVsbG8\"", "not valid base64"),
  )
  assert_true(!schema_format_content_ok(schema, "\"aGVs bG8=\""))
  assert_true(!schema_format_content_ok(schema, "\"AB=C\""))
  assert_true(!schema_format_content_ok(schema, "\"====\""))
  // Non-string instances are unaffected.
  assert_true(schema_format_content_ok(schema, "42"))
}

///|
test "r139: contentEncoding that is not a string is a schema error" {
  assert_true(
    schema_format_content_has_error(
      "{\"contentEncoding\": 5}", "\"aGVsbG8=\"", "schema \"contentEncoding\" must be a string",
    ),
  )
}

///|
test "r139: contentMediaType application/json" {
  let schema = "{\"contentMediaType\": \"application/json\"}"
  assert_true(schema_format_content_ok(schema, "\"{\\\"a\\\": 1}\""))
  assert_true(schema_format_content_ok(schema, "\"123\""))
  assert_true(!schema_format_content_ok(schema, "\"not json\""))
  assert_true(
    schema_format_content_has_error(schema, "\"not json\"", "not valid JSON"),
  )
}

///|
test "r139: contentSchema validates parsed JSON content" {
  let schema = "{\"contentMediaType\": \"application/json\", \"contentSchema\": {\"type\": \"object\", \"required\": [\"a\"]}}"
  assert_true(schema_format_content_ok(schema, "\"{\\\"a\\\": 1}\""))
  assert_true(!schema_format_content_ok(schema, "\"{\\\"b\\\": 1}\""))
  assert_true(
    schema_format_content_has_error(
      schema, "\"{\\\"b\\\": 1}\"", "contentSchema",
    ),
  )
  assert_true(!schema_format_content_ok(schema, "\"not json\""))
}

///|
test "r139: contentSchema without contentMediaType is ignored" {
  // draft 2020-12: contentSchema only applies when the
  // media type is declared (and checkable).
  let schema = "{\"contentSchema\": {\"type\": \"object\"}}"
  assert_true(schema_format_content_ok(schema, "\"x\""))
  assert_true(schema_format_content_ok(schema, "\"{\\\"a\\\": 1}\""))
}

///|
test "r139: base64 content decoded for contentSchema" {
  // "{\"a\": 1}" is "eyJhIjogMX0=", "{\"b\": 1}" is "eyJiIjogMX0=".
  let schema = "{\"contentEncoding\": \"base64\", \"contentMediaType\": \"application/json\", \"contentSchema\": {\"type\": \"object\", \"required\": [\"a\"]}}"
  assert_true(schema_format_content_ok(schema, "\"eyJhIjogMX0=\""))
  assert_true(!schema_format_content_ok(schema, "\"eyJiIjogMX0=\""))
  assert_true(
    schema_format_content_has_error(schema, "\"eyJiIjogMX0=\"", "contentSchema"),
  )
  assert_true(!schema_format_content_ok(schema, "\"!!!not-base64!!!\""))
  assert_true(
    schema_format_content_has_error(
      schema, "\"!!!not-base64!!!\"", "not valid base64",
    ),
  )
}

///|
test "r139: base64 content that is not UTF-8 is an error" {
  // "//8=" decodes to bytes 0xFF 0xFF, not valid UTF-8.
  let schema = "{\"contentEncoding\": \"base64\", \"contentMediaType\": \"application/json\"}"
  assert_true(!schema_format_content_ok(schema, "\"//8=\""))
  assert_true(
    schema_format_content_has_error(schema, "\"//8=\"", "not valid UTF-8"),
  )
}

///|
test "r139: other contentMediaType values are not checked" {
  let schema = "{\"contentMediaType\": \"text/plain\"}"
  assert_true(schema_format_content_ok(schema, "\"anything at all\""))
}

// ---------------------------------------------------------------------
// base64 / UTF-8 helpers
// ---------------------------------------------------------------------

///|
test "r139: base64 decode" {
  assert_true(@moonmark.base64_is_valid("aGVsbG8="))
  assert_true(@moonmark.base64_is_valid(""))
  assert_true(!@moonmark.base64_is_valid("aGVsbG8"))
  assert_true(!@moonmark.base64_is_valid("aGVs bG8="))
  match @moonmark.base64_decode("aGVsbG8=") {
    Ok(bytes) => {
      assert_true(bytes.length() == 5)
      assert_true(bytes[0] == 104)
      assert_true(bytes[1] == 101)
      assert_true(bytes[4] == 111)
    }
    Err(_) => assert_true(false)
  }
  match @moonmark.base64_decode("AB==") {
    Ok(bytes) => {
      assert_true(bytes.length() == 1)
      assert_true(bytes[0] == 0)
    }
    Err(_) => assert_true(false)
  }
}

///|
test "r139: UTF-8 bytes to string" {
  match @moonmark.utf8_bytes_to_string([104, 195, 169]) {
    Ok(s) => assert_true(s == "hé")
    Err(_) => assert_true(false)
  }
  match @moonmark.utf8_bytes_to_string([0xFF]) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.utf8_bytes_to_string([0xC3]) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.utf8_bytes_to_string([0xC0, 0x80]) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
  match @moonmark.utf8_bytes_to_string([0xED, 0xA0, 0x80]) {
    Ok(_) => assert_true(false)
    Err(_) => assert_true(true)
  }
}

// ---------------------------------------------------------------------
// $anchor
// ---------------------------------------------------------------------

///|
test "r139: ref to a $anchor by plain-name fragment" {
  let schema = "{\"$defs\": {\"port\": {\"$anchor\": \"port\", \"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}, \"$ref\": \"#port\"}"
  assert_true(schema_format_content_ok(schema, "8080"))
  assert_true(!schema_format_content_ok(schema, "0"))
  assert_true(!schema_format_content_ok(schema, "\"x\""))
}

///|
test "r139: $dynamicAnchor also resolves through $ref" {
  let schema = "{\"$defs\": {\"x\": {\"$dynamicAnchor\": \"node\", \"type\": \"string\"}}, \"$ref\": \"#node\"}"
  assert_true(schema_format_content_ok(schema, "\"a\""))
  assert_true(!schema_format_content_ok(schema, "1"))
}

///|
test "r139: ref with an invalid anchor name is a schema error" {
  assert_true(
    schema_format_content_has_error(
      "{\"$ref\": \"#1abc\"}", "1", "not a valid plain-name fragment",
    ),
  )
}

///|
test "r139: non-string $anchor is ignored" {
  let schema = "{\"$defs\": {\"x\": {\"$anchor\": 5, \"type\": \"string\"}}, \"$ref\": \"#x\"}"
  assert_true(schema_format_content_has_error(schema, "\"a\"", "no $anchor"))
}

// ---------------------------------------------------------------------
// $dynamicRef
// ---------------------------------------------------------------------

///|
test "r139: dynamicRef recursive tree validates" {
  let schema = "{\"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}}"
  assert_true(schema_format_content_ok(schema, "{}"))
  assert_true(
    schema_format_content_ok(schema, "{\"children\": [{\"children\": []}]}"),
  )
  assert_true(
    !schema_format_content_ok(schema, "{\"children\": [{\"children\": \"x\"}]}"),
  )
}

///|
test "r139: dynamicRef recursive tree depth cap" {
  let schema = "{\"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}}"
  // 30 levels pass at the default cap of 32.
  let mut doc = "{}"
  let mut i = 0
  while i < 30 {
    doc = "{\"children\": [" + doc + "]}"
    i += 1
  }
  assert_true(schema_format_content_ok(schema, doc))
  // 35 levels hit the cap...
  let mut deep = "{}"
  i = 0
  while i < 35 {
    deep = "{\"children\": [" + deep + "]}"
    i += 1
  }
  assert_true(
    schema_format_content_has_error(schema, deep, "circular $dynamicRef"),
  )
  // ...and validate when the cap is raised to 64.
  assert_true(
    schema_format_content_ok_with_options(
      schema,
      deep,
      schema_format_content_opts(false, 64),
    ),
  )
}

///|
test "r139: dynamicRef override through an extending schema" {
  // The strict tree extends the plain tree and overrides
  // its $dynamicAnchor "node": children must satisfy the
  // STRICT node (data a string), not the plain one (data
  // anything). If $dynamicRef resolved statically, the
  // number data below would pass.
  let registry = schema_format_content_registry([
    (
      "https://example.com/tree", "{\"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"data\": true, \"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}}",
    ),
    (
      "https://example.com/strict-tree", "{\"$ref\": \"https://example.com/tree\", \"$defs\": {\"strict\": {\"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"data\": {\"type\": \"string\"}, \"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}, \"required\": [\"data\"]}}}",
    ),
  ])
  let opts = schema_format_content_opts_with_registry(false, 32, registry)
  let schema = "{\"$ref\": \"https://example.com/strict-tree\"}"
  assert_true(
    schema_format_content_ok_with_options(
      schema, "{\"data\": \"x\", \"children\": [{\"data\": \"y\"}]}", opts,
    ),
  )
  assert_true(
    !schema_format_content_ok_with_options(
      schema, "{\"data\": \"x\", \"children\": [{\"data\": 5}]}", opts,
    ),
  )
  assert_true(
    !schema_format_content_ok_with_options(
      schema, "{\"data\": \"x\", \"children\": [{\"children\": []}]}", opts,
    ),
  )
}

///|
test "r139: dynamicRef falls back to a static $anchor" {
  // No $dynamicAnchor named "plain" exists, so the
  // reference falls back to the plain $anchor.
  let schema = "{\"$defs\": {\"x\": {\"$anchor\": \"plain\", \"type\": \"integer\"}}, \"properties\": {\"a\": {\"$dynamicRef\": \"#plain\"}}}"
  assert_true(schema_format_content_ok(schema, "{\"a\": 5}"))
  assert_true(!schema_format_content_ok(schema, "{\"a\": \"s\"}"))
}

///|
test "r139: dangling dynamicRef is a schema error" {
  assert_true(
    schema_format_content_has_error(
      "{\"$dynamicRef\": \"#nope\"}", "1", "no $anchor",
    ),
  )
}

///|
test "r139: dynamicRef with a pointer fragment behaves like ref" {
  let schema = "{\"$defs\": {\"x\": {\"type\": \"string\"}}, \"$dynamicRef\": \"#/$defs/x\"}"
  assert_true(schema_format_content_ok(schema, "\"a\""))
  assert_true(!schema_format_content_ok(schema, "1"))
}

///|
test "r139: non-string dynamicRef is a schema error" {
  assert_true(
    schema_format_content_has_error(
      "{\"$dynamicRef\": 3}", "1", "schema \"$dynamicRef\" must be a string",
    ),
  )
}

///|
test "r139: self-referencing dynamicRef hits the cap and ends" {
  assert_true(
    schema_format_content_has_error(
      "{\"$dynamicRef\": \"#\"}", "1", "circular $dynamicRef",
    ),
  )
}

// ---------------------------------------------------------------------
// external $ref via SchemaRegistry
// ---------------------------------------------------------------------

///|
test "r139: external ref to a registered document pointer" {
  let registry = schema_format_content_registry([
    (
      "https://example.com/defs.json", "{\"$defs\": {\"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}}",
    ),
  ])
  let opts = schema_format_content_opts_with_registry(false, 32, registry)
  let schema = "{\"$ref\": \"https://example.com/defs.json#/$defs/port\"}"
  assert_true(schema_format_content_ok_with_options(schema, "8080", opts))
  assert_true(!schema_format_content_ok_with_options(schema, "0", opts))
  assert_true(!schema_format_content_ok_with_options(schema, "\"x\"", opts))
}

///|
test "r139: external ref to a whole registered document" {
  let registry = schema_format_content_registry([
    ("other.json", "{\"type\": \"string\"}"),
  ])
  let opts = schema_format_content_opts_with_registry(false, 32, registry)
  assert_true(
    schema_format_content_ok_with_options(
      "{\"$ref\": \"other.json\"}", "\"x\"", opts,
    ),
  )
  assert_true(
    !schema_format_content_ok_with_options(
      "{\"$ref\": \"other.json\"}", "1", opts,
    ),
  )
}

///|
test "r139: external ref to a registered $anchor" {
  let registry = schema_format_content_registry([
    (
      "defs.json", "{\"$defs\": {\"n\": {\"$anchor\": \"num\", \"type\": \"number\"}}}",
    ),
  ])
  let opts = schema_format_content_opts_with_registry(false, 32, registry)
  assert_true(
    schema_format_content_ok_with_options(
      "{\"$ref\": \"defs.json#num\"}", "1.5", opts,
    ),
  )
  assert_true(
    !schema_format_content_ok_with_options(
      "{\"$ref\": \"defs.json#num\"}", "\"s\"", opts,
    ),
  )
}

///|
test "r139: external ref chain across two registered documents" {
  let registry = schema_format_content_registry([
    ("a.json", "{\"$ref\": \"b.json\"}"),
    ("b.json", "{\"type\": \"integer\"}"),
  ])
  let opts = schema_format_content_opts_with_registry(false, 32, registry)
  assert_true(
    schema_format_content_ok_with_options("{\"$ref\": \"a.json\"}", "5", opts),
  )
  assert_true(
    !schema_format_content_ok_with_options(
      "{\"$ref\": \"a.json\"}", "\"s\"", opts,
    ),
  )
}

///|
test "r139: local ref inside a registered document uses that document" {
  let registry = schema_format_content_registry([
    (
      "b.json", "{\"$defs\": {\"x\": {\"type\": \"string\"}}, \"$ref\": \"#/$defs/x\"}",
    ),
  ])
  let opts = schema_format_content_opts_with_registry(false, 32, registry)
  assert_true(
    schema_format_content_ok_with_options(
      "{\"$ref\": \"b.json\"}", "\"s\"", opts,
    ),
  )
  assert_true(
    !schema_format_content_ok_with_options("{\"$ref\": \"b.json\"}", "1", opts),
  )
}

///|
test "r139: unregistered external dynamicRef is a schema error" {
  assert_true(
    schema_format_content_has_error(
      "{\"$dynamicRef\": \"https://example.com/x.json#node\"}", "1", "is not registered",
    ),
  )
}

///|
test "r139: register rejects invalid JSON and replaces" {
  let reg = @moonmark.SchemaRegistry::new()
  match reg.register("x.json", "{not json") {
    Err(_) => assert_true(true)
    Ok(_) => assert_true(false)
  }
  match reg.register("x.json", "{\"type\": \"string\"}") {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
  match reg.register("x.json", "{\"type\": \"integer\"}") {
    Ok(_) => assert_true(true)
    Err(_) => assert_true(false)
  }
  // The second registration wins.
  let opts = schema_format_content_opts_with_registry(false, 32, reg)
  assert_true(
    schema_format_content_ok_with_options("{\"$ref\": \"x.json\"}", "5", opts),
  )
  assert_true(
    !schema_format_content_ok_with_options(
      "{\"$ref\": \"x.json\"}", "\"s\"", opts,
    ),
  )
}

// ---------------------------------------------------------------------
// configurable max_ref_depth
// ---------------------------------------------------------------------

///|
test "r139: max_ref_depth option is honored" {
  let schema = "{\"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}}"
  let mut doc = "{}"
  let mut i = 0
  while i < 10 {
    doc = "{\"children\": [" + doc + "]}"
    i += 1
  }
  assert_true(
    schema_format_content_has_error_with_options(
      schema,
      doc,
      "exceeds 5",
      schema_format_content_opts(false, 5),
    ),
  )
  assert_true(
    schema_format_content_ok_with_options(
      schema,
      doc,
      schema_format_content_opts(false, 64),
    ),
  )
}

///|
test "r139: max_ref_depth 0 rejects any reference follow" {
  let schema = "{\"$defs\": {\"x\": {\"type\": \"integer\"}}, \"$ref\": \"#/$defs/x\"}"
  assert_true(
    schema_format_content_has_error_with_options(
      schema,
      "5",
      "exceeds 0",
      schema_format_content_opts(false, 0),
    ),
  )
}

///|
test "r139: text entry points honor options" {
  let opts = schema_format_content_opts(true, 32)
  match
    @moonmark.json_schema_validate_text_with_options(
      "\"not-a-date\"", "{\"type\": \"string\", \"format\": \"date-time\"}", opts,
    ) {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
  match
    @moonmark.toml_schema_validate_text_with_options(
      "when = \"not-a-date\"\n",
      "{\"type\": \"object\", \"properties\": {\"when\": {\"type\": \"string\", \"format\": \"date-time\"}}}",
      @moonmark.TomlVersion::V10,
      opts,
    ) {
    Ok(errors) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
}
