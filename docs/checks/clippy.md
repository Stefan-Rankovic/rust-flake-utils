<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me> -->

# Clippy Checks

You can have any amount of clippy checks. They are all defined in
`rust-flake-utils.checks.clippy.list`.

Although the amount is unlimited, the names aren't. You can't name a check
`tests`, `nextest`, or `docTests` (even if `rust-flake-utils.checks.tests.type`
is `null`), nor any of the names reserved by [presets](#presets).

All checks run on the `dev` profile with `--all-targets` and `--all-features`.

You can disable a check by setting
`rust-flake-utils.checks.clippy.list.<name>.enable` to `false`.

## Lints

Lints are usually configured with a `[lints]` section inside the `Cargo.toml`
file. That's bad (in my opinion) for two reasons:

- It's hard to duplicate them across projects. My lints are very strict and new
  lints come out very often which I have to explicitly deny/allow. Remembering
  to do that for every project is hard and doing it is tedious.
- It's hard to have different lints for different checks. One check should be
  strict, another shouldn't.

That is why I came up with a solution: not use `Cargo.toml` for lints at all.
Instead, lints are configured in Nix.

You can still use `Cargo.toml` for lints, of course: clippy won't ignore it. But
I won't and `rust-flake-utils` doesn't require you to.

To configure lints, use
`rust-flake-utils.checks.clippy.list.<name>.lints.settings`.

### Syntax Inside `settings`

It's an attribute set. The names of the attribute set are the category: `rust`
for `rustc` lints, `clippy` for `clippy` lints, etc.

Every element inside that attribute set is a submodule with two fields: `groups`
and `lints`, both attribute sets.

`lints` attribute keys are section names (there's no reason for that other than
aesthetics. Because of that, you can name these whatever you want). Its
attribute values are attribute sets which are the same as `groups`.

> [!NOTE]
> A notable exception to "you can name these whatever you want" is when you want
> to override a lint defined in my default configuration (see
> [Default Settings](#default-settings)).
>
> In that case, you'd have to use the same section as me to override the lint.
>
> If you don't like that, you can use it only to override the priority (set it
> to a really low value) and then define the same lint in the same category but
> in another section. During merging done by `rust-flake-utils`, my default
> definition will be ignored (since you set its priority to a really low value),
> and only yours will remain.

Inside it, keys are lint/group names and values contain `priority` (int: default
`0` for lints and `-1` for groups) and `level` (allow, warn, etc.: defaults to
`"deny"`).

> [!NOTE]
> Those defaults apply only if they weren't overridden anywhere, which includes
> my default configuration. So if you have `useDefaults` to `true`, not every
> lint will be `deny`.

For a clearer explanation, see the source code (`data/lints/list/_def_type.nix`)
or the example:

```nix
{
    rust = {
        groups = {
            deprecated_safe = { }; # level `deny`, priority `-1`
            future_incompatible.level = "warn"; # level `warn`, priority `-1`
        };
        lints = {
            unused = {
                dead-code.level = "warn"; # level `warn`, priority `0`
                unreachable-code.level = "allow"; # level `allow`, priority `0`
            };
            denyByDefault = {
                # level `forbid`, priority `5`
                deref_nullptr = {
                    level = "forbid";
                    priority = 5;
                };
                # This is allowed, but clippy will probably complain at runtime.
                # Behavior depends on the severity of the `unknown_lints` lint.
                #   It is warn-by-default as of this writing.
                # Note: lints are defined as `example_lint`, not `example-lint`,
                #       but the hyphen is accepted as well.
                this-lint-doesnt-exist = { }; # level `deny`, priority `0`
            };
            youCanNameTheseSectionsWhateverYouWant = {
                # Although this is also a deny-by-default lint,
                # and there's already a section above for that (`denyByDefault`),
                # the sections are purely cosmetic so it doesn't matter.
                useless_deprecated = { };
            };
        };
    };
    clippy = {
        # ...
    };
}
```

> [!CAUTION]
> Don't confuse groups with sections.
>
> Groups are something real that clippy and `rustc` define, recognize, and use.
>
> Sections are just an imaginary categorization method I made up. A section
> serves no meaning other than for you. More precisely, for me. I like them.
>
> Look at `data/lints/list/clippy.nix`. It would be uglier without sections.

## `clippy.toml`

Clippy can be configured using a `clippy.toml`. Same as with lints, I think
having a `clippy.toml` file inside the root of your project is bad for the same
two reasons.

The solution I came up with was the same as well.

Although, as opposed to lints, your `clippy.toml` will be completely ignored if
you choose to configure the settings with Nix. That is per-check. So if a check
doesn't use the default configuration (see
[Default Settings](#default-settings)), doesn't use the global configuration or
there isn't one (see [Global Settings](#global-settings)), and doesn't define
its own configuration, then it will use a `clippy.toml` if available.

> [!NOTE]
> _If you want to know why that is (you don't have to)._
>
> Because clippy doesn't accept defining `clippy.toml` options over the CLI,
> there must exist a `clippy.toml` somewhere. Where? In the nix store.
>
> The path passed to clippy is that path and, therefore, clippy ignores the
> `clippy.toml` inside your project.
>
> To avoid useless entries, a `clippy.toml` is not generated in the nix store if
> it would be empty. For that reason, a directory containing it also won't
> exist.
>
> The directory in the nix store doesn't exist so it can't be passed to clippy.
> And if no path is passed to it, it uses the default one, which is in the
> project itself.

To configure things which would use `clippy.toml`, use the
`rust-flake-utils.checks.clippy.list.<name>.clippyToml.settings`. It's an
attribute set. Define options the same way you would in your `clippy.toml`,
except with Nix syntax instead of TOML syntax.

## Default Settings

There are default configurations (for lints and `clippy.toml`) which can be
turned off (they're on by default) by setting `...list.<name>.lints.useDefaults`
(`...list.<name>.clippyToml.useDefaults`) to `false`.

The default configurations are just ones that I use. They aren't better the
default ones in clippy by any means, I just like them more.

> [!CAUTION]
> Be careful with using default lint settings!
>
> They are extremely strict. Your codebase almost certainly won't pass. In fact,
> it's not strange at all to get hundreds of errors in a codebase where normal
> clippy would report zero.
>
> On the other hand, my default `clippy.toml` configuration is _just_
> opinionated. It's not possible for a `clippy.toml` configuration to be
> "strict" anyway (that's nonsense).

If `...list.<name>.lints.settings` (`...list.<name>.clippyToml.settings`)
includes a contradictory setting with the default one, the default one is
ignored.

If you like the default configuration, but don't like one option, you can set
`...list.<name>.clippyToml.settings.option-you-dont-like` to `null`, which will
ignore it. For `lints`, instead set the `level` of the lint/group you don't like
to `"allow"`. The rest of the default configuration will remain (assuming you
didn't disable it).

## Global Settings

`rust-flake-utils.checks.clippy.global.lints`
(`rust-flake-utils.checks.clippy.global.clippyToml`) applies to all checks
(individual checks can opt out by setting `...list.<name>.lints.useGlobal`
(`...list.<name>.clippyToml.useGlobal`) to `false`).

If a global setting conflicts with the default configuration, the global setting
takes priority. If a global setting conflicts with a setting defined inside a
check, the global setting is ignored.

If you want to disable the default settings for all checks, you can set
`rust-flake-utils.checks.clippy.global.useDefaults.lints`
(`rust-flake-utils.checks.clippy.global.useDefaults.clippyToml`) to `false`.
Individual checks can override this (by setting
`...list.<name>.lints.useDefaults` (`...list.<name>.clippyToml.useDefaults`) to
`true`).

## Presets

There are some (currently two) common scenarios that I wanted to extract into
presets. Those are base clippy (with no extra settings; name `clippy`) and
"strict" clippy (denies all warnings; name `strict-clippy`).

The names of the presets are reserved and checks can't use those names, even if
the preset is disabled.

They are located in `rust-flake-utils.checks.clippy.presets` and can be enabled
by setting `rust-flake-utils.checks.clippy.presets.presetName.enable` to `true`.

`strict-clippy` is enabled by default, while `clippy` isn't.

## Example

```nix
rust-flake-utils.checks.clippy.list.my-custom-clippy-check = {
    # enable = true; # This is the default
    clippyToml = {
        # useGlobal = true; # This is the default
        useDefaults = false;
        settings.inherent-impl-lint-scope = "module";
    };
    lints = {
        useGlobal = false;
        useDefaults = true;
        settings.rust.groups.unused.level = "allow";
    };
};
```
