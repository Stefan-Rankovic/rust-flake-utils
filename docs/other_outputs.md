<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Other Outputs

This flake has a main output: a `flakeModule` (`flakeModules.default`).

But it also has secondary outputs inside `data`.

> [!NOTE]
> If you just want to use `rust-flake-utils`, you don't need to know what that
> is nor what it contains. Skip this file.

`data` contains the default lint and `clippy.toml` configurations in a couple of
formats (Nix, TOML).

It also includes a helper for generating CLI arguments from lint options
(`customArguments`). Additionally, it includes an already generated arguments
using the default lint list.

Look at the source code (`flake.nix`) to see the exact outputs.

`nix flake check` will warn about an unknown output `data`, which isn't that
important. Just ignore it.

## Indirect Outputs

There are the flake outputs, but there are also outputs of this flake that
aren't flake outputs. See [Read Only Options](./read_only_options.md).
