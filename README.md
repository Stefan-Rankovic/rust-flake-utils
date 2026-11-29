<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Rust Flake Utils

A [flake-parts](https://flake.parts) module to help you with writing
[crane](https://github.com/ipetkov/crane) flakes for
[Rust](https://rust-lang.org/) projects.

## Quick Start

A minimal, example flake:

```nix
{
    inputs = {
        flake-parts = {
            url = "github:hercules-ci/flake-parts";
            inputs.nixpkgs-lib.follows = "nixpkgs";
        };
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        rust-flake-utils = {
            url = "github:Stefan-Rankovic/rust-flake-utils";
            inputs = {
                flake-parts.follows = "flake-parts";
                nixpkgs-lib.follows = "nixpkgs";
                # You can also optionally override `crane`
            };
        };
    };

    outputs = inputs@{ flake-parts, ... }:
        flake-parts.lib.mkFlake { inherit inputs; } {
            imports = [ inputs.rust-flake-utils.flakeModules.default ];
            systems = [ "x86_64-linux" ];

            rust-flake-utils = {
                enable = true;
                src = ./.;
                checks.tests.type = "nextest+doc";
                devShell.enable = true;
            };
        };
}
```

Although it is an example, you can use it. There's nothing wrong with it. It
includes `nextest`, doc tests, a `devShell`, some `packages`, and a clippy
check.

Specifically, this produces (for all systems) `checks.nextest`,
`checks.docTests`, `checks.strict-clippy`, `devShells.default`,
`packages.default`, `packages.releaseDefFt`, `packages.devDefFt`.

Run the checks with `nix flake check`, enter a `devShell` with `nix develop` (or
use [`Direnv`](https://github.com/direnv/direnv)), and build the packages with
`nix build .#default`.

## Motivation

_Why should you use this?_

There's no reason to repeat the exact same configuration for the tenth time
across different projects. It would be better to just set five `enable` options
to `true` and be done with it.

Although there is other configuration apart from just `enable = true`, you can
easily extract that into your own flake (which you can do without
`rust-flake-utils`, but with more lines of Nix and more room for error). And
then import that flake in your projects.

## Inputs

This flake takes `nixpkgs-lib` (which it passes onto `flake-parts` as well:
don't worry about overriding that), `crane`, and `flake-parts`. Feel free to
override all of those (that's what I'm doing).

Your flake must define a `nixpkgs` (not `nixpkgs-lib`) input!

## Documentation

There's way more! The minimal example from above works, but you can do more with
`rust-flake-utils`.

> [!NOTE]
> Across this documentation, flake outputs will be referred to without `system`.
> `packages.packageName` is implied to be `packages.{system}.packageName`.

See all files in `docs/`. Most of them are useful, and the ones that aren't say
so within the first few paragraphs.

## License

This project is REUSE-compliant. See SPDX headers in every file and the
`LICENSES/` directory.
