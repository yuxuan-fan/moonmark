///|
/// Tests for the Markdown diff tool (diff.mbt): block-level LCS
/// alignment, word-level diffing inside changed blocks,
/// per-item list diffing, report format and HTML output.

// Run `moon test` to execute.

///|
/// Count helper: (added, removed, unchanged, changed).
fn counts(entries : Array[@moonmark.DiffEntry]) -> (Int32, Int32, Int32, Int32) {
  @moonmark.diff_counts(entries)
}

///|
test "diff identical documents" {
  let entries = @moonmark.diff_documents("# T\n\nHello.\n", "# T\n\nHello.\n")
  let (added, removed, unchanged, changed) = counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 2)
  assert_eq(changed, 0)
  assert_eq(
    @moonmark.diff_report("# T\n\nHello.\n", "# T\n\nHello.\n"),
    "diff: 0 added, 0 removed, 2 unchanged, 0 changed\n  T\n  Hello.\n",
  )
}

///|
test "diff added and removed paragraphs" {
  let a = "# T\n\nKeep.\n\nOld.\n"
  let b = "# T\n\nKeep.\n\nNew.\n\nExtra.\n"
  let entries = @moonmark.diff_documents(a, b)
  let (added, removed, unchanged, changed) = counts(entries)
  // Old. -> New. is now one Changed paragraph (word diff),
  // Extra. is one Added paragraph.
  assert_eq(added, 1)
  assert_eq(removed, 0)
  assert_eq(unchanged, 2)
  assert_eq(changed, 1)
  assert_eq(
    @moonmark.diff_report(a, b),
    "diff: 1 added, 0 removed, 2 unchanged, 1 changed\n  T\n  Keep.\n~ [-Old.-] {+New.+}\n+ Extra.\n",
  )
}

///|
test "diff changed heading is one changed block" {
  let entries = @moonmark.diff_documents("# Old\n", "# New\n")
  let (added, removed, unchanged, changed) = counts(entries)
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 0)
  assert_eq(changed, 1)
  // A heading and a paragraph with the same text do not pair:
  // the kind is part of the signature, so this stays removed +
  // added.
  let mixed = @moonmark.diff_documents("# Same\n", "Same\n")
  let (ma, mr, mu, mc) = counts(mixed)
  assert_eq(ma, 1)
  assert_eq(mr, 1)
  assert_eq(mu, 0)
  assert_eq(mc, 0)
}

///|
test "diff empty document" {
  let entries = @moonmark.diff_documents("", "# T\n\nBody.\n")
  let (added, removed, unchanged, changed) = counts(entries)
  assert_eq(added, 2)
  assert_eq(removed, 0)
  assert_eq(unchanged, 0)
  assert_eq(changed, 0)
  let back = @moonmark.diff_documents("# T\n\nBody.\n", "")
  let (ba, br, bu, bc) = counts(back)
  assert_eq(ba, 0)
  assert_eq(br, 2)
  assert_eq(bu, 0)
  assert_eq(bc, 0)
}

///|
test "diff reordered blocks" {
  // LCS keeps the longest in-order match; the moved block shows
  // as removed + added, the rest stays unchanged.
  let a = "# A\n\n# B\n\n# C\n"
  let b = "# B\n\n# A\n\n# C\n"
  let (added, removed, unchanged, changed) = counts(
    @moonmark.diff_documents(a, b),
  )
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 2)
  assert_eq(changed, 0)
}

///|
test "diff list item change marks only that item" {
  let a = "- one\n- two\n"
  let b = "- one\n- three\n"
  let (added, removed, unchanged, changed) = counts(
    @moonmark.diff_documents(a, b),
  )
  // The list expands to per-item entries: "one" unchanged,
  // "two" -> "three" changed — the whole list is no longer
  // removed + added.
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 1)
  assert_eq(changed, 1)
  let entries = @moonmark.diff_documents(a, b)
  assert_eq(entries[0].tag, "li")
  assert_eq(entries[0].text, "one")
  assert_eq(entries[1].tag, "li")
  assert_eq(entries[1].text, "[-two-] {+three+}")
}

///|
test "diff list item added and removed" {
  let a = "- one\n- two\n- three\n"
  let b = "- one\n- four\n"
  let (added, removed, unchanged, changed) = counts(
    @moonmark.diff_documents(a, b),
  )
  // "one" unchanged, "two" removed outright, "three" -> "four"
  // paired as one changed item.
  assert_eq(added, 0)
  assert_eq(removed, 1)
  assert_eq(unchanged, 1)
  assert_eq(changed, 1)
}

///|
test "word diff text marks changed words only" {
  assert_eq(
    @moonmark.word_diff_text("Hello old world", "Hello new world"),
    "Hello [-old-] {+new+} world",
  )
  assert_eq(
    @moonmark.word_diff_text("same same same", "same same same"),
    "same same same",
  )
  assert_eq(@moonmark.word_diff_text("", "brand new"), "{+brand+} {+new+}")
  assert_eq(@moonmark.word_diff_text("gone now", ""), "[-gone-] [-now-]")
  // Repeated words align on the longest match, not greedily.
  assert_eq(@moonmark.word_diff_text("a b a", "a a"), "a [-b-] a")
}

///|
test "word diff html escapes and wraps changed words" {
  let html = @moonmark.word_diff_html("a <b> c", "a <d> c")
  assert_true(
    html.contains("<span class=\"diff-word-removed\">&lt;b&gt;</span>"),
  )
  assert_true(html.contains("<span class=\"diff-word-added\">&lt;d&gt;</span>"))
  assert_true(!html.contains("<b>"))
}

///|
test "diff html shows changed words in place" {
  let html = @moonmark.diff_html(
    "# T\n\nOld words here.\n", "# T\n\nNew words here.\n",
  )
  assert_true(html.contains("<h1>T</h1>"))
  assert_true(html.contains("<div class=\"diff-changed\">"))
  assert_true(html.contains("<p><span class=\"diff-word-removed\">Old</span>"))
  assert_true(html.contains("<span class=\"diff-word-added\">New</span>"))
  assert_true(html.contains("words here.</p>"))
  // No whole-paragraph delete + add any more.
  assert_true(!html.contains("diff-removed\">\n<p>Old."))
  assert_true(!html.contains("diff-added\">\n<p>New."))
}

///|
test "diff html changed heading keeps its level" {
  let html = @moonmark.diff_html("## Old title\n", "## New title\n")
  assert_true(html.contains("<div class=\"diff-changed\">"))
  assert_true(html.contains("<h2><span class=\"diff-word-removed\">Old</span>"))
  assert_true(
    html.contains("<span class=\"diff-word-added\">New</span> title</h2>"),
  )
}

///|
test "diff html changed list marks only the changed item" {
  let html = @moonmark.diff_html("- one\n- two\n", "- one\n- three\n")
  assert_true(html.contains("<div class=\"diff-changed\">"))
  assert_true(html.contains("<li>one</li>"))
  assert_true(html.contains("<span class=\"diff-word-removed\">two</span>"))
  assert_true(html.contains("<span class=\"diff-word-added\">three</span>"))
  assert_true(!html.contains("diff-removed\">\n<ul>"))
}

///|
test "diff code block change stays removed plus added" {
  // Code is not word-diffed: a changed fence is still a delete
  // + add, so a code change cannot be mistaken for prose.
  let a = "```\nold code\n```\n"
  let b = "```\nnew code\n```\n"
  let (added, removed, unchanged, changed) = counts(
    @moonmark.diff_documents(a, b),
  )
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 0)
  assert_eq(changed, 0)
}

///|
test "diff blockquote change is word-level" {
  let a = "> old quote\n"
  let b = "> new quote\n"
  let (added, removed, unchanged, changed) = counts(
    @moonmark.diff_documents(a, b),
  )
  assert_eq(added, 0)
  assert_eq(removed, 0)
  assert_eq(unchanged, 0)
  assert_eq(changed, 1)
  let html = @moonmark.diff_html(a, b)
  assert_true(html.contains("<blockquote>"))
  assert_true(html.contains("<span class=\"diff-word-added\">new</span>"))
}

///|
test "diff with gfm tables" {
  let a = "| a |\n| --- |\n| 1 |\n"
  let b = "| a |\n| --- |\n| 2 |\n"
  // Tables are not word-diffed: the change is removed + added.
  let (added, removed, unchanged, changed) = counts(
    @moonmark.diff_documents_with_options(a, b, @moonmark.gfm_options()),
  )
  assert_eq(added, 1)
  assert_eq(removed, 1)
  assert_eq(unchanged, 0)
  assert_eq(changed, 0)
}

///|
test "diff changed entry carries its tag" {
  let entries = @moonmark.diff_documents("Hello old.\n", "Hello new.\n")
  assert_eq(entries.length(), 1)
  assert_eq(entries[0].tag, "p")
  let headings = @moonmark.diff_documents("# Old\n", "# New\n")
  assert_eq(headings[0].tag, "h1")
}
