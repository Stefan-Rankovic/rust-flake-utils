<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Other Options

In order to make `rust-flake-utils` do whatever you want, you must enable it. Do
that by setting `rust-flake-utils.enable` to `true`.

Same as in `crane`, you must set `src` (`rust-flake-utils.src`) for
`rust-flake-utils` to work. That's usually just `./.` or `./..`.

The source (`src`) is cleaned by default (using `craneLib.cleanCargoSource`). To
disable that, set `rust-flake-utils.cleanSource` to `false`. This prevents
miscellaneous files (e.g. documentation) from creating a cache miss. This may
not be desired for all situations, though. A `Cargo.lock` file must exist in the
root of `src`.

To override a toolchain (e.g. if you use `fenix`), use the
`rust-flake-utils.toolchain` option. The toolchain must be a function that takes
`pkgs` and returns a derivation.

In order to pass extra arguments to `crane` (e.g. environment variables or
`nativeBuildInputs`), set `rust-flake-utils.extraArgs`. It can be either an
attribute set or a function that takes `pkgs` and returns an attribute set.

## Metadata

In order to set extra metadata (which is completely optional), set
`rust-flake-utils.extraMeta`. It's an attribute set that's directly passed to
`crane` as the `meta` argument.

Metadata that's automatically inferred from the `Cargo.toml` file includes
`pname` (`crane` does that), `version` (`crane` does that), `description`
(`crane` does that), and `homepage` (from the field `homepage` if it exists,
`repository` if it doesn't, and if both don't exist `homepage` isn't set).

## More Info

For more info about these, read the source code in `options/core.nix`. If you're
reading this, you probably know Nix. Even if you don't, it's simple to
understand as it's just option definitions.
