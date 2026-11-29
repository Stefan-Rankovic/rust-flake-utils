# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    extraLib,
    lib,
}:

extraLib.asType {
    value = import ./_raw.nix { };
    type = import ./_def_type.nix { inherit lib; };
}
