///|
/// Blackbox tests for document analysis (`analyze_document`,
/// `analyze_report`, `analyze_report_json`). Word counts are
/// pinned exactly, including the CJK rule (one character = one
/// word) and the rule that list markers and link URLs are not
/// words.

// Run `moon test` to execute.

///|
test "analyze basic counts" {
  let a = @moonmark.analyze_document(
    "# Title\n\nHello world, this is a test.\n",
  )
  assert_eq(a.words, 7)
  assert_eq(a.chars, 28)
  assert_eq(a.reading_minutes, 1)
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 0)
  assert_eq(a.paragraphs, 1)
  assert_eq(a.links, 0)
  assert_eq(a.images, 0)
  assert_eq(a.code_blocks, 0)
  assert_eq(a.issues.length(), 0)
}

///|
test "analyze empty document" {
  let a = @moonmark.analyze_document("")
  assert_eq(a.words, 0)
  assert_eq(a.chars, 0)
  assert_eq(a.reading_minutes, 0)
  assert_eq(a.headings, 0)
  assert_eq(a.paragraphs, 0)
  assert_eq(a.issues.length(), 0)
}

///|
test "analyze chinese words" {
  // Four CJK characters count as four words.
  let a = @moonmark.analyze_document("你好世界")
  assert_eq(a.words, 4)
  assert_eq(a.chars, 4)
  assert_eq(a.reading_minutes, 1)
}

///|
test "analyze mixed chinese and english" {
  let a = @moonmark.analyze_document("Hello 你好")
  assert_eq(a.words, 3)
  assert_eq(a.chars, 7)
}

///|
test "analyze long chinese paragraph" {
  // 250 CJK characters -> 2 minutes at 200 words/minute.
  let sb = StringBuilder()
  let mut i = 0
  while i < 250 {
    sb.write_string("中")
    i += 1
  }
  let a = @moonmark.analyze_document(sb.to_string())
  assert_eq(a.words, 250)
  assert_eq(a.reading_minutes, 2)
}

///|
test "analyze reading time rounds up" {
  // 201 words -> 2 minutes.
  let sb = StringBuilder()
  let mut i = 0
  while i < 201 {
    sb.write_string("word ")
    i += 1
  }
  let a = @moonmark.analyze_document(sb.to_string())
  assert_eq(a.words, 201)
  assert_eq(a.reading_minutes, 2)
}

///|
test "analyze exactly 200 words is one minute" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 200 {
    sb.write_string("word ")
    i += 1
  }
  let a = @moonmark.analyze_document(sb.to_string())
  assert_eq(a.words, 200)
  assert_eq(a.reading_minutes, 1)
}

///|
test "analyze list markers are not words" {
  let a = @moonmark.analyze_document("- one\n- two\n")
  assert_eq(a.words, 2)
  assert_eq(a.list_items, 2)
  // Each list item holds its own paragraph block.
  assert_eq(a.paragraphs, 2)
}

///|
test "analyze link urls are not words" {
  let a = @moonmark.analyze_document(
    "[x](https://example.com) and ![alt](img.png)",
  )
  assert_eq(a.words, 3)
  assert_eq(a.links, 1)
  assert_eq(a.images, 1)
}

///|
test "analyze code block words" {
  let a = @moonmark.analyze_document("```\nhello world\n```")
  assert_eq(a.words, 2)
  assert_eq(a.code_blocks, 1)
}

///|
test "analyze table words" {
  let a = @moonmark.analyze_document("| a | b |\n| --- | --- |\n| 1 | 2 |\n")
  assert_eq(a.words, 4)
  assert_eq(a.tables, 1)
}

///|
test "analyze headings in code blocks are not headings" {
  let a = @moonmark.analyze_document("```\n# Not a heading\n```\n\n# Real\n")
  assert_eq(a.headings, 1)
  assert_eq(a.h1, 1)
}

///|
test "analyze heading levels" {
  let a = @moonmark.analyze_document("# A\n\n## B\n\n### C\n\n## D\n")
  assert_eq(a.headings, 4)
  assert_eq(a.h1, 1)
  assert_eq(a.h2, 2)
  assert_eq(a.h3, 1)
  assert_eq(a.h4, 0)
  assert_eq(a.issues.length(), 0)
}

///|
test "analyze skipped heading level is an issue" {
  let a = @moonmark.analyze_document("# A\n\n### C\n")
  assert_eq(a.issues.length(), 1)
  assert_eq(a.issues[0], "标题跳级：第 1 级后直接出现第 3 级")
}

///|
test "analyze multiple h1 is an issue" {
  let a = @moonmark.analyze_document("# A\n\n# B\n")
  assert_eq(a.issues.length(), 1)
  assert_eq(
    a.issues[0],
    "多个一级标题（2 个），建议只保留一个",
  )
}

///|
test "analyze first heading not h1 is an issue" {
  let a = @moonmark.analyze_document("## A\n")
  assert_eq(a.issues.length(), 1)
  assert_eq(a.issues[0], "第一个标题不是一级标题")
}

///|
test "analyze paragraphs inside quotes and lists" {
  let a = @moonmark.analyze_document("> one two\n\n- three\n")
  // One paragraph in the quote, one in the list item.
  assert_eq(a.paragraphs, 2)
  assert_eq(a.words, 3)
}

///|
test "analyze report text" {
  let a = @moonmark.analyze_document("# Title\n\nHello world.\n")
  let report = @moonmark.analyze_report(a)
  assert_true(report.contains("字数：3"))
  assert_true(report.contains("预计阅读时长：1 分钟"))
  assert_true(report.contains("标题：1 个"))
  assert_true(report.contains("标题结构：无问题"))
}

///|
test "analyze report lists issues" {
  let a = @moonmark.analyze_document("# A\n\n### C\n")
  let report = @moonmark.analyze_report(a)
  assert_true(report.contains("标题结构问题："))
  assert_true(report.contains("标题跳级"))
}

///|
test "analyze report json" {
  let a = @moonmark.analyze_document("# Title\n\nHello world.\n")
  let json = @moonmark.analyze_report_json(a)
  assert_true(json.contains("\"words\":3"))
  assert_true(json.contains("\"reading_minutes\":1"))
  assert_true(json.contains("\"h1\":1"))
  assert_true(json.contains("\"issues\":[]"))
  let b = @moonmark.analyze_document("# A\n\n### C\n")
  let json2 = @moonmark.analyze_report_json(b)
  assert_true(json2.contains("\"issues\":[\"标题跳级"))
}
