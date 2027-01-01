# Gargul 9 texture-backed scrollbar compatibility

## Finding and responsibility

The installed Forever sources were inspected directly. Gargul is **9.0.0**
(`d41d59df6f2d5082c2bf7217a272903689541384`) and EllesmereUI is **10.2.7**
(`05dc19f5e1457582ab854223c090fdb7f5b5f2a6`). The seven relevant installed
files match their tagged sources after CRLF normalization. Installed
AddonSkins `Widgets.lua`, `Scoped.lua` and `Skins/Gargul.lua` match published
v1.7.1 (`8096d5dfbd939ee2266e4a630ce40bea0bf578d4`); the installed Gargul
adapter does not contain PR #122's row-text correction. These are file checks,
not an assertion that the client has reloaded those bytes since installation.

The nil method at WindowEngine line **148** is **GetRegions**, called on
Gargul's **Track Texture**, not a missing EUI global or an auction callback.
The incompatible primitive is `WSkin.ScrollBar`, documented in that source
as the MinimalScrollBar helper. It expects a Track **Frame** and a Thumb
**Frame** able to contain regions. Gargul 9's custom scrollbar instead has
Track and Thumb **Textures** directly parented to a normal Frame.

The source-backed path is:

1. `Classes/GDKP/Auction.lua` finishes native queue initialization and fires
   `GL.GDKP_QUEUE_UPDATED`. Its timer and event dispatch belong to Gargul.
2. `Interface/GDKP/BidderQueue.lua:_init` registers `open` for this event.
   `open` builds/reuses the window, refreshes the list and shows it.
3. AddonSkins `G.Completed` discovers `scope.Window` and calls
   `C.RefreshNow`. Scoped visits the window's List, whose `.ScrollBar` was
   constructed by `UI.ScrollBar` in `UI/Widgets/List.lua`.
4. `Scoped.lua:98` accepts that Frame under `H.Allowed` and dispatches
   `S.ScrollBar(f.ScrollBar)` without establishing the helper's Track contract.
5. WindowEngine `WSkin.ScrollBar` calls `FadeRegions(sb.Track)`;
   `FadeRegions` calls `frame:GetRegions()` on the Texture and fails.

This is an **AddonSkins adapter/API-contract mismatch**. Gargul's custom
scrollbar is valid, and the inspected EUI helper requires a different native
template. The exception's location is not evidence that EUI or Gargul is broken.
Both published v1.7.1 and PR #122's former `e2b0356` head reproduce this exact
failure against actual EUI 10.1.3, 10.2.3 and 10.2.7 helper bodies and Gargul 9
construction. Earlier Gargul 8.1.7/8.1.9 compatibility remains covered by the
separate retained contrast matrix; they are not asserted to have this new UI.

## Repetition and lifecycle

The new BidderQueue window is built once, then hidden/shown. Its List reuses
rows; content updates and item-usability callbacks do not create an AddonSkins
timer. Every relevant native queue event can reopen the window and invoke the
existing completed-window hook. Other Gargul 9 Lists, Scroll and TextArea also
use the texture-backed scrollbar constructor and can expose the same mismatch.

Importantly, EUI sets `d.skinned` before reaching the failing Track call, and
AddonSkins `H.Safe` deduplicates error strings per helper. Therefore the source
does **not** establish that the same cached scrollbar throws once per auction.
The reported `13x` can span client reloads, newly constructed bars or helper
lifetimes; attributing all thirteen occurrences requires live event evidence.
The first failure can also leave EUI's bar setup partially completed. Test with
a fresh `/reload` after installing the correction.

## Focused correction

Only `Skins/Gargul.lua` changes at runtime. Routing installs one wrapper on
the **Gargul-local styling facade**, not on the global EUI API. Before dispatch,
it recognizes the native custom bar by all of:

- Allowed, unprotected Frame.
- Current membership in Gargul's native weak `UI.Widgets` registry.
- Track and Thumb are verified Texture objects directly parented to that bar.
- Secret object/region values fail the recognition checks.

Matching bars keep their original native theme/hover/drag renderer. Their
width, range, thumb placement, callbacks and native drag-time OnUpdate remain
unchanged. No AddonSkins OnUpdate, setter hook, retry, timer, object, ownership
cache or callback replacement is added. Every other bar forwards the original
arguments and return values to the previous helper. Membership and parenting
are checked at dispatch, so a reparented or foreign object has no stale exemption.

This also covers the source-identical custom bars in Gargul's Scroll and
TextArea, without exempting their legitimate child controls from traversal.
Legacy Slider/AceGUI and native MinimalScrollBar paths remain unchanged.
The prior loot-cell ownership/contrast correction is retained byte-for-byte.

Shared `Scoped.lua` and `Widgets.lua` are unchanged. Their generic `.ScrollBar`
dispatch is a **potential** exposure for other custom widget implementations;
no other skin is confirmed affected here. This does not justify a global
structural heuristic or a shared redesign.

## Regression evidence

`tests/gargul_queue_spec.lua` executes production Widgets, Scoped and Gargul,
using the existing native-control fixture. The dedicated source runner supplies
the complete pinned Gargul ScrollBar constructor/methods, native BidderQueue
open/close bodies, and actual EUI SolidTex/FadeTextures/FadeRegions/ScrollBar
bodies. Native rendering, window/list construction services and item data are
modeled; no auction, bid, communication or game action is executed.

`scripts/test_gargul_queue_sources.py` verifies six negative combinations:
published v1.7.1 and the former PR #122 head each fail with the nil **GetRegions**
call on all three EUI versions. The candidate passes all three, five fresh
trials each. It covers first opening, warm reopen, queue updates, lazy window
replacement, disabled/enabled state, combat deferral/recovery, legacy/foreign
bars, reparented regions and nil-containing forwarded primitive returns.

Each trial exercises 1,000 reopenings, 10,000 native queue/bar updates and
1,000 explicit skin refreshes: **180,000 measured operations** across fifteen
trials, plus correctness checks. Native updates produce zero additional scans.
Warm windows retain identical Frame, Texture, FontString and hook counts.

Local Windows/Lua 5.4 results for EUI 10.2.7 (five fresh trials; fixture totals):

| Workload | Median ms | Range ms | Temporary heap KiB | Collected delta KiB |
| --- | ---: | ---: | ---: | ---: |
| 1,000 reopenings | 24 | 21–30 | 2,680.445 | -0.063 |
| 10,000 native queue/bar updates | 16 | 14–18 | 8,750.227 | -0.125 |
| 1,000 explicit skin refreshes | 277 | 262–298 | 29,294.289 | 0.891 |

These are whole-fixture timings and stopped-GC Lua allocations, not isolated
adapter overhead or native WoW allocation figures. The broken queue baseline
has no valid successful-operation timing comparison. The retained legacy
contrast runner separately compares five matched published/candidate workloads.
There is no claimed FPS improvement or live taint certification. The only new
runtime state is a fixed facade closure; zero UI objects, hooks or subscriptions
are added, and nothing runs during closed idle gameplay.

The full portable suite (70 tests), syntax/catalog/TOC validation and packaging
pass locally. The dedicated Actions job repeats source negatives, the older
contrast matrix, normal package validation and an independently downloaded
88-file artifact check against the final commit. Exact run/commit results and
download links are recorded in PR #122 after CI completes. General-suite
optional external-source skips remain explicit; they are not reclassified as
passes by this report.

## In-game review

Install the PR #122 test package with WoW closed, then `/reload`. During normal
authorized GDKP use, verify first BidderQueue opening, native queue updates,
closing/reopening and another queue/auction session without this Lua error.
Check scrolling, thumb dragging, minimization, queue item icons, native hover
actions and existing bidder controls. Do not start a real auction merely to
test the skin. Check ordinary Gargul options/loot rows, class/status colors,
theme changes, scale and combat recovery. Disable the Gargul skin and reload
to compare native behavior. Report any new error with its complete stack.

Hosted tests establish the wrong-object call and its exclusion, not live
auction correctness, actual pixels or client taint safety. Await in-game approval;
no merge, version change, tag or publication is authorized by this candidate.
