# BugSack Send action and private dialog polish

Draft PR #120, continuing its user-approved navigation fix.
Approved layout baseline: `aafe8f6a06c92bb916d33c5c9262fa98d126bb7a`.
Initial measured polish runtime: `a65461bee7f9380f0ab58dce76e8919abaabb243`.
The final candidate also caches popup enabled states; redundant valid-recipient Enable calls no longer rewrite label fonts.
Production remains v1.7.0; this is an untagged test candidate.

## Why these surfaces remained native

The layout correction deliberately stopped treating the new title Send action
as a footer text button. That fixed the anchor chain, but left its red native
artwork visible. The send dialog is an anonymous UIParent child created by a
private function, outside the existing named BugSackFrame root. Generic root
scanning could not discover it safely.

The screenshots confirm the approved navigation layout and the two remaining
styling gaps. Their displayed MRT error is native error content, not a bug this
task attempts to fix.

## Main Send action

Use the existing public EUI **PageButton** primitive through the scoped soft
facade: a compact matte surface, understated edge, white outgoing chevron and
hover wash. The native icon-sized dimensions and RIGHT → Close LEFT anchors
are unchanged. There is intentionally no full “Send bugs” caption squeezed
inside the small action; its native translated tooltip retains that text.

Reuse its existing pushed-state texture for a restrained accent-tinted pressed
wash below the chevron. No new pressed overlay or per-click repair hook is
created. Native button-state rendering chooses that existing region. The EUI
primitive supplies hover and disabled-opacity handling; no native click,
tooltip or state script is replaced. Accent paint changes only at initialization
and theme invalidation.

Older footer Send controls retain their approved text-button treatment.
Unknown future layouts remain native.

## Dialog discovery and ownership

The inspected upstream private `showSendPopup` finishes by focusing its recipient
EditBox, after assigning the message, enabled state, dimensions and visibility.
Its only inspected opening call is the owned Send click. One owner-specific
post-click HookScript reads `GetCurrentKeyBoardFocus()` after the native action.

Validate:

1. Exact named Send action remains a direct child of BugSackFrame.
2. Current focus is a nonprotected/nonforbidden EditBox.
3. Its parent is a shown Frame directly under UIParent.
4. Input TOP → owned paragraph BOTTOM; paragraph is a FontString on that frame.
5. Native input validation, Enter and Escape handlers exist.
6. Confirm is a direct child Button anchored BOTTOMRIGHT → dialog BOTTOM,
   and Close is a direct child Button anchored LEFT → Confirm RIGHT.
7. Both buttons retain native click handlers.

Only that focus-derived frame's direct children are examined, once. The native
PortraitFrame base template has seven child frames; the addon adds three
controls. The bounded check permits up to twelve, allowing a small compatible
extension while declining unexpected hierarchies. Reopenings use the verified
input/frame pair and recheck parentage; repaint and label-state bindings also
recheck both buttons before writing. No UIParent enumeration, private upvalue
extraction, global constructor hook, polling, timer or OnUpdate is introduced.

The native API is used in
[Blizzard's EventImplementation.lua](https://github.com/Gethe/wow-ui-source/blob/ff5f9e75ada8a1114ee161bf83b6ae7dcf80dd32/Interface/AddOns/Blizzard_Game/Mainline/EventImplementation.lua).
Owned template structure was inspected in both
[Forever](https://github.com/reckhou/WoWBlzCode/blob/f3b59e71439cbcdf36201f25943193b9d91408a6/Forever/BlizzardInterfaceCode/Interface/AddOns/Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml)
and [Retail](https://github.com/reckhou/WoWBlzCode/blob/f3b59e71439cbcdf36201f25943193b9d91408a6/Retail/BlizzardInterfaceCode/Interface/AddOns/Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml).

This is a source-specific completed-click contract, not a universal ownership
API. If focus was redirected, the API is absent, a control is protected or the
structure changed, leave the popup native. A first-ever Send invoked before
the adapter was initialized cannot be retroactively identified; reopen it
after activation if needed. No speculative fallback scan is used.

## Cosmetic scope

- Public EUI Shell on the verified popup; suppress only its instance NineSlice
  and native backdrop; use the existing contained portrait helper.
- Public EditBox styling on its recipient field.
- Public Button styling and enabled/disabled label handling on Confirm and Close.
- EUI font on the popup title.

The explanatory paragraph, its font, content and native automatic height
calculation remain **native**. There is no recursive dialog scan and no
re-fonting after upstream has measured its wrapped text. Native size, anchors,
focus, validation, recipient payload, filtered/session selection, Enter/Escape,
Close and Send handlers remain unchanged.

Direct public calls avoid traversing newly created EUI decorative children.
There is no dependency on PR #119 and no shared-helper modification. No new
popup OnShow observer is needed: all inspected openings finish through the
same owned Send click.

One existing module theme refresh drives cosmetics. A single additional theme
invalidation callback increments a revision; initialized dialogs are repainted
only on theme changes, not ordinary navigation or every reopen. The known
dialog reference is bounded to the addon's one native reusable popup. Existing
combat deferral handles a validated popup opened in combat; no protected frame
is mutated.

## Source-backed validation

Same immutable source matrix as the navigation report:
BugSack 12.1.10 / 12.1.11 / 12.1.12 and EUI 9.9.6 / 10.0 / 10.1.3,
both Retail and Forever. Complete upstream sack.lua and extracted actual EUI
Button, PageButton, Shell, SolidTex and CoverFit functions run in isolated Lua,
with historical constants retained. A targeted valid-recipient typing regression also checks that unchanged button states do not rewrite fonts. Native pixel/animation/template services
and edit-box presentation are modeled, not a full client renderer.

- All 18 candidate configurations pass.
- The production v1.7.0 layout negative controls still fail as expected.
- Approved-layout baseline fails **30 new negative checks**: 12 unskinned
  modern title actions and 18 unskinned dialogs.
- Native Send/Close/Enter/Escape execute. Session and filtered payloads are
  intercepted in a fixture-only recorder; nothing is sent to actual players.
- Confirm disabled/valid/invalid states, focus, paragraph font/height, input
  and button non-overlap, title bounds, theme changes and main layout asserted.
- Unrelated focus is rejected. First popup construction in combat defers
  cosmetics and styles on recovery.
- Repeated popup cycles create no additional frames, textures, FontStrings
  or hooks after warmup. Existing search input scripts remain unchanged.

The registered ordinary suite explicitly skips the external BugSack test when
source inputs are absent; dedicated CI supplies every required pin. Other
existing optional Spy/Details/SPF source skips remain documented skips, not passes.

## Matched performance

Measurement run [48997882539](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/48997882539)
uses the initial runtime cited above, five fresh Lua 5.4 states per treatment/source,
alternating order on the same hosted runner. Native-only controls are included
in the uploaded raw data. Milliseconds: median (min–max). Warm rows are batches
of 1,000 operations. A later fixture-only change warms the pending title
theme invalidation before the popup loop; the initial runtime was unchanged at that measurement. The final state-label cache is validated and remeasured by the final-commit CI artifacts linked on the PR.

| Latest-source workload | Approved layout build | Polish candidate | Absolute change |
|---|---:|---:|---:|
| Cold activation | 0.436 (0.434–0.459) | 0.465 (0.450–0.482) | 0.029 ms |
| reopen ×1,000 | 232.035 (231.049–234.101) | 238.810 (236.791–244.145) | 6.775 ms |
| search ×1,000 | 118.208 (115.241–121.043) | 119.863 (119.491–121.589) | 1.655 ms |
| theme ×1,000 | 74.683 (74.136–74.887) | 78.878 (75.891–81.109) | 4.195 ms |
| refresh ×1,000 | 74.342 (74.190–74.913) | 78.486 (76.286–79.719) | 4.144 ms |
| popup ×1,000 | 244.550 (242.251–248.091) | 254.677 (252.555–262.696) | 10.127 ms |

The added latest-source cost is approximately **0.029 ms cold**, **0.007 ms
per main reopening** and **0.010 ms per popup cycle** in the Forever fixture;
Retail popup cycles add about 0.014 ms. This is measured CPU overhead for
the requested new styling/discovery, not a claimed live FPS result.

Latest fixture totals after all surfaces are initialized:
**38 → 43 frames**, **40 → 51 textures**, **17 → 17 FontStrings**,
**82 → 94 counted hooks** (approved → candidate). These include modeled
pixel/template services; they are not exact native-client object counts.
There is also one bounded theme callback. No new events or recurring jobs.

For 1,000 popup cycles, GC-stopped allocation churn is
**31557.990 → 32136.287 KiB**; post-GC retained delta is unchanged at
**0.461 KiB**, including measurement bookkeeping. The older recorded loop
includes two one-time paint/geometry writes when a hidden title action first
catches up with a preceding theme change; the final fixture warms that transition
before measuring steady-state. No new cosmetics run for each countdown/search
update or hidden dialog refresh.

## Packaging and review

Only BugSack.lua changes under the installation folder. Shared Widgets.lua,
Scoped.lua, other skins, version metadata, settings and catalogs remain untouched.
Final CI and PR metadata link the exact commit, 88-file test ZIP, hash, and
independent downloaded-artifact verification. This package does not include
PR #119's shared correction.

Live font rasterization, caret, fractional scaling, real pressed-state rendering,
combat taint and addon combinations cannot be certified by hosted tests.

In-game review:

1. After /reload, hover/click the compact Send action; check normal, pressed,
   hover, disabled state and the native tooltip. Main navigation must remain
   as approved.
2. Open the dialog: matte frame, contained icon, readable native paragraph,
   themed input and Send/Close buttons, no clipping.
3. Type invalid/valid recipient text; test Escape, Close and Enter with care.
   The fixture verifies submission, but live testing need not send data to anyone.
4. Reopen repeatedly, change theme/accent and UI scale, then check combat recovery
   and Lua/taint errors. If discovery declines an unfamiliar structure it must
   remain functional and native.

**Fixed polish candidate; await visual/functional approval.**
No merge, tag, version bump or publication.
