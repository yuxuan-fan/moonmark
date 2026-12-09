///|
/// Embedded JSONTestSuite cases (nst/JSONTestSuite master,
/// `test_parsing`) — SAMPLED SUBSET, not the full set.
///
/// 25 cases: 14 must-parse (y_*) and 11 must-fail (n_*),
/// each fetched live on 2026-12-09 and embedded verbatim
/// below (file names without `.json`). The full set has 331
/// files (95 y_*, 199 n_*, 37 i_*); downloading all of them
/// from this VM is blocked right now (egress throttling plus
/// a bulk-download approval that timed out with no user
/// present). When the full download succeeds, regenerate
/// this file with `scripts/gen_json_spec_data.py` (it reads
/// `~/workspace/moonbit-hackathon/jts-data/` and embeds all
/// 331 files, skipping only non-UTF-8 ones) and raise the
/// locked totals in `json_spec_wbtest.mbt`.
///
/// Sampled cases were chosen to span every category the
/// suite tests: arrays, objects, numbers (exponents,
/// capital E, minus zero, extreme values), strings (all
/// escapes, surrogate pairs), lonely top-level values,
/// trailing commas, unclosed input, bad numbers, incomplete
/// literals and non-JSON whitespace.

///|
/// One embedded JSONTestSuite case. `kind` is `must_parse`
/// (y_*), `must_fail` (n_*) or `impl_defined` (i_*).
pub(all) struct JsonCase {
  name : String
  input : String
  kind : String
}

///|
/// All embedded JSONTestSuite cases (sampled subset, 25).
pub fn json_spec_cases() -> Array[JsonCase] {
  [
    JsonCase::{
      name: "y_array_arraysWithSpaces",
      input: "[[] ]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_array_heterogeneous",
      input: "[null, 1, \"1\", {}]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_number",
      input: "[123e65]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_number_0e+1",
      input: "[0e+1]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_number_minus_zero",
      input: "[-0]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_number_real_capital_e_neg_exp",
      input: "[1E-2]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_object_basic",
      input: "{\"asd\":\"sdf\"}",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_object_duplicated_key",
      input: "{\"a\":\"b\",\"a\":\"c\"}",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_object_extreme_numbers",
      input: "{ \"min\": -1.0e+28, \"max\": 1.0e+28 }",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_string_accepted_surrogate_pair",
      input: "[\"\\uD801\\udc37\"]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_string_allowed_escapes",
      input: "[\"\\\"\\\\\\/\\b\\f\\n\\r\\t\"]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_structure_lonely_false",
      input: "false",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_string_simple_ascii",
      input: "[\"asd \"]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "y_array_empty",
      input: "[]",
      kind: "must_parse",
    },
    JsonCase::{
      name: "n_array_double_comma",
      input: "[1,,2]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_array_comma_after_close",
      input: "[\"\"],",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_array_unclosed",
      input: "[\"\"",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_number_+1",
      input: "[+1]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_number_-01",
      input: "[-01]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_number_0.1.2",
      input: "[0.1.2]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_number_NaN",
      input: "[NaN]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_number_Inf",
      input: "[Inf]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_incomplete_false",
      input: "[fals]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_array_number_and_several_commas",
      input: "[1,,]",
      kind: "must_fail",
    },
    JsonCase::{
      name: "n_array_spaces_vertical_tab_formfeed",
      input: "[\" a\"\u{C}]",
      kind: "must_fail",
    },
  ]
}
