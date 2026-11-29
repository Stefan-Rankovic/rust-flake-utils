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
            gcfg = extraLib.cfg gconfig;
            pcfg = extraLib.cfg config;
        in
        {
            legacyPackages = lib.mkIf (gcfg.enable && gcfg.packages.custom.enable) {
                custom =
                    {
                        additionalFeatures ? null,
                        defaultFeatures ? null,
                        profile ? null,
                    }:
                    assert
                        builtins.isList additionalFeatures || additionalFeatures == "all" || additionalFeatures == null;
                    assert builtins.isBool defaultFeatures || defaultFeatures == null;
                    assert builtins.isString profile || profile == null;
                    pcfg.mkPackage (
                        lib.optionalAttrs (additionalFeatures != null) { inherit additionalFeatures; }
                        // lib.optionalAttrs (defaultFeatures != null) { inherit defaultFeatures; }
                        // lib.optionalAttrs (profile != null) { inherit profile; }
                    );
            };
        };
}
