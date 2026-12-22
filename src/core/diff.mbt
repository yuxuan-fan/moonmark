///|
/// Diff two Markdown documents, block by block, with word-level
/// detail inside changed blocks.
///
/// Both documents are parsed to block trees, the trees are
/// aligned with a longest-common-subsequence match on a
/// per-block signature (block kind + plain text), and then a
/// removed block immediately followed by an added block of the
/// same kind is paired up as a *changed* block instead of a
/// delete + add: a paragraph whose wording changed shows the
/// changed words in place (`word_diff_text` / `word_diff_html`),
/// not a whole-paragraph delete + add. Lists are diffed one
/// level deeper: a changed list is expanded to per-item entries,
/// so only the changed item is marked — the unchanged items
/// stay unchanged.
///
/// Blocks whose content is not word-diffable (code blocks,
/// tables, raw HTML) keep the old behaviour: removed + added.
/// All three outputs share the same alignment: `diff_documents`
/// (structured entries), `diff_report` (human-readable text,
/// `+` / `-` / `~` / two-space prefixes) and `diff_html` (the
/// two documents rendered to HTML, with added blocks wrapped in
/// `<div class="diff-added">`, removed blocks in
/// `<div class="diff-removed">`, and changed blocks in
/// `<div class="diff-changed">` with the changed words wrapped
/// in `<span class="diff-word-added">` /
/// `<span class="diff-word-removed">`).

///|
/// One block's fate in the diff.
pub enum DiffKind {
  Added
  Removed
  Unchanged
  Changed
}

///|
/// One diff entry: the block's fate, a one-line summary of the
/// block (its first line of plain text — for a changed block,
/// the word-diff summary, e.g. `Hello [-old-] {+new+} world`),
/// and the block's tag (`"p"`, `"h1"` … `"h6"`, `"quote"`,
/// `"ul"` / `"ol"`, `"li"` for a list item, `"code"`,
/// `"table"`, `"html"`, `"hr"`).
pub(all) struct DiffEntry {
  kind : DiffKind
  text : String
  tag : String
}

///|
/// Diff two Markdown documents (CommonMark) into entries.
pub fn diff_documents(a : String, b : String) -> Array[DiffEntry] {
  diff_documents_with_options(a, b, commonmark_options())
}

///|
/// Diff two Markdown documents with explicit render options
/// (e.g. GFM on, so tables count as blocks).
pub fn diff_documents_with_options(
  a : String,
  b : String,
  opts : Options,
) -> Array[DiffEntry] {
  let (blocks_a, _) = parse_document_with_options(a, opts)
  let (blocks_b, _) = parse_document_with_options(b, opts)
  diff_block_lists(blocks_a, blocks_b)
}

///|
/// Diff two already-parsed block lists.
pub fn diff_block_lists(
  blocks_a : Array[Block],
  blocks_b : Array[Block],
) -> Array[DiffEntry] {
  let pairs = align_blocks(blocks_a, blocks_b)
  let entries = []
  for p in pairs {
    match p.kind {
      Unchanged =>
        match p.a {
          Some(blk) =>
            entries.push(DiffEntry::{
              kind: Unchanged,
              text: diff_entry_text(blk),
              tag: block_kind_tag(blk),
            })
          None => ()
        }
      Added =>
        match p.b {
          Some(blk) =>
            entries.push(DiffEntry::{
              kind: Added,
              text: diff_entry_text(blk),
              tag: block_kind_tag(blk),
            })
          None => ()
        }
      Removed =>
        match p.a {
          Some(blk) =>
            entries.push(DiffEntry::{
              kind: Removed,
              text: diff_entry_text(blk),
              tag: block_kind_tag(blk),
            })
          None => ()
        }
      Changed =>
        match (p.a, p.b) {
          (Some(ba), Some(bb)) => {
            let tag = block_kind_tag(ba)
            if tag == "ul" || tag == "ol" {
              // Lists expand to per-item entries: only the
              // changed item is marked.
              for e in diff_list_items(list_items_of(ba), list_items_of(bb)) {
                entries.push(e)
              }
            } else {
              entries.push(DiffEntry::{
                kind: Changed,
                text: word_diff_text(block_text(ba), block_text(bb)),
                tag,
              })
            }
          }
          _ => ()
        }
    }
  }
  entries
}

///|
/// Counts of (added, removed, unchanged, changed) entries in a
/// diff.
pub fn diff_counts(entries : Array[DiffEntry]) -> (Int32, Int32, Int32, Int32) {
  let mut added = 0
  let mut removed = 0
  let mut unchanged = 0
  let mut changed = 0
  for e in entries {
    match e.kind {
      Added => added += 1
      Removed => removed += 1
      Unchanged => unchanged += 1
      Changed => changed += 1
    }
  }
  (added, removed, unchanged, changed)
}

///|
/// Diff two Markdown documents as human-readable text: unchanged
/// blocks are prefixed with two spaces, removed blocks with
/// `- `, added blocks with `+ `, changed blocks with `~ ` and
/// their word-diff summary (`[-old-]` / `{+new+}` inline).
pub fn diff_report(a : String, b : String) -> String {
  diff_report_with_options(a, b, commonmark_options())
}

///|
/// Diff report with explicit render options.
pub fn diff_report_with_options(
  a : String,
  b : String,
  opts : Options,
) -> String {
  let entries = diff_documents_with_options(a, b, opts)
  let (added, removed, unchanged, changed) = diff_counts(entries)
  let sb = StringBuilder()
  sb.write_string(
    "diff: " +
    added.to_string() +
    " added, " +
    removed.to_string() +
    " removed, " +
    unchanged.to_string() +
    " unchanged, " +
    changed.to_string() +
    " changed\n",
  )
  for e in entries {
    match e.kind {
      Added => sb.write_string("+ " + e.text + "\n")
      Removed => sb.write_string("- " + e.text + "\n")
      Unchanged => sb.write_string("  " + e.text + "\n")
      Changed => sb.write_string("~ " + e.text + "\n")
    }
  }
  sb.to_string()
}

///|
/// Diff two Markdown documents as HTML: each block is rendered
/// with the same renderer as `render`, unchanged blocks as-is,
/// added blocks wrapped in `<div class="diff-added">`, removed
/// blocks in `<div class="diff-removed">`, changed blocks in
/// `<div class="diff-changed">` with the changed words marked
/// in place (`<span class="diff-word-added">` /
/// `<span class="diff-word-removed">`). A changed list renders
/// as one list whose items are marked individually.
pub fn diff_html(a : String, b : String) -> String {
  diff_html_with_options(a, b, commonmark_options())
}

///|
/// Diff HTML with explicit render options.
pub fn diff_html_with_options(a : String, b : String, opts : Options) -> String {
  let (blocks_a, refs_a) = parse_document_with_options(a, opts)
  let (blocks_b, refs_b) = parse_document_with_options(b, opts)
  let pairs = align_blocks(blocks_a, blocks_b)
  let sb = StringBuilder()
  for p in pairs {
    match p.kind {
      Unchanged =>
        match p.a {
          Some(blk) => sb.write_string(render_document([blk], refs_a))
          None => ()
        }
      Added =>
        match p.b {
          Some(blk) => {
            sb.write_string("<div class=\"diff-added\">\n")
            sb.write_string(render_document([blk], refs_b))
            sb.write_string("</div>\n")
          }
          None => ()
        }
      Removed =>
        match p.a {
          Some(blk) => {
            sb.write_string("<div class=\"diff-removed\">\n")
            sb.write_string(render_document([blk], refs_a))
            sb.write_string("</div>\n")
          }
          None => ()
        }
      Changed =>
        match (p.a, p.b) {
          (Some(ba), Some(bb)) => {
            sb.write_string("<div class=\"diff-changed\">\n")
            if block_kind_tag(ba) == "ul" || block_kind_tag(ba) == "ol" {
              sb.write_string(
                list_word_html(
                  list_items_of(ba),
                  list_items_of(bb),
                  block_kind_tag(ba) == "ol",
                ),
              )
            } else {
              sb.write_string(render_word_block(ba, bb))
            }
            sb.write_string("</div>\n")
          }
          _ => ()
        }
    }
  }
  sb.to_string()
}

// ---------------------------------------------------------------------
// Word-level diff (shared by the report and the HTML output)
// ---------------------------------------------------------------------

///|
/// Word-diff two plain-text strings as a one-line summary:
/// unchanged words as-is, removed words as `[-word-]`, added
/// words as `{+word+}`, joined with single spaces. Words are
/// split on whitespace; punctuation stays attached to its word.
pub fn word_diff_text(old : String, new : String) -> String {
  let parts = word_diff_parts(old, new)
  let sb = StringBuilder()
  let mut first = true
  for (kind, word) in parts {
    if !first {
      sb.write_string(" ")
    }
    first = false
    match kind {
      0 => sb.write_string(word)
      1 => sb.write_string("[-" + word + "-]")
      _ => sb.write_string("{+" + word + "+}")
    }
  }
  sb.to_string()
}

///|
/// Word-diff two plain-text strings as HTML: unchanged words
/// HTML-escaped as-is, removed words wrapped in
/// `<span class="diff-word-removed">`, added words in
/// `<span class="diff-word-added">`, joined with single spaces.
pub fn word_diff_html(old : String, new : String) -> String {
  let parts = word_diff_parts(old, new)
  let sb = StringBuilder()
  let mut first = true
  for (kind, word) in parts {
    if !first {
      sb.write_string(" ")
    }
    first = false
    match kind {
      0 => sb.write_string(escape_text_str(word))
      1 =>
        sb.write_string(
          "<span class=\"diff-word-removed\">" +
          escape_text_str(word) +
          "</span>",
        )
      _ =>
        sb.write_string(
          "<span class=\"diff-word-added\">" + escape_text_str(word) + "</span>",
        )
    }
  }
  sb.to_string()
}

///|
/// Word-diff parts: (0 unchanged, 1 removed, 2 added) per word,
/// aligned by LCS on the word lists.
fn word_diff_parts(old : String, new : String) -> Array[(Int32, String)] {
  let words_a = split_words(old)
  let words_b = split_words(new)
  let dp = lcs_table(words_a, words_b)
  let parts = []
  let mut i = 0
  let mut j = 0
  let n = words_a.length()
  let m = words_b.length()
  while i < n || j < m {
    if i < n && j < m && words_a[i] == words_b[j] {
      parts.push((0, words_a[i]))
      i += 1
      j += 1
    } else if j < m && (i >= n || dp[i][j + 1] > dp[i + 1][j]) {
      parts.push((2, words_b[j]))
      j += 1
    } else {
      parts.push((1, words_a[i]))
      i += 1
    }
  }
  parts
}

///|
/// Split text into words on whitespace runs; empty tokens are
/// dropped, so the diff is about words, not spacing.
fn split_words(text : String) -> Array[String] {
  let words = []
  let mut cur = []
  for c in text.to_array() {
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      if cur.length() > 0 {
        words.push(@internal.chars_to_string(cur))
        cur = []
      }
    } else {
      cur.push(c)
    }
  }
  if cur.length() > 0 {
    words.push(@internal.chars_to_string(cur))
  }
  words
}

// ---------------------------------------------------------------------
// Block alignment (LCS + same-kind pairing)
// ---------------------------------------------------------------------

///|
/// One aligned pair of blocks: at most one side is None
/// (Added / Removed); Changed pairs have both sides.
priv struct Aligned {
  kind : DiffKind
  a : Block?
  b : Block?
}

///|
/// Align two block lists by LCS on block signatures, then pair
/// a removed block with the added block right after it when
/// both are the same word-diffable kind (paragraph, heading,
/// block quote, list). Code blocks, tables and raw HTML are
/// never paired: their content is not word-diffed.
fn align_blocks(
  blocks_a : Array[Block],
  blocks_b : Array[Block],
) -> Array[Aligned] {
  let sigs_a = []
  for b in blocks_a {
    sigs_a.push(block_signature(b))
  }
  let sigs_b = []
  for b in blocks_b {
    sigs_b.push(block_signature(b))
  }
  let dp = lcs_table(sigs_a, sigs_b)
  let raw = []
  let mut i = 0
  let mut j = 0
  let n = sigs_a.length()
  let m = sigs_b.length()
  while i < n || j < m {
    if i < n && j < m && sigs_a[i] == sigs_b[j] {
      raw.push(Aligned::{
        kind: Unchanged,
        a: Some(blocks_a[i]),
        b: Some(blocks_b[j]),
      })
      i += 1
      j += 1
    } else if j < m && (i >= n || dp[i][j + 1] > dp[i + 1][j]) {
      raw.push(Aligned::{ kind: Added, a: None, b: Some(blocks_b[j]), })
      j += 1
    } else {
      raw.push(Aligned::{ kind: Removed, a: Some(blocks_a[i]), b: None, })
      i += 1
    }
  }
  // Pair adjacent Removed + Added of the same word-diffable kind.
  let pairs = []
  let mut k = 0
  while k < raw.length() {
    if k + 1 < raw.length() &&
      is_kind(raw[k].kind, Removed) &&
      is_kind(raw[k + 1].kind, Added) &&
      can_pair_words(raw[k].a, raw[k + 1].b) {
      pairs.push(Aligned::{ kind: Changed, a: raw[k].a, b: raw[k + 1].b, })
      k += 2
    } else {
      pairs.push(raw[k])
      k += 1
    }
  }
  pairs
}

///|
/// True when both blocks exist, have the same kind tag, and
/// that tag is word-diffable (paragraph, heading, block quote,
/// list).
fn can_pair_words(a : Block?, b : Block?) -> Bool {
  match a {
    Some(ba) =>
      match b {
        Some(bb) => {
          let tag = block_kind_tag(ba)
          tag == block_kind_tag(bb) &&
          (
            tag == "p" ||
            tag == "quote" ||
            tag == "ul" ||
            tag == "ol" ||
            tag == "math" ||
            tag.has_prefix("h")
          )
        }
        None => false
      }
    None => false
  }
}

///|
/// True when `kind` is `expected` (enum equality helper, so the
/// pairing walk reads plainly).
fn is_kind(kind : DiffKind, expected : DiffKind) -> Bool {
  match (kind, expected) {
    (Added, Added) => true
    (Removed, Removed) => true
    (Unchanged, Unchanged) => true
    (Changed, Changed) => true
    _ => false
  }
}

///|
/// A block's kind tag: `"h1"` … `"h6"`, `"p"`, `"code"`,
/// `"html"`, `"hr"`, `"quote"`, `"ul"` / `"ol"`, `"table"`.
fn block_kind_tag(b : Block) -> String {
  match b {
    Heading(level, _) => "h" + level.to_string()
    Paragraph(_) => "p"
    CodeBlock(_, _) => "code"
    HtmlBlock(_) => "html"
    ThematicBreak => "hr"
    BlockQuote(_) => "quote"
    List(ordered, _, _, _) => if ordered { "ol" } else { "ul" }
    Table(_, _, _) => "table"
    DefinitionList(_, _) => "dl"
    MathBlock(_) => "math"
  }
}

///|
/// Render a changed (non-list) block as HTML with the changed
/// words marked in place, inside the block's own tag.
fn render_word_block(a : Block, b : Block) -> String {
  let words = word_diff_html(block_text(a), block_text(b))
  match a {
    Heading(level, _) =>
      "<h" + level.to_string() + ">" + words + "</h" + level.to_string() + ">\n"
    Paragraph(_) => "<p>" + words + "</p>\n"
    BlockQuote(_) => "<blockquote>\n<p>" + words + "</p>\n</blockquote>\n"
    _ => "<p>" + words + "</p>\n"
  }
}

// ---------------------------------------------------------------------
// List items: per-item diff
// ---------------------------------------------------------------------

///|
/// The items of a list block (each item is its own block list).
fn list_items_of(b : Block) -> Array[Array[Block]] {
  match b {
    List(_, _, items, _) => items
    _ => []
  }
}

///|
/// Diff two lists' items, one entry per item: unchanged items
/// stay unchanged, a changed item is one Changed entry with the
/// word-diff summary, added/removed items are Added/Removed.
/// (kind, old text, new text) per item, aligned by LCS on the
/// item texts, then adjacent removed + added items are paired.
fn diff_list_items(
  items_a : Array[Array[Block]],
  items_b : Array[Array[Block]],
) -> Array[DiffEntry] {
  let parts = list_item_parts(items_a, items_b)
  let entries = []
  for (kind, old_text, new_text) in parts {
    match kind {
      Unchanged =>
        entries.push(DiffEntry::{ kind: Unchanged, text: old_text, tag: "li", })
      Added =>
        entries.push(DiffEntry::{ kind: Added, text: new_text, tag: "li", })
      Removed =>
        entries.push(DiffEntry::{ kind: Removed, text: old_text, tag: "li", })
      Changed =>
        entries.push(DiffEntry::{
          kind: Changed,
          text: word_diff_text(old_text, new_text),
          tag: "li",
        })
    }
  }
  entries
}

///|
/// Render a changed list as HTML: one list, each item marked
/// individually — unchanged items plain, changed items with
/// their words marked in place, added/removed items wrapped
/// in the word-added / word-removed spans.
fn list_word_html(
  items_a : Array[Array[Block]],
  items_b : Array[Array[Block]],
  ordered : Bool,
) -> String {
  let parts = list_item_parts(items_a, items_b)
  let sb = StringBuilder()
  sb.write_string(if ordered { "<ol>\n" } else { "<ul>\n" })
  for (kind, old_text, new_text) in parts {
    match kind {
      Unchanged =>
        sb.write_string("<li>" + escape_text_str(old_text) + "</li>\n")
      Added =>
        sb.write_string(
          "<li><span class=\"diff-word-added\">" +
          escape_text_str(new_text) +
          "</span></li>\n",
        )
      Removed =>
        sb.write_string(
          "<li><span class=\"diff-word-removed\">" +
          escape_text_str(old_text) +
          "</span></li>\n",
        )
      Changed =>
        sb.write_string("<li>" + word_diff_html(old_text, new_text) + "</li>\n")
    }
  }
  sb.write_string(if ordered { "</ol>\n" } else { "</ul>\n" })
  sb.to_string()
}

///|
/// Per-item alignment of two lists: LCS on item plain texts,
/// then adjacent removed + added items are paired as Changed.
fn list_item_parts(
  items_a : Array[Array[Block]],
  items_b : Array[Array[Block]],
) -> Array[(DiffKind, String, String)] {
  let texts_a = []
  for item in items_a {
    texts_a.push(join_block_texts(item))
  }
  let texts_b = []
  for item in items_b {
    texts_b.push(join_block_texts(item))
  }
  let dp = lcs_table(texts_a, texts_b)
  let raw = []
  let mut i = 0
  let mut j = 0
  let n = texts_a.length()
  let m = texts_b.length()
  while i < n || j < m {
    if i < n && j < m && texts_a[i] == texts_b[j] {
      raw.push((Unchanged, texts_a[i], texts_b[j]))
      i += 1
      j += 1
    } else if j < m && (i >= n || dp[i][j + 1] > dp[i + 1][j]) {
      raw.push((Added, "", texts_b[j]))
      j += 1
    } else {
      raw.push((Removed, texts_a[i], ""))
      i += 1
    }
  }
  // Pair adjacent Removed + Added items as one Changed item.
  let parts = []
  let mut k = 0
  while k < raw.length() {
    if k + 1 < raw.length() {
      let (kind_a, _, _) = raw[k]
      let (kind_b, _, _) = raw[k + 1]
      if is_kind(kind_a, Removed) && is_kind(kind_b, Added) {
        let (_, old_text, _) = raw[k]
        let (_, _, new_text) = raw[k + 1]
        parts.push((Changed, old_text, new_text))
        k += 2
        continue
      }
    }
    parts.push(raw[k])
    k += 1
  }
  parts
}

///|
/// A block's signature for LCS matching: its kind plus its full
/// plain text. Two blocks match only when both agree, so a
/// paragraph whose text changed counts as removed + added
/// before pairing (pairing then turns it into Changed).
fn block_signature(b : Block) -> String {
  match b {
    Heading(level, _) => "h" + level.to_string() + ":" + block_text(b)
    Paragraph(_) => "p:" + block_text(b)
    CodeBlock(_, info) => "code:" + info + ":" + block_text(b)
    HtmlBlock(_) => "html:" + block_text(b)
    ThematicBreak => "hr:"
    BlockQuote(_) => "quote:" + block_text(b)
    List(ordered, _, _, _) =>
      (if ordered { "ol:" } else { "ul:" }) + block_text(b)
    Table(_, _, _) => "table:" + block_text(b)
    DefinitionList(_, _) => "dl:" + block_text(b)
    MathBlock(_) => "math:" + block_text(b)
  }
}

///|
/// Plain text of a block (inline markup stripped to its text
/// content, blocks joined with newlines).
fn block_text(b : Block) -> String {
  match b {
    Heading(_, text) => @internal.chars_to_string(text)
    Paragraph(text) => @internal.chars_to_string(text)
    CodeBlock(content, _) => @internal.chars_to_string(content)
    HtmlBlock(content) => @internal.chars_to_string(content)
    MathBlock(content) => @internal.chars_to_string(content)
    ThematicBreak => "---"
    BlockQuote(inner) => join_block_texts(inner)
    List(_, _, items, _) => {
      let sb = StringBuilder()
      let mut first = true
      for item in items {
        if !first {
          sb.write_string("\n")
        }
        first = false
        sb.write_string(join_block_texts(item))
      }
      sb.to_string()
    }
    Table(headers, _, rows) => {
      let sb = StringBuilder()
      sb.write_string(join_cells(headers))
      for row in rows {
        sb.write_string("\n")
        sb.write_string(join_cells(row))
      }
      sb.to_string()
    }
    DefinitionList(terms, definitions) => {
      let sb = StringBuilder()
      let mut first = true
      for term in terms {
        if !first {
          sb.write_string("\n")
        }
        first = false
        sb.write_string(@internal.chars_to_string(term))
      }
      for definition in definitions {
        sb.write_string("\n")
        sb.write_string(@internal.chars_to_string(definition))
      }
      sb.to_string()
    }
  }
}

///|
/// Plain text of several blocks, joined with newlines.
fn join_block_texts(blocks : Array[Block]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for b in blocks {
    if !first {
      sb.write_string("\n")
    }
    first = false
    sb.write_string(block_text(b))
  }
  sb.to_string()
}

///|
/// Table cells joined with ` | `.
fn join_cells(cells : Array[Array[Char]]) -> String {
  let sb = StringBuilder()
  let mut first = true
  for cell in cells {
    if !first {
      sb.write_string(" | ")
    }
    first = false
    sb.write_string(@internal.chars_to_string(cell))
  }
  sb.to_string()
}

///|
/// One-line summary of a block for a diff entry: its first line
/// of plain text (tables: the header row).
fn diff_entry_text(b : Block) -> String {
  let text = block_text(b)
  let chars = text.to_array()
  let mut i = 0
  while i < chars.length() && chars[i] != '\n' {
    i += 1
  }
  @internal.chars_to_string(@internal.sub_chars(chars, 0, i)).trim().to_owned()
}

///|
/// LCS length table for two signature lists: `dp[i][j]` is the
/// LCS length of `a[i..]` and `b[j..]`.
fn lcs_table(a : Array[String], b : Array[String]) -> Array[Array[Int32]] {
  let n = a.length()
  let m = b.length()
  let dp = []
  let mut i = 0
  while i <= n {
    let row = []
    let mut j = 0
    while j <= m {
      row.push(0)
      j += 1
    }
    dp.push(row)
    i += 1
  }
  let mut x = n - 1
  while x >= 0 {
    let mut y = m - 1
    while y >= 0 {
      let row = dp[x]
      if a[x] == b[y] {
        row[y] = dp[x + 1][y + 1] + 1
      } else {
        let down = dp[x + 1][y]
        let right = dp[x][y + 1]
        row[y] = if down >= right { down } else { right }
      }
      y -= 1
    }
    x -= 1
  }
  dp
}
