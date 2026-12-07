<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Formatter

Uses [`treefmt-nix`](https://github.com/numtide/treefmt-nix/).

Formatting is disabled by default, so you have to enable it by setting
`rust-flake-utils.fmt.enable` to `true`.

This is mostly a convenience wrapper over `treefmt-nix`. Using it directly is
the same as using it through `rust-flake-utils` (except for
[`rustfmt` Configuration](#rustfmt-configuration)).

> [!NOTE]
> You can still manually configure `treefmt-nix` even if you use
> `rust-flake-utils` for formatting.
>
> Some values are set with `lib.mkDefault` so you can override them without
> thinking about `rust-flake-utils`. The values that aren't are probably meant
> to be configured using options `rust-flake-utils` defines.

These options are equivalent (the `rust-flake-utils` variant is directly passed
to the `treefmt-nix` variant, except if the `rust-flake-utils` option is
`null`).

| `rust-flake-utils`                      | `treefmt-nix`                      |
| --------------------------------------- | ---------------------------------- |
| `rust-flake-utils.fmt.check.enable`     | `treefmt.flakeCheck`               |
| `rust-flake-utils.fmt.formatter.enable` | `treefmt.flakeFormatter`           |
| `rust-flake-utils.fmt.rustfmt.package`  | `treefmt.programs.rustfmt.package` |

`rust-flake-utils` also enables [`nixfmt`](https://github.com/NixOS/nixfmt/) and
[`rustfmt`](https://github.com/rust-lang/rustfmt/) (`edition` is already set,
according to your `Cargo.toml`) by default.

## `rustfmt` Configuration

Same as for lints and clippy, this project includes its own way to configure
`rustfmt`. The reason can be seen in [Lints](./checks/clippy.md#lints).

Similar to lints and clippy, there's also a default configuration which I made
and use. It's **off** by default[^1] and you can enable it by setting
`rust-flake-utils.fmt.rustfmt.config.useDefault` to `true`.

[^1]: The reason for that is the fact that my default configuration is
    nightly-only. I deemed the stable version unusable. This might change when
    all features listed in [`rustfmt.toml`](../data/rustfmt_toml/rustfmt.toml)
    and marked with the `# unstable` comment are stabilized.

Your own configuration goes in `rust-flake-utils.fmt.rustfmt.config.extra`.
Entries there override my default ones.

As a consequence of that, your `rustfmt.toml` (or `.rustfmt.toml`) doesn't
apply. Set `rust-flake-utils.fmt.rustfmt.config.useProjectToml` to `true` in
order to use it. If `useProjectToml` is enabled, setting
`...rustfmt.config.extra` to anything other than `{ }` will produce a warning.
Similarly, enabling `rust-flake-utils.fmt.rustfmt.config.useDefault` will also
produce a warning.
