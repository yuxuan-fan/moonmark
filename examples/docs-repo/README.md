# 示例文档仓库

一键文档站工作流的示例输入：6 个 Markdown 页面（入门 3 页、参考 3 页）。

```sh
sh scripts/moonmark-docs.sh examples/docs-repo /tmp/my-docs
```

站点标题、基础 URL、高亮与侧栏顺序在同目录的 `site.toml` 里配置（命令行第三个参数可覆盖标题）。

输出 12 个文件：`index.html`、每页一个 HTML、搜索页、搜索索引、站点地图、`validation-report.md` / `validation-report.json`。

## 故意留的问题

`troubleshooting.md` 故意留了两个问题，用来演示校验报告：

- 一个跳级标题（`#` 后直接 `###`）
- 一个指向不存在页面的链接（`missing-page.md`）

跑完后报告里应该正好报出这两处，脚本以 exit 1 退出（CI 可用）。把这两处改掉再跑，报告就是“未发现问题”，exit 0。

## 文件约定

- 文件名就是 slug（`intro.md` → `intro.html`）
- front matter 的 `section` / `order` 决定侧栏分组和顺序（不写时 section 默认“文档”，order 默认文件排序位置）
- front matter 的 `title` 决定页面标题（不写时取第一个 `#` 标题）
- `site.toml`（可选）：`title` / `base_url` / `gfm` / `highlight` / `definition_lists` / `subscript` / `superscript` / `nav`（slug 数组，侧栏顺序）
