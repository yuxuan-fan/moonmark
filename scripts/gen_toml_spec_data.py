#!/usr/bin/env python3
"""Regenerate moonmark/src/config/toml_spec_data*.mbt from toml-lang/toml-test.

Reads a TOML version case list (tests/files-toml-<version>)
from an extracted toml-test checkout and embeds every case as a
TomlCase: the .toml input plus, for valid cases, the expected
JSON (compacted). Invalid UTF-8 cases (invalid/encoding/*)
cannot live in a MoonBit string literal and are skipped;
*.multi files are generator templates, not cases, and are not
in either version list anyway.

Usage:
  python3 scripts/gen_toml_spec_data.py /tmp/toml-test/toml-test-main [1.0|1.1]

The version defaults to 1.0 (writes toml_spec_data.mbt with
`toml_spec_cases()` and the TomlCase struct); 1.1 writes
toml_spec_data_11.mbt with `toml_spec_cases_11()`, reusing the
TomlCase struct from the 1.0 file.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Tests the toml-test version table excludes from TOML 1.0.0
# (version.go): 1.1 features and two control cases. A pattern
# excludes its exact name and names with a "-NN" suffix
# (bad-hex-esc-01 .. bad-hex-esc-05).
EXCLUDE_1_0 = [
    "valid/string/escape-esc",  # \e
    "valid/string/hex-escape",  # \x..
    "invalid/string/bad-hex-esc",  # \x..
    "valid/datetime/no-seconds",  # times without seconds
    "valid/inline-table/newline",  # newlines in inline tables
    "valid/inline-table/newline-comment",
    "valid/key/empty-05",  # trailing commas in inline tables
    "invalid/control/multi-cr",
    "invalid/control/rawmulti-cr",
]

# The 1.1 list (tests/files-toml-1.1.0) needs no version
# exclusions: it already omits the 1.0-only spec examples, and
# the cases that changed validity between versions (no-seconds,
# inline-table newlines/trailing commas, \x escapes) appear in
# it with their 1.1 validity.
EXCLUDE_1_1 = []


def excluded(name: str, patterns) -> bool:
    return any(
        name == pat or name.startswith(pat + "-") for pat in patterns
    )


def mb_str(s: str) -> str:
    """Encode a Python string as a MoonBit string literal."""
    out = ['"']
    for ch in s:
        o = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif o < 0x20 or o == 0x7F:
            out.append("\\u{%X}" % o)
        else:
            out.append(ch)
    out.append('"')
    return "".join(out)


def main() -> None:
    if len(sys.argv) < 2:
        print("usage: gen_toml_spec_data.py <toml-test checkout dir> [1.0|1.1]")
        raise SystemExit(1)
    version = sys.argv[2] if len(sys.argv) > 2 else "1.0"
    if version not in ("1.0", "1.1"):
        print("version must be 1.0 or 1.1")
        raise SystemExit(1)
    tests_dir = Path(sys.argv[1]) / "tests"
    if not tests_dir.is_dir():
        print("usage: gen_toml_spec_data.py <toml-test checkout dir> [1.0|1.1]")
        raise SystemExit(1)
    if version == "1.0":
        out_path = ROOT / "src" / "config" / "toml_spec_data.mbt"
        fn_name = "toml_spec_cases"
        patterns = EXCLUDE_1_0
        struct_block = [
            "",
            "///|",
            "/// One embedded toml-test case. `expected` is the official",
            "/// expected JSON (compacted) for valid cases and `\"\"` for",
            "/// invalid ones, where parsing must fail.",
            "pub(all) struct TomlCase {",
            "  name : String",
            "  input : String",
            "  expected : String",
            "  valid : Bool",
            "}",
        ]
        skip_note = (
            "/// cannot live in a MoonBit string literal, and TOML 1.1",
            "/// features excluded from 1.0 by the version table).",
        )
    else:
        out_path = ROOT / "src" / "config" / "toml_spec_data_11.mbt"
        fn_name = "toml_spec_cases_11"
        patterns = EXCLUDE_1_1
        struct_block = [
            "",
            "///|",
            "/// One case is a `TomlCase` (defined in",
            "/// `toml_spec_data.mbt`); `expected` is the official",
            "/// expected JSON (compacted) for valid cases and `\"\"` for",
            "/// invalid ones, where parsing must fail.",
        ]
        skip_note = (
            "/// cannot live in a MoonBit string literal).",
        )
    listing = tests_dir / f"files-toml-{version}.0"
    names = [
        line.strip()
        for line in listing.read_text(encoding="utf-8").splitlines()
        if line.strip().endswith(".toml")
    ]
    cases = []
    skipped = []
    for rel in names:
        path = tests_dir / rel
        name = rel[: -len(".toml")]
        valid = rel.startswith("valid/")
        if rel.startswith("invalid/encoding/"):
            skipped.append(name)
            continue
        if excluded(name, patterns):
            skipped.append(name)
            continue
        toml_text = path.read_bytes().decode("utf-8")
        expected = ""
        if valid:
            json_path = path.with_suffix(".json")
            expected_obj = json.loads(
                json_path.read_bytes().decode("utf-8")
            )
            expected = json.dumps(
                expected_obj,
                ensure_ascii=False,
                separators=(",", ":"),
                sort_keys=True,
            )
        cases.append((name, toml_text, expected, valid))

    valid_n = sum(1 for c in cases if c[3])
    invalid_n = len(cases) - valid_n
    lines = [
        "// Third-party test data: toml-test cases, Copyright (c) 2018 TOML authors, MIT License — see THIRD_PARTY_NOTICES.md.",
        "",
        "///|",
        "/// Embedded toml-test cases (toml-lang/toml-test master,",
        f"/// TOML {version} list `tests/files-toml-{version}.0`" +
        (" minus the" if version == "1.0" else ""),
    ]
    if version == "1.0":
        lines.append("/// version table's 1.0.0 exclusions in `version.go`).")
    else:
        lines.append("/// with no version exclusions: the 1.1.0 list already")
        lines.append("/// carries each case with its 1.1 validity).")
    lines += [
        "/// Generated by `scripts/gen_toml_spec_data.py`; do not",
        "/// edit by hand.",
        "///",
        f"/// {valid_n} valid cases and {invalid_n} invalid cases",
        f"/// ({len(skipped)} cases skipped: invalid UTF-8, which",
    ]
    lines += list(skip_note)
    lines += struct_block
    lines += [
        "",
        "///|",
        "/// All embedded toml-test cases.",
        f"pub fn {fn_name}() -> Array[TomlCase] {{",
        "  [",
    ]
    for name, toml_text, expected, valid in cases:
        lines.append(
            "    TomlCase::{ name: %s, input: %s, expected: %s, valid: %s },"
            % (
                mb_str(name),
                mb_str(toml_text),
                mb_str(expected),
                "true" if valid else "false",
            )
        )
    lines += ["  ]", "}"]
    out_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(
        f"wrote {out_path}: {len(cases)} cases "
        f"({valid_n} valid, {invalid_n} invalid), "
        f"skipped {len(skipped)} encoding cases"
    )


if __name__ == "__main__":
    main()
