///|
/// Original entry point, kept so `moon run cmd/main` keeps
/// working. Identical to `cmd/moonmark`; all logic lives in
/// `src/cli.mbt` (`cli_run`).
fn main {
  @env.exit(@lib.cli_run(@env.args()))
}
