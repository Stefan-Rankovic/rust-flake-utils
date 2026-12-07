# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    crane,
}:
{
    config,
    ...
}:

let
    gconfig = config;
    defaultProfile = "release";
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

            tomlField =
                key:
                assert builtins.isString key;
                let
                    p = cargoToml.package.${key} or null;
                    w = cargoToml.workspace.package.${key} or null;
                in
                if builtins.isString p then p else w;

            mkCargoExtraArgs =
                {
                    additionalFeatures ? [ ],
                    defaultFeatures ? true,
                }:
                assert builtins.isList additionalFeatures || additionalFeatures == "all";
                assert builtins.isBool defaultFeatures;
                "--locked"
                + (
                    if additionalFeatures == "all" then
                        " --all-features"
                    else
                        lib.optionalString (!defaultFeatures) " --no-default-features"
                        + lib.optionalString (
                            additionalFeatures != [ ]
                        ) " --features ${lib.concatStringsSep "," additionalFeatures}"
                );

            craneLib =
                let
                    base = crane.mkLib pkgs;
                in
                if gcfg.toolchain == null then base else base.overrideToolchain gcfg.toolchain;

            commonArgs =
                (craneLib.crateNameFromCargoToml { inherit (gcfg) src; })
                // {
                    src = if gcfg.cleanSource then craneLib.cleanCargoSource gcfg.src else gcfg.src;
                    strictDeps = true;
                }
                // (if builtins.isFunction gcfg.extraArgs then gcfg.extraArgs pkgs else gcfg.extraArgs);

            mkArtifacts =
                {
                    additionalFeatures ? [ ],
                    defaultFeatures ? true,
                    profile ? defaultProfile,
                }:
                assert builtins.isList additionalFeatures || additionalFeatures == "all";
                assert builtins.isBool defaultFeatures;
                assert builtins.isString profile;
                craneLib.buildDepsOnly (
                    commonArgs
                    // {
                        CARGO_PROFILE = profile;
                        cargoExtraArgs = mkCargoExtraArgs { inherit additionalFeatures defaultFeatures; };
                        doCheck = false;
                    }
                );
            finalMeta =
                let
                    homepageField = tomlField "homepage";
                    repoField = tomlField "repository";
                    homepage = if homepageField == null then repoField else homepageField;
                in
                (lib.optionalAttrs (homepage != null) { inherit homepage; }) // gcfg.extraMeta;
        in
        lib.optionalAttrs gcfg.enable {
            ${extraLib.cfgName} = {
                inherit
                    craneLib
                    commonArgs
                    finalMeta
                    mkArtifacts
                    ;
                mkClippy =
                    {
                        clippyTomlDir ? null,
                        extraLintArgs ? "",
                    }:
                    assert builtins.isString extraLintArgs;
                    craneLib.cargoClippy (
                        commonArgs
                        // {
                            CARGO_PROFILE = "dev";
                            cargoArtifacts = mkArtifacts {
                                additionalFeatures = "all";
                                profile = "dev";
                            };
                            cargoExtraArgs = mkCargoExtraArgs { additionalFeatures = "all"; };
                            cargoClippyExtraArgs =
                                "--all-targets" + (lib.optionalString (extraLintArgs != "") " -- ${extraLintArgs}");
                        }
                        // (lib.optionalAttrs (clippyTomlDir != null) { CLIPPY_CONF_DIR = clippyTomlDir; })
                    );
                mkPackage =
                    {
                        additionalFeatures ? [ ],
                        defaultFeatures ? true,
                        profile ? defaultProfile,
                    }:
                    assert builtins.isList additionalFeatures || additionalFeatures == "all";
                    assert builtins.isBool defaultFeatures;
                    assert builtins.isString profile;
                    craneLib.buildPackage (
                        commonArgs
                        // {
                            CARGO_PROFILE = profile;
                            cargoArtifacts = mkArtifacts { inherit additionalFeatures defaultFeatures profile; };
                            cargoExtraArgs = mkCargoExtraArgs { inherit additionalFeatures defaultFeatures; };
                            meta = finalMeta;
                        }
                    );

                testCommonArgs = commonArgs // {
                    CARGO_PROFILE = "dev";
                    cargoArtifacts = mkArtifacts {
                        additionalFeatures = "all";
                        profile = "dev";
                    };
                    cargoExtraArgs = mkCargoExtraArgs { additionalFeatures = "all"; };
                };
            };
        };
}
