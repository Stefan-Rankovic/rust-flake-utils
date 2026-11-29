# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    extraLib,
    lib,
}:

rec {
    rawList = import ./list/_raw.nix { };
    list = import ./list/_with_type.nix { inherit extraLib lib; };

    mkList =
        {
            base ? rawList,
            additional ? { },
        }:
        assert builtins.isAttrs base;
        assert builtins.isAttrs additional;
        extraLib.asType {
            value = lib.recursiveUpdate (extraLib.rmNullsRecursive base) (extraLib.rmNullsRecursive additional);
            type = import ./list/_def_type.nix { inherit lib; };
        };

    mkArguments =
        mkListArgs:
        assert builtins.isAttrs mkListArgs;
        import ./arguments.nix {
            inherit extraLib lib;
            list = mkList mkListArgs;
        };
}
