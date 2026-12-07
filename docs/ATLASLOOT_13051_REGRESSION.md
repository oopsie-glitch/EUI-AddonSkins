# AtlasLoot Continued 13051 Classic control regression

## Baseline and evidence

This is an isolated correction on published v1.6.9 / main
`5648e521a89d4715128aaf7fa3c7427790203b5e`. SPF PR #114 and
AtlasLoot Forever cross-compatibility PR #69 are excluded.

The affected client uses EllesmereUI **10.0.7**. The user confirmed that
disabling the AtlasLoot EUI skin removes the rectangles.

Official archives inspected in ephemeral GitHub Actions storage:

| Build | Source | SHA-256 |
| --- | --- | --- |
| 13014 | [Supplied exact archive](https://github.com/user-attachments/files/35548736/AtlasLootContinued-Forever_13014.zip) | `f3a7ffc65480a92c7b18961409087d9b2f83b1bf9d942fcd230b3cc28d479a1d` |
| 13051 | [Official CurseForge file 10028367](https://www.curseforge.com/wow/addons/atlasloot-continued/files/10028367), identified there as Azure DevOps build 13051 | `a839f74355443723be09bf28d39bf1397e7844234a6e71289fec38d145731160` |

Both TOCs declare the expected build. ZIP integrity and checksums are required
before use. Upstream files are neither redistributed nor printed in full in
Actions logs.

The Classic constructors `GUI/GUI.lua`, `GUI/Template_DropDown.lua`,
`GUI/Template_Select.lua` and the mode lifecycle in `GUI/Nav.lua` are
byte-identical between these builds. The GUI code difference is in NavSearch,
not the Classic controls. Therefore the source comparison does **not** support
attributing this defect to a changed Classic template in build 13051.

EUI source examined:
[`44c74fc651717777ece607c8c044e81c7a810a80`](https://github.com/EllesmereGaming/EllesmereUI/tree/44c74fc651717777ece607c8c044e81c7a810a80),
whose TOCs declare 10.0.7.

- `EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua`:
  Button, CompleteSetup, ApplyButton and ButtonBorder.
  SHA-256 `8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6`.
- `EllesmereUI_PixelPerfect.lua`: ApplyBorderStyle.
  SHA-256 `d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e`.

## Ownership and layering defect

AtlasLoot owns the dropdown frame, selected label/title and arrow button.
EUI's public Button primitive owns its fill, hover and border decoration.
The newer EUI button border uses a root at **control level + 2** and a nested
BackdropTemplate at that same raised level.

The old AtlasLoot adapter recursively scanned children created by its own EUI
styling calls. Returning true from its custom visitor suppressed generic
painting on that object, but did not stop traversal into descendants.
Consequently EUI decoration could be treated as an AtlasLoot panel by the
generic scanner. A background added to a raised decoration renders above the
native control's text regardless of its BACKGROUND draw layer.

The user's read-only live output establishes:

| Object | Observed state |
| --- | --- |
| Module field | Frame level 2 |
| Native named arrow | Level 3, seven regions, one child |
| Anonymous decoration root | Level 4, zero regions, one child |
| Its decoration descendant | Level 4; backdrop already cleared |
| Descendant artwork | Multiple regions with nil texture / alpha 0, one with nil texture / alpha 1 |

A nil GetTexture result does not mean a region is invisible: solid color
textures can report no file texture. The live state is consistent with the
raised decoration being repainted as a filled panel and its native edge
backdrop being removed. The precise **pre-skin** GetBackdrop return was not
captured, and is not inferred from that post-skin output.

The executable regression reproduces the failure with an edge-only backdrop
whose unused bgFile is an empty string (truthy in Lua). It also covers nil
bgFile and the older four-strip border shape. The published adapter fails on
the unwanted opaque decoration; the corrected adapter passes. This establishes
the scan-ownership defect without depending on a particular representation of
the original backdrop in every WoW client.

Affected examples are the Module and Subcategory fields, footer search and
Items/action controls. Any other Classic control whose public EUI primitive
creates child decoration benefits from the same boundary.

## Minimal correction

Only `Skins/AtlasLootContinued.lua` changes at runtime.

1. Observe the direct children created synchronously by the adapter's public
   EUI styling primitives.
2. Mark those new roots as EUI-owned decoration using weak-key tables.
3. Exclude their complete subtrees from both normal and synchronous
   category-menu scans.
4. Also exclude the adapter's already-owned outer cosmetic subtree.

The wrappers belong to this adapter's local styling facade; global EUI
functions, AtlasLoot functions and shared templates are not replaced.
Existing native children and later native controls remain discoverable.
Only the first application of each primitive to a control snapshots its
children. Warm calls delegate directly without repeating that snapshot.

There are no new hooks, events, timers, assets or UI objects in the runtime
correction. The primitive return tuple, including nil entries, is preserved.

No dimensions, anchors, fonts, palette, hover/selection rules, opacity,
scrollbar or item artwork settings change. This prevents a second styling
pass over EUI's own decoration rather than covering the rectangles with
another surface or recoloring labels to compensate.

## Classic-only compatibility

The active-mode guard remains based on the displayed runtime state
(`GUI.frame` exists and `GUI.Nav.active` is false), never the pending
SavedVariables selection. Favourites' independent `NavStyle.applied` gate
is unchanged.

Both exact builds execute their own GetStyle/SetStyle/GetLook/SetLook/Revert
and reload-dialog definitions in the hosted adapter fixture. Tests cover
initial Classic / Forever Bronze / Atlas Nav, pending and cancelled reload
choices, native fallback, queued callbacks, late construction, independent
Favourites mode, theme refresh and combat recovery.

No new version allowlist is introduced. Forever Bronze and Atlas Nav
continue to receive no Classic refresh traversal or decoration.

## Validation methodology and limits

`scripts/test_atlasloot_13051.py`:

- Verifies both exact archives and unchanged Classic constructors.
- Executes native mode/background functions from each source build.
- Executes the pinned EUI Button, ApplyButton, CompleteSetup and border-root
  constructor with client adapters.
- Checks the real PixelPerfect child topology against the pinned source.
  PixelPerfect rendering, geometry/masks and WoW's BackdropTemplate internals
  are modeled, not a live client renderer.
- Requires the published runtime to fail the opaque-decoration regression.
- Runs candidate ownership/layer assertions for dropdowns and footer controls,
  native click handling and return tuples, late controls, pooled menus,
  native edge reapplication, theme changes and combat guards.
- Runs five fresh Lua states per version of the adapter for benchmarks.
  Baseline benchmark mode intentionally permits the known decoration defect;
  it is not counted as a baseline functional pass.
- Checks bounded warm frames, textures, FontStrings, script subscriptions,
  secure hooks and event-frame counts.

The complete package regression suite also runs through `scripts/package.py`.
The Actions artifact is an installable single `EUIAddonSkins/` folder.
A separate job downloads it and compares the complete packaged path set and
all bytes with the exact commit; upstream sources and development files are
excluded.

### Hosted performance

Five independent fresh-state trials on runtime candidate `f03457f27be353ad13a174d3214e8585546f853a` (the runtime itself is unchanged since `ec5e3b3d3fe35a0b2aa5afe78a1dfe4983157a71`). Raised edge-only / empty-bgFile case; milliseconds unless noted. Ranges are min–max.

| Workload | Published median [range] | Candidate median [range] | Median difference |
| --- | ---: | ---: | ---: |
| Cold styling | 0.605 [0.561–0.633] | 0.531 [0.435–0.554] | -0.074 |
| 1,000 warm reopens | 127.449 [126.144–137.699] | 92.632 [89.261–93.765] | -34.817 |
| 1,000 selection + menu cycles | 311.473 [303.209–320.236] | 203.770 [198.339–204.771] | -107.703 |
| 1,000 theme/native-edge repaint cycles | 138.585 [135.893–143.606] | 88.314 [86.690–92.669] | -50.271 |
| Transient KiB, 1,000 reopens (GC stopped) | 10906.863 [10906.863–10906.863] | 7836.551 [7836.551–7836.551] | -3070.313 |
| Retained KiB after collection | 0.000 [0.000–0.000] | 0.000 [0.000–0.000] | 0.000 |

Reopens are about 27.3% faster in this fixture (about 0.035 ms per reopen saved). This is a reduced traversal cost, not a measured game FPS improvement. Cold timing differences are small and should not be overinterpreted.

The corrected raised case keeps 21 native/test helper frames. The surrounding fixture has 265 textures and seven FontStrings; the faulty baseline has five extra fills (270 textures). Secure hooks added during this case fall from 15 to 10 by avoiding the five spurious panel hooks. The candidate adds no runtime hooks. Script/event/frame/texture/font counts remain unchanged during 1,000 warm reopens and 1,000 theme/edge-reapply cycles. Warm retained-memory delta is 0.000 KiB in all five raised-case trials. Nil-bgFile and legacy four-strip cases also pass with stable warm resources. Counts include client adapters and other fixture objects; they are not a live resource census.

**Validation status:** both exact-build source runs, published-failure sensitivity, complete Lua regression suite and packaging pass. Final-commit GitHub Actions and artifact verification are required after this report is committed. No tests in the scheduled repository suite are skipped. Full WoW renderer/font metrics, live combat taint, actual keyboard/mouse interaction and first-login screenshots are unavailable in hosted tests and remain explicitly unverified.

These results use the same code and source inputs for both adapters. These are Lua 5.4
fixture timings, not in-game FPS, rendering latency or certification of taint
safety. Fixture allocations include mock tables used to model UI calls.
Resource totals from the surrounding fixture must not be interpreted as the
number of hooks installed by a single real window.

## In-game approval checklist

With AtlasLoot build 13051 and EUI 10.0.7:

1. Cold login and /reload into Classic; check Module/Subcategory titles,
   selected values, arrows, Items, Search and adjacent footer controls.
2. Open and scroll both dropdowns; choose dungeons/crafting categories.
   Check hover, selection, disabled buttons, clicking and item tooltips.
3. Type/clear searches; reopen AtlasLoot; change theme, opacity and UI scale.
4. Check Forever Bronze and Atlas Nav in separate reload sessions. Cancel a
   pending switch too; verify their native fonts/backgrounds remain untouched.
5. Check native fallback and combat recovery; report any Lua or blocked-action
   error.

Build 13014 has source-backed coverage; live screenshots from either build
remain necessary before declaring the corrected visuals approved.
No live WoW rendering, exact font metrics or taint certification is claimed.
