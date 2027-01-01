# LFG How It Should Be: visual harmonization after the native-menu correction

Baseline: `df056c8ab02b2862f0fd38b442db945f9ae06a5d`, PR #125. Source: authoritative v1.9.24 attachment, SHA-256 `f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c`. Forever / Interface 16001. Release metadata remains v1.7.1.

The user reports df056c8 works during normal usage without the previously reported protected-search error so far. That is valuable live evidence for the ownership correction, not certification of every secure interaction. This follow-up retains the correction without weakening any native-menu boundary. Await visual and functional approval of this candidate before integration.

## Investigation and design decisions

The [complete source inventory](LFG_HOW_IT_SHOULD_BE_OVERHAUL.md) and [taint investigation](LFG_HOW_IT_SHOULD_BE_TAINT.md) were reviewed before changes. LFG Forever's independent matte surfaces, restrained borders, native colors and control ownership remain the design reference. Its runtime is unchanged. The target's two-column layout, native geometry, labels and workflow are not copied from LFG Forever.

### Upper search/header slice

`Browse.lua:BuildPanel` creates an addon-owned anonymous sibling under LFGBrowseFrame, anchored TOPLEFT at (4,-21), BOTTOMRIGHT to the raised owned panel's TOPRIGHT. Its original gradient is **OVERLAY, sublevel 7**, at the native Browse frame level. The baseline correctly hid that gradient, but drew its replacement at BACKGROUND/-8. That loses the source's covering-layer contract: other host art can remain visible above it. This is a source-backed layering defect consistent with the screenshot; hosted tests cannot independently reproduce client rasterization.

The replacement for this exact already-verified owned slice now uses OVERLAY/7, matching the original. No new frame, size, anchor or frame-level write is added. The raised main panel still uses its existing direct opaque BACKGROUND/-8 backing at the owned panel's higher level; it is not moved to a lower child. Other headers stay at their own background layer. Native Category/Activity fields, descriptions and search callbacks remain untouched.

### Groups / Players / conversation headings

`Listings.lua:CreateListingPane` creates an owned header, native title, collapse/expand textures and sort controls. The baseline replaced the header artwork with the same flat RGB as the surrounding panel, leaving little separation. The candidate uses a slightly lighter shade derived from the current panel RGB (1.16 times, clamped), plus a single 1-UI-pixel bottom separator using current accent RGB at 22% alpha. Titles, semantic colors, sort labels/arrows, collapse controls, fonts and hit areas are unchanged. This is not a new whole-window top accent bar or a border around each row.

### Class / role filters

`Browse.lua:MakeFilterButton` creates a full-size BACKGROUND border, inset BACKGROUND/1 fill and HIGHLIGHT wash. `ShowFilterSelection` rewrites those color textures as choices change. `MakeClassBar` exposes `isClassFilter` and `classIcon`; `MakeRoleBar` exposes `icon` and `disabledSlash`. Both are actual addon-owned descendants. The baseline classified fill/border controls as semantic and only multiplied the border tint; their large brown centers remained.

Only those two verified filter shapes receive the new treatment. Their native center is alpha-suppressed and replaced with one opaque theme-panel-colored texture at BACKGROUND/2, anchored to the original inset fill. The native state-colored border remains visible around it, retaining inclusion/exclusion/selection meaning. A restrained white 6% HIGHLIGHT replaces the decorative brown wash. Native class/role icons, slashes, colorblind inclusion marks, enabled/disabled alpha, hover activation and click scripts remain authoritative. Other fill/border controls and theme previews are unchanged.

No state-setter hooks are introduced. Native `SetColorTexture` updates continue on the suppressed original center and on the visible semantic border. They neither recreate the replacement nor require a skin refresh. The replacement stays behind ARTWORK icons and OVERLAY indicators. UI scaling follows the original fill's anchors; the native button dimensions and hit areas do not change. Both added textures are reused and hidden on disable; tracked native alpha and border tint are restored.

### Empty refresh square

The user's read-only diagnostic identified **the target-owned `LFGEnhanced.BrowseLanguageRefreshButton`**, not LFGBrowseFrame.RefreshButton. Its original icon (file ID 851904, ARTWORK/5) exists with alpha 0. The button's fill/hover still have alpha 1. Thus missing asset and disabled-state-only explanations are insufficient; the icon itself is hidden.

`AutoSearch.lua:AttachAutoSearch` creates this exact anonymous button, anchors it to the native refresh control, and creates a 16x16 ARTWORK/5 refresh texture. That source changes the icon's anchor on press/release, not its alpha. The existing public Button keep list protects a discovered region from subsequent stripping but does not restore a region already at alpha 0. EUI's public Button setup is idempotent and can also preserve earlier setup state. The first writer responsible for the live alpha 0 is **not established**; the candidate does not invent an attribution to EUI or the target.

At the existing validated completed-discovery boundary, after applying the Button primitive, restore this identified original icon to alpha 1 if necessary, with an original-alpha snapshot for disabling. Keep its file, dimensions, position, native press/release scripts and click callback. No replacement graphic, new hook, timer, SetAlpha post-hook, search callback or disabled-state override is added. Parent/button native visibility and disabled semantics still apply. The test executes the pinned public Button helper and checks its keep registry after restoration.

### Right-side navigation and dark rows

The three original side tabs are Blizzard-owned; the raid launcher is created by the target with LargeSideTabButtonTemplate. The baseline already handles verified decorative regions and a thin selected accent while preserving Icon/IconMask and native state transitions. The pinned native Mainline/Blizzard_LFGVanilla_ParentFrame.xml assigns Interface/ICONS/INV_SideTab_GroupFinder_c60, INV_SideTab_GroupBrowsing_c60 and INV_SideTab_WhoList_c60; Browse.lua assigns INV_Misc_GroupNeedMore to the raid launcher. Some colorful framing is part of that icon artwork. There is no verified separate decorative region that can be removed without cutting/replacing the navigation symbol. **No additional native navigation mutation or icon cropping is introduced**. This visible difference is intentional, including the owned raid launcher's source icon.

`Listings.lua` sets inactive/delisted/ineligible row alpha. Existing tests exercise dimmed and active rows and preserve class text RGBA and click identity. No text brightening, row-alpha override or extra routine listing-update callback is introduced. Matte row/panel backing and previous native-result masking remain intact. Very dark inactive entries can therefore remain intentional native semantics.

## Final coverage and safety matrix

This matrix supersedes historical claims of native-dropdown coverage. Unchanged entries were reviewed against the original inventory; they are not claimed as new polish.

| Significant subsystem | Final classification | Candidate treatment / boundary |
| --- | --- | --- |
| Main host/title/close/drag/resize | Skinned, baseline only | Existing narrowly verified shell/chrome profile; native behavior/geometry unchanged |
| Raised two-column body / footer backing | Skinned | Existing opaque same-frame masking preserved |
| Source-owned upper header sibling | Skinned | Correct original covering layer, matte RGB |
| Top class tray / pane filter bars | Skinned | Existing opaque owned surfaces retained |
| Groups / Players / conversation pane headers | Skinned | Derived matte heading shade + subtle single separator |
| Column titles/sort controls / collapse icons | Skinned surrounds; intentionally native interaction/art | No generic boxed buttons, callback or positioning changes |
| Class/role filter centers and hover | Skinned | Verified constructor shapes only; no setter hooks |
| Class/role/filter semantic border, slash and inclusion marks | Intentionally native | Native selected/excluded/disabled changes preserved |
| Native Browse category/activity dropdowns and popups | Excluded for security/ownership | No EUI primitive, RegisterMenu hook, description mutation or popup enrollment |
| Target Playstyle / Languages / player Role fields and owned menus | Skinned | Existing ancestor ownership and compositor lifecycle unchanged |
| Native stock Refresh / Options buttons | Skinned, baseline exact cosmetics only | No new discovery or callbacks; native icons/actions unchanged |
| Target-owned enhanced refresh button | Skinned | Restore hidden source icon after completed styling; native visibility/search untouched |
| Level inputs / target-owned filters | Skinned | Existing input handling, caret, spacing and geometry unchanged |
| Group/player row surfaces, separators, hover and scrolling | Skinned, baseline only | Existing compact matte treatment and scrollbars |
| Names/class colors, role/status/action icons, eligibility/selection | Intentionally native | No routine update hooks, recoloring or alpha changes |
| Native three side tabs | Intentionally native icon artwork; baseline cosmetic surround | No new secure/control mutation; baked icon framing retained |
| Target raid navigation launcher | Skinned surround; intentionally native icon artwork | Source artwork/hit area/tooltip/state retained |
| Footer controls, unread glow and result count | Skinned surrounds; intentionally native status content | Existing callbacks and semantic glow preserved |
| Details, conversations, detached notes and roster drawer | Skinned surrounds | Existing verified roots; roster values, cooldown/status art and links remain native |
| Settings pages / editors / controller windows | Skinned | Existing independent roots and lazy completion; no unrelated redesign |
| Settings theme previews / validation / focus indicators | Intentionally native | Preserve semantic artwork and values |
| Raid planner window/toolbar/share menu | Skinned | Existing owned menus and matte shell unchanged |
| Raid slots/spec/coverage/ghost/assignment feedback | Intentionally native | No canvas fills or assignment logic changes |
| Native creation pages / Back/Post / fields | Skinned baseline exact surfaces/controls | No expansion of borrowed-control profile |
| Native creation Playstyle/Voice/Group Role dropdowns | Excluded for security/ownership | Remain outside owned-menu handling |
| Native Who input/results/filter dropdown | Excluded for ownership except baseline input cosmetic | Native results/data/menu remain untouched |
| Target Who filter tray / class controls | Skinned | Verified owned descendants only; same filter treatment when present |
| Shared confirmations, protected invite actions/parents | Excluded for security/ownership | No global popup styling or native scripts changed |
| Verified private invitation child | Skinned, baseline only | Existing source-specific child boundary retained, no parent/action enrollment |
| Tutorial bubble / What's New / auxiliary owned windows | Skinned | Existing lazy roots; spotlight/dimming/meaningful art remains native |
| Minimap / Blizzard finder business logic | Intentionally native | No new scope |
| First writer that hid the refresh icon | Unresolved attribution | Actual hidden-region state verified and narrowly repaired; live confirmation required |

## Validation methodology and limits

The exact-source runner pins the attachment and EUI v10.2.3 `c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a`. It now executes actual upstream MakeFilterButton/ShowFilterSelection bodies and actual public EUI Button/CompleteSetup/ApplyButton bodies in addition to the prior Panel/EditBox/Checkbox/Dropdown fixtures. Renderer/services remain isolated. Browse's private full assembly remains a source-verified structural fixture, not a fully running game client.

Tests check original/dark/classic target themes, initial and late owned controls, header mask layer, body backing opacity, native filter state repaints, preserved icons/geometry/callbacks, hidden refresh recovery and later public restripping, header sorting/collapse, settings/raid/conversation windows, menu ownership, combat guards, disable/re-enable, scaling and 5,000 mixed cycles. New negative cases require df056c8 to fail filter-center, hidden-refresh and header-layer checks while the candidate passes.

The native ownership runner retains the b45ba3c negative control and adds df056c8 as a passing control, plus explicit native activity registration/description checks. Native category responder tests alternate categories and preserve Search arguments. They load real production Widgets/Menus but do not emulate WoW secure execution. LFG Forever remains independently covered, including its supplied 2.6.0 and 2.12.0 builds in CI and foreign-native popup rejection.

Optional-source skips in the general suite remain skips: BugSack exact-source navigation, Spy SharedMedia, Details native geometry/persistence, and external SPF suites. They are not represented as newly verified source tests. No hosted result proves live rendering, taint safety or FPS. The prior user live protected-search confirmation must be rechecked on this candidate.

## In-game review

1. Install the exact test ZIP and `/reload` out of combat. Confirm the top matte region is cohesive while native category/activity dropdowns deliberately retain native styling. Check no underlying result bleed-through.
2. Select Dungeon -> another category -> Dungeon, select/reset activities and search. Confirm results arrive without ADDON_ACTION_BLOCKED. Repeat after reopening/reload, with LFG Forever absent/present if coexistence is permitted, and after combat recovery.
3. Check class/role normal/include/exclude/disabled states, native slashes/checks/icons, hover and clear/reset. Confirm original filter behavior, layout and hit areas.
4. Check the original refresh glyph while enabled and disabled, press/release, language changes and subsequent openings/themes. Confirm native button state, icon movement and search behavior.
5. Check Groups/Players headings, sorting and collapse/expand; eligible and dimmed rows, both scrollbars, highlights, names and role/status artwork.
6. Check navigation symbols and selected feedback. Their baked icon framing deliberately remains; no symbols should disappear.
7. Open settings/editors, creation/group management, conversations/detached notes, Who filters, raid planner/share menu, tutorial/notice/controller windows and safe confirmations. Check native excluded dropdowns and semantic assignments remain functional.
8. Change EUI accent/theme and UI scale/size, disable/re-enable the skin and reload. Check no duplicate art, clipping, reset preferences or foreign-menu changes. Do not send invitations/messages or change live groups solely for a visual test.

No merge, tag, publication or version bump. Final candidate remains a draft awaiting the user's visual and functional approval.

## Final matched hosted measurements

Five fresh-state trials for original-theme workloads; original/dark/classic theme compatibility also passes. Totals are milliseconds per named batch, median [min–max], with the same final fixture and pinned public EUI Button bodies for both implementations. Local clock resolution is approximately 1 ms. Native/initial controls and raw allocation/resource samples are retained in LFG_HOW_IT_SHOULD_BE_HARMONIZATION_EVIDENCE.json. These measurements do not certify live FPS, rendering or taint safety.

| Workload | df056c8 baseline ms | Candidate ms | Median delta ms / batch |
| --- | ---: | ---: | ---: |
| activation_1 | 0 [0–0] | 0 [0–0] | 0.000 |
| first_options_1 | 9 [7–12] | 9 [8–10] | 0.000 |
| first_browse_assembly_1 | 20 [17–34] | 20 [19–21] | 0.000 |
| options_open_1000 | 75 [72–99] | 77 [71–88] | 2.000 |
| raid_open_1000 | 152 [135–192] | 149 [138–179] | -3.000 |
| dropdown_open_1000 | 17 [15–24] | 18 [16–19] | 1.000 |
| list_refresh_1000 | 324 [308–347] | 311 [300–341] | -13.000 |
| player_refresh_1000 | 313 [287–354] | 308 [299–376] | -5.000 |
| large_refresh_1000 | 874 [845–928] | 885 [860–918] | 11.000 |
| filter_1000 | 252 [221–255] | 257 [230–286] | 5.000 |
| navigation_1000 | 1 [1–2] | 2 [1–2] | 1.000 |
| theme_100 | 903 [853–997] | 882 [839–925] | -21.000 |
| mixed_5000 | 2872 [2788–3050] | 2908 [2864–3011] | 36.000 |

Warm resource samples (whole fixture, not pure adapter allocations):

| Resource | df056c8 | Candidate |
| --- | ---: | ---: |
| frames | 766 | 766 |
| textures | 2243 | 2256 |
| fonts | 531 | 531 |
| hooks | 1001 | 1001 |
| settled_growth_kib | 0.422 | 0.422 |

The additional 13 textures in this representative fixture are two per five source-backed filter controls and one separator per three pane headers. No frames, FontStrings, hooks or subscriptions are added. Actual texture totals scale with the finite number of discovered owned filters/headers, never with listings or refresh cycles. All five trials retain bounded settled memory and unchanged warm object/hook counts through 5,000 mixed cycles; warm OnShow performs zero traversal/cosmetic writes. Theme-only costs are infrequent; timing differences within overlapping ranges are not evidence of recurring gameplay regression. No adapter handler is added to native filter painters, group/player data updates or idle gameplay.

The 69 general Lua specs, package validation and exact-source native ownership tests pass locally. Three independent negative visual regressions fail on df056c8 and pass on the candidate: brown filter center, initially hidden refresh icon, and upper-header covering layer. The older b45ba3c still fails native menu ownership; df056c8 and this candidate pass. CI and exact commit/archive verification are recorded in PR #125.

Matched allocation samples (median GC-stopped KiB per batch; temporary churn, not a leak):

| Batch | df056c8 KiB | Candidate KiB |
| --- | ---: | ---: |
| options_open_1000 | 226.562 | 226.562 |
| dropdown_open_1000 | 2134.586 | 2134.586 |
| list_refresh_1000 | 4230.250 | 4230.250 |
| theme_100 | 8646.375 | 8880.750 |
| mixed_5000 | 35203.477 | 35203.477 |

Changed files in this follow-up: EUIAddonSkins/Skins/LFGHowItShouldBe.lua; tests/lfghowitshouldbe_source_spec.lua; scripts/test_lfghowitshouldbe.py; scripts/test_lfghowitshouldbe_native_boundary.py; docs/LFG_HOW_IT_SHOULD_BE_HARMONIZATION.md; docs/LFG_HOW_IT_SHOULD_BE_HARMONIZATION_EVIDENCE.json; docs/LFG_HOW_IT_SHOULD_BE_TAINT.md (user live-result update); docs/LFG_HOW_IT_SHOULD_BE_OVERHAUL.md (current follow-up link). Only one production Lua file changes.
