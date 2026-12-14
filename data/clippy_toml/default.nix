# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

_:

rec {
    asToml = builtins.readFile ./clippy.toml;
    asNix = fromTOML asToml;

    mkClippyConfDir =
        {
            dirName ? "clippy-conf",
            pkgs,
            tomlContents,
        }:
        assert builtins.isAttrs tomlContents;
        pkgs.linkFarm dirName [
            {
                name = "clippy.toml";
                path = (pkgs.formats.toml { }).generate "clippy.toml" tomlContents;
            }
        ];

    defaultClippyConfDir =
        pkgs:
        mkClippyConfDir {
            inherit pkgs;
            dirName = "default-clippy-conf";
            tomlContents = asNix;
        };
}
