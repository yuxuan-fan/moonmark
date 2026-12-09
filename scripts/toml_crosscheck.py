#!/usr/bin/env python3
"""Cross-check moonmark's TOML parser against Python's `tomllib`.

For each generated TOML document, parse it with both moonmark
(the native release binary, `--toml` / `--toml11 --toml`) and
CPython's `tomllib` (the reference TOML 1.0 implementation in
the standard library), normalise both results to the same
shape, and compare deeply: floats numerically (NaN matches
NaN), datetimes as instants, tables key by key.

Also checks, for every valid document, the round-trip through
moonmark's serialiser (`--toml-serialize` output re-parsed by
tomllib must equal tomllib's parse of the original), and for
every invalid document that *both* implementations reject it.

TOML 1.1-only documents (\\e / \\xHH escapes, seconds-less
times, multi-line inline tables) cannot be checked against
tomllib, which is TOML 1.0 only; those are checked by the
moonmark-only round-trip instead, and are reported separately.

Usage:
    python3 scripts/toml_crosscheck.py [BIN]
Default BIN: _build/native/release/build/cmd/main/main.exe

Exit code 0 when every comparable case agrees; non-zero with
the first mismatches printed otherwise. The summary line is
the number to quote in the README.
"""
import json
import math
import subprocess
import sys
import tomllib
from datetime import date, datetime, time

BIN = sys.argv[1] if len(sys.argv) > 1 else (
    "_build/native/release/build/cmd/main/main.exe"
)

# ---------------------------------------------------------------------
# Corpus: generated valid documents (valid under both 1.0 and 1.1)
# ---------------------------------------------------------------------
VALID = [
    'title = "moonmark"\nversion = 1\nratio = 3.14\nenabled = true\n',
    "a = 0\nb = -0\nc = +99\nd = 9223372036854775807\ne = -9223372036854775808\n",
    "hex = 0xDEADBEEF\noct = 0o755\nbin = 0b1010\nunder = 1_000_000\n",
    "f1 = 3.14\nf2 = -0.01\nf3 = 5e+22\nf4 = 1e6\nf5 = -2E-2\nf6 = 6.626e-34\nf7 = 224_617.445_991_228\n",
    "inf = inf\nneg_inf = -inf\nnan = nan\nneg_nan = -nan\nneg_zero = -0.0\npos_zero = 0.0\n",
    'basic = "hello"\nliteral = \'C:\\Users\\nobody\'\n',
    'esc = "tab\\tnl\\nquote\\"backslash\\\\bell\\bff\\fcr\\r"\n',
    'uni = "\\u00e9\\U0001F600"\n',
    'multi = """\nline one\nline two\n"""\n',
    "multi_lit = '''\nraw \\n not an escape\n'''\n",
    'win = """first line\\nsecond line"""\n',
    "[owner]\nname = \"fan\"\n[owner.contact]\nemail = \"fan@example.com\"\nphone = \"+86 138 0000 0000\"\n",
    "a.b.c = 1\na.b.d = 2\na.e = 3\ntop = 0\n",
    "ports = [8000, 8001, 8002]\nempty = []\nnested = [[1, 2], [3, 4]]\n",
    "mixed_arr = [1, 2.5]\nstrs = [\"a\", \"b\"]\nbools = [true, false, true]\n",
    # Mixed-type arrays are valid TOML (the spec allows values
    # of different types in one array); both implementations
    # accept them.
    "a = [1, \"two\"]\n",
    "b = [1, \"two\", 1979-05-27, true]\n",
    "point = { x = 1, y = 2 }\nempty_inline = {}\ndeep = { a = { b = { c = 1 } } }\n",
    "[[products]]\nname = \"Hammer\"\nsku = 738594937\n\n[[products]]\nname = \"Nail\"\nsku = 738594938\ncolor = \"gray\"\n",
    "[[fruit]]\nname = \"apple\"\n[fruit.physical]\ncolor = \"red\"\n[[fruit]]\nname = \"banana\"\n[fruit.physical]\ncolor = \"yellow\"\n",
    "when = 1979-05-27T07:32:00Z\nwhen2 = 1979-05-27T00:32:00-07:00\nwhen3 = 1979-05-27T00:32:00.999999-07:00\n",
    "local_dt = 1979-05-27T07:32:00\nlocal_dt2 = 1979-05-27 07:32:00\n",
    "day = 1979-05-27\ntime = 07:32:00\ntime_frac = 07:32:00.999999\n",
    "space_dt = 1979-05-27 07:32:00Z\nlower_t = 1979-05-27t07:32:00z\n",
    "# a comment\nkey = 1 # trailing comment\n\n# blank lines above\n",
    '"quoted key" = 1\n\'literal key\' = 2\nbare-key_2 = 3\n"" = 4\n',
    "[a]\n[a.b]\n[a.b.c]\nx = 1\n[a.b.d]\ny = 2\n",
    "[[a]]\n[[a.b]]\nx = 1\n[[a.b]]\nx = 2\n[[a]]\n[[a.b]]\nx = 3\n",
    "arr_of_tables_inline = [{ x = 1 }, { x = 2 }]\n",
    "big_arr = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]\n",
    "s = \"\\u00e9\\u4e2d\\U0001F600 emoji\"\n",
    "t = 1979-05-27T07:32:00.999999Z\n",
    "[dog.\"tater.man\"]\ntype.name = \"pug\"\n",
    "[[bin]]\nname = \"a\"\n[[bin]]\nname = \"b\"\n[bin.meta]\ncount = 2\n",
    "x = 1_2_3\ny = 0.1_2_3\n",
    "empty_str = \"\"\nempty_table_inline = {}\n",
    "k = [1979-05-27, 1979-05-28]\n",
    "nested_arrays = [[[1]]]\n",
    "a = { b = [1, { c = 2 }] }\n",
    "long = \"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\"\n",
]

# Valid only under TOML 1.1 (tomllib must reject these; moonmark
# round-trip is checked instead).
VALID_11_ONLY = [
    'a = "\\e"\n',
    'b = "\\x41\\x42"\n',
    "c = 13:37\nd = 1979-05-27T13:37\n",
    "a = { b = 1,\n  c = 2,\n}\n",
    "a = { b = 1, # comment\n  c = 2 }\n",
    'e = "\\xFF"\n',
]

INVALID = [
    "a = 1\na = 2\n",
    "a = [1,,2]\n",
    "a = 01\n",
    "a = 1.\n",
    "a = 1e\n",
    "a = tru\n",
    "a = \"unclosed\n",
    "a = 'unclosed\n",
    "[table]\n[table]\n",
    "a = { b = 1, b = 2 }\n",
    "a.b = 1\n[a]\nb = 2\n",
    "a = 1979-13-01\n",
    "a = 25:00:00\n",
    "a = 0x\n",
    "[[a]]\n[a]\n",
    "a = 1 2\n",
    "= 1\n",
    "a == 1\n",
    "a = \"\\q\"\n",
    # NOTE: `a = 99999999999999999999999999` is deliberately NOT
    # here: tomllib accepts integers beyond int64 (Python ints
    # are arbitrary precision) while moonmark rejects them, as
    # the TOML spec's 64-bit integer range requires. That is a
    # known, documented divergence (moonmark follows the spec;
    # tomllib follows Python), not a moonmark bug.
    "a = 1__2\n",
    "a = .5\n",
    "a = 5.\n",
    "[a.b\nx = 1\n",
]

# ---------------------------------------------------------------------
# Normalisation: both sides -> (kind, python value) leaves
# ---------------------------------------------------------------------


def norm_tomllib(v):
    if isinstance(v, bool):
        return ("bool", v)
    if isinstance(v, int):
        return ("int", v)
    if isinstance(v, float):
        return ("float", v)
    if isinstance(v, str):
        return ("string", v)
    if isinstance(v, datetime):
        return ("datetime" if v.tzinfo else "datetime-local", v)
    if isinstance(v, date):
        return ("date", v)
    if isinstance(v, time):
        return ("time", v)
    if isinstance(v, list):
        return ("array", [norm_tomllib(x) for x in v])
    if isinstance(v, dict):
        return ("table", {k: norm_tomllib(x) for k, x in v.items()})
    raise TypeError(f"unexpected tomllib value {v!r}")


def parse_dt(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00"))


def norm_moonmark(v):
    # A leaf is a {"type": "<string>", "value": ...} object. A
    # *table* can itself contain a key literally named "type"
    # (e.g. `[dog."tater.man"]` with `type.name = "pug"` gives
    # `{"type": {"name": ...}}`), which is NOT a leaf: the
    # toml-test JSON shape is ambiguous there, so only treat a
    # dict as a leaf when "type" is a string and "value" is
    # present.
    if (
        isinstance(v, dict)
        and isinstance(v.get("type"), str)
        and "value" in v
    ):
        t, val = v["type"], v["value"]
        if t == "string":
            return ("string", val)
        if t == "integer":
            return ("int", int(val))
        if t == "float":
            return ("float", float(val))
        if t == "bool":
            return ("bool", val == "true")
        if t == "datetime":
            return ("datetime", parse_dt(val))
        if t == "datetime-local":
            return ("datetime-local", parse_dt(val))
        if t == "date-local":
            return ("date", date.fromisoformat(val))
        if t == "time-local":
            return ("time", time.fromisoformat(val))
        raise TypeError(f"unexpected moonmark type {t}")
    if isinstance(v, dict):
        return ("table", {k: norm_moonmark(x) for k, x in v.items()})
    if isinstance(v, list):
        return ("array", [norm_moonmark(x) for x in v])
    raise TypeError(f"unexpected moonmark value {v!r}")


def deep_equal(a, b, path="$"):
    if isinstance(a, tuple) and isinstance(b, tuple):
        if a[0] != b[0]:
            return f"{path}: kind {a[0]} != {b[0]}"
        if a[0] == "float":
            x, y = a[1], b[1]
            if math.isnan(x) and math.isnan(y):
                return None
            if x != y:
                return f"{path}: float {x} != {y}"
            return None
        if a[0] == "table":
            if set(a[1]) != set(b[1]):
                return f"{path}: keys {sorted(a[1])} != {sorted(b[1])}"
            for k in a[1]:
                err = deep_equal(a[1][k], b[1][k], f"{path}.{k}")
                if err:
                    return err
            return None
        if a[0] == "array":
            if len(a[1]) != len(b[1]):
                return f"{path}: array len {len(a[1])} != {len(b[1])}"
            for i, (x, y) in enumerate(zip(a[1], b[1])):
                err = deep_equal(x, y, f"{path}[{i}]")
                if err:
                    return err
            return None
        if a[1] != b[1]:
            return f"{path}: {a[1]!r} != {b[1]!r}"
        return None
    return f"{path}: shape {a!r} != {b!r}"


def run_bin(args, doc):
    r = subprocess.run(
        [BIN, *args, "--", doc],
        capture_output=True, text=True, timeout=20,
    )
    if r.returncode != 0:
        return None, f"exit {r.returncode}: {r.stderr[:200]}"
    return r.stdout, None


def main():
    checked = agree = 0
    roundtrip_ok = roundtrip_total = 0
    failures = []
    for idx, doc in enumerate(VALID):
        checked += 1
        try:
            ref = norm_tomllib(tomllib.loads(doc))
        except tomllib.TOMLDecodeError as e:
            failures.append(f"valid[{idx}]: tomllib rejected: {e}\n{doc}")
            continue
        out, err = run_bin(["--toml"], doc)
        if err or out is None or out.startswith("error:"):
            failures.append(f"valid[{idx}]: moonmark rejected: {out}\n{doc}")
            continue
        try:
            got = norm_moonmark(json.loads(out))
        except Exception as e:
            failures.append(f"valid[{idx}]: bad moonmark JSON: {e}: {out[:200]}")
            continue
        problem = deep_equal(ref, got)
        if problem:
            failures.append(f"valid[{idx}]: {problem}\n{doc}")
        else:
            agree += 1
        # Round-trip: moonmark serialise -> tomllib must agree too.
        roundtrip_total += 1
        out2, err2 = run_bin(["--toml-serialize"], doc)
        if err2 or out2 is None or out2.startswith("error:"):
            failures.append(f"valid[{idx}]: serialise failed: {out2}")
            continue
        try:
            ref2 = norm_tomllib(tomllib.loads(out2))
        except tomllib.TOMLDecodeError as e:
            failures.append(
                f"valid[{idx}]: tomllib rejected serialised output: {e}\n{out2}"
            )
            continue
        problem = deep_equal(ref, ref2)
        if problem:
            failures.append(f"valid[{idx}] round-trip: {problem}\n{out2}")
        else:
            roundtrip_ok += 1
    for idx, doc in enumerate(VALID_11_ONLY):
        # tomllib (1.0) must reject; moonmark 1.1 must accept and
        # its serialised form must re-parse identically in moonmark.
        try:
            tomllib.loads(doc)
            failures.append(f"valid11[{idx}]: tomllib unexpectedly accepted\n{doc}")
        except tomllib.TOMLDecodeError:
            pass
        out, err = run_bin(["--toml11", "--toml"], doc)
        if err or out is None or out.startswith("error:"):
            failures.append(f"valid11[{idx}]: moonmark 1.1 rejected: {out}\n{doc}")
            continue
        out2, err2 = run_bin(["--toml11", "--toml-serialize"], doc)
        if err2 or out2 is None or out2.startswith("error:"):
            failures.append(f"valid11[{idx}]: serialise failed: {out2}")
            continue
        out3, err3 = run_bin(["--toml11", "--toml"], out2)
        if err3 or out3 is None or out3.startswith("error:"):
            failures.append(f"valid11[{idx}]: re-parse failed: {out3}")
            continue
        if json.loads(out) != json.loads(out3):
            failures.append(f"valid11[{idx}]: round-trip JSON differs")
    invalid_ok = 0
    for idx, doc in enumerate(INVALID):
        try:
            tomllib.loads(doc)
            failures.append(f"invalid[{idx}]: tomllib unexpectedly accepted\n{doc}")
            continue
        except tomllib.TOMLDecodeError:
            pass
        out, err = run_bin(["--toml"], doc)
        if err or out is None:
            failures.append(f"invalid[{idx}]: moonmark crashed: {err}")
        elif out.startswith("error:"):
            invalid_ok += 1
        else:
            failures.append(f"invalid[{idx}]: moonmark unexpectedly accepted\n{doc}")
    print(
        f"crosscheck: moonmark vs tomllib agree {agree}/{checked} valid, "
        f"serialise round-trip via tomllib {roundtrip_ok}/{roundtrip_total}, "
        f"both reject {invalid_ok}/{len(INVALID)} invalid, "
        f"{len(VALID_11_ONLY)} TOML 1.1-only cases round-tripped"
    )
    for f in failures[:10]:
        print("FAIL:", f)
    if failures:
        print(f"crosscheck: {len(failures)} failures")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
