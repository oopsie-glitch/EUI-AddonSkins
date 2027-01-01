# LFG How It Should Be: live-evidence retry

> Superseded for the new candidate by [the visibility-contract correction](LFG_HOW_IT_SHOULD_BE_ALPHA_VISIBILITY.md). The investigation chronology below remains evidence for rejected 87202c7; it is not the final candidate's coverage verdict. The corrected live trace reports `A true 0 1` twice and `C false 0 0.08 0.08 0.08 1`, establishing the failed opacity postcondition and neutral resolved color. The new candidate restores owned matte alpha and uses reversible, texture-only visibility fallback when suppression does not take effect. Live visual approval is still required.

## Superseding live status — 2026-12-29

Candidate `87202c75c9a3dafc32effe78efe3cf37ee870f7e` is **not visually approved**. Its refresh glyph and neutral class/role-filter borders are confirmed improvements. Browse's upper brown strip, Creation's warm surfaces/buttons, and Who's warm surfaces remain unresolved. The earlier hosted passing assertions below are not evidence of their effective in-game replacement.

The installed adapter was verified as SHA-256 `2f43c9543f9d54595e47414c147c685f97e180668a9e35152f9ade2008e1b3dc`, matching 87202c7; installation identity need not be requested again.

New user-supplied observations, with Creation open out of combat:

| Check | Exact observation | What it establishes |
| --- | --- | --- |
| `/euiskins refresh` | Appearance stays the same | A manual refresh does not repair the discrepancy; a missed first-open pass alone is not an adequate explanation |
| Direct Creation BACKGROUND/7 region anchored relative to native frame | Alpha 1, shown true, anchor-relative-is-frame true, relative object type Frame, vertex RGBA 1/1/1/1 | The original qualified source backing remains visible |
| Second direct Creation BACKGROUND/7 region anchored relative to a Texture | Alpha 0, shown true, anchor-relative-is-frame false, relative object type Texture, vertex RGBA 1/1/1/0 | A second texture exists in the same slot but is transparent. Its anchor shape is consistent with the replacement; the snapshot does not identify the last writer |
| Both regions on the qualified Browse upper-header sibling | Alpha 1, shown true, OVERLAY/7 | The native source artwork has not remained suppressed. Existence of the replacement cannot establish visual success or ordering within that layer |

The earlier Creation anchor/protection observations still pass. Do not attribute this Creation result to roundoff or a protected host. The Browse native gradient has a verified source `OnSizeChanged` writer (`Browse.lua:UpdateHeaderGradient`), but these snapshots do **not** prove it is the live last writer, explain Creation's transparent region, or justify another masking layer. The installed public panel-color getter resolves the engine's theme; its source defaults are neutral, but vertex RGB 1/1/1 on a solid/gradient texture does not report its underlying image color.

A temporary client-side trace of the four cosmetic texture setters on Creation's two BACKGROUND/7 regions observes no menu descriptions, search functions or callbacks. It is not a read-only operation and is removed by `/reload`; it is not part of the production adapter.

The user returned this trace after manual refresh: SetAlpha through installed `Fade` line 61 -> `Chrome` line 67 -> `Paint` line 234; SetAlpha through `Fade` line 61 -> `Creation` line 612 -> `Borrowed` line 776; SetColorTexture through `Creation` line 619 -> `Borrowed` line 776 -> `Discover` line 826. It confirms the Creation styling path runs; it does not identify individual texture identities, arguments, or their final alpha values. No additional logged setter writer was included. Do not conclude that another addon restored the art, or that a native client API is broken, from this trace.

One independently actionable omission is now corrected locally: painting the replacement's solid-color image and calling Show does not explicitly recover its region alpha. `ShowOpaque` conditionally restores alpha 1 on **our own opaque matte fills only** at the existing cosmetic repaint boundary. Native artwork, hover opacity, selected/disabled artwork and search/menu responders are excluded. There are no new hooks, scans, timers or cosmetic objects. A new targeted fixture starts the Creation replacement and category matte regions at alpha 0, refreshes, and requires region alpha 1. Baseline 87202c7 fails the specific new Creation opacity assertion; the locally corrected source fixture passes. This proves an opacity-recovery omission, not the cause of the initial alpha write or resolution of every brown surface.

The subsequent immediately-after-refresh snapshot is now available: `AFTER 1 true true Frame` and `AFTER 0 true false Texture`. Thus the original-alpha-1/replacement-alpha-0 condition persists after the traced execution. The initial trace omitted texture identities and setter arguments, so it cannot distinguish which texture each line changed or the immediate setter result. A corrected temporary trace of SetAlpha and SetColorTexture now requests those values, including the resolved fill color. No additional geometry or installation check is needed. A completed visual candidate is still held pending this distinction; no competing writer, swapped texture identity, unexpected palette, or broken native setter is asserted as the cause.

Separate local Who corrections are staged: sortable labels use the existing sort treatment instead of action-button outlines; texture/glyph paint follows the input's height while preserving the native search button's geometry and responder. These are **implemented locally, awaiting live verification**, and are not a claim that the brown surfaces are corrected. No new runtime candidate or ZIP is being presented as a completed visual overhaul.

Current coverage: refresh glyph/passive filter borders/dark Browse list surfaces **visually approved**; staged Who label/search cosmetics **implemented, awaiting in-game verification**; Creation/Browse/Who brown surfaces **unresolved**; native protected dropdown/menu/search paths **excluded for security/ownership**; baked navigation-symbol framing **intentionally native**.

2026-12-28. PR #125 remains draft, not approved for integration. Runtime comparison: `e4c305b4ef959dbcf341bfbf9189e85790f9e59b`. Target: exact supplied v1.9.24 archive. Approach C, the existing skin toggle and production version 1.7.1 remain unchanged.

This is a **limited retry**, requested by the user after live diagnostics. It corrects confirmed header/refresh recognition failures, fills verified Who List coverage gaps and neutralizes passive filter-border hue. It does **not** claim that the unexplained live creation-background behavior is resolved or that the whole addon has visual approval. No fourth native theme, native preference write or additional appearance option is introduced.

## Installation identity and evidence

The user's installed `Skins/LFGHowItShouldBe.lua` hashes to `4dbdf4756c924baac1be5392a1918039c265893b9ddf702b36cbed7f354b2e9a`, exactly e4c305b. All **89 installed AddonSkins files** match that candidate's Git blobs. All installed target Lua/XML/TOC files match the authoritative source archive. The integration reports active after reload. Consequently an old or mixed installation is not an explanation for the reported sample.

Installed EUI is 10.2.6. Its relevant public Panel/EditBox/Checkbox/Dropdown/Button bodies match the pinned 10.2.3 fixture after line-ending normalization. This is a public-function contract check, not execution of the complete concurrent EUI native Group Finder skin or a live rendering certification.

| Direct live observation | Conclusion |
| --- | --- |
| LFGParentFrame, LFGBrowseFrame, LFGListingFrame and LFGWhoListFrame all report unprotected; levels 1/2/2/2 and expected parents | Protected native host gating is ruled out for this sample. Shared protection guards are retained |
| Enhanced refresh: visible, effective alpha 1, level 3, no adapter icon marker | Recognition did not complete; whole-button visibility/alpha is not the reason its icon is missing |
| Refresh asset 851904, alpha 0, width 15.999987602, height 15.999916077 | Exact `==16` checks fail. The unrecognized source glyph is subsequently suppressed by generic button-region treatment |
| Header: two points, x=4, y=-21.000001907 | Exact `y==-21` fails, leaving the known source sibling unstyled |
| Creation source BACKGROUND/7: alpha 1; points (8,-25)/(-8,8), both exact; actual parent and both relative anchors match LFGListingFrame, unprotected | These geometry predicates pass. Roundoff does not explain that remaining main surface. Initialization/cache ordering or another execution path remains unresolved |

The prior passing fixtures stored exact dimensions/offsets and manually constructed the Browse header. They therefore could not reproduce those two live recognition misses. They also did not load `WhoList.lua`: `RosterWho.lua` is a different subsystem. Earlier whole-interface coverage claims were too broad and are superseded by this report and the live rejection.

## Focused corrections

### Numerical recognition

`Near` accepts a maximum **0.001 UI-unit** deviation in known cosmetic dimensions/offsets. Frame/texture identity, parent, relative anchor names, layers/sublevels, known asset identities and source-specific object structure remain exact. Secret and nonnumeric values fail safely. This does not move controls, resize native hit regions, weaken ownership or introduce a global geometry heuristic.

The existing header and refresh textures are reused; no extra header/refresh cover is stacked over them. Source-shaped card/input/edge offsets use the same bounded numeric treatment to avoid equivalent renderer-roundoff failures. This alone is not claimed to fix the separately unexplained creation main gradient.

### Who List inventory and implementation

Native XML source: Gethe/wow-ui-source `440c243e015489ff216f2f57a92530ee10643c2d`, `Blizzard_GroupFinder_VanillaStyle/Mainline/WhoList.xml`. Source is inspected separately from the target's `WhoList.lua`.

| Component / actual owner | Lifecycle / previous omission | Retry treatment |
| --- | --- | --- |
| Target `WhoList.Attach/Build`, `view.frame` on native Who page | Lazy first Show; filter tray was the only observed root | Keep tray observation; execute actual Build in the fixture |
| Target ARTWORK gradient directly on native page | Not a tray descendant; spans page TOPLEFT(4,-25) to tray BOTTOMRIGHT(4,0) | Match exact native host/tray/anchor/layer with bounded numeric offsets; suppress source art and reuse a same-layer/anchor opaque matte fill |
| Target `AddColumns` sibling header, parent of `view.playersHeader` and `view.levelHeader` | Not a tray descendant | Verify both public child identities and native parent, then apply owned header/sort-button treatment without changing sorting scripts |
| Native `BackgroundArt` | Exact XML `groupfinder-background` texture; target reanchors it | Match field, actual parent and atlas; fade it and place matte fill at its original layer/anchors |
| Native `headerBackground`, `insideFrame`, BarTop/BarMiddle | Exact XML stone/frame/ScrollLine art | Fade only the named, atlas-verified direct regions. Never recursively style native page descendants |
| Native WhoSearch | Separate XML `common-icon-search` glyph and tertiary-square normal/pushed/highlight art | Preserve glyph and handlers. Match/suppress only exact chrome slots; add non-interactive matte/hover textures. No Button primitive, menu enrollment or new native-action script hook |
| Target class/level controls, Clear filters | Children of verified owned tray | Existing control styling and independent passive-border treatment |
| Native FilterDropdown, results, provider, scrollbar, search/sort actions | Native business logic / potentially secure paths | No menu preparation, callback replacement, data writes or generic traversal. Native functionality remains authoritative |

Who first Show/reopen uses the existing narrow Who lifecycle observation. No polling, timer or periodic scan is added. Body/header fills remain behind source content at the verified original frame/layer positions; no arbitrary high-level blocker is used to hide unidentified art.

### Filter borders

The source `ShowFilterSelection` deliberately uses a brown neutral edge and different include/exclude colors. The old skin multiplied all edge RGB by grey, which darkened brown without removing its hue. It replaced centers but did not make neutral borders neutral.

The retry desaturates **only passive neutral edges**, retaining native include/exclude hue, slash/check artwork, icons and disabled alpha. It uses one object-specific `SetColorTexture` observer on each verified owned filter edge, not any global setter/template. Repeated same-state painting causes no redundant desaturation write. Original border desaturation is restored when disabling. Initial state uses public source class/role selection data read-only; unknown shapes fail conservatively. No native theme preference or selection value is changed.

This observer is justified by the confirmed state-painter behavior. Its cost and allocation impact are measured separately in `filter_border_state_1000`; it is not described as free or as a live FPS improvement.

## Revised coverage status

| Area | Status for this retry |
| --- | --- |
| Browse upper header | Confirmed recognition defect corrected; requires live screenshot confirmation |
| Enhanced refresh glyph | Confirmed recognition defect corrected; original asset retained; requires live confirmation |
| Browse opaque list backing / row semantics | Existing correction preserved; native class/role/eligibility colors and dimming remain native |
| Class/role filters | Neutral centers plus passive-edge hue corrected; selected/excluded state remains native |
| Who gradient / sibling heading / body chrome / search chrome | Newly source-backed coverage; requires first/repeated open and live layout review |
| Who results/provider/filter menu | Intentionally native; security/ownership exclusion |
| Creation host/pages/cards/footer | Existing qualified Approach C code retained with bounded geometric recognition. **Live main-background discrepancy remains unresolved**, not marked complete |
| Creation illustrations / roles | Semantic artwork and native selection/disabled behavior retained |
| Native category/activity/Playstyle/Voice/Who dropdowns | Excluded for protected-action ownership; no description or callback mutation |
| Baked navigation icon artwork | Intentionally native semantic art; not indiscriminately cropped or desaturated |
| Other Settings/conversation/Raid/auxiliary UI | Prior scope retained; no claim that these live screenshots verify every visual state |

## Validation and limits

The source fixture now executes actual WhoList.Attach/Build/AddColumns with isolated native data/search services. It checks parent/sibling identity, original-art suppression, same-layer replacement, search-glyph/callback preservation and reopens Who during mixed stress. It does not send Who searches or modify a live party/listing.

e4c305b negative controls separately cover actual Who omission, observed refresh sizes and observed header roundoff; the revised implementation must pass. Precision checks run under all three native profiles. The native menu/search ownership regression remains mandatory. Fixture performance compares native/e4c305b/current in five fresh Original states; historical implementations retain one correctness trial per profile plus their negatives. Dark/Classic each receive correctness/resource stress, not five-trial statistical performance claims.

The full available Lua suite and package checks run alongside dedicated source/ownership tests. Optional external-source skips remain explicitly recorded in logs. No hosted result certifies native rendering, FPS or live taint safety.

## Retry checklist

1. Exit WoW, replace EUIAddonSkins with the supplied single addon folder, launch and reload with the skin enabled.
2. Browse: inspect the upper brown strip, original refresh glyph, neutral class/role edges and selected/excluded/disabled feedback. Verify ordinary native category/activity selection and searching without ADDON_ACTION_BLOCKED.
3. Who: first open/reopen, header/body/Players heading, search glyph/input, filters, sorting, scroll, no clipping or underlying-text bleed-through. Native filter dropdown may retain native chrome.
4. Creation: report whether main background/cards/Back/List Self change at all after the fresh build, and whether a single diagnostic `/euiskins refresh` changes them. This is diagnostic evidence, not the permanent solution or a claim that manual refreshing completes the skin.
5. Test Original/Dark/Classic using native reload rules, EUI accents/scaling, combat recovery and skin-disable/reload restoration. Native theme values must not change.

Await in-game feedback. No merge, tag, publication or version bump. This retry is not approval of the remaining creation discrepancy.
