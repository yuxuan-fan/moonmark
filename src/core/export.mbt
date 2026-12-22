///|
/// Export Markdown to other formats, built on the same AST as
/// the HTML renderer: parse once, render to LaTeX or to plain
/// text.
///
/// `to_latex` turns a document into a LaTeX fragment (not a
/// full `\documentclass` — paste it into your own preamble;
/// `\sout` needs `\usepackage{ulem}`). Headings become
/// `\section` / `\subsection` / `\subsubsection` /
/// `\paragraph`, emphasis `\emph`, strong `\textbf`,
/// strikethrough `\sout`, code `\texttt`, links
/// `\href{url}{text}`, images `\includegraphics{url}`, lists
/// `itemize` / `enumerate`, block quotes `quote`, code blocks
/// `verbatim`, tables `tabular`. Footnote references expand to
/// `\footnote{body}` when the definition is known, otherwise
/// `\textsuperscript{label}`. Raw HTML is dropped (a `%`
/// comment says so); LaTeX-special characters in text are
/// escaped. Note: a code block containing the
/// literal text `\end{verbatim}` cannot appear inside a
/// verbatim environment, so that sequence is rewritten as
/// `\end{verb}atim}` (which typesets the same, but the source
/// text is no longer byte-identical).
///
/// `to_plain_text` strips all markup: headings and paragraphs
/// as plain lines, lists with `- ` / `1. ` markers, links as
/// `text (url)`, images as their alt text, code as-is, tables
/// as ` | `-separated rows. Raw HTML is dropped.
///
/// Both default to the GFM options (so tables and
/// strikethrough export), and both take explicit options
/// through the `_with_options` variants.

///|
/// Export Markdown to a LaTeX fragment (GFM on).
pub fn to_latex(input : String) -> String {
  to_latex_with_options(input, gfm_options())
}

///|
/// Export Markdown to a LaTeX fragment with explicit options.
pub fn to_latex_with_options(input : String, opts : Options) -> String {
  let (cleaned, defs) = if opts.footnotes {
    extract_footnotes(input)
  } else {
    (input, Map([]))
  }
  let (blocks, refs) = parse_document_with_options(cleaned, opts)
  let sb = StringBuilder()
  render_blocks_latex(blocks, refs, opts, defs, sb)
  sb.to_string()
}

///|
/// Export Markdown to plain text (GFM on).
pub fn to_plain_text(input : String) -> String {
  to_plain_text_with_options(input, gfm_options())
}

///|
/// Export Markdown to plain text with explicit options.
pub fn to_plain_text_with_options(input : String, opts : Options) -> String {
  let (cleaned, _) = if opts.footnotes {
    extract_footnotes(input)
  } else {
    (input, Map([]))
  }
  let (blocks, refs) = parse_document_with_options(cleaned, opts)
  let sb = StringBuilder()
  render_blocks_text(blocks, refs, opts, sb)
  sb.to_string()
}

// ---------------------------------------------------------------------
// LaTeX rendering
// ---------------------------------------------------------------------

///|
/// Render blocks to LaTeX, appending to `sb`.
fn render_blocks_latex(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  defs : Map[String, String],
  sb : StringBuilder,
) -> Unit {
  for b in blocks {
    render_block_latex(b, refs, opts, defs, sb)
  }
}

///|
/// Render one block to LaTeX.
fn render_block_latex(
  b : Block,
  refs : Map[String, LinkRef],
  opts : Options,
  defs : Map[String, String],
  sb : StringBuilder,
) -> Unit {
  match b {
    Heading(level, text) => {
      let cmd = match level {
        1 => "\\section"
        2 => "\\subsection"
        3 => "\\subsubsection"
        4 => "\\paragraph"
        _ => "\\subparagraph"
      }
      sb.write_string(cmd + "{")
      render_inline_latex(
        parse_inline_with_options(text, refs, opts, defs.keys().to_array()),
        refs,
        defs,
        sb,
      )
      sb.write_string("}\n\n")
    }
    Paragraph(text) => {
      render_inline_latex(
        parse_inline_with_options(text, refs, opts, defs.keys().to_array()),
        refs,
        defs,
        sb,
      )
      sb.write_string("\n\n")
    }
    CodeBlock(content, _) => {
      sb.write_string("\\begin{verbatim}\n")
      sb.write_string(escape_verbatim_end(@internal.chars_to_string(content)))
      if !@internal.chars_to_string(content).has_suffix("\n") {
        sb.write_string("\n")
      }
      sb.write_string("\\end{verbatim}\n\n")
    }
    HtmlBlock(_) => sb.write_string("% [raw HTML omitted]\n\n")
    MathBlock(content) =>
      // LaTeX already speaks math: pass the formula through.
      sb.write_string("$$" + @internal.chars_to_string(content) + "$$\n\n")
    ThematicBreak => sb.write_string("\\hrule\n\n")
    BlockQuote(inner) => {
      sb.write_string("\\begin{quote}\n")
      render_blocks_latex(inner, refs, opts, defs, sb)
      sb.write_string("\\end{quote}\n\n")
    }
    List(ordered, start, items, _) => {
      sb.write_string(
        if ordered {
          "\\begin{enumerate}\n"
        } else {
          "\\begin{itemize}\n"
        },
      )
      if ordered && start != 1 {
        sb.write_string(
          "\\setcounter{enumi}{" + (start - 1).to_string() + "}\n",
        )
      }
      for item in items {
        sb.write_string("\\item ")
        // An item's first block joins the \item line; later
        // blocks follow on their own lines.
        let mut first = true
        for ib in item {
          if !first {
            sb.write_string("\n")
          }
          first = false
          render_block_latex(ib, refs, opts, defs, sb)
        }
        // Each block ends with a blank line; the extra blank
        // lines inside an item are harmless in LaTeX.
      }
      sb.write_string(
        if ordered {
          "\\end{enumerate}\n\n"
        } else {
          "\\end{itemize}\n\n"
        },
      )
    }
    Table(headers, aligns, rows) => {
      sb.write_string("\\begin{tabular}{")
      for a in aligns {
        sb.write_string(
          match a {
            2 => "c"
            3 => "r"
            _ => "l"
          },
        )
      }
      sb.write_string("}\n")
      sb.write_string("\\hline\n")
      write_latex_table_row(headers, refs, opts, sb)
      sb.write_string("\\hline\n")
      for row in rows {
        write_latex_table_row(row, refs, opts, sb)
      }
      sb.write_string("\\hline\n")
      sb.write_string("\\end{tabular}\n\n")
    }
    DefinitionList(terms, definitions) => {
      sb.write_string("\\begin{description}\n")
      for term in terms {
        sb.write_string("\\item[")
        render_inline_latex(
          parse_inline_with_options(term, refs, opts, defs.keys().to_array()),
          refs,
          defs,
          sb,
        )
        sb.write_string("] ")
      }
      for definition in definitions {
        render_inline_latex(
          parse_inline_with_options(
            definition,
            refs,
            opts,
            defs.keys().to_array(),
          ),
          refs,
          defs,
          sb,
        )
        sb.write_string("\n")
      }
      sb.write_string("\\end{description}\n\n")
    }
  }
}

///|
/// One table row to LaTeX: cells joined with ` & `, ending
/// with ` \\`.
fn write_latex_table_row(
  cells : Array[Array[Char]],
  refs : Map[String, LinkRef],
  opts : Options,
  sb : StringBuilder,
) -> Unit {
  let mut first = true
  for cell in cells {
    if !first {
      sb.write_string(" & ")
    }
    first = false
    render_inline_latex(
      parse_inline_with_options(cell, refs, opts, []),
      refs,
      Map([]),
      sb,
    )
  }
  sb.write_string(" \\\\\n")
}

///|
/// Render inline nodes to LaTeX.
fn render_inline_latex(
  nodes : Array[Inline],
  refs : Map[String, LinkRef],
  defs : Map[String, String],
  sb : StringBuilder,
) -> Unit {
  for n in nodes {
    match n {
      Text(chars) =>
        sb.write_string(escape_latex(@internal.chars_to_string(chars)))
      Code(chars) =>
        sb.write_string(
          "\\texttt{" + escape_latex(@internal.chars_to_string(chars)) + "}",
        )
      Emph(inner) => {
        sb.write_string("\\emph{")
        render_inline_latex(inner, refs, defs, sb)
        sb.write_string("}")
      }
      Strong(inner) => {
        sb.write_string("\\textbf{")
        render_inline_latex(inner, refs, defs, sb)
        sb.write_string("}")
      }
      Link(inner, dest, _) => {
        sb.write_string("\\href{" + escape_latex(dest) + "}{")
        render_inline_latex(inner, refs, defs, sb)
        sb.write_string("}")
      }
      Image(inner, dest, _) => {
        ignore(inner)
        sb.write_string("\\includegraphics{" + escape_latex(dest) + "}")
      }
      HardBreak => sb.write_string("\\\\\n")
      SoftBreak => sb.write_string("\n")
      Html(_) => ()
      Removed => ()
      Strikethrough(inner) => {
        sb.write_string("\\sout{")
        render_inline_latex(inner, refs, defs, sb)
        sb.write_string("}")
      }
      Subscript(inner) => {
        sb.write_string("\\textsubscript{")
        render_inline_latex(inner, refs, defs, sb)
        sb.write_string("}")
      }
      Superscript(inner) => {
        sb.write_string("\\textsuperscript{")
        render_inline_latex(inner, refs, defs, sb)
        sb.write_string("}")
      }
      FootnoteRef(label) =>
        match defs.get(label) {
          Some(body) => {
            sb.write_string("\\footnote{")
            sb.write_string(escape_latex(body))
            sb.write_string("}")
          }
          None =>
            sb.write_string("\\textsuperscript{" + escape_latex(label) + "}")
        }
      MathInline(chars) =>
        sb.write_string("$" + @internal.chars_to_string(chars) + "$")
      MathDisplay(chars) =>
        sb.write_string("$$" + @internal.chars_to_string(chars) + "$$")
    }
  }
}

///|
/// Escape LaTeX-special characters in plain text: `\ & % $ #
/// _ { } ~ ^`. A backslash becomes `\textbackslash{}`; `~`
/// and `^` become their text commands.
pub fn escape_latex(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    match c {
      '\\' => sb.write_string("\\textbackslash{}")
      '&' => sb.write_string("\\&")
      '%' => sb.write_string("\\%")
      '$' => sb.write_string("\\$")
      '#' => sb.write_string("\\#")
      '_' => sb.write_string("\\_")
      '{' => sb.write_string("\\{")
      '}' => sb.write_string("\\}")
      '~' => sb.write_string("\\textasciitilde{}")
      '^' => sb.write_string("\\textasciicircum{}")
      _ => sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// Rewrite the literal `\end{verbatim}` inside a code block so
/// it cannot close the verbatim environment early.
fn escape_verbatim_end(content : String) -> String {
  let needle = "\\end{verbatim}"
  let replacement = "\\end{verb}atim}"
  let chars = content.to_array()
  let nchars = needle.to_array()
  let sb = StringBuilder()
  let mut i = 0
  while i < chars.length() {
    if i + nchars.length() <= chars.length() &&
      @internal.chars_equal(
        @internal.sub_chars(chars, i, i + nchars.length()),
        nchars,
      ) {
      sb.write_string(replacement)
      i += nchars.length()
    } else {
      sb.write_char(chars[i])
      i += 1
    }
  }
  sb.to_string()
}

// ---------------------------------------------------------------------
// Plain-text rendering
// ---------------------------------------------------------------------

///|
/// Render blocks to plain text, appending to `sb`.
fn render_blocks_text(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  sb : StringBuilder,
) -> Unit {
  for b in blocks {
    render_block_text(b, refs, opts, sb)
  }
}

///|
/// Render one block to plain text.
fn render_block_text(
  b : Block,
  refs : Map[String, LinkRef],
  opts : Options,
  sb : StringBuilder,
) -> Unit {
  match b {
    Heading(_, text) => {
      render_inline_text(
        parse_inline_with_options(text, refs, opts, []),
        refs,
        sb,
      )
      sb.write_string("\n\n")
    }
    Paragraph(text) => {
      render_inline_text(
        parse_inline_with_options(text, refs, opts, []),
        refs,
        sb,
      )
      sb.write_string("\n\n")
    }
    CodeBlock(content, _) => {
      sb.write_string(@internal.chars_to_string(content))
      if !@internal.chars_to_string(content).has_suffix("\n") {
        sb.write_string("\n")
      }
      sb.write_string("\n")
    }
    HtmlBlock(_) => ()
    MathBlock(content) =>
      sb.write_string(@internal.chars_to_string(content) + "\n\n")
    ThematicBreak => sb.write_string("---\n\n")
    BlockQuote(inner) => {
      let inner_sb = StringBuilder()
      render_blocks_text(inner, refs, opts, inner_sb)
      for line in inner_sb.to_string().split("\n") {
        if line != "" {
          sb.write_string("> " + line.to_owned() + "\n")
        }
      }
      sb.write_string("\n")
    }
    List(ordered, start, items, _) => {
      let mut n = start
      for item in items {
        let prefix = if ordered { n.to_string() + ". " } else { "- " }
        n += 1
        let item_sb = StringBuilder()
        let mut first = true
        for ib in item {
          if !first {
            item_sb.write_string("\n")
          }
          first = false
          render_block_text(ib, refs, opts, item_sb)
        }
        // The item's blocks each end with a blank line; drop
        // the trailing blank line, then indent continuation
        // lines under the marker.
        let text = item_sb.to_string().trim_end().to_owned()
        let lines = text.split("\n")
        let mut li = 0
        for line in lines {
          if li == 0 {
            sb.write_string(prefix + line.to_owned() + "\n")
          } else if line != "" {
            sb.write_string("  " + line.to_owned() + "\n")
          }
          li += 1
        }
      }
      sb.write_string("\n")
    }
    Table(headers, _, rows) => {
      write_text_table_row(headers, refs, opts, sb)
      for row in rows {
        write_text_table_row(row, refs, opts, sb)
      }
      sb.write_string("\n")
    }
    DefinitionList(terms, definitions) => {
      for term in terms {
        render_inline_text(
          parse_inline_with_options(term, refs, opts, []),
          refs,
          sb,
        )
        sb.write_string("\n")
      }
      for definition in definitions {
        sb.write_string("  ")
        render_inline_text(
          parse_inline_with_options(definition, refs, opts, []),
          refs,
          sb,
        )
        sb.write_string("\n")
      }
      sb.write_string("\n")
    }
  }
}

///|
/// One table row to plain text: cells joined with ` | `.
fn write_text_table_row(
  cells : Array[Array[Char]],
  refs : Map[String, LinkRef],
  opts : Options,
  sb : StringBuilder,
) -> Unit {
  let mut first = true
  for cell in cells {
    if !first {
      sb.write_string(" | ")
    }
    first = false
    render_inline_text(
      parse_inline_with_options(cell, refs, opts, []),
      refs,
      sb,
    )
  }
  sb.write_string("\n")
}

///|
/// Render inline nodes to plain text: markup stripped, links
/// as `text (url)` when the destination is non-empty and
/// different from the text, images as their alt text.
fn render_inline_text(
  nodes : Array[Inline],
  refs : Map[String, LinkRef],
  sb : StringBuilder,
) -> Unit {
  for n in nodes {
    match n {
      Text(chars) => sb.write_string(@internal.chars_to_string(chars))
      Code(chars) => sb.write_string(@internal.chars_to_string(chars))
      Emph(inner) => render_inline_text(inner, refs, sb)
      Strong(inner) => render_inline_text(inner, refs, sb)
      Link(inner, dest, _) => {
        let text_sb = StringBuilder()
        render_inline_text(inner, refs, text_sb)
        let text = text_sb.to_string()
        sb.write_string(text)
        if dest != "" && dest != text {
          sb.write_string(" (" + dest + ")")
        }
      }
      Image(inner, _, _) => render_inline_text(inner, refs, sb)
      HardBreak => sb.write_string("\n")
      SoftBreak => sb.write_string("\n")
      Html(_) => ()
      Removed => ()
      Strikethrough(inner) => render_inline_text(inner, refs, sb)
      Subscript(inner) => render_inline_text(inner, refs, sb)
      Superscript(inner) => render_inline_text(inner, refs, sb)
      FootnoteRef(label) => sb.write_string("[" + label + "]")
      MathInline(chars) => sb.write_string(@internal.chars_to_string(chars))
      MathDisplay(chars) => sb.write_string(@internal.chars_to_string(chars))
    }
  }
}
