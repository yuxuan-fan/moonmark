// Config converter page glue for moonmark.
//
// The page owns the DOM only: format detection, conversion and
// validation are computed by the MoonBit module (demo/demo.mbt,
// loaded by engine.js as WebAssembly where supported, JavaScript
// otherwise) through moonmark_config_convert /
// moonmark_config_validate — the same config_convert /
// config_validate the CLI --convert / --config-check run.

import {
  moonmark_config_convert,
  moonmark_config_validate,
  moonmark_engine_kind,
} from "./engine.js?v=20261221";

const $ = (id) => document.getElementById(id);
const NAMES = { json: "JSON", toml: "TOML", yaml: "YAML" };
const EXT = { json: "json", toml: "toml", yaml: "yaml" };

const samples = {
  yaml: {
    to: "toml",
    text: `# moonmark 示例配置
title: moonmark
version: 14
debug: false
tags:
  - markdown
  - yaml
owner:
  name: fan
  admin: true
server:
  host: 127.0.0.1
  port: 8080
`,
  },
  toml: {
    to: "yaml",
    text: `title = "moonmark"
version = 14
tags = ["markdown", "toml"]

[owner]
name = "fan"
admin = true

[server]
host = "127.0.0.1"
port = 8080
`,
  },
  json: {
    to: "yaml",
    text: `{
  "title": "moonmark",
  "version": 14,
  "tags": ["markdown", "json"],
  "owner": { "name": "fan", "admin": true },
  "server": { "host": "127.0.0.1", "port": 8080 }
}
`,
  },
  invalid: {
    to: "json",
    text: `title: moonmark
server:
  port: [8080,
  host: 127.0.0.1
`,
  },
};

const defaultSchema = `{
  "type": "object",
  "required": ["title", "server"],
  "properties": {
    "title": { "type": "string" },
    "server": {
      "type": "object",
      "properties": {
        "port": { "type": "integer", "minimum": 1, "maximum": 65535 }
      }
    }
  }
}
`;

let lastOutput = "";
let lastOk = false;
let lastFrom = "";

function setPill(el, ok, text) {
  el.textContent = text;
  el.className = "pill " + (ok ? "good" : "bad");
}

function run() {
  const input = $("config-input").value;
  if (input.trim() === "") {
    // Empty input is a starting state, not a conversion
    // error (it used to report a misleading TOML complaint).
    lastOk = false;
    lastOutput = "";
    $("config-detected").textContent = "";
    $("config-input-fmt").textContent = "";
    $("config-output-fmt").textContent =
      "· " + NAMES[$("config-to").value];
    const out = $("config-output");
    out.classList.remove("error");
    out.textContent = "（在左侧粘贴或打开 YAML / TOML / JSON 配置，这里显示转换结果）";
    setPill($("config-status"), true, "等待输入");
    $("config-copy").disabled = true;
    $("config-download").disabled = true;
    runSchema();
    return;
  }
  const from = $("config-from").value;
  const to = $("config-to").value;
  const t0 = performance.now();
  const result = JSON.parse(moonmark_config_convert(input, from, to));
  const ms = performance.now() - t0;
  const out = $("config-output");
  lastOk = result.ok;
  lastFrom = result.from;
  $("config-detected").textContent =
    from === "auto" && input.trim() !== ""
      ? `已识别为 ${NAMES[result.from] || result.from}`
      : "";
  $("config-input-fmt").textContent =
    "· " + (NAMES[result.from] || result.from);
  $("config-output-fmt").textContent = "· " + NAMES[to];
  if (result.ok) {
    lastOutput = result.output;
    out.classList.remove("error");
    out.textContent = result.output;
    setPill(
      $("config-status"),
      true,
      `转换成功 ${NAMES[result.from]} → ${NAMES[to]}（${ms.toFixed(2)} ms）`,
    );
  } else {
    lastOutput = "";
    out.classList.add("error");
    out.textContent = result.error;
    setPill($("config-status"), false, "转换失败，见输出区错误信息");
  }
  $("config-copy").disabled = !lastOk;
  $("config-download").disabled = !lastOk;
  runSchema(result.from);
}

function runSchema(detectedFrom) {
  const box = $("config-schema-box");
  if (box.hidden) return;
  const input = $("config-input").value;
  const from = $("config-from").value;
  const schema = $("config-schema").value;
  const pill = $("config-schema-status");
  if (schema.trim() === "" || input.trim() === "") {
    setPill(pill, true, "填入配置与 Schema 后自动校验");
    return;
  }
  const result = JSON.parse(
    moonmark_config_validate(input, from, schema),
  );
  if (!result.ok) {
    setPill(pill, false, "校验无法进行：" + result.error);
  } else if (result.errors.length === 0) {
    setPill(pill, true, "Schema 校验通过");
  } else {
    setPill(
      pill,
      false,
      `Schema 校验不通过（${result.errors.length} 处）：` +
        result.errors.join("；"),
    );
  }
  void detectedFrom;
}

function loadSample(name) {
  const sample = samples[name];
  if (!sample) return;
  document
    .querySelectorAll("#config-samples button")
    .forEach((b) => b.classList.toggle("active", b.dataset.sample === name));
  $("config-input").value = sample.text;
  $("config-from").value = "auto";
  $("config-to").value = sample.to;
  run();
}

function applyTheme(theme) {
  document.documentElement.setAttribute("data-theme", theme);
  $("theme-toggle").textContent = theme === "dark" ? "☀️ 浅色" : "🌙 深色";
  try {
    localStorage.setItem("moonmark-theme", theme);
  } catch (e) {
    /* ignore */
  }
}

$("config-input").addEventListener("input", run);
$("config-from").addEventListener("change", run);
$("config-to").addEventListener("change", run);
$("config-schema").addEventListener("input", () => runSchema());
$("config-schema-toggle").addEventListener("change", (e) => {
  $("config-schema-box").hidden = !e.target.checked;
  if (e.target.checked && $("config-schema").value === "") {
    $("config-schema").value = defaultSchema;
  }
  run();
});
document.querySelectorAll("#config-samples button").forEach((b) => {
  b.addEventListener("click", () => loadSample(b.dataset.sample));
});
$("config-swap").addEventListener("click", () => {
  if (!lastOk) return;
  const to = $("config-to").value;
  $("config-input").value = lastOutput;
  $("config-from").value = to;
  // Swap back to the format the input was actually read as,
  // not a guessed one (JSON output used to swap to YAML).
  $("config-to").value = lastFrom && lastFrom !== to ? lastFrom : "yaml";
  run();
});
$("config-open").addEventListener("click", () => $("config-file").click());
$("config-file").addEventListener("change", (e) => {
  const file = e.target.files[0];
  if (!file) return;
  file.text().then((text) => {
    $("config-input").value = text;
    $("config-from").value = "auto";
    run();
  });
  e.target.value = "";
});
$("config-copy").addEventListener("click", async () => {
  if (!lastOk) return;
  try {
    await navigator.clipboard.writeText(lastOutput);
    setPill($("config-status"), true, "已复制到剪贴板");
  } catch (e) {
    setPill($("config-status"), false, "复制失败，请手动选中输出复制");
  }
});
$("config-download").addEventListener("click", () => {
  if (!lastOk) return;
  const to = $("config-to").value;
  const blob = new Blob([lastOutput], { type: "text/plain;charset=utf-8" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = "config." + EXT[to];
  a.click();
  URL.revokeObjectURL(url);
});
$("theme-toggle").addEventListener("click", () => {
  const next =
    document.documentElement.getAttribute("data-theme") === "dark"
      ? "light"
      : "dark";
  applyTheme(next);
});
applyTheme(document.documentElement.getAttribute("data-theme") || "light");

$("engine-kind").textContent =
  moonmark_engine_kind === "wasm"
    ? "WebAssembly（wasm-gc）"
    : "JavaScript（此浏览器不支持 wasm-gc，已回退）";
loadSample("yaml");

// Smoke checks: the exports behave as the page expects.
console.assert(
  JSON.parse(moonmark_config_convert("a: 1\n", "auto", "toml")).output ===
    "a = 1\n",
  "moonmark_config_convert yaml->toml smoke check failed",
);
console.assert(
  JSON.parse(moonmark_config_convert("a = 1\n", "auto", "json")).from ===
    "toml",
  "moonmark_config_convert detect smoke check failed",
);
console.assert(
  JSON.parse(moonmark_config_validate("a: 1\n", "auto", "")).errors
    .length === 0,
  "moonmark_config_validate smoke check failed",
);
