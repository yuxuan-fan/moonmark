// Smoke test: load extension.js with a stubbed `vscode` module and
// exercise activation, preview rendering, lint diagnostics and the
// TOC / word-count commands against the real bundled engine.
// Run `node build.mjs` first so lib/moonmark.cjs exists.
import assert from "node:assert";
import { createRequire } from "node:module";
import Module from "node:module";

const commands = new Map();
const messages = [];
let panel = null;
let diagnosticsSet = null;

class Range {
  constructor(sl, sc, el, ec) { Object.assign(this, { sl, sc, el, ec }); }
}
class Diagnostic {
  constructor(range, message, severity) { Object.assign(this, { range, message, severity }); }
}

const md = [
  "# Title",
  "",
  "Hello ~~world~~ [link](https://example.com) ![img]()",
  "",
  "### Skipped a level",
  "",
  "| a | b |",
  "| - | - |",
  "| 1 | 2 |",
  "",
  "```js",
  "const x = 1;",
  "```",
  "",
].join("\n");

const doc = {
  languageId: "markdown",
  fileName: "/tmp/notes.md",
  uri: { scheme: "file", fsPath: "/tmp/notes.md", toString: () => "file:///tmp/notes.md" },
  lineCount: md.split("\n").length,
  getText: () => md,
  lineAt: (n) => ({ text: md.split("\n")[n] }),
};
let inserted = null;
const editor = {
  document: doc,
  selection: { active: { line: 0, character: 0 } },
  edit: async (fn) => fn({ insert: (_pos, text) => { inserted = text; } }),
};

const vscodeStub = {
  Range,
  Diagnostic,
  DiagnosticSeverity: { Warning: 1 },
  ViewColumn: { Beside: 2 },
  Uri: {
    file: (p) => ({ scheme: "file", fsPath: p, toString: () => "file://" + p }),
    parse: (s) => ({ toString: () => s }),
  },
  workspace: {
    getConfiguration: () => ({ get: (_key, fallback) => fallback }),
    workspaceFolders: [],
    textDocuments: [doc],
    onDidOpenTextDocument: () => ({}),
    onDidSaveTextDocument: () => ({}),
    onDidChangeTextDocument: () => ({}),
    onDidCloseTextDocument: () => ({}),
    onDidChangeConfiguration: () => ({}),
  },
  window: {
    activeTextEditor: editor,
    showInformationMessage: (m) => messages.push(m),
    createWebviewPanel: (_type, _title, _col, _opts) => {
      panel = {
        webview: {
          html: "",
          cspSource: "vscode-webview:",
          asWebviewUri: (u) => u,
          onDidReceiveMessage: () => {},
        },
        reveal: () => {},
        onDidDispose: () => {},
      };
      return panel;
    },
  },
  commands: { registerCommand: (id, fn) => { commands.set(id, fn); return {}; } },
  languages: {
    createDiagnosticCollection: () => ({
      set: (_uri, items) => { diagnosticsSet = items; },
      get: () => diagnosticsSet,
      delete: () => {},
      dispose: () => {},
    }),
  },
  env: { openExternal: () => {} },
};

const originalLoad = Module._load;
Module._load = function (request, ...rest) {
  if (request === "vscode") return vscodeStub;
  return originalLoad.call(this, request, ...rest);
};
const require = createRequire(import.meta.url);
const ext = require("../extension.js");
Module._load = originalLoad;

const context = { subscriptions: [] };
ext.activate(context);
assert.deepEqual(
  [...commands.keys()].sort(),
  ["moonmark.insertToc", "moonmark.lint", "moonmark.openPreview", "moonmark.wordCount"]
);

// Activation lints already-open documents: empty image + heading jump.
assert.ok(Array.isArray(diagnosticsSet) && diagnosticsSet.length >= 2,
  `expected >=2 diagnostics, got ${JSON.stringify(diagnosticsSet)}`);
assert.ok(diagnosticsSet.every((d) => d.source === "moonmark" && d.code));
assert.ok(diagnosticsSet.some((d) => d.code === "empty-link"));
assert.ok(diagnosticsSet.some((d) => d.code === "heading-jump"));

// Preview renders GFM (strikethrough, table) + highlighted code.
commands.get("moonmark.openPreview")();
assert.ok(panel && panel.webview.html.includes("<del>world</del>"), "GFM strikethrough");
assert.ok(panel.webview.html.includes("<table>"), "GFM table");
assert.ok(panel.webview.html.includes('class="tok-k"'), "code highlighting");
assert.ok(panel.webview.html.includes("Content-Security-Policy"), "CSP present");

// TOC + word count + lint commands.
await commands.get("moonmark.insertToc")();
assert.ok(inserted && inserted.includes("[Title](#title)"), `TOC inserted: ${inserted}`);
commands.get("moonmark.wordCount")();
assert.ok(messages.some((m) => /words/.test(m)), "word count message");
commands.get("moonmark.lint")();
assert.ok(messages.some((m) => /moonmark lint:/.test(m)), "lint message");

ext.deactivate();
console.log("vscode extension smoke: ok");
