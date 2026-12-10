///|
/// YAML 1.2 parser — the fourth module of moonmark, next to the
/// CommonMark parser, the TOML parser and the JSON parser. This
/// first part covers the core block subset only: block mappings,
/// block sequences (including one level of nesting, such as a
/// mapping value holding a sequence or a sequence item holding a
/// mapping), plain scalars, single-quoted scalars and
/// double-quoted scalars with the basic escapes, and `#` comments.
/// Flow collections, block scalars (`|` / `>`), anchors and
/// aliases, tags, directives and multi-document streams are not
/// supported yet and are rejected with an explicit error instead
/// of being silently misread.
///
/// Parses a YAML document into the shared `JsonValue` (the same
/// type `json_parse` produces), resolving plain scalars with the
/// YAML 1.2 core schema: `null` / `~` / an empty value become
/// `Null`, `true` / `false` (any capitalisation in the core
/// schema set) become `Bool`, decimal / `0o` / `0x` integers
/// become `Int` (a decimal too big for `Int64` falls back to a
/// `Float`, the way `json_parse` does; a too-big `0o` / `0x`
/// integer stays a `String`), and core-schema floats (including
/// `.inf` / `.nan`) become `Float`; anything else is a `String`.
/// Quoted scalars are always strings. Duplicate mapping keys
/// keep the last value, the way `json_parse` does. Continuation
/// lines of a nested block must align with its first line, and
/// a block sequence may sit at the same indent as its parent
/// key (the indentless form).
///
/// ```moonbit
/// let v = @moonmark.yaml_parse("version: 1\n")
/// // Ok(JsonValue::Object(Map([("version", JsonValue::Int(1))])))
/// @moonmark.yaml_to_json(v.unwrap())
/// // "{\"version\":1}"
/// ```

///|
/// Parse `input` as one YAML document. Returns `Ok(value)` or
/// `Err(message)` with a line/column position for the first
/// error. An empty document (or one with only blank lines and
/// comments) parses as `Null`.
pub fn yaml_parse(input : String) -> Result[JsonValue, String] {
  let parser = YamlParser::new(input)
  try {
    parser.skip_blank()
    if parser.pos >= parser.lines.length() {
      return Ok(JsonValue::Null)
    }
    if parser.is_doc_marker(parser.pos) {
      yaml_fail_at(
        parser.pos,
        1,
        "document markers are not supported in this YAML subset",
      )
    }
    let first_indent = parser.indent_of(parser.pos)
    if first_indent != 0 {
      yaml_fail_at(parser.pos, first_indent + 1, "unexpected indentation")
    }
    let value = parser.parse_block(0)
    parser.skip_blank()
    if parser.pos < parser.lines.length() {
      yaml_fail_at(parser.pos, 1, "unexpected content after document")
    }
    Ok(value)
  } catch {
    Failure(msg) => Err(msg)
    err => Err(err.to_string())
  }
}

///|
/// Render `value` as compact JSON, the way `json_serialize`
/// does (object keys sorted, no spaces). This is the same shape
/// `toml_to_json` produces for TOML values, so a YAML document
/// can be compared with its JSON form directly.
pub fn yaml_to_json(value : JsonValue) -> String {
  json_serialize(value)
}

// ---------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------

///|
/// Maximum nesting depth of block collections. Block nesting is
/// shallow in practice (one line per level), so 100 leaves ample
/// headroom without risking a stack overflow on hostile input.
let yaml_max_depth : Int32 = 100

///|
priv struct YamlParser {
  lines : Array[Array[Char]]
  mut pos : Int32
}

///|
/// One `key: value` entry of a block mapping. `has_value` is
/// false when the entry has no value on its own line (the value
/// is a nested block on the following lines, or `Null`);
/// `value_col` is the column (0-based index into the line) where
/// the value starts, valid only when `has_value` is true.
priv struct YamlKeyValue {
  key : String
  has_value : Bool
  line : Int32
  value_col : Int32
}

///|
/// A quoted scalar and the index just past its closing quote.
priv struct YamlQuoted {
  text : String
  end : Int32
}

///|
/// A `\xHH` / `\uHHHH` / `\UHHHHHHHH` escape value and the index
/// just past its last hex digit.
priv struct YamlHex {
  value : Int32
  end : Int32
}

///|
fn YamlParser::new(input : String) -> YamlParser {
  let raw = input.to_array()
  // A leading byte-order mark is skipped.
  let mut start = 0
  if raw.length() > 0 && raw[0] == '\u{FEFF}' {
    start = 1
  }
  let lines = []
  let mut cur = []
  let mut i = start
  while i < raw.length() {
    let c = raw[i]
    if c == '\n' {
      if cur.length() > 0 && cur[cur.length() - 1] == '\r' {
        cur = sub_chars(cur, 0, cur.length() - 1)
      }
      lines.push(cur)
      cur = []
    } else {
      cur.push(c)
    }
    i += 1
  }
  if cur.length() > 0 {
    if cur[cur.length() - 1] == '\r' {
      cur = sub_chars(cur, 0, cur.length() - 1)
    }
    lines.push(cur)
  }
  YamlParser::{ lines, pos: 0, }
}

///|
/// Raise a parse failure at `line` (0-based) / `col` (1-based),
/// in the same `message (line L, column C)` shape the JSON and
/// TOML parsers use.
fn[T] yaml_fail_at(line : Int32, col : Int32, msg : String) -> T raise {
  raise Failure(
    msg +
    " (line " +
    (line + 1).to_string() +
    ", column " +
    col.to_string() +
    ")",
  )
}

///|
/// True when the line is empty, contains only spaces/tabs, or
/// contains only a `#` comment after its leading whitespace.
fn YamlParser::is_blank_or_comment(self : YamlParser, line : Int32) -> Bool {
  let chars = self.lines[line]
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == ' ' || c == '\t' {
      i += 1
    } else if c == '#' {
      return true
    } else {
      return false
    }
  }
  true
}

///|
/// Skip blank lines and comment-only lines.
fn YamlParser::skip_blank(self : YamlParser) -> Unit {
  while self.pos < self.lines.length() && self.is_blank_or_comment(self.pos) {
    self.pos += 1
  }
}

///|
/// Count the leading spaces of a line. A tab in the indentation
/// is an error: YAML forbids tabs for indentation.
fn YamlParser::indent_of(self : YamlParser, line : Int32) -> Int32 raise {
  let chars = self.lines[line]
  let mut i = 0
  while i < chars.length() && chars[i] == ' ' {
    i += 1
  }
  if i < chars.length() && chars[i] == '\t' {
    yaml_fail_at(line, i + 1, "tab character used for indentation")
  }
  i
}

///|
/// True when the line starts with a `---` or `...` document
/// marker (followed by whitespace or the end of the line).
fn YamlParser::is_doc_marker(self : YamlParser, line : Int32) -> Bool {
  let chars = self.lines[line]
  let mut i = 0
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  if i + 3 > chars.length() {
    return false
  }
  let is_marker = (
      chars[i] == '-' && chars[i + 1] == '-' && chars[i + 2] == '-'
    ) ||
    (chars[i] == '.' && chars[i + 1] == '.' && chars[i + 2] == '.')
  is_marker && (i + 3 == chars.length() || is_blank_char(chars[i + 3]))
}

///|
/// True when the line at `indent` starts a block sequence item:
/// a `-` followed by whitespace or the end of the line.
fn YamlParser::is_seq_item(
  self : YamlParser,
  line : Int32,
  indent : Int32,
) -> Bool {
  let chars = self.lines[line]
  indent < chars.length() &&
  chars[indent] == '-' &&
  (indent + 1 == chars.length() || is_blank_char(chars[indent + 1]))
}

///|
/// Parse the block starting at the current line: a block
/// sequence, a block mapping, or a bare scalar (a scalar
/// document, or a scalar nested under a key).
fn YamlParser::parse_block(self : YamlParser, depth : Int32) -> JsonValue raise {
  if depth > yaml_max_depth {
    yaml_fail_at(self.pos, 1, "nesting too deep (over 100 levels)")
  }
  self.skip_blank()
  if self.pos >= self.lines.length() {
    return JsonValue::Null
  }
  let indent = self.indent_of(self.pos)
  if self.is_seq_item(self.pos, indent) {
    self.parse_sequence(indent, depth)
  } else if yaml_starts_mapping_entry(self.lines[self.pos], indent) {
    self.parse_mapping(indent, depth, None)
  } else {
    let chars = self.lines[self.pos]
    let value = yaml_parse_scalar(chars, self.pos, indent)
    self.pos += 1
    value
  }
}

///|
/// Parse a block mapping at `indent`. When `first` holds an
/// entry, it is the mapping's first entry taken from a sequence
/// item line (`- key: value`); the remaining entries come from
/// the following lines at the same indent.
fn YamlParser::parse_mapping(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
  first : YamlKeyValue?,
) -> JsonValue raise {
  let table : Map[String, JsonValue] = Map([])
  let mut pending = first
  while true {
    let entry : YamlKeyValue = match pending {
      Some(e) => {
        pending = None
        e
      }
      None => {
        self.skip_blank()
        if self.pos >= self.lines.length() {
          break
        }
        let ind = self.indent_of(self.pos)
        if ind < indent {
          break
        }
        if ind > indent {
          yaml_fail_at(self.pos, ind + 1, "unexpected indentation")
        }
        if self.is_seq_item(self.pos, indent) {
          break
        }
        let e = yaml_parse_entry(self.lines[self.pos], self.pos, indent)
        self.pos += 1
        e
      }
    }
    if entry.has_value {
      let value = yaml_parse_scalar(
        self.lines[entry.line],
        entry.line,
        entry.value_col,
      )
      table[entry.key] = value
    } else {
      // No value on the entry's own line: a nested block on the
      // following lines, an indentless sequence at this indent,
      // or null.
      self.skip_blank()
      if self.pos >= self.lines.length() {
        table[entry.key] = JsonValue::Null
      } else {
        let next_ind = self.indent_of(self.pos)
        if next_ind > indent {
          table[entry.key] = self.parse_block(depth + 1)
        } else if next_ind == indent && self.is_seq_item(self.pos, indent) {
          table[entry.key] = self.parse_sequence(indent, depth + 1)
        } else {
          table[entry.key] = JsonValue::Null
        }
      }
    }
  }
  JsonValue::Object(table)
}

///|
/// Parse a block sequence at `indent`. An item is a scalar, an
/// empty item (`-` alone, or `-` followed only by a comment,
/// which is `Null`), a nested block on the following lines, or
/// a mapping starting on the dash line (`- key: value`).
fn YamlParser::parse_sequence(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
) -> JsonValue raise {
  let items = []
  while true {
    self.skip_blank()
    if self.pos >= self.lines.length() {
      break
    }
    let ind = self.indent_of(self.pos)
    if ind != indent {
      if ind > indent {
        yaml_fail_at(self.pos, ind + 1, "unexpected indentation")
      }
      break
    }
    if !self.is_seq_item(self.pos, indent) {
      break
    }
    let chars = self.lines[self.pos]
    let mut r = indent + 1
    while r < chars.length() && is_blank_char(chars[r]) {
      r += 1
    }
    if r >= chars.length() || chars[r] == '#' {
      // Empty item: a nested block on the following lines, or null.
      self.pos += 1
      self.skip_blank()
      if self.pos < self.lines.length() && self.indent_of(self.pos) > indent {
        items.push(self.parse_block(depth + 1))
      } else {
        items.push(JsonValue::Null)
      }
    } else if chars[r] == '-' &&
      (r + 1 == chars.length() || is_blank_char(chars[r + 1])) {
      yaml_fail_at(
        self.pos,
        r + 1,
        "nested block sequence on the same line is not supported in this YAML subset",
      )
    } else if yaml_starts_mapping_entry(chars, r) {
      // "- key: value": the mapping starts on the dash line and
      // continues on the following lines at indent + 2.
      let entry = yaml_parse_entry(chars, self.pos, r)
      self.pos += 1
      items.push(self.parse_mapping(indent + 2, depth + 1, Some(entry)))
    } else {
      let value = yaml_parse_scalar(chars, self.pos, r)
      self.pos += 1
      items.push(value)
    }
  }
  JsonValue::Array(items)
}

///|
/// Parse one `key: value` entry starting at `start` in `chars`.
/// The key is a plain scalar (up to the first `:` followed by
/// whitespace or the end of the line) or a quoted scalar.
fn yaml_parse_entry(
  chars : Array[Char],
  line : Int32,
  start : Int32,
) -> YamlKeyValue raise {
  let mut i = start
  let key : String = if chars[i] == '\'' || chars[i] == '"' {
    let q = yaml_parse_quoted(chars, line, i)
    i = q.end
    while i < chars.length() && is_blank_char(chars[i]) {
      i += 1
    }
    if i >= chars.length() || chars[i] != ':' {
      yaml_fail_at(line, i + 1, "expected ':' after mapping key")
    }
    q.text
  } else {
    let mut j = i
    let mut found = -1
    while j < chars.length() {
      if chars[j] == ':' &&
        (j + 1 == chars.length() || is_blank_char(chars[j + 1])) {
        found = j
        break
      }
      if chars[j] == '#' && j > i && is_blank_char(chars[j - 1]) {
        // A comment starts here, so no ':' follows on this line.
        break
      }
      j += 1
    }
    if found < 0 {
      yaml_fail_at(line, i + 1, "expected ':' in mapping entry")
    }
    let k = chars_to_string(yaml_trim(sub_chars(chars, i, found)))
    if k.length() == 0 {
      yaml_fail_at(line, i + 1, "empty mapping key")
    }
    i = found
    k
  }
  // Past the ':'; skip the separation spaces.
  i += 1
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  if i >= chars.length() || chars[i] == '#' {
    YamlKeyValue::{ key, has_value: false, line, value_col: i, }
  } else {
    YamlKeyValue::{ key, has_value: true, line, value_col: i, }
  }
}

///|
/// Parse a scalar starting at `start` in `chars`: a quoted
/// scalar (single or double) or a plain scalar with its
/// trailing comment stripped and its core-schema type resolved.
/// A `#` at the start means the value is only a comment, so the
/// scalar is empty (`Null`).
fn yaml_parse_scalar(
  chars : Array[Char],
  line : Int32,
  start : Int32,
) -> JsonValue raise {
  let c = chars[start]
  if c == '#' {
    return JsonValue::Null
  }
  if c == '\'' || c == '"' {
    let q = yaml_parse_quoted(chars, line, start)
    // Only whitespace or a comment may follow a quoted scalar.
    let mut i = q.end
    while i < chars.length() && is_blank_char(chars[i]) {
      i += 1
    }
    if i < chars.length() && chars[i] != '#' {
      yaml_fail_at(line, i + 1, "unexpected characters after quoted scalar")
    }
    return JsonValue::String(q.text)
  }
  match c {
    '{' | '[' =>
      yaml_fail_at(
        line,
        start + 1,
        "flow collections are not supported in this YAML subset",
      )
    '&' | '*' =>
      yaml_fail_at(
        line,
        start + 1,
        "anchors and aliases are not supported in this YAML subset",
      )
    '!' =>
      yaml_fail_at(
        line,
        start + 1,
        "tags are not supported in this YAML subset",
      )
    '|' | '>' =>
      yaml_fail_at(
        line,
        start + 1,
        "block scalars are not supported in this YAML subset",
      )
    '%' =>
      yaml_fail_at(
        line,
        start + 1,
        "directives are not supported in this YAML subset",
      )
    _ => {
      // Plain scalar: cut at a '#' preceded by whitespace, trim.
      let mut end = chars.length()
      let mut j = start
      while j < chars.length() {
        if chars[j] == '#' && j > start && is_blank_char(chars[j - 1]) {
          end = j
          break
        }
        j += 1
      }
      let text = chars_to_string(yaml_trim(sub_chars(chars, start, end)))
      yaml_resolve_plain(text)
    }
  }
}

///|
/// Parse a quoted scalar starting at `start` (the opening
/// quote). Single-quoted scalars double the quote (`''`) for a
/// literal quote; double-quoted scalars use backslash escapes.
/// The closing quote must be on the same line.
fn yaml_parse_quoted(
  chars : Array[Char],
  line : Int32,
  start : Int32,
) -> YamlQuoted raise {
  let quote = chars[start]
  let mut i = start + 1
  let out = []
  if quote == '\'' {
    while true {
      if i >= chars.length() {
        yaml_fail_at(line, start + 1, "unterminated single-quoted scalar")
      }
      if chars[i] == '\'' {
        if i + 1 < chars.length() && chars[i + 1] == '\'' {
          out.push('\'')
          i += 2
        } else {
          i += 1
          break
        }
      } else {
        out.push(chars[i])
        i += 1
      }
    }
  } else {
    while true {
      if i >= chars.length() {
        yaml_fail_at(line, start + 1, "unterminated double-quoted scalar")
      }
      let c = chars[i]
      if c == '"' {
        i += 1
        break
      } else if c == '\\' {
        if i + 1 >= chars.length() {
          yaml_fail_at(
            line,
            i + 1,
            "unterminated escape in double-quoted scalar",
          )
        }
        let e = chars[i + 1]
        match e {
          '0' => {
            out.push('\u{0}')
            i += 2
          }
          'a' => {
            out.push('\u{7}')
            i += 2
          }
          'b' => {
            out.push('\u{8}')
            i += 2
          }
          't' | '\t' => {
            out.push('\t')
            i += 2
          }
          'n' => {
            out.push('\n')
            i += 2
          }
          'v' => {
            out.push('\u{B}')
            i += 2
          }
          'f' => {
            out.push('\u{C}')
            i += 2
          }
          'r' => {
            out.push('\r')
            i += 2
          }
          'e' => {
            out.push('\u{1B}')
            i += 2
          }
          '"' => {
            out.push('"')
            i += 2
          }
          '/' => {
            out.push('/')
            i += 2
          }
          '\\' => {
            out.push('\\')
            i += 2
          }
          ' ' => {
            out.push(' ')
            i += 2
          }
          'N' => {
            out.push('\u{85}')
            i += 2
          }
          '_' => {
            out.push('\u{A0}')
            i += 2
          }
          'L' => {
            out.push('\u{2028}')
            i += 2
          }
          'P' => {
            out.push('\u{2029}')
            i += 2
          }
          'x' => {
            let h = yaml_parse_hex(chars, line, i + 2, 2)
            out.push(int_to_char(h.value))
            i = h.end
          }
          'u' => {
            let h = yaml_parse_hex(chars, line, i + 2, 4)
            out.push(int_to_char(h.value))
            i = h.end
          }
          'U' => {
            let h = yaml_parse_hex(chars, line, i + 2, 8)
            out.push(int_to_char(h.value))
            i = h.end
          }
          _ =>
            yaml_fail_at(line, i + 2, "invalid escape in double-quoted scalar")
        }
      } else {
        out.push(c)
        i += 1
      }
    }
  }
  YamlQuoted::{ text: chars_to_string(out), end: i, }
}

///|
/// Parse `count` hex digits starting at `start` in `chars`.
fn yaml_parse_hex(
  chars : Array[Char],
  line : Int32,
  start : Int32,
  count : Int32,
) -> YamlHex raise {
  let mut value = 0
  let mut i = start
  let mut n = 0
  while n < count {
    if i >= chars.length() {
      yaml_fail_at(line, i + 1, "truncated escape in double-quoted scalar")
    }
    let c = chars[i]
    let d = match c {
      _ if c >= '0' && c <= '9' => c.to_int() - '0'.to_int()
      _ if c >= 'a' && c <= 'f' => c.to_int() - 'a'.to_int() + 10
      _ if c >= 'A' && c <= 'F' => c.to_int() - 'A'.to_int() + 10
      _ => yaml_fail_at(line, i + 1, "invalid hex digit in escape")
    }
    value = value * 16 + d
    i += 1
    n += 1
  }
  YamlHex::{ value, end: i, }
}

// ---------------------------------------------------------------------
// Plain scalar resolution (YAML 1.2 core schema)
// ---------------------------------------------------------------------

///|
/// Trim leading and trailing spaces/tabs.
fn yaml_trim(chars : Array[Char]) -> Array[Char] {
  let mut s = 0
  while s < chars.length() && is_blank_char(chars[s]) {
    s += 1
  }
  let mut e = chars.length()
  while e > s && is_blank_char(chars[e - 1]) {
    e -= 1
  }
  sub_chars(chars, s, e)
}

///|
/// True when the line at `start` begins a mapping entry: a
/// quoted key followed by `:`, or a plain key up to the first
/// `:` followed by whitespace or the end of the line. A `:`
/// inside a plain scalar (not followed by whitespace) does not
/// start an entry.
fn yaml_starts_mapping_entry(chars : Array[Char], start : Int32) -> Bool {
  if start >= chars.length() {
    return false
  }
  let c = chars[start]
  if c == '\'' || c == '"' {
    let mut i = start + 1
    while i < chars.length() {
      if chars[i] == '\\' && c == '"' {
        i += 2
        continue
      }
      if chars[i] == c {
        if c == '\'' && i + 1 < chars.length() && chars[i + 1] == '\'' {
          i += 2
          continue
        }
        i += 1
        while i < chars.length() && is_blank_char(chars[i]) {
          i += 1
        }
        return i < chars.length() && chars[i] == ':'
      }
      i += 1
    }
    false
  } else {
    let mut j = start
    while j < chars.length() {
      if chars[j] == ':' &&
        (j + 1 == chars.length() || is_blank_char(chars[j + 1])) {
        return true
      }
      j += 1
    }
    false
  }
}

///|
/// Resolve a plain scalar with the YAML 1.2 core schema:
/// null, bool, int (decimal, `0o`, `0x`), float (including
/// `.inf` / `.nan`), or a string.
fn yaml_resolve_plain(text : String) -> JsonValue {
  if text == "" ||
    text == "~" ||
    text == "null" ||
    text == "Null" ||
    text == "NULL" {
    return JsonValue::Null
  }
  if text == "true" || text == "True" || text == "TRUE" {
    return JsonValue::Bool(true)
  }
  if text == "false" || text == "False" || text == "FALSE" {
    return JsonValue::Bool(false)
  }
  if text == ".inf" ||
    text == ".Inf" ||
    text == ".INF" ||
    text == "+.inf" ||
    text == "+.Inf" ||
    text == "+.INF" {
    return JsonValue::Float(1.0 / 0.0)
  }
  if text == "-.inf" || text == "-.Inf" || text == "-.INF" {
    return JsonValue::Float(-1.0 / 0.0)
  }
  if text == ".nan" || text == ".NaN" || text == ".NAN" {
    return JsonValue::Float(0.0 / 0.0)
  }
  let chars = text.to_array()
  if yaml_is_hex_int(chars) {
    match
      parse_int64_checked(
        chars_to_string(sub_chars(chars, 2, chars.length())),
        16,
      ) {
      Ok(n) => JsonValue::Int(n)
      // Too big for Int64: a hex integer has no float spelling
      // in this subset, so it stays a string.
      Err(_) => JsonValue::String(text)
    }
  } else if yaml_is_oct_int(chars) {
    match
      parse_int64_checked(
        chars_to_string(sub_chars(chars, 2, chars.length())),
        8,
      ) {
      Ok(n) => JsonValue::Int(n)
      Err(_) => JsonValue::String(text)
    }
  } else if yaml_is_dec_int(chars) {
    match parse_int64_checked(text, 10) {
      Ok(n) => JsonValue::Int(n)
      Err(_) =>
        // Too big for Int64: fall back to a Double approximation,
        // the way json_parse does.
        match parse_double_checked(text) {
          Ok(f) => JsonValue::Float(f)
          Err(_) => JsonValue::String(text)
        }
    }
  } else if yaml_is_float_text(chars) {
    match parse_double_checked(text) {
      Ok(f) => JsonValue::Float(f)
      Err(_) =>
        JsonValue::Float(if chars[0] == '-' { -1.0 / 0.0 } else { 1.0 / 0.0 })
    }
  } else {
    JsonValue::String(text)
  }
}

///|
/// Optional sign followed by one or more decimal digits.
fn yaml_is_dec_int(chars : Array[Char]) -> Bool {
  let mut i = 0
  if i < chars.length() && (chars[i] == '-' || chars[i] == '+') {
    i += 1
  }
  let mut digits = 0
  while i < chars.length() && is_digit(chars[i]) {
    i += 1
    digits += 1
  }
  digits > 0 && i == chars.length()
}

///|
/// `0x` followed by one or more hex digits.
fn yaml_is_hex_int(chars : Array[Char]) -> Bool {
  if chars.length() <= 2 || chars[0] != '0' || chars[1] != 'x' {
    return false
  }
  let mut i = 2
  let mut digits = 0
  while i < chars.length() {
    let c = chars[i]
    if (c >= '0' && c <= '9') ||
      (c >= 'a' && c <= 'f') ||
      (c >= 'A' && c <= 'F') {
      i += 1
      digits += 1
    } else {
      return false
    }
  }
  digits > 0
}

///|
/// `0o` followed by one or more octal digits.
fn yaml_is_oct_int(chars : Array[Char]) -> Bool {
  if chars.length() <= 2 || chars[0] != '0' || chars[1] != 'o' {
    return false
  }
  let mut i = 2
  let mut digits = 0
  while i < chars.length() {
    let c = chars[i]
    if c >= '0' && c <= '7' {
      i += 1
      digits += 1
    } else {
      return false
    }
  }
  digits > 0
}

///|
/// The YAML 1.2 core-schema float grammar: an optional sign,
/// then digits with an optional fraction, or a fraction alone,
/// with an optional exponent — and the spelling must contain a
/// `.` or an exponent, so plain integers do not match. (`.inf`
/// and `.nan` are handled by the caller.)
fn yaml_is_float_text(chars : Array[Char]) -> Bool {
  let mut i = 0
  if i < chars.length() && (chars[i] == '-' || chars[i] == '+') {
    i += 1
  }
  let mut digits_before = 0
  while i < chars.length() && is_digit(chars[i]) {
    i += 1
    digits_before += 1
  }
  let mut has_dot = false
  let mut digits_after = 0
  if i < chars.length() && chars[i] == '.' {
    has_dot = true
    i += 1
    while i < chars.length() && is_digit(chars[i]) {
      i += 1
      digits_after += 1
    }
  }
  if digits_before == 0 && digits_after == 0 {
    return false
  }
  let mut has_exp = false
  if i < chars.length() && (chars[i] == 'e' || chars[i] == 'E') {
    has_exp = true
    i += 1
    if i < chars.length() && (chars[i] == '-' || chars[i] == '+') {
      i += 1
    }
    let mut exp_digits = 0
    while i < chars.length() && is_digit(chars[i]) {
      i += 1
      exp_digits += 1
    }
    if exp_digits == 0 {
      return false
    }
  }
  if !has_dot && !has_exp {
    return false
  }
  i == chars.length()
}
