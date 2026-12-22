///|
/// JSON Schema validation — the fourth tool module of moonmark,
/// next to the CommonMark parser, the TOML parser and the JSON
/// parser. It validates a parsed `JsonValue` (from JSON text,
/// or from a TOML document converted with `toml_value_to_json`)
/// against a JSON Schema, and returns every violation as a
/// human-readable error naming the JSON path (for example
/// `$.server.port: 0 is less than the minimum 1`).
///
/// Delivery goal: full JSON Schema draft 2020-12
/// compatibility. Keywords implemented so far:
/// `type` (string or array), `enum`, `const`, `allOf`,
/// `anyOf`, `oneOf`, `not`, `if` / `then` / `else`,
/// `minimum` / `maximum` / `exclusiveMinimum` /
/// `exclusiveMaximum` (numeric form only — the pre-2019-09
/// boolean form is ignored, see below), `multipleOf`,
/// `minLength` / `maxLength`, `pattern` (see `pattern.mbt`;
/// full ECMA-262 compatibility is the goal there),
/// `minItems` / `maxItems`,
/// `uniqueItems`, `items`, `prefixItems`, `contains` (+
/// `minContains` / `maxContains`), `minProperties` /
/// `maxProperties`, `required`, `properties`,
/// `patternProperties`, `additionalProperties` (boolean or
/// schema — a property matched by `properties` or by a
/// `patternProperties` pattern is not "additional"),
/// `dependentRequired`, `dependentSchemas`, `propertyNames`,
/// `contentEncoding` / `contentMediaType` / `contentSchema`
/// (see below), `$ref` / `$defs`, `$id` / `$anchor` /
/// `$dynamicAnchor` / `$dynamicRef` (see below).
///
/// `format` is annotation-only by default, as draft
/// 2020-12 requires. `SchemaOptions::assert_format`
/// switches it on (see `format.mbt` for the formats
/// checked and their limits); unknown formats are never
/// assertions.
///
/// `$id` creates a schema resource: the root schema and
/// every registered document are indexed by URI, nested
/// `$id`s (resolved against the enclosing base URI, RFC
/// 3986 relative resolution including dot-segment
/// removal) register their subschema as a resource other
/// references can name, and entering a subschema with an
/// `$id` changes the base URI its inner references
/// resolve against. Anchors belong to the innermost
/// enclosing resource. A duplicate `$id` naming two
/// different schemas, and an `$id` with a non-empty
/// fragment (draft 2020-12 forbids it), are schema
/// errors. `$ref` resolves local references (`#`, `#/...`
/// JSON Pointers, `#name` plain-name fragments to
/// `$anchor` / `$dynamicAnchor`) against the current
/// base, and external references by resolving the
/// reference URI against the base and looking the result
/// up in the resource index (which holds the root schema,
/// its nested `$id` resources, and every document in the
/// `SchemaRegistry` under both its registration URI and
/// its canonical `$id`); a `$ref`'s sibling keywords
/// still apply. `$dynamicRef` first resolves statically;
/// when the static target carries the named
/// `$dynamicAnchor`, the dynamic scope is walked
/// outermost first and the first resource defining that
/// dynamic anchor wins, so a schema that extends another
/// can override its `$dynamicAnchor`s. Reference chains
/// deeper than `SchemaOptions::max_ref_depth` (default
/// 32) are reported as a circular `$ref`.
///
/// `contentEncoding` asserts the string is valid in the
/// named encoding for the RFC 2045 values this validator
/// decodes (`base64`, `quoted-printable`; `7bit` / `8bit`
/// / `binary` are the identity); other encodings carry no
/// assertion. `contentMediaType` asserts the (decoded)
/// content parses as the named type for JSON
/// (`application/json`, any `+json` suffix type), YAML
/// (`application/yaml`, `text/yaml`, `+yaml`), and TOML
/// (`application/toml`) — parameters such as
/// `; charset=utf-8` are ignored — and `contentSchema`
/// then validates the parsed content; other media types
/// cannot be checked, and `contentSchema` without a
/// checkable `contentMediaType` is ignored.
///
/// Annotation keywords, ignored when present (as draft
/// 2020-12 provides — they carry no assertion):
/// `$schema`, `$comment`, `title`, `description`,
/// `default`, `examples`, `readOnly`, `writeOnly`,
/// `deprecated`.
/// - External `$ref`s to a document that was not
///   registered are a schema error, because silently
///   passing a document against an unfetched schema would
///   be worse than reporting it. A `$ref` that cannot be
///   resolved, or an invalid `pattern`, is likewise a
///   schema error.
///
/// `pattern` uses the engine in `pattern.mbt`, whose
/// delivery goal is full ECMA-262 compatibility; it
/// currently supports literals, escapes, `.`, character
/// classes, `^` / `$`, `\b` / `\B`, groups (including
/// named groups), backreferences (any number of digits —
/// `\10` can name group 10 — and `\k<name>`), legacy
/// octal escapes, lookaround, alternation, quantifiers
/// and Unicode property escapes (`\p{...}`: every general
/// category, every ECMA-262 binary property and all 175
/// Unicode scripts via `sc=` / `scx=`). The `u` and `v`
/// (unicodeSets) flags are available through
/// `regex_search_with_flags`; JSON Schema `pattern`
/// itself is the flagless form. The `d` / `g` / `i` /
/// `m` / `s` / `y` flags and the Unicode properties of
/// strings are not yet implemented — a pattern using
/// them (or an unsupported property) is a schema error,
/// never a silent mis-match. See `pattern.mbt`.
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
  json_schema_validate_text_with_options(
    value_text,
    schema_text,
    SchemaOptions::default(),
  )
}

///|
/// Options for JSON Schema validation, for
/// `json_schema_validate_with_options` (and the
/// `..._text_with_options` variants). `assert_format`
/// switches `format` from annotation-only (the draft
/// 2020-12 default) to assertion: a string whose `format`
/// is a known one (see `format.mbt`) must match it.
/// `max_ref_depth` caps how many `$ref` / `$dynamicRef`
/// follows one validation chain may take (default 32):
/// raise it when a legitimately deep recursive document
/// must validate — a genuinely circular schema then
/// recurses that much further before it is reported, so
/// keep the value as small as the documents need.
/// `registry` holds the external documents `$ref` may
/// point at (see `SchemaRegistry`).
pub(all) struct SchemaOptions {
  assert_format : Bool
  max_ref_depth : Int32
  registry : SchemaRegistry
}

///|
/// Default options: `format` is annotation-only, the
/// reference depth cap is 32, and the registry is empty.
pub fn SchemaOptions::default() -> SchemaOptions {
  SchemaOptions::{
    assert_format: false,
    max_ref_depth: schema_default_max_ref_depth,
    registry: SchemaRegistry::new(),
  }
}

///|
/// An in-memory registry of external schema documents,
/// keyed by the URI the document was retrieved from
/// (`"https://example.com/defs.json"`, `"other.json"`).
/// References resolve against the current base URI and
/// are looked up in the resource index, which contains
/// each registered document under its registration URI,
/// its canonical `$id` (when it has one), and every
/// nested `$id` resource inside it — so a relative
/// reference like `"other.json"` from a schema based at
/// `"https://example.com/root.json"` finds the document
/// registered as `"https://example.com/other.json"`, and
/// vice versa through the exact-URI fallback.
/// MoonBit has no network access here, so there is no
/// fetching: a document is usable only after it was
/// registered, and an unregistered external reference is a
/// schema error, never a silent pass. A `SchemaRegistry`
/// is an ordinary value: pass it around, register into it,
/// and hand it to the validator through `SchemaOptions`.
/// (There is deliberately no global registry: MoonBit has
/// no mutable top-level state, and an explicit registry
/// keeps validation deterministic — the same inputs always
/// give the same result.)
pub struct SchemaRegistry {
  schemas : Map[String, JsonValue]
}

///|
/// An empty registry.
pub fn SchemaRegistry::new() -> SchemaRegistry {
  SchemaRegistry::{ schemas: Map([]), }
}

///|
/// Register the schema document parsed from `schema_json`
/// under `uri`. `Err` when the text is not valid JSON;
/// a later registration under the same URI replaces the
/// earlier one.
pub fn SchemaRegistry::register(
  self : SchemaRegistry,
  uri : String,
  schema_json : String,
) -> Result[Unit, String] {
  match json_parse(schema_json) {
    Err(msg) =>
      Err("cannot register schema \"" + uri + "\": not valid JSON: " + msg)
    Ok(schema) => {
      self.schemas[uri] = schema
      Ok(())
    }
  }
}

///|
/// Register an already-parsed schema document under `uri`.
pub fn SchemaRegistry::register_value(
  self : SchemaRegistry,
  uri : String,
  schema : JsonValue,
) -> Unit {
  self.schemas[uri] = schema
}

///|
/// Validate `value` against `schema` with `options`, and
/// return every violation. An empty array means the value
/// is valid.
pub fn json_schema_validate_with_options(
  value : JsonValue,
  schema : JsonValue,
  options : SchemaOptions,
) -> Array[String] {
  let errors = []
  schema_validate_with_options_into(value, schema, "$", errors, options)
  errors
}

///|
/// True when `json_schema_validate_with_options` returns no
/// errors.
pub fn json_schema_is_valid_with_options(
  value : JsonValue,
  schema : JsonValue,
  options : SchemaOptions,
) -> Bool {
  json_schema_validate_with_options(value, schema, options).length() == 0
}

///|
/// Parse both arguments as JSON and validate the document
/// against the schema with `options`. `Err` when either
/// text fails to parse as JSON; `Ok(errors)` otherwise.
pub fn json_schema_validate_text_with_options(
  value_text : String,
  schema_text : String,
  options : SchemaOptions,
) -> Result[Array[String], String] {
  match json_parse(value_text) {
    Err(msg) => Err("document is not valid JSON: " + msg)
    Ok(value) =>
      match json_parse(schema_text) {
        Err(msg) => Err("schema is not valid JSON: " + msg)
        Ok(schema) =>
          Ok(json_schema_validate_with_options(value, schema, options))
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
  toml_schema_validate_text_with_options(
    toml_text,
    schema_text,
    version,
    SchemaOptions::default(),
  )
}

///|
/// Like `toml_schema_validate_text`, but with `options`
/// (for example to assert `format`, or to resolve an
/// external `$ref` through a registered schema).
pub fn toml_schema_validate_text_with_options(
  toml_text : String,
  schema_text : String,
  version : TomlVersion,
  options : SchemaOptions,
) -> Result[Array[String], String] {
  match toml_parse_version(toml_text, version) {
    Err(msg) => Err("TOML is not valid: " + msg)
    Ok(table) =>
      match toml_value_to_json(TomlValue::Table(table)) {
        Err(msg) => Err("TOML cannot be represented as JSON: " + msg)
        Ok(value) =>
          json_schema_validate_text_with_options(
            json_serialize(value),
            schema_text,
            options,
          )
      }
  }
}

///|
/// Decode a string instance per its `contentEncoding`
/// (RFC 2045 section 6.1 values): base64 and
/// quoted-printable are decoded and must be valid UTF-8
/// afterwards; 7bit / 8bit / binary are the identity.
/// Any other encoding yields `Ok(None)`: no assertion
/// this validator can check, and the caller skips the
/// media-type checks instead of running them on encoded
/// bytes.
fn content_decode(s : String, encoding : String) -> Result[String?, String] {
  match encoding {
    "7bit" | "8bit" | "binary" => Ok(Some(s))
    "base64" =>
      match base64_decode(s) {
        Ok(bytes) =>
          match utf8_bytes_to_string(bytes) {
            Ok(text) => Ok(Some(text))
            Err(msg) =>
              Err("content is not valid UTF-8 after base64 decoding: " + msg)
          }
        Err(msg) => Err("content is not valid base64: " + msg)
      }
    "quoted-printable" =>
      match quoted_printable_decode(s) {
        Ok(bytes) =>
          match utf8_bytes_to_string(bytes) {
            Ok(text) => Ok(Some(text))
            Err(msg) =>
              Err(
                "content is not valid UTF-8 after " +
                "quoted-printable decoding: " +
                msg,
              )
          }
        Err(msg) => Err("content is not valid quoted-printable: " + msg)
      }
    _ => Ok(None)
  }
}

///|
/// The essence of a media type: lowercased, parameters
/// (`; charset=...`) stripped, surrounding space trimmed.
fn media_type_essence(media_type : String) -> String {
  let out = StringBuilder()
  for c in media_type.to_array() {
    if c == ';' {
      break
    }
    if c == ' ' || c == '\t' {
      continue
    }
    if c >= 'A' && c <= 'Z' {
      out.write_char(@internal.int_to_char(c.to_int() + 32))
    } else {
      out.write_char(c)
    }
  }
  out.to_string()
}

///|
/// True when the essence ends with the structured-syntax
/// suffix (`+json`, `+yaml`).
fn media_type_has_suffix(essence : String, suffix : String) -> Bool {
  let chars = essence.to_array()
  let tail = suffix.to_array()
  if chars.length() <= tail.length() {
    return false
  }
  let offset = chars.length() - tail.length()
  for i in 0..<tail.length() {
    if chars[offset + i] != tail[i] {
      return false
    }
  }
  true
}

///|
/// Parse decoded content per its `contentMediaType`, for
/// the media types this validator can check: JSON
/// (`application/json` and any `+json` suffix type),
/// YAML (`application/yaml`, `text/yaml`,
/// `application/x-yaml`, `+yaml`), and TOML
/// (`application/toml`). Parameters such as
/// `; charset=utf-8` are ignored. Returns `None` for
/// other media types (no assertion), `Some(Err(label))`
/// when the content does not parse, and `Some(Ok(value))`
/// with the parsed content for `contentSchema`. TOML
/// date/time values become strings, as in the config
/// converter.
fn content_parse(
  text : String,
  media_type : String,
) -> Result[JsonValue, String]? {
  let essence = media_type_essence(media_type)
  if essence == "application/json" || media_type_has_suffix(essence, "+json") {
    return match json_parse(text) {
      Ok(value) => Some(Ok(value))
      Err(_) => Some(Err("JSON"))
    }
  }
  if essence == "application/yaml" ||
    essence == "text/yaml" ||
    essence == "application/x-yaml" ||
    media_type_has_suffix(essence, "+yaml") {
    return match yaml_parse(text) {
      Ok(value) => Some(Ok(value))
      Err(_) => Some(Err("YAML"))
    }
  }
  if essence == "application/toml" {
    return match toml_parse(text) {
      Ok(table) =>
        match json_parse(toml_table_to_json(table)) {
          Ok(value) => Some(Ok(value))
          Err(_) => Some(Err("TOML"))
        }
      Err(_) => Some(Err("TOML"))
    }
  }
  None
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
/// Default maximum number of `$ref` / `$dynamicRef`
/// follows in one validation chain (see `SchemaOptions`).
/// A self-referencing schema (for example a tree node
/// whose `children` are `$ref: "#"` again) follows one
/// reference per document level, so real documents stay
/// far below this; only a genuine reference cycle (a
/// schema that references itself without consuming any
/// document depth) can reach it.
let schema_default_max_ref_depth : Int32 = 32

///|
/// One schema resource: a schema document (or a nested
/// `$id` subschema) and the URI that identifies it
/// (`""` for an anonymous root with no `$id`).
priv struct SchemaResource {
  uri : String
  doc : JsonValue
}

///|
/// The validation context threaded through the whole
/// check: `base` / `base_uri` are the resource local
/// references resolve against, `scope` is the dynamic
/// scope stack (outermost resource first), `resources`
/// is the URI -> resource index built from the root
/// schema and the registry, `ref_depth` counts `$ref` /
/// `$dynamicRef` follows in this chain, and `options`
/// carries the caller's choices.
priv struct SchemaCtx {
  base : JsonValue
  base_uri : String
  scope : Array[SchemaResource]
  resources : Map[String, JsonValue]
  ref_depth : Int32
  options : SchemaOptions
}

///|
/// The `$id` of a schema object as a string, or `None`
/// when absent or not a string.
fn schema_id(schema : JsonValue) -> String? {
  match schema_field(schema, "$id") {
    Some(JsonValue::String(id)) => Some(id)
    _ => None
  }
}

///|
/// The URI of the resource `schema` roots, given the
/// enclosing base URI: its `$id` resolved against the
/// base (fragment stripped — a non-empty fragment is
/// reported separately when indexing), or the base
/// itself when it has no `$id`.
fn schema_resource_uri(schema : JsonValue, base_uri : String) -> String {
  match schema_id(schema) {
    Some(id) => resolve_uri(base_uri, split_ref(id).0)
    None => base_uri
  }
}

///|
/// Register `doc` in the resource index under `uri`
/// (skipping the anonymous `""`). Registering a
/// different schema under a URI that is already taken is
/// a duplicate-`$id` schema error; registering the same
/// schema again (a document reachable under both its
/// registration URI and its `$id`) is fine.
fn index_register(
  resources : Map[String, JsonValue],
  uri : String,
  doc : JsonValue,
  errors : Array[String],
) -> Unit {
  if uri == "" {
    return
  }
  match resources.get(uri) {
    Some(existing) =>
      if !json_equal(existing, doc) {
        errors.push(
          "$: duplicate $id \"" +
          uri +
          "\": two different schemas claim the same resource URI",
        )
      }
    None => resources[uri] = doc
  }
}

///|
/// Index every nested `$id` resource inside `schema`
/// (whose own resource URI is `base_uri`), walking only
/// schema-bearing positions so a `const` / `default`
/// value that happens to contain an `"$id"` key is not
/// mistaken for a schema.
fn index_subschemas(
  schema : JsonValue,
  base_uri : String,
  resources : Map[String, JsonValue],
  errors : Array[String],
) -> Unit {
  match schema {
    JsonValue::Object(_) => {
      let single = [
        "additionalProperties", "items", "contains", "not", "if", "then", "else",
        "propertyNames", "contentSchema", "unevaluatedItems", "unevaluatedProperties",
      ]
      for key in single {
        match schema_field(schema, key) {
          Some(sub) => index_schema(sub, base_uri, resources, errors)
          None => ()
        }
      }
      let maps = [
        "properties", "patternProperties", "$defs", "definitions", "dependentSchemas",
      ]
      for key in maps {
        let table = schema_object_field(schema, key)
        for name in table.keys() {
          match table.get(name) {
            Some(sub) => index_schema(sub, base_uri, resources, errors)
            None => ()
          }
        }
      }
      let arrays = ["allOf", "anyOf", "oneOf", "prefixItems"]
      for key in arrays {
        match schema_field(schema, key) {
          Some(JsonValue::Array(subs)) =>
            for sub in subs {
              index_schema(sub, base_uri, resources, errors)
            }
          _ => ()
        }
      }
    }
    _ => ()
  }
}

///|
/// Index one subschema: register it when it carries an
/// `$id` (resolved against `base_uri`), then index its
/// own subschemas under the resulting base.
fn index_schema(
  schema : JsonValue,
  base_uri : String,
  resources : Map[String, JsonValue],
  errors : Array[String],
) -> Unit {
  match schema {
    JsonValue::Object(_) => {
      let uri = schema_resource_uri(schema, base_uri)
      match schema_id(schema) {
        Some(id) => {
          let fragment = split_ref(id).1
          if fragment != "" {
            errors.push(
              "$: $id \"" + id + "\" must not contain a non-empty fragment",
            )
          }
          index_register(resources, uri, schema, errors)
        }
        None => ()
      }
      index_subschemas(schema, uri, resources, errors)
    }
    _ => ()
  }
}

///|
/// Index one whole document: register it under its
/// retrieval URI and its canonical `$id` URI, then index
/// its nested resources. Returns the document's resource
/// URI.
fn index_document(
  doc : JsonValue,
  retrieval_uri : String,
  resources : Map[String, JsonValue],
  errors : Array[String],
) -> String {
  let uri = schema_resource_uri(doc, retrieval_uri)
  match schema_id(doc) {
    Some(id) =>
      if split_ref(id).1 != "" {
        errors.push(
          "$: $id \"" + id + "\" must not contain a non-empty fragment",
        )
      }
    None => ()
  }
  index_register(resources, retrieval_uri, doc, errors)
  index_register(resources, uri, doc, errors)
  index_subschemas(doc, uri, resources, errors)
  uri
}

///|
/// Build the resource index for one validation: the root
/// schema (retrieval URI `""`) plus every registered
/// document. Indexing problems (duplicate `$id`, `$id`
/// fragment) are appended to `errors`. Returns the index
/// and the root schema's resource URI.
fn build_resource_index(
  schema : JsonValue,
  options : SchemaOptions,
  errors : Array[String],
) -> (Map[String, JsonValue], String) {
  let resources : Map[String, JsonValue] = Map([])
  let root_uri = index_document(schema, "", resources, errors)
  for uri in options.registry.schemas.keys() {
    match options.registry.schemas.get(uri) {
      Some(doc) => {
        let _ = index_document(doc, uri, resources, errors)
      }
      None => ()
    }
  }
  (resources, root_uri)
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
  schema_validate_with_options_into(
    value,
    schema,
    path,
    errors,
    SchemaOptions::default(),
  )
}

///|
/// Like `schema_validate_into`, with the caller's options.
fn schema_validate_with_options_into(
  value : JsonValue,
  schema : JsonValue,
  path : String,
  errors : Array[String],
  options : SchemaOptions,
) -> Unit {
  let (resources, root_uri) = build_resource_index(schema, options, errors)
  schema_validate_ctx(value, schema, path, errors, SchemaCtx::{
    base: schema,
    base_uri: root_uri,
    scope: [SchemaResource::{ uri: root_uri, doc: schema, }],
    resources,
    ref_depth: 0,
    options,
  })
}

///|
/// The scheme of a URI reference (`"https"` for
/// `"https://..."`), or `""` when it has none. A scheme
/// is a letter followed by letters, digits, `+`, `-`,
/// `.`, ending at the first `:` before any `/`, `?`, `#`.
fn uri_scheme(ref_text : String) -> String {
  let chars = ref_text.to_array()
  if chars.length() == 0 || !@internal.is_alpha(chars[0]) {
    return ""
  }
  let mut i = 1
  while i < chars.length() {
    let c = chars[i]
    if c == ':' {
      return @internal.chars_to_string(@internal.sub_chars(chars, 0, i))
    }
    if !@internal.is_alnum(c) && c != '+' && c != '-' && c != '.' {
      return ""
    }
    i += 1
  }
  ""
}

///|
/// Split a URI (fragment already removed) into
/// `(scheme, authority, path, query)`: scheme without the
/// `:`, authority including the leading `//` (or `""`),
/// path, and query including the leading `?` (or `""`).
fn split_uri(uri : String) -> (String, String, String, String) {
  let scheme = uri_scheme(uri)
  let mut rest = uri
  if scheme != "" {
    let chars = uri.to_array()
    rest = @internal.chars_to_string(
      @internal.sub_chars(chars, scheme.length() + 1, chars.length()),
    )
  }
  let mut query = ""
  let rchars = rest.to_array()
  let mut qi = 0
  while qi < rchars.length() {
    if rchars[qi] == '?' {
      query = @internal.chars_to_string(
        @internal.sub_chars(rchars, qi, rchars.length()),
      )
      rest = @internal.chars_to_string(@internal.sub_chars(rchars, 0, qi))
      break
    }
    qi += 1
  }
  let mut authority = ""
  if rest.has_prefix("//") {
    let chars = rest.to_array()
    let mut i = 2
    while i < chars.length() && chars[i] != '/' {
      i += 1
    }
    authority = @internal.chars_to_string(@internal.sub_chars(chars, 0, i))
    rest = @internal.chars_to_string(
      @internal.sub_chars(chars, i, chars.length()),
    )
  }
  (scheme, authority, rest, query)
}

///|
/// Remove `.` and `..` segments from a URI path
/// (RFC 3986 section 5.2.4), preserving a leading or
/// trailing slash.
fn remove_dot_segments(path : String) -> String {
  if !path.contains(".") {
    return path
  }
  let absolute = path.has_prefix("/")
  let trailing = path.has_suffix("/") ||
    path.has_suffix("/.") ||
    path.has_suffix("/..")
  let segments = []
  let chars = path.to_array()
  let mut start = 0
  let mut i = 0
  while i <= chars.length() {
    if i == chars.length() || chars[i] == '/' {
      segments.push(
        @internal.chars_to_string(@internal.sub_chars(chars, start, i)),
      )
      start = i + 1
    }
    i += 1
  }
  let out = []
  for seg in segments {
    match seg {
      "" | "." => ()
      ".." => if out.length() > 0 { ignore(out.pop()) }
      _ => out.push(seg)
    }
  }
  let mut result = ""
  if absolute {
    result += "/"
  }
  let mut first = true
  for seg in out {
    if !first {
      result += "/"
    }
    result += seg
    first = false
  }
  if trailing && !result.has_suffix("/") && result != "" {
    result += "/"
  }
  if result == "" && absolute {
    result = "/"
  }
  result
}

///|
/// Resolve URI reference `ref_text` (fragment already
/// removed) against base URI `base`, RFC 3986 section
/// 5.2: an absolute reference stands alone, a
/// network-path reference (`//host/...`) keeps the base
/// scheme, an absolute path keeps the base scheme and
/// authority, an empty reference is the base itself, and
/// a relative path merges with the base path's directory.
/// Dot segments are removed from the result path.
fn resolve_uri(base : String, ref_text : String) -> String {
  if ref_text == "" {
    return split_ref(base).0
  }
  let (rscheme, rauthority, rpath, rquery) = split_uri(ref_text)
  if rscheme != "" {
    return rscheme + ":" + rauthority + remove_dot_segments(rpath) + rquery
  }
  let (bscheme, bauthority, bpath, bquery) = split_uri(split_ref(base).0)
  let prefix = if bscheme != "" { bscheme + ":" } else { "" }
  if rauthority != "" {
    return prefix + rauthority + remove_dot_segments(rpath) + rquery
  }
  if rpath == "" {
    let query = if rquery != "" { rquery } else { bquery }
    return prefix + bauthority + bpath + query
  }
  if rpath.has_prefix("/") {
    return prefix + bauthority + remove_dot_segments(rpath) + rquery
  }
  // Merge: base path up to its last '/', plus the
  // relative path. A base with an authority but no path
  // merges against "/".
  let merged = if bauthority != "" && bpath == "" {
    "/" + rpath
  } else {
    let bchars = bpath.to_array()
    let mut last_slash = -1
    let mut i = 0
    while i < bchars.length() {
      if bchars[i] == '/' {
        last_slash = i
      }
      i += 1
    }
    if last_slash >= 0 {
      @internal.chars_to_string(@internal.sub_chars(bchars, 0, last_slash + 1)) +
      rpath
    } else {
      rpath
    }
  }
  prefix + bauthority + remove_dot_segments(merged) + rquery
}

///|
/// Resolve a JSON Pointer (`pointer` is the text after
/// the leading `#/` or `/`, so `""` means the empty key)
/// against `doc` (`~1` decodes to `/`, `~0` to `~`;
/// object keys and array indices both work). An
/// unresolvable pointer is an error — a dangling `$ref`
/// is a broken schema, not a silent pass.
fn resolve_pointer(
  doc : JsonValue,
  ref_text : String,
  pointer : String,
) -> Result[JsonValue, String] {
  // Split the pointer on '/' by hand: `String::split`
  // returns `StringView`s here, and the walker below
  // wants plain `String` segments.
  let segments = []
  let pointer_chars = pointer.to_array()
  let mut start = 0
  let mut i = 0
  while i <= pointer_chars.length() {
    if i == pointer_chars.length() || pointer_chars[i] == '/' {
      segments.push(
        @internal.chars_to_string(@internal.sub_chars(pointer_chars, start, i)),
      )
      start = i + 1
    }
    i += 1
  }
  let mut current = doc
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
/// Split a reference into its URI part and its fragment
/// (the text after the first `#`; `""` when there is no
/// `#`). `"#/defs/x"` splits into `("", "/defs/x")`,
/// `"other.json"` into `("other.json", "")`.
fn split_ref(ref_text : String) -> (String, String) {
  let chars = ref_text.to_array()
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '#' {
      return (
        @internal.chars_to_string(@internal.sub_chars(chars, 0, i)),
        @internal.chars_to_string(
          @internal.sub_chars(chars, i + 1, chars.length()),
        ),
      )
    }
    i += 1
  }
  (ref_text, "")
}

///|
/// True when `name` is a valid plain-name fragment
/// (`^[A-Za-z_][-A-Za-z0-9._]*$`, the JSON Schema rule
/// for `$anchor` / `$dynamicAnchor` names).
fn is_valid_anchor_name(name : String) -> Bool {
  let chars = name.to_array()
  if chars.length() == 0 {
    return false
  }
  let first = chars[0]
  if !@internal.is_alpha(first) && first != '_' {
    return false
  }
  let mut i = 1
  while i < chars.length() {
    let c = chars[i]
    if !@internal.is_alnum(c) && c != '_' && c != '-' && c != '.' {
      return false
    }
    i += 1
  }
  true
}

///|
/// Find the subschema in resource `doc` whose `$anchor`
/// (or, when `dynamic_only` is true, only
/// `$dynamicAnchor`) is `name`. A `$dynamicAnchor` also
/// counts as an anchor for static resolution. The search
/// does not cross into a nested `$id` resource: anchors
/// belong to the innermost enclosing resource, so an
/// anchor inside a nested resource is addressed through
/// that resource's URI. `None` when no such anchor exists
/// in this resource (anchor names must be unique inside
/// one resource, so the first match is the only match).
fn find_anchor(
  doc : JsonValue,
  name : String,
  dynamic_only : Bool,
) -> JsonValue? {
  find_anchor_in(doc, name, dynamic_only, true)
}

///|
/// `find_anchor` worker; `is_root` marks the resource
/// root itself, whose own `$id` does not stop the search.
fn find_anchor_in(
  doc : JsonValue,
  name : String,
  dynamic_only : Bool,
  is_root : Bool,
) -> JsonValue? {
  match doc {
    JsonValue::Object(table) => {
      if !is_root {
        match schema_id(doc) {
          Some(_) => return None
          None => ()
        }
      }
      let mut found = false
      if dynamic_only {
        match table.get("$dynamicAnchor") {
          Some(JsonValue::String(a)) if a == name => found = true
          _ => ()
        }
      } else {
        match table.get("$anchor") {
          Some(JsonValue::String(a)) if a == name => found = true
          _ => ()
        }
        if !found {
          match table.get("$dynamicAnchor") {
            Some(JsonValue::String(a)) if a == name => found = true
            _ => ()
          }
        }
      }
      if found {
        return Some(doc)
      }
      for k in table.keys() {
        match table.get(k) {
          Some(v) =>
            match find_anchor_in(v, name, dynamic_only, false) {
              Some(t) => return Some(t)
              None => ()
            }
          None => ()
        }
      }
      None
    }
    JsonValue::Array(items) => {
      for item in items {
        match find_anchor_in(item, name, dynamic_only, false) {
          Some(t) => return Some(t)
          None => ()
        }
      }
      None
    }
    _ => None
  }
}

///|
/// A copy of `scope` with `resource` appended (the dynamic
/// scope grows when evaluation enters another resource).
fn scope_push(
  scope : Array[SchemaResource],
  resource : SchemaResource,
) -> Array[SchemaResource] {
  let out = []
  for r in scope {
    out.push(r)
  }
  out.push(resource)
  out
}

///|
/// A copy of the first `count` entries of `scope` (the
/// dynamic scope is truncated to the resource a dynamic
/// anchor was found in).
fn scope_take(
  scope : Array[SchemaResource],
  count : Int32,
) -> Array[SchemaResource] {
  let out = []
  let mut i = 0
  while i < count && i < scope.length() {
    out.push(scope[i])
    i += 1
  }
  out
}

///|
/// The context for validating against a schema that
/// lives in resource `(base, base_uri)`: the dynamic
/// scope grows by that resource when it differs from the
/// current base.
fn ctx_enter(ctx : SchemaCtx, base : JsonValue, base_uri : String) -> SchemaCtx {
  SchemaCtx::{
    base,
    base_uri,
    scope: if base_uri == ctx.base_uri {
      ctx.scope
    } else {
      scope_push(ctx.scope, SchemaResource::{ uri: base_uri, doc: base, })
    },
    resources: ctx.resources,
    ref_depth: ctx.ref_depth,
    options: ctx.options,
  }
}

///|
/// Resolve a JSON Pointer into resource `doc`, tracking
/// the innermost `$id` resource along the path so the
/// returned context has the base the target's own
/// references resolve against.
fn resolve_pointer_in_resource(
  doc : JsonValue,
  doc_uri : String,
  ref_text : String,
  pointer : String,
) -> Result[(JsonValue, JsonValue, String), String] {
  match resolve_pointer(doc, ref_text, pointer) {
    Err(msg) => Err(msg)
    Ok(target) => {
      // Re-walk the pointer to find the innermost $id.
      let segments = []
      let chars = pointer.to_array()
      let mut start = 0
      let mut i = 0
      while i <= chars.length() {
        if i == chars.length() || chars[i] == '/' {
          segments.push(
            @internal.chars_to_string(@internal.sub_chars(chars, start, i)),
          )
          start = i + 1
        }
        i += 1
      }
      let mut current = doc
      let mut base = doc
      let mut base_uri = doc_uri
      for raw in segments {
        match json_pointer_unescape(raw) {
          Ok(key) => {
            let next = match current {
              JsonValue::Object(table) => table.get(key)
              JsonValue::Array(items) =>
                match json_pointer_index(key) {
                  Some(idx) =>
                    if idx < items.length() {
                      Some(items[idx])
                    } else {
                      None
                    }
                  None => None
                }
              _ => None
            }
            match next {
              Some(node) => {
                current = node
                match schema_id(node) {
                  Some(_) => {
                    base_uri = schema_resource_uri(node, base_uri)
                    base = node
                  }
                  None => ()
                }
              }
              None => ()
            }
          }
          Err(_) => ()
        }
      }
      Ok((target, base, base_uri))
    }
  }
}

///|
/// Resolve a `$ref` against the current context, and
/// return the target schema plus the context to validate
/// against it (the resource the target lives in). The
/// reference URI resolves against the current base URI;
/// the resulting resource is looked up in the index
/// (root schema, nested `$id` resources, registered
/// documents), falling back to the exact reference text
/// as a registry key. The fragment then selects the
/// whole resource (`""`), a JSON Pointer (`/...`), or a
/// plain-name `$anchor` / `$dynamicAnchor` in that
/// resource. An unresolvable reference is a schema
/// error, never a silent pass.
fn resolve_ref(
  ctx : SchemaCtx,
  ref_text : String,
) -> Result[(JsonValue, SchemaCtx), String] {
  let (uri_part, fragment) = split_ref(ref_text)
  let target_uri = if uri_part == "" {
    ctx.base_uri
  } else {
    resolve_uri(ctx.base_uri, uri_part)
  }
  let found : (JsonValue, String)? = if uri_part == "" ||
    target_uri == ctx.base_uri {
    Some((ctx.base, ctx.base_uri))
  } else {
    match ctx.resources.get(target_uri) {
      Some(doc) => Some((doc, target_uri))
      None =>
        match ctx.resources.get(uri_part) {
          Some(doc) => Some((doc, schema_resource_uri(doc, uri_part)))
          None =>
            match ctx.options.registry.schemas.get(uri_part) {
              Some(doc) => Some((doc, schema_resource_uri(doc, uri_part)))
              None => None
            }
        }
    }
  }
  match found {
    None =>
      Err(
        "schema \"$ref\" \"" +
        ref_text +
        "\" refers to external document \"" +
        target_uri +
        "\" which is not registered; register it with SchemaRegistry::register first",
      )
    Some((doc, doc_uri)) =>
      if fragment == "" {
        Ok((doc, ctx_enter(ctx, doc, doc_uri)))
      } else if fragment.has_prefix("/") {
        let fchars = fragment.to_array()
        let pointer = @internal.chars_to_string(
          @internal.sub_chars(fchars, 1, fchars.length()),
        )
        match resolve_pointer_in_resource(doc, doc_uri, ref_text, pointer) {
          Ok((target, base, base_uri)) =>
            Ok((target, ctx_enter(ctx, base, base_uri)))
          Err(msg) => Err(msg)
        }
      } else {
        if !is_valid_anchor_name(fragment) {
          return Err(
            "schema \"$ref\" \"" +
            ref_text +
            "\" is not a valid plain-name fragment",
          )
        }
        match find_anchor(doc, fragment, false) {
          Some(target) => {
            // An anchor on a subschema that also carries
            // an $id lives in that subschema's resource.
            let (base, base_uri) = match schema_id(target) {
              Some(_) => (target, schema_resource_uri(target, doc_uri))
              None => (doc, doc_uri)
            }
            Ok((target, ctx_enter(ctx, base, base_uri)))
          }
          None =>
            Err(
              "schema \"$ref\" \"" +
              ref_text +
              "\" cannot be resolved: no $anchor \"" +
              fragment +
              "\" in \"" +
              doc_uri +
              "\"",
            )
        }
      }
  }
}

///|
/// Resolve a `$dynamicRef` against the current context.
/// The fragment must be a plain name; an empty or
/// JSON-Pointer fragment behaves exactly like `$ref`
/// (draft 2020-12). Otherwise the reference first
/// resolves statically; when the static target carries
/// the named `$dynamicAnchor`, the dynamic scope is
/// walked outermost first and the first resource that
/// defines a `$dynamicAnchor` with that name wins, with
/// the scope truncated to that resource — so a schema
/// that extends another can override its dynamic
/// anchors. A static target without that
/// `$dynamicAnchor` (a plain `$anchor`) is used as-is.
fn resolve_dynamic_ref(
  ctx : SchemaCtx,
  ref_text : String,
) -> Result[(JsonValue, SchemaCtx), String] {
  let (_, fragment) = split_ref(ref_text)
  if fragment == "" || fragment.has_prefix("/") {
    return resolve_ref(ctx, ref_text)
  }
  if !is_valid_anchor_name(fragment) {
    return Err(
      "schema \"$dynamicRef\" \"" +
      ref_text +
      "\" is not a valid plain-name fragment",
    )
  }
  match resolve_ref(ctx, ref_text) {
    Err(msg) => Err(msg)
    Ok((target, target_ctx)) => {
      let is_dynamic = match schema_field(target, "$dynamicAnchor") {
        Some(JsonValue::String(a)) => a == fragment
        _ => false
      }
      if !is_dynamic {
        return Ok((target, target_ctx))
      }
      let mut i = 0
      while i < ctx.scope.length() {
        let resource = ctx.scope[i]
        match find_anchor(resource.doc, fragment, true) {
          Some(dynamic_target) =>
            return Ok(
              (
                dynamic_target,
                SchemaCtx::{
                  base: resource.doc,
                  base_uri: resource.uri,
                  scope: scope_take(ctx.scope, i + 1),
                  resources: ctx.resources,
                  ref_depth: ctx.ref_depth,
                  options: ctx.options,
                },
              ),
            )
          None => ()
        }
        i += 1
      }
      Ok((target, target_ctx))
    }
  }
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
  ctx : SchemaCtx,
) -> Unit {
  match schema {
    JsonValue::Bool(true) => ()
    JsonValue::Bool(false) =>
      errors.push(path + ": value is not allowed (false schema)")
    JsonValue::Object(_) => {
      // $id: entering a subschema that carries one moves
      // evaluation into its resource — inner references
      // resolve against the new base URI, and the resource
      // joins the dynamic scope. A non-string $id is a
      // schema error.
      let ctx = match schema_field(schema, "$id") {
        Some(JsonValue::String(_)) => {
          let uri = schema_resource_uri(schema, ctx.base_uri)
          if uri == ctx.base_uri || json_equal(schema, ctx.base) {
            // Already evaluating this resource (reached by
            // reference): its $id is relative to the
            // enclosing base, not to itself, so resolving
            // it again here would double-apply the path.
            ctx
          } else {
            ctx_enter(ctx, schema, uri)
          }
        }
        Some(_) => {
          errors.push(path + ": schema \"$id\" must be a string")
          ctx
        }
        None => ctx
      }
      // $ref / $dynamicRef: resolve against the current
      // context and validate against the target too. The
      // sibling keywords below still apply (draft 2020-12
      // semantics: `$ref` does not swallow its siblings).
      // `ref_depth` counts only reference follows, so
      // deeply nested documents are not limited by it; a
      // reference chain deeper than `max_ref_depth` is
      // reported as a circular reference instead of
      // recursing forever.
      match schema_field(schema, "$ref") {
        Some(JsonValue::String(ref_text)) =>
          match resolve_ref(ctx, ref_text) {
            Ok((target, target_ctx)) =>
              if ctx.ref_depth >= ctx.options.max_ref_depth {
                errors.push(
                  path +
                  ": circular $ref: reference depth exceeds " +
                  ctx.options.max_ref_depth.to_string() +
                  " at \"" +
                  ref_text +
                  "\"",
                )
              } else {
                schema_validate_ctx(value, target, path, errors, SchemaCtx::{
                  base: target_ctx.base,
                  base_uri: target_ctx.base_uri,
                  scope: target_ctx.scope,
                  resources: ctx.resources,
                  ref_depth: ctx.ref_depth + 1,
                  options: ctx.options,
                })
              }
            Err(msg) => errors.push(path + ": " + msg)
          }
        Some(_) => errors.push(path + ": schema \"$ref\" must be a string")
        None => ()
      }
      match schema_field(schema, "$dynamicRef") {
        Some(JsonValue::String(ref_text)) =>
          match resolve_dynamic_ref(ctx, ref_text) {
            Ok((target, target_ctx)) =>
              if ctx.ref_depth >= ctx.options.max_ref_depth {
                errors.push(
                  path +
                  ": circular $dynamicRef: reference depth exceeds " +
                  ctx.options.max_ref_depth.to_string() +
                  " at \"" +
                  ref_text +
                  "\"",
                )
              } else {
                schema_validate_ctx(value, target, path, errors, SchemaCtx::{
                  base: target_ctx.base,
                  base_uri: target_ctx.base_uri,
                  scope: target_ctx.scope,
                  resources: ctx.resources,
                  ref_depth: ctx.ref_depth + 1,
                  options: ctx.options,
                })
              }
            Err(msg) => errors.push(path + ": " + msg)
          }
        Some(_) =>
          errors.push(path + ": schema \"$dynamicRef\" must be a string")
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
            schema_validate_ctx(value, s, path, errors, ctx)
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
            schema_validate_ctx(value, s, path, trial, ctx)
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
            schema_validate_ctx(value, s, path, trial, ctx)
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
          schema_validate_ctx(value, sub, path, trial, ctx)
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
          schema_validate_ctx(value, cond, path, trial, ctx)
          if trial.length() == 0 {
            match schema_field(schema, "then") {
              Some(then_schema) =>
                schema_validate_ctx(value, then_schema, path, errors, ctx)
              None => ()
            }
          } else {
            match schema_field(schema, "else") {
              Some(else_schema) =>
                schema_validate_ctx(value, else_schema, path, errors, ctx)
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
              match @regex.regex_search(pattern, s) {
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
          // format: annotation-only by default; an
          // assertion only when `assert_format` is on.
          // Unknown formats are never assertions.
          match schema_field(schema, "format") {
            Some(JsonValue::String(fmt)) =>
              if ctx.options.assert_format && !format_value_is_valid(fmt, s) {
                errors.push(
                  path +
                  ": \"" +
                  s +
                  "\" is not a valid " +
                  fmt +
                  " (format assertion enabled)",
                )
              }
            Some(_) =>
              errors.push(path + ": schema \"format\" must be a string")
            None => ()
          }
          // contentEncoding / contentMediaType /
          // contentSchema: only string instances reach here.
          // `content` is the text the media-type checks run
          // on: the raw string, or the decoded text when
          // `contentEncoding` names an encoding this
          // validator decodes (base64, quoted-printable;
          // 7bit / 8bit / binary are the identity). `None`
          // means the content could not be decoded (the
          // error is already reported) or the encoding is
          // one this validator cannot decode — in both
          // cases the media-type checks are skipped rather
          // than run on the wrong bytes.
          let mut content : String? = Some(s)
          match schema_field(schema, "contentEncoding") {
            Some(JsonValue::String(encoding)) =>
              match content_decode(s, encoding) {
                Ok(decoded) => content = decoded
                Err(msg) => {
                  errors.push(path + ": " + msg)
                  content = None
                }
              }
            Some(_) => {
              errors.push(
                path + ": schema \"contentEncoding\" must be a string",
              )
              content = None
            }
            None => ()
          }
          match schema_field(schema, "contentMediaType") {
            Some(JsonValue::String(media_type)) =>
              match content {
                Some(text) =>
                  match content_parse(text, media_type) {
                    // Media types this validator cannot
                    // parse carry no assertion.
                    None => ()
                    Some(Err(label)) =>
                      errors.push(
                        path +
                        ": content is not valid " +
                        label +
                        " (contentMediaType is \"" +
                        media_type +
                        "\")",
                      )
                    Some(Ok(decoded)) =>
                      match schema_field(schema, "contentSchema") {
                        Some(sub) => {
                          let trial = []
                          schema_validate_ctx(decoded, sub, path, trial, ctx)
                          for e in trial {
                            errors.push(
                              path +
                              ": content does not match \"contentSchema\": " +
                              e,
                            )
                          }
                        }
                        None => ()
                      }
                  }
                None => ()
              }
            Some(_) =>
              errors.push(
                path + ": schema \"contentMediaType\" must be a string",
              )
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
                  ctx,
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
                  ctx,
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
                schema_validate_ctx(item, item_schema, path, trial, ctx)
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
          // propertyNames: every property name, as a
          // string, must validate against the subschema.
          // A failure names the offending property.
          match schema_field(schema, "propertyNames") {
            Some(sub) =>
              for k in table.keys() {
                let trial = []
                schema_validate_ctx(
                  JsonValue::String(k),
                  sub,
                  path + " (property name \"" + k + "\")",
                  trial,
                  ctx,
                )
                for e in trial {
                  errors.push(e)
                }
              }
            None => ()
          }
          let props = schema_object_field(schema, "properties")
          for k in props.keys() {
            match (props.get(k), table.get(k)) {
              (Some(sub), Some(v)) =>
                schema_validate_ctx(v, sub, path + "." + k, errors, ctx)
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
                          match @regex.regex_search(pat, key) {
                            Ok(true) => {
                              matched_by_pattern[key] = true
                              schema_validate_ctx(
                                v,
                                sub,
                                path + "." + key,
                                errors,
                                ctx,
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
                              ctx,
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
                    schema_validate_ctx(value, sub, path, errors, ctx)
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
