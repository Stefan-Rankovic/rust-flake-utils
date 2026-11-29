<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Read Only Options

In order to accomplish what it needs to do, `rust-flake-utils` needs a lot of
intermediate steps and results.

You may want to take advantage of those. For example, there's a limitation of
`rust-flake-utils`. You either don't want to report it or are lazy to wait, but
in any case, you want to do some things with `crane`.

Usually, you'd make a `craneLib`, make `cargoArtifacts`, and do some things. But
why do all that when `rust-flake-utils` already did?

That's why `rust-flake-utils` defines some read-only options (which it sets)
inside `perSystem` (in the top-level `rust-flake-utils` attribute set).

| Name             | Role                                                                                                                                              |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `craneLib`       | `crane` lib.                                                                                                                                      |
| `commonArgs`     | Arguments passed to all `crane` functions. Contains `pname`,`version`, etc.                                                                       |
| `finalMeta`      | The metadata passed to `crane` as the `meta` argument. May contain `homepage`, `license`, etc.                                                    |
| `mkArtifacts`    | A function that makes `cargoArtifacts`. Takes the target profile and feature set.                                                                 |
| `mkClippy`       | A function that makes a call to clippy (`craneLib.cargoClippy`). Takes the directory in which a `clippy.toml` is as well as extra lint arguments. |
| `mkPackage`      | A function that makes a package (`craneLib.buildPackage`). Takes the target profile and feature set.                                              |
| `testCommonArgs` | Common arguments passed to all test checks. This is meant for internal use by `rust-flake-utils` and isn't as useful as the rest.                 |

As the name says, they're read only. You can't modify them.

These options, of course, only exist when `rust-flake-utils.enable` is `true`.
