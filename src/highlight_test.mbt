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
  assert_eq(@moonmark.highlight_language("go"), Some("go"))
  assert_eq(@moonmark.highlight_language("golang"), Some("go"))
  assert_eq(@moonmark.highlight_language("rust"), Some("rust"))
  assert_eq(@moonmark.highlight_language("rs"), Some("rust"))
  assert_eq(@moonmark.highlight_language("java"), Some("java"))
  assert_eq(@moonmark.highlight_language("css"), Some("css"))
  assert_eq(@moonmark.highlight_language("html"), Some("html"))
  assert_eq(@moonmark.highlight_language("htm"), Some("html"))
  assert_eq(@moonmark.highlight_language("haskell"), None)
  assert_eq(@moonmark.highlight_language(""), None)
  assert_eq(@moonmark.highlight_languages(), [
    "moonbit", "javascript", "python", "go", "rust", "java", "css", "html",
  ])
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
  let unknown = @moonmark.render_with_options(
    "```haskell\nmain = putStrLn \"hi\"\n```\n", opts,
  )
  assert_true(!unknown.contains("tok-k"))
  assert_true(unknown.contains("putStrLn"))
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

///|
test "highlight go keywords strings comments numbers" {
  let html = @moonmark.highlight_code(
    "package main\n\nfunc add(a int, b int) int {\n  // sum\n  return a + b + 42\n}\n".to_array(),
    "go",
  )
  assert_true(html.contains("<span class=\"tok-k\">package</span>"))
  assert_true(html.contains("<span class=\"tok-k\">func</span>"))
  assert_true(html.contains("<span class=\"tok-k\">return</span>"))
  assert_true(html.contains("<span class=\"tok-c\">// sum</span>"))
  assert_true(html.contains("<span class=\"tok-n\">42</span>"))
  assert_true(!html.contains("<span class=\"tok-k\">add</span>"))
  let html2 = @moonmark.highlight_code(
    "s := \"hi\"\n/* block */\n".to_array(),
    "go",
  )
  assert_true(html2.contains("<span class=\"tok-s\">\"hi\"</span>"))
  assert_true(html2.contains("<span class=\"tok-c\">/* block */</span>"))
}

///|
test "highlight rust keywords char literal and comments" {
  let html = @moonmark.highlight_code(
    "fn main() {\n  let mut x = 1;\n  // note\n  let c = 'a';\n}\n".to_array(),
    "rust",
  )
  assert_true(html.contains("<span class=\"tok-k\">fn</span>"))
  assert_true(html.contains("<span class=\"tok-k\">let</span>"))
  assert_true(html.contains("<span class=\"tok-k\">mut</span>"))
  assert_true(html.contains("<span class=\"tok-c\">// note</span>"))
  assert_true(html.contains("<span class=\"tok-n\">1</span>"))
  assert_true(html.contains("<span class=\"tok-s\">'a'</span>"))
}

///|
test "highlight java keywords strings and block comments" {
  let html = @moonmark.highlight_code(
    "public class Hello {\n  /* greet */\n  public static void main(String[] args) {\n    System.out.println(\"hi\");\n  }\n}\n".to_array(),
    "java",
  )
  assert_true(html.contains("<span class=\"tok-k\">public</span>"))
  assert_true(html.contains("<span class=\"tok-k\">class</span>"))
  assert_true(html.contains("<span class=\"tok-k\">static</span>"))
  assert_true(html.contains("<span class=\"tok-k\">void</span>"))
  assert_true(html.contains("<span class=\"tok-c\">/* greet */</span>"))
  assert_true(html.contains("<span class=\"tok-s\">\"hi\"</span>"))
  assert_true(!html.contains("<span class=\"tok-k\">Hello</span>"))
}

///|
test "highlight css properties values and comments" {
  let html = @moonmark.highlight_code(
    "/* theme */\nbody {\n  color: #333;\n  font-size: 16px;\n  display: flex;\n}\n".to_array(),
    "css",
  )
  assert_true(html.contains("<span class=\"tok-c\">/* theme */</span>"))
  assert_true(html.contains("<span class=\"tok-k\">color</span>"))
  assert_true(html.contains("<span class=\"tok-k\">font-size</span>"))
  assert_true(html.contains("<span class=\"tok-k\">display</span>"))
  // Numbers swallow trailing letters (`16px` is one number token,
  // like `0x1F` and `1e10` in the other languages).
  assert_true(html.contains("<span class=\"tok-n\">16px</span>"))
  // The selector `body` is not a property: no keyword span.
  assert_true(!html.contains("<span class=\"tok-k\">body</span>"))
}

///|
test "highlight html tags attributes and comments" {
  let html = @moonmark.highlight_code(
    "<!-- nav -->\n<div class=\"box\">\n  <a href=\"https://example.com\">hi</a>\n</div>\n".to_array(),
    "html",
  )
  assert_true(html.contains("<span class=\"tok-c\">&lt;!-- nav --&gt;</span>"))
  assert_true(html.contains("<span class=\"tok-k\">div</span>"))
  assert_true(html.contains("<span class=\"tok-k\">a</span>"))
  assert_true(html.contains("<span class=\"tok-s\">\"box\"</span>"))
  assert_true(
    html.contains("<span class=\"tok-s\">\"https://example.com\"</span>"),
  )
  // Attribute names are not keywords.
  assert_true(!html.contains("<span class=\"tok-k\">class</span>"))
  assert_true(!html.contains("<span class=\"tok-k\">href</span>"))
}

///|
test "render highlights go rust java css html fences" {
  let opts = @moonmark.with_highlight(@moonmark.commonmark_options())
  let go = @moonmark.render_with_options("```go\nfunc main() {}\n```\n", opts)
  assert_true(go.contains("<span class=\"tok-k\">func</span>"))
  let rust = @moonmark.render_with_options("```rust\nfn main() {}\n```\n", opts)
  assert_true(rust.contains("<span class=\"tok-k\">fn</span>"))
  let java = @moonmark.render_with_options(
    "```java\npublic class A {}\n```\n", opts,
  )
  assert_true(java.contains("<span class=\"tok-k\">public</span>"))
  let css = @moonmark.render_with_options(
    "```css\np { color: red; }\n```\n", opts,
  )
  assert_true(css.contains("<span class=\"tok-k\">color</span>"))
  let html = @moonmark.render_with_options("```html\n<div>x</div>\n```\n", opts)
  assert_true(html.contains("<span class=\"tok-k\">div</span>"))
}

///|
test "highlight unknown language falls back to plain code" {
  assert_eq(@moonmark.highlight_language("brainfuck"), None)
  // highlight_code_block (not highlight_code) is the fallback:
  // unknown languages render as plain escaped text, no spans.
  let html = @moonmark.highlight_code_block("x = 1\n".to_array(), "brainfuck")
  assert_eq(html, "x = 1\n")
  assert_true(!html.contains("tok-"))
}

///|
test "highlight empty code block" {
  let html = @moonmark.highlight_code("".to_array(), "moonbit")
  assert_eq(html, "")
}

///|
test "highlight inline code is not highlighted" {
  // Inline code spans render as plain <code>, never tok-* spans.
  let html = @moonmark.render_with_options(
    "`fn main()`",
    @moonmark.with_highlight(@moonmark.commonmark_options()),
  )
  assert_eq(html, "<p><code>fn main()</code></p>\n")
}

///|
test "highlight languages list is complete" {
  let langs = @moonmark.highlight_languages()
  assert_true(langs.contains("moonbit"))
  assert_true(langs.contains("javascript"))
  assert_true(langs.contains("python"))
  assert_true(langs.contains("go"))
  assert_true(langs.contains("rust"))
  assert_true(langs.contains("java"))
  assert_true(langs.contains("css"))
  assert_true(langs.contains("html"))
  assert_eq(langs.length(), 8)
}
