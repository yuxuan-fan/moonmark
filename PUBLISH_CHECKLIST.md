# mooncakes 发布检查清单

> 只准备、不发布。发布本身（`moon publish`）需要 fan 确认并
> 登录 MoonBit 账号后执行。

当前状态（2026-12-15 核实；第 144 轮后）：`moon test` 共 4512
个测试，全部通过；CommonMark 655/655、GFM 57/59、TOML v1.0
208/208 valid + 489/489 invalid、TOML v1.1 218/218 valid +
487/487 invalid、TOML 序列化往返 208/208（v1.0）+
218/218（v1.1）、JSON 抽样对照 95/95 必须解析 + 171/171
必须拒绝（35 个 i_* 已全部记录，见 README 的 JSON 一节）、
JSON↔TOML 互转 42 个测试 + JSON fuzz（2000 变异 + 1000
互转变异 + 200 生成文档）、JSON Schema 校验 393 个测试（按测试名计）
+ 正则引擎 24 个测试、第 139 轮新增 53 个 JSON Schema 补全测试
（format 断言、propertyNames、content、$anchor/$dynamicRef、
外部 $ref 注册表、可配引用深度）；100x 新增：HTML → Markdown
逆向转换 15 个测试、性能基准页 2 个测试、playground AST 视图
7 个测试；YAML 1.2 解析器交付目标为完整标准兼容，yaml-test-suite 逐字嵌入 283 个用例全部通过（第 143 轮全量覆盖第 2 批 +219，第 144 轮 `%TAG` 指令与标签句柄解析）。
0.27.0 已于 2026-12-10 由 fan 登录发布到 mooncakes；0.28.0
未发布（fan 决定等 100x 计划出一个大版本再发）；公开演示页
已开启并上线（GitHub Pages，见下“公开演示页”一节）。

## 版本（当前 `0.29.0`）

- 当前版本：`0.29.0`（`moon.mod`、`src/moonmark.mbt` 的
  `version()`、README、`CHANGELOG.md` 里的 `## 0.29.0` 小节，
  四处一致）。
- 0.27.0 已于 2026-12-10 由 fan 登录发布到 mooncakes（首个
  公开发布；fan 当时决定保持 0.27.0）。0.28.0 是第 139 轮
  （JSON Schema 补全）的版本号，但 fan 决定暂不发布，等
  100x 计划（HTML → Markdown、性能基准页、playground +
  文档站）完成后再发一个大版本；下一次发布用 0.29.0。
- 注意：不要用 `1.0.0`。MoonBit 官方文档明确写着：`1.0.0`
  及以上版本在 MoonBit 1.0 之前**不支持发布**（见
  https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
  的 Name 一节）。现在升 1.0.0 会被注册表拒绝。
- 定下版本后：`git tag v0.29.0`，tag
  须与 `moon.mod` 的版本号一致。

## 发布前检查（本地可完成）

- [x] `moon test` 全部通过（CommonMark 655/655，当前 4512 个测试）
- [x] `moon check --deny-warn` 干净（0 错误，0 警告）
- [x] `moon fmt` 已跑过，`moon info` 已更新 `.mbti`（第 139 轮
      新增公开 API：`SchemaOptions` / `SchemaRegistry` /
      `format_value_is_valid` / `base64_*` 等，`.mbti` 已更新）
- [x] `moon.mod` 的 `version` 与 `src/moonmark.mbt` 的 `version()`
  一致（当前 `0.29.0`）
- [x] `moon.mod` 元数据完整：`name` 以用户名开头
  （`yuxuan-fan/moonmark`，符合 mooncakes 要求）、`repository`
  指向公开仓库、`license` 为 SPDX 的 `MIT`、`readme` 指向
  `README.mbt.md`、`description` 已补上 YAML/正则/文档差异、
  `keywords` 已补 `yaml`/`regex`/`diff`（第 137 轮修）
- [x] `CHANGELOG.md` 有新版本的条目（顶部 `## 0.29.0`
  收录 100x 三项）
- [x] `README.mbt.md` 里的数字是最新的（测试数、性能数字、
  版本号），且与 `README.md` 完全一致（`python3
  scripts/check_readme.py` 验证，含 `--verify-tests` 时
  还会实跑 `moon test` 核对测试总数；第 139 轮通过）
- [x] `demo/moonmark.js` 已用最新代码重建（`sh demo/build.sh`，
  100x 三项改了演示页：HTML → Markdown 区、性能基准页、
  playground + 文档站，均已重建并同步到 `docs/`）
- [x] `moon package --list` 核对过发布包内容：195 个文件，
  含源码、测试、demo、examples、scripts；`.github/`、
  `.githooks/` 等点号开头目录按默认规则排除；`_build/`
  恒排除。包里最大的单文件是 `docs/moonmark.js`（约 1.5 MB，
  可由 `sh demo/build.sh` 重新生成）。未发现会卡住发布的
  文件问题。
- [ ] `git status` 干净；所有改动已提交（本地提交，不推送；
      100x 三项 + 0.29.0 升版共 4 个本地提交，待一次批量推送）
- [ ] `moon publish --dry-run` 通过（只校验元数据，不发布；
      注意：**即使 dry-run 也需要先 `moon login`**。第 137 轮
      实测：未登录时报错 Registry login is required（提示跑
      moon login），除登录外没有其他问题被发现）

## 公开演示页（GitHub Pages，已上线）

- 演示页地址：<https://yuxuan-fan.github.io/moonmark/>
- 部署方式：仓库 main 分支的 `docs/` 目录（`index.html`、
  `app.js`、`moonmark.js`、`.nojekyll`），与本地 `demo/` 内容
  完全一致；`demo/build.sh` 重建后会自动同步到 `docs/`，
  以后改演示页不用手动维护两份。
- 本地验证（第 138 轮）：重建后本地 served 返回 200，
  `node --check` 通过，Node 里实测渲染正确（Markdown 标题、
  GFM 表格/任务列表、YAML 解析均正常）。演示页含 GFM 开关、
  数学公式、YAML 试用、diff/lint/TOC/导出；手机端有 760px
  断点适配（`@media (max-width: 760px)`）。
- [x] fan 已于 2026-12-10 在仓库设置里开启 Pages（Source:
  Deploy from a branch，main，`/docs`），链接已验证可打开。
  100x 三项改了演示页（HTML → Markdown 区、基准页、
  playground、指南/API 页），均已同步到 `docs/`。
- 使用验证：浏览器打开链接，粘贴一段 Markdown 应即时渲染；
  YAML 试用区输入 `title: moonmark` 应输出规范化 JSON。

## 发布步骤（需要 fan 本人操作）

> 前置条件：本地仓库须先推送到 GitHub。100x 计划结束时，
> 本地 HEAD 是 0.29.0 升版提交（共 320 个提交），GitHub 上是
> 第 139 轮（`a9cc6afd`），差 3 条线 + 升版——按一次批量
> 推送的约定，一次性推上去（一次审批），再发布 0.29.0。

0. **推送到 GitHub**：确认
   `https://github.com/yuxuan-fan/moonmark` 的最新提交
   与本地一致（100x 三项 + 0.29.0 升版；本地提交哈希见推送记录）。mooncakes 要求
   模块的 `repository` 字段指向公开仓库。
1. **定版本号**：已定为 `0.29.0`（见上），5 处已改完。
   改完跑 `moon test` 与
   `python3 scripts/check_readme.py --verify-tests` 确认
   全过，再提交。
2. **打 tag**（可选但推荐）：`git tag v0.29.0`（版本号须与
   `moon.mod` 一致），tag 随下一次 Mac 打包强制推送一起
   上 GitHub（快照推送推不了 tag）。
3. **登录 mooncakes**：在终端跑 `moon login`，按提示在
   浏览器里完成 MoonBit 账号授权。**登录的账号须为
   `yuxuan-fan`**（模块名以用户名开头，换账号发布会被
   拒绝）。Muse 不碰账号密码；密码、验证码不要发给 Muse。
4. **先试运行**：在项目根目录跑 `moon publish --dry-run`，
   确认只校验、不发布，且不再报登录错误。
5. **发布**：在项目根目录跑 `moon publish`。首次发布后，
   在 <https://mooncakes.io/> 搜索 `yuxuan-fan/moonmark`
   确认能看到新版本。
6. **验证安装**：找一个干净目录跑
   `moon add yuxuan-fan/moonmark@0.29.0`（版本号按实际
   填写），确认能下载、能 `moon check`。

## 发布后

- [ ] 在 mooncakes 页面确认版本号、README、LICENSE 显示正常
- [ ] 把发布结果记到 `CHANGELOG.md` 顶部（发布日期）
- [ ] 下一个开发版本开始时，把 `moon.mod` 的 `version` 升到
  下一个开发版本号（如 `0.29.0`），并在 `CHANGELOG.md` 里
  新开一个 `Unreleased` 小节
