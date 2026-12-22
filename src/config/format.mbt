///|
/// JSON Schema `format` assertion values (draft 2020-12).
/// `format` is annotation-only by default; these checkers
/// run only when the validator is asked to assert formats
/// (see `SchemaOptions::assert_format` in `schema.mbt`).
/// `format_value_is_valid` returns `true` for a format
/// name it does not know: unknown formats are annotations,
/// never assertions, and must not fail validation.
///
/// Supported formats: `date-time`, `date`, `time`,
/// `duration`, `email`, `hostname`, `ipv4`, `ipv6`, `uri`,
/// `uri-reference`, `uuid`, `regex`, `json-pointer`,
/// `relative-json-pointer`, `uri-template`.
///
/// Checker notes, per format:
/// - `date-time` / `date` / `time` follow RFC 3339
///   (a leap second, `60`, is accepted; `T`/`Z` may be
///   lowercase; `time` requires an offset, as RFC 3339
///   does).
/// - `duration` follows ISO 8601 (`P1Y2M3DT4H5M6S`,
///   `P1W`, `PT0S`); a decimal fraction is accepted on any
///   component, and a week may not combine with other date
///   components.
/// - `email` checks a dot-atom or quoted local part and a
///   hostname-style domain (or a `[...]` domain literal),
///   following RFC 5322 addr-spec structure.
/// - `hostname` follows RFC 1034 (labels of letters,
///   digits and hyphens, 1-63 characters each, at most
///   253 in total; one trailing dot is allowed).
/// - `ipv4` rejects leading zeros (`01.2.3.4` is invalid).
/// - `ipv6` follows RFC 4291 (one `::` compression, an
///   embedded IPv4 as the last group); zone IDs (`%eth0`)
///   are not part of RFC 4291 and are rejected.
/// - `uri` / `uri-reference` follow RFC 3986: a valid
///   scheme, valid percent-escapes, no spaces or control
///   characters; an authority's bracketed host must be a
///   valid IPv6 literal and its port all digits.
/// - `regex` is checked with moonmark's regex engine
///   (`regex_is_valid` in `pattern.mbt`), whose delivery
///   goal is full ECMA-262 compatibility: a pattern using
///   not-yet-implemented syntax (a Unicode property or
///   script beyond the supported set) fails here and is
///   reported as such rather than silently passed.
/// - `uri-template` follows RFC 6570 expression structure
///   (operator, varname, `:maxLength`, `*` explode); it
///   checks structure, not whether the template expands.
///
/// ```moonbit
/// @moonmark.format_value_is_valid("date-time", "2026-12-10T19:24:00+08:00")
/// // true
/// @moonmark.format_value_is_valid("ipv4", "256.1.1.1")
/// // false
/// @moonmark.format_value_is_valid("unknown-format", "anything")
/// // true
/// ```

///|
/// True when `value` is a valid instance of `format`.
/// Unknown format names return `true` (annotations only).
pub fn format_value_is_valid(format : String, value : String) -> Bool {
  match format {
    "date-time" => valid_date_time(value)
    "date" => valid_date(value)
    "time" => valid_time(value)
    "duration" => valid_duration(value)
    "email" => valid_email(value)
    "hostname" => valid_hostname(value)
    "ipv4" => valid_ipv4(value)
    "ipv6" => valid_ipv6(value)
    "uri" => valid_uri(value)
    "uri-reference" => valid_uri_reference(value)
    "uuid" => valid_uuid(value)
    "regex" => @regex.regex_is_valid(value)
    "json-pointer" => valid_json_pointer(value)
    "relative-json-pointer" => valid_relative_json_pointer(value)
    "uri-template" => valid_uri_template(value)
    _ => true
  }
}

///|
/// A hexadecimal digit.
fn is_hex(c : Char) -> Bool {
  @internal.is_digit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')
}

///|
/// True when the `count` characters at `pos` are digits.
fn digits_at(chars : Array[Char], pos : Int32, count : Int32) -> Bool {
  if pos + count > chars.length() {
    return false
  }
  let mut i = 0
  while i < count {
    if !@internal.is_digit(chars[pos + i]) {
      return false
    }
    i += 1
  }
  true
}

///|
/// The integer value of the `count` digits at `pos`
/// (callers check they are digits first).
fn digits_value(chars : Array[Char], pos : Int32, count : Int32) -> Int32 {
  let mut v = 0
  let mut i = 0
  while i < count {
    v = v * 10 + (chars[pos + i].to_int() - '0'.to_int())
    i += 1
  }
  v
}

///|
/// True for a Gregorian leap year.
fn is_leap_year(y : Int32) -> Bool {
  (y % 4 == 0 && y % 100 != 0) || y % 400 == 0
}

///|
/// Days in month `m` of year `y` (0 for an invalid month).
fn format_days_in_month(y : Int32, m : Int32) -> Int32 {
  match m {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 => if is_leap_year(y) { 29 } else { 28 }
    _ => 0
  }
}

///|
/// Parse an RFC 3339 `YYYY-MM-DD` date at `pos`: the index
/// just past it, or -1 when it is not a valid calendar date.
fn parse_date(chars : Array[Char], pos : Int32) -> Int32 {
  if !digits_at(chars, pos, 4) || pos + 10 > chars.length() {
    return -1
  }
  if chars[pos + 4] != '-' || chars[pos + 7] != '-' {
    return -1
  }
  if !digits_at(chars, pos + 5, 2) || !digits_at(chars, pos + 8, 2) {
    return -1
  }
  let y = digits_value(chars, pos, 4)
  let m = digits_value(chars, pos + 5, 2)
  let d = digits_value(chars, pos + 8, 2)
  if m < 1 || m > 12 {
    return -1
  }
  if d < 1 || d > format_days_in_month(y, m) {
    return -1
  }
  pos + 10
}

///|
/// Parse an RFC 3339 time offset (`Z` or `±HH:MM`) at
/// `pos`: the index just past it, or -1.
fn parse_time_offset(chars : Array[Char], pos : Int32) -> Int32 {
  if pos >= chars.length() {
    return -1
  }
  match chars[pos] {
    'Z' | 'z' => pos + 1
    '+' | '-' => {
      if !digits_at(chars, pos + 1, 2) || pos + 6 > chars.length() {
        return -1
      }
      if chars[pos + 3] != ':' {
        return -1
      }
      if !digits_at(chars, pos + 4, 2) {
        return -1
      }
      let oh = digits_value(chars, pos + 1, 2)
      let om = digits_value(chars, pos + 4, 2)
      if oh > 23 || om > 59 {
        return -1
      }
      pos + 6
    }
    _ => -1
  }
}

///|
/// Parse an RFC 3339 `HH:MM:SS[.frac]` time plus its
/// offset at `pos`: the index just past it, or -1. A
/// second of 60 (leap second) is accepted.
fn parse_time(chars : Array[Char], pos : Int32) -> Int32 {
  if !digits_at(chars, pos, 2) || pos + 8 > chars.length() {
    return -1
  }
  if chars[pos + 2] != ':' || chars[pos + 5] != ':' {
    return -1
  }
  if !digits_at(chars, pos + 3, 2) || !digits_at(chars, pos + 6, 2) {
    return -1
  }
  let h = digits_value(chars, pos, 2)
  let mi = digits_value(chars, pos + 3, 2)
  let s = digits_value(chars, pos + 6, 2)
  if h > 23 || mi > 59 || s > 60 {
    return -1
  }
  let mut p = pos + 8
  if p < chars.length() && chars[p] == '.' {
    p += 1
    if p >= chars.length() || !@internal.is_digit(chars[p]) {
      return -1
    }
    while p < chars.length() && @internal.is_digit(chars[p]) {
      p += 1
    }
  }
  parse_time_offset(chars, p)
}

///|
/// RFC 3339 `date-time`: a date, `T`, a time with offset.
fn valid_date_time(value : String) -> Bool {
  let chars = value.to_array()
  let d = parse_date(chars, 0)
  if d < 0 || d >= chars.length() {
    return false
  }
  if chars[d] != 'T' && chars[d] != 't' {
    return false
  }
  let t = parse_time(chars, d + 1)
  t == chars.length()
}

///|
/// RFC 3339 `date`: exactly `YYYY-MM-DD`.
fn valid_date(value : String) -> Bool {
  let chars = value.to_array()
  parse_date(chars, 0) == chars.length()
}

///|
/// RFC 3339 `time`: a time with its offset (the offset is
/// required — a bare `12:00:00` is not a valid `time`).
fn valid_time(value : String) -> Bool {
  let chars = value.to_array()
  parse_time(chars, 0) == chars.length()
}

///|
/// Parse an ISO 8601 duration number (digits, with an
/// optional `.` fraction) at `pos`: the index just past
/// it, or -1.
fn parse_duration_number(chars : Array[Char], pos : Int32) -> Int32 {
  if pos >= chars.length() || !@internal.is_digit(chars[pos]) {
    return -1
  }
  let mut p = pos
  while p < chars.length() && @internal.is_digit(chars[p]) {
    p += 1
  }
  if p < chars.length() && chars[p] == '.' {
    p += 1
    if p >= chars.length() || !@internal.is_digit(chars[p]) {
      return -1
    }
    while p < chars.length() && @internal.is_digit(chars[p]) {
      p += 1
    }
  }
  p
}

///|
/// ISO 8601 duration: `P` followed by date components
/// (`Y`/`M`/`W`/`D`, in that order) and/or, after a `T`,
/// time components (`H`/`M`/`S`, in that order). At least
/// one component is required, `T` needs a time component
/// after it, and a week may not combine with other date
/// components.
fn valid_duration(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() < 2 || chars[0] != 'P' {
    return false
  }
  let mut i = 1
  let mut any = false
  let mut has_week = false
  let mut has_other_date = false
  let mut saw_t = false
  let mut in_time = false
  let mut last_date_order = -1
  let mut last_time_order = -1
  while i < chars.length() {
    if chars[i] == 'T' && !in_time {
      saw_t = true
      in_time = true
      i += 1
      continue
    }
    let num_end = parse_duration_number(chars, i)
    if num_end < 0 || num_end >= chars.length() {
      return false
    }
    let des = chars[num_end]
    if !in_time {
      let order = match des {
        'Y' => 0
        'M' => 1
        'W' => 2
        'D' => 3
        _ => -1
      }
      if order < 0 || order <= last_date_order {
        return false
      }
      if des == 'W' {
        has_week = true
      } else {
        has_other_date = true
      }
      last_date_order = order
    } else {
      let order = match des {
        'H' => 0
        'M' => 1
        'S' => 2
        _ => -1
      }
      if order < 0 || order <= last_time_order {
        return false
      }
      last_time_order = order
    }
    any = true
    i = num_end + 1
  }
  if !any {
    return false
  }
  if saw_t && last_time_order < 0 {
    return false
  }
  if has_week && has_other_date {
    return false
  }
  true
}

///|
/// An RFC 5322 `atext` character (the single quote is
/// compared by code point, `39`, because a `'\''` literal
/// is easy to misread).
fn is_atext(c : Char) -> Bool {
  if @internal.is_alnum(c) || c.to_int() == 39 {
    return true
  }
  match c {
    '!'
    | '#'
    | '$'
    | '%'
    | '&'
    | '*'
    | '+'
    | '-'
    | '/'
    | '='
    | '?'
    | '^'
    | '_'
    | '`'
    | '{'
    | '|'
    | '}'
    | '~' => true
    _ => false
  }
}

///|
/// True when `chars[start:end]` is dot-separated hostname
/// labels: each 1-63 letters/digits/hyphens, not starting
/// or ending with a hyphen, at most 253 characters total.
fn valid_domain_labels(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  if end <= start || end - start > 253 {
    return false
  }
  let mut i = start
  let mut label_start = start
  while i <= end {
    if i == end || chars[i] == '.' {
      let len = i - label_start
      if len < 1 || len > 63 {
        return false
      }
      if chars[label_start] == '-' || chars[i - 1] == '-' {
        return false
      }
      let mut j = label_start
      while j < i {
        let c = chars[j]
        if !@internal.is_alnum(c) && c != '-' {
          return false
        }
        j += 1
      }
      label_start = i + 1
    }
    i += 1
  }
  true
}

///|
/// RFC 1034 hostname: dot-separated labels (see
/// `valid_domain_labels`); one trailing dot is allowed.
fn valid_hostname(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() == 0 || chars.length() > 253 {
    return false
  }
  let mut end = chars.length()
  if chars[end - 1] == '.' {
    end -= 1
    if end == 0 {
      return false
    }
  }
  valid_domain_labels(chars, 0, end)
}

///|
/// RFC 5322 approximation: a dot-atom or quoted local part,
/// `@`, and a hostname-style domain or a `[...]` domain
/// literal.
fn valid_email(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() == 0 {
    return false
  }
  // Local part: a quoted string, or a dot-atom.
  let mut at = -1
  if chars[0] == '"' {
    let mut i = 1
    let mut closed = false
    while i < chars.length() {
      if chars[i] == '\\' {
        i += 2
        continue
      }
      if chars[i] == '"' {
        closed = true
        i += 1
        break
      }
      if chars[i].to_int() < 32 || chars[i].to_int() == 127 {
        return false
      }
      i += 1
    }
    if !closed || i >= chars.length() || chars[i] != '@' {
      return false
    }
    at = i
  } else {
    let mut j = 0
    let mut last_was_dot = true
    while j < chars.length() && chars[j] != '@' {
      let c = chars[j]
      if c == '.' {
        if last_was_dot {
          return false
        }
        last_was_dot = true
      } else if is_atext(c) {
        last_was_dot = false
      } else {
        return false
      }
      j += 1
    }
    if last_was_dot || j >= chars.length() {
      return false
    }
    at = j
  }
  // Domain part.
  let rest_start = at + 1
  if rest_start >= chars.length() {
    return false
  }
  if chars[rest_start] == '[' {
    // Domain literal: printable characters up to the
    // closing ']', which must end the string.
    let mut k = rest_start + 1
    while k < chars.length() && chars[k] != ']' {
      let cp = chars[k].to_int()
      if cp < 32 || cp > 126 || chars[k] == '[' {
        return false
      }
      k += 1
    }
    if k >= chars.length() || k != chars.length() - 1 {
      return false
    }
    k > rest_start + 1
  } else {
    let mut end = chars.length()
    if chars[end - 1] == '.' {
      end -= 1
    }
    valid_domain_labels(chars, rest_start, end)
  }
}

///|
/// IPv4 dotted quad: four decimal parts, 0-255, no leading
/// zeros (`01.2.3.4` is invalid).
fn valid_ipv4(value : String) -> Bool {
  let chars = value.to_array()
  let mut parts = 0
  let mut i = 0
  while i <= chars.length() {
    let start = i
    while i < chars.length() && chars[i] != '.' {
      i += 1
    }
    let len = i - start
    if len < 1 || len > 3 {
      return false
    }
    if len > 1 && chars[start] == '0' {
      return false
    }
    let mut v = 0
    let mut j = start
    while j < i {
      if !@internal.is_digit(chars[j]) {
        return false
      }
      v = v * 10 + (chars[j].to_int() - '0'.to_int())
      j += 1
    }
    if v > 255 {
      return false
    }
    parts += 1
    if i >= chars.length() {
      break
    }
    i += 1
  }
  parts == 4
}

///|
/// Parse one side of an IPv6 address (the groups on one
/// side of a `::`, or the whole address when there is no
/// `::`): returns the group count — an embedded IPv4 counts
/// as two groups — and whether the last group was an
/// embedded IPv4. `(-1, false)` on any error. An embedded
/// IPv4 is only allowed as the last group of its side.
fn parse_ipv6_side(
  chars : Array[Char],
  start : Int32,
  end : Int32,
) -> (Int32, Bool) {
  if start >= end {
    return (0, false)
  }
  let mut count = 0
  let mut last_ipv4 = false
  let mut i = start
  while i < end {
    let gstart = i
    while i < end && chars[i] != ':' {
      i += 1
    }
    let len = i - gstart
    if len == 0 {
      return (-1, false)
    }
    let mut is_v4 = false
    let mut j = gstart
    while j < i {
      if chars[j] == '.' {
        is_v4 = true
      }
      j += 1
    }
    if is_v4 {
      if i < end {
        return (-1, false)
      }
      if !valid_ipv4(
          @internal.chars_to_string(@internal.sub_chars(chars, gstart, i)),
        ) {
        return (-1, false)
      }
      count += 2
      last_ipv4 = true
    } else {
      if len > 4 {
        return (-1, false)
      }
      let mut k = gstart
      while k < i {
        if !is_hex(chars[k]) {
          return (-1, false)
        }
        k += 1
      }
      count += 1
      last_ipv4 = false
    }
    if i < end {
      i += 1
    }
  }
  (count, last_ipv4)
}

///|
/// RFC 4291 IPv6: eight groups of 1-4 hex digits, with at
/// most one `::` compression standing for at least one
/// group, and an optional embedded IPv4 as the last group.
/// Zone IDs (`%eth0`) are not part of RFC 4291 and are
/// rejected.
fn valid_ipv6(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() == 0 {
    return false
  }
  // Reject ":::" anywhere.
  let mut i = 0
  while i + 2 < chars.length() {
    if chars[i] == ':' && chars[i + 1] == ':' && chars[i + 2] == ':' {
      return false
    }
    i += 1
  }
  // Count "::" compressions (non-overlapping).
  let mut compressions = 0
  let mut comp_pos = -1
  i = 0
  while i + 1 < chars.length() {
    if chars[i] == ':' && chars[i + 1] == ':' {
      compressions += 1
      comp_pos = i
      i += 2
    } else {
      i += 1
    }
  }
  if compressions > 1 {
    return false
  }
  // A lone leading or trailing ':' is not part of "::".
  if chars[0] == ':' && (chars.length() < 2 || chars[1] != ':') {
    return false
  }
  let last = chars.length() - 1
  if chars[last] == ':' && (chars.length() < 2 || chars[last - 1] != ':') {
    return false
  }
  if compressions == 0 {
    let (count, _) = parse_ipv6_side(chars, 0, chars.length())
    count == 8
  } else {
    let (left_count, left_v4) = parse_ipv6_side(chars, 0, comp_pos)
    let (right_count, _) = parse_ipv6_side(chars, comp_pos + 2, chars.length())
    if left_count < 0 || right_count < 0 {
      return false
    }
    if left_v4 {
      // An embedded IPv4 must be the last group overall.
      return false
    }
    // "::" must stand for at least one group, so the
    // written groups must be fewer than eight.
    left_count + right_count < 8
  }
}

///|
/// A character allowed in a URI outside a percent-escape:
/// unreserved, sub-delims, or `: @ / ? # [ ]`.
fn is_uri_char(c : Char) -> Bool {
  if @internal.is_alnum(c) || c.to_int() == 39 {
    return true
  }
  match c {
    '-'
    | '.'
    | '_'
    | '~'
    | '!'
    | '$'
    | '&'
    | '('
    | ')'
    | '*'
    | '+'
    | ','
    | ';'
    | '='
    | ':'
    | '@'
    | '/'
    | '?'
    | '#'
    | '['
    | ']' => true
    _ => false
  }
}

///|
/// True when `chars[start:end]` holds only valid URI
/// characters, with every `%` followed by two hex digits.
fn valid_uri_chars(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  let mut i = start
  while i < end {
    let c = chars[i]
    if c == '%' {
      if i + 2 >= end || !is_hex(chars[i + 1]) || !is_hex(chars[i + 2]) {
        return false
      }
      i += 3
    } else if is_uri_char(c) {
      i += 1
    } else {
      return false
    }
  }
  true
}

///|
/// RFC 3986 scheme: a letter, then letters, digits, `+`,
/// `-` or `.`.
fn is_valid_scheme(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  if end <= start || !@internal.is_alpha(chars[start]) {
    return false
  }
  let mut i = start + 1
  while i < end {
    let c = chars[i]
    if !@internal.is_alnum(c) && c != '+' && c != '-' && c != '.' {
      return false
    }
    i += 1
  }
  true
}

///|
/// An IPvFuture literal (`v` + hex + `.` + allowed chars).
fn valid_ip_future(text : String) -> Bool {
  let chars = text.to_array()
  if chars.length() < 3 || (chars[0] != 'v' && chars[0] != 'V') {
    return false
  }
  let mut i = 1
  if !is_hex(chars[i]) {
    return false
  }
  while i < chars.length() && is_hex(chars[i]) {
    i += 1
  }
  if i >= chars.length() || chars[i] != '.' {
    return false
  }
  i += 1
  if i >= chars.length() {
    return false
  }
  while i < chars.length() {
    let c = chars[i]
    if !@internal.is_alnum(c) &&
      c != '-' &&
      c != '.' &&
      c != '_' &&
      c != '~' &&
      c != '!' &&
      c != '$' &&
      c != '&' &&
      c != '(' &&
      c != ')' &&
      c != '*' &&
      c != '+' &&
      c != ',' &&
      c != ';' &&
      c != '=' &&
      c != ':' {
      return false
    }
    i += 1
  }
  true
}

///|
/// Validate an authority (`[userinfo@]host[:port]`) starting
/// at `start`: a bracketed host must be a valid IPv6 literal
/// (or IPvFuture), a port must be all digits, and the host
/// must not be empty.
fn valid_authority(chars : Array[Char], start : Int32) -> Bool {
  let mut end = start
  while end < chars.length() &&
        chars[end] != '/' &&
        chars[end] != '?' &&
        chars[end] != '#' {
    end += 1
  }
  // The host starts after the last '@' (userinfo may hold
  // ':' but no unencoded '@').
  let mut host_start = start
  let mut i = start
  while i < end {
    if chars[i] == '@' {
      host_start = i + 1
    }
    i += 1
  }
  if host_start >= end {
    return false
  }
  if chars[host_start] == '[' {
    let mut j = host_start + 1
    while j < end && chars[j] != ']' {
      j += 1
    }
    if j >= end {
      return false
    }
    let inside = @internal.chars_to_string(
      @internal.sub_chars(chars, host_start + 1, j),
    )
    let ok = if inside.has_prefix("v") || inside.has_prefix("V") {
      valid_ip_future(inside)
    } else {
      valid_ipv6(inside)
    }
    if !ok {
      return false
    }
    if j + 1 < end {
      if chars[j + 1] != ':' {
        return false
      }
      let mut k = j + 2
      while k < end {
        if !@internal.is_digit(chars[k]) {
          return false
        }
        k += 1
      }
    }
    true
  } else {
    // Port, if any, follows the last ':' in the host part.
    let mut colon = -1
    i = host_start
    while i < end {
      if chars[i] == ':' {
        colon = i
      }
      i += 1
    }
    if colon >= 0 {
      if colon == host_start {
        return false
      }
      let mut k = colon + 1
      while k < end {
        if !@internal.is_digit(chars[k]) {
          return false
        }
        k += 1
      }
    }
    true
  }
}

///|
/// RFC 3986 absolute URI: a valid scheme, valid characters
/// and percent-escapes throughout, and a valid authority
/// when one is present.
fn valid_uri(value : String) -> Bool {
  let chars = value.to_array()
  let mut colon = -1
  let mut i = 0
  while i < chars.length() {
    if chars[i] == ':' {
      colon = i
      break
    }
    i += 1
  }
  if colon < 0 {
    return false
  }
  if !is_valid_scheme(chars, 0, colon) {
    return false
  }
  if !valid_uri_chars(chars, colon + 1, chars.length()) {
    return false
  }
  if colon + 2 < chars.length() &&
    chars[colon + 1] == '/' &&
    chars[colon + 2] == '/' {
    valid_authority(chars, colon + 3)
  } else {
    true
  }
}

///|
/// RFC 3986 URI-reference: an absolute URI, a network-path
/// reference (`//host/path`), an absolute or relative path,
/// a query, a fragment, or the empty string. A `:` in the
/// first segment must start a valid scheme.
fn valid_uri_reference(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() == 0 {
    return true
  }
  let mut i = 0
  let mut colon = -1
  while i < chars.length() {
    let c = chars[i]
    if c == ':' {
      colon = i
      break
    }
    if c == '/' || c == '?' || c == '#' {
      break
    }
    i += 1
  }
  if colon >= 0 {
    if !is_valid_scheme(chars, 0, colon) {
      return false
    }
    if !valid_uri_chars(chars, colon + 1, chars.length()) {
      return false
    }
    if colon + 2 < chars.length() &&
      chars[colon + 1] == '/' &&
      chars[colon + 2] == '/' {
      valid_authority(chars, colon + 3)
    } else {
      true
    }
  } else {
    if !valid_uri_chars(chars, 0, chars.length()) {
      return false
    }
    if chars.length() >= 2 && chars[0] == '/' && chars[1] == '/' {
      valid_authority(chars, 2)
    } else {
      true
    }
  }
}

///|
/// UUID: 8-4-4-4-12 hex digits (either case).
fn valid_uuid(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() != 36 {
    return false
  }
  let mut i = 0
  while i < 36 {
    if i == 8 || i == 13 || i == 18 || i == 23 {
      if chars[i] != '-' {
        return false
      }
    } else if !is_hex(chars[i]) {
      return false
    }
    i += 1
  }
  true
}

///|
/// RFC 6901 JSON Pointer: empty, or starting with `/`,
/// with every `~` followed by `0` or `1`.
fn valid_json_pointer(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() == 0 {
    return true
  }
  if chars[0] != '/' {
    return false
  }
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '~' {
      if i + 1 >= chars.length() {
        return false
      }
      if chars[i + 1] != '0' && chars[i + 1] != '1' {
        return false
      }
      i += 2
    } else {
      i += 1
    }
  }
  true
}

///|
/// Relative JSON Pointer (draft): a non-negative integer
/// with no leading zeros, optionally followed by `#` or a
/// JSON Pointer.
fn valid_relative_json_pointer(value : String) -> Bool {
  let chars = value.to_array()
  if chars.length() == 0 || !@internal.is_digit(chars[0]) {
    return false
  }
  if chars[0] == '0' && chars.length() > 1 && @internal.is_digit(chars[1]) {
    return false
  }
  let mut i = 0
  while i < chars.length() && @internal.is_digit(chars[i]) {
    i += 1
  }
  if i == chars.length() {
    return true
  }
  if chars[i] == '#' {
    i == chars.length() - 1
  } else {
    valid_json_pointer(
      @internal.chars_to_string(@internal.sub_chars(chars, i, chars.length())),
    )
  }
}

///|
/// Parse an RFC 6570 template variable name at `start`:
/// `varchar *( ["."] varchar )`, where a varchar is a
/// letter, digit, `_` or percent-encoded character.
/// Returns the index just past the name, or -1.
fn parse_template_varname(
  chars : Array[Char],
  start : Int32,
  end : Int32,
) -> Int32 {
  let mut i = start
  if i >= end {
    return -1
  }
  // One varchar is required first.
  if chars[i] == '%' {
    if i + 2 >= end || !is_hex(chars[i + 1]) || !is_hex(chars[i + 2]) {
      return -1
    }
    i += 3
  } else if @internal.is_alnum(chars[i]) || chars[i] == '_' {
    i += 1
  } else {
    return -1
  }
  while i < end {
    if chars[i] == '.' {
      // A '.' must be followed by another varchar.
      i += 1
      if i >= end {
        return -1
      }
      if chars[i] == '%' {
        if i + 2 >= end || !is_hex(chars[i + 1]) || !is_hex(chars[i + 2]) {
          return -1
        }
        i += 3
      } else if @internal.is_alnum(chars[i]) || chars[i] == '_' {
        i += 1
      } else {
        return -1
      }
    } else if @internal.is_alnum(chars[i]) || chars[i] == '_' {
      i += 1
    } else if chars[i] == '%' {
      if i + 2 >= end || !is_hex(chars[i + 1]) || !is_hex(chars[i + 2]) {
        return -1
      }
      i += 3
    } else {
      break
    }
  }
  i
}

///|
/// Validate one RFC 6570 expression body (between `{` and
/// `}`): an optional operator, then a comma-separated list
/// of varspecs (`varname [":" maxLength] ["*"]`).
fn valid_template_expr(chars : Array[Char], start : Int32, end : Int32) -> Bool {
  if start >= end {
    return false
  }
  let mut i = start
  match chars[i] {
    '+' | '#' | '.' | '/' | ';' | '?' | '&' | '=' | ',' | '!' | '@' | '|' =>
      i += 1
    _ => ()
  }
  if i >= end {
    return false
  }
  while true {
    let name_end = parse_template_varname(chars, i, end)
    if name_end < 0 {
      return false
    }
    i = name_end
    if i < end && chars[i] == ':' {
      i += 1
      if i >= end || !@internal.is_digit(chars[i]) || chars[i] == '0' {
        return false
      }
      let mut ndig = 0
      while i < end && @internal.is_digit(chars[i]) {
        i += 1
        ndig += 1
      }
      if ndig > 4 {
        return false
      }
    }
    if i < end && chars[i] == '*' {
      i += 1
    }
    if i >= end {
      return true
    }
    if chars[i] == ',' {
      i += 1
      if i >= end {
        return false
      }
      continue
    }
    return false
  }
  // Unreachable: every path through the loop returns.
  false
}

///|
/// A literal character in an RFC 6570 template: unreserved
/// or reserved, but not `{` / `}` / space / control.
fn is_template_literal_char(c : Char) -> Bool {
  if @internal.is_alnum(c) || c.to_int() == 39 {
    return true
  }
  match c {
    '-'
    | '.'
    | '_'
    | '~'
    | ':'
    | '/'
    | '?'
    | '#'
    | '['
    | ']'
    | '@'
    | '!'
    | '$'
    | '&'
    | '('
    | ')'
    | '*'
    | '+'
    | ','
    | ';'
    | '=' => true
    _ => false
  }
}

///|
/// RFC 6570 URI template: balanced `{...}` expressions with
/// valid structure, and literal text of allowed characters
/// (with valid percent-escapes).
fn valid_uri_template(value : String) -> Bool {
  let chars = value.to_array()
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '{' {
      let mut j = i + 1
      while j < chars.length() && chars[j] != '}' {
        j += 1
      }
      if j >= chars.length() {
        return false
      }
      if !valid_template_expr(chars, i + 1, j) {
        return false
      }
      i = j + 1
    } else if c == '}' {
      return false
    } else if c == '%' {
      if i + 2 >= chars.length() ||
        !is_hex(chars[i + 1]) ||
        !is_hex(chars[i + 2]) {
        return false
      }
      i += 3
    } else if is_template_literal_char(c) {
      i += 1
    } else {
      return false
    }
  }
  true
}
