# mooncakes 发布检查清单

> 只准备、不发布。发布本身（`moon publish`）需要 fan 确认，并
> 且要求先把仓库推送到 GitHub 公开仓库（见第 3 步）。

当前版本：`0.27.0`；`moon test` 共 10771 个测试，全部通过；
CommonMark 655/655、GFM 57/59、TOML v1.0 208/208 valid +
489/489 invalid、TOML v1.1 218/218 valid + 487/487 invalid、
TOML 序列化往返 208/208（v1.0）+ 218/218（v1.1）、JSON
抽样对照 95/95 必须解析 + 171/171 必须拒绝（35 个 i_* 已全部
记录，见 README 的 JSON 一节）、JSON↔TOML 互转 42 个
测试 + JSON fuzz（2000 变异 + 1000 互转变异 + 200 生成文档）、
JSON Schema 校验 160 个测试 + 正则引擎 24 个测试。

## 发布前检查（本地可完成）

- [ ] `moon test` 全部通过（CommonMark 655/655，当前 10771 个测试）
- [ ] `moon check --deny-warn` 干净（0 错误，0 警告）
- [ ] `moon fmt` 已跑过，`moon info` 已更新 `.mbti`
- [ ] `moon.mod` 的 `version` 与 `src/moonmark.mbt` 的 `version()`
  一致（当前 `0.27.0`）
- [ ] `CHANGELOG.md` 有新版本的条目
- [ ] `README.mbt.md` 里的数字是最新的（测试数、性能数字、
  版本号），且与 `README.md` 完全一致（`python3
  scripts/check_readme.py` 验证，含 `--verify-tests` 时
  还会实跑 `moon test` 核对测试总数）
- [ ] `demo/moonmark.js` 已用最新代码重建（`sh demo/build.sh`），
  演示页本地服务能打开（`cd demo && python3 -m http.server`）
- [ ] `git status` 干净；所有改动已提交（本地提交，不推送）
- [ ] `moon publish --dry-run` 通过（只校验元数据，不发布；
  注意：即使 dry-run 也需要先 `moon login`，见下一步）

## 发布步骤（需要 fan 确认后执行）

1. **推送到 GitHub**：把本地仓库推送到
   `https://github.com/yuxuan-fan/moonmark`（公开仓库）。
   mooncakes 要求模块的 `repository` 字段指向公开仓库。
2. **打 tag**（可选但推荐）：`git tag v0.27.0 && git push --tags`，
   与 `moon.mod` 的版本号一致。
3. **登录 mooncakes**：`moon login`（需要 fan 的 MoonBit 账号，
   浏览器里完成授权；Muse 不碰账号密码）。
4. **发布**：在项目根目录跑 `moon publish`。首次发布后，
   在 <https://mooncakes.io/> 搜索 `yuxuan-fan/moonmark`
   确认能看到新版本。
5. **验证安装**：找一个干净目录跑
   `moon add yuxuan-fan/moonmark@0.27.0`，确认能下载、能
   `moon check`。

## 发布后

- [ ] 在 mooncakes 页面确认版本号、README、LICENSE 显示正常
- [ ] 把发布结果记到 `CHANGELOG.md` 顶部（发布日期）
- [ ] 下一个开发版本开始时，把 `moon.mod` 的 `version` 升到
  下一个开发版本号（如 `0.28.0`），并在 `CHANGELOG.md` 里
  新开一个 `Unreleased` 小节
