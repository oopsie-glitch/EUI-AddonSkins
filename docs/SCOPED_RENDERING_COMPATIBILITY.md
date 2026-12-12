# Scoped rendering compatibility hardening

Status: compatibility candidate; in-game approval pending. No release authorization.
Production comparison: v1.7.0 / `34e042ef9c61833cfeb7615f20d833eb0b8b9f6a`.
Runtime implementation: `5e1f2358b063abf079ebf8d25fe1dd8e54fd0d78`; later commits add validation/documentation only.
Research reference: [PR #118](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/118), documentation commit `bc2854cf5b95591cee91e169764c1a2267b7777f`.

## Confirmed mechanism

EUI's raised button border, introduced by upstream commit
[`7c2a7b5d`](https://github.com/EllesmereGaming/EllesmereUI/commit/7c2a7b5d90ffd2042e7006e1958dee3141748c7d),
contains a decoration root above the native control and a nested BackdropTemplate edge.
Scoped traversal could visit that edge after styling its button. Lua treats an empty
`bgFile = ""` as truthy: the old automatic panel classifier accepted it, and
`S.Panel` created an opaque fill at the decoration's raised level.

This is verified with actual shared Widgets/Scoped code, actual Attune and What's
Training registrations, and extracted public EUI Button/Panel implementations.
It establishes a rendering mechanism, not 11 confirmed live-addon regressions.
Posty's BACKGROUND-layer icon collision is independent. RareScanner's historical
startup rectangle remains unresolved. LFG's copper-field flash remains accepted.

## Small combined correction

Only two installable files change:

- **Widgets.lua / CreateDecorationBoundary:** a facade around public cosmetic
  primitives records newly created direct child roots during their first successful
  synchronous call. Roots point weakly to their original parent; keys and values
  are weak. Subsequent discovery excludes that verified subtree. A reparented root
  loses its exclusion. Existing children, unknown children created later, names,
  anonymity and raised frame levels are not ownership evidence.
- **Widgets.lua / CreateSkinHelper / H.Scan:** the new optional predicate defaults
  to nil for non-scoped callers. Scoped traversal stops only at a verified decoration.
  A bounded ancestry check also protects a targeted scan starting below such a root.
  Handled controls still recurse into native children.
- **Widgets.lua / HasPanelBackground:** automatic panel inference requires a
  nonempty, non-whitespace string background, retaining the existing icon exclusion.
  Nil/empty/edge-only backdrops and secret/invalid values do not prove a panel.
  Explicit adapter-owned `C.Panel` remains available.
- **Scoped.lua / RegisterScopedSkin:** installs the facade per scoped registration,
  passes the predicate into its helper, and guards explicit panel painting against
  a known decoration root. No global EUI function is replaced.

The facade preserves late-bound primitive replacement, argument and nil-containing
return tuples, native error propagation and coroutine yielding. It observes again
if the public primitive identity changes. Warm calls do not snapshot children or
allocate observation closures. Failure is not cached as successful construction.

There are no new UI objects, global hooks, timers, OnUpdate handlers, events,
native script replacements, private-table lookups or version restrictions.
Existing refresh scheduling and combat recovery remain in place. Protected and
forbidden objects are not observed; secret parent handles are not compared.
The correction never writes geometry, colours, opacity or target SavedVariables.

### Boundaries and deliberate limitations

This is evidence from synchronous public cosmetic calls, not a universal EUI
ownership detector. Pre-existing or asynchronously created unknown artwork cannot
be claimed safely. Nil/empty edge backdrops remain unfilled through classification,
but an unknown pre-existing decoration with a genuine nonempty background cannot
be distinguished from native content by this change. Do not add a blanket parent,
name, frame-level or anonymous-frame exclusion.

The initial snapshot has a small one-time cost. Warm traversal adds a weak lookup
and bounded root ancestry checks to existing discovery, while avoiding art
subtrees. No new discovery job runs during gameplay. Native WoW frame pools can
retain frames indefinitely; hosted weak-table collection does not prove live
frame collection. Existing skin restoration semantics are retained, not expanded.

## All 16 scoped registrations

Every production installer is executed by existing meaningful regression fixtures;
`test_scoped_caller_coverage.py` records this, ignoring unrelated test-only IDs.
This is installer/caller coverage, not execution of all 16 upstream addons in WoW.

| Registration | Exposure and intended change | Available validation |
|---|---|---|
| Attune | Automatic panel inference; protect public styling descendants | Actual registration + exact EUI sources; native raised panel/child retained |
| BugSack | Automatic panels; same boundary/classifier | Existing owned-window, controls and lifecycle assertions |
| Details! | Automatic panels; preserve dynamic API binding | Existing meter/options/tabs, native settings and replacement assertions |
| GTFO | Automatic panels; same boundary/classifier | Existing controls, native actions and state assertions |
| Gargul | Automatic panels; same boundary/classifier | Existing frames, controls, semantic artwork and lifecycle assertions |
| Guildy | Automatic panels; same boundary/classifier | Dedicated banner/tab/rail/dialog, theme, disabled/combat assertions |
| Myslot | Automatic panels; same boundary/classifier | Dedicated canvas/editor/actions/menu/reuse assertions |
| PallyPower | Automatic panels; same boundary/classifier | Existing buttons/native state/owned-root assertions |
| Questie | Automatic panels; same boundary/classifier | Existing scoped root/controls/lifecycle assertions |
| ThreatClassic2 | Automatic panels; same boundary/classifier | Existing meter/controls/native interactions assertions |
| What's Training? | Automatic panels; same boundary/classifier | Actual registration + exact EUI sources; late/native child retained |
| AtlasLoot Classic | Existing local decoration exclusion stays intact | Exact builds 13014/13051, normal and lazy menus, Classic/mode isolation |
| Altoholic | Generic panels already disabled | Existing appearance/state/lifecycle tests; native children remain traversable |
| ItemRack | Generic panels already disabled | Existing item/control/semantic appearance tests |
| KiwiFarm | Generic panels already disabled | Existing native preferences, fonts, appearance/reset tests |
| DBM | Existing no-background panel options retained | Existing bars, native redraw, colours, opacity, theme/combat tests |

The first 11 are potential exposure paths. Only Attune and What's Training are
demonstrated registration-level counterexamples in this fixture; do not label the
remaining nine as confirmed live regressions. Real nonempty content panels and
native buttons nested in already-handled controls remain styled.

All 54 skin files, Core, settings, catalog, TOCs, media and release metadata are
byte-for-byte unchanged from production. AtlasLoot's local correction and Posty's
ItemButton Quick Attach path are deliberately retained. RareScanner and LFG have
no adapter changes; their independent tests remain registered.

## Exact-source regression evidence

| EUI | Immutable revision | v1.7.0 empty-edge regression | Candidate |
|---|---|---|---|
| 9.9.6 | `8c3d32e2745cf218dc279459994ff168f47418a8` | Pass: legacy structure | Pass |
| 10.0 | `fd5a4a19b6f5035e26d51928b79b2c912f4667df` | Expected failure | Pass |
| 10.0.7 | `626f146ddad0f2453d8b655bbef2011e95588cdc` | Expected failure | Pass |
| 10.1.2 | `b9de6a68abdf6578ad628c6b698eebdf82773992` | Expected failure | Pass |
| 10.1.3 | `1672b1986352477bc9f81051ebc4459a81070351` | Expected failure | Pass |

10.1.3 was the latest published upstream when checked on 2026-12-12. Its inspected
engine and pixel code match 10.1.2 (engine SHA-256
`6341576b5c15db645b9b5b7c5620bb92284f34bbe213521c9a62b127ba475939`;
pixel SHA-256 `763e1fbdc8375f321c3c47d258c3d959d5f0d344ee344a14ad7156078c07b772`).
Historical file hashes are checked by the source script, not runtime allowlists.

Thirty source configurations cover five EUI releases × nil/empty backgrounds ×
generic/Attune/What's Training registrations. Twelve raised/empty production
negative controls fail specifically with `SCOPED_DECORATION_FILL`; all candidate
cases pass without benchmark bypass. Benchmark mode alone allows incorrect old
visual output so equal workloads can be timed; it is not counted as a functional pass.

Fixtures also assert genuine content panels, pre-existing unknown art, native
children of handled buttons, late controls, direct subtree scans, theme/native
edge reapplication, disable/re-enable, combat recovery, protected/secret inputs,
ownership release on reparenting, repeated application, weak lifetime, primitive
replacement, errors and yielding/return tuples. Foreign menus use unchanged
non-scoped helpers and the existing ownership/recycling regression suites.

Independent source tests retain all AtlasLoot assertions against builds 13014 and
13051 with EUI 10.0/10.0.7/10.1.2/10.1.3. The old AtlasLoot negative control runs its
original shared stack as well; the new shared guard would otherwise prevent the
old adapter's deliberate failure. Candidate tests execute the current local
AtlasLoot boundary plus the corrected shared stack. Posty 1.0.15's exact private
constructors and current EUI ItemButton/Panel source verify visible icons,
native text/status colours and no covering fill.

## Hosted performance and resources

Measurement run: [48975438208](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/48975438208).
Runtime bytes are the final implementation cited above. Five fresh Lua 5.4 states
per treatment/configuration, alternating baseline/candidate order on the same
Ubuntu runner. All times are milliseconds: median (min–max). Each refresh/theme
row is a batch of 1,000 existing callbacks, not a new job introduced by this patch.
Raw five-trial data are in that run's measurement artifact; the checked-in
summary records medians/ranges and resource counters for all 30 configurations.

| EUI / registration | Cold ms, baseline → candidate | 1,000 refreshes ms, baseline → candidate | 1,000 themes ms, baseline → candidate |
|---|---|---|---|
| v9.9.6 / generic | 0.216 (0.213–0.274) → 0.224 (0.222–0.227) | 18.240 (18.195–18.363) → 16.276 (16.222–16.294) | 19.077 (18.784–19.709) → 16.824 (16.409–16.920) |
| v9.9.6 / Attune | 0.317 (0.307–0.326) → 0.322 (0.317–0.333) | 30.975 (30.645–32.224) → 25.947 (25.914–26.758) | 32.184 (31.716–33.071) → 26.679 (26.048–28.134) |
| v9.9.6 / WhatsTraining | 0.261 (0.257–0.270) → 0.270 (0.264–0.275) | 20.984 (20.551–21.298) → 18.579 (18.397–18.825) | 22.062 (21.472–22.451) → 19.206 (18.860–19.451) |
| v10.1.3 / generic | 0.224 (0.222–0.247) → 0.204 (0.203–0.208) | 20.391 (20.220–21.642) → 16.822 (16.649–17.060) | 21.021 (20.644–21.692) → 17.564 (17.539–17.796) |
| v10.1.3 / Attune | 0.320 (0.319–0.335) → 0.313 (0.311–0.323) | 33.876 (33.797–34.396) → 26.742 (26.630–27.096) | 34.634 (34.526–34.861) → 27.376 (26.956–27.662) |
| v10.1.3 / WhatsTraining | 0.279 (0.271–0.290) → 0.267 (0.261–0.279) | 23.309 (23.230–23.615) → 19.331 (19.161–19.470) | 24.651 (24.585–26.210) → 20.454 (19.950–21.517) |

The raised-case baseline performs incorrect extra panel work, so its lower
candidate time must not be presented as a general speedup for every addon.
The legacy cases do not reproduce the opaque fill but still avoid scanning
observed decoration. One direct warm primitive facade call adds about 0.073 ms
per 1,000 calls (0.305 → 0.378 ms in the latest generic fixture); it adds zero
hierarchy reads, writes or allocations beyond the identical measurement harness.
The first isolated button call is 0.019 → 0.022 ms; late child discovery is
0.089 → 0.070 ms. These tiny hosted differences do not establish live FPS impact.

| v10.1.3 registration | Refresh allocation churn KiB, baseline → candidate | Post-GC delta KiB, baseline → candidate | Frames / textures / fonts, baseline → candidate | Method hooks / script hooks / event frames, baseline → candidate |
|---|---|---|---|---|
| generic | 4245.836 → 3391.617 | 0.766 → 0.703 | 22/18/7 → 22/13/7 | 6/32/1 → 1/24/1 |
| Attune | 5964.336 → 4847.023 | 0.453 → 0.328 | 19/16/6 → 19/11/6 | 7/32/1 → 2/24/1 |
| WhatsTraining | 4706.461 → 3852.180 | 0.391 → 0.328 | 19/16/6 → 19/11/6 | 7/32/1 → 2/24/1 |

Counts above are total fixture objects, not objects created by the ownership
guard. Five unwanted panel fill textures and their associated hooks disappear
in the raised/empty case. Existing legitimate cosmetic writes stay at 3,000
per 1,000 full refreshes; this patch adds no writes. Every measured warm batch
adds zero frames, textures, FontStrings, method hooks or script hooks. Candidate
generic refresh hierarchy reads fall from 11,000 to 7,000; parent reads rise
3,000 → 6,000 because ownership is checked. Attune parent reads instead fall
37,000 → 24,000 after decorative descendants are skipped.

Disabled batches have zero hierarchy reads, writes, object/hook growth on both
sides (about 0.10 ms / 1,000 attempts). Post-GC deltas below 1 KiB include fixture
measurement bookkeeping and are bounded; stopped-GC churn is explicitly not
retained memory. Weak-lifetime tests collect obsolete hosted owner/child cycles.
No live long-session memory, actual font rasterization, FPS or taint certification
is claimed.

## Validation, packaging and skips

The branch's standard Validate addon workflow runs the complete registered Lua
suite and package/catalog/version checks. A separate read-only Actions workflow
runs the exact sources, all-caller coverage and independent AtlasLoot/Posty
pipelines, then builds and independently downloads/verifies the test artifact.
PR metadata links the exact final commit, CI runs and downloadable artifact.

Packaging must contain exactly 88 installable files under one EUIAddonSkins
folder, each compared to the exact commit. Only Widgets.lua and Scoped.lua may
differ under the runtime folder; no version, adapter, settings or media drift is
allowed. This is an untagged test candidate with unchanged 1.7.0 metadata.

Source-dependent skips in the ordinary full suite are not passes:
official Spy SharedMedia; Details native geometry/persistence; SPF pinned Nearby
Services/coordinated, compass and utility source lifecycles. Their source-shaped
registered tests still run. This patch does not change those adapters. Exact
EUI history, actual Attune/What's Training registrations and the AtlasLoot/Posty
source pipelines run explicitly in the new workflow. No external addons are
bundled. Actual Retail/Forever rendering, protected execution and taint require
the game; no live client is available to this investigation.

## In-game approval checklist

1. After /reload, open Attune and What's Training first, then reopen, change theme
   and opacity, and exercise lazy controls. Text/icons must stay visible; legitimate
   inset panels and native child buttons must retain their approved styling.
2. Smoke-test installed members of the other nine potentially exposed adapters,
   including Details tabs/menus, Guildy dialogs and Myslot editor. Confirm no
   missing panels, altered hover states, semantic colours or changed layout.
3. AtlasLoot Classic: module/subcategory and lazy category menus plus footer/search;
   Forever Bronze and Atlas Nav must remain native. Posty: Quick Attach icons,
   quality indicators, recipient selection and processing-state text.
4. LFG: selected/unchecked initial menu states and foreign dropdown isolation.
   RareScanner: owned map search and alerts. No new claim about the historical
   startup rectangle or accepted copper flash.
5. Disable/re-enable, open after combat, reload and repeat themes/reopening. Verify
   no Lua/taint errors or covering fills; report an actual screenshot if any
   previously correct content surface loses its fill.

**Recommendation: shared hardening candidate for in-game review.** The reproduced
classification/ownership defect is prevented with bounded bookkeeping and no new
recurring workload. Do not merge or publish before the user's visual approval.
