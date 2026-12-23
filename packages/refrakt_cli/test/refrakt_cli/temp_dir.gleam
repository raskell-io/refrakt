//// Temporary directories for tests that generate apps.
////

import simplifile

/// Run `f` with a new, empty directory and delete it afterwards. No two
/// calls get the same directory, also across test runs at the same time.
pub fn with(name: String, f: fn(String) -> Nil) -> Nil {
  let assert Ok(dir) = make_temp_dir("refrakt_test_" <> name)
  f(dir)
  let _ = simplifile.delete_all([dir])
  Nil
}

@external(erlang, "refrakt_cli_test_ffi", "make_temp_dir")
fn make_temp_dir(prefix: String) -> Result(String, Nil)
