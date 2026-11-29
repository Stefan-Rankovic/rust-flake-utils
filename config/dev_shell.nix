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
                default = pcfg.craneLib.devShell (
                    (lib.optionalAttrs gcfg.devShell.fromChecks { inherit (pconfig) checks; })
                    // gcfg.devShell.extraCraneArgs
                );
            };
        };
}
