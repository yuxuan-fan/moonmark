///|
/// Tests for the Markdown diff tool (diff.mbt): block-level LCS
/// alignment, report format and HTML output.

// Run `moon test` to execute.

///|
test "diff identical documents" {
  let entries = @moonmark.diff_documents("# T\n\nHello.\n", "# T\n\nHello.\n")
  let (added, removed, unchanged) = @moonmark.diff_counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 2)
  assert_eq(
    @moonmark.diff_report("# T\n\nHello.\n", "# T\n\nHello.\n"),
    "diff: 0 added, 0 removed, 2 unchanged\n  T\n  Hello.\n",
  )
}

///|
test "diff added and removed paragraphs" {
  let a = "# T\n\nKeep.\n\nOld.\n"
  let b = "# T\n\nKeep.\n\nNew.\n\nExtra.\n"
  let entries = @moonmark.diff_documents(a, b)
  let (added, removed, unchanged) = @moonmark.diff_counts(entries)
  assert_eq(added, 2)
  assert_eq(removed, 1)
  assert_eq(unchanged, 2)
  assert_eq(
    @moonmark.diff_report(a, b),
    "diff: 2 added, 1 removed, 2 unchanged\n  T\n  Keep.\n- Old.\n+ New.\n+ Extra.\n",
  )
}

///|
test "diff changed heading is removed plus added" {
  let entries = @moonmark.diff_documents("# Old\n", "# New\n")
  let (added, removed, unchanged) = @moonmark.diff_counts(entries)
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 0)
  // A heading and a paragraph with the same text do not match:
  // the kind is part of the signature.
  let mixed = @moonmark.diff_documents("# Same\n", "Same\n")
  let (ma, mr, mu) = @moonmark.diff_counts(mixed)
  assert_eq(ma, 1)
  assert_eq(mr, 1)
  assert_eq(mu, 0)
}

///|
test "diff empty document" {
  let entries = @moonmark.diff_documents("", "# T\n\nBody.\n")
  let (added, removed, unchanged) = @moonmark.diff_counts(entries)
  assert_eq(added, 2)
  assert_eq(removed, 0)
  assert_eq(unchanged, 0)
  let back = @moonmark.diff_documents("# T\n\nBody.\n", "")
  let (ba, br, bu) = @moonmark.diff_counts(back)
  assert_eq(ba, 0)
  assert_eq(br, 2)
  assert_eq(bu, 0)
}

///|
test "diff reordered blocks" {
  // LCS keeps the longest in-order match; the moved block shows
  // as removed + added, the rest stays unchanged.
  let a = "# A\n\n# B\n\n# C\n"
  let b = "# B\n\n# A\n\n# C\n"
  let (added, removed, unchanged) = @moonmark.diff_counts(
    @moonmark.diff_documents(a, b),
  )
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 2)
}

///|
test "diff list item change" {
  let a = "- one\n- two\n"
  let b = "- one\n- three\n"
  let (added, removed, unchanged) = @moonmark.diff_counts(
    @moonmark.diff_documents(a, b),
  )
  // The whole list is one block, so a changed item is one
  // removed list plus one added list.
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 0)
}

///|
test "diff html wraps added and removed blocks" {
  let html = @moonmark.diff_html("# T\n\nOld.\n", "# T\n\nNew.\n")
  assert_true(html.contains("<h1>T</h1>"))
  assert_true(html.contains("<div class=\"diff-removed\">\n<p>Old.</p>"))
  assert_true(html.contains("<div class=\"diff-added\">\n<p>New.</p>"))
  assert_true(!html.contains("diff-removed\">\n<p>New."))
}

///|
test "diff with gfm tables" {
  let a = "| a |\n| --- |\n| 1 |\n"
  let b = "| a |\n| --- |\n| 2 |\n"
  // Without GFM the table is a plain paragraph; with GFM it is
  // a table block — either way the change is removed + added.
  let (added, removed, unchanged) = @moonmark.diff_counts(
    @moonmark.diff_documents_with_options(a, b, @moonmark.gfm_options()),
  )
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 0)
}
