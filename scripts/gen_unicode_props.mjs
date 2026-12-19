#!/usr/bin/env node
// Generate src/unicode_props.mbt: Unicode general-category
// intervals plus the extra range tables the regex engine's
// \p{...} support needs (derived Alphabetic / Uppercase /
// Lowercase additions, White_Space, hex-digit sets, Emoji,
// Math, and a documented set of scripts).
//
// Data source: the Unicode Character Database as exposed by
// this runtime's Unicode property escapes. The generated
// tables are Unicode data: Copyright © 1991-2026 Unicode,
// Inc.; Unicode License v3. See THIRD_PARTY_NOTICES.md.
//
// Usage: node scripts/gen_unicode_props.mjs > src/unicode_props.mbt

const MAX = 0x10ffff;

function propertySet(spec) {
  const re = new RegExp(`^\\p{${spec}}$`, "u");
  const set = new Set();
  for (let cp = 0; cp <= MAX; cp++) {
    if (re.test(String.fromCodePoint(cp))) set.add(cp);
  }
  return set;
}

function rangesOf(set) {
  const sorted = [...set].sort((a, b) => a - b);
  const ranges = [];
  for (const cp of sorted) {
    const last = ranges[ranges.length - 1];
    if (last && cp === last[1] + 1) last[1] = cp;
    else ranges.push([cp, cp]);
  }
  return ranges;
}

function minus(a, b) {
  return new Set([...a].filter((x) => !b.has(x)));
}

function union(...sets) {
  const out = new Set();
  for (const s of sets) for (const x of s) out.add(x);
  return out;
}

const categories = [
  "Lu", "Ll", "Lt", "Lm", "Lo",
  "Mn", "Mc", "Me",
  "Nd", "Nl", "No",
  "Pc", "Pd", "Ps", "Pe", "Pi", "Pf", "Po",
  "Sm", "Sc", "Sk", "So",
  "Zs", "Zl", "Zp",
  "Cc", "Cf", "Cs", "Co",
];
const catSets = categories.map((c) => propertySet(`gc=${c}`));

// Merged intervals of constant category; gaps are Cn
// (unassigned), which the lookup reports as "Cn".
const intervals = [];
{
  let start = 0;
  let prev = null;
  const catOf = (cp) => {
    for (let i = 0; i < categories.length; i++) {
      if (catSets[i].has(cp)) return categories[i];
    }
    return "Cn";
  };
  for (let cp = 0; cp <= MAX; cp++) {
    const c = catOf(cp);
    if (prev === null) {
      prev = c;
      start = cp;
    } else if (c !== prev) {
      if (prev !== "Cn") intervals.push([start, cp - 1, prev]);
      start = cp;
      prev = c;
    }
  }
  if (prev !== "Cn") intervals.push([start, MAX, prev]);
}

const letters = union(
  ...["Lu", "Ll", "Lt", "Lm", "Lo"].map(
    (c) => catSets[categories.indexOf(c)],
  ),
);
const tables = [
  // Alphabetic = L + Nl + Other_Alphabetic; only the
  // Other_Alphabetic additions are stored.
  [
    "other_alphabetic_ranges",
    rangesOf(
      minus(
        propertySet("Alphabetic"),
        union(letters, catSets[categories.indexOf("Nl")]),
      ),
    ),
  ],
  // Uppercase = Lu + Other_Uppercase.
  [
    "other_uppercase_ranges",
    rangesOf(
      minus(propertySet("Uppercase"), catSets[categories.indexOf("Lu")]),
    ),
  ],
  // Lowercase = Ll + Other_Lowercase.
  [
    "other_lowercase_ranges",
    rangesOf(
      minus(propertySet("Lowercase"), catSets[categories.indexOf("Ll")]),
    ),
  ],
  ["white_space_ranges", rangesOf(propertySet("White_Space"))],
  ["ascii_hex_digit_ranges", rangesOf(propertySet("ASCII_Hex_Digit"))],
  ["hex_digit_ranges", rangesOf(propertySet("Hex_Digit"))],
  ["emoji_ranges", rangesOf(propertySet("Emoji"))],
  ["math_ranges", rangesOf(propertySet("Math"))],
];

// Further ECMA-262 binary properties whose tables stay
// small. The large derived sets (ID_Start / ID_Continue /
// XID_*, Grapheme_*, the Changes_When_* family, Cased,
// Case_Ignorable, Alphabetic-sized tables) are not stored;
// `Assigned` needs no table (it is "category is not Cn").
// Names here are the canonical property names; the table
// name is the lowercased name plus `_ranges`.
const binaryProperties = [
  "Dash",
  "Default_Ignorable_Code_Point",
  "Deprecated",
  "Diacritic",
  "Emoji_Component",
  "Emoji_Modifier",
  "Emoji_Modifier_Base",
  "Emoji_Presentation",
  "Extended_Pictographic",
  "Extender",
  "IDS_Binary_Operator",
  "IDS_Trinary_Operator",
  "Ideographic",
  "Join_Control",
  "Logical_Order_Exception",
  "Noncharacter_Code_Point",
  "Pattern_Syntax",
  "Pattern_White_Space",
  "Quotation_Mark",
  "Radical",
  "Regional_Indicator",
  "Sentence_Terminal",
  "Soft_Dotted",
  "Terminal_Punctuation",
  "Unified_Ideograph",
  "Variation_Selector",
];
for (const prop of binaryProperties) {
  tables.push([
    `${prop.toLowerCase()}_ranges`,
    rangesOf(propertySet(prop)),
  ]);
}

const scripts = [
  "Latin", "Greek", "Cyrillic", "Armenian", "Hebrew", "Arabic",
  "Devanagari", "Thai", "Tibetan", "Mongolian", "Ethiopic",
  "Georgian", "Hangul", "Han", "Hiragana", "Katakana",
  "Bopomofo", "Common", "Inherited",
];
for (const script of scripts) {
  tables.push([
    `script_${script.toLowerCase()}_ranges`,
    rangesOf(propertySet(`sc=${script}`)),
  ]);
  // Script_Extensions (`scx=`): characters used with the
  // script beyond those whose Script value it is.
  tables.push([
    `scriptx_${script.toLowerCase()}_ranges`,
    rangesOf(propertySet(`scx=${script}`)),
  ]);
}

const out = [];
out.push("///|");
out.push("/// Unicode property tables for the regex engine's");
out.push("/// `\\p{...}` escapes (see `pattern.mbt`): merged");
out.push("/// general-category intervals (gaps are Cn,");
out.push("/// unassigned) plus range tables for the derived");
out.push("/// and script properties moonmark supports.");
out.push("/// Generated by `scripts/gen_unicode_props.mjs`");
out.push("/// from the Unicode Character Database");
out.push(`/// (Unicode ${process.versions.unicode}).`);
out.push("/// Copyright © 1991-2026 Unicode, Inc.;");
out.push("/// Unicode License v3. See THIRD_PARTY_NOTICES.md.");
out.push(
  `let unicode_category_intervals : Array[(Int32, Int32, String)] = [`,
);
for (const [s, e, c] of intervals) {
  out.push(`  (${s}, ${e}, "${c}"),`);
}
out.push("]");
for (const [name, ranges] of tables) {
  out.push("");
  out.push("///|");
  out.push(`let ${name} : Array[(Int32, Int32)] = [`);
  for (const [s, e] of ranges) {
    out.push(`  (${s}, ${e}),`);
  }
  out.push("]");
}
console.log(out.join("\n"));
