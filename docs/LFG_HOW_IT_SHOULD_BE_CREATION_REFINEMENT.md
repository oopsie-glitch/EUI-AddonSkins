# Listing Creation refinement — PR #125

2026-12-29. Baseline `810df14bf3764a7f0939d25afd1ccf20059be852`; target LFG How It Should Be v1.9.24. The user confirms the major brown surfaces/heavy borders are now removed, but has not approved the refined window. Approach C, native profile independence, version 1.7.1, alpha/visibility corrections and protected-dropdown exclusions are retained.

## Actual EUI reference

The installed reference is **EllesmereUI v10.2.7**, tag commit `05dc19f5e1457582ab854223c090fdb7f5b5f2a6`. Its `EllesmereUIBlizzardSkin/Frames/Unmigrated/EllesmereUIBlizzardSkin_GroupFinderForever.lua` matches the tagged source after CRLF normalization (raw tagged SHA-256 `19efe793592094c45188565c269b365f4c600c73bfffa3cf7e97b9822f830cf2`). The source runner pins and verifies this file. The pinned public engine fixture also verifies `Checkbox`'s supported `stockCheck` option.

| Aspect | EUI's implementation | Target implementation / correction |
| --- | --- | --- |
| Category artwork | Native `LFGListingCategoryTemplate.Icon` supplies the illustration; `BorderContent` draws a thin edge around its content | Target `StyleCategoryCard` creates a different BACKGROUND/1 texture, LEFT-anchored at +6, with a contain-fit explicit size. Our old matte/border occupied a different rectangle. The source-owned illustration now uses two inner-corner anchors and atlas-aware center cropping |
| Role header | Retains `groupfinder-roles-background`; a mask ends it at `Inset.Top` | Target disables RolesSection's BACKGROUND layer and substitutes a plain gradient. Reuse the native atlas on one owned BORDER-layer texture on the verified native host, ending at the same Inset.Top. Desaturate and attenuate this decorative image to avoid restoring the rejected warm theme; add a restrained neutral lower rule |
| Category labels | Native template uses left-aligned text with a 20-unit inset | Target uses up to 100 units. Use 20 units, retain the native/source font and size, reserve space for the original next-page arrow |
| Category geometry | Native wide-tile height and spacing | Target deliberately compacts/caps rows at 64 units and lays them out itself. Preserve its dimensions, anchors, spacing and click targets; image fill now follows that rectangle rather than enlarging the controls to copy EUI's layout |
| Footer | `WSkin.Button`, white Back label, state-aware white/gray Post label, 0.05 white hover | Retain target's 128x34 native buttons/footer anchors. Make the separate source caption white and retain its native 1/0.45 enabled/disabled alpha. Use 0.05 hover. Native clicks/pressed interaction and validation remain untouched, matching the restrained public Button treatment without new action wrappers |
| Role checks | Public Checkbox keeps native checkmark image; border inset 4, hover 0.18 | Use `stockCheck=true` only for the three exact solo-role checkboxes and New Player Friendly checkbox. Preserve native image/geometry and checked/disabled behavior; no shared checkbox or other menu change |

The EUI implementation itself is not called or copied as a native frame scanner: its broader traversal/menu enrollment is unsuitable for our protected-action boundary. Only public primitives, existing client assets and verified cosmetic regions are used.

## Artwork geometry and restoration

The upstream contain-fit scale is `min((height-8)/artHeight, (width-12)/artWidth)`, with an independent LEFT anchor. It cannot guarantee that all four image edges coincide with a stretched matte/button rectangle. This accounts for the uneven right strip and different image/border extents; no native hit-area change is needed.

The corrected inner rectangle is inset by one physical pixel, resolved through the same PixelUtil mechanism used by the target. Artwork, matte and hover share that rectangle. A single-pixel neutral outline uses four reusable textures on the button, without an extra decorative frame. Existing heavy source borders remain suppressed.

Outline visibility is refreshed only when the existing skin generation or physical pixel size changes. A targeted warm-refresh assertion rejects redundant outline Show calls; opaque fills also avoid Show when already shown. This removes unnecessary cosmetic writes without another hook or lifecycle cache.

For source aspect A and target aspect T, crop equal amounts from left/right when A>T, otherwise from top/bottom. Interpolate the atlas's original four UV corners, including rotated/nontrivial atlas regions. Reset through SetAtlas before computing a new crop so repeated layout never crops an already-cropped image. Recompute only when size, scale or atlas changes; correcting an upstream label-padding reset does not query atlas metadata or rewrite UVs.

Original illustration points, size, native UVs and label points are retained for restoration. Latest native atlas coordinates remain authoritative if a button is reused. Disabling restores them, hides owned cosmetics, and uses the target's public cosmetic Refresh once to restore current source sizing after a resize. Restoration is deferred in combat through the existing recovery event. No native theme preferences or original addon files are written.

The category illustrations, alpha-based disabled feedback, large role icons and original navigation arrows remain meaningful content. Category font sizes, native enabled/disabled logic, button IDs, callbacks, tooltip handling and return values are not replaced. No global hooks, timers, polling, new OnUpdate, constructor interception or background scanning is introduced.

## Validation

The exact supplied source constructors execute with the production adapter and real shared helpers. Fixtures now accurately model native checkbox image textures, replacement of an image by SetColorTexture, SetAtlas UV reset, nontrivial/rotated atlas coordinates, and the native role-header region/layer.

- Baseline 810df14 must fail four independent artwork, header, footer-color and checkmark regressions.
- Candidate must pass them under Original, Dark and Classic, including the previously observed failed-alpha contract.
- Artwork edges/UV aspect, left padding, rotated atlas reuse, resize, native click identity/returns, role states, unchanged control dimensions, disable/re-enable and combat-deferred restoration are asserted.
- Existing 87202c7 visibility/opacity negatives and the b45ba3c exact-source native menu/search contamination negative remain.
- Extended source mixed/Creation stress checks enforce no growing UI objects/hooks and bounded settled memory after warmup.
- The general 69-test regression suite, both LFG Forever supplied-build checks, catalog/TOC/package checks and Actions CI remain required. Source-dependent skips are reported separately; hosted fixtures do not certify live rendering, FPS or taint safety.

Five fresh matched timing trials concern native, baseline 810df14 and candidate. Older candidates retain their source correctness runs and independent negative tests, rather than redundant five-trial timing comparisons. Detailed times, ranges, temporary heap, settled memory and resource totals are in the source workflow's results JSON and PR summary. No performance gain is inferred from overlapping ranges.

## Scope and next in-game review

Only `Skins/LFGHowItShouldBe.lua`, its source fixture/runner and this report change. Shared helpers, LFG Forever, Browse/Who implementation, settings, release metadata and unrelated skins remain unchanged. The local combat guard affects restoration only and preserves the existing recovery route.

Check all five illustration edges, wide/narrow resizing and UI scales; left labels and arrows; visible neutral texture behind the role icons; native checkmarks and enabled/disabled states; white Back/List Self text and gray disabled text; subsequent category/activity pages; and native category/search operations without ADDON_ACTION_BLOCKED. Repeat the three profiles via their normal reload process and skin-disabled + reload restoration. The 64-unit target row height and 128x34 footer buttons intentionally remain different from EUI's native layout.

The supplied screenshot establishes improvement of the previous large surfaces; it does not approve the new crop/header/checkbox/footer treatment. **Await in-game visual and functional approval. No merge, tag, publication or version bump.**
