# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    config,
    ...
}:

let
    gconfig = config;
in
{
    perSystem =
        {
            config,
            lib,
            pkgs,
            ...
        }:
        let
            extraLib = import ../../extra_lib.nix { inherit lib; };
            pcfg = extraLib.cfg config;
            gcfg = extraLib.cfg gconfig;

            lintsData = import ../../data/lints { inherit extraLib lib; };

            enabledChecks = lib.filterAttrs (
                _:
                { enable, ... }:
                assert builtins.isBool enable;
                enable
            ) gcfg.checks.clippy.list;
        in
        {
            checks = lib.mkIf gcfg.enable (
                builtins.mapAttrs (
                    checkName:
                    assert builtins.isString checkName;
                    { clippyToml, lints, ... }:
                    assert builtins.isAttrs clippyToml;
                    assert builtins.isAttrs lints;
                    let
                        tomlContents = lib.filterAttrs (_: value: value != null) (
                            (lib.optionalAttrs clippyToml.useDefaults (import ../../data/clippy_toml { }).asNix)
                            // (lib.optionalAttrs clippyToml.useGlobal gcfg.checks.clippy.global.clippyToml)
                            // clippyToml.settings
                        );
                    in
                    if checkName == "tests" || checkName == "nextest" || checkName == "docTests" then
                        throw ''
                            ${extraLib.cfgName}: A check with the name of ${checkName} isn't allowed.
                            That is a reserved name for tests.

                            help: If you meant to define a test, use the options in `${extraLib.cfgName}.checks.tests`.
                        ''
                    else
                        pcfg.mkClippy {
                            clippyTomlDir =
                                if tomlContents == { } then
                                    null
                                else
                                    pkgs.linkFarm "clippy-conf-${checkName}" [
                                        {
                                            name = "clippy.toml";
                                            path = (pkgs.formats.toml { }).generate "clippy.toml" tomlContents;
                                        }
                                    ];
                            extraLintArgs =
                                (lintsData.mkArguments {
                                    base = if lints.useDefaults then lintsData.rawList else { };
                                    additional = lib.recursiveUpdate (lib.optionalAttrs lints.useGlobal (extraLib.rmNullsRecursive gcfg.checks.clippy.global.lints)) (
                                        extraLib.rmNullsRecursive lints.settings
                                    );
                                }).asString;
                        }
                ) enabledChecks
            );
        };
}
