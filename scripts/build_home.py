#!/usr/bin/env python3
"""Generate demo/index.html + demo/tools.html from templates + demo/home.md.

The homepage content (hero, badges, metrics, tool descriptions,
footer) is authored in Markdown in demo/home.md and rendered by
moonmark itself (``moon run cmd/main -- --gfm``) at build time;
each ``<!-- section:NAME -->`` block is injected into the template
at its ``{{home:NAME}}`` placeholder. Interactive editor/tool
widgets stay hand-written in the template. Deterministic: same
inputs, same output. Run from anywhere; paths resolve from the
repository root. demo/build.sh calls this before syncing docs/.
"""
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SECTION = re.compile(r"<!-- section:([a-z0-9-]+) -->")
PLACEHOLDER = re.compile(r"\{\{home:([a-z0-9-]+)\}\}")


def main() -> int:
    home_md = (ROOT / "demo/home.md").read_text(encoding="utf-8")
    templates = {
        "demo/index.html": (ROOT / "demo/index.template.html").read_text(encoding="utf-8"),
        "demo/tools.html": (ROOT / "demo/tools.template.html").read_text(encoding="utf-8"),
    }
    moon = shutil.which("moon") or str(pathlib.Path.home() / ".moon/bin/moon")
    proc = subprocess.run(
        [moon, "run", "cmd/main", "--", "--gfm", "--", home_md],
        cwd=ROOT, capture_output=True, text=True, timeout=300,
    )
    if proc.returncode != 0:
        sys.stderr.write(proc.stderr)
        return proc.returncode
    # Split the rendered HTML on the section comments, which
    # CommonMark passes through verbatim.
    parts = SECTION.split(proc.stdout)
    sections = {}
    for name, body in zip(parts[1::2], parts[2::2]):
        sections[name] = body.strip("\n")
    wanted = [n for t in templates.values() for n in PLACEHOLDER.findall(t)]
    missing = [n for n in wanted if n not in sections]
    unused = [n for n in sections if n not in set(wanted)]
    if missing or unused:
        sys.stderr.write(
            f"build_home: placeholder/section mismatch "
            f"missing={missing} unused={unused}\n")
        return 1
    for path, template in templates.items():
        out = PLACEHOLDER.sub(lambda m: sections[m.group(1)], template)
        (ROOT / path).write_text(out, encoding="utf-8")
    print(f"pages generated: {', '.join(templates)} "
          f"({len(sections)} sections rendered by moonmark from demo/home.md)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
