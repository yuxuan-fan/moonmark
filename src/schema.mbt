///|
/// JSON Schema validation — the fourth tool module of moonmark,
/// next to the CommonMark parser, the TOML parser and the JSON
/// parser. It validates a parsed `JsonValue` (from JSON text,
/// or from a TOML document converted with `toml_value_to_json`)
/// against a JSON Schema, and returns every violation as a
/// human-readable error naming the JSON path (for example
/// `$.server.port: 0 is less than the minimum 1`).
///
/// Supported keywords (JSON Schema draft 2020-12 subset):
/// `type` (string or array), `enum`, `const`, `allOf`,
/// `anyOf`, `oneOf`, `not`, `if` / `then` / `else`,
/// `minimum` / `maximum` / `exclusiveMinimum` /
/// `exclusiveMaximum` (numeric form only — the pre-2019-09
/// boolean form is ignored, see below), `multipleOf`,
/// `minLength` / `maxLength`, `pattern` (see `pattern.mbt`
/// for the supported regex subset), `minItems` / `maxItems`,
/// `uniqueItems`, `items`, `prefixItems`, `contains` (+
/// `minContains` / `maxContains`), `minProperties` /
/// `maxProperties`, `required`, `properties`,
/// `patternProperties`, `additionalProperties` (boolean or
/// schema — a property matched by `properties` or by a
/// `patternProperties` pattern is not "additional"),
/// `dependentRequired`, `dependentSchemas`, `$ref` /
/// `$defs` (local references only: `#` and `#/...` JSON
/// Pointers into the root schema; a `$ref`'s sibling
/// keywords still apply; reference chains deeper than 32
/// are reported as a circular `$ref`).
///
/// Deliberately NOT supported, and ignored when present
/// (documented, not silent — a schema that relies on them
/// is validated as if they were absent):
/// - `format` — annotations only in draft 2020-12, never
///   assertions by default.
/// - `$dynamicRef` / `$anchor` / `$schema` / `$id` /
///   `$comment` — dynamic references and anchors are out
///   of scope for this subset; `$schema`, `$id` and
///   `$comment` carry no assertion.
/// - `propertyNames`, `contentEncoding`, `contentMediaType`,
///   `contentSchema` — ignored, same reason as `format`.
/// - External `$ref`s (`http://...`, file paths) are not
///   ignored — they are a schema error, because silently
///   passing a document against an unfetched schema would
///   be worse than reporting it. A `$ref` that cannot be
///   resolved, or an invalid `pattern`, is likewise a
///   schema error.
///
/// `pattern` is NOT the full ECMA-262 syntax: the engine
/// in `pattern.mbt` supports literals, escapes, `.`,
/// character classes, `^` / `$`, `\b` / `\B`, groups,
/// alternation and quantifiers, but not backreferences,
/// lookaround, named groups, Unicode property escapes or
/// flags. A pattern using those is a schema error.
///
/// Other deliberate choices:
/// - `type: "integer"` matches `JsonValue::Int` and a
///   `JsonValue::Float` whose value is integral (for example
///   `1.0`); a non-finite float never matches `"integer"`.
/// - Numbers compare as `Double`, so `Int(1)` and
///   `Float(1.0)` are the same value for `minimum` /
///   `maximum` / `multipleOf` / `enum` / `const` (the same
///   cross-type rule `json_equal` uses).
/// - String lengths count characters (`String::length`,
///   the same measure the rest of moonmark uses).
/// - A schema that is not an object or a boolean is an
///   error at the path where it appears; a boolean schema
///   follows the spec (`true` accepts everything, `false`
///   rejects everything).
/// - Validation never panics: a malformed schema (a
///   `required` that is not an array of strings, a
///   `minimum` that is not a number, ...) is reported as a
///   schema error at that path instead of crashing.
///
/// ```moonbit
/// let schema = @moonmark.json_parse(
///   "{\"type\": \"object\", \"required\": [\"name\"], \"properties\": {\"name\": {\"type\": \"string\"}, \"port\": {\"type\": \"integer\", \"minimum\": 1, \"maximum\": 65535}}}"
/// ).unwrap()
/// @moonmark.json_schema_validate(
///   @moonmark.json_parse("{\"name\": \"moonmark\", \"port\": 0}").unwrap(), schema
/// )
/// // ["$.port: 0.0 is less than the minimum 1.0"]
/// @moonmark.toml_schema_validate_text(
///   "name = \"moonmark\"\nport = 8080\n", "{\"type\": \"object\", \"required\": [\"name\", \"port\"]}",
///   @moonmark.TomlVersion::V10
/// )
/// // Ok([])
/// ```

///|
/// Validate `value` against `schema` and return every
/// violation, each naming the JSON path where it occurred.
/// An empty array means the value is valid.
pub fn json_schema_validate(
  value : JsonValue,
  schema : JsonValue,
) -> Array[String] {
  let errors = []
  schema_validate_into(value, schema, "$", errors)
  errors
}

///|
/// True when `json_schema_validate` returns no errors.
pub fn json_schema_is_valid(value : JsonValue, schema : JsonValue) -> Bool {
  json_schema_validate(value, schema).length() == 0
}

///|
/// Parse both arguments as JSON and validate the document
/// against the schema. `Err` when either text fails to
/// parse as JSON; `Ok(errors)` otherwise (empty = valid).
pub fn json_schema_validate_text(
  value_text : String,
  schema_text : String,
) -> Result[Array[String], String] {
  match json_parse(value_text) {
    Err(msg) => Err("document is not valid JSON: " + msg)
    Ok(value) =>
      match json_parse(schema_text) {
        Err(msg) => Err("schema is not valid JSON: " + msg)
        Ok(schema) => Ok(json_schema_validate(value, schema))
      }
  }
}

///|
/// Parse TOML text (under `version`), convert the document
/// to plain JSON (`toml_value_to_json`, so datetimes become
/// strings and non-finite floats are an error), and validate
/// it against the JSON schema given as text. This is the
/// intended way to check a TOML configuration file against
/// a JSON Schema: TOML has no schema language of its own,
/// so the schema is written once in JSON and reused for
/// both JSON and TOML documents. `Err` when the TOML or
/// the schema fails to parse, or a value cannot be
/// represented in JSON; `Ok(errors)` otherwise.
pub fn toml_schema_validate_text(
  toml_text : String,
  schema_text : String,
  version : TomlVersion,
) -> Result[Array[String], String] {
  match toml_parse_version(toml_text, version) {
    Err(msg) => Err("TOML is not valid: " + msg)
    Ok(table) =>
      match toml_value_to_json(TomlValue::Table(table)) {
        Err(msg) => Err("TOML cannot be represented as JSON: " + msg)
        Ok(value) =>
          json_schema_validate_text(json_serialize(value), schema_text)
      }
  }
}

///|
/// The JSON type name of a value, as `type` sees it
/// (`"integer"` is reported as `"number"` here; the
/// integer check lives in `json_type_matches`).
fn json_type_name(value : JsonValue) -> String {
  match value {
    JsonValue::Null => "null"
    JsonValue::Bool(_) => "boolean"
    JsonValue::Int(_) => "integer"
    JsonValue::Float(_) => "number"
    JsonValue::String(_) => "string"
    JsonValue::Array(_) => "array"
    JsonValue::Object(_) => "object"
  }
}

///|
/// True when `value` has JSON Schema type `name`.
/// `"integer"` also matches an integral float;
/// `"number"` matches both integers and floats.
fn json_type_matches(value : JsonValue, name : String) -> Bool {
  match name {
    "null" =>
      match value {
        JsonValue::Null => true
        _ => false
      }
    "boolean" =>
      match value {
        JsonValue::Bool(_) => true
        _ => false
      }
    "integer" =>
      match value {
        JsonValue::Int(_) => true
        JsonValue::Float(f) => f % 1.0 == 0.0
        _ => false
      }
    "number" =>
      match value {
        JsonValue::Int(_) => true
        JsonValue::Float(_) => true
        _ => false
      }
    "string" =>
      match value {
        JsonValue::String(_) => true
        _ => false
      }
    "array" =>
      match value {
        JsonValue::Array(_) => true
        _ => false
      }
    "object" =>
      match value {
        JsonValue::Object(_) => true
        _ => false
      }
    _ => false
  }
}

///|
/// A JSON value as a number, or `None` when it is not one.
fn json_as_number(value : JsonValue) -> Double? {
  match value {
    JsonValue::Int(n) => Some(n.to_double())
    JsonValue::Float(f) => Some(f)
    _ => None
  }
}

///|
/// The value of field `key` in a schema object, or `None`
/// when the schema is not an object or has no such field.
fn schema_field(schema : JsonValue, key : String) -> JsonValue? {
  match schema {
    JsonValue::Object(table) => table.get(key)
    _ => None
  }
}

///|
/// The object at field `key` of a schema, or an empty map
/// when the field is missing or is not an object.
fn schema_object_field(
  schema : JsonValue,
  key : String,
) -> Map[String, JsonValue] {
  match schema_field(schema, key) {
    Some(JsonValue::Object(table)) => table
    _ => Map([])
  }
}

///|
/// Render a JSON value the way an error message shows it:
/// strings are shown bare, everything else as compact JSON.
fn schema_value_text(value : JsonValue) -> String {
  match value {
    JsonValue::String(s) => s
    _ => json_serialize(value)
  }
}

///|
/// The core validator without a reference context: the
/// schema itself is the root, and no `$ref` has been
/// followed yet.
fn schema_validate_into(
  value : JsonValue,
  schema : JsonValue,
  path : String,
  errors : Array[String],
) -> Unit {
  schema_validate_ctx(value, schema, path, errors, schema, 0)
}

///|
/// Maximum number of `$ref` follows in one validation
/// chain. A self-referencing schema (for example a tree
/// node whose `children` are `$ref: "#"` again) follows
/// one reference per document level, so real documents
/// stay far below this; only a genuine reference cycle
/// (a schema that references itself without consuming any
/// document depth) can reach it.
let schema_max_ref_depth : Int32 = 32

///|
/// Resolve a local `$ref` against the root schema.
/// `"#"` is the whole root; `"#/..."` is a JSON Pointer
/// into it (`~1` decodes to `/`, `~0` to `~`; object keys
/// and array indices both work). Anything else is an
/// error: external references (`http://...`, file paths)
/// are not supported, and a plain-name fragment (`#foo`,
/// the `$anchor` form) is not supported either. An
/// unresolvable pointer is an error too — a dangling
/// `$ref` is a broken schema, not a silent pass.
fn resolve_schema_ref(
  root : JsonValue,
  ref_text : String,
) -> Result[JsonValue, String] {
  if ref_text == "#" {
    return Ok(root)
  }
  if !ref_text.has_prefix("#/") {
    if ref_text.has_prefix("#") {
      return Err(
        "schema \"$ref\" \"" +
        ref_text +
        "\" is a plain-name fragment; $anchor is not supported",
      )
    }
    return Err(
      "schema \"$ref\" \"" +
      ref_text +
      "\" is not a local reference; external references are not supported",
    )
  }
  let ref_chars = ref_text.to_array()
  let pointer = chars_to_string(sub_chars(ref_chars, 2, ref_chars.length()))
  // Split the pointer on '/' by hand: `String::split`
  // returns `StringView`s here, and the walker below
  // wants plain `String` segments.
  let segments = []
  let pointer_chars = pointer.to_array()
  let mut start = 0
  let mut i = 0
  while i <= pointer_chars.length() {
    if i == pointer_chars.length() || pointer_chars[i] == '/' {
      segments.push(chars_to_string(sub_chars(pointer_chars, start, i)))
      start = i + 1
    }
    i += 1
  }
  let mut current = root
  for raw in segments {
    let segment = json_pointer_unescape(raw)
    match segment {
      Err(msg) => return Err(msg)
      Ok(key) =>
        match current {
          JsonValue::Object(table) =>
            match table.get(key) {
              Some(next) => current = next
              None =>
                return Err(
                  "schema \"$ref\" \"" +
                  ref_text +
                  "\" cannot be resolved: no such key \"" +
                  key +
                  "\"",
                )
            }
          JsonValue::Array(items) =>
            match json_pointer_index(key) {
              Some(idx) =>
                if idx < items.length() {
                  current = items[idx]
                } else {
                  return Err(
                    "schema \"$ref\" \"" +
                    ref_text +
                    "\" cannot be resolved: array index " +
                    idx.to_string() +
                    " is out of range",
                  )
                }
              None =>
                return Err(
                  "schema \"$ref\" \"" +
                  ref_text +
                  "\" cannot be resolved: \"" +
                  key +
                  "\" is not an array index",
                )
            }
          _ =>
            return Err(
              "schema \"$ref\" \"" +
              ref_text +
              "\" cannot be resolved: \"" +
              key +
              "\" does not point into an object or array",
            )
        }
    }
  }
  Ok(current)
}

///|
/// Decode one JSON Pointer segment: `~1` is `/`,
/// `~0` is `~`; any other `~` escape is an error.
fn json_pointer_unescape(segment : String) -> Result[String, String] {
  let chars = segment.to_array()
  let out = []
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '~' {
      if i + 1 >= chars.length() {
        return Err(
          "schema \"$ref\" has an invalid JSON Pointer escape: trailing '~'",
        )
      }
      match chars[i + 1] {
        '0' => out.push('~')
        '1' => out.push('/')
        _ =>
          return Err(
            "schema \"$ref\" has an invalid JSON Pointer escape: \"~" +
            String::from_array([chars[i + 1]]) +
            "\"",
          )
      }
      i += 2
    } else {
      out.push(chars[i])
      i += 1
    }
  }
  Ok(String::from_array(out))
}

///|
/// Parse a JSON Pointer array index: all digits, no sign.
/// `None` when the segment is not a plain index.
fn json_pointer_index(segment : String) -> Int32? {
  let chars = segment.to_array()
  if chars.length() == 0 {
    return None
  }
  let mut value = 0
  for c in chars {
    if c < '0' || c > '9' {
      return None
    }
    value = value * 10 + (c.to_int() - '0'.to_int())
    if value > 1000000 {
      return None
    }
  }
  Some(value)
}

///|
/// The core validator: check `value` against `schema` at
/// `path`, appending every violation to `errors`.
fn schema_validate_ctx(
  value : JsonValue,
  schema : JsonValue,
  path : String,
  errors : Array[String],
  root : JsonValue,
  ref_depth : Int32,
) -> Unit {
  match schema {
    JsonValue::Bool(true) => ()
    JsonValue::Bool(false) =>
      errors.push(path + ": value is not allowed (false schema)")
    JsonValue::Object(_) => {
      // $ref: resolve a local reference against the root
      // schema and validate against the target too. The
      // sibling keywords below still apply (draft 2020-12
      // semantics: `$ref` does not swallow its siblings).
      // `ref_depth` counts only `$ref` follows, so deeply
      // nested documents are not limited by it; a
      // reference chain deeper than 32 is reported as a
      // circular `$ref` instead of recursing forever.
      match schema_field(schema, "$ref") {
        Some(JsonValue::String(ref_text)) =>
          match resolve_schema_ref(root, ref_text) {
            Ok(target) =>
              if ref_depth >= schema_max_ref_depth {
                errors.push(
                  path +
                  ": circular $ref: reference depth exceeds 32 at \"" +
                  ref_text +
                  "\"",
                )
              } else {
                schema_validate_ctx(
                  value,
                  target,
                  path,
                  errors,
                  root,
                  ref_depth + 1,
                )
              }
            Err(msg) => errors.push(path + ": " + msg)
          }
        Some(_) => errors.push(path + ": schema \"$ref\" must be a string")
        None => ()
      }
      // type
      match schema_field(schema, "type") {
        Some(JsonValue::String(name)) =>
          if !json_type_matches(value, name) {
            errors.push(
              path +
              ": expected type " +
              name +
              ", got " +
              json_type_name(value),
            )
          }
        Some(JsonValue::Array(names)) => {
          let mut ok = false
          for n in names {
            match n {
              JsonValue::String(name) =>
                if json_type_matches(value, name) {
                  ok = true
                }
              _ => ()
            }
          }
          if !ok {
            errors.push(
              path +
              ": expected one of the types " +
              json_serialize(JsonValue::Array(names)) +
              ", got " +
              json_type_name(value),
            )
          }
        }
        Some(_) =>
          errors.push(
            path + ": schema \"type\" must be a string or an array of strings",
          )
        None => ()
      }
      // enum / const
      match schema_field(schema, "enum") {
        Some(JsonValue::Array(options)) => {
          let mut ok = false
          for o in options {
            if json_equal(value, o) {
              ok = true
            }
          }
          if !ok {
            errors.push(
              path +
              ": " +
              schema_value_text(value) +
              " is not one of the allowed values " +
              json_serialize(JsonValue::Array(options)),
            )
          }
        }
        Some(_) => errors.push(path + ": schema \"enum\" must be an array")
        None => ()
      }
      match schema_field(schema, "const") {
        Some(expected) =>
          if !json_equal(value, expected) {
            errors.push(
              path +
              ": expected the constant value " +
              json_serialize(expected) +
              ", got " +
              schema_value_text(value),
            )
          }
        None => ()
      }
      // allOf / anyOf / oneOf / not
      match schema_field(schema, "allOf") {
        Some(JsonValue::Array(subs)) =>
          for s in subs {
            schema_validate_ctx(value, s, path, errors, root, ref_depth)
          }
        Some(_) =>
          errors.push(path + ": schema \"allOf\" must be an array of schemas")
        None => ()
      }
      match schema_field(schema, "anyOf") {
        Some(JsonValue::Array(subs)) => {
          let mut ok = false
          for s in subs {
            let trial = []
            schema_validate_ctx(value, s, path, trial, root, ref_depth)
            if trial.length() == 0 {
              ok = true
            }
          }
          if !ok {
            errors.push(
              path + ": value does not match any of the \"anyOf\" schemas",
            )
          }
        }
        Some(_) =>
          errors.push(path + ": schema \"anyOf\" must be an array of schemas")
        None => ()
      }
      match schema_field(schema, "oneOf") {
        Some(JsonValue::Array(subs)) => {
          let mut count = 0
          for s in subs {
            let trial = []
            schema_validate_ctx(value, s, path, trial, root, ref_depth)
            if trial.length() == 0 {
              count += 1
            }
          }
          if count != 1 {
            errors.push(
              path +
              ": value matches " +
              count.to_string() +
              " of the \"oneOf\" schemas, expected exactly 1",
            )
          }
        }
        Some(_) =>
          errors.push(path + ": schema \"oneOf\" must be an array of schemas")
        None => ()
      }
      match schema_field(schema, "not") {
        Some(sub) => {
          let trial = []
          schema_validate_ctx(value, sub, path, trial, root, ref_depth)
          if trial.length() == 0 {
            errors.push(path + ": value matches the \"not\" schema")
          }
        }
        None => ()
      }
      // if / then / else
      match schema_field(schema, "if") {
        Some(cond) => {
          let trial = []
          schema_validate_ctx(value, cond, path, trial, root, ref_depth)
          if trial.length() == 0 {
            match schema_field(schema, "then") {
              Some(then_schema) =>
                schema_validate_ctx(
                  value, then_schema, path, errors, root, ref_depth,
                )
              None => ()
            }
          } else {
            match schema_field(schema, "else") {
              Some(else_schema) =>
                schema_validate_ctx(
                  value, else_schema, path, errors, root, ref_depth,
                )
              None => ()
            }
          }
        }
        None => ()
      }
      // numeric keywords
      match json_as_number(value) {
        Some(num) => {
          match schema_field(schema, "minimum") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if num < b {
                    errors.push(
                      path +
                      ": " +
                      num.to_string() +
                      " is less than the minimum " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"minimum\" must be a number")
              }
            None => ()
          }
          match schema_field(schema, "maximum") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if num > b {
                    errors.push(
                      path +
                      ": " +
                      num.to_string() +
                      " is greater than the maximum " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"maximum\" must be a number")
              }
            None => ()
          }
          match schema_field(schema, "exclusiveMinimum") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if num <= b {
                    errors.push(
                      path +
                      ": " +
                      num.to_string() +
                      " is not greater than the exclusive minimum " +
                      b.to_string(),
                    )
                  }
                None => ()
              }
            None => ()
          }
          match schema_field(schema, "exclusiveMaximum") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if num >= b {
                    errors.push(
                      path +
                      ": " +
                      num.to_string() +
                      " is not less than the exclusive maximum " +
                      b.to_string(),
                    )
                  }
                None => ()
              }
            None => ()
          }
          match schema_field(schema, "multipleOf") {
            Some(divisor) =>
              match json_as_number(divisor) {
                Some(d) =>
                  if d == 0.0 {
                    errors.push(
                      path + ": schema \"multipleOf\" must not be zero",
                    )
                  } else if num % d != 0.0 {
                    errors.push(
                      path +
                      ": " +
                      num.to_string() +
                      " is not a multiple of " +
                      d.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"multipleOf\" must be a number")
              }
            None => ()
          }
        }
        None => ()
      }
      // string keywords
      match value {
        JsonValue::String(s) => {
          let len = s.length().to_double()
          match schema_field(schema, "minLength") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if len < b {
                    errors.push(
                      path +
                      ": string length " +
                      s.length().to_string() +
                      " is less than the minimum length " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"minLength\" must be a number")
              }
            None => ()
          }
          match schema_field(schema, "maxLength") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if len > b {
                    errors.push(
                      path +
                      ": string length " +
                      s.length().to_string() +
                      " is greater than the maximum length " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"maxLength\" must be a number")
              }
            None => ()
          }
          // pattern: unanchored search, JSON Schema
          // semantics (see `pattern.mbt`). An invalid
          // pattern is a schema error, not a silent pass.
          match schema_field(schema, "pattern") {
            Some(JsonValue::String(pattern)) =>
              match regex_search(pattern, s) {
                Ok(true) => ()
                Ok(false) =>
                  errors.push(
                    path +
                    ": \"" +
                    s +
                    "\" does not match pattern \"" +
                    pattern +
                    "\"",
                  )
                Err(msg) =>
                  errors.push(
                    path +
                    ": schema \"pattern\" is not a valid regular expression: " +
                    msg,
                  )
              }
            Some(_) =>
              errors.push(path + ": schema \"pattern\" must be a string")
            None => ()
          }
        }
        _ => ()
      }
      // array keywords
      match value {
        JsonValue::Array(items) => {
          let len = items.length().to_double()
          match schema_field(schema, "minItems") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if len < b {
                    errors.push(
                      path +
                      ": array has " +
                      items.length().to_string() +
                      " items, less than the minimum " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"minItems\" must be a number")
              }
            None => ()
          }
          match schema_field(schema, "maxItems") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if len > b {
                    errors.push(
                      path +
                      ": array has " +
                      items.length().to_string() +
                      " items, more than the maximum " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(path + ": schema \"maxItems\" must be a number")
              }
            None => ()
          }
          match schema_field(schema, "uniqueItems") {
            Some(JsonValue::Bool(true)) => {
              let mut i = 0
              while i < items.length() {
                let mut j = i + 1
                while j < items.length() {
                  if json_equal(items[i], items[j]) {
                    errors.push(
                      path +
                      ": array items " +
                      i.to_string() +
                      " and " +
                      j.to_string() +
                      " are duplicates, but \"uniqueItems\" is true",
                    )
                  }
                  j += 1
                }
                i += 1
              }
            }
            Some(JsonValue::Bool(false)) => ()
            Some(_) =>
              errors.push(path + ": schema \"uniqueItems\" must be a boolean")
            None => ()
          }
          // prefixItems applies to the first N items, items to the rest
          let prefix_len = match schema_field(schema, "prefixItems") {
            Some(JsonValue::Array(subs)) => {
              let mut i = 0
              while i < subs.length() && i < items.length() {
                schema_validate_ctx(
                  items[i],
                  subs[i],
                  path + "[" + i.to_string() + "]",
                  errors,
                  root,
                  ref_depth,
                )
                i += 1
              }
              subs.length()
            }
            Some(_) => {
              errors.push(
                path + ": schema \"prefixItems\" must be an array of schemas",
              )
              0
            }
            None => 0
          }
          match schema_field(schema, "items") {
            Some(item_schema) => {
              let mut i = prefix_len
              while i < items.length() {
                schema_validate_ctx(
                  items[i],
                  item_schema,
                  path + "[" + i.to_string() + "]",
                  errors,
                  root,
                  ref_depth,
                )
                i += 1
              }
            }
            None => ()
          }
          match schema_field(schema, "contains") {
            Some(item_schema) => {
              let mut count = 0
              for item in items {
                let trial = []
                schema_validate_ctx(
                  item, item_schema, path, trial, root, ref_depth,
                )
                if trial.length() == 0 {
                  count += 1
                }
              }
              let min_contains = match schema_field(schema, "minContains") {
                Some(bound) =>
                  match json_as_number(bound) {
                    Some(b) => b
                    None => 1.0
                  }
                None => 1.0
              }
              let max_contains = match schema_field(schema, "maxContains") {
                Some(bound) =>
                  match json_as_number(bound) {
                    Some(b) => b
                    None => -1.0
                  }
                None => -1.0
              }
              if count.to_double() < min_contains {
                errors.push(
                  path +
                  ": array contains " +
                  count.to_string() +
                  " item(s) matching \"contains\", less than the minimum " +
                  min_contains.to_string(),
                )
              }
              if max_contains >= 0.0 && count.to_double() > max_contains {
                errors.push(
                  path +
                  ": array contains " +
                  count.to_string() +
                  " item(s) matching \"contains\", more than the maximum " +
                  max_contains.to_string(),
                )
              }
            }
            None => ()
          }
        }
        _ => ()
      }
      // object keywords
      match value {
        JsonValue::Object(table) => {
          let mut count = 0
          for _ in table.keys() {
            count += 1
          }
          match schema_field(schema, "minProperties") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if count.to_double() < b {
                    errors.push(
                      path +
                      ": object has " +
                      count.to_string() +
                      " properties, less than the minimum " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(
                    path + ": schema \"minProperties\" must be a number",
                  )
              }
            None => ()
          }
          match schema_field(schema, "maxProperties") {
            Some(bound) =>
              match json_as_number(bound) {
                Some(b) =>
                  if count.to_double() > b {
                    errors.push(
                      path +
                      ": object has " +
                      count.to_string() +
                      " properties, more than the maximum " +
                      b.to_string(),
                    )
                  }
                None =>
                  errors.push(
                    path + ": schema \"maxProperties\" must be a number",
                  )
              }
            None => ()
          }
          match schema_field(schema, "required") {
            Some(JsonValue::Array(names)) =>
              for n in names {
                match n {
                  JsonValue::String(key) =>
                    match table.get(key) {
                      Some(_) => ()
                      None =>
                        errors.push(
                          path + ": missing required property \"" + key + "\"",
                        )
                    }
                  _ =>
                    errors.push(
                      path + ": schema \"required\" must be an array of strings",
                    )
                }
              }
            Some(_) =>
              errors.push(
                path + ": schema \"required\" must be an array of strings",
              )
            None => ()
          }
          let props = schema_object_field(schema, "properties")
          for k in props.keys() {
            match (props.get(k), table.get(k)) {
              (Some(sub), Some(v)) =>
                schema_validate_ctx(
                  v,
                  sub,
                  path + "." + k,
                  errors,
                  root,
                  ref_depth,
                )
              _ => ()
            }
          }
          // patternProperties: a property whose name matches
          // a pattern is validated against that pattern's
          // subschema (a property may match several
          // patterns, and then every matching subschema
          // applies). Matched names are recorded so the
          // additionalProperties check below does not count
          // them as extra. An invalid pattern is a schema
          // error, not a silent pass.
          let matched_by_pattern : Map[String, Bool] = Map([])
          match schema_field(schema, "patternProperties") {
            Some(JsonValue::Object(patterns)) =>
              for key in table.keys() {
                match table.get(key) {
                  Some(v) =>
                    for pat in patterns.keys() {
                      match patterns.get(pat) {
                        Some(sub) =>
                          match regex_search(pat, key) {
                            Ok(true) => {
                              matched_by_pattern[key] = true
                              schema_validate_ctx(
                                v,
                                sub,
                                path + "." + key,
                                errors,
                                root,
                                ref_depth,
                              )
                            }
                            Ok(false) => ()
                            Err(msg) =>
                              errors.push(
                                path +
                                ": schema \"patternProperties\" pattern \"" +
                                pat +
                                "\" is not a valid regular expression: " +
                                msg,
                              )
                          }
                        None => ()
                      }
                    }
                  None => ()
                }
              }
            Some(_) =>
              errors.push(
                path + ": schema \"patternProperties\" must be an object",
              )
            None => ()
          }
          // additionalProperties: false rejects, a schema validates, true/absent allows.
          // A property counts as "additional" only when
          // neither `properties` nor `patternProperties`
          // matched it.
          match schema_field(schema, "additionalProperties") {
            Some(JsonValue::Bool(false)) =>
              for k in table.keys() {
                match props.get(k) {
                  Some(_) => ()
                  None =>
                    match matched_by_pattern.get(k) {
                      Some(_) => ()
                      None =>
                        errors.push(
                          path +
                          ": additional property \"" +
                          k +
                          "\" is not allowed",
                        )
                    }
                }
              }
            Some(JsonValue::Bool(true)) => ()
            Some(sub) =>
              for k in table.keys() {
                match props.get(k) {
                  Some(_) => ()
                  None =>
                    match matched_by_pattern.get(k) {
                      Some(_) => ()
                      None =>
                        match table.get(k) {
                          Some(v) =>
                            schema_validate_ctx(
                              v,
                              sub,
                              path + "." + k,
                              errors,
                              root,
                              ref_depth,
                            )
                          None => ()
                        }
                    }
                }
              }
            None => ()
          }
          let dep_req = schema_object_field(schema, "dependentRequired")
          for k in dep_req.keys() {
            match table.get(k) {
              Some(_) =>
                match dep_req.get(k) {
                  Some(JsonValue::Array(names)) =>
                    for n in names {
                      match n {
                        JsonValue::String(key) =>
                          match table.get(key) {
                            Some(_) => ()
                            None =>
                              errors.push(
                                path +
                                ": property \"" +
                                k +
                                "\" requires property \"" +
                                key +
                                "\"",
                              )
                          }
                        _ =>
                          errors.push(
                            path +
                            ": schema \"dependentRequired\" values must be arrays of strings",
                          )
                      }
                    }
                  Some(_) =>
                    errors.push(
                      path +
                      ": schema \"dependentRequired\" values must be arrays of strings",
                    )
                  None => ()
                }
              None => ()
            }
          }
          let dep_schemas = schema_object_field(schema, "dependentSchemas")
          for k in dep_schemas.keys() {
            match table.get(k) {
              Some(_) =>
                match dep_schemas.get(k) {
                  Some(sub) =>
                    schema_validate_ctx(
                      value, sub, path, errors, root, ref_depth,
                    )
                  None => ()
                }
              None => ()
            }
          }
        }
        _ => ()
      }
    }
    _ => errors.push(path + ": schema must be an object or a boolean")
  }
}
