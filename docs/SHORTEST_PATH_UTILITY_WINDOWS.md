# Shortest Path Forever: Journey Stops and Farming

Experimental cosmetic pass in draft [PR #114](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/114). No release, version change or upstream edits. Visual and functional approval remains pending.

## Verified baseline

Approved runtime baseline: `d8bae0a157ab034e53cf9d7b360d16815e22d8da`. Nearby Services, Journey Tracker and Compass must remain byte-identical; the source workflow checks all three.

Latest inspected release: SPF **1.52.0**, `f36fc142058217321748b85bc080b9ec02e7ee25`; ForeverCore **1.18.1**, `c2eccb31142f6c3ebee44626ca7f2cbd36c9e2ea`. Retain source fixtures for SPF 1.51.4/1.51.5/1.51.7 and Core 1.17.8/1.17.9/1.18.0. These pins reproduce evidence; runtime uses ownership and component structure, never release-number acceptance.

Sources: [JourneyStops.lua](https://github.com/cjber/shortest-path-forever/blob/f36fc142058217321748b85bc080b9ec02e7ee25/UI/JourneyStops.lua), [Farming.lua](https://github.com/cjber/shortest-path-forever/blob/f36fc142058217321748b85bc080b9ec02e7ee25/UI/Farming.lua), [Settings.lua](https://github.com/cjber/shortest-path-forever/blob/f36fc142058217321748b85bc080b9ec02e7ee25/UI/Settings.lua), [Core loader](https://github.com/cjber/forever-core/blob/c2eccb31142f6c3ebee44626ca7f2cbd36c9e2ea/Core/API.lua).

## Ownership and discovery

| Surface | Owned construction | Completed boundary |
|---|---|---|
| Journey Stops | Private SPF Build creates named `ShortestPathForeverJourneyStops`, PortraitFrameTemplate, owned inset → scroll → content, ten actions and append-only button pool | Public `SlashCmdList.SHORTESTPATHFOREVER("stops")` returns after native Show/refresh; later owned content:SetHeight follows finished rows |
| Farming | Private SPF Build creates named `ShortestPathForeverFarming`, PortraitFrameTemplate, owned inset → scroll → list, eight actions and append-only check pool | Public slash handler's `"farm"` branch returns after native Show/Refresh; list:SetHeight follows completed choices |
| Templates | Native Blizzard templates instantiated by SPF, not shared live instances | Validate exact root, parent chain, title/portrait, native show/hide callbacks, unique scroll child and required actions before styling |
| Tooltips/map menus | Shared or externally owned | **Excluded**; contents and appearance remain native |

The private constructors have no supported universal completion signal. The addon-local adapter takes one exact-name snapshot, securely post-hooks only the published SPF slash handler and binds each verified window's owned list:SetHeight once. No global CreateFrame/map/menu hooks, upvalues, scans of UIParent, polling or new OnUpdate.

**First map/context-menu opening limitation:** if that private opening happens after activation but before the window has been bound through a public command, it remains native. Use `/path stops`, `/path farm`, the two Skin Options Open actions, or `/euiskins refresh` once. Already constructed windows can bind at activation. Subsequent opening paths complete native OnShow through the bound list-height callback. This is intentionally partial first-show coverage, not an assertion that an arbitrary map event proves completion.

Only named Bg/TopTileStreaks and verified NineSlice ornament regions are suppressed; unrelated functional overlays and gamepad hints are preserved.

One PLAYER_ENTERING_WORLD subscription and one Core OnReady → After(0) completion boundary handle startup publication of the native command. The callback never retries itself. Combat defers to one coalesced, consumed PLAYER_REGEN_ENABLED subscription; recovery explicitly discovers rows acquired while a known window was already bound. Native gameplay timers remain upstream-owned.

## Cosmetic scope

- Matte theme-derived outer fill, modest header separation, thin subdued container borders and restrained top/header accent.
- Calm, slightly lighter inset reading surface; no boxes around every list row.
- SharedButtonSmallTemplate: suppress only owned Left/Center/Right artwork, reuse native highlight and native highlight locking, add flat fill and small action-button bottom accents. Native label FontObjects, disabled colors and pressed-text offsets remain in charge.
- Farming checks reuse native normal/pushed/highlight regions for a compact square. Native checked and disabled-checked glyphs, checked state, label, click handler and hit frame are unchanged. One inset fill per acquired checkbox.
- Public EUI ScrollBar/CloseButton helpers on the two owned instances. Slim 4-unit grip; arrow artwork fades while native button/scroll behavior remains. A verified legacy Slider retains its original thumb and range with a narrower painted grip.
- Portrait artwork becomes 40×40 at (16,-34), inside the existing help margin; remove only the known portrait circle mask. No portrait/frame/control hit geometry is moved.
- Concrete title font uses the shared guarded override and current accent. Dynamic rows, status/action labels and semantic colors retain native font/color ownership.

One optional Forever-only toggle: **Shortest Path Forever - Journey Stops and Farming**, default following existing loader conventions. Skin Options adds **Window Background Opacity** (0–100%, default 100% of theme alpha) and native Open actions. Opacity changes only the outer/header fills, never native settings or content. No SPF SavedVariables writes.

Standard collection and EUI skin toggles require **/reload** for full native restoration, as other integrations do. Do not promise live hook removal: secure post-hooks and the public close helper's two hover hooks per window persist until reload; adapter callbacks become inert when disabled. Shared native actions/scripts are never replaced.

## Refresh cost and compatibility boundaries

Ordinary completed refreshes read the owned list child count, compare it with the verified append-only pool count, and return without traversal or cosmetic writes. Only pool growth/manual refresh traverses that exact owned list; weak keys prevent row-key retention. Added visual records match retained native pool objects, not a per-refresh history. SPF currently retains and reuses these rows rather than destroying/transferring them.

Farming's native half-second Paint changes status and enabled states only: **no skin hook runs there**. Native ThreeSlice state changes update atlases and geometry, not alpha; hidden native slices stay suppressed without hooks on SetEnabled or mouse states. The hosted test executes the pinned actual ThreeSlice mixin to check this assumption.

A future same-count replacement/ownership-transfer pool is a changed lifecycle contract and needs review; manual refresh rediscovers new owned controls. Incompatible optional bars/rows remain native. No global style changes or speculative compatibility layers.

## Validation and initial performance

The dedicated Actions job runs:
- Native upstream Journey Stops/Farming UI suites for each SPF fixture.
- Actual upstream builder, command and row/action paths against all 16 SPF/Core combinations, with simultaneous windows, early/late/manual discovery, boot, combat deferral, protected roots, incompatible optional bars, future metadata, disabled and Retail cases.
- Final native slice alpha, checkbox art/state, contained portrait, root dimensions, list growth/reuse, owned scrollbar and native actions.
- Five independent interleaved LuaJIT-interpreter trials comparing native, first passing candidate and final activation, first opening, 1,000 reopenings, list refreshes, action-state cycles, alternating real theme/accent and opacity changes and Farming status cycles.
- Warm object/hook growth and retained-state checks. The upstream fixture's assertion-log arrays are cleared before retained-memory sampling; client anchor doubles replace matching anchors as the native API does.
- Full package regression suite, catalog/TOC validation, installation ZIP and independent downloaded-artifact byte verification.

Hosted template objects and protected/secret flags are doubles, not captured client rendering. Native ScrollFrameTemplate C internals, actual drag/wheel feel, exact font metrics, live combat/taint and coexisting map addons require WoW verification. All source combinations retain functional and warm resource assertions; full timing workloads run in the dedicated five-trial latest-source comparison. CPU/churn includes instrumentation; it is a controlled comparison, not live FPS or an in-game allocation measurement. Baseline native provider doubles allocate their own diagnostic records. No claimed performance approval before measurements complete.

## In-game review

1. Enable the new optional skin, reload, open `/path stops` and `/path farm`. Inspect contained portraits, title/help, matte lists, disabled labels, header X and scrollbars.
2. Journey Stops: add several map points, select rows, Up/Down/Remove/Clear; start/pause/resume/stop when appropriate. Check tooltips, ordering/status, Escape/Close and repeated reopening.
3. Farming with GatherMate2: Herbs/Mining, All/None, individual checks, long lists, Start/Pause/Resume/Stop. Verify checked/unchecked/disabled/hover states and no changed node selection or routing.
4. First open through a map menu before binding: expect the documented native fallback; use `/euiskins refresh`, then confirm later openings stay styled.
5. Change EUI accent/theme and opacity 0/25/75/100; reload saved opacity. Resize UI scale, test combat recovery and missing GatherMate2.
6. Confirm Nearby Services, Journey Tracker and Compass look exactly as before. Report screenshots and functional feedback before any further refinement.

Do not merge, tag, bump the version or publish this experiment.
