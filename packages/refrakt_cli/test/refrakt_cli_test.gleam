import gleeunit
import gleeunit/should
import refrakt_cli

pub fn main() {
  gleeunit.main()
}

// =============================================================================
// Exit status
// =============================================================================

pub fn help_and_version_succeed_test() {
  refrakt_cli.run([]) |> should.equal(0)
  refrakt_cli.run(["help"]) |> should.equal(0)
  refrakt_cli.run(["--version"]) |> should.equal(0)
}

pub fn unknown_commands_fail_test() {
  refrakt_cli.run(["nope"]) |> should.equal(1)
  refrakt_cli.run(["gen", "nope"]) |> should.equal(1)
}

pub fn missing_arguments_fail_test() {
  refrakt_cli.run(["new"]) |> should.equal(1)
  refrakt_cli.run(["gen", "resource"]) |> should.equal(1)
}
