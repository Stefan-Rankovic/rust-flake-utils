# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    lib,
    ...
}:

let
    inherit (lib) mkOption types;
in
{
    options.checks = mkOption {
        type = types.submoduleWith {
            modules = [
                ./clippy.nix
                ./tests.nix
            ];
        };
        default = { };
    };
}
