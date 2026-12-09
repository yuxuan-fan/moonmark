///|
/// Fuzz / malformed-input pressure tests and MB-scale benchmarks
/// for the JSON parser (`json.mbt`) and the JSON <-> TOML
/// conversion (`convert.mbt`).
///
/// Everything here is deterministic: a fixed-seed xorshift PRNG
/// drives the mutations, so a failure reproduces on every run.
/// The property under test is deliberately modest — the parser
/// and the converter must never crash, hang, or become
/// non-deterministic on arbitrary bytes; a valid parse must
/// survive serialise + re-parse with the same value, and a
/// conversion that succeeds must survive a TOML re-parse and a
/// conversion back. Correctness on valid input is already
/// covered by the JSONTestSuite sample and the conversion tests.
///
/// Counts: 2000 mutated JSON inputs (parse determinism +
/// round-trip), 1000 mutated JSON inputs through the TOML
/// converter, 200 generated JSON documents, plus structured
/// deep-nesting and long-input cases and the MB-scale
/// benchmarks (parse + serialise of a ~1.4 MB document).

// ---------------------------------------------------------------------
// Deterministic PRNG (xorshift32, fixed seed)
// ---------------------------------------------------------------------

///|
struct JsonFuzzRng {
  mut state : Int32
}

///|
fn JsonFuzzRng::new(seed : Int32) -> JsonFuzzRng {
  JsonFuzzRng::{ state: if seed == 0 { 12345 } else { seed }, }
}

///|
fn JsonFuzzRng::next(self : JsonFuzzRng) -> Int32 {
  let mut x = self.state
  x = x ^ (x << 13)
  x = x ^ (x >> 17)
  x = x ^ (x << 5)
  self.state = x
  x
}

///|
/// A non-negative number below `n` (`n > 0`).
fn JsonFuzzRng::below(self : JsonFuzzRng, n : Int32) -> Int32 {
  (self.next() & 0x7FFFFFFF) % n
}

// ---------------------------------------------------------------------
// Mutation
// ---------------------------------------------------------------------

///|
/// Characters the mutator inserts/replaces with: JSON
/// punctuation, digits, literal letters, escapes and a few
/// non-ASCII / control chars.
fn json_fuzz_alphabet() -> Array[Char] {
  "{}[]\",:0123456789truefalsn \\/.eE+- \n\t\u{00E9}\u{4E2D}\u{0000}\u{007F}".to_array()
}

///|
/// Mutate `input` once: delete, insert, replace, duplicate a
/// slice, or truncate. `rng` drives every choice, so the same
/// seed reproduces the same input.
fn json_fuzz_mutate(input : String, rng : JsonFuzzRng) -> String {
  let chars = input.to_array()
  if chars.length() == 0 {
    return input
  }
  let op = rng.below(5)
  let alpha = json_fuzz_alphabet()
  match op {
    0 => {
      // Delete one character.
      let at = rng.below(chars.length())
      let out = []
      let mut i = 0
      while i < chars.length() {
        if i != at {
          out.push(chars[i])
        }
        i += 1
      }
      String::from_array(out)
    }
    1 => {
      // Insert one character.
      let at = rng.below(chars.length() + 1)
      let c = alpha[rng.below(alpha.length())]
      let out = []
      let mut i = 0
      while i < chars.length() {
        if i == at {
          out.push(c)
        }
        out.push(chars[i])
        i += 1
      }
      if at == chars.length() {
        out.push(c)
      }
      String::from_array(out)
    }
    2 => {
      // Replace one character.
      let at = rng.below(chars.length())
      let out = chars
      out[at] = alpha[rng.below(alpha.length())]
      String::from_array(out)
    }
    3 => {
      // Duplicate a short slice elsewhere.
      let start = rng.below(chars.length())
      let len = 1 + rng.below(8)
      let mut end = start + len
      if end > chars.length() {
        end = chars.length()
      }
      let at = rng.below(chars.length() + 1)
      let out = []
      let mut i = 0
      while i < chars.length() {
        if i == at {
          let mut j = start
          while j < end {
            out.push(chars[j])
            j += 1
          }
        }
        out.push(chars[i])
        i += 1
      }
      if at == chars.length() {
        let mut j = start
        while j < end {
          out.push(chars[j])
          j += 1
        }
      }
      String::from_array(out)
    }
    _ => {
      // Truncate.
      let at = rng.below(chars.length() + 1)
      String::from_array(chars[0:at])
    }
  }
}

// ---------------------------------------------------------------------
// Seed corpora and generators
// ---------------------------------------------------------------------

///|
fn json_fuzz_seeds() -> Array[String] {
  [
    "{\"title\": \"moonmark\", \"tags\": [\"markdown\", \"toml\", \"json\"], \"version\": 0.13}",
    "[1, 2.5, \"x\", true, null, {\"k\": [1, 2]}]",
    "{\"deep\": {\"deeper\": [1, {\"x\": \"y\"}]}}",
    "\"\\uD83D\\uDE00 \\n \\u0041\"",
    "{\"a\": -0.5e10, \"b\": 9223372036854775807, \"c\": 0.1}",
    "[[[[\"nested\"]]]]",
    "{\"empty\": {}, \"arr\": [], \"s\": \"\"}",
    "123456789",
    "\"lonely\"",
    "true",
  ]
}

///|
/// Build a random but well-formed JSON value as text: random
/// scalars, arrays and objects, depth capped at 3. `null`
/// appears on purpose — it round-trips through JSON itself.
fn json_fuzz_gen_value(rng : JsonFuzzRng, depth : Int32) -> String {
  if depth <= 0 {
    match rng.below(5) {
      0 => "null"
      1 => if rng.below(2) == 0 { "true" } else { "false" }
      2 => rng.below(1000).to_string()
      3 => (rng.below(100).to_string() + ".5")
      _ => "\"v" + rng.below(100).to_string() + "\""
    }
  } else {
    match rng.below(3) {
      0 => {
        // Array.
        let sb = StringBuilder()
        sb.write_string("[")
        let n = rng.below(4)
        let mut i = 0
        while i < n {
          if i > 0 {
            sb.write_string(", ")
          }
          sb.write_string(json_fuzz_gen_value(rng, depth - 1))
          i += 1
        }
        sb.write_string("]")
        sb.to_string()
      }
      1 => {
        // Object.
        let sb = StringBuilder()
        sb.write_string("{")
        let n = rng.below(4)
        let mut i = 0
        while i < n {
          if i > 0 {
            sb.write_string(", ")
          }
          sb.write_string("\"k" + i.to_string() + "\": ")
          sb.write_string(json_fuzz_gen_value(rng, depth - 1))
          i += 1
        }
        sb.write_string("}")
        sb.to_string()
      }
      _ => json_fuzz_gen_value(rng, 0)
    }
  }
}

///|
/// A JSON document of roughly `n` objects (~70 bytes each:
/// an id, a name, a float, a boolean and a two-item tag array).
/// `n = 20000` is ~1.4 MB.
fn large_json_document(n : Int32) -> String {
  let sb = StringBuilder()
  sb.write_string("{\"items\": [")
  let mut i = 0
  while i < n {
    if i > 0 {
      sb.write_string(", ")
    }
    sb.write_string(
      "{\"id\": " +
      i.to_string() +
      ", \"name\": \"item " +
      i.to_string() +
      "\", \"score\": 1.5, \"ok\": true, \"tags\": [\"a\", \"b\"]}",
    )
    i += 1
  }
  sb.write_string("], \"total\": " + n.to_string() + "}")
  sb.to_string()
}

///|
/// Throughput in MB/s for `bytes` processed in `ms`.
fn json_mb_per_sec(bytes : Int, ms : Double) -> Double {
  bytes.to_double() / ms * 1000.0 / 1000000.0
}

///|
/// True when `v` contains a non-finite float anywhere (from a
/// huge exponent such as `1e400`, which the parser spells as
/// `+inf` / `-inf`). Such values cannot round-trip:
/// `json_serialize` spells them `null` and the TOML -> JSON
/// conversion rejects them, both documented behaviour. The fuzz
/// tests check determinism for them instead of equality, and
/// check the TOML -> JSON leg fails with the documented error.
fn json_has_nonfinite(v : @moonmark.JsonValue) -> Bool {
  match v {
    @moonmark.JsonValue::Float(f) =>
      f != f || f == 1.0 / 0.0 || f == -1.0 / 0.0
    @moonmark.JsonValue::Array(items) => {
      for item in items {
        if json_has_nonfinite(item) {
          return true
        }
      }
      false
    }
    @moonmark.JsonValue::Object(table) => {
      for k in table.keys() {
        match table.get(k) {
          Some(item) =>
            if json_has_nonfinite(item) {
              return true
            }
          None => ()
        }
      }
      false
    }
    _ => false
  }
}

// ---------------------------------------------------------------------
// Fuzz tests
// ---------------------------------------------------------------------

///|
test "fuzz json mutations never crash and stay deterministic" {
  let seeds = json_fuzz_seeds()
  let rng = JsonFuzzRng::new(0x5EED)
  let mut i = 0
  let mut ok_count = 0
  let mut err_count = 0
  while i < 2000 {
    let seed = seeds[rng.below(seeds.length())]
    let input = json_fuzz_mutate(seed, rng)
    let first = @moonmark.json_parse(input)
    let second = @moonmark.json_parse(input)
    // Determinism: the same input parses to the same result.
    match (first, second) {
      (Ok(v1), Ok(v2)) => {
        ok_count += 1
        assert_true(@moonmark.json_equal(v1, v2))
        // Serialisation is deterministic too.
        let text = @moonmark.json_serialize(v1)
        assert_eq(text, @moonmark.json_serialize(v1))
        if json_has_nonfinite(v1) {
          // Documented: non-finite floats serialise as `null`,
          // so no re-parse equality is expected for them.
          assert_true(text.contains("null"))
        } else {
          // A valid parse must survive serialise + re-parse.
          match @moonmark.json_parse(text) {
            Ok(v3) => assert_true(@moonmark.json_equal(v1, v3))
            Err(_) => assert_true(false)
          }
        }
      }
      (Err(m1), Err(m2)) => {
        err_count += 1
        assert_true(m1.length() > 0)
        assert_eq(m1, m2)
      }
      _ => assert_true(false)
    }
    i += 1
  }
  println(
    "fuzz: " +
    ok_count.to_string() +
    " valid / " +
    err_count.to_string() +
    " invalid mutated JSON inputs",
  )
}

///|
test "fuzz json mutations convert to toml without crashing" {
  let seeds = json_fuzz_seeds()
  let rng = JsonFuzzRng::new(0xC0FFEE)
  let mut i = 0
  let mut converted = 0
  let mut rejected = 0
  while i < 1000 {
    let seed = seeds[rng.below(seeds.length())]
    let input = json_fuzz_mutate(seed, rng)
    match @moonmark.json_parse(input) {
      Ok(_) =>
        match @moonmark.json_to_toml_text(input) {
          Ok(toml_text) => {
            converted += 1
            // A successful conversion must re-parse as TOML.
            match @moonmark.toml_parse(toml_text) {
              Ok(_) => {
                let original = @moonmark.json_parse(input).unwrap()
                if json_has_nonfinite(original) {
                  // Documented: TOML inf/-inf/nan have no JSON
                  // spelling, so the way back must fail with
                  // that exact error instead of silently
                  // turning the value into `null`.
                  match @moonmark.toml_to_json_text(
                    toml_text,
                    @moonmark.TomlVersion::V10,
                  ) {
                    Err(msg) =>
                      assert_true(msg.contains("no JSON representation"))
                    Ok(_) => assert_true(false)
                  }
                } else {
                  // ... and convert back to the same JSON value.
                  let back = @moonmark.toml_to_json_text(
                    toml_text,
                    @moonmark.TomlVersion::V10,
                  )
                  match back {
                    Ok(json_text) =>
                      match @moonmark.json_parse(json_text) {
                        Ok(v2) =>
                          assert_true(@moonmark.json_equal(original, v2))
                        Err(_) => assert_true(false)
                      }
                    Err(_) => assert_true(false)
                  }
                }
              }
              Err(_) => assert_true(false)
            }
          }
          Err(msg) => {
            // Only the two documented rejections are possible
            // here (null, or a non-object top level): the input
            // already parsed as JSON, so the error must name one
            // of them and must not be empty.
            rejected += 1
            assert_true(msg.length() > 0)
            assert_true(
              msg.contains("null") || msg.contains("object"),
            )
          }
        }
      Err(_) => ()
    }
    i += 1
  }
  println(
    "fuzz: " +
    converted.to_string() +
    " converted / " +
    rejected.to_string() +
    " rejected mutated JSON inputs",
  )
}

///|
test "fuzz generated json documents round-trip" {
  let rng = JsonFuzzRng::new(0x1234ABCD)
  let mut i = 0
  while i < 200 {
    let doc = json_fuzz_gen_value(rng, 3)
    match @moonmark.json_parse(doc) {
      Ok(v) => {
        let text = @moonmark.json_serialize(v)
        match @moonmark.json_parse(text) {
          Ok(v2) => assert_true(@moonmark.json_equal(v, v2))
          Err(_) => assert_true(false)
        }
      }
      Err(_) => assert_true(false)
    }
    i += 1
  }
  println("fuzz: 200 generated JSON documents round-tripped")
}

///|
test "fuzz json deep nesting and long inputs complete" {
  // 500-deep arrays parse (the suite's deepest case); 1001-deep
  // arrays are rejected, not a stack overflow.
  let mut doc500 = ""
  let mut i = 0
  while i < 500 {
    doc500 += "["
    i += 1
  }
  doc500 += "1"
  i = 0
  while i < 500 {
    doc500 += "]"
    i += 1
  }
  match @moonmark.json_parse(doc500) {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
  let mut doc1001 = ""
  i = 0
  while i < 1001 {
    doc1001 += "["
    i += 1
  }
  doc1001 += "1"
  i = 0
  while i < 1001 {
    doc1001 += "]"
    i += 1
  }
  match @moonmark.json_parse(doc1001) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  // 400-deep nested objects.
  let mut obj = "1"
  i = 0
  while i < 400 {
    obj = "{\"k\": " + obj + "}"
    i += 1
  }
  match @moonmark.json_parse(obj) {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
  // 100 KB string value.
  let long_str = StringBuilder()
  long_str.write_string("\"")
  i = 0
  while i < 100000 {
    long_str.write_char('y')
    i += 1
  }
  long_str.write_char('"')
  match @moonmark.json_parse(long_str.to_string()) {
    Ok(@moonmark.JsonValue::String(s)) => assert_eq(s.length(), 100000)
    _ => assert_true(false)
  }
  // 5000-key object.
  let many = StringBuilder()
  many.write_string("{")
  i = 0
  while i < 5000 {
    if i > 0 {
      many.write_string(", ")
    }
    many.write_string("\"k" + i.to_string() + "\": " + i.to_string())
    i += 1
  }
  many.write_string("}")
  match @moonmark.json_parse(many.to_string()) {
    Ok(@moonmark.JsonValue::Object(m)) =>
      assert_eq(m.get("k4999"), Some(@moonmark.JsonValue::Int(4999L)))
    _ => assert_true(false)
  }
  // 10000-element array.
  let big_arr = StringBuilder()
  big_arr.write_string("[")
  i = 0
  while i < 10000 {
    if i > 0 {
      big_arr.write_string(", ")
    }
    big_arr.write_string(i.to_string())
    i += 1
  }
  big_arr.write_string("]")
  match @moonmark.json_parse(big_arr.to_string()) {
    Ok(@moonmark.JsonValue::Array(items)) => assert_eq(items.length(), 10000)
    _ => assert_true(false)
  }
  // 500 unclosed brackets: rejected, and the test itself
  // finishing proves there is no hang.
  let unclosed = StringBuilder()
  i = 0
  while i < 500 {
    unclosed.write_char('[')
    i += 1
  }
  match @moonmark.json_parse(unclosed.to_string()) {
    Err(_) => ()
    Ok(_) => assert_true(false)
  }
  println("fuzz: json deep nesting and long inputs completed")
}

// ---------------------------------------------------------------------
// MB-scale benchmarks
// ---------------------------------------------------------------------

///|
test "bench parse megabyte json document" {
  let doc = large_json_document(20000)
  let bytes = doc.length()
  assert_true(bytes > 1000000)
  let v = @moonmark.json_parse(doc).unwrap()
  match v {
    @moonmark.JsonValue::Object(m) =>
      match m.get("items") {
        Some(@moonmark.JsonValue::Array(items)) => {
          assert_eq(items.length(), 20000)
          match items[19999] {
            @moonmark.JsonValue::Object(last) =>
              assert_eq(last.get("id"), Some(@moonmark.JsonValue::Int(19999L)))
            _ => assert_true(false)
          }
        }
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
  let ms = @moonmark.bench_json_parse_ms(doc, 3)
  println(
    "bench: JSON parse of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 3 parses (" +
    (ms / 3.0).to_string() +
    " ms each, " +
    json_mb_per_sec(bytes, ms / 3.0).to_string() +
    " MB/s)",
  )
}

///|
test "bench serialize megabyte json document" {
  let doc = large_json_document(20000)
  let bytes = doc.length()
  assert_true(bytes > 1000000)
  let v = @moonmark.json_parse(doc).unwrap()
  let ms = @moonmark.bench_json_serialize_ms(v, 3)
  let text = @moonmark.json_serialize(v)
  assert_true(text.contains("\"id\":19999"))
  assert_true(
    @moonmark.json_equal(@moonmark.json_parse(text).unwrap(), v),
  )
  println(
    "bench: JSON serialise of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 3 serialisations (" +
    (ms / 3.0).to_string() +
    " ms each, " +
    json_mb_per_sec(bytes, ms / 3.0).to_string() +
    " MB/s)",
  )
}

///|
test "bench parse hundred-kilobyte json document" {
  let doc = large_json_document(1500)
  let bytes = doc.length()
  assert_true(bytes > 100000)
  let v = @moonmark.json_parse(doc).unwrap()
  match v {
    @moonmark.JsonValue::Object(m) =>
      assert_eq(m.get("total"), Some(@moonmark.JsonValue::Int(1500L)))
    _ => assert_true(false)
  }
  let ms = @moonmark.bench_json_parse_ms(doc, 20)
  println(
    "bench: JSON parse of " +
    bytes.to_string() +
    " bytes took " +
    ms.to_string() +
    " ms for 20 parses (" +
    (ms / 20.0).to_string() +
    " ms each)",
  )
}

///|
test "bench serialize small json document" {
  let doc = "{\"a\": [1, 2.5, \"x\", true, null]}"
  let v = @moonmark.json_parse(doc).unwrap()
  let ms = @moonmark.bench_json_serialize_ms(v, 1000)
  assert_true(ms >= 0.0)
  println(
    "bench: 1000 JSON serialisations of a small document took " +
    ms.to_string() +
    " ms (" +
    (ms / 1000.0).to_string() +
    " ms each)",
  )
}
