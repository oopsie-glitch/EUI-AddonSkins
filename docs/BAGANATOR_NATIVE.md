# Baganator native skin feasibility — version 870

## Result: do not add a duplicate/private provider

The requested integration cannot be implemented through the currently exported
Baganator API while meeting the task's constraints. Baganator 870 already ships
a native **Ellesmere UI** skin, internal key `ellesmereui`. Do not duplicate,
rename, replace or modify that built-in, and do not substitute an always-on
external skin listener.

This branch is an investigation-only draft. No runtime, catalogs, settings,
SavedVariables or existing skin selection has changed. No prototype is advertised
as implemented and no unchanged runtime ZIP is presented as a Baganator build.

## Verified current author source

- [Author's Baganator 870 release](https://www.curseforge.com/wow/addons/baganator/files/9826681),
  published 2026-11-26.
- Official CDN package:
  https://edge.forgecdn.net/files/9826/681/Baganator-870.zip
- Size: 442,348 bytes.
- SHA-256: `0115c8f6afa673c80e29d2b4a63443c304447e75f42f6c6a49197b7436d8a003`.
- TOC version: 870. Common interfaces include Retail 120105 and Forever 16001.
  The author's distribution metadata lists this same file for both clients.
- TOC loads the common Skins/Initialize.lua and Skins/EllesmereUI.lua.
  This verifies the shipped source path for both clients, not actual in-game
  compatibility with an unknown installed older version.

Download and inspect only in a read-only GitHub Actions job. No upstream Lua is
executed, redistributed, committed or printed wholesale in logs. The checksum
and source/API contracts are asserted by scripts/inspect_baganator_native.py.
Public metadata pages can return 403 from hosted runners; the verified official
public CDN is accessible. No blocked redistribution mirror is used.

## Public versus private interfaces

| Mechanism | Current source | Ownership / limitation |
| --- | --- | --- |
| Public current selection | API/Main.lua: Baganator.API.Skins.GetCurrentSkin | Reads current native skin |
| Public existing regions | API/Main.lua: Baganator.API.Skins.GetAllFrames | Inventory of registered skin regions |
| Public future regions | API/Main.lua: Baganator.API.Skins.RegisterListener(callback) | Additive callbacks; not native dropdown registration |
| Compatibility export | Skins/Initialize.lua: Baganator.Skins | Exposes AddFrame only; does not expose RegisterSkin |
| Native registration | Skins/Initialize.lua: addonTable.Skins.RegisterSkin | Private addon namespace |
| Built-in provider | Skins/EllesmereUI.lua | Native label Ellesmere UI / key ellesmereui |

The private registration signature is `label, key, initializer, skinner,
constants, options, autoEnable`. Its existence is not permission to extract the
private namespace or patch upvalues. The public API provides no selectable skin
registration/removal contract. The author's historical example only documents
listeners and GetAllFrames; it does not establish otherwise.

Reference:
[author skin example, ffca5cb](https://github.com/TheMouseNest/Baganator-Example-Skin/tree/ffca5cb4e20a499a79127eef008e8daff9b7515d).
It is dated 2024-08-12 and is not used as a substitute for current source.

## Native lifecycle and appearance

The current native manager observes SettingChanged/CURRENT_SKIN and regenerates
frame groups; its skin-manager file contains no ReloadUI call. This is
source-level evidence of dynamic switching, not an in-game guarantee covering
every storage frame or dependency. Provider initialization and autoEnable policy
are upstream-managed. Do not promise installation/update itself cannot affect
an existing upstream selection without verifying that client's exact version.

The bundled EUI provider checks EllesmereUI availability and registers through
EllesmereUI.RegisterSkin. It does not depend on EUIAddonSkins. Its region handlers
include item/icon buttons, container frames, search/edit boxes, normal/top/side
tabs, scrollbars/arrows, checkboxes, sliders, insets, corner widgets, dropdowns,
dividers and dialogs. This is native implementation coverage, not this project's
visual approval or proof of every category/semantic-state path.

A second provider with the exact requested label EllesmereUI would overlap the
built-in purpose, whose existing display label includes a space. Gating or
renaming that built-in to require both addons would violate the instruction not
to alter native skins. A listener that applies after other selected skins also
violates selectable ownership and does not establish reversible restoration.

## Safe alternatives — require user direction before runtime implementation

1. **Use Baganator 870's built-in Ellesmere UI skin.** Lowest maintenance and
   no EUI AddonSkins runtime work. It requires EllesmereUI, not this project's
   addon. Preserve native settings and select it deliberately in Baganator's
   own appearance/skin control. Verify the installed version, availability,
   switching, persistence and native functionality in-game.
2. **Request a supported external native skin API from Baganator's author.**
   It should expose provider registration/availability/removal, collision handling,
   late-load behavior and switching/cleanup contracts. Then a distinct provider
   can be designed without mutating the built-in or private tables.

Do not implement private registry insertion, global inventory interception,
automatic selection/profile migration, or RGB/geometry enforcement to work
around this API boundary.

## Validation and limits

Full existing Lua regressions and package validation run on this documentation/
tooling-only draft. Pinned author-package source checks independently verify the
common Retail/Forever TOC, exported API boundary and bundled provider identity.
No runtime feature was added, so no new UI objects, hooks, item-update callbacks
or inventory workload is introduced by this branch.

No Baganator performance benchmark, source-executed UI switching fixture or
live-client safety result is claimed. A prototype install ZIP would be misleading
until supported registration is available or an alternative is approved.

Live checklist for the existing built-in: explicitly select its native entry;
switch to Blizzard/Dark and back; reload/login; bags/bank/offline characters;
single/category layouts; search/sort/filter; item quality/search overlays,
drag/drop, tooltips and Syndicator; theme/accent, large inventories and combat.
This is not a claim those checks have already passed.

Keep this draft isolated from RareScanner #109, AtlasLoot #105 and other work.
No merge, version bump, tag or publication.
