///|
/// Raw HTML tag parsing, used by the block parser (HTML block start
/// conditions) and the inline parser (inline HTML). A tag is parsed
/// strictly: attribute names, quoted and unquoted values, self-closing
/// `/`, comments, processing instructions, declarations and CDATA.

///|
/// The block-level tag names from the CommonMark spec (HTML block
/// condition 6).
pub fn is_block_tag_name(name : Array[Char]) -> Bool {
  let lower = @internal.ascii_lower(name)
  let s = @internal.chars_to_string(lower)
  match s {
    "address"
    | "article"
    | "aside"
    | "base"
    | "basefont"
    | "blockquote"
    | "body"
    | "caption"
    | "center"
    | "col"
    | "colgroup"
    | "dd"
    | "details"
    | "dialog"
    | "dir"
    | "div"
    | "dl"
    | "dt"
    | "fieldset"
    | "figcaption"
    | "figure"
    | "footer"
    | "form"
    | "frame"
    | "frameset"
    | "h1"
    | "h2"
    | "h3"
    | "h4"
    | "h5"
    | "h6"
    | "head"
    | "header"
    | "hr"
    | "html"
    | "iframe"
    | "legend"
    | "li"
    | "link"
    | "main"
    | "menu"
    | "menuitem"
    | "nav"
    | "noframes"
    | "ol"
    | "optgroup"
    | "option"
    | "p"
    | "param"
    | "search"
    | "section"
    | "summary"
    | "table"
    | "tbody"
    | "td"
    | "tfoot"
    | "th"
    | "thead"
    | "title"
    | "tr"
    | "track"
    | "ul" => true
    _ => false
  }
}

///|
/// Try to parse an HTML comment starting at `pos` (`<!--`). Returns
/// the position just past `-->` or None.
fn parse_html_comment(chars : Array[Char], pos : Int32) -> Int32? {
  let len = chars.length()
  if pos + 4 > len ||
    chars[pos] != '<' ||
    chars[pos + 1] != '!' ||
    chars[pos + 2] != '-' ||
    chars[pos + 3] != '-' {
    return None
  }
  let mut i = pos + 4
  while i + 3 <= len {
    if chars[i] == '-' && chars[i + 1] == '-' && chars[i + 2] == '>' {
      return Some(i + 3)
    }
    i += 1
  }
  None
}

///|
/// Try to parse `<? ... ?>` starting at `pos`. Returns the position
/// just past `?>` or None.
fn parse_html_pi(chars : Array[Char], pos : Int32) -> Int32? {
  let len = chars.length()
  if pos + 2 > len || chars[pos] != '<' || chars[pos + 1] != '?' {
    return None
  }
  let mut i = pos + 2
  while i + 1 < len {
    if chars[i] == '?' && chars[i + 1] == '>' {
      return Some(i + 2)
    }
    i += 1
  }
  None
}

///|
/// Try to parse `<!A ...>` (declaration, `A` an ASCII letter) starting
/// at `pos`. Returns the position just past `>` or None.
fn parse_html_declaration(chars : Array[Char], pos : Int32) -> Int32? {
  let len = chars.length()
  if pos + 3 > len ||
    chars[pos] != '<' ||
    chars[pos + 1] != '!' ||
    !@internal.is_alpha(chars[pos + 2]) {
    return None
  }
  let mut i = pos + 3
  while i < len {
    if chars[i] == '>' {
      return Some(i + 1)
    }
    i += 1
  }
  None
}

///|
/// Try to parse `<![CDATA[ ... ]]>` starting at `pos`. Returns the
/// position just past `]]>` or None.
fn parse_html_cdata(chars : Array[Char], pos : Int32) -> Int32? {
  let len = chars.length()
  let prefix = "<![CDATA[".to_array()
  if pos + prefix.length() > len {
    return None
  }
  let mut k = 0
  while k < prefix.length() {
    if chars[pos + k] != prefix[k] {
      return None
    }
    k += 1
  }
  let mut i = pos + prefix.length()
  while i + 3 <= len {
    if chars[i] == ']' && chars[i + 1] == ']' && chars[i + 2] == '>' {
      return Some(i + 3)
    }
    i += 1
  }
  None
}

///|
/// Parse one HTML tag (open or close) starting at `pos` (which must
/// point at `<`). Returns the position just past the closing `>`,
/// or None when the text is not a well-formed tag. Follows the
/// reference tag regexes: an attribute requires leading whitespace,
/// a close tag takes no attributes, and `<!-->` / `<!--->` are
/// complete comments. Also accepts processing instructions,
/// declarations and CDATA sections.
pub fn parse_html_tag(chars : Array[Char], pos : Int32) -> Int32? {
  let len = chars.length()
  if pos >= len || chars[pos] != '<' {
    return None
  }
  if pos + 1 < len && chars[pos + 1] == '!' {
    if pos + 3 < len && chars[pos + 2] == '-' && chars[pos + 3] == '-' {
      // `<!-->` and `<!--->` are complete comments on their own.
      if pos + 4 < len && chars[pos + 4] == '>' {
        return Some(pos + 5)
      }
      if pos + 5 < len && chars[pos + 4] == '-' && chars[pos + 5] == '>' {
        return Some(pos + 6)
      }
      return parse_html_comment(chars, pos)
    }
    if pos + 8 < len && chars[pos + 2] == '[' {
      return parse_html_cdata(chars, pos)
    }
    return parse_html_declaration(chars, pos)
  }
  if pos + 1 < len && chars[pos + 1] == '?' {
    return parse_html_pi(chars, pos)
  }
  let mut i = pos + 1
  // optional '/'
  let is_close = if i < len && chars[i] == '/' {
    i += 1
    true
  } else {
    false
  }
  // tag name: ASCII letter, then letters/digits/'-'
  if i >= len || !@internal.is_alpha(chars[i]) {
    return None
  }
  i += 1
  while i < len && (@internal.is_alnum(chars[i]) || chars[i] == '-') {
    i += 1
  }
  if is_close {
    // Close tag: only whitespace, then '>' (no attributes).
    while i < len && (chars[i] == ' ' || chars[i] == '\t' || chars[i] == '\n') {
      i += 1
    }
    if i < len && chars[i] == '>' {
      return Some(i + 1)
    }
    return None
  }
  // Open tag: attributes (each requires leading whitespace),
  // then optional whitespace, optional '/', and '>'.
  while true {
    let mut ws = 0
    while i < len && (chars[i] == ' ' || chars[i] == '\t' || chars[i] == '\n') {
      ws += 1
      i += 1
    }
    if i >= len {
      return None
    }
    if chars[i] == '>' {
      return Some(i + 1)
    }
    if chars[i] == '/' {
      if i + 1 < len && chars[i + 1] == '>' {
        return Some(i + 2)
      }
      return None
    }
    // An attribute must be preceded by whitespace.
    if ws == 0 {
      return None
    }
    // attribute name: letter, '_' or ':', then alnum / '_' / '.' / ':' / '-'
    if !(@internal.is_alpha(chars[i]) || chars[i] == '_' || chars[i] == ':') {
      return None
    }
    i += 1
    while i < len &&
          (
            @internal.is_alnum(chars[i]) ||
            chars[i] == '_' ||
            chars[i] == '.' ||
            chars[i] == ':' ||
            chars[i] == '-'
          ) {
      i += 1
    }
    // Whitespace before an optional `=`; if there is no `=`, rewind
    // so the whitespace can serve as the next attribute's leading
    // whitespace.
    let after_name = i
    while i < len && (chars[i] == ' ' || chars[i] == '\t' || chars[i] == '\n') {
      i += 1
    }
    // optional = value
    if i < len && chars[i] == '=' {
      i += 1
      while i < len && (chars[i] == ' ' || chars[i] == '\t' || chars[i] == '\n') {
        i += 1
      }
      if i >= len {
        return None
      }
      if chars[i] == '"' || chars[i] == '\'' {
        let quote = chars[i]
        i += 1
        while i < len && chars[i] != quote {
          i += 1
        }
        if i >= len {
          return None
        }
        i += 1
      } else {
        // unquoted value: no space, '"', '\'', '=', '<', '>', '`'
        let mut saw = false
        while i < len &&
              chars[i] != ' ' &&
              chars[i] != '\t' &&
              chars[i] != '\n' &&
              chars[i] != '"' &&
              chars[i] != '\'' &&
              chars[i] != '=' &&
              chars[i] != '<' &&
              chars[i] != '>' &&
              chars[i] != '`' {
          saw = true
          i += 1
        }
        if !saw {
          return None
        }
      }
    } else {
      // No value: rewind past the whitespace skipped above.
      i = after_name
    }
  }
  // The loop above only exits via return; this is unreachable.
  None
}

///|
/// Extract the tag name from a tag starting at `pos`. Returns the
/// name characters, or None when there is no tag name.
pub fn html_tag_name(chars : Array[Char], pos : Int32) -> Array[Char]? {
  let len = chars.length()
  if pos >= len || chars[pos] != '<' {
    return None
  }
  let mut i = pos + 1
  if i < len && chars[i] == '/' {
    i += 1
  }
  if i >= len || !@internal.is_alpha(chars[i]) {
    return None
  }
  let name = []
  while i < len && (@internal.is_alnum(chars[i]) || chars[i] == '-') {
    name.push(chars[i])
    i += 1
  }
  Some(name)
}

///|
/// Case-insensitive substring search on char arrays. Returns the
/// index of the first match at or after `start`, or None.
pub fn find_ignore_case(
  chars : Array[Char],
  needle : String,
  start : Int32,
) -> Int32? {
  let n = needle.to_array()
  if n.length() == 0 {
    return Some(start)
  }
  let len = chars.length()
  let mut i = start
  while i + n.length() <= len {
    let mut ok = true
    let mut k = 0
    while k < n.length() {
      let a = chars[i + k]
      let b = n[k]
      let al = if a >= 'A' && a <= 'Z' {
        @internal.int_to_char(a.to_int() + 32)
      } else {
        a
      }
      let bl = if b >= 'A' && b <= 'Z' {
        @internal.int_to_char(b.to_int() + 32)
      } else {
        b
      }
      if al != bl {
        ok = false
        break
      }
      k += 1
    }
    if ok {
      return Some(i)
    }
    i += 1
  }
  None
}
