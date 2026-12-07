# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    inputs = {
        crane.url = "github:ipetkov/crane";
        flake-parts = {
            url = "github:hercules-ci/flake-parts";
            inputs.nixpkgs-lib.follows = "nixpkgs";
        };
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
        treefmt-nix = {
            url = "github:numtide/treefmt-nix";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };
    outputs =
        inputs@{ flake-parts, ... }:
        flake-parts.lib.mkFlake { inherit inputs; } (
            {
                lib,
                ...
            }:
            let
                extraLib = import ./extra_lib.nix { inherit lib; };
            in
            {
                imports = [
                    flake-parts.flakeModules.flakeModules
                    inputs.treefmt-nix.flakeModule
                ];
                systems = [ ];
                flake = {
                    data = {
                        defaultClippyToml = import ./data/clippy_toml { };
                        defaultRustfmtToml = import ./data/rustfmt_toml { };
                        lints =
                            let
                                lintsData = import ./data/lints { inherit extraLib lib; };
                            in
                            {
                                inherit (lintsData) list;
                                arguments = lintsData.mkArguments { };
                                customArguments = lintsData.mkArguments;
                            };
                    };
                    flakeModules.default = flake-parts.lib.importApply ./module.nix { inherit inputs; };
                };
            }
        );
}
