///|
/// First-run CLI polish: exit codes and usage errors a
/// brand-new user hits (no arguments, mistyped flags,
/// `convert` without a target, successful diff/html-to-md).

///|
test "cli exit codes: success is 0, usage errors are 2" {
  // No arguments: help, success.
  assert_eq(@moonmark.cli_run(["moonmark"]), 0)
  // Successful diff / html-to-md used to return 2 (the
  // usage-error code), breaking shell pipelines.
  assert_eq(@moonmark.cli_run(["moonmark", "diff", "# A", "# B"]), 0)
  assert_eq(@moonmark.cli_run(["moonmark", "html-to-md", "<h1>Hi</h1>"]), 0)
  // Unknown flags, long and short, are usage errors. `-o`
  // in particular must not be silently rendered as text.
  assert_eq(@moonmark.cli_run(["moonmark", "--bogus", "# Hi"]), 2)
  assert_eq(
    @moonmark.cli_run(["moonmark", "render", "# Hi", "-o", "x.html"]),
    2,
  )
  assert_eq(@moonmark.cli_run(["moonmark", "-x"]), 2)
  // `-` and negative numbers stay literal input.
  assert_eq(@moonmark.cli_run(["moonmark", "render", "-"]), 0)
  assert_eq(@moonmark.cli_run(["moonmark", "render", "-1"]), 0)
  // `--` still lets flag-shaped text through as input.
  assert_eq(@moonmark.cli_run(["moonmark", "render", "--", "-o"]), 0)
}

///|
test "cli convert usage errors name the valid formats" {
  // No target format at all.
  assert_eq(@moonmark.cli_run(["moonmark", "convert"]), 2)
  // Unknown target / source formats are usage errors (2),
  // not input failures (1).
  assert_eq(@moonmark.cli_run(["moonmark", "convert", "xml", "a = 1"]), 2)
  assert_eq(@moonmark.cli_run(["moonmark", "convert", "xml:yaml", "a = 1"]), 2)
  // A parse failure in the input itself stays 1.
  assert_eq(@moonmark.cli_run(["moonmark", "convert", "yaml", "a = = ="]), 1)
  assert_eq(@moonmark.cli_run(["moonmark", "convert", "yaml", "a = 1"]), 0)
}

///|
test "config_convert empty input and unknown formats" {
  match @moonmark.config_convert("", "auto", "toml") {
    Err(msg) => assert_true(msg.contains("empty"))
    Ok(_) => assert_true(false)
  }
  match @moonmark.config_convert("a = 1", "auto", "xml") {
    Err(msg) => assert_true(msg.contains("json, toml or yaml"))
    Ok(_) => assert_true(false)
  }
  match @moonmark.config_convert("a = 1", "xml", "yaml") {
    Err(msg) => assert_true(msg.contains("json, toml, yaml or auto"))
    Ok(_) => assert_true(false)
  }
}

///|
test "cli usage shows examples and literal-text inputs" {
  let usage = @moonmark.cli_usage()
  assert_true(usage.contains("Examples:"))
  assert_true(usage.contains("INPUT is literal text, not a file name"))
  assert_true(usage.contains("--math"))
  assert_true(usage.contains("--json "))
}
