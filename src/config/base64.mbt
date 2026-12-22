///|
/// Base64 (RFC 4648) validation and decoding, for the JSON
/// Schema `contentEncoding` keyword (see `schema.mbt`), plus
/// the strict UTF-8 decoding that turns decoded bytes back
/// into a MoonBit string for `contentMediaType` /
/// `contentSchema`.
///
/// No line breaks are allowed: the canonical base64 form
/// has none, and the JSON Schema test suite treats embedded
/// whitespace as invalid. The empty string is valid base64
/// (it decodes to zero bytes).
///
/// ```moonbit
/// @moonmark.base64_is_valid("aGVsbG8=")
/// // true
/// @moonmark.base64_is_valid("aGVsbG8")
/// // false
/// @moonmark.base64_decode("aGVsbG8=")
/// // Ok([104, 101, 108, 108, 111])
/// ```

///|
/// True when `s` is valid canonical base64.
pub fn base64_is_valid(s : String) -> Bool {
  match base64_decode(s) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
/// The 6-bit value of a base64 alphabet character, or -1
/// when `c` is not one (`=` is not an alphabet character).
fn base64_value(c : Char) -> Int32 {
  if c >= 'A' && c <= 'Z' {
    c.to_int() - 'A'.to_int()
  } else if c >= 'a' && c <= 'z' {
    c.to_int() - 'a'.to_int() + 26
  } else if c >= '0' && c <= '9' {
    c.to_int() - '0'.to_int() + 52
  } else if c == '+' {
    62
  } else if c == '/' {
    63
  } else {
    -1
  }
}

///|
/// Decode canonical base64 into bytes (each 0-255).
/// `Err` when the length is not a multiple of 4, when
/// padding is misplaced or excessive, or when any other
/// character is not in the alphabet.
pub fn base64_decode(s : String) -> Result[Array[Int32], String] {
  let chars = s.to_array()
  if chars.length() % 4 != 0 {
    return Err("base64 length must be a multiple of 4")
  }
  // Padding: 0, 1 or 2 '=' at the very end only.
  let mut pad = 0
  if chars.length() > 0 && chars[chars.length() - 1] == '=' {
    pad += 1
  }
  if chars.length() > 1 && chars[chars.length() - 2] == '=' {
    pad += 1
  }
  let mut i = 0
  while i < chars.length() - pad {
    if chars[i] == '=' {
      return Err("misplaced '=' in base64")
    }
    if base64_value(chars[i]) < 0 {
      return Err("invalid character in base64")
    }
    i += 1
  }
  let bytes = []
  let mut j = 0
  while j < chars.length() {
    let a = base64_value(chars[j])
    let b = base64_value(chars[j + 1])
    let c = if chars[j + 2] != '=' { base64_value(chars[j + 2]) } else { 0 }
    let d = if chars[j + 3] != '=' { base64_value(chars[j + 3]) } else { 0 }
    bytes.push(a * 4 + b / 16)
    if chars[j + 2] != '=' {
      bytes.push(b % 16 * 16 + c / 4)
    }
    if chars[j + 3] != '=' {
      bytes.push(c % 4 * 64 + d)
    }
    j += 4
  }
  Ok(bytes)
}

///|
/// Strictly decode UTF-8 bytes into a string: overlong
/// forms, surrogates, code points above U+10FFFF, truncated
/// sequences and bad continuation bytes are all errors
/// (never replaced by U+FFFD), so a `contentSchema` check
/// on decoded content can never silently read the wrong
/// text.
pub fn utf8_bytes_to_string(bytes : Array[Int32]) -> Result[String, String] {
  let chars = []
  let mut i = 0
  while i < bytes.length() {
    let b0 = bytes[i]
    if b0 < 0 || b0 > 255 {
      return Err("byte out of range")
    }
    if b0 < 0x80 {
      chars.push(@internal.int_to_char(b0))
      i += 1
    } else if b0 >= 0xC2 && b0 <= 0xDF {
      // 2-byte sequence (0xC0/0xC1 would be overlong).
      if i + 1 >= bytes.length() {
        return Err("truncated UTF-8 sequence")
      }
      let b1 = bytes[i + 1]
      if b1 < 0x80 || b1 > 0xBF {
        return Err("invalid UTF-8 continuation byte")
      }
      chars.push(@internal.int_to_char((b0 - 0xC0) * 64 + (b1 - 0x80)))
      i += 2
    } else if b0 >= 0xE0 && b0 <= 0xEF {
      // 3-byte sequence.
      if i + 2 >= bytes.length() {
        return Err("truncated UTF-8 sequence")
      }
      let b1 = bytes[i + 1]
      let b2 = bytes[i + 2]
      if b1 < 0x80 || b1 > 0xBF || b2 < 0x80 || b2 > 0xBF {
        return Err("invalid UTF-8 continuation byte")
      }
      let cp = (b0 - 0xE0) * 4096 + (b1 - 0x80) * 64 + (b2 - 0x80)
      if cp < 0x800 {
        return Err("overlong UTF-8 sequence")
      }
      if cp >= 0xD800 && cp <= 0xDFFF {
        return Err("UTF-8 surrogate")
      }
      chars.push(@internal.int_to_char(cp))
      i += 3
    } else if b0 >= 0xF0 && b0 <= 0xF4 {
      // 4-byte sequence.
      if i + 3 >= bytes.length() {
        return Err("truncated UTF-8 sequence")
      }
      let b1 = bytes[i + 1]
      let b2 = bytes[i + 2]
      let b3 = bytes[i + 3]
      if b1 < 0x80 ||
        b1 > 0xBF ||
        b2 < 0x80 ||
        b2 > 0xBF ||
        b3 < 0x80 ||
        b3 > 0xBF {
        return Err("invalid UTF-8 continuation byte")
      }
      let cp = (b0 - 0xF0) * 262144 +
        (b1 - 0x80) * 4096 +
        (b2 - 0x80) * 64 +
        (b3 - 0x80)
      if cp < 0x10000 || cp > 0x10FFFF {
        return Err("invalid UTF-8 code point")
      }
      chars.push(@internal.int_to_char(cp))
      i += 4
    } else {
      return Err("invalid UTF-8 leading byte")
    }
  }
  Ok(String::from_array(chars))
}

///|
/// The value of a hex digit character, or -1.
fn hex_digit_value(c : Char) -> Int32 {
  if c >= '0' && c <= '9' {
    c.to_int() - '0'.to_int()
  } else if c >= 'A' && c <= 'F' {
    c.to_int() - 'A'.to_int() + 10
  } else if c >= 'a' && c <= 'f' {
    c.to_int() - 'a'.to_int() + 10
  } else {
    -1
  }
}

///|
/// Decode quoted-printable (RFC 2045 section 6.7) into
/// bytes, for the JSON Schema `contentEncoding` keyword.
/// `=XX` is a hex byte, `=` at end of line is a soft line
/// break, and literal text passes through (non-ASCII
/// characters as their UTF-8 bytes). A bare `=` not
/// followed by two hex digits or a line break, and
/// literal control characters other than tab / CR / LF,
/// are errors.
///
/// ```moonbit nocheck
/// @moonmark.quoted_printable_decode("a=20b")
/// // Ok([97, 32, 98])
/// @moonmark.quoted_printable_decode("a=b")
/// // Err(...)
/// ```
pub fn quoted_printable_decode(s : String) -> Result[Array[Int32], String] {
  let chars = s.to_array()
  let bytes = []
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '=' {
      if i + 1 < chars.length() && chars[i + 1] == '\n' {
        i += 2 // soft line break
      } else if i + 2 < chars.length() &&
        chars[i + 1] == '\r' &&
        chars[i + 2] == '\n' {
        i += 3 // soft line break, CRLF form
      } else if i + 2 < chars.length() {
        let hi = hex_digit_value(chars[i + 1])
        let lo = hex_digit_value(chars[i + 2])
        if hi < 0 || lo < 0 {
          return Err("quoted-printable '=' must be followed by two hex digits")
        }
        bytes.push(hi * 16 + lo)
        i += 3
      } else {
        return Err("quoted-printable ends with a bare '='")
      }
    } else {
      let cp = c.to_int()
      if cp < 0x80 {
        if cp < 0x20 && c != '\t' && c != '\r' && c != '\n' {
          return Err("quoted-printable literal control character")
        }
        if cp == 0x7F {
          return Err("quoted-printable literal control character")
        }
        bytes.push(cp)
      } else if cp < 0x800 {
        bytes.push(0xC0 + cp / 64)
        bytes.push(0x80 + cp % 64)
      } else if cp < 0x10000 {
        bytes.push(0xE0 + cp / 4096)
        bytes.push(0x80 + cp / 64 % 64)
        bytes.push(0x80 + cp % 64)
      } else {
        bytes.push(0xF0 + cp / 262144)
        bytes.push(0x80 + cp / 4096 % 64)
        bytes.push(0x80 + cp / 64 % 64)
        bytes.push(0x80 + cp % 64)
      }
      i += 1
    }
  }
  Ok(bytes)
}
