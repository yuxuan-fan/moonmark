///|
/// Tests for the AST debug dump (`debug_ast` in ast.mbt): the
/// indented text form the playground's live AST view shows. Each
/// test pins the exact dump of one construct; the dump is a
/// debugging aid, so the assertions lock its current shape.

// Run `moon test` to execute.

///|
test "ast debug heading and paragraph with emphasis" {
  assert_eq(
    @moonmark.debug_ast(
      "# Hi\n\nHello *world*.\n",
      @moonmark.commonmark_options(),
    ),
    "Document\n" +
    "  Heading(1)\n" +
    "    Text(\"Hi\")\n" +
    "  Paragraph\n" +
    "    Text(\"Hello \")\n" +
    "    Emph\n" +
    "      Text(\"world\")\n" +
    "    Text(\".\")\n",
  )
}

///|
test "ast debug empty input" {
  assert_eq(
    @moonmark.debug_ast("", @moonmark.commonmark_options()),
    "Document\n",
  )
}

///|
test "ast debug code block and thematic break" {
  assert_eq(
    @moonmark.debug_ast(
      "```moonbit\nfn main {\n  println(\"hi\")\n}\n```\n\n---\n",
      @moonmark.commonmark_options(),
    ),
    "Document\n" +
    "  CodeBlock(info=\"moonbit\")\n" +
    "    \"fn main {\\n  println(\\\"hi\\\")\\n}\\n\"\n" +
    "  ThematicBreak\n",
  )
}

///|
test "ast debug nested list and blockquote" {
  assert_eq(
    @moonmark.debug_ast(
      "- a\n  - b\n\n> quoted\n",
      @moonmark.commonmark_options(),
    ),
    "Document\n" +
    "  List(ordered=false, loose=false)\n" +
    "    Item\n" +
    "      Paragraph\n" +
    "        Text(\"a\")\n" +
    "      List(ordered=false, loose=false)\n" +
    "        Item\n" +
    "          Paragraph\n" +
    "            Text(\"b\")\n" +
    "  BlockQuote\n" +
    "    Paragraph\n" +
    "      Text(\"quoted\")\n",
  )
}

///|
test "ast debug gfm table and strikethrough" {
  assert_eq(
    @moonmark.debug_ast(
      "| a | b |\n| --- | ---: |\n| 1 | ~~gone~~ |\n",
      @moonmark.gfm_options(),
    ),
    "Document\n" +
    "  Table(cols=2, rows=1)\n" +
    "    Header\n" +
    "      Cell(align=0)\n" +
    "        Text(\"a\")\n" +
    "      Cell(align=3)\n" +
    "        Text(\"b\")\n" +
    "    Row\n" +
    "      Cell\n" +
    "        Text(\"1\")\n" +
    "      Cell\n" +
    "        Strikethrough\n" +
    "          Text(\"gone\")\n",
  )
}

///|
test "ast debug footnote reference" {
  assert_eq(
    @moonmark.debug_ast(
      "Text[^1].\n\n[^1]: The note.\n",
      @moonmark.gfm_options(),
    ),
    "Document\n" +
    "  Paragraph\n" +
    "    Text(\"Text\")\n" +
    "    FootnoteRef(\"1\")\n" +
    "    Text(\".\")\n",
  )
}

///|
test "ast debug link and image" {
  assert_eq(
    @moonmark.debug_ast(
      "[label](https://example.com \"title\") ![alt](pic.png)\n",
      @moonmark.commonmark_options(),
    ),
    "Document\n" +
    "  Paragraph\n" +
    "    Link(dest=\"https://example.com\", title=\"title\")\n" +
    "      Text(\"label\")\n" +
    "    Text(\" \")\n" +
    "    Image(dest=\"pic.png\", title=\"\")\n" +
    "      Text(\"alt\")\n",
  )
}
