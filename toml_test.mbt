///|
/// Tests for the TOML v1.0 parser (`toml.mbt`).
///
/// Two layers: focused unit tests for the public API and the
/// tricky corners (dotted keys, duplicate definitions, multiline
/// strings, datetime normalisation), and a conformance layer
/// that runs every embedded toml-test case (`toml_spec_data.mbt`,
/// 208 valid + 494 invalid from `tests/files-toml-1.0.0`) and
/// compares `toml_parse` + `toml_to_json` against the official
/// expected JSON with the official comparison rules (floats
/// compared numerically, datetimes compared after folding
/// separators and filling in missing seconds).
///
/// Run `moon test` to execute. The conformance tests print the
/// per-category pass rate; each category test locks its case
/// count (totals only go up) and a 90% pass floor.

// ---------------------------------------------------------------------
// Conformance helpers
// ---------------------------------------------------------------------

///|
/// Parse a double, returning None instead of raising.
fn parse_double_opt(s : String) -> Double? {
  Some(@string.parse_double(s)) catch {
    _ => None
  }
}

///|
/// Lowercase the ASCII letters of a string.
fn ascii_lower_string(s : String) -> String {
  let out = []
  for c in s.to_array() {
    if c >= 'A' && c <= 'Z' {
      out.push((c.to_int() + 32).to_char().unwrap())
    } else {
      out.push(c)
    }
  }
  String::from_array(out)
}

///|
/// The sign of a float spelling: -1, 0 or 1.
fn float_spelling_sign(s : String) -> Int32 {
  let chars = s.to_array()
  if chars.length() > 0 && chars[0] == '-' {
    -1
  } else if chars.length() > 0 && chars[0] == '+' {
    1
  } else {
    0
  }
}

///|
/// A float spelling without a leading `+` / `-`.
fn strip_float_sign(s : String) -> String {
  let chars = s.to_array()
  if chars.length() > 0 && (chars[0] == '-' || chars[0] == '+') {
    String::from_array(chars[1:])
  } else {
    s
  }
}

///|
/// Compare two float spellings the way toml-test does: `nan`
/// matches `nan` regardless of sign, `inf` matches `inf` with
/// the same sign, everything else compares numerically, so
/// `300` and `3.0e14` are equal.
fn toml_float_equal(a : String, b : String) -> Bool {
  let la = ascii_lower_string(a)
  let lb = ascii_lower_string(b)
  let na = strip_float_sign(la)
  let nb = strip_float_sign(lb)
  if na == "nan" || nb == "nan" {
    return na == "nan" && nb == "nan"
  }
  if na == "inf" || nb == "inf" {
    return na == "inf" &&
      nb == "inf" &&
      float_spelling_sign(la) == float_spelling_sign(lb)
  }
  match (parse_double_opt(la), parse_double_opt(lb)) {
    (Some(x), Some(y)) => x == y
    _ => false
  }
}

///|
/// Normalise a datetime spelling the way toml-test compares
/// them: ` ` / `t` / `z` fold to `T` / `Z`, and a time without
/// seconds gains `:00`.
fn norm_toml_datetime(s : String) -> String {
  let chars = s.to_array()
  let out = []
  for c in chars {
    if c == ' ' {
      out.push('T')
    } else if c == 't' {
      out.push('T')
    } else if c == 'z' {
      out.push('Z')
    } else {
      out.push(c)
    }
  }
  // Strip trailing zeros from a fractional second: ".600" and
  // ".6" are the same instant, and the official JSON spells it
  // ".600" while the input may spell it ".6".
  let mut dot = -1
  let mut i = 0
  while i < out.length() {
    if out[i] == '.' {
      dot = i
    }
    i += 1
  }
  if dot < 0 {
    return String::from_array(out)
  }
  // The fraction is the digit run after the dot; anything after
  // it is an offset (Z, +HH:MM, -HH:MM) or the end of the string.
  let mut frac_end = dot + 1
  while frac_end < out.length() && out[frac_end] >= '0' && out[frac_end] <= '9' {
    frac_end += 1
  }
  let mut end = frac_end
  while end > dot + 1 && out[end - 1] == '0' {
    end -= 1
  }
  if end == dot + 1 {
    end = dot
  }
  let trimmed = []
  let mut k = 0
  while k < end {
    trimmed.push(out[k])
    k += 1
  }
  let mut m = frac_end
  while m < out.length() {
    trimmed.push(out[m])
    m += 1
  }
  String::from_array(trimmed)
}

///|
/// Parse JSON, returning None instead of raising.
fn parse_json_opt(s : String) -> @json.Json? {
  Some(@json.parse(s)) catch {
    _ => None
  }
}

///|
/// Sorted keys of a JSON object.
fn sorted_json_keys(m : Map[String, @json.Json]) -> Array[String] {
  let keys = []
  for k in m.keys() {
    keys.push(k)
  }
  keys.sort()
  keys
}

///|
/// Compare two JSON documents the way toml-test compares parser
/// output with expected output: objects compare by key set
/// (order-free), arrays element-wise, typed values
/// (`{"type", "value"}`) by type and by value with the float /
/// datetime rules above.
fn toml_json_value_equal(got : @json.Json, expected : @json.Json) -> Bool {
  match (got, expected) {
    (@json.Json::Object(g), @json.Json::Object(e)) => {
      let g_typed =
        g.length() == 2 && g.contains("type") && g.contains("value")
      let e_typed =
        e.length() == 2 && e.contains("type") && e.contains("value")
      if g_typed || e_typed {
        if !g_typed || !e_typed {
          return false
        }
        return toml_typed_value_equal(g, e)
      }
      let gkeys = sorted_json_keys(g)
      let ekeys = sorted_json_keys(e)
      if gkeys.length() != ekeys.length() {
        return false
      }
      let mut i = 0
      while i < gkeys.length() {
        if gkeys[i] != ekeys[i] {
          return false
        }
        if !toml_json_value_equal(g[gkeys[i]], e[ekeys[i]]) {
          return false
        }
        i += 1
      }
      true
    }
    (@json.Json::Array(ga), @json.Json::Array(ea)) => {
      if ga.length() != ea.length() {
        return false
      }
      let mut i = 0
      while i < ga.length() {
        if !toml_json_value_equal(ga[i], ea[i]) {
          return false
        }
        i += 1
      }
      true
    }
    _ => false
  }
}

///|
/// The string inside a JSON string value, or None.
fn json_as_string(j : @json.Json) -> String? {
  match j {
    @json.Json::String(s) => Some(s)
    _ => None
  }
}

///|
/// Compare two `{"type", "value"}` JSON values.
fn toml_typed_value_equal(
  g : Map[String, @json.Json],
  e : Map[String, @json.Json],
) -> Bool {
  if json_as_string(g["type"]) is None || json_as_string(g["value"]) is None {
    return false
  }
  if json_as_string(e["type"]) is None || json_as_string(e["value"]) is None {
    return false
  }
  let gt = match json_as_string(g["type"]) {
    Some(s) => s
    None => ""
  }
  let et = match json_as_string(e["type"]) {
    Some(s) => s
    None => ""
  }
  if gt != et {
    return false
  }
  let gv = match json_as_string(g["value"]) {
    Some(s) => s
    None => ""
  }
  let ev = match json_as_string(e["value"]) {
    Some(s) => s
    None => ""
  }
  match gt {
    "float" => toml_float_equal(gv, ev)
    "datetime" | "datetime-local" | "date-local" | "time-local" =>
      norm_toml_datetime(gv) == norm_toml_datetime(ev)
    _ => gv == ev
  }
}

///|
/// Compare `toml_to_json` output with an official expected JSON
/// document.
fn toml_json_equal(got : String, expected : String) -> Bool {
  match (parse_json_opt(got), parse_json_opt(expected)) {
    (Some(g), Some(e)) => toml_json_value_equal(g, e)
    _ => false
  }
}

///|
/// Truncate a string to `n` characters for failure messages.
fn trunc_str(s : String, n : Int32) -> String {
  let chars = s.to_array()
  if chars.length() <= n {
    return s
  }
  String::from_array(chars[:n]) + "..."
}

///|
/// Run the embedded cases whose name starts with `prefix` and
/// whose validity is `valid`. Returns (passed, total, failures)
/// where each failure is a one-line description.
fn run_toml_cases(
  prefix : String,
  valid : Bool,
) -> (Int32, Int32, Array[String]) {
  let mut passed = 0
  let mut total = 0
  let failures = []
  for c in @moonmark.toml_spec_cases() {
    if !c.name.has_prefix(prefix) || c.valid != valid {
      continue
    }
    total += 1
    let result = @moonmark.toml_parse(c.input)
    if valid {
      match result {
        Ok(table) => {
          let got = @moonmark.toml_to_json(@moonmark.TomlValue::Table(table))
          if toml_json_equal(got, c.expected) {
            passed += 1
          } else {
            failures.push(
              c.name +
              ": got " +
              trunc_str(got, 200) +
              ", want " +
              trunc_str(c.expected, 200),
            )
          }
        }
        Err(msg) => failures.push(c.name + ": parse failed: " + msg)
      }
    } else {
      match result {
        Err(_) => passed += 1
        Ok(table) =>
          failures.push(
            c.name +
            ": expected error, parsed as " +
            trunc_str(
              @moonmark.toml_to_json(@moonmark.TomlValue::Table(table)),
              200,
            ),
          )
      }
    }
  }
  (passed, total, failures)
}

///|
/// Run one category, print its pass rate and failures, and return
/// (passed, total). The calling test locks the case count and the
/// 90% pass floor (`assert_*` cannot live in a helper: it raises,
/// and only test bodies may raise here).
fn check_toml_category(prefix : String, valid : Bool) -> (Int32, Int32) {
  let (passed, total, failures) = run_toml_cases(prefix, valid)
  println(
    "toml-test " +
    prefix +
    " valid=" +
    (if valid { "true" } else { "false" }) +
    ": " +
    passed.to_string() +
    "/" +
    total.to_string(),
  )
  for f in failures {
    println("  FAIL " + f)
  }
  (passed, total)
}

// ---------------------------------------------------------------------
// Unit tests: public API and tricky corners
// ---------------------------------------------------------------------

///|
test "toml parse strings" {
  let doc = @moonmark.toml_parse("s = \"hi\"\n").unwrap()
  assert_eq(doc["s"], @moonmark.TomlValue::String("hi"))
  let doc2 = @moonmark.toml_parse("s = 'raw \\n not escape'\n").unwrap()
  assert_eq(doc2["s"], @moonmark.TomlValue::String("raw \\n not escape"))
  let doc3 = @moonmark.toml_parse("s = \"a\\tb\\u00e9\\U0001F600\"\n").unwrap()
  assert_eq(doc3["s"], @moonmark.TomlValue::String("a\tb\u{e9}\u{1F600}"))
}

///|
test "toml parse multiline strings" {
  let doc = @moonmark.toml_parse("s = \"\"\"\nhello\nworld\"\"\"\n").unwrap()
  assert_eq(doc["s"], @moonmark.TomlValue::String("hello\nworld"))
  // Line-ending backslash trims the newline and leading whitespace.
  let doc2 = @moonmark.toml_parse("s = \"\"\"a \\\n    b\"\"\"\n").unwrap()
  assert_eq(doc2["s"], @moonmark.TomlValue::String("a b"))
  // One or two quotes may sit inside, and just before the close.
  let doc3 = @moonmark.toml_parse("s = \"\"\"a \"b\" \"\"c\"\"\"\"\" \n").unwrap()
  assert_eq(doc3["s"], @moonmark.TomlValue::String("a \"b\" \"\"c\"\""))
  let doc4 = @moonmark.toml_parse("s = '''\nraw\ntext'''\n").unwrap()
  assert_eq(doc4["s"], @moonmark.TomlValue::String("raw\ntext"))
}

///|
test "toml parse integers" {
  let doc = @moonmark.toml_parse(
    "a = 42\nb = -17\nc = +99\nd = 0\ne = 0xDEADBEEF\nf = 0o755\ng = 0b1010\nh = 1_000_000\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::Integer(42L))
  assert_eq(doc["b"], @moonmark.TomlValue::Integer(-17L))
  assert_eq(doc["c"], @moonmark.TomlValue::Integer(99L))
  assert_eq(doc["d"], @moonmark.TomlValue::Integer(0L))
  assert_eq(doc["e"], @moonmark.TomlValue::Integer(3735928559L))
  assert_eq(doc["f"], @moonmark.TomlValue::Integer(493L))
  assert_eq(doc["g"], @moonmark.TomlValue::Integer(10L))
  assert_eq(doc["h"], @moonmark.TomlValue::Integer(1000000L))
  let max = @moonmark.toml_parse(
    "a = 9223372036854775807\nb = -9223372036854775808\n",
  ).unwrap()
  assert_eq(max["a"], @moonmark.TomlValue::Integer(9223372036854775807L))
  assert_eq(max["b"], @moonmark.TomlValue::Integer(-9223372036854775808L))
}

///|
test "toml parse floats" {
  let doc = @moonmark.toml_parse(
    "a = 3.14\nb = -0.01\nc = 5e22\nd = 1e6\ne = -2E-2\nf = 6.626e-34\ng = 224_617.445_991_228\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::Float(3.14))
  assert_eq(doc["b"], @moonmark.TomlValue::Float(-0.01))
  assert_eq(doc["c"], @moonmark.TomlValue::Float(5.0e22))
  assert_eq(doc["d"], @moonmark.TomlValue::Float(1.0e6))
  assert_eq(doc["e"], @moonmark.TomlValue::Float(-0.02))
  assert_eq(doc["f"], @moonmark.TomlValue::Float(6.626e-34))
  assert_eq(doc["g"], @moonmark.TomlValue::Float(224617.445991228))
  let special = @moonmark.toml_parse(
    "a = inf\nb = +inf\nc = -inf\nd = nan\ne = +nan\nf = -nan\n",
  ).unwrap()
  match special["a"] {
    @moonmark.TomlValue::Float(v) => assert_true(v == 1.0 / 0.0)
    _ => assert_true(false)
  }
  match special["c"] {
    @moonmark.TomlValue::Float(v) => assert_true(v == -1.0 / 0.0)
    _ => assert_true(false)
  }
  match special["d"] {
    @moonmark.TomlValue::Float(v) => assert_true(v != v)
    _ => assert_true(false)
  }
}

///|
test "toml parse booleans" {
  let doc = @moonmark.toml_parse("a = true\nb = false\n").unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::Boolean(true))
  assert_eq(doc["b"], @moonmark.TomlValue::Boolean(false))
}

///|
test "toml parse datetimes" {
  let doc = @moonmark.toml_parse(
    "a = 1979-05-27T07:32:00Z\n" +
    "b = 1979-05-27 07:32:00.999999-07:00\n" +
    "c = 1979-05-27t07:32:00z\n" +
    "d = 1979-05-27T07:32:00\n" +
    "e = 1979-05-27\n" +
    "f = 07:32:00\n" +
    "g = 1979-05-27 07:32:00\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::Datetime("1979-05-27T07:32:00Z"))
  assert_eq(
    doc["b"],
    @moonmark.TomlValue::Datetime("1979-05-27T07:32:00.999999-07:00"),
  )
  // Lowercase t/z and the space separator are normalised.
  assert_eq(doc["c"], @moonmark.TomlValue::Datetime("1979-05-27T07:32:00Z"))
  assert_eq(doc["d"], @moonmark.TomlValue::Datetime("1979-05-27T07:32:00"))
  assert_eq(doc["e"], @moonmark.TomlValue::Datetime("1979-05-27"))
  assert_eq(doc["f"], @moonmark.TomlValue::Datetime("07:32:00"))
  assert_eq(doc["g"], @moonmark.TomlValue::Datetime("1979-05-27T07:32:00"))
  // In TOML v1.0 seconds are required; a time without seconds is
  // an error (seconds only became optional in TOML 1.1).
  assert_true(@moonmark.toml_parse("h = 07:32\n") is Err(_))
  assert_true(@moonmark.toml_parse("h = 1979-05-27T07:32\n") is Err(_))
}

///|
test "toml parse arrays" {
  let doc = @moonmark.toml_parse(
    "a = [1, 2, 3]\nb = []\nc = [[1, 2], [\"x\"]]\nd = [\n  1, # comment\n  2,\n]\ne = [1, \"two\", 3.0, true]\n",
  ).unwrap()
  assert_eq(
    doc["a"],
    @moonmark.TomlValue::Array([
      @moonmark.TomlValue::Integer(1L),
      @moonmark.TomlValue::Integer(2L),
      @moonmark.TomlValue::Integer(3L),
    ]),
  )
  assert_eq(doc["b"], @moonmark.TomlValue::Array([]))
  assert_eq(
    doc["e"],
    @moonmark.TomlValue::Array([
      @moonmark.TomlValue::Integer(1L),
      @moonmark.TomlValue::String("two"),
      @moonmark.TomlValue::Float(3.0),
      @moonmark.TomlValue::Boolean(true),
    ]),
  )
  match doc["d"] {
    @moonmark.TomlValue::Array(items) => assert_eq(items.length(), 2)
    _ => assert_true(false)
  }
}

///|
test "toml parse inline tables" {
  let doc = @moonmark.toml_parse(
    "a = {}\nb = {x = 1, y = \"two\"}\nc = {a.b.c = 1, a.b.d = 2}\nd = {inner = {deep = [1, 2]}}\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::Table(Map([])))
  match doc["b"] {
    @moonmark.TomlValue::Table(t) => {
      assert_eq(t["x"], @moonmark.TomlValue::Integer(1L))
      assert_eq(t["y"], @moonmark.TomlValue::String("two"))
    }
    _ => assert_true(false)
  }
  match doc["c"] {
    @moonmark.TomlValue::Table(t) =>
      match t["a"] {
        @moonmark.TomlValue::Table(a) =>
          match a["b"] {
            @moonmark.TomlValue::Table(b) => {
              assert_eq(b["c"], @moonmark.TomlValue::Integer(1L))
              assert_eq(b["d"], @moonmark.TomlValue::Integer(2L))
            }
            _ => assert_true(false)
          }
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "toml parse tables and dotted keys" {
  let doc = @moonmark.toml_parse(
    "a.b.c = 1\na.b.d = 2\n[a.e]\nf = 3\n[a.e.g]\nh = 4\n",
  ).unwrap()
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Table(doc)),
    "{\"a\":{\"b\":{\"c\":{\"type\":\"integer\",\"value\":\"1\"},\"d\":{\"type\":\"integer\",\"value\":\"2\"}},\"e\":{\"f\":{\"type\":\"integer\",\"value\":\"3\"},\"g\":{\"h\":{\"type\":\"integer\",\"value\":\"4\"}}}}}",
  )
}

///|
test "toml parse array of tables" {
  let doc = @moonmark.toml_parse(
    "[[a]]\nx = 1\n[[a]]\nx = 2\n[[a.b]]\ny = 3\n[[a]]\nx = 4\n",
  ).unwrap()
  match doc["a"] {
    @moonmark.TomlValue::Array(items) => {
      assert_eq(items.length(), 3)
      match items[0] {
        @moonmark.TomlValue::Table(t) =>
          assert_eq(t["x"], @moonmark.TomlValue::Integer(1L))
        _ => assert_true(false)
      }
      match items[1] {
        @moonmark.TomlValue::Table(t) =>
          match t["b"] {
            @moonmark.TomlValue::Array(bs) => assert_eq(bs.length(), 1)
            _ => assert_true(false)
          }
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
}

///|
test "toml quoted keys" {
  let doc = @moonmark.toml_parse("\"\" = 1\n\"a.b\" = 3\n'c d' = 4\n").unwrap()
  assert_eq(doc[""], @moonmark.TomlValue::Integer(1L))
  assert_eq(doc["a.b"], @moonmark.TomlValue::Integer(3L))
  assert_eq(doc["c d"], @moonmark.TomlValue::Integer(4L))
  let doc2 = @moonmark.toml_parse("a.\"b.c\".d = 1\n").unwrap()
  match doc2["a"] {
    @moonmark.TomlValue::Table(a) =>
      match a["b.c"] {
        @moonmark.TomlValue::Table(b) =>
          assert_eq(b["d"], @moonmark.TomlValue::Integer(1L))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "toml comments and whitespace" {
  let doc = @moonmark.toml_parse(
    "# top comment\n\na=1# trailing\nb = 2 # spaced\n\n# blank line above\n[ t ] # header comment\nc = 3\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::Integer(1L))
  assert_eq(doc["b"], @moonmark.TomlValue::Integer(2L))
  match doc["t"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["c"], @moonmark.TomlValue::Integer(3L))
    _ => assert_true(false)
  }
}

///|
test "toml empty document and only comments" {
  assert_eq(@moonmark.toml_parse("").unwrap(), Map([]))
  assert_eq(@moonmark.toml_parse("\n\n# nothing\n").unwrap(), Map([]))
  assert_eq(@moonmark.toml_parse("   \n\t\n").unwrap(), Map([]))
}

///|
test "toml crlf and bom" {
  let doc = @moonmark.toml_parse("\u{FEFF}a = 1\r\nb = 2\r\n").unwrap()
  // The BOM is stripped; CRLF line endings are normalised.
  assert_eq(doc["a"], @moonmark.TomlValue::Integer(1L))
  assert_eq(doc["b"], @moonmark.TomlValue::Integer(2L))
  // A lone CR inside a string is a control character, rejected.
  assert_true(@moonmark.toml_parse("b = \"x\ry\"\n") is Err(_))
  // A lone CR as a line ending is rejected too.
  assert_true(@moonmark.toml_parse("a = 1\rb = 2\n") is Err(_))
}

///|
test "toml implicit tables can be defined later" {
  let doc = @moonmark.toml_parse("[a.b.c]\nanswer = 42\n\n[a]\nbetter = 43\n").unwrap()
  match doc["a"] {
    @moonmark.TomlValue::Table(a) => {
      assert_eq(a["better"], @moonmark.TomlValue::Integer(43L))
      match a["b"] {
        @moonmark.TomlValue::Table(b) =>
          match b["c"] {
            @moonmark.TomlValue::Table(c) =>
              assert_eq(c["answer"], @moonmark.TomlValue::Integer(42L))
            _ => assert_true(false)
          }
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
}

///|
test "toml dotted keys can add subtables under dotted tables" {
  // [fruit.apple.texture] is valid after apple was dotted-created.
  let doc = @moonmark.toml_parse(
    "[fruit]\napple.color = \"red\"\n\n[fruit.apple.texture]\nsmooth = true\n",
  ).unwrap()
  match doc["fruit"] {
    @moonmark.TomlValue::Table(f) =>
      match f["apple"] {
        @moonmark.TomlValue::Table(a) =>
          match a["texture"] {
            @moonmark.TomlValue::Table(t) =>
              assert_eq(t["smooth"], @moonmark.TomlValue::Boolean(true))
            _ => assert_true(false)
          }
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "toml duplicate key errors" {
  assert_true(@moonmark.toml_parse("a = 1\na = 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("a.b = 1\na.b = 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1\na.b = 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("a.b = 1\na = 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("[a]\nb = 1\n[a]\nc = 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = {b = 1, b = 2}\n") is Err(_))
}

///|
test "toml dotted key cannot redefine header tables" {
  // toml-test invalid/table/append-with-dotted-keys-01.
  assert_true(
    @moonmark.toml_parse("[a.b.c]\nz = 9\n\n[a]\nb.c.t = \"no\"\n") is Err(_),
  )
  // toml-test invalid/table/duplicate-key-04.
  assert_true(
    @moonmark.toml_parse("[fruit]\napple.color = \"red\"\n\n[fruit.apple]\n")
    is Err(_),
  )
  // Dotted keys cannot extend an inline table.
  assert_true(
    @moonmark.toml_parse(
      "[product]\ntype = { name = \"Nail\" }\ntype.edible = false\n",
    )
    is Err(_),
  )
  // A header cannot extend an inline table either.
  assert_true(@moonmark.toml_parse("a = {b = 1}\n[a.c]\nd = 2\n") is Err(_))
  // An array of tables cannot be redefined as a table.
  assert_true(@moonmark.toml_parse("[[a]]\nx = 1\n[a]\ny = 2\n") is Err(_))
  // A table cannot be redefined as an array of tables.
  assert_true(@moonmark.toml_parse("[a]\nx = 1\n[[a]]\ny = 2\n") is Err(_))
}

///|
test "toml invalid scalars are rejected" {
  // Leading zeros.
  assert_true(@moonmark.toml_parse("a = 01\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 01.5\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = -01\n") is Err(_))
  // Bad escapes and unterminated strings.
  assert_true(@moonmark.toml_parse("a = \"bad \\q escape\"\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = \"unterminated\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 'unterminated\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = \"\\uD800\"\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = \"\\u12\"\n") is Err(_))
  // Bad numbers.
  assert_true(@moonmark.toml_parse("a = 1.\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = .5\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1e\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1__2\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = _1\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1_\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 0x\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = +0x1\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 9223372036854775808\n") is Err(_))
  // Bad booleans and keywords.
  assert_true(@moonmark.toml_parse("a = True\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = truex\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = tru\n") is Err(_))
  // Bad datetimes.
  assert_true(@moonmark.toml_parse("a = 1979-13-01\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1979-02-29\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 2000-02-29\n") is Ok(_))
  assert_true(@moonmark.toml_parse("a = 1979-05-27T25:00:00Z\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1979-05-27T07:32:61Z\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 07:32:99\n") is Err(_))
  // Missing value / missing key.
  assert_true(@moonmark.toml_parse("a = \n") is Err(_))
  assert_true(@moonmark.toml_parse("= 1\n") is Err(_))
  assert_true(@moonmark.toml_parse("a b = 1\n") is Err(_))
}

///|
test "toml invalid structure is rejected" {
  // Newlines and trailing commas are not allowed in inline tables.
  assert_true(@moonmark.toml_parse("a = {\nb = 1\n}\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = {b = 1,}\n") is Err(_))
  // Unterminated structures.
  assert_true(@moonmark.toml_parse("a = [1, 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = {b = 1\n") is Err(_))
  assert_true(@moonmark.toml_parse("[a\nb = 1\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = [1 2]\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = [1,,2]\n") is Err(_))
  // Text after a value or header.
  assert_true(@moonmark.toml_parse("a = 1 b = 2\n") is Err(_))
  assert_true(@moonmark.toml_parse("[a] b = 1\n") is Err(_))
  // A table inside a static array cannot be extended.
  assert_true(
    @moonmark.toml_parse("a = [{ b = 1 }]\n[a.c]\nfoo = 1\n") is Err(_),
  )
}

///|
test "toml to json shape" {
  let doc = @moonmark.toml_parse(
    "s = \"hi\"\ni = 42\nf = 3.14\nb = true\nd = 1979-05-27\nt = 07:32:00\nl = 1979-05-27T07:32:00\nz = 1979-05-27T07:32:00Z\narr = [1, \"x\"]\n[tbl]\nk = 1\n",
  ).unwrap()
  // Tables are plain objects with sorted keys; arrays are bare
  // JSON arrays.
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Table(doc)),
    "{\"arr\":[{\"type\":\"integer\",\"value\":\"1\"},{\"type\":\"string\",\"value\":\"x\"}]," +
    "\"b\":{\"type\":\"bool\",\"value\":\"true\"}," +
    "\"d\":{\"type\":\"date-local\",\"value\":\"1979-05-27\"}," +
    "\"f\":{\"type\":\"float\",\"value\":\"3.14\"}," +
    "\"i\":{\"type\":\"integer\",\"value\":\"42\"}," +
    "\"l\":{\"type\":\"datetime-local\",\"value\":\"1979-05-27T07:32:00\"}," +
    "\"s\":{\"type\":\"string\",\"value\":\"hi\"}," +
    "\"t\":{\"type\":\"time-local\",\"value\":\"07:32:00\"}," +
    "\"tbl\":{\"k\":{\"type\":\"integer\",\"value\":\"1\"}}," +
    "\"z\":{\"type\":\"datetime\",\"value\":\"1979-05-27T07:32:00Z\"}}",
  )
}

///|
test "toml to json escapes and float specials" {
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::String("a\"b\\c\nd\te\u{1}f")),
    "{\"type\":\"string\",\"value\":\"a\\\"b\\\\c\\nd\\te\\u0001f\"}",
  )
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Float(1.0 / 0.0)),
    "{\"type\":\"float\",\"value\":\"inf\"}",
  )
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Float(-1.0 / 0.0)),
    "{\"type\":\"float\",\"value\":\"-inf\"}",
  )
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Float(0.0 / 0.0)),
    "{\"type\":\"float\",\"value\":\"nan\"}",
  )
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Float(-0.0)),
    "{\"type\":\"float\",\"value\":\"-0\"}",
  )
  assert_eq(
    @moonmark.toml_to_json(@moonmark.TomlValue::Float(0.0)),
    "{\"type\":\"float\",\"value\":\"0\"}",
  )
}

///|
test "toml error messages carry a position" {
  match @moonmark.toml_parse("a = 1\nb = 01\n") {
    Err(msg) => {
      assert_true(msg.contains("line 2"))
      assert_true(msg.contains("leading zeros"))
    }
    Ok(_) => assert_true(false)
  }
}

///|
test "toml spec example document" {
  // The TOML 1.0 spec's big example, parsed end to end.
  let doc = @moonmark.toml_parse(
    "title = \"TOML Example\"\n\n" +
    "[owner]\n" +
    "name = \"Tom Preston-Werner\"\n" +
    "dob = 1979-05-27T07:32:00-08:00\n\n" +
    "[database]\n" +
    "enabled = true\n" +
    "ports = [ 8000, 8001, 8002 ]\n" +
    "data = [ [\"delta\", \"phi\"], [3.14] ]\n" +
    "temp_targets = { cpu = 79.5, case = 72.0 }\n\n" +
    "[servers]\n\n" +
    "  [servers.alpha]\n" +
    "  ip = \"10.0.0.1\"\n" +
    "  role = \"frontend\"\n\n" +
    "  [servers.beta]\n" +
    "  ip = \"10.0.0.2\"\n" +
    "  role = \"backend\"\n",
  ).unwrap()
  assert_eq(doc["title"], @moonmark.TomlValue::String("TOML Example"))
  match doc["servers"] {
    @moonmark.TomlValue::Table(servers) =>
      match servers["beta"] {
        @moonmark.TomlValue::Table(beta) =>
          assert_eq(beta["ip"], @moonmark.TomlValue::String("10.0.0.2"))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

// ---------------------------------------------------------------------
// Conformance tests: embedded toml-test cases, one test per category
// ---------------------------------------------------------------------

///|
test "toml spec valid string" {
  let (passed, total) = check_toml_category("valid/string/", true)
  assert_eq(total, 23)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid integer" {
  let (passed, total) = check_toml_category("valid/integer/", true)
  assert_eq(total, 6)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid float" {
  let (passed, total) = check_toml_category("valid/float/", true)
  assert_eq(total, 8)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid bool" {
  let (passed, total) = check_toml_category("valid/bool/", true)
  assert_eq(total, 1)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid datetime" {
  let (passed, total) = check_toml_category("valid/datetime/", true)
  assert_eq(total, 9)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid key" {
  let (passed, total) = check_toml_category("valid/key/", true)
  assert_eq(total, 29)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid table" {
  let (passed, total) = check_toml_category("valid/table/", true)
  assert_eq(total, 25)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid array" {
  let (passed, total) = check_toml_category("valid/array/", true)
  assert_eq(total, 21)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid inline-table" {
  let (passed, total) = check_toml_category("valid/inline-table/", true)
  assert_eq(total, 17)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid comment" {
  let (passed, total) = check_toml_category("valid/comment/", true)
  assert_eq(total, 7)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid spec-1.0.0" {
  let (passed, total) = check_toml_category("valid/spec-1.0.0/", true)
  assert_eq(total, 48)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec valid top-level" {
  let prefixes = [
    "valid/empty-", "valid/example", "valid/implicit-", "valid/multibyte", "valid/newline-",
    "valid/spec-example-1",
  ]
  let mut passed = 0
  let mut total = 0
  let failures = []
  for p in prefixes {
    let (pp, tt, ff) = run_toml_cases(p, true)
    passed += pp
    total += tt
    for f in ff {
      failures.push(f)
    }
  }
  println(
    "toml-test valid/top: " + passed.to_string() + "/" + total.to_string(),
  )
  for f in failures {
    println("  FAIL " + f)
  }
  assert_eq(total, 14)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid string" {
  let (passed, total) = check_toml_category("invalid/string/", false)
  assert_eq(total, 72)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid integer" {
  let (passed, total) = check_toml_category("invalid/integer/", false)
  assert_eq(total, 42)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid float" {
  let (passed, total) = check_toml_category("invalid/float/", false)
  assert_eq(total, 49)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid bool" {
  let (passed, total) = check_toml_category("invalid/bool/", false)
  assert_eq(total, 15)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid datetime" {
  let (passed, total) = check_toml_category("invalid/datetime/", false)
  assert_eq(total, 39)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid local-date" {
  let (passed, total) = check_toml_category("invalid/local-date/", false)
  assert_eq(total, 14)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid local-datetime" {
  let (passed, total) = check_toml_category("invalid/local-datetime/", false)
  assert_eq(total, 16)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid local-time" {
  let (passed, total) = check_toml_category("invalid/local-time/", false)
  assert_eq(total, 10)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid key" {
  let (passed, total) = check_toml_category("invalid/key/", false)
  assert_eq(total, 64)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid table" {
  let (passed, total) = check_toml_category("invalid/table/", false)
  assert_eq(total, 68)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid array" {
  let (passed, total) = check_toml_category("invalid/array/", false)
  assert_eq(total, 28)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid inline-table" {
  let (passed, total) = check_toml_category("invalid/inline-table/", false)
  assert_eq(total, 28)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid control" {
  let (passed, total) = check_toml_category("invalid/control/", false)
  assert_eq(total, 36)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec invalid spec-1.0.0" {
  let (passed, total) = check_toml_category("invalid/spec-1.0.0/", false)
  assert_eq(total, 8)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml spec overall totals" {
  let (vp, vt, vfail) = run_toml_cases("valid/", true)
  let (ip, it, ifail) = run_toml_cases("invalid/", false)
  println(
    "toml-test overall valid: " +
    vp.to_string() +
    "/" +
    vt.to_string() +
    ", invalid: " +
    ip.to_string() +
    "/" +
    it.to_string(),
  )
  for f in vfail {
    println("  FAIL " + f)
  }
  for f in ifail {
    println("  FAIL " + f)
  }
  assert_eq(vt, 208)
  assert_eq(it, 489)
  assert_true(vp * 100 >= vt * 90)
  assert_true(ip * 100 >= it * 90)
}
