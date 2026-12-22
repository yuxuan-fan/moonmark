#!/usr/bin/env node
// Generate src/regex/unicode_string_props.mbt: the Unicode
// properties of strings behind the regex engine's
// v-mode \p{...} escapes (Basic_Emoji,
// Emoji_Keycap_Sequence, RGI_Emoji_Modifier_Sequence,
// RGI_Emoji_Flag_Sequence, RGI_Emoji_Tag_Sequence,
// RGI_Emoji_ZWJ_Sequence; RGI_Emoji is their union).
//
// Data source: the Unicode 17.0 emoji sequence files
//   https://www.unicode.org/Public/17.0.0/emoji/emoji-sequences.txt
//   https://www.unicode.org/Public/17.0.0/emoji/emoji-zwj-sequences.txt
// The generated tables are Unicode data: Copyright
// (c) 1991-2026 Unicode, Inc.; Unicode License v3.
// See THIRD_PARTY_NOTICES.md.
//
// Usage:
//   node scripts/gen_unicode_string_props.mjs \
//     emoji-sequences.txt emoji-zwj-sequences.txt \
//     > src/regex/unicode_string_props.mbt
// Requires a Node runtime whose Unicode version is
// 17.0 (process.versions.unicode); every emitted
// sequence is verified against that runtime's own
// property escapes, so the tables cannot silently
// drift from the reference semantics. The structural
// encodings below (ranges, flag masks, the modifier
// grid, prefix-compressed ZWJ sequences) are each
// asserted lossless against the input before output.

import { readFileSync } from "node:fs";
import {
  decodePairs,
  emitPackedLet,
  extractPacked,
  packIntLists,
  packInts,
  packPairs,
  packRanges,
} from "./packed_table.mjs";

if (process.versions.unicode !== "17.0") {
  throw new Error(
    `gen_unicode_string_props: need Unicode 17.0 runtime, got ${process.versions.unicode}`,
  );
}
const [seqPath, zwjPath] = process.argv.slice(2);
if (!seqPath || !zwjPath) {
  throw new Error(
    "usage: gen_unicode_string_props.mjs emoji-sequences.txt emoji-zwj-sequences.txt",
  );
}

function parseSequences(path) {
  const text = readFileSync(path, "utf8");
  if (!text.includes("# Version: 17.0")) {
    throw new Error(`${path}: expected the Unicode 17.0 file`);
  }
  const out = [];
  for (const line of text.split("\n")) {
    const m = line.match(/^([0-9A-F. ]+); ([A-Za-z_]+)\s*;/);
    if (!m) continue;
    const field = m[1].trim();
    const type = m[2];
    if (field.includes("..")) {
      const [a, b] = field.split("..").map((x) => parseInt(x, 16));
      for (let cp = a; cp <= b; cp++) out.push({ type, seq: [cp] });
    } else {
      out.push({ type, seq: field.split(/\s+/).map((x) => parseInt(x, 16)) });
    }
  }
  return out;
}

const all = [...parseSequences(seqPath), ...parseSequences(zwjPath)];
const byType = {};
for (const { type, seq } of all) (byType[type] ??= []).push(seq);
const types = [
  "Basic_Emoji",
  "Emoji_Keycap_Sequence",
  "RGI_Emoji_Modifier_Sequence",
  "RGI_Emoji_Flag_Sequence",
  "RGI_Emoji_Tag_Sequence",
  "RGI_Emoji_ZWJ_Sequence",
];
for (const t of types) {
  if (!byType[t]) throw new Error(`no ${t} sequences in input`);
}
if (Object.keys(byType).length !== types.length) {
  throw new Error(`unexpected types: ${Object.keys(byType)}`);
}

// The six component properties are disjoint, so
// RGI_Emoji is a plain union with no double counting.
{
  const seen = new Set();
  for (const { seq } of all) {
    const key = seq.join(",");
    if (seen.has(key)) throw new Error(`duplicate sequence ${key}`);
    seen.add(key);
  }
}

// Every sequence must match its own property and
// RGI_Emoji in the reference runtime.
for (const t of types) {
  const own = new RegExp(`^[\\p{${t}}]$`, "v");
  const rgi = /^[\p{RGI_Emoji}]$/v;
  for (const seq of byType[t]) {
    const s = String.fromCodePoint(...seq);
    if (!own.test(s) || !rgi.test(s)) {
      throw new Error(`${t} sequence rejected by runtime: ${seq}`);
    }
  }
}

function rangesOf(cps) {
  const sorted = [...new Set(cps)].sort((a, b) => a - b);
  const ranges = [];
  for (const cp of sorted) {
    const last = ranges[ranges.length - 1];
    if (last && cp === last[1] + 1) last[1] = cp;
    else ranges.push([cp, cp]);
  }
  return ranges;
}

// Basic_Emoji: single code points plus
// <cp, U+FE0F> presentation sequences, the two sets
// disjoint.
const basicSingles = [];
const basicVsBases = [];
for (const seq of byType.Basic_Emoji) {
  if (seq.length === 1) basicSingles.push(seq[0]);
  else if (seq.length === 2 && seq[1] === 0xfe0f) basicVsBases.push(seq[0]);
  else throw new Error(`unexpected Basic_Emoji sequence ${seq}`);
}
if (basicSingles.some((cp) => basicVsBases.includes(cp))) {
  throw new Error("Basic_Emoji single / FE0F base overlap");
}

// Emoji_Keycap_Sequence: [#*0-9] U+FE0F U+20E3,
// checked here and encoded as that rule in
// pattern.mbt, so no table is emitted for it.
{
  const bases = byType.Emoji_Keycap_Sequence.map((seq) => {
    if (seq.length !== 3 || seq[1] !== 0xfe0f || seq[2] !== 0x20e3) {
      throw new Error(`unexpected keycap sequence ${seq}`);
    }
    return seq[0];
  }).sort((a, b) => a - b);
  const want = [0x23, 0x2a, ...Array.from({ length: 10 }, (_, i) => 0x30 + i)];
  if (JSON.stringify(bases) !== JSON.stringify(want)) {
    throw new Error(`unexpected keycap bases ${bases}`);
  }
}

// RGI_Emoji_Modifier_Sequence: a complete grid of
// bases x the five skin-tone modifiers.
const modifierBases = [...new Set(byType.RGI_Emoji_Modifier_Sequence.map((s) => s[0]))];
for (const seq of byType.RGI_Emoji_Modifier_Sequence) {
  if (seq.length !== 2 || seq[1] < 0x1f3fb || seq[1] > 0x1f3ff) {
    throw new Error(`unexpected modifier sequence ${seq}`);
  }
}
if (modifierBases.length * 5 !== byType.RGI_Emoji_Modifier_Sequence.length) {
  throw new Error("modifier sequences are not a complete base x tone grid");
}

// RGI_Emoji_Flag_Sequence: regional-indicator pairs,
// encoded as one 26-bit mask of second letters per
// first letter.
const flagMasks = new Array(26).fill(0);
for (const seq of byType.RGI_Emoji_Flag_Sequence) {
  if (
    seq.length !== 2 ||
    seq.some((cp) => cp < 0x1f1e6 || cp > 0x1f1ff)
  ) {
    throw new Error(`unexpected flag sequence ${seq}`);
  }
  flagMasks[seq[0] - 0x1f1e6] |= 1 << (seq[1] - 0x1f1e6);
}

// RGI_Emoji_Tag_Sequence: three sequences, emitted
// verbatim.
for (const seq of byType.RGI_Emoji_Tag_Sequence) {
  if (seq.length !== 7) throw new Error(`unexpected tag sequence ${seq}`);
}

// RGI_Emoji_ZWJ_Sequence: sorted, prefix-compressed
// into one flat integer array. Each entry is a header
// (prefix length * 16 + total length, the prefix
// shared with the previous sequence) followed by the
// remaining code points. Entries are grouped by first
// code point; the first entry of a group has prefix
// length 0 so a group can be decoded on its own, and
// an index maps each first code point to its group's
// offset in the flat array.
const zwj = [...byType.RGI_Emoji_ZWJ_Sequence].sort((a, b) => {
  for (let i = 0; i < Math.min(a.length, b.length); i++) {
    if (a[i] !== b[i]) return a[i] - b[i];
  }
  return a.length - b.length;
});
for (const seq of zwj) {
  if (seq.length < 3 || seq.length > 15 || !seq.includes(0x200d)) {
    throw new Error(`unexpected ZWJ sequence ${seq}`);
  }
}
const zwjData = [];
const zwjIndex = [];
{
  let prev = [];
  for (const seq of zwj) {
    let prefix = 0;
    if (prev.length > 0 && prev[0] === seq[0]) {
      while (
        prefix < prev.length &&
        prefix < seq.length &&
        prev[prefix] === seq[prefix]
      ) {
        prefix++;
      }
    } else {
      zwjIndex.push([seq[0], zwjData.length]);
    }
    zwjData.push(prefix * 16 + seq.length, ...seq.slice(prefix));
    prev = seq;
  }
  // Decode round-trip: the encoding must reproduce
  // the input exactly.
  const decoded = [];
  let cur = [];
  for (let i = 0; i < zwjData.length; ) {
    const header = zwjData[i++];
    const prefix = Math.floor(header / 16);
    const total = header % 16;
    cur = [...cur.slice(0, prefix), ...zwjData.slice(i, i + total - prefix)];
    i += total - prefix;
    if (cur.length !== total) throw new Error("ZWJ decode length mismatch");
    decoded.push(cur);
  }
  if (JSON.stringify(decoded) !== JSON.stringify(zwj)) {
    throw new Error("ZWJ prefix encoding is not lossless");
  }
}

// Pack the ZWJ value stream three values per integer:
// headers are below 176 and the suffix code points
// take only a small set of distinct values (asserted
// below), so a suffix code point is stored as
// 176 + its index in the distinct table and every
// value fits in 9 bits. Group offsets in the index
// count values, not packed integers.
const zwjSuffixCps = [];
{
  const seen = new Set();
  for (let i = 0; i < zwjData.length; ) {
    const header = zwjData[i++];
    const suffix = header % 16 - Math.floor(header / 16);
    for (const cp of zwjData.slice(i, i + suffix)) {
      if (!seen.has(cp)) {
        seen.add(cp);
        zwjSuffixCps.push(cp);
      }
    }
    i += suffix;
  }
  zwjSuffixCps.sort((a, b) => a - b);
  if (176 + zwjSuffixCps.length > 512) {
    throw new Error("ZWJ suffix code points do not fit 9-bit packing");
  }
}
const zwjPacked = [];
{
  const idOf = new Map(zwjSuffixCps.map((cp, i) => [cp, 176 + i]));
  const values = [];
  for (let i = 0; i < zwjData.length; ) {
    const header = zwjData[i++];
    values.push(header);
    const suffix = header % 16 - Math.floor(header / 16);
    for (const cp of zwjData.slice(i, i + suffix)) values.push(idOf.get(cp));
    i += suffix;
  }
  if (values.length !== zwjData.length) {
    throw new Error("ZWJ packing changed the value count");
  }
  for (let i = 0; i < values.length; i += 3) {
    zwjPacked.push(
      values[i] | ((values[i + 1] ?? 0) << 9) | ((values[i + 2] ?? 0) << 18),
    );
  }
  // Unpack round-trip.
  const unpacked = [];
  for (const word of zwjPacked) {
    unpacked.push(word & 511, (word >> 9) & 511, (word >> 18) & 511);
  }
  if (
    JSON.stringify(unpacked.slice(0, values.length)) !== JSON.stringify(values)
  ) {
    throw new Error("ZWJ 9-bit packing is not lossless");
  }
}

// Case folding under the i flag: a sequence matches
// case-insensitively when each code point is replaced
// by a case variant. pattern.mbt canonicalizes a
// candidate string by simple-case-fold representative
// (see src/regex/case_fold.mbt) before table lookup, which
// is exact only if every code point occurring in
// these sequences is its own representative; assert
// that here so a Unicode update that breaks it fails
// generation instead of shipping a wrong table. (The
// one cased code point in the data, U+24C2 in the
// Basic_Emoji sequence U+24C2 U+FE0F, is the smallest
// member of its class, hence the representative;
// U+24DC folds to it.)
const foldRep = new Map();
{
  const caseFold = readFileSync(
    new URL("../src/regex/case_fold.mbt", import.meta.url),
    "utf8",
  );
  // The table is a packed string (scripts/packed_table.mjs);
  // decode it with the same code the generator emits from.
  for (const [cp, rep] of decodePairs(
    extractPacked(caseFold, "unicode_fold_pairs"),
    "prevB",
  )) {
    foldRep.set(cp, rep);
  }
}
for (const cp of new Set(all.flatMap(({ seq }) => seq))) {
  if ((foldRep.get(cp) ?? cp) !== cp) {
    throw new Error(
      `U+${cp.toString(16)} in a sequence is not its fold representative`,
    );
  }
}

const out = [];
out.push("///|");
out.push("/// Unicode properties-of-strings tables for the");
out.push("/// regex engine's `v`-mode `\\p{...}` escapes");
out.push("/// (see `pattern.mbt`): Basic_Emoji (single code");
out.push("/// points, plus bases taking a U+FE0F suffix),");
out.push("/// RGI_Emoji_Modifier_Sequence bases (each with");
out.push("/// all five skin-tone modifiers),");
out.push("/// RGI_Emoji_Flag_Sequence second-letter masks,");
out.push("/// the three RGI_Emoji_Tag_Sequence sequences,");
out.push("/// and RGI_Emoji_ZWJ_Sequence prefix-compressed");
out.push("/// (see below). Emoji_Keycap_Sequence is the");
out.push("/// fixed rule [#*0-9] U+FE0F U+20E3 in");
out.push("/// `pattern.mbt`; RGI_Emoji is the union of the");
out.push("/// six. Generated by");
out.push("/// `scripts/gen_unicode_string_props.mjs` from");
out.push("/// the Unicode 17.0 emoji sequence files");
out.push("/// (emoji-sequences.txt and");
out.push("/// emoji-zwj-sequences.txt).");
out.push("/// Copyright © 1991-2026 Unicode, Inc.;");
out.push("/// Unicode License v3. See THIRD_PARTY_NOTICES.md.");
out.push("///");
out.push("/// Tables are stored as packed strings (delta/varint");
out.push("/// encoding, `scripts/packed_table.mjs`) and decoded");
out.push("/// at load by `src/internal/packed.mbt` into the same");
out.push("/// arrays; tuple literals made the JS bundle several");
out.push("/// times larger.");
function emitRanges(name, ranges) {
  out.push("");
  out.push("///|");
  out.push(
    emitPackedLet(
      name,
      "Array[(Int32, Int32)]",
      "decode_packed_ranges",
      packRanges(ranges),
    ),
  );
}
function emitInts(name, values) {
  out.push(
    emitPackedLet(name, "Array[Int32]", "decode_packed_ints", packInts(values)),
  );
}
emitRanges("basic_emoji_single_ranges", rangesOf(basicSingles));
emitRanges("basic_emoji_vs_base_ranges", rangesOf(basicVsBases));
emitRanges("rgi_emoji_modifier_base_ranges", rangesOf(modifierBases));
out.push("");
out.push("///|");
out.push("/// Flag sequences: entry i is a 26-bit mask of");
out.push("/// the second regional-indicator letters that");
out.push("/// follow first letter i (0 = U+1F1E6).");
emitInts("rgi_emoji_flag_second_masks", flagMasks);
out.push("");
out.push("///|");
out.push(
  emitPackedLet(
    "rgi_emoji_tag_sequences",
    "Array[Array[Int32]]",
    "decode_packed_int_lists",
    packIntLists(byType.RGI_Emoji_Tag_Sequence),
  ),
);
out.push("");
out.push("///|");
out.push("/// ZWJ sequences, sorted and prefix-compressed");
out.push("/// into a value stream: each entry is a header");
out.push("/// (prefix length * 16 + total length; the prefix");
out.push("/// is shared with the previous sequence, and a");
out.push("/// group first entry has prefix length 0 so a");
out.push("/// group decodes on its own) followed by the");
out.push("/// remaining code points, each stored as 176 +");
out.push("/// its index in `rgi_emoji_zwj_suffix_cps`.");
out.push("/// Headers are below 176, so every value fits in");
out.push("/// 9 bits and the stream is packed three values");
out.push("/// per integer, low value first.");
emitInts("rgi_emoji_zwj_sequence_data", zwjPacked);
out.push("");
out.push("///|");
out.push("/// Number of values in the packed ZWJ stream");
out.push("/// (the last packed integer may hold padding).");
out.push(`let rgi_emoji_zwj_value_count : Int32 = ${zwjData.length}`);
out.push("");
out.push("///|");
out.push("/// The distinct code points occurring in ZWJ");
out.push("/// sequence suffixes, sorted; a packed suffix");
out.push("/// value v names entry v - 176 here.");
emitInts("rgi_emoji_zwj_suffix_cps", zwjSuffixCps);
out.push("");
out.push("///|");
out.push("/// ZWJ group index: (first code point, offset");
out.push("/// into the ZWJ value stream), sorted");
out.push("/// by first code point.");
out.push(
  emitPackedLet(
    "rgi_emoji_zwj_first_index",
    "Array[(Int32, Int32)]",
    "decode_packed_pairs_prev_b",
    packPairs(zwjIndex, "prevB"),
  ),
);
console.log(out.join("\n"));
console.error(
  types.map((t) => `${t}: ${byType[t].length}`).join("\n") +
    `\nZWJ values: ${zwjData.length} packed into ${zwjPacked.length} integers, ${zwjIndex.length} groups, ${zwjSuffixCps.length} suffix code points`,
);
