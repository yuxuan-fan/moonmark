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
/// - quantifiers `*` `+` `?` `{n}` `{n,}` `{n,m}`, with an
///   optional lazy `?` suffix (treated as greedy — for a
///   search/existence match the result is the same)
///
/// Not yet implemented on the way to full ECMA-262
/// compatibility (a pattern using them is an error, not a
/// silent mis-match): backreferences (`\1`, `\k<name>`),
/// lookaround (`(?=...)`, `(?!...)`, `(?<=...)`,
/// `(?<!...)`), and Unicode property escapes (`\p{...}`).
/// `regex_search` returns `Err` for those, and for malformed
/// patterns (an unclosed `(` or `[`, a trailing `\`, an
/// invalid `{n,m}`).
///
/// Matching is by backtracking, but each node returns the
/// SET of all possible end positions instead of a single
/// one, so quantifiers are handled by set iteration rather
/// than by recursive trial-and-error: an empty match never
/// expands forever (a repetition that adds no new end
/// position is a fixed point and stops), and a step budget
/// (100000 node visits) stops pathological patterns — over
/// budget the search returns `Err`, never a false no-match.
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
    Ok(root) => {
      let matcher = RegexMatcher::new(text)
      let chars = text.to_array()
      let mut start = 0
      while start <= chars.length() {
        let ends = matcher.match_node(root, start)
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
}

///|
fn RegexParser::new(pattern : String) -> RegexParser {
  RegexParser::{ chars: pattern.to_array(), pos: 0, last_kind: 'd', }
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
/// Parse a whole pattern and require the input to be fully
/// consumed (a stray `)` is an error, not ignored input).
fn parse_regex(pattern : String) -> Result[RegexNode, String] {
  let parser = RegexParser::new(pattern)
  try {
    let node = parser.parse_alt()
    if !parser.eof() {
      parser.fail("unexpected ')' in pattern")
    }
    Ok(node)
  } catch {
    Failure(msg) => Err(msg)
    err => Err(err.to_string())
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
/// Parse a group: `(...)`, `(?:...)`, or a named group
/// `(?<name>...)` (the name is validated and then treated
/// like a plain group — this engine reports only whether a
/// match exists, so captures are not exposed). Anything
/// else starting with `(?` (lookaround) is an error.
fn RegexParser::parse_group(self : RegexParser) -> RegexNode raise {
  // Consume '('.
  self.pos += 1
  if self.peek() == Some('?') {
    if self.pos + 1 < self.chars.length() && self.chars[self.pos + 1] == ':' {
      self.pos += 2
    } else if self.pos + 1 < self.chars.length() &&
      self.chars[self.pos + 1] == '<' &&
      self.pos + 2 < self.chars.length() &&
      self.chars[self.pos + 2] != '=' &&
      self.chars[self.pos + 2] != '!' {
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
      self.pos += 1 // consume '>'
    } else {
      self.fail(
        "unsupported group in pattern: only (...), (?:...) and (?<name>...) are supported",
      )
    }
  }
  let inner = self.parse_alt()
  match self.peek() {
    Some(')') => {
      self.pos += 1
      inner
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
      None => items.push(ClassItem::Kind(self.class_kind_char()))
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
    '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9' =>
      self.fail("backreferences are not supported in patterns")
    'p' | 'P' =>
      self.fail("unicode property escapes are not supported in patterns")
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
/// All end positions reachable by matching `node` at
/// `pos` (empty when it cannot match here). Each call
/// counts against the step budget; over budget the result
/// is empty, which makes the whole search report no match
/// instead of looping forever.
fn RegexMatcher::match_node(
  self : RegexMatcher,
  node : RegexNode,
  pos : Int32,
) -> Array[Int32] {
  self.steps += 1
  if self.steps > regex_step_budget {
    return []
  }
  match node {
    RegexNode::Empty => [pos]
    RegexNode::Literal(c) =>
      if pos < self.text.length() && self.text[pos] == c {
        [pos + 1]
      } else {
        []
      }
    RegexNode::Any =>
      if pos < self.text.length() &&
        self.text[pos] != '\n' &&
        self.text[pos] != '\r' {
        [pos + 1]
      } else {
        []
      }
    RegexNode::Class(negated, items) =>
      if pos < self.text.length() &&
        class_matches(items, self.text[pos]) != negated {
        [pos + 1]
      } else {
        []
      }
    RegexNode::Start => if pos == 0 { [pos] } else { [] }
    RegexNode::End => if pos == self.text.length() { [pos] } else { [] }
    RegexNode::WordBoundary(want) =>
      if is_word_boundary(self.text, pos) == want {
        [pos]
      } else {
        []
      }
    RegexNode::Seq(parts) => {
      let mut current = [pos]
      for part in parts {
        let next = []
        for p in current {
          for e in self.match_node(part, p) {
            push_unique(next, e)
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
        for e in self.match_node(b, pos) {
          push_unique(out, e)
        }
      }
      out
    }
    RegexNode::Repeat(inner, min, max) =>
      self.match_repeat(inner, min, max, pos)
  }
}

///|
/// All end positions reachable by repeating `inner`
/// between `min` and `max` times (`max == -1` unbounded),
/// starting at `pos`. Repetitions are computed set by
/// set: a repetition that adds no new end position is a
/// fixed point, so an empty-matching inner node can never
/// make this loop forever.
fn RegexMatcher::match_repeat(
  self : RegexMatcher,
  inner : RegexNode,
  min : Int32,
  max : Int32,
  pos : Int32,
) -> Array[Int32] {
  let results = []
  let mut current = [pos]
  let mut k = 0
  while true {
    if k >= min {
      for p in current {
        push_unique(results, p)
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
    for p in current {
      for e in self.match_node(inner, p) {
        push_unique(next, e)
      }
    }
    if next.length() == 0 {
      break
    }
    if sets_equal(next, current) {
      // Fixed point: further repetitions reach the same
      // positions, which are already (or now) collected.
      if k + 1 >= min {
        for p in next {
          push_unique(results, p)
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
/// Push `v` onto `arr` unless it is already there.
fn push_unique(arr : Array[Int32], v : Int32) -> Unit {
  for x in arr {
    if x == v {
      return
    }
  }
  arr.push(v)
}

///|
/// True when two position sets hold the same positions.
fn sets_equal(a : Array[Int32], b : Array[Int32]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for x in a {
    let mut found = false
    for y in b {
      if x == y {
        found = true
      }
    }
    if !found {
      return false
    }
  }
  true
}
