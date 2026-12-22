///|
/// Definition lists (PHP Markdown Extra style), an opt-in
/// extension layered on top of the CommonMark core without
/// touching it.
///
/// ```markdown
/// Term
/// :   Definition
///
/// Apple
/// Banana
/// :   Two fruits
/// :   Also a company and a colour
/// ```
///
/// renders as
///
/// ```html
/// <dl>
/// <dt>Term</dt>
/// <dd>Definition</dd>
/// </dl>
/// ```
///
/// A definition list is a term paragraph (one or more plain
/// lines) followed by one or more definition lines (`:` plus a
/// space, at indent 0–3). A definition may continue on lines
/// indented by at least 2 spaces. A blank line ends the list.
/// The option is off by default, so the CommonMark path never
/// sees this code: `Term\n: def` renders as an ordinary
/// paragraph unless `definition_lists` is on.

///|
/// True when `line` (at `indent`) is a definition line
/// (`:` followed by a space, a tab, or end of line). Returns
/// the definition's content (leading/trailing space trimmed).
fn is_definition_line(line : Array[Char], indent : Int32) -> Array[Char]? {
  if indent > 3 || indent >= line.length() || line[indent] != ':' {
    return None
  }
  let after = indent + 1
  if after < line.length() && line[after] != ' ' && line[after] != '\t' {
    return None
  }
  let start = if after < line.length() { after + 1 } else { after }
  Some(@internal.trim_chars(@internal.sub_chars(line, start, line.length())))
}

///|
/// True when `line` looks like a link reference definition
/// (`[label]: destination`): such a line must stay a paragraph
/// (so the reference is collected), never become a term.
fn looks_like_link_ref(line : Array[Char], indent : Int32) -> Bool {
  if indent >= line.length() || line[indent] != '[' {
    return false
  }
  let mut i = indent + 1
  while i < line.length() {
    if line[i] == ']' && i + 1 < line.length() && line[i + 1] == ':' {
      return true
    }
    i += 1
  }
  false
}

///|
/// True when `line` (at `indent`) could start some other block
/// (heading, thematic break, HTML block, fence, list item):
/// such a line can never be a definition-list term.
fn starts_other_block(line : Array[Char], indent : Int32) -> Bool {
  if try_atx(line, indent) is Some(_) {
    return true
  }
  if is_thematic_break(line, indent) {
    return true
  }
  if html_block_type(line, indent) > 0 {
    return true
  }
  if try_fenced(line, indent) is Some(_) {
    return true
  }
  if parse_list_marker(line, indent, false) is Some(_) {
    return true
  }
  false
}

///|
/// Join definition lines with newline characters.
fn join_def_lines(lines : Array[Array[Char]]) -> Array[Char] {
  let out = []
  let mut i = 0
  while i < lines.length() {
    if i > 0 {
      out.push('\n')
    }
    @internal.push_chars(out, lines[i])
    i += 1
  }
  out
}

///|
/// Try to parse a definition list starting at line `i`. Returns
/// the list block and the index of the first line after it, or
/// None when the lines do not form a definition list.
pub fn try_definition_list(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
) -> (Block, Int32)? {
  let line = lines[i]
  let indent = @internal.count_leading_spaces(line)
  if indent > 3 || @internal.is_blank_line(line) {
    return None
  }
  if line[indent] == ':' || looks_like_link_ref(line, indent) {
    return None
  }
  if starts_other_block(line, indent) {
    return None
  }
  // Gather term lines: plain lines up to the first definition
  // line (a blank line before any definition, or no definition
  // line at all, means this is not a definition list).
  // There may be several term lines: the definition line does
  // not have to be the second line.
  let terms = []
  let mut j = i
  while j < end {
    let l = lines[j]
    if @internal.is_blank_line(l) {
      return None
    }
    if is_definition_line(l, @internal.count_leading_spaces(l)) is Some(_) {
      break
    }
    if starts_other_block(l, @internal.count_leading_spaces(l)) ||
      looks_like_link_ref(l, @internal.count_leading_spaces(l)) {
      return None
    }
    terms.push(@internal.trim_chars(l))
    j += 1
  }
  // Gather definitions: each definition line starts a new one;
  // lines indented by at least 2 spaces continue the current
  // one. A blank line ends the list.
  let defs = []
  while j < end {
    match
      is_definition_line(lines[j], @internal.count_leading_spaces(lines[j])) {
      Some(content) => {
        let def_lines = [content]
        j += 1
        while j < end {
          let l = lines[j]
          if @internal.is_blank_line(l) {
            break
          }
          let ind = @internal.count_leading_spaces(l)
          if ind >= 2 {
            def_lines.push(
              @internal.trim_chars(@internal.sub_chars(l, 2, l.length())),
            )
            j += 1
          } else {
            break
          }
        }
        defs.push(join_def_lines(def_lines))
        if j < end && @internal.is_blank_line(lines[j]) {
          break
        }
      }
      None => break
    }
  }
  if defs.length() == 0 {
    return None
  }
  Some((DefinitionList(terms, defs), j))
}
