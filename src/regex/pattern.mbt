///|
/// A regular-expression engine, built for one job:
/// JSON Schema `pattern` / `patternProperties` (see
/// `schema.mbt`). JSON Schema patterns are ECMA-262 regular
/// expressions, and full ECMA-262 compatibility is this
/// engine's delivery goal; the syntax implemented so far is
/// listed below, with search semantics (the pattern may
/// match anywhere in the string — it is NOT anchored unless
/// the pattern itself says `^` / `$`).
///
/// Supported syntax:
/// - literal characters, and escapes `\d \D \w \W \s \S`
///   `\n \r \t \f \v \0` `\xHH` `\uHHHH`, plus `\.` and any
///   other escaped punctuation as a literal (so `\\`, `\/`,
///   `\*`, ... match themselves)
/// - `.` (any character except a line terminator:
///   `\\n`, `\\r`, U+2028, U+2029; the `s` flag lifts
///   that exclusion)
/// - character classes `[...]` (ranges, `[^...]` negation,
///   escapes inside the class, a leading `]` and a leading
///   or trailing `-` taken literally)
/// - anchors `^` `$`, word boundaries `\b` `\B`
/// - groups `(...)`, `(?:...)` and named groups
///   `(?<name>...)`, alternation `|`; a group name may
///   repeat in disjoint alternatives (ES2025), as in
///   `(?<a>x)|(?<a>y)`, but two groups of one name that
///   could both participate in a single match — in one
///   branch, or in branches of different alternations
///   along one path — are an error
/// - backreferences `\1`, `\2`, ... (any number of
///   digits, so `\10` is group 10 when the pattern has at
///   least ten groups) and `\k<name>` (a reference to a
///   group that did not participate matches the empty
///   string, as ECMA-262 provides; for a repeated name
///   it reads whichever of the groups participated, and
///   the empty string when none did)
/// - legacy octal escapes (ECMA-262 Annex B): a decimal
///   escape whose value exceeds the number of groups is
///   read as an octal escape (`\10` with fewer than ten
///   groups is U+0008, `\01` is U+0001, `\400` is a
///   space followed by `0`), and `\8` / `\9` with no
///   such group are the literal digits; the same octal
///   reading applies inside character classes
/// - lookaround `(?=...)`, `(?!...)`, `(?<=...)`,
///   `(?<!...)` (variable-length lookbehind included;
///   captures made inside a positive lookahead/lookbehind
///   are retained, as ECMA-262 provides)
/// - quantifiers `*` `+` `?` `{n}` `{n,}` `{n,m}`, with an
///   optional lazy `?` suffix (honoured by `regex_exec`'s
///   preference order; existence search is unaffected)
/// - Unicode property escapes `\\p{...}` / `\\P{...}` (also
///   inside character classes): every general category by
///   short or long name (`\\p{L}`, `\\p{Lu}`,
///   `\\p{Uppercase_Letter}`, `\\p{gc=Nd}`), every
///   ECMA-262 binary property (by canonical name or
///   PropertyAliases short name), and all 175 Unicode
///   scripts (`\\p{sc=Han}` or the four-letter code
///   `\\p{sc=Hani}`; `\\p{scx=...}` reads
///   Script_Extensions). Property names match loosely
///   (case, `_`, `-` and spaces ignored), as Unicode
///   prescribes. The Unicode properties of strings
///   (`\\p{Basic_Emoji}`, `\\p{RGI_Emoji}` and kin)
///   are `v`-mode only, by exact name, inside a class
///   or standing alone as an atom; `\\P{...}` of a
///   string property is an error, as ECMA-262
///   provides (see the `v` flag below).
///
/// Flags (`regex_search_with_flags` /
/// `regex_is_valid_with_flags` / `regex_exec` /
/// `regex_match_all`; `regex_search` itself is the
/// flagless form JSON Schema uses). All eight ECMA-262
/// flags are implemented:
/// - `i` (ignoreCase): literals, character classes
///   (ranges, `\\p{...}` and the `\\d` / `\\w` / `\\s`
///   kinds included), `\\q{...}` strings and
///   backreferences match case-insensitively, by
///   ECMA-262 Canonicalize — Unicode simple case folding
///   with `u` / `v` (so `k` matches U+212A KELVIN SIGN
///   and `\\p{Lu}` matches `a`), the legacy uppercase
///   reading without (so neither of those matches).
///   With `i` and `u` / `v`, `\\w` and `\\b` also count
///   code points that fold to a word character (U+212A,
///   U+017F) as word characters, as ECMA-262 provides.
/// - `m` (multiline): `^` and `$` also match after /
///   before a line terminator (`\\n`, `\\r`, U+2028,
///   U+2029), not only at the ends of the text.
/// - `s` (dotAll): `.` matches any character, line
///   terminators included; without it `.` excludes
///   exactly the four line terminators above.
/// - `u` (unicode mode): `\\u{...}` code-point escapes,
///   surrogate-pair escapes read as one code point,
///   identity escapes restricted to syntax characters,
///   no legacy octal escapes, `[]` is the empty class,
///   quantifiers may not follow assertions or stand
///   alone, and a lone `]` / `}` / `{` is an error.
/// - `v` (unicodeSets mode): everything `u` does, plus
///   character-class set operations — nested classes
///   `[[a][b]]`, intersection `[[a-z]&&[^aeiou]]` (the
///   operands of `&&` / `--` are single class operands:
///   a character, an escape such as `\\w` or `\\p{L}`,
///   a `\\q{...}` string disjunction, or a nested class;
///   a range or a multi-item union must be wrapped in a
///   nested class, and `&&` and `--` do not mix at one
///   level), subtraction `[[a-z]--[aeiou]]`, and string
///   literals `\\q{ab|cd}` inside classes (an alternative
///   may be empty or a single character; a class matching
///   strings matches any of them, and set operations
///   apply to the strings as set members), and the
///   Unicode properties of strings — `Basic_Emoji`,
///   `Emoji_Keycap_Sequence`,
///   `RGI_Emoji_Modifier_Sequence`,
///   `RGI_Emoji_Flag_Sequence`,
///   `RGI_Emoji_Tag_Sequence`,
///   `RGI_Emoji_ZWJ_Sequence` and their union
///   `RGI_Emoji` — inside classes (where set
///   operations apply to their sequences as set
///   members, so `[\\p{RGI_Emoji}&&\\p{Basic_Emoji}]`
///   keeps only the basic emoji and
///   `[[\\p{RGI_Emoji}]--[\\p{RGI_Emoji_Flag_Sequence}]]`
///   drops the flags) and as standalone atoms. A class
///   matching strings tries the longest member first
///   and backtracks to shorter ones. A negated class
///   may not contain a string whose length is not
///   one, as ECMA-262 provides. Reserved punctuators
///   `( ) [ ] { } / - \\ |` must be escaped inside a
///   `v`-mode class (and inside `\\q{...}`), as must
///   doubled reserved punctuators (`!!`, `##`, `~~`,
///   ...); a single `&` or `!` is a literal.
///
/// - `d` (hasIndices): `regex_exec` / `regex_match_all`
///   results carry start/end index pairs for the whole
///   match and every group, named groups included.
/// - `g` (global): `regex_exec` searches from the given
///   `last_index` and reports the next one;
///   `regex_match_all` iterates every match.
/// - `y` (sticky): the match must start exactly at
///   `last_index` (`regex_search_with_flags`, which has
///   no `last_index`, anchors at 0).
///
/// The entry points return `Err` for malformed
/// patterns (an unclosed `(` or `[`, a trailing `\\`,
/// an invalid `{n,m}`) and for a property of strings
/// used without the `v` flag or under `\\P{...}`,
/// naming the property.
///
/// Matching is by backtracking, but each node returns the
/// SET of all possible match states (end position plus the
/// capture table backreferences read) instead of a single
/// one, so quantifiers are handled by set iteration rather
/// than by recursive trial-and-error: an empty match never
/// expands forever (a repetition that adds no new state is
/// a fixed point and stops), and a step budget (100000
/// node visits) stops pathological patterns — over budget
/// the search returns `Err`, never a false no-match.
///
/// ```moonbit
/// @moonmark.regex_search("^[a-z][a-z0-9_]{2,15}$", "moon_mark1")
/// // Ok(true)
/// @moonmark.regex_search("^[a-z][a-z0-9_]{2,15}$", "1abc")
/// // Ok(false)
/// @moonmark.regex_search("(", "x")
/// // Err("unclosed group in pattern")
/// ```

///|
/// Search `text` for `pattern` (unanchored, JSON Schema
/// semantics). `Ok(true)` when the pattern matches
/// somewhere, `Ok(false)` when it does not, `Err(msg)`
/// when the pattern is invalid or uses unsupported syntax.
pub fn regex_search(pattern : String, text : String) -> Result[Bool, String] {
  regex_search_mode(pattern, RegexFlags::none(), text)
}

///|
/// Search `text` for `pattern` under ECMA-262 `flags`
/// (unanchored, like `regex_search`). All eight flags
/// are implemented: `d` (hasIndices), `g` (global), `i`
/// (ignoreCase, by ECMA-262 Canonicalize), `m`
/// (multiline `^` / `$`), `s` (dotAll), `u` (unicode),
/// `v` (unicodeSets; adds character-class set
/// operations `&&`, `--`, nested classes and
/// `\\q{...}` string literals) and `y` (sticky). For
/// this existence search `d` and `g` change nothing and
/// `y` anchors the match at position 0; use
/// `regex_exec` / `regex_match_all` for match text,
/// groups, indices and `last_index` iteration. A
/// repeated flag, an unknown flag, and `u` together
/// with `v` are an `Err` (ECMA-262 forbids the
/// combination).
///
/// ```moonbit nocheck
/// @moonmark.regex_search_with_flags("[[a-z]--[aeiou]]", "v", "b")
/// // Ok(true)
/// @moonmark.regex_search_with_flags("[[a-z]--[aeiou]]", "v", "e")
/// // Ok(false)
/// ```
pub fn regex_search_with_flags(
  pattern : String,
  flags : String,
  text : String,
) -> Result[Bool, String] {
  match parse_regex_flags(flags) {
    Err(msg) => Err(msg)
    Ok(parsed) => regex_search_mode(pattern, parsed, text)
  }
}

///|
/// The search shared by `regex_search` and
/// `regex_search_with_flags`.
fn regex_search_mode(
  pattern : String,
  flags : RegexFlags,
  text : String,
) -> Result[Bool, String] {
  match parse_regex(pattern, flags, false) {
    Err(msg) => Err(msg)
    Ok((root, group_count, _)) => {
      let matcher = RegexMatcher::new(text, flags)
      let chars = text.to_array()
      let mut start = 0
      // `y` (sticky) anchors the search at the starting
      // position — 0 for this entry point, which has no
      // lastIndex; `d` and `g` do not change whether a
      // match exists.
      let last_start = if flags.sticky { 0 } else { chars.length() }
      while start <= last_start {
        let ends = matcher.match_node(
          root,
          MatchState::initial(start, group_count),
        )
        if ends.length() > 0 {
          return Ok(true)
        }
        if matcher.over_budget() {
          return Err("pattern matching exceeded the step budget")
        }
        start += 1
      }
      Ok(false)
    }
  }
}

///|
/// True when `pattern` is a valid pattern in this engine's
/// syntax (parses without error). The text argument is
/// ignored; use `regex_search` to actually match.
pub fn regex_is_valid(pattern : String) -> Bool {
  match parse_regex(pattern, RegexFlags::none(), false) {
    Ok(_) => true
    Err(_) => false
  }
}

///|
/// True when `pattern` is a valid pattern under ECMA-262
/// `flags` (see `regex_search_with_flags` for which flags
/// are implemented).
pub fn regex_is_valid_with_flags(pattern : String, flags : String) -> Bool {
  match parse_regex_flags(flags) {
    Err(_) => false
    Ok(parsed) =>
      match parse_regex(pattern, parsed, false) {
        Ok(_) => true
        Err(_) => false
      }
  }
}

///|
/// One `regex_exec` / `regex_match_all` match. All
/// positions are character (code point) indices into the
/// text — MoonBit strings are sequences of `Char`, so
/// unlike ECMA-262's UTF-16 code-unit indices an astral
/// character counts once. `groups[i]` is capture group
/// `i + 1` (`None` when it did not participate);
/// `named_groups` holds the same for `(?<name>...)`
/// groups — one entry per name, so a name repeated in
/// disjoint alternatives reports the group that
/// participated (`None` when none did). `indices` /
/// `named_indices` are the `d` flag's start/end pairs — `indices[0]` is the whole
/// match, `indices[i + 1]` group `i + 1` — and are
/// `None` as a whole when the `d` flag is absent, as
/// ECMA-262 provides.
pub struct RegexMatch {
  text : String
  index : Int32
  end_index : Int32
  groups : Array[String?]
  named_groups : Map[String, String?]
  indices : Array[(Int32, Int32)?]?
  named_indices : Map[String, (Int32, Int32)?]?
}

///|
/// The outcome of one `regex_exec` call: the match (or
/// `None`) and the `last_index` to pass to the next call,
/// following ECMA-262 `RegExp.prototype.exec` — on a
/// match under `g` / `y` it is the match end, on failure
/// under `g` / `y` it resets to 0, and without `g` / `y`
/// it is the `last_index` that was passed in, unchanged.
pub struct RegexExec {
  match_ : RegexMatch?
  last_index : Int32
}

///|
/// ECMA-262 `RegExp.prototype.exec`: find the leftmost
/// match of `pattern` under `flags` in `text`, honouring
/// the preference order (alternation order, greedy vs
/// lazy quantifiers) and returning the match text,
/// capture groups and — under the `d` flag — indices.
///
/// `last_index` is the ECMA-262 `lastIndex`: with `g` the
/// search starts there, with `y` (sticky) the match must
/// start exactly there, and without either it is ignored
/// (the search starts at 0). A negative `last_index`
/// reads as 0; one past the end of the text fails under
/// `g` / `y`. An empty match does not advance
/// `last_index` by itself (that is `regex_match_all`'s
/// job, as in ECMA-262). All eight ECMA-262 flags
/// (`d g i m s u v y`) are implemented; `u` with `v`, a
/// repeated or unknown flag, and a malformed pattern are
/// `Err`, as is a match that exceeds the step budget.
pub fn regex_exec(
  pattern : String,
  flags : String,
  text : String,
  last_index : Int32,
) -> Result[RegexExec, String] {
  match parse_regex_flags(flags) {
    Err(msg) => Err(msg)
    Ok(parsed) => regex_exec_mode(pattern, parsed, text, last_index)
  }
}

///|
/// ECMA-262 `String.prototype.matchAll`: every match of
/// `pattern` under `flags` in `text`, in order. The `g`
/// flag is required (an `Err` without it, as ECMA-262
/// throws); `y` may be combined with it for sticky
/// iteration. After an empty match the search advances
/// by one character, as ECMA-262's AdvanceStringIndex
/// provides (one code point here, in every mode).
pub fn regex_match_all(
  pattern : String,
  flags : String,
  text : String,
) -> Result[Array[RegexMatch], String] {
  match parse_regex_flags(flags) {
    Err(msg) => Err(msg)
    Ok(parsed) =>
      if !parsed.global {
        Err("regex_match_all requires the \"g\" flag")
      } else {
        let out = []
        let mut last = 0
        let mut done = false
        while !done {
          match regex_exec_mode(pattern, parsed, text, last) {
            Err(msg) => return Err(msg)
            Ok(exec) =>
              match exec.match_ {
                None => done = true
                Some(m) => {
                  out.push(m)
                  last = if m.end_index == m.index {
                    m.end_index + 1
                  } else {
                    exec.last_index
                  }
                }
              }
          }
        }
        Ok(out)
      }
  }
}

///|
/// The exec shared by `regex_exec` and
/// `regex_match_all`.
fn regex_exec_mode(
  pattern : String,
  flags : RegexFlags,
  text : String,
  last_index : Int32,
) -> Result[RegexExec, String] {
  match parse_regex(pattern, flags, true) {
    Err(msg) => Err(msg)
    Ok((root, group_count, group_names)) => {
      let matcher = RegexMatcher::new(text, flags)
      let len = matcher.text.length()
      let stateful = flags.global || flags.sticky
      let from = if stateful {
        if last_index < 0 {
          0
        } else {
          last_index
        }
      } else {
        0
      }
      if stateful && from > len {
        return Ok(RegexExec::{ match_: None, last_index: 0, })
      }
      let last_start = if flags.sticky { from } else { len }
      let mut start = from
      while start <= last_start {
        let found = matcher.exec_node(
          root,
          MatchState::initial(start, group_count),
          fn(st) { Some(st) },
        )
        if matcher.over_budget() {
          return Err("pattern matching exceeded the step budget")
        }
        match found {
          Some(end_state) => {
            let m = build_regex_match(
              matcher.text,
              start,
              end_state,
              group_count,
              group_names,
              flags.has_indices,
            )
            return Ok(RegexExec::{
              match_: Some(m),
              last_index: if stateful {
                end_state.pos
              } else {
                last_index
              },
            })
          }
          None => start += 1
        }
      }
      Ok(RegexExec::{
        match_: None,
        last_index: if stateful {
          0
        } else {
          last_index
        },
      })
    }
  }
}

///|
/// Assemble the public match value from a finished
/// ordered match.
fn build_regex_match(
  text : Array[Char],
  start : Int32,
  end_state : MatchState,
  group_count : Int32,
  group_names : Map[String, Array[Int32]],
  has_indices : Bool,
) -> RegexMatch {
  fn slice(a : Int32, b : Int32) -> String {
    let out = []
    let mut i = a
    while i < b {
      out.push(text[i])
      i += 1
    }
    String::from_array(out)
  }

  let groups = []
  let indices = []
  indices.push(Some((start, end_state.pos)))
  let mut i = 1
  while i <= group_count {
    match end_state.caps[i] {
      Some((a, b)) => {
        groups.push(Some(slice(a, b)))
        indices.push(Some((a, b)))
      }
      None => {
        groups.push(None)
        indices.push(None)
      }
    }
    i += 1
  }
  let named_groups : Map[String, String?] = Map([])
  let named_indices : Map[String, (Int32, Int32)?] = Map([])
  for name in group_names.keys() {
    // One entry per name: a name repeated in disjoint
    // alternatives (ES2025) reports whichever of its
    // groups participated — at most one can have — and
    // `None` when none did, as ECMA-262's groups object
    // holds the name with an undefined value then.
    let mut value : String? = None
    let mut span : (Int32, Int32)? = None
    for index in group_names[name] {
      match groups[index - 1] {
        Some(_) => {
          value = groups[index - 1]
          span = indices[index]
        }
        None => ()
      }
    }
    named_groups[name] = value
    named_indices[name] = span
  }
  RegexMatch::{
    text: slice(start, end_state.pos),
    index: start,
    end_index: end_state.pos,
    groups,
    named_groups,
    indices: if has_indices {
      Some(indices)
    } else {
      None
    },
    named_indices: if has_indices {
      Some(named_indices)
    } else {
      None
    },
  }
}

///|
/// The end position of a backreference to any of
/// `indices` at `state.pos`, or `None` when it does not
/// match there. The reference reads the one group that
/// participated (for a name repeated in disjoint
/// alternatives, ES2025, at most one can have); when
/// none participated it matches the empty string, as
/// ECMA-262 provides. The captured text must repeat at
/// the current position, case-insensitively under the
/// `i` flag.
fn RegexMatcher::backref_end(
  self : RegexMatcher,
  indices : Array[Int32],
  state : MatchState,
) -> Int32? {
  let pos = state.pos
  let mut span : (Int32, Int32)? = None
  for index in indices {
    if index < state.caps.length() {
      match state.caps[index] {
        Some(participated) =>
          match span {
            // Disjoint alternatives let at most one of
            // the groups participate; should more than
            // one have, the reference does not match.
            Some(_) => return None
            None => span = Some(participated)
          }
        None => ()
      }
    }
  }
  match span {
    None => Some(pos)
    Some((cap_start, cap_end)) => {
      let len = cap_end - cap_start
      let mut ok = pos + len <= self.text.length()
      let mut i = 0
      while ok && i < len {
        if !self.chars_equal(
            self.text[pos + i].to_int(),
            self.text[cap_start + i].to_int(),
          ) {
          ok = false
        }
        i += 1
      }
      if ok {
        Some(pos + len)
      } else {
        None
      }
    }
  }
}

///|
/// The capture-group indices appearing inside `node`
/// (for the ECMA-262 rule that a repetition clears the
/// captures of groups inside it before each iteration
/// after the first).
fn collect_group_indices(node : RegexNode, out : Array[Int32]) -> Unit {
  match node {
    RegexNode::Group(index, inner) => {
      out.push(index)
      collect_group_indices(inner, out)
    }
    RegexNode::Seq(parts) | RegexNode::Alt(parts) =>
      for part in parts {
        collect_group_indices(part, out)
      }
    RegexNode::Repeat(inner, _, _, _) => collect_group_indices(inner, out)
    RegexNode::Lookahead(_, inner) => collect_group_indices(inner, out)
    RegexNode::Lookbehind(_, inner) => collect_group_indices(inner, out)
    _ => ()
  }
}

///|
/// A copy of `state` with the given capture slots
/// cleared.
fn MatchState::cleared(self : MatchState, indices : Array[Int32]) -> MatchState {
  if indices.length() == 0 {
    self
  } else {
    let caps = []
    for c in self.caps {
      caps.push(c)
    }
    for index in indices {
      if index < caps.length() {
        caps[index] = None
      }
    }
    MatchState::{ pos: self.pos, caps, }
  }
}

///|
/// Ordered (backtracking) matching for `regex_exec`:
/// the first complete match in ECMA-262 preference order
/// — alternation branches in order, greedy quantifiers
/// taking as much as possible, lazy ones as little —
/// with `cont` deciding whether a candidate end state is
/// acceptable (returning `None` backtracks). The
/// existence search (`regex_search`) keeps the set-based
/// matcher; this one exists because exec must choose
/// *which* match, not just whether one exists. Each node
/// visit counts against the same step budget.
fn RegexMatcher::exec_node(
  self : RegexMatcher,
  node : RegexNode,
  state : MatchState,
  cont : (MatchState) -> MatchState?,
) -> MatchState? {
  self.steps += 1
  if self.over_budget() {
    return None
  }
  let pos = state.pos
  match node {
    RegexNode::Empty => cont(state)
    RegexNode::Literal(code) =>
      if pos < self.text.length() &&
        self.chars_equal(self.text[pos].to_int(), code) {
        cont(state.at(pos + 1))
      } else {
        None
      }
    RegexNode::Any =>
      if pos < self.text.length() &&
        (self.flags.dot_all || !is_line_terminator(self.text[pos])) {
        cont(state.at(pos + 1))
      } else {
        None
      }
    RegexNode::Class(negated, items) =>
      if pos < self.text.length() &&
        class_matches(items, self.text[pos], self.flags) != negated {
        cont(state.at(pos + 1))
      } else {
        None
      }
    RegexNode::ClassSet(expr) => {
      // A class matching strings is a set: ECMA-262
      // reads the longest string member that lets the
      // rest match, backtracking to shorter members
      // (the empty string last). At a given position
      // each length names one candidate string, so
      // trying lengths longest-first is the whole
      // preference order.
      let mut result : MatchState? = None
      let mut len = class_expr_max_len(expr)
      if len > self.text.length() - pos {
        len = self.text.length() - pos
      }
      while result is None && len >= 0 {
        self.steps += 1
        if self.over_budget() {
          return None
        }
        if class_expr_contains(expr, self.text, pos, len, self.flags) {
          result = cont(state.at(pos + len))
        }
        len -= 1
      }
      result
    }
    RegexNode::Start =>
      if pos == 0 ||
        (
          self.flags.multiline &&
          pos > 0 &&
          is_line_terminator(self.text[pos - 1])
        ) {
        cont(state)
      } else {
        None
      }
    RegexNode::End =>
      if pos == self.text.length() ||
        (
          self.flags.multiline &&
          pos < self.text.length() &&
          is_line_terminator(self.text[pos])
        ) {
        cont(state)
      } else {
        None
      }
    RegexNode::WordBoundary(want) =>
      if is_word_boundary(self.text, pos, self.flags) == want {
        cont(state)
      } else {
        None
      }
    RegexNode::Seq(parts) => self.exec_seq(parts, 0, state, cont)
    RegexNode::Alt(branches) => {
      let mut result : MatchState? = None
      let mut i = 0
      while result is None && i < branches.length() {
        result = self.exec_node(branches[i], state, cont)
        i += 1
      }
      result
    }
    RegexNode::Repeat(inner, min, max, is_lazy) => {
      let inner_groups = []
      collect_group_indices(inner, inner_groups)
      self.exec_repeat(inner, min, max, is_lazy, inner_groups, 0, state, cont)
    }
    RegexNode::Group(index, inner) =>
      self.exec_node(inner, state, fn(st) { cont(st.captured(index, pos)) })
    RegexNode::Backref(index) =>
      match self.backref_end([index], state) {
        Some(end) => cont(state.at(end))
        None => None
      }
    RegexNode::BackrefAny(indices) =>
      match self.backref_end(indices, state) {
        Some(end) => cont(state.at(end))
        None => None
      }
    RegexNode::NamedBackref(_) => None
    RegexNode::Lookahead(positive, inner) =>
      if positive {
        // Captures made inside are retained; the position
        // does not move. Backtracking may re-enter the
        // lookahead for another capture assignment when
        // the rest of the pattern fails, as ECMA-262
        // provides.
        self.exec_node(inner, state, fn(st) { cont(st.at(pos)) })
      } else {
        match self.exec_node(inner, state, fn(st) { Some(st) }) {
          Some(_) => None
          None => if self.over_budget() { None } else { cont(state) }
        }
      }
    RegexNode::Lookbehind(positive, inner) => {
      // Try every start up to `pos`, earliest first, and
      // keep matches ending exactly at `pos`. (ECMA-262
      // evaluates lookbehind right-to-left, so when
      // several capture assignments inside could end at
      // `pos`, the distribution among groups can differ
      // from a browser's; whether it matches, and the
      // overall span, agree.)
      let mut result : MatchState? = None
      let mut start = 0
      while result is None && start <= pos {
        self.steps += 1
        if self.over_budget() {
          return None
        }
        result = self.exec_node(inner, state.at(start), fn(st) {
          if st.pos == pos {
            if positive {
              cont(st)
            } else {
              Some(st)
            }
          } else {
            None
          }
        })
        start += 1
      }
      if positive {
        result
      } else if result is None && !self.over_budget() {
        cont(state)
      } else {
        None
      }
    }
  }
}

///|
/// Ordered matching of `parts[index..]` in sequence.
fn RegexMatcher::exec_seq(
  self : RegexMatcher,
  parts : Array[RegexNode],
  index : Int32,
  state : MatchState,
  cont : (MatchState) -> MatchState?,
) -> MatchState? {
  if index >= parts.length() {
    cont(state)
  } else {
    self.exec_node(parts[index], state, fn(st) {
      self.exec_seq(parts, index + 1, st, cont)
    })
  }
}

///|
/// Ordered repetition: greedy tries one more iteration
/// before accepting, lazy accepts before trying more
/// (once `min` is met). An iteration that matches the
/// empty string once `min` is met fails that path, as
/// ECMA-262 provides, so empty-matching bodies cannot
/// loop; captures of groups inside the body are cleared
/// before each iteration after the first.
fn RegexMatcher::exec_repeat(
  self : RegexMatcher,
  inner : RegexNode,
  min : Int32,
  max : Int32,
  is_lazy : Bool,
  inner_groups : Array[Int32],
  count : Int32,
  state : MatchState,
  cont : (MatchState) -> MatchState?,
) -> MatchState? {
  self.steps += 1
  if self.over_budget() {
    return None
  }
  fn try_more() -> MatchState? {
    if max >= 0 && count >= max {
      None
    } else {
      let start_state = if count == 0 {
        state
      } else {
        state.cleared(inner_groups)
      }
      self.exec_node(inner, start_state, fn(st) {
        if st.pos == state.pos && count >= min {
          None
        } else {
          self.exec_repeat(
            inner,
            min,
            max,
            is_lazy,
            inner_groups,
            count + 1,
            st,
            cont,
          )
        }
      })
    }
  }

  if is_lazy && count >= min {
    match cont(state) {
      Some(done) => Some(done)
      None => try_more()
    }
  } else {
    match try_more() {
      Some(done) => Some(done)
      None => if count >= min { cont(state) } else { None }
    }
  }
}

///|
/// The ECMA-262 flags: `mode` is 0 (neither `u` nor
/// `v`), 1 (`u`, unicode mode) or 2 (`v`, unicodeSets
/// mode); the Bools are `i`, `m`, `s`, `d`, `g` and
/// `y`.
priv struct RegexFlags {
  mode : Int32
  ignore_case : Bool
  multiline : Bool
  dot_all : Bool
  has_indices : Bool
  global : Bool
  sticky : Bool
}

///|
/// No flags: the flagless form JSON Schema uses.
fn RegexFlags::none() -> RegexFlags {
  RegexFlags::{
    mode: 0,
    ignore_case: false,
    multiline: false,
    dot_all: false,
    has_indices: false,
    global: false,
    sticky: false,
  }
}

///|
/// Read an ECMA-262 flag string. A repeated or unknown
/// flag, and `u` with `v`, are errors naming the flag.
fn parse_regex_flags(flags : String) -> Result[RegexFlags, String] {
  let mut mode = 0
  let mut ignore_case = false
  let mut multiline = false
  let mut dot_all = false
  let mut has_indices = false
  let mut global = false
  let mut sticky = false
  let seen = []
  for c in flags.to_array() {
    let mut duplicate = false
    for other in seen {
      if other == c {
        duplicate = true
      }
    }
    if duplicate {
      return Err("duplicate regex flag \"" + c.to_string() + "\"")
    }
    seen.push(c)
    match c {
      'u' =>
        if mode == 2 {
          return Err("regex flags \"u\" and \"v\" cannot be combined")
        } else {
          mode = 1
        }
      'v' =>
        if mode == 1 {
          return Err("regex flags \"u\" and \"v\" cannot be combined")
        } else {
          mode = 2
        }
      'i' => ignore_case = true
      'm' => multiline = true
      's' => dot_all = true
      'd' => has_indices = true
      'g' => global = true
      'y' => sticky = true
      _ => return Err("unknown regex flag \"" + c.to_string() + "\"")
    }
  }
  Ok(RegexFlags::{
    mode,
    ignore_case,
    multiline,
    dot_all,
    has_indices,
    global,
    sticky,
  })
}

// ---------------------------------------------------------------------
// AST
// ---------------------------------------------------------------------

///|
/// One item inside a character class.
priv enum ClassItem {
  // Code points, not `Char`: a `\\uD83D` escape names a
  // surrogate code point no `Char` can hold, and it must
  // not silently become the replacement character.
  Single(Int32)
  Range(Int32, Int32)
  Kind(Char)
  // A Unicode property escape `\p{...}` (Bool false) or
  // `\P{...}` (Bool true, the complement). The String is
  // the canonical property name `parse_property_spec`
  // resolved the escape to.
  Prop(String, Bool)
  // Kind is one of 'd' (digit), 'w' (word), 's' (space);
  // the negated forms \D \W \S are represented by a
  // negated class holding the positive kind.
}

///|
/// One node of a parsed pattern. `Seq` is a concatenation,
/// `Alt` a list of alternatives (each an `Seq`), `Repeat`
/// is `node{min,max}` with `max == -1` for unbounded.
priv enum RegexNode {
  Empty
  Literal(Int32)
  Any
  Class(Bool, Array[ClassItem])
  // A `v`-mode character class (or a standalone
  // property of strings): the set expression. The
  // class matches a string exactly when the
  // expression's set contains it (see
  // `class_expr_contains`), so `\\q{...}` strings and
  // property-of-strings sequences need no separate
  // enumeration here.
  ClassSet(ClassExpr)
  Start
  End
  WordBoundary(Bool)
  Seq(Array[RegexNode])
  Alt(Array[RegexNode])
  Repeat(RegexNode, Int32, Int32, Bool)
  // A capturing group; the index is 1-based, in order of
  // the opening parenthesis (named groups included).
  Group(Int32, RegexNode)
  // A backreference `\1` .. `\9` / `\k<name>`, resolved
  // to the group index it refers to.
  Backref(Int32)
  // A `\k<name>` whose name repeats in disjoint
  // alternatives (ES2025), resolved to every group index
  // carrying the name: it matches the text of whichever
  // participated, the empty string when none did.
  BackrefAny(Array[Int32])
  // A named backreference before resolution (the group
  // may be defined later in the pattern); `parse_regex`
  // rewrites these to `Backref` / `BackrefAny`, so the
  // matcher never sees one.
  NamedBackref(String)
  // `(?=...)` / `(?!...)`: the Bool is true for positive.
  Lookahead(Bool, RegexNode)
  // `(?<=...)` / `(?<!...)`: the Bool is true for positive.
  Lookbehind(Bool, RegexNode)
}

///|
/// A `v`-mode character-class set expression. A `Leaf`
/// is a union of class items, the `\\q{...}` strings
/// it carries (every alternative, single characters
/// included) and any
/// properties of strings (`\\p{RGI_Emoji}` and kin, by
/// canonical name); `Union` joins nested classes and
/// items at one level, `Inter` is `&&`, `Diff` is `--`
/// (the left operand minus each right operand in
/// turn), and `Neg` is a leading `^`. Whether a string
/// is in an expression's set is read off it by
/// `class_expr_contains`.
priv enum ClassExpr {
  Leaf(Array[ClassItem], Array[Array[Int32]], Array[String])
  Union(Array[ClassExpr])
  Inter(Array[ClassExpr])
  Diff(ClassExpr, Array[ClassExpr])
  Neg(ClassExpr)
}

///|
/// One match state: the current position plus the capture
/// table (slot 0 unused; slot `i` holds group `i`'s
/// `(start, end)` span, or `None` when the group has not
/// participated on this path). States are values: a group
/// match produces new states with an updated table, so
/// alternative paths never see each other's captures.
priv struct MatchState {
  pos : Int32
  caps : Array[(Int32, Int32)?]
}

///|
fn MatchState::initial(pos : Int32, group_count : Int32) -> MatchState {
  let caps : Array[(Int32, Int32)?] = []
  let mut i = 0
  while i <= group_count {
    caps.push(None)
    i += 1
  }
  MatchState::{ pos, caps, }
}

///|
/// A copy of `state` moved to `pos`.
fn MatchState::at(self : MatchState, pos : Int32) -> MatchState {
  MatchState::{ pos, caps: self.caps, }
}

///|
/// A copy of `state` with group `index`'s capture set to
/// `(start, self.pos)`.
fn MatchState::captured(
  self : MatchState,
  index : Int32,
  start : Int32,
) -> MatchState {
  let caps = []
  for c in self.caps {
    caps.push(c)
  }
  if index < caps.length() {
    caps[index] = Some((start, self.pos))
  }
  MatchState::{ pos: self.pos, caps, }
}

///|
/// True when two states are the same position with the
/// same captures (the dedup rule for state sets).
fn MatchState::same(self : MatchState, other : MatchState) -> Bool {
  if self.pos != other.pos || self.caps.length() != other.caps.length() {
    return false
  }
  let mut i = 0
  while i < self.caps.length() {
    match (self.caps[i], other.caps[i]) {
      (None, None) => ()
      (Some((a, b)), Some((c, d))) => if a != c || b != d { return false }
      _ => return false
    }
    i += 1
  }
  true
}

// ---------------------------------------------------------------------
// Parser
// ---------------------------------------------------------------------

///|
/// Maximum node visits during one search; over budget the
/// match fails instead of looping forever.
let regex_step_budget : Int32 = 100000

///|
priv struct RegexParser {
  chars : Array[Char]
  mut pos : Int32
  // 0 = no flags (legacy / Annex B readings), 1 = `u`
  // (unicode mode), 2 = `v` (unicodeSets mode).
  mode : Int32
  // Nesting depth of `v`-mode classes, bounded so a
  // pattern of nothing but `[[[[...` errors instead of
  // overflowing the stack.
  mut class_depth : Int32
  // Whether the last `\\u` escape `escape_codepoint`
  // read was the braced `\\u{...}` form (a braced
  // surrogate never pairs with a following escape).
  mut last_escape_braced : Bool
  // Kind letter of the last class escape parsed by
  // `parse_class_atom` (see there).
  mut last_kind : Char
  // Canonical property name of the last `\p{...}` /
  // `\P{...}` parsed by `parse_class_atom`, and whether
  // it was the negated `\P` form.
  mut last_prop : String
  mut last_prop_negated : Bool
  // Capturing groups seen so far (named included); the
  // next capturing group gets index `group_count + 1`.
  mut group_count : Int32
  // Capturing groups in the whole pattern, counted by a
  // pre-scan (`count_capturing_groups`) before parsing:
  // whether a decimal escape is a backreference or a
  // legacy octal escape depends on the total, including
  // groups defined after the escape.
  total_groups : Int32
  // Whether the pattern contains any named group at
  // all, counted by the same pre-scan: without one,
  // `\\k` is a literal `k` in the legacy reading
  // (ECMA-262 Annex B), not a named backreference.
  has_named_groups : Bool
  // Named group name -> the group indices carrying it,
  // in order of the opening parenthesis (more than one
  // only for a name repeated in disjoint alternatives).
  group_names : Map[String, Array[Int32]]
  // The alternation-branch path of the point being
  // parsed: one `(alternation id, branch index)` per
  // enclosing `parse_alt`. Two groups of one name are
  // disjoint exactly when their paths diverge at a
  // common alternation (different branch indices for
  // one id); see `parse_group`.
  alt_path : Array[(Int32, Int32)]
  // Next alternation id to hand out.
  mut next_alt_id : Int32
  // Every named group seen so far, with the branch path
  // at its definition, for the disjointness check.
  named_paths : Array[(String, Array[(Int32, Int32)])]
}

///|
fn RegexParser::new(pattern : String, flags : RegexFlags) -> RegexParser {
  let chars = pattern.to_array()
  let (total_groups, has_named_groups) = count_capturing_groups(
    chars,
    flags.mode,
  )
  RegexParser::{
    total_groups,
    has_named_groups,
    chars,
    mode: flags.mode,
    class_depth: 0,
    last_escape_braced: false,
    pos: 0,
    last_kind: 'd',
    last_prop: "",
    last_prop_negated: false,
    group_count: 0,
    group_names: Map([]),
    alt_path: [],
    next_alt_id: 0,
    named_paths: [],
  }
}

///|
fn RegexParser::eof(self : RegexParser) -> Bool {
  self.pos >= self.chars.length()
}

///|
fn RegexParser::peek(self : RegexParser) -> Char? {
  if self.eof() {
    None
  } else {
    Some(self.chars[self.pos])
  }
}

///|
fn[T] RegexParser::fail(_self : RegexParser, msg : String) -> T raise {
  raise Failure(msg)
}

///|
/// Count the capturing groups in a pattern (and whether
/// any of them is named) by scanning it once: escaped characters and character-class contents
/// are skipped, `(?:...)` and lookaround do not capture,
/// `(?<name>...)` does. The scan is deliberately forgiving
/// of malformed input — the real parser reports those
/// errors; the count only decides how decimal escapes are
/// read, and a pattern that fails to parse never matches.
fn count_capturing_groups(chars : Array[Char], mode : Int32) -> (Int32, Bool) {
  let mut count = 0
  let mut has_named = false
  let mut i = 0
  let n = chars.length()
  while i < n {
    match chars[i] {
      '\\' => i += 2
      '[' => {
        // Skip the class. In `v` mode classes nest, so
        // track the depth; in the other modes a `[`
        // inside a class is a literal member and the
        // first unescaped `]` closes (a leading `]` is
        // a literal member only without flags — with
        // `u` / `v`, `[]` is the empty class).
        let mut depth = 1
        i += 1
        if i < n && chars[i] == '^' {
          i += 1
        }
        if mode == 0 && i < n && chars[i] == ']' {
          i += 1
        }
        while i < n && depth > 0 {
          match chars[i] {
            '\\' => i += 2
            '[' if mode == 2 => {
              depth += 1
              i += 1
            }
            ']' => {
              depth -= 1
              i += 1
            }
            _ => i += 1
          }
        }
      }
      '(' => {
        if i + 1 < n && chars[i + 1] == '?' {
          // (?<name>...) captures; (?: (?= (?! (?<= (?<!
          // do not.
          if i + 3 < n &&
            chars[i + 2] == '<' &&
            chars[i + 3] != '=' &&
            chars[i + 3] != '!' {
            count += 1
            has_named = true
          }
        } else {
          count += 1
        }
        i += 1
      }
      _ => i += 1
    }
  }
  (count, has_named)
}

///|
/// The character a legacy octal escape stands for, with
/// `pos` at its first digit (ECMA-262 Annex B
/// LegacyOctalEscapeSequence): a first digit of 0-3 takes
/// up to three octal digits, 4-7 takes up to two, and
/// 8 / 9 are not octal at all — they stand for themselves.
/// Consumes exactly the digits of the escape, so a digit
/// after it (`\400` is a space then `0`) stays in the
/// pattern. Also used for `\0` followed by an octal digit
/// (`\01` is U+0001); a bare `\0` reads as U+0000 here too.
fn RegexParser::parse_octal_escape(self : RegexParser) -> Char {
  let first = self.chars[self.pos]
  if first == '8' || first == '9' {
    self.pos += 1
    return first
  }
  let max_digits = if first <= '3' { 3 } else { 2 }
  let mut value = 0
  let mut taken = 0
  while taken < max_digits &&
        !self.eof() &&
        self.chars[self.pos] >= '0' &&
        self.chars[self.pos] <= '7' {
    value = value * 8 + (self.chars[self.pos].to_int() - '0'.to_int())
    self.pos += 1
    taken += 1
  }
  @internal.int_to_char(value)
}

///|
/// Parse a whole pattern and require the input to be fully
/// consumed (a stray `)` is an error, not ignored input).
/// Returns the tree and the number of capturing groups.
/// Named backreferences are checked here: a reference to
/// a group the pattern does not define is an error.
fn parse_regex(
  pattern : String,
  flags : RegexFlags,
  keep_groups : Bool,
) -> Result[(RegexNode, Int32, Map[String, Array[Int32]]), String] {
  let parser = RegexParser::new(pattern, flags)
  try {
    let node = parser.parse_alt()
    if !parser.eof() {
      parser.fail("unexpected ')' in pattern")
    }
    let referenced = []
    collect_backrefs(node, parser, referenced)
    let resolved = resolve_backrefs(node, parser, referenced, keep_groups)
    Ok((resolved, parser.group_count, parser.group_names))
  } catch {
    Failure(msg) => Err(msg)
    err => Err(err.to_string())
  }
}

///|
/// Collect the group indices some backreference in the
/// pattern refers to (named references resolved through
/// the parser's name table; undefined ones are reported
/// by `resolve_backrefs`).
fn collect_backrefs(
  node : RegexNode,
  parser : RegexParser,
  referenced : Array[Int32],
) -> Unit {
  match node {
    RegexNode::Backref(index) => referenced.push(index)
    RegexNode::NamedBackref(name) =>
      match parser.group_names.get(name) {
        Some(indices) =>
          for index in indices {
            referenced.push(index)
          }
        None => ()
      }
    RegexNode::BackrefAny(indices) =>
      for index in indices {
        referenced.push(index)
      }
    RegexNode::Seq(parts) | RegexNode::Alt(parts) =>
      for part in parts {
        collect_backrefs(part, parser, referenced)
      }
    RegexNode::Repeat(inner, _, _, _) =>
      collect_backrefs(inner, parser, referenced)
    RegexNode::Group(_, inner) => collect_backrefs(inner, parser, referenced)
    RegexNode::Lookahead(_, inner) =>
      collect_backrefs(inner, parser, referenced)
    RegexNode::Lookbehind(_, inner) =>
      collect_backrefs(inner, parser, referenced)
    _ => ()
  }
}

///|
/// Resolve named backreferences to group indices and
/// reject any backreference (named or numbered) to a
/// group the pattern does not define. A capturing group
/// no backreference refers to is rewritten to its inner
/// node: its capture could never be observed, and not
/// recording it keeps the state set at one state per
/// position for patterns without backreferences (the
/// classic `(a+)+` case stays polynomial).
fn resolve_backrefs(
  node : RegexNode,
  parser : RegexParser,
  referenced : Array[Int32],
  keep_groups : Bool,
) -> RegexNode raise {
  match node {
    RegexNode::NamedBackref(name) =>
      match parser.group_names.get(name) {
        Some(indices) =>
          if indices.length() == 1 {
            RegexNode::Backref(indices[0])
          } else {
            RegexNode::BackrefAny(indices)
          }
        None =>
          raise Failure(
            "named backreference to undefined group \"" + name + "\" in pattern",
          )
      }
    RegexNode::Backref(index) =>
      if index > parser.group_count {
        raise Failure(
          "backreference to undefined group \\" +
          index.to_string() +
          " in pattern",
        )
      } else {
        node
      }
    RegexNode::Seq(parts) => {
      let out = []
      for part in parts {
        out.push(resolve_backrefs(part, parser, referenced, keep_groups))
      }
      RegexNode::Seq(out)
    }
    RegexNode::Alt(parts) => {
      let out = []
      for part in parts {
        out.push(resolve_backrefs(part, parser, referenced, keep_groups))
      }
      RegexNode::Alt(out)
    }
    RegexNode::Repeat(inner, min, max, is_lazy) =>
      RegexNode::Repeat(
        resolve_backrefs(inner, parser, referenced, keep_groups),
        min,
        max,
        is_lazy,
      )
    RegexNode::Group(index, inner) => {
      let resolved_inner = resolve_backrefs(
        inner, parser, referenced, keep_groups,
      )
      let mut is_referenced = false
      for r in referenced {
        if r == index {
          is_referenced = true
        }
      }
      if is_referenced || keep_groups {
        RegexNode::Group(index, resolved_inner)
      } else {
        resolved_inner
      }
    }
    RegexNode::Lookahead(positive, inner) =>
      RegexNode::Lookahead(
        positive,
        resolve_backrefs(inner, parser, referenced, keep_groups),
      )
    RegexNode::Lookbehind(positive, inner) =>
      RegexNode::Lookbehind(
        positive,
        resolve_backrefs(inner, parser, referenced, keep_groups),
      )
    _ => node
  }
}

///|
/// Parse `a|b|c` (each branch a sequence). The branch
/// being parsed is recorded on `alt_path` while it is
/// parsed, so a named group defined inside knows which
/// alternatives enclose it (the ES2025 disjointness
/// check in `parse_group` reads it). A single-branch
/// alternation records branch 0 the same way: groups in
/// one sequence share that entry and never diverge at
/// it, which is what makes a same-branch repeat an
/// error.
fn RegexParser::parse_alt(self : RegexParser) -> RegexNode raise {
  let alt_id = self.next_alt_id
  self.next_alt_id += 1
  let branches = []
  let mut branch = 0
  while true {
    self.alt_path.push((alt_id, branch))
    branches.push(self.parse_seq())
    ignore(self.alt_path.pop())
    if self.peek() == Some('|') {
      self.pos += 1
      branch += 1
    } else {
      break
    }
  }
  if branches.length() == 1 {
    branches[0]
  } else {
    RegexNode::Alt(branches)
  }
}

///|
/// Whether two named-group branch paths are disjoint in
/// the ES2025 sense: they diverge at a common enclosing
/// alternation, taking different branches of it, so the
/// two groups can never both participate in one match.
/// Paths that merely nest (one group inside a branch
/// next to the other, or one inside the other) or that
/// pass through different alternations along one
/// sequence — `(?:(?<a>x)|y)(?:(?<a>z)|w)`, where both
/// could participate — do not diverge and are not
/// disjoint.
fn branch_paths_disjoint(
  a : Array[(Int32, Int32)],
  b : Array[(Int32, Int32)],
) -> Bool {
  for (alt_a, branch_a) in a {
    for (alt_b, branch_b) in b {
      if alt_a == alt_b && branch_a != branch_b {
        return true
      }
    }
  }
  false
}

///|
/// Parse a sequence of atoms, stopping at `|`, `)` or the
/// end of the pattern.
fn RegexParser::parse_seq(self : RegexParser) -> RegexNode raise {
  let parts = []
  while !self.eof() {
    match self.peek() {
      Some('|') | Some(')') => break
      _ => parts.push(self.parse_quantified())
    }
  }
  match parts.length() {
    0 => RegexNode::Empty
    1 => parts[0]
    _ => RegexNode::Seq(parts)
  }
}

///|
/// Parse one atom plus its quantifier, if any.
fn RegexParser::parse_quantified(self : RegexParser) -> RegexNode raise {
  let atom = self.parse_atom()
  if self.mode > 0 {
    // Unicode mode: a quantifier may not follow an
    // assertion (`^*`, `(?=a)*`, `\\b+` are errors), and
    // a `{` after an atom must start a well-formed
    // counted quantifier (a bare `{` is not a literal).
    let assertion = match atom {
      RegexNode::Start | RegexNode::End | RegexNode::WordBoundary(_) => true
      RegexNode::Lookahead(_, _) | RegexNode::Lookbehind(_, _) => true
      _ => false
    }
    match self.peek() {
      Some('*') | Some('+') | Some('?') =>
        if assertion {
          self.fail("quantifier cannot follow an assertion in pattern")
        }
      Some('{') =>
        if assertion {
          self.fail("quantifier cannot follow an assertion in pattern")
        } else if self.pos + 1 >= self.chars.length() ||
          !@internal.is_digit(self.chars[self.pos + 1]) {
          self.fail("incomplete quantifier {n,m} in pattern")
        }
      _ => ()
    }
  }
  match self.peek() {
    Some('*') => {
      self.pos += 1
      let is_lazy = self.eat_lazy_marker()
      RegexNode::Repeat(atom, 0, -1, is_lazy)
    }
    Some('+') => {
      self.pos += 1
      let is_lazy = self.eat_lazy_marker()
      RegexNode::Repeat(atom, 1, -1, is_lazy)
    }
    Some('?') => {
      self.pos += 1
      let is_lazy = self.eat_lazy_marker()
      RegexNode::Repeat(atom, 0, 1, is_lazy)
    }
    Some('{') =>
      // Only a '{' followed by a digit (or a comma, the
      // start of a malformed `{,m}`) starts a counted
      // quantifier; otherwise it is a literal '{' handled
      // by the next atom. A digit-led '{...}' that does
      // not close, or has min > max, is an error.
      if self.pos + 1 < self.chars.length() &&
        (
          @internal.is_digit(self.chars[self.pos + 1]) ||
          self.chars[self.pos + 1] == ','
        ) {
        let (min, max) = self.parse_counted()
        let is_lazy = self.eat_lazy_marker()
        RegexNode::Repeat(atom, min, max, is_lazy)
      } else {
        atom
      }
    _ => atom
  }
}

///|
/// Consume a lazy `?` after a quantifier; true when one
/// was present. Existence search ignores it (the set of
/// reachable states is the same); `regex_exec` honours
/// the lazy preference order.
fn RegexParser::eat_lazy_marker(self : RegexParser) -> Bool {
  if self.peek() == Some('?') {
    self.pos += 1
    true
  } else {
    false
  }
}

///|
/// Parse `{n}`, `{n,}` or `{n,m}` after the opening brace
/// has been seen. Returns `(min, max)` with `max == -1`
/// for the open-ended form.
fn RegexParser::parse_counted(self : RegexParser) -> (Int32, Int32) raise {
  // Consume '{'.
  self.pos += 1
  let min = self.parse_decimal()
  let mut max = min
  match self.peek() {
    Some(',') => {
      self.pos += 1
      match self.peek() {
        Some('}') => max = -1
        Some(c) if @internal.is_digit(c) => max = self.parse_decimal()
        _ => self.fail("invalid quantifier {n,m} in pattern")
      }
    }
    Some('}') => ()
    _ => self.fail("invalid quantifier {n,m} in pattern")
  }
  match self.peek() {
    Some('}') => self.pos += 1
    _ => self.fail("invalid quantifier {n,m} in pattern")
  }
  if max >= 0 && min > max {
    self.fail("invalid quantifier {n,m} in pattern: min is greater than max")
  }
  (min, max)
}

///|
/// Parse a run of decimal digits as an integer.
fn RegexParser::parse_decimal(self : RegexParser) -> Int32 raise {
  let mut value = 0
  let mut any = false
  while !self.eof() && @internal.is_digit(self.chars[self.pos]) {
    value = value * 10 + (self.chars[self.pos].to_int() - '0'.to_int())
    if value > 1000000 {
      self.fail("quantifier count too large in pattern")
    }
    self.pos += 1
    any = true
  }
  if !any {
    self.fail("invalid quantifier {n,m} in pattern")
  }
  value
}

///|
/// Parse one atom: a literal, `.`, a class, an anchor, a
/// group, or an escape.
fn RegexParser::parse_atom(self : RegexParser) -> RegexNode raise {
  match self.peek() {
    None => self.fail("unexpected end of pattern")
    Some('.') => {
      self.pos += 1
      RegexNode::Any
    }
    Some('^') => {
      self.pos += 1
      RegexNode::Start
    }
    Some('$') => {
      self.pos += 1
      RegexNode::End
    }
    Some('[') =>
      if self.mode == 2 {
        self.parse_class_set()
      } else {
        self.parse_class()
      }
    Some('(') => self.parse_group()
    Some('\\') => {
      self.pos += 1
      self.parse_escape(false)
    }
    Some(')') => self.fail("unexpected ')' in pattern")
    Some('*') | Some('+') | Some('?') if self.mode > 0 =>
      self.fail("quantifier has nothing to repeat in pattern")
    Some('{') | Some('}') | Some(']') if self.mode > 0 =>
      self.fail("lone quantifier bracket in pattern")
    Some(c) => {
      self.pos += 1
      RegexNode::Literal(c.to_int())
    }
  }
}

///|
/// Parse a group: `(...)`, `(?:...)`, a named group
/// `(?<name>...)`, or lookaround `(?=...)` / `(?!...)` /
/// `(?<=...)` / `(?<!...)`. Capturing groups (named
/// included) are numbered from 1 in order of the opening
/// parenthesis; a group name may repeat only in
/// disjoint alternatives (ES2025, see
/// `branch_paths_disjoint`), any other repeat is an
/// error.
fn RegexParser::parse_group(self : RegexParser) -> RegexNode raise {
  // Consume '('.
  self.pos += 1
  let mut capture_index = 0
  let mut look : String = ""
  if self.peek() == Some('?') {
    let next1 = if self.pos + 1 < self.chars.length() {
      Some(self.chars[self.pos + 1])
    } else {
      None
    }
    let next2 = if self.pos + 2 < self.chars.length() {
      Some(self.chars[self.pos + 2])
    } else {
      None
    }
    match (next1, next2) {
      (Some(':'), _) => self.pos += 2
      (Some('='), _) => {
        self.pos += 2
        look = "ahead+"
      }
      (Some('!'), _) => {
        self.pos += 2
        look = "ahead-"
      }
      (Some('<'), Some('=')) => {
        self.pos += 3
        look = "behind+"
      }
      (Some('<'), Some('!')) => {
        self.pos += 3
        look = "behind-"
      }
      (Some('<'), _) => {
        // Named group: (?<name>...) with a non-empty name of
        // letters, digits, '_' and '$', not starting with a
        // digit (ECMA-262 GroupName, ASCII form).
        self.pos += 2
        let name_start = self.pos
        while !self.eof() && self.chars[self.pos] != '>' {
          let c = self.chars[self.pos]
          let ok = (c >= 'a' && c <= 'z') ||
            (c >= 'A' && c <= 'Z') ||
            (c >= '0' && c <= '9') ||
            c == '_' ||
            c == '$'
          if !ok {
            self.fail("invalid group name in pattern")
          }
          self.pos += 1
        }
        if self.eof() || self.pos == name_start {
          self.fail("invalid group name in pattern")
        }
        let first = self.chars[name_start]
        if first >= '0' && first <= '9' {
          self.fail("invalid group name in pattern")
        }
        let name = @internal.chars_to_string(
          @internal.sub_chars(self.chars, name_start, self.pos),
        )
        self.pos += 1 // consume '>'
        // ES2025: the name may repeat only when this
        // group is disjoint from every earlier group of
        // the same name — separated from each by an
        // alternation whose branches they take
        // differently, so at most one of them can
        // participate in a match.
        let path = []
        for entry in self.alt_path {
          path.push(entry)
        }
        for (other_name, other_path) in self.named_paths {
          if other_name == name && !branch_paths_disjoint(path, other_path) {
            self.fail("duplicate group name \"" + name + "\" in pattern")
          }
        }
        self.named_paths.push((name, path))
        self.group_count += 1
        capture_index = self.group_count
        match self.group_names.get(name) {
          Some(indices) => indices.push(capture_index)
          None => self.group_names[name] = [capture_index]
        }
      }
      _ =>
        self.fail(
          "unsupported group in pattern: only (...), (?:...), (?<name>...) and lookaround are supported",
        )
    }
  } else {
    self.group_count += 1
    capture_index = self.group_count
  }
  let inner = self.parse_alt()
  match self.peek() {
    Some(')') => {
      self.pos += 1
      match look {
        "ahead+" => RegexNode::Lookahead(true, inner)
        "ahead-" => RegexNode::Lookahead(false, inner)
        "behind+" => RegexNode::Lookbehind(true, inner)
        "behind-" => RegexNode::Lookbehind(false, inner)
        _ =>
          if capture_index > 0 {
            RegexNode::Group(capture_index, inner)
          } else {
            inner
          }
      }
    }
    _ => self.fail("unclosed group in pattern")
  }
}

///|
/// Parse a character class starting at `[`. Handles `^`
/// negation, escapes, ranges, a literal leading `]` and a
/// literal leading/trailing `-`.
fn RegexParser::parse_class(self : RegexParser) -> RegexNode raise {
  // Consume '['.
  self.pos += 1
  let mut negated = false
  if self.peek() == Some('^') {
    negated = true
    self.pos += 1
  }
  let items = []
  // Without flags a leading `]` is a literal member;
  // with `u`, `[]` is the empty class and `[^]` matches
  // any character. (`v` classes parse elsewhere.)
  let mut first = self.mode == 0
  let mut closed = false
  while !self.eof() {
    let c = self.chars[self.pos]
    if c == ']' && !first {
      self.pos += 1
      closed = true
      break
    }
    // Read one class atom: a single char, or a kind escape.
    let start = self.parse_class_atom()
    match start {
      // A kind escape (\d, \w, \s, ...) can never be one
      // end of a range.
      None =>
        if self.class_kind_char() == 'p' {
          items.push(ClassItem::Prop(self.last_prop, self.last_prop_negated))
        } else {
          items.push(ClassItem::Kind(self.class_kind_char()))
        }
      Some(a) =>
        // A '-' followed by something other than ']' (or
        // the end) makes a range; otherwise the '-' is a
        // literal, handled on the next loop pass.
        if self.peek() == Some('-') &&
          self.pos + 1 < self.chars.length() &&
          self.chars[self.pos + 1] != ']' {
          self.pos += 1
          let end_atom = self.parse_class_atom()
          match end_atom {
            Some(b) => {
              if a > b {
                self.fail("invalid character class range in pattern")
              }
              items.push(ClassItem::Range(a, b))
            }
            None =>
              self.fail("character class range cannot end with a class escape")
          }
        } else {
          items.push(ClassItem::Single(a))
        }
    }
    first = false
  }
  if !closed {
    self.fail("unclosed character class in pattern")
  }
  // An empty item list is the `u`-mode `[]` (matches
  // nothing) or `[^]` (the negated empty class, matching
  // any single character, line breaks included); without
  // flags `[]` never closes, so it cannot arise there.
  RegexNode::Class(negated, items)
}

///|
/// The kind letter of the class escape just parsed by
/// `parse_class_atom` (stored in the parser while parsing).
/// Kept as a tiny side channel so the atom parser can
/// return either a char or a kind with one return type.
fn RegexParser::class_kind_char(self : RegexParser) -> Char {
  // The kind is the escape letter at `pos - 1` when the
  // last parsed atom was a kind escape; the parser records
  // it in `last_kind` instead — see `parse_class_atom`.
  self.last_kind
}

///|
/// Parse one atom inside a character class. Returns
/// `Some(c)` for a single character, `None` for a kind
/// escape (`\d` / `\w` / `\s` and their negations, which
/// become a negated class item — see below). A `-` on its
/// own is a literal single character.
fn RegexParser::parse_class_atom(self : RegexParser) -> Int32? raise {
  if self.eof() {
    self.fail("unclosed character class in pattern")
  }
  let c = self.chars[self.pos]
  if c == '\\' {
    self.pos += 1
    if self.eof() {
      self.fail("trailing backslash in pattern")
    }
    let e = self.chars[self.pos]
    match e {
      'd' | 'w' | 's' => {
        self.pos += 1
        self.last_kind = e
        None
      }
      'D' | 'W' | 'S' => {
        // A negated kind inside a class: represent it as
        // a class item that matches the complement. The
        // matcher handles it via `Kind` with an uppercase
        // letter.
        self.pos += 1
        self.last_kind = e
        None
      }
      'b' => {
        // Inside a class, \b is a backspace.
        self.pos += 1
        Some(8)
      }
      '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' =>
        if self.mode > 0 {
          // Unicode mode has no octal escapes: `\0` not
          // followed by a digit is NUL, anything else is
          // an error.
          if e == '0' &&
            (
              self.pos + 1 >= self.chars.length() ||
              !@internal.is_digit(self.chars[self.pos + 1])
            ) {
            self.pos += 1
            Some(0)
          } else {
            self.fail("invalid decimal escape in character class in pattern")
          }
        } else {
          // Inside a class a decimal escape is never a
          // backreference: it is a legacy octal escape
          // (or the literal digit for \8 / \9).
          Some(self.parse_octal_escape().to_int())
        }
      'q' if self.mode > 0 =>
        // `\q{...}` exists only in `v`-mode classes,
        // which parse elsewhere.
        self.fail("\\q is only valid in a v-mode character class in pattern")
      'p' | 'P' => {
        self.last_prop_negated = e == 'P'
        // A property of strings errors here: this parser
        // runs only without the `v` flag (see
        // `parse_property_spec`).
        self.last_prop = self.parse_property_spec(self.last_prop_negated)
        self.last_kind = 'p'
        None
      }
      _ => {
        self.pos += 1
        Some(self.maybe_combine_surrogate(self.escape_codepoint(e, true)))
      }
    }
  } else {
    self.pos += 1
    Some(c.to_int())
  }
}

///|
/// Parse a `v`-mode character class starting at `[`
/// into a `ClassSet` node holding its set expression.
fn RegexParser::parse_class_set(self : RegexParser) -> RegexNode raise {
  RegexNode::ClassSet(self.parse_v_class_expr())
}

///|
/// Parse one `v`-mode class (the outer class or a nested
/// one) starting at `[`, returning its set expression
/// with any leading `^` applied. A negated class whose
/// expression may contain a string of length other than
/// one is an error, as ECMA-262 provides.
fn RegexParser::parse_v_class_expr(self : RegexParser) -> ClassExpr raise {
  self.class_depth += 1
  if self.class_depth > 200 {
    self.fail("character class nested too deeply in pattern")
  }
  // Consume '['.
  self.pos += 1
  let mut negated = false
  if self.peek() == Some('^') {
    negated = true
    self.pos += 1
  }
  let body = self.parse_v_class_body()
  match self.peek() {
    Some(']') => self.pos += 1
    _ => self.fail("unclosed character class in pattern")
  }
  self.class_depth -= 1
  if negated {
    if class_expr_may_contain_strings(body) {
      self.fail("negated character class may not contain strings in pattern")
    }
    ClassExpr::Neg(body)
  } else {
    body
  }
}

///|
/// True when a `v`-mode class expression may contain a
/// string of length other than one (the ECMA-262
/// `MayContainStrings` reading): a leaf with such a
/// `\\q{...}` alternative or a property of strings, a
/// union when any part may, an
/// intersection only when every operand may, a
/// subtraction when its left operand may.
fn class_expr_may_contain_strings(expr : ClassExpr) -> Bool {
  match expr {
    ClassExpr::Leaf(_, strings, props) => {
      // Every property of strings holds a sequence of
      // length other than one.
      if props.length() > 0 {
        return true
      }
      for str in strings {
        if str.length() != 1 {
          return true
        }
      }
      false
    }
    ClassExpr::Union(parts) => {
      for part in parts {
        if class_expr_may_contain_strings(part) {
          return true
        }
      }
      false
    }
    ClassExpr::Inter(parts) => {
      for part in parts {
        if !class_expr_may_contain_strings(part) {
          return false
        }
      }
      parts.length() > 0
    }
    ClassExpr::Diff(left, _) => class_expr_may_contain_strings(left)
    ClassExpr::Neg(inner) => class_expr_may_contain_strings(inner)
  }
}

///|
/// Parse the inside of a `v`-mode class, up to (not
/// including) the closing `]`: a union of items and
/// nested classes, or a chain of single operands joined
/// by `&&` (intersection) or `--` (subtraction). The two
/// operators do not mix at one level, and a range or a
/// multi-item union cannot be an operand — wrap it in a
/// nested class (`[[a-z]&&[^aeiou]]`, not
/// `[a-z&&[^aeiou]]`).
fn RegexParser::parse_v_class_body(self : RegexParser) -> ClassExpr raise {
  let parts : Array[ClassExpr] = []
  let part_is_range : Array[Bool] = []
  let mut op = ""
  let op_parts : Array[ClassExpr] = []
  while !self.eof() && self.peek() != Some(']') {
    let c = self.chars[self.pos]
    let next = if self.pos + 1 < self.chars.length() {
      Some(self.chars[self.pos + 1])
    } else {
      None
    }
    let operator = if c == '&' && next == Some('&') {
      "&&"
    } else if c == '-' && next == Some('-') {
      "--"
    } else {
      ""
    }
    if operator != "" {
      if op != "" && op != operator {
        self.fail(
          "character class set operations && and -- cannot be mixed in pattern",
        )
      }
      if op == "" {
        if parts.length() != 1 || part_is_range[0] {
          self.fail(
            "character class set operation " +
            operator +
            " needs a single class operand on its left in pattern (wrap a range or union in a nested class)",
          )
        }
        op = operator
        op_parts.push(parts[0])
      }
      self.pos += 2
      if operator == "&&" && self.peek() == Some('&') {
        self.fail("invalid character class set operation &&& in pattern")
      }
      op_parts.push(self.parse_v_operand())
    } else if op != "" {
      self.fail(
        "character class set operation " +
        op +
        " takes single class operands in pattern (wrap a union in a nested class)",
      )
    } else {
      let (expr, is_range) = self.parse_v_union_element()
      parts.push(expr)
      part_is_range.push(is_range)
    }
  }
  if self.eof() {
    self.fail("unclosed character class in pattern")
  }
  match op {
    "&&" => ClassExpr::Inter(op_parts)
    "--" => {
      let rights = []
      let mut i = 1
      while i < op_parts.length() {
        rights.push(op_parts[i])
        i += 1
      }
      ClassExpr::Diff(op_parts[0], rights)
    }
    _ =>
      match parts.length() {
        0 => ClassExpr::Leaf([], [], [])
        1 => parts[0]
        _ => ClassExpr::Union(parts)
      }
  }
}

///|
/// Parse one item of a `v`-mode class union: a single
/// operand, or a range `a-z` whose ends are single
/// characters. Returns the expression and whether it was
/// a range (a range cannot be a set-operation operand).
fn RegexParser::parse_v_union_element(
  self : RegexParser,
) -> (ClassExpr, Bool) raise {
  let (expr, start) = self.parse_v_operand_char()
  match start {
    Some(a) =>
      if self.peek() == Some('-') &&
        self.pos + 1 < self.chars.length() &&
        self.chars[self.pos + 1] != '-' &&
        self.chars[self.pos + 1] != ']' {
        self.pos += 1
        let (_, end) = self.parse_v_operand_char()
        match end {
          Some(b) => {
            if a > b {
              self.fail("invalid character class range in pattern")
            }
            (ClassExpr::Leaf([ClassItem::Range(a, b)], [], []), true)
          }
          None =>
            self.fail(
              "character class range cannot end with a class escape, nested class or \\\\q{...} in pattern",
            )
        }
      } else {
        (expr, false)
      }
    None => (expr, false)
  }
}

///|
/// Parse one operand of a `v`-mode class set operation.
fn RegexParser::parse_v_operand(self : RegexParser) -> ClassExpr raise {
  let (expr, _) = self.parse_v_operand_char()
  expr
}

///|
/// Parse one `v`-mode class operand: a nested class, a
/// character, or an escape (`\\d`, `\\p{...}`, `\\q{...}`,
/// ...). Returns the expression and, when the operand is
/// a single character, its code point (so a union item
/// can become a range). Reserved punctuators
/// `( ) [ ] { } / - \\ |` must be escaped, as must a
/// doubled reserved punctuator (`!!`, `##`, `~~`, ...);
/// a single `&` is a literal.
fn RegexParser::parse_v_operand_char(
  self : RegexParser,
) -> (ClassExpr, Int32?) raise {
  if self.eof() {
    self.fail("unclosed character class in pattern")
  }
  let c = self.chars[self.pos]
  match c {
    '[' => (self.parse_v_class_expr(), None)
    '\\' => {
      self.pos += 1
      if self.eof() {
        self.fail("trailing backslash in pattern")
      }
      let e = self.chars[self.pos]
      match e {
        'd' | 'w' | 's' | 'D' | 'W' | 'S' => {
          self.pos += 1
          (ClassExpr::Leaf([ClassItem::Kind(e)], [], []), None)
        }
        'p' | 'P' => {
          let negated = e == 'P'
          let name = self.parse_property_spec(negated)
          match string_property_name(name) {
            Some(prop) => (ClassExpr::Leaf([], [], [prop]), None)
            None =>
              (ClassExpr::Leaf([ClassItem::Prop(name, negated)], [], []), None)
          }
        }
        'q' => {
          // Single-character alternatives stay strings,
          // not class items: under the `i` flag a
          // `\\q{a}` matches only `a`, where a plain
          // `[a]` matches `A` too (see
          // `code_points_match_at`).
          let strings = self.parse_q_strings()
          (ClassExpr::Leaf([], strings, []), None)
        }
        'b' => {
          // Inside a class, \b is a backspace.
          self.pos += 1
          (ClassExpr::Leaf([ClassItem::Single(8)], [], []), Some(8))
        }
        '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' =>
          if e == '0' &&
            (
              self.pos + 1 >= self.chars.length() ||
              !@internal.is_digit(self.chars[self.pos + 1])
            ) {
            self.pos += 1
            (ClassExpr::Leaf([ClassItem::Single(0)], [], []), Some(0))
          } else {
            self.fail("invalid decimal escape in character class in pattern")
          }
        _ => {
          self.pos += 1
          let code = self.maybe_combine_surrogate(
            self.escape_codepoint(e, true),
          )
          (ClassExpr::Leaf([ClassItem::Single(code)], [], []), Some(code))
        }
      }
    }
    '-' =>
      self.fail("'-' must be escaped in a v-mode character class in pattern")
    '(' | ')' | '{' | '}' | '/' | '|' | ']' =>
      self.fail(
        "'" +
        c.to_string() +
        "' must be escaped in a v-mode character class in pattern",
      )
    _ => {
      if is_reserved_double_punctuator(c) &&
        self.pos + 1 < self.chars.length() &&
        self.chars[self.pos + 1] == c {
        self.fail(
          "doubled reserved punctuator '" +
          c.to_string() +
          c.to_string() +
          "' must be escaped in a v-mode character class in pattern",
        )
      }
      self.pos += 1
      (
        ClassExpr::Leaf([ClassItem::Single(c.to_int())], [], []),
        Some(c.to_int()),
      )
    }
  }
}

///|
/// Whether `c` is one of the characters whose doubling
/// is a reserved punctuator in a `v`-mode class (`!!`,
/// `##`, `$$`, `%%`, `**`, `++`, `,,`, `..`, `::`, `;;`,
/// `<<`, `==`, `>>`, `??`, `@@`, `^^`, `` `` ``, `~~`;
/// `&&` and `--` are the set operators).
fn is_reserved_double_punctuator(c : Char) -> Bool {
  match c {
    '!'
    | '#'
    | '$'
    | '%'
    | '*'
    | '+'
    | ','
    | '.'
    | ':'
    | ';'
    | '<'
    | '='
    | '>'
    | '?'
    | '@'
    | '^'
    | '`'
    | '~' => true
    _ => false
  }
}

///|
/// Parse a `\\q{...}` string disjunction inside a
/// `v`-mode class. On entry `pos` points at the `q`; on
/// return it points just past the closing `}`. The
/// result is the alternatives as code-point arrays (an
/// alternative may be empty). Reserved punctuators must
/// be escaped inside, as in the class itself, and only
/// character escapes are allowed — no `\\d`, `\\p{...}`
/// or nested `\\q`.
fn RegexParser::parse_q_strings(
  self : RegexParser,
) -> Array[Array[Int32]] raise {
  // Consume 'q'.
  self.pos += 1
  if self.peek() != Some('{') {
    self.fail("\\\\q must be written \\\\q{...} in pattern")
  }
  self.pos += 1
  let alternatives : Array[Array[Int32]] = []
  let mut current : Array[Int32] = []
  while true {
    if self.eof() {
      self.fail("unclosed \\\\q{...} in pattern")
    }
    let c = self.chars[self.pos]
    match c {
      '}' => {
        self.pos += 1
        alternatives.push(current)
        break
      }
      '|' => {
        self.pos += 1
        alternatives.push(current)
        current = []
      }
      '\\' => {
        self.pos += 1
        if self.eof() {
          self.fail("trailing backslash in pattern")
        }
        let e = self.chars[self.pos]
        match e {
          'b' => {
            self.pos += 1
            current.push(8)
          }
          '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' =>
            if e == '0' &&
              (
                self.pos + 1 >= self.chars.length() ||
                !@internal.is_digit(self.chars[self.pos + 1])
              ) {
              self.pos += 1
              current.push(0)
            } else {
              self.fail("invalid decimal escape in \\\\q{...} in pattern")
            }
          'd' | 'w' | 's' | 'D' | 'W' | 'S' | 'B' | 'p' | 'P' | 'q' | 'k' =>
            self.fail(
              "escape \\\\" +
              e.to_string() +
              " is not allowed in \\\\q{...} in pattern",
            )
          _ => {
            self.pos += 1
            current.push(
              self.maybe_combine_surrogate(self.escape_codepoint(e, true)),
            )
          }
        }
      }
      '(' | ')' | '[' | ']' | '{' | '/' | '-' =>
        self.fail(
          "'" + c.to_string() + "' must be escaped in \\\\q{...} in pattern",
        )
      _ => {
        if (is_reserved_double_punctuator(c) || c == '&') &&
          self.pos + 1 < self.chars.length() &&
          self.chars[self.pos + 1] == c {
          self.fail(
            "doubled reserved punctuator '" +
            c.to_string() +
            c.to_string() +
            "' must be escaped in \\\\q{...} in pattern",
          )
        }
        self.pos += 1
        current.push(c.to_int())
      }
    }
  }
  alternatives
}

///|
/// Parse an escape outside a character class, after the
/// backslash has been consumed. Returns the node the escape
/// stands for (a literal, a class, or a word boundary).
fn RegexParser::parse_escape(
  self : RegexParser,
  _in_class : Bool,
) -> RegexNode raise {
  if self.eof() {
    self.fail("trailing backslash in pattern")
  }
  let e = self.chars[self.pos]
  match e {
    'd' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('d')])
    }
    'D' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('D')])
    }
    'w' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('w')])
    }
    'W' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('W')])
    }
    's' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('s')])
    }
    'S' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('S')])
    }
    'b' => {
      self.pos += 1
      RegexNode::WordBoundary(true)
    }
    'B' => {
      self.pos += 1
      RegexNode::WordBoundary(false)
    }
    '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' => {
      if self.mode > 0 {
        // Unicode mode: a decimal escape is a
        // backreference when it names a group, `\0` not
        // followed by a digit is NUL, and anything else
        // (no octal reading) is an error.
        let mut end = self.pos
        let mut value = 0
        while end < self.chars.length() && @internal.is_digit(self.chars[end]) {
          if value <= self.total_groups {
            value = value * 10 + (self.chars[end].to_int() - '0'.to_int())
          }
          end += 1
        }
        if value >= 1 && value <= self.total_groups {
          self.pos = end
          return RegexNode::Backref(value)
        }
        if e == '0' && end == self.pos + 1 {
          self.pos += 1
          return RegexNode::Literal(0)
        }
        self.fail("invalid decimal escape in pattern")
      }
      // Decimal escape (ECMA-262 Annex B): the whole digit
      // run is a backreference when its value names a group
      // the pattern defines (`\10` is group 10 with ten or
      // more groups); otherwise it is a legacy octal escape
      // (`\10` with fewer groups is U+0008, and `\123` is
      // 'S' even with twelve groups, because 123 names no
      // group) or, for `\8` / `\9` with no such group, the
      // literal digit.
      let mut end = self.pos
      let mut value = 0
      while end < self.chars.length() && @internal.is_digit(self.chars[end]) {
        // Cap the accumulation: any value past the group
        // count reads the same way, and a long digit run
        // must not overflow.
        if value <= self.total_groups {
          value = value * 10 + (self.chars[end].to_int() - '0'.to_int())
        }
        end += 1
      }
      if value >= 1 && value <= self.total_groups {
        self.pos = end
        RegexNode::Backref(value)
      } else {
        RegexNode::Literal(self.parse_octal_escape().to_int())
      }
    }
    'k' =>
      if self.mode == 0 && !self.has_named_groups {
        // No named group anywhere in the pattern: `\k`
        // is a literal `k` in the legacy reading
        // (ECMA-262 Annex B), so `\k<a>` matches the
        // four characters `k<a>`; the `<...>` is parsed
        // as ordinary atoms after this one.
        self.pos += 1
        RegexNode::Literal('k'.to_int())
      } else if self.pos + 1 < self.chars.length() &&
        self.chars[self.pos + 1] == '<' {
        // Named backreference \k<name>; the group must be
        // defined somewhere in the pattern, possibly later
        // (resolved in `parse_regex`).
        self.pos += 2
        let name_start = self.pos
        while !self.eof() && self.chars[self.pos] != '>' {
          self.pos += 1
        }
        if self.eof() || self.pos == name_start {
          self.fail("invalid named backreference in pattern")
        }
        let name = @internal.chars_to_string(
          @internal.sub_chars(self.chars, name_start, self.pos),
        )
        self.pos += 1 // consume '>'
        RegexNode::NamedBackref(name)
      } else {
        // In unicode mode, and in the legacy reading
        // when the pattern has named groups, a bare
        // `\k` not followed by `<name>` is an error.
        self.fail("invalid named backreference in pattern")
      }
    'p' | 'P' => {
      // \P{...} is a complement item, not a negated
      // class: under `i`, [\P{Lu}] matches `A` (some
      // variant is not Lu) while [^\p{Lu}] does not.
      // A property of strings stands alone as an atom
      // in `v` mode, matching any of its sequences.
      let negated = e == 'P'
      let name = self.parse_property_spec(negated)
      match string_property_name(name) {
        Some(prop) => RegexNode::ClassSet(ClassExpr::Leaf([], [], [prop]))
        None => RegexNode::Class(false, [ClassItem::Prop(name, negated)])
      }
    }
    _ => {
      self.pos += 1
      RegexNode::Literal(
        self.maybe_combine_surrogate(self.escape_codepoint(e, false)),
      )
    }
  }
}

///|
/// The code point an escape letter stands for (`\n`,
/// `\xHH`, `\uHHHH`, `\u{...}` in unicode mode, `\cA`,
/// or the letter itself for punctuation). The escape
/// letter is `e`; multi-character escapes consume their
/// extra input here. In unicode mode an identity escape
/// is only a syntax character or `/` (inside a `v`-mode
/// class, also `-` and the reserved double punctuators;
/// inside a `u`-mode class, also `-`) — `\a`, `\-`
/// outside a class and `\!` outside a `v`-mode class
/// are errors there, not literals.
fn RegexParser::escape_codepoint(
  self : RegexParser,
  e : Char,
  in_class : Bool,
) -> Int32 raise {
  self.last_escape_braced = false
  match e {
    'n' => '\n'.to_int()
    'r' => '\r'.to_int()
    't' => '\t'.to_int()
    'f' => 0xC
    'v' => 0xB
    '0' => 0
    'c' =>
      // `\cA` .. `\cZ` (either case) are the control
      // characters U+0001 .. U+001A. Without a following
      // letter it is an error in unicode mode; without
      // flags the `c` stands for itself.
      if self.pos < self.chars.length() &&
        @internal.is_alpha(self.chars[self.pos]) {
        let value = self.chars[self.pos].to_int() % 32
        self.pos += 1
        value
      } else if self.mode > 0 {
        self.fail("invalid \\c escape in pattern")
      } else {
        'c'.to_int()
      }
    'x' => {
      // `pos` points at the first hex digit: the escape
      // letter itself was already consumed by the caller.
      if self.pos + 1 >= self.chars.length() {
        self.fail("incomplete \\x escape in pattern")
      }
      let hi = self.hex_value(self.chars[self.pos])
      let lo = self.hex_value(self.chars[self.pos + 1])
      match (hi, lo) {
        (Some(h), Some(l)) => {
          self.pos += 2
          h * 16 + l
        }
        _ => self.fail("invalid \\x escape in pattern")
      }
    }
    'u' =>
      if self.mode > 0 && self.peek() == Some('{') {
        // `\u{...}`: one to six hex digits naming a code
        // point up to U+10FFFF.
        self.last_escape_braced = true
        self.pos += 1
        let mut value = 0
        let mut digits = 0
        while !self.eof() && self.chars[self.pos] != '}' {
          match self.hex_value(self.chars[self.pos]) {
            Some(d) => {
              value = value * 16 + d
              digits += 1
              if digits > 6 || value > 0x10FFFF {
                self.fail("invalid \\u{...} escape in pattern")
              }
            }
            None => self.fail("invalid \\u{...} escape in pattern")
          }
          self.pos += 1
        }
        if self.eof() || digits == 0 {
          self.fail("invalid \\u{...} escape in pattern")
        }
        self.pos += 1 // consume '}'
        value
      } else {
        // `pos` points at the first of the four hex digits.
        if self.pos + 3 >= self.chars.length() {
          self.fail("incomplete \\u escape in pattern")
        }
        let mut value = 0
        let mut i = 0
        while i <= 3 {
          match self.hex_value(self.chars[self.pos + i]) {
            Some(d) => value = value * 16 + d
            None => self.fail("invalid \\u escape in pattern")
          }
          i += 1
        }
        self.pos += 4
        value
      }
    _ => {
      if self.mode > 0 && !is_identity_escape_char(e, in_class, self.mode) {
        self.fail("invalid escape \\" + e.to_string() + " in pattern")
      }
      e.to_int()
    }
  }
}

///|
/// Whether `e` may be identity-escaped in unicode mode:
/// a syntax character or `/` anywhere, plus `-` inside a
/// class, plus — inside a `v`-mode class only — the
/// reserved punctuators `&` and the doubled-punctuator
/// characters (`!`, `#`, `~`, ...).
fn is_identity_escape_char(e : Char, in_class : Bool, mode : Int32) -> Bool {
  match e {
    '^'
    | '$'
    | '\\'
    | '.'
    | '*'
    | '+'
    | '?'
    | '('
    | ')'
    | '['
    | ']'
    | '{'
    | '}'
    | '|'
    | '/' => true
    '-' => in_class
    '&'
    | '!'
    | '#'
    | '%'
    | ','
    | ':'
    | ';'
    | '<'
    | '='
    | '>'
    | '@'
    | '`'
    | '~' => in_class && mode == 2
    _ => false
  }
}

///|
/// In unicode mode, a high-surrogate `\uHHHH` escape
/// immediately followed by a low-surrogate `\uHHHH`
/// escape is one code point; combine the pair (the
/// braced form never pairs). Returns the code point to
/// match, consuming the second escape when it pairs.
fn RegexParser::maybe_combine_surrogate(
  self : RegexParser,
  code : Int32,
) -> Int32 {
  if self.mode == 0 ||
    self.last_escape_braced ||
    code < 0xD800 ||
    code > 0xDBFF ||
    self.pos + 5 >= self.chars.length() ||
    self.chars[self.pos] != '\\' ||
    self.chars[self.pos + 1] != 'u' {
    return code
  }
  let mut low = 0
  let mut i = 0
  while i <= 3 {
    match self.hex_value(self.chars[self.pos + 2 + i]) {
      Some(d) => low = low * 16 + d
      None => return code
    }
    i += 1
  }
  if low < 0xDC00 || low > 0xDFFF {
    return code
  }
  self.pos += 6
  0x10000 + (code - 0xD800) * 0x400 + (low - 0xDC00)
}

///|
/// A hex digit's value, or `None`.
fn RegexParser::hex_value(_self : RegexParser, c : Char) -> Int32? {
  if c >= '0' && c <= '9' {
    Some(c.to_int() - '0'.to_int())
  } else if c >= 'a' && c <= 'f' {
    Some(c.to_int() - 'a'.to_int() + 10)
  } else if c >= 'A' && c <= 'F' {
    Some(c.to_int() - 'A'.to_int() + 10)
  } else {
    None
  }
}

// ---------------------------------------------------------------------
// Matcher
// ---------------------------------------------------------------------

///|
priv struct RegexMatcher {
  text : Array[Char]
  mut steps : Int32
  flags : RegexFlags
}

///|
fn RegexMatcher::new(text : String, flags : RegexFlags) -> RegexMatcher {
  RegexMatcher::{ text: text.to_array(), steps: 0, flags, }
}

///|
/// True when code points `a` and `b` are the same
/// character for matching: identical, or — under the
/// `i` flag — in the same ECMA-262 Canonicalize
/// equivalence class (simple case folding in unicode
/// mode, the legacy uppercase reading without).
fn RegexMatcher::chars_equal(self : RegexMatcher, a : Int32, b : Int32) -> Bool {
  a == b ||
  (
    self.flags.ignore_case &&
    case_representative(a, self.flags.mode > 0) ==
    case_representative(b, self.flags.mode > 0)
  )
}

///|
fn RegexMatcher::over_budget(self : RegexMatcher) -> Bool {
  self.steps > regex_step_budget
}

///|
/// All states reachable by matching `node` from `state`
/// (empty when it cannot match here). Each call counts
/// against the step budget; over budget the result is
/// empty, which makes the whole search report `Err`
/// instead of looping forever or answering a false
/// no-match.
fn RegexMatcher::match_node(
  self : RegexMatcher,
  node : RegexNode,
  state : MatchState,
) -> Array[MatchState] {
  self.steps += 1
  if self.steps > regex_step_budget {
    return []
  }
  let pos = state.pos
  match node {
    RegexNode::Empty => [state]
    RegexNode::Literal(code) =>
      if pos < self.text.length() &&
        self.chars_equal(self.text[pos].to_int(), code) {
        [state.at(pos + 1)]
      } else {
        []
      }
    RegexNode::Any =>
      if pos < self.text.length() &&
        (self.flags.dot_all || !is_line_terminator(self.text[pos])) {
        [state.at(pos + 1)]
      } else {
        []
      }
    RegexNode::Class(negated, items) =>
      if pos < self.text.length() &&
        class_matches(items, self.text[pos], self.flags) != negated {
        [state.at(pos + 1)]
      } else {
        []
      }
    RegexNode::ClassSet(expr) => {
      // A `v`-mode class matches any string in its set
      // (one character, a `\\q{...}` string, a property
      // of strings sequence, the empty string). Every
      // reachable end position is returned, so a
      // shorter string stays available when a longer
      // one leads nowhere.
      let out = []
      let mut max_len = class_expr_max_len(expr)
      if max_len > self.text.length() - pos {
        max_len = self.text.length() - pos
      }
      let mut len = 0
      while len <= max_len {
        self.steps += 1
        if self.over_budget() {
          return []
        }
        if class_expr_contains(expr, self.text, pos, len, self.flags) {
          push_unique_state(out, state.at(pos + len))
        }
        len += 1
      }
      out
    }
    RegexNode::Start =>
      if pos == 0 ||
        (self.flags.multiline && is_line_terminator(self.text[pos - 1])) {
        [state]
      } else {
        []
      }
    RegexNode::End =>
      if pos == self.text.length() ||
        (self.flags.multiline && is_line_terminator(self.text[pos])) {
        [state]
      } else {
        []
      }
    RegexNode::WordBoundary(want) =>
      if is_word_boundary(self.text, pos, self.flags) == want {
        [state]
      } else {
        []
      }
    RegexNode::Seq(parts) => {
      let mut current = [state]
      for part in parts {
        let next = []
        for st in current {
          self.steps += 1
          if self.over_budget() {
            return []
          }
          for e in self.match_node(part, st) {
            push_unique_state(next, e)
          }
        }
        if next.length() == 0 {
          return []
        }
        current = next
      }
      current
    }
    RegexNode::Alt(branches) => {
      let out = []
      for b in branches {
        for e in self.match_node(b, state) {
          push_unique_state(out, e)
        }
      }
      out
    }
    RegexNode::Repeat(inner, min, max, _) =>
      self.match_repeat(inner, min, max, state)
    RegexNode::Group(index, inner) => {
      let out = []
      for e in self.match_node(inner, state) {
        push_unique_state(out, e.captured(index, pos))
      }
      out
    }
    RegexNode::Backref(index) =>
      match self.backref_end([index], state) {
        Some(end) => [state.at(end)]
        None => []
      }
    RegexNode::BackrefAny(indices) =>
      match self.backref_end(indices, state) {
        Some(end) => [state.at(end)]
        None => []
      }
    RegexNode::NamedBackref(_) =>
      // Resolved away in `parse_regex`; never reaches here.
      []
    RegexNode::Lookahead(positive, inner) => {
      let ends = self.match_node(inner, state)
      if positive {
        // Zero width: keep the position, retain any
        // captures the lookahead made (ECMA-262).
        let out = []
        for e in ends {
          push_unique_state(out, e.at(pos))
        }
        out
      } else if ends.length() == 0 && !self.over_budget() {
        [state]
      } else {
        []
      }
    }
    RegexNode::Lookbehind(positive, inner) => {
      // Variable-length lookbehind: try every start up to
      // `pos` and keep the matches that end exactly at
      // `pos`. The step budget bounds the cost.
      let out = []
      let mut start = 0
      while start <= pos {
        self.steps += 1
        if self.over_budget() {
          return []
        }
        for e in self.match_node(inner, state.at(start)) {
          if e.pos == pos {
            push_unique_state(out, e)
          }
        }
        start += 1
      }
      if positive {
        out
      } else if out.length() == 0 {
        [state]
      } else {
        []
      }
    }
  }
}

///|
/// All states reachable by repeating `inner` between
/// `min` and `max` times (`max == -1` unbounded),
/// starting from `state`. Repetitions are computed set by
/// set: a repetition that adds no new state is a fixed
/// point, so an empty-matching inner node can never make
/// this loop forever.
fn RegexMatcher::match_repeat(
  self : RegexMatcher,
  inner : RegexNode,
  min : Int32,
  max : Int32,
  state : MatchState,
) -> Array[MatchState] {
  // Captures of groups inside the body are cleared
  // before each iteration after the first, as ECMA-262
  // provides (and as the ordered matcher does): without
  // it a backreference after the repetition would read
  // a capture an earlier iteration made even when the
  // last iteration took a branch that never set it —
  // `^(?:(?<a>x)|z)+\\k<a>$` on "xzz", where the last
  // iteration clears `a` and the reference matches
  // empty.
  let inner_groups = []
  collect_group_indices(inner, inner_groups)
  let results = []
  let mut current = [state]
  let mut k = 0
  while true {
    if k >= min {
      for st in current {
        push_unique_state(results, st)
      }
    }
    if max >= 0 && k >= max {
      break
    }
    if k > self.text.length() + 1 {
      break
    }
    if self.over_budget() {
      break
    }
    let next = []
    for st in current {
      self.steps += 1
      if self.over_budget() {
        return []
      }
      let start_state = if k == 0 { st } else { st.cleared(inner_groups) }
      for e in self.match_node(inner, start_state) {
        push_unique_state(next, e)
      }
    }
    if next.length() == 0 {
      break
    }
    if state_sets_equal(next, current) {
      // Fixed point: further repetitions reach the same
      // states, which are already (or now) collected.
      // Zero-width iterations can pad the count up to
      // `min` without changing the state set, so a fixed
      // point at unchanged positions satisfies any
      // remaining minimum.
      let mut zero_width = true
      for st in next {
        let mut seen = false
        for cur in current {
          if cur.pos == st.pos {
            seen = true
          }
        }
        if !seen {
          zero_width = false
        }
      }
      if k + 1 >= min || zero_width {
        for st in next {
          push_unique_state(results, st)
        }
      }
      break
    }
    current = next
    k += 1
  }
  results
}

///|
/// The representative of `cp`'s ECMA-262 Canonicalize
/// equivalence class under the `i` flag: simple case
/// folding when `unicode` (the `u` / `v` modes), the
/// legacy uppercase reading without. Two code points
/// match case-insensitively exactly when their
/// representatives are equal. Tables in `case_fold.mbt`.
fn case_representative(cp : Int32, unicode : Bool) -> Int32 {
  let pairs = if unicode { unicode_fold_pairs } else { legacy_case_pairs }
  let mut lo = 0
  let mut hi = pairs.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (entry, rep) = pairs[mid]
    if cp < entry {
      hi = mid
    } else if cp > entry {
      lo = mid + 1
    } else {
      return rep
    }
  }
  cp
}

///|
/// The ECMA-262 Canonicalize value of `cp` in unicode
/// mode: its simple case folding target (`A` -> `a`,
/// U+24C2 -> U+24DC), itself when it does not fold.
/// Table in `case_fold.mbt`.
fn unicode_canonicalize(cp : Int32) -> Int32 {
  let ranges = unicode_fold_canonical_ranges
  let mut lo = 0
  let mut hi = ranges.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (first, last, delta) = ranges[mid]
    if cp < first {
      hi = mid
    } else if cp > last {
      lo = mid + 1
    } else {
      return cp + delta
    }
  }
  cp
}

///|
/// Every code point in `cp`'s Canonicalize equivalence
/// class (itself included): the characters a class item
/// must be tested against under the `i` flag, since a
/// class matches `c` exactly when some case variant of
/// `c` is in the class's raw set.
fn case_variants(cp : Int32, unicode : Bool) -> Array[Int32] {
  let rep = case_representative(cp, unicode)
  let members = if unicode { unicode_fold_members } else { legacy_case_members }
  // Binary-search the (representative, member) table for
  // the run of entries with this representative.
  let mut lo = 0
  let mut hi = members.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    if members[mid].0 < rep {
      lo = mid + 1
    } else {
      hi = mid
    }
  }
  let out = []
  let mut i = lo
  while i < members.length() && members[i].0 == rep {
    out.push(members[i].1)
    i += 1
  }
  if out.length() == 0 {
    [cp]
  } else {
    out
  }
}

///|
/// A line terminator for `.`, `^` / `$` under `m`, and
/// `\s`: LF, CR, U+2028, U+2029 (ECMA-262
/// LineTerminator).
fn is_line_terminator(c : Char) -> Bool {
  c == '\n' || c == '\r' || c == '\u{2028}' || c == '\u{2029}'
}

///|
/// True when `c` is a character-class item match: a single
/// char, a range, or a kind (`d` digit, `w` word char, `s`
/// whitespace). An uppercase kind matches the complement.
/// Under the `i` flag the item is tested against every
/// case variant of `c` (see `case_variants`), which is
/// ECMA-262's Canonicalize-then-test reading — including
/// for `\p{...}` (so `\p{Lu}` matches `a` under `iu`,
/// while `[^\p{Lu}]` does not) and for the complemented
/// kinds (so `[\W]` does not match U+212A under `iu`,
/// every variant of it being a word character there).
fn class_item_matches(item : ClassItem, c : Char, flags : RegexFlags) -> Bool {
  if !flags.ignore_case {
    return class_item_matches_raw(item, c, flags)
  }
  // In `v` mode a complement item (`\P{...}`, `\D`,
  // `\W`, `\S`) is the complement of the case-closed
  // positive set, so it matches exactly when no variant
  // matches the positive form: `[\P{Lu}]` does not
  // match `A` under `iv`, though it does under `iu`
  // (where the complement is taken before closing).
  let positive = match item {
    ClassItem::Kind('D') => Some(ClassItem::Kind('d'))
    ClassItem::Kind('W') => Some(ClassItem::Kind('w'))
    ClassItem::Kind('S') => Some(ClassItem::Kind('s'))
    ClassItem::Prop(name, true) => Some(ClassItem::Prop(name, false))
    _ => None
  }
  match positive {
    Some(pos) if flags.mode == 2 => {
      for variant in case_variants(c.to_int(), true) {
        match variant.to_char() {
          Some(v) => if class_item_matches_raw(pos, v, flags) { return false }
          None => ()
        }
      }
      true
    }
    _ => {
      for variant in case_variants(c.to_int(), flags.mode > 0) {
        match variant.to_char() {
          Some(v) => if class_item_matches_raw(item, v, flags) { return true }
          None => ()
        }
      }
      false
    }
  }
}

///|
/// `class_item_matches` without the `i` flag's variant
/// expansion; `flags` still decides the `\w` set, which
/// under `i` with `u` / `v` also holds the code points
/// that fold to a word character (U+212A, U+017F).
fn class_item_matches_raw(
  item : ClassItem,
  c : Char,
  flags : RegexFlags,
) -> Bool {
  match item {
    ClassItem::Single(x) => c.to_int() == x
    ClassItem::Range(lo, hi) => c.to_int() >= lo && c.to_int() <= hi
    ClassItem::Kind('d') => @internal.is_digit(c)
    ClassItem::Kind('D') => !@internal.is_digit(c)
    ClassItem::Kind('w') => is_word_char(c, flags)
    ClassItem::Kind('W') => !is_word_char(c, flags)
    ClassItem::Kind('s') => is_regex_space(c)
    ClassItem::Kind('S') => !is_regex_space(c)
    ClassItem::Kind(_) => false
    ClassItem::Prop(name, negated) =>
      unicode_property_matches(name, c) != negated
  }
}

///|
/// True when any item of the class matches `c`.
fn class_matches(
  items : Array[ClassItem],
  c : Char,
  flags : RegexFlags,
) -> Bool {
  for item in items {
    if class_item_matches(item, c, flags) {
      return true
    }
  }
  false
}

///|
/// True when the string `text[pos ..< pos + len]` is a
/// member of the set a `v`-mode class expression
/// denotes. This is the set semantics ECMA-262 gives
/// the operators, read directly as membership: a leaf
/// holds its single characters, its `\q{...}` strings
/// and its properties-of-strings sequences; union,
/// intersection and subtraction combine membership;
/// negation holds exactly the single characters its
/// operand does not (the parser has already rejected
/// a negated class that may contain a string of
/// length other than one, so no longer string is ever
/// a member through negation). Under the `i` flag
/// membership is case-insensitive throughout, as the
/// set operations then act on case-closed sets:
/// `[[A]--[a]]` matches nothing under `iv`, and
/// `[\p{Basic_Emoji}]` matches U+24DC U+FE0F.
fn class_expr_contains(
  expr : ClassExpr,
  text : Array[Char],
  pos : Int32,
  len : Int32,
  flags : RegexFlags,
) -> Bool {
  match expr {
    ClassExpr::Leaf(items, strings, props) => {
      if len == 1 && class_matches(items, text[pos], flags) {
        return true
      }
      for str in strings {
        if str.length() == len &&
          code_points_match_at(text, pos, str, flags.ignore_case) {
          return true
        }
      }
      for prop in props {
        if string_property_matches(prop, text, pos, len, flags.ignore_case) {
          return true
        }
      }
      false
    }
    ClassExpr::Union(parts) => {
      for part in parts {
        if class_expr_contains(part, text, pos, len, flags) {
          return true
        }
      }
      false
    }
    ClassExpr::Inter(parts) => {
      for part in parts {
        if !class_expr_contains(part, text, pos, len, flags) {
          return false
        }
      }
      true
    }
    ClassExpr::Diff(left, rights) => {
      if !class_expr_contains(left, text, pos, len, flags) {
        return false
      }
      for right in rights {
        if class_expr_contains(right, text, pos, len, flags) {
          return false
        }
      }
      true
    }
    ClassExpr::Neg(inner) =>
      len == 1 && !class_expr_contains(inner, text, pos, len, flags)
  }
}

///|
/// The longest string a `v`-mode class expression can
/// match: a leaf's longest `\q{...}` alternative or
/// property-of-strings sequence (one for plain class
/// items), a union's longest part, an intersection's
/// shortest operand bound, a subtraction's left bound,
/// one for a negation.
fn class_expr_max_len(expr : ClassExpr) -> Int32 {
  match expr {
    ClassExpr::Leaf(items, strings, props) => {
      let mut max_len = if items.length() > 0 { 1 } else { 0 }
      for str in strings {
        if str.length() > max_len {
          max_len = str.length()
        }
      }
      for prop in props {
        let prop_len = string_property_max_len(prop)
        if prop_len > max_len {
          max_len = prop_len
        }
      }
      max_len
    }
    ClassExpr::Union(parts) => {
      let mut max_len = 0
      for part in parts {
        let part_len = class_expr_max_len(part)
        if part_len > max_len {
          max_len = part_len
        }
      }
      max_len
    }
    ClassExpr::Inter(parts) => {
      let mut max_len = -1
      for part in parts {
        let part_len = class_expr_max_len(part)
        if max_len < 0 || part_len < max_len {
          max_len = part_len
        }
      }
      if max_len < 0 {
        0
      } else {
        max_len
      }
    }
    ClassExpr::Diff(left, _) => class_expr_max_len(left)
    ClassExpr::Neg(_) => 1
  }
}

///|
/// True when `text[pos ..< pos + str.length()]` equals
/// the code-point array `str`, case-insensitively by
/// simple case folding when `ignore_case` (only
/// `v`-mode `\q{...}` strings compare this way). A
/// single-character string is the exception ECMA-262
/// provides: it is stored canonicalized and compared
/// against the raw input code point, so `[\q{A}]`
/// under `iv` matches `a` but not `A`, and
/// `[\q{ab|a}]b` under `iv` matches `ab` (through
/// the shorter string) but not `AB`.
fn code_points_match_at(
  text : Array[Char],
  pos : Int32,
  str : Array[Int32],
  ignore_case : Bool,
) -> Bool {
  if ignore_case && str.length() == 1 {
    return text[pos].to_int() == unicode_canonicalize(str[0])
  }
  let mut i = 0
  while i < str.length() {
    let cp = text[pos + i].to_int()
    if cp != str[i] &&
      !(ignore_case &&
      case_representative(cp, true) == case_representative(str[i], true)) {
      return false
    }
    i += 1
  }
  true
}

///|
/// The longest sequence of a Unicode property of
/// strings (Unicode 17.0; see
/// `unicode_string_props.mbt`).
fn string_property_max_len(name : String) -> Int32 {
  match name {
    "Basic_Emoji" => 2
    "Emoji_Keycap_Sequence" => 3
    "RGI_Emoji_Modifier_Sequence" => 2
    "RGI_Emoji_Flag_Sequence" => 2
    "RGI_Emoji_Tag_Sequence" => 7
    // RGI_Emoji_ZWJ_Sequence and RGI_Emoji.
    _ => 10
  }
}

///|
/// True when `text[pos ..< pos + len]` is a sequence
/// of the Unicode property of strings `name`. Under
/// the `i` flag the candidate is canonicalized by
/// simple-case-fold representative first; the
/// generator asserts every code point in the tables
/// is its own representative, which makes that exact
/// (U+24DC U+FE0F canonicalizes to the Basic_Emoji
/// sequence U+24C2 U+FE0F).
fn string_property_matches(
  name : String,
  text : Array[Char],
  pos : Int32,
  len : Int32,
  ignore_case : Bool,
) -> Bool {
  let cps = []
  let mut i = 0
  while i < len {
    let cp = text[pos + i].to_int()
    cps.push(if ignore_case { case_representative(cp, true) } else { cp })
    i += 1
  }
  string_property_matches_cps(name, cps)
}

///|
/// `string_property_matches` on a code-point array
/// already canonicalized for the `i` flag. Tables in
/// `unicode_string_props.mbt`.
fn string_property_matches_cps(name : String, cps : Array[Int32]) -> Bool {
  match name {
    "Basic_Emoji" =>
      (
        cps.length() == 1 &&
        in_unicode_ranges(basic_emoji_single_ranges, cps[0])
      ) ||
      (
        cps.length() == 2 &&
        cps[1] == 0xFE0F &&
        in_unicode_ranges(basic_emoji_vs_base_ranges, cps[0])
      )
    "Emoji_Keycap_Sequence" =>
      cps.length() == 3 &&
      (
        cps[0] == '#'.to_int() ||
        cps[0] == '*'.to_int() ||
        (cps[0] >= '0'.to_int() && cps[0] <= '9'.to_int())
      ) &&
      cps[1] == 0xFE0F &&
      cps[2] == 0x20E3
    "RGI_Emoji_Modifier_Sequence" =>
      cps.length() == 2 &&
      in_unicode_ranges(rgi_emoji_modifier_base_ranges, cps[0]) &&
      cps[1] >= 0x1F3FB &&
      cps[1] <= 0x1F3FF
    "RGI_Emoji_Flag_Sequence" =>
      cps.length() == 2 &&
      cps[0] >= 0x1F1E6 &&
      cps[0] <= 0x1F1FF &&
      cps[1] >= 0x1F1E6 &&
      cps[1] <= 0x1F1FF &&
      (rgi_emoji_flag_second_masks[cps[0] - 0x1F1E6] >> (cps[1] - 0x1F1E6)) % 2 ==
      1
    "RGI_Emoji_Tag_Sequence" => {
      if cps.length() != 7 {
        return false
      }
      for seq in rgi_emoji_tag_sequences {
        let mut same = true
        let mut i = 0
        while same && i < 7 {
          if seq[i] != cps[i] {
            same = false
          }
          i += 1
        }
        if same {
          return true
        }
      }
      false
    }
    "RGI_Emoji_ZWJ_Sequence" => zwj_sequence_matches(cps)
    // RGI_Emoji: the union of the six above.
    _ =>
      string_property_matches_cps("Basic_Emoji", cps) ||
      string_property_matches_cps("Emoji_Keycap_Sequence", cps) ||
      string_property_matches_cps("RGI_Emoji_Modifier_Sequence", cps) ||
      string_property_matches_cps("RGI_Emoji_Flag_Sequence", cps) ||
      string_property_matches_cps("RGI_Emoji_Tag_Sequence", cps) ||
      string_property_matches_cps("RGI_Emoji_ZWJ_Sequence", cps)
  }
}

///|
/// True when `cps` is an RGI_Emoji_ZWJ_Sequence: binary
/// search the group index by first code point, then
/// decode that group's prefix-compressed entries (see
/// `unicode_string_props.mbt`; the value stream is
/// packed three 9-bit values per integer) until the
/// candidate is found or passed in sorted order.
fn zwj_sequence_matches(cps : Array[Int32]) -> Bool {
  if cps.length() < 3 {
    return false
  }
  let index = rgi_emoji_zwj_first_index
  let mut lo = 0
  let mut hi = index.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    if index[mid].0 < cps[0] {
      lo = mid + 1
    } else {
      hi = mid
    }
  }
  if lo >= index.length() || index[lo].0 != cps[0] {
    return false
  }
  let data = rgi_emoji_zwj_sequence_data
  // Group offsets count values in the packed stream.
  let group_end = if lo + 1 < index.length() {
    index[lo + 1].1
  } else {
    rgi_emoji_zwj_value_count
  }
  fn value_at(offset : Int32) -> Int32 {
    (data[offset / 3] >> (9 * (offset % 3))) % 512
  }
  let current = []
  let mut offset = index[lo].1
  while offset < group_end {
    let header = value_at(offset)
    offset += 1
    let prefix = header / 16
    let total = header % 16
    while current.length() > prefix {
      ignore(current.pop())
    }
    while current.length() < total {
      current.push(rgi_emoji_zwj_suffix_cps[value_at(offset) - 176])
      offset += 1
    }
    // Compare in sorted order: equal is a match,
    // greater means the candidate is not in the table.
    let mut cmp = 0
    let mut i = 0
    while cmp == 0 && i < total && i < cps.length() {
      if current[i] < cps[i] {
        cmp = -1
      } else if current[i] > cps[i] {
        cmp = 1
      }
      i += 1
    }
    if cmp == 0 {
      if total == cps.length() {
        return true
      }
      cmp = if total < cps.length() { -1 } else { 1 }
    }
    if cmp > 0 {
      return false
    }
  }
  false
}

///|
/// A word character for `\b` / `\w`: ASCII letter, digit
/// or underscore — plus, under the `i` flag with `u` /
/// `v`, any code point that folds to one (U+212A KELVIN
/// SIGN folds to `k`, U+017F to `s`), as ECMA-262's
/// WordCharacters provides.
fn is_word_char(c : Char, flags : RegexFlags) -> Bool {
  if @internal.is_alnum(c) || c == '_' {
    return true
  }
  if flags.ignore_case && flags.mode > 0 {
    match case_representative(c.to_int(), true).to_char() {
      Some(rep) => @internal.is_alnum(rep) || rep == '_'
      None => false
    }
  } else {
    false
  }
}

///|
/// Whitespace for `\s`: the Unicode White_Space set
/// plus U+FEFF, as ECMA-262 provides (so U+00A0 and
/// U+2028 match, not only ASCII whitespace).
fn is_regex_space(c : Char) -> Bool {
  c == '\u{FEFF}' || in_unicode_ranges(white_space_ranges, c.to_int())
}

///|
/// True when there is a word boundary at `pos` in `text`
/// (one side is a word character and the other is not).
fn is_word_boundary(
  text : Array[Char],
  pos : Int32,
  flags : RegexFlags,
) -> Bool {
  let before = pos > 0 && is_word_char(text[pos - 1], flags)
  let after = pos < text.length() && is_word_char(text[pos], flags)
  before != after
}

///|
/// Push `v` onto `arr` unless an identical state is
/// already there.
fn push_unique_state(arr : Array[MatchState], v : MatchState) -> Unit {
  for x in arr {
    if x.same(v) {
      return
    }
  }
  arr.push(v)
}

///|
/// True when two state sets hold the same states.
fn state_sets_equal(a : Array[MatchState], b : Array[MatchState]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for x in a {
    let mut found = false
    for y in b {
      if x.same(y) {
        found = true
      }
    }
    if !found {
      return false
    }
  }
  true
}

///|
/// Parse a `\p{...}` / `\P{...}` property specification.
/// On entry `pos` points at the `p` / `P`; on return it
/// points just past the closing `}`. The result is the
/// canonical property name the matcher understands: a
/// general-category code (`"L"`, `"Lu"`, ...), a binary
/// property name (`"Alphabetic"`, ...), `"ASCII"`,
/// `"Any"`, `"Script:<index>"`, or — for a Unicode
/// property of strings in `v` mode —
/// `"Strings:<name>"` (see `string_property_name`).
/// A property of strings under `\P{...}`, or without
/// the `v` flag, is an error naming it, as ECMA-262
/// provides; so is an unsupported or malformed
/// specification, never a silent mis-match.
fn RegexParser::parse_property_spec(
  self : RegexParser,
  negated : Bool,
) -> String raise {
  // Consume the 'p' / 'P'.
  self.pos += 1
  if self.peek() != Some('{') {
    self.fail("unicode property escape must be written \\p{...} in pattern")
  }
  self.pos += 1
  let start = self.pos
  while !self.eof() && self.chars[self.pos] != '}' {
    self.pos += 1
  }
  if self.eof() || self.pos == start {
    self.fail("unclosed unicode property escape in pattern")
  }
  let spec = @internal.chars_to_string(
    @internal.sub_chars(self.chars, start, self.pos),
  )
  self.pos += 1 // consume '}'
  if is_property_of_strings(spec) {
    if negated {
      self.fail(
        "unicode property of strings \"\\P{" +
        spec +
        "}\" is not valid in pattern",
      )
    }
    if self.mode != 2 {
      self.fail(
        "unicode property of strings \"\\p{" +
        spec +
        "}\" is only valid with the v flag in pattern",
      )
    }
    return "Strings:" + spec
  }
  match resolve_unicode_property(spec) {
    Some(name) => name
    None =>
      self.fail("unsupported unicode property \"\\p{" + spec + "}\" in pattern")
  }
}

///|
/// Whether `spec` names a Unicode property of strings.
/// ECMA-262 admits exactly these seven names, spelled
/// exactly — unlike the binary properties, no loose
/// matching and no aliases — and only in `v` mode.
fn is_property_of_strings(spec : String) -> Bool {
  match spec {
    "Basic_Emoji"
    | "Emoji_Keycap_Sequence"
    | "RGI_Emoji"
    | "RGI_Emoji_Modifier_Sequence"
    | "RGI_Emoji_Flag_Sequence"
    | "RGI_Emoji_Tag_Sequence"
    | "RGI_Emoji_ZWJ_Sequence" => true
    _ => false
  }
}

///|
/// The property-of-strings name encoded in a canonical
/// property name from `parse_property_spec`
/// (`"Strings:<name>"`), or `None` for an ordinary
/// single-character property.
fn string_property_name(name : String) -> String? {
  if name.length() > 8 && name[0:8].to_owned() == "Strings:" {
    Some(name[8:].to_owned())
  } else {
    None
  }
}

///|
/// Loose property-name matching, as Unicode prescribes:
/// case, `_`, `-` and spaces are ignored.
fn normalize_property_name(name : String) -> String {
  let out = StringBuilder()
  for c in name.to_array() {
    if c == '_' || c == '-' || c == ' ' {
      continue
    }
    if c >= 'A' && c <= 'Z' {
      out.write_char(@internal.int_to_char(c.to_int() + 32))
    } else {
      out.write_char(c)
    }
  }
  out.to_string()
}

///|
/// Resolve a property specification (`L`, `gc=Lu`,
/// `General_Category=Uppercase_Letter`, `Alphabetic`,
/// `sc=Han`, `Han`, ...) to its canonical name, or
/// `None` when moonmark does not support it.
fn resolve_unicode_property(spec : String) -> String? {
  // Split an optional `key=value` form.
  let chars = spec.to_array()
  let mut eq = -1
  let mut i = 0
  while i < chars.length() {
    if chars[i] == '=' {
      eq = i
      break
    }
    i += 1
  }
  let (key, value) = if eq >= 0 {
    (
      normalize_property_name(
        @internal.chars_to_string(@internal.sub_chars(chars, 0, eq)),
      ),
      normalize_property_name(
        @internal.chars_to_string(
          @internal.sub_chars(chars, eq + 1, chars.length()),
        ),
      ),
    )
  } else {
    ("", normalize_property_name(spec))
  }
  if key == "gc" || key == "generalcategory" {
    return general_category_code(value)
  }
  if key == "sc" || key == "script" {
    return script_property_name(value)
  }
  if key == "scx" || key == "scriptextensions" {
    // Script_Extensions is its own property, not an alias
    // of Script: `scx=Han` also matches characters used
    // with Han whose Script value is Common or Inherited.
    return match script_property_name(value) {
      Some(name) => Some("ScriptX" + name[6:].to_owned())
      None => None
    }
  }
  if key != "" {
    return None
  }
  // Bare form: a general category or a binary property.
  // ECMA-262 does not accept a bare script name
  // (`\p{Han}` is invalid; write `\p{sc=Han}`), so
  // scripts resolve only through `sc=` / `scx=`.
  match general_category_code(value) {
    Some(code) => return Some(code)
    None => ()
  }
  // Every ECMA-262 binary property, by canonical name
  // and by its PropertyAliases short name.
  match value {
    "alphabetic" | "alpha" => Some("Alphabetic")
    "uppercase" | "upper" => Some("Uppercase")
    "lowercase" | "lower" => Some("Lowercase")
    "whitespace" | "wspace" => Some("White_Space")
    "asciihexdigit" | "ahex" => Some("ASCII_Hex_Digit")
    "hexdigit" | "hex" => Some("Hex_Digit")
    "emoji" => Some("Emoji")
    "math" => Some("Math")
    "ascii" => Some("ASCII")
    "any" => Some("Any")
    "assigned" => Some("Assigned")
    "bidicontrol" | "bidic" => Some("Bidi_Control")
    "bidimirrored" | "bidim" => Some("Bidi_Mirrored")
    "cased" => Some("Cased")
    "caseignorable" | "ci" => Some("Case_Ignorable")
    "changeswhenlowercased" | "cwl" => Some("Changes_When_Lowercased")
    "changeswhenuppercased" | "cwu" => Some("Changes_When_Uppercased")
    "changeswhentitlecased" | "cwt" => Some("Changes_When_Titlecased")
    "changeswhencasefolded" | "cwcf" => Some("Changes_When_Casefolded")
    "changeswhencasemapped" | "cwcm" => Some("Changes_When_Casemapped")
    "changeswhennfkccasefolded" | "cwkcf" =>
      Some("Changes_When_NFKC_Casefolded")
    "dash" => Some("Dash")
    "defaultignorablecodepoint" | "di" => Some("Default_Ignorable_Code_Point")
    "deprecated" | "dep" => Some("Deprecated")
    "diacritic" | "dia" => Some("Diacritic")
    "emojicomponent" | "ecomp" => Some("Emoji_Component")
    "emojimodifier" | "emod" => Some("Emoji_Modifier")
    "emojimodifierbase" | "ebase" => Some("Emoji_Modifier_Base")
    "emojipresentation" | "epres" => Some("Emoji_Presentation")
    "extendedpictographic" | "extpict" => Some("Extended_Pictographic")
    "extender" | "ext" => Some("Extender")
    "graphemebase" | "grbase" => Some("Grapheme_Base")
    "graphemeextend" | "grext" => Some("Grapheme_Extend")
    "idstart" | "ids" => Some("ID_Start")
    "idcontinue" | "idc" => Some("ID_Continue")
    "xidstart" | "xids" => Some("XID_Start")
    "xidcontinue" | "xidc" => Some("XID_Continue")
    "idsbinaryoperator" | "idsb" => Some("IDS_Binary_Operator")
    "idstrinaryoperator" | "idst" => Some("IDS_Trinary_Operator")
    "ideographic" | "ideo" => Some("Ideographic")
    "joincontrol" | "joinc" => Some("Join_Control")
    "logicalorderexception" | "loe" => Some("Logical_Order_Exception")
    "noncharactercodepoint" | "nchar" => Some("Noncharacter_Code_Point")
    "patternsyntax" | "patsyn" => Some("Pattern_Syntax")
    "patternwhitespace" | "patws" => Some("Pattern_White_Space")
    "quotationmark" | "qmark" => Some("Quotation_Mark")
    "radical" => Some("Radical")
    "regionalindicator" | "ri" => Some("Regional_Indicator")
    "sentenceterminal" | "sterm" => Some("Sentence_Terminal")
    "softdotted" | "sd" => Some("Soft_Dotted")
    "terminalpunctuation" | "term" => Some("Terminal_Punctuation")
    "unifiedideograph" | "uideo" => Some("Unified_Ideograph")
    "variationselector" | "vs" => Some("Variation_Selector")
    _ => None
  }
}

///|
/// The canonical code for a normalized general-category
/// name (short `lu` or long `uppercaseletter`), or
/// `None`.
fn general_category_code(value : String) -> String? {
  match value {
    "l" | "letter" => Some("L")
    "lu" | "uppercaseletter" => Some("Lu")
    "ll" | "lowercaseletter" => Some("Ll")
    "lt" | "titlecaseletter" => Some("Lt")
    "lm" | "modifierletter" => Some("Lm")
    "lo" | "otherletter" => Some("Lo")
    "m" | "mark" | "combiningmark" => Some("M")
    "mn" | "nonspacingmark" => Some("Mn")
    "mc" | "spacingmark" => Some("Mc")
    "me" | "enclosingmark" => Some("Me")
    "n" | "number" => Some("N")
    "nd" | "decimalnumber" | "digit" => Some("Nd")
    "nl" | "letternumber" => Some("Nl")
    "no" | "othernumber" => Some("No")
    "p" | "punctuation" => Some("P")
    "pc" | "connectorpunctuation" => Some("Pc")
    "pd" | "dashpunctuation" => Some("Pd")
    "ps" | "openpunctuation" => Some("Ps")
    "pe" | "closepunctuation" => Some("Pe")
    "pi" | "initialpunctuation" => Some("Pi")
    "pf" | "finalpunctuation" => Some("Pf")
    "po" | "otherpunctuation" => Some("Po")
    "s" | "symbol" => Some("S")
    "sm" | "mathsymbol" => Some("Sm")
    "sc" | "currencysymbol" => Some("Sc")
    "sk" | "modifiersymbol" => Some("Sk")
    "so" | "othersymbol" => Some("So")
    "z" | "separator" => Some("Z")
    "zs" | "spaceseparator" => Some("Zs")
    "zl" | "lineseparator" => Some("Zl")
    "zp" | "paragraphseparator" => Some("Zp")
    "c" | "other" => Some("C")
    "cc" | "control" | "cntrl" => Some("Cc")
    "cf" | "format" => Some("Cf")
    "cs" | "surrogate" => Some("Cs")
    "co" | "privateuse" => Some("Co")
    "cn" | "unassigned" => Some("Cn")
    _ => None
  }
}

///|
/// The script index for a normalized script name or
/// four-letter code, or `None`. Every Unicode script
/// value is supported; the name table is generated
/// (see `unicode_script_names`).
fn script_index(value : String) -> Int32? {
  let mut lo = 0
  let mut hi = unicode_script_names.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (name, index) = unicode_script_names[mid]
    let cmp = @internal.compare_strings_lex(value, name)
    if cmp < 0 {
      hi = mid
    } else if cmp > 0 {
      lo = mid + 1
    } else {
      return Some(index)
    }
  }
  None
}

///|
/// The canonical name for a normalized script name or
/// code (`"Script:<index>"`), or `None`.
fn script_property_name(value : String) -> String? {
  match script_index(value) {
    Some(index) => Some("Script:" + index.to_string())
    None => None
  }
}

///|
/// The script index of a code point, from the merged
/// interval table (the Script values partition the
/// whole code space, so this always finds one).
fn unicode_script_of(cp : Int32) -> Int32 {
  let mut lo = 0
  let mut hi = unicode_script_intervals.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (s, e, index) = unicode_script_intervals[mid]
    if cp < s {
      hi = mid
    } else if cp > e {
      lo = mid + 1
    } else {
      return index
    }
  }
  -1
}

///|
/// True when `cp` is in script `index`'s slice of a
/// grouped range table (see `unicode_scriptx_*`).
fn in_scriptx_ranges(
  ranges : Array[(Int32, Int32)],
  offsets : Array[Int32],
  index : Int32,
  cp : Int32,
) -> Bool {
  let mut lo = offsets[index]
  let mut hi = offsets[index + 1]
  while lo < hi {
    let mid = (lo + hi) / 2
    let (s, e) = ranges[mid]
    if cp < s {
      hi = mid
    } else if cp > e {
      lo = mid + 1
    } else {
      return true
    }
  }
  false
}

///|
/// The general category of a code point, from the merged
/// interval table in `unicode_props.mbt` (gaps are Cn).
fn unicode_category(cp : Int32) -> String {
  let mut lo = 0
  let mut hi = unicode_category_intervals.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (s, e, cat) = unicode_category_intervals[mid]
    if cp < s {
      hi = mid
    } else if cp > e {
      lo = mid + 1
    } else {
      return cat
    }
  }
  "Cn"
}

///|
/// True when `cp` lies in one of the sorted ranges.
fn in_unicode_ranges(ranges : Array[(Int32, Int32)], cp : Int32) -> Bool {
  let mut lo = 0
  let mut hi = ranges.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (s, e) = ranges[mid]
    if cp < s {
      hi = mid
    } else if cp > e {
      lo = mid + 1
    } else {
      return true
    }
  }
  false
}

///|
/// The Changes_When_* mask for a code point (bit 0
/// Lowercased, 1 Uppercased, 2 Titlecased, 3 Casefolded,
/// 4 NFKC_Casefolded), or 0 when it changes under none.
fn changes_when_mask(cp : Int32) -> Int32 {
  let mut lo = 0
  let mut hi = changes_when_mask_ranges.length()
  while lo < hi {
    let mid = (lo + hi) / 2
    let (s, e, mask) = changes_when_mask_ranges[mid]
    if cp < s {
      hi = mid
    } else if cp > e {
      lo = mid + 1
    } else {
      return mask
    }
  }
  0
}

///|
/// Grapheme_Extend: Mn + Me plus the stored additions.
fn grapheme_extend_matches(cp : Int32) -> Bool {
  let cat = unicode_category(cp)
  cat == "Mn" ||
  cat == "Me" ||
  in_unicode_ranges(grapheme_extend_extra_ranges, cp)
}

///|
/// ID_Start: letters + Nl, plus the stored additions,
/// minus the stored exclusions.
fn id_start_matches(cp : Int32) -> Bool {
  if in_unicode_ranges(id_start_excluded_ranges, cp) {
    return false
  }
  let cat = unicode_category(cp)
  cat == "Lu" ||
  cat == "Ll" ||
  cat == "Lt" ||
  cat == "Lm" ||
  cat == "Lo" ||
  cat == "Nl" ||
  in_unicode_ranges(id_start_extra_ranges, cp)
}

///|
/// ID_Continue: ID_Start + Mn + Mc + Nd + Pc plus the
/// stored additions.
fn id_continue_matches(cp : Int32) -> Bool {
  if id_start_matches(cp) {
    return true
  }
  let cat = unicode_category(cp)
  cat == "Mn" ||
  cat == "Mc" ||
  cat == "Nd" ||
  cat == "Pc" ||
  in_unicode_ranges(id_continue_extra_ranges, cp)
}

///|
/// The script index encoded after the `Script:` /
/// `ScriptX:` prefix of a canonical property name.
fn parse_script_index(name : String, prefix_len : Int32) -> Int32 {
  let chars = name.to_array()
  let mut index = 0
  for i in prefix_len..<chars.length() {
    index = index * 10 + (chars[i].to_int() - '0'.to_int())
  }
  index
}

///|
/// True when character `c` has the canonical Unicode
/// property `name` (see `resolve_unicode_property`).
fn unicode_property_matches(name : String, c : Char) -> Bool {
  let cp = c.to_int()
  match name {
    "Any" => true
    "ASCII" => cp < 128
    "Alphabetic" => {
      let cat = unicode_category(cp)
      cat == "Lu" ||
      cat == "Ll" ||
      cat == "Lt" ||
      cat == "Lm" ||
      cat == "Lo" ||
      cat == "Nl" ||
      in_unicode_ranges(other_alphabetic_ranges, cp)
    }
    "Uppercase" =>
      unicode_category(cp) == "Lu" ||
      in_unicode_ranges(other_uppercase_ranges, cp)
    "Lowercase" =>
      unicode_category(cp) == "Ll" ||
      in_unicode_ranges(other_lowercase_ranges, cp)
    "White_Space" => in_unicode_ranges(white_space_ranges, cp)
    "ASCII_Hex_Digit" => in_unicode_ranges(ascii_hex_digit_ranges, cp)
    "Hex_Digit" => in_unicode_ranges(hex_digit_ranges, cp)
    "Emoji" => in_unicode_ranges(emoji_ranges, cp)
    "Math" => in_unicode_ranges(math_ranges, cp)
    "Assigned" => unicode_category(cp) != "Cn"
    "Bidi_Control" => in_unicode_ranges(bidi_control_ranges, cp)
    "Bidi_Mirrored" => in_unicode_ranges(bidi_mirrored_ranges, cp)
    "Cased" => {
      let cat = unicode_category(cp)
      cat == "Lu" ||
      cat == "Ll" ||
      cat == "Lt" ||
      in_unicode_ranges(cased_extra_ranges, cp)
    }
    "Case_Ignorable" => {
      let cat = unicode_category(cp)
      cat == "Mn" ||
      cat == "Me" ||
      cat == "Cf" ||
      cat == "Lm" ||
      cat == "Sk" ||
      in_unicode_ranges(case_ignorable_extra_ranges, cp)
    }
    "Changes_When_Lowercased" => changes_when_mask(cp) % 2 == 1
    "Changes_When_Uppercased" => changes_when_mask(cp) / 2 % 2 == 1
    "Changes_When_Titlecased" => changes_when_mask(cp) / 4 % 2 == 1
    "Changes_When_Casefolded" => changes_when_mask(cp) / 8 % 2 == 1
    "Changes_When_Casemapped" => changes_when_mask(cp) % 16 != 0
    "Changes_When_NFKC_Casefolded" => changes_when_mask(cp) / 16 % 2 == 1
    "Grapheme_Extend" => grapheme_extend_matches(cp)
    "Grapheme_Base" => {
      // Assigned, minus the format/control/surrogate/
      // private-use and line/paragraph-separator
      // categories, minus Grapheme_Extend.
      let cat = unicode_category(cp)
      cat != "Cn" &&
      cat != "Cc" &&
      cat != "Cf" &&
      cat != "Cs" &&
      cat != "Co" &&
      cat != "Zl" &&
      cat != "Zp" &&
      !grapheme_extend_matches(cp)
    }
    "ID_Start" => id_start_matches(cp)
    "ID_Continue" => id_continue_matches(cp)
    "XID_Start" =>
      id_start_matches(cp) && !in_unicode_ranges(xid_start_excluded_ranges, cp)
    "XID_Continue" =>
      id_continue_matches(cp) &&
      !in_unicode_ranges(xid_continue_excluded_ranges, cp)
    "Dash" => in_unicode_ranges(dash_ranges, cp)
    "Default_Ignorable_Code_Point" =>
      in_unicode_ranges(default_ignorable_code_point_ranges, cp)
    "Deprecated" => in_unicode_ranges(deprecated_ranges, cp)
    "Diacritic" => in_unicode_ranges(diacritic_ranges, cp)
    "Emoji_Component" => in_unicode_ranges(emoji_component_ranges, cp)
    "Emoji_Modifier" => in_unicode_ranges(emoji_modifier_ranges, cp)
    "Emoji_Modifier_Base" => in_unicode_ranges(emoji_modifier_base_ranges, cp)
    "Emoji_Presentation" => in_unicode_ranges(emoji_presentation_ranges, cp)
    "Extended_Pictographic" =>
      in_unicode_ranges(extended_pictographic_ranges, cp)
    "Extender" => in_unicode_ranges(extender_ranges, cp)
    "IDS_Binary_Operator" => in_unicode_ranges(ids_binary_operator_ranges, cp)
    "IDS_Trinary_Operator" => in_unicode_ranges(ids_trinary_operator_ranges, cp)
    "Ideographic" => in_unicode_ranges(ideographic_ranges, cp)
    "Join_Control" => in_unicode_ranges(join_control_ranges, cp)
    "Logical_Order_Exception" =>
      in_unicode_ranges(logical_order_exception_ranges, cp)
    "Noncharacter_Code_Point" =>
      in_unicode_ranges(noncharacter_code_point_ranges, cp)
    "Pattern_Syntax" => in_unicode_ranges(pattern_syntax_ranges, cp)
    "Pattern_White_Space" => in_unicode_ranges(pattern_white_space_ranges, cp)
    "Quotation_Mark" => in_unicode_ranges(quotation_mark_ranges, cp)
    "Radical" => in_unicode_ranges(radical_ranges, cp)
    "Regional_Indicator" => in_unicode_ranges(regional_indicator_ranges, cp)
    "Sentence_Terminal" => in_unicode_ranges(sentence_terminal_ranges, cp)
    "Soft_Dotted" => in_unicode_ranges(soft_dotted_ranges, cp)
    "Terminal_Punctuation" => in_unicode_ranges(terminal_punctuation_ranges, cp)
    "Unified_Ideograph" => in_unicode_ranges(unified_ideograph_ranges, cp)
    "Variation_Selector" => in_unicode_ranges(variation_selector_ranges, cp)
    _ if name.length() > 7 && name[0:7].to_owned() == "Script:" => {
      let index = parse_script_index(name, 7)
      unicode_script_of(cp) == index
    }
    _ if name.length() > 8 && name[0:8].to_owned() == "ScriptX:" => {
      // scx = (sc - excluded) + extra; for Inherited and
      // Common the excluded part is the larger one.
      let index = parse_script_index(name, 8)
      in_scriptx_ranges(
        unicode_scriptx_extra_ranges, unicode_scriptx_extra_offsets, index, cp,
      ) ||
      (
        unicode_script_of(cp) == index &&
        !in_scriptx_ranges(
          unicode_scriptx_excluded_ranges, unicode_scriptx_excluded_offsets, index,
          cp,
        )
      )
    }
    // Otherwise the name is a general-category code:
    // a one-letter code matches the whole major class.
    _ => {
      let cat = unicode_category(cp)
      if name.length() == 1 {
        cat.to_array()[0] == name.to_array()[0]
      } else {
        cat == name
      }
    }
  }
}
