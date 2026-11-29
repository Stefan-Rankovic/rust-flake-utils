# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    groups = {
        # `correctness` is `deny` by default
        style = { };
        suspicious = { };
        pedantic = { };
        restriction = { };
    };
    lints.restriction = {
        non_kebab_case_packages.level = "allow"; # Nothing wrong with this
        non_snake_case_features.level = "allow"; # Nothing wrong with this
    };
}
