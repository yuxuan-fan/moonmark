// moonmark VS Code extension.
//
// Markdown preview (webview) + lint diagnostics + TOC / word-count
// commands, all rendered locally by the bundled moonmark engine
// (lib/moonmark.cjs, copied from ../npm/moonmark.cjs by build.mjs —
// the MoonBit library compiled to JavaScript; MIT, see LICENSE and
// THIRD_PARTY_NOTICES.md). No network access, no telemetry.
"use strict";

const vscode = require("vscode");
const path = require("path");
const moonmark = require("./lib/moonmark.cjs");

const panels = new Map(); // document uri string -> WebviewPanel
let diagnostics = null;
const lintTimers = new Map();

function config() {
  return vscode.workspace.getConfiguration("moonmark");
}

function isMarkdown(doc) {
  return doc && doc.languageId === "markdown";
}

// ---------------------------------------------------------------- preview

function renderHtml(doc) {
  const cfg = config();
  return moonmark.render_options(
    doc.getText(),
    cfg.get("preview.gfm", true),
    cfg.get("preview.highlight", true),
    cfg.get("preview.extra", false),
    cfg.get("preview.math", false)
  );
}

// Rewrite relative <img src> so local images next to the document load
// inside the webview. Absolute URLs, data: URIs and anchors pass through.
function rewriteLocalImages(html, panel, doc) {
  if (doc.uri.scheme !== "file") return html;
  const dir = path.dirname(doc.uri.fsPath);
  return html.replace(/(<img\b[^>]*\bsrc=")([^"]*)(")/gi, (m, pre, src, post) => {
    if (!src || /^(https?:|data:|file:|#|\/)/i.test(src)) return m;
    const file = vscode.Uri.file(path.resolve(dir, decodeURIComponent(src)));
    return pre + panel.webview.asWebviewUri(file).toString() + post;
  });
}

function previewPage(panel, doc) {
  const nonce = Math.random().toString(36).slice(2) + Date.now().toString(36);
  const body = rewriteLocalImages(renderHtml(doc), panel, doc);
  const csp = [
    "default-src 'none'",
    `img-src ${panel.webview.cspSource} https: data:`,
    "style-src 'unsafe-inline'",
    `script-src 'nonce-${nonce}'`,
  ].join("; ");
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta http-equiv="Content-Security-Policy" content="${csp}">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>moonmark preview</title>
<style>${PREVIEW_CSS}</style>
</head>
<body>
<main class="markdown-body">${body}</main>
<script nonce="${nonce}">
const api = acquireVsCodeApi();
document.addEventListener("click", (e) => {
  const a = e.target.closest("a[href]");
  if (!a) return;
  const href = a.getAttribute("href");
  if (href.startsWith("#")) {
    const el = document.getElementById(decodeURIComponent(href.slice(1)));
    if (el) { e.preventDefault(); el.scrollIntoView(); }
    return;
  }
  e.preventDefault();
  api.postMessage({ type: "openLink", href });
});
</script>
</body>
</html>`;
}

function updatePreview(doc) {
  const panel = panels.get(doc.uri.toString());
  if (panel) panel.webview.html = previewPage(panel, doc);
}

function openPreview() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || !isMarkdown(editor.document)) {
    vscode.window.showInformationMessage("moonmark: open a Markdown file first.");
    return;
  }
  const doc = editor.document;
  const key = doc.uri.toString();
  const existing = panels.get(key);
  if (existing) {
    existing.reveal(vscode.ViewColumn.Beside);
    updatePreview(doc);
    return;
  }
  const roots = [];
  if (doc.uri.scheme === "file") {
    roots.push(vscode.Uri.file(path.dirname(doc.uri.fsPath)));
  }
  for (const folder of vscode.workspace.workspaceFolders || []) {
    roots.push(folder.uri);
  }
  const panel = vscode.window.createWebviewPanel(
    "moonmarkPreview",
    `Preview ${path.basename(doc.fileName || "untitled")}`,
    vscode.ViewColumn.Beside,
    { enableScripts: true, retainContextWhenHidden: true, localResourceRoots: roots }
  );
  panels.set(key, panel);
  panel.webview.html = previewPage(panel, doc);
  panel.webview.onDidReceiveMessage((msg) => {
    if (msg && msg.type === "openLink" && /^https?:\/\//i.test(msg.href || "")) {
      vscode.env.openExternal(vscode.Uri.parse(msg.href));
    }
  });
  panel.onDidDispose(() => panels.delete(key));
}

// ------------------------------------------------------------------- lint

// Diagnostics come from moonmark's structured editor report
// ({ lint: [{ line, rule, message }] }), the same data behind
// `moonmark lint` on the CLI.
function lintDocument(doc) {
  if (!isMarkdown(doc)) return;
  if (!config().get("lint.enabled", true)) {
    diagnostics.delete(doc.uri);
    return;
  }
  let report;
  try {
    report = JSON.parse(moonmark.editor(doc.getText()));
  } catch (_) {
    return; // never let a lint failure break editing
  }
  const items = (report.lint || []).map((issue) => {
    const lineNo = Math.min(Math.max((issue.line || 1) - 1, 0), doc.lineCount - 1);
    const text = doc.lineAt(lineNo).text;
    const start = text.length - text.trimStart().length;
    const range = new vscode.Range(lineNo, start, lineNo, Math.max(text.length, start));
    const d = new vscode.Diagnostic(range, issue.message, vscode.DiagnosticSeverity.Warning);
    d.source = "moonmark";
    d.code = issue.rule;
    return d;
  });
  diagnostics.set(doc.uri, items);
}

function scheduleLint(doc) {
  const key = doc.uri.toString();
  clearTimeout(lintTimers.get(key));
  lintTimers.set(key, setTimeout(() => lintDocument(doc), 300));
}

// --------------------------------------------------------------- commands

async function insertToc() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || !isMarkdown(editor.document)) {
    vscode.window.showInformationMessage("moonmark: open a Markdown file first.");
    return;
  }
  const toc = moonmark.toc(editor.document.getText()).trim();
  if (!toc) {
    vscode.window.showInformationMessage("moonmark: no headings found, nothing to insert.");
    return;
  }
  await editor.edit((edit) => edit.insert(editor.selection.active, toc + "\n\n"));
}

function wordCount() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || !isMarkdown(editor.document)) {
    vscode.window.showInformationMessage("moonmark: open a Markdown file first.");
    return;
  }
  const report = JSON.parse(moonmark.editor(editor.document.getText()));
  const headings = (report.outline || []).length;
  vscode.window.showInformationMessage(
    `moonmark: ${report.words} words · ${report.chars} characters (no spaces) · ` +
      `~${report.reading_minutes} min read · ${headings} heading(s)`
  );
}

function lintNow() {
  const editor = vscode.window.activeTextEditor;
  if (!editor || !isMarkdown(editor.document)) {
    vscode.window.showInformationMessage("moonmark: open a Markdown file first.");
    return;
  }
  lintDocument(editor.document);
  const count = (diagnostics.get(editor.document.uri) || []).length;
  vscode.window.showInformationMessage(
    count === 0
      ? "moonmark lint: no issues found."
      : `moonmark lint: ${count} issue(s) — see the Problems panel.`
  );
}

// ------------------------------------------------------------------ setup

function activate(context) {
  diagnostics = vscode.languages.createDiagnosticCollection("moonmark");
  context.subscriptions.push(
    diagnostics,
    vscode.commands.registerCommand("moonmark.openPreview", openPreview),
    vscode.commands.registerCommand("moonmark.insertToc", insertToc),
    vscode.commands.registerCommand("moonmark.wordCount", wordCount),
    vscode.commands.registerCommand("moonmark.lint", lintNow),
    vscode.workspace.onDidOpenTextDocument((doc) => lintDocument(doc)),
    vscode.workspace.onDidSaveTextDocument((doc) => lintDocument(doc)),
    vscode.workspace.onDidChangeTextDocument((e) => {
      if (!isMarkdown(e.document)) return;
      scheduleLint(e.document);
      updatePreview(e.document);
    }),
    vscode.workspace.onDidCloseTextDocument((doc) => diagnostics.delete(doc.uri)),
    vscode.workspace.onDidChangeConfiguration((e) => {
      if (!e.affectsConfiguration("moonmark")) return;
      for (const doc of vscode.workspace.textDocuments) {
        lintDocument(doc);
        updatePreview(doc);
      }
    })
  );
  for (const doc of vscode.workspace.textDocuments) lintDocument(doc);
}

function deactivate() {
  for (const timer of lintTimers.values()) clearTimeout(timer);
  lintTimers.clear();
  panels.clear();
}

// Preview styling follows the active VS Code theme via --vscode-*
// variables, so light and dark themes both work without a setting.
const PREVIEW_CSS = `
body { margin: 0; padding: 24px 32px 48px;
  color: var(--vscode-editor-foreground);
  background: var(--vscode-editor-background);
  font-family: var(--vscode-font-family); font-size: 14px; line-height: 1.65; }
.markdown-body { max-width: 860px; margin: 0 auto; overflow-wrap: break-word; }
h1, h2 { padding-bottom: .3em; border-bottom: 1px solid var(--vscode-panel-border); }
h1 { font-size: 1.9em; } h2 { font-size: 1.5em; } h3 { font-size: 1.25em; }
a { color: var(--vscode-textLink-foreground); text-decoration: none; }
a:hover { text-decoration: underline; }
code { font-family: var(--vscode-editor-font-family); font-size: .92em;
  background: var(--vscode-textCodeBlock-background); padding: .15em .35em; border-radius: 4px; }
pre { background: var(--vscode-textCodeBlock-background); padding: 14px 16px;
  border-radius: 6px; overflow-x: auto; }
pre code { background: none; padding: 0; }
blockquote { margin: 0; padding: 0 1em; opacity: .85;
  border-left: .25em solid var(--vscode-panel-border); }
table { border-collapse: collapse; display: block; overflow-x: auto; }
th, td { border: 1px solid var(--vscode-panel-border); padding: 6px 13px; }
tr:nth-child(2n) { background: var(--vscode-list-hoverBackground); }
img { max-width: 100%; }
hr { border: none; border-top: 1px solid var(--vscode-panel-border); }
input[type="checkbox"] { margin-right: .4em; }
.tok-k { color: var(--vscode-symbolIcon-keywordForeground, #c586c0); }
.tok-s { color: var(--vscode-debugTokenExpression-string, #ce9178); }
.tok-n { color: var(--vscode-debugTokenExpression-number, #b5cea8); }
.tok-c { color: var(--vscode-editorLineNumber-foreground); font-style: italic; }
.math-inline, .math-display { font-style: italic; }
`;

module.exports = { activate, deactivate };
