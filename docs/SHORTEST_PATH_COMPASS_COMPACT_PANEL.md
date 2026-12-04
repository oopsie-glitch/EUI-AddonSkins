# Compass compact panel refinement

PR #114; approved starting point e6d9f89fde73cf82580987e840efadd900605eb4. Experimental visual review only. Nearby Services, Journey Tracker, Arrow and upstream files are unchanged.

## Cause and scope

The initial EUI texture used SetAllPoints on the entire native 360×65 compass root. That root reserves space for the heading ribbon plus the independently positioned route markers and distance/time readouts. It also spans the fading tick endpoints. A uniform fill exposed that reserved space as a broad banner.

The fix changes only EUI's own background anchors/height and adds one decorative accent texture. It does not change the root, native Backdrop, ticks, labels, marker/readout placement, scripts, scale, fade, visibility, navigation or discovery mechanism.

## Static content bounds, not moving-frame tracking

Verified UI/Compass.lua in SPF 1.51.4, 1.51.5 and 1.51.7 lays out 24 ticks around 2pi, with a pi-wide ribbon. Adjacent projected ticks are therefore root width / 12 UI units apart. The background is inset by one pitch at each edge. At the native 360-unit width this yields **300 UI units**, centred within the tick region. The outer fading ticks can extend beyond it; the background does not chase them during rotation.

Native ticks begin 6 units below the root top. Major ticks are 10 high and their labels are anchored 4 units below them at a native 14-point size. The fill begins 2 units below the root top and has height 10 + major tick height + largest valid cardinal point size: **34 UI units** in the verified layout. Its bottom is at root y=-36, retaining 2 units of air below the cardinal letters. Only the heading ribbon is framed; the moving route icons and distance/time readouts below it remain native and unclipped.

These anchors and height are established once on construction. Parent scaling scales them automatically. There is no GetPoint/geometry work, hook or cosmetic update during movement. Unknown/unsafe dimensions leave the optional panel uncreated rather than passing unsafe values to client APIs.

The independent EUI fill stays below the native SPF Backdrop, at BACKGROUND sublevel -2. SPF's native background remains untouched and can still cover the full native root if the player enables it.

## Accent and opacity

A single 1-unit OVERLAY texture follows the compact fill's top edge and uses S.GetAccentColor. It inherits the native compass root's visibility/opacity/scale and is hidden/restored alongside the EUI component. It does not cover the ticks, cardinal text or markers.

The top line remains visible at EUI background opacity 0%, consistent with Journey Tracker's separate accent line. The opacity slider affects the matte fill only; default remains 0%, existing saved values persist, and SPF's independent opacity is never synchronized or overwritten. Accent colors are written only after real color changes or restoration/re-enable; opacity/manual refresh does not continually rewrite them.

Resources: one additional texture for the requested line, no frame, FontString, callback, event, timer or hook additions. Existing discovery/combat guards remain intact.

## Regression and measurement

The previous implementation must fail the compact-anchor regression. The candidate runs the existing nine SPF/Core source combinations and lifecycle scenarios plus:

- 300×34 calculated UI-unit background bounds, -2 top inset and a 1-unit line following the exact same top edge.
- Actual native Render positions over 360 headings enclose the static panel; no geometry writes occur while turning.
- Native scale 70/100/130/180% without changing root width, tick geometry or cosmetic anchors.
- Background opacity 0/25/50/75/100%, independent native background, saved opacity and default 0%.
- Theme changes, combat recovery, component disable/restoration, resource reuse and unchanged warm refresh writes.
- Byte-for-byte preservation of Nearby Services and Journey Tracker.

The dedicated workflow compares native, the approved wide-panel adapter and the compact candidate in five fresh processes. Geometry-test sweeps are excluded equally from timed benchmark setup. Report timing distributions rather than inferring real-client FPS. The normal repository suite/package and source-dependent jobs remain enabled; external-fixture skips are not counted as passes. Uploaded install files are compared byte-for-byte against the final commit.

## Live review

Install the test build and /reload. Review opacity 0/25/50/75%, turning, heading-only and guided modes, native compass scaling, accent/theme changes, arrival and combat. With SPF's own background opacity nonzero, its unchanged wider native fill may also be visible; use its own setting to distinguish the two layers. No automatic native preference change is made.

Confirm the compact ribbon and thin line are visually balanced at the user's UI scale, and that native markers and readouts outside the ribbon remain legible. Hosted tests verify source geometry/state, not actual glyph rasterization, GPU rendering, FPS or live taint safety. Await screenshots; no merge, tag or publication.

## New release recheck

SPF 1.52.0 tag resolves to f36fc142058217321748b85bc080b9ec02e7ee25; ForeverCore 1.18.1 to c2eccb31142f6c3ebee44626ca7f2cbd36c9e2ea. Compass.lua and APIKit.lua are byte-identical to the preceding verified releases. Compass settings retain the same public callbacks. Loader.OnReady adds an optional folder parameter; the existing one-argument call remains supported. The source matrix now includes these releases (four SPF × four Core revisions), and initial measurements use the latest pair. No runtime version gate or discovery change is needed.

Retention-only checks disable/flush LuaJIT after CPU/theme timing, then warm and repeat the same native refresh batch before/after collection. Earlier source runs showed a 7.48 KiB compiler-trace allocation despite fixed UI resources; compiler cache growth is not attributed to the skin. Timing still uses LuaJIT for native, approved and refined comparisons; retained-Lua results explicitly exclude that compiler cache.
