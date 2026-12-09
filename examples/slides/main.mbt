///|
/// Slides example: split one Markdown document into slides at
/// top-level `---` separators and render each slide to HTML.
///
/// Run: `moon run examples/slides`
/// The demo page (`demo/`) shows the same deck interactively
/// with keyboard navigation.
fn main {
  let deck = "# moonmark\n\nMoonBit 里的 CommonMark 解析器\n\n---\n\n" +
    "# 为什么是解析器？\n\n- 规格是外部裁判：655 个官方例子\n- 库给别的 MoonBit 开发者用\n- 性能可以测量\n\n---\n\n" +
    "# GFM 扩展\n\n| 扩展 | 状态 |\n| --- | --- |\n| 表格 | ✅ |\n| 删除线 | ✅ |\n| 任务列表 | ✅ |\n| 脚注 | ✅ |\n\n---\n\n" +
    "# 谢谢！\n\n> 试试演示页：`demo/`\n"
  let slides = @lib.render_slides(deck, @lib.gfm_options())
  println("slides: " + slides.length().to_string())
  let mut i = 1
  for slide in slides {
    println("--- slide " + i.to_string() + " ---")
    println(slide)
    i += 1
  }
}
