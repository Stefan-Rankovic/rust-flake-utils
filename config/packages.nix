# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    config,
    ...
}:

let
    gconfig = config;

    profiles = [
        "dev"
        "release"
    ];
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

            featureVariants = lib.filter (e: e.enable) [
                {
                    inherit (gcfg.packages.noFeatures) enable;
                    defaultFeatures = false;
                    suffix = "NoFt";
                }
                {
                    inherit (gcfg.packages.defaultFeatures) enable;
                    suffix = "DefFt";
                }
                {
                    inherit (gcfg.packages.allFeatures) enable;
                    additionalFeatures = "all";
                    suffix = "AllFt";
                }
            ];
        in
        {
            packages = lib.mkIf gcfg.enable (
                (lib.listToAttrs (
                    lib.concatMap (
                        profile:
                        assert builtins.isString profile;
                        map (
                            {
                                additionalFeatures ? null,
                                defaultFeatures ? null,
                                suffix,
                                ...
                            }:
                            {
                                name = "${profile}${suffix}";
                                value = pcfg.mkPackage (
                                    {
                                        inherit profile;
                                    }
                                    // (lib.optionalAttrs (additionalFeatures != null) { inherit additionalFeatures; })
                                    // (lib.optionalAttrs (defaultFeatures != null) { inherit defaultFeatures; })
                                );
                            }
                        ) featureVariants
                    ) (if gcfg.packages.perProfile.enable then profiles else [ "release" ])
                ))
                // lib.optionalAttrs gcfg.packages.default.enable { default = pcfg.mkPackage { }; }
            );
        };
}
