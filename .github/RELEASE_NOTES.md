## moonmark v0.36.1 — GitHub Action, MCP server, English README

MoonBit 写的 CommonMark Markdown 解析器 + HTML 渲染器，附 TOML / JSON /
YAML 1.2 解析与互转、JSON Schema 校验和 ECMA-262 正则引擎。

本版新增：GitHub Action（`uses: yuxuan-fan/moonmark@v0.36.1`，
在 CI 里查 Markdown lint、相对断链、标题跳级）、MCP server
（安全渲染、HTML 转 Markdown、lint、目录、配置转换五工具）、
合规与安全对照页（CommonMark 655 例与主流解析器同机实测）、
英文 README，npm 包新增 `renderChat` 安全渲染入口。
VS Code 扩展附 `moonmark-0.36.1.vsix`、WebAssembly 组件附
`moonmark.component.wasm`。二进制、库版本与 mooncakes 发布版均为 0.36.1
（npm 版随后跟上）。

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
- `moon test`：4713 个测试全部通过

### 链接

- 在线编辑器：https://yuxuan-fan.github.io/moonmark/
- 使用指南：https://yuxuan-fan.github.io/moonmark/guide.html
- mooncakes：https://mooncakes.io/docs/yuxuan-fan/moonmark
- 作为库安装：`moon add yuxuan-fan/moonmark`（JS/TS：`npm install moonmark`）
