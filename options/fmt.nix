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
    options.fmt = {
        enable = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Whether to enable `treefmt-nix`.";
        };
        check.enable = mkOption {
            type = types.nullOr types.bool;
            default = null;
            example = false;
            description = "Whether to make a check that checks whether the project is properly formatted. `null` uses whatever `treefmt-nix` has by default.";
        };
        formatter.enable = mkOption {
            type = types.nullOr types.bool;
            default = null;
            example = false;
            description = "Whether to make a formatter (`formatter` output, ran with `nix fmt`). `null` uses whatever `treefmt-nix` has by default.";
        };
        rustfmt = {
            package = mkOption {
                type = types.nullOr (types.functionTo types.package);
                default = null;
                example = pkgs: pkgs.rustfmt;
                description = "The `rustfmt` package to use. `null` means use whatever `treefmt-nix` would use by default.";
            };
            config = {
                useDefault = mkOption {
                    type = types.bool;
                    default = false;
                    example = true;
                    description = ''
                        Whether to have `rustfmt` use my default configuration.
                        The options defined in `extra` override these.

                        This includes unstable options which are supported only by an unstable version of `rustfmt`.
                    '';
                };
                extra = mkOption {
                    type = types.attrs;
                    default = { };
                    description = "Extra configuration for `rustfmt`.";
                };
                useProjectToml = mkOption {
                    type = types.bool;
                    default = false;
                    example = true;
                    description = ''
                        Whether to use the project `rustfmt.toml` (or `.rustfmt.toml`) instead.

                        Setting `extra` to anything other than `{}` when this is enabled will produce a warning.
                    '';
                };
            };
        };
    };
}
