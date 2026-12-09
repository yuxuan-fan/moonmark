///|
/// Diff two Markdown documents, block by block.
///
/// This is a developer tool built on the same core as the parser:
/// both documents are parsed to block trees, the trees are aligned
/// with a longest-common-subsequence match on a per-block
/// signature (block kind + plain text), and the result is a list
/// of added / removed / unchanged blocks. A changed paragraph
/// therefore shows up as one removed block plus one added block,
/// never as an in-place edit — the diff is honest about what it
/// does not know (it does not do word-level diffing inside a
/// block).
///
/// All three outputs share the same alignment: `diff_documents`
/// (structured entries), `diff_report` (human-readable text,
/// `+` / `-` / two-space prefixes) and `diff_html` (the two
/// documents rendered to HTML, with added blocks wrapped in
/// `<div class="diff-added">` and removed blocks in
/// `<div class="diff-removed">`).

///|
/// One block's fate in the diff.
pub enum DiffKind {
  Added
  Removed
  Unchanged
}

///|
/// One diff entry: the block's fate and a one-line summary of
/// the block (its first line of plain text).
pub(all) struct DiffEntry {
  kind : DiffKind
  text : String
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
  let sigs_a = []
  for b in blocks_a {
    sigs_a.push(block_signature(b))
  }
  let sigs_b = []
  for b in blocks_b {
    sigs_b.push(block_signature(b))
  }
  let dp = lcs_table(sigs_a, sigs_b)
  let entries = []
  let mut i = 0
  let mut j = 0
  let n = sigs_a.length()
  let m = sigs_b.length()
  while i < n || j < m {
    if i < n && j < m && sigs_a[i] == sigs_b[j] {
      entries.push(DiffEntry::{
        kind: Unchanged,
        text: diff_entry_text(blocks_a[i]),
      })
      i += 1
      j += 1
    } else if j < m && (i >= n || dp[i][j + 1] > dp[i + 1][j]) {
      entries.push(DiffEntry::{
        kind: Added,
        text: diff_entry_text(blocks_b[j]),
      })
      j += 1
    } else {
      entries.push(DiffEntry::{
        kind: Removed,
        text: diff_entry_text(blocks_a[i]),
      })
      i += 1
    }
  }
  entries
}

///|
/// Counts of (added, removed, unchanged) entries in a diff.
pub fn diff_counts(entries : Array[DiffEntry]) -> (Int32, Int32, Int32) {
  let mut added = 0
  let mut removed = 0
  let mut unchanged = 0
  for e in entries {
    match e.kind {
      Added => added += 1
      Removed => removed += 1
      Unchanged => unchanged += 1
    }
  }
  (added, removed, unchanged)
}

///|
/// Diff two Markdown documents as human-readable text: unchanged
/// blocks are prefixed with two spaces, removed blocks with
/// `- `, added blocks with `+ `.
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
  let (added, removed, unchanged) = diff_counts(entries)
  let sb = StringBuilder()
  sb.write_string(
    "diff: " +
    added.to_string() +
    " added, " +
    removed.to_string() +
    " removed, " +
    unchanged.to_string() +
    " unchanged\n",
  )
  for e in entries {
    match e.kind {
      Added => sb.write_string("+ " + e.text + "\n")
      Removed => sb.write_string("- " + e.text + "\n")
      Unchanged => sb.write_string("  " + e.text + "\n")
    }
  }
  sb.to_string()
}

///|
/// Diff two Markdown documents as HTML: each block is rendered
/// with the same renderer as `render`, unchanged blocks as-is,
/// added blocks wrapped in `<div class="diff-added">`, removed
/// blocks in `<div class="diff-removed">`.
pub fn diff_html(a : String, b : String) -> String {
  diff_html_with_options(a, b, commonmark_options())
}

///|
/// Diff HTML with explicit render options.
pub fn diff_html_with_options(a : String, b : String, opts : Options) -> String {
  let (blocks_a, refs_a) = parse_document_with_options(a, opts)
  let (blocks_b, refs_b) = parse_document_with_options(b, opts)
  let entries = diff_block_lists(blocks_a, blocks_b)
  let sb = StringBuilder()
  let mut i = 0
  let mut j = 0
  for e in entries {
    match e.kind {
      Unchanged => {
        sb.write_string(render_document([blocks_a[i]], refs_a))
        i += 1
        j += 1
      }
      Added => {
        sb.write_string("<div class=\"diff-added\">\n")
        sb.write_string(render_document([blocks_b[j]], refs_b))
        sb.write_string("</div>\n")
        j += 1
      }
      Removed => {
        sb.write_string("<div class=\"diff-removed\">\n")
        sb.write_string(render_document([blocks_a[i]], refs_a))
        sb.write_string("</div>\n")
        i += 1
      }
    }
  }
  sb.to_string()
}

///|
/// A block's signature for LCS matching: its kind plus its full
/// plain text. Two blocks match only when both agree, so a
/// paragraph whose text changed counts as removed + added.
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
  }
}

///|
/// Plain text of a block (inline markup stripped to its text
/// content, blocks joined with newlines).
fn block_text(b : Block) -> String {
  match b {
    Heading(_, text) => chars_to_string(text)
    Paragraph(text) => chars_to_string(text)
    CodeBlock(content, _) => chars_to_string(content)
    HtmlBlock(content) => chars_to_string(content)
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
    sb.write_string(chars_to_string(cell))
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
  chars_to_string(sub_chars(chars, 0, i)).trim().to_owned()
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
