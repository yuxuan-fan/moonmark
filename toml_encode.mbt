///|
/// TOML serialiser — the inverse of `toml_parse` in `toml.mbt`:
/// render a `TomlValue` / document table back to TOML text.
///
/// The output is deterministic (keys sorted lexicographically,
/// the same order `toml_to_json` uses) and valid TOML v1.0, so
/// `parse(serialize(parse(doc)))` reproduces the same value —
/// the round-trip property the tests in `toml_encode_test.mbt`
/// check against every embedded toml-test valid case (v1.0 and
/// v1.1) and a hand-written edge-case corpus.
///
/// Layout rules:
/// - scalar / array key-values come first at each level, then
///   plain sub-tables (`[a.b]`), then arrays of tables
///   (`[[a.b]]`); a sub-table header is emitted even when the
///   table is empty, so no value is silently dropped.
/// - a table nested inside an array-of-tables element is written
///   as `[path.sub]` right after its element, which TOML attaches
///   to the most recent element of that array.
/// - keys that are not bare (`[A-Za-z0-9_-]+`) are written as
///   quoted basic strings; dotted paths quote per segment.
/// - strings are always basic strings with the minimal escapes;
///   floats always carry a `.` or exponent (`-0` becomes `-0.0`,
///   `inf` / `-inf` / `nan` as spelled); integers are decimal;
///   datetimes are written back verbatim (they are stored in
///   normalised form by the parser).
///
/// Honest limits (documented, not hidden):
/// - an empty array of tables cannot be written as such in TOML
///   (there is no syntax for it), so it serialises as `key = []`
///   and re-parses as an empty plain array.
/// - an integer that was written `0xFF` / `0o17` / `0b101`
///   re-serialises as decimal (`255` / `15` / `5`): the value
///   is preserved, the original spelling is not.
/// - a float's original spelling is not preserved either
///   (`1.0e6` may come back as `1000000.0`); the value is
///   preserved, including `inf` / `-inf` / `nan` / `-0.0`.

///|
/// Serialise a whole TOML document (the root table) to TOML
/// text. An empty document serialises to `""`.
pub fn toml_serialize(table : Map[String, TomlValue]) -> String {
  let sb = StringBuilder()
  serialize_table(sb, table, [])
  sb.to_string()
}

///|
/// Serialise `table` `count` times and return the total
/// wall-clock time in milliseconds. Used by the
/// `--toml-serialize-bench` CLI flag and by the benchmark
/// tests; the numbers printed by those tests are the ones
/// quoted in the README.
pub fn bench_toml_serialize_ms(
  table : Map[String, TomlValue],
  count : Int32,
) -> Double {
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < count {
    keeper.keep(toml_serialize(table))
    i += 1
  }
  @bench.monotonic_clock_end(start) / 1000.0
}

///|
/// Serialise one value as it would appear on the right-hand
/// side of a key-value pair (or inside an array / inline
/// table): scalars as literals, arrays as `[v, v]`, tables as
/// inline tables `{ k = v, ... }` with sorted keys.
pub fn toml_serialize_value(value : TomlValue) -> String {
  let sb = StringBuilder()
  write_value_inline(sb, value)
  sb.to_string()
}

///|
/// Sorted keys of a table, lexicographic (Unicode scalar by
/// scalar), the same order `toml_table_to_json` uses.
fn sorted_toml_keys(table : Map[String, TomlValue]) -> Array[String] {
  let keys = []
  for k in table.keys() {
    keys.push(k)
  }
  keys.sort_by(compare_strings_lex)
  keys
}

///|
/// True when `key` can be written bare: non-empty and only
/// `[A-Za-z0-9_-]`.
fn toml_key_is_bare(key : String) -> Bool {
  let chars = key.to_array()
  if chars.length() == 0 {
    return false
  }
  for c in chars {
    let ok = (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      (c >= '0' && c <= '9') ||
      c == '_' ||
      c == '-'
    if !ok {
      return false
    }
  }
  true
}

///|
/// A key as it appears in TOML text: bare when possible, else a
/// quoted basic string.
fn toml_encode_key(key : String) -> String {
  if toml_key_is_bare(key) {
    key
  } else {
    toml_encode_basic_string(key)
  }
}

///|
/// A dotted key path (`[a.b."c d"]`): each segment encoded on
/// its own, joined with `.`.
fn toml_encode_key_path(path : Array[String]) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < path.length() {
    if i > 0 {
      sb.write_string(".")
    }
    sb.write_string(toml_encode_key(path[i]))
    i += 1
  }
  sb.to_string()
}

///|
/// Escape one character for a basic string, appending to `out`.
/// Control characters below U+0020 and U+007F become `\uXXXX`;
/// the usual short escapes are used where TOML defines them.
fn toml_escape_char(out : Array[Char], c : Char) -> Unit {
  let n = c.to_int()
  if c == '"' {
    out.push('\\')
    out.push('"')
  } else if c == '\\' {
    out.push('\\')
    out.push('\\')
  } else if n == 0x08 {
    out.push('\\')
    out.push('b')
  } else if c == '\t' {
    out.push('\\')
    out.push('t')
  } else if c == '\n' {
    out.push('\\')
    out.push('n')
  } else if n == 0x0C {
    out.push('\\')
    out.push('f')
  } else if c == '\r' {
    out.push('\\')
    out.push('r')
  } else if n < 0x20 || n == 0x7F {
    out.push('\\')
    out.push('u')
    let hex = "0123456789ABCDEF".to_array()
    out.push(hex[(n >> 12) & 0xF])
    out.push(hex[(n >> 8) & 0xF])
    out.push(hex[(n >> 4) & 0xF])
    out.push(hex[n & 0xF])
  } else {
    out.push(c)
  }
}

///|
/// A string as a basic-string literal, including the quotes.
fn toml_encode_basic_string(s : String) -> String {
  let out = ['"']
  for c in s.to_array() {
    toml_escape_char(out, c)
  }
  out.push('"')
  String::from_array(out)
}

///|
/// A float as TOML text: `inf` / `-inf` / `nan` as spelled,
/// `-0.0` for negative zero, otherwise the shortest round-trip
/// form with a `.0` appended when it would otherwise read as
/// an integer (`1e16` keeps its exponent and is fine as-is).
fn toml_encode_float(f : Double) -> String {
  let s = format_toml_float(f)
  if s == "inf" || s == "-inf" || s == "nan" {
    return s
  }
  let chars = s.to_array()
  let mut has_dot_or_exp = false
  for c in chars {
    if c == '.' || c == 'e' || c == 'E' {
      has_dot_or_exp = true
    }
  }
  if has_dot_or_exp {
    s
  } else {
    s + ".0"
  }
}

///|
/// True when an array value is an array of tables (non-empty,
/// every element a `Table`): it is written with `[[...]]`
/// headers, not as an inline `[ ... ]` value.
fn toml_is_array_of_tables(value : TomlValue) -> Bool {
  match value {
    TomlValue::Array(items) => {
      if items.length() == 0 {
        return false
      }
      for item in items {
        match item {
          TomlValue::Table(_) => ()
          _ => return false
        }
      }
      true
    }
    _ => false
  }
}

///|
/// Write one value inline (right-hand side of `key = ...`).
fn write_value_inline(sb : StringBuilder, value : TomlValue) -> Unit {
  match value {
    TomlValue::String(s) => sb.write_string(toml_encode_basic_string(s))
    TomlValue::Integer(i) => sb.write_string(i.to_string())
    TomlValue::Float(f) => sb.write_string(toml_encode_float(f))
    TomlValue::Boolean(b) => sb.write_string(if b { "true" } else { "false" })
    TomlValue::Datetime(s) => sb.write_string(s)
    TomlValue::Array(items) => {
      sb.write_string("[")
      let mut i = 0
      while i < items.length() {
        if i > 0 {
          sb.write_string(", ")
        }
        write_value_inline(sb, items[i])
        i += 1
      }
      sb.write_string("]")
    }
    TomlValue::Table(table) => {
      sb.write_string("{ ")
      let keys = sorted_toml_keys(table)
      let mut i = 0
      while i < keys.length() {
        if i > 0 {
          sb.write_string(", ")
        }
        sb.write_string(toml_encode_key(keys[i]))
        sb.write_string(" = ")
        match table.get(keys[i]) {
          Some(v) => write_value_inline(sb, v)
          None => ()
        }
        i += 1
      }
      sb.write_string(" }")
    }
  }
}

///|
/// Serialise one table's contents at the given dotted `path`
/// (empty for the document root): its scalar / array
/// key-values first, then plain sub-tables, then arrays of
/// tables. The caller emits the `[path]` / `[[path]]` header
/// for this table itself (the root has none).
fn serialize_table(
  sb : StringBuilder,
  table : Map[String, TomlValue],
  path : Array[String],
) -> Unit {
  let keys = sorted_toml_keys(table)
  // 1. Plain key-values (scalars and non-table arrays).
  let mut i = 0
  while i < keys.length() {
    match table.get(keys[i]) {
      Some(v) =>
        match v {
          TomlValue::Table(_) => ()
          _ =>
            if !toml_is_array_of_tables(v) {
              sb.write_string(toml_encode_key(keys[i]))
              sb.write_string(" = ")
              write_value_inline(sb, v)
              sb.write_string("\n")
            }
        }
      None => ()
    }
    i += 1
  }
  // 2. Plain sub-tables, each with its own header.
  i = 0
  while i < keys.length() {
    match table.get(keys[i]) {
      Some(TomlValue::Table(sub)) => {
        let sub_path = path + [keys[i]]
        sb.write_string("[")
        sb.write_string(toml_encode_key_path(sub_path))
        sb.write_string("]\n")
        serialize_table(sb, sub, sub_path)
      }
      _ => ()
    }
    i += 1
  }
  // 3. Arrays of tables, one `[[...]]` header per element;
  //    a sub-table inside an element is written as `[path.sub]`
  //    right after its element, which TOML attaches to the most
  //    recent element.
  i = 0
  while i < keys.length() {
    match table.get(keys[i]) {
      Some(v) =>
        if toml_is_array_of_tables(v) {
          match v {
            TomlValue::Array(items) => {
              let sub_path = path + [keys[i]]
              let mut j = 0
              while j < items.length() {
                sb.write_string("[[")
                sb.write_string(toml_encode_key_path(sub_path))
                sb.write_string("]]\n")
                match items[j] {
                  TomlValue::Table(elem) => serialize_table(sb, elem, sub_path)
                  _ => ()
                }
                j += 1
              }
            }
            _ => ()
          }
        }
      None => ()
    }
    i += 1
  }
}
