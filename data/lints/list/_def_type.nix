# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    defaults ? true,
    lib,
}:
assert builtins.isBool defaults;

let
    inherit (lib) mkOption types;

    levelOption = mkOption {
        type =
            let
                actualType = types.enum [
                    "allow"
                    "warn"
                    "force-warn"
                    "deny"
                    "forbid"
                ];
            in
            if defaults then actualType else types.nullOr actualType;
        default = if defaults then "deny" else null;
        example = "warn";
        description = "The lint/group level. For groups, all lints inside the group get that level. `force-warn` and `forbid` are the same as `warn` and `deny` except they can't be overridden.";
    };
    mkPriorityOption =
        default:
        assert builtins.isInt default;
        mkOption {
            type =
                let
                    actualType = types.int;
                in
                if defaults then actualType else types.nullOr actualType;
            default = if defaults then default else null;
            description = "The lint/group priority. Higher priority overrides lower priority.";
        };
in
types.attrsOf (
    types.submodule {
        options = {
            groups = mkOption {
                type = types.attrsOf (
                    types.submodule {
                        options = {
                            level = levelOption;
                            priority = mkPriorityOption (-1);
                        };
                    }
                );
                default = { };
                description = "All lint groups for this category.";
            };
            lints = mkOption {
                type = types.attrsOf (
                    types.attrsOf (
                        types.submodule {
                            options = {
                                level = levelOption;
                                priority = mkPriorityOption 0;
                            };
                        }
                    )
                );
                default = { };
                description = "All lints for this category.";
            };
        };
    }
)
