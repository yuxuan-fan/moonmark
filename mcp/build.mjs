#!/usr/bin/env node
// Prepare the moonmark-mcp npm package for publishing: copy the
// engine bundle and the license files next to server.mjs, so the
// published package is self-contained. The copies are generated
// (listed in .gitignore) and must not be committed; server.mjs
// falls back to ../npm/moonmark.mjs when they are absent, which
// is the layout in a repository clone.
import { copyFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..");

copyFileSync(join(root, "npm", "moonmark.mjs"), join(here, "moonmark.mjs"));
copyFileSync(join(root, "LICENSE"), join(here, "LICENSE"));
copyFileSync(
  join(root, "THIRD_PARTY_NOTICES.md"),
  join(here, "THIRD_PARTY_NOTICES.md"),
);
console.log("copied moonmark.mjs + LICENSE + THIRD_PARTY_NOTICES.md into mcp/");
