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
  tagfilter : Bool
  // Syntax-highlight fenced code blocks (MoonBit, JavaScript,
  // Python). Off by default, so CommonMark output is untouched.
  highlight : Bool
  // Definition lists (`Term\n:   Definition`, PHP Markdown Extra
  // style). Off by default.
  definition_lists : Bool
  // Subscript with single tildes (`H~2~O`). Off by default; when
  // strikethrough is on, a single `~x~` stays strikethrough
  // (GFM precedence) and this flag has no effect.
  subscript : Bool
  // Superscript with carets (`x^2^`). Off by default.
  superscript : Bool
  // Math formulas (`$...$` inline, `$$...$$` display/block).
  // Off by default; math content is never parsed as Markdown.
  math : Bool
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
    tagfilter: false,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: false,
  }
}

///|
/// All GFM extensions on (highlighting stays off: it is a
/// separate opt-in, not a GFM extension).
pub fn gfm_options() -> Options {
  Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: true,
    highlight: false,
    definition_lists: false,
    subscript: false,
    superscript: false,
    math: false,
  }
}

///|
/// GFM plus the extra (non-GFM) extensions: definition lists
/// and superscript. Subscript is left off here on purpose: with
/// strikethrough on, single `~x~` is strikethrough, so subscript
/// would be dead; enable it on its own via `with_subscript`
/// (with strikethrough off) when subscript is wanted.
pub fn extra_options() -> Options {
  Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: true,
    highlight: false,
    definition_lists: true,
    subscript: false,
    superscript: true,
    math: false,
  }
}

///|
/// GFM plus the extra extensions plus math formulas
/// (`$...$` / `$$...$$`). The "everything on" preset for the
/// demo and the CLI `--math` flag combined with `--extra`.
pub fn math_options() -> Options {
  Options::{
    gfm: true,
    tables: true,
    strikethrough: true,
    task_lists: true,
    autolinks: true,
    footnotes: true,
    tagfilter: true,
    highlight: false,
    definition_lists: true,
    subscript: false,
    superscript: true,
    math: true,
  }
}

///|
/// Render with math formulas on, everything else CommonMark:
/// `render` plus `$...$` / `$$...$$` only.
pub fn render_math(input : String) -> String {
  render_with_options(input, with_math(commonmark_options()))
}

///|
/// Copy `opts` with code highlighting turned on.
pub fn with_highlight(opts : Options) -> Options {
  Options::{
    gfm: opts.gfm,
    tables: opts.tables,
    strikethrough: opts.strikethrough,
    task_lists: opts.task_lists,
    autolinks: opts.autolinks,
    footnotes: opts.footnotes,
    tagfilter: opts.tagfilter,
    highlight: true,
    definition_lists: opts.definition_lists,
    subscript: opts.subscript,
    superscript: opts.superscript,
    math: opts.math,
  }
}

///|
/// Copy `opts` with definition lists turned on.
pub fn with_definition_lists(opts : Options) -> Options {
  Options::{
    gfm: opts.gfm,
    tables: opts.tables,
    strikethrough: opts.strikethrough,
    task_lists: opts.task_lists,
    autolinks: opts.autolinks,
    footnotes: opts.footnotes,
    tagfilter: opts.tagfilter,
    highlight: opts.highlight,
    definition_lists: true,
    subscript: opts.subscript,
    superscript: opts.superscript,
    math: opts.math,
  }
}

///|
/// Copy `opts` with subscript (`~x~`) turned on. Only takes
/// effect when strikethrough is off (see `Options.subscript`).
pub fn with_subscript(opts : Options) -> Options {
  Options::{
    gfm: opts.gfm,
    tables: opts.tables,
    strikethrough: opts.strikethrough,
    task_lists: opts.task_lists,
    autolinks: opts.autolinks,
    footnotes: opts.footnotes,
    tagfilter: opts.tagfilter,
    highlight: opts.highlight,
    definition_lists: opts.definition_lists,
    subscript: true,
    superscript: opts.superscript,
    math: opts.math,
  }
}

///|
/// Copy `opts` with superscript (`^x^`) turned on.
pub fn with_superscript(opts : Options) -> Options {
  Options::{
    gfm: opts.gfm,
    tables: opts.tables,
    strikethrough: opts.strikethrough,
    task_lists: opts.task_lists,
    autolinks: opts.autolinks,
    footnotes: opts.footnotes,
    tagfilter: opts.tagfilter,
    highlight: opts.highlight,
    definition_lists: opts.definition_lists,
    subscript: opts.subscript,
    superscript: true,
    math: opts.math,
  }
}

///|
/// Copy `opts` with math formulas (`$...$` / `$$...$$`) turned on.
pub fn with_math(opts : Options) -> Options {
  Options::{
    gfm: opts.gfm,
    tables: opts.tables,
    strikethrough: opts.strikethrough,
    task_lists: opts.task_lists,
    autolinks: opts.autolinks,
    footnotes: opts.footnotes,
    tagfilter: opts.tagfilter,
    highlight: opts.highlight,
    definition_lists: opts.definition_lists,
    subscript: opts.subscript,
    superscript: opts.superscript,
    math: true,
  }
}

// ---------------------------------------------------------------------
// Disallowed raw HTML (tagfilter)
// ---------------------------------------------------------------------

///|
/// True when `name` is a tag the GFM tagfilter extension
/// disallows: `title`, `textarea`, `style`, `xmp`, `iframe`,
/// `noembed`, `noframes`, `script`, `plaintext` (case-insensitive).
fn is_disallowed_tag(name : Array[Char]) -> Bool {
  let lower = @internal.chars_to_string(@internal.ascii_lower(name))
  lower == "title" ||
  lower == "textarea" ||
  lower == "style" ||
  lower == "xmp" ||
  lower == "iframe" ||
  lower == "noembed" ||
  lower == "noframes" ||
  lower == "script" ||
  lower == "plaintext"
}

///|
/// Escape the `<` of disallowed tags in raw HTML (opening and
/// closing tags alike, e.g. `<script>` and `</script>` become
/// `&lt;script>` and `&lt;/script>`); everything else passes
/// through unchanged. This is the cmark-gfm tagfilter extension:
/// it scans the raw HTML as text, so a disallowed tag inside an
/// HTML block is filtered just like one inline.
pub fn filter_disallowed_html(chars : Array[Char]) -> String {
  let out = []
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '<' {
      let mut j = i + 1
      if j < chars.length() && chars[j] == '/' {
        j += 1
      }
      let mut k = j
      while k < chars.length() && @internal.is_alpha(chars[k]) {
        k += 1
      }
      if k > j && is_disallowed_tag(@internal.sub_chars(chars, j, k)) {
        @internal.push_chars(out, "&lt;".to_array())
        i += 1
        continue
      }
    }
    out.push(chars[i])
    i += 1
  }
  @internal.chars_to_string(out)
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
    trimmed.push(@internal.trim_chars(cell))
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
  let t = @internal.trim_chars(cell)
  let mut left_colon = false
  let mut right_colon = false
  let mut s = 0
  let mut e = t.length()
  if e > 0 && t[0] == ':' {
    left_colon = true
    s = 1
  }
  if e > s && t[e - 1] == ':' {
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
  // cmark-gfm accepts a single `-` as a delimiter cell (e.g. the
  // `|x|` / `|-|` table in its extensions test suite); the GFM
  // spec only requires one or more hyphens, optionally with
  // colons for alignment.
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
  if @internal.count_leading_spaces(header_line) > 3 ||
    @internal.count_leading_spaces(delim_line) > 3 {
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
    // Like cmark-gfm, a table runs until a blank line: any
    // non-blank line is a row, even one without pipes (it becomes
    // a single-cell row, padded with empty cells) — see the
    // cmark-gfm spec example where a bare `bar` line is a row.
    // But a line that starts another block (blockquote, heading,
    // fence, thematic break, list, HTML block) ends the table,
    // exactly as it would end a paragraph.
    if @internal.is_blank_line(line) ||
      can_interrupt_paragraph(line, @internal.count_leading_spaces(line)) {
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
/// stripped, or 4 when the line is indented by 6 or more, so an
/// 8-space line becomes an indented code block with exact
/// content, as in cmark-gfm), and blank lines belong to it too
/// when an indented line follows them — so a footnote can hold a
/// nested list, a fenced code block or a second paragraph. The
/// spaces after the colon on the definition line itself are all
/// stripped. A definition-looking line inside a fenced code
/// block is code, not a definition: fence state is tracked
/// while scanning, so such lines stay in the document (and an
/// indented code block cannot hold a definition either, since
/// a definition line may be indented by at most 3 spaces).
/// A definition inside a blockquote (`> [^label]: body`, any
/// nesting depth) is extracted the same way, with quoted
/// continuation lines; the quote keeps a bare `>` placeholder
/// where the definition stood so surrounding quoted
/// paragraphs stay separate, and a placeholder left with no
/// quoted content around it is removed again. A fenced code
/// block inside a blockquote likewise shields the lines in
/// it. (A definition indented under a list item needs no
/// special case: at most 3 spaces of indent already reaches
/// it, and its continuation lines are the indented ones.)
pub fn extract_footnotes(input : String) -> (String, Map[String, String]) {
  // Fast path: no footnote marker anywhere, so there is nothing
  // to extract. This runs on every GFM render, and the full path
  // splits the whole document into lines and rebuilds it.
  if !input.contains("[^") {
    return (input, Map([]))
  }
  let lines = @internal.split_lines(input)
  let defs = Map([])
  let keep = []
  // Indices into `keep` of bare-`>` placeholders left where
  // a quoted definition was extracted; cleaned up below.
  let placeholders = []
  let mut i = 0
  // Fenced-code state: the fence character and run length
  // of the opening fence, or ('\u{0}', 0) outside a fence,
  // plus the blockquote depth the fence was opened at.
  // Lines inside a fence are kept verbatim and never read
  // as footnote definitions.
  let mut fence_char : Char = '\u{0}'
  let mut fence_len = 0
  let mut fence_depth = 0
  while i < lines.length() {
    let line = lines[i]
    let (depth, rest) = strip_blockquote_prefix(line)
    let indent = @internal.count_leading_spaces(rest)
    if fence_len > 0 && depth >= fence_depth {
      keep.push(line)
      if depth == fence_depth &&
        is_closing_fence(rest, indent, fence_char, fence_len) {
        fence_len = 0
      }
      i += 1
      continue
    }
    // A line shallower than the fence's blockquote depth
    // ends the quote, and with it any fence left open in it.
    fence_len = 0
    match opening_fence(rest, indent) {
      Some((ch, len)) => {
        fence_char = ch
        fence_len = len
        fence_depth = depth
        keep.push(line)
        i += 1
        continue
      }
      None => ()
    }
    let def = if indent <= 3 { try_footnote_def(rest, indent) } else { None }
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
          // Continuation lines live at the definition's own
          // blockquote depth; the checks below run on the
          // line with its quote prefix stripped.
          let (next_depth, next) = strip_blockquote_prefix(lines[j])
          if next_depth != depth {
            break
          }
          if @internal.is_blank_line(next) {
            pending_blanks += 1
            j += 1
            continue
          }
          if @internal.count_leading_spaces(next) >= 2 {
            let mut b = 0
            while b < pending_blanks {
              full_body += "\n"
              b += 1
            }
            pending_blanks = 0
            // Strip the footnote container indent from the
            // continuation line: 4 spaces when the line is
            // indented by 6 or more (so an 8-space line becomes
            // an indented code block with exact content, as in
            // cmark-gfm), otherwise 2 spaces (so a 2-space
            // nested list item keeps its relative indent and
            // stays nested — moonmark's documented 2-space
            // continuation extension).
            let indent = @internal.count_leading_spaces(next)
            let strip = if indent >= 6 { 4 } else { 2 }
            full_body += "\n" +
              @internal.chars_to_string(
                @internal.sub_chars(next, strip, next.length()),
              )
            j += 1
          } else {
            break
          }
        }
        let key = @internal.chars_to_string(label)
        if !defs.contains(key) {
          defs.set(key, full_body)
        }
        if depth > 0 {
          // Keep the blockquote's shape where the definition
          // stood; removed again below if nothing quoted
          // remains around it.
          let placeholder = []
          let mut d = 0
          while d < depth {
            placeholder.push('>')
            d += 1
          }
          placeholders.push(keep.length())
          keep.push(placeholder)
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
  // A placeholder with no quoted content on either side
  // (the definition was the whole blockquote) would render
  // as an empty blockquote; drop those. One between quoted
  // lines stays, keeping the paragraphs around it separate.
  let dropped = Map([])
  for idx in placeholders {
    let mut prev_quoted = false
    let mut p = idx - 1
    while p >= 0 && @internal.is_blank_line(keep[p]) {
      p -= 1
    }
    if p >= 0 {
      let (d, _) = strip_blockquote_prefix(keep[p])
      prev_quoted = d > 0
    }
    let mut next_quoted = false
    let mut q = idx + 1
    while q < keep.length() && @internal.is_blank_line(keep[q]) {
      q += 1
    }
    if q < keep.length() {
      let (d, _) = strip_blockquote_prefix(keep[q])
      next_quoted = d > 0
    }
    if !prev_quoted && !next_quoted {
      dropped.set(idx, true)
    }
  }
  let out = StringBuilder()
  let mut k = 0
  let mut written = 0
  while k < keep.length() {
    if dropped.contains(k) {
      k += 1
      continue
    }
    if written > 0 {
      out.write_string("\n")
    }
    out.write_string(@internal.chars_to_string(keep[k]))
    written += 1
    k += 1
  }
  // NB: `String::length()` counts UTF-16 code units, while
  // `to_array()` yields one `Char` per Unicode scalar, so an
  // astral character (e.g. 🍄) makes the two disagree by one and
  // indexing with the string length would run past the end.
  // Use the char array's own length here.
  let input_chars = input.to_array()
  if input_chars.length() > 0 && input_chars[input_chars.length() - 1] == '\n' {
    out.write_string("\n")
  }
  (out.to_string(), defs)
}

///|
/// Strip blockquote markers from a line: repeatedly, at
/// most 3 spaces, a `>`, and one optional space after it
/// (CommonMark). Returns the nesting depth and the rest of
/// the line; a line with no marker returns depth 0 and
/// itself.
fn strip_blockquote_prefix(line : Array[Char]) -> (Int32, Array[Char]) {
  let mut depth = 0
  let mut pos = 0
  while true {
    let mut p = pos
    let mut spaces = 0
    while p < line.length() && line[p] == ' ' && spaces < 4 {
      p += 1
      spaces += 1
    }
    if spaces > 3 || p >= line.length() || line[p] != '>' {
      break
    }
    p += 1
    if p < line.length() && line[p] == ' ' {
      p += 1
    }
    depth += 1
    pos = p
  }
  if depth == 0 {
    (0, line)
  } else {
    (depth, @internal.sub_chars(line, pos, line.length()))
  }
}

///|
/// The fence a line opens, if any: at most 3 leading
/// spaces, then a run of at least 3 backticks or tildes.
/// A backtick fence's info string may not contain a
/// backtick (CommonMark), so such a line is not a fence.
fn opening_fence(line : Array[Char], indent : Int32) -> (Char, Int32)? {
  if indent > 3 || indent >= line.length() {
    return None
  }
  let ch = line[indent]
  if ch != '`' && ch != '~' {
    return None
  }
  let mut len = 0
  while indent + len < line.length() && line[indent + len] == ch {
    len += 1
  }
  if len < 3 {
    return None
  }
  if ch == '`' {
    let mut k = indent + len
    while k < line.length() {
      if line[k] == '`' {
        return None
      }
      k += 1
    }
  }
  Some((ch, len))
}

///|
/// True when a line closes a fence opened with `len`
/// copies of `ch`: at most 3 leading spaces, a run of at
/// least `len` copies of `ch`, and nothing after it but
/// spaces (CommonMark).
fn is_closing_fence(
  line : Array[Char],
  indent : Int32,
  ch : Char,
  len : Int32,
) -> Bool {
  if indent > 3 {
    return false
  }
  let mut run = 0
  while indent + run < line.length() && line[indent + run] == ch {
    run += 1
  }
  if run < len {
    return false
  }
  let mut k = indent + run
  while k < line.length() {
    if line[k] != ' ' && line[k] != '\t' {
      return false
    }
    k += 1
  }
  true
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
  let label = @internal.sub_chars(line, p + 2, q)
  if q + 1 >= line.length() || line[q + 1] != ':' {
    return None
  }
  // All spaces after the colon are stripped (cmark-gfm: the
  // definition's first line is never an indented code block, so
  // `[^x]:       text` is a plain paragraph, not code).
  let mut r = q + 2
  while r < line.length() && line[r] == ' ' {
    r += 1
  }
  Some(
    (
      label,
      @internal.chars_to_string(@internal.sub_chars(line, r, line.length())),
    ),
  )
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
    @internal.sub_chars(text, rest_start + 1, text.length())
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
  // Fast path: no two neighbouring Text nodes, nothing to merge
  // (the common case; avoids copying every text run).
  let mut adjacent = false
  let mut prev_text = false
  for node in nodes {
    let is_text = match node {
      Text(_) => true
      _ => false
    }
    if is_text && prev_text {
      adjacent = true
      break
    }
    prev_text = is_text
  }
  if !adjacent {
    return nodes
  }
  let out = []
  let mut buf = []
  let mut have_buf = false
  for node in nodes {
    match node {
      Text(chars) => {
        @internal.push_chars(buf, chars)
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
  apply_gfm_inline_in_link(nodes, opts, known_footnotes, false)
}

///|
/// Like `apply_gfm_inline`, but `in_link` records that the nodes
/// are already inside a link (or an image's alt text): extended
/// autolinks and email addresses must not be recognised there,
/// or an angle-bracket autolink `<http://x>` would be re-linked
/// inside itself (`<a href="..."><a href="...">...</a></a>`).
/// Footnotes still apply inside links (strikethrough is a
/// delimiter, already resolved by the inline parser).
fn apply_gfm_inline_in_link(
  nodes : Array[Inline],
  opts : Options,
  known_footnotes : Array[String],
  in_link : Bool,
) -> Array[Inline] {
  if !opts.strikethrough && !opts.autolinks && !opts.footnotes {
    return nodes
  }
  let nodes = merge_adjacent_text(nodes)
  let out = []
  for node in nodes {
    match node {
      Text(chars) => {
        let parts = gfm_split_text(chars, opts, known_footnotes, in_link)
        for part in parts {
          out.push(part)
        }
      }
      Emph(children) =>
        out.push(
          Emph(
            apply_gfm_inline_in_link(children, opts, known_footnotes, in_link),
          ),
        )
      Strong(children) =>
        out.push(
          Strong(
            apply_gfm_inline_in_link(children, opts, known_footnotes, in_link),
          ),
        )
      Link(children, dest, title) =>
        out.push(
          Link(
            apply_gfm_inline_in_link(children, opts, known_footnotes, true),
            dest,
            title,
          ),
        )
      Image(children, dest, title) =>
        out.push(
          Image(
            apply_gfm_inline_in_link(children, opts, known_footnotes, true),
            dest,
            title,
          ),
        )
      Strikethrough(children) =>
        out.push(
          Strikethrough(
            apply_gfm_inline_in_link(children, opts, known_footnotes, in_link),
          ),
        )
      Subscript(children) =>
        out.push(
          Subscript(
            apply_gfm_inline_in_link(children, opts, known_footnotes, in_link),
          ),
        )
      Superscript(children) =>
        out.push(
          Superscript(
            apply_gfm_inline_in_link(children, opts, known_footnotes, in_link),
          ),
        )
      _ => out.push(node)
    }
  }
  out
}

///|
/// Split one raw text run into GFM inline nodes: footnote
/// references and extended autolinks. (Strikethrough is handled
/// by the delimiter stack in the inline parser, not here.)
/// Anything that does not match an extension stays plain text.
fn gfm_split_text(
  chars : Array[Char],
  opts : Options,
  known_footnotes : Array[String],
  in_link : Bool,
) -> Array[Inline] {
  let out = []
  let mut buf = []
  let mut i = 0
  // Flush the accumulated plain text as one Text node.
  // (Implemented inline at each emission point below via flush().)
  while i < chars.length() {
    // Strikethrough is NOT handled here: `~` runs are delimiters
    // on the inline parser's delimiter stack (see
    // `handle_tilde_run` in inline.mbt), so they match across
    // already-parsed emphasis/code nodes exactly as cmark-gfm
    // does. A run this post-pass sees is one the stack left
    // unmatched, and it stays literal text.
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
        let label = @internal.chars_to_string(
          @internal.sub_chars(chars, i + 2, q),
        )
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
    // Extended autolinks: www., http(s)://, ftp://, and email
    // addresses. Never inside an existing link (see
    // `apply_gfm_inline_in_link`).
    if opts.autolinks && !in_link {
      // Only w/h/f can start www./http(s)://ftp:// and only @
      // can complete an email address; gating on the trigger
      // character keeps plain text at one comparison per char.
      let c = chars[i]
      if c == 'w' || c == 'h' || c == 'f' {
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
      }
      // Email autolink: the local part (and possibly a leading
      // `mailto:` / `xmpp:` scheme) is the tail of `buf`.
      if c == '@' {
        match try_email_at(chars, i, buf) {
          Some((link_start, href, text, end_pos)) => {
            // Split the link text off the buffered text.
            if link_start > 0 {
              out.push(Text(@internal.sub_chars(buf, 0, link_start)))
            }
            buf = []
            out.push(Link([Text(text.to_array())], href, ""))
            i = end_pos
            continue
          }
          None => ()
        }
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
/// True when `c` can appear in a domain name (cmark-gfm
/// `check_domain` / `is_valid_hostchar`): ASCII letters and
/// digits, `-` and `_`, or a non-ASCII character that is neither
/// whitespace nor punctuation (so `å` and `🍄` are host characters,
/// but `.`, `/`, `?` and friends are not).
fn is_domain_char(c : Char) -> Bool {
  @internal.is_alnum(c) ||
  c == '-' ||
  c == '_' ||
  (
    c.to_int() >= 128 &&
    !@internal.is_unicode_ws(c) &&
    !@internal.is_ascii_punct(c)
  )
}

///|
/// Scan a domain starting at `start` (cmark-gfm `check_domain`):
/// segments of domain characters separated by `.`. Returns the
/// index just past the domain, or None when it is not a valid
/// domain for the requested mode. For `www.` links the domain
/// must contain a dot and must not have an underscore in either
/// of its last two segments (`www.xxx.yyy._zzz` and
/// `www.xxx._yyy.zzz` do not link, `www._xxx.yyy.zzz` does);
/// for `http://` etc. no dot is required. (The cmark-gfm escape
/// hatch that accepts underscores in domains with more than 10
/// segments is not reproduced — it only matters for pathological
/// input.)
fn gfm_domain_end(
  chars : Array[Char],
  start : Int32,
  need_dot : Bool,
) -> Int32? {
  let mut i = start
  let mut dots = 0
  let mut uscore_prev = 0
  let mut uscore_cur = 0
  let mut n = 0
  while i < chars.length() {
    let c = chars[i]
    if is_domain_char(c) {
      if c == '_' {
        uscore_cur += 1
      }
      i += 1
      n += 1
    } else if c == '.' {
      dots += 1
      uscore_prev = uscore_cur
      uscore_cur = 0
      i += 1
      n += 1
    } else {
      break
    }
  }
  if n == 0 {
    return None
  }
  if need_dot && dots == 0 {
    return None
  }
  if uscore_prev > 0 || uscore_cur > 0 {
    return None
  }
  Some(i)
}

///|
/// Trim the end of an autolink the cmark-gfm way
/// (`autolink_delim` in extensions/autolink.c): trailing
/// punctuation `? ! . , : * _ ~ ' "` is not part of the link; a
/// trailing `)` is dropped when there are more closing than
/// opening parentheses in the link; a trailing `;` is dropped
/// together with a preceding `&alnum+` when it looks like an
/// entity reference (`www.x.com/?q=a&hl;` links only up to `?q=a`).
/// `start` is the first index of the link, `end` the first index
/// past the raw (untrimmed) match.
fn gfm_trim_link_end(chars : Array[Char], start : Int32, end : Int32) -> Int32 {
  let mut end_pos = end
  while end_pos > start {
    let c = chars[end_pos - 1]
    if c == '?' ||
      c == '!' ||
      c == '.' ||
      c == ',' ||
      c == ':' ||
      c == '*' ||
      c == '_' ||
      c == '~' ||
      c == '\'' ||
      c == '"' {
      end_pos -= 1
    } else if c == ')' {
      // Drop an unmatched closing paren.
      let mut open = 0
      let mut close = 0
      let mut k = start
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
    } else if c == ';' {
      // Entity-like tail: `&` + letters + `;` is excluded whole.
      let mut p = end_pos - 2
      while p > start && @internal.is_alpha(chars[p]) {
        p -= 1
      }
      if p < end_pos - 2 && p >= start && chars[p] == '&' {
        end_pos = p
      } else {
        end_pos -= 1
      }
    } else {
      break
    }
  }
  end_pos
}

///|
/// Try to match an extended autolink starting at `i` (cmark-gfm
/// `www_match` / `url_match` in extensions/autolink.c). Returns
/// (href, display text, end position).
///
/// - `www.` must be at the start of the text, or after
///   whitespace or one of `* _ ~ (`; it needs a valid domain
///   (see `gfm_domain_end`).
/// - `http://`, `https://`, `ftp://` need a valid domain after
///   the scheme (no dot required); the character before the
///   scheme must not be a letter, or the scheme would be part
///   of a longer word (`ahttp://x` does not link).
/// After the domain, zero or more non-space, non-`<` characters
/// may follow; the end is trimmed by `gfm_trim_link_end`.
fn try_autolink_at(
  chars : Array[Char],
  i : Int32,
) -> (String, Array[Char], Int32)? {
  // Compare the scheme in place. Building a String of the
  // remaining text here (the old code) made GFM rendering
  // quadratic in the length of each text run.
  let prefix = if @internal.chars_start_with_at(chars, i, "https://") {
    "https://"
  } else if @internal.chars_start_with_at(chars, i, "http://") {
    "http://"
  } else if @internal.chars_start_with_at(chars, i, "ftp://") {
    "ftp://"
  } else if @internal.chars_start_with_at(chars, i, "www.") {
    "www."
  } else {
    return None
  }
  let is_www = prefix == "www."
  if is_www {
    // www. boundary: start, whitespace, or `* _ ~ (`.
    if i > 0 {
      let prev = chars[i - 1]
      if prev != ' ' &&
        prev != '\t' &&
        prev != '\n' &&
        prev != '*' &&
        prev != '_' &&
        prev != '~' &&
        prev != '(' {
        return None
      }
    }
  } else if i > 0 && @internal.is_alpha(chars[i - 1]) {
    // A letter before the scheme means a longer word.
    return None
  }
  let dom_start = i + prefix.length()
  match gfm_domain_end(chars, dom_start, is_www) {
    Some(dom_end) => {
      // Extend over the path: non-space, non-`<` characters.
      let mut j = dom_end
      while j < chars.length() {
        let c = chars[j]
        if @internal.is_unicode_ws(c) || c == '<' {
          break
        }
        j += 1
      }
      let end_pos = gfm_trim_link_end(chars, i, j)
      if end_pos <= dom_start {
        return None
      }
      let text = @internal.sub_chars(chars, i, end_pos)
      let href = if is_www {
        "http://" + @internal.chars_to_string(text)
      } else {
        @internal.chars_to_string(text)
      }
      Some((href, text, end_pos))
    }
    None => None
  }
}

///|
/// True when the `len` characters ending just before `pos` in
/// `buf` spell `protocol` (e.g. `mailto:`) and the character
/// before the protocol — if any — is not alphanumeric
/// (cmark-gfm `validate_protocol`).
fn has_protocol_before(
  buf : Array[Char],
  pos : Int32,
  protocol : String,
) -> Bool {
  let p = protocol.to_array()
  if pos < p.length() {
    return false
  }
  let mut k = 0
  while k < p.length() {
    if buf[pos - p.length() + k] != p[k] {
      return false
    }
    k += 1
  }
  if pos == p.length() {
    return true
  }
  !@internal.is_alnum(buf[pos - p.length() - 1])
}

///|
/// Try to match an email address whose `@` is at position `i`
/// (cmark-gfm `postprocess_text` in extensions/autolink.c). The
/// local part is the tail of `buf` (already scanned text).
/// Returns (link start in `buf`, href, display text, end
/// position).
///
/// Rules (GFM spec, extended autolinks): the local part is one
/// or more alphanumeric / `.` / `-` / `_` / `+` characters; the
/// domain is alphanumeric / `-` / `_` characters separated by
/// periods, with at least one period followed by a letter; the
/// last character must be a letter or `.` — a trailing `-` or `_`
/// invalidates the whole address (`a@b.c-` does not link at
/// all), while a trailing `.` is trimmed off. There is no
/// minimum TLD length (`a.b-c_d@a.b` links).
///
/// A leading `mailto:` or `xmpp:` scheme is part of the link
/// (`mailto:scyther@pokemon.com` links as a whole, with the
/// scheme as its own href); `mmmmailto:scyther@...` does not
/// include the scheme, because `mmmmailto` is not `mailto:`.
/// For `xmpp:` addresses a `/path` after the domain is part of
/// the link.
fn try_email_at(
  chars : Array[Char],
  i : Int32,
  buf : Array[Char],
) -> (Int32, String, String, Int32)? {
  if chars[i] != '@' {
    return None
  }
  // Rewind over the local part. A `:` on the way back may start
  // a `mailto:` / `xmpp:` scheme, which is then included.
  let mut start = buf.length()
  let mut is_xmpp = false
  let mut has_scheme = false
  let mut stop = false
  while start > 0 && !stop {
    let c = buf[start - 1]
    if @internal.is_alnum(c) || c == '.' || c == '+' || c == '-' || c == '_' {
      start -= 1
    } else if c == ':' {
      if has_protocol_before(buf, start, "mailto:") {
        has_scheme = true
        start -= 1
      } else if has_protocol_before(buf, start, "xmpp:") {
        has_scheme = true
        is_xmpp = true
        start -= 1
      } else {
        stop = true
      }
    } else {
      stop = true
    }
  }
  let local_len = buf.length() - start
  if local_len == 0 {
    return None
  }
  // Scan the domain after `@`: alnum continues; a second `@`
  // abandons this match (the outer scan will retry there);
  // `.` only counts as a domain dot when followed by a letter;
  // `/` is allowed only for `xmpp:`; `-` and `_` continue;
  // anything else ends the address.
  let mut j = i + 1
  let mut dots = 0
  let mut second_at = false
  while j < chars.length() {
    let c = chars[j]
    if @internal.is_alnum(c) {
      j += 1
    } else if c == '@' {
      second_at = true
      break
    } else if c == '.' &&
      j + 1 < chars.length() &&
      @internal.is_alpha(chars[j + 1]) {
      dots += 1
      j += 1
    } else if c == '/' && is_xmpp {
      j += 1
    } else if c == '-' || c == '_' {
      j += 1
    } else {
      break
    }
  }
  if second_at {
    return None
  }
  let dom_len = j - (i + 1)
  if dom_len < 2 || dots == 0 {
    return None
  }
  // The last character must be a letter or `.`.
  let last = chars[j - 1]
  if !@internal.is_alpha(last) && last != '.' {
    return None
  }
  // Trim trailing punctuation the autolink way (a trailing `.`
  // is dropped; the scheme, when present, is part of the match).
  let match_start = i - (buf.length() - start)
  let end_pos = gfm_trim_link_end(chars, match_start, j)
  if end_pos <= i + 1 {
    return None
  }
  let text = @internal.chars_to_string(
      @internal.sub_chars(buf, start, buf.length()),
    ) +
    @internal.chars_to_string(@internal.sub_chars(chars, i, end_pos))
  let href = if has_scheme { text } else { "mailto:" + text }
  Some((start, href, text, end_pos))
}
