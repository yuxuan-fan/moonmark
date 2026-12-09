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
