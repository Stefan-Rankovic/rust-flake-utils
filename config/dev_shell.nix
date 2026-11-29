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
            extraLib = import ../extra_lib.nix { inherit lib; };
            pconfig = config;
            gcfg = extraLib.cfg gconfig;
            pcfg = extraLib.cfg pconfig;
        in
        {
            devShells = lib.mkIf (gcfg.enable && gcfg.devShell.enable) {
                default = pcfg.craneLib.devShell {
                    inherit (pconfig) checks;
                    packages = gcfg.devShell.packages pkgs;
                };
            };
        };
}
