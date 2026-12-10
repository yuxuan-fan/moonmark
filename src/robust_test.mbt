///|
/// Robustness / boundary tests: empty input, very long lines,
/// deep nesting, malformed markup, unusual Unicode, and
/// determinism. None of these may panic or loop forever.

// Run `moon test` to execute.

///|
test "robust empty and whitespace input" {
  assert_eq(@moonmark.render(""), "")
  assert_eq(@moonmark.render("   \n\n\t\n"), "")
  assert_eq(@moonmark.render_gfm(""), "")
  assert_eq(@moonmark.render_gfm("\n\n\n"), "")
  assert_eq(@moonmark.render_chat(""), "")
}

///|
test "robust very long line" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 10000 {
    sb.write_char('a')
    i += 1
  }
  let long = sb.to_string()
  let html = @moonmark.render(long + "\n")
  assert_true(html.has_prefix("<p>"))
  assert_true(html.contains(long))
  // Same input under GFM must also complete.
  let html2 = @moonmark.render_gfm(long + "\n")
  assert_eq(html, html2)
}

///|
test "robust deeply nested block quotes" {
  // 40 levels of nesting: the parser recurses per level, so this
  // exercises the recursion depth without risking a stack overflow.
  let mut md = "deep\n"
  let mut level = 0
  while level < 40 {
    md = "> " + md
    level += 1
  }
  let html = @moonmark.render(md)
  assert_true(html.contains("deep"))
  assert_true(html.contains("<blockquote>"))
  let html2 = @moonmark.render(html)
  // Rendering already-rendered HTML is a no-op in the sense that
  // it must not crash and must escape nothing unexpectedly.
  assert_true(html2.length() > 0)
}

///|
test "robust unclosed constructs" {
  assert_eq(
    @moonmark.render("```moonbit\nlet x = 1\n"),
    "<pre><code class=\"language-moonbit\">let x = 1\n</code></pre>\n",
  )
  // No closing delimiter: the asterisk stays literal.
  assert_eq(@moonmark.render("*unclosed"), "<p>*unclosed</p>\n")
  assert_eq(@moonmark.render("[unclosed"), "<p>[unclosed</p>\n")
  assert_eq(@moonmark.render("a [b](c"), "<p>a [b](c</p>\n")
  assert_eq(@moonmark.render("~~x"), "<p>~~x</p>\n")
  assert_eq(@moonmark.render_gfm("~~x"), "<p>~~x</p>\n")
  // A table delimiter with no header renders as a paragraph.
  assert_eq(@moonmark.render_gfm("| --- | --- |\n"), "<p>| --- | --- |</p>\n")
}

///|
test "robust malformed html passes through" {
  assert_eq(@moonmark.render("<div><span>unclosed\n"), "<div><span>unclosed\n")
  // `<a>` is an inline tag, so it stays inside a paragraph;
  // `<div>` is block-level and passes through as an HTML block.
  assert_eq(
    @moonmark.render("<a href=\"x\">text\n"),
    "<p><a href=\"x\">text</p>\n",
  )
  // ...but chat rendering must escape inline HTML and drop
  // HTML blocks entirely.
  assert_true(@moonmark.render_chat("hi <b>there</b>").contains("&lt;b&gt;"))
  assert_eq(@moonmark.render_chat("<div>hi</div>\n"), "")
}

///|
test "robust unicode and emoji" {
  let html = @moonmark.render(
    "# 你好世界 🌏\n\n中文 *强调* 表情 😀😃\n",
  )
  assert_true(html.contains("你好世界"))
  assert_true(html.contains("🌏"))
  assert_true(html.contains("<em>强调</em>"))
  assert_true(html.contains("😀"))
  let html2 = @moonmark.render_gfm(
    "| 姓名 | 分数 |\n| --- | ---: |\n| 小明 | 100 |\n",
  )
  assert_true(html2.contains("小明"))
  assert_true(html2.contains("100"))
}

///|
test "robust determinism" {
  let md = "# Title\n\nSome *text* with [a link](https://example.com) and `code`.\n\n- one\n- two\n\n> quote\n"
  let a = @moonmark.render(md)
  let b = @moonmark.render(md)
  assert_eq(a, b)
  let c = @moonmark.render_gfm(md + "\n| x | y |\n| --- | --- |\n| 1 | 2 |\n")
  let d = @moonmark.render_gfm(md + "\n| x | y |\n| --- | --- |\n| 1 | 2 |\n")
  assert_eq(c, d)
}

///|
test "robust table row cell mismatch" {
  // Fewer cells than the header: missing cells are padded empty.
  // More cells than the header: extra cells are dropped.
  let html = @moonmark.render_gfm(
    "| a | b | c |\n| --- | --- | --- |\n| 1 |\n| 2 | 3 | 4 | 5 |\n",
  )
  assert_true(html.contains("<td>1</td>"))
  assert_true(html.contains("<td></td>"))
  assert_true(html.contains("<td>4</td>"))
  assert_true(!html.contains("<td>5</td>"))
}

///|
test "robust many links and refs" {
  let sb = StringBuilder()
  let mut i = 0
  while i < 200 {
    sb.write_string(
      "[link" + i.to_string() + "](https://example.com/" + i.to_string() + ") ",
    )
    i += 1
  }
  let html = @moonmark.render(sb.to_string())
  assert_true(html.contains("link199"))
  assert_true(html.contains("https://example.com/199"))
}

///|
test "robust deeply nested lists" {
  // 20 levels of nested lists must complete and render.
  let mut md = "- level 0\n"
  let mut level = 1
  while level < 20 {
    let mut spaces = ""
    let mut s = 0
    while s < level * 2 {
      spaces += " "
      s += 1
    }
    md += spaces + "- level " + level.to_string() + "\n"
    level += 1
  }
  let html = @moonmark.render(md)
  assert_true(html.contains("level 19"))
  assert_true(html.contains("<ul>"))
}

///|
test "robust empty link and image destinations" {
  assert_eq(@moonmark.render("[x]()"), "<p><a href=\"\">x</a></p>\n")
  assert_eq(
    @moonmark.render("![alt]()"),
    "<p><img src=\"\" alt=\"alt\" /></p>\n",
  )
  // A link whose "destination" is a quoted string is parsed as
  // a link to that (percent-encoded) destination.
  assert_eq(
    @moonmark.render("[x]( \"t\")"),
    "<p><a href=\"%22t%22\">x</a></p>\n",
  )
}

///|
test "robust crlf and mixed line endings" {
  assert_eq(
    @moonmark.render("# A\r\n\r\ntext\r\n"),
    "<h1>A</h1>\n<p>text</p>\n",
  )
  assert_eq(@moonmark.render("one\r\ntwo\r\n"), "<p>one\ntwo</p>\n")
}

///|
test "robust emphasis across unicode punctuation" {
  // Emphasis delimited by CJK punctuation must still parse.
  assert_eq(
    @moonmark.render("你好，*世界*！"),
    "<p>你好，<em>世界</em>！</p>\n",
  )
  assert_eq(
    @moonmark.render("（**加粗**）"),
    "<p>（<strong>加粗</strong>）</p>\n",
  )
}
