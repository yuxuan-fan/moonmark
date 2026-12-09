///|
/// Blog example: render a Markdown post (front matter + GFM)
/// to a complete standalone HTML page.
///
/// Run: `moon run examples/blog`
/// The full page HTML is printed to stdout; pipe it to a file:
/// `moon run examples/blog > post.html`
fn main {
  let post = "---\n" +
    "title: 我的第一篇博客\n" +
    "description: 用 moonmark 把 Markdown 变成博客文章\n" +
    "date: 2026-12-09\n" +
    "---\n\n" +
    "# 我的第一篇博客\n\n" +
    "欢迎来到我的博客！这篇文章由 **moonmark** 渲染。\n\n" +
    "## 本周进展\n\n" +
    "| 任务 | 状态 |\n| --- | ---: |\n| 写解析器 | ✅ |\n| GFM 表格 | ✅ |\n| 发布 | 进行中 |\n\n" +
    "- [x] 完成 CommonMark 655/655\n" +
    "- [ ] 写更多文章\n\n" +
    "> 提示：front matter 里的 `title` 会自动成为页面标题。\n"
  // Front matter supplies the title; pass "" to use it.
  let html = @lib.render_page_with_options(post, "", @lib.gfm_options())
  println(html)
}
