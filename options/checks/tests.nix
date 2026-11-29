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
    options.tests.type = mkOption {
        type = types.nullOr (
            types.enum [
                "cargo"
                "nextest"
                "nextest+doc"
            ]
        );
        default = null;
        example = "nextest+doc";
        description = ''
            Whether to enable test checks.
            Behavior:
                - `null`: No checks related to tests will be made.
                - `"cargo"`: A check `tests` will be made that runs `cargo test`.
                - `"nextest"`: A check `nextest` will be made that runs [`nextest`](https://nexte.st/). Nextest [doesn't run doc tests](https://github.com/nextest-rs/nextest/issues/16).
                - `"nextest+doc"`: Same as `"nextest"`, but with an additional check `docTests`, which will run doc tests.
        '';
    };
}
