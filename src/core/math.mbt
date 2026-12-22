///|
/// Display math blocks (opt-in extension, `$$ ... $$`).
///
/// A math block starts at a block boundary (or interrupts a
/// paragraph, like a fenced code block): a line whose first
/// non-space characters (indent at most 3) are `$$`. It ends at
/// the next `$$` on the same line (`$$x^2$$`) or on a later line:
///
/// ```markdown
/// $$
/// E = mc^2
/// $$
///
/// Inline: $E = mc^2$
/// ```
///
/// The formula text is kept raw and HTML-escaped on render, never
/// parsed as Markdown. Anything after the closing `$$` on its line
/// is ignored. An unterminated `$$` is not a math block at all:
/// the line stays a paragraph and the dollars render literally,
/// so a stray `$$` can never swallow the rest of a document.
/// Empty `$$$$` is likewise not a math block.

///|
/// True when `line` (at the given indent) starts a display math
/// block: indent at most 3 and the first two characters are `$$`.
pub fn is_math_block_start(line : Array[Char], indent : Int32) -> Bool {
  if indent > 3 || indent + 1 >= line.length() {
    return false
  }
  line[indent] == '$' && line[indent + 1] == '$'
}

///|
/// Trim leading and trailing whitespace (space, tab, newline,
/// carriage return) from a char array. Unlike `trim_chars`
/// (spaces/tabs only), this also strips the newlines a
/// multi-line math block accumulates, so a block whose content
/// is only whitespace counts as empty.
fn trim_ws_chars(chars : Array[Char]) -> Array[Char] {
  let mut s = 0
  while s < chars.length() &&
        (
          chars[s] == ' ' ||
          chars[s] == '\t' ||
          chars[s] == '\n' ||
          chars[s] == '\r'
        ) {
    s += 1
  }
  let mut e = chars.length()
  while e > s &&
        (
          chars[e - 1] == ' ' ||
          chars[e - 1] == '\t' ||
          chars[e - 1] == '\n' ||
          chars[e - 1] == '\r'
        ) {
    e -= 1
  }
  @internal.sub_chars(chars, s, e)
}

///|
/// Index of the first `$$` in `line` at or after `from`, or -1.
fn find_double_dollar(line : Array[Char], from : Int32) -> Int32 {
  let mut k = from
  while k + 1 < line.length() {
    if line[k] == '$' && line[k + 1] == '$' {
      return k
    }
    k += 1
  }
  -1
}

///|
/// Try to parse a display math block starting at line `i`.
/// Returns the block and the index of the first line after it,
/// or None when the `$$` is unterminated or empty.
pub fn try_math_block(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
  indent : Int32,
) -> (Block, Int32)? {
  if !is_math_block_start(lines[i], indent) {
    return None
  }
  let first = lines[i]
  // Single-line: `$$ ... $$` on one line.
  let close = find_double_dollar(first, indent + 2)
  if close >= 0 {
    // Same space guards as inline math: content touching a
    // space next to the delimiters (`$$ x$$`) is not math.
    let raw = @internal.sub_chars(first, indent + 2, close)
    if raw.length() > 0 &&
      (
        raw[0] == ' ' ||
        raw[0] == '\t' ||
        raw[raw.length() - 1] == ' ' ||
        raw[raw.length() - 1] == '\t'
      ) {
      return None
    }
    let content = trim_ws_chars(raw)
    if content.length() == 0 {
      return None
    }
    return Some((MathBlock(content), i + 1))
  }
  // Multi-line: collect lines until a line containing `$$`.
  let sb = StringBuilder()
  sb.write_string(
    @internal.chars_to_string(
      @internal.trim_chars(
        @internal.sub_chars(first, indent + 2, first.length()),
      ),
    ),
  )
  let mut j = i + 1
  while j < end {
    let line = lines[j]
    let c = find_double_dollar(line, 0)
    if c >= 0 {
      sb.write_string("\n")
      sb.write_string(
        @internal.chars_to_string(
          @internal.trim_chars(@internal.sub_chars(line, 0, c)),
        ),
      )
      let content = trim_ws_chars(sb.to_string().to_array())
      if content.length() == 0 {
        return None
      }
      return Some((MathBlock(content), j + 1))
    }
    sb.write_string("\n")
    sb.write_string(@internal.chars_to_string(line))
    j += 1
  }
  None
}
