///|
/// Tests for the LaTeX and plain-text exporters (export.mbt):
/// headings, emphasis, links, lists, tables, code blocks,
/// escaping, footnotes and the plain-text fallbacks.

// Run `moon test` to execute.

///|
test "latex headings and emphasis" {
  let out = @moonmark.to_latex("# Title\n\nHello *world* and **MoonBit**.\n")
  assert_eq(
    out, "\\section{Title}\n\nHello \\emph{world} and \\textbf{MoonBit}.\n\n",
  )
  let out2 = @moonmark.to_latex("## Sub\n\n### Deep\n\n#### Para\n")
  assert_true(out2.contains("\\subsection{Sub}"))
  assert_true(out2.contains("\\subsubsection{Deep}"))
  assert_true(out2.contains("\\paragraph{Para}"))
}

///|
test "latex escapes special characters" {
  // No emphasis markers here: `_under_` would parse as emphasis,
  // so the underscore case is covered by the `{brace}` / `#tag`
  // text instead.
  let out = @moonmark.to_latex(
    "100% sure & $5 #tag under {brace} ~tilde^ caret \\ back\n",
  )
  assert_true(
    out.contains(
      "100\\% sure \\& \\$5 \\#tag under \\{brace\\} \\textasciitilde{}tilde\\textasciicircum{} caret \\textbackslash{} back",
    ),
  )
  // An underscore in plain text (not emphasis) is escaped.
  let out2 = @moonmark.to_latex("snake_case name\n")
  assert_true(out2.contains("snake\\_case name"))
}

///|
test "latex links images and code" {
  let out = @moonmark.to_latex(
    "See [MoonBit](https://moonbitlang.com) and ![alt](pic.png).\n\n`code` here.\n",
  )
  assert_true(out.contains("\\href{https://moonbitlang.com}{MoonBit}"))
  assert_true(out.contains("\\includegraphics{pic.png}"))
  assert_true(out.contains("\\texttt{code}"))
}

///|
test "latex lists ordered and nested" {
  let out = @moonmark.to_latex("- one\n- two\n\n1. first\n2. second\n")
  assert_true(out.contains("\\begin{itemize}"))
  assert_true(out.contains("\\item one"))
  assert_true(out.contains("\\item two"))
  assert_true(out.contains("\\begin{enumerate}"))
  assert_true(out.contains("\\item first"))
  assert_true(out.contains("\\end{enumerate}"))
  // Ordered lists starting above 1 keep their number.
  let out2 = @moonmark.to_latex("3. third\n4. fourth\n")
  assert_true(out2.contains("\\setcounter{enumi}{2}"))
}

///|
test "latex table and quote and rule" {
  let out = @moonmark.to_latex(
    "| a | b |\n| --- | ---: |\n| 1 | 2 |\n\n> quoted\n\n---\n",
  )
  assert_true(out.contains("\\begin{tabular}{lr}"))
  assert_true(out.contains("a & b \\\\"))
  assert_true(out.contains("1 & 2 \\\\"))
  assert_true(out.contains("\\hline"))
  assert_true(out.contains("\\begin{quote}"))
  assert_true(out.contains("\\hrule"))
}

///|
test "latex code block verbatim and end marker" {
  let out = @moonmark.to_latex("```\nlet x = 1\n```\n")
  assert_true(out.contains("\\begin{verbatim}\nlet x = 1\n\\end{verbatim}"))
  // A literal \end{verbatim} inside the code cannot close the
  // environment: it is rewritten, not emitted raw.
  let out2 = @moonmark.to_latex("```\n\\end{verbatim}\n```\n")
  assert_true(out2.contains("\\end{verb}atim}"))
  assert_true(!out2.contains("\\end{verbatim}\n\\end{verbatim}"))
}

///|
test "latex strikethrough and footnote" {
  let out = @moonmark.to_latex("~~old~~ new.\n")
  assert_true(out.contains("\\sout{old}"))
  let out2 = @moonmark.to_latex("A note[^1].\n\n[^1]: The note body.\n")
  // The body ends with its own period; the sentence's period
  // follows the footnote: `...body.}.`
  assert_true(out2.contains("A note\\footnote{The note body.}."))
}

///|
test "latex drops raw html" {
  let out = @moonmark.to_latex("<div>raw</div>\n\nText <b>bold</b>.\n")
  assert_true(out.contains("% [raw HTML omitted]"))
  assert_true(!out.contains("<div>"))
  assert_true(out.contains("Text bold."))
}

///|
test "plain text strips markup" {
  let out = @moonmark.to_plain_text(
    "# Title\n\nHello *world* and **MoonBit**, see [site](https://example.com).\n",
  )
  assert_eq(
    out, "Title\n\nHello world and MoonBit, see site (https://example.com).\n\n",
  )
}

///|
test "plain text lists quotes tables and code" {
  let out = @moonmark.to_plain_text(
    "- one\n- two\n\n1. first\n\n> quoted line\n\n| a | b |\n| --- | --- |\n| 1 | 2 |\n\n```\ncode here\n```\n",
  )
  assert_true(out.contains("- one\n- two\n"))
  assert_true(out.contains("1. first\n"))
  assert_true(out.contains("> quoted line\n"))
  assert_true(out.contains("a | b\n1 | 2\n"))
  assert_true(out.contains("code here\n"))
}

///|
test "export empty and plain documents" {
  assert_eq(@moonmark.to_latex(""), "")
  assert_eq(@moonmark.to_plain_text(""), "")
  assert_eq(@moonmark.to_latex("Just text.\n"), "Just text.\n\n")
  assert_eq(@moonmark.to_plain_text("Just text.\n"), "Just text.\n\n")
}

///|
test "latex nested emphasis and code" {
  let out = @moonmark.to_latex("***bold italic*** and `code`.\n")
  // ***...*** parses as emphasis around strong.
  assert_true(out.contains("\\emph{\\textbf{bold italic}}"))
  assert_true(out.contains("\\texttt{code}"))
}

///|
test "latex heading levels map to section commands" {
  let out = @moonmark.to_latex("# H1\n\n## H2\n\n### H3\n\n#### H4\n")
  assert_true(out.contains("\\section{H1}"))
  assert_true(out.contains("\\subsection{H2}"))
  assert_true(out.contains("\\subsubsection{H3}"))
  assert_true(out.contains("\\paragraph{H4}"))
}

///|
test "plain text drops footnote definitions" {
  // Honest limit, pinned: with GFM on, plain text extracts
  // (and drops) the footnote definition and leaves the
  // reference as literal text. LaTeX inlines the body as
  // \footnote{...} instead; CommonMark-options plain text
  // (no footnote extraction) keeps both lines literally.
  let out = @moonmark.to_plain_text("Text[^1].\n\n[^1]: The note.\n")
  assert_eq(out, "Text[^1].\n\n")
  let plain = @moonmark.to_plain_text_with_options(
    "Text[^1].\n\n[^1]: The note.\n",
    @moonmark.commonmark_options(),
  )
  assert_eq(plain, "Text[^1].\n\n[^1]: The note.\n\n")
}
