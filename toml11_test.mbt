///|
/// Tests for TOML v1.1 parsing (`toml_parse_11` /
/// `toml_parse_version(_, TomlVersion::V11)` in `toml.mbt`).
///
/// TOML 1.1 adds, over 1.0: the `\e` and `\xHH` string escapes,
/// optional seconds in times and date-times, and newlines /
/// comments / a trailing comma inside inline tables. `toml_parse`
/// keeps parsing v1.0, so every test here also pins that the
/// 1.1-only forms are rejected in 1.0 mode. The conformance
/// layer at the bottom of this file runs every embedded
/// toml-test 1.1 case (`toml_spec_data_11.mbt`, generated from
/// `tests/files-toml-1.1.0`) against `toml_parse_11`.
///
/// Run `moon test` to execute.

// ---------------------------------------------------------------------
// Unit tests: the 1.1 additions
// ---------------------------------------------------------------------

///|
test "toml 1.1 escape esc" {
  let doc = @moonmark.toml_parse_11("s = \"\\e There is no escape! \\e\"\n").unwrap()
  assert_eq(
    doc["s"],
    @moonmark.TomlValue::String("\u{1B} There is no escape! \u{1B}"),
  )
  // `\e` also works in multi-line basic strings.
  let doc2 = @moonmark.toml_parse_11("s = \"\"\"\n\\e\"\"\"\n").unwrap()
  assert_eq(doc2["s"], @moonmark.TomlValue::String("\u{1B}"))
  // In TOML v1.0 `\e` is an invalid escape.
  assert_true(@moonmark.toml_parse("s = \"\\e\"\n") is Err(_))
  // ... and in literal strings it stays literal in both versions.
  let lit = @moonmark.toml_parse_11("s = '\\e'\n").unwrap()
  assert_eq(lit["s"], @moonmark.TomlValue::String("\\e"))
}

///|
test "toml 1.1 hex escapes" {
  let doc = @moonmark.toml_parse_11(
    "a = \"\\x41\\x42\"\nb = \"\\x00\"\nc = \"\\x7f\"\nd = \"\\xff\"\ne = \"\\x68\\x65\\x6c\\x6c\\x6f\\x0a\"\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::String("AB"))
  assert_eq(doc["b"], @moonmark.TomlValue::String("\u{0}"))
  assert_eq(doc["c"], @moonmark.TomlValue::String("\u{7F}"))
  assert_eq(doc["d"], @moonmark.TomlValue::String("ÿ"))
  assert_eq(doc["e"], @moonmark.TomlValue::String("hello\n"))
  // `\x` works in multi-line basic strings too, and stays literal
  // in literal strings (single- and multi-line).
  let doc2 = @moonmark.toml_parse_11(
    "s = \"\"\"\n\\x53\\xF8\\x72\\x6D\\x69\\x72\\x62\\xE6\\x72\\x65\\x6E\n\"\"\"\n",
  ).unwrap()
  assert_eq(doc2["s"], @moonmark.TomlValue::String("Sørmirbæren\n"))
  let lit = @moonmark.toml_parse_11("s = '\\x20'\nt = '''\n\\x20\n'''\n").unwrap()
  assert_eq(lit["s"], @moonmark.TomlValue::String("\\x20"))
  assert_eq(lit["t"], @moonmark.TomlValue::String("\\x20\n"))
  // In TOML v1.0 `\x` is an invalid escape.
  assert_true(@moonmark.toml_parse("a = \"\\x33\"\n") is Err(_))
}

///|
test "toml 1.1 bad hex escapes are rejected" {
  assert_true(@moonmark.toml_parse_11("a = \"\\x0g\"\n") is Err(_))
  assert_true(@moonmark.toml_parse_11("a = \"\\xG0\"\n") is Err(_))
  assert_true(@moonmark.toml_parse_11("a = \"\\x\"\n") is Err(_))
  assert_true(@moonmark.toml_parse_11("a = \"\\x 50\"\n") is Err(_))
  // One hex digit is not enough ...
  assert_true(@moonmark.toml_parse_11("a = \"\\x4\"\n") is Err(_))
  // ... but `\x` takes exactly two digits, so `\x41` followed
  // by `4` is the escape plus the literal character `4`.
  let two = @moonmark.toml_parse_11("a = \"\\x414\"\n").unwrap()
  assert_eq(two["a"], @moonmark.TomlValue::String("A4"))
}

///|
test "toml 1.1 times without seconds" {
  let doc = @moonmark.toml_parse_11(
    "a = 13:37\n" +
    "b = 1979-05-27 07:32Z\n" +
    "c = 1979-05-27 07:32-07:00\n" +
    "d = 1979-05-27T07:32\n",
  ).unwrap()
  // The stored form gains `:00`, so the JSON output matches
  // toml-test (`13:37` -> `13:37:00`).
  assert_eq(doc["a"], @moonmark.TomlValue::Datetime("13:37:00"))
  assert_eq(doc["b"], @moonmark.TomlValue::Datetime("1979-05-27T07:32:00Z"))
  assert_eq(
    doc["c"],
    @moonmark.TomlValue::Datetime("1979-05-27T07:32:00-07:00"),
  )
  assert_eq(doc["d"], @moonmark.TomlValue::Datetime("1979-05-27T07:32:00"))
  let json = @moonmark.toml_to_json(@moonmark.TomlValue::Table(doc))
  assert_true(
    json.contains("\"a\":{\"type\":\"time-local\",\"value\":\"13:37:00\"}"),
  )
  assert_true(
    json.contains(
      "\"b\":{\"type\":\"datetime\",\"value\":\"1979-05-27T07:32:00Z\"}",
    ),
  )
  assert_true(
    json.contains(
      "\"d\":{\"type\":\"datetime-local\",\"value\":\"1979-05-27T07:32:00\"}",
    ),
  )
  // A fractional second still needs seconds.
  assert_true(@moonmark.toml_parse_11("a = 13:37.5\n") is Err(_))
  assert_true(@moonmark.toml_parse_11("a = 1979-05-27T07:32.5\n") is Err(_))
  // Seconds with a fraction still work, with or without seconds.
  let doc2 = @moonmark.toml_parse_11("a = 13:37:00.5\n").unwrap()
  assert_eq(doc2["a"], @moonmark.TomlValue::Datetime("13:37:00.5"))
  // In TOML v1.0 a time without seconds is an error.
  assert_true(@moonmark.toml_parse("a = 13:37\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = 1979-05-27T07:32\n") is Err(_))
}

///|
test "toml 1.1 inline tables span lines" {
  // The official valid/inline-table/newline.toml case, in full.
  let doc = @moonmark.toml_parse_11(
    "trailing-comma-1 = {\n\tc = 1,\n}\n" +
    "trailing-comma-2 = { c = 1, }\n" +
    "tbl-1 = {\n\thello = \"world\",\n\t1     = 2,\n\tarr   = [1,\n\t         2,\n\t         3,\n\t        ],\n\ttbl = {\n\t\t k = 1,\n\t}\n}\n" +
    "tbl-2 = {\n\tk = \"\"\"\n\tHello\n\t\"\"\"\n}\n" +
    "no-newline-before-brace = {\na = 1,\nb = 2}\n" +
    "no-newline-before-brace-with-comma = {\na = 1,\nb = 2,}\n",
  ).unwrap()
  match doc["trailing-comma-1"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["c"], @moonmark.TomlValue::Integer(1L))
    _ => assert_true(false)
  }
  match doc["tbl-1"] {
    @moonmark.TomlValue::Table(t) => {
      assert_eq(t["hello"], @moonmark.TomlValue::String("world"))
      assert_eq(t["1"], @moonmark.TomlValue::Integer(2L))
      match t["tbl"] {
        @moonmark.TomlValue::Table(inner) =>
          assert_eq(inner["k"], @moonmark.TomlValue::Integer(1L))
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
  match doc["tbl-2"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["k"], @moonmark.TomlValue::String("\tHello\n\t"))
    _ => assert_true(false)
  }
  match doc["no-newline-before-brace"] {
    @moonmark.TomlValue::Table(t) => {
      assert_eq(t["a"], @moonmark.TomlValue::Integer(1L))
      assert_eq(t["b"], @moonmark.TomlValue::Integer(2L))
    }
    _ => assert_true(false)
  }
  // An empty inline table may span lines too.
  let empty = @moonmark.toml_parse_11("a = {\n}\n").unwrap()
  match empty["a"] {
    @moonmark.TomlValue::Table(t) => assert_eq(t.length(), 0)
    _ => assert_true(false)
  }
}

///|
test "toml 1.1 inline tables allow comments" {
  // The official valid/inline-table/newline-comment.toml case.
  let doc = @moonmark.toml_parse_11(
    "trailing-comma-1 = {#comment\n\t# comment\n\tc = 1,#comment\n\t#comment\n}#comment\n" +
    "trailing-comma-2 = { c = 1, }#comment\n",
  ).unwrap()
  match doc["trailing-comma-1"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["c"], @moonmark.TomlValue::Integer(1L))
    _ => assert_true(false)
  }
  match doc["trailing-comma-2"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t["c"], @moonmark.TomlValue::Integer(1L))
    _ => assert_true(false)
  }
}

///|
test "toml 1.1 inline table trailing comma and empty key" {
  // The official valid/key/empty-05.toml case: an empty quoted
  // key plus a trailing comma, in nested inline tables and in
  // arrays of inline tables.
  let doc = @moonmark.toml_parse_11(
    "tbl-1     = {\n\t\"\" = 1,\n}\n" +
    "tbl-2 = {\n\t\"\" = {\n\t\t\"\" = 1,\n\t},\n}\n" +
    "arr-tbl-1 = [\n\t{\n\t\t\"\" = 2,\n\t},\n]\n",
  ).unwrap()
  match doc["tbl-1"] {
    @moonmark.TomlValue::Table(t) =>
      assert_eq(t[""], @moonmark.TomlValue::Integer(1L))
    _ => assert_true(false)
  }
  match doc["tbl-2"] {
    @moonmark.TomlValue::Table(t) =>
      match t[""] {
        @moonmark.TomlValue::Table(inner) =>
          assert_eq(inner[""], @moonmark.TomlValue::Integer(1L))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "toml 1.1 inline table newlines rejected in 1.0" {
  // Newlines and trailing commas are 1.1-only: the same inputs
  // must fail under `toml_parse` (v1.0) and parse under v1.1.
  let newline = "t = {a = 1,\nb = 2}\n"
  assert_true(@moonmark.toml_parse(newline) is Err(_))
  assert_true(@moonmark.toml_parse_11(newline) is Ok(_))
  let trailing = "abc = { abc = 123, }\n"
  assert_true(@moonmark.toml_parse(trailing) is Err(_))
  assert_true(@moonmark.toml_parse_11(trailing) is Ok(_))
  let before_brace = "simple = { a = 1 \n}\n"
  assert_true(@moonmark.toml_parse(before_brace) is Err(_))
  assert_true(@moonmark.toml_parse_11(before_brace) is Ok(_))
  // A missing comma is still an error in both versions.
  assert_true(@moonmark.toml_parse_11("t = {x = 3 y = 4}\n") is Err(_))
  // A double comma is still an error in both versions.
  assert_true(@moonmark.toml_parse_11("t = {x = 3,, y = 4}\n") is Err(_))
  // A leading comma is still an error in both versions.
  assert_true(@moonmark.toml_parse_11("t = {,\n}\n") is Err(_))
}

///|
test "toml 1.1 lone CR in multiline strings is rejected" {
  // toml-test invalid/control/multi-cr and rawmulti-cr: a lone
  // CR (not part of CRLF) is a control character in both
  // versions. (CRLF line endings are normalised on input, so a
  // CRLF inside a multi-line string is fine.)
  assert_true(@moonmark.toml_parse_11("a = \"\"\"null\r\"\"\"\n") is Err(_))
  assert_true(@moonmark.toml_parse_11("a = '''null\r'''\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = \"\"\"null\r\"\"\"\n") is Err(_))
  assert_true(@moonmark.toml_parse("a = '''null\r'''\n") is Err(_))
  let crlf = @moonmark.toml_parse_11("a = \"\"\"x\r\ny\"\"\"\n").unwrap()
  assert_eq(crlf["a"], @moonmark.TomlValue::String("x\ny"))
}

///|
test "toml parse version API" {
  let doc10 = "a = 1\nb = \"x\"\n"
  // `toml_parse` is v1.0 and `toml_parse_11` is v1.1.
  assert_eq(
    @moonmark.toml_parse_version(doc10, @moonmark.TomlVersion::V10),
    @moonmark.toml_parse(doc10),
  )
  assert_eq(
    @moonmark.toml_parse_version(doc10, @moonmark.TomlVersion::V11),
    @moonmark.toml_parse_11(doc10),
  )
  // A 1.1-only document parses under V11 and fails under V10.
  let doc11 = "a = \"\\e\"\nb = 13:37\nc = { d = 1,\n}\n"
  assert_true(
    @moonmark.toml_parse_version(doc11, @moonmark.TomlVersion::V11) is Ok(_),
  )
  assert_true(
    @moonmark.toml_parse_version(doc11, @moonmark.TomlVersion::V10) is Err(_),
  )
}

// ---------------------------------------------------------------------
// Conformance helpers (TOML 1.1)
// ---------------------------------------------------------------------

///|
/// Run the embedded 1.1 cases whose name starts with `prefix`
/// and whose validity is `valid`, parsing with `toml_parse_11`.
/// Returns (passed, total, failures) where each failure is a
/// one-line description.
fn run_toml11_cases(
  prefix : String,
  valid : Bool,
) -> (Int32, Int32, Array[String]) {
  let mut passed = 0
  let mut total = 0
  let failures = []
  for c in @moonmark.toml_spec_cases_11() {
    if !c.name.has_prefix(prefix) || c.valid != valid {
      continue
    }
    total += 1
    let result = @moonmark.toml_parse_11(c.input)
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
/// Run one 1.1 category, print its pass rate and failures, and
/// return (passed, total). The calling test locks the case count
/// and the 90% pass floor (`assert_*` cannot live in a helper:
/// it raises, and only test bodies may raise here).
fn check_toml11_category(prefix : String, valid : Bool) -> (Int32, Int32) {
  let (passed, total, failures) = run_toml11_cases(prefix, valid)
  println(
    "toml-test 1.1 " +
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
// Conformance tests: embedded toml-test 1.1 cases, one test per category
// ---------------------------------------------------------------------

///|
test "toml 1.1 spec valid string" {
  let (passed, total) = check_toml11_category("valid/string/", true)
  assert_eq(total, 25)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid integer" {
  let (passed, total) = check_toml11_category("valid/integer/", true)
  assert_eq(total, 6)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid float" {
  let (passed, total) = check_toml11_category("valid/float/", true)
  assert_eq(total, 8)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid bool" {
  let (passed, total) = check_toml11_category("valid/bool/", true)
  assert_eq(total, 1)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid datetime" {
  let (passed, total) = check_toml11_category("valid/datetime/", true)
  assert_eq(total, 10)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid key" {
  let (passed, total) = check_toml11_category("valid/key/", true)
  assert_eq(total, 30)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid table" {
  let (passed, total) = check_toml11_category("valid/table/", true)
  assert_eq(total, 25)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid array" {
  let (passed, total) = check_toml11_category("valid/array/", true)
  assert_eq(total, 21)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid inline-table" {
  let (passed, total) = check_toml11_category("valid/inline-table/", true)
  assert_eq(total, 19)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid comment" {
  let (passed, total) = check_toml11_category("valid/comment/", true)
  assert_eq(total, 7)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid spec-1.1.0" {
  let (passed, total) = check_toml11_category("valid/spec-1.1.0/", true)
  assert_eq(total, 52)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec valid top-level" {
  let prefixes = [
    "valid/empty-", "valid/example", "valid/implicit-", "valid/multibyte", "valid/newline-",
    "valid/spec-example-1",
  ]
  let mut passed = 0
  let mut total = 0
  let failures = []
  for p in prefixes {
    let (pp, tt, ff) = run_toml11_cases(p, true)
    passed += pp
    total += tt
    for f in ff {
      failures.push(f)
    }
  }
  println(
    "toml-test 1.1 valid/top: " + passed.to_string() + "/" + total.to_string(),
  )
  for f in failures {
    println("  FAIL " + f)
  }
  assert_eq(total, 14)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid string" {
  let (passed, total) = check_toml11_category("invalid/string/", false)
  assert_eq(total, 76)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid integer" {
  let (passed, total) = check_toml11_category("invalid/integer/", false)
  assert_eq(total, 42)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid float" {
  let (passed, total) = check_toml11_category("invalid/float/", false)
  assert_eq(total, 49)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid bool" {
  let (passed, total) = check_toml11_category("invalid/bool/", false)
  assert_eq(total, 15)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid datetime" {
  let (passed, total) = check_toml11_category("invalid/datetime/", false)
  assert_eq(total, 38)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid local-date" {
  let (passed, total) = check_toml11_category("invalid/local-date/", false)
  assert_eq(total, 14)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid local-datetime" {
  let (passed, total) = check_toml11_category("invalid/local-datetime/", false)
  assert_eq(total, 15)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid local-time" {
  let (passed, total) = check_toml11_category("invalid/local-time/", false)
  assert_eq(total, 9)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid key" {
  let (passed, total) = check_toml11_category("invalid/key/", false)
  assert_eq(total, 64)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid table" {
  let (passed, total) = check_toml11_category("invalid/table/", false)
  assert_eq(total, 68)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid array" {
  let (passed, total) = check_toml11_category("invalid/array/", false)
  assert_eq(total, 28)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid inline-table" {
  let (passed, total) = check_toml11_category("invalid/inline-table/", false)
  assert_eq(total, 23)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid control" {
  let (passed, total) = check_toml11_category("invalid/control/", false)
  assert_eq(total, 38)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec invalid spec-1.1.0" {
  let (passed, total) = check_toml11_category("invalid/spec-1.1.0/", false)
  assert_eq(total, 8)
  assert_true(passed * 100 >= total * 90)
}

///|
test "toml 1.1 spec overall totals" {
  let (vp, vt, vfail) = run_toml11_cases("valid/", true)
  let (ip, it, ifail) = run_toml11_cases("invalid/", false)
  println(
    "toml-test 1.1 overall valid: " +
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
  assert_eq(vt, 218)
  assert_eq(it, 487)
  assert_true(vp * 100 >= vt * 90)
  assert_true(ip * 100 >= it * 90)
}

///|
test "toml 1.1 hex escapes in json output" {
  // Control characters from `\x` / `\e` must survive the JSON
  // rendering: the output has to stay valid JSON that parses
  // back to the same values.
  let doc = @moonmark.toml_parse_11("a = \"\\x00\\e\\x41\"\n").unwrap()
  let json = @moonmark.toml_to_json(@moonmark.TomlValue::Table(doc))
  assert_true(json.contains("\\u0000"))
  assert_true(json.contains("\\u001b"))
  assert_true(json.contains("A"))
  // And the JSON parses back to the same string value.
  let back = @moonmark.toml_parse_11("b = \"\\u0000\\u001bA\"\n").unwrap()
  assert_eq(doc["a"], back["b"])
}

///|
test "toml 1.1 inline table with only a comment" {
  // A comment (and newlines) may be the whole content of an
  // inline table in 1.1; in 1.0 the `#` is not whitespace.
  let doc = @moonmark.toml_parse_11("a = { # just a comment\n}\n").unwrap()
  match doc["a"] {
    @moonmark.TomlValue::Table(t) => assert_eq(t.length(), 0)
    _ => assert_true(false)
  }
  assert_true(@moonmark.toml_parse("a = { # just a comment\n}\n") is Err(_))
}

///|
test "toml 1.1 inline tables inside arrays span lines" {
  let doc = @moonmark.toml_parse_11(
    "a = [\n  { x = 1,\n    y = 2 },\n  {\n    x = 3,\n  },\n]\n",
  ).unwrap()
  match doc["a"] {
    @moonmark.TomlValue::Array(items) => {
      assert_eq(items.length(), 2)
      match items[0] {
        @moonmark.TomlValue::Table(t) => {
          assert_eq(t["x"], @moonmark.TomlValue::Integer(1L))
          assert_eq(t["y"], @moonmark.TomlValue::Integer(2L))
        }
        _ => assert_true(false)
      }
      match items[1] {
        @moonmark.TomlValue::Table(t) =>
          assert_eq(t["x"], @moonmark.TomlValue::Integer(3L))
        _ => assert_true(false)
      }
    }
    _ => assert_true(false)
  }
  // The same document is invalid in 1.0 (newlines and trailing
  // commas in inline tables).
  assert_true(
    @moonmark.toml_parse(
      "a = [\n  { x = 1,\n    y = 2 },\n  {\n    x = 3,\n  },\n]\n",
    ) is Err(_),
  )
}

///|
test "toml 1.1 uppercase hex escapes" {
  let doc = @moonmark.toml_parse_11(
    "a = \"\\xFF\\xAB\\x4A\"\nb = \"\\xE9\"\n",
  ).unwrap()
  assert_eq(doc["a"], @moonmark.TomlValue::String("ÿ«J"))
  assert_eq(doc["b"], @moonmark.TomlValue::String("é"))
}

///|
test "toml 1.0 and 1.1 agree on 1.0 documents" {
  // Any document valid under 1.0 must parse identically under
  // 1.1: the version switch only adds syntax, it does not
  // change the meaning of existing syntax.
  let doc = "title = \"moonmark\"\n\n[owner]\nname = \"fan\"\nage = 3\ntags = [\"a\", \"b\"]\npoint = { x = 1, y = 2 }\nwhen = 1979-05-27T07:32:00Z\npi = 3.14\nok = true\n"
  let json10 = @moonmark.toml_to_json(
    @moonmark.TomlValue::Table(@moonmark.toml_parse(doc).unwrap()),
  )
  let json11 = @moonmark.toml_to_json(
    @moonmark.TomlValue::Table(@moonmark.toml_parse_11(doc).unwrap()),
  )
  assert_eq(json10, json11)
}
