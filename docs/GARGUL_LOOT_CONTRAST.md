# Gargul loot-row readability correction

Status: draft PR #122, awaiting in-game visual review. Baseline: published v1.7.1, `8096d5dfbd939ee2266e4a630ce40bea0bf578d4`. No release or merge authorization.

## Verified cause and scope

The affected fields are lib-st Button hit areas with FontStrings parented to the row. In Gargul 8.1.7's bundled lib-st, SetDisplayRows creates a child Button for each cell, but creates col.text with **row:CreateFontString**, not on the cell. DoCellUpdate then applies Gargul's actual class/status RGBA to that row-owned string.

Our shared Scoped dispatcher accepts a Button's .text field as a label and applies the EUI Button primitive. EUI ApplyButton creates a themed BACKGROUND fill covering the entire button. A child frame renders above its parent frame's FontStrings, so even BACKGROUND on this higher cell can cover the lower row text. The thin boxes in the screenshot are styled cell hit areas, not native edit boxes.

The reproduction executes the actual pinned lib-st SetDisplayRows and DoCellUpdate bodies and the actual EUI ApplyButton body through the existing production Gargul/Scoped/Widgets paths. The old adapter fails with GARGUL_ROW_TEXT_OCCLUDED; the candidate passes in all four source combinations. It verifies the fill extent, positive opacity, BACKGROUND layer and higher owning frame level, as well as native color preservation. This is stronger evidence than merely asserting a styling call ran, but remains hosted source simulation rather than live rasterization.

This is an interaction between the generic shared button dispatch and Gargul's specific row-label ownership. It is **not the raised EUI decoration-subtree misclassification** fixed in v1.7.1. No shared helper change is necessary for this correction.

## Minimal implementation

Only installable file changed: EUIAddonSkins/Skins/Gargul.lua.

LootTextCell verifies membership in the **current MasterLooterUI InterfaceItems.Table.Players** instance, its actual rows/cols arrays, the row's table-frame parent and the FontString's row parent. Only default text columns, with no custom DoCellUpdate, bypass generic action-button treatment. The scanner still recurses into legitimate native child controls.

Affected visible cells: Player, Roll, +1, Type, Note and conditionally Votes. Hidden sort-data text cells preserve their native invisibility. Custom equipment and gear-toggle columns retain their existing specialized treatment. Header styling, actual input boxes, actions outside the table, settings, menus, countdowns, icons and all other skins remain unchanged.

The correction adds no RGB/alpha/font write, geometry change, UI object, hook, event, timer, polling, OnUpdate or cache. It does not read player values or change row data, selection, actions or scripts. Membership is revalidated during existing discovery; no name, frame-level or anonymous-frame ownership heuristic is used. Known protected controls and secret parent handles are guarded.

The previous Gargul near-black-font correction could not solve this mechanism: changing an RGBA does not remove a surface above the text. The new fix preserves original class and status colors rather than forcing white text. No generic edit-box brightening is introduced.

## Source revisions

| Source | Revision |
|---|---|
| Gargul v8.1.7 (screenshot) | f1f1b84ff1465efff820f3b09cc852d3533e335d |
| Gargul v8.1.9 (latest checked 2026-12-25) | e337b7f56349a7fbb14295ad6b658a0a5e3ebed5 |
| EllesmereUI v10.1.3 | 1672b1986352477bc9f81051ebc4459a81070351 |
| EllesmereUI v10.2.3 (latest checked 2026-12-25) | c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a |

Reviewed Gargul Classes/MasterLooterUI.lua, Classes/RollOff.lua, Libs/lib-st/Core.lua and Interface/Interface.lua. The three key Gargul files are byte-identical between 8.1.7 and 8.1.9. The source runner records their exact SHA-256 hashes and EUI engine hashes in its measurement artifact; no upstream material is installed or modified.

[Native cell construction and update](https://github.com/papa-smurf/Gargul/blob/f1f1b84ff1465efff820f3b09cc852d3533e335d/Libs/lib-st/Core.lua) · [Native roll/class-color data](https://github.com/papa-smurf/Gargul/blob/f1f1b84ff1465efff820f3b09cc852d3533e335d/Classes/RollOff.lua) · [EUI button fill](https://github.com/EllesmereGaming/EllesmereUI/blob/c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua).

## Regression and performance evidence

Measurement implementation commit: `4aed31a5b22b161356365f367ea092da52bdda34`; [source/package workflow](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/51805651079). Final documentation commit is revalidated separately; final commit and artifact links are maintained on PR #122.

Four exact-source combinations, each with a published failing control, candidate functional assertions and five fresh-state matched trials. A benchmark-only flag allows the known incorrect old fill to be timed; it does not count as a functional pass or bypass other protections.

Covers first construction/fresh Lua state, repeated refreshes, native repopulation and cleared cells, semantic class/status colors and alpha, normal/hover/click/disabled states, themes, new rows, native children of handled cells, non-member and ordinary labels, parent revalidation, disabled skin, protected controls and combat recovery. The existing entire Gargul control suite is reused: input geometry, native edit path, utility icons, dropdowns, pooled foreign-owner cleanup, theme updates and independent roll window remain asserted. Cells stay native Buttons; no keyboard/focus/input script is added to them. Actual keyboard/caret behavior in unchanged edit boxes remains native.

Representative Gargul 8.1.7 / EUI 10.2.3 totals, milliseconds:

| 1,000 operations | Published median ms (range) | Candidate median ms (range) |
|---|---:|---:|
| native_refresh | 11.620 (11.440–12.123) | 11.577 (11.562–12.055) |
| refresh | 363.771 (357.817–380.744) | 301.184 (299.011–310.867) |
| theme | 365.607 (359.152–378.789) | 307.332 (305.882–312.469) |

Native update churn is identical on both sides: 5,140.852 KiB per 1,000 synthetic data rebuilds, with zero skin scans. Candidate full-refresh churn is 56,407.445 versus 79,751.195 KiB with GC stopped; this is transient allocation, not retained growth. Post-GC deltas match: 0.617 KiB (refresh) and 0.492 KiB (theme), including measurement bookkeeping. Warm frames, textures, fonts and hooks grow by **zero** in all measured workloads.

The baseline does incorrect per-cell cosmetic work, explaining part of the timing difference. These totals include the existing window/fixture work and do not establish live FPS gains. No performance rewrite was made. Existing full refreshes still traverse their owned window; ordinary native row-data refreshes gain no new callbacks or traversal.

The tests reuse production shared helpers. Only EUI ApplyButton is executed from the engine; its border/theme-registration services, WoW frame renderer and native template services are modeled. Geometry/layer assertions cannot certify actual pixel output, class-color contrast on every user background, protected execution or live taint safety.

## Packaging and validation

The branch workflow runs the required exact-source negative/positive matrix, full available Lua regression suite and normal packaging/catalog checks. Only Gargul.lua may differ in the installation tree; shared helpers, other adapters, defaults and version metadata stay byte-identical to main.

The installable artifact must contain exactly 88 files under one EUIAddonSkins folder. Every entry is compared against the exact final commit, then a separate job downloads the artifact and repeats all 88 file comparisons. Final checksum, CI results and download link are recorded on PR #122. Metadata remains 1.7.1; this is an untagged test build.

Optional sources missing from the ordinary suite remain skips, not fresh exact-source passes: Spy SharedMedia, Details native geometry/persistence and SPF source-specific lifecycles where their external pins are not supplied. Gargul/EUI sources are mandatory in the dedicated job. No claim is made that every supported upstream addon was run in a game client.

## In-game review

After /reload, open the master-looter window and populate rolls. Check player names, rolls, +1, MS/OS, notes and votes with different classes/statuses. Hover and select rows, clear/repopulate, resize/scale and change EUI theme; text must remain fully visible without changing its semantic color. Confirm equipment icons, row clicks/tooltips, award actions and ordinary Note/Timer inputs retain their behavior. Reopen after combat and verify no Lua/taint error.

Do not force all text white if a remaining issue is reported; inspect the actual field and rendering layer. Further visual acceptance is required before integration. No merge, tag, version bump or publication is part of this task.
