///|
/// Blackbox tests for the Markdown linter (`lint.mbt`).

// Run `moon test` to execute.

///|
test "lint empty and malformed links" {
  let issues = @moonmark.lint("[a]() and [b]( )\n")
  assert_eq(issues.length(), 2)
  assert_eq(issues[0].rule, "empty-link")
  assert_eq(issues[0].line, 1)
  assert_eq(issues[1].rule, "empty-link")
  // An unquoted space in the destination is malformed.
  let bad = @moonmark.lint("[a](foo bar)\n")
  assert_eq(bad.length(), 1)
  assert_eq(bad[0].rule, "malformed-link")
  assert_true(bad[0].message.contains("unquoted space"))
  // A title after the destination is fine, and so is an
  // angle-bracket destination with a space inside.
  assert_eq(@moonmark.lint("[a](foo \"Title\")\n").length(), 0)
  assert_eq(@moonmark.lint("[a](<foo bar>)\n").length(), 0)
  assert_eq(@moonmark.lint("[a](foo 'Title')\n").length(), 0)
  // An image with an empty destination is flagged too.
  let img = @moonmark.lint("![alt]()\n")
  assert_eq(img.length(), 1)
  assert_eq(img[0].rule, "empty-link")
  // Unclosed destinations.
  let open = @moonmark.lint("[a](foo\n")
  assert_eq(open.length(), 1)
  assert_eq(open[0].rule, "malformed-link")
  let open_angle = @moonmark.lint("[a](<foo)\n")
  assert_eq(open_angle.length(), 1)
  assert_eq(open_angle[0].rule, "malformed-link")
  // A normal link is clean.
  assert_eq(
    @moonmark.lint("[a](https://example.com) and ![b](x.png)\n").length(),
    0,
  )
}

///|
test "lint undefined references" {
  let missing = @moonmark.lint("[a][missing]\n")
  assert_eq(missing.length(), 1)
  assert_eq(missing[0].rule, "undefined-ref")
  assert_true(missing[0].message.contains("missing"))
  // A collapsed reference with no definition.
  assert_eq(@moonmark.lint("[a][]\n").length(), 1)
  // A defined reference is fine; labels match case-insensitively.
  assert_eq(@moonmark.lint("[a][ok]\n\n[ok]: /url\n").length(), 0)
  assert_eq(@moonmark.lint("[a][OK]\n\n[ok]: /url\n").length(), 0)
  // A bare shortcut reference is deliberately not flagged:
  // ordinary bracketed prose would be a false positive.
  assert_eq(@moonmark.lint("[see note]\n").length(), 0)
  // A defined shortcut used as a full reference is fine.
  assert_eq(@moonmark.lint("[a][a]\n\n[a]: /url\n").length(), 0)
}

///|
test "lint undefined footnotes" {
  let missing = @moonmark.lint("See[^1].\n")
  assert_eq(missing.length(), 1)
  assert_eq(missing[0].rule, "undefined-footnote")
  assert_eq(missing[0].line, 1)
  assert_eq(@moonmark.lint("See[^1].\n\n[^1]: The note.\n").length(), 0)
  // With footnotes off, `[^1]` is not a footnote reference.
  assert_eq(
    @moonmark.lint_with_options("See[^1].\n", @moonmark.commonmark_options()).length(),
    0,
  )
}

///|
test "lint heading jumps" {
  let jump = @moonmark.lint("# A\n### C\n")
  assert_eq(jump.length(), 1)
  assert_eq(jump[0].rule, "heading-jump")
  assert_eq(jump[0].line, 2)
  assert_true(jump[0].message.contains("H1 to H3"))
  // Step-by-step descent is fine.
  assert_eq(@moonmark.lint("# A\n## B\n### C\n").length(), 0)
  // The first heading may be any level.
  assert_eq(@moonmark.lint("### First\n").length(), 0)
  // A jump of more than one level is flagged wherever it happens.
  let jump2 = @moonmark.lint("## B\n# A\n### C\n")
  assert_eq(jump2.length(), 1)
  assert_eq(jump2[0].line, 3)
  assert_true(jump2[0].message.contains("H1 to H3"))
  // Going back up a level is not a jump.
  assert_eq(@moonmark.lint("# A\n## B\n# C\n").length(), 0)
}

///|
test "lint unclosed code fence" {
  let open = @moonmark.lint("text\n\n```moonbit\nlet x = 1\n")
  assert_eq(open.length(), 1)
  assert_eq(open[0].rule, "unclosed-code-fence")
  assert_eq(open[0].line, 3)
  // A tilde fence is tracked too.
  let tilde = @moonmark.lint("~~~\ncode\n")
  assert_eq(tilde.length(), 1)
  assert_eq(tilde[0].line, 1)
  // Closed fences are fine, including a longer closing run.
  assert_eq(@moonmark.lint("```\ncode\n```\n").length(), 0)
  assert_eq(@moonmark.lint("```\ncode\n````\n").length(), 0)
  // A fence inside a fence does not close the outer one early.
  assert_eq(@moonmark.lint("````\n```\ncode\n````\n").length(), 0)
}

///|
test "lint table columns" {
  let bad = @moonmark.lint("| a | b |\n| --- | --- |\n| 1 |\n| 1 | 2 | 3 |\n")
  assert_eq(bad.length(), 2)
  assert_eq(bad[0].rule, "table-columns")
  assert_eq(bad[0].line, 3)
  assert_eq(bad[1].line, 4)
  assert_true(bad[0].message.contains("1 cell(s)"))
  assert_true(bad[1].message.contains("3 cell(s)"))
  // Matching rows are clean.
  assert_eq(@moonmark.lint("| a | b |\n| --- | --- |\n| 1 | 2 |\n").length(), 0)
  // With tables off, no table checks run.
  assert_eq(
    @moonmark.lint_with_options(
      "| a | b |\n| --- | --- |\n| 1 |\n",
      @moonmark.commonmark_options(),
    ).length(),
    0,
  )
}

///|
test "lint ignores code" {
  // Link-looking text inside a fenced block is not linted.
  assert_eq(@moonmark.lint("```\n[a]()\n# H\n```\n").length(), 0)
  // ... nor inside inline code spans.
  assert_eq(@moonmark.lint("`[a]()` and `[b](x y)`\n").length(), 0)
  // A heading inside a fence does not count for jumps, but the
  // heading after the fence still does.
  let jump = @moonmark.lint("# A\n\n```\n### not a heading\n```\n\n### C\n")
  assert_eq(jump.length(), 1)
  assert_eq(jump[0].line, 7)
  // An unclosed fence swallows the rest of the document (and is
  // itself reported once).
  let swallowed = @moonmark.lint("# A\n\n```\n### C\n[a]()\n")
  assert_eq(swallowed.length(), 1)
  assert_eq(swallowed[0].rule, "unclosed-code-fence")
}

///|
test "lint report format" {
  assert_eq(
    @moonmark.lint_report("# Clean\n\nNo problems here.\n"),
    "moonmark lint: no issues found\n",
  )
  let report = @moonmark.lint_report("# A\n### C\n\n[a]()\n")
  assert_true(report.has_prefix("moonmark lint: 2 issue(s)\n"))
  assert_true(report.contains("line 2 [heading-jump]"))
  assert_true(report.contains("line 4 [empty-link]"))
  // Issues come out in document order even when the
  // unclosed-fence issue is only known at the end of the scan.
  let report2 = @moonmark.lint_report("```\n[a]()\n")
  assert_true(report2.contains("line 1 [unclosed-code-fence]"))
}

///|
test "lint counts and ordering" {
  // Issues come out in document order, with the unclosed-fence
  // issue (only known at the end of the scan) sorted by line.
  let issues = @moonmark.lint("[a]()\n# H\n### J\n\n```\n")
  assert_eq(issues.length(), 3)
  assert_eq(issues[0].line, 1)
  assert_eq(issues[0].rule, "empty-link")
  assert_eq(issues[1].line, 3)
  assert_eq(issues[1].rule, "heading-jump")
  assert_eq(issues[2].line, 5)
  assert_eq(issues[2].rule, "unclosed-code-fence")
  // Empty input is clean.
  assert_eq(@moonmark.lint("").length(), 0)
  assert_eq(@moonmark.lint("\n\n").length(), 0)
}
