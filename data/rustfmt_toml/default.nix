# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

_:

rec {
    asToml = builtins.readFile ./rustfmt.toml;
    asNix = fromTOML asToml;
}
