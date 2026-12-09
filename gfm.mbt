///|
/// GFM (GitHub Flavored Markdown) extensions, layered on top of the
/// CommonMark core without touching it.
///
/// Design rule: the CommonMark path never sees GFM code. `render`
/// and `render_with_stats` always use `commonmark_options()`, so
/// the 655/655 spec conformance test cannot regress because of an
/// extension. GFM is opt-in through `render_gfm` /
/// `render_with_options`, and every extension can be switched off
/// individually through `Options`.
///
/// Extensions (all follow the GFM spec, github.github.com/gfm):
/// tables, strikethrough (`~~text~~`), task lists (`- [ ]` /
/// `- [x]`), extended autolinks (`www.example.com`,
/// `user@example.com`, bare `https://...`), footnotes (`[^label]`).

///|
/// Render options. `gfm` is a convenience master switch; the
/// individual flags are what the parser actually checks, so a
/// caller can enable e.g. tables without strikethrough.
pub(all) struct Options {
  gfm : Bool
  tables : Bool
  strikethrough : Bool
  task_lists : Bool
  autolinks : Bool
  footnotes : Bool
}

///|
/// Plain CommonMark 0.31.2: no extensions.
pub fn commonmark_options() -> Options {
  Options::{
    gfm: false,
    tables: false,
    strikethrough: false,
    task_lists: false,
    autolinks: false,
    footnotes: false,
  }
}

///|
/// All GFM extensions on.
pub fn gfm_options() -> Options {
  Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
  }
}

// ---------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------

///|
/// Split a table row line into cells on unescaped `|` characters.
/// A leading/trailing pipe produces an empty edge cell, which is
/// dropped (GFM: the outer pipes are optional).
fn split_table_cells(line : Array[Char]) -> Array[Array[Char]] {
  let cells = []
  let mut cur = []
  let mut i = 0
  while i < line.length() {
    let c = line[i]
    if c == '\\' && i + 1 < line.length() && line[i + 1] == '|' {
      cur.push('|')
      i += 2
    } else if c == '|' {
      cells.push(cur)
      cur = []
      i += 1
    } else {
      cur.push(c)
      i += 1
    }
  }
  cells.push(cur)
  // Trim every cell; drop one empty cell at each edge (outer pipes).
  let trimmed = []
  for cell in cells {
    trimmed.push(trim_chars(cell))
  }
  let mut start = 0
  let mut end = trimmed.length()
  if end > 0 && trimmed[0].length() == 0 {
    start = 1
  }
  if end > start && trimmed[end - 1].length() == 0 {
    end -= 1
  }
  let out = []
  let mut k = start
  while k < end {
    out.push(trimmed[k])
    k += 1
  }
  out
}

///|
/// Parse one delimiter cell (`---`, `:---`, `---:`, `:---:`).
/// Returns the alignment: 0 none, 1 left, 2 center, 3 right.
/// None when the cell is not a delimiter cell.
fn delimiter_align(cell : Array[Char]) -> Int32? {
  let t = trim_chars(cell)
  if t.length() < 3 {
    return None
  }
  let mut left_colon = false
  let mut right_colon = false
  let mut s = 0
  let mut e = t.length()
  if t[0] == ':' {
    left_colon = true
    s = 1
  }
  if t[e - 1] == ':' {
    right_colon = true
    e -= 1
  }
  if e - s < 1 {
    return None
  }
  let mut k = s
  while k < e {
    if t[k] != '-' {
      return None
    }
    k += 1
  }
  // GFM requires at least one dash; a single `-` is not a delimiter
  // (the delimiter row needs `---` or more, i.e. 3+ chars total
  // when colons are counted, 1+ dashes otherwise — the reference
  // implementation requires the cell to be at least 3 characters
  // including colons, which `t.length() < 3` above enforces).
  if left_colon && right_colon {
    Some(2)
  } else if left_colon {
    Some(1)
  } else if right_colon {
    Some(3)
  } else {
    Some(0)
  }
}

///|
/// True when `line` contains an unescaped `|`.
fn line_has_pipe(line : Array[Char]) -> Bool {
  let mut i = 0
  while i < line.length() {
    if line[i] == '\\' && i + 1 < line.length() {
      i += 2
    } else if line[i] == '|' {
      return true
    } else {
      i += 1
    }
  }
  false
}

///|
/// Try to parse a GFM table starting at line `i`. Returns the table
/// block and the index of the first line after it, or None when the
/// lines do not form a table. A table cannot interrupt a paragraph,
/// so callers only try this at a block boundary.
pub fn try_table(
  lines : Array[Array[Char]],
  i : Int32,
  end : Int32,
) -> (Block, Int32)? {
  if i + 1 >= end {
    return None
  }
  let header_line = lines[i]
  let delim_line = lines[i + 1]
  if count_leading_spaces(header_line) > 3 ||
    count_leading_spaces(delim_line) > 3 {
    return None
  }
  if !line_has_pipe(header_line) || !line_has_pipe(delim_line) {
    return None
  }
  let header = split_table_cells(header_line)
  if header.length() == 0 {
    return None
  }
  let delim_cells = split_table_cells(delim_line)
  if delim_cells.length() != header.length() {
    return None
  }
  let aligns = []
  for cell in delim_cells {
    match delimiter_align(cell) {
      Some(a) => aligns.push(a)
      None => return None
    }
  }
  let rows = []
  let mut j = i + 2
  while j < end {
    let line = lines[j]
    if is_blank_line(line) || count_leading_spaces(line) > 3 {
      break
    }
    if !line_has_pipe(line) {
      break
    }
    let cells = split_table_cells(line)
    // Rows with fewer cells are padded with empty cells; extra
    // cells are ignored (GFM spec).
    while cells.length() < header.length() {
      cells.push([])
    }
    let row = []
    let mut k = 0
    while k < header.length() {
      row.push(cells[k])
      k += 1
    }
    rows.push(row)
    j += 1
  }
  Some((Table(header, aligns, rows), j))
}

// ---------------------------------------------------------------------
// Footnotes
// ---------------------------------------------------------------------

///|
/// Extract footnote definitions (`[^label]: body`) from the input.
/// Returns the input with definition lines removed, plus a map from
/// label to the (raw Markdown) definition body. The first definition
/// of a label wins.
///
/// The body may span several blocks: continuation lines indented by
/// at least 2 spaces belong to the definition (2 spaces are
/// stripped), and blank lines belong to it too when an indented
/// line follows them — so a footnote can hold a nested list, a
/// fenced code block or a second paragraph. Definitions inside
/// code blocks are not recognised specially (documented
/// limitation: put footnote definitions at the top level).
pub fn extract_footnotes(input : String) -> (String, Map[String, String]) {
  let lines = split_lines(input)
  let defs = Map([])
  let keep = []
  let mut i = 0
  while i < lines.length() {
    let line = lines[i]
    let indent = count_leading_spaces(line)
    let def = if indent <= 3 { try_footnote_def(line, indent) } else { None }
    match def {
      Some((label, body)) => {
        // Continuation lines: indented by at least 2 spaces.
        // Blank lines are part of the definition when an indented
        // line follows them; blank lines that turn out to separate
        // the definition from the next top-level block are left in
        // the document (they still separate blocks there).
        let mut full_body = body
        let mut j = i + 1
        let mut pending_blanks = 0
        while j < lines.length() {
          let next = lines[j]
          if is_blank_line(next) {
            pending_blanks += 1
            j += 1
            continue
          }
          if count_leading_spaces(next) >= 2 {
            let mut b = 0
            while b < pending_blanks {
              full_body += "\n"
              b += 1
            }
            pending_blanks = 0
            full_body += "\n" +
              chars_to_string(sub_chars(next, 2, next.length()))
            j += 1
          } else {
            break
          }
        }
        let key = chars_to_string(label)
        if !defs.contains(key) {
          defs.set(key, full_body)
        }
        // Uncommitted blank lines stay in the document.
        i = j - pending_blanks
      }
      None => {
        keep.push(line)
        i += 1
      }
    }
  }
  let out = StringBuilder()
  let mut k = 0
  while k < keep.length() {
    if k > 0 {
      out.write_string("\n")
    }
    out.write_string(chars_to_string(keep[k]))
    k += 1
  }
  if input.length() > 0 && input.to_array()[input.length() - 1] == '\n' {
    out.write_string("\n")
  }
  (out.to_string(), defs)
}

///|
/// Try to parse a footnote definition on one line. Returns the
/// label and the body text after the colon.
fn try_footnote_def(
  line : Array[Char],
  indent : Int32,
) -> (Array[Char], String)? {
  let p = indent
  if p + 1 >= line.length() || line[p] != '[' || line[p + 1] != '^' {
    return None
  }
  let mut q = p + 2
  while q < line.length() && line[q] != ']' {
    if line[q] == '\n' {
      return None
    }
    q += 1
  }
  if q >= line.length() || q == p + 2 {
    return None
  }
  let label = sub_chars(line, p + 2, q)
  if q + 1 >= line.length() || line[q + 1] != ':' {
    return None
  }
  let mut r = q + 2
  if r < line.length() && line[r] == ' ' {
    r += 1
  }
  Some((label, chars_to_string(sub_chars(line, r, line.length()))))
}

///|
/// True when `label` is a defined footnote label.
fn footnote_known(labels : Array[String], label : String) -> Bool {
  for l in labels {
    if l == label {
      return true
    }
  }
  false
}

// ---------------------------------------------------------------------
// Task lists
// ---------------------------------------------------------------------

///|
/// Detect a GFM task-list marker at the start of a list item's
/// first paragraph text. Returns (checked, remaining text) or None.
/// Accepts `[ ] `, `[x] `, `[X] ` (and the same at end of line).
pub fn parse_task_marker(text : Array[Char]) -> (Bool, Array[Char])? {
  let mut p = 0
  while p < text.length() && p < 3 && text[p] == ' ' {
    p += 1
  }
  if p + 2 >= text.length() || text[p] != '[' || text[p + 2] != ']' {
    return None
  }
  let checked = match text[p + 1] {
    'x' | 'X' => true
    ' ' => false
    _ => return None
  }
  let rest_start = p + 3
  if rest_start < text.length() && text[rest_start] != ' ' {
    return None
  }
  let rest = if rest_start < text.length() {
    sub_chars(text, rest_start + 1, text.length())
  } else {
    []
  }
  Some((checked, rest))
}

// ---------------------------------------------------------------------
// GFM inline post-processing
// ---------------------------------------------------------------------

///|
/// Apply GFM inline extensions to already-parsed inline nodes.
/// Runs after the CommonMark inline parser, so the CommonMark path
/// is never affected: when no GFM inline flag is on this returns
/// the nodes unchanged.

///|
/// Merge adjacent Text nodes into one. The CommonMark inline
/// parser splits text at delimiter boundaries (`[`, `_`, ...),
/// so a GFM construct such as `[^1]` or `https://a.b/c_(x)`
/// can arrive as several neighbouring Text nodes; GFM matching
/// needs to see the whole run at once. Merging is rendering
/// neutral (adjacent Text nodes render identically concatenated).
fn merge_adjacent_text(nodes : Array[Inline]) -> Array[Inline] {
  let out = []
  let mut buf = []
  let mut have_buf = false
  for node in nodes {
    match node {
      Text(chars) => {
        push_chars(buf, chars)
        have_buf = true
      }
      _ => {
        if have_buf {
          out.push(Text(buf))
          buf = []
          have_buf = false
        }
        out.push(node)
      }
    }
  }
  if have_buf {
    out.push(Text(buf))
  }
  out
}

///|
/// Apply GFM inline extensions to already-parsed inline nodes.
/// Runs after the CommonMark inline parser, so the CommonMark path
/// is never affected: when no GFM inline flag is on this returns
/// the nodes unchanged.
pub fn apply_gfm_inline(
  nodes : Array[Inline],
  opts : Options,
  known_footnotes : Array[String],
) -> Array[Inline] {
  if !opts.strikethrough && !opts.autolinks && !opts.footnotes {
    return nodes
  }
  let nodes = merge_adjacent_text(nodes)
  let out = []
  for node in nodes {
    match node {
      Text(chars) => {
        let parts = gfm_split_text(chars, opts, known_footnotes)
        for part in parts {
          out.push(part)
        }
      }
      Emph(children) =>
        out.push(Emph(apply_gfm_inline(children, opts, known_footnotes)))
      Strong(children) =>
        out.push(Strong(apply_gfm_inline(children, opts, known_footnotes)))
      Link(children, dest, title) =>
        out.push(
          Link(apply_gfm_inline(children, opts, known_footnotes), dest, title),
        )
      Image(children, dest, title) =>
        out.push(
          Image(apply_gfm_inline(children, opts, known_footnotes), dest, title),
        )
      Strikethrough(children) =>
        out.push(
          Strikethrough(apply_gfm_inline(children, opts, known_footnotes)),
        )
      _ => out.push(node)
    }
  }
  out
}

///|
/// Split one raw text run into GFM inline nodes: strikethrough,
/// footnote references and extended autolinks. Anything that does
/// not match an extension stays plain text.
fn gfm_split_text(
  chars : Array[Char],
  opts : Options,
  known_footnotes : Array[String],
) -> Array[Inline] {
  let out = []
  let mut buf = []
  let mut i = 0
  // Flush the accumulated plain text as one Text node.
  // (Implemented inline at each emission point below via flush().)
  while i < chars.length() {
    // Strikethrough: `~~inner~~`. Delimiter runs follow the same
    // open/close (flanking) rules as `_` emphasis in cmark-gfm: a
    // run can open only when it can be an opener, and only a run
    // that can close ends the span — so `~~ ~~`, `~~~~` and
    // `~~a~~b` stay literal text. A run longer than two tildes
    // keeps its spare tildes as literal text (`~~~a~~~` renders
    // as `~<del>a</del>~`).
    if opts.strikethrough &&
      i + 1 < chars.length() &&
      chars[i] == '~' &&
      chars[i + 1] == '~' {
      let mut run_end = i + 2
      while run_end < chars.length() && chars[run_end] == '~' {
        run_end += 1
      }
      let (can_open, _) = delim_flanking(chars, i, run_end, '_')
      if can_open {
        // Find a closing run that can close.
        let mut close_start = -1
        let mut close_end = -1
        let mut k = run_end
        while k + 1 < chars.length() {
          if chars[k] == '~' && chars[k + 1] == '~' {
            let mut l = k + 2
            while l < chars.length() && chars[l] == '~' {
              l += 1
            }
            let (_, can_close) = delim_flanking(chars, k, l, '_')
            if can_close {
              close_start = k
              close_end = l
              break
            }
            k = l
          } else {
            k += 1
          }
        }
        if close_start > 0 {
          // Spare tildes at the head of the opener run stay literal.
          let mut s = i
          while s < run_end - 2 {
            buf.push('~')
            s += 1
          }
          if buf.length() > 0 {
            out.push(Text(buf))
            buf = []
          }
          let inner = sub_chars(chars, run_end, close_start)
          let inner_nodes = gfm_split_text(inner, opts, known_footnotes)
          out.push(Strikethrough(inner_nodes))
          // Spare tildes at the tail of the closer run stay literal.
          let mut t = close_start + 2
          while t < close_end {
            buf.push('~')
            t += 1
          }
          i = close_end
          continue
        }
      }
      // Not an opener, or no closing run: the tildes are literal.
      buf.push('~')
      buf.push('~')
      i += 2
      continue
    }
    // Footnote reference: `[^label]`.
    if opts.footnotes &&
      i + 2 < chars.length() &&
      chars[i] == '[' &&
      chars[i + 1] == '^' {
      let mut q = i + 2
      while q < chars.length() && chars[q] != ']' {
        q += 1
      }
      if q < chars.length() && q > i + 2 {
        let label = chars_to_string(sub_chars(chars, i + 2, q))
        if footnote_known(known_footnotes, label) {
          if buf.length() > 0 {
            out.push(Text(buf))
            buf = []
          }
          out.push(FootnoteRef(label))
          i = q + 1
          continue
        }
      }
      buf.push('[')
      i += 1
      continue
    }
    // Extended autolinks: www., http(s)://, ftp://.
    if opts.autolinks {
      match try_autolink_at(chars, i) {
        Some((href, text, end_pos)) => {
          if buf.length() > 0 {
            out.push(Text(buf))
            buf = []
          }
          out.push(Link([Text(text)], href, ""))
          i = end_pos
          continue
        }
        None => ()
      }
      // Email autolink: local@domain.tld (local part is in `buf`).
      match try_email_at(chars, i, buf) {
        Some((local_part, domain, end_pos)) => {
          // Split the local part off the buffered text.
          let local_len = local_part.length()
          let keep_len = buf.length() - local_len
          if keep_len > 0 {
            out.push(Text(sub_chars(buf, 0, keep_len)))
          }
          buf = []
          let addr = chars_to_string(local_part) + "@" + chars_to_string(domain)
          out.push(Link([Text(addr.to_array())], "mailto:" + addr, ""))
          i = end_pos
          continue
        }
        None => ()
      }
    }
    buf.push(chars[i])
    i += 1
  }
  if buf.length() > 0 {
    out.push(Text(buf))
  }
  out
}

///|
/// Try to match an extended autolink starting at `i`. The match
/// must start at a word boundary (start of text, whitespace or
/// punctuation that is not part of a URL). Returns (href, display
/// text, end position).
fn try_autolink_at(
  chars : Array[Char],
  i : Int32,
) -> (String, Array[Char], Int32)? {
  // Word boundary: previous char must not be alphanumeric or `/`.
  if i > 0 {
    let prev = chars[i - 1]
    if is_alnum(prev) || prev == '/' {
      return None
    }
  }
  let rest = chars_to_string(sub_chars(chars, i, chars.length()))
  let prefix = if rest.has_prefix("https://") {
    "https://"
  } else if rest.has_prefix("http://") {
    "http://"
  } else if rest.has_prefix("ftp://") {
    "ftp://"
  } else if rest.has_prefix("www.") {
    "www."
  } else {
    return None
  }
  let mut j = i + prefix.length()
  if j >= chars.length() {
    return None
  }
  // A www. autolink needs a domain with at least one dot.
  let mut has_dot = false
  while j < chars.length() {
    let c = chars[j]
    if c == ' ' || c == '\t' || c == '\n' || c == '<' || c == '"' || c == '\'' {
      break
    }
    if c == '.' {
      has_dot = true
    }
    j += 1
  }
  if prefix == "www." && !has_dot {
    return None
  }
  // Strip trailing punctuation that cannot end a URL.
  let mut end_pos = j
  while end_pos > i + prefix.length() {
    let c = chars[end_pos - 1]
    if c == '.' || c == ',' || c == ';' || c == ':' || c == '!' || c == '?' {
      end_pos -= 1
    } else if c == ')' {
      // Drop an unmatched closing paren.
      let mut open = 0
      let mut close = 0
      let mut k = i
      while k < end_pos {
        if chars[k] == '(' {
          open += 1
        } else if chars[k] == ')' {
          close += 1
        }
        k += 1
      }
      if close > open {
        end_pos -= 1
      } else {
        break
      }
    } else {
      break
    }
  }
  if end_pos <= i + prefix.length() {
    return None
  }
  let text = sub_chars(chars, i, end_pos)
  let href = if prefix == "www." {
    "http://" + chars_to_string(text)
  } else {
    chars_to_string(text)
  }
  Some((href, text, end_pos))
}

///|
/// Try to match an email address whose `@` is at position `i` and
/// whose local part is the tail of `buf` (already scanned text).
/// Returns (local part, domain, end position).
fn try_email_at(
  chars : Array[Char],
  i : Int32,
  buf : Array[Char],
) -> (Array[Char], Array[Char], Int32)? {
  if chars[i] != '@' {
    return None
  }
  // Local part: scan backwards in buf over local-part characters.
  let mut start = buf.length()
  while start > 0 {
    let c = buf[start - 1]
    if is_alnum(c) || c == '.' || c == '_' || c == '%' || c == '+' || c == '-' {
      start -= 1
    } else {
      break
    }
  }
  let local_len = buf.length() - start
  if local_len == 0 {
    return None
  }
  // The char before the local part must not be alphanumeric.
  if start > 0 && is_alnum(buf[start - 1]) {
    return None
  }
  // Domain: alnum, `.` and `-`, must contain a dot with >= 2
  // letters after the last dot. A trailing `.` or `-` is not part
  // of the address (the sentence-final dot in `foo@bar.baz.` stays
  // outside the link).
  let mut j = i + 1
  while j < chars.length() {
    let c = chars[j]
    if is_alnum(c) || c == '.' || c == '-' {
      j += 1
    } else {
      break
    }
  }
  while j > i + 1 && (chars[j - 1] == '.' || chars[j - 1] == '-') {
    j -= 1
  }
  if j <= i + 1 {
    return None
  }
  let domain = sub_chars(chars, i + 1, j)
  let mut last_dot = -1
  let mut k = 0
  while k < domain.length() {
    if domain[k] == '.' {
      last_dot = k
    }
    k += 1
  }
  if last_dot < 0 || domain.length() - last_dot - 1 < 2 {
    return None
  }
  // TLD must be letters only.
  let mut t = last_dot + 1
  while t < domain.length() {
    if !is_alpha(domain[t]) {
      return None
    }
    t += 1
  }
  // Domain must not end with '.' or '-'.
  if domain[domain.length() - 1] == '.' || domain[domain.length() - 1] == '-' {
    return None
  }
  Some((sub_chars(buf, start, buf.length()), domain, j))
}
