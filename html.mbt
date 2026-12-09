///|
/// HTML rendering (phase 3). Block rendering writes the outer HTML;
/// inline rendering walks the inline nodes produced by phase 2.
/// Escaping follows the reference implementation: text and code escape
/// `&`, `<`, `>` and `"`; link destinations are percent-encoded
/// (except a fixed safe set) and then `&` is escaped.

///|
/// Document statistics collected while rendering, for the demo page.
pub(all) struct Stats {
  mut blocks : Int32
  mut headings : Int32
  mut links : Int32
  mut images : Int32
  mut code_blocks : Int32
  mut list_items : Int32
}

///|
/// Render a parsed document to HTML.
pub fn render_document(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
) -> String {
  let stats = Stats::{
    blocks: 0,
    headings: 0,
    links: 0,
    images: 0,
    code_blocks: 0,
    list_items: 0,
  }
  let sb = StringBuilder()
  let r = Renderer::{ refs, sb, stats, tight: false, }
  render_blocks(blocks, r)
  sb.to_string()
}

///|
/// Render a document and also return statistics.
pub fn render_document_stats(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
) -> (String, Stats) {
  let stats = Stats::{
    blocks: 0,
    headings: 0,
    links: 0,
    images: 0,
    code_blocks: 0,
    list_items: 0,
  }
  let sb = StringBuilder()
  let r = Renderer::{ refs, sb, stats, tight: false, }
  render_blocks(blocks, r)
  (sb.to_string(), stats)
}

///|
priv struct Renderer {
  refs : Map[String, LinkRef]
  sb : StringBuilder
  stats : Stats
  mut tight : Bool
}

///|
/// Render a list of blocks.
fn render_blocks(blocks : Array[Block], r : Renderer) -> Unit {
  for b in blocks {
    render_block(b, r)
  }
}

///|
/// Render one block.
fn render_block(b : Block, r : Renderer) -> Unit {
  r.stats.blocks += 1
  match b {
    Heading(level, text) => {
      r.stats.headings += 1
      let l = level.to_string()
      r.sb.write_string("<h" + l + ">")
      render_inline(parse_inline(text, r.refs), r)
      r.sb.write_string("</h" + l + ">\n")
    }
    Paragraph(text) =>
      if r.tight {
        render_inline(parse_inline(text, r.refs), r)
      } else {
        r.sb.write_string("<p>")
        render_inline(parse_inline(text, r.refs), r)
        r.sb.write_string("</p>\n")
      }
    CodeBlock(content, info) => {
      r.stats.code_blocks += 1
      r.sb.write_string("<pre><code")
      let first_word = info_first_word(info)
      if first_word != "" {
        r.sb.write_string(
          " class=\"language-" + escape_text_str(first_word) + "\"",
        )
      }
      r.sb.write_string(">")
      r.sb.write_string(escape_text_chars(content))
      r.sb.write_string("</code></pre>\n")
    }
    HtmlBlock(content) => r.sb.write_string(chars_to_string(content))
    ThematicBreak => r.sb.write_string("<hr />\n")
    BlockQuote(inner) => {
      r.sb.write_string("<blockquote>\n")
      // Tightness only applies to paragraphs that are direct
      // children of a list item, never inside a quote.
      let saved_tight = r.tight
      r.tight = false
      render_blocks(inner, r)
      r.tight = saved_tight
      r.sb.write_string("</blockquote>\n")
    }
    List(ordered, start, items, loose) => {
      if ordered {
        if start != 1 {
          r.sb.write_string("<ol start=\"" + start.to_string() + "\">\n")
        } else {
          r.sb.write_string("<ol>\n")
        }
      } else {
        r.sb.write_string("<ul>\n")
      }
      let saved_tight = r.tight
      r.tight = !loose
      for item in items {
        r.stats.list_items += 1
        render_list_item(item, loose, r)
      }
      r.tight = saved_tight
      if ordered {
        r.sb.write_string("</ol>\n")
      } else {
        r.sb.write_string("</ul>\n")
      }
    }
  }
}

///|
/// Render one list item. In a tight list, paragraphs render as bare
/// inline content (no `<p>` tags); in a loose list they render as
/// `<p>...</p>` and the item opens with a newline.
fn render_list_item(item : Array[Block], loose : Bool, r : Renderer) -> Unit {
  if item.length() == 0 {
    r.sb.write_string("<li></li>\n")
    return
  }
  if loose {
    r.sb.write_string("<li>\n")
    let saved_tight = r.tight
    r.tight = false
    render_blocks(item, r)
    r.tight = saved_tight
    r.sb.write_string("</li>\n")
    return
  }
  // Tight list: `<li>` is followed by a newline unless the first
  // child is a paragraph (which renders inline, without `<p>`).
  let first_is_para = match item[0] {
    Paragraph(_) => true
    _ => false
  }
  if first_is_para {
    r.sb.write_string("<li>")
  } else {
    r.sb.write_string("<li>\n")
  }
  let saved_tight = r.tight
  r.tight = true
  let mut idx = 0
  while idx < item.length() {
    let b = item[idx]
    match b {
      Paragraph(text) => {
        render_inline(parse_inline(text, r.refs), r)
        if idx < item.length() - 1 {
          r.sb.write_string("\n")
        }
      }
      _ => render_block(b, r)
    }
    idx += 1
  }
  r.tight = saved_tight
  r.sb.write_string("</li>\n")
}

///|
/// First word of a fenced code info string (up to the first space).
fn info_first_word(info : String) -> String {
  let chars = info.to_array()
  let mut i = 0
  while i < chars.length() && chars[i] != ' ' && chars[i] != '\t' {
    i += 1
  }
  chars_to_string(sub_chars(chars, 0, i))
}

///|
/// Render inline nodes.
fn render_inline(nodes : Array[Inline], r : Renderer) -> Unit {
  for n in nodes {
    match n {
      Text(chars) => r.sb.write_string(escape_text_chars(chars))
      Code(chars) => {
        r.sb.write_string("<code>")
        r.sb.write_string(escape_text_chars(chars))
        r.sb.write_string("</code>")
      }
      Emph(children) => {
        r.sb.write_string("<em>")
        render_inline(children, r)
        r.sb.write_string("</em>")
      }
      Strong(children) => {
        r.sb.write_string("<strong>")
        render_inline(children, r)
        r.sb.write_string("</strong>")
      }
      Link(children, dest, title) => {
        r.stats.links += 1
        r.sb.write_string("<a href=\"" + escape_url(dest) + "\"")
        if title != "" {
          r.sb.write_string(" title=\"" + escape_text_str(title) + "\"")
        }
        r.sb.write_string(">")
        render_inline(children, r)
        r.sb.write_string("</a>")
      }
      Image(children, dest, title) => {
        r.stats.images += 1
        let alt = label_string(children, 0)
        r.sb.write_string(
          "<img src=\"" +
          escape_url(dest) +
          "\" alt=\"" +
          escape_text_chars(alt) +
          "\"",
        )
        if title != "" {
          r.sb.write_string(" title=\"" + escape_text_str(title) + "\"")
        }
        r.sb.write_string(" />")
      }
      HardBreak => r.sb.write_string("<br />\n")
      SoftBreak => r.sb.write_string("\n")
      Html(chars) => r.sb.write_string(chars_to_string(chars))
      Removed => ()
    }
  }
}

///|
/// Escape `&`, `<`, `>` and `"` in a char array.
pub fn escape_text_chars(chars : Array[Char]) -> String {
  let sb = StringBuilder()
  for c in chars {
    if c == '&' {
      sb.write_string("&amp;")
    } else if c == '<' {
      sb.write_string("&lt;")
    } else if c == '>' {
      sb.write_string("&gt;")
    } else if c == '"' {
      sb.write_string("&quot;")
    } else {
      sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
/// Escape `&`, `<`, `>` and `"` in a String.
pub fn escape_text_str(s : String) -> String {
  escape_text_chars(s.to_array())
}

///|
/// Percent-encode a link destination: every character outside the
/// safe set is replaced by its UTF-8 bytes as `%XX`, then `&` is
/// escaped as `&amp;` for the HTML attribute.
pub fn escape_url(dest : String) -> String {
  let chars = dest.to_array()
  let sb = StringBuilder()
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if c == '%' &&
      i + 2 < chars.length() &&
      is_ascii_hexdigit(chars[i + 1]) &&
      is_ascii_hexdigit(chars[i + 2]) {
      // Keep an existing valid percent-escape as-is.
      sb.write_char('%')
      sb.write_char(chars[i + 1])
      sb.write_char(chars[i + 2])
      i += 3
    } else if is_url_safe(c) {
      sb.write_char(c)
      i += 1
    } else {
      let cp = c.to_int()
      if cp < 0x80 {
        sb.write_string("%" + hex2(cp))
      } else if cp < 0x800 {
        sb.write_string("%" + hex2(0xC0 | (cp >> 6)))
        sb.write_string("%" + hex2(0x80 | (cp & 0x3F)))
      } else if cp < 0x10000 {
        sb.write_string("%" + hex2(0xE0 | (cp >> 12)))
        sb.write_string("%" + hex2(0x80 | ((cp >> 6) & 0x3F)))
        sb.write_string("%" + hex2(0x80 | (cp & 0x3F)))
      } else {
        sb.write_string("%" + hex2(0xF0 | (cp >> 18)))
        sb.write_string("%" + hex2(0x80 | ((cp >> 12) & 0x3F)))
        sb.write_string("%" + hex2(0x80 | ((cp >> 6) & 0x3F)))
        sb.write_string("%" + hex2(0x80 | (cp & 0x3F)))
      }
      i += 1
    }
  }
  // Escape '&' for the attribute; '<', '>' and '"' were percent-encoded.
  let encoded = sb.to_string()
  let out = StringBuilder()
  for c in encoded.to_array() {
    if c == '&' {
      out.write_string("&amp;")
    } else {
      out.write_char(c)
    }
  }
  out.to_string()
}

///|
/// Characters left unencoded in a link destination.
fn is_url_safe(c : Char) -> Bool {
  is_alnum(c) ||
  (match c {
    '-'
    | '_'
    | '.'
    | '!'
    | '~'
    | '*'
    | '\''
    | '('
    | ')'
    | ';'
    | '/'
    | '?'
    | ':'
    | '@'
    | '&'
    | '='
    | '+'
    | '$'
    | ','
    | '#' => true
    _ => false
  })
}

///|
/// Two uppercase hex digits for a byte value.
fn hex2(n : Int32) -> String {
  let digits = "0123456789ABCDEF".to_array()
  let hi = digits[(n >> 4) & 0xF]
  let lo = digits[n & 0xF]
  String::from_array([hi, lo])
}
