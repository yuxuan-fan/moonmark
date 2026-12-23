# moonmark MCP server

Stdio MCP server exposing five tools, all pure functions of their
arguments (no network, no file access):

| Tool | What it does |
| --- | --- |
| `render_chat` | Safely render untrusted Markdown (GFM, raw HTML escaped, dangerous links dropped) |
| `html_to_markdown` | Convert HTML to Markdown |
| `lint` | Lint Markdown (7 rules) |
| `toc` | Table of contents from Markdown headings |
| `config_convert` | Convert between YAML / TOML / JSON |

## Use it

From a clone of this repository (Claude Code / Cursor config):

```json
{ "mcpServers": { "moonmark": {
  "command": "node",
  "args": ["/path/to/moonmark/mcp/server.mjs"] } } }
```

Once the `moonmark-mcp` npm package is published, the same server
runs without a clone:

```json
{ "mcpServers": { "moonmark": {
  "command": "npx",
  "args": ["-y", "moonmark-mcp"] } } }
```

## Develop / publish

```sh
node mcp/test.mjs     # smoke test over stdio
node mcp/build.mjs    # copy engine bundle + licenses into mcp/
                      # (generated files, not committed)
```

Registry listing prep is in place but **not yet published**:
`server.json` (official MCP Registry format, name
`io.github.yuxuan-fan/moonmark`) and the matching `mcpName` in
`package.json`. Publishing, in order:

1. `cd mcp && npm publish` (prepublishOnly builds and tests;
   the registry verifies package ownership via `mcpName`).
2. `mcp-publisher login github`, then `mcp-publisher publish`
   from this directory.
