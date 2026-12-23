#!/usr/bin/env node
// moonmark MCP server (stdio).
//
// Exposes five tools over the Model Context Protocol:
// render_chat, html_to_markdown, lint, toc, config_convert.
// No network, no file access: every tool is a pure function of
// its arguments.
//
// The engine is the moonmark JS bundle. In a clone of the
// repository it is loaded from ../npm/moonmark.mjs; in the
// published moonmark-mcp package the same bundle sits next to
// this file (copied in by build.mjs at publish time).
import { createInterface } from "node:readline";

let mm;
try {
  mm = await import("./moonmark.mjs");
} catch {
  mm = await import("../npm/moonmark.mjs");
}

const VERSION = "0.36.2";

const tools = [
  {
    name: "render_chat",
    description:
      "Safely render untrusted Markdown (GFM, raw HTML escaped, dangerous links dropped)",
    inputSchema: {
      type: "object",
      properties: { markdown: { type: "string" } },
      required: ["markdown"],
    },
  },
  {
    name: "html_to_markdown",
    description: "Convert HTML to Markdown",
    inputSchema: {
      type: "object",
      properties: { html: { type: "string" } },
      required: ["html"],
    },
  },
  {
    name: "lint",
    description: "Lint Markdown (7 rules)",
    inputSchema: {
      type: "object",
      properties: { markdown: { type: "string" } },
      required: ["markdown"],
    },
  },
  {
    name: "toc",
    description: "Table of contents from Markdown headings",
    inputSchema: {
      type: "object",
      properties: { markdown: { type: "string" } },
      required: ["markdown"],
    },
  },
  {
    name: "config_convert",
    description: "Convert YAML/TOML/JSON config",
    inputSchema: {
      type: "object",
      properties: {
        input: { type: "string" },
        from: { type: "string", enum: ["yaml", "toml", "json"] },
        to: { type: "string", enum: ["yaml", "toml", "json"] },
      },
      required: ["input", "from", "to"],
    },
  },
];

function callTool(name, args = {}) {
  switch (name) {
    case "render_chat":
      return mm.renderChat(args.markdown || "");
    case "html_to_markdown":
      return mm.htmlToMarkdown(args.html || "");
    case "lint":
      return mm.lint(args.markdown || "");
    case "toc":
      return mm.toc(args.markdown || "");
    case "config_convert":
      return mm.configConvert(args.input || "", args.from, args.to);
    default:
      throw new Error("unknown tool " + name);
  }
}

const rl = createInterface({ input: process.stdin });
rl.on("line", (line) => {
  if (!line.trim()) return;
  let req;
  try {
    req = JSON.parse(line);
  } catch {
    return;
  }
  const send = (obj) => process.stdout.write(JSON.stringify(obj) + "\n");
  const reply = (result) => send({ jsonrpc: "2.0", id: req.id, result });

  if (req.method === "initialize") {
    reply({
      protocolVersion: req.params?.protocolVersion || "2024-11-05",
      capabilities: { tools: {} },
      serverInfo: { name: "moonmark", version: VERSION },
    });
  } else if (req.method === "ping") {
    reply({});
  } else if (req.method === "tools/list") {
    reply({ tools });
  } else if (req.method === "tools/call") {
    try {
      const text = callTool(req.params.name, req.params.arguments);
      reply({ content: [{ type: "text", text }] });
    } catch (e) {
      reply({ content: [{ type: "text", text: String(e) }], isError: true });
    }
  } else if (req.id !== undefined) {
    // Notifications (no id) need no response; unknown requests do.
    send({
      jsonrpc: "2.0",
      id: req.id,
      error: { code: -32601, message: "method not found" },
    });
  }
});
