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
    options.packages = {
        default.enable = mkOption {
            type = types.bool;
            default = true;
            example = false;
            description = "Whether to generate `packages.default` (release profile, default features).";
        };

        perProfile.enable = mkOption {
            type = types.bool;
            default = true;
            example = false;
            description = "Generate dev*/release* packages. If off, only release is built.";
        };

        noFeatures.enable = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Whether to add a `NoFt` package for each profile.";
        };
        defaultFeatures.enable = mkOption {
            type = types.bool;
            default = true;
            example = false;
            description = "Whether to add a `DefFt` package for each profile.";
        };
        allFeatures.enable = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Whether to add an `AllFt` package for each profile.";
        };

        custom.enable = mkOption {
            type = types.bool;
            default = false;
            example = true;
            description = "Whether to add a `legacyPackages.custom` function (takes a list of features and a profile name).";
        };
    };
}
