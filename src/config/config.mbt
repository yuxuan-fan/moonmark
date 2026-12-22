///|
/// Config converter — YAML / TOML / JSON conversion and
/// validation as one product surface, on top of the three
/// parsers (`json.mbt`, `toml.mbt`, `yaml.mbt`) and the
/// JSON <-> TOML bridge (`convert.mbt`).
///
/// All three formats share `JsonValue` as the interchange
/// value, so every direction goes parse -> value -> serialise:
///
/// - JSON output is pretty-printed (2-space indent, sorted
///   keys) by `json_serialize_pretty`.
/// - YAML output is block style (sorted keys, 2-space indent)
///   by `yaml_serialize`; strings that would re-parse as a
///   non-string (or break the block layout) are double-quoted.
/// - TOML output goes through `json_to_toml`, so its limits
///   apply unchanged: the top level must be an object and
///   `null` anywhere is an error naming the key path.
///
/// Known type losses, documented not hidden: TOML datetimes
/// become strings in JSON/YAML; YAML anchors, tags and
/// comments do not survive; non-finite floats (`inf`/`nan`)
/// have a YAML spelling (`.inf`/`.nan`) but no JSON or TOML
/// conversion path from YAML input rejects them for JSON.
///
/// ```moonbit
/// @moonmark.config_convert("a: 1\n", "auto", "toml")
/// // Ok(("yaml", "a = 1\n"))
/// @moonmark.detect_config_format("{\"a\": 1}")
/// // ConfigFormat::Json
/// ```

///|
/// A configuration format the converter understands.
#derive(Eq, Debug)
pub(all) enum ConfigFormat {
  Json
  Toml
  Yaml
}

///|
/// The lowercase name of a format: `"json"`, `"toml"` or
/// `"yaml"` — the spelling the CLI flags and the web tool use.
pub fn ConfigFormat::name(self : ConfigFormat) -> String {
  match self {
    ConfigFormat::Json => "json"
    ConfigFormat::Toml => "toml"
    ConfigFormat::Yaml => "yaml"
  }
}

///|
/// Parse a format name (`"json"` / `"toml"` / `"yaml"` /
/// `"yml"`, case-insensitive). Anything else is `None`.
pub fn config_format_of_name(name : String) -> ConfigFormat? {
  match name.to_lower() {
    "json" => Some(ConfigFormat::Json)
    "toml" => Some(ConfigFormat::Toml)
    "yaml" | "yml" => Some(ConfigFormat::Yaml)
    _ => None
  }
}

///|
/// Guess the format of `input` from its shape. This is a
/// heuristic for the converter's auto-detect, not a parser:
/// it answers even for invalid input, so the error message
/// can name the format that was tried.
///
/// - Leading `{` or `[` that parses as JSON is JSON. (Flow
///   YAML also starts this way, but a flow mapping that is
///   not valid JSON — `{a: 1}` — falls through to YAML.)
/// - A `[section]` header line, or a `key = value` line, is
///   TOML (checked before YAML because `a = 1` would parse
///   as a plain YAML string and hide the intent).
/// - Everything else is YAML, the most permissive of the
///   three; plain scalars and `key: value` land here.
pub fn detect_config_format(input : String) -> ConfigFormat {
  let trimmed = trim_config_ws(input)
  if trimmed == "" {
    return ConfigFormat::Yaml
  }
  let first = trimmed.to_array()[0]
  if first == '{' || first == '[' {
    match json_parse(trimmed) {
      Ok(_) => return ConfigFormat::Json
      Err(_) => ()
    }
  }
  for line in @internal.split_lines(input) {
    let text = trim_config_ws(@internal.chars_to_string(line))
    if text == "" || text.has_prefix("#") {
      continue
    }
    if text.has_prefix("[") && text.has_suffix("]") {
      return ConfigFormat::Toml
    }
    if is_toml_assignment(text) {
      return ConfigFormat::Toml
    }
    // First content line decides: a YAML mapping/sequence or
    // a plain scalar. Later lines cannot change that.
    return ConfigFormat::Yaml
  }
  ConfigFormat::Yaml
}

///|
/// True when `line` (already trimmed) looks like a TOML
/// `key = value` assignment: a bare or quoted key, optional
/// spaces, then `=` — but not `==`, and the key must not
/// contain `:` (that would be a YAML mapping whose value
/// happens to contain `=`).
fn is_toml_assignment(line : String) -> Bool {
  let chars = line.to_array()
  let mut i = 0
  // Quoted key: skip to the closing quote.
  if i < chars.length() && (chars[i] == '"' || chars[i] == '\'') {
    let quote = chars[i]
    i += 1
    while i < chars.length() && chars[i] != quote {
      i += 1
    }
    if i >= chars.length() {
      return false
    }
    i += 1
  } else {
    while i < chars.length() &&
          (
            (chars[i] >= 'a' && chars[i] <= 'z') ||
            (chars[i] >= 'A' && chars[i] <= 'Z') ||
            (chars[i] >= '0' && chars[i] <= '9') ||
            chars[i] == '_' ||
            chars[i] == '-' ||
            chars[i] == '.'
          ) {
      i += 1
    }
    if i == 0 {
      return false
    }
  }
  while i < chars.length() && (chars[i] == ' ' || chars[i] == '\t') {
    i += 1
  }
  i < chars.length() &&
  chars[i] == '=' &&
  (i + 1 >= chars.length() || chars[i + 1] != '=')
}

///|
/// Trim spaces, tabs and line breaks from both ends.
fn trim_config_ws(s : String) -> String {
  let chars = s.to_array()
  let mut lo = 0
  let mut hi = chars.length()
  while lo < hi &&
        (
          chars[lo] == ' ' ||
          chars[lo] == '\t' ||
          chars[lo] == '\n' ||
          chars[lo] == '\r'
        ) {
    lo += 1
  }
  while hi > lo &&
        (
          chars[hi - 1] == ' ' ||
          chars[hi - 1] == '\t' ||
          chars[hi - 1] == '\n' ||
          chars[hi - 1] == '\r'
        ) {
    hi -= 1
  }
  @internal.chars_to_string(@internal.sub_chars(chars, lo, hi))
}

///|
/// Parse `input` in `format` into the shared `JsonValue`.
/// TOML datetimes become strings and non-finite TOML floats
/// are an error (see `toml_value_to_json`). Parse errors
/// carry the parser's line/column position.
pub fn config_parse(
  input : String,
  format : ConfigFormat,
) -> Result[JsonValue, String] {
  match format {
    ConfigFormat::Json => json_parse(input)
    ConfigFormat::Yaml => yaml_parse(input)
    ConfigFormat::Toml =>
      match toml_parse(input) {
        Ok(table) => toml_value_to_json(TomlValue::Table(table))
        Err(msg) => Err(msg)
      }
  }
}

///|
/// Serialise `value` in `format`, formatted for reading:
/// JSON pretty-printed, YAML block style, TOML normalised.
/// TOML requires an object top level and rejects `null`
/// (error names the key path); JSON rejects non-finite
/// floats instead of silently spelling them `null`.
pub fn config_serialize(
  value : JsonValue,
  format : ConfigFormat,
) -> Result[String, String] {
  match format {
    ConfigFormat::Json =>
      match check_json_finite(value, "") {
        Ok(_) => Ok(json_serialize_pretty(value) + "\n")
        Err(msg) => Err(msg)
      }
    ConfigFormat::Yaml => Ok(yaml_serialize(value))
    ConfigFormat::Toml =>
      match json_to_toml(value) {
        Ok(table) => Ok(toml_serialize(table))
        Err(msg) => Err(msg)
      }
  }
}

///|
/// Reject non-finite floats anywhere in `value`, naming the
/// key path — JSON has no spelling for them.
fn check_json_finite(value : JsonValue, path : String) -> Result[Unit, String] {
  match value {
    JsonValue::Float(f) =>
      if f.is_nan() || f == 1.0 / 0.0 || f == -1.0 / 0.0 {
        Err(
          "non-finite number has no JSON representation" +
          (if path == "" { "" } else { " (key: " + path + ")" }),
        )
      } else {
        Ok(())
      }
    JsonValue::Array(items) => {
      let mut i = 0
      while i < items.length() {
        match check_json_finite(items[i], path + "[" + i.to_string() + "]") {
          Ok(_) => ()
          Err(msg) => return Err(msg)
        }
        i += 1
      }
      Ok(())
    }
    JsonValue::Object(table) => {
      for k in table.keys() {
        match table.get(k) {
          Some(v) =>
            match
              check_json_finite(v, if path == "" { k } else { path + "." + k }) {
              Ok(_) => ()
              Err(msg) => return Err(msg)
            }
          None => ()
        }
      }
      Ok(())
    }
    _ => Ok(())
  }
}

///|
/// Convert `input` from one format to another. `from` is
/// `"json"` / `"toml"` / `"yaml"` or `"auto"` (detect);
/// `to` is a format name. On success returns the format the
/// input was read as plus the formatted output text, so
/// callers can show what auto-detect decided.
pub fn config_convert(
  input : String,
  from : String,
  to : String,
) -> Result[(ConfigFormat, String), String] {
  let target = match config_format_of_name(to) {
    Some(f) => f
    None =>
      return Err(
        "unknown target format '" + to + "' (expected json, toml or yaml)",
      )
  }
  if trim_config_ws(input) == "" {
    return Err("input is empty (nothing to convert)")
  }
  let source = if from.to_lower() == "auto" {
    detect_config_format(input)
  } else {
    match config_format_of_name(from) {
      Some(f) => f
      None =>
        return Err(
          "unknown source format '" +
          from +
          "' (expected json, toml, yaml or auto)",
        )
    }
  }
  match config_parse(input, source) {
    Ok(value) =>
      match config_serialize(value, target) {
        Ok(text) => Ok((source, text))
        Err(msg) => Err(msg)
      }
    Err(msg) => Err(msg)
  }
}

///|
/// Validate `input` (read as `from`, or auto-detected) for
/// syntax, and optionally against a JSON Schema document.
/// Returns the detected/source format and the schema errors
/// (empty when valid or when no schema was given). A syntax
/// error or an unparsable schema is `Err`.
pub fn config_validate(
  input : String,
  from : String,
  schema : String?,
) -> Result[(ConfigFormat, Array[String]), String] {
  let source = if from.to_lower() == "auto" {
    detect_config_format(input)
  } else {
    match config_format_of_name(from) {
      Some(f) => f
      None =>
        return Err(
          "unknown source format '" +
          from +
          "' (expected json, toml, yaml or auto)",
        )
    }
  }
  match config_parse(input, source) {
    Err(msg) => Err(msg)
    Ok(value) =>
      match schema {
        None => Ok((source, []))
        Some(schema_text) =>
          if trim_config_ws(schema_text) == "" {
            Ok((source, []))
          } else {
            match json_parse(schema_text) {
              Err(msg) => Err("schema: " + msg)
              Ok(schema_value) =>
                Ok((source, json_schema_validate(value, schema_value)))
            }
          }
      }
  }
}

///|
/// Pretty-print `value` as JSON: 2-space indent, sorted keys,
/// empty containers as `{}` / `[]`. Non-finite floats spell
/// as `null`, exactly like `json_serialize` — use
/// `config_serialize` when that must be an error instead.
pub fn json_serialize_pretty(value : JsonValue) -> String {
  let out = []
  json_write_pretty(out, value, 0)
  String::from_array(out)
}

///|
fn json_write_pretty(
  out : Array[Char],
  value : JsonValue,
  depth : Int32,
) -> Unit {
  match value {
    JsonValue::Array(items) =>
      if items.length() == 0 {
        push_string_chars(out, "[]")
      } else {
        out.push('[')
        let mut i = 0
        while i < items.length() {
          if i > 0 {
            out.push(',')
          }
          out.push('\n')
          push_indent(out, depth + 1)
          json_write_pretty(out, items[i], depth + 1)
          i += 1
        }
        out.push('\n')
        push_indent(out, depth)
        out.push(']')
      }
    JsonValue::Object(table) => {
      let keys = sorted_json_keys(table)
      if keys.length() == 0 {
        push_string_chars(out, "{}")
      } else {
        out.push('{')
        let mut i = 0
        while i < keys.length() {
          if i > 0 {
            out.push(',')
          }
          out.push('\n')
          push_indent(out, depth + 1)
          json_write_escaped_string(out, keys[i])
          push_string_chars(out, ": ")
          match table.get(keys[i]) {
            Some(v) => json_write_pretty(out, v, depth + 1)
            None => push_string_chars(out, "null")
          }
          i += 1
        }
        out.push('\n')
        push_indent(out, depth)
        out.push('}')
      }
    }
    _ => json_write_value(out, value)
  }
}

///|
fn push_indent(out : Array[Char], depth : Int32) -> Unit {
  let mut i = 0
  while i < depth * 2 {
    out.push(' ')
    i += 1
  }
}

///|
/// Sorted keys of a JSON object, lexicographic — the same
/// order `json_serialize` uses.
fn sorted_json_keys(table : Map[String, JsonValue]) -> Array[String] {
  let keys = []
  for k in table.keys() {
    keys.push(k)
  }
  keys.sort_by(@internal.compare_strings_lex)
  keys
}

///|
/// Serialise `value` as YAML 1.2 block style: mappings and
/// sequences indented 2 spaces, keys sorted, scalars plain
/// where they re-parse as themselves and double-quoted
/// otherwise. The output ends with a newline and re-parses
/// (`yaml_parse`) to the same value, except that a `Float`
/// that is integral keeps its `.0` so it stays a float.
pub fn yaml_serialize(value : JsonValue) -> String {
  let sb = StringBuilder()
  yaml_write_block(sb, value, 0)
  sb.to_string()
}

///|
/// Write `value` as a block node at `indent`. Containers
/// write one entry per line; a scalar writes itself plus a
/// newline (document root form).
fn yaml_write_block(
  sb : StringBuilder,
  value : JsonValue,
  indent : Int32,
) -> Unit {
  match value {
    JsonValue::Object(table) => {
      let keys = sorted_json_keys(table)
      if keys.length() == 0 {
        sb.write_string("{}\n")
      } else {
        for k in keys {
          match table.get(k) {
            Some(v) => {
              write_spaces(sb, indent)
              sb.write_string(yaml_emit_scalar(JsonValue::String(k)))
              sb.write_string(":")
              yaml_write_value_after_key(sb, v, indent)
            }
            None => ()
          }
        }
      }
    }
    JsonValue::Array(items) =>
      if items.length() == 0 {
        sb.write_string("[]\n")
      } else {
        for item in items {
          write_spaces(sb, indent)
          sb.write_string("-")
          yaml_write_value_after_key(sb, item, indent)
        }
      }
    _ => {
      sb.write_string(yaml_emit_scalar(value))
      sb.write_string("\n")
    }
  }
}

///|
/// Write the part after `key:` or `-`: scalars and empty
/// containers on the same line, non-empty containers as an
/// indented block on the following lines.
fn yaml_write_value_after_key(
  sb : StringBuilder,
  value : JsonValue,
  indent : Int32,
) -> Unit {
  match value {
    JsonValue::Object(table) =>
      if table.is_empty() {
        sb.write_string(" {}\n")
      } else {
        sb.write_string("\n")
        yaml_write_block(sb, value, indent + 2)
      }
    JsonValue::Array(items) =>
      if items.length() == 0 {
        sb.write_string(" []\n")
      } else {
        sb.write_string("\n")
        yaml_write_block(sb, value, indent + 2)
      }
    _ => {
      sb.write_string(" ")
      sb.write_string(yaml_emit_scalar(value))
      sb.write_string("\n")
    }
  }
}

///|
fn write_spaces(sb : StringBuilder, count : Int32) -> Unit {
  let mut i = 0
  while i < count {
    sb.write_char(' ')
    i += 1
  }
}

///|
/// One scalar in YAML spelling. Strings go plain only when
/// `yaml_plain_safe` proves they re-parse as the same string.
fn yaml_emit_scalar(value : JsonValue) -> String {
  match value {
    JsonValue::Null => "null"
    JsonValue::Bool(b) => if b { "true" } else { "false" }
    JsonValue::Int(n) => n.to_string()
    JsonValue::Float(f) =>
      if f.is_nan() {
        ".nan"
      } else if f == 1.0 / 0.0 || f == -1.0 / 0.0 {
        if f > 0.0 {
          ".inf"
        } else {
          "-.inf"
        }
      } else {
        format_json_float(f)
      }
    JsonValue::String(s) =>
      if yaml_plain_safe(s) {
        s
      } else {
        yaml_double_quoted(s)
      }
    JsonValue::Array(_) => "[]"
    JsonValue::Object(_) => "{}"
  }
}

///|
/// True when `s` can be written as a YAML plain scalar and
/// re-parses as exactly this string under the core schema:
/// non-empty, no leading/trailing space, no `": "` or `" #"`
/// inside, no leading indicator character, no control
/// characters, and not a core-schema bool/null/number word.
fn yaml_plain_safe(s : String) -> Bool {
  let chars = s.to_array()
  if chars.length() == 0 {
    return false
  }
  let first = chars[0]
  let last = chars[chars.length() - 1]
  if first == ' ' || last == ' ' {
    return false
  }
  // Leading indicator characters start other YAML constructs.
  if "!&*?|>%@`\"'#,[]{}:-".contains(first.to_string()) {
    // `-` is only an indicator when followed by space/EOL,
    // and `?`/`:` likewise; keep it simple and quote.
    return false
  }
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c.to_int() < 32 || c.to_int() == 127 {
      return false
    }
    if c == ':' && (i + 1 >= chars.length() || chars[i + 1] == ' ') {
      return false
    }
    if c == '#' && i > 0 && chars[i - 1] == ' ' {
      return false
    }
    if c == '[' || c == ']' || c == '{' || c == '}' || c == ',' {
      return false
    }
    i += 1
  }
  if s == "..." || s == "---" {
    return false
  }
  // Core-schema non-string words must be quoted.
  let lower = s.to_lower()
  if lower == "null" ||
    lower == "~" ||
    lower == "true" ||
    lower == "false" ||
    lower == ".inf" ||
    lower == "-.inf" ||
    lower == "+.inf" ||
    lower == ".nan" {
    return false
  }
  // Anything that parses as a number must be quoted. Reuse
  // the YAML parser itself as the oracle: `k: <s>` must come
  // back as this exact string.
  match yaml_parse("k: " + s + "\n") {
    Ok(JsonValue::Object(table)) =>
      match table.get("k") {
        Some(JsonValue::String(back)) => back == s
        _ => false
      }
    _ => false
  }
}

///|
/// `s` as a YAML double-quoted scalar (JSON-style escapes,
/// which YAML double-quoted scalars accept).
fn yaml_double_quoted(s : String) -> String {
  let out = []
  json_write_escaped_string(out, s)
  String::from_array(out)
}
