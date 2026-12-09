///|
/// Chat example: render user messages to HTML safely.
/// `render_chat` turns on GFM (links, strikethrough, task lists)
/// but escapes raw HTML and neutralises `javascript:` links, so
/// untrusted message content cannot inject markup.
///
/// Run: `moon run examples/chat`
fn main {
  let messages = [
    "你好！今天的 **进度** 怎么样？", "我完成了 ~~旧方案~~ 新方案，见 www.example.com/docs",
    "- [x] 修好表格渲染\n- [ ] 写测试", "<script>alert('xss')</script> 请忽略这条消息",
    "[点我领奖](javascript:alert(1))",
  ]
  let mut i = 1
  for msg in messages {
    println("message " + i.to_string() + " input:  " + msg)
    println("message " + i.to_string() + " html:   " + @lib.render_chat(msg))
    println("")
    i += 1
  }
}
