<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Tests

Tests run in the `dev` profile with `--all-features`.

The behavior is configured using the option
`rust-flake-utils.checks.tests.type`.

Each value generates different `checks` outputs:

- `null`: None
- `"cargo"`: `tests`
- `"nextest"`: `nextest`
- `"nextest+doc"`: `nextest`, `docTests`

Test behavior:

- `tests`: Runs `cargo test`.
- `nextest`: Runs `cargo nextest run`.
- `docTests`: Runs `cargo test --doc`.
