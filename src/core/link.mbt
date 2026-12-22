///|
/// Link label, destination and title parsing, shared by the block
/// parser (link reference definitions) and the inline parser
/// (inline and reference links). All functions work on `Array[Char]`
/// and return the parsed value plus the position just past it.

///|
/// Find a run of exactly `n` backticks at or after `start`.
/// Returns the index of the run, or None.
fn find_backtick_run(chars : Array[Char], start : Int32, n : Int32) -> Int32? {
  let len = chars.length()
  let mut i = start
  while i < len {
    if chars[i] == '`' {
      let mut j = i
      while j < len && chars[j] == '`' {
        j += 1
      }
      if j - i == n {
        return Some(i)
      }
      i = j
    } else {
      i += 1
    }
  }
  None
}

///|
/// Parse a link label starting at `pos` (which must point at `[`).
/// Follows the CommonMark reference regex
/// `\[(?:[^\\\]\[]|\\.){0,1000}\]`: no nested unescaped `[` or `]`,
/// no code-span skipping, at most 999 content characters. Returns the
/// label's characters (escapes resolved) and the position just past
/// the closing `]`.
pub fn parse_link_label(
  chars : Array[Char],
  pos : Int32,
) -> (Array[Char], Int32)? {
  if pos >= chars.length() || chars[pos] != '[' {
    return None
  }
  let label = []
  let mut i = pos + 1
  let len = chars.length()
  while i < len {
    let c = chars[i]
    // Backslash escapes are kept raw in the label: the reference
    // normalizes the raw label text (escapes are not resolved for
    // lookup), so `[foo\!]` and `[foo!]` are different labels.
    if c == '\\' && i + 1 < len {
      label.push(c)
      label.push(chars[i + 1])
      i += 2
    } else if c == '[' {
      return None
    } else if c == ']' {
      if label.length() > 999 {
        return None
      }
      return Some((label, i + 1))
    } else {
      label.push(c)
      i += 1
    }
  }
  None
}

///|
/// Skip spaces and tabs starting at `pos`. Returns the new position.
pub fn skip_spaces(chars : Array[Char], pos : Int32) -> Int32 {
  let mut i = pos
  while i < chars.length() && (chars[i] == ' ' || chars[i] == '\t') {
    i += 1
  }
  i
}

///|
/// Skip spaces, tabs and newlines starting at `pos`, but stop (and
/// report failure) on a blank line: at most one newline may be
/// crossed, and it must be followed by non-blank content on the next
/// line. Returns the new position, or None on a blank line.
pub fn skip_ws_no_blank(chars : Array[Char], pos : Int32) -> Int32? {
  let mut i = skip_spaces(chars, pos)
  if i < chars.length() && chars[i] == '\n' {
    let j = skip_spaces(chars, i + 1)
    if j < chars.length() && chars[j] == '\n' {
      return None
    }
    i = j
  }
  Some(i)
}

///|
/// Parse a link destination starting at `pos`. Returns the destination
/// string (escapes resolved, `<...>` unwrapped) and the position just
/// past it. Returns None when there is no valid destination here.
pub fn parse_link_destination(
  chars : Array[Char],
  pos : Int32,
) -> (String, Int32)? {
  let len = chars.length()
  if pos >= len {
    return None
  }
  if chars[pos] == '<' {
    let dest = []
    let mut i = pos + 1
    while i < len {
      let c = chars[i]
      if c == '\n' || c == '<' {
        return None
      }
      if c.to_int() < 0x20 || c.to_int() == 0x7F {
        return None
      }
      if c == '>' {
        return Some((@internal.chars_to_string(dest), i + 1))
      }
      if c == '\\' && i + 1 < len && @internal.is_ascii_punct(chars[i + 1]) {
        dest.push(chars[i + 1])
        i += 2
      } else {
        dest.push(c)
        i += 1
      }
    }
    None
  } else {
    let dest = []
    let mut i = pos
    let mut depth = 0
    while i < len {
      let c = chars[i]
      if c == ' ' || c == '\t' || c == '\n' {
        break
      }
      if c.to_int() < 0x20 || c.to_int() == 0x7F {
        return None
      }
      if c == '\\' && i + 1 < len && @internal.is_ascii_punct(chars[i + 1]) {
        dest.push(chars[i + 1])
        i += 2
      } else if c == '(' {
        depth += 1
        dest.push(c)
        i += 1
      } else if c == ')' {
        if depth == 0 {
          break
        }
        depth -= 1
        dest.push(c)
        i += 1
      } else {
        dest.push(c)
        i += 1
      }
    }
    if dest.length() == 0 || depth != 0 {
      return None
    }
    Some((@internal.chars_to_string(dest), i))
  }
}

///|
/// Parse a link title starting at `pos`. The title must start with
/// `"`, `'` or `(`. All three forms may span lines, but a title may
/// not contain a blank line. Returns the title string (escapes
/// resolved, entities still raw — callers decode them) and the
/// position just past it, or None.
pub fn parse_link_title(chars : Array[Char], pos : Int32) -> (String, Int32)? {
  let len = chars.length()
  if pos >= len {
    return None
  }
  let open = chars[pos]
  let close = match open {
    '"' => '"'
    '\'' => '\''
    '(' => ')'
    _ => return None
  }
  let title = []
  let mut i = pos + 1
  while i < len {
    let c = chars[i]
    if c == '\n' {
      // A blank line inside a title is not allowed.
      let mut j = i + 1
      while j < len && (chars[j] == ' ' || chars[j] == '\t') {
        j += 1
      }
      if j < len && chars[j] == '\n' {
        return None
      }
      title.push(c)
      i += 1
      continue
    }
    if c == close {
      return Some((@internal.chars_to_string(title), i + 1))
    }
    if open == '(' && c == '(' {
      return None
    }
    if c == '\\' && i + 1 < len && @internal.is_ascii_punct(chars[i + 1]) {
      title.push(chars[i + 1])
      i += 2
    } else {
      title.push(c)
      i += 1
    }
  }
  None
}

///|
/// Resolve backslash escapes (`\` + ASCII punctuation) and HTML
/// entities in a string, as the reference's `unescapeString` does
/// (used for fenced code info strings).
pub fn unescape_string(s : String) -> String {
  let chars = s.to_array()
  let out = []
  let len = chars.length()
  let mut i = 0
  while i < len {
    let c = chars[i]
    if c == '\\' && i + 1 < len && @internal.is_ascii_punct(chars[i + 1]) {
      out.push(chars[i + 1])
      i += 2
    } else {
      out.push(c)
      i += 1
    }
  }
  decode_entities(@internal.chars_to_string(out))
}

///|
/// Decode HTML entities (`&name;`, `&#123;`, `&#x1F600;`) in a string,
/// leaving unknown or malformed entities literal. Numeric entities
/// are limited to 7 decimal digits / 6 hex digits (longer runs are
/// not entities); code points 0, surrogates and values above
/// U+10FFFF become U+FFFD.
pub fn decode_entities(s : String) -> String {
  if !s.contains("&") {
    return s
  }
  let chars = s.to_array()
  let out = []
  let len = chars.length()
  let mut i = 0
  while i < len {
    let c = chars[i]
    if c != '&' {
      out.push(c)
      i += 1
      continue
    }
    match parse_entity(chars, i) {
      Some((decoded, after)) => {
        for ch in decoded {
          out.push(ch)
        }
        i = after
      }
      None => {
        out.push(c)
        i += 1
      }
    }
  }
  @internal.chars_to_string(out)
}
