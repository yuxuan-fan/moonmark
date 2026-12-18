# 发布检查清单（mooncakes）

维护者发布新版本到 mooncakes 前的核对清单。当前版本 `0.30.0`；
`moon test` 当前 4553 个测试，全部通过。合规对照数字见
[README.md](README.md) 的「合规对照」一节。

## 版本

- 版本号四处一致：`moon.mod` 的 `version`、`src/moonmark.mbt`
  的 `version()`、README 的「当前版本」、CHANGELOG 顶部小节。
- 不要用 `1.0.0`：MoonBit 官方文档说明 `1.0.0` 及以上版本在
  MoonBit 1.0 之前不支持发布到注册表。
- 发布后打 tag：`git tag v<version>`，与 `moon.mod` 一致。

## 发布前检查

- [ ] `moon test` 全部通过
- [ ] `moon check --deny-warn` 干净（0 错误，0 警告）
- [ ] `moon fmt` 已跑过，`moon info` 已更新 `.mbti`
- [ ] `python3 scripts/check_readme.py --verify-tests` 通过
      （README 两份一致、版本号一致、合规数字与测试总数
      与实测一致）
- [ ] `moon.mod` 元数据完整：`name`、`version`、`repository`、
      `license`、`readme`、`description`、`keywords`
- [ ] 第三方资料声明齐全：`THIRD_PARTY_NOTICES.md` 覆盖仓库内
      全部内嵌第三方测试数据、数据表与浏览器包内编译进的
      MoonBit 标准库代码；新增内嵌资料时同步更新该文件与
      README 的第三方清单
- [ ] `sh demo/build.sh` 重建演示包并同步 `docs/`
      （含 LICENSE 与 THIRD_PARTY_NOTICES.md 副本）
- [ ] `moon package --list` 核对发布包内容无误
- [ ] CHANGELOG 顶部有新版本条目

## 发布

```sh
moon login            # 登录 mooncakes（模块名以用户名开头）
moon publish --dry-run
moon publish
```

发布后在 <https://mooncakes.io/> 搜索 `yuxuan-fan/moonmark`
确认新版本可见，并在干净目录验证安装：

```sh
moon add yuxuan-fan/moonmark
```

## 公开演示页

- 地址：<https://yuxuan-fan.github.io/moonmark/>
- 部署：仓库 main 分支 `docs/` 目录（GitHub Pages）；
  `demo/build.sh` 重建后自动同步，改演示页不用手动维护两份。
