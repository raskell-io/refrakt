//// Exit statuses of the CLI, returned by each command and passed to `halt`
//// by the entry point. `refrakt diff` has its own (see `diff.run`).
////

/// The command did what was asked, or there was nothing to do.
pub const ok = 0

/// The command refused, was called wrongly, or a build it ran failed.
pub const failed = 1
