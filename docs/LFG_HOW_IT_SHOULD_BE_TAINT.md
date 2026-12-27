# LFG How It Should Be: native search ownership investigation

Status update, 2026-12-27: the user tested df056c8 in WoW Forever and reports normal LFG usage works without the prior Lua error so far. The ownership correction is preserved by the [visual harmonization follow-up](LFG_HOW_IT_SHOULD_BE_HARMONIZATION.md). This is user-reported live evidence, not comprehensive taint certification; the revised candidate still requires in-game approval. Production remains v1.7.1. The investigation and original validation gate below are retained as historical evidence.

## Evidence and attribution

The user reported `ADDON_ACTION_BLOCKED`, attributed to EUIAddonSkins, through native `LFGBrowseCategoryButton_OnClick` -> `LFGBrowse_DoSearch` -> `C_LFGList.Search`. The user subsequently confirmed: **category selection works with only this skin disabled after a fresh reload**. This isolates an enabled-skin interaction, but does not identify the first tainted variable or exclude an interaction with another addon.

The concrete defect in reported candidate `b45ba3ccf012c4da167246980945d8d55030f904` is an ownership escape in `Skins/LFGHowItShouldBe.lua`: `Borrowed` passed native category/activity and other native dropdowns through `Explicit`; `Explicit` populated `menuOwners`; `MenuDescription` and `MenuProxy.OnShow` accepted that allowlist in addition to true addon ancestry. Consequently the adapter applied EUI's Dropdown primitive, post-hooked native `RegisterMenu`, added shared initializers/resetters to native descriptions, and enrolled native popup lists.

This mutation is **verified**. It violates the desired native secure-state boundary even though the fields report unprotected. Its role as the first taint entry point is **probable, not proven**. Available evidence cannot distinguish the Dropdown primitive's field/region writes from description preparation as the first contaminated operation. The candidate removes both for these native fields rather than guessing which write is sufficient. There is no live taint log, WoW process or native secure-execution engine available in the hosted test environment.

### Exact native ordering

Pinned source: [Gethe/wow-ui-source `440c243e015489ff216f2f57a92530ee10643c2d`](https://github.com/Gethe/wow-ui-source/tree/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns). The reported stack's line numbers match this snapshot; that correspondence is not proof of the installed client's exact source revision.

* [Browse.lua 1054–1105](https://github.com/Gethe/wow-ui-source/blob/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns/Blizzard_GroupFinder_VanillaStyle/Blizzard_LFGVanilla_Browse.lua#L1054): native category `SetSelected` calls `self:SetValue`, which stores `selectedCategoryID` and calls `SetupDropdown` again, **before** calling `LFGBrowseCategoryButton_OnClick` at 1065. That callback resets activities and invokes search at 1104. Search at 345 reads category/activities and invokes the protected API.
* [DropdownButton.lua 178, 237–264](https://github.com/Gethe/wow-ui-source/blob/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns/Blizzard_Menu/DropdownButton.lua#L237): shown `SetupMenu` immediately generates and registers a new description. The adapter's `RegisterMenu` post-hook therefore runs inside that native category responder, before search. This is not merely decoration after popup display.
* [Menu.lua 903–934](https://github.com/Gethe/wow-ui-source/blob/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns/Blizzard_Menu/Menu.lua#L903) and [MenuTemplates.lua 137](https://github.com/Gethe/wow-ui-source/blob/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns/Blizzard_Menu/MenuTemplates.lua#L137): the menu pick reaches the responder through `securecallfunction`. This API is not evidence that addon-mutated native state is secure.
* Production `Menus.lua:PreparePopupDescription` recursively adds `AddInitializer`/`AddResetter` closures; `BindPopupList` styles the compositor for an enrolled owner. These helpers do not themselves replace Search or the native responder. The erroneous opt-in belongs to this adapter; no shared helper change is justified by current evidence.

The authoritative target ZIP is v1.9.24, SHA-256 `f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c`. Target `ActivityMenu.lua` independently augments native activity/category labels; `AutoSearch.lua` independently observes activities and post-hooks `C_LFGList.Search`. These are upstream behavior, not changes made by this skin, and remain untouched. Their presence is relevant to a possible interaction. No live search is sent by the fixture.

EUI v10.2.3 `c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a` was reviewed: its public Dropdown primitive changes cosmetic regions and field state; its own GroupFinderForever adapter also has native styling paths. Neither source inspection nor the user isolation result establishes EUI alone as the cause. The target's own EUI-setting integration is unchanged. No EUI, Blizzard or target source is patched.

The native-dropdown allowlist is absent from initial `f92eeb1`; it is present in `b45ba3c`. Published v1.7.1 has no LFG How It Should Be skin. Thus this **verified enrollment defect** is introduced by PR #125's expanded borrowed-control coverage, not established as a production v1.7.1 or LFG Forever defect. Existing LFG Forever uses its independent root ancestry and does not enroll native finder fields; dedicated foreign-native popup assertions and its two supplied-build CI checks remain required.

## Minimal correction

Only `EUIAddonSkins/Skins/LFGHowItShouldBe.lua` changes at runtime:

1. Remove the `menuOwners` allowlist. Description preparation and popup enrollment require actual owned-root ancestry.
2. Remove explicit styling of native Browse Category/Activity, listing Playstyle/Voice Chat/Group Role, and Who Filter dropdowns. `Explicit` also rejects future unowned dropdown requests before creating state.
3. Keep target-owned dropdowns, check indicators, owned popups, list opacity, headers, navigation artwork, text semantics and interactions unchanged. Keep existing cosmetic host/panel and non-dropdown controls; they are not expanded in this pass.

Some native dropdown fields and their popups consequently retain native chrome. This is a deliberate security-first coverage reduction, not a new visual design. Generic native-host traversal remains prohibited. No Search hooks/wrappers, native callback replacement, securecall workaround, new event subscriptions, timers, polling, concealment or error suppression are added. Shared helpers, LFG Forever and release metadata remain byte-identical to the reported candidate.

Already installed hooks cannot be removed by switching ZIPs or toggles within the running session. **Install, then reload before testing.**

## Reproducible tests and results

`scripts/test_lfghowitshouldbe_native_boundary.py` verifies pinned source hashes, executes the exact native Category SetupDropdown/GetValue/SetValue/click/search and Dropdown RegisterMenu/SetupMenu/GenerateMenu/GetMenuDescription bodies, and loads the **actual production Widgets.lua and Menus.lua**, actual adapter, and target constructors. Native renderer/services and `securecallfunction` are isolated; the latter is an ordinary function call in hosted Lua and cannot model taint.

The native category responder is invoked without replacing its selection logic. The test records the resulting native Search arguments, runs 100 warmup + 1,000 selections, and checks method identity, no native shared-helper enrollment, no added native menu initializers/resetters, unchanged field artwork, and native-popup ownership rejection. It also confirms an owned menu still receives real helper initializers/resetters without altering selected state. `b45ba3c` fails the new **native RegisterMenu identity** regression; candidate and native control pass in five fresh-state trials. This is negative ownership regression evidence, not reproduction of ADDON_ACTION_BLOCKED.

Local hosted results, five trials; total milliseconds for 1,000 warmed category responder/search operations:

| Configuration | Median [min–max] ms | GC-stopped allocation KiB | Settled delta KiB | New frames |
| --- | ---: | ---: | ---: | ---: |
| Native target, no skin | 8 [7–10] | 2054.813 | -0.188 | 0 |
| Reported b45ba3c | 22 [19–25] | 3347.125 | 42.000 | 0 |
| Boundary candidate | 8 [6–12] | 2054.813 | -0.188 | 0 |

The 14 ms/batch reduction is about 14 microseconds/selection in this model; native and candidate timing ranges overlap. The baseline's one-GC residual is not proof of an unbounded live leak. Candidate churn matches the native description-generation workload. Local clock resolution is approximately 1 ms; these are not FPS or client memory measurements.

The broader source suite passes five matched native/initial/candidate trials, native original/dark/classic themes, late initialization, menus, source-owned filters/rows, combat deferral, disable/re-enable and 5,000 mixed cycles. Candidate warm totals: 704 frames, 2,107 textures, 531 FontStrings, 1,001 hooks in the whole fixture, versus historical b45ba3c 709/2,127/531/1,006. No UI-object or hook growth after warmup; settled mixed delta 0.422 KiB. Totals include source UI and test controls, not pure adapter allocations. Warm OnShow repeats perform zero traversal/cosmetic writes. No data-update/idle hook is added.

All 69 available general Lua suites and package validation pass locally: 89 installable files, one addon folder, version 1.7.1 unchanged. Conditional general-suite skips (not passes): BugSack exact source, Spy SharedMedia, Details native geometry/persistence, and SPF external source suites. Dedicated PR CI additionally supplies LFG Forever 2.6.0/2.12.0 and pinned new-addon/EUI sources. CI status and exact candidate/package identity are recorded in the PR rather than self-referencing this document's commit.

Machine-readable evidence: `LFG_HOW_IT_SHOULD_BE_TAINT_EVIDENCE.json`. Historical visual evidence remains in the previous overhaul report and is explicitly superseded for native dropdown coverage.

## Isolation matrix and live gate

| Configuration | Evidence available | Live outcome |
| --- | --- | --- |
| Target without EUI AddonSkins | Native contract control passes; exact-source target constructors run | Not independently tested here |
| Published v1.7.1 + target | No new adapter exists in published baseline; shared-source review only | Not supplied |
| Reported b45ba3c, skin enabled | New ownership regression fails | User reports blocked category Search |
| Reported build, only this skin disabled, fresh reload | Owned gating covered in general fixtures | User confirms category selection works |
| Candidate, skin enabled | Ownership and native argument contracts pass | **Pending; blocker remains** |
| LFG Forever absent/present | Independent registration, native popup exclusion and foreign ownership fixtures; both supplied-build CI | Exact blocked interaction with both addons not tested live |
| Shared menu styling absent/present | Native control vs candidate/b45 with real helper; owned opt-in retained | No global helper disable performed in client |

### In-game confirmation procedure

1. Install the exact candidate ZIP, close other finder menus and `/reload` out of combat. Keep a safe test character; no listing/post/invite action is needed.
2. Open LFG How It Should Be and select Dungeons, another available category, then Dungeons again. Select/reset an activity and perform a normal search. Confirm results arrive and no ADDON_ACTION_BLOCKED occurs. Repeat closing/reopening and another `/reload`.
3. Confirm owned Playstyle/Role/Languages menus, check states, filters, rows and both columns still work. Native Category/Activity and other excluded dropdowns may visibly retain native artwork.
4. Repeat with LFG Forever disabled, then enabled if the installed addons permit coexistence; do a fresh reload for each. Check the ordinary Blizzard finder path too. Repeat after a theme/scale change and after leaving combat; never attempt an insecure protected-action workaround.
5. If the error persists, stop cosmetic work. Compare this skin disabled + fresh reload again. Optional diagnostic logging is `/console taintLog 2` followed by reload and the minimal reproduction, then `/console taintLog 0` after capture. Supply the first EUIAddonSkins-tainted access from `Logs/taint.log`, not just the terminal blocked stack; logs may contain character/UI information, so review before sharing. No diagnostic addon hooks are required.

Only a successful fresh-client reproduction test can clear this gate. If it still fails, the remaining native cosmetic/control boundaries and upstream interactions require further attribution; this candidate must not be described as a completed taint fix or integrated for release.
