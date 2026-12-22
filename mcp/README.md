# moonmark MCP server

Stdio MCP server exposing `render_chat`, `html_to_markdown`, `lint`,
`toc`, `config_convert`.

Claude Code / Cursor config (from a clone of this repo):

```json
{ "mcpServers": { "moonmark": {
  "command": "node",
  "args": ["/path/to/moonmark/mcp/server.mjs"] } } }
```
