# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    inputs,
}:

{
    imports = [
        inputs.treefmt-nix.flakeModule

        (import ./config { inherit (inputs) crane; })
        ./options
    ];
}
