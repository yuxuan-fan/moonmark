#!/usr/bin/env python3
"""Split a `--- <path> ---` framed output stream into files.

Usage: python3 scripts/split_site_output.py INPUT_FILE OUTPUT_DIR

Reads the framed output produced by `moon run
examples/docs-workflow` (or `examples/docs-site`), writes each
file under OUTPUT_DIR (creating it), and prints the file list
(one path per line) to stdout. A `--- path ---` line starts a
new file; everything until the next framing line is that
file's content (including its trailing newline).
"""

import sys
from pathlib import Path


def main():
    if len(sys.argv) < 3:
        print("usage: split_site_output.py INPUT_FILE OUTPUT_DIR",
              file=sys.stderr)
        return 1
    input_file = Path(sys.argv[1])
    output_dir = Path(sys.argv[2])
    output_dir.mkdir(parents=True, exist_ok=True)
    current = None
    written = []
    with input_file.open(encoding="utf-8") as f:
        for line in f:
            if line.startswith("--- ") and line.rstrip().endswith(" ---"):
                name = line.strip()[4:-4].strip()
                current = output_dir / name
                current.parent.mkdir(parents=True, exist_ok=True)
                current.write_text("", encoding="utf-8")
                written.append(name)
            elif current is not None:
                with current.open("a", encoding="utf-8") as out:
                    out.write(line)
    for name in written:
        print(name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
