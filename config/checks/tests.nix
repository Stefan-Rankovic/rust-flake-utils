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
            extraLib = import ../../extra_lib.nix { inherit lib; };
            gcfg = extraLib.cfg gconfig;
            pcfg = extraLib.cfg config;
        in
        lib.optionalAttrs (gcfg.checks.tests.type != null && gcfg.enable) {
            checks =
                (lib.optionalAttrs (gcfg.checks.tests.type == "cargo") {
                    tests = pcfg.craneLib.cargoTest pcfg.testCommonArgs;
                })
                // (lib.optionalAttrs (
                    gcfg.checks.tests.type == "nextest" || gcfg.checks.tests.type == "nextest+doc"
                ) { nextest = pcfg.craneLib.cargoNextest pcfg.testCommonArgs; })
                // (lib.optionalAttrs (gcfg.checks.tests.type == "nextest+doc") {
                    docTests = pcfg.craneLib.cargoDocTest pcfg.testCommonArgs;
                });
        };
}
