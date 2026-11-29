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
    options.devShell = {
        enable = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Generate `devShells.default`.";
        };
        packages = mkOption {
            type = types.functionTo (types.listOf types.package);
            default = _pkgs: [ ];
            description = "Gets passed to `craneLib.devShell` as its `packages` argument.";
        };
    };
}
