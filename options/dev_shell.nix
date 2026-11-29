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
        extraCraneArgs = mkOption {
            type = types.attrsOf types.anything;
            default = { };
            description = "Gets passed to `craneLib.devShell` directly. Set `inputsFrom` or `packages`, for example.";
        };
        fromChecks = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Whether to define the `checks` argument when calling `craneLib.devShell`.";
        };
    };
}
