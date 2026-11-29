# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    config,
    lib,
    ...
}:

let
    inherit (lib) mkOption types;
    extraLib = import ../../extra_lib.nix { inherit lib; };

    lintsDefType = import ../../data/lints/list/_def_type.nix {
        inherit lib;
        defaults = false;
    };

    presets = {
        clippy = {
            default = false;
            description = "Normal clippy with no extra settings.";
            entry = { };
        };
        strict-clippy = {
            default = true;
            description = "Same as `clippy`, but with `--deny=warnings`.";
            entry.lints.settings.rust.groups.warnings.level = "deny";
        };
    };
    presetBase = {
        clippyToml = {
            useDefaults = false;
            useGlobal = false;
        };
        lints = {
            useDefaults = false;
            useGlobal = false;
        };
    };

    customEntryType = types.submodule {
        options = {
            enable = mkOption {
                type = types.bool;
                default = true;
                example = false;
                description = "Whether to add this check to `checks` (the flake output).";
            };
            clippyToml = {
                useGlobal = mkOption {
                    type = types.bool;
                    default = true;
                    example = false;
                    description = "Whether to use the global `clippyToml` configuration (`config.${extraLib.cfgName}.checks.clippy.global.clippyToml`).";
                };
                useDefaults = mkOption {
                    type = types.bool;
                    default = config.clippy.global.useDefaults.clippyToml;
                    defaultText = lib.literalExpression "config.${extraLib.cfgName}.checks.clippy.global.useDefaults.clippyToml";
                    example = !config.clippy.global.useDefaults.clippyToml;
                    description = "Whether to use the default `clippyToml` settings. In this context, \"default\" refers to the settings I like to use.";
                };
                settings = mkOption {
                    type = types.attrsOf types.anything;
                    default = { };
                    description = "Custom settings in `clippyToml`. Overrides everything else.";
                };
            };
            lints = {
                useGlobal = mkOption {
                    type = types.bool;
                    default = true;
                    example = false;
                    description = "Whether to use the global `lints` configuration (`config.${extraLib.cfgName}.checks.clippy.global.lints`).";
                };
                useDefaults = mkOption {
                    type = types.bool;
                    default = config.clippy.global.useDefaults.lints;
                    defaultText = lib.literalExpression "config.${extraLib.cfgName}.checks.clippy.global.useDefaults.lints";
                    description = "Whether to use the default `lints` configuration. In this context, \"default\" refers to the configuration I like to use.";
                };
                settings = mkOption {
                    type = lintsDefType;
                    default = { };
                    description = "Custom configuration for `lints`. Overrides everything else.";
                };
            };
        };
    };
in
{
    options.clippy = {
        presets = builtins.mapAttrs (
            _:
            { default, description, ... }:
            assert builtins.isBool default;
            assert builtins.isString description;
            {
                enable = mkOption {
                    inherit default description;
                    type = types.bool;
                    example = !default;
                };
            }
        ) presets;

        global = {
            useDefaults = {
                clippyToml = mkOption {
                    type = types.bool;
                    default = true;
                    example = false;
                    description = "The default value of each check's `clippyToml.useDefaults`.";
                };
                lints = mkOption {
                    type = types.bool;
                    default = true;
                    example = false;
                    description = "The default value of each check's `lints.useDefaults`.";
                };
            };
            clippyToml = mkOption {
                type = types.attrsOf types.anything;
                default = { };
                description = "Applied to every check (unless it opts out with `useGlobal = false`). Overrides the defaults. Overridden by per-check settings.";
            };
            lints = mkOption {
                type = lintsDefType;
                default = { };
                description = "Applied to every check (unless it opts out with `useGlobal = false`). Overrides the defaults. Overridden by per-check settings.";
            };
        };

        list = mkOption {
            type = types.attrsOf customEntryType;
            default = { };
            apply =
                prePresets:
                assert builtins.isAttrs prePresets;
                let
                    # Intentionally checks all presets, not just enabled ones.
                    collisions = builtins.attrNames (builtins.intersectAttrs presets prePresets);
                    enabled = lib.filterAttrs (
                        presetName: _:
                        assert builtins.isString presetName;
                        config.clippy.presets.${presetName}.enable
                    ) presets;
                    presetEntries = extraLib.asType {
                        value = builtins.mapAttrs (
                            _:
                            { entry, ... }:
                            assert builtins.isAttrs entry;
                            lib.recursiveUpdate presetBase entry
                        ) enabled;
                        type = types.attrsOf customEntryType;
                    };
                in
                if collisions != [ ] then
                    throw "${extraLib.cfgName}: `${extraLib.cfgName}.checks.clippy.list` uses names meant for presets: ${lib.concatStringsSep ", " collisions}."
                else
                    presetEntries // prePresets;
        };
    };
}
