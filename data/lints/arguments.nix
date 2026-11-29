# SPDX-License-Identifier: GPL-3.0-or-later
# SPDX-FileCopyrightText: Stefan Rankovic <stefi.rankovic@proton.me>

{
    extraLib,
    lib,
    list,
}:

let
    # `list`, but every category's groups and lints are extracted into the same attribute set.
    extractedList = builtins.mapAttrs (
        category:
        assert builtins.isString category;
        { groups, lints }:
        assert builtins.isAttrs groups;
        assert builtins.isAttrs lints;
        lib.attrsets.unionOfDisjoint groups (
            lib.zipAttrsWith (
                lintName:
                assert builtins.isString lintName;
                candidates:
                assert builtins.isList candidates;
                let
                    best = builtins.foldl' (
                        { priority, ... }@a:
                        let
                            aPrio = priority;
                        in
                        assert builtins.isInt aPrio;
                        { priority, ... }@b:
                        let
                            bPrio = priority;
                        in
                        assert builtins.isInt bPrio;
                        if bPrio > aPrio then b else a
                    ) (builtins.head candidates) (builtins.tail candidates);
                    tiesWithBest = builtins.filter (
                        { priority, ... }:
                        assert builtins.isInt priority;
                        priority == best.priority
                    ) candidates;
                in
                if (builtins.length tiesWithBest) == 1 then
                    best
                else
                    throw ''
                        ${extraLib.cfgName}: lint configuration contains ${toString (builtins.length tiesWithBest)} lints in the same category (${category}), with the same name (${lintName}), and which have the same priority (${toString best.priority}).

                        help: Consider removing ${
                            toString ((builtins.length tiesWithBest) - 1)
                        } instances of the lint. Maybe you duplicated it by mistake?
                        help: Consider moving one of the ${
                            toString ((builtins.length tiesWithBest) - 1)
                        } instances of the lint to another category and removing the rest. Maybe you put ${
                            if (builtins.length tiesWithBest) == 2 then "it" else "them"
                        } in this category by mistake?
                    ''
            ) (builtins.attrValues lints)
        )
    ) list;
    # `extractedList`, but all lints and groups are in the top level attribute set (their names are prefixed with `category::`).
    cliAttrs = lib.attrsets.unionOfDisjoint (extractedList.rust or { }) (
        let
            extractedListNoRust = removeAttrs extractedList [ "rust" ];

            # log - lint or group
            logPairs = builtins.concatLists (
                builtins.attrValues (
                    builtins.mapAttrs (
                        categoryName:
                        assert builtins.isString categoryName;
                        categoryLints:
                        assert builtins.isAttrs categoryLints;
                        map (
                            logName:
                            assert builtins.isString logName;
                            {
                                name = "${categoryName}::${logName}";
                                value = categoryLints.${logName};
                            }
                        ) (builtins.attrNames categoryLints)
                    ) extractedListNoRust
                )
            );
            groupedByLogName = builtins.groupBy (
                { name, ... }:
                assert builtins.isString name;
                name
            ) logPairs;
            duplicates = builtins.filter (
                logName:
                assert builtins.isString logName;
                (builtins.length groupedByLogName.${logName}) > 1
            ) (builtins.attrNames groupedByLogName);
        in
        if duplicates == [ ] then
            builtins.mapAttrs (
                _: logValues:
                assert builtins.isList logValues;
                (builtins.head logValues).value
            ) groupedByLogName
        else
            throw ''
                ${extraLib.cfgName}: `custom-clippy` lint configuration contains lints/groups with duplicate names across categories.
                The duplicated names are (each name is prefixed and suffixed by the ` character):
                ${lib.concatMapStringsSep "\n" (
                    duplicateName:
                    assert builtins.isString duplicateName;
                    "   - `${duplicateName}`"
                ) duplicates}
                This could've been caused by, for example, this attribute set:
                {
                    foo.":bar" = 1;
                    "foo:".bar = 2;
                }
                Because that would attempt to produce:
                {
                    "foo:::bar" = 1;
                    "foo:::bar" = 2;
                }
            ''
    );
    # `cliAttrs`, but now a list sorted by priority (lesser priority goes first). The `priority` field doesn't exist anymore.
    cliListAttrs =
        let
            raw = lib.mapAttrsToList (
                logFullName:
                assert builtins.isString logFullName;
                { level, priority }:
                assert builtins.isString level;
                assert builtins.isInt priority;
                {
                    inherit level logFullName priority;
                }
            ) cliAttrs;
            sorted = lib.sort (
                { priority, ... }:
                let
                    aPrio = priority;
                in
                assert builtins.isInt aPrio;
                { priority, ... }:
                let
                    bPrio = priority;
                in
                assert builtins.isInt bPrio;
                aPrio < bPrio
            ) raw;
        in
        map (
            elemAttrs:
            assert builtins.isAttrs elemAttrs;
            removeAttrs elemAttrs [ "priority" ]
        ) sorted;
    # `cliListAttrs`, but now elements aren't attribute sets anymore.
    cliList = map (
        { level, logFullName }:
        assert builtins.isString level;
        assert builtins.isString logFullName;
        "--${level}=${logFullName}"
    ) cliListAttrs;
in
{
    asList = cliList;
    asString = builtins.concatStringsSep " " cliList;
}
