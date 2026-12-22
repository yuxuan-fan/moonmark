#!/usr/bin/env node
// Generate src/regex/unicode_props.mbt: Unicode general-category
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
// Usage: node scripts/gen_unicode_props.mjs > src/regex/unicode_props.mbt
// Requires a Node runtime whose Unicode version is 17.0
// (process.versions.unicode); the script refuses to run
// otherwise, so the tables cannot silently drift.

import {
  emitPackedLet,
  packInts,
  packNamedInts,
  packPairs,
  packRanges,
  packTaggedRanges,
  packTriples,
} from "./packed_table.mjs";

if (process.versions.unicode !== "17.0") {
  throw new Error(
    `gen_unicode_props: need Unicode 17.0 runtime, got ${process.versions.unicode}`,
  );
}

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
// small. The large derived sets are stored as small
// deltas against the category table below (ID_Start /
// ID_Continue / XID_*, Grapheme_Extend, Cased,
// Case_Ignorable) or as one shared mask table (the
// Changes_When_* family); `Assigned` and `Grapheme_Base`
// need no table (they are derived from the category
// table in pattern.mbt).
// Names here are the canonical property names; the table
// name is the lowercased name plus `_ranges`.
const binaryProperties = [
  "Bidi_Control",
  "Bidi_Mirrored",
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

// Derived binary properties as deltas against the
// general-category table (plus, for ID_Continue and the
// XID pair, against ID_Start / ID_Continue themselves).
// Each delta is verified exact against the full set
// before it is emitted.
const catSet = (c) => catSets[categories.indexOf(c)];
function deltaTables(name, full, base) {
  const add = minus(full, base);
  const remove = minus(base, full);
  // Reconstruct and compare, so a wrong base fails the
  // generation instead of shipping a wrong table.
  const rebuilt = minus(union(base, add), remove);
  if (
    rebuilt.size !== full.size ||
    [...full].some((cp) => !rebuilt.has(cp))
  ) {
    throw new Error(`delta reconstruction failed for ${name}`);
  }
  if (add.size > 0) tables.push([`${name}_extra_ranges`, rangesOf(add)]);
  if (remove.size > 0) {
    tables.push([`${name}_excluded_ranges`, rangesOf(remove)]);
  }
}
const idStart = propertySet("ID_Start");
const idContinue = propertySet("ID_Continue");
deltaTables("id_start", idStart, union(letters, catSet("Nl")));
deltaTables(
  "id_continue",
  idContinue,
  union(idStart, catSet("Mn"), catSet("Mc"), catSet("Nd"), catSet("Pc")),
);
deltaTables("xid_start", propertySet("XID_Start"), idStart);
deltaTables("xid_continue", propertySet("XID_Continue"), idContinue);
deltaTables(
  "cased",
  propertySet("Cased"),
  union(catSet("Lu"), catSet("Ll"), catSet("Lt")),
);
deltaTables(
  "case_ignorable",
  propertySet("Case_Ignorable"),
  union(catSet("Mn"), catSet("Me"), catSet("Cf"), catSet("Lm"), catSet("Sk")),
);
deltaTables(
  "grapheme_extend",
  propertySet("Grapheme_Extend"),
  union(catSet("Mn"), catSet("Me")),
);

// The Changes_When_* family shares one mask table:
// bit 0 Lowercased, 1 Uppercased, 2 Titlecased,
// 3 Casefolded, 4 NFKC_Casefolded. Casemapped is
// "any of bits 0-3", verified here.
const changesSets = [
  "Changes_When_Lowercased",
  "Changes_When_Uppercased",
  "Changes_When_Titlecased",
  "Changes_When_Casefolded",
  "Changes_When_NFKC_Casefolded",
].map(propertySet);
{
  const casemapped = propertySet("Changes_When_Casemapped");
  const union4 = union(...changesSets.slice(0, 4));
  if (
    casemapped.size !== union4.size ||
    [...casemapped].some((cp) => !union4.has(cp))
  ) {
    throw new Error("Changes_When_Casemapped is not the union of bits 0-3");
  }
}
const changesMaskRanges = [];
{
  let start = -1;
  let prevMask = 0;
  for (let cp = 0; cp <= MAX + 1; cp++) {
    let mask = 0;
    if (cp <= MAX) {
      changesSets.forEach((set, i) => {
        if (set.has(cp)) mask |= 1 << i;
      });
    }
    if (mask !== prevMask) {
      if (prevMask !== 0) changesMaskRanges.push([start, cp - 1, prevMask]);
      start = cp;
      prevMask = mask;
    }
  }
}

// Every Unicode script value ECMA-262 accepts (long
// name and four-letter code), in PropertyValueAliases
// order. Generation verifies that the Script values
// partition the whole code space exactly, so a missing
// script fails the build instead of shipping silently.
const scripts = [
  ["Adlm", "Adlam"],
  ["Aghb", "Caucasian_Albanian"],
  ["Ahom", "Ahom"],
  ["Arab", "Arabic"],
  ["Armi", "Imperial_Aramaic"],
  ["Armn", "Armenian"],
  ["Avst", "Avestan"],
  ["Bali", "Balinese"],
  ["Bamu", "Bamum"],
  ["Bass", "Bassa_Vah"],
  ["Batk", "Batak"],
  ["Beng", "Bengali"],
  ["Bhks", "Bhaiksuki"],
  ["Bopo", "Bopomofo"],
  ["Brah", "Brahmi"],
  ["Brai", "Braille"],
  ["Bugi", "Buginese"],
  ["Buhd", "Buhid"],
  ["Cakm", "Chakma"],
  ["Cans", "Canadian_Aboriginal"],
  ["Cari", "Carian"],
  ["Cham", "Cham"],
  ["Cher", "Cherokee"],
  ["Chrs", "Chorasmian"],
  ["Copt", "Coptic"],
  ["Cpmn", "Cypro_Minoan"],
  ["Cprt", "Cypriot"],
  ["Cyrl", "Cyrillic"],
  ["Deva", "Devanagari"],
  ["Diak", "Dives_Akuru"],
  ["Dogr", "Dogra"],
  ["Dsrt", "Deseret"],
  ["Dupl", "Duployan"],
  ["Egyp", "Egyptian_Hieroglyphs"],
  ["Elba", "Elbasan"],
  ["Elym", "Elymaic"],
  ["Ethi", "Ethiopic"],
  ["Geor", "Georgian"],
  ["Glag", "Glagolitic"],
  ["Gong", "Gunjala_Gondi"],
  ["Gonm", "Masaram_Gondi"],
  ["Goth", "Gothic"],
  ["Gran", "Grantha"],
  ["Grek", "Greek"],
  ["Gujr", "Gujarati"],
  ["Guru", "Gurmukhi"],
  ["Hang", "Hangul"],
  ["Hani", "Han"],
  ["Hano", "Hanunoo"],
  ["Hatr", "Hatran"],
  ["Hebr", "Hebrew"],
  ["Hira", "Hiragana"],
  ["Hluw", "Anatolian_Hieroglyphs"],
  ["Hmng", "Pahawh_Hmong"],
  ["Hmnp", "Nyiakeng_Puachue_Hmong"],
  ["Hung", "Old_Hungarian"],
  ["Ital", "Old_Italic"],
  ["Java", "Javanese"],
  ["Kali", "Kayah_Li"],
  ["Kana", "Katakana"],
  ["Kawi", "Kawi"],
  ["Khar", "Kharoshthi"],
  ["Khmr", "Khmer"],
  ["Khoj", "Khojki"],
  ["Kits", "Khitan_Small_Script"],
  ["Knda", "Kannada"],
  ["Kthi", "Kaithi"],
  ["Lana", "Tai_Tham"],
  ["Laoo", "Lao"],
  ["Latn", "Latin"],
  ["Lepc", "Lepcha"],
  ["Limb", "Limbu"],
  ["Lina", "Linear_A"],
  ["Linb", "Linear_B"],
  ["Lisu", "Lisu"],
  ["Lyci", "Lycian"],
  ["Lydi", "Lydian"],
  ["Mahj", "Mahajani"],
  ["Maka", "Makasar"],
  ["Mand", "Mandaic"],
  ["Mani", "Manichaean"],
  ["Marc", "Marchen"],
  ["Medf", "Medefaidrin"],
  ["Mend", "Mende_Kikakui"],
  ["Merc", "Meroitic_Cursive"],
  ["Mero", "Meroitic_Hieroglyphs"],
  ["Mlym", "Malayalam"],
  ["Modi", "Modi"],
  ["Mong", "Mongolian"],
  ["Mroo", "Mro"],
  ["Mtei", "Meetei_Mayek"],
  ["Mult", "Multani"],
  ["Mymr", "Myanmar"],
  ["Nagm", "Nag_Mundari"],
  ["Nand", "Nandinagari"],
  ["Narb", "Old_North_Arabian"],
  ["Nbat", "Nabataean"],
  ["Newa", "Newa"],
  ["Nkoo", "Nko"],
  ["Nshu", "Nushu"],
  ["Ogam", "Ogham"],
  ["Olck", "Ol_Chiki"],
  ["Orkh", "Old_Turkic"],
  ["Orya", "Oriya"],
  ["Osge", "Osage"],
  ["Osma", "Osmanya"],
  ["Ougr", "Old_Uyghur"],
  ["Palm", "Palmyrene"],
  ["Pauc", "Pau_Cin_Hau"],
  ["Perm", "Old_Permic"],
  ["Phag", "Phags_Pa"],
  ["Phli", "Inscriptional_Pahlavi"],
  ["Phlp", "Psalter_Pahlavi"],
  ["Phnx", "Phoenician"],
  ["Plrd", "Miao"],
  ["Prti", "Inscriptional_Parthian"],
  ["Rjng", "Rejang"],
  ["Rohg", "Hanifi_Rohingya"],
  ["Runr", "Runic"],
  ["Samr", "Samaritan"],
  ["Sarb", "Old_South_Arabian"],
  ["Saur", "Saurashtra"],
  ["Sgnw", "SignWriting"],
  ["Shaw", "Shavian"],
  ["Shrd", "Sharada"],
  ["Sidd", "Siddham"],
  ["Sind", "Khudawadi"],
  ["Sinh", "Sinhala"],
  ["Sogd", "Sogdian"],
  ["Sogo", "Old_Sogdian"],
  ["Sora", "Sora_Sompeng"],
  ["Soyo", "Soyombo"],
  ["Sund", "Sundanese"],
  ["Sylo", "Syloti_Nagri"],
  ["Syrc", "Syriac"],
  ["Tagb", "Tagbanwa"],
  ["Takr", "Takri"],
  ["Tale", "Tai_Le"],
  ["Talu", "New_Tai_Lue"],
  ["Taml", "Tamil"],
  ["Tang", "Tangut"],
  ["Tavt", "Tai_Viet"],
  ["Telu", "Telugu"],
  ["Tfng", "Tifinagh"],
  ["Tglg", "Tagalog"],
  ["Thaa", "Thaana"],
  ["Thai", "Thai"],
  ["Tibt", "Tibetan"],
  ["Tirh", "Tirhuta"],
  ["Tnsa", "Tangsa"],
  ["Toto", "Toto"],
  ["Ugar", "Ugaritic"],
  ["Vaii", "Vai"],
  ["Vith", "Vithkuqi"],
  ["Wara", "Warang_Citi"],
  ["Wcho", "Wancho"],
  ["Xpeo", "Old_Persian"],
  ["Xsux", "Cuneiform"],
  ["Yezi", "Yezidi"],
  ["Yiii", "Yi"],
  ["Zanb", "Zanabazar_Square"],
  ["Zinh", "Inherited"],
  ["Zyyy", "Common"],
  ["Zzzz", "Unknown"],
  ["Gara", "Garay"],
  ["Gukh", "Gurung_Khema"],
  ["Krai", "Kirat_Rai"],
  ["Onao", "Ol_Onal"],
  ["Sunu", "Sunuwar"],
  ["Todr", "Todhri"],
  ["Tutg", "Tulu_Tigalari"],
  ["Berf", "Beria_Erfe"],
  ["Sidt", "Sidetic"],
  ["Tols", "Tolong_Siki"],
  ["Tayo", "Tai_Yo"]
];
const scriptSets = scripts.map(([, name]) => propertySet(`sc=${name}`));
const scriptxSets = scripts.map(([, name]) =>
  propertySet(`scx=${name}`),
);
{
  const cover = new Int16Array(MAX + 1);
  for (const set of scriptSets) {
    for (const cp of set) cover[cp] += 1;
  }
  for (let cp = 0; cp <= MAX; cp++) {
    if (cover[cp] !== 1) {
      throw new Error(
        `script partition broken at U+${cp.toString(16)}: ${cover[cp]}`,
      );
    }
  }
  // Script_Extensions is a superset of Script for real
  // scripts, but a subset for Inherited / Common (their
  // characters used with specific scripts list those
  // scripts instead), so both deltas are stored and the
  // reconstruction is verified below.
}
// Merged intervals of constant script index.
const scriptIntervals = [];
{
  const indexOf = new Int32Array(MAX + 1);
  scriptSets.forEach((set, i) => {
    for (const cp of set) indexOf[cp] = i;
  });
  let start = 0;
  for (let cp = 1; cp <= MAX + 1; cp++) {
    if (cp > MAX || indexOf[cp] !== indexOf[start]) {
      scriptIntervals.push([start, cp - 1, indexOf[start]]);
      start = cp;
    }
  }
}
// Script_Extensions as deltas against Script, grouped
// by script index with offsets tables for binary
// search: scx = (sc - excluded) + extra.
const scriptxExtra = [];
const scriptxExtraOffsets = [0];
const scriptxExcluded = [];
const scriptxExcludedOffsets = [0];
scripts.forEach(([, name], i) => {
  const extra = minus(scriptxSets[i], scriptSets[i]);
  const excluded = minus(scriptSets[i], scriptxSets[i]);
  const rebuilt = union(minus(scriptSets[i], excluded), extra);
  if (
    rebuilt.size !== scriptxSets[i].size ||
    [...scriptxSets[i]].some((cp) => !rebuilt.has(cp))
  ) {
    throw new Error(`scx reconstruction failed for ${name}`);
  }
  for (const [s, e] of rangesOf(extra)) scriptxExtra.push([s, e]);
  scriptxExtraOffsets.push(scriptxExtra.length);
  for (const [s, e] of rangesOf(excluded)) {
    scriptxExcluded.push([s, e]);
  }
  scriptxExcludedOffsets.push(scriptxExcluded.length);
});
// Normalized (lowercase, no `_`/`-`/space) script names
// and codes, sorted for binary search. Qaai is the
// PropertyValueAliases alias for Inherited.
const scriptNames = [];
scripts.forEach(([code, name], i) => {
  const norm = (v) => v.toLowerCase().replace(/[_\- ]/g, "");
  scriptNames.push([norm(name), i]);
  scriptNames.push([norm(code), i]);
});
scriptNames.push(["qaai", scripts.findIndex(([, n]) => n === "Inherited")]);
scriptNames.sort((a, b) => (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0));
// A script whose name equals its code (Ahom) appears
// once; a name shared by two scripts is a build error.
for (let i = scriptNames.length - 1; i > 0; i--) {
  if (scriptNames[i][0] === scriptNames[i - 1][0]) {
    if (scriptNames[i][1] !== scriptNames[i - 1][1]) {
      throw new Error(`duplicate script name ${scriptNames[i][0]}`);
    }
    scriptNames.splice(i, 1);
  }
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
out.push("///");
out.push("/// Tables are stored as packed strings (delta/varint");
out.push("/// encoding, `scripts/packed_table.mjs`) and decoded");
out.push("/// at load by `src/internal/packed.mbt` into the same");
out.push("/// range arrays; tuple literals made the JS bundle");
out.push("/// several times larger.");
out.push("");
out.push("///|");
out.push(
  emitPackedLet(
    "unicode_category_intervals",
    "Array[(Int32, Int32, String)]",
    "decode_packed_tagged_ranges",
    packTaggedRanges(intervals, categories),
    // Tag-name array wrapped the way `moon fmt` leaves it,
    // so regeneration is byte-identical to the committed
    // file.
    (() => {
      const items = categories.map((c) => `"${c}"`);
      const lines = [];
      let line = "    ";
      for (const item of items) {
        if (line.length + item.length + 2 > 82 && line.trim()) {
          lines.push(line.trimEnd());
          line = "    ";
        }
        line += `${item}, `;
      }
      lines.push(line.trimEnd());
      return `[\n${lines.join("\n")}\n  ]`;
    })(),
  ),
);
for (const [name, ranges] of tables) {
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
out.push("");
out.push("///|");
out.push("/// Changes_When_* mask table (see");
out.push("/// scripts/gen_unicode_props.mjs): bit 0");
out.push("/// Lowercased, 1 Uppercased, 2 Titlecased,");
out.push("/// 3 Casefolded, 4 NFKC_Casefolded.");
out.push(
  emitPackedLet(
    "changes_when_mask_ranges",
    "Array[(Int32, Int32, Int32)]",
    "decode_packed_triples",
    packTriples(changesMaskRanges),
  ),
);
out.push("");
out.push("///|");
out.push("/// Script intervals: merged ranges of constant");
out.push("/// script index (see `unicode_script_names`).");
out.push(
  emitPackedLet(
    "unicode_script_intervals",
    "Array[(Int32, Int32, Int32)]",
    "decode_packed_triples",
    packTriples(scriptIntervals),
  ),
);
out.push("");
out.push("///|");
out.push("/// Script_Extensions deltas against Script,");
out.push("/// grouped by script index; script i owns");
out.push("/// entries offsets[i] ..< offsets[i + 1].");
out.push("/// scx = (sc - excluded) + extra. Grouped, so");
out.push("/// the ranges are not globally sorted and use");
out.push("/// the any-order pair encoding.");
out.push(
  emitPackedLet(
    "unicode_scriptx_extra_ranges",
    "Array[(Int32, Int32)]",
    "decode_packed_pairs_any",
    packPairs(scriptxExtra, "any"),
  ),
);
out.push("");
out.push("///|");
out.push(
  emitPackedLet(
    "unicode_scriptx_extra_offsets",
    "Array[Int32]",
    "decode_packed_ints",
    packInts(scriptxExtraOffsets),
  ),
);
out.push("");
out.push("///|");
out.push(
  emitPackedLet(
    "unicode_scriptx_excluded_ranges",
    "Array[(Int32, Int32)]",
    "decode_packed_pairs_any",
    packPairs(scriptxExcluded, "any"),
  ),
);
out.push("");
out.push("///|");
out.push(
  emitPackedLet(
    "unicode_scriptx_excluded_offsets",
    "Array[Int32]",
    "decode_packed_ints",
    packInts(scriptxExcludedOffsets),
  ),
);
out.push("");
out.push("///|");
out.push("/// Normalized script names and four-letter");
out.push("/// codes mapped to script index, sorted.");
out.push(
  emitPackedLet(
    "unicode_script_names",
    "Array[(String, Int32)]",
    "decode_packed_named_ints",
    packNamedInts(scriptNames),
  ),
);
console.log(out.join("\n"));
