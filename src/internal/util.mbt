///|
/// Shared character and line helpers for the subpackages
/// (`src/core`, `src/config`, `src/regex`, `src/site`).
/// This package is an implementation detail, not a stable
/// API: the helpers that used to be public from the main
/// package are re-exported there (see `src/reexport.mbt`),
/// and downstream code should import `src/core`,
/// `src/config`, `src/regex` or `src/site` instead.
/// Parsing works on `Array[Char]` (one Unicode scalar per element), so
/// indexing is by character, never by byte or UTF-16 code unit.
/// Tabs are expanded to spaces (tab stops of 4) when the document is
/// split into lines, so by the time these helpers run, a line contains
/// no tab characters except inside fenced code info strings (which do
/// not matter here).

///|
/// Convert an integer code point to a Char; out-of-range values
/// (surrogates, above U+10FFFF) become the replacement character.
pub fn int_to_char(n : Int32) -> Char {
  match n.to_char() {
    Some(c) => c
    None => '�'
  }
}

///|
/// ASCII space.
pub fn is_space(c : Char) -> Bool {
  c == ' '
}

///|
/// Space or tab.
pub fn is_blank_char(c : Char) -> Bool {
  c == ' ' || c == '\t'
}

///|
/// ASCII digit.
pub fn is_digit(c : Char) -> Bool {
  c >= '0' && c <= '9'
}

///|
/// ASCII letter.
pub fn is_alpha(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
}

///|
/// ASCII letter or digit.
pub fn is_alnum(c : Char) -> Bool {
  is_alpha(c) || is_digit(c)
}

///|
/// ASCII punctuation, exactly the CommonMark set:
/// `!"#$%&'()*+,-./:;<=>?@[\]^_`{|}~`.
pub fn is_ascii_punct(c : Char) -> Bool {
  c.is_ascii_punctuation()
}

///|
/// Punctuation for flanking rules: ASCII punctuation plus the common
/// Unicode punctuation characters that appear in real documents.

///|
/// Unicode whitespace for flanking rules: the ASCII set plus the
/// common Unicode spaces.
pub fn is_unicode_ws(c : Char) -> Bool {
  if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
    true
  } else {
    match c.to_int() {
      0x00A0
      | 0x1680
      | 0x2000
      | 0x2001
      | 0x2002
      | 0x2003
      | 0x2004
      | 0x2005
      | 0x2006
      | 0x2007
      | 0x2008
      | 0x2009
      | 0x200A
      | 0x2028
      | 0x2029
      | 0x202F
      | 0x205F
      | 0x3000 => true
      _ => false
    }
  }
}

///|
/// Number of leading spaces in a line.
pub fn count_leading_spaces(line : Array[Char]) -> Int32 {
  let mut n = 0
  while n < line.length() && line[n] == ' ' {
    n += 1
  }
  n
}

///|
/// True when a line is empty or contains only spaces/tabs.
pub fn is_blank_line(line : Array[Char]) -> Bool {
  for c in line {
    if c != ' ' && c != '\t' {
      return false
    }
  }
  true
}

///|
/// Copy `chars[start:end]` into a fresh array. Out-of-range ends are
/// clamped; an empty range yields an empty array.
pub fn sub_chars(
  chars : Array[Char],
  start : Int32,
  end : Int32,
) -> Array[Char] {
  let len = chars.length()
  let s = if start < 0 { 0 } else if start > len { len } else { start }
  let e = if end < 0 { 0 } else if end > len { len } else { end }
  // Pre-sized copy: pushing char by char reallocates the buffer
  // repeatedly on the JS backend, and this sits on the hot path
  // (every trim of every block goes through here).
  if e <= s {
    []
  } else {
    Array::makei(e - s, i => chars[s + i])
  }
}

///|
/// Drop leading spaces/tabs from a char array.
pub fn trim_start_chars(chars : Array[Char]) -> Array[Char] {
  let mut i = 0
  while i < chars.length() && is_blank_char(chars[i]) {
    i += 1
  }
  sub_chars(chars, i, chars.length())
}

///|
/// Drop trailing spaces/tabs from a char array.
pub fn trim_end_chars(chars : Array[Char]) -> Array[Char] {
  let mut e = chars.length()
  while e > 0 && is_blank_char(chars[e - 1]) {
    e -= 1
  }
  sub_chars(chars, 0, e)
}

///|
/// Drop leading and trailing spaces/tabs.
pub fn trim_chars(chars : Array[Char]) -> Array[Char] {
  trim_end_chars(trim_start_chars(chars))
}

///|
/// Compare two char arrays for equality.
pub fn chars_equal(a : Array[Char], b : Array[Char]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  let mut i = 0
  while i < a.length() {
    if a[i] != b[i] {
      return false
    }
    i += 1
  }
  true
}

///|
/// Lowercase ASCII letters in place (returns a new array).
pub fn ascii_lower(chars : Array[Char]) -> Array[Char] {
  Array::makei(chars.length(), i => {
    let c = chars[i]
    if c >= 'A' && c <= 'Z' {
      int_to_char(c.to_int() + 32)
    } else {
      c
    }
  })
}

///|
/// Normalize a link label the CommonMark way: collapse every run of
/// whitespace (space, tab, newline) to a single space, strip leading
/// and trailing whitespace, and case-fold.
pub fn normalize_label(chars : Array[Char]) -> Array[Char] {
  let out : Array[Char] = Array(capacity=chars.length() + 4)
  let mut i = 0
  let len = chars.length()
  // skip leading whitespace
  while i < len && is_unicode_ws(chars[i]) {
    i += 1
  }
  let mut pending_space = false
  while i < len {
    let c = chars[i]
    if is_unicode_ws(c) {
      pending_space = true
    } else {
      if pending_space && out.length() > 0 {
        out.push(' ')
      }
      pending_space = false
      push_case_folded(out, c)
    }
    i += 1
  }
  out
}

///|
/// Push the case-folded form of `c` onto `out`. Most characters
/// fold to a single lowercase character; a few (ß, ẞ, ligatures)
/// fold to several, matching the reference's
/// `toLowerCase().toUpperCase()` normalization.
fn push_case_folded(out : Array[Char], c : Char) -> Unit {
  let cp = c.to_int()
  if cp == 0xDF || cp == 0x1E9E {
    // ß and ẞ fold to "ss".
    out.push('s')
    out.push('s')
  } else if cp == 0xFB00 {
    out.push('f')
    out.push('f')
  } else if cp == 0xFB01 {
    out.push('f')
    out.push('i')
  } else if cp == 0xFB02 {
    out.push('f')
    out.push('l')
  } else if cp == 0xFB03 {
    out.push('f')
    out.push('f')
    out.push('i')
  } else if cp == 0xFB04 {
    out.push('f')
    out.push('f')
    out.push('l')
  } else if cp == 0xFB05 || cp == 0xFB06 {
    out.push('s')
    out.push('t')
  } else {
    out.push(unicode_lowercase(c))
  }
}

///|
/// Lowercase a character (Unicode case folding approximation for the
/// common scripts: ASCII, Latin-1, Greek, Cyrillic). The CommonMark
/// reference case-folds link labels with full Unicode rules; this
/// covers the scripts that occur in practice.
pub fn unicode_lowercase(c : Char) -> Char {
  let cp = c.to_int()
  if cp >= 'A'.to_int() && cp <= 'Z'.to_int() {
    int_to_char(cp + 32)
  } else if cp >= 0xC0 && cp <= 0xDE && cp != 0xD7 {
    int_to_char(cp + 32)
  } else if cp >= 0x391 && cp <= 0x3AB && cp != 0x3A2 {
    int_to_char(cp + 32)
  } else if cp >= 0x400 && cp <= 0x40F {
    int_to_char(cp + 80)
  } else if cp >= 0x410 && cp <= 0x42F {
    int_to_char(cp + 32)
  } else {
    c
  }
}

///|
/// True when `chars` starts with `prefix` (case-insensitive ASCII).
pub fn starts_with_ignore_case(chars : Array[Char], prefix : String) -> Bool {
  let p = prefix.to_array()
  if chars.length() < p.length() {
    return false
  }
  let mut i = 0
  while i < p.length() {
    let a = chars[i]
    let b = p[i]
    let al = if a >= 'A' && a <= 'Z' { int_to_char(a.to_int() + 32) } else { a }
    let bl = if b >= 'A' && b <= 'Z' { int_to_char(b.to_int() + 32) } else { b }
    if al != bl {
      return false
    }
    i += 1
  }
  true
}

///|
/// True when `chars[start..]` starts with `prefix`, compared in
/// place without copying the remaining text.
pub fn chars_start_with_at(
  chars : Array[Char],
  start : Int32,
  prefix : String,
) -> Bool {
  let p = prefix.to_array()
  if start < 0 || chars.length() - start < p.length() {
    return false
  }
  let mut i = 0
  while i < p.length() {
    if chars[start + i] != p[i] {
      return false
    }
    i += 1
  }
  true
}

///|
/// Convert a char array to a String.
pub fn chars_to_string(chars : Array[Char]) -> String {
  String::from_array(chars)
}

///|
/// Append every char of `src` to `dst`.
pub fn push_chars(dst : Array[Char], src : Array[Char]) -> Unit {
  dst.reserve_capacity(dst.length() + src.length())
  for c in src {
    dst.push(c)
  }
}

///|
/// Append `src[start:end]` (clamped) to `dst` without building
/// the intermediate slice first.
pub fn push_sub_chars(
  dst : Array[Char],
  src : Array[Char],
  start : Int32,
  end : Int32,
) -> Unit {
  let len = src.length()
  let s = if start < 0 { 0 } else if start > len { len } else { start }
  let e = if end < 0 { 0 } else if end > len { len } else { end }
  if e > s {
    dst.reserve_capacity(dst.length() + (e - s))
    let mut i = s
    while i < e {
      dst.push(src[i])
      i += 1
    }
  }
}

///|
/// Split the document into lines and expand tabs. A byte order mark
/// at the very start is dropped. Line endings `\n`, `\r\n` and `\r`
/// are all accepted.
pub fn split_lines(input : String) -> Array[Array[Char]] {
  let chars = input.to_array()
  let len = chars.length()
  let mut start = 0
  if len > 0 && chars[0].to_int() == 0xFEFF {
    start = 1
  }
  let lines : Array[Array[Char]] = Array(capacity=len / 24 + 2)
  let mut i = start
  while true {
    // Find the end of this line, noting in the same pass whether
    // it needs tab expansion or NUL replacement. A line with
    // neither is copied as one pre-sized slice; only lines that
    // need rewriting take the char-by-char path below.
    let line_start = i
    let mut clean = true
    let mut leading = true
    while i < len && chars[i] != '\n' && chars[i] != '\r' {
      let c = chars[i]
      if c.to_int() == 0 || (c == '\t' && leading) {
        clean = false
      }
      if c != ' ' {
        leading = false
      }
      i += 1
    }
    if clean {
      lines.push(Array::makei(i - line_start, j => chars[line_start + j]))
    } else {
      let line : Array[Char] = Array(capacity=i - line_start + 4)
      let mut col = 0
      let mut lead = true
      let mut j = line_start
      while j < i {
        let c = chars[j]
        if c == '\t' && lead {
          // Tabs in leading whitespace expand to spaces (tab
          // stops of 4); internal tabs pass through literally.
          let spaces = 4 - col % 4
          let mut m = 0
          while m < spaces {
            line.push(' ')
            m += 1
          }
          col += spaces
        } else if c.to_int() == 0 {
          // NUL becomes U+FFFD.
          line.push('\u{FFFD}')
          col += 1
          lead = false
        } else {
          if c != ' ' {
            lead = false
          }
          line.push(c)
          col += 1
        }
        j += 1
      }
      lines.push(line)
    }
    if i >= len {
      break
    }
    // Consume the line ending (`\n`, `\r\n` or `\r`).
    if chars[i] == '\r' && i + 1 < len && chars[i + 1] == '\n' {
      i += 2
    } else {
      i += 1
    }
    if i >= len {
      // A trailing line ending does not create an extra empty
      // line, but an empty document still yields one empty line.
      if lines.length() == 0 {
        lines.push([])
      }
      break
    }
  }
  lines
}

///|
/// Lexicographic (Unicode scalar by scalar) comparison of two
/// strings: compare character by character; a strict prefix is
/// smaller. (The built-in `String` ordering compares length
/// first, which is not the order toml-test's JSON keys use.)
pub fn compare_strings_lex(a : String, b : String) -> Int32 {
  let ac = a.to_array()
  let bc = b.to_array()
  let mut i = 0
  while i < ac.length() && i < bc.length() {
    if ac[i] != bc[i] {
      return if ac[i].to_int() < bc[i].to_int() { -1 } else { 1 }
    }
    i += 1
  }
  if ac.length() == bc.length() {
    0
  } else if ac.length() < bc.length() {
    -1
  } else {
    1
  }
}

///|
/// Escape a string for use inside a JSON string literal.
pub fn json_escape(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    let cp = c.to_int()
    if c == '"' {
      sb.write_string("\\\"")
    } else if c == '\\' {
      sb.write_string("\\\\")
    } else if c == '\n' {
      sb.write_string("\\n")
    } else if c == '\r' {
      sb.write_string("\\r")
    } else if c == '\t' {
      sb.write_string("\\t")
    } else if cp < 0x20 {
      sb.write_string("\\u00" + hex2(cp))
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// Two uppercase hex digits for a byte value.
pub fn hex2(n : Int32) -> String {
  let digits = "0123456789ABCDEF".to_array()
  let hi = digits[(n >> 4) & 0xF]
  let lo = digits[n & 0xF]
  String::from_array([hi, lo])
}
