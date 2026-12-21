///|
/// footnote definitions inside blockquotes.
/// `> [^a]: note` is extracted like a top-level definition
/// (quoted continuation lines included), the quote keeps
/// its shape around the extracted definition, and a
/// definition-looking line inside a fenced code block in a
/// quote stays code.

///|
test "footnote_blockquote footnote: definition inside a blockquote" {
  let out = @moonmark.render_gfm("Text[^a].\n\n> [^a]: quoted note\n")
  assert_true(out.contains("footnote-ref"))
  assert_true(out.contains("quoted note"))
  // The definition was the whole quote: no empty
  // blockquote is left behind.
  assert_true(!out.contains("<blockquote>"))
}

///|
test "footnote_blockquote footnote: quoted definition among quoted paragraphs" {
  let out = @moonmark.render_gfm(
    "Text[^a].\n\n> before\n>\n> [^a]: note\n>\n> after\n",
  )
  assert_true(out.contains("<blockquote>"))
  assert_true(out.contains("<p>before</p>"))
  assert_true(out.contains("<p>after</p>"))
  assert_true(out.contains("id=\"fn-a\""))
  // The definition line itself is gone from the quote.
  assert_true(!out.contains("[^a]:"))
}

///|
test "footnote_blockquote footnote: quoted definition does not merge paragraphs" {
  let out = @moonmark.render_gfm(
    "Text[^a].\n\n> before\n> [^a]: note\n> after\n",
  )
  assert_true(out.contains("<p>before</p>"))
  assert_true(out.contains("<p>after</p>"))
  assert_true(out.contains("id=\"fn-a\""))
}

///|
test "footnote_blockquote footnote: quoted continuation lines" {
  let out = @moonmark.render_gfm(
    "Text[^a].\n\n> [^a]: first\n>   second\n>\n>   third\n",
  )
  assert_true(out.contains("first"))
  assert_true(out.contains("second"))
  assert_true(out.contains("third"))
  assert_true(!out.contains("<blockquote>"))
}

///|
test "footnote_blockquote footnote: nested blockquote definition" {
  let out = @moonmark.render_gfm("Text[^a].\n\n> > [^a]: deep note\n")
  assert_true(out.contains("footnote-ref"))
  assert_true(out.contains("deep note"))
  assert_true(!out.contains("<blockquote>"))
}

///|
test "footnote_blockquote footnote: definition-looking line in quoted fence is code" {
  let out = @moonmark.render_gfm(
    "Text[^a].\n\n> ```\n> [^a]: not a note\n> ```\n",
  )
  assert_true(out.contains("[^a]: not a note"))
  assert_true(!out.contains("id=\"fn-a\""))
  // And a real definition after the quoted fence still
  // extracts.
  let out2 = @moonmark.render_gfm(
    "Text[^a].\n\n> ```\n> code\n> ```\n\n[^a]: real note\n",
  )
  assert_true(out2.contains("id=\"fn-a\""))
  assert_true(out2.contains("real note"))
}

///|
test "footnote_blockquote footnote: first definition still wins across containers" {
  let out = @moonmark.render_gfm(
    "Text[^a].\n\n[^a]: top note\n\n> [^a]: quoted note\n",
  )
  assert_true(out.contains("top note"))
  assert_true(!out.contains("quoted note"))
}
