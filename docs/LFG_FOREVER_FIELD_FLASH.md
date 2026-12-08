# LFG Forever: dropdown field copper-flash follow-up

> **Historical experiment, superseded:** live testing confirmed that this correction did not eliminate the field flash. Its asset-free assertion was not a rendered-frame reproduction. The texture hooks have been removed; see [the final cleanup decision](LFG_FOREVER_FLASH_CLEANUP.md). Do not treat this report's former candidate or asset invariant as evidence that the flash was fixed.

Status: historical field-flash experiment; superseded by cleanup.
The user explicitly identified the flashing border as **the dropdown field
itself**, not the expanded popup.

## Baseline and verified ownership

Baseline: `31f749dc01fc7db26ad330c1d4f9bb5aa2523288`.
The supplied archives remain pinned and reverified:

| Build | Archive | SHA-256 |
| --- | --- | --- |
| 2.6.0 | [Original attachment](https://github.com/user-attachments/files/35919735/LFGForever.zip) | `68529acce2de99476226522242daacd9d277ffecd5b1a8b2d9c12c99febe6a6e` |
| 2.12.0 | [Updated attachment](https://github.com/user-attachments/files/35919719/LFGForever.1.zip) | `d1f22ad464dbb2354321170310bada82de244fec4b1cc95812fc74f1024fa7d8` |

Both builds' class filters, Playstyle, Languages and category/activity
constructors use `WowStyle1DropdownTemplate`. The updated raid configuration
also uses that template. The normal LFG-owned traversal handles other equivalent
fields structurally; it does not depend on these captions or release numbers.

Affected objects are each owned DropdownButton/Forever Button's direct
`Background` and `Arrow` Texture regions. The Classic template declares:

- Background: `common-dropdown-classic-textholder`.
- Arrow: `common-dropdown-classic-a-buttonDown`.

The Background is the full-field decorative holder; the Arrow also carries
native state-specific copper framing. They are distinct from EUI's replacement
fill, border and arrow, and from the shared compositor popup and its rows.
The adapter verifies current LFG root ancestry, texture parent and current field
identity before any mutation. Foreign controls and Blizzard's separate listing
creation screen are outside this boundary.

## Established lifecycle gap

The previous menu and checkbox fixes targeted descriptions, compositor rows,
initializers/resetters and `MenuProxy.OnShow`. Those cannot prevent the field's
own native artwork from being assigned.

Inspected public EUI `WSkin.Dropdown` is a one-time helper: it fades native
regions to alpha 0, adds its own fill/border/arrow, and returns immediately for
an already skinned field. It does **not remove the copper atlas assets** or bind
their native setters. The adapter additionally faded the native Arrow only
when its normal appearance pass visited the field.

The actual native source continues to assign these assets:

1. `ButtonStateBehaviorMixin` hover, down, up, enable and disable paths call
   `OnButtonStateChanged`.
2. `WowStyle1DropdownMixin:OnButtonStateChanged` writes the native Arrow atlas.
3. `WowStyle1DropdownMixin:OnSizeChanged` writes the small/normal Background
   atlas.
4. `DropdownButtonMixin:OpenMenu` generates/registers the description, opens
   the popup, then calls `OnMenuOpened`. These field state writes are separate
   from the popup initialization and may precede or follow that sequence.

The verified defect is retained/reassigned field decoration with no
instance-level repair at those setters. The live report locates the transient
exposure on the field. We do **not** claim hosted Lua identifies the exact
native C renderer/animation operation which temporarily exposes a faded asset,
nor assume the source mirror completely matches the client's internals.

## Focused correction

Only `Skins/LFGForever.lua` changes at runtime.

- Continue using the same public EUI Dropdown helper.
- Clear only the owned Background/Arrow texture assets, as well as retaining
  alpha suppression. A texture with no asset cannot display copper art if its
  effective visibility changes.
- Bind one secure **object-specific SetAtlas post-hook per owned native
  texture**. After a native state/size assignment, clear that asset
  synchronously before the setter returns. There is no timer, artificial
  hiding/showing, extra menu generation or whole-window refresh.
- Check current enabled state, combat, root ancestry, frame/texture safety,
  parent and current Background/Arrow identity on every repair. Foreign
  reparenting or a stale reference cannot authorize styling.
- Do not rewrite an already empty asset or already zero alpha. A native
  reassignment does require one clear; it is not a periodic repaint.
- Store only bounded per-field texture bindings. No new UI objects, events,
  OnUpdate, polling, global texture/menu hooks, constructor interception or
  native script replacements.

Native state values, text colours, click handlers, setter return values, field
dimensions, anchors, EUI replacement artwork, fonts and all menu interactions
remain native/current. Cosmetic disabling follows existing reload-based pack
behavior; hooks perform no work when disabled. Combat writes defer through the
existing recovery path; no new recovery mechanism is introduced.

`Menus.lua` is byte-identical to baseline, mechanically checked in source CI.
The selected indicator remains at OVERLAY/3 above the empty plate at 2; no
checkbox, popup generation, row initializer/resetter, pooled-row or menu
ownership code changes. No other skin or shared helper changes.

## Source identification

Native source mirror:
[Gethe 440c243](https://github.com/Gethe/wow-ui-source/tree/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns/Blizzard_Menu).
Relevant files are Classic/MenuTemplates.xml, Classic/MenuTemplates.lua,
MenuTemplates.lua, DropdownButton.lua, Menu.lua and
Blizzard_SharedXMLBase/ButtonStateBehavior.lua.

EUI source:
`2bf8113866f68e389788e45d0c4ab622a7a3b749`, public WindowEngine SHA-256
`8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6`.

Source CI prints SHA-256 for each inspected native file and executes the exact
native state/size methods and public EUI Dropdown function against isolated
frame/API adapters. Upstream files stay in temporary Actions memory/storage,
never in the addon package or full source logs.

## Regression evidence

`scripts/test_lfgforever_field_flash.py` substitutes only the requested
adapter baseline in the same fixture, restoring the candidate in a finally
block before packaging. The baseline fails:

`LFG_FIELD_NATIVE_ART: retained copper field atlas before display: No groups with`

The corrected implementation passes. This is an **asset-free field invariant**,
tested before popup construction and after native setters, not a recording of
the live screen. It is intentionally stronger than checking alpha or waiting
for the final popup appearance.

Eight representative field contracts cover No groups with, Show groups with,
Playstyle, Languages, category, activity, raid size and saved filters.
Tests include cold initialization, each first open, repeated opens/switches,
native hover/down/up/leave/disabled states, native label colour, resize,
nil-containing setter returns, theme changes, combat recovery, disabled skin
and foreign texture ownership. EUI's separate replacement arrow stays present.

The existing full menu tests continue to exercise selected/unselected/disabled
checkboxes, actual supplied selection constructors, pool orders, resetters,
scrolling/overflow, foreign reuse and the approved initial paint ordering.
The supplied 2.6.0 and 2.12.0 source checks and existing page/raid regressions
run unchanged. All available regressions and package checks pass; three unrelated
optional-source checks remain explicit skips (Spy SharedMedia, Details native
geometry and persistence). No relevant LFG source check is skipped.

## Matched performance and resources

Five fresh hosted Lua 5.4 trials on Ubuntu 24.04 at candidate runtime 8cec4d70,
against baseline 31f749dc; subsequent documentation/test changes do not alter
that runtime. Figures are CPU milliseconds, not live FPS or renderer timings.

| Workload | Baseline median (min–max) | Candidate median (min–max) | Absolute delta |
| --- | ---: | ---: | ---: |
| Discover/style 8 fields once | 0.170 (0.167–0.174) | 0.215 (0.204–0.217) | +0.045 |
| First dropdown open | 0.010 (0.010–0.011) | 0.018 (0.017–0.018) | +0.008 |
| 1,000 repeated opens | 3.072 (2.986–3.174) | 9.488 (9.315–9.619) | +6.416 (+209%) |
| 1,000 menu switches | 3.157 (3.099–3.258) | 9.925 (9.695–10.028) | +6.768 (+214%) |
| 1,000 field state updates | 0.358 (0.343–0.369) | 1.595 (1.575–1.646) | +1.237 |
| 1,000 explicit theme refreshes | 102.163 (100.773–103.062) | 122.565 (120.839–124.770) | +20.402 (+20%) |

The recurring absolute increase is about 6.4–6.8 microseconds per full open
interaction in this fixture; the native atlas writes are still performed, and
the repair clears their results before return. It is not a performance
optimization or a free change. There is no additional work on ordinary group
list refreshes or gameplay navigation when these native setters do not run.

- Eight fields add **16 texture-instance hooks**, once. Existing RegisterMenu
  hooks remain; no additional global hook/event subscription.
- Fixture UI objects remain **184 in both treatments**; no added frames,
  textures or FontStrings. Warm open/switch/theme stress adds zero objects or
  hooks after initialization.
- Native atlas assignments are unchanged in the matched workload. Alpha writes
  are unchanged (**24 total**) and already empty assets are not repeatedly
  cleared on theme refresh.
- For 1,000 repeated opens, measured GC-stopped heap churn is
  **531.25 → 1156.44 KiB**; selection updates **101.56 → 227.00 KiB**;
  theme refreshes **13208.06 → 14153.25 KiB**. These include the Lua fixture's
  table.pack-based emulation of secure hooks; real native hook dispatch is C.
  The repair callback itself constructs no table/closure on a state update.
- Post-GC retained deltas for opens: **-0.164 → -0.039 KiB**; switches:
  **+0.273 → +0.336 KiB**; theme: **+0.961 → +0.836 KiB**. These bounded
  fixture snapshots do not establish exact client memory consumption.
- Existing broad adapter/checkbox benchmarks also run. Their fieldless stubs
  do not measure these new texture callbacks; do not substitute those faster
  timings for the targeted field workload.

The small absolute interaction cost buys synchronous ownership-scoped asset
neutralization. No speculative performance refactor is included.

## Package and in-game approval gate

Actions builds the single-folder ZIP and separately downloads/verifies every
runtime byte against the final commit. The final commit, CI links, artifact
digest and download are recorded in PR #116 and the delivery message.
No TOC/version/catalog or release metadata changes.

Install the exact candidate, then /reload:

1. Open LFG Forever and hover/click **No groups with...** once. Watch the field
   itself during hover, mouse-down, release and first popup appearance. No copper
   holder/arrow framing should appear even briefly.
2. Repeat first opening for Show groups with, Playstyle, Languages, category,
   activity, raid selectors and owned saved-filter controls; then switch/reopen.
3. Confirm selected accent squares are correct before any clicks, including
   saved mixed selections/disabled entries. Test scrolling and dismissal.
4. Check themes, scale, disabled controls, reload and combat recovery. Open
   another addon's dropdown; its artwork must remain native.

The exact absence of the transient client-rendered flash and live taint safety
require this review. Keep draft; do not merge, tag, bump the version or publish.
