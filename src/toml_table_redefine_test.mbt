// an earlier note claimed `[[a]]` elements could not
// redefine a same-named subtable `[b.c]`. Checked against the spec
// (and CPython's tomllib): TOML headers are absolute, so a literal
// `[b.c]` twice is a root-level duplicate and is correctly rejected.
// The spec-accepted shape — `[a.b.c]` under successive `[[a]]`
// elements, each element keeping its own subtable — already works;
// these tests lock that in, in both directions (header/dotted),
// at deeper levels, with quoted keys, under TOML 1.1, and with
// nested arrays of tables.

///|
test "toml_table_redefine  dotted b.c.d in elem0, header [a.b.c] in elem1" {
  assert_true(
    @moonmark.toml_parse("[[a]]\nb.c.d = 1\n\n[[a]]\n[a.b.c]\nx = 2\n") is Ok(_),
  )
}

///|
test "toml_table_redefine  four-level [a.b.c.d] in both elements" {
  assert_true(
    @moonmark.toml_parse("[[a]]\n[a.b.c.d]\nx = 1\n\n[[a]]\n[a.b.c.d]\nx = 2\n")
    is Ok(_),
  )
}

///|
test "toml_table_redefine  [[a.b]] + [a.b.c.d] in both elements" {
  assert_true(
    @moonmark.toml_parse(
      "[[a]]\n[[a.b]]\n[a.b.c.d]\nx = 1\n\n[[a]]\n[[a.b]]\n[a.b.c.d]\nx = 2\n",
    )
    is Ok(_),
  )
}

///|
test "toml_table_redefine  quoted segment [a.\"b\".c] in both elements" {
  assert_true(
    @moonmark.toml_parse(
      "[[a]]\n[a.\"b\".c]\nx = 1\n\n[[a]]\n[a.\"b\".c]\nx = 2\n",
    )
    is Ok(_),
  )
}

///|
test "toml_table_redefine  [a.b.c] in both elements, TOML 1.1" {
  assert_true(
    @moonmark.toml_parse_11("[[a]]\n[a.b.c]\nx = 1\n\n[[a]]\n[a.b.c]\nx = 2\n")
    is Ok(_),
  )
}

///|
test "toml_table_redefine  dotted physical in elem0, header [fruit.physical] in elem1" {
  assert_true(
    @moonmark.toml_parse(
      "[[fruit]]\nphysical.color = \"red\"\n\n[[fruit]]\n[fruit.physical]\ncolor = \"yellow\"\n",
    )
    is Ok(_),
  )
}

///|
test "toml_table_redefine  [b.c] twice is invalid per spec (root-level duplicate)" {
  assert_true(
    @moonmark.toml_parse("[[a]]\n[b.c]\nx = 1\n\n[[a]]\n[b.c]\nx = 2\n")
    is Err(_),
  )
}

///|
test "toml_table_redefine  each [[a]] element keeps its own [a.b.c]" {
  match
    @moonmark.toml_parse("[[a]]\n[a.b.c]\nx = 1\n\n[[a]]\n[a.b.c]\nx = 2\n") {
    Ok(doc) =>
      match doc["a"] {
        @moonmark.TomlValue::Array(arr) => {
          assert_eq(arr.length(), 2)
          match arr[0] {
            @moonmark.TomlValue::Table(e0) =>
              match e0["b"] {
                @moonmark.TomlValue::Table(b0) =>
                  match b0["c"] {
                    @moonmark.TomlValue::Table(c0) =>
                      assert_eq(c0["x"], @moonmark.TomlValue::Integer(1L))
                    _ => assert_true(false)
                  }
                _ => assert_true(false)
              }
            _ => assert_true(false)
          }
          match arr[1] {
            @moonmark.TomlValue::Table(e1) =>
              match e1["b"] {
                @moonmark.TomlValue::Table(b1) =>
                  match b1["c"] {
                    @moonmark.TomlValue::Table(c1) =>
                      assert_eq(c1["x"], @moonmark.TomlValue::Integer(2L))
                    _ => assert_true(false)
                  }
                _ => assert_true(false)
              }
            _ => assert_true(false)
          }
        }
        _ => assert_true(false)
      }
    Err(_) => assert_true(false)
  }
}
