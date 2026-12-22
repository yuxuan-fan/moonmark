///|
/// JSON parser — the third module of moonmark, next to the
/// CommonMark parser and the TOML parser. Strict RFC 8259:
/// only space/tab/LF/CR whitespace, no trailing commas, no
/// comments, no single quotes, no `NaN`/`Infinity` literals,
/// numbers follow the `-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?`
/// grammar, and unescaped control characters (U+0000–U+001F)
/// inside strings are rejected.
///
/// Conformance is measured against the official
/// `nst/JSONTestSuite` `test_parsing` set (see
/// `json_spec_wbtest.mbt`): every `y_*` file must parse and
/// every `n_*` file must fail. `i_*` files are
/// implementation-defined by the suite, so they lock no y/n
/// threshold — but round 19 records all 35 of them in
/// `json_impl_wbtest.mbt` (21 embedded verbatim in
/// `json_spec_data.mbt`, 1 built programmatically, 13 raw
/// non-UTF-8 bytes recorded by name only), so moonmark's
/// chosen behaviour for each one is locked by a test:
/// huge exponents / real overflow parse as +/-inf,
/// underflow as 0.0, too-big integers as a finite Float,
/// lone/invalid surrogates and a leading BOM are rejected,
/// 500 nested arrays parse.
///
/// Deliberate strictness choices (documented, not accidental):
/// a leading byte-order mark is rejected; a lone `\u` surrogate
/// (high without a following low, or a bare low) is rejected
/// instead of being replaced; duplicate object keys keep the
/// last value (the way `Map` insert works); nesting deeper
/// than 1000 levels is rejected instead of risking a stack
/// overflow (the suite's 500-deep case still parses); an
/// integer that does not fit in `Int64` falls back to `Float`
/// (a `Double` approximation), and an exponent so large that
/// `Double` cannot hold it becomes `+inf` / `-inf` instead of
/// an error — both are `i_*` behaviour in the suite.
///
/// ```moonbit
/// let v = @moonmark.json_parse("{\"a\": [1, 2.5, \"x\"]}")
/// // Ok(JsonValue::Object(Map([("a", JsonValue::Array(
/// //   [JsonValue::Int(1), JsonValue::Float(2.5),
/// //    JsonValue::String("x")]))])))
/// @moonmark.json_serialize(v.unwrap())
/// // "{\"a\":[1,2.5,\"x\"]}"
/// ```

///|
/// A JSON value. Numbers keep their integer/float distinction:
/// a number with no fraction or exponent that fits in `Int64`
/// is `Int`, anything else numeric is `Float`. Object keys are
/// stored in a `Map`, so duplicate keys keep the last value
/// and iteration order is not preserved; `json_serialize`
/// sorts keys, so output is deterministic.
#derive(Eq, Debug)
pub(all) enum JsonValue {
  Null
  Bool(Bool)
  Int(Int64)
  Float(Double)
  String(String)
  Array(Array[JsonValue])
  Object(Map[String, JsonValue])
}

///|
/// Parse `input` as one JSON value. Returns `Ok(value)` or
/// `Err(message)` with a line/column position for the first
/// error. Trailing characters after the top-level value, and
/// empty input, are errors.
pub fn json_parse(input : String) -> Result[JsonValue, String] {
  let parser = JsonParser::new(input)
  try {
    parser.skip_ws()
    let value = parser.parse_value()
    parser.skip_ws()
    if !parser.eof() {
      parser.fail("trailing characters after top-level value")
    }
    Ok(value)
  } catch {
    Failure(msg) => Err(msg)
    err => Err(err.to_string())
  }
}

///|
/// Render `value` as compact JSON: no spaces, object keys
/// sorted lexicographically (the same order `toml_to_json`
/// uses), strings escaped the way `@json` escapes them.
/// `Float` values that are `NaN` or infinite have no JSON
/// spelling and render as `null`; finite floats always carry
/// a `.` or an exponent, so they re-parse as `Float`.
///
/// Performance (v0.15.0): this is a single-pass writer — it
/// writes straight into one `Array[Char]` buffer and never
/// builds an intermediate `String` per nested value, and
/// string escaping scans each string once and only allocates
/// for the escaped form when an escape is actually needed.
/// Before this change every nested value was serialised to
/// its own `String` (via a recursive `json_serialize` call)
/// and then copied char by char into the parent buffer, and
/// every string went through `@json.Json::stringify`, so
/// serialisation was ~1.9x slower than parsing on the MB
/// benchmark; after it, see the benchmark table in the README.
pub fn json_serialize(value : JsonValue) -> String {
  let out = []
  json_write_value(out, value)
  String::from_array(out)
}

///|
/// Write `value` as compact JSON into `out`, without
/// allocating any intermediate string for nested values.
/// Object keys are sorted lexicographically so output is
/// deterministic (a `Map` does not preserve insertion order).
fn json_write_value(out : Array[Char], value : JsonValue) -> Unit {
  match value {
    JsonValue::Null => push_string_chars(out, "null")
    JsonValue::Bool(b) =>
      push_string_chars(out, if b { "true" } else { "false" })
    JsonValue::Int(n) => push_string_chars(out, n.to_string())
    JsonValue::Float(f) => push_string_chars(out, format_json_float(f))
    JsonValue::String(s) => json_write_escaped_string(out, s)
    JsonValue::Array(items) => {
      out.push('[')
      let mut i = 0
      while i < items.length() {
        if i > 0 {
          out.push(',')
        }
        json_write_value(out, items[i])
        i += 1
      }
      out.push(']')
    }
    JsonValue::Object(table) => {
      let keys = []
      for k in table.keys() {
        keys.push(k)
      }
      keys.sort_by(@internal.compare_strings_lex)
      out.push('{')
      let mut i = 0
      while i < keys.length() {
        if i > 0 {
          out.push(',')
        }
        json_write_escaped_string(out, keys[i])
        out.push(':')
        match table.get(keys[i]) {
          Some(v) => json_write_value(out, v)
          None => ()
        }
        i += 1
      }
      out.push('}')
    }
  }
}

///|
/// Write `s` as a JSON string literal (including the quotes)
/// into `out`. Fast path: strings with no character that
/// needs escaping (no `"`, `\` or control character) are
/// copied straight through. Otherwise each character is
/// written once, escaping `"` / `\` / control characters
/// exactly the way `@json` escapes them (`\b \f \n \r \t`
/// short forms, other controls as `\u00XX`).
fn json_write_escaped_string(out : Array[Char], s : String) -> Unit {
  let chars = s.to_array()
  let mut needs_escape = false
  for c in chars {
    if c == '"' || c == '\\' || c.to_int() < 0x20 {
      needs_escape = true
      break
    }
  }
  out.push('"')
  if !needs_escape {
    for c in chars {
      out.push(c)
    }
  } else {
    for c in chars {
      match c {
        '"' => push_string_chars(out, "\\\"")
        '\\' => push_string_chars(out, "\\\\")
        '\u{8}' => push_string_chars(out, "\\b")
        '\u{C}' => push_string_chars(out, "\\f")
        '\n' => push_string_chars(out, "\\n")
        '\r' => push_string_chars(out, "\\r")
        '\t' => push_string_chars(out, "\\t")
        _ if c.to_int() < 0x20 => {
          push_string_chars(out, "\\u00")
          let hex = "0123456789abcdef".to_array()
          let code = c.to_int()
          out.push(hex[code / 16])
          out.push(hex[code % 16])
        }
        _ => out.push(c)
      }
    }
  }
  out.push('"')
}

///|
/// Structural equality of two JSON values. `Int` and `Float`
/// compare numerically across the boundary (`Int(1)` equals
/// `Float(1.0)`), so a parse → serialise → re-parse round-trip
/// holds even when serialisation spells a float as `1.0` and
/// it re-parses as `Float`. Objects compare without regard to
/// key order; arrays compare in order.
pub fn json_equal(a : JsonValue, b : JsonValue) -> Bool {
  match (a, b) {
    (JsonValue::Null, JsonValue::Null) => true
    (JsonValue::Bool(x), JsonValue::Bool(y)) => x == y
    (JsonValue::Int(x), JsonValue::Int(y)) => x == y
    (JsonValue::Float(x), JsonValue::Float(y)) => x == y
    (JsonValue::Int(x), JsonValue::Float(y)) => x.to_double() == y
    (JsonValue::Float(x), JsonValue::Int(y)) => x == y.to_double()
    (JsonValue::String(x), JsonValue::String(y)) => x == y
    (JsonValue::Array(xs), JsonValue::Array(ys)) => {
      if xs.length() != ys.length() {
        return false
      }
      let mut i = 0
      while i < xs.length() {
        if !json_equal(xs[i], ys[i]) {
          return false
        }
        i += 1
      }
      true
    }
    (JsonValue::Object(xs), JsonValue::Object(ys)) => {
      let mut count_x = 0
      for k in xs.keys() {
        count_x += 1
        match (xs.get(k), ys.get(k)) {
          (Some(x), Some(y)) => if !json_equal(x, y) { return false }
          _ => return false
        }
      }
      let mut count_y = 0
      for _ in ys.keys() {
        count_y += 1
      }
      count_x == count_y
    }
    _ => false
  }
}

///|
/// Parse `input` as JSON `count` times and return the total
/// wall-clock time in milliseconds. Parse errors are ignored
/// here: the benchmark documents are valid, and correctness
/// is covered by the conformance tests.
pub fn bench_json_parse_ms(input : String, count : Int32) -> Double {
  let start = @bench.monotonic_clock_start()
  let keeper = @bench.Bench()
  let mut i = 0
  while i < count {
    match json_parse(input) {
      Ok(v) => keeper.keep(v)
      Err(_) => ()
    }
    i += 1
  }
  @bench.monotonic_clock_end(start) / 1000.0
}

///|
/// A finite float as JSON: `Double.to_string()` may spell an
/// integral float as `1`, which would re-parse as `Int`, so a
/// `.0` is appended when the spelling has neither `.` nor an
/// exponent. Negative zero keeps its sign. `NaN` and infinities
/// have no JSON spelling and become `null`.
fn format_json_float(f : Double) -> String {
  if f != f || f == 1.0 / 0.0 || f == -1.0 / 0.0 {
    return "null"
  }
  if f == 0.0 && 1.0 / f < 0.0 {
    return "-0.0"
  }
  let s = f.to_string()
  if s.contains(".") || s.contains("e") || s.contains("E") {
    s
  } else {
    s + ".0"
  }
}

// ---------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------

///|
/// Maximum nesting depth. The suite's deepest case is 500
/// nested arrays; 1000 leaves headroom without risking a
/// stack overflow on hostile input.
let json_max_depth : Int32 = 1000

///|
priv struct JsonParser {
  chars : Array[Char]
  mut pos : Int32
  mut depth : Int32
}

///|
fn JsonParser::new(input : String) -> JsonParser {
  JsonParser::{ chars: input.to_array(), pos: 0, depth: 0, }
}

///|
/// Raise a parse failure at the current position, with a
/// line/column computed from the start of the document.
fn[T] JsonParser::fail(self : JsonParser, msg : String) -> T raise {
  let mut line = 1
  let mut col = 1
  let mut i = 0
  while i < self.pos && i < self.chars.length() {
    if self.chars[i] == '\n' {
      line += 1
      col = 1
    } else {
      col += 1
    }
    i += 1
  }
  raise Failure(
    msg + " (line " + line.to_string() + ", column " + col.to_string() + ")",
  )
}

///|
fn JsonParser::eof(self : JsonParser) -> Bool {
  self.pos >= self.chars.length()
}

///|
fn JsonParser::peek(self : JsonParser) -> Char? {
  if self.eof() {
    None
  } else {
    Some(self.chars[self.pos])
  }
}

///|
/// Skip JSON whitespace: space, tab, LF and CR only. Any other
/// whitespace (vertical tab, form feed, non-breaking space)
/// is not JSON whitespace and stops the skip.
fn JsonParser::skip_ws(self : JsonParser) -> Unit {
  while !self.eof() {
    let c = self.chars[self.pos]
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      self.pos += 1
    } else {
      break
    }
  }
}

///|
/// Expect the literal `word` at the cursor, consuming it.
/// Anything else is a failure.
fn JsonParser::expect(self : JsonParser, word : String) -> Unit raise {
  let w = word.to_array()
  let mut i = 0
  while i < w.length() {
    if self.pos + i >= self.chars.length() || self.chars[self.pos + i] != w[i] {
      self.fail("expected '" + word + "'")
    }
    i += 1
  }
  self.pos += w.length()
}

///|
fn JsonParser::parse_value(self : JsonParser) -> JsonValue raise {
  if self.eof() {
    self.fail("unexpected end of input")
  }
  if self.depth >= json_max_depth {
    self.fail("nesting too deep (over 1000 levels)")
  }
  self.depth += 1
  let value = match self.chars[self.pos] {
    '{' => self.parse_object()
    '[' => self.parse_array()
    '"' => JsonValue::String(self.parse_string())
    't' => {
      self.expect("true")
      JsonValue::Bool(true)
    }
    'f' => {
      self.expect("false")
      JsonValue::Bool(false)
    }
    'n' => {
      self.expect("null")
      JsonValue::Null
    }
    '-' => self.parse_number()
    c if c >= '0' && c <= '9' => self.parse_number()
    _ => self.fail("unexpected character")
  }
  self.depth -= 1
  value
}

///|
fn JsonParser::parse_object(self : JsonParser) -> JsonValue raise {
  // Consume '{'.
  self.pos += 1
  let table : Map[String, JsonValue] = Map([])
  self.skip_ws()
  match self.peek() {
    Some('}') => {
      self.pos += 1
      return JsonValue::Object(table)
    }
    _ => ()
  }
  while true {
    self.skip_ws()
    match self.peek() {
      Some('"') => ()
      _ => self.fail("expected string object key")
    }
    let key = self.parse_string()
    self.skip_ws()
    match self.peek() {
      Some(':') => self.pos += 1
      _ => self.fail("expected ':' after object key")
    }
    self.skip_ws()
    let value = self.parse_value()
    table[key] = value
    self.skip_ws()
    match self.peek() {
      Some(',') => {
        self.pos += 1
        continue
      }
      Some('}') => {
        self.pos += 1
        break
      }
      _ => self.fail("expected ',' or '}' in object")
    }
  }
  JsonValue::Object(table)
}

///|
fn JsonParser::parse_array(self : JsonParser) -> JsonValue raise {
  // Consume '['.
  self.pos += 1
  let items = []
  self.skip_ws()
  match self.peek() {
    Some(']') => {
      self.pos += 1
      return JsonValue::Array(items)
    }
    _ => ()
  }
  while true {
    self.skip_ws()
    items.push(self.parse_value())
    self.skip_ws()
    match self.peek() {
      Some(',') => {
        self.pos += 1
        continue
      }
      Some(']') => {
        self.pos += 1
        break
      }
      _ => self.fail("expected ',' or ']' in array")
    }
  }
  JsonValue::Array(items)
}

///|
/// Parse a string starting at the opening quote. Handles all
/// JSON escapes, including `\uXXXX` with surrogate pairs.
/// A lone surrogate is an error, as is any unescaped control
/// character.
fn JsonParser::parse_string(self : JsonParser) -> String raise {
  // Consume the opening quote.
  self.pos += 1
  let out = []
  while true {
    if self.eof() {
      self.fail("unterminated string")
    }
    let c = self.chars[self.pos]
    self.pos += 1
    match c {
      '"' => break
      '\\' => {
        if self.eof() {
          self.fail("unterminated escape in string")
        }
        let e = self.chars[self.pos]
        self.pos += 1
        match e {
          '"' => out.push('"')
          '\\' => out.push('\\')
          '/' => out.push('/')
          'b' => out.push('\u{8}')
          'f' => out.push('\u{C}')
          'n' => out.push('\n')
          'r' => out.push('\r')
          't' => out.push('\t')
          'u' => {
            let unit = self.parse_hex4()
            if unit >= 0xD800 && unit <= 0xDBFF {
              // High surrogate: a low surrogate must follow.
              if self.pos + 1 < self.chars.length() &&
                self.chars[self.pos] == '\\' &&
                self.chars[self.pos + 1] == 'u' {
                self.pos += 2
                let low = self.parse_hex4()
                if low < 0xDC00 || low > 0xDFFF {
                  self.fail("high surrogate not followed by low surrogate")
                }
                let cp = 0x10000 + ((unit - 0xD800) << 10) + (low - 0xDC00)
                out.push(@internal.int_to_char(cp))
              } else {
                self.fail("lone high surrogate in string")
              }
            } else if unit >= 0xDC00 && unit <= 0xDFFF {
              self.fail("lone low surrogate in string")
            } else {
              out.push(@internal.int_to_char(unit))
            }
          }
          _ => self.fail("invalid escape in string")
        }
      }
      _ => {
        if c.to_int() < 0x20 {
          self.fail("unescaped control character in string")
        }
        out.push(c)
      }
    }
  }
  String::from_array(out)
}

///|
/// Parse exactly four hex digits after a `\u` escape.
fn JsonParser::parse_hex4(self : JsonParser) -> Int32 raise {
  let mut value = 0
  let mut i = 0
  while i < 4 {
    if self.eof() {
      self.fail("truncated \\u escape in string")
    }
    let c = self.chars[self.pos]
    let d = match c {
      _ if c >= '0' && c <= '9' => c.to_int() - '0'.to_int()
      _ if c >= 'a' && c <= 'f' => c.to_int() - 'a'.to_int() + 10
      _ if c >= 'A' && c <= 'F' => c.to_int() - 'A'.to_int() + 10
      _ => self.fail("invalid hex digit in \\u escape")
    }
    value = value * 16 + d
    self.pos += 1
    i += 1
  }
  value
}

///|
/// Parse a number at the cursor, following the JSON grammar
/// exactly: no leading `+`, no leading zeros, no `.5`, no
/// `1.`, no hex, no `NaN`/`Infinity`.
fn JsonParser::parse_number(self : JsonParser) -> JsonValue raise {
  let start = self.pos
  let mut negative = false
  if self.peek() == Some('-') {
    negative = true
    self.pos += 1
  }
  match self.peek() {
    Some('0') => self.pos += 1
    Some(c) if c >= '1' && c <= '9' =>
      while !self.eof() &&
            self.chars[self.pos] >= '0' &&
            self.chars[self.pos] <= '9' {
        self.pos += 1
      }
    _ => self.fail("invalid number")
  }
  let mut is_float = false
  if self.peek() == Some('.') {
    is_float = true
    self.pos += 1
    match self.peek() {
      Some(c) if c >= '0' && c <= '9' => ()
      _ => self.fail("expected digit after decimal point")
    }
    while !self.eof() &&
          self.chars[self.pos] >= '0' &&
          self.chars[self.pos] <= '9' {
      self.pos += 1
    }
  }
  match self.peek() {
    Some('e') | Some('E') => {
      is_float = true
      self.pos += 1
      match self.peek() {
        Some('+') | Some('-') => self.pos += 1
        _ => ()
      }
      match self.peek() {
        Some(c) if c >= '0' && c <= '9' => ()
        _ => self.fail("expected digit in exponent")
      }
      while !self.eof() &&
            self.chars[self.pos] >= '0' &&
            self.chars[self.pos] <= '9' {
        self.pos += 1
      }
    }
    _ => ()
  }
  let text = @internal.chars_to_string(
    @internal.sub_chars(self.chars, start, self.pos),
  )
  if !is_float {
    match parse_int64_checked(text, 10) {
      Ok(n) => JsonValue::Int(n)
      Err(_) =>
        // Too big for Int64: fall back to a Double
        // approximation (implementation-defined behaviour).
        match parse_double_checked(text) {
          Ok(f) => JsonValue::Float(f)
          Err(_) =>
            JsonValue::Float(if negative { -1.0 / 0.0 } else { 1.0 / 0.0 })
        }
    }
  } else {
    match parse_double_checked(text) {
      Ok(f) => JsonValue::Float(f)
      Err(_) => JsonValue::Float(if negative { -1.0 / 0.0 } else { 1.0 / 0.0 })
    }
  }
}
