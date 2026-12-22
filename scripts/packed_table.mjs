#!/usr/bin/env node
// Packed table encoding shared by the table generators
// (gen_unicode_props.mjs, gen_case_fold.mjs,
// gen_unicode_string_props.mjs) and mirrored by the MoonBit
// decoder in src/internal/packed.mbt. Keep the two in sync:
// the format below is the contract.
//
// Why: the Unicode / entity tables used to be MoonBit array
// literals of tuples. The JS backend emits every tuple as a
// constructor call with a long mangled name, so the tables
// dominated the browser/npm bundles (the regex tables alone
// were most of a multi-megabyte release bundle). Storing each
// table as one packed string and decoding it once at load
// keeps the same in-memory tables at a fraction of the size.
//
// Format: a packed table is a string over a 92-symbol
// alphabet — printable ASCII (33..126) except `"` and `\`,
// so packed strings need no escaping in MoonBit or JS source.
// Symbol values are the alphabet index (0..91). Unsigned
// integers are tiered varints over those symbols:
//
//   v < 76            [v]
//   v < 1180          [76 + (v-76)/92, (v-76)%92]
//   v < 9644          [88, 2 base-92 digits of v-1180]
//   v < 788332        [89, 3 base-92 digits of v-9644]
//   v < 72427628      [90, 4 base-92 digits of v-788332]
//   otherwise         [91, 5 base-92 digits of v-72427628]
//
// Signed values are zigzag-coded first (0,-1,1,-2,2 -> 0..4).
// Table shapes (all delta-coded, decoded until the string is
// exhausted, so no entry count is stored):
//
//   ranges        sorted disjoint [start, end] pairs:
//                 varint(gap from previous end), varint(length)
//   triples       ranges plus varint(zigzag(third))
//   tagged ranges ranges plus varint(tag index into a
//                 separate name array)
//   pairs         [a, b] with a non-decreasing:
//                 varint(a - prev_a), varint(zigzag(b - a))
//   pairsPrevB    same, but varint(zigzag(b - prev_b))
//   pairsAny      a in any order (grouped ranges):
//                 varint(zigzag(a - prev_a)), varint(zigzag(b - a))
//   ints          varint(zigzag(v - prev)) per value
//   intLists      varint(length), then ints-style values
//                 (delta reset per list)
//   entities      front-coded [name, value] pairs sorted by
//                 name: varint(shared prefix with previous
//                 name), varint(suffix length), suffix chars,
//                 varint(value length), value chars (raw)
//   namedInts     front-coded [name, int] pairs: shared,
//                 suffix length, suffix chars, varint(int)

const symbolChar = (v) => {
  let code = v + 33;
  if (code >= 34) code += 1;
  if (code >= 92) code += 1;
  return String.fromCharCode(code);
};
const charSymbol = (ch) => {
  const code = ch.codePointAt(0);
  let v = code - 33;
  if (code > 34) v -= 1;
  if (code > 92) v -= 1;
  return v;
};

export const zigzag = (n) => (n >= 0 ? 2 * n : -2 * n - 1);
const unzigzag = (v) => (v % 2 === 0 ? v / 2 : -(v + 1) / 2);

export function encodeVarint(v) {
  if (!Number.isInteger(v) || v < 0) {
    throw new Error(`packed varint needs a non-negative integer, got ${v}`);
  }
  if (v < 76) return symbolChar(v);
  if (v < 1180) {
    const r = v - 76;
    return symbolChar(76 + Math.floor(r / 92)) + symbolChar(r % 92);
  }
  const tiers = [
    [88, 1180, 2],
    [89, 9644, 3],
    [90, 788332, 4],
    [91, 72427628, 5],
  ];
  for (const [marker, base, digits] of tiers) {
    if (v < base + 92 ** digits) {
      let r = v - base;
      const out = [symbolChar(marker)];
      const ds = [];
      for (let i = 0; i < digits; i++) {
        ds.unshift(symbolChar(r % 92));
        r = Math.floor(r / 92);
      }
      return out.concat(ds).join("");
    }
  }
  throw new Error(`packed varint value too large: ${v}`);
}

class Reader {
  constructor(packed) {
    this.chars = [...packed];
    this.pos = 0;
  }
  get done() {
    return this.pos >= this.chars.length;
  }
  symbol() {
    return charSymbol(this.chars[this.pos++]);
  }
  digits(n) {
    let acc = 0;
    for (let i = 0; i < n; i++) acc = acc * 92 + this.symbol();
    return acc;
  }
  varint() {
    const s = this.symbol();
    if (s < 76) return s;
    if (s < 88) return 76 + (s - 76) * 92 + this.symbol();
    if (s === 88) return 1180 + this.digits(2);
    if (s === 89) return 9644 + this.digits(3);
    if (s === 90) return 788332 + this.digits(4);
    return 72427628 + this.digits(5);
  }
  take(n) {
    const out = this.chars.slice(this.pos, this.pos + n);
    this.pos += n;
    return out;
  }
}

const checkRanges = (rows, what) => {
  let prevEnd = -1;
  for (const [s, e] of rows) {
    if (!(s > prevEnd && e >= s)) {
      throw new Error(`${what}: ranges not sorted/disjoint at [${s}, ${e}]`);
    }
    prevEnd = e;
  }
};

export function packRanges(rows) {
  checkRanges(rows, "packRanges");
  let prevEnd = -1;
  let out = "";
  for (const [s, e] of rows) {
    out += encodeVarint(s - prevEnd - 1) + encodeVarint(e - s);
    prevEnd = e;
  }
  return out;
}
export function decodeRanges(packed) {
  const r = new Reader(packed);
  const out = [];
  let prevEnd = -1;
  while (!r.done) {
    const s = prevEnd + 1 + r.varint();
    const e = s + r.varint();
    out.push([s, e]);
    prevEnd = e;
  }
  return out;
}

export function packTriples(rows) {
  checkRanges(rows, "packTriples");
  let prevEnd = -1;
  let out = "";
  for (const [s, e, t] of rows) {
    out +=
      encodeVarint(s - prevEnd - 1) +
      encodeVarint(e - s) +
      encodeVarint(zigzag(t));
    prevEnd = e;
  }
  return out;
}
export function decodeTriples(packed) {
  const r = new Reader(packed);
  const out = [];
  let prevEnd = -1;
  while (!r.done) {
    const s = prevEnd + 1 + r.varint();
    const e = s + r.varint();
    out.push([s, e, unzigzag(r.varint())]);
    prevEnd = e;
  }
  return out;
}

// rows: [start, end, tagString]; tags: the name array the
// MoonBit side passes to decode_packed_tagged_ranges.
export function packTaggedRanges(rows, tags) {
  checkRanges(rows, "packTaggedRanges");
  let prevEnd = -1;
  let out = "";
  for (const [s, e, t] of rows) {
    const idx = tags.indexOf(t);
    if (idx < 0) throw new Error(`packTaggedRanges: unknown tag ${t}`);
    out +=
      encodeVarint(s - prevEnd - 1) + encodeVarint(e - s) + encodeVarint(idx);
    prevEnd = e;
  }
  return out;
}
export function decodeTaggedRanges(packed, tags) {
  const r = new Reader(packed);
  const out = [];
  let prevEnd = -1;
  while (!r.done) {
    const s = prevEnd + 1 + r.varint();
    const e = s + r.varint();
    out.push([s, e, tags[r.varint()]]);
    prevEnd = e;
  }
  return out;
}

// mode: "diffA" | "prevB" | "any" (see format notes above).
export function packPairs(rows, mode = "diffA") {
  let prevA = 0;
  let prevB = 0;
  let out = "";
  for (const [a, b] of rows) {
    if (mode !== "any" && a < prevA) {
      throw new Error(`packPairs(${mode}): first column decreases at ${a}`);
    }
    out += encodeVarint(mode === "any" ? zigzag(a - prevA) : a - prevA);
    out += encodeVarint(zigzag(mode === "prevB" ? b - prevB : b - a));
    prevA = a;
    prevB = b;
  }
  return out;
}
export function decodePairs(packed, mode = "diffA") {
  const r = new Reader(packed);
  const out = [];
  let prevA = 0;
  let prevB = 0;
  while (!r.done) {
    const da = r.varint();
    const a = prevA + (mode === "any" ? unzigzag(da) : da);
    const db = unzigzag(r.varint());
    const b = mode === "prevB" ? prevB + db : a + db;
    out.push([a, b]);
    prevA = a;
    prevB = b;
  }
  return out;
}

export function packInts(values) {
  let prev = 0;
  let out = "";
  for (const v of values) {
    out += encodeVarint(zigzag(v - prev));
    prev = v;
  }
  return out;
}
export function decodeInts(packed) {
  const r = new Reader(packed);
  const out = [];
  let prev = 0;
  while (!r.done) {
    prev += unzigzag(r.varint());
    out.push(prev);
  }
  return out;
}

export function packIntLists(lists) {
  let out = "";
  for (const list of lists) {
    out += encodeVarint(list.length);
    let prev = 0;
    for (const v of list) {
      out += encodeVarint(zigzag(v - prev));
      prev = v;
    }
  }
  return out;
}
export function decodeIntLists(packed) {
  const r = new Reader(packed);
  const out = [];
  while (!r.done) {
    const n = r.varint();
    const list = [];
    let prev = 0;
    for (let i = 0; i < n; i++) {
      prev += unzigzag(r.varint());
      list.push(prev);
    }
    out.push(list);
  }
  return out;
}

function frontCode(rows, tail) {
  let prev = [];
  let out = "";
  for (const [name, value] of rows) {
    const chars = [...name];
    let shared = 0;
    while (
      shared < Math.min(prev.length, chars.length) &&
      prev[shared] === chars[shared]
    ) {
      shared += 1;
    }
    const suffix = chars.slice(shared);
    out +=
      encodeVarint(shared) + encodeVarint(suffix.length) + suffix.join("");
    out += tail(value);
    prev = chars;
  }
  return out;
}
function frontDecode(packed, tail) {
  const r = new Reader(packed);
  const out = [];
  let prev = [];
  while (!r.done) {
    const shared = r.varint();
    const suffix = r.take(r.varint());
    const chars = prev.slice(0, shared).concat(suffix);
    out.push([chars.join(""), tail(r)]);
    prev = chars;
  }
  return out;
}

export function packEntities(rows) {
  return frontCode(rows, (value) => {
    const chars = [...value];
    return encodeVarint(chars.length) + value;
  });
}
export function decodeEntities(packed) {
  return frontDecode(packed, (r) => r.take(r.varint()).join(""));
}

export function packNamedInts(rows) {
  return frontCode(rows, (value) => encodeVarint(value));
}
export function decodeNamedInts(packed) {
  return frontDecode(packed, (r) => r.varint());
}

// ---- MoonBit source emission ----

const escapeMoonBitString = (s) =>
  [...s]
    .map((ch) => {
      const cp = ch.codePointAt(0);
      if (ch === '"') return '\\"';
      if (ch === "\\") return "\\\\";
      if (ch === "\n") return "\\n";
      if (ch === "\r") return "\\r";
      if (ch === "\t") return "\\t";
      if (cp < 32 || cp === 127) return `\\u{${cp.toString(16)}}`;
      return ch;
    })
    .join("");

// A packed string as a MoonBit expression: wrapped string
// literals joined with +, indented two spaces.
export function moonBitPackedString(packed, width = 88) {
  const chars = [...packed];
  const lines = [];
  for (let i = 0; i < chars.length; i += width) {
    lines.push(`  "${escapeMoonBitString(chars.slice(i, i + width).join(""))}"`);
  }
  if (lines.length === 0) lines.push('  ""');
  return lines.join(" +\n");
}

// `let name : type = @internal.<decoder>(\n  "..." +\n  "...",\n)`
// extraArgs: optional MoonBit expression text after the
// packed string (e.g. a tag-name array literal).
export function emitPackedLet(name, type, decoder, packed, extraArgs = "") {
  const tail = extraArgs ? `,\n  ${extraArgs},` : ",";
  return (
    `let ${name} : ${type} = @internal.${decoder}(\n` +
    `${moonBitPackedString(packed)}${tail}\n)`
  );
}

// Extract the packed string of `let <name> ... =
// @internal.<decoder>( "..." + ... )` from MoonBit source
// (used by gen_unicode_string_props.mjs to read the packed
// case-fold table, and by verification scripts).
export function extractPacked(source, name) {
  const re = new RegExp(
    `let ${name} [^=]*= @internal\\.\\w+\\(\\s*([\\s\\S]*?)\\n\\)`,
  );
  const m = source.match(re);
  if (!m) throw new Error(`packed table ${name} not found`);
  // Only the leading string-literal concatenation is the
  // packed table; a tagged-ranges call also carries a
  // tag-name array after it, which must not be joined in.
  const concat = m[1].match(
    /^\s*"(?:[^"\\]|\\.)*"(?:\s*\+\s*"(?:[^"\\]|\\.)*")*/,
  );
  if (!concat) throw new Error(`packed table ${name}: no string literals`);
  const literals = [...concat[0].matchAll(/"((?:[^"\\]|\\.)*)"/g)].map((x) =>
    x[1]
      .replace(/\\u\{([0-9a-fA-F]+)\}/g, (_, h) =>
        String.fromCodePoint(parseInt(h, 16)),
      )
      .replace(/\\n/g, "\n")
      .replace(/\\r/g, "\r")
      .replace(/\\t/g, "\t")
      .replace(/\\"/g, '"')
      .replace(/\\\\/g, "\\"),
  );
  if (literals.length === 0) {
    throw new Error(`packed table ${name}: no string literals`);
  }
  return literals.join("");
}
