///|
/// Round-154 tests: config converter (YAML/TOML/JSON convert
/// + validate as a real application). All cases are
/// self-written for this round (no external suite material).
/// Run `moon test`.

///|
test "config: detect format from shape" {
  assert_eq(
    @moonmark.detect_config_format("{\"a\": 1}"),
    @moonmark.ConfigFormat::Json,
  )
  assert_eq(
    @moonmark.detect_config_format("[1, 2]"),
    @moonmark.ConfigFormat::Json,
  )
  assert_eq(
    @moonmark.detect_config_format("title = \"x\"\n"),
    @moonmark.ConfigFormat::Toml,
  )
  assert_eq(
    @moonmark.detect_config_format("[server]\nport = 8080\n"),
    @moonmark.ConfigFormat::Toml,
  )
  assert_eq(
    @moonmark.detect_config_format("# comment\na: 1\n"),
    @moonmark.ConfigFormat::Yaml,
  )
  assert_eq(
    @moonmark.detect_config_format("- a\n- b\n"),
    @moonmark.ConfigFormat::Yaml,
  )
  // Flow YAML that is not valid JSON falls through to YAML.
  assert_eq(
    @moonmark.detect_config_format("{a: 1}"),
    @moonmark.ConfigFormat::Yaml,
  )
  // A YAML value containing `=` is not a TOML assignment.
  assert_eq(
    @moonmark.detect_config_format("expr: a = b\n"),
    @moonmark.ConfigFormat::Yaml,
  )
  assert_eq(@moonmark.detect_config_format(""), @moonmark.ConfigFormat::Yaml)
}

///|
test "config: yaml serialise round-trips through yaml_parse" {
  let doc = "title: moonmark\n" +
    "version: 14\n" +
    "ratio: 1.5\n" +
    "debug: true\n" +
    "nothing: null\n" +
    "tags:\n  - markdown\n  - yaml\n" +
    "owner:\n  name: fan\n  admin: true\n" +
    "empty_list: []\n" +
    "empty_map: {}\n"
  let value = @moonmark.yaml_parse(doc).unwrap()
  let text = @moonmark.yaml_serialize(value)
  assert_eq(@moonmark.yaml_parse(text).unwrap(), value)
  assert_true(text.contains("title: moonmark\n"))
  assert_true(text.contains("  - markdown\n"))
}

///|
test "config: yaml serialise quotes strings that would change type" {
  let value = @moonmark.json_parse(
    "{\"a\": \"true\", \"b\": \"123\", \"c\": \"null\", \"d\": \"x: y\", " +
    "\"e\": \"\", \"f\": \"#tag\", \"g\": \"plain\", \"h\": \"1.5\"}",
  ).unwrap()
  let text = @moonmark.yaml_serialize(value)
  assert_eq(@moonmark.yaml_parse(text).unwrap(), value)
  assert_true(text.contains("a: \"true\"\n"))
  assert_true(text.contains("g: plain\n"))
}

///|
test "config: yaml serialise nested sequences of mappings" {
  let value = @moonmark.json_parse(
    "{\"servers\": [{\"host\": \"a\", \"port\": 1}, {\"host\": \"b\"}]}",
  ).unwrap()
  let text = @moonmark.yaml_serialize(value)
  assert_eq(@moonmark.yaml_parse(text).unwrap(), value)
}

///|
test "config: json pretty print" {
  let value = @moonmark.json_parse("{\"b\":[1,{}],\"a\":{}}").unwrap()
  assert_eq(
    @moonmark.json_serialize_pretty(value),
    "{\n  \"a\": {},\n  \"b\": [\n    1,\n    {}\n  ]\n}",
  )
}

///|
test "config: convert every direction" {
  let yaml = "title: moonmark\nowner:\n  name: fan\n"
  match @moonmark.config_convert(yaml, "auto", "toml") {
    Ok((from, text)) => {
      assert_eq(from, @moonmark.ConfigFormat::Yaml)
      assert_true(text.contains("title = \"moonmark\""))
      assert_true(text.contains("[owner]"))
    }
    Err(_) => assert_true(false)
  }
  match @moonmark.config_convert(yaml, "yaml", "json") {
    Ok((_, text)) =>
      assert_eq(
        text,
        "{\n  \"owner\": {\n    \"name\": \"fan\"\n  },\n" +
        "  \"title\": \"moonmark\"\n}\n",
      )
    Err(_) => assert_true(false)
  }
  match @moonmark.config_convert("{\"a\": [1, 2]}", "auto", "yaml") {
    Ok((from, text)) => {
      assert_eq(from, @moonmark.ConfigFormat::Json)
      assert_eq(text, "a:\n  - 1\n  - 2\n")
    }
    Err(_) => assert_true(false)
  }
  match @moonmark.config_convert("a = 1\n", "auto", "yaml") {
    Ok((from, text)) => {
      assert_eq(from, @moonmark.ConfigFormat::Toml)
      assert_eq(text, "a: 1\n")
    }
    Err(_) => assert_true(false)
  }
  // Same-format conversion normalises.
  match @moonmark.config_convert("b: 2\na: 1\n", "yaml", "yaml") {
    Ok((_, text)) => assert_eq(text, "a: 1\nb: 2\n")
    Err(_) => assert_true(false)
  }
}

///|
test "config: convert errors name the problem" {
  // null has no TOML spelling; the key path is named.
  match @moonmark.config_convert("a:\n  b: null\n", "yaml", "toml") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("a.b"))
  }
  // Top-level array cannot become TOML.
  match @moonmark.config_convert("- 1\n- 2\n", "yaml", "toml") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("object"))
  }
  // Syntax error keeps the parser position.
  match @moonmark.config_convert("{\"a\": }", "json", "yaml") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.length() > 0)
  }
  // Unknown format names are errors, not guesses.
  match @moonmark.config_convert("a: 1\n", "ini", "json") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("ini"))
  }
  // Non-finite YAML float cannot become JSON.
  match @moonmark.config_convert("x: .inf\n", "yaml", "json") {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.contains("x"))
  }
}

///|
test "config: validate syntax and schema" {
  match @moonmark.config_validate("a: 1\n", "auto", None) {
    Ok((from, errors)) => {
      assert_eq(from, @moonmark.ConfigFormat::Yaml)
      assert_eq(errors.length(), 0)
    }
    Err(_) => assert_true(false)
  }
  let schema = "{\"type\": \"object\", \"required\": [\"port\"], " +
    "\"properties\": {\"port\": {\"type\": \"integer\", " +
    "\"minimum\": 1, \"maximum\": 65535}}}"
  match @moonmark.config_validate("port = 8080\n", "auto", Some(schema)) {
    Ok((from, errors)) => {
      assert_eq(from, @moonmark.ConfigFormat::Toml)
      assert_eq(errors.length(), 0)
    }
    Err(_) => assert_true(false)
  }
  match @moonmark.config_validate("port: 70000\n", "yaml", Some(schema)) {
    Ok((_, errors)) => assert_true(errors.length() > 0)
    Err(_) => assert_true(false)
  }
  match @moonmark.config_validate("a: [1,\n", "yaml", None) {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.length() > 0)
  }
  match @moonmark.config_validate("a: 1\n", "yaml", Some("{bad")) {
    Ok(_) => assert_true(false)
    Err(msg) => assert_true(msg.has_prefix("schema:"))
  }
}

///|
test "config: format names" {
  assert_eq(@moonmark.ConfigFormat::Json.name(), "json")
  assert_eq(@moonmark.ConfigFormat::Toml.name(), "toml")
  assert_eq(@moonmark.ConfigFormat::Yaml.name(), "yaml")
  assert_eq(
    @moonmark.config_format_of_name("YML"),
    Some(@moonmark.ConfigFormat::Yaml),
  )
  assert_eq(@moonmark.config_format_of_name("ini"), None)
}
