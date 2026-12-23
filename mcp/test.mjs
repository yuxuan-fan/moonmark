#!/usr/bin/env node
// Smoke test: drive server.mjs over stdio the way an MCP client
// does — initialize, ping, tools/list, and two tools/call
// round-trips — and check the replies.
import { spawn } from "node:child_process";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const proc = spawn(process.execPath, [join(here, "server.mjs")], {
  stdio: ["pipe", "pipe", "inherit"],
});

const requests = [
  {
    jsonrpc: "2.0",
    id: 1,
    method: "initialize",
    params: {
      protocolVersion: "2025-06-18",
      capabilities: {},
      clientInfo: { name: "smoke", version: "1" },
    },
  },
  { jsonrpc: "2.0", method: "notifications/initialized" },
  { jsonrpc: "2.0", id: 2, method: "ping" },
  { jsonrpc: "2.0", id: 3, method: "tools/list" },
  {
    jsonrpc: "2.0",
    id: 4,
    method: "tools/call",
    params: {
      name: "render_chat",
      arguments: { markdown: "hi <script>x</script> **b**" },
    },
  },
  {
    jsonrpc: "2.0",
    id: 5,
    method: "tools/call",
    params: {
      name: "config_convert",
      arguments: { input: "a: 1\n", from: "yaml", to: "json" },
    },
  },
];
for (const r of requests) proc.stdin.write(JSON.stringify(r) + "\n");
proc.stdin.end();

let out = "";
proc.stdout.on("data", (d) => (out += d));
await new Promise((resolve) => proc.on("close", resolve));

const replies = out
  .trim()
  .split("\n")
  .map((l) => JSON.parse(l));
const byId = new Map(replies.map((r) => [r.id, r]));
function check(cond, what) {
  if (!cond) {
    console.error("FAIL:", what);
    console.error(out);
    process.exit(1);
  }
}
check(byId.get(1)?.result?.serverInfo?.name === "moonmark", "initialize");
check(
  JSON.stringify(byId.get(2)?.result) === "{}",
  "ping replies with empty result",
);
check(byId.get(3)?.result?.tools?.length === 5, "tools/list has 5 tools");
check(
  byId.get(4)?.result?.content?.[0]?.text?.includes("&lt;script&gt;"),
  "render_chat escapes raw HTML",
);
check(
  // config_convert returns a JSON envelope: {"ok":true,...,"output":...}
  byId.get(5)?.result?.content?.[0]?.text?.includes('\\"a\\": 1'),
  "config_convert yaml->json",
);
console.log("mcp smoke tests passed");
