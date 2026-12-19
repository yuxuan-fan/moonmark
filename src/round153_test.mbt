///|
/// Round-153 tests: JSON Schema `$id` resource semantics
/// (Issue #2) and regex backreferences / lookaround
/// (Issue #3). All cases are self-written for this round
/// (no external suite material). Run `moon test`.
fn r153_v(s : String) -> @moonmark.JsonValue {
  @moonmark.json_parse(s).unwrap()
}

///|
fn r153_errors(schema : String, value : String) -> Array[String] {
  @moonmark.json_schema_validate(r153_v(value), r153_v(schema))
}

///|
fn r153_ok(schema : String, value : String) -> Bool {
  r153_errors(schema, value).length() == 0
}

///|
fn r153_has_error(schema : String, value : String, needle : String) -> Bool {
  let errors = r153_errors(schema, value)
  let mut found = false
  for e in errors {
    if e.contains(needle) {
      found = true
    }
  }
  found
}

///|
fn r153_with_registry(
  registrations : Array[(String, String)],
  schema : String,
  value : String,
) -> Array[String] {
  let registry = @moonmark.SchemaRegistry::new()
  for (uri, doc) in registrations {
    ignore(registry.register(uri, doc))
  }
  @moonmark.json_schema_validate_with_options(r153_v(value), r153_v(schema), @moonmark.SchemaOptions::{
    assert_format: false,
    max_ref_depth: 32,
    registry,
  })
}

///|
fn r153_reg_ok(
  registrations : Array[(String, String)],
  schema : String,
  value : String,
) -> Bool {
  r153_with_registry(registrations, schema, value).length() == 0
}

// ---------------------------------------------------------------------
// $id: nested resources and base URI changes
// ---------------------------------------------------------------------

///|
test "r153 $id: nested resource addressed by relative URI" {
  let schema = "{\"$id\": \"https://example.com/schemas/root.json\", \"type\": \"object\", \"properties\": {\"a\": {\"$ref\": \"inner.json\"}}, \"$defs\": {\"nested\": {\"$id\": \"inner.json\", \"type\": \"object\", \"properties\": {\"b\": {\"$ref\": \"#/$defs/x\"}}, \"$defs\": {\"x\": {\"type\": \"string\"}}}}}"
  // The pointer inside the nested resource resolves
  // against the nested resource, not the root.
  assert_true(r153_ok(schema, "{\"a\": {\"b\": \"s\"}}"))
  assert_true(!r153_ok(schema, "{\"a\": {\"b\": 1}}"))
}

///|
test "r153 $id: relative ref from a nested base with dot segments" {
  let registrations = [
    (
      "https://example.com/schemas/folder/sibling.json", "{\"type\": \"integer\"}",
    ),
    ("https://example.com/schemas/common.json", "{\"type\": \"boolean\"}"),
  ]
  let schema = "{\"$id\": \"https://example.com/schemas/root.json\", \"type\": \"object\", \"properties\": {\"a\": {\"$ref\": \"folder/inner.json\"}}, \"$defs\": {\"nested\": {\"$id\": \"folder/inner.json\", \"type\": \"object\", \"properties\": {\"n\": {\"$ref\": \"sibling.json\"}, \"flag\": {\"$ref\": \"../common.json\"}}}}}"
  assert_true(
    r153_reg_ok(registrations, schema, "{\"a\": {\"n\": 3, \"flag\": true}}"),
  )
  assert_true(
    !r153_reg_ok(
      registrations, schema, "{\"a\": {\"n\": \"x\", \"flag\": true}}",
    ),
  )
  assert_true(
    !r153_reg_ok(registrations, schema, "{\"a\": {\"n\": 3, \"flag\": 1}}"),
  )
}

///|
test "r153 $id: relative ref from root finds registered absolute URI" {
  let registrations = [
    ("https://example.com/other.json", "{\"type\": \"string\"}"),
  ]
  let schema = "{\"$id\": \"https://example.com/root.json\", \"properties\": {\"a\": {\"$ref\": \"other.json\"}}}"
  assert_true(r153_reg_ok(registrations, schema, "{\"a\": \"s\"}"))
  assert_true(!r153_reg_ok(registrations, schema, "{\"a\": 1}"))
}

///|
test "r153 $id: registered document found by canonical $id and retrieval URI" {
  let registrations = [
    (
      "https://example.com/old.json", "{\"$id\": \"https://example.com/new.json\", \"type\": \"integer\"}",
    ),
  ]
  assert_true(
    r153_reg_ok(
      registrations, "{\"properties\": {\"a\": {\"$ref\": \"https://example.com/new.json\"}}}",
      "{\"a\": 2}",
    ),
  )
  assert_true(
    r153_reg_ok(
      registrations, "{\"properties\": {\"a\": {\"$ref\": \"https://example.com/old.json\"}}}",
      "{\"a\": 2}",
    ),
  )
  assert_true(
    !r153_reg_ok(
      registrations, "{\"properties\": {\"a\": {\"$ref\": \"https://example.com/new.json\"}}}",
      "{\"a\": \"s\"}",
    ),
  )
}

///|
test "r153 $id: nested resource inside a registered document" {
  let registrations = [
    (
      "https://example.com/bundle.json", "{\"$id\": \"https://example.com/bundle.json\", \"$defs\": {\"part\": {\"$id\": \"part.json\", \"type\": \"string\"}}}",
    ),
  ]
  let schema = "{\"properties\": {\"a\": {\"$ref\": \"https://example.com/part.json\"}}}"
  assert_true(r153_reg_ok(registrations, schema, "{\"a\": \"s\"}"))
  assert_true(!r153_reg_ok(registrations, schema, "{\"a\": 1}"))
}

///|
test "r153 $id: anchor belongs to innermost resource" {
  let schema = "{\"$id\": \"https://example.com/root.json\", \"properties\": {\"a\": {\"$ref\": \"inner.json#thing\"}, \"b\": {\"$ref\": \"#thing\"}}, \"$defs\": {\"outer\": {\"$anchor\": \"thing\", \"type\": \"boolean\"}, \"nested\": {\"$id\": \"inner.json\", \"$defs\": {\"x\": {\"$anchor\": \"thing\", \"type\": \"string\"}}}}}"
  // Same anchor name in both resources: each reference
  // resolves in its own resource.
  assert_true(r153_ok(schema, "{\"a\": \"s\", \"b\": true}"))
  assert_true(!r153_ok(schema, "{\"a\": true, \"b\": true}"))
  assert_true(!r153_ok(schema, "{\"a\": \"s\", \"b\": \"s\"}"))
}

///|
test "r153 $id: anchor in nested resource not visible from outer URI" {
  let schema = "{\"$id\": \"https://example.com/root.json\", \"properties\": {\"a\": {\"$ref\": \"https://example.com/root.json#hidden\"}}, \"$defs\": {\"nested\": {\"$id\": \"inner.json\", \"$defs\": {\"x\": {\"$anchor\": \"hidden\", \"type\": \"string\"}}}}}"
  assert_true(r153_has_error(schema, "{\"a\": \"s\"}", "no $anchor"))
}

///|
test "r153 $id: hash ref inside nested resource is the nested root" {
  let schema = "{\"$id\": \"https://example.com/root.json\", \"properties\": {\"a\": {\"$ref\": \"node.json\"}}, \"$defs\": {\"nested\": {\"$id\": \"node.json\", \"type\": \"object\", \"properties\": {\"v\": {\"type\": \"integer\"}, \"next\": {\"$ref\": \"#\"}}, \"required\": [\"v\"]}}}"
  assert_true(r153_ok(schema, "{\"a\": {\"v\": 1, \"next\": {\"v\": 2}}}"))
  assert_true(!r153_ok(schema, "{\"a\": {\"v\": 1, \"next\": {}}}"))
}

///|
test "r153 $id: pointer into nested resource keeps its base" {
  let registrations = [
    ("https://example.com/folder/sibling.json", "{\"type\": \"integer\"}"),
  ]
  let schema = "{\"$id\": \"https://example.com/root.json\", \"properties\": {\"a\": {\"$ref\": \"#/$defs/nested\"}}, \"$defs\": {\"nested\": {\"$id\": \"folder/inner.json\", \"type\": \"object\", \"properties\": {\"n\": {\"$ref\": \"sibling.json\"}}}}}"
  assert_true(r153_reg_ok(registrations, schema, "{\"a\": {\"n\": 1}}"))
  assert_true(!r153_reg_ok(registrations, schema, "{\"a\": {\"n\": \"s\"}}"))
}

///|
test "r153 $id: duplicate $id for different schemas is an error" {
  let schema = "{\"$defs\": {\"a\": {\"$id\": \"https://example.com/x.json\", \"type\": \"string\"}, \"b\": {\"$id\": \"https://example.com/x.json\", \"type\": \"integer\"}}, \"type\": \"object\"}"
  assert_true(r153_has_error(schema, "{}", "duplicate $id"))
}

///|
test "r153 $id: identical duplicate $id is not an error" {
  let schema = "{\"$defs\": {\"a\": {\"$id\": \"https://example.com/x.json\", \"type\": \"string\"}, \"b\": {\"$id\": \"https://example.com/x.json\", \"type\": \"string\"}}, \"properties\": {\"v\": {\"$ref\": \"https://example.com/x.json\"}}}"
  assert_true(r153_ok(schema, "{\"v\": \"s\"}"))
  assert_true(!r153_ok(schema, "{\"v\": 1}"))
}

///|
test "r153 $id: non-empty fragment in $id is an error, empty is fine" {
  let bad = "{\"$id\": \"https://example.com/root.json#frag\", \"type\": \"string\"}"
  assert_true(
    r153_has_error(bad, "\"s\"", "must not contain a non-empty fragment"),
  )
  let good = "{\"$id\": \"https://example.com/root.json#\", \"type\": \"string\"}"
  assert_true(r153_ok(good, "\"s\""))
}

///|
test "r153 $id: non-string $id is a schema error" {
  assert_true(
    r153_has_error("{\"$id\": 5, \"type\": \"string\"}", "\"s\"", "$id"),
  )
}

///|
test "r153 $id: urn identifier" {
  let schema = "{\"$id\": \"urn:example:root\", \"properties\": {\"a\": {\"$ref\": \"urn:example:part\"}}, \"$defs\": {\"part\": {\"$id\": \"urn:example:part\", \"type\": \"integer\"}}}"
  assert_true(r153_ok(schema, "{\"a\": 1}"))
  assert_true(!r153_ok(schema, "{\"a\": \"s\"}"))
}

///|
test "r153 $id: dynamicRef override across $id resources" {
  let registrations = [
    (
      "https://example.com/tree.json", "{\"$id\": \"https://example.com/tree.json\", \"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"data\": true, \"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}}",
    ),
  ]
  let schema = "{\"$id\": \"https://example.com/strict.json\", \"$ref\": \"tree.json\", \"$defs\": {\"strict\": {\"$dynamicAnchor\": \"node\", \"type\": \"object\", \"properties\": {\"data\": {\"type\": \"string\"}, \"children\": {\"type\": \"array\", \"items\": {\"$dynamicRef\": \"#node\"}}}, \"required\": [\"data\"]}}}"
  assert_true(
    r153_reg_ok(
      registrations, schema, "{\"data\": \"a\", \"children\": [{\"data\": \"b\"}]}",
    ),
  )
  assert_true(
    !r153_reg_ok(
      registrations, schema, "{\"data\": \"a\", \"children\": [{\"data\": 1}]}",
    ),
  )
}

///|
test "r153 $id: unregistered relative ref names resolved URI" {
  let schema = "{\"$id\": \"https://example.com/schemas/root.json\", \"properties\": {\"a\": {\"$ref\": \"missing.json\"}}}"
  assert_true(
    r153_has_error(
      schema, "{\"a\": 1}", "https://example.com/schemas/missing.json",
    ),
  )
}

// ---------------------------------------------------------------------
// Regex backreferences
// ---------------------------------------------------------------------

///|
fn r153_pat(pattern : String, text : String) -> Bool {
  match @moonmark.regex_search(pattern, text) {
    Ok(b) => b
    Err(_) => false
  }
}

///|
fn r153_pat_err(pattern : String) -> Bool {
  match @moonmark.regex_search(pattern, "x") {
    Ok(_) => false
    Err(_) => true
  }
}

///|
test "r153 regex: numbered backreference" {
  assert_true(r153_pat("^(a+)\\1$", "aaaa"))
  assert_true(!r153_pat("^(a+)\\1$", "aaa"))
  assert_true(r153_pat("^(\\w+) \\1$", "moon moon"))
  assert_true(!r153_pat("^(\\w+) \\1$", "moon mark"))
  assert_true(r153_pat("^([ab])\\1+$", "aaa"))
  assert_true(!r153_pat("^([ab])\\1+$", "aba"))
}

///|
test "r153 regex: backreference after alternation paths" {
  assert_true(r153_pat("^(ab|a)\\1$", "abab"))
  assert_true(r153_pat("^(ab|a)\\1$", "aa"))
  assert_true(!r153_pat("^(ab|a)\\1$", "aba"))
  assert_true(r153_pat("^((a)(b))\\2\\3$", "abab"))
  assert_true(!r153_pat("^((a)(b))\\3\\2$", "abab"))
}

///|
test "r153 regex: unmatched group backreference matches empty" {
  assert_true(r153_pat("^(a)?b\\1$", "b"))
  assert_true(r153_pat("^(a)?b\\1$", "aba"))
  assert_true(!r153_pat("^(a)?b\\1$", "ab"))
}

///|
test "r153 regex: named backreference" {
  assert_true(r153_pat("^(?<word>[a-z]+)-\\k<word>$", "abc-abc"))
  assert_true(!r153_pat("^(?<word>[a-z]+)-\\k<word>$", "abc-abd"))
  // Forward reference: the group is defined later and has
  // not participated yet, so the reference matches empty.
  assert_true(r153_pat("^\\k<a>(?<a>x)$", "x"))
  assert_true(!r153_pat("^\\k<a>(?<a>x)$", "xx"))
}

///|
test "r153 regex: undefined backreferences are errors" {
  // Numbered escapes naming no group are legacy octal
  // escapes since round 157, not errors; only a named
  // reference to an undefined group still errors.
  assert_true(r153_pat("^\\1$", "\u{1}"))
  assert_true(r153_pat("^(a)\\2$", "a\u{2}"))
  assert_true(r153_pat_err("^\\k<nope>$"))
  assert_true(r153_pat_err("^(?<a>x)(?<a>y)$"))
  // A bare \k with no '<' is a literal k.
  assert_true(r153_pat("^\\k$", "k"))
}

///|
test "r153 regex: capture in a repeat keeps the last iteration" {
  assert_true(r153_pat("^(a|b)+\\1$", "abb"))
  assert_true(r153_pat("^(a|b)+\\1$", "baa"))
  assert_true(!r153_pat("^(a|b)+\\1$", "aba"))
  assert_true(!r153_pat("^(a|b)+\\1$", "ab"))
}

// ---------------------------------------------------------------------
// Regex lookaround
// ---------------------------------------------------------------------

///|
test "r153 regex: lookahead" {
  assert_true(r153_pat("^a(?=b)bc$", "abc"))
  assert_true(!r153_pat("^a(?=b)ac$", "aac"))
  assert_true(r153_pat("^a(?!b)ac$", "aac"))
  assert_true(!r153_pat("^a(?!b)bc$", "abc"))
  assert_true(r153_pat("^(?=.*\\d)[a-z0-9]+$", "abc1"))
  assert_true(!r153_pat("^(?=.*\\d)[a-z0-9]+$", "abcd"))
  assert_true(r153_pat("^(?!.*\\d)[a-z]+$", "abcd"))
}

///|
test "r153 regex: lookbehind" {
  assert_true(r153_pat("(?<=\\$)\\d+", "price $42"))
  assert_true(!r153_pat("(?<=\\$)\\d+", "price 42"))
  assert_true(r153_pat("(?<!a)b", "cb"))
  assert_true(!r153_pat("^(?<!a)b$", "ab"))
  // Variable-length lookbehind.
  assert_true(r153_pat("(?<=a+)b$", "aaab"))
  assert_true(!r153_pat("(?<=a+)b$", "b"))
  assert_true(r153_pat("(?<=ab|a)b$", "ab"))
}

///|
test "r153 regex: captures inside lookaround" {
  // Positive lookahead captures are retained.
  assert_true(r153_pat("^(?=(a+))\\1$", "aaa"))
  assert_true(r153_pat("^(?=(a+))a\\1$", "aaaa"))
  // Positive lookbehind captures are retained.
  assert_true(r153_pat("(?<=(a))b\\1", "aba"))
  assert_true(!r153_pat("(?<=(a))b\\1", "abc"))
  // A group inside a negative lookahead never
  // participates, so its backreference matches empty.
  assert_true(r153_pat("^(?!a(b))c\\1$", "c"))
}

///|
test "r153 regex: lookaround with quantifiers and nesting" {
  assert_true(r153_pat("^(?:(?=a)ab)+$", "abab"))
  assert_true(r153_pat("^x(?=(?=y)yz)yz$", "xyz"))
  assert_true(!r153_pat("^x(?=(?=y)zz)yz$", "xyz"))
  assert_true(r153_pat("(?<=a)(?=b)bc", "abc"))
}

///|
test "r153 regex: pathological backreference stays bounded" {
  let mut long = ""
  let mut i = 0
  while i < 40 {
    long += "a"
    i += 1
  }
  long += "b"
  // Must return (Err over the step budget, or a definite
  // answer) rather than hang or claim a false match.
  match @moonmark.regex_search("^(a+)+\\1$", long) {
    Ok(b) => assert_true(!b)
    Err(msg) => assert_true(msg.contains("step budget"))
  }
}

///|
test "r153 regex: backreference and lookahead in schema pattern" {
  let schema = "{\"type\": \"string\", \"pattern\": \"^(?<w>[a-z]+)-\\\\k<w>$\"}"
  assert_true(r153_ok(schema, "\"abc-abc\""))
  assert_true(!r153_ok(schema, "\"abc-abd\""))
  let schema2 = "{\"type\": \"string\", \"pattern\": \"^(?=.*\\\\d)[a-z0-9]+$\"}"
  assert_true(r153_ok(schema2, "\"abc1\""))
  assert_true(!r153_ok(schema2, "\"abcd\""))
}
