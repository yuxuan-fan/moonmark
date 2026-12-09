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
/// `minLength` / `maxLength`, `minItems` / `maxItems`,
/// `uniqueItems`, `items`, `prefixItems`, `contains` (+
/// `minContains` / `maxContains`), `minProperties` /
/// `maxProperties`, `required`, `properties`,
/// `additionalProperties` (boolean or schema),
/// `dependentRequired`, `dependentSchemas`.
///
/// Deliberately NOT supported, and ignored when present
/// (documented, not silent — a schema that relies on them
/// is validated as if they were absent):
/// - `pattern` / `patternProperties` — JSON Schema patterns
///   are ECMA-262 regular expressions; moonmark has no regex
///   engine, and a half-correct pattern matcher would be
///   worse than none. Use `minLength` / `maxLength` / `enum`
///   for the constraints that matter, or check the pattern
///   in the calling code.
/// - `format` — annotations only in draft 2020-12, never
///   assertions by default.
/// - `$ref` / `$defs` / `$schema` / `$id` / `$comment` —
///   reference resolution is out of scope for this subset;
///   inline the schema instead.
/// - `propertyNames`, `contentEncoding`, `contentMediaType`,
///   `contentSchema` — ignored, same reason as `format`.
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
/// The core validator: check `value` against `schema` at
/// `path`, appending every violation to `errors`.
fn schema_validate_into(
  value : JsonValue,
  schema : JsonValue,
  path : String,
  errors : Array[String],
) -> Unit {
  match schema {
    JsonValue::Bool(true) => ()
    JsonValue::Bool(false) =>
      errors.push(path + ": value is not allowed (false schema)")
    JsonValue::Object(_) => {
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
            schema_validate_into(value, s, path, errors)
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
            schema_validate_into(value, s, path, trial)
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
            schema_validate_into(value, s, path, trial)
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
          schema_validate_into(value, sub, path, trial)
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
          schema_validate_into(value, cond, path, trial)
          if trial.length() == 0 {
            match schema_field(schema, "then") {
              Some(then_schema) =>
                schema_validate_into(value, then_schema, path, errors)
              None => ()
            }
          } else {
            match schema_field(schema, "else") {
              Some(else_schema) =>
                schema_validate_into(value, else_schema, path, errors)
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
                schema_validate_into(
                  items[i],
                  subs[i],
                  path + "[" + i.to_string() + "]",
                  errors,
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
                schema_validate_into(
                  items[i],
                  item_schema,
                  path + "[" + i.to_string() + "]",
                  errors,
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
                schema_validate_into(item, item_schema, path, trial)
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
                schema_validate_into(v, sub, path + "." + k, errors)
              _ => ()
            }
          }
          // additionalProperties: false rejects, a schema validates, true/absent allows
          match schema_field(schema, "additionalProperties") {
            Some(JsonValue::Bool(false)) =>
              for k in table.keys() {
                match props.get(k) {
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
            Some(JsonValue::Bool(true)) => ()
            Some(sub) =>
              for k in table.keys() {
                match props.get(k) {
                  Some(_) => ()
                  None =>
                    match table.get(k) {
                      Some(v) =>
                        schema_validate_into(v, sub, path + "." + k, errors)
                      None => ()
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
                  Some(sub) => schema_validate_into(value, sub, path, errors)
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
