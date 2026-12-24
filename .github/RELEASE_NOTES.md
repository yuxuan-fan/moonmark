## moonmark v0.36.2 — 性能优化、Action 修复、MCP 注册准备

MoonBit 写的 CommonMark Markdown 解析器 + HTML 渲染器，附 TOML / JSON /
YAML 1.2 解析与互转、JSON Schema 校验和 ECMA-262 正则引擎。

本版：JS 构建渲染性能约快 20%（100 KB 文档 CommonMark 约
22.2 ms → 约 17.5 ms，GFM 约 28.0 ms → 约 23 ms，同机同法中位数，
输出不变）；GitHub Action 检查脚本不再误扫构建产物/隐藏目录与
代码块内链接示例，畸形编码与符号链接环不再崩溃/死循环；
MCP server 补注册表元数据并修 `ping` 协议缺陷。
GitHub Action：`uses: yuxuan-fan/moonmark@v0.36.2`。
VS Code 扩展附 `moonmark-0.36.2.vsix`、WebAssembly 组件附
`moonmark.component.wasm`。二进制、库版本与 mooncakes 发布版均为 0.36.2
（npm 版停在 0.35.0，随后跟上）。

### 下载

| 平台 | 文件 |
| --- | --- |
| Linux x86-64 | `moonmark-linux-x64` |
| macOS Apple Silicon | `moonmark-macos-arm64` |
| Windows x86-64 | `moonmark-windows-x64.exe` |

单文件二进制，不依赖 MoonBit 运行时。下载后（Linux / macOS 先
`chmod +x`）：

```sh
./moonmark-linux-x64 render --gfm "# Hello *world*"
./moonmark-linux-x64 version
```

校验和见 `SHA256SUMS.txt`。二进制内含 MoonBit 核心标准库代码，
许可见随附的 `LICENSE` 与 `THIRD_PARTY_NOTICES.md`。

### 合规数字（实测，测试在仓库里）

- CommonMark 0.31.2：655 / 655
- GFM 专属示例：59 / 59（按 cmark-gfm 上游归一化比对）
- YAML 1.2：yaml-test-suite 343 个逐字嵌入用例全部通过
- `moon test`：4714 个测试全部通过

### 链接

- 在线编辑器：https://yuxuan-fan.github.io/moonmark/
- 使用指南：https://yuxuan-fan.github.io/moonmark/guide.html
- mooncakes：https://mooncakes.io/docs/yuxuan-fan/moonmark
- 作为库安装：`moon add yuxuan-fan/moonmark`（JS/TS：`npm install moonmark`）
