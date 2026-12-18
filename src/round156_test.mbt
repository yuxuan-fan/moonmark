///|
/// Round 156: CLI verb expansion and usage text. The CLI
/// logic lives in `src/cli.mbt` (`cli_run` / `cli_expand_verbs`
/// / `cli_usage`), shared by `cmd/moonmark` and `cmd/main`.

///|
test "cli verbs expand to flags" {
  assert_eq(
    @moonmark.cli_expand_verbs(["moonmark", "render", "--gfm", "# Hi"]),
    ["moonmark", "--gfm", "# Hi"],
  )
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "latex", "# Hi"]), [
    "moonmark", "--latex", "# Hi",
  ])
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "check", "a: 1"]), [
    "moonmark", "--config-check", "a: 1",
  ])
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "schema", "{}", "{}"]), [
    "moonmark", "--schema-check", "{}", "{}",
  ])
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "version"]), [
    "moonmark", "--version",
  ])
}

///|
test "cli convert verb takes the target format first" {
  assert_eq(
    @moonmark.cli_expand_verbs(["moonmark", "convert", "yaml", "a = 1"]),
    ["moonmark", "--convert=yaml", "a = 1"],
  )
  assert_eq(
    @moonmark.cli_expand_verbs(["moonmark", "convert", "toml:yaml", "a = 1"]),
    ["moonmark", "--convert=toml:yaml", "a = 1"],
  )
  // No target: expands to a bare --convert= so the flag
  // parser reports the missing input as a usage error.
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "convert"]), [
    "moonmark", "--convert=",
  ])
}

///|
test "cli flag style and plain input pass through unchanged" {
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "--gfm", "# Hi"]), [
    "moonmark", "--gfm", "# Hi",
  ])
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "# Hello"]), [
    "moonmark", "# Hello",
  ])
  assert_eq(@moonmark.cli_expand_verbs(["moonmark"]), ["moonmark"])
  // A verb later in the line is input text, not a subcommand.
  assert_eq(@moonmark.cli_expand_verbs(["moonmark", "--gfm", "render"]), [
    "moonmark", "--gfm", "render",
  ])
}

///|
test "cli usage documents verbs, exit codes and install" {
  let usage = @moonmark.cli_usage()
  assert_true(usage.contains("moonmark <verb>"))
  assert_true(usage.contains("convert TO"))
  assert_true(usage.contains("Exit codes: 0 ok, 1"))
  assert_true(usage.contains("moon install ./cmd/moonmark"))
  assert_true(usage.contains("scripts/moonmark"))
}
