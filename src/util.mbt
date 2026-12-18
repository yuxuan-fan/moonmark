///|
/// Shared character and line helpers for the block and inline parsers.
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
  let out = []
  let mut i = s
  while i < e {
    out.push(chars[i])
    i += 1
  }
  out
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
  let out = []
  for c in chars {
    if c >= 'A' && c <= 'Z' {
      out.push(int_to_char(c.to_int() + 32))
    } else {
      out.push(c)
    }
  }
  out
}

///|
/// Normalize a link label the CommonMark way: collapse every run of
/// whitespace (space, tab, newline) to a single space, strip leading
/// and trailing whitespace, and case-fold.
pub fn normalize_label(chars : Array[Char]) -> Array[Char] {
  let out = []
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
  for c in src {
    dst.push(c)
  }
}
