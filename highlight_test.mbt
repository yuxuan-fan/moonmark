///|
/// Syntax highlighting for fenced code blocks (opt-in): the
/// tokenizer, the language detection, and the render hook.

///|
test "highlight moonbit keywords strings comments numbers" {
  let html = @moonmark.highlight_code(
    "fn main() {\n  let x = 1 // count\n  let s = \"hi\"\n}\n".to_array(),
    "moonbit",
  )
  assert_true(html.contains("<span class=\"tok-k\">fn</span>"))
  assert_true(html.contains("<span class=\"tok-k\">let</span>"))
  assert_true(html.contains("<span class=\"tok-n\">1</span>"))
  assert_true(html.contains("<span class=\"tok-c\">// count</span>"))
  assert_true(html.contains("<span class=\"tok-s\">\"hi\"</span>"))
  // `main` and `x` are identifiers, not keywords: no span.
  assert_true(!html.contains("<span class=\"tok-k\">main</span>"))
}

///|
test "highlight javascript template strings and block comments" {
  let html = @moonmark.highlight_code(
    "const s = `tpl ${x}`; /* note */\nreturn s;\n".to_array(),
    "javascript",
  )
  assert_true(html.contains("<span class=\"tok-k\">const</span>"))
  assert_true(html.contains("<span class=\"tok-k\">return</span>"))
  assert_true(html.contains("<span class=\"tok-s\">`tpl ${x}`</span>"))
  assert_true(html.contains("<span class=\"tok-c\">/* note */</span>"))
}

///|
test "highlight python hash comments triple strings and numbers" {
  let html = @moonmark.highlight_code(
    "def f(): # go\n    s = '''multi\nline'''\n    return 3.14\n".to_array(),
    "python",
  )
  assert_true(html.contains("<span class=\"tok-k\">def</span>"))
  assert_true(html.contains("<span class=\"tok-k\">return</span>"))
  assert_true(html.contains("<span class=\"tok-c\"># go</span>"))
  assert_true(html.contains("<span class=\"tok-s\">'''multi\nline'''</span>"))
  assert_true(html.contains("<span class=\"tok-n\">3.14</span>"))
  // `print` is a builtin, not a keyword; `in` inside it must not match.
  let html2 = @moonmark.highlight_code("print(\"x\")\n".to_array(), "python")
  assert_true(!html2.contains("<span class=\"tok-k\">print</span>"))
  assert_true(html2.contains("<span class=\"tok-s\">\"x\"</span>"))
}

///|
test "highlight escapes html inside strings" {
  let html = @moonmark.highlight_code(
    "let s = \"<a> & 'b'\"\n".to_array(),
    "moonbit",
  )
  assert_true(html.contains("&lt;a&gt; &amp;"))
  assert_true(!html.contains("<a>"))
}

///|
test "highlight language detection" {
  assert_eq(@moonmark.highlight_language("moonbit"), Some("moonbit"))
  assert_eq(@moonmark.highlight_language("MoonBit extra"), Some("moonbit"))
  assert_eq(@moonmark.highlight_language("mbt"), Some("moonbit"))
  assert_eq(@moonmark.highlight_language("js"), Some("javascript"))
  assert_eq(@moonmark.highlight_language("py"), Some("python"))
  assert_eq(@moonmark.highlight_language("rust"), None)
  assert_eq(@moonmark.highlight_language(""), None)
}

///|
test "render highlights only when the option is on" {
  let md = "```moonbit\nfn main() {}\n```\n"
  let opts = @moonmark.with_highlight(@moonmark.commonmark_options())
  let on = @moonmark.render_with_options(md, opts)
  assert_true(on.contains("<span class=\"tok-k\">fn</span>"))
  // Default render (highlight off): same text, no spans — the
  // CommonMark spec output is untouched.
  assert_eq(
    @moonmark.render(md),
    "<pre><code class=\"language-moonbit\">fn main() {}\n</code></pre>\n",
  )
  // Unknown language with highlighting on: plain escaped code.
  let rust = @moonmark.render_with_options("```rust\nfn main() {}\n```\n", opts)
  assert_true(!rust.contains("tok-k"))
  assert_true(rust.contains("fn main() {}"))
}

///|
test "render page includes highlight css only when on" {
  let md = "```python\nx = 1\n```\n"
  let opts = @moonmark.with_highlight(@moonmark.commonmark_options())
  assert_true(
    @moonmark.render_page_with_options(md, "", opts).contains(".tok-k"),
  )
  assert_true(!@moonmark.render_page(md, "").contains(".tok-k"))
}
