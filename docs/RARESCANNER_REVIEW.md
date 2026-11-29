# RareScanner visual and stability review

Draft PR #109; baseline v1.6.9, `5648e521a89d4715128aaf7fa3c7427790203b5e`. No detection, notification, profile or shared-helper changes.

## Sources and boundaries

User confirmed Forever 1.60.1.14. Inspected the GitHub-mirrored distribution, TOC and actual alert/Explorer constructors, XML and native callbacks. Retail 12.1.5.8 is a separate compatibility reference, not proof of equivalent Forever rendering.

| Distribution | Archive SHA-256 |
| --- | --- |
| Forever 1.60.1.14 | `d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4` |
| Retail 12.1.5.8 | `316decd33e398a0f7a8d29994258e194fe7a6c56f8b578a1b4298e75544424f7` |

Pinned URLs and checksums are in scripts/inspect_rarescanner.py. Archives are parsed as data in a read-only Actions job; only the isolated reviewed HideButton and sorting-construction excerpts are executed in test environments. Upstream code/artwork is not bundled or committed.

Verified public EUI S.Button keepKeys, S.Dropdown, S.SquareIcon and theme sources against EllesmereGaming/EllesmereUI's SkinAPI facade and WindowEngine implementation. Reused CreateSkinHelper, CreateSoftSkin and existing BindPopupOwner/BindPopupList rather than replacing menus.

## Findings

**Startup rectangle: currently not reproducible; not confirmed fixed.** Recent user in-game testing has not reproduced it. Ownership remains unconfirmed. The screenshot does not identify a frame. Forever creates RARESCANNER_BUTTON hidden at native 200x50 / scale 0.8; ShowButton completes native content and shows it only for an entity. HideButton hides both the model and alert outside combat; in combat it records pendingToHide. The skin adds a same-frame texture, with no independent visibility or delayed lifetime. The source-backed test executes actual HideButton and verifies inherited background visibility and native combat deferral. This does not reproduce the reported cold-login artifact or identify it conclusively. No forced hide, timer or visibility workaround was added. Compare a cold login with the RareScanner skin disabled; if the rectangle recurs, Blizzard /fstack can identify its owner while visible.

**Confirmed alert cosmetic defect:** the original Surface blanket-faded WantedHeart and WantedBackground, despite their explicit native wanted-offer lifecycle. Those regions now retain native artwork and visibility. Existing filter icons and native secure attributes, dimensions, scale, targeting, hover and click scripts remain owned by RareScanner. No display-button geometry correction is justified by the available evidence; the reported unspecified button problem still needs a popup screenshot with a real alert.

**Confirmed Explorer coverage gaps:** the explicit menu owner list omitted RareNPCList.OrderByDropDown and RareLoot.FilterDropDown. The separate RareLoot panel, its tauren background, pooled item rows and bulk checkbox were also omitted. Added these exact source-owned paths and one completed initialization hook; current pooled rows use one existing view callback. Sort and filter callbacks, labels, measurements and radio selection remain native. Expanded menus use the established reversible owner-bound helper.

**Menu overlap: partial source-level correction, live result pending.** Generic recursive discovery now excludes compositor menu containers/rows. The fixture reproduces those native objects appearing under an owned control and rejects font/button styling there. Owned sort/filter launchers now receive explicit styling without traversing their internals. No row widths, menu positions, labels, anchors or selection callbacks are replaced. Hosted tests cannot prove that this eliminates the pictured text overlap; do not claim the exact rendering cause is established.

## Visual pass

- Retain the existing two-texture outer centre lift.
- Slightly separate reading panels using the live panel colour source; no independent palette.
- Replace the missed RareLoot wallpaper with a calm matte surface.
- Use theme-derived row backgrounds while preserving native rarity/name/status colours, icons, portraits, category artwork and map.
- Cover sort and loot-filter dropdowns, the bulk checkbox and pooled loot rows.
- Style owned wanted/back action backgrounds while explicitly retaining their heart/arrow regions.
- Preserve the existing alert/navigation opacity setting and its scope; no SavedVariables migration.

## Validation and performance

scripts/package.py runs all 60 registered Lua suites, compilation, manifest/version/license and ZIP checks. Dedicated CI verifies pinned source hashes/versions, executes actual Forever HideButton and four-radio sorting construction/selection, rejects the released adapter with the new regression, and tests corrected menu ownership, foreign reuse, restricted rows, native actions/geometry/semantic colours, combat, theme and disabled paths.

Five fresh Lua states per adapter on the same Ubuntu 24.04 Actions runner, liblua5.4; 1,000 cycles per workload. scripts/benchmark_rarescanner.py reports host medians, colour/font writes, hierarchy reads, object/hook growth and post-GC retention. Figures in CI logs are synthetic source-shaped UI measurements, not WoW FPS, GPU cost, real combat taint safety or long-session native memory. The old adapter did not style the added loot-row path, so its near-zero row cost is not equivalent visual coverage.

Initial comparative run: warm alert/Explorer 23.104 -> 24.200 ms; theme refresh 111.340 -> 86.447 ms; closed unrelated-addon event 0.321 -> 0.354 ms. No UI-object/hook growth or positive retained-memory growth in measured warm workloads. The candidate styles additional loot rows (~3.95 ms / 1,000 callbacks in that run). Later exact-head runs are authoritative; timings vary by runner load.

No new global hooks, polling, timers or gameplay update handlers. The added control coverage is bounded; menu hooks already existed. Native menu trees excluded from generic scanning reduce both traversal and permanent skin-object registration. Downloaded artifact verification compares every one of the 83 runtime files byte-for-byte with the exact task commit and excludes development/source files.

## In-game review

1. Cold login and /reload with skin enabled/disabled; record the rectangle's exact frame if reproducible.
2. Trigger a real alert and wanted offer; inspect filter/unfilter, close, previous/next, hover and native actions.
3. Open Explorer repeatedly; test every sort radio and nested filter, outside-click/Escape, resizing and UI scales.
4. Scroll rare and loot lists; check rarity/status colours, icons, checkboxes, selection, map, tooltips and rescan.
5. Change theme/accent and alert opacity (0/80/100%); enter/leave combat and inspect Lua/taint logs.

The user has approved the current visual design. Final release approval and broader live-client taint/performance verification remain pending. See [final audit](RARESCANNER_FINAL_AUDIT.md). No merge, tag, version bump or publication.
