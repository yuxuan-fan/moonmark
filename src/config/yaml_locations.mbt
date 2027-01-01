///|
/// Source locations for YAML mapping keys: where each key
/// sits in the input, so tools built on `yaml_parse_all`
/// (manifest auditors, linters, editors) can point at the
/// exact line instead of just naming the path.
///
/// Scope, stated plainly: block-style mappings and sequences
/// are located, including `- key: value` sequence items,
/// nested sequences (`- - key: value`) and nested blocks,
/// plus keys inside single-line flow collections (`{a: 1}`,
/// `[{b: 2}]`). Explicit `? key` entries are not reported,
/// and block scalar or multi-line quoted scalar content is
/// never mistaken for keys. Duplicate keys are reported at
/// every occurrence — including one whose value is
/// separated by a tab (`key:\tvalue`) — and quoted keys
/// are reported decoded (`"vis\u0069bility"` as
/// `visibility`), matching the parsed key. A merge key is
/// reported literally as `<<` — merged keys are not
/// expanded into the path.
/// The input is first validated with `yaml_parse_all`, so
/// invalid YAML returns the parser's error rather than
/// locations.

///|
/// One located mapping key: dotted `path` (sequence indices
/// as `[i]`, e.g. `spec.containers[0].image`), the `key`
/// itself, its 0-based `document` index in the stream, and
/// the 1-based `line` / `column` of the key's first
/// character.
pub(all) struct YamlKeyLocation {
  document : Int32
  path : String
  key : String
  line : Int32
  column : Int32
}

///|
/// Locate every block-style mapping key in `input`.
pub fn yaml_key_locations(
  input : String,
) -> Result[Array[YamlKeyLocation], String] {
  match yaml_parse_all(input) {
    Err(e) => Err(e)
    Ok(_) => Ok(scan_yaml_key_locations(input))
  }
}

///|
/// One open block level while scanning: its indent, the path
/// prefix it contributes, and (for sequences) the next item
/// index.
priv struct YamlLocLevel {
  indent : Int32
  path : String
  mut seq_index : Int32
  is_seq : Bool
  is_item_map : Bool
}

///|
/// Strip a trailing comment (` #...`) outside quotes, for
/// key detection only.
fn yaml_loc_strip_comment(chars : Array[Char]) -> Array[Char] {
  let mut in_single = false
  let mut in_double = false
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '\'' && !in_double {
      in_single = !in_single
    } else if c == '"' && !in_single {
      in_double = !in_double
    } else if c == '#' &&
      !in_single &&
      !in_double &&
      (i == 0 || chars[i - 1] == ' ' || chars[i - 1] == '\t') {
      return @internal.sub_chars(chars, 0, i)
    }
    i += 1
  }
  chars
}

///|
/// If `chars[start:]` begins a mapping key (`key:` followed
/// by blank or end), return (key, index just past ':').
/// Quoted keys are decoded exactly as the parser decodes
/// them (escapes, doubled single quotes). Blank means
/// space or tab: `key:\tvalue` is a mapping entry, so its
/// key is reported like any other. Plain keys stop at the
/// first `: ` / trailing `:`; a `:` glued to other text
/// (a URL, a time) is not a key separator.
fn yaml_loc_key_at(chars : Array[Char], start : Int32) -> (String, Int32)? {
  if start >= chars.length() {
    return None
  }
  let first = chars[start]
  if first == '"' || first == '\'' {
    // The input already passed `yaml_parse_all`, so a
    // quoted key here decodes; a failure means this quote
    // does not start a same-line key.
    let parsed = Some(yaml_parse_quoted(chars, 0, start)) catch { _ => None }
    match parsed {
      None => return None
      Some(quoted) => {
        let mut j = quoted.end
        while j < chars.length() && @internal.is_blank_char(chars[j]) {
          j += 1
        }
        if j < chars.length() &&
          chars[j] == ':' &&
          (j + 1 >= chars.length() || @internal.is_blank_char(chars[j + 1])) {
          return Some((quoted.text, j + 1))
        }
        return None
      }
    }
  }
  let mut i = start
  while i < chars.length() {
    if chars[i] == ':' &&
      (i + 1 >= chars.length() || @internal.is_blank_char(chars[i + 1])) {
      let raw = @internal.chars_to_string(@internal.sub_chars(chars, start, i))
      let key = yaml_loc_trim(raw)
      if key == "" ||
        key.contains("[") ||
        key.contains("{") ||
        key.contains("]") ||
        key.contains("}") {
        return None
      }
      return Some((key, i + 1))
    }
    i += 1
  }
  None
}

///|
fn yaml_loc_trim(s : String) -> String {
  let chars = s.to_array()
  let mut lo = 0
  let mut hi = chars.length()
  while lo < hi && (chars[lo] == ' ' || chars[lo] == '\t') {
    lo += 1
  }
  while hi > lo && (chars[hi - 1] == ' ' || chars[hi - 1] == '\t') {
    hi -= 1
  }
  String::from_array(@internal.sub_chars(chars, lo, hi))
}

///|
/// Join a path prefix and a key.
fn yaml_loc_join(prefix : String, key : String) -> String {
  if prefix == "" {
    key
  } else {
    prefix + "." + key
  }
}

///|
/// The line scanner. Tracks a stack of block levels by
/// indent; document markers reset it.
fn scan_yaml_key_locations(input : String) -> Array[YamlKeyLocation] {
  let out : Array[YamlKeyLocation] = []
  let lines = input.split("\n").to_array()
  let mut document = 0
  let mut seen_content = false
  let levels : Array[YamlLocLevel] = []
  // Indent of an open block scalar (`|` / `>`), or -1. Lines
  // deeper than it are scalar content, never keys.
  let mut block_scalar_indent = -1
  // Quote character code of an open multi-line quoted
  // scalar value, or 0. Continuation lines are scalar
  // content, never keys, until the quote closes.
  let mut open_quote = 0
  for line_idx, raw_line in lines {
    let line_no = line_idx + 1
    let mut chars = raw_line.to_array()
    if chars.length() > 0 && chars[chars.length() - 1] == '\r' {
      chars = @internal.sub_chars(chars, 0, chars.length() - 1)
    }
    if open_quote != 0 {
      if yaml_loc_quote_closes(chars, open_quote) {
        open_quote = 0
      }
      continue
    }
    let trimmed = yaml_loc_trim(@internal.chars_to_string(chars))
    if trimmed == "" || trimmed.has_prefix("#") {
      continue
    }
    if trimmed == "---" || trimmed.has_prefix("--- ") {
      if seen_content {
        document += 1
      }
      seen_content = true
      levels.clear()
      block_scalar_indent = -1
      if trimmed == "---" {
        continue
      }
      // Content on the marker line: fall through with the
      // content part only (column offset preserved below by
      // scanning the original line for the key).
    }
    if trimmed == "..." {
      levels.clear()
      block_scalar_indent = -1
      continue
    }
    if trimmed.has_prefix("%") {
      continue
    }
    seen_content = true
    // Indent (spaces; tabs are not valid YAML indentation).
    let mut indent = 0
    while indent < chars.length() && chars[indent] == ' ' {
      indent += 1
    }
    if block_scalar_indent >= 0 {
      if indent > block_scalar_indent {
        continue
      }
      block_scalar_indent = -1
    }
    let content = yaml_loc_strip_comment(chars)
    let mut pos = indent
    // Document marker with inline content: skip `--- `.
    if trimmed.has_prefix("--- ") {
      pos = indent + 4
      while pos < content.length() && content[pos] == ' ' {
        pos += 1
      }
    }
    // Sequence item? A line may open several nested
    // sequences at once (`- - key: value`); loop over the
    // dashes, each inner sequence parented on the outer
    // item's path.
    let is_item = pos < content.length() &&
      content[pos] == '-' &&
      (pos + 1 >= content.length() || @internal.is_blank_char(content[pos + 1]))
    if is_item {
      let mut dash_pos = pos
      let mut forced_parent : String? = None
      while true {
        // Pop levels deeper than this dash, then find or
        // open the sequence level at this indent. Without a
        // forced parent, the sequence nests under the last
        // key at a shallower (or equal, indentless) level.
        while levels.length() > 0 &&
              levels[levels.length() - 1].indent > dash_pos {
          ignore(levels.pop())
        }
        let existing = levels.length() > 0 &&
          levels[levels.length() - 1].indent == dash_pos &&
          levels[levels.length() - 1].is_seq
        let parent_path = match forced_parent {
          Some(parent) => parent
          None =>
            if levels.length() > 0 {
              levels[levels.length() - 1].path
            } else {
              ""
            }
        }
        let level = if existing {
          levels[levels.length() - 1]
        } else {
          let created = YamlLocLevel::{
            indent: dash_pos,
            path: parent_path,
            seq_index: 0,
            is_seq: true,
            is_item_map: false,
          }
          levels.push(created)
          created
        }
        let item_path = level.path + "[" + level.seq_index.to_string() + "]"
        level.seq_index += 1
        // `- key: value`: the mapping starts after the dash.
        let mut key_pos = dash_pos + 1
        while key_pos < content.length() &&
              @internal.is_blank_char(content[key_pos]) {
          key_pos += 1
        }
        if key_pos < content.length() &&
          content[key_pos] == '-' &&
          (
            key_pos + 1 >= content.length() ||
            @internal.is_blank_char(content[key_pos + 1])
          ) {
          forced_parent = Some(item_path)
          dash_pos = key_pos
          continue
        }
        match yaml_loc_key_at(content, key_pos) {
          Some((key, after)) => {
            out.push(YamlKeyLocation::{
              document,
              path: yaml_loc_join(item_path, key),
              key,
              line: line_no,
              column: key_pos + 1,
            })
            // The item's mapping level sits at key_pos indent.
            levels.push(YamlLocLevel::{
              indent: key_pos,
              path: item_path,
              seq_index: 0,
              is_seq: false,
              is_item_map: true,
            })
            if yaml_loc_opens_block_scalar(content, after) {
              block_scalar_indent = dash_pos
            }
            open_quote = yaml_loc_value_open_quote(content, after)
            yaml_loc_flow_keys(
              content,
              after,
              yaml_loc_join(item_path, key),
              document,
              line_no,
              out,
            )
          }
          None => {
            if yaml_loc_opens_block_scalar(content, key_pos) {
              block_scalar_indent = dash_pos
            }
            open_quote = yaml_loc_value_open_quote(content, key_pos)
          }
        }
        break
      }
      continue
    }
    // Mapping key?
    match yaml_loc_key_at(content, pos) {
      Some((key, after)) => {
        while levels.length() > 0 && levels[levels.length() - 1].indent > indent {
          ignore(levels.pop())
        }
        // A mapping level at this indent gives the prefix;
        // otherwise the prefix is the nearest shallower
        // level's path plus its last key — tracked by pushing
        // a level for every key that opens a nested block.
        let prefix = yaml_loc_prefix_for(levels, indent)
        let path = yaml_loc_join(prefix, key)
        out.push(YamlKeyLocation::{
          document,
          path,
          key,
          line: line_no,
          column: pos + 1,
        })
        // Remember this key as the parent for deeper lines.
        // Replace a previous sibling-parent level at the same
        // indent so paths follow the latest key.
        if levels.length() > 0 &&
          levels[levels.length() - 1].indent == indent &&
          !levels[levels.length() - 1].is_seq &&
          !levels[levels.length() - 1].is_item_map {
          ignore(levels.pop())
        }
        levels.push(YamlLocLevel::{
          indent,
          path,
          seq_index: 0,
          is_seq: false,
          is_item_map: false,
        })
        if yaml_loc_opens_block_scalar(content, after) {
          block_scalar_indent = indent
        }
        open_quote = yaml_loc_value_open_quote(content, after)
        yaml_loc_flow_keys(content, after, path, document, line_no, out)
      }
      // A bare quoted scalar line (a nested scalar value):
      // its continuation lines are not keys either.
      None => open_quote = yaml_loc_value_open_quote(content, pos)
    }
  }
  out
}

///|
/// Path prefix for a key at `indent`: the path of the
/// nearest level shallower than it (its parent key or
/// sequence item), or "" at the root.
fn yaml_loc_prefix_for(levels : Array[YamlLocLevel], indent : Int32) -> String {
  let mut i = levels.length() - 1
  while i >= 0 {
    if levels[i].indent < indent ||
      (levels[i].indent == indent && levels[i].is_item_map) {
      return levels[i].path
    }
    i -= 1
  }
  ""
}

///|
/// True when the value after a key (or dash) is a block
/// scalar header (`|`, `>`, with chomping/indent modifiers).
fn yaml_loc_opens_block_scalar(content : Array[Char], from : Int32) -> Bool {
  let mut i = from
  while i < content.length() && @internal.is_blank_char(content[i]) {
    i += 1
  }
  if i >= content.length() || (content[i] != '|' && content[i] != '>') {
    return false
  }
  i += 1
  while i < content.length() &&
        (
          content[i] == '+' ||
          content[i] == '-' ||
          (content[i] >= '0' && content[i] <= '9')
        ) {
    i += 1
  }
  while i < content.length() && @internal.is_blank_char(content[i]) {
    i += 1
  }
  i >= content.length()
}

///|
/// If the value at `from` is a quoted scalar (after an
/// optional anchor/tag) whose closing quote is not on this
/// line, return the quote's character code; otherwise 0.
/// Apostrophes inside plain scalars never open a quote:
/// only a quote at the value's first character counts.
fn yaml_loc_value_open_quote(content : Array[Char], from : Int32) -> Int32 {
  let mut i = from
  while i < content.length() && @internal.is_blank_char(content[i]) {
    i += 1
  }
  // Skip anchor (`&name`) and tag (`!!str`, `!<...>`) tokens.
  while i < content.length() && (content[i] == '&' || content[i] == '!') {
    while i < content.length() && !@internal.is_blank_char(content[i]) {
      i += 1
    }
    while i < content.length() && @internal.is_blank_char(content[i]) {
      i += 1
    }
  }
  if i >= content.length() || (content[i] != '"' && content[i] != '\'') {
    return 0
  }
  let quote = content[i]
  i += 1
  while i < content.length() {
    if quote == '"' && content[i] == '\\' {
      i += 2
      continue
    }
    if content[i] == quote {
      // A doubled single quote is an escaped quote.
      if quote == '\'' && i + 1 < content.length() && content[i + 1] == '\'' {
        i += 2
        continue
      }
      return 0
    }
    i += 1
  }
  quote.to_int()
}

///|
/// True when `chars` contains the closing quote for an
/// open multi-line quoted scalar.
fn yaml_loc_quote_closes(chars : Array[Char], quote_code : Int32) -> Bool {
  let mut i = 0
  while i < chars.length() {
    if quote_code == 34 && chars[i] == '\\' {
      i += 2
      continue
    }
    if chars[i].to_int() == quote_code {
      if quote_code == 39 &&
        i + 1 < chars.length() &&
        chars[i + 1].to_int() == 39 {
        i += 2
        continue
      }
      return true
    }
    i += 1
  }
  false
}

///|
/// Locate keys inside a single-line flow value starting at
/// or after `from` (`{a: 1, b: {c: 2}}`, `[{d: 3}]`),
/// under path `prefix`. Plain scalars are skipped; quoted
/// strings never produce keys.
fn yaml_loc_flow_keys(
  content : Array[Char],
  from : Int32,
  prefix : String,
  document : Int32,
  line_no : Int32,
  out : Array[YamlKeyLocation],
) -> Unit {
  let mut i = from
  while i < content.length() && @internal.is_blank_char(content[i]) {
    i += 1
  }
  if i < content.length() && (content[i] == '{' || content[i] == '[') {
    ignore(yaml_loc_flow_value(content, i, prefix, document, line_no, out))
  }
}

///|
/// Parse one flow value at `i`; returns the index just
/// past it. Maps report their keys, sequences index items.
fn yaml_loc_flow_value(
  content : Array[Char],
  start : Int32,
  prefix : String,
  document : Int32,
  line_no : Int32,
  out : Array[YamlKeyLocation],
) -> Int32 {
  let mut i = start
  while i < content.length() && @internal.is_blank_char(content[i]) {
    i += 1
  }
  if i >= content.length() {
    return i
  }
  if content[i] == '{' {
    i += 1
    while i < content.length() {
      while i < content.length() &&
            (@internal.is_blank_char(content[i]) || content[i] == ',') {
        i += 1
      }
      if i >= content.length() || content[i] == '}' {
        return i + 1
      }
      // Key: quoted or plain up to ':'.
      let key_start = i
      let mut key = ""
      if content[i] == '"' || content[i] == '\'' {
        // Decoded like the parser decodes it, so an
        // escaped flow key matches the parsed key.
        let parsed = Some(yaml_parse_quoted(content, 0, i)) catch { _ => None }
        match parsed {
          Some(quoted) => {
            key = quoted.text
            i = quoted.end
          }
          None => i = content.length()
        }
      } else {
        while i < content.length() &&
              content[i] != ':' &&
              content[i] != ',' &&
              content[i] != '}' {
          i += 1
        }
        key = yaml_loc_trim(
          @internal.chars_to_string(@internal.sub_chars(content, key_start, i)),
        )
      }
      while i < content.length() && @internal.is_blank_char(content[i]) {
        i += 1
      }
      if i < content.length() && content[i] == ':' && key != "" {
        let path = yaml_loc_join(prefix, key)
        out.push(YamlKeyLocation::{
          document,
          path,
          key,
          line: line_no,
          column: key_start + 1,
        })
        i = yaml_loc_flow_value(content, i + 1, path, document, line_no, out)
      } else {
        // Set-style entry without a value; skip it.
        i = yaml_loc_flow_skip(content, i)
      }
    }
    return i
  }
  if content[i] == '[' {
    i += 1
    let mut index = 0
    while i < content.length() {
      while i < content.length() &&
            (@internal.is_blank_char(content[i]) || content[i] == ',') {
        i += 1
      }
      if i >= content.length() || content[i] == ']' {
        return i + 1
      }
      let item_prefix = prefix + "[" + index.to_string() + "]"
      index += 1
      i = yaml_loc_flow_value(content, i, item_prefix, document, line_no, out)
    }
    return i
  }
  yaml_loc_flow_skip(content, i)
}

///|
/// Skip one plain/quoted flow scalar.
fn yaml_loc_flow_skip(content : Array[Char], start : Int32) -> Int32 {
  let mut i = start
  while i < content.length() && @internal.is_blank_char(content[i]) {
    i += 1
  }
  if i < content.length() && (content[i] == '"' || content[i] == '\'') {
    let quote = content[i]
    i += 1
    while i < content.length() && content[i] != quote {
      if quote == '"' && content[i] == '\\' {
        i += 1
      }
      i += 1
    }
    if i < content.length() {
      i += 1
    }
    return i
  }
  while i < content.length() &&
        content[i] != ',' &&
        content[i] != '}' &&
        content[i] != ']' {
    i += 1
  }
  i
}
