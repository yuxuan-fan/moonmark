///|
/// Document analysis: outline and reading statistics for a
/// Markdown document, built on the same AST and render statistics
/// as the rest of moonmark. Headings come from the real TOC
/// (so headings inside code blocks are never counted); word
/// counts come from the plain-text export (markup stripped).
///
/// Word counting rules (documented, so the numbers are
/// reproducible):
/// - whitespace-separated tokens count as one word each;
/// - each CJK / kana / hangul character counts as one word
///   (Chinese/Japanese/Korean text has no spaces between words);
/// - code spans and code blocks count as ordinary text.
/// Reading time assumes 200 words per minute and rounds up;
/// an empty document reads in 0 minutes, any non-empty document
/// in at least 1 minute.

///|
/// Analysis of one document. All counts are `Int32`; `issues`
/// lists heading-structure problems in Chinese, empty when the
/// outline is clean.
pub(all) struct DocAnalysis {
  words : Int32
  chars : Int32
  reading_minutes : Int32
  headings : Int32
  h1 : Int32
  h2 : Int32
  h3 : Int32
  h4 : Int32
  h5 : Int32
  h6 : Int32
  paragraphs : Int32
  links : Int32
  images : Int32
  code_blocks : Int32
  tables : Int32
  list_items : Int32
  blocks : Int32
  issues : Array[String]
}

///|
/// Analyse `input` with the GFM options on (the same defaults
/// as `to_plain_text`).
pub fn analyze_document(input : String) -> DocAnalysis {
  analyze_document_with_options(input, gfm_options())
}

///|
/// Analyse `input` with explicit options.
pub fn analyze_document_with_options(
  input : String,
  opts : Options,
) -> DocAnalysis {
  let (blocks, refs) = parse_document_with_options(input, opts)
  // Words are counted from the AST's own text (headings,
  // paragraphs, table cells, code blocks), so list markers,
  // link URLs and raw HTML never inflate the count.
  let plain = collect_document_text(blocks, refs, opts)
  let (words, chars) = count_words_chars(plain)
  let (_, stats) = render_with_options_and_stats(input, opts)
  let toc = table_of_contents(input)
  let (h1, h2, h3, h4, h5, h6) = heading_level_counts(toc)
  let issues = heading_issues(toc, h1)
  DocAnalysis::{
    words,
    chars,
    reading_minutes: if words == 0 {
      0
    } else {
      (words + 199) / 200
    },
    headings: toc.length(),
    h1,
    h2,
    h3,
    h4,
    h5,
    h6,
    paragraphs: count_paragraphs(blocks),
    links: stats.links,
    images: stats.images,
    code_blocks: stats.code_blocks,
    tables: stats.tables,
    list_items: stats.list_items,
    blocks: stats.blocks,
    issues,
  }
}

///|
/// Collect the readable text of a document from its AST:
/// heading and paragraph text (inline markup stripped), table
/// cell text, and code block contents. List markers, link
/// destinations and raw HTML are not text and are skipped.
fn collect_document_text(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
) -> String {
  let sb = StringBuilder()
  collect_blocks_text(blocks, refs, opts, sb)
  sb.to_string()
}

///|
fn collect_blocks_text(
  blocks : Array[Block],
  refs : Map[String, LinkRef],
  opts : Options,
  sb : StringBuilder,
) -> Unit {
  for b in blocks {
    match b {
      Heading(_, text) => {
        let nodes = parse_inline_with_options(text, refs, opts, [])
        sb.write_string(inline_plain_text(nodes))
        sb.write_string("\n")
      }
      Paragraph(text) => {
        let nodes = parse_inline_with_options(text, refs, opts, [])
        sb.write_string(inline_plain_text(nodes))
        sb.write_string("\n")
      }
      CodeBlock(text, _) => {
        sb.write_string(@internal.chars_to_string(text))
        sb.write_string("\n")
      }
      BlockQuote(inner) => collect_blocks_text(inner, refs, opts, sb)
      List(_, _, items, _) =>
        for item in items {
          collect_blocks_text(item, refs, opts, sb)
        }
      Table(header, _, rows) => {
        for cell in header {
          let nodes = parse_inline_with_options(cell, refs, opts, [])
          sb.write_string(inline_plain_text(nodes))
          sb.write_string(" ")
        }
        for row in rows {
          for cell in row {
            let nodes = parse_inline_with_options(cell, refs, opts, [])
            sb.write_string(inline_plain_text(nodes))
            sb.write_string(" ")
          }
        }
        sb.write_string("\n")
      }
      DefinitionList(terms, definitions) => {
        for term in terms {
          let nodes = parse_inline_with_options(term, refs, opts, [])
          sb.write_string(inline_plain_text(nodes))
          sb.write_string("\n")
        }
        for definition in definitions {
          let nodes = parse_inline_with_options(definition, refs, opts, [])
          sb.write_string(inline_plain_text(nodes))
          sb.write_string("\n")
        }
      }
      _ => ()
    }
  }
}

///|
/// Count words and non-whitespace characters in plain text.
/// A word is a maximal run of non-whitespace, non-CJK
/// characters; each CJK/kana/hangul character is one word.
fn count_words_chars(text : String) -> (Int32, Int32) {
  let mut words = 0
  let mut chars = 0
  let mut in_word = false
  for c in text.to_array() {
    if @internal.is_unicode_ws(c) {
      in_word = false
    } else if is_cjk_char(c) {
      words += 1
      chars += 1
      in_word = false
    } else {
      chars += 1
      if !in_word {
        words += 1
        in_word = true
      }
    }
  }
  (words, chars)
}

///|
/// True for CJK Unified Ideographs (including extensions A and
/// compatibility), hiragana, katakana and hangul syllables.
fn is_cjk_char(c : Char) -> Bool {
  let cp = c.to_int()
  (cp >= 0x3400 && cp <= 0x4DBF) ||
  (cp >= 0x4E00 && cp <= 0x9FFF) ||
  (cp >= 0xF900 && cp <= 0xFAFF) ||
  (cp >= 0x3040 && cp <= 0x30FF) ||
  (cp >= 0xAC00 && cp <= 0xD7AF)
}

///|
/// Per-level heading counts, in document order.
fn heading_level_counts(
  toc : Array[TocEntry],
) -> (Int32, Int32, Int32, Int32, Int32, Int32) {
  let mut h1 = 0
  let mut h2 = 0
  let mut h3 = 0
  let mut h4 = 0
  let mut h5 = 0
  let mut h6 = 0
  for e in toc {
    match e.level {
      1 => h1 += 1
      2 => h2 += 1
      3 => h3 += 1
      4 => h4 += 1
      5 => h5 += 1
      _ => h6 += 1
    }
  }
  (h1, h2, h3, h4, h5, h6)
}

///|
/// Heading-structure problems: more than one level-1 heading,
/// first heading not level 1, skipped levels, empty headings.
pub fn heading_issues(toc : Array[TocEntry], h1 : Int32) -> Array[String] {
  let issues = []
  if h1 > 1 {
    issues.push(
      "多个一级标题（" +
      h1.to_string() +
      " 个），建议只保留一个",
    )
  }
  if toc.length() > 0 {
    if toc[0].level != 1 {
      issues.push("第一个标题不是一级标题")
    }
    let mut i = 0
    while i < toc.length() {
      if toc[i].text == "" {
        issues.push("存在空标题")
        break
      }
      i += 1
    }
    let mut j = 1
    while j < toc.length() {
      let prev = toc[j - 1].level
      let cur = toc[j].level
      if cur > prev + 1 {
        issues.push(
          "标题跳级：第 " +
          prev.to_string() +
          " 级后直接出现第 " +
          cur.to_string() +
          " 级",
        )
      }
      j += 1
    }
  }
  issues
}

///|
/// Count `Paragraph` blocks anywhere in the tree (including
/// inside block quotes and list items).
fn count_paragraphs(blocks : Array[Block]) -> Int32 {
  let mut n = 0
  for b in blocks {
    match b {
      Paragraph(_) => n += 1
      BlockQuote(inner) => n += count_paragraphs(inner)
      List(_, _, items, _) =>
        for item in items {
          n += count_paragraphs(item)
        }
      _ => ()
    }
  }
  n
}

///|
/// Human-readable analysis report (Chinese), one line per fact.
/// Empty documents report zero words and zero minutes.
pub fn analyze_report(a : DocAnalysis) -> String {
  let sb = StringBuilder()
  sb.write_string("字数：" + a.words.to_string() + "\n")
  sb.write_string("字符数（不含空白）：" + a.chars.to_string() + "\n")
  sb.write_string(
    "预计阅读时长：" + a.reading_minutes.to_string() + " 分钟\n",
  )
  sb.write_string(
    "标题：" +
    a.headings.to_string() +
    " 个（H1 " +
    a.h1.to_string() +
    " / H2 " +
    a.h2.to_string() +
    " / H3 " +
    a.h3.to_string() +
    " / H4 " +
    a.h4.to_string() +
    " / H5 " +
    a.h5.to_string() +
    " / H6 " +
    a.h6.to_string() +
    "）\n",
  )
  sb.write_string("段落：" + a.paragraphs.to_string() + " 个\n")
  sb.write_string(
    "链接：" +
    a.links.to_string() +
    " 个，图片：" +
    a.images.to_string() +
    " 个，代码块：" +
    a.code_blocks.to_string() +
    " 个，表格：" +
    a.tables.to_string() +
    " 个，列表项：" +
    a.list_items.to_string() +
    " 个\n",
  )
  if a.issues.length() == 0 {
    sb.write_string("标题结构：无问题\n")
  } else {
    sb.write_string("标题结构问题：\n")
    for issue in a.issues {
      sb.write_string("- " + issue + "\n")
    }
  }
  sb.to_string()
}

///|
/// The same analysis as a JSON object. Keys: words, chars,
/// reading_minutes, headings, h1..h6, paragraphs, links, images,
/// code_blocks, tables, list_items, blocks, issues (array of
/// strings).
pub fn analyze_report_json(a : DocAnalysis) -> String {
  let sb = StringBuilder()
  sb.write_string("{")
  sb.write_string("\"words\":" + a.words.to_string() + ",")
  sb.write_string("\"chars\":" + a.chars.to_string() + ",")
  sb.write_string("\"reading_minutes\":" + a.reading_minutes.to_string() + ",")
  sb.write_string("\"headings\":" + a.headings.to_string() + ",")
  sb.write_string("\"h1\":" + a.h1.to_string() + ",")
  sb.write_string("\"h2\":" + a.h2.to_string() + ",")
  sb.write_string("\"h3\":" + a.h3.to_string() + ",")
  sb.write_string("\"h4\":" + a.h4.to_string() + ",")
  sb.write_string("\"h5\":" + a.h5.to_string() + ",")
  sb.write_string("\"h6\":" + a.h6.to_string() + ",")
  sb.write_string("\"paragraphs\":" + a.paragraphs.to_string() + ",")
  sb.write_string("\"links\":" + a.links.to_string() + ",")
  sb.write_string("\"images\":" + a.images.to_string() + ",")
  sb.write_string("\"code_blocks\":" + a.code_blocks.to_string() + ",")
  sb.write_string("\"tables\":" + a.tables.to_string() + ",")
  sb.write_string("\"list_items\":" + a.list_items.to_string() + ",")
  sb.write_string("\"blocks\":" + a.blocks.to_string() + ",")
  sb.write_string("\"issues\":[")
  let mut i = 0
  while i < a.issues.length() {
    if i > 0 {
      sb.write_string(",")
    }
    sb.write_string("\"" + json_escape_analyze(a.issues[i]) + "\"")
    i += 1
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Escape a string for a JSON string literal.
fn json_escape_analyze(s : String) -> String {
  let sb = StringBuilder()
  for c in s.to_array() {
    match c.to_int() {
      34 => sb.write_string("\\\"")
      92 => sb.write_string("\\\\")
      10 => sb.write_string("\\n")
      13 => sb.write_string("\\r")
      9 => sb.write_string("\\t")
      _ => sb.write_char(c)
    }
  }
  sb.to_string()
}
