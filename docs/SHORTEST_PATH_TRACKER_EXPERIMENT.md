# SPF Journey Tracker: first visual pass

Target: WoW Forever. Draft PR #114; not approved for release. Nearby Services is unchanged from 5e4139ca086b12b518b42d98b950a431cee44984.

## Source and ownership

SPF 1.51.4 (e21632b6b49b11a9af7219be7c782bf7142ba6ff) and 1.51.5 (776994e32e6f4b6a675af5eff6562ff627e45325), UI/Tracker.lua and UI/Tracker.xml, create ShortestPathForeverObjectiveTracker with ForeverCore.TrackerSection.Create and the private ShortestPathForeverTrackerLineTemplate.

TrackerSection/TrackerLine are defined together in ForeverCore UI/TrackerSection.lua. They instantiate a private section using Blizzard templates; shared definitions are not skin targets. TrackerHost.Attach calls SetContainer and creates the native viewport before returning. SPF's initializer has completed its own spinner and callbacks before its scheduled attachment. The adapter observes only that public attachment, filtered by exact SPF frame identity, native line template, owned header and owned viewport. Already attached sections are found once during activation. No constructor, timer callback or native script is replaced.

Matching ForeverCore 1.17.8 (9b00dd312003bd2cef967599e9f04bb7651a26af) and current 1.17.9 (1e8bf0634a2fc2b0eaae811688090b45372175d4) have the reviewed attachment contract. Runtime does not enforce these versions.

| Surface | Owner | Prototype treatment |
|---|---|---|
| Section root, header and static Background instance | SPF instance, created by core/template | Matte fill behind its viewport; 1-unit accent top line; concrete EUI header font with native size/color |
| Header Shine/Glow/Spinner and minimize control | SPF-owned native animation/control | Native, unchanged |
| Blocks and lines | Core pools; SPF uses its own line template | Native fonts, colors, markup, scripts and recycling preserved; scoped completed-layout correction measures final rendered row height |
| Shared column, menus, scrollbar, quest sections | ForeverCore/Blizzard/other addons | Excluded |
| Nearby Services | Existing separate adapter | Byte-for-byte unchanged |

Blizzard's Header.Background is UI-QuestTracker-Secondary-Objective-Header. Its AddAnim writes alpha, so alpha-only suppression would be unreliable. Only the verified static artwork is cleared and restored on disable; animation objects, shine, glow and button regions remain intact.

The section's native full height can include clipped content. The noninteractive fill therefore anchors between the owned header and 10 UI units below the native scroll viewport, not to the full pooled body. Native viewport height measures rendered rows/wrapping and caps overflow; collapsed sections use the header plus the same small tail. Native viewport resizing/collapse automatically sizes the texture; the fill needs no layout hook or recurring geometry writes. The separate wrapped-row correction described below observes completed block layout and only repairs mismatched row heights. The tail does not increase native section height, reserved spacing or clip regions; 10 units matches the host’s existing inter-section gap without extending into the next section. A separately enabled shared ForeverCore backdrop remains native underneath, including at EUI opacity 0%. Saved EUI opacity values are retained; changing this default does not migrate preferences.

EUI visual reference: EllesmereUIQuestTracker/EllesmereUIQuestTracker_Skin.lua at 626f146ddad0f2453d8b655bbef2011e95588cdc (header font source and thin accent treatment). No EUI private tracker functions are called and no upstream code or media is copied.

## Settings

Normal Blizzard Skins+ entry: EUI AddonSkins - Shortest Path Forever - Journey Tracker.

Existing AddonSkins settings page: SPF Journey Tracker:
- Skin Journey Tracker: On by default; separate from Nearby Services and native tracker visibility.
- Background Opacity: 0–100%, default 0%. Changes fill alpha only, with no route queries or tracker rebuild.

Preferences are read lazily from EUIAddonSkinsDB.shortestPathTracker; defaults do not write to storage. Native SPF and ForeverCore SavedVariables are never modified. The existing per-skin master toggle also applies. No dependency on unmerged settings UI work.

## Lifecycle and performance

One source-verified API posthook on ForeverCore.TrackerHost.Attach; other sections return before inspection. One additional posthook is bound to the exact SPF section's LayoutBlock method. One small event frame registers regen only when needed. One theme callback and explicit refresh; no OnUpdate, polling, scans, travel-tick/UpdateText hooks, line hooks or per-row allocations. Two textures are created once. Protected/forbidden structures are left native; mutations defer in combat. Static font/texture restore ownership is scoped to the current SPF instance.

Shared font objects are never changed. The header-only concrete-font override preserves current native point size, including auto-scaling while styled, and adopts native face changes on later explicit refresh. No continuous enforcement of fonts/colors over row updates.

## Validation and limitations

tests/shortestpath_tracker_spec.lua covers completed attachment/late activation, ownership, viewport anchors, native header data, unchanged hot text/layout paths, idempotent writes, opacity 0/100, disable/restore, 2,000 theme changes, combat recovery and foreign/protected sections. Optional pinned source mode executes actual SPF initialization and actual core TrackerSection code; UI and host attachment client methods remain doubles. Upstream tracker lifecycle/menu/section/host specs are run separately against their actual sources.

Full repository regression/package CI and exact uploaded ZIP verification run on the task branch. See SHORTEST_PATH_TRACKER_AUDIT.md for the completed module audit and remaining live-client checks. This multi-module PR is not a release candidate.

Live WoW must verify active/paused/completed journeys, row clicks/tooltips, header totals/collapse, overflow, scaling/position, simultaneous EUI quests, combat and theme/opacity changes. The user has approved the header, background, opacity persistence and padding; the reported wrapped timestamp requires renewed live validation. Do not claim pixel parity or live taint/FPS validation from hosted tests.

An incompatible viewport/host is left native. A future host API object replacement requires adapter reload; no polling repairs unknown lifecycle changes.

## Wrapped timestamp correction and audit

Native source ordering is a confirmed defect: SPF calls AddObjective, which measures line.Text at the current Dash width, and then SetLineMark changes Dash to a wider icon. The remaining text width can shrink after the line frame's height was reserved. The time is part of the same Text FontString, not a separately anchored timestamp. A static future-leg time can remain overlapped because core UpdateText measures only changed text; it cannot notice this unchanged-string width change. This reproduces in native and approved-skin source runs with deterministic test metrics. Our row fonts and anchors were never changed.

The local correction posthooks only this SPF instance's completed LayoutBlock. It reads final GetStringHeight for current owned private-template lines and changes only mismatched line heights and the counted block/section totals. Existing native anchors move subsequent rows; native EndLayout and core viewport layout consume corrected totals. No fixed row padding, extra native layout, countdown callback, row cache, text/format/color/icon write or shared-template mutation is added.

Protection, secret/finite-number, current-parent, private-template and active-line guards apply before geometry writes. Cached/fixed-height blocks remain native. One coalesced MarkDirty is requested when binding so an already visible tracker gets one native rebuild. During normal initial attachment it joins the already queued build. Disabled hooks remain installed but return before row traversal. No geometry snapshot is restored: the correction represents the row's actual native content size, not a saved appearance preference.

Five fresh Lua states per native / approved 7f212e69 / corrected configuration run actual SPF Tracker, actual TrackerSection and pinned Blizzard Module/Block functions. Client font metrics and the attachment host remain doubles; actual core host/section/menu tests run separately. Benchmarks report source-operation counts, timings, allocation churn and retained heap; they do not establish client FPS, native font-cache cost or live taint safety.

The main recurring path has zero added callbacks during stable title/time/distance updates. Full block rebuilds deliberately add one bounded row-validation pass. Large synthetic rebuild costs must not be hidden or interpreted as continuous navigation overhead. Explicit theme changes still update only the two owned decorative textures; no row font changes are imposed.

Source-backed tests cover native/baseline failure, corrected final row rectangles and native spacing, mixed modes, varying widths/fonts, modeled scaling, countdowns, pool reuse, collapse, delayed skin activation, guard rejection, 2,000 look changes and opacity persistence. Real WoW glyph metrics, pixel rounding, queued-layout rendering order and combat/taint behavior still require in-game verification of the reported Grom'gol row and adjoining flight row.

The audit and complete five-trial tables are recorded in draft PR #114. This is a Journey Tracker module review; the multi-module PR is not a release candidate. Nearby Services is unchanged.
