# moonmark 文档站模板

用 [moonmark](https://github.com/yuxuan-fan/moonmark) 把一堆
Markdown 变成带导航、搜索和站点地图的静态文档站，自动部署到
GitHub Pages。先看在线演示：
[模板仓库自己生成的站](https://yuxuan-fan.github.io/moonmark-docs-template/)。

![生成的文档站截图](screenshot.png)

## 快速开始

1. 把本目录内容拷到新仓库根目录（独立模板仓库
   [moonmark-docs-template](https://github.com/yuxuan-fan/moonmark-docs-template)
   可点 **Use this template** 一键生成，省掉这步）。
2. 改 `docs/site.toml` 的标题和 `docs/*.md` 的内容，推送到
   GitHub。文件名就是页面 slug（`intro.md` → `intro.html`），
   front matter 的 `title` / `section` / `order` 决定标题与
   侧栏分组顺序。
3. 推送后打开仓库 **Actions** 页，等 `docs` workflow 变绿
   （首次约 1–2 分钟）。workflow 会先用 moonmark Action 查
   lint / 断链 / 标题跳级，再生成站点并部署；它会自动开启
   Pages，不用先去 Settings 里设置。
4. 站点地址是 `https://<你的用户名>.github.io/<仓库名>/`
   （也可在 Settings → Pages 里看到）。如果首次运行在部署
   步骤失败，多半是 Pages 还没开好：到 Settings → Pages 把
   来源选为 **GitHub Actions**，再回 Actions 页点该次运行的
   **Re-run failed jobs** 重跑即可，不用改代码。

`docs/site.toml` 里的 `base_url` 不用填：留空时 workflow 会按
上面的地址自动推导（只用于站点地图）。绑了自定义域名时把
`base_url` 写成你的域名，workflow 不会覆盖。

每页页脚有一行 `Powered by moonmark` 回链；不想要的话在
`docs/site.toml` 里设 `footer = false`。

## 本地生成（可选）

不想装工具链可以跳过这一节，推送后 CI 会生成和部署。想在
本地先看效果，需要 MoonBit 工具链和一份 moonmark 源码：

```sh
git clone https://github.com/yuxuan-fan/moonmark
sh moonmark/scripts/moonmark-docs.sh docs /tmp/my-docs
open /tmp/my-docs/index.html
```

生成时附带校验报告（`validation-report.md`）：断链、跳级
标题、lint 问题都会报出来，有问题时脚本以 exit 1 退出，
CI 里可直接当门禁。

## 文件说明

| 文件 | 作用 |
| --- | --- |
| `docs/site.toml` | 站点标题、侧栏顺序、页脚开关等 |
| `docs/intro.md` 等 | 页面内容，一文件一页 |
| `.github/workflows/docs.yml` | 检查 + 生成 + 部署到 GitHub Pages |
