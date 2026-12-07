# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    flake-parts-lib,
    lib,
    ...
}:

let
    inherit (lib) mkOption types;

    extraLib = import ../extra_lib.nix { inherit lib; };
in
{
    options = {
        ${extraLib.cfgName} = mkOption {
            type = types.submoduleWith {
                modules = [
                    ./checks

                    ./core.nix
                    ./dev_shell.nix
                    ./fmt.nix
                    ./packages.nix
                ];
            };
            default = { };
        };

        perSystem = flake-parts-lib.mkPerSystemOption {
            options.${extraLib.cfgName} = {
                craneLib = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
                commonArgs = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
                finalMeta = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
                mkArtifacts = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
                mkClippy = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
                mkPackage = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
                testCommonArgs = mkOption {
                    type = types.raw;
                    readOnly = true;
                };
            };
        };
    };
}
