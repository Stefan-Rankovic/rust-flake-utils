# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    lib,
    ...
}:

let
    inherit (lib) mkOption types;
    extraLib = import ../extra_lib.nix { inherit lib; };
in
{
    options = {
        enable = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Whether to enable `${extraLib.cfgName}`.";
        };
        src = mkOption {
            type = types.path;
            description = "Project root (contains Cargo.toml and Cargo.lock).";
        };
        cleanSource = mkOption {
            type = types.bool;
            default = true;
            example = false;
            description = "Filter `src` with `craneLib.cleanCargoSource`.";
        };
        toolchain = mkOption {
            type = types.nullOr (types.functionTo types.package);
            default = null;
            example = lib.literalExpression "pkgs: pkgs.rust-bin.stable.latest.default";
            description = "Custom toolchain (e.g. from rust-overlay or fenix).";
        };

        extraArgs = mkOption {
            type =
                let
                    actualType = types.attrsOf types.raw;
                in
                types.either actualType (types.functionTo actualType);
            default = { };
            example = lib.literalExpression ''
                pkgs: {
                    SOME_ENV_VAR = "value";
                    nativeBuildInputs = with pkgs; [ mold ];
                }
            '';
            description = "Extra args for every crane call (`buildInputs`, `nativeBuildInputs`, env vars, etc.). If it's a function, it should take `pkgs`.";
        };
        extraMeta = mkOption {
            type = types.attrsOf types.raw;
            default = { };
            example = {
                license = lib.licenses.gpl3Plus;
            };
            description = "Additional metadata. Prioritized over the automatically extracted metadata from Cargo.toml.";
        };
    };
}
