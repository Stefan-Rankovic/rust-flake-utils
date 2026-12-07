# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    crane,
}:
_:

{
    imports = [
        ./checks

        ./dev_shell.nix
        ./fmt.nix
        ./legacy_packages.nix
        ./packages.nix
        (import ./read_only.nix { inherit crane; })
    ];
}
