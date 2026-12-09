///|
/// CLI for moonmark: render Markdown to HTML.
///
/// Usage:
///   moon run cmd/main                  render a built-in sample
///   moon run cmd/main -- "# Hello"     render the argument as Markdown
///   moon run cmd/main -- --stats "# Hi" also print document statistics
///
/// Run from the project root.
fn main {
  // args()[0] is the program path; user arguments start at index 1.
  let args = @env.args()
  let mut show_stats = false
  let mut input : String? = None
  let mut idx = 0
  for arg in args {
    idx += 1
    if idx == 1 {
      continue
    }
    if arg == "--stats" {
      show_stats = true
    } else if arg == "--" {
      continue
    } else {
      input = Some(arg)
    }
  }
  let md = match input {
    Some(text) => text
    None =>
      "# moonmark\n\nA **CommonMark** parser in MoonBit.\n\n" +
      "- spec 0.31.2: 655/655 examples\n- block + inline parsing\n- HTML renderer\n\n" +
      "```moonbit\nmoonmark.render(\"# Hi\")\n```\n\n> Try: `moon run cmd/main -- \"# Hello\"`\n"
  }
  let (html, stats) = @lib.render_with_stats(md)
  println(html)
  if show_stats {
    println(
      "--- stats: blocks=" +
      stats.blocks.to_string() +
      " headings=" +
      stats.headings.to_string() +
      " links=" +
      stats.links.to_string() +
      " images=" +
      stats.images.to_string() +
      " code_blocks=" +
      stats.code_blocks.to_string() +
      " list_items=" +
      stats.list_items.to_string(),
    )
  }
}
