# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    lib,
}:

let
    inherit (lib) mkOption;
in
rec {
    cfgName = "rust-flake-utils";
    cfg =
        config:
        assert builtins.isAttrs config;
        config.${cfgName};

    asType =
        { value, type }:
        let
            evaluatedModule = lib.evalModules {
                modules = [
                    {
                        config = { inherit value; };
                        options.value = mkOption { inherit type; };
                    }
                ];
            };
        in
        evaluatedModule.config.value;

    rmNullsRecursive =
        value:
        if builtins.isAttrs value then
            builtins.mapAttrs (_: rmNullsRecursive) (
                lib.filterAttrs (
                    name:
                    assert builtins.isString name;
                    val: val != null && name != "_module"
                ) value
            )
        else
            value;
}
