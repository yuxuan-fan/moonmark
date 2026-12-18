///|
/// Round 149: editor application wiring — editor_state_json
/// combines analysis, outline and lint for the online editor;
/// LaTeX export is the same to_latex the CLI uses.

///|
test "editor state: words, outline and clean lint" {
  let json = @moonmark.editor_state_json(
    "# Title\n\nHello world.\n\n## Part\n\nText.\n",
  )
  assert_true(json.contains("\"words\":"))
  assert_true(json.contains("\"reading_minutes\":1"))
  assert_true(
    json.contains("\"level\":1,\"text\":\"Title\",\"anchor\":\"title\""),
  )
  assert_true(
    json.contains("\"level\":2,\"text\":\"Part\",\"anchor\":\"part\""),
  )
  assert_true(json.contains("\"lint\":[]"))
}

///|
test "editor state: lint warnings carry line and rule" {
  let json = @moonmark.editor_state_json("# A\n\n[empty]()\n\n### Jump\n")
  assert_true(json.contains("\"rule\":\"empty-link\""))
  assert_true(json.contains("\"rule\":\"heading-jump\""))
  assert_true(json.contains("\"line\":3"))
}

///|
test "editor state: empty document" {
  let json = @moonmark.editor_state_json("")
  assert_true(json.contains("\"words\":0"))
  assert_true(json.contains("\"reading_minutes\":0"))
  assert_true(json.contains("\"outline\":[]"))
}

///|
test "editor latex export wiring" {
  let tex = @moonmark.to_latex("# Hi\n\nSome *text* and **bold**.\n")
  assert_true(tex.contains("\\section{Hi}"))
  assert_true(tex.contains("\\emph{text}"))
  assert_true(tex.contains("\\textbf{bold}"))
}
