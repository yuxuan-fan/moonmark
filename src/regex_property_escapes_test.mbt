///|
/// Tests: Unicode property escapes in the regex
/// engine (`\p{...}` / `\P{...}`) and footnote definitions
/// inside fenced code blocks. Self-written cases; property
/// expectations follow the Unicode Character Database.
/// Run `moon test` to execute.
fn prop_ok(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn prop_err(pattern : String) -> Bool {
  match @moonmark.regex_search(pattern, "x") {
    Err(_) => true
    Ok(_) => false
  }
}

///|
test "regex_property_escapes pattern: general categories" {
  assert_true(prop_ok("^\\p{L}+$", "héllo世界"))
  assert_true(!prop_ok("^\\p{L}+$", "abc1"))
  assert_true(prop_ok("^\\p{Lu}$", "Ä"))
  assert_true(!prop_ok("^\\p{Lu}$", "ä"))
  assert_true(prop_ok("^\\p{Ll}$", "ä"))
  assert_true(prop_ok("^\\p{Nd}+$", "٤٥٦"))
  assert_true(prop_ok("^\\p{N}+$", "½"))
  assert_true(prop_ok("^\\p{P}$", "。"))
  assert_true(prop_ok("^\\p{Sc}$", "€"))
  assert_true(prop_ok("^\\p{Zs}$", "\u{3000}"))
  assert_true(prop_ok("^\\p{Cc}$", "\u{7}"))
  // Unassigned code points are Cn.
  assert_true(prop_ok("^\\p{Cn}$", "\u{0378}"))
  assert_true(!prop_ok("^\\p{Cn}$", "a"))
}

///|
test "regex_property_escapes pattern: category name forms" {
  assert_true(prop_ok("^\\p{gc=Lu}$", "A"))
  assert_true(prop_ok("^\\p{General_Category=Uppercase_Letter}$", "A"))
  assert_true(prop_ok("^\\p{uppercase letter}$", "A"))
  assert_true(prop_ok("^\\p{Letter}$", "中"))
  assert_true(prop_ok("^\\p{Decimal_Number}$", "7"))
  assert_true(prop_ok("^\\p{gc = Nd}$", "7"))
}

///|
test "regex_property_escapes pattern: binary properties" {
  assert_true(prop_ok("^\\p{Alphabetic}+$", "abc世界"))
  // U+0345 is Other_Alphabetic (a combining mark).
  assert_true(prop_ok("^\\p{Alphabetic}$", "\u{345}"))
  assert_true(!prop_ok("^\\p{Alphabetic}$", "5"))
  assert_true(prop_ok("^\\p{Uppercase}$", "Ⅷ"))
  assert_true(prop_ok("^\\p{Lowercase}$", "ª"))
  assert_true(prop_ok("^\\p{White_Space}$", "\u{85}"))
  assert_true(prop_ok("^\\p{ASCII_Hex_Digit}$", "F"))
  assert_true(!prop_ok("^\\p{ASCII_Hex_Digit}$", "Ｆ"))
  assert_true(prop_ok("^\\p{Hex_Digit}$", "Ｆ"))
  assert_true(prop_ok("^\\p{Emoji}$", "😀"))
  assert_true(prop_ok("^\\p{Math}$", "∑"))
  assert_true(prop_ok("^\\p{ASCII}$", "a"))
  assert_true(!prop_ok("^\\p{ASCII}$", "é"))
  assert_true(prop_ok("^\\p{Any}$", "\n"))
}

///|
test "regex_property_escapes pattern: scripts" {
  assert_true(prop_ok("^\\p{sc=Han}+$", "中文"))
  assert_true(prop_ok("^\\p{sc=Han}$", "中"))
  assert_true(prop_ok("^\\p{sc=Hiragana}$", "あ"))
  assert_true(prop_ok("^\\p{sc=Katakana}$", "ア"))
  assert_true(prop_ok("^\\p{sc=Greek}$", "Ω"))
  assert_true(prop_ok("^\\p{sc=Cyrillic}$", "Ж"))
  assert_true(prop_ok("^\\p{sc=Arabic}$", "ع"))
  assert_true(prop_ok("^\\p{sc=Hangul}$", "한"))
  assert_true(!prop_ok("^\\p{sc=Latin}$", "中"))
  assert_true(prop_ok("^\\p{sc=Latin}$", "é"))
}

///|
test "regex_property_escapes pattern: negation and classes" {
  assert_true(prop_ok("^\\P{L}$", "5"))
  assert_true(!prop_ok("^\\P{L}$", "a"))
  assert_true(prop_ok("^[\\p{L}\\p{Nd}]+$", "a1中2"))
  assert_true(!prop_ok("^[\\p{L}\\p{Nd}]+$", "a-1"))
  assert_true(prop_ok("^[^\\p{L}]+$", "123"))
  assert_true(prop_ok("^[\\P{L}]+$", "123"))
  assert_true(prop_ok("^\\p{L}{2,3}$", "中文a"))
  assert_true(prop_ok("^(\\p{Lu})\\1$", "AA"))
}

///|
test "regex_property_escapes pattern: unsupported properties are errors" {
  assert_true(prop_err("\\p{Foo}"))
  assert_true(prop_err("\\p{sc=Foo}"))
  assert_true(prop_err("\\p{gc=Foo}"))
  assert_true(prop_err("\\p"))
  assert_true(prop_err("\\p{}"))
  assert_true(prop_err("\\p{L"))
  assert_true(prop_err("[\\p{Foo}]"))
  match @moonmark.regex_search("\\p{Foo}", "x") {
    Err(msg) => assert_true(msg.contains("unsupported unicode property"))
    Ok(_) => assert_true(false)
  }
}

///|
test "regex_property_escapes footnotes: definition inside fenced code is code" {
  assert_eq(
    @moonmark.render_gfm("Text[^a].\n\n```\n[^a]: inside code\n```\n"),
    "<p>Text[^a].</p>\n<pre><code>[^a]: inside code\n</code></pre>\n",
  )
}

///|
test "regex_property_escapes footnotes: tilde fence and longer closing fence" {
  assert_eq(
    @moonmark.render_gfm(
      "Text[^a].\n\n~~~~\n[^a]: inside code\n~~~\nstill code\n~~~~\n\n[^a]: real\n",
    ),
    "<p>Text<sup class=\"footnote-ref\"><a href=\"#fn-a\" id=\"fnref-a\" data-footnote-ref>1</a></sup>.</p>\n" +
    "<pre><code>[^a]: inside code\n~~~\nstill code\n</code></pre>\n" +
    "<section class=\"footnotes\" data-footnotes>\n<ol>\n" +
    "<li id=\"fn-a\">\n" +
    "<p>real <a href=\"#fnref-a\" class=\"footnote-backref\" data-footnote-backref data-footnote-backref-idx=\"1\" aria-label=\"Back to reference 1\">↩</a></p>\n</li>\n</ol>\n</section>\n",
  )
}

///|
test "regex_property_escapes footnotes: definition after a fence still works" {
  let out = @moonmark.render_gfm(
    "```\ncode\n```\n\nText[^a].\n\n[^a]: real note\n",
  )
  assert_true(out.contains("<pre><code>code\n</code></pre>"))
  assert_true(out.contains("real note"))
  assert_true(out.contains("footnote-ref"))
}

///|
test "regex_property_escapes footnotes: unclosed fence keeps definition as code" {
  assert_eq(
    @moonmark.render_gfm("Text[^a].\n\n```\n[^a]: inside code\n"),
    "<p>Text[^a].</p>\n<pre><code>[^a]: inside code\n</code></pre>\n",
  )
}

///|
test "regex_property_escapes footnotes: backtick info string is not a fence" {
  // A line whose info string contains a backtick does not
  // open a fence, so the definition after it is real.
  let out = @moonmark.render_gfm("Text[^a].\n\n```a`b\n\n[^a]: real note\n")
  assert_true(out.contains("real note"))
  assert_true(out.contains("footnote-ref"))
}
