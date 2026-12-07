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
            lib,
            pkgs,
            ...
        }:
        let
            extraLib = import ../extra_lib.nix { inherit lib; };
            gcfg = extraLib.cfg gconfig;

            cargoToml = fromTOML (builtins.readFile (gcfg.src + "/Cargo.toml"));
        in
        assert lib.warnIf (gcfg.fmt.rustfmt.config.useProjectToml && gcfg.fmt.rustfmt.config.extra != { })
            ''
                ${extraLib.cfgName}: `fmt.rustfmt.config.useProjectToml` is `true` yet `fmt.rustfmt.config.extra` isn't empty.
                `fmt.rustfmt.config.extra` does nothing when `useProjectToml` is `true`.

                help: Consider removing the definition.
            ''
            true;
        assert lib.warnIf (gcfg.fmt.rustfmt.config.useProjectToml && gcfg.fmt.rustfmt.config.useDefault) ''
            ${extraLib.cfgName}: `fmt.rustfmt.config.useProjectToml` is `true` yet `fmt.rustfmt.config.useDefault` is enabled.
            `fmt.rustfmt.config.useDefault` does nothing when `useProjectToml` is `true`.

            help: Consider removing the definition.
        '' true;
        lib.optionalAttrs gcfg.fmt.enable {
            treefmt = {
                flakeCheck = lib.mkIf (gcfg.fmt.check.enable != null) gcfg.fmt.check.enable;
                flakeFormatter = lib.mkIf (gcfg.fmt.formatter.enable != null) gcfg.fmt.formatter.enable;
                projectRootFile = lib.mkDefault "flake.nix";
                programs = {
                    nixfmt.enable = lib.mkDefault true;
                    rustfmt = {
                        enable = lib.mkDefault true;
                        edition = cargoToml.workspace.package.edition or cargoToml.package.edition;
                    }
                    // (lib.optionalAttrs (gcfg.fmt.rustfmt.package != null) {
                        package = gcfg.fmt.rustfmt.package pkgs;
                    });
                };
                settings.formatter.rustfmt.options = lib.mkIf (!gcfg.fmt.rustfmt.config.useProjectToml) (
                    let
                        tomlContents = lib.filterAttrs (_: value: value != null) (
                            (lib.optionalAttrs gcfg.fmt.rustfmt.config.useDefault (import ../data/rustfmt_toml { }).asNix)
                            // gcfg.fmt.rustfmt.config.extra
                        );
                    in
                    [ "--config-path=${(pkgs.formats.toml { }).generate "rustfmt.toml" tomlContents}" ]
                );
            };
        };
}
