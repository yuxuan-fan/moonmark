///|
/// Abstract syntax tree for moonmark.
///
/// The parser runs in two phases, like the reference implementation:
/// phase 1 builds the block tree and collects link reference
/// definitions; phase 2 parses inline content inside paragraphs,
/// headings and table-free text blocks, using the complete set of
/// definitions (a reference may be defined after its first use).

///|
/// A link reference definition: `[label]: destination "title"`.
pub struct LinkRef {
  dest : String
  title : String
}

///|
/// Block-level nodes. Text-bearing blocks keep their raw inline
/// content as `Array[Char]`; inline parsing happens in phase 2.
pub enum Block {
  Heading(Int32, Array[Char])
  Paragraph(Array[Char])
  CodeBlock(Array[Char], String)
  HtmlBlock(Array[Char])
  ThematicBreak
  BlockQuote(Array[Block])
  List(Bool, Int32, Array[Array[Block]], Bool)
  // GFM table (only produced when the GFM option is on):
  // header cells, per-column alignment (0 none, 1 left, 2 center,
  // 3 right), and body rows. Every cell keeps its raw inline text.
  Table(Array[Array[Char]], Array[Int32], Array[Array[Array[Char]]])
  // Definition list (only produced when the definition_lists
  // option is on): terms, then definitions. Each term and each
  // definition keeps its raw inline text.
  DefinitionList(Array[Array[Char]], Array[Array[Char]])
  // Display math block (only produced when the math option is
  // on): a `$$ ... $$` block on its own lines. Content is the
  // raw formula text (newlines preserved).
  MathBlock(Array[Char])
}

///|
/// Inline nodes produced by phase 2.
pub enum Inline {
  Text(Array[Char])
  Code(Array[Char])
  Emph(Array[Inline])
  Strong(Array[Inline])
  Link(Array[Inline], String, String)
  Image(Array[Inline], String, String)
  HardBreak
  SoftBreak
  Html(Array[Char])
  Removed
  // GFM extensions (only produced when the GFM option is on).
  Strikethrough(Array[Inline])
  FootnoteRef(String)
  // Extra extensions (only produced when the matching option is
  // on): subscript (`~x~`, only when strikethrough is off) and
  // superscript (`^x^`).
  Subscript(Array[Inline])
  Superscript(Array[Inline])
  // Math (only produced when the math option is on): inline
  // `$...$` and display `$$...$$`. Content is raw formula text;
  // it is HTML-escaped on render, never parsed as Markdown, so
  // `$x < y$` cannot inject markup.
  MathInline(Array[Char])
  MathDisplay(Array[Char])
}

///|
/// Indented text dump of a parsed document, for the playground's
/// live AST view (and for debugging in general): one node per
/// line, two spaces per nesting level, text shown double-quoted
/// with `\n` escapes. Inline content is parsed the same way the
/// renderer parses it — same options, same footnote labels —
/// so the tree shown is the tree actually rendered. The root
/// line is always `Document`.
pub fn debug_ast(input : String, opts : Options) -> String {
  let (cleaned, defs) = if opts.footnotes {
    extract_footnotes(input)
  } else {
    (input, Map([]))
  }
  let (blocks, refs) = parse_document_with_options(cleaned, opts)
  let labels = defs.keys().to_array()
  let sb = StringBuilder()
  sb.write_string("Document\n")
  dump_ast_blocks(blocks, refs, opts, labels, 1, sb)
  sb.to_string()
}

///|
/// One line of the dump: `depth` levels of two-space indent,
/// then `text`, then a newline.
fn dump_ast_line(sb : StringBuilder, depth : Int32, text : String) -> Unit {
  let mut i = 0
  while i < depth * 2 {
    sb.write_char(' ')
    i += 1
  }
  sb.write_string(text)
  sb.write_char('\n')
}

///|
/// `chars` as a double-quoted string literal: backslash and
/// quote escaped, newlines / carriage returns / tabs shown as
/// `\n` / `\r` / `\t`.
fn dump_ast_quoted(chars : Array[Char]) -> String {
  let sb = StringBuilder()
  sb.write_char('"')
  for c in chars {
    match c {
      '\\' => sb.write_string("\\\\")
      '"' => sb.write_string("\\\"")
      '\n' => sb.write_string("\\n")
      '\r' => sb.write_string("\\r")
      '\t' => sb.write_string("\\t")
      _ => sb.write_char(c)
    }
  }
  sb.write_char('"')
  sb.to_string()
}

///|
/// Dump one block's inline text: parse it with the document's
/// options and footnote labels, then dump the inline nodes one
/// level deeper.
fn dump_ast_inline_text(
  text : Array[Char],
  refs : Map[String, LinkRef],
  opts : Options,
  labels : Array[String],
  depth : Int32,
  sb : StringBuilder,
) -> Unit {
  dump_ast_inlines(
    parse_inline_with_options(text, refs, opts, labels),
    depth,
    sb,
  )
}

///|
/// Dump a block list at `depth`.
fn dump_ast_blocks(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  labels : Array[String],
  depth : Int32,
  sb : StringBuilder,
) -> Unit {
  for b in blocks {
    dump_ast_block(b, refs, opts, labels, depth, sb)
  }
}

///|
/// Dump one block node.
fn dump_ast_block(
  b : Block,
  refs : Map[String, LinkRef],
  opts : Options,
  labels : Array[String],
  depth : Int32,
  sb : StringBuilder,
) -> Unit {
  match b {
    Heading(level, text) => {
      dump_ast_line(sb, depth, "Heading(" + level.to_string() + ")")
      dump_ast_inline_text(text, refs, opts, labels, depth + 1, sb)
    }
    Paragraph(text) => {
      dump_ast_line(sb, depth, "Paragraph")
      dump_ast_inline_text(text, refs, opts, labels, depth + 1, sb)
    }
    CodeBlock(content, info) => {
      let info_word = info_first_word(info)
      let label = if info_word == "" {
        "CodeBlock"
      } else {
        "CodeBlock(info=" + dump_ast_quoted(info_word.to_array()) + ")"
      }
      dump_ast_line(sb, depth, label)
      dump_ast_line(sb, depth + 1, dump_ast_quoted(content))
    }
    HtmlBlock(content) => {
      dump_ast_line(sb, depth, "HtmlBlock")
      dump_ast_line(sb, depth + 1, dump_ast_quoted(content))
    }
    ThematicBreak => dump_ast_line(sb, depth, "ThematicBreak")
    BlockQuote(inner) => {
      dump_ast_line(sb, depth, "BlockQuote")
      dump_ast_blocks(inner, refs, opts, labels, depth + 1, sb)
    }
    List(ordered, start, items, loose) => {
      // `start` is only meaningful for ordered lists (the
      // parser stores 0 for unordered ones), so it is shown
      // only then.
      let label = if ordered {
        "List(ordered=true, start=" +
        start.to_string() +
        ", loose=" +
        (if loose { "true" } else { "false" }) +
        ")"
      } else {
        "List(ordered=false, loose=" +
        (if loose { "true" } else { "false" }) +
        ")"
      }
      dump_ast_line(sb, depth, label)
      for item in items {
        dump_ast_line(sb, depth + 1, "Item")
        dump_ast_blocks(item, refs, opts, labels, depth + 2, sb)
      }
    }
    Table(headers, aligns, rows) => {
      dump_ast_line(
        sb,
        depth,
        "Table(cols=" +
        headers.length().to_string() +
        ", rows=" +
        rows.length().to_string() +
        ")",
      )
      dump_ast_line(sb, depth + 1, "Header")
      let mut ci = 0
      while ci < headers.length() {
        dump_ast_line(
          sb,
          depth + 2,
          "Cell(align=" + aligns[ci].to_string() + ")",
        )
        dump_ast_inline_text(headers[ci], refs, opts, labels, depth + 3, sb)
        ci += 1
      }
      for row in rows {
        dump_ast_line(sb, depth + 1, "Row")
        for cell in row {
          dump_ast_line(sb, depth + 2, "Cell")
          dump_ast_inline_text(cell, refs, opts, labels, depth + 3, sb)
        }
      }
    }
    DefinitionList(terms, definitions) => {
      dump_ast_line(sb, depth, "DefinitionList")
      for term in terms {
        dump_ast_line(sb, depth + 1, "Term")
        dump_ast_inline_text(term, refs, opts, labels, depth + 2, sb)
      }
      for definition in definitions {
        dump_ast_line(sb, depth + 1, "Definition")
        dump_ast_inline_text(definition, refs, opts, labels, depth + 2, sb)
      }
    }
    MathBlock(content) => {
      dump_ast_line(sb, depth, "MathBlock")
      dump_ast_line(sb, depth + 1, dump_ast_quoted(content))
    }
  }
}

///|
/// Dump an inline list at `depth`. `Removed` nodes are the
/// parser's consumed-delimiter placeholders; the renderer
/// skips them, so the dump skips them too — the tree shown is
/// the tree that renders.
fn dump_ast_inlines(
  nodes : Array[Inline],
  depth : Int32,
  sb : StringBuilder,
) -> Unit {
  for node in nodes {
    if !(node is Removed) {
      dump_ast_inline(node, depth, sb)
    }
  }
}

///|
/// Dump one inline node.
fn dump_ast_inline(node : Inline, depth : Int32, sb : StringBuilder) -> Unit {
  match node {
    Text(chars) =>
      dump_ast_line(sb, depth, "Text(" + dump_ast_quoted(chars) + ")")
    Code(chars) =>
      dump_ast_line(sb, depth, "Code(" + dump_ast_quoted(chars) + ")")
    Emph(children) => {
      dump_ast_line(sb, depth, "Emph")
      dump_ast_inlines(children, depth + 1, sb)
    }
    Strong(children) => {
      dump_ast_line(sb, depth, "Strong")
      dump_ast_inlines(children, depth + 1, sb)
    }
    Link(children, dest, title) => {
      dump_ast_line(
        sb,
        depth,
        "Link(dest=" +
        dump_ast_quoted(dest.to_array()) +
        ", title=" +
        dump_ast_quoted(title.to_array()) +
        ")",
      )
      dump_ast_inlines(children, depth + 1, sb)
    }
    Image(children, dest, title) => {
      dump_ast_line(
        sb,
        depth,
        "Image(dest=" +
        dump_ast_quoted(dest.to_array()) +
        ", title=" +
        dump_ast_quoted(title.to_array()) +
        ")",
      )
      dump_ast_inlines(children, depth + 1, sb)
    }
    HardBreak => dump_ast_line(sb, depth, "HardBreak")
    SoftBreak => dump_ast_line(sb, depth, "SoftBreak")
    Html(chars) =>
      dump_ast_line(sb, depth, "Html(" + dump_ast_quoted(chars) + ")")
    Removed => dump_ast_line(sb, depth, "Removed")
    Strikethrough(children) => {
      dump_ast_line(sb, depth, "Strikethrough")
      dump_ast_inlines(children, depth + 1, sb)
    }
    FootnoteRef(label) =>
      dump_ast_line(
        sb,
        depth,
        "FootnoteRef(" + dump_ast_quoted(label.to_array()) + ")",
      )
    Subscript(children) => {
      dump_ast_line(sb, depth, "Subscript")
      dump_ast_inlines(children, depth + 1, sb)
    }
    Superscript(children) => {
      dump_ast_line(sb, depth, "Superscript")
      dump_ast_inlines(children, depth + 1, sb)
    }
    MathInline(chars) =>
      dump_ast_line(sb, depth, "MathInline(" + dump_ast_quoted(chars) + ")")
    MathDisplay(chars) =>
      dump_ast_line(sb, depth, "MathDisplay(" + dump_ast_quoted(chars) + ")")
  }
}
