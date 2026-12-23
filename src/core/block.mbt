///|
/// Phase 1: block structure.
///
/// The input is split into lines (tabs expanded to 4-stop spaces),
/// then parsed recursively: block quotes and list items strip their
/// container markers and hand the remaining lines back to
/// `parse_blocks`. Link reference definitions are collected into a
/// shared map while paragraphs are parsed.

///|
/// A parsed list marker.
priv struct ListMarker {
  is_ordered : Bool
  bullet : Char
  number : Int32
  delimiter : Char
  // Padding after the marker, in columns (the item's content indent
  // relative to the marker's column).
  content_offset : Int32
  // Character index and column where the item's content starts,
  // after the marker and its following whitespace (column-aware:
  // a tab after the marker may be only partially consumed).
  content_off : Int32
  content_col : Int32
}

///|
/// Advance one column from (`off`, `col`) in `line`, following the
/// reference's `advanceOffset(1, true)`: a tab is only partially
/// consumed when it spans more than one column, so the offset stays
/// on the tab until its last column is consumed.
fn advance_1_col(
  line : Array[Char],
  off : Int32,
  col : Int32,
) -> (Int32, Int32) {
  if off >= line.length() {
    return (off, col)
  }
  if line[off] == '\t' {
    let chars_to_tab = 4 - col % 4
    if chars_to_tab > 1 {
      (off, col + 1)
    } else {
      (off + 1, col + 1)
    }
  } else {
    (off + 1, col + 1)
  }
}

///|
/// Expand the leading whitespace of `line` starting at character
/// `off`, where the content begins at column `col`, into spaces.
/// A tab advances to the next multiple of 4 columns. The rest of
/// the line is appended unchanged.
fn expand_leading_ws(
  line : Array[Char],
  off : Int32,
  col : Int32,
) -> Array[Char] {
  // No tab in the leading whitespace: the result is the plain
  // slice from `off`, copied in one pre-sized pass.
  let mut scan = off
  let mut has_tab = false
  while scan < line.length() && (line[scan] == ' ' || line[scan] == '\t') {
    if line[scan] == '\t' {
      has_tab = true
      break
    }
    scan += 1
  }
  if !has_tab {
    return @internal.sub_chars(line, off, line.length())
  }
  let out : Array[Char] = Array(capacity=line.length() - off + 4)
  let mut c = col
  let mut i = off
  while i < line.length() && (line[i] == ' ' || line[i] == '\t') {
    if line[i] == ' ' {
      out.push(' ')
      c += 1
      i += 1
    } else {
      let w = 4 - c % 4
      let mut k = 0
      while k < w {
        out.push(' ')
        k += 1
      }
      c += w
      i += 1
    }
  }
  while i < line.length() {
    out.push(line[i])
    i += 1
  }
  out
}

///|
/// Parse the whole document: returns the block tree and the map of
/// link reference definitions (keyed by normalized label).
pub fn parse_document(input : String) -> (Array[Block], Map[String, LinkRef]) {
  parse_document_with_options(input, commonmark_options())
}

///|
/// Parse the whole document with render options (GFM extensions
/// are only active when the matching option is on).
pub fn parse_document_with_options(
  input : String,
  opts : Options,
) -> (Array[Block], Map[String, LinkRef]) {
  let refs = Map([])
  let lines = @internal.split_lines(input)
  let (blocks, _) = parse_blocks_with_options(
    lines,
    0,
    lines.length(),
    refs,
    None,
    opts,
  )
  (blocks, refs)
}

///|
/// True when line `k` is a lazy_lines continuation line (a line included
/// without its container marker). A setext heading underline cannot
/// be a lazy_lines continuation line, so the inline parser must know.
fn is_lazy(lazy_lines : Array[Bool]?, k : Int32) -> Bool {
  match lazy_lines {
    Some(arr) if k < arr.length() => arr[k]
    _ => false
  }
}

///|
/// Parse blocks from `lines[start:end]`.
pub fn parse_blocks(
  lines : Array[Array[Char]],
  start : Int32,
  end : Int32,
  refs : Map[String, LinkRef],
  lazy_lines : Array[Bool]?,
) -> (Array[Block], Bool) {
  parse_blocks_with_options(
    lines,
    start,
    end,
    refs,
    lazy_lines,
    commonmark_options(),
  )
}

///|
/// Parse blocks with render options. When the GFM option is off
/// this behaves exactly like `parse_blocks`.
pub fn parse_blocks_with_options(
  lines : Array[Array[Char]],
  start : Int32,
  end : Int32,
  refs : Map[String, LinkRef],
  lazy_lines : Array[Bool]?,
  opts : Options,
) -> (Array[Block], Bool) {
  // The Bool reports whether a blank line separated two blocks at
  // this level (used to decide list looseness).
  let blocks = []
  let mut had_blank_between = false
  // Line index just past the previous block. A gap between it and
  // the next block's first line means blank lines separated them
  // (blank lines consumed inside a nested parse count too).
  let mut prev_end = start
  let mut i = start
  while i < end {
    let line = lines[i]
    if @internal.is_blank_line(line) {
      i += 1
      continue
    }
    if blocks.length() > 0 && i > prev_end {
      had_blank_between = true
    }
    let indent = @internal.count_leading_spaces(line)
    // Block quote.
    if indent <= 3 && indent < line.length() && line[indent] == '>' {
      let res = gather_blockquote(lines, i, end)
      let (inner, _) = parse_blocks_with_options(
        res.0,
        0,
        res.0.length(),
        refs,
        Some(res.1),
        opts,
      )
      blocks.push(BlockQuote(inner))
      i = res.2
      prev_end = i
      continue
    }
    // ATX heading.
    match try_atx(line, indent) {
      Some((level, content)) => {
        blocks.push(Heading(level, content))
        i += 1
        prev_end = i
        continue
      }
      None => ()
    }
    // Fenced code block.
    match try_fenced(line, indent) {
      Some((fence_char, fence_len, info)) => {
        let res = parse_fenced(
          lines, i, end, indent, fence_char, fence_len, info,
        )
        blocks.push(res.0)
        i = res.1
        prev_end = i
        continue
      }
      None => ()
    }
    // HTML block.
    let ht = html_block_type(line, indent)
    if ht > 0 {
      let res = parse_html_block(lines, i, end, ht)
      blocks.push(res.0)
      i = res.1
      prev_end = i
      continue
    }
    // Thematic break (takes precedence over a list item).
    if is_thematic_break(line, indent) {
      blocks.push(ThematicBreak)
      i += 1
      prev_end = i
      continue
    }
    // List.
    match parse_list_marker(line, indent, false) {
      Some(marker) => {
        let res = parse_list(lines, i, end, marker, refs, lazy_lines, opts)
        blocks.push(res.0)
        i = res.1
        prev_end = i
        continue
      }
      None => ()
    }
    // GFM table (only at a block boundary: a table cannot
    // interrupt a paragraph, so this is checked before the
    // paragraph fallback and never inside one).
    if opts.tables {
      match try_table(lines, i, end) {
        Some((table, next_i)) => {
          blocks.push(table)
          i = next_i
          prev_end = i
          continue
        }
        None => ()
      }
    }
    // Definition list (opt-in extension): a term paragraph
    // followed by `: definition` lines. Also at a block
    // boundary only, before the paragraph fallback.
    if opts.definition_lists {
      match try_definition_list(lines, i, end) {
        Some((dl, next_i)) => {
          blocks.push(dl)
          i = next_i
          prev_end = i
          continue
        }
        None => ()
      }
    }
    // Display math block (opt-in extension): `$$ ... $$` on
    // its own lines. At a block boundary only, before the
    // paragraph fallback (it can also interrupt a paragraph;
    // see parse_paragraph).
    if opts.math {
      match try_math_block(lines, i, end, indent) {
        Some((math_block, next_i)) => {
          blocks.push(math_block)
          i = next_i
          prev_end = i
          continue
        }
        None => ()
      }
    }
    // Indented code block.
    if indent >= 4 {
      let res = parse_indented_code(lines, i, end)
      blocks.push(res.0)
      i = res.1
      prev_end = i
      continue
    }
    // Paragraph (also consumes leading link reference definitions).
    let res = parse_paragraph(lines, i, end, refs, lazy_lines, opts)
    match res.0 {
      Some(b) => blocks.push(b)
      None => ()
    }
    i = res.1
    prev_end = i
  }
  (blocks, had_blank_between)
}

///|
/// Try to parse an ATX heading. Returns (level, content) or None.
fn try_atx(line : Array[Char], indent : Int32) -> (Int32, Array[Char])? {
  if indent > 3 || indent >= line.length() || line[indent] != '#' {
    return None
  }
  let mut n = 0
  while indent + n < line.length() && line[indent + n] == '#' {
    n += 1
  }
  if n > 6 {
    return None
  }
  let after = indent + n
  if after < line.length() && line[after] != ' ' && line[after] != '\t' {
    return None
  }
  let mut content = @internal.trim_chars(
    @internal.sub_chars(line, after, line.length()),
  )
  // Strip an optional closing sequence of '#'s, preceded by
  // space/tab (or making up the whole content, e.g. `### ###`).
  let mut e = content.length()
  while e > 0 && content[e - 1] == '#' {
    e -= 1
  }
  if e < content.length() &&
    (e == 0 || content[e - 1] == ' ' || content[e - 1] == '\t') {
    content = @internal.trim_end_chars(@internal.sub_chars(content, 0, e))
  }
  Some((n, content))
}

///|
/// Try to parse the opening fence of a fenced code block. Returns
/// (fence char, fence length, info string) or None.
fn try_fenced(line : Array[Char], indent : Int32) -> (Char, Int32, String)? {
  if indent > 3 || indent >= line.length() {
    return None
  }
  let c = line[indent]
  if c != '`' && c != '~' {
    return None
  }
  let mut n = 0
  while indent + n < line.length() && line[indent + n] == c {
    n += 1
  }
  if n < 3 {
    return None
  }
  let info = @internal.trim_chars(
    @internal.sub_chars(line, indent + n, line.length()),
  )
  if c == '`' {
    for ch in info {
      if ch == '`' {
        return None
      }
    }
  }
  // The info string has escapes and entities decoded.
  Some((c, n, unescape_string(@internal.chars_to_string(info))))
}

///|
/// Parse a fenced code block starting at line `i`. Returns the block
/// and the index of the first line after it.
fn parse_fenced(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
  indent : Int32,
  fence_char : Char,
  fence_len : Int32,
  info : String,
) -> (Block, Int32) {
  let content = []
  let mut j = i + 1
  while j < end {
    let line = lines[j]
    let li = @internal.count_leading_spaces(line)
    if li <= 3 {
      // Closing fence: a run of the fence char, length >= opening,
      // followed by spaces only.
      let rest = @internal.sub_chars(line, li, line.length())
      let mut n = 0
      while n < rest.length() && rest[n] == fence_char {
        n += 1
      }
      if n >= fence_len {
        let mut only_spaces = true
        let mut k = n
        while k < rest.length() {
          if rest[k] != ' ' && rest[k] != '\t' {
            only_spaces = false
          }
          k += 1
        }
        if only_spaces && n > 0 {
          j += 1
          return (CodeBlock(content, info), j)
        }
      }
    }
    // Strip up to `indent` leading spaces from content lines.
    let strip = if li < indent { li } else { indent }
    @internal.push_sub_chars(content, line, strip, line.length())
    content.push('\n')
    j += 1
  }
  (CodeBlock(content, info), j)
}

///|
/// Parse an indented code block starting at line `i`.
fn parse_indented_code(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
) -> (Block, Int32) {
  let content = []
  let mut j = i
  while j < end {
    let line = lines[j]
    if @internal.is_blank_line(line) {
      // Include blank lines only when another indented line follows.
      let mut k = j + 1
      while k < end && @internal.is_blank_line(lines[k]) {
        k += 1
      }
      if k < end && @internal.count_leading_spaces(lines[k]) >= 4 {
        while j < k {
          // A blank line keeps its spaces beyond the 4-space indent.
          let blank = lines[j]
          if blank.length() > 4 {
            @internal.push_sub_chars(content, blank, 4, blank.length())
          }
          content.push('\n')
          j += 1
        }
        continue
      }
      break
    }
    if @internal.count_leading_spaces(line) >= 4 {
      @internal.push_sub_chars(content, line, 4, line.length())
      content.push('\n')
      j += 1
    } else {
      break
    }
  }
  (CodeBlock(content, ""), j)
}

///|
/// HTML block start condition (1-7), or 0 when this line does not
/// start an HTML block.
fn html_block_type(line : Array[Char], indent : Int32) -> Int32 {
  if indent > 3 || indent >= line.length() || line[indent] != '<' {
    return 0
  }
  let rest = @internal.sub_chars(line, indent, line.length())
  if @internal.starts_with_ignore_case(rest, "<script") &&
    after_tag_name(rest, 7) {
    return 1
  }
  if @internal.starts_with_ignore_case(rest, "<pre") && after_tag_name(rest, 4) {
    return 1
  }
  if @internal.starts_with_ignore_case(rest, "<style") &&
    after_tag_name(rest, 6) {
    return 1
  }
  if @internal.starts_with_ignore_case(rest, "<textarea") &&
    after_tag_name(rest, 9) {
    return 1
  }
  if @internal.starts_with_ignore_case(rest, "<!--") {
    return 2
  }
  if @internal.starts_with_ignore_case(rest, "<?") {
    return 3
  }
  if rest.length() >= 3 &&
    rest[0] == '<' &&
    rest[1] == '!' &&
    @internal.is_alpha(rest[2]) {
    return 4
  }
  if @internal.starts_with_ignore_case(rest, "<![CDATA[") {
    return 5
  }
  // Type 6: open or close tag of a block-level element.
  let mut k = 1
  if k < rest.length() && rest[k] == '/' {
    k += 1
  }
  if k < rest.length() && @internal.is_alpha(rest[k]) {
    let name = []
    while k < rest.length() && (@internal.is_alnum(rest[k]) || rest[k] == '-') {
      name.push(rest[k])
      k += 1
    }
    if is_block_tag_name(name) &&
      k < rest.length() &&
      (rest[k] == ' ' || rest[k] == '\t' || rest[k] == '>' || rest[k] == '/') {
      return 6
    }
    if is_block_tag_name(name) && k == rest.length() {
      return 6
    }
  }
  // Type 7: a complete open or close tag, alone on the line.
  match parse_html_tag(rest, 0) {
    Some(tag_end) => {
      let mut only_spaces = true
      let mut m = tag_end
      while m < rest.length() {
        if rest[m] != ' ' && rest[m] != '\t' {
          only_spaces = false
        }
        m += 1
      }
      if only_spaces {
        7
      } else {
        0
      }
    }
    None => 0
  }
}

///|
/// After a tag name like `<script`, the next character must be a
/// space, tab, end of line or `>`.
fn after_tag_name(rest : Array[Char], name_len : Int32) -> Bool {
  if rest.length() == name_len {
    true
  } else {
    let c = rest[name_len]
    c == ' ' || c == '\t' || c == '>'
  }
}

///|
/// HTML block end condition for types 1-5, tested on one line.
fn html_block_ends(line : Array[Char], htype : Int32) -> Bool {
  match htype {
    1 =>
      find_ignore_case(line, "</script", 0) is Some(_) ||
      find_ignore_case(line, "</pre", 0) is Some(_) ||
      find_ignore_case(line, "</style", 0) is Some(_) ||
      find_ignore_case(line, "</textarea", 0) is Some(_)
    2 => find_ignore_case(line, "-->", 0) is Some(_)
    3 => find_ignore_case(line, "?>", 0) is Some(_)
    4 => {
      let mut found = false
      for c in line {
        if c == '>' {
          found = true
        }
      }
      found
    }
    5 => find_ignore_case(line, "]]>", 0) is Some(_)
    _ => false
  }
}

///|
/// Parse an HTML block starting at line `i`.
fn parse_html_block(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
  htype : Int32,
) -> (Block, Int32) {
  let content = []
  let mut j = i
  while j < end {
    let line = lines[j]
    @internal.push_chars(content, line)
    content.push('\n')
    j += 1
    if html_block_ends(line, htype) {
      break
    }
    if (htype == 6 || htype == 7) &&
      j < end &&
      @internal.is_blank_line(lines[j]) {
      break
    }
  }
  (HtmlBlock(content), j)
}

///|
/// True when a line is a thematic break: up to 3 spaces, then three
/// or more of the same `-`, `*` or `_`, separated only by spaces.
fn is_thematic_break(line : Array[Char], indent : Int32) -> Bool {
  if indent > 3 || indent >= line.length() {
    return false
  }
  let c = line[indent]
  if c != '-' && c != '*' && c != '_' {
    return false
  }
  let mut count = 0
  let mut i = indent
  while i < line.length() {
    if line[i] == c {
      count += 1
    } else if line[i] != ' ' && line[i] != '\t' {
      return false
    }
    i += 1
  }
  count >= 3
}

///|
/// 0 = not a setext underline, 1 = `=` (level 1), 2 = `-` (level 2).
fn setext_level(line : Array[Char], indent : Int32) -> Int32 {
  if indent > 3 || indent >= line.length() {
    return 0
  }
  let c = line[indent]
  if c != '=' && c != '-' {
    return 0
  }
  // A contiguous run of the marker, then only spaces/tabs.
  // (`= =` and `--- -` are not setext underlines.)
  let mut i = indent
  while i < line.length() && line[i] == c {
    i += 1
  }
  while i < line.length() {
    if line[i] != ' ' && line[i] != '\t' {
      return 0
    }
    i += 1
  }
  if c == '=' {
    1
  } else {
    2
  }
}

///|
/// True when the line from `pos` to its end is only spaces/tabs.
fn is_blank_after(line : Array[Char], pos : Int32) -> Bool {
  let mut i = pos
  while i < line.length() {
    if line[i] != ' ' && line[i] != '\t' {
      return false
    }
    i += 1
  }
  true
}

///|
/// Try to parse a list marker at `indent` in `line`.
/// When `in_paragraph` is true, a blank item (marker with nothing
/// after it) does not count: it cannot interrupt a paragraph.
fn parse_list_marker(
  line : Array[Char],
  indent : Int32,
  in_paragraph : Bool,
) -> ListMarker? {
  if indent > 3 || indent >= line.length() {
    return None
  }
  let c = line[indent]
  if c == '-' || c == '+' || c == '*' {
    // Bullet marker: must be followed by space/tab or end of line.
    let after = indent + 1
    if after < line.length() && line[after] != ' ' && line[after] != '\t' {
      return None
    }
    if in_paragraph && is_blank_after(line, after) {
      return None
    }
    let (pad, coff, ccol) = list_content_offset(line, after, 1, indent)
    return Some(ListMarker::{
      is_ordered: false,
      bullet: c,
      number: 0,
      delimiter: '\u{0}',
      content_offset: pad,
      content_off: coff,
      content_col: ccol,
    })
  }
  if @internal.is_digit(c) {
    let mut n = 0
    let mut num = 0
    while indent + n < line.length() && @internal.is_digit(line[indent + n]) {
      if n >= 9 {
        return None
      }
      num = num * 10 + (line[indent + n].to_int() - '0'.to_int())
      n += 1
    }
    let after_digits = indent + n
    if after_digits >= line.length() {
      return None
    }
    let d = line[after_digits]
    if d != '.' && d != ')' {
      return None
    }
    let after = after_digits + 1
    if after < line.length() && line[after] != ' ' && line[after] != '\t' {
      return None
    }
    if in_paragraph && is_blank_after(line, after) {
      return None
    }
    let (pad, coff, ccol) = list_content_offset(line, after, n + 1, indent)
    return Some(ListMarker::{
      is_ordered: true,
      bullet: '\u{0}',
      number: num,
      delimiter: d,
      content_offset: pad,
      content_off: coff,
      content_col: ccol,
    })
  }
  None
}

///|
/// Content indent offset for a list item: marker width plus the
/// spaces after the marker (1-4 spaces when followed by content,
/// otherwise marker width + 1).

///|
/// Compute a list item's content start after its marker, following
/// the reference: advance one column at a time over the whitespace
/// after the marker until 5 columns are consumed or a non-space
/// appears. If 5 or more columns of whitespace follow, or the item
/// is blank, the padding is `marker_len + 1` and only one column of
/// whitespace is consumed. Returns (padding, content_off,
/// content_col): the padding in columns, and the character index and
/// column where the content starts.
fn list_content_offset(
  line : Array[Char],
  after : Int32,
  marker_len : Int32,
  indent : Int32,
) -> (Int32, Int32, Int32) {
  if after >= line.length() {
    return (marker_len + 1, after, indent + marker_len)
  }
  let spaces_start_col = indent + marker_len
  let spaces_start_off = after
  let mut off = after
  let mut col = spaces_start_col
  while true {
    let res = advance_1_col(line, off, col)
    off = res.0
    col = res.1
    let is_ws = off < line.length() && (line[off] == ' ' || line[off] == '\t')
    if !(col - spaces_start_col < 5 && is_ws) {
      break
    }
  }
  let blank_item = off >= line.length()
  let spaces_after = col - spaces_start_col
  if spaces_after >= 5 || spaces_after < 1 || blank_item {
    // Padding is marker_len + 1; only one column is consumed.
    let res = advance_1_col(line, spaces_start_off, spaces_start_col)
    (marker_len + 1, res.0, res.1)
  } else {
    (marker_len + spaces_after, off, col)
  }
}

///|
/// True when two markers belong to the same list type.
fn same_list_type(a : ListMarker, b : ListMarker) -> Bool {
  if a.is_ordered != b.is_ordered {
    false
  } else if a.is_ordered {
    a.delimiter == b.delimiter
  } else {
    a.bullet == b.bullet
  }
}

///|
/// True when a line starts a block that can interrupt a paragraph:
/// ATX heading, fenced code, HTML block types 1-6, thematic break,
/// block quote, or a list (bullet lists always; ordered lists only
/// when they start with 1).
fn can_interrupt_paragraph(line : Array[Char], indent : Int32) -> Bool {
  if indent > 3 {
    return false
  }
  if indent < line.length() && line[indent] == '>' {
    return true
  }
  if try_atx(line, indent) is Some(_) {
    return true
  }
  if try_fenced(line, indent) is Some(_) {
    return true
  }
  let ht = html_block_type(line, indent)
  if ht >= 1 && ht <= 6 {
    return true
  }
  if is_thematic_break(line, indent) {
    return true
  }
  match parse_list_marker(line, indent, true) {
    Some(m) => if m.is_ordered { m.number == 1 } else { true }
    None => false
  }
}

///|
/// Whether the last block in `lines` would be an open paragraph, so
/// that a following line without a container marker is a lazy_lines
/// continuation line. Recurses into block quotes and list items,
/// since a paragraph may be open deep inside them.
fn paragraph_open(lines : Array[Array[Char]]) -> Bool {
  // A trailing blank line closes the paragraph (a lazy_lines continuation
  // cannot cross a blank line).
  if lines.length() > 0 && @internal.is_blank_line(lines[lines.length() - 1]) {
    return false
  }
  // Find the last non-blank line.
  let mut last = -1
  let mut k = lines.length() - 1
  while k >= 0 {
    if !@internal.is_blank_line(lines[k]) {
      last = k
      break
    }
    k -= 1
  }
  if last < 0 {
    return false
  }
  paragraph_open_upto(lines, last)
}

///|
/// Whether the block ending at line `last` is an open paragraph.
fn paragraph_open_upto(lines : Array[Array[Char]], last : Int32) -> Bool {
  let line = lines[last]
  let indent = @internal.count_leading_spaces(line)
  if indent >= 4 {
    // Indented code cannot interrupt a paragraph, but it is a new
    // block when no paragraph is open before it.
    if last == 0 {
      return false
    }
    return paragraph_open_upto(lines, last - 1)
  }
  if indent <= 3 && indent < line.length() {
    if line[indent] == '>' {
      // Block quote: gather the quote's content (consecutive `>`
      // lines ending here) and check whether it ends in a paragraph.
      let qlines = []
      let mut k = last
      while k >= 0 {
        let l = lines[k]
        let ind = @internal.count_leading_spaces(l)
        if ind <= 3 && ind < l.length() && l[ind] == '>' {
          let mut s = ind + 1
          if s < l.length() && l[s] == ' ' {
            s += 1
          }
          qlines.insert(0, @internal.sub_chars(l, s, l.length()))
          k -= 1
        } else {
          break
        }
      }
      return paragraph_open(qlines)
    }
    if try_atx(line, indent) is Some(_) {
      return false
    }
    if try_fenced(line, indent) is Some(_) {
      return false
    }
    let ht = html_block_type(line, indent)
    if ht >= 1 && ht <= 6 {
      return false
    }
    if is_thematic_break(line, indent) {
      return false
    }
    if setext_level(line, indent) > 0 {
      return false
    }
    match parse_list_marker(line, indent, true) {
      Some(m) => {
        // List item: the tip is a paragraph iff the item's content
        // (this line after the marker) ends in one.
        let inner = if line.length() > m.content_off {
          [expand_leading_ws(line, m.content_off, m.content_col)]
        } else {
          [[]]
        }
        return paragraph_open(inner)
      }
      None => ()
    }
  }
  // A plain text line is (or continues) a paragraph.
  true
}

///|
/// Gather the lines of a block quote starting at line `i`. Lines
/// starting with `>` have the marker (and one following space)
/// stripped; blank lines stay blank; other lines are kept only as
/// lazy_lines paragraph continuations.
fn gather_blockquote(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
) -> (Array[Array[Char]], Array[Bool], Int32) {
  let qlines = []
  let qlazy = []
  let mut j = i
  while j < end {
    let line = lines[j]
    let indent = @internal.count_leading_spaces(line)
    if indent <= 3 && indent < line.length() && line[indent] == '>' {
      // Strip the marker and one following space column. A tab
      // after the marker is only partially consumed (one column),
      // so the remaining tab width is expanded to spaces from the
      // content's column.
      let after = indent + 1
      if after < line.length() && line[after] == ' ' {
        qlines.push(expand_leading_ws(line, after + 1, after + 1))
      } else if after < line.length() && line[after] == '\t' {
        let chars_to_tab = 4 - after % 4
        if chars_to_tab > 1 {
          qlines.push(expand_leading_ws(line, after, after + 1))
        } else {
          qlines.push(expand_leading_ws(line, after + 1, after + 1))
        }
      } else {
        qlines.push(expand_leading_ws(line, after, after))
      }
      qlazy.push(false)
      j += 1
    } else if @internal.is_blank_line(line) {
      // A blank line without a `>` marker ends the block quote
      // (the reference closes the quote on such a line).
      break
    } else if paragraph_open(qlines) && !can_interrupt_paragraph(line, indent) {
      // Lazy paragraph continuation: the line belongs to the quote's
      // open paragraph, unless it starts a block that interrupts a
      // paragraph (thematic break, ATX heading, list, ...).
      qlines.push(line)
      qlazy.push(true)
      j += 1
    } else {
      break
    }
  }
  (qlines, qlazy, j)
}

///|
/// Parse a list starting at line `i`. Returns the list block and the
/// index of the first line after it.
fn parse_list(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
  first_marker : ListMarker,
  refs : Map[String, LinkRef],
  lazy_lines : Array[Bool]?,
  opts : Options,
) -> (Block, Int32) {
  let items = []
  let mut loose = false
  let mut j = i
  while j < end {
    // Each item has its own content indent, from its own marker
    // line (items may be indented differently from the first).
    let indent = @internal.count_leading_spaces(lines[j])
    let marker = match parse_list_marker(lines[j], indent, false) {
      Some(m) => m
      None => break
    }
    let content_indent = indent + marker.content_offset
    let res = parse_list_item(
      lines, j, end, content_indent, marker, refs, lazy_lines, opts,
    )
    items.push(res.0)
    if res.2 {
      loose = true
    }
    j = res.1
    // Skip blank lines between items; a blank line here makes the
    // list loose. Blank lines are only consumed when another item
    // follows — otherwise they are left for the outer level, where
    // they may separate this list from a following block.
    let blank_start = j
    let mut skipped_blank = false
    while j < end && @internal.is_blank_line(lines[j]) {
      skipped_blank = true
      j += 1
    }
    if j >= end {
      break
    }
    let nindent = @internal.count_leading_spaces(lines[j])
    // A thematic break takes precedence over a list item.
    if is_thematic_break(lines[j], nindent) {
      j = blank_start
      break
    }
    match parse_list_marker(lines[j], nindent, false) {
      // A marker of the same type is a new item of this list, even
      // when its indent differs from the first item's.
      Some(m) if same_list_type(m, first_marker) => {
        if skipped_blank {
          loose = true
        }
        continue
      }
      _ => {
        j = blank_start
        break
      }
    }
  }
  (List(first_marker.is_ordered, first_marker.number, items, loose), j)
}

///|
/// Parse one list item starting at line `i`. Returns the item's
/// blocks, the index of the first line after the item, and whether a
/// blank line occurs inside the item (making the list loose).
fn parse_list_item(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
  content_indent : Int32,
  marker : ListMarker,
  refs : Map[String, LinkRef],
  lazy_lines : Array[Bool]?,
  opts : Options,
) -> (Array[Block], Int32, Bool) {
  let first = lines[i]
  let item_lines = []
  let item_lazy = []
  if first.length() > marker.content_off {
    // Column-aware: the content starts at marker.content_off, and
    // a tab after the marker may be only partially consumed, so the
    // leading whitespace is expanded to spaces from content_col.
    item_lines.push(
      expand_leading_ws(first, marker.content_off, marker.content_col),
    )
  } else {
    item_lines.push([])
  }
  item_lazy.push(false)
  let mut j = i + 1
  while j < end {
    let line = lines[j]
    if @internal.is_blank_line(line) {
      // Peek at the next non-blank line.
      let mut k = j + 1
      while k < end && @internal.is_blank_line(lines[k]) {
        k += 1
      }
      if k >= end {
        break
      }
      let nline = lines[k]
      let nindent = @internal.count_leading_spaces(nline)
      // A blank line continues the item only when the item already
      // has content (an empty item ends at a blank line) and the
      // next line is indented enough to belong to the item.
      let has_content = {
        let mut hc = false
        for l in item_lines {
          if !@internal.is_blank_line(l) {
            hc = true
          }
        }
        hc
      }
      if has_content && nindent >= content_indent {
        // Blank line(s) belong to the item.
        while j < k {
          item_lines.push([])
          item_lazy.push(false)
          j += 1
        }
        continue
      }
      break
    }
    let indent = @internal.count_leading_spaces(line)
    if indent >= content_indent {
      item_lines.push(@internal.sub_chars(line, content_indent, line.length()))
      item_lazy.push(is_lazy(lazy_lines, j))
      j += 1
      continue
    }
    // A list marker at an indent below the content indent ends the
    // item: the line is a new item of this list (same type) or the
    // start of a different list, handled by the caller.
    if parse_list_marker(line, indent, false) is Some(_) {
      break
    }
    // Lazy paragraph continuation, unless the line starts a block
    // that interrupts a paragraph (e.g. a thematic break, which
    // ends the item and the list).
    if paragraph_open(item_lines) && !can_interrupt_paragraph(line, indent) {
      item_lines.push(line)
      item_lazy.push(true)
      j += 1
      continue
    }
    break
  }
  // Drop trailing blank lines from the item.
  while item_lines.length() > 0 &&
        @internal.is_blank_line(item_lines[item_lines.length() - 1]) {
    ignore(item_lines.pop())
    ignore(item_lazy.pop())
  }
  let (blocks, blank_between) = parse_blocks_with_options(
    item_lines,
    0,
    item_lines.length(),
    refs,
    Some(item_lazy),
    opts,
  )
  (blocks, j, blank_between)
}

///|
/// Parse a paragraph starting at line `i`, consuming any link
/// reference definitions that precede it. Returns the block (None
/// when the paragraph consisted only of definitions, or when the
/// definitions are followed by a different block) and the index of
/// the first line after it.
fn parse_paragraph(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
  refs : Map[String, LinkRef],
  lazy_lines : Array[Bool]?,
  opts : Options,
) -> (Block?, Int32) {
  let mut j = i
  // Consume link reference definitions.
  while true {
    if j >= end {
      break
    }
    match parse_link_ref_def(lines, j, end) {
      Some((label, dest, title, consumed)) => {
        // The first definition of a label wins.
        let key = @internal.chars_to_string(@internal.normalize_label(label))
        if !refs.contains(key) {
          refs.set(key, LinkRef::{ dest, title, })
        }
        j += consumed
      }
      None => break
    }
  }
  if j >= end || @internal.is_blank_line(lines[j]) {
    return (None, j)
  }
  // After definitions, a different block may start.
  let indent = @internal.count_leading_spaces(lines[j])
  if indent <= 3 {
    let line = lines[j]
    if indent < line.length() && line[indent] == '>' {
      return (None, j)
    }
    if try_atx(line, indent) is Some(_) {
      return (None, j)
    }
    if try_fenced(line, indent) is Some(_) {
      return (None, j)
    }
    if html_block_type(line, indent) > 0 {
      return (None, j)
    }
    if is_thematic_break(line, indent) {
      return (None, j)
    }
    if parse_list_marker(line, indent, false) is Some(_) {
      return (None, j)
    }
    // A math block starts here only when try_math_block
    // succeeds: an unterminated `$$` line is NOT a block start,
    // and returning (None, j) for it would make the caller loop
    // on this line forever (it already tried try_math_block
    // and got None).
    if opts.math && try_math_block(lines, j, end, indent) is Some(_) {
      return (None, j)
    }
  }
  if indent >= 4 {
    return (None, j)
  }
  // Gather paragraph lines.
  let content : Array[Char] = Array(capacity=lines[j].length() + 16)
  push_trim_start(content, lines[j])
  let mut k = j + 1
  while k < end {
    let next = lines[k]
    if @internal.is_blank_line(next) {
      break
    }
    let nindent = @internal.count_leading_spaces(next)
    // A setext underline cannot be a lazy_lines continuation line.
    let level = if is_lazy(lazy_lines, k) {
      0
    } else {
      setext_level(next, nindent)
    }
    if level > 0 {
      return (Some(Heading(level, trim_end_owned(content))), k + 1)
    }
    if can_interrupt_paragraph(next, nindent) {
      break
    }
    // A GFM table can interrupt a paragraph: when this line is a
    // table header and the next line is its delimiter row, the
    // paragraph ends here and the table starts at this line
    // (cmark-gfm: the header is the last paragraph line).
    if opts.tables && try_table(lines, k, end) is Some(_) {
      break
    }
    // A display math block can interrupt a paragraph too, but
    // only when it is actually terminated: an unterminated
    // `$$` line stays part of the paragraph.
    if opts.math && try_math_block(lines, k, end, nindent) is Some(_) {
      break
    }
    content.push('\n')
    push_trim_start(content, next)
    k += 1
  }
  (Some(Paragraph(trim_end_owned(content))), k)
}

///|
/// Append `line` to `dst` with leading spaces/tabs dropped,
/// without building the trimmed copy first.
fn push_trim_start(dst : Array[Char], line : Array[Char]) -> Unit {
  let mut s = 0
  while s < line.length() && @internal.is_blank_char(line[s]) {
    s += 1
  }
  @internal.push_sub_chars(dst, line, s, line.length())
}

///|
/// Drop trailing spaces/tabs from a locally owned array. When
/// there is nothing to drop the array is returned as-is instead
/// of copied; callers must own `content` exclusively.
fn trim_end_owned(content : Array[Char]) -> Array[Char] {
  let mut e = content.length()
  while e > 0 && @internal.is_blank_char(content[e - 1]) {
    e -= 1
  }
  if e == content.length() {
    content
  } else {
    @internal.sub_chars(content, 0, e)
  }
}

///|
/// Try to parse a link reference definition starting at line `i`.
/// The definition may span several lines (a title can be long).
/// Returns the label, destination, title and number of lines consumed.
fn parse_link_ref_def(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
) -> (Array[Char], String, String, Int32)? {
  // Cheap reject before joining lines: a definition starts with
  // at most three spaces then `[`. Most paragraphs fail this, and
  // joining up to twelve lines just to discover that was pure
  // copying on every paragraph.
  if i >= end {
    return None
  }
  let first = lines[i]
  let mut p0 = 0
  while p0 < first.length() && first[p0] == ' ' && p0 < 4 {
    p0 += 1
  }
  if p0 >= 4 || p0 >= first.length() || first[p0] != '[' {
    return None
  }
  // Join up to twelve lines (a title may span several lines),
  // stopping at a blank line: a definition cannot contain one.
  let text : Array[Char] = Array(capacity=first.length() + 16)
  let line_starts = []
  let mut nlines = 0
  let mut l = i
  while l < end && nlines < 12 {
    if @internal.is_blank_line(lines[l]) {
      break
    }
    if nlines > 0 {
      text.push('\n')
    }
    line_starts.push(text.length())
    @internal.push_chars(text, lines[l])
    nlines += 1
    l += 1
  }
  if text.length() == 0 {
    return None
  }
  // The label must be indented by at most three spaces.
  let mut pos = 0
  let mut spaces = 0
  while pos < text.length() && text[pos] == ' ' && spaces < 4 {
    spaces += 1
    pos += 1
  }
  if spaces >= 4 {
    return None
  }
  let label_res = parse_link_label(text, pos)
  let (label, after_label) = match label_res {
    Some(r) => r
    None => return None
  }
  if @internal.normalize_label(label).length() == 0 {
    return None
  }
  // ':' must follow immediately.
  if after_label >= text.length() || text[after_label] != ':' {
    return None
  }
  let mut p = after_label + 1
  // Whitespace (at most one blank-free newline) before destination.
  match skip_ws_no_blank(text, p) {
    Some(np) => p = np
    None => return None
  }
  let dest_res = parse_link_destination(text, p)
  let (dest, after_dest) = match dest_res {
    Some(r) => r
    None => return None
  }
  p = after_dest
  // Optional title, separated by whitespace. A title is only
  // attempted when whitespace was actually skipped; a failed title
  // parse is not an error (the definition then has no title).
  let beforetitle = after_dest
  let mut title = ""
  let mut after_title = after_dest
  match skip_ws_no_blank(text, after_dest) {
    Some(np) if np > beforetitle =>
      if np < text.length() &&
        (text[np] == '"' || text[np] == '\'' || text[np] == '(') {
        match parse_link_title(text, np) {
          Some((t, at)) => {
            title = t
            after_title = at
          }
          None => ()
        }
      }
    _ => ()
  }
  // The definition must end at a line end. If a title was found but
  // is not at the line end, discard it and retry with just the
  // destination (the reference's fallback).
  let mut end_pos = after_title
  let mut final_title = title
  if title != "" {
    let q = skip_spaces(text, after_title)
    if q < text.length() && text[q] != '\n' {
      final_title = ""
      end_pos = beforetitle
    }
  }
  let q = skip_spaces(text, end_pos)
  // q must be at the end of a line (i.e. at a newline or end of text).
  if q < text.length() && text[q] != '\n' {
    return None
  }
  let mut consumed = 1
  let mut idx = 0
  while idx < line_starts.length() {
    if line_starts[idx] <= q {
      consumed = idx + 1
    }
    idx += 1
  }
  // The consumed lines must all exist (a def may not run past the
  // paragraph's lines), and trailing lines must not be blank.
  if i + consumed > end {
    return None
  }
  // Destinations and titles have entities (and escapes) decoded.
  Some((label, decode_entities(dest), decode_entities(final_title), consumed))
}

///|
/// Split a document into lines (tabs expanded to spaces, a
/// leading BOM dropped). The implementation lives in
/// `src/internal` because the config package needs it too;
/// this wrapper keeps it part of the core API.
pub fn split_lines(input : String) -> Array[Array[Char]] {
  @internal.split_lines(input)
}
