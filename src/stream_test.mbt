///|
/// Streaming / incremental rendering: feeding a document in
/// chunks split at blank lines must produce exactly the same
/// HTML as rendering the whole document at once.

///|
test "stream chunked equals whole" {
  let doc = "# Title\n\nFirst paragraph, with *emphasis*.\n\n" +
    "```moonbit\nlet x = 1\n```\n\n- one\n- two\n\n> a quote\n\n| a | b |\n| --- | --- |\n| 1 | 2 |\n\nLast paragraph.\n"
  let whole = @moonmark.render(doc)
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(
    s, "# Title\n\nFirst paragraph, with *emphasis*.\n\n",
  )
  let out2 = @moonmark.stream_feed(
    s, "```moonbit\nlet x = 1\n```\n\n- one\n- two\n\n",
  )
  let out3 = @moonmark.stream_feed(
    s, "> a quote\n\n| a | b |\n| --- | --- |\n| 1 | 2 |\n\n",
  )
  let out4 = @moonmark.stream_feed(s, "Last paragraph.\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(out1 + out2 + out3 + out4 + rest, whole)
  // The heading flushed on the first feed already.
  assert_true(out1.contains("<h1>Title</h1>"))
  assert_true(out1.contains("<p>First paragraph, with <em>emphasis</em>.</p>"))
  // The list only flushed once the quote after it proved it ended.
  assert_true((out2 + out3).contains("<ul>"))
  assert_true(@moonmark.stream_pending(s) == "")
}

///|
test "stream holds a loose list until it ends" {
  let doc = "- a\n\n- b\n\n- c\n"
  let whole = @moonmark.render(doc)
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  // Each feed on its own looks complete, but `- a\n\n- b` is a
  // single loose list, so nothing may flush yet.
  assert_eq(@moonmark.stream_feed(s, "- a\n\n"), "")
  assert_eq(@moonmark.stream_feed(s, "- b\n\n"), "")
  assert_eq(@moonmark.stream_feed(s, "- c\n"), "")
  let rest = @moonmark.stream_finish(s)
  assert_eq(rest, whole)
}

///|
test "stream holds text before a forward link reference" {
  let doc = "[a][x]\n\n[x]: /url\n"
  let whole = @moonmark.render(doc)
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  // The first chunk alone would render the link as literal text;
  // the definition in the second chunk changes it, so the first
  // feed must not flush.
  assert_eq(@moonmark.stream_feed(s, "[a][x]\n\n"), "")
  assert_eq(@moonmark.stream_feed(s, "[x]: /url\n"), "")
  assert_eq(@moonmark.stream_finish(s), whole)
}

///|
test "stream splits a fenced block across chunks" {
  let doc = "```\ncode\n```\n\n# After\n"
  let whole = @moonmark.render(doc)
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  // No blank line in the first chunk, and the fence is unclosed:
  // nothing flushes.
  assert_eq(@moonmark.stream_feed(s, "```\ncode\n```\n"), "")
  let out = @moonmark.stream_feed(s, "\n# After\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(out + rest, whole)
  assert_true(out.contains("<pre><code>code\n</code></pre>"))
}

///|
test "stream mid-paragraph chunk boundary" {
  let doc = "# T\n\nFirst para continues\n\nSecond para\n"
  let whole = @moonmark.render(doc)
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  let out1 = @moonmark.stream_feed(s, "# T\n\nFirst para")
  assert_eq(out1, "<h1>T</h1>\n")
  let out = @moonmark.stream_feed(s, " continues\n\nSecond para\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(out1 + out + rest, whole)
  assert_true(out.contains("<p>First para continues</p>"))
}

///|
test "stream empty input and empty chunks" {
  let s = @moonmark.stream_new(@moonmark.commonmark_options())
  assert_eq(@moonmark.stream_feed(s, ""), "")
  assert_eq(@moonmark.stream_feed(s, "\n\n"), "")
  assert_eq(@moonmark.stream_finish(s), "")
  assert_eq(@moonmark.stream_pending(s), "")
}

///|
test "stream gfm chunks equal whole" {
  let doc = "# T\n\n| a |\n| --- |\n| 1 |\n\n~~gone~~ and www.example.com\n\n- [x] done\n- [ ] todo\n"
  let whole = @moonmark.render_gfm(doc)
  let s = @moonmark.stream_new_gfm()
  let a = @moonmark.stream_feed(s, "# T\n\n| a |\n| --- |\n| 1 |\n\n")
  let b = @moonmark.stream_feed(s, "~~gone~~ and www.example.com\n\n")
  let c = @moonmark.stream_feed(s, "- [x] done\n- [ ] todo\n")
  let rest = @moonmark.stream_finish(s)
  assert_eq(a + b + c + rest, whole)
}
