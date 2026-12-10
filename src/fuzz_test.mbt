///|
/// Fuzz / malformed-input pressure tests for the Markdown and
/// TOML parsers (`toml_encode.mbt` round-trips the TOML side).
///
/// Everything here is deterministic: a fixed-seed xorshift PRNG
/// drives the mutations, so a failure reproduces on every run
/// and `moon test` either passes or reports the exact failing
/// seed/iteration. The property under test is deliberately
/// modest — parsers must never crash, hang, or become
/// non-deterministic on arbitrary bytes; correctness on valid
/// input is already covered by the spec suites. A hang here
/// would stall `moon test` itself, which is how a loop would
/// show up.
///
/// Counts: 2000 mutated Markdown inputs (each rendered twice,
/// plain + GFM, and checked for determinism), 2000 mutated
/// TOML inputs (parsed under both versions; a successful parse
/// must survive a serialise/re-parse round-trip), 200
/// generated TOML documents, plus structured deep-nesting and
/// long-input cases.

// ---------------------------------------------------------------------
// Deterministic PRNG (xorshift32, fixed seed)
// ---------------------------------------------------------------------

///|
struct FuzzRng {
  mut state : Int32
}

///|
fn FuzzRng::new(seed : Int32) -> FuzzRng {
  FuzzRng::{ state: if seed == 0 { 12345 } else { seed }, }
}

///|
fn FuzzRng::next(self : FuzzRng) -> Int32 {
  let mut x = self.state
  x = x ^ (x << 13)
  x = x ^ (x >> 17)
  x = x ^ (x << 5)
  self.state = x
  x
}

///|
/// A non-negative number below `n` (`n > 0`).
fn FuzzRng::below(self : FuzzRng, n : Int32) -> Int32 {
  (self.next() & 0x7FFFFFFF) % n
}

// ---------------------------------------------------------------------
// Mutation
// ---------------------------------------------------------------------

///|
/// Characters the mutator inserts/replaces with: Markdown and
/// TOML punctuation, quotes, escapes and a few non-ASCII chars.
fn fuzz_alphabet() -> Array[Char] {
  "abcxyz01 \n\t#*`[]()<>\"'\\/=.,:;!?-_|~^$%&+@{} \u{00E9}\u{4E2D}\u{0000}\u{007F}".to_array()
}

///|
/// Mutate `input` once: delete, insert, replace, duplicate a
/// slice, or truncate. `rng` drives every choice, so the same
/// seed reproduces the same input.
fn fuzz_mutate(input : String, rng : FuzzRng) -> String {
  let chars = input.to_array()
  if chars.length() == 0 {
    return input
  }
  let op = rng.below(5)
  let alpha = fuzz_alphabet()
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
// Seed corpora
// ---------------------------------------------------------------------

///|
fn fuzz_markdown_seeds() -> Array[String] {
  [
    "# Title\n\nA *brave* new **world** with [a link](https://example.com) and `code`.\n",
    "- one\n- two\n  - nested\n- three\n\n1. first\n2. second\n", "> quote\n> > nested quote\n\n```moonbit\nlet x = 1\n```\n",
    "| a | b |\n| --- | ---: |\n| 1 | 2 |\n\n[^fn]: a footnote\n\nText[^fn].\n",
    "a [ref][r] and ![img](pic.png \"title\")\n\n[r]: https://example.com \"ref\"\n",
    "Setext\n======\n\n---\n\n<div class=\"x\">\nraw html\n</div>\n", "~~strike~~ and $x^2$ and H~2~O\n\nTerm\n: definition\n",
    "a\\*b \\[not a link\\] \\`not code\\`\n\n&#42; entity &amp; amp\n",
  ]
}

///|
fn fuzz_toml_seeds() -> Array[String] {
  [
    "title = \"moonmark\"\nversion = 1\nratio = 3.14\nenabled = true\n", "[owner]\nname = \"fan\"\n[owner.contact]\nemail = \"fan@example.com\"\n",
    "ports = [8000, 8001, 8002]\npoint = { x = 1, y = 2 }\nwhen = 1979-05-27T07:32:00Z\n",
    "[[products]]\nname = \"Hammer\"\nsku = 738594937\n\n[[products]]\nname = \"Nail\"\nsku = 738594938\n",
    "a.b.c = 1\na.b.d = [true, false]\n\"quoted key\" = 'literal'\n", "multi = \"\"\"\nline one\nline two\n\"\"\"\narr = [\n  1,\n  2,\n]\n",
    "hex = 0xDEADBEEF\noct = 0o755\nbin = 0b1010\ninf = inf\nnan = nan\n", "date = 1979-05-27\ntime = 07:32:00.999\nlocal = 1979-05-27T07:32:00\n",
  ]
}

// ---------------------------------------------------------------------
// Fuzz tests
// ---------------------------------------------------------------------

///|
test "fuzz markdown mutations never crash and stay deterministic" {
  let seeds = fuzz_markdown_seeds()
  let rng = FuzzRng::new(0xC0FFEE)
  let mut i = 0
  let mut rendered = 0
  while i < 2000 {
    let seed = seeds[rng.below(seeds.length())]
    let input = fuzz_mutate(seed, rng)
    let html = @moonmark.render(input)
    let html2 = @moonmark.render(input)
    assert_eq(html, html2)
    let gfm = @moonmark.render_gfm(input)
    assert_eq(gfm, @moonmark.render_gfm(input))
    // Rendering must not explode: output stays within a sane
    // multiple of the input size (no exponential blow-up).
    assert_true(html.length() < input.length() * 20 + 1000)
    assert_true(gfm.length() < input.length() * 20 + 1000)
    rendered += 1
    i += 1
  }
  println("fuzz: rendered " + rendered.to_string() + " mutated Markdown inputs")
}

///|
test "fuzz toml mutations never crash and round-trip when valid" {
  let seeds = fuzz_toml_seeds()
  let rng = FuzzRng::new(0xBADC0DE)
  let mut i = 0
  let mut valid = 0
  let mut invalid = 0
  while i < 2000 {
    let seed = seeds[rng.below(seeds.length())]
    let input = fuzz_mutate(seed, rng)
    // Both versions must agree that the input is either valid
    // or invalid only in the 1.1-direction: v1.0 valid implies
    // v1.1 valid (1.1 is a superset for parsing).
    let v10 = @moonmark.toml_parse(input)
    let v11 = @moonmark.toml_parse_11(input)
    match v10 {
      Ok(table10) => {
        valid += 1
        match v11 {
          Ok(_) => ()
          Err(_) => {
            println("fuzz: v1.0 accepted but v1.1 rejected: " + input)
            assert_true(false)
          }
        }
        // A valid parse must survive serialise + re-parse.
        let text = @moonmark.toml_serialize(table10)
        match @moonmark.toml_parse(text) {
          Ok(table2) =>
            assert_eq(
              @moonmark.toml_table_to_json(table10),
              @moonmark.toml_table_to_json(table2),
            )
          Err(msg) => {
            println(
              "fuzz: serialised TOML did not re-parse: " + msg + " / " + text,
            )
            assert_true(false)
          }
        }
      }
      Err(_) => invalid += 1
    }
    i += 1
  }
  println(
    "fuzz: " +
    valid.to_string() +
    " valid / " +
    invalid.to_string() +
    " invalid mutated TOML inputs",
  )
}

///|
/// Build a random but well-formed TOML document: random keys,
/// scalars, nested tables and arrays, depth capped at 3.
fn fuzz_gen_toml_doc(rng : FuzzRng) -> String {
  let keys = ["alpha", "beta", "gamma", "delta", "count", "name"]
  let sb = StringBuilder()
  let mut n = 0
  let tables = rng.below(3)
  while n < 3 + rng.below(4) {
    let key = keys[rng.below(keys.length())] + n.to_string()
    match rng.below(6) {
      0 => sb.write_string(key + " = " + rng.below(1000).to_string() + "\n")
      1 =>
        sb.write_string(
          key + " = \"" + "v" + rng.below(100).to_string() + "\"\n",
        )
      2 =>
        sb.write_string(
          key +
          " = " +
          (if rng.below(2) == 0 { "true" } else { "false" }) +
          "\n",
        )
      3 =>
        sb.write_string(
          key +
          " = [" +
          rng.below(10).to_string() +
          ", " +
          rng.below(10).to_string() +
          "]\n",
        )
      4 =>
        sb.write_string(
          key + " = " + (rng.below(100).to_string() + ".5") + "\n",
        )
      _ => sb.write_string(key + " = 1979-05-27\n")
    }
    n += 1
  }
  let mut t = 0
  while t < tables {
    sb.write_string("[table" + t.to_string() + "]\n")
    sb.write_string("x = " + rng.below(100).to_string() + "\n")
    sb.write_string("s = \"t" + rng.below(100).to_string() + "\"\n")
    t += 1
  }
  sb.to_string()
}

///|
test "fuzz generated toml documents round-trip" {
  let rng = FuzzRng::new(0x12345678)
  let mut i = 0
  while i < 200 {
    let doc = fuzz_gen_toml_doc(rng)
    match @moonmark.toml_parse(doc) {
      Ok(table) => {
        let text = @moonmark.toml_serialize(table)
        match @moonmark.toml_parse(text) {
          Ok(table2) =>
            assert_eq(
              @moonmark.toml_table_to_json(table),
              @moonmark.toml_table_to_json(table2),
            )
          Err(_) => assert_true(false)
        }
      }
      Err(_) => assert_true(false)
    }
    i += 1
  }
  println("fuzz: 200 generated TOML documents round-tripped")
}

///|
test "fuzz deep nesting and long inputs complete" {
  // 200 levels of block quotes.
  let mut md = "deep\n"
  let mut level = 0
  while level < 200 {
    md = "> " + md
    level += 1
  }
  assert_true(@moonmark.render(md).contains("deep"))
  // 100 levels of nested lists.
  let sb = StringBuilder()
  level = 0
  while level < 100 {
    let mut s = 0
    while s < level {
      sb.write_string("  ")
      s += 1
    }
    sb.write_string("- item " + level.to_string() + "\n")
    level += 1
  }
  assert_true(@moonmark.render(sb.to_string()).contains("item 99"))
  // 500 unclosed emphasis markers: no quadratic blow-up.
  let stars = StringBuilder()
  let mut i = 0
  while i < 500 {
    stars.write_string("*a")
    i += 1
  }
  let html = @moonmark.render(stars.to_string())
  assert_true(html.length() > 0)
  // 100 KB of plain text in one paragraph.
  let big = StringBuilder()
  i = 0
  while i < 100000 {
    big.write_char('x')
    i += 1
  }
  assert_true(@moonmark.render(big.to_string()).contains("xxx"))
  // TOML: 50 levels of dotted keys, 50-deep nested arrays,
  // 100 KB string value, 5000 keys.
  let dotted = StringBuilder()
  let mut d = 0
  while d < 50 {
    dotted.write_string("k" + d.to_string() + ".")
    d += 1
  }
  dotted.write_string("leaf = 1\n")
  match @moonmark.toml_parse(dotted.to_string()) {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
  let nested_arr = StringBuilder()
  nested_arr.write_string("a = ")
  i = 0
  while i < 50 {
    nested_arr.write_char('[')
    i += 1
  }
  nested_arr.write_string("1")
  i = 0
  while i < 50 {
    nested_arr.write_char(']')
    i += 1
  }
  nested_arr.write_string("\n")
  match @moonmark.toml_parse(nested_arr.to_string()) {
    Ok(_) => ()
    Err(_) => assert_true(false)
  }
  let long_str = StringBuilder()
  long_str.write_string("s = \"")
  i = 0
  while i < 100000 {
    long_str.write_char('y')
    i += 1
  }
  long_str.write_string("\"\n")
  match @moonmark.toml_parse(long_str.to_string()) {
    Ok(t) =>
      match t["s"] {
        @moonmark.TomlValue::String(s) => assert_eq(s.length(), 100000)
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
  let many = StringBuilder()
  i = 0
  while i < 5000 {
    many.write_string("k" + i.to_string() + " = " + i.to_string() + "\n")
    i += 1
  }
  match @moonmark.toml_parse(many.to_string()) {
    Ok(t) => assert_eq(t["k4999"], @moonmark.TomlValue::Integer(4999L))
    Err(_) => assert_true(false)
  }
  println("fuzz: deep nesting and long inputs completed")
}
