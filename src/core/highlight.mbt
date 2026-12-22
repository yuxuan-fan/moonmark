///|
/// Syntax highlighting for fenced code blocks (opt-in).
///
/// A hand-written tokenizer: it recognises
/// keywords, strings, line/block comments and numbers for
/// MoonBit, JavaScript, Python, Go, Rust, Java, CSS and HTML,
/// and wraps them in `<span class="tok-k">` (keyword),
/// `<span class="tok-s">` (string), `<span class="tok-c">`
/// (comment) or `<span class="tok-n">` (number). For CSS the
/// "keywords" are property names and at-rule names; for HTML
/// they are tag names (attribute names stay plain, attribute
/// values are strings). Everything else is emitted
/// HTML-escaped, and unknown languages fall back to plain
/// escaped code — highlighting never changes the text, only
/// adds spans around it.
///
/// Turned on with `Options.highlight` (off by default, so the
/// CommonMark spec output is untouched). `render_page` includes
/// the matching CSS when highlighting is on; the demo page has
/// its own copy of the same classes.

///|
/// CSS for the highlight spans, included by `render_page` when
/// `Options.highlight` is on. Light and dark friendly: the
/// colours are readable on both.
pub fn highlight_css() -> String {
  ".tok-k{color:#d73a49;font-weight:600}" +
  ".tok-s{color:#032f62}.tok-c{color:#6a737d;font-style:italic}" +
  ".tok-n{color:#005cc5}" +
  "@media(prefers-color-scheme:dark){" +
  ".tok-k{color:#ff7b72}.tok-s{color:#a5d6ff}" +
  ".tok-c{color:#8b949e}.tok-n{color:#79c0ff}}"
}

///|
/// Normalise a fence info string to a supported language id
/// (`"moonbit"`, `"javascript"`, `"python"`, `"go"`, `"rust"`,
/// `"java"`, `"css"` or `"html"`), or None for anything else.
/// Only the first word of the info string counts
/// (` ```moonbit title` still highlights as MoonBit).
pub fn highlight_language(info : String) -> String? {
  let word = @internal.chars_to_string(
    @internal.ascii_lower(info_first_word(info).to_array()),
  )
  if word == "moonbit" || word == "moon" || word == "mbt" {
    return Some("moonbit")
  }
  if word == "javascript" || word == "js" {
    return Some("javascript")
  }
  if word == "python" || word == "py" {
    return Some("python")
  }
  if word == "go" || word == "golang" {
    return Some("go")
  }
  if word == "rust" || word == "rs" {
    return Some("rust")
  }
  if word == "java" {
    return Some("java")
  }
  if word == "css" {
    return Some("css")
  }
  if word == "html" || word == "htm" {
    return Some("html")
  }
  None
}

///|
/// All languages the highlighter supports (for the demo page's
/// language picker and for tests).
pub fn highlight_languages() -> Array[String] {
  ["moonbit", "javascript", "python", "go", "rust", "java", "css", "html"]
}

///|
/// Highlight a code block's content for `info` (its fence info
/// string). Unknown languages render as plain escaped code.
pub fn highlight_code_block(content : Array[Char], info : String) -> String {
  match highlight_language(info) {
    Some(lang) => highlight_code(content, lang)
    None => escape_text_chars(content)
  }
}

///|
/// Highlight `code` written in `lang` (one of the ids from
/// `highlight_language`). All output is HTML-escaped; only
/// keyword / string / comment / number spans are added.
pub fn highlight_code(code : Array[Char], lang : String) -> String {
  let sb = StringBuilder()
  let mut i = 0
  while i < code.length() {
    let c = code[i]
    // HTML comment: `<!-- ... -->`.
    if lang == "html" &&
      c == '<' &&
      i + 3 < code.length() &&
      code[i + 1] == '!' &&
      code[i + 2] == '-' &&
      code[i + 3] == '-' {
      let mut j = i + 4
      while j + 2 < code.length() &&
            !(code[j] == '-' && code[j + 1] == '-' && code[j + 2] == '>') {
        j += 1
      }
      if j + 2 < code.length() {
        j += 3
      } else {
        j = code.length()
      }
      write_span(sb, "tok-c", @internal.sub_chars(code, i, j))
      i = j
      continue
    }
    // Line comment: `//` (MoonBit, JavaScript, Go, Rust, Java)
    // or `#` (Python).
    if (
        c == '/' &&
        i + 1 < code.length() &&
        code[i + 1] == '/' &&
        (
          lang == "moonbit" ||
          lang == "javascript" ||
          lang == "go" ||
          lang == "rust" ||
          lang == "java"
        )
      ) ||
      (c == '#' && lang == "python") {
      let mut j = i
      while j < code.length() && code[j] != '\n' {
        j += 1
      }
      write_span(sb, "tok-c", @internal.sub_chars(code, i, j))
      i = j
      continue
    }
    // Block comment: `/* ... */` (MoonBit, JavaScript, Go,
    // Rust, Java, CSS).
    if c == '/' &&
      i + 1 < code.length() &&
      code[i + 1] == '*' &&
      (
        lang == "moonbit" ||
        lang == "javascript" ||
        lang == "go" ||
        lang == "rust" ||
        lang == "java" ||
        lang == "css"
      ) {
      let mut j = i + 2
      while j + 1 < code.length() && !(code[j] == '*' && code[j + 1] == '/') {
        j += 1
      }
      if j + 1 < code.length() {
        j += 2
      } else {
        j = code.length()
      }
      write_span(sb, "tok-c", @internal.sub_chars(code, i, j))
      i = j
      continue
    }
    // String: `'...'` or `"..."` (all three languages), backtick
    // template strings (JavaScript), triple-quoted strings
    // (Python). Backslash escapes the next character inside.
    if c == '"' || c == '\'' || (c == '`' && lang == "javascript") {
      let quote = c
      let triple = lang == "python" &&
        i + 2 < code.length() &&
        code[i + 1] == quote &&
        code[i + 2] == quote
      let skip = if triple { 3 } else { 1 }
      let mut j = i + skip
      let mut closed = false
      while j < code.length() {
        if code[j] == '\\' && j + 1 < code.length() {
          j += 2
          continue
        }
        if triple {
          if j + 2 < code.length() &&
            code[j] == quote &&
            code[j + 1] == quote &&
            code[j + 2] == quote {
            j += 3
            closed = true
            break
          }
        } else if code[j] == quote {
          j += 1
          closed = true
          break
        } else if code[j] == '\n' && !triple {
          // Unterminated string: stop at the line end.
          break
        }
        j += 1
      }
      // An unterminated string still renders as a string span;
      // it just ends where the line (or input) ends.
      ignore(closed)
      write_span(sb, "tok-s", @internal.sub_chars(code, i, j))
      i = j
      continue
    }
    // Number: a digit starts a run of digits, letters (0x1F,
    // 1e10), dots and underscores (1_000, 3.14).
    if c >= '0' && c <= '9' {
      let mut j = i
      while j < code.length() {
        let d = code[j]
        if (d >= '0' && d <= '9') ||
          (d >= 'a' && d <= 'z') ||
          (d >= 'A' && d <= 'Z') ||
          d == '.' ||
          d == '_' {
          j += 1
        } else {
          break
        }
      }
      write_span(sb, "tok-n", @internal.sub_chars(code, i, j))
      i = j
      continue
    }
    // Identifier: a keyword becomes a span, anything else is
    // emitted plain (still escaped). CSS identifiers may
    // contain `-` (`font-size`, `background-color`), so it
    // counts as an identifier character there only — in the
    // other languages `-` stays an operator.
    if is_ident_start(c) {
      let mut j = i
      while j < code.length() &&
            (is_ident_char(code[j]) || (lang == "css" && code[j] == '-')) {
        j += 1
      }
      let word = @internal.chars_to_string(@internal.sub_chars(code, i, j))
      if is_highlight_keyword(word, lang) {
        write_span(sb, "tok-k", @internal.sub_chars(code, i, j))
      } else {
        write_escaped(sb, @internal.sub_chars(code, i, j))
      }
      i = j
      continue
    }
    // Anything else (punctuation, whitespace): escaped, plain.
    write_escaped_char(sb, c)
    i += 1
  }
  sb.to_string()
}

///|
/// True when `word` is a keyword of `lang`. The lists are kept
/// as space-separated strings so the check is one substring
/// test; the surrounding spaces keep `in` from matching `print`.
fn is_highlight_keyword(word : String, lang : String) -> Bool {
  let list = match lang {
    "moonbit" =>
      " and as break catch continue derive else enum extern false fn for if impl in is let loop match mut not or pub return struct test trait true try type use where while with async await throw "
    "javascript" =>
      " async await break case catch class const continue debugger default delete do else export extends false finally for function if import in instanceof let new null of return static super switch this throw true try typeof var void while with yield get set "
    "python" =>
      " and as assert async await break class continue def del elif else except False finally for from global if import in is lambda None nonlocal not or pass raise return True try while with yield "
    "go" =>
      " break case chan const continue default defer else fallthrough for func go goto if import interface map package range return select struct switch type var "
    "rust" =>
      " as async await break const continue crate dyn else enum extern false fn for if impl in let loop match mod move mut pub ref return self Self static struct super trait true type unsafe use where while "
    "java" =>
      " abstract assert boolean break byte case catch char class const continue default do double else enum extends final finally float for goto if implements import instanceof int interface long native new package private protected public return short static strictfp super switch synchronized this throw throws transient try void volatile while var record sealed permits yield true false null "
    "css" =>
      " color background background-color border margin padding display flex grid position top left right bottom width height font font-size font-weight font-family line-height text-align text-decoration border-radius box-shadow opacity cursor overflow z-index float clear content transition transform animation align-items justify-content media import charset supports keyframes font-face page namespace "
    "html" =>
      " html head body title meta link script style div span p a img ul ol li table tr td th thead tbody form input button select option textarea label header footer nav main section article aside h1 h2 h3 h4 h5 h6 br hr pre code em strong b i u small sub sup "
    _ => ""
  }
  list.contains(" " + word + " ")
}

///|
/// True for a character that can start an identifier.
fn is_ident_start(c : Char) -> Bool {
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}

///|
/// True for a character that can continue an identifier.
fn is_ident_char(c : Char) -> Bool {
  is_ident_start(c) || (c >= '0' && c <= '9')
}

///|
/// Write `chars` HTML-escaped inside a `<span class="...">`.
fn write_span(sb : StringBuilder, cls : String, chars : Array[Char]) -> Unit {
  sb.write_string("<span class=\"" + cls + "\">")
  write_escaped(sb, chars)
  sb.write_string("</span>")
}

///|
/// Write `chars` HTML-escaped (`&`, `<`, `>` only — quotes are
/// safe inside element content).
fn write_escaped(sb : StringBuilder, chars : Array[Char]) -> Unit {
  for c in chars {
    write_escaped_char(sb, c)
  }
}

///|
/// Write one character HTML-escaped.
fn write_escaped_char(sb : StringBuilder, c : Char) -> Unit {
  match c {
    '&' => sb.write_string("&amp;")
    '<' => sb.write_string("&lt;")
    '>' => sb.write_string("&gt;")
    _ => sb.write_char(c)
  }
}
