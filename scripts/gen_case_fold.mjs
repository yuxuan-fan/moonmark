#!/usr/bin/env node
// Generate src/regex/case_fold.mbt: case-equivalence tables for
// the regex engine's `i` flag (see `pattern.mbt`).
//
// Two equivalences, both from ECMA-262 `Canonicalize`:
// - Unicode mode (`u` / `v` with `i`): two code points
//   match when their Unicode simple case foldings are
//   equal. The table stores each fold equivalence class
//   (size > 1) with its smallest member as representative.
//   Classes are derived by union-find over candidate
//   partners (code points sharing a single-character
//   lowercase or uppercase mapping), keeping an edge only
//   when this runtime's own `iu` regex confirms the two
//   code points match each other; every finished class is
//   then verified member-by-member against the same
//   regex, so a wrong edge cannot slip through.
// - Legacy mode (no `u` / `v`, with `i`): Canonicalize
//   uppercases the code point (as String.prototype.
//   toUpperCase does), keeps the original when the result
//   is not a single code point or when a non-ASCII code
//   point would uppercase to ASCII. The representative
//   is that canonical value.
//
// Data source: the Unicode Character Database as exposed
// by this runtime. The generated tables are Unicode data:
// Copyright © 1991-2026 Unicode, Inc.; Unicode License
// v3. See THIRD_PARTY_NOTICES.md.
//
// Usage: node scripts/gen_case_fold.mjs > src/regex/case_fold.mbt
// Requires a Node runtime whose Unicode version is 17.0
// (process.versions.unicode); the script refuses to run
// otherwise, so the tables cannot silently drift.

import {
  emitPackedLet,
  packPairs,
  packTriples,
} from "./packed_table.mjs";

if (process.versions.unicode !== "17.0") {
  throw new Error(
    `gen_case_fold: need Unicode 17.0 runtime, got ${process.versions.unicode}`,
  );
}

const MAX = 0x10ffff;
const isSurrogate = (cp) => cp >= 0xd800 && cp <= 0xdfff;
const singleCp = (s) => {
  const cps = [...s];
  return cps.length === 1 ? cps[0].codePointAt(0) : null;
};

// ---- Unicode simple case folding equivalence classes ----

const lowerOf = new Map();
const upperOf = new Map();
for (let cp = 0; cp <= MAX; cp++) {
  if (isSurrogate(cp)) continue;
  const ch = String.fromCodePoint(cp);
  const lo = singleCp(ch.toLowerCase());
  const up = singleCp(ch.toUpperCase());
  if (lo !== null && lo !== cp) lowerOf.set(cp, lo);
  if (up !== null && up !== cp) upperOf.set(cp, up);
}

// Candidate partners: share a lowercase or uppercase image,
// or are one another's image.
const candidates = new Map();
const addCandidate = (a, b) => {
  if (a === b) return;
  if (!candidates.has(a)) candidates.set(a, new Set());
  candidates.get(a).add(b);
};
for (const map of [lowerOf, upperOf]) {
  const groups = new Map();
  for (const [cp, image] of map) {
    if (!groups.has(image)) groups.set(image, []);
    groups.get(image).push(cp);
    addCandidate(cp, image);
    addCandidate(image, cp);
  }
  for (const members of groups.values()) {
    for (const a of members) {
      for (const b of members) addCandidate(a, b);
    }
  }
}

const parent = new Map();
const find = (x) => {
  let root = x;
  while (parent.get(root) !== root) root = parent.get(root);
  while (parent.get(x) !== root) {
    const next = parent.get(x);
    parent.set(x, root);
    x = next;
  }
  return root;
};
const union = (a, b) => {
  for (const x of [a, b]) if (!parent.has(x)) parent.set(x, x);
  const ra = find(a);
  const rb = find(b);
  if (ra !== rb) parent.set(Math.max(ra, rb), Math.min(ra, rb));
};

const iuRegex = (cp) => new RegExp(`^\\u{${cp.toString(16)}}$`, "iu");
for (const [cp, partners] of candidates) {
  const re = iuRegex(cp);
  for (const other of partners) {
    if (other > cp && re.test(String.fromCodePoint(other))) {
      union(cp, other);
    }
  }
}

const foldClasses = new Map();
for (const cp of parent.keys()) {
  const rep = find(cp);
  if (!foldClasses.has(rep)) foldClasses.set(rep, []);
  foldClasses.get(rep).push(cp);
}
for (const [rep, members] of foldClasses) {
  members.sort((a, b) => a - b);
  if (members.length < 2) foldClasses.delete(rep);
}
// Verify: every member matches every member under `iu`,
// and no candidate outside the class matches a member.
for (const members of foldClasses.values()) {
  for (const cp of members) {
    const re = iuRegex(cp);
    for (const other of members) {
      if (!re.test(String.fromCodePoint(other))) {
        throw new Error(`fold class broken: ${cp} vs ${other}`);
      }
    }
    for (const other of candidates.get(cp) ?? []) {
      if (!members.includes(other) && re.test(String.fromCodePoint(other))) {
        throw new Error(`fold class incomplete: ${cp} also matches ${other}`);
      }
    }
  }
}

// The Canonicalize value itself (the simple case
// folding target, e.g. A -> a, U+24C2 -> U+24DC),
// which is not always the class representative: a
// single-character \\q{...} string in a v-mode class
// is stored canonicalized and compared against the
// raw input code point, so ^[\\q{A}]$ under `iv`
// matches `a` but not `A`. That reading also exposes
// the target to measurement: for each code point in a
// fold class, exactly one class member matches
// ^[\\q{<cp>}]$ under `iv`, the same one for every
// member of the class. Verify both facts here.
const foldCanonical = new Map();
for (const members of foldClasses.values()) {
  let target = null;
  for (const cp of members) {
    const re = new RegExp(`^[\\q{\\u{${cp.toString(16)}}}]$`, "iv");
    const hits = members.filter((m) => re.test(String.fromCodePoint(m)));
    if (hits.length !== 1) {
      throw new Error(`canonical target not unique for ${cp}: ${hits}`);
    }
    if (target === null) target = hits[0];
    if (hits[0] !== target) {
      throw new Error(`canonical target differs within class of ${cp}`);
    }
  }
  for (const cp of members) {
    if (cp !== target) foldCanonical.set(cp, target);
  }
}

// ---- Legacy Canonicalize equivalence classes ----

const legacyCanonical = (cp) => {
  const up = singleCp(String.fromCodePoint(cp).toUpperCase());
  if (up === null) return cp;
  if (cp >= 128 && up < 128) return cp;
  return up;
};
const legacyClasses = new Map();
// Legacy matching is by UTF-16 code unit, so an astral
// code point only ever matches itself under `i` (its
// surrogate halves canonicalize to themselves); the
// table therefore covers the BMP only.
for (let cp = 0; cp <= 0xffff; cp++) {
  if (isSurrogate(cp)) continue;
  const rep = legacyCanonical(cp);
  if (!legacyClasses.has(rep)) legacyClasses.set(rep, []);
  legacyClasses.get(rep).push(cp);
}
for (const [rep, members] of legacyClasses) {
  if (members.length < 2) legacyClasses.delete(rep);
}
// Verify against the runtime's legacy `i` regex.
for (const members of legacyClasses.values()) {
  for (const cp of members) {
    const literal = String.fromCodePoint(cp).replace(
      /[\\^$.*+?()[\]{}|/]/g,
      "\\$&",
    );
    const re = new RegExp(`^${literal}$`, "i");
    for (const other of members) {
      if (!re.test(String.fromCodePoint(other))) {
        throw new Error(`legacy class broken: ${cp} vs ${other}`);
      }
    }
  }
}

// ---- Emit MoonBit tables ----

function emitPairs(name, classes, byMember) {
  const rows = [];
  for (const [rep, members] of classes) {
    for (const cp of members) {
      if (byMember && cp === rep) continue;
      rows.push(byMember ? [cp, rep] : [rep, cp]);
    }
  }
  rows.sort((a, b) => a[0] - b[0] || a[1] - b[1]);
  // Pair tables (byMember) track the previous
  // representative; member tables cluster around their
  // representative (b - a is small). Both are packed
  // strings decoded at load (scripts/packed_table.mjs).
  return (
    emitPackedLet(
      name,
      "Array[(Int32, Int32)]",
      byMember ? "decode_packed_pairs_prev_b" : "decode_packed_pairs",
      packPairs(rows, byMember ? "prevB" : "diffA"),
    ) + "\n"
  );
}

const foldCount = [...foldClasses.values()].reduce(
  (n, m) => n + m.length,
  0,
);
const legacyCount = [...legacyClasses.values()].reduce(
  (n, m) => n + m.length,
  0,
);

process.stdout.write(`///|
/// Case-equivalence tables for the regex engine's \`i\`
/// flag (see \`pattern.mbt\`), generated by
/// \`scripts/gen_case_fold.mjs\` from the Unicode
/// Character Database (Unicode 17.0).
/// Copyright © 1991-2026 Unicode, Inc.;
/// Unicode License v3. See THIRD_PARTY_NOTICES.md.
///
/// \`unicode_fold_pairs\` maps a code point to the
/// representative (smallest member) of its Unicode
/// simple-case-folding equivalence class — the ECMA-262
/// Canonicalize equivalence in unicode mode — for the
/// ${foldCount} code points in a class of size > 1, sorted by
/// code point. \`unicode_fold_members\` lists every
/// class member as (representative, member), sorted by
/// representative, for enumerating a code point's case
/// variants. \`unicode_fold_canonical_ranges\` maps a
/// code point to its Canonicalize value (simple case
/// folding target) where that differs from the code
/// point itself, as (first, last, delta) ranges of
/// constant target-minus-code-point; a
/// single-character \\q{...} string under \`iv\`
/// matches exactly that value.
/// \`legacy_case_pairs\` /
/// \`legacy_case_members\` are the same for the legacy
/// (non-unicode) Canonicalize equivalence
/// (${legacyCount} code points), whose representative is the
/// canonical value itself.
///
/// Tables are stored as packed strings (delta/varint
/// encoding, \`scripts/packed_table.mjs\`) and decoded
/// at load by \`src/internal/packed.mbt\` into the same
/// pair arrays; tuple literals made the JS bundle
/// several times larger.

///|
${emitPairs("unicode_fold_pairs", foldClasses, true)}
///|
${emitPairs("unicode_fold_members", foldClasses, false)}
///|
${(() => {
  const ranges = [];
  for (const [cp, target] of [...foldCanonical.entries()].sort((a, b) => a[0] - b[0])) {
    const delta = target - cp;
    const last = ranges[ranges.length - 1];
    if (last && cp === last[1] + 1 && delta === last[2]) last[1] = cp;
    else ranges.push([cp, cp, delta]);
  }
  return emitPackedLet(
    "unicode_fold_canonical_ranges",
    "Array[(Int32, Int32, Int32)]",
    "decode_packed_triples",
    packTriples(ranges),
  );
})()}

///|
${emitPairs("legacy_case_pairs", legacyClasses, true)}
///|
${emitPairs("legacy_case_members", legacyClasses, false)}`);
