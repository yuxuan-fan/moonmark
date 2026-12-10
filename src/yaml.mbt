///|
/// YAML 1.2 parser — the fourth module of moonmark, next to the
/// CommonMark parser, the TOML parser and the JSON parser. This
/// second part adds the rest of the core block subset: flow
/// collections (`{}` / `[]`, including nesting and multi-line
/// flow), block scalars (`|` / `>` with chomping and indent
/// indicators), anchors and aliases (`&name` / `*name`, with an
/// error for an undefined anchor), and multi-document streams
/// (`---` / `...`, via `yaml_parse_all`). Tags, directives and
/// explicit `?` keys are still rejected with an explicit error
/// instead of being silently misread.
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
/// key (the indentless form). An alias returns a copy of the
/// anchored value, so two aliases never share one array.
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
/// comments) parses as `Null`. A leading `---` marker and a
/// trailing `...` marker are accepted. Input with more than
/// one document is an error — use `yaml_parse_all` for that.
pub fn yaml_parse(input : String) -> Result[JsonValue, String] {
  match yaml_parse_all(input) {
    Ok(docs) =>
      if docs.length() == 0 {
        Ok(JsonValue::Null)
      } else if docs.length() == 1 {
        Ok(docs[0])
      } else {
        Err("multiple documents in input; use yaml_parse_all")
      }
    Err(msg) => Err(msg)
  }
}

///|
/// Parse `input` as a YAML document stream. Returns the
/// documents in order, or `Err(message)` for the first error.
/// An empty stream parses as an empty list. Each document may
/// start with `---` (optionally followed by content on the
/// same line) and end with `...`; documents without markers
/// are separated by `---` lines. Anchors do not carry across
/// documents: each document starts with an empty anchor table.
pub fn yaml_parse_all(input : String) -> Result[Array[JsonValue], String] {
  let parser = YamlParser::new(input)
  try {
    let docs = []
    while true {
      parser.skip_blank()
      if parser.pos >= parser.lines.length() {
        break
      }
      parser.anchors = Map([])
      if parser.is_doc_marker(parser.pos) {
        let chars = parser.lines[parser.pos]
        let rest = yaml_marker_rest(chars)
        if yaml_is_end_marker(chars) {
          yaml_fail_at(parser.pos, 1, "unexpected document end marker")
        }
        if rest < 0 || rest >= chars.length() || chars[rest] == '#' {
          // A bare `---` line: the document is the block on the
          // following lines, or Null when there is none.
          parser.pos += 1
          parser.skip_blank()
          if parser.pos >= parser.lines.length() ||
            parser.is_doc_marker(parser.pos) {
            docs.push(JsonValue::Null)
          } else {
            yaml_check_top_indent(parser)
            docs.push(parser.parse_block(0))
          }
        } else {
          // Content on the same line as `---`: rewrite the line
          // to just the content and parse it as the document.
          parser.lines[parser.pos] = sub_chars(chars, rest, chars.length())
          docs.push(parser.parse_block(0))
        }
      } else {
        yaml_check_top_indent(parser)
        docs.push(parser.parse_block(0))
      }
      // After a document, only `...`, `---` or the end of the
      // stream may follow.
      parser.skip_blank()
      if parser.pos < parser.lines.length() {
        if parser.is_doc_marker(parser.pos) {
          let chars = parser.lines[parser.pos]
          if yaml_is_end_marker(chars) {
            let rest = yaml_marker_rest(chars)
            if rest >= 0 && rest < chars.length() && chars[rest] != '#' {
              yaml_fail_at(
                parser.pos,
                rest + 1,
                "unexpected content after document end marker",
              )
            }
            parser.pos += 1
            parser.skip_blank()
            if parser.pos < parser.lines.length() &&
              !parser.is_doc_marker(parser.pos) {
              yaml_fail_at(parser.pos, 1, "unexpected content after document")
            }
          }
        } else {
          yaml_fail_at(parser.pos, 1, "unexpected content after document")
        }
      }
    }
    Ok(docs)
  } catch {
    Failure(msg) => Err(msg)
    err => Err(err.to_string())
  }
}

///|
/// A top-level document must start at column 0; anything else
/// is an indentation error, the way `yaml_parse` reported it
/// before multi-document support.
fn yaml_check_top_indent(parser : YamlParser) -> Unit raise {
  let first_indent = parser.indent_of(parser.pos)
  if first_indent != 0 {
    yaml_fail_at(parser.pos, first_indent + 1, "unexpected indentation")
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
  // Anchors defined so far in the current document (`&name` ->
  // value). Reset at the start of every document in a stream:
  // anchors do not carry across documents.
  mut anchors : Map[String, JsonValue]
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
  YamlParser::{ lines, pos: 0, anchors: Map([]), }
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
  } else if yaml_starts_mapping_entry(self.lines[self.pos], indent) &&
    !yaml_starts_flow(self.lines[self.pos], indent) {
    self.parse_mapping(indent, depth, None)
  } else {
    let chars = self.lines[self.pos]
    let line_no = self.pos
    self.pos += 1
    self.parse_value(chars, line_no, indent, indent, depth)
  }
}

///|
/// True when the line at `start` begins a flow collection.
/// A flow collection line contains `:` inside, so it would
/// otherwise be mistaken for a block mapping entry.
fn yaml_starts_flow(chars : Array[Char], start : Int32) -> Bool {
  start < chars.length() && (chars[start] == '{' || chars[start] == '[')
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
        if self.is_doc_marker(self.pos) {
          break
        }
        if yaml_starts_flow(self.lines[self.pos], indent) {
          // A flow collection cannot be a block mapping entry;
          // leave it for the caller, which reports unexpected
          // content after the document.
          break
        }
        if self.is_seq_item(self.pos, indent) {
          break
        }
        let start = yaml_skip_anchor_prefix(self.lines[self.pos], indent)
        let e = yaml_parse_entry(self.lines[self.pos], self.pos, start)
        self.pos += 1
        e
      }
    }
    if entry.has_value {
      let value = self.parse_value(
        self.lines[entry.line],
        entry.line,
        entry.value_col,
        indent,
        depth,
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
    } else if yaml_starts_mapping_entry(chars, r) && !yaml_starts_flow(chars, r) {
      // "- key: value": the mapping starts on the dash line and
      // continues on the following lines at indent + 2.
      let r2 = yaml_skip_anchor_prefix(chars, r)
      let entry = yaml_parse_entry(chars, self.pos, r2)
      self.pos += 1
      items.push(self.parse_mapping(indent + 2, depth + 1, Some(entry)))
    } else {
      let line_no = self.pos
      self.pos += 1
      items.push(self.parse_value(chars, line_no, r, indent, depth))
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
    if chars[i] == '*' {
      // An alias cannot be a mapping key in this subset
      // (yaml-test-suite SU74, E76Z).
      yaml_fail_at(
        line,
        i + 1,
        "aliases cannot be mapping keys in this YAML subset",
      )
    }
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

// ---------------------------------------------------------------------
// Values: anchors, aliases, flow collections, block scalars
// ---------------------------------------------------------------------

///|
/// Parse a value whose first token is at `start` in `chars`
/// (line `line`). The current line has already been consumed:
/// `self.pos` is `line + 1`. Handles an anchor prefix (`&name`
/// before a value or a nested block) and falls back to
/// `parse_value_no_anchor` for the rest. May consume following
/// lines (block scalar content, multi-line flow, an anchored
/// nested block); `self.pos` is left just past the value.
fn YamlParser::parse_value(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  parent_indent : Int32,
  depth : Int32,
) -> JsonValue raise {
  let mut i = start
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  if i >= chars.length() || chars[i] == '#' {
    return JsonValue::Null
  }
  if chars[i] == '&' {
    let (name, after) = yaml_parse_anchor(chars, line, i)
    let mut j = after
    while j < chars.length() && is_blank_char(chars[j]) {
      j += 1
    }
    if j < chars.length() && chars[j] == '*' {
      // An alias node cannot carry an anchor
      // (yaml-test-suite SR86).
      yaml_fail_at(line, j + 1, "anchor on an alias is not allowed")
    }
    let value = if j >= chars.length() || chars[j] == '#' {
      // The anchored value is a nested block on the following
      // lines, an indentless sequence, or null — the same
      // shape as a mapping entry with no value on its line.
      self.skip_blank()
      if self.pos >= self.lines.length() {
        JsonValue::Null
      } else {
        let next_ind = self.indent_of(self.pos)
        if next_ind > parent_indent {
          self.parse_block(depth + 1)
        } else if next_ind == parent_indent &&
          self.is_seq_item(self.pos, parent_indent) {
          self.parse_sequence(parent_indent, depth + 1)
        } else {
          JsonValue::Null
        }
      }
    } else {
      self.parse_value_no_anchor(chars, line, j, parent_indent, depth)
    }
    self.anchors[name] = value
    value
  } else {
    self.parse_value_no_anchor(chars, line, i, parent_indent, depth)
  }
}

///|
/// Parse a value without an anchor prefix (see `parse_value`):
/// an alias, a flow collection, a block scalar, or a plain /
/// quoted scalar (via `yaml_parse_scalar`, which still rejects
/// tags and directives).
fn YamlParser::parse_value_no_anchor(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  parent_indent : Int32,
  depth : Int32,
) -> JsonValue raise {
  let c = chars[start]
  match c {
    '*' => {
      let (name, after) = yaml_parse_anchor(chars, line, start)
      let mut j = after
      while j < chars.length() && is_blank_char(chars[j]) {
        j += 1
      }
      if j < chars.length() && chars[j] != '#' {
        yaml_fail_at(line, j + 1, "unexpected characters after alias")
      }
      match self.anchors.get(name) {
        Some(v) => yaml_clone_value(v)
        None => yaml_fail_at(line, start + 1, "undefined anchor '" + name + "'")
      }
    }
    '|' | '>' => self.parse_block_scalar(line, start, parent_indent)
    '{' | '[' => {
      let r = self.parse_flow(line, start, depth)
      // Only whitespace or a comment may follow the closing
      // bracket on its line.
      let fchars = self.lines[r.end_line]
      let mut j = r.end_col
      while j < fchars.length() && is_blank_char(fchars[j]) {
        j += 1
      }
      if j < fchars.length() && fchars[j] != '#' {
        yaml_fail_at(
          r.end_line,
          j + 1,
          "unexpected characters after flow collection",
        )
      }
      self.pos = r.end_line + 1
      r.value
    }
    _ => {
      if c == '-' &&
        (start + 1 == chars.length() || is_blank_char(chars[start + 1])) {
        // A block sequence entry cannot start on a value
        // line (yaml-test-suite 5U3A, SY6V).
        yaml_fail_at(
          line,
          start + 1,
          "block sequence entries must start on their own line",
        )
      }
      yaml_parse_scalar(chars, line, start)
    }
  }
}

///|
/// Parse an anchor or alias name starting at `start` in
/// `chars` (`chars[start]` is `&` or `*`). Returns the name
/// and the index just past it. A name runs up to whitespace,
/// a comment, or a flow character.
fn yaml_parse_anchor(
  chars : Array[Char],
  line : Int32,
  start : Int32,
) -> (String, Int32) raise {
  let mut i = start + 1
  let name = []
  while i < chars.length() {
    let c = chars[i]
    if is_blank_char(c) ||
      c == '#' ||
      c == ',' ||
      c == '[' ||
      c == ']' ||
      c == '{' ||
      c == '}' {
      break
    }
    name.push(c)
    i += 1
  }
  if name.length() == 0 {
    yaml_fail_at(line, start + 1, "empty anchor name")
  }
  (chars_to_string(name), i)
}

///|
/// Skip a leading `&name` anchor prefix at `start` in `chars`
/// (an anchor on a mapping key, which this subset drops: keys
/// cannot be aliased in the JSON model). Returns the index
/// just past the anchor and its following spaces, or `start`
/// when there is no anchor prefix.
fn yaml_skip_anchor_prefix(chars : Array[Char], start : Int32) -> Int32 {
  if start >= chars.length() || chars[start] != '&' {
    return start
  }
  let mut i = start + 1
  while i < chars.length() && !is_blank_char(chars[i]) && chars[i] != '#' {
    i += 1
  }
  if i > start + 1 && i < chars.length() && is_blank_char(chars[i]) {
    while i < chars.length() && is_blank_char(chars[i]) {
      i += 1
    }
    i
  } else {
    start
  }
}

///|
/// Deep-copy a parsed value, so an alias never shares a
/// mutable array with the anchored value.
fn yaml_clone_value(value : JsonValue) -> JsonValue {
  match value {
    Array(items) => {
      let out = []
      for item in items {
        out.push(yaml_clone_value(item))
      }
      JsonValue::Array(out)
    }
    Object(table) => {
      let out : Map[String, JsonValue] = Map([])
      for (k, v) in table {
        out[k] = yaml_clone_value(v)
      }
      JsonValue::Object(out)
    }
    _ => value
  }
}

// ---------------------------------------------------------------------
// Block scalars (`|` / `>`)
// ---------------------------------------------------------------------

///|
/// Parse a block scalar (`|` literal or `>` folded) starting
/// at `start` in `self.lines[line]`. The current line has
/// already been consumed (`self.pos` is `line + 1`); the
/// scalar's content lines follow. `parent_indent` is the
/// indent of the node the scalar belongs to (the mapping or
/// sequence indent); content lines must be more indented than
/// that, or than the explicit indent indicator when one is
/// given. A `#` inside the content is literal text, not a
/// comment.

///|
/// One block-scalar content line: `text` is the line with the
/// content indent stripped (blank lines keep their raw
/// whitespace), `indent` is its leading-space count, `blank`
/// marks whitespace-only lines, and `line` is the source
/// line number for error messages.
priv struct YamlBlockLine {
  text : Array[Char]
  indent : Int32
  blank : Bool
  line : Int32
}

///|
/// Count the leading spaces of a line, for block scalar
/// content: a tab after the indentation spaces is literal
/// content, not indentation, so it stops the count instead
/// of being an error (unlike `indent_of`, which rejects
/// tabs; yaml-test-suite J3BT).
fn yaml_block_indent(chars : Array[Char]) -> Int32 {
  let mut i = 0
  while i < chars.length() && chars[i] == ' ' {
    i += 1
  }
  i
}

///|
/// The column of the first tab in `chars`, or -1 when there
/// is none.
fn yaml_first_tab_col(chars : Array[Char]) -> Int32 {
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '\t' {
      return i
    }
    i += 1
  }
  -1
}

///|
fn YamlParser::parse_block_scalar(
  self : YamlParser,
  line : Int32,
  start : Int32,
  parent_indent : Int32,
) -> JsonValue raise {
  let chars = self.lines[line]
  let folded = chars[start] == '>'
  let mut i = start + 1
  // 0 = clip (default), 1 = strip (`-`), 2 = keep (`+`).
  let mut chomp = 0
  let mut explicit_indent = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '+' {
      if chomp != 0 {
        yaml_fail_at(line, i + 1, "invalid block scalar header")
      }
      chomp = 2
      i += 1
    } else if c == '-' {
      if chomp != 0 {
        yaml_fail_at(line, i + 1, "invalid block scalar header")
      }
      chomp = 1
      i += 1
    } else if c >= '1' && c <= '9' {
      if explicit_indent != 0 {
        yaml_fail_at(line, i + 1, "invalid block scalar header")
      }
      explicit_indent = c.to_int() - '0'.to_int()
      i += 1
    } else {
      break
    }
  }
  let mut j = i
  while j < chars.length() && is_blank_char(chars[j]) {
    j += 1
  }
  if j < chars.length() && chars[j] != '#' {
    yaml_fail_at(line, j + 1, "unexpected characters after block scalar header")
  }
  // Collect the content lines: blank lines, then lines more
  // indented than the content indent. The content indent is
  // the explicit indicator, or the first non-blank line's
  // indent.
  let mut content_indent = if explicit_indent > 0 {
    parent_indent + explicit_indent
  } else {
    -1
  }
  // Line text with the content indent stripped, and each
  // line's indent (0 for blank lines). Blank lines keep
  // their raw whitespace so a literal scalar can keep the
  // spaces beyond the content indent (yaml-test-suite L24T).
  let texts = []
  let mut found_content = false
  let mut p = self.pos
  while p < self.lines.length() {
    let lchars = self.lines[p]
    if yaml_is_blank_line(lchars) {
      let tab = yaml_first_tab_col(lchars)
      if content_indent >= 0 {
        if tab >= 0 && tab < content_indent {
          yaml_fail_at(p, tab + 1, "tab character used for indentation")
        }
      } else if tab >= 0 && tab <= parent_indent {
        // A tab at or before the parent indent can never be
        // content (yaml-test-suite Y79Y).
        yaml_fail_at(p, tab + 1, "tab character used for indentation")
      }
      texts.push(YamlBlockLine::{
        text: lchars,
        indent: 0,
        blank: true,
        line: p,
      })
      p += 1
      continue
    }
    let ind = yaml_block_indent(lchars)
    if content_indent < 0 {
      if ind <= parent_indent {
        break
      }
      content_indent = ind
      // Leading blank lines must not be more indented than
      // the first content line (yaml-test-suite S98Z), and
      // a tab in a leading blank line must not sit before
      // the content indent (Y79Y).
      for l in texts {
        if !l.blank {
          continue
        }
        let spaces = yaml_block_indent(l.text)
        if spaces > content_indent {
          yaml_fail_at(
            l.line,
            content_indent + 1,
            "block scalar line is more indented than the first content line",
          )
        }
        let tab = yaml_first_tab_col(l.text)
        if tab >= 0 && tab < content_indent {
          yaml_fail_at(l.line, tab + 1, "tab character used for indentation")
        }
      }
    }
    if ind < content_indent {
      if explicit_indent > 0 && !found_content {
        yaml_fail_at(
          p,
          ind + 1,
          "block scalar content is less indented than the declared indent",
        )
      }
      break
    }
    found_content = true
    texts.push(YamlBlockLine::{
      text: sub_chars(lchars, content_indent, lchars.length()),
      indent: ind,
      blank: false,
      line: p,
    })
    p += 1
  }
  self.pos = p
  if !found_content {
    return JsonValue::String("")
  }
  let text = if folded {
    yaml_fold_lines(texts, content_indent)
  } else {
    let sb = StringBuilder()
    for l in texts {
      if l.blank {
        // A blank line keeps the whitespace beyond the
        // content indent (yaml-test-suite L24T).
        let strip = if content_indent < l.text.length() {
          content_indent
        } else {
          l.text.length()
        }
        let mut k = strip
        while k < l.text.length() {
          sb.write_char(l.text[k])
          k += 1
        }
      } else {
        for c in l.text {
          sb.write_char(c)
        }
      }
      sb.write_char('\n')
    }
    sb.to_string()
  }
  JsonValue::String(yaml_apply_chomp(text, chomp))
}

///|
/// Fold block-scalar content lines the way `>` does: a line
/// break between two non-empty lines at the content indent
/// becomes a space; breaks around empty lines and
/// more-indented lines are kept. The result ends with one
/// `\n` (the final line break); the caller chomps it.
fn yaml_fold_lines(
  lines : Array[YamlBlockLine],
  content_indent : Int32,
) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < lines.length() {
    if i > 0 {
      let prev_blank = lines[i - 1].blank
      let cur_blank = lines[i].blank
      if cur_blank || prev_blank {
        sb.write_char('\n')
      } else if lines[i].indent > content_indent ||
        lines[i - 1].indent > content_indent {
        sb.write_char('\n')
      } else {
        sb.write_char(' ')
      }
    }
    if !lines[i].blank {
      for c in lines[i].text {
        sb.write_char(c)
      }
    }
    i += 1
  }
  sb.write_char('\n')
  sb.to_string()
}

///|
/// Apply a block-scalar chomping indicator to `text`, which
/// ends with one `\n` per content line: strip (`-`) removes
/// all trailing newlines, clip (default) keeps exactly one,
/// keep (`+`) keeps them all. An empty text stays empty.
fn yaml_apply_chomp(text : String, chomp : Int32) -> String {
  if text == "" {
    return ""
  }
  let chars = text.to_array()
  let mut end = chars.length()
  while end > 0 && chars[end - 1] == '\n' {
    end -= 1
  }
  let base = chars_to_string(sub_chars(chars, 0, end))
  match chomp {
    1 => base
    2 => text
    _ => base + "\n"
  }
}

///|
/// True when the line contains only spaces and tabs (a `#`
/// is literal text here — inside a block scalar a comment
/// line is content, not a comment).
fn yaml_is_blank_line(chars : Array[Char]) -> Bool {
  let mut i = 0
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  i == chars.length()
}

// ---------------------------------------------------------------------
// Document markers (`---` / `...`)
// ---------------------------------------------------------------------

///|
/// The column just past a `---` / `...` document marker on
/// `chars` and its following spaces (the start of any content
/// on the same line), or -1 when the line is not a marker.
fn yaml_marker_rest(chars : Array[Char]) -> Int32 {
  let mut i = 0
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  if i + 3 > chars.length() {
    return -1
  }
  let is_marker = (
      chars[i] == '-' && chars[i + 1] == '-' && chars[i + 2] == '-'
    ) ||
    (chars[i] == '.' && chars[i + 1] == '.' && chars[i + 2] == '.')
  if !is_marker {
    return -1
  }
  if i + 3 < chars.length() && !is_blank_char(chars[i + 3]) {
    return -1
  }
  let mut j = i + 3
  while j < chars.length() && is_blank_char(chars[j]) {
    j += 1
  }
  j
}

///|
/// True when the line is a `...` document end marker.
fn yaml_is_end_marker(chars : Array[Char]) -> Bool {
  let mut i = 0
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  i + 3 <= chars.length() &&
  chars[i] == '.' &&
  chars[i + 1] == '.' &&
  chars[i + 2] == '.' &&
  (i + 3 == chars.length() || is_blank_char(chars[i + 3]))
}

// ---------------------------------------------------------------------
// Flow collections (`{}` / `[]`)
// ---------------------------------------------------------------------

///|
/// A position inside a flow collection: the line and column
/// of the next character to read. Flow collections may span
/// lines, so the cursor walks the parser's lines.
priv struct YamlFlowPos {
  mut line : Int32
  mut col : Int32
}

///|
/// A parsed flow collection and the position just past its
/// closing bracket, so the caller can check what follows on
/// that line.
priv struct YamlFlowResult {
  value : JsonValue
  end_line : Int32
  end_col : Int32
}

///|
/// Parse a flow collection starting at `start` in
/// `self.lines[line]` (`{` or `[`). Returns the value and
/// the position just past the closing bracket.
fn YamlParser::parse_flow(
  self : YamlParser,
  line : Int32,
  start : Int32,
  depth : Int32,
) -> YamlFlowResult raise {
  if depth > yaml_max_depth {
    yaml_fail_at(line, start + 1, "nesting too deep (over 100 levels)")
  }
  let pos = YamlFlowPos::{ line, col: start, }
  let value = self.flow_value(pos, depth)
  YamlFlowResult::{ value, end_line: pos.line, end_col: pos.col, }
}

///|
/// Skip whitespace, line breaks and comments inside a flow
/// collection, leaving `pos` at the next significant
/// character. A document marker line inside a flow
/// collection is an error.
fn YamlParser::flow_skip_ws(self : YamlParser, pos : YamlFlowPos) -> Unit raise {
  while pos.line < self.lines.length() {
    let chars = self.lines[pos.line]
    if pos.col >= chars.length() {
      pos.line += 1
      pos.col = 0
      continue
    }
    let c = chars[pos.col]
    if c == ' ' || c == '\t' {
      pos.col += 1
    } else if c == '#' {
      pos.col = chars.length()
    } else {
      if pos.col == 0 && self.is_doc_marker(pos.line) {
        yaml_fail_at(
          pos.line,
          1,
          "unexpected document marker in flow collection",
        )
      }
      return
    }
  }
}

///|
/// Parse one flow value at `pos`: a nested flow collection, a
/// quoted scalar, an anchor or alias, or a plain scalar.
fn YamlParser::flow_value(
  self : YamlParser,
  pos : YamlFlowPos,
  depth : Int32,
) -> JsonValue raise {
  if depth > yaml_max_depth {
    yaml_fail_at(pos.line, pos.col + 1, "nesting too deep (over 100 levels)")
  }
  self.flow_skip_ws(pos)
  if pos.line >= self.lines.length() {
    yaml_fail_at(pos.line - 1, 1, "unexpected end of input in flow collection")
  }
  let chars = self.lines[pos.line]
  let c = chars[pos.col]
  match c {
    '{' => {
      pos.col += 1
      self.flow_mapping(pos, depth)
    }
    '[' => {
      pos.col += 1
      self.flow_sequence(pos, depth)
    }
    '\'' | '"' => {
      let q = yaml_parse_quoted(chars, pos.line, pos.col)
      pos.col = q.end
      JsonValue::String(q.text)
    }
    '&' => {
      let (name, after) = yaml_parse_anchor(chars, pos.line, pos.col)
      pos.col = after
      let mut j = pos.col
      while j < chars.length() && is_blank_char(chars[j]) {
        j += 1
      }
      if j < chars.length() && chars[j] == '*' {
        // An alias node cannot carry an anchor
        // (yaml-test-suite SR86).
        yaml_fail_at(pos.line, j + 1, "anchor on an alias is not allowed")
      }
      let value = self.flow_value(pos, depth)
      self.anchors[name] = value
      value
    }
    '-' => {
      // A lone '-' is not a plain scalar in flow context
      // (yaml-test-suite YJV2).
      let next = if pos.col + 1 < chars.length() {
        Some(chars[pos.col + 1])
      } else {
        None
      }
      let is_lone = match next {
        None => true
        Some(n) =>
          is_blank_char(n) ||
          n == ',' ||
          n == '}' ||
          n == ']' ||
          n == '[' ||
          n == '{' ||
          n == ':'
      }
      if is_lone {
        yaml_fail_at(pos.line, pos.col + 1, "unexpected '-' in flow collection")
      }
      yaml_resolve_plain(self.flow_plain(pos))
    }
    '*' => {
      let star_col = pos.col
      let (name, after) = yaml_parse_anchor(chars, pos.line, pos.col)
      pos.col = after
      match self.anchors.get(name) {
        Some(v) => yaml_clone_value(v)
        None =>
          yaml_fail_at(
            pos.line,
            star_col + 1,
            "undefined anchor '" + name + "'",
          )
      }
    }
    '!' =>
      yaml_fail_at(
        pos.line,
        pos.col + 1,
        "tags are not supported in this YAML subset",
      )
    '%' =>
      yaml_fail_at(
        pos.line,
        pos.col + 1,
        "directives are not supported in this YAML subset",
      )
    _ => yaml_resolve_plain(self.flow_plain(pos))
  }
}

///|
/// Parse a flow mapping after its opening `{` has been
/// consumed. Keys are plain or quoted scalars, taken as raw
/// text (the way block mapping keys stay strings); a missing
/// value is `Null`.
fn YamlParser::flow_mapping(
  self : YamlParser,
  pos : YamlFlowPos,
  depth : Int32,
) -> JsonValue raise {
  let table : Map[String, JsonValue] = Map([])
  self.flow_skip_ws(pos)
  if pos.line < self.lines.length() && self.lines[pos.line][pos.col] == '}' {
    pos.col += 1
    return JsonValue::Object(table)
  }
  let mut result : JsonValue = JsonValue::Null
  while true {
    let key = self.flow_key(pos)
    self.flow_skip_ws(pos)
    if pos.line >= self.lines.length() {
      yaml_fail_at(
        pos.line - 1,
        1,
        "unexpected end of input in flow collection",
      )
    }
    let chars = self.lines[pos.line]
    let value = if chars[pos.col] == ':' {
      pos.col += 1
      self.flow_skip_ws(pos)
      if pos.line >= self.lines.length() {
        yaml_fail_at(
          pos.line - 1,
          1,
          "unexpected end of input in flow collection",
        )
      }
      let c2 = self.lines[pos.line][pos.col]
      if c2 == ',' || c2 == '}' {
        JsonValue::Null
      } else {
        self.flow_value(pos, depth + 1)
      }
    } else if chars[pos.col] == ',' || chars[pos.col] == '}' {
      JsonValue::Null
    } else {
      yaml_fail_at(pos.line, pos.col + 1, "expected ':' in flow mapping")
    }
    table[key] = value
    self.flow_skip_ws(pos)
    if pos.line >= self.lines.length() {
      yaml_fail_at(
        pos.line - 1,
        1,
        "unexpected end of input in flow collection",
      )
    }
    let c3 = self.lines[pos.line][pos.col]
    if c3 == ',' {
      pos.col += 1
      self.flow_skip_ws(pos)
      if pos.line < self.lines.length() && self.lines[pos.line][pos.col] == '}' {
        // A trailing comma is allowed in YAML flow
        // collections (yaml-test-suite 87E4, L9U5).
        pos.col += 1
        result = JsonValue::Object(table)
        break
      }
      continue
    } else if c3 == '}' {
      pos.col += 1
      result = JsonValue::Object(table)
      break
    } else {
      yaml_fail_at(pos.line, pos.col + 1, "expected ',' or '}' in flow mapping")
    }
  }
  result
}

///|
/// Parse a flow sequence after its opening `[` has been
/// consumed. An empty entry is `Null`.
fn YamlParser::flow_sequence(
  self : YamlParser,
  pos : YamlFlowPos,
  depth : Int32,
) -> JsonValue raise {
  let items = []
  self.flow_skip_ws(pos)
  if pos.line < self.lines.length() && self.lines[pos.line][pos.col] == ']' {
    pos.col += 1
    return JsonValue::Array(items)
  }
  let mut result : JsonValue = JsonValue::Null
  while true {
    let item = self.flow_value(pos, depth + 1)
    self.flow_skip_ws(pos)
    if pos.line >= self.lines.length() {
      yaml_fail_at(
        pos.line - 1,
        1,
        "unexpected end of input in flow collection",
      )
    }
    let chars = self.lines[pos.line]
    if chars[pos.col] == ':' {
      // A single-pair implicit mapping in a flow sequence:
      // `[key: value]` is a sequence holding one mapping
      // (yaml-test-suite 87E4, L9U5).
      let key = match item {
        String(s) => s
        _ =>
          yaml_fail_at(
            pos.line,
            pos.col + 1,
            "complex keys are not supported in this YAML subset",
          )
      }
      pos.col += 1
      self.flow_skip_ws(pos)
      if pos.line >= self.lines.length() {
        yaml_fail_at(
          pos.line - 1,
          1,
          "unexpected end of input in flow collection",
        )
      }
      let c2 = self.lines[pos.line][pos.col]
      let value = if c2 == ',' || c2 == ']' {
        JsonValue::Null
      } else {
        self.flow_value(pos, depth + 1)
      }
      items.push(JsonValue::Object(Map([(key, value)])))
    } else {
      items.push(item)
    }
    self.flow_skip_ws(pos)
    if pos.line >= self.lines.length() {
      yaml_fail_at(
        pos.line - 1,
        1,
        "unexpected end of input in flow collection",
      )
    }
    let c = self.lines[pos.line][pos.col]
    if c == ',' {
      pos.col += 1
      self.flow_skip_ws(pos)
      if pos.line < self.lines.length() && self.lines[pos.line][pos.col] == ']' {
        // A trailing comma is allowed in YAML flow
        // collections (yaml-test-suite 87E4, L9U5).
        pos.col += 1
        result = JsonValue::Array(items)
        break
      }
      continue
    } else if c == ']' {
      pos.col += 1
      result = JsonValue::Array(items)
      break
    } else {
      yaml_fail_at(
        pos.line,
        pos.col + 1,
        "expected ',' or ']' in flow sequence",
      )
    }
  }
  result
}

///|
/// Parse a flow mapping key at `pos`: a quoted scalar, or a
/// plain scalar as raw text. An anchor prefix on a key is
/// dropped (keys cannot be aliased in the JSON model); an
/// alias or an explicit `?` key is an error.
fn YamlParser::flow_key(self : YamlParser, pos : YamlFlowPos) -> String raise {
  self.flow_skip_ws(pos)
  if pos.line >= self.lines.length() {
    yaml_fail_at(pos.line - 1, 1, "unexpected end of input in flow collection")
  }
  let chars = self.lines[pos.line]
  let c = chars[pos.col]
  if c == '\'' || c == '"' {
    let q = yaml_parse_quoted(chars, pos.line, pos.col)
    pos.col = q.end
    q.text
  } else if c == '*' {
    yaml_fail_at(
      pos.line,
      pos.col + 1,
      "aliases cannot be mapping keys in this YAML subset",
    )
  } else if c == '?' &&
    (pos.col + 1 >= chars.length() || is_blank_char(chars[pos.col + 1])) {
    yaml_fail_at(
      pos.line,
      pos.col + 1,
      "explicit keys are not supported in this YAML subset",
    )
  } else {
    let start = yaml_skip_anchor_prefix(chars, pos.col)
    pos.col = start
    self.flow_plain(pos)
  }
}

///|
/// Read a plain scalar in a flow collection, starting at
/// `pos`. The scalar ends at `,`, `}`, `]` (not consumed),
/// at a `:` followed by whitespace / `,` / `}` / `]` / the
/// end of the line (not consumed), or at the end of the
/// input. Line breaks and comments inside the scalar fold to
/// a single space, the way a plain scalar wraps in YAML. The
/// raw text is returned (callers resolve it, or use it as a
/// mapping key). A plain scalar cannot contain flow
/// indicators, so `[` and `{` end it too.
fn YamlParser::flow_plain(self : YamlParser, pos : YamlFlowPos) -> String raise {
  let out = []
  let mut pending_space = false
  let mut started = false
  while pos.line < self.lines.length() {
    let chars = self.lines[pos.line]
    while pos.col < chars.length() {
      let c = chars[pos.col]
      if c == ',' || c == '}' || c == ']' || c == '[' || c == '{' {
        return chars_to_string(out)
      }
      if c == ':' {
        let is_sep = if pos.col + 1 >= chars.length() {
          true
        } else {
          let n = chars[pos.col + 1]
          is_blank_char(n) || n == ',' || n == '}' || n == ']'
        }
        if is_sep {
          return chars_to_string(out)
        }
        if pending_space && started {
          out.push(' ')
          pending_space = false
        }
        out.push(c)
        started = true
        pos.col += 1
        continue
      }
      if c == '#' && pending_space {
        // A comment: skip to the end of the line; it folds to
        // a space like a line break.
        pos.col = chars.length()
        break
      }
      if is_blank_char(c) {
        pending_space = true
        pos.col += 1
        continue
      }
      if pending_space && started {
        out.push(' ')
        pending_space = false
      }
      out.push(c)
      started = true
      pos.col += 1
    }
    // End of the line: fold the line break to a space and
    // continue on the next line.
    if pos.line + 1 >= self.lines.length() {
      return chars_to_string(out)
    }
    pending_space = true
    pos.line += 1
    pos.col = 0
    while pos.line < self.lines.length() &&
          yaml_is_blank_line(self.lines[pos.line]) {
      pos.line += 1
    }
    if pos.line >= self.lines.length() {
      return chars_to_string(out)
    }
    if self.is_doc_marker(pos.line) {
      yaml_fail_at(pos.line, 1, "unexpected document marker in flow collection")
    }
  }
  chars_to_string(out)
}
