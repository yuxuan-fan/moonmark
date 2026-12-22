///|
/// A Markdown linter built on moonmark's own parser helpers.
///
/// It works on the source text (line by line), so every issue can
/// point at a line number. Checks:
///
/// - `empty-link` — an inline link or image with an empty
///   destination: `[text]()` / `![alt]()`.
/// - `malformed-link` — an inline destination with an unquoted
///   space (`[a](foo bar)`), or an unclosed `(`.
/// - `undefined-ref` — a full or collapsed reference link
///   (`[text][label]`, `[text][]`) whose label has no definition.
/// - `undefined-footnote` — a `[^label]` reference with no
///   `[^label]:` definition (only when footnotes are on).
/// - `heading-jump` — an ATX heading that skips a level
///   (`#` then `###`).
/// - `unclosed-code-fence` — a fenced code block that is never
///   closed.
/// - `table-columns` — a table row whose cell count differs from
///   the header (only when tables are on).
///
/// Deliberate limits (documented, not bugs): bare shortcut
/// references (`[text]` with no brackets after it) are not
/// flagged, because ordinary bracketed prose (`[see note]`)
/// would be a false positive; setext headings and headings
/// inside block quotes or lists are not tracked for jumps;
/// link destinations inside inline code spans and fenced code
/// blocks are ignored.

///|
/// One linter finding: the 1-based line, the rule id, and a
/// human-readable message.
pub(all) struct LintIssue {
  line : Int32
  rule : String
  message : String
}

///|
/// Lint `input` with GFM extensions on (tables and footnotes are
/// checked). Returns the issues found, in document order.
pub fn lint(input : String) -> Array[LintIssue] {
  lint_with_options(input, gfm_options())
}

///|
/// Lint `input` with explicit options.
pub fn lint_with_options(input : String, opts : Options) -> Array[LintIssue] {
  let lines = @internal.split_lines(input)
  let issues = []
  // Pass 1: collect link reference and footnote definitions.
  let link_defs = Map([])
  let footnote_defs = Map([])
  collect_lint_defs(lines, link_defs, footnote_defs)
  // Pass 2: scan lines, tracking fenced code blocks and the
  // previous heading level.
  let mut in_fence = false
  let mut fence_char = '`'
  let mut fence_len = 0
  let mut fence_start = 0
  let mut prev_heading = 0
  let mut i = 0
  while i < lines.length() {
    let line = lines[i]
    let lineno = i + 1
    if in_fence {
      if is_fence_close(line, fence_char, fence_len) {
        in_fence = false
      }
      i += 1
      continue
    }
    match fence_open(line) {
      Some((ch, len)) => {
        in_fence = true
        fence_char = ch
        fence_len = len
        fence_start = lineno
        i += 1
        continue
      }
      None => ()
    }
    // Tables cannot interrupt a paragraph, so only look for one
    // at a block boundary (start of document or after a blank).
    if opts.tables && (i == 0 || @internal.is_blank_line(lines[i - 1])) {
      match try_table(lines, i, lines.length()) {
        Some((_, end)) => {
          let header_len = split_table_cells(lines[i]).length()
          let mut j = i + 2
          while j < end {
            let n = split_table_cells(lines[j]).length()
            if n != header_len {
              issues.push(LintIssue::{
                line: j + 1,
                rule: "table-columns",
                message: "Table row has " +
                n.to_string() +
                " cell(s), but the header has " +
                header_len.to_string(),
              })
            }
            j += 1
          }
          i = end
          continue
        }
        None => ()
      }
    }
    // ATX heading level jumps.
    match atx_heading_level(line) {
      Some(level) => {
        if prev_heading > 0 && level > prev_heading + 1 {
          issues.push(LintIssue::{
            line: lineno,
            rule: "heading-jump",
            message: "Heading jumps from H" +
            prev_heading.to_string() +
            " to H" +
            level.to_string() +
            " (skips H" +
            (prev_heading + 1).to_string() +
            ")",
          })
        }
        prev_heading = level
      }
      None => ()
    }
    scan_line_links(line, lineno, link_defs, footnote_defs, opts, issues)
    i += 1
  }
  if in_fence {
    issues.push(LintIssue::{
      line: fence_start,
      rule: "unclosed-code-fence",
      message: "Code fence opened here is never closed",
    })
  }
  // Keep issues in document order (the unclosed-fence issue is
  // only known at the end of the scan).
  let mut s = 1
  while s < issues.length() {
    let cur = issues[s]
    let mut t = s
    while t > 0 && issues[t - 1].line > cur.line {
      issues[t] = issues[t - 1]
      t -= 1
    }
    issues[t] = cur
    s += 1
  }
  issues
}

///|
/// Render lint results as a human-readable report: one line per
/// issue (`line N [rule] message`), or a clean bill of health.
pub fn lint_report(input : String) -> String {
  lint_report_with_options(input, gfm_options())
}

///|
/// Render lint results with explicit options.
pub fn lint_report_with_options(input : String, opts : Options) -> String {
  let issues = lint_with_options(input, opts)
  let sb = StringBuilder()
  if issues.length() == 0 {
    sb.write_string("moonmark lint: no issues found\n")
    return sb.to_string()
  }
  sb.write_string(
    "moonmark lint: " + issues.length().to_string() + " issue(s)\n",
  )
  for issue in issues {
    sb.write_string(
      "line " +
      issue.line.to_string() +
      " [" +
      issue.rule +
      "] " +
      issue.message +
      "\n",
    )
  }
  sb.to_string()
}

// ---------------------------------------------------------------------
// Definitions (pass 1)
// ---------------------------------------------------------------------

///|
/// Collect link reference definitions (`[label]: dest`) and
/// footnote definitions (`[^label]: body`) at the top level.
fn collect_lint_defs(
  lines : Array[Array[Char]],
  link_defs : Map[String, Bool],
  footnote_defs : Map[String, Bool],
) -> Unit {
  for line in lines {
    let indent = @internal.count_leading_spaces(line)
    if indent > 3 || indent >= line.length() || @internal.is_blank_line(line) {
      continue
    }
    if line[indent] != '[' {
      continue
    }
    match find_label_end(line, indent) {
      Some(end) => {
        let label = @internal.chars_to_string(
          @internal.sub_chars(line, indent + 1, end),
        )
        // The character after `]` (skipping spaces) must be `:`.
        let mut k = end + 1
        while k < line.length() && (line[k] == ' ' || line[k] == '\t') {
          k += 1
        }
        if k >= line.length() || line[k] != ':' {
          continue
        }
        if label.has_prefix("^") {
          let name = label[1:label.length()].to_owned()
          if name != "" {
            footnote_defs.set(name, true)
          }
        } else {
          let norm = @internal.chars_to_string(
            @internal.normalize_label(label.to_array()),
          )
          if norm != "" {
            link_defs.set(norm, true)
          }
        }
      }
      None => ()
    }
  }
}

// ---------------------------------------------------------------------
// Fences and headings
// ---------------------------------------------------------------------

///|
/// A fence opening line: up to 3 leading spaces, then a run of 3+
/// backticks or tildes. Returns the fence character and run length.
fn fence_open(line : Array[Char]) -> (Char, Int32)? {
  let indent = @internal.count_leading_spaces(line)
  if indent > 3 || indent >= line.length() {
    return None
  }
  let c = line[indent]
  if c != '`' && c != '~' {
    return None
  }
  let mut n = 0
  let mut k = indent
  while k < line.length() && line[k] == c {
    n += 1
    k += 1
  }
  if n < 3 {
    return None
  }
  Some((c, n))
}

///|
/// True when `line` closes a fence of `ch` opened with length
/// `len`: same character, a run at least as long, and nothing but
/// spaces after the run (a closing fence has no info string).
fn is_fence_close(line : Array[Char], ch : Char, len : Int32) -> Bool {
  let indent = @internal.count_leading_spaces(line)
  if indent > 3 || indent >= line.length() {
    return false
  }
  if line[indent] != ch {
    return false
  }
  let mut n = 0
  let mut k = indent
  while k < line.length() && line[k] == ch {
    n += 1
    k += 1
  }
  if n < len {
    return false
  }
  while k < line.length() {
    if line[k] != ' ' && line[k] != '\t' {
      return false
    }
    k += 1
  }
  true
}

///|
/// ATX heading level of `line` (`# ` … `###### `, up to 3 leading
/// spaces), or None. Setext headings are not tracked.
fn atx_heading_level(line : Array[Char]) -> Int32? {
  let indent = @internal.count_leading_spaces(line)
  if indent > 3 || indent >= line.length() {
    return None
  }
  let mut n = 0
  let mut k = indent
  while k < line.length() && line[k] == '#' {
    n += 1
    k += 1
  }
  if n == 0 || n > 6 {
    return None
  }
  if k >= line.length() {
    return Some(n)
  }
  if line[k] == ' ' || line[k] == '\t' {
    return Some(n)
  }
  None
}

// ---------------------------------------------------------------------
// Inline links on one line
// ---------------------------------------------------------------------

///|
/// Index of the `]` matching the `[` at `open` (nested brackets
/// count), or None when the label never closes.
fn find_label_end(line : Array[Char], open : Int32) -> Int32? {
  let mut depth = 1
  let mut k = open + 1
  while k < line.length() {
    if line[k] == '\\' {
      k += 2
      continue
    }
    if line[k] == '[' {
      depth += 1
    } else if line[k] == ']' {
      depth -= 1
      if depth == 0 {
        return Some(k)
      }
    }
    k += 1
  }
  None
}

///|
/// Index of the `)` matching the `(` at `open` (nested parens
/// count), or None when it never closes.
fn find_inline_dest_end(line : Array[Char], open : Int32) -> Int32? {
  let mut depth = 1
  let mut k = open + 1
  while k < line.length() {
    if line[k] == '(' {
      depth += 1
    } else if line[k] == ')' {
      depth -= 1
      if depth == 0 {
        return Some(k)
      }
    }
    k += 1
  }
  None
}

///|
/// Skip an inline code span starting at `i` (a backtick run and
/// its matching run later on the same line). Returns the index
/// just past the span, or `i` when there is no closing run.
fn skip_code_span(line : Array[Char], i : Int32) -> Int32 {
  let mut n = 0
  let mut k = i
  while k < line.length() && line[k] == '`' {
    n += 1
    k += 1
  }
  let mut j = k
  while j < line.length() {
    if line[j] == '`' {
      let mut m = 0
      let mut l = j
      while l < line.length() && line[l] == '`' {
        m += 1
        l += 1
      }
      if m == n {
        return l
      }
      j = l
    } else {
      j += 1
    }
  }
  i
}

///|
/// Scan one line (outside fenced code blocks) for links, images
/// and footnote references, and push any issues found.
fn scan_line_links(
  line : Array[Char],
  lineno : Int32,
  link_defs : Map[String, Bool],
  footnote_defs : Map[String, Bool],
  opts : Options,
  issues : Array[LintIssue],
) -> Unit {
  let mut i = 0
  while i < line.length() {
    let c = line[i]
    if c == '`' {
      let next = skip_code_span(line, i)
      i = if next == i { i + 1 } else { next }
      continue
    }
    if c == '[' && (i == 0 || line[i - 1] != '\\') {
      let is_image = i > 0 && line[i - 1] == '!'
      match find_label_end(line, i) {
        Some(end) => {
          let label = @internal.chars_to_string(
            @internal.sub_chars(line, i + 1, end),
          )
          if label.has_prefix("^") {
            // Footnote reference: `[^label]`.
            let name = label[1:label.length()].to_owned()
            if opts.footnotes && name != "" && !footnote_defs.contains(name) {
              issues.push(LintIssue::{
                line: lineno,
                rule: "undefined-footnote",
                message: "Footnote reference [^" + name + "] has no definition",
              })
            }
            i = end + 1
            continue
          }
          if end + 1 < line.length() && line[end + 1] == '(' {
            // Inline link or image: `[text](dest)`.
            match find_inline_dest_end(line, end + 1) {
              Some(close) => {
                let inside = @internal.chars_to_string(
                  @internal.sub_chars(line, end + 2, close),
                )
                check_inline_dest(inside, label, is_image, lineno, issues)
                i = close + 1
              }
              None => {
                issues.push(LintIssue::{
                  line: lineno,
                  rule: "malformed-link",
                  message: (if is_image { "Image" } else { "Link" }) +
                  " \"" +
                  label +
                  "\" has an unclosed destination",
                })
                i = end + 1
              }
            }
            continue
          }
          if end + 1 < line.length() && line[end + 1] == '[' {
            // Full or collapsed reference: `[text][label]`,
            // `[text][]`.
            match find_label_end(line, end + 1) {
              Some(end2) => {
                let ref_label = @internal.chars_to_string(
                  @internal.sub_chars(line, end + 2, end2),
                )
                let key = if ref_label == "" { label } else { ref_label }
                let norm = @internal.chars_to_string(
                  @internal.normalize_label(key.to_array()),
                )
                if norm != "" && !link_defs.contains(norm) {
                  issues.push(LintIssue::{
                    line: lineno,
                    rule: "undefined-ref",
                    message: "Reference link \"" +
                    label +
                    "\" points at " +
                    "undefined label \"" +
                    key +
                    "\"",
                  })
                }
                i = end2 + 1
              }
              None => i = end + 1
            }
            continue
          }
          i = end + 1
        }
        None => i += 1
      }
      continue
    }
    i += 1
  }
}

///|
/// Check the inside of an inline link/image destination
/// (`(dest)` or `(dest "title")`): empty, or a destination with
/// an unquoted space, is an issue.
fn check_inline_dest(
  inside : String,
  label : String,
  is_image : Bool,
  lineno : Int32,
  issues : Array[LintIssue],
) -> Unit {
  let kind = if is_image { "Image" } else { "Link" }
  let trimmed = inside.trim().to_owned()
  if trimmed == "" {
    issues.push(LintIssue::{
      line: lineno,
      rule: "empty-link",
      message: kind + " \"" + label + "\" has an empty destination",
    })
    return
  }
  if trimmed.has_prefix("<") {
    // Angle-bracket destination: spaces are allowed inside, but
    // whatever follows the closing `>` must be empty or a title.
    let chars = trimmed.to_array()
    let mut close = -1
    let mut k = 1
    while k < chars.length() {
      if chars[k] == '>' {
        close = k
        break
      }
      k += 1
    }
    if close < 0 {
      issues.push(LintIssue::{
        line: lineno,
        rule: "malformed-link",
        message: kind +
        " \"" +
        label +
        "\" has an unclosed angle-bracket destination",
      })
      return
    }
    let rest = @internal.chars_to_string(
        @internal.sub_chars(chars, close + 1, chars.length()),
      )
      .trim()
      .to_owned()
    if rest != "" && !is_quoted_title(rest) {
      issues.push(LintIssue::{
        line: lineno,
        rule: "malformed-link",
        message: kind +
        " \"" +
        label +
        "\" has unexpected text after its destination",
      })
    }
    return
  }
  // Plain destination: the first word is the destination; what
  // follows must be empty or a quoted title.
  let chars = trimmed.to_array()
  let mut k = 0
  while k < chars.length() && chars[k] != ' ' && chars[k] != '\t' {
    k += 1
  }
  let rest = @internal.chars_to_string(
      @internal.sub_chars(chars, k, chars.length()),
    )
    .trim()
    .to_owned()
  if rest != "" && !is_quoted_title(rest) {
    issues.push(LintIssue::{
      line: lineno,
      rule: "malformed-link",
      message: kind +
      " \"" +
      label +
      "\" has a destination with an unquoted space",
    })
  }
}

///|
/// True when `s` is a link title: `"..."`, `'...'` or `(...)`.
fn is_quoted_title(s : String) -> Bool {
  let chars = s.to_array()
  if chars.length() < 2 {
    return false
  }
  let first = chars[0]
  let last = chars[chars.length() - 1]
  (first == '"' && last == '"') ||
  (first == '\'' && last == '\'') ||
  (first == '(' && last == ')')
}
