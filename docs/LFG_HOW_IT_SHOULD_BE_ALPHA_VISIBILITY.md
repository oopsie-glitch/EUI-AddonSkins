# LFG How It Should Be: visibility-contract correction

2026-12-29. Draft PR #125; comparison baseline `87202c75c9a3dafc32effe78efe3cf37ee870f7e`. Target remains the supplied v1.9.24 archive (SHA-256 `f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c`). Approach C, the existing activation toggle, native profile preferences and addon version 1.7.1 are unchanged. This is a candidate for another live review, not visual approval or release authorization.

## Verified discrepancy

The installed baseline matches adapter SHA-256 `2f43c9543f9d54595e47414c147c685f97e180668a9e35152f9ade2008e1b3dc`. Source geometry/protection checks pass. Creation's source background is BACKGROUND/7, anchored to its native frame at (8,-25)/(-8,8). Its replacement is anchored relative to that texture. Both remain shown, but source alpha is 1 and replacement alpha is 0, even immediately after `/euiskins refresh`.

The first setter trace established execution through this adapter's `Chrome`, `Fade`, `Creation` and `Borrowed` paths. The corrected trace then returned:

```
A true 0 1
A true 0 1
C false 0 0.08 0.08 0.08 1
```

`true` identifies the frame-anchored source; `false` identifies the Texture-anchored replacement. The A lines report requested alpha 0 but immediate GetAlpha 1. The C line reports replacement region alpha 0 after writing the neutral solid color (0.08,0.08,0.08,1). This rules out missed execution and an unexpectedly brown resolved panel color for this sample.

The exact underlying C-engine or other texture-method implementation responsible for the alpha readback has **not** been established. Do not describe this as a proven EllesmereUI bug, assume a competing addon writer, or generalize it to every WoW texture. The compatibility correction handles the observed postcondition without needing such an attribution.

Earlier hosted fixtures always made SetAlpha writes succeed and began new replacement textures at alpha 1. They therefore missed both observed conditions. A replacement's existence, chosen color and layer were insufficient assertions of visibility. This report supersedes earlier whole-interface completion claims.

## Focused implementation

- `Fade`: retain original alpha, attempt the existing alpha suppression, and inspect its result. If it remains nonzero, save the texture's original shown state and hide **that already-qualified decorative texture only**. Never hide its frame, change a hit area, or discover another descendant. Already-hidden fallback textures receive no repeated failed alpha write. Secret alpha/shown values fail closed.
- `RestoreHidden`: restore the saved shown state on disable and when a creation control leaves the owned pool. Originally hidden art remains hidden. Existing native alpha restoration still runs. No forced native theme selection or preference mutation is involved.
- `ShowOpaque`: on existing cosmetic repaint boundaries, restore alpha 1 for **our own opaque matte fills** before showing them. It does not brighten native artwork, semantic/disabled rows, hover fills, icons or text.
- Creation's native `DividerFrame.Divider` is `common-framedivider`, on a raised frame (pinned XML level 501). A backing below it cannot remove that gold rule. Exact parent/texture/atlas checks suppress only this artwork. The native inset edge (`common-insideframe`) and subsequent ActivityView separators (`groupfinder-ScrollLine`) use equally explicit slots. No native action or menu owner is enrolled.
- Source-owned, exact Tooltip-Border/8 edge frames accept either nil or empty `bgFile`. Real nonempty content backdrops remain excluded from this edge-only treatment. Parent and anchor checks remain mandatory.
- Who's two sortable headings are classified as sort labels before their owned header is observed. They no longer receive individual generic action-button outlines.
- Who's native search control remains 36x36 at its original anchor, with the original responder. Only our fill/hover and the glyph's cosmetic anchor align with the input's visible height/junction. Original glyph anchors are restored on disable. The native 20x20 search icon and input data are unchanged.

The native divider/search structures were inspected at Gethe/wow-ui-source `440c243e015489ff216f2f57a92530ee10643c2d`, `Blizzard_GroupFinder_VanillaStyle/Mainline/LFGListing.xml` and `WhoList.xml`. Missing, changed, protected or foreign slots fail safely. These texture exclusions do not confer ownership on native controls.

No additional background frames/textures, hooks, events, timers, OnUpdate handlers, global constructor/menu changes, shared infrastructure changes, native callbacks or release metadata are introduced. Existing matte objects are reused. The refresh glyph and neutral class/role-filter border corrections remain intact.

## Regression evidence

The exact attachment constructors, actual shared helper and production adapter execute in the isolated fixture. Separate adversarial runs reproduce the supplied setter/readback contract, while ordinary matched timing runs retain the same API model for all configurations.

- Baseline 87202c7 must fail the new zero-alpha recovery assertion.
- Baseline 87202c7 must fail the source-gradient visibility assertion when SetAlpha(0) reports no change.
- Baseline 87202c7 must fail the raised-divider assertion and boxed-Who-heading assertion.
- Candidate must pass all four and all Original/Dark/Classic contract cases.
- Disabled and re-enabled states restore source alpha/visibility and reuse cosmetic objects. Originally hidden source art and foreign gradients remain unchanged.
- Semantic illustrations, category IDs, source callbacks/return values, native disabled feedback, selection and button geometry remain asserted.
- The exact-source native menu/category/search boundary negative regression remains: contaminated b45ba3c fails, candidate/native controls pass. Hosted execution does not implement WoW's taint engine.

The normal source workflow also retains both supplied LFG Forever versions, native-theme feasibility checks, lazy creation, source row refresh/recycling, combat deferral, native/foreign menu isolation, settings/catalog checks, and packaging verification. Optional external-source skips in the general portable suite remain explicitly reported; dedicated source suites supply their own pins. Passing these tests does not establish live rendering, FPS or taint safety.

## Coverage status for the next live review

| Subsystem | Status | Scope / limit |
| --- | --- | --- |
| Refresh glyph | Visually approved in prior live review | Preserved |
| Passive class/role filter borders | Visually approved in prior live review | Preserved; semantic selection colors unchanged |
| Browse two-column lists and backing | Visually approved in prior live review | Opaque backing/layer, class colors, eligibility dimming retained |
| Browse upper strip and tray margins | Implemented, awaiting in-game verification | Failed alpha suppression now has a visibility fallback; matte opacity explicitly recovered |
| Creation role/header/category/footer surfaces | Implemented, awaiting in-game verification | Existing qualified source chrome suppressed; opaque fills recovered; meaningful large role art retained |
| Creation raised divider / inset edges | Implemented, awaiting in-game verification | Exact native texture slots only |
| Category illustrations, captions and disabled feedback | Intentionally native content, EUI surrounding treatment awaiting review | Original atlas illustrations and state callbacks retained |
| Back/List Self source papers and borders | Implemented, awaiting in-game verification | Original native action buttons, dimensions, validation and callbacks retained |
| Subsequent activity/category/locked pages | Implemented, awaiting in-game verification | Existing source panels/inputs/checks, exact separator treatment; protected dropdowns remain excluded |
| Who upper gradient and content | Implemented, awaiting in-game verification | Existing qualified texture slots gain the same observed-contract correction |
| Who Players/Level strip and search junction | Implemented, awaiting in-game verification | Sort-label treatment; cosmetic paint alignment without native hit-area changes |
| Navigation surrounding surfaces | Implemented, awaiting in-game verification | Original dimensions/tooltips/selected behavior retained |
| Navigation icon framing baked into the image | Intentionally native | No cropping or desaturation of meaningful symbols |
| Settings, conversations, whispers, owned menus, raid-planner surroundings and auxiliary windows | Existing implementation retained; full live approval outstanding | Same owned-root paths receive failed-alpha fallback; no new generic discovery |
| Native class/role/raid-assignment graphics, status/eligibility colors | Intentionally native | No generic dark-button replacement of semantic canvases |
| Native Blizzard dropdowns, menu descriptions, search/listing action paths, shared confirmations | Excluded for security/ownership | Preserve df056c8 correction; no new menu enrollment or callback replacement |
| Complete live appearance / protected searches | Unverified until user review | No subsystem is declared visually complete solely from hosted assertions |

## Measurement and package record

The source runner uses five fresh matched trials for Original under native, e4c305b, latest baseline 87202c7 and candidate, with historical controls and Dark/Classic correctness runs. Workloads include cold setup, warm opening, Who opening, lists, filtering, creation refresh/navigation, menus, theme changes and 5,000 mixed cycles. Additional profile-specific observed-alpha-contract runs exercise 5,000 mixed plus 5,000 creation/theme cycles after warmup and require bounded retained memory and no object/hook growth. Temporary heap includes the isolated hook dispatcher's argument tables; it is not a measurement of native hooksecurefunc allocations.

Detailed timing/heap/range/resource results are produced as `artifacts/lfghowitshouldbe/results.json` and source-job logs, rather than committing a third-party source archive. CI packages one `EUIAddonSkins` root and independently compares every installed file with the exact commit. Version remains 1.7.1; expected installed file count remains 89. Only `Skins/LFGHowItShouldBe.lua` changes among installed runtime files.

### Local matched results

Five fresh-state Original trials, Windows portable Python 3.12.8 / Lupa 2.6 / Lua 5.4. Times below are **total milliseconds per named batch**, median [min–max], with identical source/renderer fixtures. Windows clock resolution is approximately 1 ms; activation measurements of 0–1 ms cannot establish zero cost. Linux Actions reruns the same five-trial source runner independently.

| Workload | 87202c7 | Candidate | Median difference |
| --- | ---: | ---: | ---: |
| First Browse assembly, once | 30 [27–33] | 32 [30–33] | +2 ms (+6.7%); ranges overlap |
| Who reopen, 1,000 | 41 [36–42] | 39 [38–42] | -2 ms (-4.9%); ranges overlap |
| Groups refresh, 1,000 | 327 [311–336] | 320 [312–352] | -7 ms (-2.1%); ranges overlap |
| Players refresh, 1,000 | 323 [309–331] | 320 [314–333] | -3 ms (-0.9%); ranges overlap |
| Creation refresh, 1,000 | 385 [381–400] | 429 [404–431] | **+44 ms (+11.4%), about 44 microseconds per refresh** |
| Category navigation, 1,000 | 379 [372–404] | 405 [398–437] | +26 ms (+6.9%), about 26 microseconds per action |
| Theme changes, 100 | 1,049 [1,038–1,109] | 1,081 [1,057–1,140] | +32 ms (+3.1%), about 0.32 ms per change; ranges overlap |
| Mixed lifecycle, 5,000 | 3,667 [3,626–3,751] | 3,660 [3,607–3,761] | -7 ms (-0.2%); ranges overlap |

The additional explicit decoration/visibility checks have a measurable cost on Creation refreshes; this is retained for correctness, not called a performance improvement. They run through existing UI construction/refresh paths, not gameplay polling or routine group/player list updates. The absolute cost is small for an infrequently used creation page. Do not interpret overlapping-range median reductions as demonstrated speedups or live FPS gains.

Creation refresh temporary heap: 17,555.180 -> 17,641.117 KiB per 1,000, an extra approximately **88 bytes per refresh** in the isolated fixture; settled delta 0.086 KiB for both. Group refresh temporary heap is unchanged at 4,227.188 KiB per 1,000. Mixed 5,000 temporary heap is unchanged at 40,036.414 KiB and settled delta 0.250 KiB. Theme temporary heap is 9,896.156 -> 9,821.938 KiB per 100 with identical 0.438 KiB settled delta. These values include upstream/model bookkeeping and cannot be equated with native WoW allocation churn.

Warm fixture resource totals: baseline **3,818 objects / 815 frames / 2,419 textures / 545 FontStrings / 1,080 hooks**; candidate **3,810 / 813 / 2,413 / 545 / 1,080**. Removing inappropriate Who action-button decorations accounts for the reduction; the visibility correction creates no UI objects. Mixed warm settled growth is 0.141 KiB for both. Additional observed-contract stress runs under all three profiles pass with no post-warmup UI/hook growth and bounded collected memory. Idle event subscriptions and hook boundaries are unchanged.

Local validation passes all 69 available portable regressions, syntax/catalog/TOC/package checks and the exact native-menu boundary suite. The standalone LFG Forever two-archive command could not fetch its inputs locally (DNS failure; its runner also targets Linux's Lua library); its existing Linux CI step remains required and is not waived. CI status and artifact checksum are recorded on PR #125 for the final commit, not inferred from these local checks.

## Focused in-game checklist

1. Remove the temporary trace with `/reload` (closing the client also removes it). Install the candidate folder with WoW closed, then log in fresh.
2. Browse: inspect the upper strip/tray margins, refresh glyph, filter borders, dark lists, hover and intentionally dim rows. Switch Dungeon -> another category -> Dungeon and change/reset activities; confirm native searches work without ADDON_ACTION_BLOCKED.
3. Creation: inspect role surroundings, divider, category papers/edges, illustrations, Back/List Self and footer. Open every category, Back, activity/description/range controls and disabled validation. Do not publish a real listing merely for cosmetic testing.
4. Who: inspect neutral header/body, one cohesive Players/Level strip and an aligned search glyph/fill. Check typing, clearing, focus and ordinary search behavior.
5. Settings/conversations/whispers/planner/auxiliary owned windows: check consistent surfaces and readable native semantic art. Use isolated/no-send interactions for invitations or communications.
6. Repeat Original, Dark and Classic using the target's normal profile/reload process. Test EUI accents/scaling, reopen, combat recovery and skin disabled + reload. Native profile preferences must remain unchanged, and disabling must restore native appearance.

Do not merge, tag, bump the version or publish. Await the user's visual and functional approval before future integration.
