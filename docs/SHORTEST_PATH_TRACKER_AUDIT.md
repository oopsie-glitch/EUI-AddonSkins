# Journey Tracker layout and final module audit

Date: 2026-12-03. Draft PR #114. Approved appearance baseline: `7f212e69eb68cdd696d379f8000d5aea7afef923`. Measured corrected runtime: `dbaa676aab1e333f372748401c037b978094d659`. This report-only follow-up does not change runtime or test fixtures.

**Recommendation: READY for the user's in-game layout verification; not release-approved.** Source-backed correctness, ownership, resource and package checks pass. Live font metrics, queued rendering, gameplay taint and FPS remain unverified. Nearby Services is byte-for-byte unchanged. No release, merge, tag or version change.

## Verified sources

Latest published upstream releases checked on the audit date are SPF v1.51.5 and ForeverCore v1.17.9. The source matrix executes all four SPF/Core combinations:

| Source | Revision |
|---|---|
| SPF 1.51.4 | `e21632b6b49b11a9af7219be7c782bf7142ba6ff` |
| SPF 1.51.5 | `776994e32e6f4b6a675af5eff6562ff627e45325` |
| ForeverCore 1.17.8 | `9b00dd312003bd2cef967599e9f04bb7651a26af` |
| ForeverCore 1.17.9 | `1e8bf0634a2fc2b0eaae811688090b45372175d4` |
| Native Blizzard objective tracker methods | Gethe/wow-ui-source `b401e0332adfbf0460d319b06d8ea29279a941f1` |

Relevant source:
- [SPF UI/Tracker.lua](https://github.com/cjber/shortest-path-forever/blob/776994e32e6f4b6a675af5eff6562ff627e45325/UI/Tracker.lua): LayoutContents, SetLineMark, RefreshTracker, row formatting.
- [SPF UI/Tracker.xml](https://github.com/cjber/shortest-path-forever/blob/776994e32e6f4b6a675af5eff6562ff627e45325/UI/Tracker.xml): private SPF line template.
- [Core UI/TrackerSection.lua](https://github.com/cjber/forever-core/blob/1e8bf0634a2fc2b0eaae811688090b45372175d4/UI/TrackerSection.lua): Create, UpdateText, native height/viewport lifecycle.
- [Core UI/TrackerHost.lua](https://github.com/cjber/forever-core/blob/1e8bf0634a2fc2b0eaae811688090b45372175d4/UI/TrackerHost.lua): completed Attach boundary, shared host ownership.
- Native Blizzard_ObjectiveTrackerModule.lua, Blizzard_ObjectiveTrackerBlock.lua and Blizzard_ObjectiveTrackerShared.xml in Interface/AddOns/Blizzard_ObjectiveTracker. Shared XML anchors Text.LEFT to Dash.RIGHT and Text.RIGHT to the row. The reviewed native TOC uses these common files; its Camelot override is the separate quest module, not these generic row methods.

Archive revisions and SHA-256 values are validated by scripts/fetch_shortestpath_tracker_source.py. Pinned source revisions are test fixtures, not runtime allowlists.

## Root cause and reproduced geometry

SPF's LayoutContents calls native block:AddObjective first. Native AddObjective measures Text and reserves the line and block heights while Dash still has the small native dash. SPF then calls SetLineMark and inserts a wider travel icon plus space into Dash. Text's available width decreases after its height has been reserved. The trailing time is part of the same Text FontString; there is no independent timestamp anchor.

Core UpdateText only remeasures changed strings. A future step's static 0:14 can therefore remain wrapped with stale line-frame geometry. Pool reuse or scale/font/wrap boundaries can expose the same ordering error; there is no evidence that EUI changes row fonts or native width.

The test executes actual SPF construction/LayoutContents, actual Core TrackerSection, and actual native Module/Block methods. At a deterministic logical-width boundary of 262, both unskinned and approved EUI configurations reserve 12 units while Text measures 24. The next row begins 8 units before the text ends, after allowing native 4-unit spacing. The corrected configuration reserves 24 and retains the native gap. This confirms a source-ordering defect in SPF; it is not an EUI row-font override or a defect in Widgets.Safe.

**Limit:** deterministic hosted glyph metrics establish the mechanism, not the exact client width or font-cache behavior. An in-game EUI-disabled comparison was not performed. The user's screenshot is the live symptom, not a measurement of the hosted model.

## Minimal local correction and ownership

Only Skins/ShortestPathForeverTracker.lua changes runtime relative to the approved baseline.

- Bind one secure posthook on the exact SPF section instance's LayoutBlock, after public TrackerHost.Attach has completed the owned viewport and SPF initializer. Existing attached roots are discovered once.
- Validate active skin/toggle, exact root identity, native attachment, private SPF line template, owned header/viewport and unprotected/nonforbidden objects.
- Inspect only a current used block parented to this root's ContentsFrame and its active private-template rows. Cached/fixed-height/foreign blocks remain native.
- After native block layout and SPF icon assignment, read each final Text:GetStringHeight. Only a mismatch above half a logical unit changes line height; accumulate the corresponding block.height and contentsHeight delta before native EndLayout.
- Existing native anchors move subsequent rows; the native viewport consumes corrected totals. No fixed row padding, width, timestamp offset, text/font/color/icon write, row cache or extra native refresh is introduced.
- One MarkDirty on first binding coalesces with initial native attachment. Late skin activation requests one native rebuild.
- Finite/secret checks precede numeric operations. Combat callbacks leave geometry native and rely on the native/deferred recovery paths.
- No shared mixin/template/host implementation is modified. No upstream files, routing or SavedVariables are changed.

The installed posthook cannot be unhooked through the secure API. Disabled mode returns before row traversal; no old incorrect geometry is restored. Native later rebuilds retain ownership. This is bounded residual callback overhead, not an idle job.

## Initialization and runtime path audit

| Path | Added adapter work |
|---|---|
| Module activation | Existing one event frame/theme callback and Attach observer; exact-root discovery |
| First completed attachment | Validate ownership; two once-created textures; header-only font/art; bind one layout hook and coalesced MarkDirty |
| Stable title/time/distance changes | No layout-correction callback, row traversal, cosmetic write or adapter allocation |
| Native row content rebuild | One bounded active-row validation/measurement pass per completed block; only mismatched heights written |
| Travel ranking, navigation, rotation, movement | No added hooks or callbacks |
| Collapse/expand, route replacement, resizing | Existing native rebuild; same scoped row pass |
| Theme/accent refresh | Existing two owned surfaces and header-only font check; no row restyling or forced layout |
| Opacity change | Existing EUI fill alpha; no native background mutation or rebuild |
| Hidden panel, ordinary native tick | No new discovery or cosmetic processing |
| Hidden panel, explicit EUI theme change | Existing O(1) own-surface refresh remains; no row scan/rebuild |
| Disabled after activation | Installed hook is inert before row traversal; existing restoration hides owned art/restores owned header |
| Missing/Retail/incompatible target | Capability gates; no tracker activation; no exact upstream version rejection |

Header animation, minimize action, click scripts, tooltips, scroll clipping and all shared host sections stay native. EUI fill still ends 10 UI units below the owned visible viewport and adds no reserved native spacing. Default opacity 0 and saved 0–100 values remain independent of SPF/Core opacity.

## Controlled benchmarks

Hosted Ubuntu GitHub Actions, LuaJIT with JIT disabled, five independent fresh states per configuration. Native, approved 7f212e69 and corrected use identical SPF 1.51.5/Core 1.17.9 and pinned native methods. All values below are **total milliseconds**, not per-operation. Each 1,000-operation workload is intentionally accelerated; it is not a gameplay rate.

| Workload | Native A median | Approved B median | Corrected C median | C min–max; MAD | C minus B |
|---|---:|---:|---:|---:|---:|
| 1,000 title writes | 0.156 | 0.188 | 0.180 | 0.178–0.196; 0.002 | -0.008 |
| 1,000 stable time/distance refreshes | 15.466 | 15.596 | 15.619 | 14.696–15.715; 0.096 | 0.023 |
| 1,000 short (4/5-row) rebuilds | 69.760 | 68.808 | 102.879 | 102.124–104.065; 0.639 | 34.071 |
| 1,000 medium (40/41-row) rebuilds | 499.038 | 502.390 | 881.882 | 879.420–892.756; 2.462 | 379.492 |
| 1,000 large (119/120-row) rebuilds | 1387.121 | 1420.590 | 2536.933 | 2471.190–2563.445; 14.214 | 1116.343 |
| 1,000 marker/wrap rebuilds (40 rows) | 438.668 | 444.547 | 843.301 | 817.025–853.424; 10.123 | 398.754 |
| 1,000 collapse/expand transitions | 417.102 | 422.478 | 625.749 | 606.495–641.576; 8.325 | 203.271 |
| 1,000 replacements (8/12 rows) | 145.316 | 146.576 | 249.256 | 243.204–258.994; 4.052 | 102.680 |
| 1,000 opacity changes (0/25/75/100) | 0.015 | 2.913 | 2.921 | 2.768–2.967; 0.046 | 0.008 |
| 1,000 theme changes | 0.039 | 2.617 | 2.603 | 2.494–2.677; 0.057 | -0.014 |
| 1,000 width changes | 96.825 | 97.837 | 178.838 | 173.588–185.490; 2.793 | 81.001 |
| 1,000 hidden native ticks | 0.293 | 0.288 | 0.311 | 0.285–0.314; 0.003 | 0.023 |
| 1,000 explicit hidden theme changes | 0.038 | 2.566 | 2.592 | 2.483–2.719; 0.109 | 0.026 |
| 1,000 rebuilds after disabling skin | 80.757 | 83.234 | 84.699 | 81.747–87.171; 2.167 | 1.465 |

Cold activation: A 0.002, B 0.191, C 0.228 ms (C 0.220–0.258, MAD 0.008).
First native tracker render: A 0.605, B 0.632, C 0.674 ms (C 0.660–0.693, MAD 0.013).

A complete audit JSON includes all trials' aggregate summaries, counters and variability. [Measured workflow](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/47110032429). This report-only commit retains the exact measured runtime/test fixtures; its CI reruns validation.

Interpretation:
- Stable time/distance C minus B is 0.023 ms per 1,000 updates; title difference is -0.008 ms. These are within trial variability. Counters, rather than tiny timing differences, establish zero correction callbacks/cosmetic writes on these stable paths.
- Full rebuilt rows have a real extra measurement pass: short +0.034 ms/rebuild; medium +0.379 ms/rebuild (~75.5% vs B); 120-row stress +1.116 ms/rebuild (~78.6%). Marker/wrap stress +0.399 ms/rebuild. These are correctness costs, not claimed optimizations.
- The model's GetStringHeight parses simulated text in Lua and allocates temporary parser data. Real WoW uses a client font engine/cache. Neither percentages nor absolute hosted rebuild costs establish live FPS or real font-metric cost.
- Both B and C perform exactly 13,120 native layouts in the complete resource workload. The correction does not introduce recurring native rebuilds. Ordinary countdowns remain on Core's changed-text fast path.
- Theme/opacity timing and write counts remain effectively unchanged; no speculative caching/rewrite was justified.
- Normal Show/Hide has no adapter script or hook. Repeated visibility/lifecycle behavior is tested; 1,000 pure visibility toggles are not separately timed. Actual delayed layout rendering and UI-scale pixel rounding require the client.
- Native theme/opacity columns include only test-driver cost because the native addon does not process EUI settings.
- No claim of zero impact: full layouts gain one active-row pass and disabled forced layouts retain one inert hook callback.

## Allocation, retained memory and resources

Allocation churn with GC stopped (whole source-shaped fixture, KiB; not retained memory):
| Workload | Native | Approved | Corrected |
|---|---:|---:|---:|
| 1,000 time/distance ticks | 3111.531 | 3095.477 | 3095.273 |
| 100 large row layouts | 10490.309 | 10490.254 | 12483.715 |
| 1,000 theme changes | 0 | 265.625 | 265.625 |

Extra layout churn includes the simulated Lua font parser invoked by the correction. The adapter does not allocate per-row tables/closures or retain a row cache. Actual SPF creates rows/text/click closures during its native rebuilds. Theme churn is unchanged from the approved adapter.

After peak 120-row warmup:
| Whole fixture resource | Native | Approved | Corrected |
|---|---:|---:|---:|
| Frames | 130 | 131 | 131 |
| Textures | 1 | 3 | 3 |
| FontStrings | 242 | 242 | 242 |
| Hooks | 0 | 1 | 2 |
| Active event registrations at rest | 0 | 0 | 0 |
| Heap, KiB median | 1601.004 | 1665.800 | 1668.960 |

The skin's extra frame is the existing deferred-event frame, not an extra tracker panel; its two textures are the approved fill/accent. Corrected versus approved adds one section hook and about 3.16 KiB whole-fixture retained setup heap, with no UI objects. No OnUpdate, timer, polling, constructor/global hook or new event subscription is added.

Five successive 1,000-cycle stress batches combine native replacements, ticks, theme and opacity changes after peak-pool warmup:
- Native median last-minus-first retained heap: +0.023 KiB; range -0.023 to +0.047.
- Approved: -0.016 KiB; range -0.078 to +0.313.
- Corrected: +0.055 KiB; range -0.414 to +0.211.
- Frame/texture/FontString/hook counts do not grow. Pooled native rows retain their native peak; adapter keeps no strong row references.
- Small heap movements are GC/table bookkeeping variation, not evidence of monotonic growth. This bounded stress result is not a guarantee about all live-client allocations.

## Regression evidence and limits

Passed in all four source combinations:
- Unskinned and approved-source reproduction of marker-after-measurement overlap.
- Corrected and late-activation geometry: final Text height equals reserved line height; native line gap retained; growing/shrinking/empty/reused rows.
- Short/long destinations, mixed hearthstone/walk/fly/zeppelin/note rows, 0–120-row replacement/pooling, modeled scales 0.75/1/1.5, changed native row font sizes.
- Stable countdown/title updates, explicit native rebuilds, collapse/expand, combat deferral/recovery, protected/foreign/secret-sentinel guard rejection.
- 2,000 theme/opacity iterations without UI/hook growth; 0/25/75/100 saved opacity values; header/background/10-unit padding regressions.
- Actual SPF initialization/lifecycle/menu tests; actual Core section and host tests (237 checks at 1.17.8, 246 at 1.17.9); source-backed viewport/padding test.
- Full available repository Lua regression/package validation; Retail/absent/initial-combat guards and independent saved preferences.
- Uploaded install ZIP re-downloaded on a clean runner: all 85 runtime files equal the exact commit, one addon folder, 52 deferred skin factories.

General suite skips remain explicit: official Spy source fixture and unrelated Details geometry/persistence sources are not supplied to this task. The generic runner's SPF pinned-source skip is covered separately by this workflow's four-combination source matrix. Existing Nearby source checks run separately; Nearby runtime files are byte-for-byte equal to the prior approved implementation. No unrelated skin is modified.

Client FontStrings, native font metrics/cache, frame animation, protected execution and true secret values cannot be reproduced fully by hosted doubles. Secret sentinels verify guard order only. The actual native Module/Block and SPF/Core section code execute, but attachment host/client layout services are doubles; actual Core host tests execute independently. No in-game FPS, taint or combat-safety certification is claimed.

Compatible future version metadata is not rejected because the runtime has no source-version gate. Structure/ownership changes fail closed per component. A future replacement of the host API object or line-template contract requires renewed source review/reload; no polling attempts to recover unknown APIs.

## In-game acceptance checklist

1. Reproduce the reported walk to Grom'gol followed by flight to Kargath; confirm 0:14 occupies its own measured row space and never overlaps the flight.
2. Repeat around wrap boundaries at narrow/wide native widths, normal UI scales and the user's font; test wrap and unwrap as time strings change.
3. Replace journeys with short/long, hearthstone, flight and departing-transport routes; collapse/expand, finish/cancel and reopen.
4. Verify row clicks/tooltips, header totals, scroll overflow and simultaneous EUI Quest Tracker/other Core sections.
5. Check EUI opacity 0/25/75/100, native opacity independently, theme changes and exactly the approved visual tail. Reload twice with a saved custom opacity.
6. Repeat in combat and after recovery; inspect actual Lua/taint/protected-action errors. Confirm no one-frame overlap while queued native layout completes.

Keep PR #114 draft. READY means code/source/package review is complete for this local correction; final visual correctness and release inclusion await the user's client verification. No Nearby Services final audit or other module implementation is part of this change.
