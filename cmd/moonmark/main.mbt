///|
/// The `moonmark` command-line tool. All logic lives in
/// `src/cli.mbt` (`cli_run`); this entry point only forwards
/// argv and the exit code. Install with:
///   moon install ./cmd/moonmark        (from a clone)
///   moon install yuxuan-fan/moonmark/cmd/moonmark
///     (from the registry, once a release contains cmd/moonmark)
fn main {
  @env.exit(@lib.cli_run(@env.args()))
}
