# moonmark 文档站起步包

用 [moonmark](https://github.com/yuxuan-fan/moonmark) 把一堆
Markdown 变成带导航、搜索和站点地图的静态文档站。
复制这个目录到你自己的仓库，改 `docs/` 里的页面就能用。

## 快速开始

1. 把本目录内容拷到新仓库根目录（`docs/`、`site.toml` 在
   `docs/` 里，workflow 在 `.github/workflows/`）。
2. 改 `docs/site.toml` 的标题和 `docs/*.md` 的内容；
   文件名就是页面 slug（`intro.md` → `intro.html`），
   front matter 的 `title` / `section` / `order` 决定
   标题与侧栏分组顺序。
3. 推到 GitHub 后，在仓库 Settings → Pages 里把来源选为
   GitHub Actions；之后每次推送，workflow 会先用
   moonmark Action 查 lint / 断链 / 标题跳级，再生成站点
   并部署到 Pages。

## 本地生成

需要 MoonBit 工具链和一份 moonmark 源码：

```sh
git clone https://github.com/yuxuan-fan/moonmark
sh moonmark/scripts/moonmark-docs.sh docs /tmp/my-docs
open /tmp/my-docs/index.html
```

生成时附带校验报告（`validation-report.md`）：断链、
跳级标题、lint 问题都会报出来，有问题时脚本以 exit 1
退出，CI 里可直接当门禁。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `docs/site.toml` | 站点标题、基础 URL、侧栏顺序等 |
| `docs/intro.md` 等 | 页面内容，一文件一页 |
| `.github/workflows/docs.yml` | 检查 + 生成 + 部署到 GitHub Pages |
