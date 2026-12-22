///|
/// Incremental (streaming) rendering.
///
/// A `Stream` accepts Markdown in chunks — as text arrives from
/// a network socket, a file being written, or a live editor — and
/// returns the HTML for the blocks that are already complete, so
/// a UI can paint them before the whole document has arrived. The
/// final call, `stream_finish`, renders whatever is left.
///
/// Correctness contract: for a document fed in chunks, the
/// concatenation of every `stream_feed` result plus the
/// `stream_finish` result equals `render` of the whole document
/// — provided the chunks are split at blank lines (the natural
/// streaming unit for Markdown). The implementation only flushes
/// a prefix when it can prove the prefix is stable:
/// - the prefix ends at a blank line;
/// - rendering the prefix yields a string-prefix of rendering
///   the whole buffered text, so nothing already buffered could
///   change it (this catches forward link references, unclosed
///   fences and tables still growing);
/// - the prefix's last block is not a list, a block quote, a
///   code block or an HTML block (those can still be extended by
///   future input across a blank line: `- a\n\n- b` is a single
///   loose list, an unclosed fence or `<script>` block can run
///   on, so such a block is only flushed once a following block
///   proves it ended);
/// - the prefix defines no link references or footnotes (they
///   would be dropped with the flushed text, and the remaining
///   text might use them), and it contains no full or collapsed
///   reference link (`[a][x]`, `[a][]`) or footnote reference
///   (`[^x]`) whose label is not defined in the prefix itself
///   (a definition in a later chunk would change how the prefix
///   renders, and the prefix check below cannot see the future).
/// If no prefix qualifies, `stream_feed` returns `""` and the
/// text stays buffered. That is the honest behaviour for a
/// prototype: it never emits HTML it might have to take back.
///
/// Known limits (documented, not bugs): chunks split in the
/// middle of a line are fine, but a chunk that ends in the
/// middle of a fenced code block or a link reference definition
/// simply does not flush until a later chunk completes it;
/// documents that are one long list (or one long quote) with no
/// following block only render at `stream_finish`.

///|
/// An incremental renderer: buffered (unflushed) source text
/// plus the options the chunks are rendered with.
pub(all) struct Stream {
  mut pending : String
  opts : Options
}

///|
/// Create a stream that renders with `opts`.
pub fn stream_new(opts : Options) -> Stream {
  Stream::{ pending: "", opts, }
}

///|
/// Create a stream that renders with all GFM extensions on.
pub fn stream_new_gfm() -> Stream {
  stream_new(gfm_options())
}

///|
/// Feed a chunk of Markdown; returns the HTML for the blocks
/// that became complete (`""` when nothing is complete yet).
pub fn stream_feed(s : Stream, chunk : String) -> String {
  s.pending = s.pending + chunk
  stream_flush(s)
}

///|
/// Render the remaining buffered text and empty the buffer.
pub fn stream_finish(s : Stream) -> String {
  let rest = s.pending
  s.pending = ""
  if rest == "" {
    return ""
  }
  render_with_options(rest, s.opts)
}

///|
/// Buffered text not yet flushed (for debugging and tests).
pub fn stream_pending(s : Stream) -> String {
  s.pending
}

// ---------------------------------------------------------------------
// Flushing
// ---------------------------------------------------------------------

///|
/// Try to flush the longest stable prefix of the buffered text
/// (see the module docs for what "stable" means). Returns the
/// flushed HTML, or `""` when nothing qualifies.
fn stream_flush(s : Stream) -> String {
  let buf = s.pending
  if buf == "" {
    return ""
  }
  let chars = buf.to_array()
  // Candidate boundaries: the end of each blank line, latest
  // first (so the longest stable prefix wins).
  let ends = []
  let mut i = 0
  let mut line_start = 0
  while i < chars.length() {
    if chars[i] == '\n' {
      let line = @internal.sub_chars(chars, line_start, i)
      if is_blank_raw_line(line) {
        ends.push(i + 1)
      }
      line_start = i + 1
    }
    i += 1
  }
  let mut e = ends.length() - 1
  while e >= 0 {
    let end_pos = ends[e]
    let prefix = @internal.chars_to_string(
      @internal.sub_chars(chars, 0, end_pos),
    )
    match stream_try_flush(s, prefix, end_pos) {
      Some(html) => return html
      None => ()
    }
    e -= 1
  }
  ""
}

///|
/// True when a raw line (without its line ending) is blank:
/// only spaces, tabs, or a carriage return.
fn is_blank_raw_line(line : Array[Char]) -> Bool {
  for c in line {
    if c != ' ' && c != '\t' && c != '\r' {
      return false
    }
  }
  true
}

///|
/// True when the prefix's last non-blank line is the closing
/// fence of a fenced code block. That proves a trailing code
/// block is a closed fenced block (safe to flush): an unclosed
/// fence leaves a content line last, and an indented code block
/// leaves an indented line last.
fn prefix_ends_with_closed_fence(prefix : String) -> Bool {
  let lines = @internal.split_lines(prefix)
  let mut fence_ch = '`'
  let mut fence_len = 0
  let mut last_close = -1
  let mut last_nonblank = -1
  let mut i = 0
  while i < lines.length() {
    let line = lines[i]
    if !is_blank_raw_line(line) {
      last_nonblank = i
    }
    if fence_len > 0 {
      if is_fence_close(line, fence_ch, fence_len) {
        fence_len = 0
        last_close = i
      }
    } else {
      match fence_open(line) {
        Some((ch, n)) => {
          fence_ch = ch
          fence_len = n
        }
        None => ()
      }
    }
    i += 1
  }
  fence_len == 0 && last_close == last_nonblank
}

///|
/// Check one candidate prefix (the buffered text up to
/// `end_pos`). When it is stable, drop it from the buffer and
/// return its HTML; otherwise return None.
fn stream_try_flush(s : Stream, prefix : String, end_pos : Int32) -> String? {
  let (blocks, refs) = parse_document_with_options(prefix, s.opts)
  if blocks.length() == 0 {
    // Nothing renderable (e.g. only blank lines, or only link
    // reference definitions — which must not be dropped).
    return None
  }
  if refs.length() > 0 {
    // The prefix defines link references the remaining text
    // might use; dropping them would break the remainder.
    return None
  }
  if s.opts.footnotes {
    let (_, defs) = extract_footnotes(prefix)
    if defs.length() > 0 {
      return None
    }
    if has_unresolved_footnote_ref(prefix, defs) {
      return None
    }
  }
  if has_unresolved_ref_use(prefix, refs) {
    return None
  }
  // A list, block quote or HTML block as the last block can
  // still be extended by future input across a blank line; it
  // is only flushed once a following block proves it ended
  // (that is, once a later boundary has a different last block).
  // A code block is flushed only when it is a fenced block that
  // is already closed in the prefix: an unclosed fence, or an
  // indented code block, could still gain lines from later
  // chunks.
  match blocks[blocks.length() - 1] {
    List(_, _, _, _) | BlockQuote(_) | HtmlBlock(_) => return None
    CodeBlock(_, _) => if !prefix_ends_with_closed_fence(prefix) { return None }
    _ => ()
  }
  let html = render_with_options(prefix, s.opts)
  let whole = render_with_options(s.pending, s.opts)
  if !whole.has_prefix(html) {
    // Something already buffered (a forward reference, an
    // unclosed fence, a growing table) would change this prefix.
    return None
  }
  let all = s.pending.to_array()
  s.pending = @internal.chars_to_string(
    @internal.sub_chars(all, end_pos, all.length()),
  )
  Some(html)
}

// ---------------------------------------------------------------------
// Forward-reference guards
// ---------------------------------------------------------------------

///|
/// True when the prefix contains a full or collapsed reference
/// link whose label has no definition in the prefix itself
/// (`[a][x]` / `[a][]` with `x` undefined), or — when footnotes
/// are on — a footnote reference `[^x]` with no definition in
/// the prefix. Such a link would change meaning if a later chunk
/// defined the label, so the prefix must not be flushed yet.
/// Inline links `[a](url)` are self-contained and never block.
/// Shortcut references `[a]` are NOT guarded here: they are
/// indistinguishable from literal brackets without a definition,
/// so streaming assumes shortcut reference definitions appear
/// before (or in the same chunk as) their first use.
fn has_unresolved_ref_use(prefix : String, refs : Map[String, LinkRef]) -> Bool {
  has_unresolved_forward(prefix, Some(refs), None)
}

///|
/// True when the prefix contains a footnote reference `[^x]`
/// whose label has no definition in the prefix itself.
fn has_unresolved_footnote_ref(
  prefix : String,
  defs : Map[String, String],
) -> Bool {
  has_unresolved_forward(prefix, None, Some(defs))
}

///|
/// Shared scanner for the two guards above: walks the prefix
/// line by line (skipping fenced code blocks and inline code
/// spans), looking for `[text][label]`, `[text][]` and, when
/// `defs` is present, `[^label]`. Returns true as soon as it
/// finds one whose label is not defined in the prefix.
fn has_unresolved_forward(
  prefix : String,
  refs : Map[String, LinkRef]?,
  defs : Map[String, String]?,
) -> Bool {
  let lines = @internal.split_lines(prefix)
  let mut fence_ch = '`'
  let mut fence_len = 0
  for line in lines {
    if fence_len > 0 {
      if is_fence_close(line, fence_ch, fence_len) {
        fence_len = 0
      }
      continue
    }
    match fence_open(line) {
      Some((ch, n)) => {
        fence_ch = ch
        fence_len = n
        continue
      }
      None => ()
    }
    if line_has_unresolved_forward(line, refs, defs) {
      return true
    }
  }
  false
}

///|
/// Scan one line (outside fenced code) for unresolved
/// forward references, skipping inline code spans and escaped
/// brackets.
fn line_has_unresolved_forward(
  line : Array[Char],
  refs : Map[String, LinkRef]?,
  defs : Map[String, String]?,
) -> Bool {
  let mut i = 0
  let mut in_code = false
  let mut code_len = 0
  while i < line.length() {
    let c = line[i]
    if c == '`' {
      let mut j = i
      while j < line.length() && line[j] == '`' {
        j += 1
      }
      let run = j - i
      if in_code {
        if run == code_len {
          in_code = false
          code_len = 0
        }
      } else {
        in_code = true
        code_len = run
      }
      i = j
      continue
    }
    if in_code {
      i += 1
      continue
    }
    if c == '\\' && i + 1 < line.length() {
      // Escaped character: a `\[` is literal text.
      i += 2
      continue
    }
    if c == '[' {
      if check_bracket_use(line, i, refs, defs) {
        return true
      }
    }
    i += 1
  }
  false
}

///|
/// At a `[` in `line`, check whether it starts a reference
/// link or footnote reference whose label is undefined in the
/// prefix. Returns true when the prefix must be held.
fn check_bracket_use(
  line : Array[Char],
  i : Int32,
  refs : Map[String, LinkRef]?,
  defs : Map[String, String]?,
) -> Bool {
  // Footnote reference `[^label]`.
  if i + 1 < line.length() && line[i + 1] == '^' {
    match defs {
      Some(d) =>
        match find_close_bracket(line, i + 2) {
          Some(end) => {
            let label = @internal.chars_to_string(
              @internal.sub_chars(line, i + 2, end),
            )
            match d.get(label) {
              Some(_) => false
              None => true
            }
          }
          None => false
        }
      None => false
    }
  } else {
    match find_close_bracket(line, i + 1) {
      Some(end) =>
        // Full reference `[text][label]` or collapsed `[text][]`.
        if end + 1 < line.length() && line[end + 1] == '[' {
          match find_close_bracket(line, end + 2) {
            Some(end2) => {
              let label = if end2 == end + 2 {
                // Collapsed: the label is the link text itself.
                @internal.chars_to_string(
                  @internal.normalize_label(
                    @internal.sub_chars(line, i + 1, end),
                  ),
                )
              } else {
                @internal.chars_to_string(
                  @internal.normalize_label(
                    @internal.sub_chars(line, end + 2, end2),
                  ),
                )
              }
              match refs {
                Some(r) =>
                  match r.get(label) {
                    Some(_) => false
                    None => true
                  }
                None => false
              }
            }
            None => false
          }
        } else {
          false
        }
      None => false
    }
  }
}

///|
/// Index of the first unescaped `]` at or after `start`,
/// or None.
fn find_close_bracket(line : Array[Char], start : Int32) -> Int32? {
  let mut i = start
  while i < line.length() {
    if line[i] == '\\' && i + 1 < line.length() {
      i += 2
      continue
    }
    if line[i] == ']' {
      return Some(i)
    }
    i += 1
  }
  None
}
