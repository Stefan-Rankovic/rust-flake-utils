# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    groups = {
        cargo = { };
        complexity = { };
        # `correctness` is `deny` by default
        nursery = { };
        pedantic = { };
        perf = { };
        restriction = { };
        style = { };
        suspicious = { };

    };
    lints = {
        cargo = {
            cargo_common_metadata.level = "warn"; # Annoying
            multiple_crate_versions.level = "warn"; # Impossible to avoid
        };
        restriction = {
            # K - "I don't know what this does"
            # N - "Nothing wrong with this" / "I prefer the other way"
            # T - "Probably temporary code"
            big_endian_bytes.level = "allow"; # N
            dbg_macro.level = "warn"; # T
            default_union_representation.level = "allow"; # K
            implicit_return.level = "allow"; # N
            inline_asm_x86_att_syntax.level = "allow"; # K
            inline_asm_x86_intel_syntax.level = "allow"; # K
            let_underscore_must_use.level = "warn"; # T
            little_endian_bytes.level = "allow"; # N
            missing_docs_in_private_items.level = "warn"; # T
            missing_inline_in_public_items.level = "allow"; # Possible loss in performance when following lint
            missing_trait_methods.level = "allow"; # N
            mod_module_files.level = "allow"; # N
            non_ascii_literal.level = "allow"; # N
            panic.level = "warn"; # T
            panic_in_result_fn.level = "warn"; # T
            partial_pub_fields.level = "allow"; # N
            print_stderr.level = "warn"; # T
            pub_use.level = "allow"; # N
            pub_with_shorthand.level = "allow"; # N
            question_mark_used.level = "allow"; # N
            redundant_type_annotations.level = "allow"; # N
            ref_patterns.level = "allow"; # N
            rest_pattern_accessible_field.level = "allow"; # N
            semicolon_outside_block.level = "allow"; # N
            separated_literal_suffix.level = "allow"; # N
            single_call_fn.level = "allow"; # N
            todo.level = "warn"; # T
            unreachable.level = "allow"; # N
            use_debug.level = "warn"; # T
        };
        suspicious.blanket_clippy_restriction_lints.level = "allow";
    };
}
