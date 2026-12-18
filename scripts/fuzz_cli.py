#!/usr/bin/env python3
"""External fuzz driver for the moonmark native CLI binary.

Generates random / mutated Markdown and TOML inputs with a fixed
seed, feeds each one to the release binary (as a single argv
argument, the way `scripts/moonmark` does), and checks that the
process exits 0 or 1 within the timeout (1 = the CLI rejected
the input, e.g. invalid TOML) -- i.e. the parsers never
crash or hang on arbitrary bytes. This is the out-of-process
counterpart to `fuzz_test.mbt` (which runs inside `moon test`).

Usage:
    python3 scripts/fuzz_cli.py [BIN] [N]
Defaults: BIN=_build/native/release/build/cmd/main/main.exe, N=1000
(each of Markdown and TOML gets N inputs).

Exit code 0 when every invocation completed in time; non-zero
with the failing input printed otherwise.
"""
import random
import subprocess
import sys

BIN = sys.argv[1] if len(sys.argv) > 1 else (
    "_build/native/release/build/cmd/main/main.exe"
)
N = int(sys.argv[2]) if len(sys.argv) > 2 else 1000

# No NUL here: execve argv cannot carry a NUL byte at all, so a
# CLI driver can never feed one in. NUL inputs are covered by
# the in-process fuzz tests in fuzz_test.mbt instead.
MD_ALPHABET = "abcxyz01 \n\t#*`[]()<>\"'\\/=.,:;!?-_|~^$%&+@{}é中\x7f"
TOML_ALPHABET = "abcxyz01 \n\t=[]{}#\"'\\.,:;!?-_+é\x7f"

MD_SEEDS = [
    "# Title\n\nA *brave* new **world** with [a link](https://example.com) and `code`.\n",
    "- one\n- two\n  - nested\n\n1. first\n2. second\n",
    "> quote\n> > nested\n\n```moonbit\nlet x = 1\n```\n",
    "| a | b |\n| --- | ---: |\n| 1 | 2 |\n",
    "a [ref][r]\n\n[r]: https://example.com\n",
    "~~strike~~ $x^2$\n\nTerm\n: definition\n",
]
TOML_SEEDS = [
    'title = "moonmark"\nversion = 1\nratio = 3.14\nenabled = true\n',
    "[owner]\nname = \"fan\"\n[owner.contact]\nemail = \"fan@example.com\"\n",
    "ports = [8000, 8001]\npoint = { x = 1, y = 2 }\nwhen = 1979-05-27T07:32:00Z\n",
    "[[products]]\nname = \"Hammer\"\nsku = 738594937\n",
    "a.b.c = 1\n\"quoted key\" = 'literal'\n",
    "hex = 0xDEADBEEF\ninf = inf\nnan = nan\n",
]


def mutate(rng, text, alphabet):
    if not text:
        return text
    op = rng.randrange(5)
    i = rng.randrange(len(text))
    if op == 0:
        return text[:i] + text[i + 1:]
    if op == 1:
        return text[:i] + rng.choice(alphabet) + text[i:]
    if op == 2:
        return text[:i] + rng.choice(alphabet) + text[i + 1:]
    if op == 3:
        j = min(len(text), i + rng.randrange(1, 9))
        at = rng.randrange(len(text) + 1)
        return text[:at] + text[i:j] + text[at:]
    return text[:i]


def run(args, timeout=10):
    return subprocess.run(
        args, capture_output=True, timeout=timeout, check=False
    )


def main():
    rng = random.Random(20261209)
    md_ok = toml_ok = 0
    for k in range(N):
        doc = mutate(rng, rng.choice(MD_SEEDS), MD_ALPHABET)
        try:
            r = run([BIN, "--gfm", "--", doc])
        except subprocess.TimeoutExpired:
            print(f"TIMEOUT markdown #{k}: {doc!r}")
            return 1
        if r.returncode not in (0, 1):
            print(f"CRASH markdown #{k} rc={r.returncode}: {doc!r}")
            print(r.stderr.decode("utf-8", "replace")[:500])
            return 1
        md_ok += 1
    for k in range(N):
        doc = mutate(rng, rng.choice(TOML_SEEDS), TOML_ALPHABET)
        try:
            r = run([BIN, "--toml", "--", doc])
        except subprocess.TimeoutExpired:
            print(f"TIMEOUT toml #{k}: {doc!r}")
            return 1
        if r.returncode not in (0, 1):
            print(f"CRASH toml #{k} rc={r.returncode}: {doc!r}")
            print(r.stderr.decode("utf-8", "replace")[:500])
            return 1
        toml_ok += 1
    print(f"fuzz_cli: {md_ok}/{N} markdown, {toml_ok}/{N} toml inputs OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
