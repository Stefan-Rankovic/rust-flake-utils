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
        {
            checks = lib.mkIf gcfg.enable {
                tests = lib.mkIf (gcfg.checks.tests.type == "cargo") (pcfg.craneLib.cargoTest pcfg.testCommonArgs);
                nextest = lib.mkIf (
                    gcfg.checks.tests.type == "nextest" || gcfg.checks.tests.type == "nextest+doc"
                ) (pcfg.craneLib.cargoNextest pcfg.testCommonArgs);
                docTests = lib.mkIf (gcfg.checks.tests.type == "nextest+doc") (
                    pcfg.craneLib.cargoDocTest pcfg.testCommonArgs
                );
            };
        };
}
