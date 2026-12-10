# mooncakes 发布检查清单

> 只准备、不发布。发布本身（`moon publish`）需要 fan 确认并
> 登录 MoonBit 账号后执行。

当前状态（第 137 轮，2026-12-10 核实）：`moon test` 共 4178
个测试，全部通过；CommonMark 655/655、GFM 57/59、TOML v1.0
208/208 valid + 489/489 invalid、TOML v1.1 218/218 valid +
487/487 invalid、TOML 序列化往返 208/208（v1.0）+
218/218（v1.1）、JSON 抽样对照 95/95 必须解析 + 171/171
必须拒绝（35 个 i_* 已全部记录，见 README 的 JSON 一节）、
JSON↔TOML 互转 42 个测试 + JSON fuzz（2000 变异 + 1000
互转变异 + 200 生成文档）、JSON Schema 校验 383 个测试 +
正则引擎 24 个测试、YAML 1.2 核心子集抽样 52 个用例全部通过。

## 版本决策（待 fan 定，不要悄悄改）

- 当前版本：`0.27.0`（`moon.mod`、`src/moonmark.mbt` 的
  `version()`、README、`CHANGELOG.md` 里的 `## 0.27.0` 小节，
  四处一致）。
- **建议：首个公开发布用 `0.28.0`，不要用 `1.0.0`。**
  理由：
  1. MoonBit 官方文档明确写着：`1.0.0` 及以上版本在
     MoonBit 1.0 之前**不支持发布**（见
     https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
     的 Name 一节）。现在升 1.0.0 会被注册表拒绝。
  2. `0.27.0` 从未发布过，没人依赖它；自 0.27.0 以来新增
     了 YAML 解析器（新功能，按 semver 应升 minor），还改
     了导入路径（主包挪进 `src/`，发布前改动，无现有用户
     受影响），升到 0.28.0 干净。
  3. `CHANGELOG.md` 顶部已有 `## Unreleased` 小节，收录
     了 0.27.0 之后的第 126–136 轮；定下版本号后把它改
     名成 `## 0.28.0 — <发布日期>` 即可。
- 如果 fan 选 `0.28.0`，要改 5 处（缺一不可）：
  1. `moon.mod` 里的 `version = "0.28.0"`
  2. `src/moonmark.mbt` 里 `version()` 返回 `"0.28.0"`
  3. `README.md` 与 `README.mbt.md` 里的“当前版本 v0.27.0”
     改成 v0.28.0（两处须保持一致）
  4. `CHANGELOG.md` 顶部的 `## Unreleased` 改成
     `## 0.28.0 — <发布日期>`
  5. 本清单里所有 `0.27.0` 改成 `0.28.0`
- 如果 fan 坚持用 `0.27.0` 发布：把 `CHANGELOG.md`
  顶部的 `## Unreleased` 删掉即可（其余内容不动，因为
  0.27.0 小节已经在文件里，126–136 轮自然并入该版本）。
- 定下版本后：`git tag v<版本号>`（如 `v0.28.0`），tag
  须与 `moon.mod` 的版本号一致。

## 发布前检查（本地可完成）

- [x] `moon test` 全部通过（CommonMark 655/655，当前 4178 个测试）
- [x] `moon check --deny-warn` 干净（0 错误，0 警告）
- [x] `moon fmt` 已跑过，`moon info` 已更新 `.mbti`（第 137 轮
      跑过，`.mbti` 无变化，公开 API 未动）
- [x] `moon.mod` 的 `version` 与 `src/moonmark.mbt` 的 `version()`
  一致（当前 `0.27.0`）
- [x] `moon.mod` 元数据完整：`name` 以用户名开头
  （`yuxuan-fan/moonmark`，符合 mooncakes 要求）、`repository`
  指向公开仓库、`license` 为 SPDX 的 `MIT`、`readme` 指向
  `README.mbt.md`、`description` 已补上 YAML/正则/文档差异、
  `keywords` 已补 `yaml`/`regex`/`diff`（第 137 轮修）
- [x] `CHANGELOG.md` 有新版本的条目（顶部 `## Unreleased`
  收录第 126–136 轮；定下版本号后改名，见上）
- [x] `README.mbt.md` 里的数字是最新的（测试数、性能数字、
  版本号），且与 `README.md` 完全一致（`python3
  scripts/check_readme.py` 验证，含 `--verify-tests` 时
  还会实跑 `moon test` 核对测试总数；第 137 轮通过）
- [x] `demo/moonmark.js` 已用最新代码重建（`sh demo/build.sh`，
  第 137 轮重建后无变化，演示页已是最新）
- [x] `moon package --list` 核对过发布包内容：173 个文件，
  含源码、测试、demo、examples、scripts；`.github/`、
  `.githooks/` 等点号开头目录按默认规则排除；`_build/`
  恒排除。包里最大的单文件是 `demo/moonmark.js`（约 1.4 MB，
  可由 `sh demo/build.sh` 重新生成）。未发现会卡住发布的
  文件问题。
- [ ] `git status` 干净；所有改动已提交（本地提交，不推送；
      第 137 轮的改动目前还在工作区，待提交）
- [ ] `moon publish --dry-run` 通过（只校验元数据，不发布；
      注意：**即使 dry-run 也需要先 `moon login`**。第 137 轮
      实测：未登录时报错 Registry login is required（提示跑
      moon login），除登录外没有其他问题被发现）

## 发布步骤（需要 fan 本人操作）

> 前置条件：本地仓库须先推送到 GitHub。截至第 137 轮，
> 本地 HEAD 是第 136 轮提交（312 个提交），GitHub 上还是
> 第 135 轮（311 个提交），差 1 轮——按每轮推一次的约定，
> 先把第 136 轮推上去（一次审批），再发布。

0. **推送到 GitHub**：确认
   `https://github.com/yuxuan-fan/moonmark` 的最新提交
   与本地一致（第 136 轮，`29208d5`）。mooncakes 要求
   模块的 `repository` 字段指向公开仓库。
1. **定版本号**：建议 `0.28.0`（见上）。定下后按上面 5 处
   改，改完跑 `moon test` 与
   `python3 scripts/check_readme.py --verify-tests` 确认
   全过，再提交。
2. **打 tag**（可选但推荐）：`git tag v0.28.0`（版本号须与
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
   `moon add yuxuan-fan/moonmark@0.28.0`（版本号按实际
   填写），确认能下载、能 `moon check`。

## 发布后

- [ ] 在 mooncakes 页面确认版本号、README、LICENSE 显示正常
- [ ] 把发布结果记到 `CHANGELOG.md` 顶部（发布日期）
- [ ] 下一个开发版本开始时，把 `moon.mod` 的 `version` 升到
  下一个开发版本号（如 `0.29.0`），并在 `CHANGELOG.md` 里
  新开一个 `Unreleased` 小节
