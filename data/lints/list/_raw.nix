# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

_:

let
    categories = [
        "cargo"
        "clippy"
        "rust"
    ];
in
builtins.listToAttrs (
    map (
        category:
        assert builtins.isString category;
        {
            name = category;
            value = import ./${category}.nix;
        }
    ) categories
)
