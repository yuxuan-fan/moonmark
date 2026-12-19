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
/// - `.` (any character except a line break)
/// - character classes `[...]` (ranges, `[^...]` negation,
///   escapes inside the class, a leading `]` and a leading
///   or trailing `-` taken literally)
/// - anchors `^` `$`, word boundaries `\b` `\B`
/// - groups `(...)`, `(?:...)` and named groups
///   `(?<name>...)`, alternation `|`
/// - backreferences `\1`, `\2`, ... (any number of
///   digits, so `\10` is group 10 when the pattern has at
///   least ten groups) and `\k<name>` (a reference to a
///   group that did not participate matches the empty
///   string, as ECMA-262 provides)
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
///   optional lazy `?` suffix (treated as greedy — for a
///   search/existence match the result is the same)
/// - Unicode property escapes `\p{...}` / `\P{...}` (also
///   inside character classes): every general category by
///   short or long name (`\p{L}`, `\p{Lu}`,
///   `\p{Uppercase_Letter}`, `\p{gc=Nd}`), the binary
///   properties `Alphabetic`, `Uppercase`, `Lowercase`,
///   `White_Space`, `ASCII_Hex_Digit`, `Hex_Digit`,
///   `Emoji`, `Math`, `ASCII`, `Any`, `Assigned`, `Dash`,
///   `Default_Ignorable_Code_Point`, `Deprecated`,
///   `Diacritic`, `Emoji_Component`, `Emoji_Modifier`,
///   `Emoji_Modifier_Base`, `Emoji_Presentation`,
///   `Extended_Pictographic`, `Extender`,
///   `IDS_Binary_Operator`, `IDS_Trinary_Operator`,
///   `Ideographic`, `Join_Control`,
///   `Logical_Order_Exception`, `Noncharacter_Code_Point`,
///   `Pattern_Syntax`, `Pattern_White_Space`,
///   `Quotation_Mark`, `Radical`, `Regional_Indicator`,
///   `Sentence_Terminal`, `Soft_Dotted`,
///   `Terminal_Punctuation`, `Unified_Ideograph` and
///   `Variation_Selector`, and the scripts
///   Latin, Greek, Cyrillic, Armenian, Hebrew, Arabic,
///   Devanagari, Thai, Tibetan, Mongolian, Ethiopic,
///   Georgian, Hangul, Han, Hiragana, Katakana, Bopomofo,
///   Common and Inherited (`\p{sc=Han}`, `\p{Han}`, or
///   the four-letter code `\p{sc=Hani}`; `\p{scx=...}`
///   reads Script_Extensions for the same scripts).
///   Property names match loosely (case, `_`, `-` and
///   spaces ignored), as Unicode prescribes.
///
/// Not yet implemented on the way to full ECMA-262
/// compatibility (a pattern using them is an error, not a
/// silent mis-match): Unicode properties and scripts
/// beyond the set above (the large derived binary sets
/// such as `ID_Start`, `XID_Continue`, `Grapheme_Extend`
/// and the `Changes_When_*` family among them).
/// `regex_search` returns `Err` for those, and for malformed
/// patterns (an unclosed `(` or `[`, a trailing `\`, an
/// invalid `{n,m}`).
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
  match parse_regex(pattern) {
    Err(msg) => Err(msg)
    Ok((root, group_count)) => {
      let matcher = RegexMatcher::new(text)
      let chars = text.to_array()
      let mut start = 0
      while start <= chars.length() {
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
  match parse_regex(pattern) {
    Ok(_) => true
    Err(_) => false
  }
}

// ---------------------------------------------------------------------
// AST
// ---------------------------------------------------------------------

///|
/// One item inside a character class.
priv enum ClassItem {
  Single(Char)
  Range(Char, Char)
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
  Literal(Char)
  Any
  Class(Bool, Array[ClassItem])
  Start
  End
  WordBoundary(Bool)
  Seq(Array[RegexNode])
  Alt(Array[RegexNode])
  Repeat(RegexNode, Int32, Int32)
  // A capturing group; the index is 1-based, in order of
  // the opening parenthesis (named groups included).
  Group(Int32, RegexNode)
  // A backreference `\1` .. `\9` / `\k<name>`, resolved
  // to the group index it refers to.
  Backref(Int32)
  // A named backreference before resolution (the group
  // may be defined later in the pattern); `parse_regex`
  // rewrites these to `Backref`, so the matcher never
  // sees one.
  NamedBackref(String)
  // `(?=...)` / `(?!...)`: the Bool is true for positive.
  Lookahead(Bool, RegexNode)
  // `(?<=...)` / `(?<!...)`: the Bool is true for positive.
  Lookbehind(Bool, RegexNode)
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
  // Named group name -> group index.
  group_names : Map[String, Int32]
}

///|
fn RegexParser::new(pattern : String) -> RegexParser {
  let chars = pattern.to_array()
  RegexParser::{
    total_groups: count_capturing_groups(chars),
    chars,
    pos: 0,
    last_kind: 'd',
    last_prop: "",
    last_prop_negated: false,
    group_count: 0,
    group_names: Map([]),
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
/// Count the capturing groups in a pattern by scanning it
/// once: escaped characters and character-class contents
/// are skipped, `(?:...)` and lookaround do not capture,
/// `(?<name>...)` does. The scan is deliberately forgiving
/// of malformed input — the real parser reports those
/// errors; the count only decides how decimal escapes are
/// read, and a pattern that fails to parse never matches.
fn count_capturing_groups(chars : Array[Char]) -> Int32 {
  let mut count = 0
  let mut i = 0
  let n = chars.length()
  while i < n {
    match chars[i] {
      '\\' => i += 2
      '[' => {
        i += 1
        if i < n && chars[i] == '^' {
          i += 1
        }
        // A leading ']' is a literal member, not the close.
        if i < n && chars[i] == ']' {
          i += 1
        }
        while i < n && chars[i] != ']' {
          if chars[i] == '\\' {
            i += 1
          }
          i += 1
        }
        i += 1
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
          }
        } else {
          count += 1
        }
        i += 1
      }
      _ => i += 1
    }
  }
  count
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
  int_to_char(value)
}

///|
/// Parse a whole pattern and require the input to be fully
/// consumed (a stray `)` is an error, not ignored input).
/// Returns the tree and the number of capturing groups.
/// Named backreferences are checked here: a reference to
/// a group the pattern does not define is an error.
fn parse_regex(pattern : String) -> Result[(RegexNode, Int32), String] {
  let parser = RegexParser::new(pattern)
  try {
    let node = parser.parse_alt()
    if !parser.eof() {
      parser.fail("unexpected ')' in pattern")
    }
    let referenced = []
    collect_backrefs(node, parser, referenced)
    let resolved = resolve_backrefs(node, parser, referenced)
    Ok((resolved, parser.group_count))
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
        Some(index) => referenced.push(index)
        None => ()
      }
    RegexNode::Seq(parts) | RegexNode::Alt(parts) =>
      for part in parts {
        collect_backrefs(part, parser, referenced)
      }
    RegexNode::Repeat(inner, _, _) =>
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
) -> RegexNode raise {
  match node {
    RegexNode::NamedBackref(name) =>
      match parser.group_names.get(name) {
        Some(index) => RegexNode::Backref(index)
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
        out.push(resolve_backrefs(part, parser, referenced))
      }
      RegexNode::Seq(out)
    }
    RegexNode::Alt(parts) => {
      let out = []
      for part in parts {
        out.push(resolve_backrefs(part, parser, referenced))
      }
      RegexNode::Alt(out)
    }
    RegexNode::Repeat(inner, min, max) =>
      RegexNode::Repeat(resolve_backrefs(inner, parser, referenced), min, max)
    RegexNode::Group(index, inner) => {
      let resolved_inner = resolve_backrefs(inner, parser, referenced)
      let mut is_referenced = false
      for r in referenced {
        if r == index {
          is_referenced = true
        }
      }
      if is_referenced {
        RegexNode::Group(index, resolved_inner)
      } else {
        resolved_inner
      }
    }
    RegexNode::Lookahead(positive, inner) =>
      RegexNode::Lookahead(
        positive,
        resolve_backrefs(inner, parser, referenced),
      )
    RegexNode::Lookbehind(positive, inner) =>
      RegexNode::Lookbehind(
        positive,
        resolve_backrefs(inner, parser, referenced),
      )
    _ => node
  }
}

///|
/// Parse `a|b|c` (each branch a sequence).
fn RegexParser::parse_alt(self : RegexParser) -> RegexNode raise {
  let branches = [self.parse_seq()]
  while self.peek() == Some('|') {
    self.pos += 1
    branches.push(self.parse_seq())
  }
  if branches.length() == 1 {
    branches[0]
  } else {
    RegexNode::Alt(branches)
  }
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
  match self.peek() {
    Some('*') => {
      self.pos += 1
      self.eat_lazy_marker()
      RegexNode::Repeat(atom, 0, -1)
    }
    Some('+') => {
      self.pos += 1
      self.eat_lazy_marker()
      RegexNode::Repeat(atom, 1, -1)
    }
    Some('?') => {
      self.pos += 1
      self.eat_lazy_marker()
      RegexNode::Repeat(atom, 0, 1)
    }
    Some('{') =>
      // Only a '{' followed by a digit (or a comma, the
      // start of a malformed `{,m}`) starts a counted
      // quantifier; otherwise it is a literal '{' handled
      // by the next atom. A digit-led '{...}' that does
      // not close, or has min > max, is an error.
      if self.pos + 1 < self.chars.length() &&
        (is_digit(self.chars[self.pos + 1]) || self.chars[self.pos + 1] == ',') {
        let (min, max) = self.parse_counted()
        self.eat_lazy_marker()
        RegexNode::Repeat(atom, min, max)
      } else {
        atom
      }
    _ => atom
  }
}

///|
/// Consume a lazy `?` after a quantifier (accepted, but
/// matching stays greedy — existence is unaffected).
fn RegexParser::eat_lazy_marker(self : RegexParser) -> Unit {
  if self.peek() == Some('?') {
    self.pos += 1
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
        Some(c) if is_digit(c) => max = self.parse_decimal()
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
  while !self.eof() && is_digit(self.chars[self.pos]) {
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
    Some('[') => self.parse_class()
    Some('(') => self.parse_group()
    Some('\\') => {
      self.pos += 1
      self.parse_escape(false)
    }
    Some(')') => self.fail("unexpected ')' in pattern")
    Some(c) => {
      self.pos += 1
      RegexNode::Literal(c)
    }
  }
}

///|
/// Parse a group: `(...)`, `(?:...)`, a named group
/// `(?<name>...)`, or lookaround `(?=...)` / `(?!...)` /
/// `(?<=...)` / `(?<!...)`. Capturing groups (named
/// included) are numbered from 1 in order of the opening
/// parenthesis; a duplicate group name is an error.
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
        let name = chars_to_string(sub_chars(self.chars, name_start, self.pos))
        self.pos += 1 // consume '>'
        match self.group_names.get(name) {
          Some(_) =>
            self.fail("duplicate group name \"" + name + "\" in pattern")
          None => ()
        }
        self.group_count += 1
        capture_index = self.group_count
        self.group_names[name] = capture_index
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
  let mut first = true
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
              if a.to_int() > b.to_int() {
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
  if items.length() == 0 {
    // `[]` never closes (the `]` is taken literally), so
    // reaching here with no items means `[^]` — a class
    // that matches nothing except... treat `[^]` as the
    // negated empty class, i.e. any single character.
    // It is reachable only as `[^]`; `[]` fails above.
    if negated {
      return RegexNode::Any
    }
    self.fail("empty character class in pattern")
  }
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
fn RegexParser::parse_class_atom(self : RegexParser) -> Char? raise {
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
        Some('\u{8}')
      }
      '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' =>
        // Inside a class a decimal escape is never a
        // backreference: it is a legacy octal escape
        // (or the literal digit for \8 / \9).
        Some(self.parse_octal_escape())
      'p' | 'P' => {
        self.last_prop_negated = e == 'P'
        self.last_prop = self.parse_property_spec()
        self.last_kind = 'p'
        None
      }
      _ => {
        self.pos += 1
        Some(self.escape_char(e))
      }
    }
  } else {
    self.pos += 1
    Some(c)
  }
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
      RegexNode::Class(true, [ClassItem::Kind('d')])
    }
    'w' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('w')])
    }
    'W' => {
      self.pos += 1
      RegexNode::Class(true, [ClassItem::Kind('w')])
    }
    's' => {
      self.pos += 1
      RegexNode::Class(false, [ClassItem::Kind('s')])
    }
    'S' => {
      self.pos += 1
      RegexNode::Class(true, [ClassItem::Kind('s')])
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
      while end < self.chars.length() && is_digit(self.chars[end]) {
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
        RegexNode::Literal(self.parse_octal_escape())
      }
    }
    'k' =>
      if self.pos + 1 < self.chars.length() && self.chars[self.pos + 1] == '<' {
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
        let name = chars_to_string(sub_chars(self.chars, name_start, self.pos))
        self.pos += 1 // consume '>'
        RegexNode::NamedBackref(name)
      } else {
        // A bare \k not followed by '<' is a literal 'k'
        // (ECMA-262 Annex B behaviour without named groups).
        self.pos += 1
        RegexNode::Literal('k')
      }
    'p' | 'P' => {
      let negated = e == 'P'
      let name = self.parse_property_spec()
      RegexNode::Class(negated, [ClassItem::Prop(name, false)])
    }
    _ => {
      self.pos += 1
      RegexNode::Literal(self.escape_char(e))
    }
  }
}

///|
/// The character an escape letter stands for (`\n`, `\xHH`,
/// `\uHHHH`, `\0`, or the letter itself for punctuation).
/// The escape letter is `e`; multi-character escapes
/// consume their extra input here.
fn RegexParser::escape_char(self : RegexParser, e : Char) -> Char raise {
  match e {
    'n' => '\n'
    'r' => '\r'
    't' => '\t'
    'f' => '\u{C}'
    'v' => '\u{B}'
    '0' => '\u{0}'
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
          int_to_char(h * 16 + l)
        }
        _ => self.fail("invalid \\x escape in pattern")
      }
    }
    'u' => {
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
      int_to_char(value)
    }
    _ => e
  }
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
}

///|
fn RegexMatcher::new(text : String) -> RegexMatcher {
  RegexMatcher::{ text: text.to_array(), steps: 0, }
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
    RegexNode::Literal(c) =>
      if pos < self.text.length() && self.text[pos] == c {
        [state.at(pos + 1)]
      } else {
        []
      }
    RegexNode::Any =>
      if pos < self.text.length() &&
        self.text[pos] != '\n' &&
        self.text[pos] != '\r' {
        [state.at(pos + 1)]
      } else {
        []
      }
    RegexNode::Class(negated, items) =>
      if pos < self.text.length() &&
        class_matches(items, self.text[pos]) != negated {
        [state.at(pos + 1)]
      } else {
        []
      }
    RegexNode::Start => if pos == 0 { [state] } else { [] }
    RegexNode::End => if pos == self.text.length() { [state] } else { [] }
    RegexNode::WordBoundary(want) =>
      if is_word_boundary(self.text, pos) == want {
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
    RegexNode::Repeat(inner, min, max) =>
      self.match_repeat(inner, min, max, state)
    RegexNode::Group(index, inner) => {
      let out = []
      for e in self.match_node(inner, state) {
        push_unique_state(out, e.captured(index, pos))
      }
      out
    }
    RegexNode::Backref(index) =>
      // A group that did not participate on this path
      // matches the empty string (ECMA-262); otherwise the
      // captured text must repeat here exactly.
      if index < state.caps.length() {
        match state.caps[index] {
          None => [state]
          Some((cap_start, cap_end)) => {
            let len = cap_end - cap_start
            let mut ok = pos + len <= self.text.length()
            let mut i = 0
            while ok && i < len {
              if self.text[pos + i] != self.text[cap_start + i] {
                ok = false
              }
              i += 1
            }
            if ok {
              [state.at(pos + len)]
            } else {
              []
            }
          }
        }
      } else {
        [state]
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
      for e in self.match_node(inner, st) {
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
/// True when `c` is a character-class item match: a single
/// char, a range, or a kind (`d` digit, `w` word char, `s`
/// whitespace). An uppercase kind matches the complement.
fn class_item_matches(item : ClassItem, c : Char) -> Bool {
  match item {
    ClassItem::Single(x) => c == x
    ClassItem::Range(lo, hi) => c >= lo && c <= hi
    ClassItem::Kind('d') => is_digit(c)
    ClassItem::Kind('D') => !is_digit(c)
    ClassItem::Kind('w') => is_word_char(c)
    ClassItem::Kind('W') => !is_word_char(c)
    ClassItem::Kind('s') => is_regex_space(c)
    ClassItem::Kind('S') => !is_regex_space(c)
    ClassItem::Kind(_) => false
    ClassItem::Prop(name, negated) =>
      unicode_property_matches(name, c) != negated
  }
}

///|
/// True when any item of the class matches `c`.
fn class_matches(items : Array[ClassItem], c : Char) -> Bool {
  for item in items {
    if class_item_matches(item, c) {
      return true
    }
  }
  false
}

///|
/// A word character for `\b` / `\w`: ASCII letter, digit
/// or underscore.
fn is_word_char(c : Char) -> Bool {
  is_alnum(c) || c == '_'
}

///|
/// Whitespace for `\s`: space, tab, LF, CR, VT, FF.
fn is_regex_space(c : Char) -> Bool {
  c == ' ' ||
  c == '\t' ||
  c == '\n' ||
  c == '\r' ||
  c == '\u{B}' ||
  c == '\u{C}'
}

///|
/// True when there is a word boundary at `pos` in `text`
/// (one side is a word character and the other is not).
fn is_word_boundary(text : Array[Char], pos : Int32) -> Bool {
  let before = pos > 0 && is_word_char(text[pos - 1])
  let after = pos < text.length() && is_word_char(text[pos])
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
/// `"Any"`, or `"Script:<name>"`. An unsupported or
/// malformed specification is an error naming it, never
/// a silent mis-match.
fn RegexParser::parse_property_spec(self : RegexParser) -> String raise {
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
  let spec = chars_to_string(sub_chars(self.chars, start, self.pos))
  self.pos += 1 // consume '}'
  match resolve_unicode_property(spec) {
    Some(name) => name
    None =>
      self.fail("unsupported unicode property \"\\p{" + spec + "}\" in pattern")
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
      out.write_char(int_to_char(c.to_int() + 32))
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
      normalize_property_name(chars_to_string(sub_chars(chars, 0, eq))),
      normalize_property_name(
        chars_to_string(sub_chars(chars, eq + 1, chars.length())),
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
  // Bare form: a general category, a binary property,
  // or a script, in that order (ECMA-262 tries binary
  // properties and general categories first; the names
  // moonmark supports do not collide).
  match general_category_code(value) {
    Some(code) => return Some(code)
    None => ()
  }
  match value {
    "alphabetic" | "alpha" => Some("Alphabetic")
    "uppercase" => Some("Uppercase")
    "lowercase" => Some("Lowercase")
    "whitespace" => Some("White_Space")
    "asciihexdigit" | "ahex" => Some("ASCII_Hex_Digit")
    "hexdigit" => Some("Hex_Digit")
    "emoji" => Some("Emoji")
    "math" => Some("Math")
    "ascii" => Some("ASCII")
    "any" => Some("Any")
    "assigned" => Some("Assigned")
    "dash" => Some("Dash")
    "defaultignorablecodepoint" => Some("Default_Ignorable_Code_Point")
    "deprecated" => Some("Deprecated")
    "diacritic" => Some("Diacritic")
    "emojicomponent" => Some("Emoji_Component")
    "emojimodifier" => Some("Emoji_Modifier")
    "emojimodifierbase" => Some("Emoji_Modifier_Base")
    "emojipresentation" => Some("Emoji_Presentation")
    "extendedpictographic" => Some("Extended_Pictographic")
    "extender" => Some("Extender")
    "idsbinaryoperator" => Some("IDS_Binary_Operator")
    "idstrinaryoperator" => Some("IDS_Trinary_Operator")
    "ideographic" => Some("Ideographic")
    "joincontrol" => Some("Join_Control")
    "logicalorderexception" => Some("Logical_Order_Exception")
    "noncharactercodepoint" => Some("Noncharacter_Code_Point")
    "patternsyntax" => Some("Pattern_Syntax")
    "patternwhitespace" => Some("Pattern_White_Space")
    "quotationmark" => Some("Quotation_Mark")
    "radical" => Some("Radical")
    "regionalindicator" => Some("Regional_Indicator")
    "sentenceterminal" => Some("Sentence_Terminal")
    "softdotted" => Some("Soft_Dotted")
    "terminalpunctuation" => Some("Terminal_Punctuation")
    "unifiedideograph" => Some("Unified_Ideograph")
    "variationselector" => Some("Variation_Selector")
    _ => script_property_name(value)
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
/// The canonical name for a normalized script name
/// moonmark supports, or `None`.
fn script_property_name(value : String) -> String? {
  match value {
    "latin" => Some("Script:Latin")
    "greek" => Some("Script:Greek")
    "cyrillic" => Some("Script:Cyrillic")
    "armenian" => Some("Script:Armenian")
    "hebrew" => Some("Script:Hebrew")
    "arabic" => Some("Script:Arabic")
    "devanagari" => Some("Script:Devanagari")
    "thai" => Some("Script:Thai")
    "tibetan" => Some("Script:Tibetan")
    "mongolian" => Some("Script:Mongolian")
    "ethiopic" => Some("Script:Ethiopic")
    "georgian" => Some("Script:Georgian")
    "hangul" => Some("Script:Hangul")
    "han" => Some("Script:Han")
    "hiragana" => Some("Script:Hiragana")
    "katakana" => Some("Script:Katakana")
    "bopomofo" => Some("Script:Bopomofo")
    "common" => Some("Script:Common")
    "inherited" => Some("Script:Inherited")
    // Four-letter script codes (ISO 15924), as ECMA-262
    // accepts alongside the long names.
    "latn" => Some("Script:Latin")
    "grek" => Some("Script:Greek")
    "cyrl" => Some("Script:Cyrillic")
    "armn" => Some("Script:Armenian")
    "hebr" => Some("Script:Hebrew")
    "arab" => Some("Script:Arabic")
    "deva" => Some("Script:Devanagari")
    "tibt" => Some("Script:Tibetan")
    "mong" => Some("Script:Mongolian")
    "ethi" => Some("Script:Ethiopic")
    "geor" => Some("Script:Georgian")
    "hang" => Some("Script:Hangul")
    "hani" => Some("Script:Han")
    "hira" => Some("Script:Hiragana")
    "kana" => Some("Script:Katakana")
    "bopo" => Some("Script:Bopomofo")
    "zyyy" => Some("Script:Common")
    "zinh" => Some("Script:Inherited")
    "qaai" => Some("Script:Inherited")
    _ => None
  }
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
    "Script:Latin" => in_unicode_ranges(script_latin_ranges, cp)
    "Script:Greek" => in_unicode_ranges(script_greek_ranges, cp)
    "Script:Cyrillic" => in_unicode_ranges(script_cyrillic_ranges, cp)
    "Script:Armenian" => in_unicode_ranges(script_armenian_ranges, cp)
    "Script:Hebrew" => in_unicode_ranges(script_hebrew_ranges, cp)
    "Script:Arabic" => in_unicode_ranges(script_arabic_ranges, cp)
    "Script:Devanagari" => in_unicode_ranges(script_devanagari_ranges, cp)
    "Script:Thai" => in_unicode_ranges(script_thai_ranges, cp)
    "Script:Tibetan" => in_unicode_ranges(script_tibetan_ranges, cp)
    "Script:Mongolian" => in_unicode_ranges(script_mongolian_ranges, cp)
    "Script:Ethiopic" => in_unicode_ranges(script_ethiopic_ranges, cp)
    "Script:Georgian" => in_unicode_ranges(script_georgian_ranges, cp)
    "Script:Hangul" => in_unicode_ranges(script_hangul_ranges, cp)
    "Script:Han" => in_unicode_ranges(script_han_ranges, cp)
    "Script:Hiragana" => in_unicode_ranges(script_hiragana_ranges, cp)
    "Script:Katakana" => in_unicode_ranges(script_katakana_ranges, cp)
    "Script:Bopomofo" => in_unicode_ranges(script_bopomofo_ranges, cp)
    "Script:Common" => in_unicode_ranges(script_common_ranges, cp)
    "Script:Inherited" => in_unicode_ranges(script_inherited_ranges, cp)
    "ScriptX:Latin" => in_unicode_ranges(scriptx_latin_ranges, cp)
    "ScriptX:Greek" => in_unicode_ranges(scriptx_greek_ranges, cp)
    "ScriptX:Cyrillic" => in_unicode_ranges(scriptx_cyrillic_ranges, cp)
    "ScriptX:Armenian" => in_unicode_ranges(scriptx_armenian_ranges, cp)
    "ScriptX:Hebrew" => in_unicode_ranges(scriptx_hebrew_ranges, cp)
    "ScriptX:Arabic" => in_unicode_ranges(scriptx_arabic_ranges, cp)
    "ScriptX:Devanagari" => in_unicode_ranges(scriptx_devanagari_ranges, cp)
    "ScriptX:Thai" => in_unicode_ranges(scriptx_thai_ranges, cp)
    "ScriptX:Tibetan" => in_unicode_ranges(scriptx_tibetan_ranges, cp)
    "ScriptX:Mongolian" => in_unicode_ranges(scriptx_mongolian_ranges, cp)
    "ScriptX:Ethiopic" => in_unicode_ranges(scriptx_ethiopic_ranges, cp)
    "ScriptX:Georgian" => in_unicode_ranges(scriptx_georgian_ranges, cp)
    "ScriptX:Hangul" => in_unicode_ranges(scriptx_hangul_ranges, cp)
    "ScriptX:Han" => in_unicode_ranges(scriptx_han_ranges, cp)
    "ScriptX:Hiragana" => in_unicode_ranges(scriptx_hiragana_ranges, cp)
    "ScriptX:Katakana" => in_unicode_ranges(scriptx_katakana_ranges, cp)
    "ScriptX:Bopomofo" => in_unicode_ranges(scriptx_bopomofo_ranges, cp)
    "ScriptX:Common" => in_unicode_ranges(scriptx_common_ranges, cp)
    "ScriptX:Inherited" => in_unicode_ranges(scriptx_inherited_ranges, cp)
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
