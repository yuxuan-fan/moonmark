///|
/// Public benchmark runner for the benchmarks page
/// (`docs/benchmarks.html`).
///
/// Two modes, both deterministic from the same in-process
/// document generator:
///
/// - `moon run --release cmd/bench` measures each operation
///   (CommonMark parse, CommonMark render, GFM render,
///   HTML -> Markdown) on four documents (~1 KB, ~10 KB,
///   ~100 KB, ~1 MB) and prints one JSON object with the
///   median / min / max of N timed samples per operation.
///   Each sample times `batch` repetitions of the operation
///   and reports the per-operation time, so small documents
///   are still measurable above the clock resolution.
/// - `moon run --release cmd/bench -- --docs` prints the four
///   documents with `===DOC <label>===` / `===END DOC===`
///   markers, so the node harness (`scripts/benchmarks_js.mjs`)
///   measures byte-identical documents through the demo JS
///   build instead of re-generating its own.
///
/// The documents are realistic project documentation: 18
/// different blocks (headings, prose, lists, code fences,
/// tables, quotes, task lists, link references, Chinese
/// prose) cycled until the target size is reached. They are
/// not one repeated sentence and not random bytes.

///|
/// One varied block of realistic documentation prose. The
/// generator cycles through these so every benchmark document
/// exercises headings, lists, code, tables, quotes and links.
fn doc_blocks() -> Array[String] {
  [
    "## 解析器\n\nmoonmark 的解析器分两遍走：第一遍按 CommonMark 的块结构切分文档，把标题、段落、列表、代码块、引用和表格变成块节点；第二遍在每个块里解析行内内容，处理强调、链接、行内代码和自动链接。两遍分离让渲染器可以直接走块树，也可以只重跑行内解析。\n\n",
    "## 渲染器\n\n渲染器从块树直写 HTML，不经过中间字符串拼接：文本节点与代码节点走共享的 `StringBuilder`，链接的 `href` 与图片的 `src` 在写入时做一遍转义。转义规则贴着规范走，`&` 只转一次，`<` 与 `>` 在文本里转义，在 URL 里保留。\n\n",
    "- 快速：单遍解析，渲染直写输出\n- 准确：CommonMark 0.31.2 官方示例 655/655\n- 可移植：同一份 MoonBit 代码跑 native 与 JS 两个后端\n- 工具全：lint、目录、差异对比、文档站生成\n\n",
    "1. 先用 `moon test` 跑全部测试，确认解析器没有回退。\n2. 用 `moon run cmd/main -- --bench-mb` 量一次 MB 级文档的耗时。\n3. 把数字写进 `docs/benchmarks.html`，不要凭记忆填。\n4. 跑 `python3 scripts/check_readme.py --verify-tests` 核对文档与实测一致。\n\n",
    "```moonbit\npub fn render(input : String) -> String {\n  let (blocks, refs) = parse_document(input)\n  render_document(blocks, refs)\n}\n```\n\n",
    "| 操作 | 文档 | 中位耗时 |\n| --- | ---: | ---: |\n| 解析 | 100 KB | 待实测 |\n| 渲染 | 100 KB | 待实测 |\n| 逆向转换 | 100 KB | 待实测 |\n\n",
    "> 性能数字只在同一台机器、同一份代码、同一份文档下才有可比性。换一台机器重测，数字会变，结论的量级一般不变。\n>\n> —— 写给以后的自己\n\n",
    "性能测试最容易犯的错是测错东西：测到了文档生成、测到了首次冷启动、或者测到了被优化器删掉的空循环。moonmark 的做法是把结果交给 `Bench` 的 keeper 保活，时钟只包住待测操作，文档在计时开始前生成好。\n\n",
    "这是一个中文段落，用来确认解析器对非 ASCII 文本的处理：标题、强调与链接都不依赖字符是 ASCII。中文标点如逗号、句号、冒号应当原样保留，行内 *强调* 与 `代码` 在中文句子里同样生效，[链接](https://example.com) 也一样。\n\n",
    "### 行内解析\n\n行内解析器一次扫描处理反斜杠转义、行内代码、强调定界符、链接与图片、自动链接与 HTML 标签。强调的定界符按左邻右邻规则决定能否开启或关闭，这是 CommonMark 最容易写错的一角，也是 655 个官方示例里覆盖最密的部分。\n\n",
    "![架构图](https://example.com/diagram.png)\n\n上图是解析流水线示意：Markdown 文本先进块解析器，得到块树；块树再进渲染器，得到 HTML；HTML 还可以走逆向转换回到 Markdown，三步用的都是同一套 AST。\n\n",
    "---\n\n长文档的性能主要由两部分决定：解析时每行只扫一遍带来的线性成本，和渲染时字符串拼接的分配成本。实测里渲染通常比纯解析慢一倍左右，因为渲染要同时做转义与拼接，而解析只建树。\n\n",
    "长段落：一个真实世界的文档不会只有短句，它会有这种一口气写很长、中间夹着 *强调*、一个 [链接](https://example.com/long-read) 与一段 `行内代码` 的段落，用来说明一个观点、讲一个权衡、或者记录一次决策。解析器在这种段落里花的功夫主要是行内扫描：定界符栈的压入与弹出、链接引用的查找、以及转义字符的处理，每一步都是常数时间的局部操作，合起来还是线性。\n\n",
    "- [x] CommonMark 0.31.2 官方示例全部通过\n- [x] GFM 扩展对照 57/59（另 2 例为测试集自相矛盾）\n- [ ] 与 cmark 的同机对照（尚未跑过，不写数字）\n\n",
    "```json\n{\n  \"name\": \"moonmark\",\n  \"version\": \"0.29.0\",\n  \"tags\": [\"markdown\", \"moonbit\"]\n}\n```\n\n",
    "定义列表在扩展语法里：\n\n术语\n:  术语的解释写在这里，可以跨多行。\n\n另一个术语\n:  另一个解释。\n\n",
    "- 外层第一项\n  - 嵌套第一项\n  - 嵌套第二项，带 *强调*\n- 外层第二项\n  - 嵌套一项，带 `代码`\n- 外层第三项\n\n",
    "链接引用定义放在文档末尾，正文里用简称引用：[moonmark 官网][site] 与 [规范][spec]。\n\n[site]: https://github.com/yuxuan-fan/moonmark\n[spec]: https://spec.commonmark.org/0.31.2/\n\n",
  ]
}

///|
/// UTF-8 byte length of a string. `String::length()` counts
/// Unicode scalar values, not bytes, and the benchmark
/// documents are part Chinese, so byte sizes and throughput
/// must be computed from this, not from `length()`.
fn utf8_byte_len(s : String) -> Int32 {
  let chars = s.to_array()
  let mut n = 0
  let mut i = 0
  while i < chars.length() {
    let code = chars[i].to_int()
    if code < 0x80 {
      n += 1
    } else if code < 0x800 {
      n += 2
    } else if code < 0x10000 {
      n += 3
    } else {
      n += 4
    }
    i += 1
  }
  n
}

///|
/// Build the four benchmark documents: (label, target bytes,
/// batch per sample, samples). Batch is larger for small
/// documents so one sample stays well above the clock
/// resolution; runs is the number of samples the median is
/// taken over.
fn doc_specs() -> Array[(String, Int32, Int32, Int32)] {
  [
    ("1 KB", 1024, 200, 21),
    ("10 KB", 10240, 50, 21),
    ("100 KB", 102400, 5, 11),
    ("1 MB", 1048576, 1, 7),
  ]
}

///|
fn build_document(target : Int32) -> String {
  let blocks = doc_blocks()
  let sb = StringBuilder()
  let title = "# moonmark 性能基准文档\n\n这份文档是性能测试用的语料，由 18 段不同写法的真实内容循环拼成：标题、段落、列表、代码块、表格、引用、任务列表与链接引用都有，覆盖解析器的主要分支。它不是随机字符，也不是同一句话的重复。\n\n"
  sb.write_string(title)
  let mut i = 0
  let mut len = utf8_byte_len(title)
  while len < target {
    let block = blocks[i % blocks.length()]
    sb.write_string(block)
    len += utf8_byte_len(block)
    i += 1
  }
  sb.to_string()
}

///|
/// Time one batch of `tag` and return the total milliseconds.
/// Tags: 0 parse (CommonMark), 1 render (CommonMark),
/// 2 render (GFM), 3 HTML -> Markdown.
fn run_once(tag : Int32, doc : String, html : String, batch : Int32) -> Double {
  match tag {
    0 => @lib.bench_parse_ms(doc, @lib.commonmark_options(), batch)
    1 => @lib.bench_render_ms(doc, @lib.commonmark_options(), batch)
    2 => @lib.bench_render_ms(doc, @lib.gfm_options(), batch)
    3 => @lib.bench_html_to_markdown_ms(html, batch)
    _ => 0.0
  }
}

///|
/// Median / min / max per-operation milliseconds over `runs`
/// samples of `batch` repetitions each. One untimed warmup
/// batch runs first.
fn measure(
  tag : Int32,
  doc : String,
  html : String,
  batch : Int32,
  runs : Int32,
) -> (Double, Double, Double) {
  let _warmup = run_once(tag, doc, html, batch)
  let samples : Array[Double] = Array::makei(runs, _ => 0.0)
  let mut r = 0
  while r < runs {
    let total = run_once(tag, doc, html, batch)
    samples[r] = total / batch.to_double()
    r += 1
  }
  samples.sort()
  (samples[runs / 2], samples[0], samples[runs - 1])
}

///|
fn op_names() -> Array[(String, Int32)] {
  [("parse", 0), ("render", 1), ("render_gfm", 2), ("html_to_markdown", 3)]
}

///|
fn main {
  // args()[0] is the program path; user arguments start at index 1.
  let args = @env.args()
  let docs_mode = args.length() > 1 && args[1] == "--docs"
  let specs = doc_specs()
  if docs_mode {
    let mut s = 0
    while s < specs.length() {
      let (label, target, _, _) = specs[s]
      println("===DOC " + label + "===")
      println(build_document(target))
      println("===END DOC===")
      s += 1
    }
    return
  }
  let ops = op_names()
  let sb = StringBuilder()
  sb.write_string("{\"engine\": \"native\", \"docs\": [")
  let mut s = 0
  while s < specs.length() {
    let (label, target, batch, runs) = specs[s]
    let doc = build_document(target)
    let html = @lib.render(doc)
    let bytes = utf8_byte_len(doc)
    if s > 0 {
      sb.write_string(", ")
    }
    sb.write_string(
      "{\"label\": \"" +
      label +
      "\", \"bytes\": " +
      bytes.to_string() +
      ", \"ops\": [",
    )
    let mut o = 0
    while o < ops.length() {
      let (name, tag) = ops[o]
      let (median, min_ms, max_ms) = measure(tag, doc, html, batch, runs)
      let throughput = bytes.to_double() / (median / 1000.0) / 1000000.0
      if o > 0 {
        sb.write_string(", ")
      }
      sb.write_string(
        "{\"op\": \"" +
        name +
        "\", \"median_ms\": " +
        median.to_string() +
        ", \"min_ms\": " +
        min_ms.to_string() +
        ", \"max_ms\": " +
        max_ms.to_string() +
        ", \"runs\": " +
        runs.to_string() +
        ", \"batch\": " +
        batch.to_string() +
        ", \"throughput_mbs\": " +
        throughput.to_string() +
        "}",
      )
      o += 1
    }
    sb.write_string("]}")
    s += 1
  }
  sb.write_string("]}")
  println(sb.to_string())
}
