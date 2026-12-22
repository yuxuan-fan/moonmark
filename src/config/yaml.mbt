///|
/// YAML 1.2 parser — the fourth module of moonmark, next to the
/// CommonMark parser, the TOML parser and the JSON parser. The
/// delivery goal is full YAML 1.2 standard compatibility,
/// verified against the yaml-test-suite (283 cases embedded
/// verbatim so far, all passing; coverage keeps expanding
/// toward the full suite). Implemented: block and flow
/// collections, block scalars, anchors and aliases, explicit
/// `?` keys (including complex keys and aliases as keys),
/// multi-line plain and quoted scalars with flow folding,
/// multi-document streams, `%YAML` / `%TAG` / reserved
/// directives, tag-handle resolution (primary `!`, secondary
/// `!!`, named `!e!` handles, verbatim `!<...>` tags),
/// core-schema tags (`!!str` / `!!int` / `!!bool` / `!!null` /
/// `!!float` / `!!seq` / `!!map`), the YAML type tags
/// `!!binary` / `!!timestamp` / `!!set` / `!!omap` / `!!pairs`,
/// and local or custom tags (accepted; the tag is resolved
/// against the document's `%TAG` handles, and since
/// `JsonValue` has no tag slot the node value is kept as
/// parsed). An undefined named tag handle is an error, as the
/// spec requires.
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
/// Consume `%` directive lines at the start of a document
/// (yaml-test-suite 27NA, 2LFX). Returns true when at least
/// one directive line was seen. `%YAML 1.2` and `%YAML 1.1`
/// are accepted (the suite accepts 1.1, MUS6); any other
/// `%YAML` version is an error (a 1.3 directive is an error
/// in the suite, tag `1.3-err`); a second `%YAML` directive
/// is an error (SF5V). `%TAG handle prefix` declares a tag
/// handle for this document (YAML 1.2 section 6.8.2): the
/// handle is `!`, `!!` or `!word!`, the prefix is a URI
/// prefix; declaring the same handle twice in one document
/// is an error. Any other `%NAME` is a reserved directive
/// and is ignored, as the spec requires. Blank and comment
/// lines between directives are skipped.
fn yaml_skip_directives(parser : YamlParser) -> Bool raise {
  let mut saw = false
  let mut saw_yaml = false
  while parser.pos < parser.lines.length() {
    let chars = parser.lines[parser.pos]
    if chars.length() == 0 || chars[0] != '%' {
      break
    }
    saw = true
    let mut i = 1
    while i < chars.length() && !@internal.is_blank_char(chars[i]) {
      i += 1
    }
    let name = @internal.chars_to_string(@internal.sub_chars(chars, 1, i))
    if name == "YAML" {
      // A second `%YAML` directive is an error
      // (yaml-test-suite SF5V).
      if saw_yaml {
        yaml_fail_at(parser.pos, 1, "duplicate %YAML directive")
      }
      saw_yaml = true
      while i < chars.length() && @internal.is_blank_char(chars[i]) {
        i += 1
      }
      let vstart = i
      while i < chars.length() &&
            !@internal.is_blank_char(chars[i]) &&
            chars[i] != '#' {
        i += 1
      }
      let version = @internal.chars_to_string(
        @internal.sub_chars(chars, vstart, i),
      )
      // `%YAML 1.1` is accepted (yaml-test-suite MUS6: the
      // suite accepts 1.1 and 1.2); any other version is an
      // error (a 1.3 directive is an error in the suite,
      // tag `1.3-err`).
      if version != "1.2" && version != "1.1" {
        yaml_fail_at(
          parser.pos,
          vstart + 1,
          "unsupported YAML version '" + version + "'",
        )
      }
      // A comment after the version must be separated from
      // it by whitespace: a `#` glued to the version is an
      // error (yaml-test-suite MUS6: `%YAML 1.1#...`).
      let had_blank = i < chars.length() && @internal.is_blank_char(chars[i])
      while i < chars.length() && @internal.is_blank_char(chars[i]) {
        i += 1
      }
      if i < chars.length() && chars[i] == '#' && !had_blank {
        yaml_fail_at(
          parser.pos,
          i + 1,
          "comment must be preceded by whitespace",
        )
      }
      if i < chars.length() && chars[i] != '#' {
        yaml_fail_at(
          parser.pos,
          i + 1,
          "unexpected content after %YAML directive",
        )
      }
    } else if name == "TAG" {
      yaml_parse_tag_directive(parser, chars, i)
    }
    // Any other %NAME is a reserved directive: ignored.
    parser.pos += 1
    parser.skip_blank()
  }
  saw
}

///|
/// True when `c` may appear in a named tag handle's word
/// (`!word!`): the spec's ns-word-char (letters, digits,
/// `-`).
fn yaml_is_handle_char(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') ||
  (c >= 'A' && c <= 'Z') ||
  (c >= '0' && c <= '9') ||
  c == '-'
}

///|
/// Parse the rest of a `%TAG` directive line: `handle prefix`
/// starting at index `start` in `chars` (just past `%TAG`).
/// The handle is the primary `!`, the secondary `!!`, or a
/// named `!word!`; the prefix is a URI prefix read up to the
/// next blank or comment. The declaration is recorded in the
/// parser's per-document handle table; declaring the same
/// handle twice in one document is an error (YAML 1.2
/// section 6.8.2).
fn yaml_parse_tag_directive(
  parser : YamlParser,
  chars : Array[Char],
  start : Int32,
) -> Unit raise {
  let line = parser.pos
  let mut i = start
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  let hstart = i
  while i < chars.length() && !@internal.is_blank_char(chars[i]) {
    i += 1
  }
  let handle = @internal.chars_to_string(@internal.sub_chars(chars, hstart, i))
  let hchars = handle.to_array()
  let valid_handle = handle == "!" ||
    handle == "!!" ||
    (
      hchars.length() >= 3 &&
      hchars[0] == '!' &&
      hchars[hchars.length() - 1] == '!' &&
      ({
        let mut ok = true
        let mut k = 1
        while k < hchars.length() - 1 {
          if !yaml_is_handle_char(hchars[k]) {
            ok = false
          }
          k += 1
        }
        ok
      })
    )
  if !valid_handle {
    yaml_fail_at(line, hstart + 1, "invalid tag handle '" + handle + "'")
  }
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  let pstart = i
  while i < chars.length() &&
        !@internal.is_blank_char(chars[i]) &&
        chars[i] != '#' {
    i += 1
  }
  let prefix = @internal.chars_to_string(@internal.sub_chars(chars, pstart, i))
  if prefix.length() == 0 {
    yaml_fail_at(line, pstart + 1, "%TAG directive is missing its prefix")
  }
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  if i < chars.length() && chars[i] != '#' {
    yaml_fail_at(line, i + 1, "unexpected content after %TAG directive")
  }
  if parser.tag_handles.get(handle) is Some(_) {
    yaml_fail_at(line, hstart + 1, "duplicate %TAG handle '" + handle + "'")
  }
  parser.tag_handles[handle] = prefix
}

///|
/// Parse `input` as a YAML document stream. Returns the
/// documents in order, or `Err(message)` for the first error.
/// An empty stream parses as an empty list. Each document may
/// start with `---` (optionally followed by content on the
/// same line) and end with `...`; documents without markers
/// are separated by `---` lines. A document's root node may
/// be indented: `parse_block` detects the indent
/// (yaml-test-suite 93JH). Anchors do not carry across
/// documents: each document starts with an empty anchor table.
/// A document may also start with `%` directive lines, which
/// must be followed by a `---` marker (see
/// `yaml_skip_directives`); directive lines may also follow a
/// `...` end marker (yaml-test-suite 6ZKB, spec example 9.6).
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
      parser.tag_handles = Map([])
      if yaml_skip_directives(parser) {
        // Directives must be followed by a `---` marker.
        parser.skip_blank()
        if parser.pos >= parser.lines.length() {
          yaml_fail_at(
            parser.pos - 1,
            1,
            "directives must be followed by a document marker",
          )
        }
        let dchars = parser.lines[parser.pos]
        if !parser.is_doc_marker(parser.pos) || yaml_is_end_marker(dchars) {
          yaml_fail_at(
            parser.pos,
            1,
            "directives must be followed by a document marker",
          )
        }
      }
      if parser.is_doc_marker(parser.pos) {
        let chars = parser.lines[parser.pos]
        let rest = yaml_marker_rest(chars)
        if yaml_is_end_marker(chars) {
          // A `...` here ends the current document, which
          // may be empty: a lone `...` is an empty stream
          // (yaml-test-suite QT73), and a `...` after a
          // previous document's `...` ends an empty
          // comment-only document (yaml-test-suite M7A3,
          // spec example 9.3). Either way it contributes
          // no document and the loop continues.
          parser.pos += 1
          continue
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
            docs.push(parser.parse_block(0, -1))
          }
        } else {
          // Content on the same line as `---`: rewrite the line
          // to just the content and parse it as the document.
          // A block mapping cannot start after node properties
          // on the `---` line (yaml-test-suite CXX2:
          // `--- &anchor a: b` is an error): the key is not at
          // the start of a line, so no block mapping starts
          // there. A bare `--- key: value` is fine, and so is
          // `--- &anchor` with the mapping on a later line.
          let content = @internal.sub_chars(chars, rest, chars.length())
          let (_ctag, _canchor, cafter) = yaml_parse_node_properties(
            content,
            parser.pos,
            0,
            false,
            parser.tag_handles,
          )
          if cafter > 0 {
            let mut j = cafter
            while j < content.length() && @internal.is_blank_char(content[j]) {
              j += 1
            }
            if j < content.length() && yaml_starts_mapping_entry(content, j) {
              yaml_fail_at(
                parser.pos,
                rest + j + 1,
                "mapping cannot start after node properties on the document start line",
              )
            }
          }
          parser.lines[parser.pos] = content
          docs.push(parser.parse_block(0, -1))
        }
      } else {
        docs.push(parser.parse_block(0, -1))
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
            // What follows the end marker starts the next
            // document: a directive line (yaml-test-suite
            // 6ZKB, spec example 9.6), a `---` document, or
            // a bare document (yaml-test-suite 7Z25). The
            // next loop iteration handles all three.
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
  // Tag handles declared by this document's `%TAG` directives
  // (`!` / `!!` / `!e!` -> prefix). Reset at the start of
  // every document in a stream: handles do not carry across
  // documents (yaml-test-suite QLJ7).
  mut tag_handles : Map[String, String]
  // True when the input ends with a line break: the line
  // splitter drops a trailing empty line, so without this a
  // trailing blank line with a final newline looks the same
  // as one without (yaml-test-suite JEF9: a trailing
  // spaces-only line counts for keep chomping only when it
  // is terminated by a line break).
  ends_with_newline : Bool
  // Indent of the block enclosing the flow collection being
  // parsed (-1 at the document root): flow continuation
  // lines must be more indented than this (yaml-test-suite
  // 9C9N, VJP3). Set by `parse_flow`.
  mut flow_block_indent : Int32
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
/// A quoted scalar read across lines: `text` is the decoded
/// content, `end_line` / `end_col` is the position just past
/// the closing quote (for the caller to check what follows).
priv struct YamlQuotedMulti {
  text : String
  end_line : Int32
  end_col : Int32
}

///|
/// A plain scalar read across lines: `text` is the folded
/// content, `end_line` / `end_col` is the position where the
/// scalar stopped on its first line (the `:` separator for a
/// key, a `#` comment, or the end of the line).
priv struct YamlPlainMulti {
  text : String
  end_line : Int32
  end_col : Int32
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
        cur = @internal.sub_chars(cur, 0, cur.length() - 1)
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
      cur = @internal.sub_chars(cur, 0, cur.length() - 1)
    }
    lines.push(cur)
  }
  let ends_with_newline = raw.length() > start && raw[raw.length() - 1] == '\n'
  YamlParser::{
    lines,
    pos: 0,
    anchors: Map([]),
    tag_handles: Map([]),
    ends_with_newline,
    flow_block_indent: -1,
  }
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
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  if i + 3 > chars.length() {
    return false
  }
  let is_marker = (
      chars[i] == '-' && chars[i + 1] == '-' && chars[i + 2] == '-'
    ) ||
    (chars[i] == '.' && chars[i + 1] == '.' && chars[i + 2] == '.')
  is_marker &&
  (
    i + 3 == chars.length() ||
    @internal.is_blank_char(chars[i + 3]) ||
    yaml_is_value_start(chars[i + 3])
  )
}

///|
/// True when the line at `indent` starts a block sequence item:
/// a `-` followed by whitespace or the end of the line.
fn YamlParser::is_seq_item(
  self : YamlParser,
  line : Int32,
  indent : Int32,
) -> Bool {
  yaml_is_seq_dash(self.lines[line], indent)
}

///|
/// True when the line at `start` begins an explicit key
/// entry: a `?` followed by whitespace or the end of the
/// line. A `?` glued to the next word (`?foo`) is a plain
/// scalar, not an explicit key (yaml-test-suite 652Z). A
/// tab after `?` is an error, not a separator
/// (yaml-test-suite Y79Y:6/8).
fn yaml_starts_explicit_entry(chars : Array[Char], start : Int32) -> Bool {
  start < chars.length() &&
  chars[start] == '?' &&
  (
    start + 1 == chars.length() ||
    chars[start + 1] == ' ' ||
    chars[start + 1] == '\n' ||
    yaml_is_value_start(chars[start + 1])
  )
}

///|
/// Parse the block starting at the current line: a block
/// sequence, a block mapping, or a bare scalar (a scalar
/// document, or a scalar nested under a key). `fold_indent`
/// is the indent of the enclosing block (-1 for a document
/// root): continuation lines of a multi-line scalar in this
/// block must be more indented than it.
fn YamlParser::parse_block(
  self : YamlParser,
  depth : Int32,
  fold_indent : Int32,
) -> JsonValue raise {
  if depth > yaml_max_depth {
    yaml_fail_at(self.pos, 1, "nesting too deep (over 100 levels)")
  }
  self.skip_blank()
  if self.pos >= self.lines.length() {
    return JsonValue::Null
  }
  if depth == 0 {
    // A tab in the leading separation before a flow collection
    // at the document root is allowed (yaml-test-suite Q5MG):
    // the tab is separation whitespace, not indentation. Strip
    // the leading blanks from the line so the tab check in
    // `indent_of` below sees the collection at column 0. Any
    // other leading whitespace is still an indentation error.
    let chars = self.lines[self.pos]
    let mut i = 0
    while i < chars.length() && @internal.is_blank_char(chars[i]) {
      i += 1
    }
    if i < chars.length() &&
      (chars[i] == '{' || chars[i] == '[') &&
      yaml_first_tab_col(chars) >= 0 &&
      yaml_first_tab_col(chars) < i {
      self.lines[self.pos] = @internal.sub_chars(chars, i, chars.length())
    }
  }
  let indent = self.indent_of(self.pos)
  yaml_check_explicit_tab(self.lines[self.pos], self.pos, indent)
  if self.is_seq_item(self.pos, indent) {
    self.parse_sequence(indent, depth)
  } else if (
      yaml_starts_mapping_entry(self.lines[self.pos], indent) ||
      yaml_starts_explicit_entry(self.lines[self.pos], indent)
    ) &&
    (
      !yaml_starts_flow(self.lines[self.pos], indent) ||
      yaml_starts_flow_key(self.lines[self.pos], indent)
    ) {
    self.parse_mapping(indent, depth, None)
  } else {
    let chars = self.lines[self.pos]
    let line_no = self.pos
    self.pos += 1
    // The parent indent for a block scalar's content is the
    // enclosing block's indent (`fold_indent`, -1 for a
    // document root), not the node's own line indent: a
    // document-level `--- |` may have content at indent 0
    // (yaml-test-suite W4TN, spec example 9.5), and a `|`
    // on its own following line may have content at its own
    // indent. The other call sites already pass the
    // enclosing indent here.
    self.parse_value(
      chars, line_no, indent, fold_indent, fold_indent, depth, false, true,
    )
  }
}

///|
/// True when `c` can start a node value directly after a
/// `:` or `-` indicator (no separation space needed): a tag,
/// an anchor, an alias, a flow collection, a quoted scalar,
/// or a block scalar. A plain scalar character after `:` or
/// `-` does not start a new node (so `a:1` and `-foo` stay
/// plain scalars).
fn yaml_is_value_start(c : Char) -> Bool {
  c == '!' ||
  c == '&' ||
  c == '*' ||
  c == '{' ||
  c == '[' ||
  c == '\'' ||
  c == '"' ||
  c == '|' ||
  c == '>'
}

///|
/// True when `chars[j]` is a `:` mapping separator: a `:`
/// followed by whitespace, the end of the line, or a node
/// value start (see `yaml_is_value_start`). This is how
/// `c:!!int 42` and `:!!int 47` are mapping entries
/// (yaml-test-suite L544, L1966), while `a:1` stays a plain
/// scalar.
fn yaml_is_colon_sep(chars : Array[Char], j : Int32) -> Bool {
  chars[j] == ':' &&
  (
    j + 1 == chars.length() ||
    @internal.is_blank_char(chars[j + 1]) ||
    yaml_is_value_start(chars[j + 1])
  )
}

///|
/// True when `chars[col]` starts a block sequence item: a
/// `-` followed by whitespace, the end of the line, or a node
/// value start (see `yaml_is_value_start`). This is how
/// `-!!str a` and `-&anchor b` are sequence items
/// (yaml-test-suite 2AUY, SY6V), while `-foo` stays a plain
/// scalar.
fn yaml_is_seq_dash(chars : Array[Char], col : Int32) -> Bool {
  col < chars.length() &&
  chars[col] == '-' &&
  (
    col + 1 == chars.length() ||
    @internal.is_blank_char(chars[col + 1]) ||
    yaml_is_value_start(chars[col + 1])
  )
}

///|
/// Fail when the line at `indent` starts an explicit key with
/// a tab after the `?` (yaml-test-suite Y79Y:6/8): a tab is
/// not valid separation after `?`.
fn yaml_check_explicit_tab(
  chars : Array[Char],
  line : Int32,
  indent : Int32,
) -> Unit raise {
  if indent < chars.length() &&
    chars[indent] == '?' &&
    indent + 1 < chars.length() &&
    chars[indent + 1] == '\t' {
    yaml_fail_at(line, indent + 2, "tab character after '?'")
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
/// True when the line at `start` begins a flow collection
/// that is an implicit mapping key: the collection closes
/// on this line and a `:` separator follows it
/// (yaml-test-suite LX3P `[flow]: block`, Q9WF
/// `{ first: Sammy, last: Sosa }: ...`). A flow collection
/// spanning lines is not detected here.
fn yaml_starts_flow_key(chars : Array[Char], start : Int32) -> Bool {
  if !yaml_starts_flow(chars, start) {
    return false
  }
  let mut depth = 0
  let mut i = start
  let mut quote : Char = '\u{0}'
  while i < chars.length() {
    let c = chars[i]
    if quote != '\u{0}' {
      if quote == '"' && c == '\\' {
        i += 1
      } else if c == quote {
        if quote == '\'' && i + 1 < chars.length() && chars[i + 1] == '\'' {
          i += 1
        } else {
          quote = '\u{0}'
        }
      }
    } else if c == '\'' || c == '"' {
      quote = c
    } else if c == '[' || c == '{' {
      depth += 1
    } else if c == ']' || c == '}' {
      depth -= 1
      if depth == 0 {
        let mut j = i + 1
        while j < chars.length() && @internal.is_blank_char(chars[j]) {
          j += 1
        }
        return j < chars.length() && yaml_is_colon_sep(chars, j)
      }
      if depth < 0 {
        return false
      }
    } else if c == '#' && i > start && @internal.is_blank_char(chars[i - 1]) {
      return false
    }
    i += 1
  }
  false
}

///|
/// Parse a block mapping at `indent`. When `first` holds an
/// entry, it is the mapping's first entry taken from a sequence
/// item line (`- key: value`); the remaining entries come from
/// the following lines at the same indent. Entries are implicit
/// (`key: value`, via `yaml_parse_entry`) or explicit (`? key`
/// on one line and `:` on another, via
/// `parse_explicit_entry`).
fn YamlParser::parse_mapping(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
  first : YamlKeyValue?,
) -> JsonValue raise {
  let table : Map[String, JsonValue] = Map([])
  let mut pending = first
  while true {
    match pending {
      Some(e) => {
        pending = None
        self.parse_mapping_entry_value(table, e, indent, depth)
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
        if yaml_starts_flow(self.lines[self.pos], indent) &&
          !yaml_starts_flow_key(self.lines[self.pos], indent) {
          // A flow collection that is not an implicit key
          // cannot be a block mapping entry; leave it for
          // the caller, which reports unexpected content
          // after the document.
          break
        }
        if self.is_seq_item(self.pos, indent) {
          break
        }
        let chars = self.lines[self.pos]
        yaml_check_explicit_tab(chars, self.pos, indent)
        if yaml_starts_explicit_entry(chars, indent) {
          let (key, value) = self.parse_explicit_entry(indent, depth)
          table[key] = value
        } else {
          // An implicit entry; `yaml_parse_entry` reports a
          // missing `:` (a bare scalar line at this indent is
          // a malformed entry, not the end of the mapping).
          let e = self.yaml_parse_entry(chars, self.pos, indent, depth)
          self.parse_mapping_entry_value(table, e, indent, depth)
        }
      }
    }
  }
  JsonValue::Object(table)
}

///|
/// Parse the value of one implicit mapping entry `e` (a key
/// with an optional value on its own line) and store it in
/// `table`. When the entry has no value on its line, the value
/// is a nested block on the following lines, an indentless
/// sequence at `indent`, or null.
fn YamlParser::parse_mapping_entry_value(
  self : YamlParser,
  table : Map[String, JsonValue],
  e : YamlKeyValue,
  indent : Int32,
  depth : Int32,
) -> Unit raise {
  if e.has_value {
    let value = self.parse_value(
      self.lines[e.line],
      e.line,
      e.value_col,
      indent,
      indent,
      depth,
      false,
      true,
    )
    table[e.key] = value
  } else {
    // No value on the entry's own line: a nested block on the
    // following lines, an indentless sequence, a tagged or
    // anchored node at this indent, or null.
    table[e.key] = self.parse_following_node(indent, depth, true)
  }
}

///|
/// The column just past the `:` when the current line is a
/// `:` line at `indent` (a `:` followed by whitespace or the
/// end of the line), or None when it is not. Used to find the
/// value line of an explicit `?` key entry.
fn YamlParser::colon_line_col(self : YamlParser, indent : Int32) -> Int32? {
  if self.pos >= self.lines.length() {
    return None
  }
  let chars = self.lines[self.pos]
  let ind = yaml_block_indent(chars)
  if ind != indent {
    return None
  }
  if ind < chars.length() && yaml_is_colon_sep(chars, ind) {
    Some(ind + 1)
  } else {
    None
  }
}

///|
/// True when the next non-blank line after `line` is a `:`
/// line at `indent`. Used to tell a compact mapping
/// explicit key (`? earth: blue` + `: moon: white`,
/// yaml-test-suite V9D5) from a plain explicit key with a
/// stray `:` (`? a: 1`, an error).
fn YamlParser::peek_colon_line_after(
  self : YamlParser,
  line : Int32,
  indent : Int32,
) -> Bool {
  let mut p = line + 1
  while p < self.lines.length() && self.is_blank_or_comment(p) {
    p += 1
  }
  if p >= self.lines.length() {
    return false
  }
  let chars = self.lines[p]
  let ind = yaml_block_indent(chars)
  ind == indent && ind < chars.length() && yaml_is_colon_sep(chars, ind)
}

///|
/// Parse the value of an explicit `?` key entry whose `:` line
/// is the current line (`self.pos`), at `indent`: the value on
/// the `:` line itself, or a nested block on the following
/// lines, an indentless sequence at `indent`, or null.
/// Advances `self.pos` past the value.
fn YamlParser::parse_explicit_value(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
) -> JsonValue raise {
  let chars = self.lines[self.pos]
  // A tab after the `:` is an error, except before a block
  // scalar (yaml-test-suite Y79Y:7/9, J3BT).
  if indent + 1 < chars.length() && chars[indent + 1] == '\t' {
    let mut w = indent + 1
    while w < chars.length() && @internal.is_blank_char(chars[w]) {
      w += 1
    }
    if w < chars.length() &&
      chars[w] != '#' &&
      chars[w] != '|' &&
      chars[w] != '>' {
      yaml_fail_at(self.pos, indent + 2, "tab character after ':'")
    }
  }
  let mut i = indent + 1
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  if i < chars.length() && chars[i] != '#' {
    let line_no = self.pos
    if yaml_starts_mapping_entry(chars, i) && !yaml_starts_flow(chars, i) {
      // A compact mapping as the explicit value
      // (yaml-test-suite V9D5: `: moon: white`).
      let entry = self.yaml_parse_entry(chars, line_no, i, depth + 1)
      self.parse_mapping(i, depth + 1, Some(entry))
    } else {
      self.pos += 1
      self.parse_value(chars, line_no, i, indent, indent, depth, true, true)
    }
  } else {
    self.pos += 1
    self.parse_following_node(indent, depth, true)
  }
}

///|
/// Parse one explicit `?` key entry at `indent`. The current
/// line (`self.pos`) starts with `?` followed by whitespace or
/// the end of the line. The key is on the `?` line (a flow
/// collection, a quoted scalar, an alias, or a plain scalar —
/// a `:` after a plain key on the same line is an error) or a
/// block node on the following more-indented lines. The value
/// follows on a `:` line at the same indent, or is null when
/// there is no `:` line. A tag and/or anchor may prefix the
/// key; the anchor is registered, the tag is validated but
/// does not change the key string. Returns the key string and
/// the value. Advances `self.pos` past the entry.
fn YamlParser::parse_explicit_entry(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
) -> (String, JsonValue) raise {
  let qline = self.pos
  let chars = self.lines[qline]
  let mut i = indent + 1
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  self.pos += 1
  if i >= chars.length() || chars[i] == '#' {
    // No key on the `?` line: the key is a block node on the
    // following lines, or null when there is none.
    self.skip_blank()
    if self.pos >= self.lines.length() || self.is_doc_marker(self.pos) {
      return ("null", JsonValue::Null)
    }
    let kind = self.indent_of(self.pos)
    if kind < indent || (kind == indent && !self.is_seq_item(self.pos, indent)) {
      return ("null", JsonValue::Null)
    }
    // A sequence at the `?` indent is the key
    // (yaml-test-suite 6PBE: zero-indented sequences in
    // explicit mapping keys); a more-indented block node
    // is the key otherwise.
    let key_value = self.parse_block(depth + 1, indent)
    let key = yaml_key_string(key_value)
    return match self.colon_line_col(indent) {
      Some(_) => (key, self.parse_explicit_value(indent, depth))
      None => (key, JsonValue::Null)
    }
  }
  // A key on the `?` line, possibly with a tag/anchor prefix.
  let (tag, anchor, rest) = yaml_parse_node_properties(
    chars,
    qline,
    i,
    false,
    self.tag_handles,
  )
  let mut j = rest
  while j < chars.length() && @internal.is_blank_char(chars[j]) {
    j += 1
  }
  if j >= chars.length() || chars[j] == '#' {
    // A tag/anchor alone on the `?` line: the key is a block
    // node on the following lines.
    self.skip_blank()
    if self.pos >= self.lines.length() || self.is_doc_marker(self.pos) {
      return ("null", JsonValue::Null)
    }
    let kind = self.indent_of(self.pos)
    if kind <= indent {
      return ("null", JsonValue::Null)
    }
    let node = self.parse_block(depth + 1, indent)
    let node = yaml_apply_tag_to_node(tag, node, qline)
    match anchor {
      Some(name) => self.anchors[name] = node
      None => ()
    }
    let key = yaml_key_string(node)
    return match self.colon_line_col(indent) {
      Some(_) => (key, self.parse_explicit_value(indent, depth))
      None => (key, JsonValue::Null)
    }
  }
  // The key node on the `?` line. `end_line` / `end_col` is
  // where the key ended; `is_plain` marks a plain scalar key,
  // for which a `:` on the same line is an error.
  let (key_value, end_line, end_col, is_plain) : (JsonValue, Int32, Int32, Bool) = if chars[j] ==
    '\'' ||
    chars[j] == '"' {
    // A quoted key may span lines.
    let q = self.parse_quoted_block(chars, qline, j, indent)
    (JsonValue::String(q.text), q.end_line, q.end_col, false)
  } else if chars[j] == '*' {
    if tag != "" {
      yaml_fail_at(qline, j + 1, "tags cannot be applied to an alias")
    }
    match anchor {
      Some(_) => yaml_fail_at(qline, j + 1, "anchor on an alias is not allowed")
      None => ()
    }
    let (name, after) = yaml_parse_anchor(chars, qline, j)
    let v = match self.anchors.get(name) {
      Some(v) => yaml_clone_value(v)
      None => yaml_fail_at(qline, j + 1, "undefined anchor '" + name + "'")
    }
    (v, qline, after, false)
  } else if chars[j] == '{' || chars[j] == '[' {
    let r = self.parse_flow(qline, j, depth, indent)
    self.pos = r.end_line + 1
    (r.value, r.end_line, r.end_col, false)
  } else if chars[j] == '|' || chars[j] == '>' {
    // A block scalar as the explicit key (yaml-test-suite
    // 5WE3, spec example 8.17: `? |` then the key lines,
    // then a `:` line at this indent). `parse_block_scalar`
    // reads content from `self.pos`, already past the `?`
    // line, and leaves `self.pos` at the first line after
    // the scalar.
    let v = self.parse_block_scalar(qline, j, indent)
    (v, self.pos - 1, self.lines[self.pos - 1].length(), false)
  } else if yaml_is_seq_dash(chars, j) {
    // A compact sequence as the explicit key
    // (yaml-test-suite KK5P: `? - a` then a `:` line).
    // Continuation items must be more indented than the
    // `?` indent; the `:` line at that indent ends it.
    let v = self.parse_sequence_first(depth + 1, chars, qline, j, indent)
    (v, self.pos - 1, self.lines[self.pos - 1].length(), false)
  } else if yaml_starts_mapping_entry(chars, j) &&
    self.peek_colon_line_after(qline, indent) {
    // A compact mapping as the explicit key
    // (yaml-test-suite V9D5: `? earth: blue` then a
    // `: moon: white` line). Without the following `:`
    // line this stays the plain-key error below.
    let entry = self.yaml_parse_entry(chars, qline, j, depth + 1)
    let v = self.parse_mapping(j, depth + 1, Some(entry))
    (v, self.pos - 1, self.lines[self.pos - 1].length(), false)
  } else {
    let p = self.parse_plain_folded(chars, qline, j, indent)
    (yaml_resolve_plain(p.text), qline, p.end_col, true)
  }
  let key_value = yaml_apply_tag_to_node(tag, key_value, qline)
  match anchor {
    Some(name) => self.anchors[name] = key_value
    None => ()
  }
  let key = yaml_key_string(key_value)
  // A `:` after the key on its own line is the value
  // separator — except for a plain scalar key, where it is an
  // error (a plain key's `:` must be on a following line).
  let echars = self.lines[end_line]
  let mut k = end_col
  while k < echars.length() && @internal.is_blank_char(echars[k]) {
    k += 1
  }
  if k < echars.length() && echars[k] == ':' {
    if is_plain {
      yaml_fail_at(end_line, k + 1, "unexpected ':' after plain explicit key")
    }
    // A tab after the `:` is an error, except before a block
    // scalar (yaml-test-suite Y79Y:7/9, J3BT).
    let mut v = k + 1
    if v < echars.length() && echars[v] == '\t' {
      let mut w = v + 1
      while w < echars.length() && @internal.is_blank_char(echars[w]) {
        w += 1
      }
      if w >= echars.length() || (echars[w] != '|' && echars[w] != '>') {
        yaml_fail_at(end_line, v + 1, "tab character after ':'")
      }
    }
    while v < echars.length() && @internal.is_blank_char(echars[v]) {
      v += 1
    }
    if v >= echars.length() || echars[v] == '#' {
      // No value on the `:` line: a nested block on the
      // following lines, an indentless sequence, a tagged or
      // anchored node at this indent, or null.
      self.pos = end_line + 1
      (key, self.parse_following_node(indent, depth, true))
    } else {
      self.pos = end_line + 1
      (
        key,
        self.parse_value(echars, end_line, v, indent, indent, depth, true, true),
      )
    }
  } else if k < echars.length() && echars[k] != '#' {
    yaml_fail_at(end_line, k + 1, "unexpected characters after explicit key")
  } else {
    // No `:` on the key's line: look for a `:` line at this
    // indent.
    self.skip_blank()
    match self.colon_line_col(indent) {
      Some(_) => (key, self.parse_explicit_value(indent, depth))
      None => (key, JsonValue::Null)
    }
  }
}

///|
/// Parse a block sequence at `indent`. An item is a scalar, an
/// empty item (`-` alone, or `-` followed only by a comment,
/// which is `Null`), a nested block on the following lines, a
/// mapping starting on the dash line (`- key: value`), or a
/// nested sequence starting on the dash line (`- - a`).
fn YamlParser::parse_sequence(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
) -> JsonValue raise {
  let items = []
  self.parse_sequence_rest(indent, depth, items, indent)
  JsonValue::Array(items)
}

///|
/// Parse the items of a block sequence at `indent`, appending
/// them to `items`. `anchor` is the indent of the enclosing
/// block (for a plain sequence it is `indent` itself; for a
/// sequence that started on a `:` line or a dash line it is
/// the enclosing mapping's or sequence's indent): a nested
/// sequence on a dash line only consumes following `-` items
/// when their indent is greater than `anchor`.
fn YamlParser::parse_sequence_rest(
  self : YamlParser,
  indent : Int32,
  depth : Int32,
  items : Array[JsonValue],
  anchor : Int32,
) -> Unit raise {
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
    let line_no = self.pos
    let chars = self.lines[self.pos]
    let item = self.parse_sequence_item_at(
      chars, line_no, indent, indent, depth, anchor,
    )
    items.push(item)
  }
}

///|
/// The indent of the next sequence-item line at or after
/// `self.pos` (skipping blank and comment lines), or None
/// when there is none. Used to find the continuation indent
/// of a sequence that started on a `:` line or a dash line
/// (yaml-test-suite A2M4).
fn YamlParser::peek_seq_item_indent(self : YamlParser) -> Int32? {
  let mut p = self.pos
  while p < self.lines.length() {
    if self.is_blank_or_comment(p) {
      p += 1
      continue
    }
    let ind = yaml_block_indent(self.lines[p])
    if self.is_seq_item(p, ind) {
      return Some(ind)
    }
    return None
  }
  None
}

///|
/// Parse a nested sequence starting on a dash line (`- - a`):
/// the first item starts at `col` on `chars` (line `line_no`).
/// The sequence then peeks at the next sequence-item line for
/// its continuation indent, and consumes following `-` items
/// at that indent only when the continuation indent is greater
/// than `parent_anchor` (the indent of the enclosing block).
/// Otherwise the nested sequence holds just its first item and
/// the following `-` lines belong to the parent sequence
/// (yaml-test-suite A2M4: `- - a\n- b` is `[["a"], "b"]`,
/// `- - a\n - b` is `[["a", "b"]]`).
fn YamlParser::parse_sequence_first(
  self : YamlParser,
  depth : Int32,
  chars : Array[Char],
  line_no : Int32,
  col : Int32,
  parent_anchor : Int32,
) -> JsonValue raise {
  let items = []
  let item = self.parse_sequence_item_at(
    chars, line_no, col, col, depth, parent_anchor,
  )
  items.push(item)
  match self.peek_seq_item_indent() {
    Some(cont) =>
      if cont > parent_anchor {
        self.parse_sequence_rest(cont, depth, items, parent_anchor)
      }
    None => ()
  }
  JsonValue::Array(items)
}

///|
/// Parse one sequence item whose `-` is at column `dash_col`
/// on `chars` (line `line_no`), inside a sequence at
/// `seq_indent`. `anchor` is the indent of the enclosing block
/// (see `parse_sequence_rest`). The item is empty, a nested
/// sequence on the dash line, a mapping starting on the dash
/// line, or a scalar value. Advances `self.pos` past the item.
fn YamlParser::parse_sequence_item_at(
  self : YamlParser,
  chars : Array[Char],
  line_no : Int32,
  dash_col : Int32,
  seq_indent : Int32,
  depth : Int32,
  anchor : Int32,
) -> JsonValue raise {
  let mut r = dash_col + 1
  while r < chars.length() && @internal.is_blank_char(chars[r]) {
    r += 1
  }
  if r >= chars.length() || chars[r] == '#' {
    // Empty item: a nested block on the following lines, or null.
    self.pos = line_no + 1
    self.skip_blank()
    if self.pos < self.lines.length() && self.indent_of(self.pos) > seq_indent {
      self.parse_block(depth + 1, seq_indent)
    } else {
      JsonValue::Null
    }
  } else if yaml_is_seq_dash(chars, r) {
    // A nested sequence starting on the dash line (`- - a`).
    self.parse_sequence_first(depth, chars, line_no, r, anchor)
  } else if (
      yaml_starts_mapping_entry(chars, r) ||
      yaml_starts_explicit_entry(chars, r)
    ) &&
    (!yaml_starts_flow(chars, r) || yaml_starts_flow_key(chars, r)) {
    yaml_check_explicit_tab(chars, line_no, r)
    // "- key: value": the mapping starts on the dash line and
    // continues on the following lines at indent + 2.
    if yaml_starts_explicit_entry(chars, r) {
      // An explicit `?` key on a dash line: rewrite the line so
      // the `?` sits at the mapping's indent, then parse the
      // mapping from this line.
      let rest = @internal.sub_chars(chars, r, chars.length())
      let new_line = []
      let mut s = 0
      while s < seq_indent + 2 {
        new_line.push(' ')
        s += 1
      }
      for c in rest {
        new_line.push(c)
      }
      self.lines[line_no] = new_line
      self.pos = line_no
      self.parse_mapping(seq_indent + 2, depth + 1, None)
    } else {
      let entry = self.yaml_parse_entry(chars, line_no, r, depth + 1)
      self.parse_mapping(seq_indent + 2, depth + 1, Some(entry))
    }
  } else {
    self.pos = line_no + 1
    self.parse_value(
      chars, line_no, r, seq_indent, seq_indent, depth, false, false,
    )
  }
}

///|
/// Parse one `key: value` entry starting at `start` in
/// `chars` (line `line`). The key is a plain scalar (up to the
/// first `:` followed by whitespace or the end of the line), a
/// quoted scalar, an alias, a flow collection, or empty (a
/// `:` at the key position means a null key, rendered
/// `"null"`). A tag and/or anchor may prefix the key; the
/// anchor is registered, the tag is validated but does not
/// change the key string (keys stay raw strings). Advances
/// `self.pos` past the entry line (or past a flow-collection
/// key's last line). Returns the key and where the value
/// starts on the line.
fn YamlParser::yaml_parse_entry(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  depth : Int32,
) -> YamlKeyValue raise {
  let mut i = start
  let (tag, anchor, rest) = yaml_parse_node_properties(
    chars,
    line,
    i,
    false,
    self.tag_handles,
  )
  i = rest
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  // An empty key: the line starts with a `:` separator. A `:`
  // followed by a plain character is part of the key's plain
  // scalar instead (yaml-test-suite 2EBW: `:foo` is a key).
  if i < chars.length() && yaml_is_colon_sep(chars, i) {
    let key = yaml_key_string(
      yaml_apply_tag_to_node(tag, JsonValue::Null, line),
    )
    match anchor {
      Some(name) => self.anchors[name] = JsonValue::Null
      None => ()
    }
    i += 1
    while i < chars.length() && @internal.is_blank_char(chars[i]) {
      i += 1
    }
    self.pos = line + 1
    if i >= chars.length() || chars[i] == '#' {
      return YamlKeyValue::{ key, has_value: false, line, value_col: i, }
    } else {
      return YamlKeyValue::{ key, has_value: true, line, value_col: i, }
    }
  }
  if i >= chars.length() || chars[i] == '#' {
    yaml_fail_at(line, i + 1, "expected ':' in mapping entry")
  }
  // The key node, and where it ended.
  let (key_value, end_line, end_col) : (JsonValue, Int32, Int32) = if chars[i] ==
    '\'' ||
    chars[i] == '"' {
    // A quoted key must close on its own line (a multi-line
    // quoted implicit key is an error, yaml-test-suite 7LBH,
    // D49Q).
    let q = yaml_parse_quoted(chars, line, i)
    (JsonValue::String(q.text), line, q.end)
  } else if chars[i] == '*' {
    if tag != "" {
      yaml_fail_at(line, i + 1, "tags cannot be applied to an alias")
    }
    match anchor {
      Some(_) => yaml_fail_at(line, i + 1, "anchor on an alias is not allowed")
      None => ()
    }
    let (name, after) = yaml_parse_anchor(chars, line, i)
    let v = match self.anchors.get(name) {
      Some(v) => yaml_clone_value(v)
      None => yaml_fail_at(line, i + 1, "undefined anchor '" + name + "'")
    }
    (v, line, after)
  } else if chars[i] == '{' || chars[i] == '[' {
    // A flow-collection implicit key (LX3P, Q9WF): the
    // enclosing block indent is before the key start, so
    // the opening bracket itself is not a continuation.
    let r = self.parse_flow(line, i, depth, i - 1)
    self.pos = r.end_line + 1
    (r.value, r.end_line, r.end_col)
  } else {
    let (text, end_col, _had) = yaml_plain_first_line(chars, i)
    (JsonValue::String(text), line, end_col)
  }
  // Validate the tag against the key (it does not change the
  // key string) and register the anchor.
  let key_value = yaml_apply_tag_to_node(tag, key_value, line)
  match anchor {
    Some(name) => self.anchors[name] = key_value
    None => ()
  }
  let key = yaml_key_string(key_value)
  // Expect ':' after the key, on the key's end line.
  let echars = self.lines[end_line]
  let mut j = end_col
  while j < echars.length() && @internal.is_blank_char(echars[j]) {
    j += 1
  }
  if j >= echars.length() || echars[j] != ':' {
    // Point at the key (its start), the way the old parser
    // reported a missing ':'.
    yaml_fail_at(line, i + 1, "expected ':' in mapping entry")
  }
  // Past the ':'; skip the separation spaces.
  j += 1
  while j < echars.length() && @internal.is_blank_char(echars[j]) {
    j += 1
  }
  if end_line == line {
    self.pos = line + 1
  }
  if j >= echars.length() || echars[j] == '#' {
    YamlKeyValue::{ key, has_value: false, line: end_line, value_col: j, }
  } else {
    YamlKeyValue::{ key, has_value: true, line: end_line, value_col: j, }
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
            out.push(@internal.int_to_char(h.value))
            i = h.end
          }
          'u' => {
            let h = yaml_parse_hex(chars, line, i + 2, 4)
            out.push(@internal.int_to_char(h.value))
            i = h.end
          }
          'U' => {
            let h = yaml_parse_hex(chars, line, i + 2, 8)
            out.push(@internal.int_to_char(h.value))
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
  YamlQuoted::{ text: @internal.chars_to_string(out), end: i, }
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
  while s < chars.length() && @internal.is_blank_char(chars[s]) {
    s += 1
  }
  let mut e = chars.length()
  while e > s && @internal.is_blank_char(chars[e - 1]) {
    e -= 1
  }
  @internal.sub_chars(chars, s, e)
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
        while i < chars.length() && @internal.is_blank_char(chars[i]) {
          i += 1
        }
        return i < chars.length() && chars[i] == ':'
      }
      i += 1
    }
    false
  } else {
    let mut j = start
    // Skip an anchor or alias name first: a `:` inside the
    // name is not a mapping separator (yaml-test-suite 2SXE:
    // `*a:` is an alias value, not a mapping entry, while
    // `*b: *a` in E76Z is alias `b` as a key).
    if j < chars.length() && (chars[j] == '*' || chars[j] == '&') {
      j = yaml_anchor_name_end(chars, j)
    }
    while j < chars.length() {
      if yaml_is_colon_sep(chars, j) {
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
        @internal.chars_to_string(@internal.sub_chars(chars, 2, chars.length())),
        16,
      ) {
      Ok(n) => JsonValue::Int(n)
      // Too big for Int64: a hex integer has no float spelling
      // in the core schema, so it stays a string.
      Err(_) => JsonValue::String(text)
    }
  } else if yaml_is_oct_int(chars) {
    match
      parse_int64_checked(
        @internal.chars_to_string(@internal.sub_chars(chars, 2, chars.length())),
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
  while i < chars.length() && @internal.is_digit(chars[i]) {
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
  while i < chars.length() && @internal.is_digit(chars[i]) {
    i += 1
    digits_before += 1
  }
  let mut has_dot = false
  let mut digits_after = 0
  if i < chars.length() && chars[i] == '.' {
    has_dot = true
    i += 1
    while i < chars.length() && @internal.is_digit(chars[i]) {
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
    while i < chars.length() && @internal.is_digit(chars[i]) {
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
/// True when `name` is a YAML 1.2 core-schema tag:
/// `str` / `int` / `float` / `bool` / `null` / `seq` /
/// `map`.
fn yaml_is_core_tag(name : String) -> Bool {
  name == "str" ||
  name == "int" ||
  name == "float" ||
  name == "bool" ||
  name == "null" ||
  name == "seq" ||
  name == "map"
}

///|
/// True when `c` ends a tag name: whitespace, a comment,
/// or a flow indicator. In block context a `,` does not end
/// the tag (so `!!str,` is one invalid tag, yaml-test-suite
/// U99R); in flow context it does (so `!!str,` is a tag
/// followed by a separator, yaml-test-suite WZ62).
fn yaml_is_tag_end(c : Char, flow : Bool) -> Bool {
  @internal.is_blank_char(c) ||
  c == '#' ||
  c == ':' ||
  c == '[' ||
  c == ']' ||
  c == '{' ||
  c == '}' ||
  (flow && c == ',')
}

///|
/// True when `c` may appear in a tag suffix: the spec's
/// ns-tag-char (ns-uri-char minus `!` and the flow
/// indicators `,[]{}`). A comma glued to a tag in block
/// context is therefore an invalid tag (yaml-test-suite
/// U99R), not part of the suffix.
fn yaml_is_tag_char(c : Char) -> Bool {
  yaml_is_handle_char(c) ||
  c == '#' ||
  c == ';' ||
  c == '/' ||
  c == '?' ||
  c == ':' ||
  c == '@' ||
  c == '&' ||
  c == '=' ||
  c == '+' ||
  c == '$' ||
  c == '_' ||
  c == '.' ||
  c == '~' ||
  c == '*' ||
  c == '\'' ||
  c == '(' ||
  c == ')' ||
  c == '%'
}

///|
/// Fail when a tag suffix holds a character outside
/// ns-tag-char.
fn yaml_check_tag_suffix(
  suffix : String,
  token : String,
  line : Int32,
  start : Int32,
) -> Unit raise {
  for c in suffix.to_array() {
    if !yaml_is_tag_char(c) {
      yaml_fail_at(line, start + 1, "invalid tag '" + token + "'")
    }
  }
}

///|
/// Resolve a fully expanded tag URI to the value
/// `yaml_apply_tag_to_node` understands: the core-schema
/// name when the URI is `tag:yaml.org,2002:<core>`, the URI
/// itself otherwise (a custom or local tag).
fn yaml_resolve_tag_uri(uri : String) -> String {
  let prefix = "tag:yaml.org,2002:"
  let uchars = uri.to_array()
  let pchars = prefix.to_array()
  if uchars.length() > pchars.length() {
    let mut matches = true
    let mut k = 0
    while k < pchars.length() {
      if uchars[k] != pchars[k] {
        matches = false
      }
      k += 1
    }
    if matches {
      let name = @internal.chars_to_string(
        @internal.sub_chars(uchars, pchars.length(), uchars.length()),
      )
      if yaml_is_core_tag(name) {
        return name
      }
    }
  }
  uri
}

///|
/// Parse a tag at `start` in `chars` (`chars[start]` is
/// `!`), resolving its handle against `handles` (the
/// document's `%TAG` declarations). Returns the resolved
/// tag ("!" for the non-specific tag, the core-schema name
/// for a core tag, or the expanded URI for a local/custom
/// tag) and the index just past the tag.
///
/// Handle resolution follows YAML 1.2 section 6.8.2: the
/// primary handle `!` defaults to the prefix `!` (local
/// tags), the secondary handle `!!` defaults to
/// `tag:yaml.org,2002:`, and a named handle `!e!` must be
/// declared by a `%TAG` directive in the same document —
/// an undefined named handle is an error. Verbatim tags
/// `!<uri>` are already fully expanded.
fn yaml_parse_tag(
  chars : Array[Char],
  line : Int32,
  start : Int32,
  flow : Bool,
  handles : Map[String, String],
) -> (String, Int32) raise {
  if start + 1 < chars.length() && chars[start + 1] == '<' {
    // Verbatim tag: `!<...>` up to the closing `>`.
    let mut i = start + 2
    let inner = []
    while i < chars.length() && chars[i] != '>' {
      inner.push(chars[i])
      i += 1
    }
    if i >= chars.length() {
      yaml_fail_at(line, start + 1, "unterminated verbatim tag")
    }
    let text = @internal.chars_to_string(inner)
    if text.length() == 0 {
      yaml_fail_at(line, start + 1, "empty verbatim tag")
    }
    return (yaml_resolve_tag_uri(text), i + 1)
  }
  // Shorthand tag: scan the whole token (`!`, `!!name`,
  // `!name`, `!e!name`) up to a tag terminator.
  let mut i = start + 1
  while i < chars.length() && !yaml_is_tag_end(chars[i], flow) {
    i += 1
  }
  let token = @internal.chars_to_string(@internal.sub_chars(chars, start, i))
  let tchars = token.to_array()
  if token == "!" {
    // The non-specific tag.
    return ("!", i)
  }
  if tchars.length() >= 2 && tchars[1] == '!' {
    // Secondary handle: `!!name`.
    let suffix = @internal.chars_to_string(
      @internal.sub_chars(tchars, 2, tchars.length()),
    )
    if suffix.length() == 0 {
      yaml_fail_at(line, start + 1, "empty tag")
    }
    yaml_check_tag_suffix(suffix, token, line, start)
    let prefix = match handles.get("!!") {
      Some(p) => p
      None => "tag:yaml.org,2002:"
    }
    return (yaml_resolve_tag_uri(prefix + suffix), i)
  }
  // Look for a second `!`: `!e!name` is a named handle,
  // `!name` is the primary handle with a suffix.
  let mut bang = -1
  let mut k = 1
  while k < tchars.length() {
    if tchars[k] == '!' && bang < 0 {
      bang = k
    }
    k += 1
  }
  if bang > 0 {
    let handle = @internal.chars_to_string(
      @internal.sub_chars(tchars, 0, bang + 1),
    )
    let suffix = @internal.chars_to_string(
      @internal.sub_chars(tchars, bang + 1, tchars.length()),
    )
    let mut valid = true
    let mut j = 1
    while j < bang {
      if !yaml_is_handle_char(tchars[j]) {
        valid = false
      }
      j += 1
    }
    if !valid {
      yaml_fail_at(line, start + 1, "invalid tag handle '" + handle + "'")
    }
    if suffix.length() == 0 {
      yaml_fail_at(line, start + 1, "empty tag suffix after '" + handle + "'")
    }
    yaml_check_tag_suffix(suffix, token, line, start)
    match handles.get(handle) {
      Some(prefix) => (yaml_resolve_tag_uri(prefix + suffix), i)
      None =>
        yaml_fail_at(line, start + 1, "undefined tag handle '" + handle + "'")
    }
  } else {
    // Primary handle: `!name`, a local tag unless `%TAG !`
    // redefined the primary prefix for this document.
    let suffix = @internal.chars_to_string(
      @internal.sub_chars(tchars, 1, tchars.length()),
    )
    yaml_check_tag_suffix(suffix, token, line, start)
    let prefix = match handles.get("!") {
      Some(p) => p
      None => "!"
    }
    (yaml_resolve_tag_uri(prefix + suffix), i)
  }
}

///|
/// Parse node properties (`!tag` and/or `&name`, in either
/// order) at `start` in `chars`, resolving tag handles
/// against `handles`. Returns the resolved tag ("" when
/// none, "!" for the non-specific tag, the core-schema
/// name, or an expanded custom-tag URI), the anchor (None
/// when none), and the index just past the properties and
/// their following spaces. A second tag or a second anchor
/// is an error. `flow` selects the tag-name terminators
/// (see `yaml_is_tag_end`).
fn yaml_parse_node_properties(
  chars : Array[Char],
  line : Int32,
  start : Int32,
  flow : Bool,
  handles : Map[String, String],
) -> (String, String?, Int32) raise {
  let mut tag = ""
  let mut anchor : String? = None
  let mut i = start
  while i < chars.length() {
    let c = chars[i]
    if c == '!' {
      if tag != "" {
        yaml_fail_at(line, i + 1, "duplicate tag on a node")
      }
      let (name, after) = yaml_parse_tag(chars, line, i, flow, handles)
      tag = name
      i = after
    } else if c == '&' {
      if anchor is Some(_) {
        yaml_fail_at(line, i + 1, "duplicate anchor on a node")
      }
      let (name, after) = yaml_parse_anchor(chars, line, i)
      anchor = Some(name)
      i = after
    } else {
      break
    }
    while i < chars.length() && @internal.is_blank_char(chars[i]) {
      i += 1
    }
  }
  (tag, anchor, i)
}

///|
/// Re-read `s` as an integer for an explicit `!!int` tag,
/// using the core-schema integer spellings (decimal, `0x`,
/// `0o`). Unlike an untagged plain scalar, a too-big
/// integer is an error here, not a float fallback.
fn yaml_tag_int(s : String, line : Int32) -> JsonValue raise {
  let chars = s.to_array()
  if yaml_is_hex_int(chars) {
    match
      parse_int64_checked(
        @internal.chars_to_string(@internal.sub_chars(chars, 2, chars.length())),
        16,
      ) {
      Ok(n) => JsonValue::Int(n)
      Err(_) =>
        yaml_fail_at(line, 1, "integer too big for tag '!!int': '" + s + "'")
    }
  } else if yaml_is_oct_int(chars) {
    match
      parse_int64_checked(
        @internal.chars_to_string(@internal.sub_chars(chars, 2, chars.length())),
        8,
      ) {
      Ok(n) => JsonValue::Int(n)
      Err(_) =>
        yaml_fail_at(line, 1, "integer too big for tag '!!int': '" + s + "'")
    }
  } else if yaml_is_dec_int(chars) {
    match parse_int64_checked(s, 10) {
      Ok(n) => JsonValue::Int(n)
      Err(_) =>
        yaml_fail_at(line, 1, "integer too big for tag '!!int': '" + s + "'")
    }
  } else {
    yaml_fail_at(line, 1, "invalid integer for tag '!!int': '" + s + "'")
  }
}

///|
/// Re-read `s` as a float for an explicit `!!float` tag.
fn yaml_tag_float(s : String, line : Int32) -> JsonValue raise {
  if s == ".inf" ||
    s == ".Inf" ||
    s == ".INF" ||
    s == "+.inf" ||
    s == "+.Inf" ||
    s == "+.INF" {
    return JsonValue::Float(1.0 / 0.0)
  }
  if s == "-.inf" || s == "-.Inf" || s == "-.INF" {
    return JsonValue::Float(-1.0 / 0.0)
  }
  if s == ".nan" || s == ".NaN" || s == ".NAN" {
    return JsonValue::Float(0.0 / 0.0)
  }
  if yaml_is_float_text(s.to_array()) {
    match parse_double_checked(s) {
      Ok(f) => JsonValue::Float(f)
      Err(_) =>
        yaml_fail_at(line, 1, "invalid float for tag '!!float': '" + s + "'")
    }
  } else {
    yaml_fail_at(line, 1, "invalid float for tag '!!float': '" + s + "'")
  }
}

///|
/// Re-read `s` as a boolean for an explicit `!!bool` tag.
fn yaml_tag_bool(s : String, line : Int32) -> JsonValue raise {
  if s == "true" || s == "True" || s == "TRUE" {
    JsonValue::Bool(true)
  } else if s == "false" || s == "False" || s == "FALSE" {
    JsonValue::Bool(false)
  } else {
    yaml_fail_at(line, 1, "invalid boolean for tag '!!bool': '" + s + "'")
  }
}

///|
/// Re-read `s` as null for an explicit `!!null` tag.
fn yaml_tag_null(s : String, line : Int32) -> JsonValue raise {
  if s == "" || s == "~" || s == "null" || s == "Null" || s == "NULL" {
    JsonValue::Null
  } else {
    yaml_fail_at(line, 1, "invalid null for tag '!!null': '" + s + "'")
  }
}

///|
/// The scalar text of a parsed node, for tag application:
/// a string stays itself, a number or boolean gives its
/// spelling, anything else gives None.
fn yaml_scalar_text(value : JsonValue) -> String? {
  match value {
    String(s) => Some(s)
    Int(n) => Some(n.to_string())
    Float(f) => Some(f.to_string())
    Bool(b) => Some(if b { "true" } else { "false" })
    _ => None
  }
}

///|
/// Apply a resolved tag to a parsed node. `tag` is ""
/// when no tag was given (the node is returned unchanged),
/// "!" for the non-specific tag (a plain scalar resolves
/// as a string), a core-schema name (`str` / `int` /
/// `float` / `bool` / `null` / `seq` / `map`), a YAML type
/// URI (`tag:yaml.org,2002:binary` / `:timestamp` / `:set`
/// / `:omap` / `:pairs`), or any other expanded URI (a
/// local or custom tag). A core tag on a scalar re-reads
/// the text (an integer spelling is not a float, `yes` is
/// not a boolean); a core tag on a collection checks the
/// kind; a core tag on an empty node (`Null`) gives the
/// empty value of that kind, except `int` / `float` /
/// `bool`, which cannot be empty. `!!binary` base64-decodes
/// its scalar to a string (whitespace in the scalar is
/// ignored, as the type definition allows); when the
/// decoded bytes are not valid UTF-8 text, `JsonValue` has
/// no binary slot, so the scalar is kept in its base64
/// text form exactly as written (the form the
/// yaml-test-suite JSON expectation uses, 565N);
/// `!!timestamp` keeps its scalar as a string; `!!set` requires a
/// mapping and `!!omap` / `!!pairs` require a sequence. A
/// local or custom tag keeps the node value as parsed —
/// `JsonValue` has no tag slot — except that a scalar
/// keeps its text form, since an explicitly tagged plain
/// scalar is a string, not a core-schema resolution.
fn yaml_apply_tag_to_node(
  tag : String,
  value : JsonValue,
  line : Int32,
) -> JsonValue raise {
  if tag == "" {
    return value
  }
  if tag == "!" {
    // The non-specific tag: a plain scalar resolves as a
    // string (yaml-test-suite S4JQ); a collection or an
    // empty node keeps its kind.
    return match yaml_scalar_text(value) {
      Some(text) => JsonValue::String(text)
      None => value
    }
  }
  if !yaml_is_core_tag(tag) {
    // A YAML type tag or a local/custom tag (see the doc
    // comment above).
    if tag == "tag:yaml.org,2002:binary" {
      match yaml_scalar_text(value) {
        Some(text) => {
          let compact = []
          for c in text.to_array() {
            if !@internal.is_blank_char(c) && c != '\n' && c != '\r' {
              compact.push(c)
            }
          }
          match base64_decode(@internal.chars_to_string(compact)) {
            Ok(bytes) =>
              match utf8_bytes_to_string(bytes) {
                Ok(decoded) => return JsonValue::String(decoded)
                // Not UTF-8 text: JsonValue has no binary
                // slot, so keep the base64 text form exactly
                // as written (yaml-test-suite 565N).
                Err(_) => return JsonValue::String(text)
              }
            Err(_) => yaml_fail_at(line, 1, "invalid base64 for tag '!!binary'")
          }
        }
        None =>
          yaml_fail_at(line, 1, "tag '!!binary' cannot apply to a collection")
      }
    }
    if tag == "tag:yaml.org,2002:set" {
      return match value {
        Object(_) => value
        Null => JsonValue::Object(Map([]))
        _ => yaml_fail_at(line, 1, "tag '!!set' requires a mapping")
      }
    }
    if tag == "tag:yaml.org,2002:omap" || tag == "tag:yaml.org,2002:pairs" {
      return match value {
        Array(_) => value
        Null => JsonValue::Array([])
        _ => yaml_fail_at(line, 1, "tag '" + tag + "' requires a sequence")
      }
    }
    // `!!timestamp` and every local/custom tag: a scalar
    // keeps its text form, a collection or empty node
    // keeps its value.
    return match yaml_scalar_text(value) {
      Some(text) => JsonValue::String(text)
      None => value
    }
  }
  match value {
    Null =>
      match tag {
        "str" => JsonValue::String("")
        "seq" => JsonValue::Array([])
        "map" => JsonValue::Object(Map([]))
        "null" => JsonValue::Null
        _ =>
          yaml_fail_at(line, 1, "empty value cannot have tag '!!" + tag + "'")
      }
    String(s) =>
      match tag {
        "str" => JsonValue::String(s)
        "int" => yaml_tag_int(s, line)
        "float" => yaml_tag_float(s, line)
        "bool" => yaml_tag_bool(s, line)
        "null" => yaml_tag_null(s, line)
        "seq" | "map" =>
          yaml_fail_at(line, 1, "tag '!!" + tag + "' cannot apply to a scalar")
        _ => yaml_fail_at(line, 1, "unknown tag '!!" + tag + "'")
      }
    Int(n) =>
      match tag {
        "str" => JsonValue::String(n.to_string())
        "int" => JsonValue::Int(n)
        _ =>
          yaml_fail_at(
            line,
            1,
            "tag '!!" + tag + "' cannot apply to an integer",
          )
      }
    Float(f) =>
      match tag {
        "str" => JsonValue::String(f.to_string())
        "float" => JsonValue::Float(f)
        _ =>
          yaml_fail_at(line, 1, "tag '!!" + tag + "' cannot apply to a float")
      }
    Bool(b) =>
      match tag {
        "str" => JsonValue::String(if b { "true" } else { "false" })
        "bool" => JsonValue::Bool(b)
        _ =>
          yaml_fail_at(line, 1, "tag '!!" + tag + "' cannot apply to a boolean")
      }
    Array(items) =>
      if tag == "seq" {
        JsonValue::Array(items)
      } else {
        yaml_fail_at(line, 1, "tag '!!" + tag + "' cannot apply to a sequence")
      }
    Object(table) =>
      if tag == "map" {
        JsonValue::Object(table)
      } else {
        yaml_fail_at(line, 1, "tag '!!" + tag + "' cannot apply to a mapping")
      }
  }
}

///|
/// Convert a parsed node to a mapping key string: a string
/// stays itself, anything else (a null key, a number, a
/// boolean, a collection) is rendered as compact JSON
/// (yaml-test-suite complex keys have no JSON in the suite,
/// so this rendering is this parser's documented choice).
fn yaml_key_string(value : JsonValue) -> String {
  match value {
    String(s) => s
    _ => yaml_to_json(value)
  }
}

///|
/// Parse a value whose first token is at `start` in `chars`
/// (line `line`). The current line has already been consumed:
/// `self.pos` is `line + 1`. `fold_indent` is the indent of
/// the enclosing block (the mapping or sequence indent, or -1
/// for a document root): continuation lines of a multi-line
/// scalar and a node on the following lines must be more
/// indented than it. `parent_indent` is the indent of the
/// line the value starts on, used for block scalar content.
/// `explicit` is true when the value belongs to an explicit
/// `?` key (then a `-` sequence may start on this line,
/// yaml-test-suite A2M4). `allow_indentless_seq` is false for
/// a value on a sequence-item line: a sequence at the item's
/// indent belongs to the enclosing sequence, not to the item
/// (yaml-test-suite PW8X); everywhere else an indentless
/// sequence at `fold_indent` is the value. Handles a tag
/// and/or anchor prefix (`!tag` / `&name`, either order) and
/// falls back to `parse_value_no_anchor` for the rest. May
/// consume following lines (block scalar content, multi-line
/// flow, an anchored nested block, a multi-line scalar);
/// `self.pos` is left just past the value.
fn YamlParser::parse_value(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  fold_indent : Int32,
  parent_indent : Int32,
  depth : Int32,
  explicit : Bool,
  allow_indentless_seq : Bool,
) -> JsonValue raise {
  let (tag, anchor, rest) = yaml_parse_node_properties(
    chars,
    line,
    start,
    false,
    self.tag_handles,
  )
  let mut i = rest
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  if i >= chars.length() || chars[i] == '#' {
    // No node on this line: a nested block on the following
    // lines, an indentless sequence, or an empty node (whose
    // value follows from the tag).
    if tag != "" || anchor is Some(_) {
      // The properties above apply to the following node; if
      // that node carries its own anchor/tag on its line and
      // it is not a collection whose children those
      // properties belong to, the node would have two
      // anchors or two tags (yaml-test-suite 4JVG).
      self.skip_blank()
      if self.pos < self.lines.length() && !self.is_doc_marker(self.pos) {
        let nind = self.indent_of(self.pos)
        let nchars = self.lines[self.pos]
        if nind > fold_indent &&
          nind < nchars.length() &&
          (nchars[nind] == '&' || nchars[nind] == '!') &&
          !yaml_starts_mapping_entry(nchars, nind) &&
          !yaml_starts_explicit_entry(nchars, nind) &&
          !self.is_seq_item(self.pos, nind) {
          let (ntag, nanchor, _nafter) = yaml_parse_node_properties(
            nchars,
            self.pos,
            nind,
            false,
            self.tag_handles,
          )
          if anchor is Some(_) && nanchor is Some(_) {
            yaml_fail_at(self.pos, nind + 1, "duplicate anchor on a node")
          }
          if tag != "" && ntag != "" {
            yaml_fail_at(self.pos, nind + 1, "duplicate tag on a node")
          }
        }
      }
    }
    let value = self.parse_following_node(
      fold_indent, depth, allow_indentless_seq,
    )
    let value = yaml_apply_tag_to_node(tag, value, line)
    match anchor {
      Some(name) => self.anchors[name] = value
      None => ()
    }
    return value
  }
  if chars[i] == '*' && tag != "" {
    // A tag cannot be applied to an alias node.
    yaml_fail_at(line, i + 1, "tags cannot be applied to an alias")
  }
  if chars[i] == '*' {
    match anchor {
      Some(_) =>
        // An alias node cannot carry an anchor
        // (yaml-test-suite SR86).
        yaml_fail_at(line, i + 1, "anchor on an alias is not allowed")
      None => ()
    }
  }
  let value = self.parse_value_no_anchor(
    chars, line, i, fold_indent, parent_indent, depth, explicit,
  )
  let value = yaml_apply_tag_to_node(tag, value, line)
  match anchor {
    Some(name) => self.anchors[name] = value
    None => ()
  }
  value
}

///|
/// True when the line at `indent` starts a value node on a
/// following line: a tag (`!`) or anchor (`&`) that is not a
/// mapping entry (no `:` separator, not an explicit `?`
/// entry), with an actual node on the same line after the
/// properties. Such a node is the value of a mapping entry
/// even at the same indent as the key (yaml-test-suite HMQ5).
/// A tag or anchor alone on the line is not a value node at
/// this indent: its node must be more indented
/// (yaml-test-suite H7J7 errors, BU8L is valid because its
/// tag line is more indented).
fn YamlParser::starts_value_node(
  self : YamlParser,
  line : Int32,
  indent : Int32,
) -> Bool raise {
  let chars = self.lines[line]
  if indent >= chars.length() {
    return false
  }
  let c = chars[indent]
  if c != '!' && c != '&' {
    return false
  }
  if yaml_starts_explicit_entry(chars, indent) {
    return false
  }
  if yaml_starts_mapping_entry(chars, indent) {
    return false
  }
  let (_tag, _anchor, after) = yaml_parse_node_properties(
    chars,
    line,
    indent,
    false,
    self.tag_handles,
  )
  let mut i = after
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  i < chars.length() && chars[i] != '#'
}

///|
/// Parse the node on the following lines, after node
/// properties (a tag and/or anchor) that took the whole
/// line: skip blank lines, then a nested block more
/// indented than `fold_indent`, an indentless sequence at
/// `fold_indent` (only when `allow_indentless_seq` holds),
/// a tagged or anchored node starting on a following line
/// at `fold_indent` (yaml-test-suite HMQ5, BU8L), or an
/// empty node (`Null`). A document marker ends the node.
fn YamlParser::parse_following_node(
  self : YamlParser,
  fold_indent : Int32,
  depth : Int32,
  allow_indentless_seq : Bool,
) -> JsonValue raise {
  self.skip_blank()
  if self.pos >= self.lines.length() || self.is_doc_marker(self.pos) {
    return JsonValue::Null
  }
  let next_ind = self.indent_of(self.pos)
  if next_ind > fold_indent {
    self.parse_block(depth + 1, fold_indent)
  } else if next_ind == fold_indent &&
    allow_indentless_seq &&
    self.is_seq_item(self.pos, fold_indent) {
    self.parse_sequence(fold_indent, depth + 1)
  } else if next_ind == fold_indent &&
    self.starts_value_node(self.pos, fold_indent) {
    let chars = self.lines[self.pos]
    let line_no = self.pos
    self.pos += 1
    self.parse_value(
      chars, line_no, fold_indent, fold_indent, fold_indent, depth, false, allow_indentless_seq,
    )
  } else {
    JsonValue::Null
  }
}

///|
/// Parse a value without a tag/anchor prefix (see
/// `parse_value`): an alias, a flow collection, a block
/// scalar, or a plain / quoted scalar (multi-line, via
/// `parse_plain_folded` / `parse_quoted_block`).
/// `fold_indent` / `parent_indent` are as in `parse_value`;
/// `explicit` allows a `-` sequence to start on this line
/// (yaml-test-suite A2M4).
fn YamlParser::parse_value_no_anchor(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  fold_indent : Int32,
  parent_indent : Int32,
  depth : Int32,
  explicit : Bool,
) -> JsonValue raise {
  let c = chars[start]
  match c {
    '*' => {
      let (name, after) = yaml_parse_anchor(chars, line, start)
      let mut j = after
      while j < chars.length() && @internal.is_blank_char(chars[j]) {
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
      let r = self.parse_flow(line, start, depth, parent_indent)
      // Only whitespace or a comment may follow the closing
      // bracket on its line; a comment must be separated
      // from the bracket by whitespace (yaml-test-suite
      // 9JBA: `[...] #invalid` is an error).
      let fchars = self.lines[r.end_line]
      let mut j = r.end_col
      while j < fchars.length() && @internal.is_blank_char(fchars[j]) {
        j += 1
      }
      if j < fchars.length() && fchars[j] == '#' && j == r.end_col {
        yaml_fail_at(
          r.end_line,
          j + 1,
          "comment must be preceded by whitespace",
        )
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
    '-' =>
      if start + 1 == chars.length() ||
        @internal.is_blank_char(chars[start + 1]) {
        if !explicit {
          // A block sequence entry cannot start on a value
          // line (yaml-test-suite 5U3A, SY6V) — except for
          // an explicit `?` key's value (yaml-test-suite
          // A2M4).
          yaml_fail_at(
            line,
            start + 1,
            "block sequence entries must start on their own line",
          )
        }
        self.parse_sequence_first(depth, chars, line, start, fold_indent)
      } else {
        // A `-` not followed by whitespace is part of a
        // plain scalar (`-foo`).
        let p = self.parse_plain_folded(chars, line, start, fold_indent)
        self.check_plain_end(p)
        yaml_resolve_plain(p.text)
      }
    '\'' | '"' => {
      let q = self.parse_quoted_block(chars, line, start, fold_indent)
      // Only whitespace or a comment may follow a quoted scalar;
      // a comment must be separated from the closing quote by
      // whitespace, the same rule as after a flow collection
      // (yaml-test-suite 9JBA).
      let qchars = self.lines[q.end_line]
      let mut i = q.end_col
      while i < qchars.length() && @internal.is_blank_char(qchars[i]) {
        i += 1
      }
      if i < qchars.length() && qchars[i] == '#' && i == q.end_col {
        yaml_fail_at(
          q.end_line,
          i + 1,
          "comment must be preceded by whitespace",
        )
      }
      if i < qchars.length() && qchars[i] != '#' {
        yaml_fail_at(
          q.end_line,
          i + 1,
          "unexpected characters after quoted scalar",
        )
      }
      JsonValue::String(q.text)
    }
    '%' =>
      yaml_fail_at(
        line,
        start + 1,
        "unexpected '%' (directives are only allowed before a document)",
      )
    _ => {
      let p = self.parse_plain_folded(chars, line, start, fold_indent)
      self.check_plain_end(p)
      yaml_resolve_plain(p.text)
    }
  }
}

///|
/// After a plain scalar, only whitespace, a comment, or the
/// end of the line may follow on its first line. A `:` after
/// the scalar is a mapping separator in the wrong place
/// (yaml-test-suite ZCZ6: `a: b: c: d` is an error).
fn YamlParser::check_plain_end(
  self : YamlParser,
  p : YamlPlainMulti,
) -> Unit raise {
  let chars = self.lines[p.end_line]
  if p.end_col < chars.length() && chars[p.end_col] == ':' {
    yaml_fail_at(p.end_line, p.end_col + 1, "unexpected ':' in plain scalar")
  }
}

///|
/// Read a plain scalar from one line, starting at `start`
/// in `chars` (line `line`): up to a `:` followed by
/// whitespace or the end of the line, a `#` comment (after
/// a space), or the end of the line. Returns the trimmed
/// text, the index where it stopped, and whether it stopped
/// at a comment.
fn yaml_plain_first_line(
  chars : Array[Char],
  start : Int32,
) -> (String, Int32, Bool) {
  let mut end = chars.length()
  let mut had_comment = false
  let mut j = start
  while j < chars.length() {
    let c = chars[j]
    if yaml_is_colon_sep(chars, j) {
      end = j
      break
    }
    if c == '#' && j > start && @internal.is_blank_char(chars[j - 1]) {
      end = j
      had_comment = true
      break
    }
    j += 1
  }
  let text = @internal.chars_to_string(
    yaml_trim(@internal.sub_chars(chars, start, end)),
  )
  (text, end, had_comment)
}

///|
/// True when the line at `start` contains a `:` mapping
/// separator (a `:` followed by whitespace or the end of
/// the line) before any `#` comment. Used to stop a
/// multi-line plain scalar at a mapping entry line
/// (yaml-test-suite HU3P).
fn yaml_line_has_mapping_sep(chars : Array[Char], start : Int32) -> Bool {
  let mut j = start
  while j < chars.length() {
    let c = chars[j]
    if yaml_is_colon_sep(chars, j) {
      return true
    }
    if c == '#' && j > start && @internal.is_blank_char(chars[j - 1]) {
      return false
    }
    j += 1
  }
  false
}

///|
/// The next content line at or after `from` (skipping blank
/// and comment-only lines): its line number and its
/// leading-space count, or None when there is none.
fn YamlParser::yaml_next_content_line(
  self : YamlParser,
  from : Int32,
) -> (Int32, Int32)? {
  let mut p = from
  while p < self.lines.length() {
    if self.is_blank_or_comment(p) {
      p += 1
      continue
    }
    return Some((p, yaml_block_indent(self.lines[p])))
  }
  None
}

///|
/// Read a plain scalar starting at `start` on `chars`
/// (line `line`), including its multi-line folding.
/// `fold_indent` is the indent of the enclosing block:
/// continuation lines must be more indented than it. The
/// scalar stops at a `:` followed by whitespace or the end
/// of the line, at a `#` comment, or at the end of the
/// line. Returns the folded text and where the scalar
/// stopped on its first line. Folding joins continuation
/// lines with a space, one `\n` per blank line in between
/// (YAML 1.2 section 6.5, flow folding); a line containing
/// a mapping separator ends the scalar (the caller reports
/// it); a comment-only line ends the scalar, and is an error
/// when a more-indented content line follows it
/// (yaml-test-suite L728); a trailing comment on the
/// scalar's own line ends it too (yaml-test-suite BS4K). A
/// tab as the first character of a continuation line's
/// leading whitespace is an error (yaml-test-suite DK95:1);
/// a tab after spaces there is separation whitespace.
fn YamlParser::parse_plain_folded(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  fold_indent : Int32,
) -> YamlPlainMulti raise {
  // First line: read up to `: `, `#`, or the end of the line.
  let (first, end_col, had_comment) = yaml_plain_first_line(chars, start)
  let out = []
  for c in first.to_array() {
    out.push(c)
  }
  let mut end_line = line
  if had_comment {
    return YamlPlainMulti::{ text: first, end_line, end_col, }
  }
  // Fold continuation lines.
  let mut blanks = 0
  while true {
    let next = self.pos
    if next >= self.lines.length() {
      break
    }
    if self.is_doc_marker(next) {
      break
    }
    let lchars = self.lines[next]
    if yaml_is_blank_line(lchars) {
      blanks += 1
      self.pos += 1
      continue
    }
    // A comment-only line ends the scalar; it is an error
    // when a more-indented content line follows it.
    if self.is_blank_or_comment(next) {
      match self.yaml_next_content_line(next) {
        Some((_, cind)) =>
          if cind > fold_indent {
            yaml_fail_at(next, 1, "comment line inside multi-line plain scalar")
          } else {
            break
          }
        None => break
      }
    }
    let ind = yaml_block_indent(lchars)
    if ind <= fold_indent {
      break
    }
    if ind == 0 && ind < lchars.length() && lchars[ind] == '\t' {
      yaml_fail_at(next, ind + 1, "tab character used for indentation")
    }
    // Stop at a line that starts an explicit key, or
    // contains a mapping separator. A line starting with
    // `- ` does NOT stop the scalar: a `-` line more
    // indented than the enclosing block is scalar
    // continuation, with the `-` as content
    // (yaml-test-suite AB8U: `- single multiline` followed
    // by ` - sequence entry` is one scalar). A nested
    // sequence's continuation items are already excluded
    // by the `ind <= fold_indent` check above, since a
    // sequence established on a dash line sets the fold
    // indent to its own indent (yaml-test-suite A2M4).
    if yaml_line_has_mapping_sep(lchars, ind) {
      break
    }
    if ind < lchars.length() &&
      lchars[ind] == '?' &&
      (ind + 1 == lchars.length() || @internal.is_blank_char(lchars[ind + 1])) {
      break
    }
    // A continuation line: strip its leading whitespace
    // (spaces, then tabs as separation), cut a trailing
    // comment, and fold it in.
    let mut c = ind
    while c < lchars.length() && @internal.is_blank_char(lchars[c]) {
      c += 1
    }
    let (text, _e, com) = yaml_plain_first_line(lchars, c)
    if blanks > 0 {
      let mut b = 0
      while b < blanks {
        out.push('\n')
        b += 1
      }
      blanks = 0
    } else {
      out.push(' ')
    }
    for ch in text.to_array() {
      out.push(ch)
    }
    end_line = next
    self.pos += 1
    if com {
      break
    }
  }
  YamlPlainMulti::{ text: @internal.chars_to_string(out), end_line, end_col, }
}

///|
/// Validate a quoted scalar's continuation line `chars`
/// (line `line_no`): a line with content must be more
/// indented than `fold_indent` (yaml-test-suite QB6E).
/// `first` is the index of the first non-blank character,
/// `ind` the leading-space count, `quote` the scalar's
/// quote character. A line holding only the closing quote
/// may sit at any indent (yaml-test-suite 4CQQ).
fn yaml_check_quoted_continuation(
  chars : Array[Char],
  line_no : Int32,
  first : Int32,
  ind : Int32,
  quote : Char,
  fold_indent : Int32,
) -> Unit raise {
  let closing_only = first < chars.length() &&
    chars[first] == quote &&
    !(quote == '\'' && first + 1 < chars.length() && chars[first + 1] == '\'')
  if !closing_only && ind <= fold_indent {
    yaml_fail_at(line_no, 1, "quoted scalar continuation line is not indented")
  }
}

///|
/// Parse a quoted scalar starting at `start` on `chars`
/// (line `line`), allowing the closing quote on a following
/// line. Breaks fold to a space, one `\n` per blank line in
/// between (YAML 1.2 section 6.5), and the same folding
/// applies to the break just before the closing quote
/// (yaml-test-suite 6WPF: spec example 6.8). Trailing
/// spaces/tabs just before a break are separation whitespace
/// and are stripped. A backslash at the end of a line in a
/// double-quoted scalar folds to nothing (an escaped line
/// break), though blank lines after it still contribute one
/// `\n` each; a tab as the first character of a continuation
/// line's leading whitespace is an error (yaml-test-suite
/// DK95:1), a tab after spaces there is separation
/// whitespace, and a tab inside the content is literal.
/// (The old comment cited 4CQQ for a trailing `\n` here,
/// but 4CQQ's trailing `\n` is the `\n` escape inside the
/// quotes, not a line break.) Returns the decoded text and
/// the position just past the closing quote. Updates
/// `self.pos` to just past the scalar's last line.
/// `fold_indent` is the indent of the enclosing block (-1
/// for a document root or a flow collection): a continuation
/// line with content must be more indented than it
/// (yaml-test-suite QB6E). A line holding only the closing
/// quote may sit at any indent (yaml-test-suite 4CQQ).
fn YamlParser::parse_quoted_block(
  self : YamlParser,
  chars : Array[Char],
  line : Int32,
  start : Int32,
  fold_indent : Int32,
) -> YamlQuotedMulti raise {
  let quote = chars[start]
  let out = []
  let mut cur_line = line
  let mut cur = chars
  let mut i = start + 1
  // Pending fold separator: -1 means no line break is
  // pending; otherwise the number of blank lines seen
  // since the last content character. It is written out
  // when more content follows, and also at the closing
  // quote, where it folds the same way (one break becomes
  // a space, blank lines become one `\n` each;
  // yaml-test-suite 6WPF).
  let mut pending = -1
  // Length of `out` just past the last content character
  // that is not a literal blank: trailing spaces/tabs
  // pushed as literal characters are stripped when a
  // break is folded, but a blank produced by an escape
  // (e.g. `\x20`) is content and must be kept.
  let mut last_nonblank = 0
  while true {
    if i >= cur.length() {
      // End of this line without a closing quote: fold the
      // break and move to the next content line, counting
      // blank lines. A blank line's own whitespace is never
      // content, so it is skipped here (yaml-test-suite
      // 5GBF). Trailing spaces/tabs on this line are
      // separation whitespace, not content, so they are
      // stripped before folding (yaml-test-suite 6WPF).
      while out.length() > last_nonblank {
        ignore(out.pop())
      }
      if pending < 0 {
        pending = 0
      }
      let mut next = cur_line + 1
      if next >= self.lines.length() {
        yaml_fail_at(
          line,
          start + 1,
          if quote == '\'' {
            "unterminated single-quoted scalar"
          } else {
            "unterminated double-quoted scalar"
          },
        )
      }
      while next < self.lines.length() && yaml_is_blank_line(self.lines[next]) {
        pending += 1
        next += 1
      }
      if next >= self.lines.length() {
        yaml_fail_at(
          line,
          start + 1,
          if quote == '\'' {
            "unterminated single-quoted scalar"
          } else {
            "unterminated double-quoted scalar"
          },
        )
      }
      if self.is_doc_marker(next) {
        // A document marker line inside a quoted scalar ends
        // the document, leaving the scalar unterminated
        // (yaml-test-suite 9MQT: `... x` inside `"..."`).
        yaml_fail_at(
          line,
          start + 1,
          if quote == '\'' {
            "unterminated single-quoted scalar"
          } else {
            "unterminated double-quoted scalar"
          },
        )
      }
      let nchars = self.lines[next]
      // A continuation line: strip leading whitespace. A
      // tab first is an error; a tab after spaces is
      // separation.
      let ind = yaml_block_indent(nchars)
      if ind == 0 && ind < nchars.length() && nchars[ind] == '\t' {
        yaml_fail_at(next, 1, "tab character used for indentation")
      }
      let mut c = ind
      while c < nchars.length() && @internal.is_blank_char(nchars[c]) {
        c += 1
      }
      yaml_check_quoted_continuation(nchars, next, c, ind, quote, fold_indent)
      cur_line = next
      cur = nchars
      i = c
      continue
    }
    let c = cur[i]
    if quote == '\'' {
      if c == '\'' {
        if i + 1 < cur.length() && cur[i + 1] == '\'' {
          flush_quoted_pending(out, pending)
          pending = -1
          out.push('\'')
          last_nonblank = out.length()
          i += 2
        } else {
          // A break just before the closing quote folds the
          // same way as any other break (yaml-test-suite
          // 6WPF): one break becomes a space, blank lines
          // become one `\n` each.
          flush_quoted_pending(out, pending)
          i += 1
          self.pos = cur_line + 1
          return YamlQuotedMulti::{
            text: @internal.chars_to_string(out),
            end_line: cur_line,
            end_col: i,
          }
        }
      } else {
        flush_quoted_pending(out, pending)
        pending = -1
        out.push(c)
        if c != ' ' && c != '\t' {
          last_nonblank = out.length()
        }
        i += 1
      }
    } else if c == '"' {
      // A break just before the closing quote folds the same
      // way as any other break (yaml-test-suite 6WPF).
      flush_quoted_pending(out, pending)
      i += 1
      self.pos = cur_line + 1
      return YamlQuotedMulti::{
        text: @internal.chars_to_string(out),
        end_line: cur_line,
        end_col: i,
      }
    } else if c == '\\' {
      if i + 1 >= cur.length() {
        // A backslash at the end of the line: an escaped
        // line break, folding to nothing. Skip the break
        // and any blank lines after it, then continue on
        // the next content line. The escaped break itself
        // contributes no separator, but each blank line
        // after it still contributes one `\n` (the same
        // folding as a plain break). A space before the
        // backslash is content and is kept.
        let next = cur_line + 1
        if next >= self.lines.length() {
          yaml_fail_at(
            line,
            i + 1,
            "unterminated escape in double-quoted scalar",
          )
        }
        let mut n = next
        let mut blanks = 0
        while n < self.lines.length() && yaml_is_blank_line(self.lines[n]) {
          blanks += 1
          n += 1
        }
        if n >= self.lines.length() {
          yaml_fail_at(
            line,
            i + 1,
            "unterminated escape in double-quoted scalar",
          )
        }
        if self.is_doc_marker(n) {
          // A document marker line inside a quoted scalar ends
          // the document, leaving the scalar unterminated
          // (yaml-test-suite 9MQT).
          yaml_fail_at(line, i + 1, "unterminated double-quoted scalar")
        }
        let nchars = self.lines[n]
        let ind = yaml_block_indent(nchars)
        if ind == 0 && ind < nchars.length() && nchars[ind] == '\t' {
          yaml_fail_at(n, 1, "tab character used for indentation")
        }
        let mut cc = ind
        while cc < nchars.length() && @internal.is_blank_char(nchars[cc]) {
          cc += 1
        }
        yaml_check_quoted_continuation(nchars, n, cc, ind, quote, fold_indent)
        pending = if blanks == 0 { -1 } else { blanks }
        cur_line = n
        cur = nchars
        i = cc
        continue
      }
      flush_quoted_pending(out, pending)
      pending = -1
      let e = cur[i + 1]
      i = quoted_escape(out, cur, cur_line, i, e)
      // An escape's result is content, even when it is a
      // blank (e.g. `\x20`), so it is never stripped as
      // trailing whitespace before a break.
      last_nonblank = out.length()
    } else {
      flush_quoted_pending(out, pending)
      pending = -1
      out.push(c)
      if c != ' ' && c != '\t' {
        last_nonblank = out.length()
      }
      i += 1
    }
  } nobreak {
    yaml_fail_at(line, start + 1, "unterminated quoted scalar")
  }
}

///|
/// Write a pending fold separator into `out`: one `\n` per
/// blank line, or a single space for a plain line break.
/// `pending` is -1 when no break is pending.
fn flush_quoted_pending(out : Array[Char], pending : Int32) -> Unit {
  if pending < 0 {
    return
  }
  if pending > 0 {
    let mut b = 0
    while b < pending {
      out.push('\n')
      b += 1
    }
  } else {
    out.push(' ')
  }
}

///|
/// Handle one backslash escape in a double-quoted scalar at
/// `i` in `chars` (line `line`), where `e` is the character
/// after the backslash. Appends the decoded character to
/// `out` and returns the index just past the escape.
fn quoted_escape(
  out : Array[Char],
  chars : Array[Char],
  line : Int32,
  i : Int32,
  e : Char,
) -> Int32 raise {
  match e {
    '0' => {
      out.push('\u{0}')
      i + 2
    }
    'a' => {
      out.push('\u{7}')
      i + 2
    }
    'b' => {
      out.push('\u{8}')
      i + 2
    }
    't' | '\t' => {
      out.push('\t')
      i + 2
    }
    'n' => {
      out.push('\n')
      i + 2
    }
    'v' => {
      out.push('\u{B}')
      i + 2
    }
    'f' => {
      out.push('\u{C}')
      i + 2
    }
    'r' => {
      out.push('\r')
      i + 2
    }
    'e' => {
      out.push('\u{1B}')
      i + 2
    }
    '"' => {
      out.push('"')
      i + 2
    }
    '/' => {
      out.push('/')
      i + 2
    }
    '\\' => {
      out.push('\\')
      i + 2
    }
    ' ' => {
      out.push(' ')
      i + 2
    }
    'N' => {
      out.push('\u{85}')
      i + 2
    }
    '_' => {
      out.push('\u{A0}')
      i + 2
    }
    'L' => {
      out.push('\u{2028}')
      i + 2
    }
    'P' => {
      out.push('\u{2029}')
      i + 2
    }
    'x' => {
      let h = yaml_parse_hex(chars, line, i + 2, 2)
      out.push(@internal.int_to_char(h.value))
      h.end
    }
    'u' => {
      let h = yaml_parse_hex(chars, line, i + 2, 4)
      out.push(@internal.int_to_char(h.value))
      h.end
    }
    'U' => {
      let h = yaml_parse_hex(chars, line, i + 2, 8)
      out.push(@internal.int_to_char(h.value))
      h.end
    }
    _ => yaml_fail_at(line, i + 2, "invalid escape in double-quoted scalar")
  }
}

///|
/// Parse an anchor or alias name starting at `start` in
/// `chars` (`chars[start]` is `&` or `*`). Returns the name
/// and the index just past it. A name runs up to whitespace,
/// a comment, or a flow character.

///|
/// Index just past the anchor/alias name starting at `start`
/// (`&` or `*`): the same name rule as `yaml_parse_anchor`
/// (a `:` belongs to the name unless it is an alias mapping
/// separator with more content after it).
fn yaml_anchor_name_end(chars : Array[Char], start : Int32) -> Int32 {
  let is_alias = chars[start] == '*'
  let mut i = start + 1
  while i < chars.length() {
    let c = chars[i]
    if @internal.is_blank_char(c) ||
      c == '#' ||
      c == ',' ||
      c == '[' ||
      c == ']' ||
      c == '{' ||
      c == '}' {
      break
    }
    if c == ':' && is_alias && yaml_is_colon_sep(chars, i) {
      // A `:` in an alias name is the mapping separator when
      // followed by separation space and more content; a `:`
      // at the end of the line belongs to the name.
      let mut k = i + 1
      while k < chars.length() && @internal.is_blank_char(chars[k]) {
        k += 1
      }
      if k < chars.length() && chars[k] != '#' {
        break
      }
    }
    i += 1
  }
  i
}

///|
/// Parse an anchor (`&name`) or alias (`*name`) starting at
/// `start`. Returns the name and the index just past it. A
/// `:` is part of an anchor name (yaml-test-suite 2SXE:
/// `&a:` names the anchor `a:`); in an alias name a `:` is
/// part of the name too, except when it is the mapping
/// separator (yaml-test-suite E76Z: `*b: *a` is alias `b`
/// as a key, while 2SXE: `*a:` at the end of a line is
/// alias `a:` as a value).
fn yaml_parse_anchor(
  chars : Array[Char],
  line : Int32,
  start : Int32,
) -> (String, Int32) raise {
  let end = yaml_anchor_name_end(chars, start)
  if end == start + 1 {
    yaml_fail_at(line, start + 1, "empty anchor name")
  }
  (@internal.chars_to_string(@internal.sub_chars(chars, start + 1, end)), end)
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
  // A `#` right after the indicators is not a comment: a
  // comment must be separated from the header by a space
  // (yaml-test-suite X4QW: `># comment` is an error).
  if i < chars.length() && chars[i] == '#' {
    yaml_fail_at(
      line,
      i + 1,
      "comment must be separated from block scalar header by a space",
    )
  }
  let mut j = i
  while j < chars.length() && @internal.is_blank_char(chars[j]) {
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
    // A document marker at column 0 ends the scalar, even
    // when the content indent is 0 (yaml-test-suite W4TN,
    // spec example 9.5: the `...` after a document-level
    // literal scalar). An indented `---` / `...` line is
    // content, not a marker.
    if lchars.length() >= 3 &&
      (
        (lchars[0] == '-' && lchars[1] == '-' && lchars[2] == '-') ||
        (lchars[0] == '.' && lchars[1] == '.' && lchars[2] == '.')
      ) &&
      (lchars.length() == 3 || @internal.is_blank_char(lchars[3])) {
      break
    }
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
      // the first content line (yaml-test-suite S98Z). A
      // tab at the start of a leading blank line is already
      // rejected when the line is collected (it cannot be
      // content there, yaml-test-suite Y79Y); a tab after
      // leading spaces is content, not indentation (J3BT),
      // so it is not an error here.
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
      text: @internal.sub_chars(lchars, content_indent, lchars.length()),
      indent: ind,
      blank: false,
      line: p,
    })
    p += 1
  }
  self.pos = p
  if !found_content {
    // Content that is only blank lines: keep (`+`) preserves
    // one `\n` per blank line that is terminated by a line
    // break (yaml-test-suite JEF9, K858); clip and strip
    // give an empty string. A trailing blank line with no
    // final newline is not a complete line and contributes
    // nothing (JEF9 subtest 3).
    if chomp == 2 {
      let mut n = 0
      for l in texts {
        if l.blank &&
          (l.line < self.lines.length() - 1 || self.ends_with_newline) {
          n += 1
        }
      }
      let mut s = ""
      while n > 0 {
        s += "\n"
        n -= 1
      }
      return JsonValue::String(s)
    }
    return JsonValue::String("")
  }
  let text = if folded {
    yaml_fold_lines(texts, content_indent)
  } else {
    let sb = StringBuilder()
    for l in texts {
      if l.blank {
        // A blank line keeps the whitespace beyond the
        // content indent (yaml-test-suite L24T, R4YG): the
        // strip counts leading spaces only, so a tab after
        // the spaces is kept as content.
        for c in yaml_blank_extra(l, content_indent) {
          sb.write_char(c)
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
/// True when a block-scalar content line is more indented
/// than the content indent: either it has more leading
/// spaces, or its text (the line with the content indent
/// stripped) still starts with a blank character, which
/// happens when a tab follows the indentation spaces
/// (yaml-test-suite MJS9, spec example 6.7: a `  \t bar`
/// line is more indented and its break is preserved).
fn yaml_block_line_more(l : YamlBlockLine, content_indent : Int32) -> Bool {
  l.indent > content_indent ||
  (l.text.length() > 0 && @internal.is_blank_char(l.text[0]))
}

///|
/// The whitespace a blank block-scalar line keeps beyond
/// the content indent: the line's leading spaces, up to
/// the content indent, are stripped; the rest (extra spaces
/// or a tab after the spaces) is content (yaml-test-suite
/// R4YG, spec example 8.2; MJS9, spec example 6.7). A tab
/// after the indentation spaces is literal content, not
/// indentation (J3BT), so the strip counts spaces only.
fn yaml_blank_extra(l : YamlBlockLine, content_indent : Int32) -> Array[Char] {
  let strip = if yaml_block_indent(l.text) < content_indent {
    yaml_block_indent(l.text)
  } else {
    content_indent
  }
  @internal.sub_chars(l.text, strip, l.text.length())
}

///|
/// Fold block-scalar content lines the way `>` does. A run of
/// `k` blank lines between two content lines contributes
/// `k` line feeds, plus one more when either neighbouring
/// line is more indented than the content indent, or when
/// any blank line in the run keeps extra whitespace (such a
/// blank line is content for folding purposes); a single
/// break between two lines at the content indent folds to a
/// space (YAML 1.2 section 7.3.3). Each blank line's extra
/// whitespace is written between the line feeds that
/// surround it. Leading blank lines contribute their extra
/// whitespace plus one line feed each, and trailing blank
/// lines contribute one line feed plus their extra
/// whitespace each. The result ends with one `\n` (the
/// final line break); the caller chomps it.
fn yaml_fold_lines(
  lines : Array[YamlBlockLine],
  content_indent : Int32,
) -> String {
  let sb = StringBuilder()
  let mut prev : YamlBlockLine? = None
  let mut blanks : Array[Array[Char]] = []
  for l in lines {
    if l.blank {
      blanks.push(yaml_blank_extra(l, content_indent))
      continue
    }
    match prev {
      None =>
        // Leading blank lines: extra whitespace, then one
        // line feed each (yaml-test-suite F6MC, P2AD: the
        // break after the header is NOT preserved when the
        // first content line is more indented).
        for e in blanks {
          for c in e {
            sb.write_char(c)
          }
          sb.write_char('\n')
        }
      Some(p) => {
        // A run of blank lines between two content lines:
        // one line feed per blank line, plus one more when
        // either neighbouring line is more indented, or
        // when a blank line keeps extra whitespace
        // (yaml-test-suite 7T8X, 93WF: spec examples 8.10
        // and 6.6; MJS9, R4YG).
        let mut more = yaml_block_line_more(p, content_indent) ||
          yaml_block_line_more(l, content_indent)
        for e in blanks {
          if e.length() > 0 {
            more = true
          }
        }
        if blanks.length() == 0 && !more {
          sb.write_char(' ')
        } else {
          for e in blanks {
            sb.write_char('\n')
            for c in e {
              sb.write_char(c)
            }
          }
          if more {
            sb.write_char('\n')
          }
        }
      }
    }
    for c in l.text {
      sb.write_char(c)
    }
    prev = Some(l)
    blanks = []
  }
  // Trailing blank lines: one line feed plus extra
  // whitespace each, plus the final line break.
  for e in blanks {
    sb.write_char('\n')
    for c in e {
      sb.write_char(c)
    }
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
  let base = @internal.chars_to_string(@internal.sub_chars(chars, 0, end))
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
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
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
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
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
  if i + 3 < chars.length() &&
    !@internal.is_blank_char(chars[i + 3]) &&
    !yaml_is_value_start(chars[i + 3]) {
    return -1
  }
  let mut j = i + 3
  while j < chars.length() && @internal.is_blank_char(chars[j]) {
    j += 1
  }
  j
}

///|
/// True when the line is a `...` document end marker.
fn yaml_is_end_marker(chars : Array[Char]) -> Bool {
  let mut i = 0
  while i < chars.length() && @internal.is_blank_char(chars[i]) {
    i += 1
  }
  i + 3 <= chars.length() &&
  chars[i] == '.' &&
  chars[i + 1] == '.' &&
  chars[i + 2] == '.' &&
  (i + 3 == chars.length() || @internal.is_blank_char(chars[i + 3]))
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
  block_indent : Int32,
) -> YamlFlowResult raise {
  if depth > yaml_max_depth {
    yaml_fail_at(line, start + 1, "nesting too deep (over 100 levels)")
  }
  let saved = self.flow_block_indent
  self.flow_block_indent = block_indent
  let pos = YamlFlowPos::{ line, col: start, }
  let value = self.flow_value(pos, depth)
  self.flow_block_indent = saved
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
      // A comment must be separated from the preceding token
      // by whitespace (yaml-test-suite CVW2: `[ a, b, c,#x`
      // is an error); at the start of a line a `#` always
      // starts a comment.
      if pos.col != 0 && !@internal.is_blank_char(chars[pos.col - 1]) {
        yaml_fail_at(
          pos.line,
          pos.col + 1,
          "comment must be preceded by whitespace",
        )
      }
      pos.col = chars.length()
    } else {
      if pos.col == 0 && self.is_doc_marker(pos.line) {
        yaml_fail_at(
          pos.line,
          1,
          "unexpected document marker in flow collection",
        )
      }
      // A flow continuation line must be more indented than
      // the enclosing block (yaml-test-suite 9C9N: `flow:
      // [a,` then `b,` at column 0 is an error; VJP3).
      // Only the first significant character of a line is
      // checked: everything before it is blank.
      let mut first = 0
      while first < pos.col && @internal.is_blank_char(chars[first]) {
        first += 1
      }
      if first == pos.col &&
        pos.col <= self.flow_block_indent &&
        chars[pos.col] != ']' &&
        chars[pos.col] != '}' {
        yaml_fail_at(
          pos.line,
          pos.col + 1,
          "flow collection continuation line is not indented enough",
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
      // A quoted scalar in flow context may span lines
      // (yaml-test-suite 8UDB, spec example 7.14), so it
      // uses the multi-line parser, as block context does.
      // The enclosing block indent is not tracked in flow
      // context, so continuation lines are unchecked (-1).
      let q = self.parse_quoted_block(chars, pos.line, pos.col, -1)
      pos.line = q.end_line
      pos.col = q.end_col
      JsonValue::String(q.text)
    }
    '&' => {
      let (name, after) = yaml_parse_anchor(chars, pos.line, pos.col)
      pos.col = after
      let mut j = pos.col
      while j < chars.length() && @internal.is_blank_char(chars[j]) {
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
          @internal.is_blank_char(n) ||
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
    '!' => {
      // A tag, optionally followed by an anchor (either
      // order), then the tagged node. A tag or an anchor on
      // an alias is an error.
      let (tag, anchor, after) = yaml_parse_node_properties(
        chars,
        pos.line,
        pos.col,
        true,
        self.tag_handles,
      )
      pos.col = after
      self.flow_skip_ws(pos)
      if pos.line < self.lines.length() {
        let c2 = self.lines[pos.line][pos.col]
        if c2 == '*' {
          if tag != "" {
            yaml_fail_at(
              pos.line,
              pos.col + 1,
              "tags cannot be applied to an alias",
            )
          }
          match anchor {
            Some(_) =>
              yaml_fail_at(
                pos.line,
                pos.col + 1,
                "anchor on an alias is not allowed",
              )
            None => ()
          }
        }
      }
      let value = self.flow_value(pos, depth)
      let value = yaml_apply_tag_to_node(tag, value, pos.line)
      match anchor {
        Some(name) => self.anchors[name] = value
        None => ()
      }
      value
    }
    '%' =>
      yaml_fail_at(
        pos.line,
        pos.col + 1,
        "unexpected '%' (directives are only allowed before a document)",
      )
    _ => yaml_resolve_plain(self.flow_plain(pos))
  }
}

///|
/// Parse a flow mapping after its opening `{` has been
/// consumed. Keys are parsed by `flow_key` and converted with
/// `yaml_key_string` (a string stays itself, anything else is
/// rendered as compact JSON); a missing value is `Null`.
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
    let key_value = self.flow_key(pos, depth)
    let key = yaml_key_string(key_value)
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
  if pos.line < self.lines.length() && self.lines[pos.line][pos.col] == ',' {
    // A flow sequence cannot start with a comma
    // (yaml-test-suite 9MAG: `[ , a, b, c ]` is an error).
    yaml_fail_at(pos.line, pos.col + 1, "unexpected ',' in flow sequence")
  }
  let mut result : JsonValue = JsonValue::Null
  while true {
    // An explicit `?` key starts a single-pair mapping
    // (yaml-test-suite CT4Q: `[ ? foo\n bar : baz ]` is
    // `[{"foo bar": "baz"}]`); routing it through
    // `flow_value` would keep the `?` as part of the key.
    self.flow_skip_ws(pos)
    let starts_explicit = pos.line < self.lines.length() &&
      self.lines[pos.line][pos.col] == '?' &&
      (
        pos.col + 1 >= self.lines[pos.line].length() ||
        @internal.is_blank_char(self.lines[pos.line][pos.col + 1])
      )
    let item_start_line = pos.line
    let item_start_col = pos.col
    let item = if starts_explicit {
      self.flow_key(pos, depth + 1)
    } else {
      self.flow_value(pos, depth + 1)
    }
    // The line the item ends on: a `:` on that same line
    // is an implicit-mapping separator even when followed
    // by a plain character (yaml-test-suite C2DT), while a
    // `:` on a later line is not (yaml-test-suite ZXT5:
    // implicit flow keys must stay on one line).
    let item_line = pos.line
    self.flow_skip_ws(pos)
    if pos.line >= self.lines.length() {
      yaml_fail_at(
        pos.line - 1,
        1,
        "unexpected end of input in flow collection",
      )
    }
    let chars = self.lines[pos.line]
    // An implicit plain key is limited to one line
    // (yaml-test-suite DK4H: `[ key` then `: value ]` on
    // the next line is an error): a plain scalar that
    // started on an earlier line cannot be an implicit
    // key, even when the `:` sits where the scalar stopped.
    let start_chars = self.lines[item_start_line]
    let plain_start = item_start_col < start_chars.length() &&
      !(start_chars[item_start_col] == '\'' ||
      start_chars[item_start_col] == '"' ||
      start_chars[item_start_col] == '{' ||
      start_chars[item_start_col] == '[' ||
      start_chars[item_start_col] == '&' ||
      start_chars[item_start_col] == '!' ||
      start_chars[item_start_col] == '*' ||
      start_chars[item_start_col] == '?')
    if chars[pos.col] == ':' &&
      pos.line == item_line &&
      (!plain_start || item_start_line == item_line) {
      // A single-pair implicit mapping in a flow sequence:
      // `[key: value]` is a sequence holding one mapping
      // (yaml-test-suite 87E4, L9U5). The key is converted
      // with `yaml_key_string`, so a complex key is rendered
      // as compact JSON.
      let key = yaml_key_string(item)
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
      if pos.line < self.lines.length() && self.lines[pos.line][pos.col] == ',' {
        // An empty entry as the last entry before `]` is an
        // error (yaml-test-suite CTN5: `[ a, b, c, , ]`).
        // Probe past the empty entry's comma: if `]` follows,
        // the empty entry is last.
        let probe = YamlFlowPos::{ line: pos.line, col: pos.col + 1, }
        self.flow_skip_ws(probe)
        if probe.line < self.lines.length() &&
          self.lines[probe.line][probe.col] == ']' {
          yaml_fail_at(pos.line, pos.col + 1, "unexpected ',' in flow sequence")
        }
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
/// Parse a flow mapping key at `pos`: a quoted scalar, an
/// alias, a flow collection, an explicit `?` key, or a plain
/// scalar (the raw text). A tag and/or anchor may prefix the
/// key; the anchor is registered, the tag is validated but
/// does not change the key string. An empty key (`:` / `,` /
/// `}`) is `Null`. Returns the key as a value; callers
/// convert it with `yaml_key_string`.
fn YamlParser::flow_key(
  self : YamlParser,
  pos : YamlFlowPos,
  depth : Int32,
) -> JsonValue raise {
  self.flow_skip_ws(pos)
  if pos.line >= self.lines.length() {
    yaml_fail_at(pos.line - 1, 1, "unexpected end of input in flow collection")
  }
  let chars = self.lines[pos.line]
  let c = chars[pos.col]
  if c == ':' || c == ',' || c == '}' {
    return JsonValue::Null
  }
  if c == '?' &&
    (
      pos.col + 1 >= chars.length() ||
      @internal.is_blank_char(chars[pos.col + 1])
    ) {
    // An explicit `?` key: the key is the following node.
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
    if c2 == ':' || c2 == ',' || c2 == '}' {
      return JsonValue::Null
    }
    return self.flow_value(pos, depth)
  }
  // A tag and/or anchor may prefix the key. When there is
  // none, this returns the position unchanged.
  let (tag, anchor, after) = yaml_parse_node_properties(
    chars,
    pos.line,
    pos.col,
    true,
    self.tag_handles,
  )
  pos.col = after
  self.flow_skip_ws(pos)
  if pos.line >= self.lines.length() {
    yaml_fail_at(pos.line - 1, 1, "unexpected end of input in flow collection")
  }
  let chars2 = self.lines[pos.line]
  let c2 = chars2[pos.col]
  if c2 == ':' || c2 == ',' || c2 == '}' {
    // A tag/anchor with no key: an empty (null) key.
    let key_value = yaml_apply_tag_to_node(tag, JsonValue::Null, pos.line)
    match anchor {
      Some(name) => self.anchors[name] = JsonValue::Null
      None => ()
    }
    return key_value
  }
  let key_value : JsonValue = if c2 == '\'' || c2 == '"' {
    // A quoted key in flow context may span lines, as a
    // quoted value may (yaml-test-suite 8UDB). The
    // enclosing block indent is not tracked in flow
    // context, so continuation lines are unchecked (-1).
    let q = self.parse_quoted_block(chars2, pos.line, pos.col, -1)
    pos.line = q.end_line
    pos.col = q.end_col
    JsonValue::String(q.text)
  } else if c2 == '*' {
    if tag != "" {
      yaml_fail_at(pos.line, pos.col + 1, "tags cannot be applied to an alias")
    }
    match anchor {
      Some(_) =>
        yaml_fail_at(pos.line, pos.col + 1, "anchor on an alias is not allowed")
      None => ()
    }
    let (name, after2) = yaml_parse_anchor(chars2, pos.line, pos.col)
    pos.col = after2
    match self.anchors.get(name) {
      Some(v) => yaml_clone_value(v)
      None =>
        yaml_fail_at(pos.line, pos.col + 1, "undefined anchor '" + name + "'")
    }
  } else if c2 == '{' || c2 == '[' {
    self.flow_value(pos, depth)
  } else {
    // A plain scalar key: the raw text.
    JsonValue::String(self.flow_plain(pos))
  }
  let key_value = yaml_apply_tag_to_node(tag, key_value, pos.line)
  match anchor {
    Some(name) => self.anchors[name] = key_value
    None => ()
  }
  key_value
}

///|
/// Read a plain scalar in a flow collection, starting at
/// `pos`. The scalar ends at `,`, `}`, `]` (not consumed),
/// at a `:` followed by whitespace / `,` / `}` / `]` / the
/// end of the line (not consumed), or at the end of the
/// input. Line breaks fold to a single space, one `\n` per
/// blank line in between (YAML 1.2 section 6.5, flow
/// folding); a comment-only line after a line break ends the
/// scalar (the caller then reports the unexpected content).
/// The fold separator is only written out when more content
/// follows, so trailing breaks before a delimiter add
/// nothing. The raw text is returned (callers resolve it, or
/// use it as a mapping key). A plain scalar cannot contain
/// flow indicators, so `[` and `{` end it too.
fn YamlParser::flow_plain(self : YamlParser, pos : YamlFlowPos) -> String raise {
  let out = []
  let mut started = false
  // Pending fold separator: -1 means no line break is
  // pending; otherwise the number of blank lines seen since
  // the last content character.
  let mut pending = -1
  while pos.line < self.lines.length() {
    let chars = self.lines[pos.line]
    while pos.col < chars.length() {
      let c = chars[pos.col]
      if c == ',' || c == '}' || c == ']' || c == '[' || c == '{' {
        return @internal.chars_to_string(out)
      }
      if c == ':' {
        let is_sep = if pos.col + 1 >= chars.length() {
          true
        } else {
          let n = chars[pos.col + 1]
          @internal.is_blank_char(n) ||
          n == ',' ||
          n == '}' ||
          n == ']' ||
          yaml_is_value_start(n)
        }
        if is_sep {
          return @internal.chars_to_string(out)
        }
        flow_plain_flush(out, pending, started)
        pending = -1
        out.push(c)
        started = true
        pos.col += 1
        continue
      }
      if c == '#' && pending >= 0 {
        // A comment: skip to the end of the line; the line
        // break after it folds like any other break.
        pos.col = chars.length()
        break
      }
      if @internal.is_blank_char(c) {
        if pending < 0 {
          pending = 0
        }
        pos.col += 1
        continue
      }
      flow_plain_flush(out, pending, started)
      pending = -1
      out.push(c)
      started = true
      pos.col += 1
    }
    // End of the line: fold the line break and continue on
    // the next line.
    if pos.line + 1 >= self.lines.length() {
      return @internal.chars_to_string(out)
    }
    if pending < 0 {
      pending = 0
    }
    pos.line += 1
    pos.col = 0
    while pos.line < self.lines.length() &&
          yaml_is_blank_line(self.lines[pos.line]) {
      pending += 1
      pos.line += 1
    }
    if pos.line >= self.lines.length() {
      return @internal.chars_to_string(out)
    }
    if self.is_doc_marker(pos.line) {
      yaml_fail_at(pos.line, 1, "unexpected document marker in flow collection")
    }
    if self.is_blank_or_comment(pos.line) {
      // A comment-only line after a line break ends the
      // scalar (yaml-test-suite L1108).
      return @internal.chars_to_string(out)
    }
    // A plain scalar's continuation line inside a flow
    // collection must be more indented than the enclosing
    // block (yaml-test-suite 9C9N, VJP3).
    let mut first = 0
    let lchars = self.lines[pos.line]
    while first < lchars.length() && @internal.is_blank_char(lchars[first]) {
      first += 1
    }
    if first <= self.flow_block_indent &&
      lchars[first] != ']' &&
      lchars[first] != '}' &&
      lchars[first] != ',' {
      yaml_fail_at(
        pos.line,
        first + 1,
        "flow collection continuation line is not indented enough",
      )
    }
  }
  @internal.chars_to_string(out)
}

///|
/// Write a pending fold separator into `out` (see
/// `flow_plain`): one `\n` per blank line, or a single space
/// for a plain line break. Nothing is written when no break
/// is pending, or before the scalar's first character.
fn flow_plain_flush(out : Array[Char], pending : Int32, started : Bool) -> Unit {
  if pending < 0 || !started {
    return
  }
  if pending > 0 {
    let mut b = 0
    while b < pending {
      out.push('\n')
      b += 1
    }
  } else {
    out.push(' ')
  }
}
