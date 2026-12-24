---
title: 使用指南
section: 参考
order: 1
---

# 使用指南

## 写页面

在 `docs/` 里新建 `.md` 文件就是新页面。侧栏顺序在
`site.toml` 的 `nav` 里排，分组用 front matter 的
`section`。

## 检查与发布

推送后 workflow 会检查断链和标题跳级，再生成并部署。
本地也可以先跑一遍生成，校验报告会指出问题页面。

回到[介绍](intro.md)。
