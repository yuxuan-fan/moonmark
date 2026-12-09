///|
/// JSON <-> TOML conversion — the bridge between the JSON parser
/// (`json.mbt`) and the TOML parser / serialiser (`toml.mbt`,
/// `toml_encode.mbt`).
///
/// Both directions are value-preserving round-trips wherever the
/// two formats overlap; where they do not, conversion fails with
/// an error that names the offending key path instead of silently
/// dropping or changing data:
///
/// - JSON `null` has no TOML representation, so any `null` value
///   (at the top level, inside an object, or inside an array)
///   is an error: `json_to_toml` returns `Err(...)` naming the
///   path, e.g. `null value has no TOML representation (key:
///   a.b[2])`.
/// - TOML `inf` / `-inf` / `nan` floats have no JSON spelling
///   (`json_serialize` would silently spell them `null`), so
///   `toml_value_to_json` rejects them with an error naming the
///   path instead.
/// - TOML datetimes have no JSON type, so they convert to plain
///   JSON strings in their normalised form (`1979-05-27`,
///   `07:32:00`, `1979-05-27T07:32:00Z`); converting back gives
///   a TOML string, not a datetime — the value is preserved as
///   text, the type is not. This is documented, not hidden.
/// - JSON object keys are TOML keys: a key that is not bare is
///   written as a quoted basic string by `toml_serialize`, so
///   keys with spaces, dots or unicode survive the round-trip.
/// - JSON mixed-type arrays convert as-is: both this TOML
///   parser and CPython `tomllib` accept them (checked
///   2026-12-09: `a = [1, "x"]` parses in tomllib), so no
///   homogeneity check is applied here.
/// - JSON numbers keep their `Int` / `Float` distinction
///   through TOML (`1` stays an integer, `1.0` stays a float),
///   and TOML integers / floats map back the same way.
///
/// ```moonbit
/// let table = @moonmark.json_to_toml(
///   @moonmark.json_parse("{\"a\": 1, \"b\": [true]}").unwrap(),
/// ).unwrap()
/// @moonmark.toml_serialize(table)
/// // "a = 1\nb = [true]\n"
/// let json = @moonmark.toml_to_json_text("a = 1\n", @moonmark.TomlVersion::V10)
/// // Ok("{\"a\":1}")
/// ```

///|
/// Convert a parsed JSON value to a TOML document table. The
/// top-level value must be a JSON object; anything else (array,
/// string, number, `null`) is an error, because a TOML document
/// is a table. See the module doc for what is unrepresentable.
pub fn json_to_toml(
  value : JsonValue,
) -> Result[Map[String, TomlValue], String] {
  match value {
    JsonValue::Object(table) =>
      try {
        let out : Map[String, TomlValue] = Map([])
        for k in table.keys() {
          match table.get(k) {
            Some(v) => out[k] = json_value_to_toml(v, k)
            None => ()
          }
        }
        Ok(out)
      } catch {
        Failure(msg) => Err(msg)
        err => Err(err.to_string())
      }
    _ => Err("JSON top-level value must be an object to convert to TOML")
  }
}

///|
/// Convert one TOML value to its plain-JSON equivalent: tables
/// become JSON objects, arrays become JSON arrays, datetimes
/// become strings in normalised form, and scalars map directly.
/// A non-finite float (`inf` / `-inf` / `nan`) is an error —
/// JSON has no spelling for it, and silently turning it into
/// `null` would lose data.
pub fn toml_value_to_json(value : TomlValue) -> Result[JsonValue, String] {
  Ok(toml_value_to_json_or_raise(value, "")) catch {
    Failure(msg) => Err(msg)
    err => Err(err.to_string())
  }
}

///|
/// Parse `input` as JSON, convert it to TOML and serialise it
/// as normalised TOML text (sorted keys, canonical layout —
/// the same text `toml_serialize` produces). An empty JSON
/// object converts to `""`.
pub fn json_to_toml_text(input : String) -> Result[String, String] {
  match json_parse(input) {
    Ok(v) =>
      match json_to_toml(v) {
        Ok(table) => Ok(toml_serialize(table))
        Err(msg) => Err(msg)
      }
    Err(msg) => Err(msg)
  }
}

///|
/// Parse `input` as TOML (under `version`), convert the document
/// to plain JSON and serialise it as compact JSON with sorted
/// keys. Datetimes become strings; see the module doc.
pub fn toml_to_json_text(
  input : String,
  version : TomlVersion,
) -> Result[String, String] {
  match toml_parse_version(input, version) {
    Ok(table) =>
      match toml_value_to_json(TomlValue::Table(table)) {
        Ok(v) => Ok(json_serialize(v))
        Err(msg) => Err(msg)
      }
    Err(msg) => Err(msg)
  }
}

///|
/// Serialise a JSON `value` `count` times and return the total
/// wall-clock time in milliseconds. Used by the MB-scale JSON
/// benchmark test; the numbers printed by that test are the
/// ones quoted in the README.
pub fn bench_json_serialize_ms(value : JsonValue, count : Int32) -> Double {
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < count {
    keeper.keep(json_serialize(value))
    i += 1
  }
  @bench.monotonic_clock_end(start) / 1000.0
}

///|
/// Convert one JSON value to its TOML equivalent, raising
/// `Failure` with the key `path` on the one unrepresentable
/// case (`null`). `path` is the dotted path from the document
/// root (`a.b[2]`), so the error names the exact value.
fn json_value_to_toml(value : JsonValue, path : String) -> TomlValue raise {
  match value {
    JsonValue::Null =>
      fail_convert("null value has no TOML representation (key: " + path + ")")
    JsonValue::Bool(b) => TomlValue::Boolean(b)
    JsonValue::Int(n) => TomlValue::Integer(n)
    JsonValue::Float(f) => TomlValue::Float(f)
    JsonValue::String(s) => TomlValue::String(s)
    JsonValue::Array(items) => {
      let out = []
      let mut i = 0
      while i < items.length() {
        out.push(json_value_to_toml(items[i], path + "[" + i.to_string() + "]"))
        i += 1
      }
      TomlValue::Array(out)
    }
    JsonValue::Object(table) => {
      let out : Map[String, TomlValue] = Map([])
      for k in table.keys() {
        match table.get(k) {
          Some(v) => out[k] = json_value_to_toml(v, path + "." + k)
          None => ()
        }
      }
      TomlValue::Table(out)
    }
  }
}

///|
/// Convert one TOML value to its plain-JSON equivalent, raising
/// `Failure` with the key `path` on the one unrepresentable
/// case (a non-finite float).
fn toml_value_to_json_or_raise(
  value : TomlValue,
  path : String,
) -> JsonValue raise {
  match value {
    TomlValue::String(s) => JsonValue::String(s)
    TomlValue::Integer(n) => JsonValue::Int(n)
    TomlValue::Float(f) => {
      if f != f || f == 1.0 / 0.0 || f == -1.0 / 0.0 {
        fail_convert(
          "TOML float inf/-inf/nan has no JSON representation (key: " +
          path +
          ")",
        )
      }
      JsonValue::Float(f)
    }
    TomlValue::Boolean(b) => JsonValue::Bool(b)
    TomlValue::Datetime(s) => JsonValue::String(s)
    TomlValue::Array(items) => {
      let out = []
      let mut i = 0
      while i < items.length() {
        out.push(
          toml_value_to_json_or_raise(
            items[i],
            path + "[" + i.to_string() + "]",
          ),
        )
        i += 1
      }
      JsonValue::Array(out)
    }
    TomlValue::Table(table) => {
      let out : Map[String, JsonValue] = Map([])
      for k in table.keys() {
        match table.get(k) {
          Some(v) =>
            out[k] = toml_value_to_json_or_raise(v, join_toml_path(path, k))
          None => ()
        }
      }
      JsonValue::Object(out)
    }
  }
}

///|
/// Join `key` onto a dotted `path` without a leading dot at
/// the document root (`"a"` then `"a.b"`, not `".a"`), so error
/// messages name the exact key.
fn join_toml_path(path : String, key : String) -> String {
  if path == "" {
    key
  } else {
    path + "." + key
  }
}

///|
/// Raise a conversion failure. The `T` return type lets this
/// be used as an expression inside `match` arms.
fn[T] fail_convert(msg : String) -> T raise {
  raise Failure(msg)
}
