///|
/// Phase 2: inline structure.
///
/// The scanner walks the raw text of a paragraph or heading once,
/// building a flat node list and a delimiter stack. Links and images
/// are resolved when `]` is hit; emphasis is resolved afterwards by
/// `process_emphasis`, following the algorithm in the CommonMark
/// spec appendix (including the `openers_bottom` bound and the
/// rule-of-three for `_` delimiters).

///|
/// One entry of the delimiter stack.
priv struct Delim {
  kind : Char
  mut node_idx : Int32
  // Character position of the delimiter in the raw inline text
  // (for `[` delimiters, the position of the `[` itself).
  char_pos : Int32
  mut length : Int32
  orig_length : Int32
  can_open : Bool
  can_close : Bool
  mut active : Bool
  is_image : Bool
  mut bang_idx : Int32
  // True when another `[` was opened after this one (a "bracket
  // after" flag): shortcut/collapsed references are then not tried
  // for this opener.
  mut bracket_after : Bool
}

///|
/// Mutable scanner state for one inline parse.
priv struct InlineParser {
  text : Array[Char]
  refs : Map[String, LinkRef]
  nodes : Array[Inline]
  delims : Array[Delim]
  mut buf : Array[Char]
  opts : Options
}

///|
/// Parse the raw inline text of a paragraph or heading.
pub fn parse_inline(
  text : Array[Char],
  refs : Map[String, LinkRef],
) -> Array[Inline] {
  parse_inline_with_options(text, refs, commonmark_options(), [])
}

///|
/// Parse inline text with render options. GFM strikethrough is a
/// delimiter on the stack (see `handle_tilde_run`), so it matches
/// across emphasis/code nodes; extended autolinks and footnote
/// references are applied as a post-pass over the CommonMark
/// nodes, so the CommonMark path is unchanged when no GFM flag is
/// on. `known_footnotes` lists the footnote labels defined in the
/// document; only references to defined labels become links.
pub fn parse_inline_with_options(
  text : Array[Char],
  refs : Map[String, LinkRef],
  opts : Options,
  known_footnotes : Array[String],
) -> Array[Inline] {
  // Pre-size the text buffer to the input: it accumulates most of
  // the characters, and growing it by pushes reallocates (and
  // copies) repeatedly on the JS backend.
  let p = InlineParser::{
    text,
    refs,
    nodes: Array(capacity=text.length() / 16 + 4),
    delims: Array(capacity=8),
    buf: Array(capacity=text.length()),
    opts,
  }
  let len = text.length()
  let mut i = 0
  while i < len {
    let c = text[i]
    if c == '\n' {
      // Hard break when preceded by two or more spaces, else soft.
      let mut trailing = 0
      let mut k = p.buf.length()
      while k > 0 && p.buf[k - 1] == ' ' {
        trailing += 1
        k -= 1
      }
      while p.buf.length() > k {
        ignore(p.buf.pop())
      }
      p.flush_buf()
      if trailing >= 2 {
        p.nodes.push(HardBreak)
      } else {
        p.nodes.push(SoftBreak)
      }
      i += 1
    } else if c == '\\' {
      if i + 1 < len && @internal.is_ascii_punct(text[i + 1]) {
        p.buf.push(text[i + 1])
        i += 2
      } else if i + 1 < len && text[i + 1] == '\n' {
        p.flush_buf()
        p.nodes.push(HardBreak)
        i += 2
      } else {
        p.buf.push('\\')
        i += 1
      }
    } else if c == '`' {
      i = p.handle_backticks(i)
    } else if c == '*' || c == '_' {
      i = p.handle_delim_run(i, c)
    } else if c == '^' && opts.superscript {
      i = p.handle_caret_run(i)
    } else if c == '$' && opts.math {
      i = p.handle_dollar(i)
    } else if c == '~' && (opts.strikethrough || opts.subscript) {
      i = p.handle_tilde_run(i)
    } else if c == '[' {
      // Footnote reference `[^label]`: when the label is a defined
      // footnote, emit it directly here. The label may contain
      // characters (e.g. `<script>`) that the scanner would
      // otherwise parse as an HTML tag and split the reference
      // apart, so it must be recognised before the `<` branch can
      // see it. An unknown label falls through to the normal `[`
      // handling (it may still be a link reference).
      if opts.footnotes && i + 1 < len && text[i + 1] == '^' {
        let mut q = i + 2
        while q < len && text[q] != ']' && text[q] != '\n' {
          q += 1
        }
        if q < len && text[q] == ']' && q > i + 2 {
          let label = @internal.chars_to_string(
            @internal.sub_chars(text, i + 2, q),
          )
          if footnote_known(known_footnotes, label) {
            p.emit(FootnoteRef(label))
            i = q + 1
            continue
          }
        }
      }
      p.flush_buf()
      let idx = p.nodes.length()
      p.nodes.push(Text(['[']))
      p.mark_bracket_after()
      p.delims.push(Delim::{
        kind: '[',
        node_idx: idx,
        char_pos: i,
        length: 1,
        orig_length: 1,
        can_open: false,
        can_close: false,
        active: true,
        is_image: false,
        bang_idx: -1,
        bracket_after: false,
      })
      i += 1
    } else if c == '!' {
      if i + 1 < len && text[i + 1] == '[' {
        p.flush_buf()
        let bang_idx = p.nodes.length()
        p.nodes.push(Text(['!']))
        let idx = p.nodes.length()
        p.nodes.push(Text(['[']))
        p.mark_bracket_after()
        p.delims.push(Delim::{
          kind: '[',
          node_idx: idx,
          char_pos: i + 1,
          length: 1,
          orig_length: 1,
          can_open: false,
          can_close: false,
          active: true,
          is_image: true,
          bang_idx,
          bracket_after: false,
        })
        i += 2
      } else {
        p.buf.push('!')
        i += 1
      }
    } else if c == ']' {
      i = p.handle_close_bracket(i)
    } else if c == '<' {
      match parse_autolink(text, i) {
        Some((node, end_pos)) => {
          p.emit(node)
          i = end_pos
        }
        None =>
          match parse_html_tag(text, i) {
            Some(end_pos) => {
              p.emit(Html(@internal.sub_chars(text, i, end_pos)))
              i = end_pos
            }
            None => {
              p.buf.push('<')
              i += 1
            }
          }
      }
    } else if c == '&' {
      match parse_entity(text, i) {
        Some((decoded, end_pos)) => {
          p.emit(Text(decoded))
          i = end_pos
        }
        None => {
          p.buf.push('&')
          i += 1
        }
      }
    } else {
      p.buf.push(c)
      i += 1
    }
  }
  p.flush_buf()
  p.process_emphasis(-1)
  apply_gfm_inline(p.nodes, opts, known_footnotes)
}

///|
/// Flush pending text into a Text node.
fn InlineParser::flush_buf(self : InlineParser) -> Unit {
  if self.buf.length() > 0 {
    let b = self.buf
    // Keep a similarly sized buffer for the next text run instead
    // of regrowing from empty (capped: one huge run should not
    // force a huge allocation for the rest).
    self.buf = Array(capacity=if b.length() < 256 { b.length() } else { 256 })
    self.nodes.push(Text(b))
  }
}

///|
/// Flush pending text, then append a node.
fn InlineParser::emit(self : InlineParser, node : Inline) -> Unit {
  self.flush_buf()
  self.nodes.push(node)
}

///|
/// Handle a run of backticks at `i`: a code span when a matching
/// run follows, literal backticks otherwise.
fn InlineParser::handle_backticks(self : InlineParser, i : Int32) -> Int32 {
  let text = self.text
  let len = text.length()
  let mut j = i
  while j < len && text[j] == '`' {
    j += 1
  }
  let n = j - i
  match find_backtick_run(text, j, n) {
    Some(end) => {
      let mut content = @internal.sub_chars(text, j, end)
      // Line endings become spaces.
      let mut k = 0
      while k < content.length() {
        if content[k] == '\n' {
          content[k] = ' '
        }
        k += 1
      }
      // Strip one leading and one trailing space when both are
      // present and the content is not all spaces.
      if content.length() >= 2 &&
        content[0] == ' ' &&
        content[content.length() - 1] == ' ' {
        let mut all_spaces = true
        for ch in content {
          if ch != ' ' {
            all_spaces = false
          }
        }
        if !all_spaces {
          content = @internal.sub_chars(content, 1, content.length() - 1)
        }
      }
      self.emit(Code(content))
      end + n
    }
    None => {
      let mut k = 0
      while k < n {
        self.buf.push('`')
        k += 1
      }
      j
    }
  }
}

///|
/// Handle a run of `*` or `_` at `i`: insert a text node for the run
/// and push a delimiter entry.
fn InlineParser::handle_delim_run(
  self : InlineParser,
  i : Int32,
  kind : Char,
) -> Int32 {
  let text = self.text
  let len = text.length()
  let mut j = i
  while j < len && text[j] == kind {
    j += 1
  }
  let n = j - i
  let (can_open, can_close) = delim_flanking(text, i, j, kind)
  self.flush_buf()
  let idx = self.nodes.length()
  self.nodes.push(Text(@internal.sub_chars(text, i, j)))
  self.delims.push(Delim::{
    kind,
    node_idx: idx,
    char_pos: i,
    length: n,
    orig_length: n,
    can_open,
    can_close,
    active: true,
    is_image: false,
    bang_idx: -1,
    bracket_after: false,
  })
  j
}

///|
/// Handle a run of `~` at `i` (GFM strikethrough). A run of 1 or
/// 2 tildes is a delimiter: it goes on the delimiter stack, so it
/// can match across already-parsed emphasis/code nodes, exactly
/// as cmark-gfm does it (its `~~**_`this`_**~~` regression case
/// only works this way). A run of 3 or more tildes is literal
/// text and never a delimiter.
///
/// Flanking follows the `*` rules, not the `_` rules — verified
/// against the cmark-gfm 0.29.0 binary: `~~a~~b` becomes
/// `<del>a</del>b` (a `~~` after `a` can close even though it is
/// flanked by letters on both sides), and `~~a ~~b~~ c~~` nests
/// (`<del>a <del>b</del> c</del>`). With `_` rules both would
/// stay literal, which is wrong.
fn InlineParser::handle_tilde_run(self : InlineParser, i : Int32) -> Int32 {
  let text = self.text
  let len = text.length()
  let mut j = i
  while j < len && text[j] == '~' {
    j += 1
  }
  if j - i == 1 || (j - i == 2 && self.opts.strikethrough) {
    let n = j - i
    let (can_open, can_close) = delim_flanking(text, i, j, '*')
    self.flush_buf()
    let idx = self.nodes.length()
    self.nodes.push(Text(@internal.sub_chars(text, i, j)))
    self.delims.push(Delim::{
      kind: '~',
      node_idx: idx,
      char_pos: i,
      length: n,
      orig_length: n,
      can_open,
      can_close,
      active: true,
      is_image: false,
      bang_idx: -1,
      bracket_after: false,
    })
    j
  } else {
    let mut k = i
    while k < j {
      self.buf.push('~')
      k += 1
    }
    j
  }
}

///|
/// Handle a run of `^` at `i` (superscript). A run is a
/// delimiter on the same stack as emphasis: it can match across
/// already-parsed emphasis/code nodes. Only a single caret is
/// consumed when forming a superscript node, so the leftover
/// carets of a `^^x^^` run match each other and nest
/// (`<sup><sup>x</sup></sup>`), exactly like emphasis runs do.
fn InlineParser::handle_caret_run(self : InlineParser, i : Int32) -> Int32 {
  let text = self.text
  let len = text.length()
  let mut j = i
  while j < len && text[j] == '^' {
    j += 1
  }
  let n = j - i
  let (can_open, can_close) = delim_flanking(text, i, j, '*')
  self.flush_buf()
  let idx = self.nodes.length()
  self.nodes.push(Text(@internal.sub_chars(text, i, j)))
  self.delims.push(Delim::{
    kind: '^',
    node_idx: idx,
    char_pos: i,
    length: n,
    orig_length: n,
    can_open,
    can_close,
    active: true,
    is_image: false,
    bang_idx: -1,
    bracket_after: false,
  })
  j
}

///|
/// Handle a `$` at `i` (math, opt-in). Display `$$...$$` and
/// inline `$...$` are single-line: the closing delimiter must
/// be on the same line, the content must be non-empty, and it
/// must not start or end with a space (the KaTeX-style guards
/// that keep `$5 and $10` and `$ x$` literal). No closing
/// delimiter, or a guard failure, leaves the `$`s as literal
/// text. Content is kept raw; it is never parsed as Markdown,
/// so `$x * y$` does not become emphasis.
fn InlineParser::handle_dollar(self : InlineParser, i : Int32) -> Int32 {
  let text = self.text
  let len = text.length()
  if i + 1 < len && text[i + 1] == '$' {
    // Display math `$$...$$`.
    let mut j = i + 2
    while j + 1 < len &&
          !(text[j] == '$' && text[j + 1] == '$') &&
          text[j] != '\n' {
      j += 1
    }
    if j + 1 < len && text[j] == '$' && text[j + 1] == '$' {
      let content = @internal.sub_chars(text, i + 2, j)
      if content.length() > 0 &&
        content[0] != ' ' &&
        content[content.length() - 1] != ' ' {
        self.flush_buf()
        self.nodes.push(MathDisplay(content))
        return j + 2
      }
    }
    self.buf.push('$')
    self.buf.push('$')
    return i + 2
  }
  // Inline math `$...$`.
  let mut j = i + 1
  while j < len && text[j] != '$' && text[j] != '\n' {
    j += 1
  }
  if j < len && text[j] == '$' {
    let content = @internal.sub_chars(text, i + 1, j)
    if content.length() > 0 &&
      content[0] != ' ' &&
      content[content.length() - 1] != ' ' {
      self.flush_buf()
      self.nodes.push(MathInline(content))
      return j + 1
    }
  }
  self.buf.push('$')
  i + 1
}

///|
/// Flanking rules for a delimiter run `text[start:end]`.
fn delim_flanking(
  text : Array[Char],
  start : Int32,
  end : Int32,
  kind : Char,
) -> (Bool, Bool) {
  // At the start/end of the text, the reference treats the missing
  // neighbour as a newline, i.e. whitespace.
  let before_ws = if start > 0 {
    @internal.is_unicode_ws(text[start - 1])
  } else {
    true
  }
  let before_punct = if start > 0 { is_punct(text[start - 1]) } else { false }
  let after_ws = if end < text.length() {
    @internal.is_unicode_ws(text[end])
  } else {
    true
  }
  let after_punct = if end < text.length() {
    is_punct(text[end])
  } else {
    false
  }
  let left_flanking = !after_ws && (!after_punct || before_ws || before_punct)
  let right_flanking = !before_ws && (!before_punct || after_ws || after_punct)
  if kind == '*' {
    (left_flanking, right_flanking)
  } else {
    (
      left_flanking && (!right_flanking || before_punct),
      right_flanking && (!left_flanking || after_punct),
    )
  }
}

///|
/// Mark the nearest preceding `[` delimiter as having another `[`
/// opened after it (the reference's `bracketAfter` flag).
fn InlineParser::mark_bracket_after(self : InlineParser) -> Unit {
  let mut d = self.delims.length() - 1
  while d >= 0 {
    if self.delims[d].kind == '[' {
      self.delims[d].bracket_after = true
      return
    }
    d -= 1
  }
}

///|
/// Handle `]` at `i` (look for link or image). Returns the new scan
/// position.
fn InlineParser::handle_close_bracket(self : InlineParser, i : Int32) -> Int32 {
  let mut d = self.delims.length() - 1
  let mut opener_idx = -1
  while d >= 0 {
    if self.delims[d].kind == '[' {
      opener_idx = d
      break
    }
    d -= 1
  }
  if opener_idx < 0 {
    self.buf.push(']')
    return i + 1
  }
  if !self.delims[opener_idx].active {
    ignore(self.delims.remove(opener_idx))
    self.buf.push(']')
    return i + 1
  }
  match self.try_link(i, opener_idx) {
    Some(end_pos) => end_pos
    None => {
      ignore(self.delims.remove(opener_idx))
      self.buf.push(']')
      i + 1
    }
  }
}

///|
/// Try to resolve a link or image whose label closes at `close_pos`.
/// Returns the position just past the link, or None.
fn InlineParser::try_link(
  self : InlineParser,
  close_pos : Int32,
  opener_idx : Int32,
) -> Int32? {
  let opener = self.delims[opener_idx]
  let text = self.text
  let after = close_pos + 1
  // Inline link: `](...)`.
  if after < text.length() && text[after] == '(' {
    match self.parse_inline_link(after) {
      Some((dest, title, end_pos)) =>
        return Some(
          self.finish_link(opener_idx, dest, title, end_pos, opener.is_image),
        )
      None => ()
    }
  }
  // Full reference link: `][label]`. When a non-empty label parses,
  // only that label is tried — there is no fallback to the shortcut
  // form if the lookup fails.
  if after < text.length() && text[after] == '[' {
    match parse_link_label(text, after) {
      Some((label, end_pos)) =>
        if end_pos - after > 2 {
          let key = @internal.chars_to_string(@internal.normalize_label(label))
          match self.refs.get(key) {
            Some(r) =>
              return Some(
                self.finish_link(
                  opener_idx,
                  r.dest,
                  r.title,
                  end_pos,
                  opener.is_image,
                ),
              )
            None => return None
          }
        }
      // Empty label `[]`: fall through to the collapsed form.
      None => ()
    }
  }
  // Collapsed reference link: `[]`. The label is the raw text
  // between the brackets (not the parsed nodes, which would lose
  // emphasis markers).
  if after + 1 < text.length() && text[after] == '[' && text[after + 1] == ']' {
    let label = @internal.sub_chars(text, opener.char_pos + 1, close_pos)
    let key = @internal.chars_to_string(@internal.normalize_label(label))
    match self.refs.get(key) {
      Some(r) =>
        return Some(
          self.finish_link(
            opener_idx,
            r.dest,
            r.title,
            after + 2,
            opener.is_image,
          ),
        )
      None => ()
    }
  }
  // Shortcut reference link — skipped when another `[` was opened
  // after this opener.
  if opener.bracket_after {
    return None
  }
  let label = @internal.sub_chars(text, opener.char_pos + 1, close_pos)
  let key = @internal.chars_to_string(@internal.normalize_label(label))
  match self.refs.get(key) {
    Some(r) =>
      Some(
        self.finish_link(opener_idx, r.dest, r.title, after, opener.is_image),
      )
    None => None
  }
}

///|
/// Parse an inline link `(dest "title")` starting at the `(`.
/// Returns (destination, title, end position).
fn InlineParser::parse_inline_link(
  self : InlineParser,
  open_paren : Int32,
) -> (String, String, Int32)? {
  let text = self.text
  let mut p = open_paren + 1
  match skip_ws_no_blank(text, p) {
    Some(np) => p = np
    None => return None
  }
  if p < text.length() && text[p] == ')' {
    return Some(("", "", p + 1))
  }
  let dest_res = parse_link_destination(text, p)
  let (dest, after_dest) = match dest_res {
    Some(r) => r
    None => return None
  }
  // A title is only attempted when whitespace separated it from the
  // destination; a failed title parse is not an error (the `)` is
  // then checked right after the destination).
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
  let start = if title != "" { after_title } else { beforetitle }
  match skip_ws_no_blank(text, start) {
    Some(np) =>
      if np < text.length() && text[np] == ')' {
        Some((decode_entities(dest), decode_entities(title), np + 1))
      } else {
        None
      }
    None => None
  }
}

///|
/// Build the link or image node once a destination was found:
/// process emphasis inside the label, wrap the label's nodes as the
/// link's children, drop the opener delimiter (and, for links,
/// deactivate earlier `[` openers so links cannot nest).
fn InlineParser::finish_link(
  self : InlineParser,
  opener_idx : Int32,
  dest : String,
  title : String,
  end_pos : Int32,
  is_image : Bool,
) -> Int32 {
  self.flush_buf()
  // Process emphasis inside the label, bounded below by the opener.
  self.process_emphasis(opener_idx)
  let opener = self.delims[opener_idx]
  let children = []
  let mut k = opener.node_idx + 1
  while k < self.nodes.length() {
    match self.nodes[k] {
      Removed => ()
      n => children.push(n)
    }
    k += 1
  }
  let node = if is_image {
    Image(children, dest, title)
  } else {
    Link(children, dest, title)
  }
  let mut m = opener.node_idx + 1
  while m < self.nodes.length() {
    self.nodes[m] = Removed
    m += 1
  }
  self.nodes[opener.node_idx] = node
  if is_image {
    if opener.bang_idx >= 0 {
      self.nodes[opener.bang_idx] = Removed
    }
  } else {
    // A link deactivates earlier non-image `[` openers (links
    // cannot nest); image openers stay active.
    let mut d = 0
    while d < opener_idx {
      if self.delims[d].kind == '[' && !self.delims[d].is_image {
        self.delims[d].active = false
      }
      d += 1
    }
  }
  ignore(self.delims.remove(opener_idx))
  end_pos
}

///|
/// The plain-text content of nodes, used as a link label for
/// collapsed and shortcut reference links.
fn label_string(nodes : Array[Inline], start_idx : Int32) -> Array[Char] {
  let out = []
  let mut k = start_idx
  while k < nodes.length() {
    label_string_into(nodes[k], out)
    k += 1
  }
  out
}

///|
fn label_string_into(node : Inline, out : Array[Char]) -> Unit {
  match node {
    Text(chars) => @internal.push_chars(out, chars)
    Code(chars) => @internal.push_chars(out, chars)
    Link(children, _, _)
    | Image(children, _, _)
    | Emph(children)
    | Strong(children)
    | Strikethrough(children)
    | Subscript(children)
    | Superscript(children) =>
      for child in children {
        label_string_into(child, out)
      }
    FootnoteRef(label) => @internal.push_chars(out, label.to_array())
    MathInline(chars) | MathDisplay(chars) => @internal.push_chars(out, chars)
    HardBreak | SoftBreak => out.push('\n')
    Html(chars) => @internal.push_chars(out, chars)
    Removed => ()
  }
}

///|
/// *process emphasis* from the spec appendix. `stack_bottom` is the
/// index of the delimiter below which we must not look (-1 for the
/// bottom of the stack). Delimiters above `stack_bottom` are removed
/// from the stack when we are done.
fn InlineParser::process_emphasis(
  self : InlineParser,
  stack_bottom : Int32,
) -> Unit {
  let mut openers_bottom = Map([])
  let mut current = stack_bottom + 1
  while current < self.delims.length() {
    let closer = self.delims[current]
    if closer.kind == '[' || !closer.can_close {
      current += 1
      continue
    }
    let key = (closer.kind, closer.orig_length % 3, closer.can_open)
    let mut bound = stack_bottom
    match openers_bottom.get(key) {
      Some(b) => if b > bound { bound = b }
      None => ()
    }
    let mut j = current - 1
    let mut found = -1
    while j > bound {
      let opener = self.delims[j]
      // Strikethrough delimiters only match a closer of the same
      // length (`~a~~` and `~~a~` stay literal), unlike `*`/`_`
      // where a run of 2 can close a run of 1.
      if opener.kind == closer.kind &&
        opener.can_open &&
        (opener.kind != '~' || opener.length == closer.length) {
        let valid = (!closer.can_open && !opener.can_close) ||
          closer.orig_length % 3 == 0 ||
          (opener.orig_length + closer.orig_length) % 3 != 0
        if valid {
          found = j
          break
        }
      }
      j -= 1
    }
    if found < 0 {
      openers_bottom.set(key, current - 1)
      if !closer.can_open {
        ignore(self.delims.remove(current))
      } else {
        current += 1
      }
      continue
    }
    current = self.form_emphasis(found, current)
    // The stack changed shape, so cached bounds are stale.
    openers_bottom = Map([])
  }
  if stack_bottom >= 0 {
    while self.delims.length() > stack_bottom + 1 {
      ignore(self.delims.pop())
    }
  }
}

///|
/// Form one emphasis or strong emphasis node from the opener at
/// `found` and the closer at `current`. Returns the index of the
/// closer (or of the element that shifted into its place) so the
/// caller can keep scanning from there.
fn InlineParser::form_emphasis(
  self : InlineParser,
  found : Int32,
  current : Int32,
) -> Int32 {
  let opener = self.delims[found]
  let closer = self.delims[current]
  // Strikethrough uses the whole run (1 or 2 tildes); the match
  // only happens when opener and closer have equal length, so
  // `used` is the full run either way. Superscript uses a single
  // caret, whatever the run length.
  let used = if opener.kind == '~' {
    opener.length
  } else if opener.kind == '^' {
    1
  } else if opener.length >= 2 && closer.length >= 2 {
    2
  } else {
    1
  }
  // Remove delimiters between the opener and the closer.
  let mut k = found + 1
  while k < current {
    ignore(self.delims.remove(found + 1))
    k += 1
  }
  let o_idx = opener.node_idx
  let c_idx = closer.node_idx
  let children = []
  let mut n = o_idx + 1
  while n < c_idx {
    match self.nodes[n] {
      Removed => ()
      x => children.push(x)
    }
    n += 1
  }
  let node = if opener.kind == '~' {
    // A single tilde is subscript when subscript is on and
    // strikethrough is off; otherwise it is strikethrough
    // (GFM: `~a~` is strikethrough, and `~~a~~` always is).
    if opener.length == 1 && self.opts.subscript && !self.opts.strikethrough {
      Subscript(children)
    } else {
      Strikethrough(children)
    }
  } else if opener.kind == '^' {
    Superscript(children)
  } else if used == 2 {
    Strong(children)
  } else {
    Emph(children)
  }
  let mut m = o_idx + 1
  while m < c_idx {
    self.nodes[m] = Removed
    m += 1
  }
  let open_rem = opener.length - used
  let close_rem = closer.length - used
  if open_rem > 0 {
    self.nodes[o_idx] = Text(run_chars(opener.kind, open_rem))
    self.insert_node(o_idx + 1, node)
    if close_rem > 0 {
      self.nodes[c_idx + 1] = Text(run_chars(closer.kind, close_rem))
    } else {
      self.nodes[c_idx + 1] = Removed
    }
  } else {
    self.nodes[o_idx] = node
    if close_rem > 0 {
      self.nodes[c_idx] = Text(run_chars(closer.kind, close_rem))
    } else {
      self.nodes[c_idx] = Removed
    }
  }
  self.delims[found].length = open_rem
  // The closer is now at index found + 1.
  self.delims[found + 1].length = close_rem
  let mut closer_idx = found + 1
  if open_rem == 0 {
    ignore(self.delims.remove(found))
    closer_idx = found
  }
  if close_rem == 0 {
    ignore(self.delims.remove(closer_idx))
  }
  closer_idx
}

///|
/// Insert a node and shift every stored node index at or after the
/// insertion point.
fn InlineParser::insert_node(
  self : InlineParser,
  pos : Int32,
  node : Inline,
) -> Unit {
  self.nodes.insert(pos, node)
  let mut d = 0
  while d < self.delims.length() {
    if self.delims[d].node_idx >= pos {
      self.delims[d].node_idx += 1
    }
    if self.delims[d].bang_idx >= pos {
      self.delims[d].bang_idx += 1
    }
    d += 1
  }
}

///|
/// An array of `n` copies of `c`.
fn run_chars(c : Char, n : Int32) -> Array[Char] {
  let out = []
  let mut i = 0
  while i < n {
    out.push(c)
    i += 1
  }
  out
}

///|
/// Try to parse an autolink `<...>` at `i`. Returns the link node
/// and the position just past `>`, or None.
fn parse_autolink(text : Array[Char], i : Int32) -> (Inline, Int32)? {
  let len = text.length()
  let mut j = i + 1
  while j < len {
    let c = text[j]
    if c == '>' {
      break
    }
    if c == ' ' ||
      c == '\n' ||
      c == '<' ||
      c.to_int() < 0x20 ||
      c.to_int() == 0x7F {
      return None
    }
    j += 1
  }
  if j >= len || text[j] != '>' {
    return None
  }
  let inner = @internal.sub_chars(text, i + 1, j)
  if inner.length() == 0 {
    return None
  }
  match parse_scheme(inner) {
    Some(dest) => return Some((Link([Text(inner)], dest, ""), j + 1))
    None => ()
  }
  if is_email_autolink(inner) {
    let addr = @internal.chars_to_string(inner)
    return Some((Link([Text(inner)], "mailto:" + addr, ""), j + 1))
  }
  None
}

///|
/// If `inner` is `scheme:rest` with a valid scheme (2-32 chars),
/// return it as a destination string.
fn parse_scheme(inner : Array[Char]) -> String? {
  if inner.length() < 3 {
    return None
  }
  if !@internal.is_alpha(inner[0]) {
    return None
  }
  let mut i = 1
  while i < inner.length() && i < 32 {
    let c = inner[i]
    if c == ':' {
      // The scheme must be 2-32 characters, with something after ':'.
      if i >= 2 && i + 1 < inner.length() {
        return Some(@internal.chars_to_string(inner))
      }
      return None
    }
    if !(@internal.is_alnum(c) || c == '+' || c == '.' || c == '-') {
      return None
    }
    i += 1
  }
  None
}

///|
/// Email autolink test, per the spec's regular expression.
fn is_email_autolink(inner : Array[Char]) -> Bool {
  let len = inner.length()
  let mut i = 0
  // Local part.
  let mut local_len = 0
  while i < len && is_email_local_char(inner[i]) {
    local_len += 1
    i += 1
  }
  if local_len == 0 || i >= len || inner[i] != '@' {
    return false
  }
  i += 1
  // Domain: labels separated by '.', each label starts and ends
  // with an alphanumeric char and has at most 63 chars.
  if i >= len {
    return false
  }
  let mut valid = false
  let mut done = false
  while !done {
    if !@internal.is_alnum(inner[i]) {
      done = true
      continue
    }
    let label_start = i
    i += 1
    while i < len && (@internal.is_alnum(inner[i]) || inner[i] == '-') {
      i += 1
    }
    let label_len = i - label_start
    if label_len > 63 || inner[i - 1] == '-' {
      done = true
      continue
    }
    if i >= len {
      valid = true
      done = true
      continue
    }
    if inner[i] != '.' {
      done = true
      continue
    }
    i += 1
    if i >= len {
      done = true
    }
  }
  valid
}

///|
/// Characters allowed in the local part of an email address.
fn is_email_local_char(c : Char) -> Bool {
  @internal.is_alnum(c) ||
  (match c.to_int() {
    0x2E
    | 0x21
    | 0x23
    | 0x24
    | 0x25
    | 0x26
    | 0x27
    | 0x2A
    | 0x2B
    | 0x2F
    | 0x3D
    | 0x3F
    | 0x5E
    | 0x5F
    | 0x60
    | 0x7B
    | 0x7C
    | 0x7D
    | 0x7E
    | 0x2D => true
    _ => false
  })
}

///|
/// Parse a character reference `&name;`, `&#123;` or `&#x1F600;`
/// starting at `i` (which must point at `&`). Returns the decoded
/// characters and the position just past `;`, or None.
fn parse_entity(text : Array[Char], i : Int32) -> (Array[Char], Int32)? {
  let len = text.length()
  if i + 1 < len && text[i + 1] == '#' {
    let mut j = i + 2
    let mut hex = false
    if j < len && (text[j] == 'x' || text[j] == 'X') {
      hex = true
      j += 1
    }
    let mut value = 0
    let mut digits = 0
    let mut too_many = false
    while j < len {
      let c = text[j]
      let d = if hex {
        if c >= '0' && c <= '9' {
          Some(c.to_int() - '0'.to_int())
        } else if c >= 'a' && c <= 'f' {
          Some(c.to_int() - 'a'.to_int() + 10)
        } else if c >= 'A' && c <= 'F' {
          Some(c.to_int() - 'A'.to_int() + 10)
        } else {
          None
        }
      } else if c >= '0' && c <= '9' {
        Some(c.to_int() - '0'.to_int())
      } else {
        None
      }
      match d {
        Some(dv) => {
          digits += 1
          // The reference entity regex allows at most 6 hex digits
          // or 7 decimal digits; longer runs are not entities.
          if (hex && digits > 6) || (!hex && digits > 7) {
            too_many = true
          } else if hex {
            value = value * 16 + dv
          } else {
            value = value * 10 + dv
          }
          j += 1
        }
        None => break
      }
    }
    if too_many || digits == 0 || j >= len || text[j] != ';' {
      return None
    }
    let cp = if value == 0 ||
      value > 0x10FFFF ||
      (value >= 0xD800 && value <= 0xDFFF) {
      0xFFFD
    } else {
      value
    }
    return Some(([@internal.int_to_char(cp)], j + 1))
  }
  let mut j = i + 1
  let name = []
  while j < len && j - i <= 32 {
    let c = text[j]
    if c == ';' {
      if name.length() == 0 {
        return None
      }
      match lookup_entity(@internal.chars_to_string(name)) {
        Some(rep) => return Some((rep.to_array(), j + 1))
        None => return None
      }
    }
    if @internal.is_alnum(c) {
      name.push(c)
      j += 1
    } else {
      return None
    }
  }
  None
}

///|
/// ASCII hex digit test.
fn is_ascii_hexdigit(c : Char) -> Bool {
  (c >= '0' && c <= '9') || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F')
}
