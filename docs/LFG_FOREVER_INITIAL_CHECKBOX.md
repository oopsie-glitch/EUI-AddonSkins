# LFG Forever: initial checkbox paint regression

## Verified baseline and source

Approved PR #116 baseline:
`3ade39cda3a16b95a7ff6ba1ece1fd79a1ece220`.
Measured corrected runtime/test tree: `44cc967cc70ff436b9d0e768296b5d3671a3d490`.
Published main remains v1.6.9 at
`5648e521a89d4715128aaf7fa3c7427790203b5e`.

The exact supplied target is LFG Forever 2.12.0 / Interface 16001:
[archive](https://github.com/user-attachments/files/35919719/LFGForever.1.zip),
SHA-256 `d1f22ad464dbb2354321170310bada82de244fec4b1cc95812fc74f1024fa7d8`.
The supplied 2.6.0 comparison archive is reverified by the existing workflow.
Upstream source stays out of packages, repository commits and full-source logs.

Native menu contracts are pinned to public UI mirror
`440c243e015489ff216f2f57a92530ee10643c2d`:
Menu.lua, MenuTemplates.CreateSelectionTextures, Mainline/MenuVariants.CreateCheckbox,
Vanilla/MenuVariants.CreateCheckbox and Camelot/Menu.xml.
The mirror's two-texture constructor is used to reproduce the **live observed
texture contract**; this does not assert that every part of the installed Forever
client is identical to Mainline.

## Root cause: overlapping cosmetic layers, not incorrect selection

Two independent live checks establish:

- Before clicking anything, all four Playstyle descriptions report selected=true
  and enabled=true.
- The first row contains two native ARTWORK textures, both suppressed by the
  skin, plus two EUI marker/box pairs. Both markers are OVERLAY sublevel 2; both
  boxes are OVERLAY sublevel 1. Marker alpha is 1.

The two-texture constructor positions the selected texture relative to the empty
plate. Our compact replacement follows these existing anchors: the dark empty
plate is 12x12 and the selected accent marker is 8x8, within the plate's area.
Previously both occupied the same draw sublevel. Depending on the pre-existing
texture pool's paint order, the dark plate could cover the accent marker
completely. Acquiring textures in the current call order does not establish a
stable paint order for previously allocated pooled regions. Menu templates also
flatten rendering layers. Row reinitialization after a click can change the
acquired ordering, explaining the correct appearance after interaction.

The regression explicitly confirms that the hidden marker already has the
correct accent color while the final center pixel is covered by the dark plate.
This distinguishes a correct cached selection with bad layering from a late
native selection update. No forced state initialization is needed.

### Selection model verified from the supplied source

The actual filterpanel_miscellaneous.lua Playstyle constructor initializes all
four options selected. Its native callbacks read that selection map, and
SetPlaystyles supports mixed values. The same source produces the All label for
both zero and four selected options. Therefore the label alone was never used
as proof. The user diagnostic confirms which case applies here.

The exact Playstyle and Language constructors/generators run in an isolated
hosted harness. Default, mixed and empty Playstyle maps and locked Language
entries are exercised. Locked Language entries remain selected/disabled according
to native callbacks. Group-class filters use the same public checkbox renderer;
their selection/ownership contracts and source-shaped mixed-state coverage are
retained.

The earlier [follow-up report](LFG_FOREVER_FOLLOWUP.md) tested a one-texture
Vanilla constructor successfully but overgeneralized that shape to this client.
This live client exposes two selection textures. Both shapes are now retained,
with paint-order assertions for the actual observed two-texture path.

## Minimal correction

In Menus.lua's existing compact marker routine, set a **selected modern marker to
OVERLAY sublevel 3**, above the empty marker at 2 and its box at 1.
Keep the existing sizes, anchors, colors, theme APIs, opacity and native regions.

This is one changed draw-layer argument plus explanatory comments. The existing
state-change guard still controls the write. It adds no hooks, callbacks, frames,
textures, FontStrings, timers, scans, selection writes or recurring jobs.
Native AddInitializer/AddResetter and owner/combat checks are unchanged.

Only the already opted-in modern compact-checkbox path uses this higher
sublayer. LFG Forever is its sole current caller. Legacy/default menu behavior
and other skins are unchanged. No native script, menu response, selected value,
semantic color, geometry, font, backdrop or section treatment changes.

## Regression and lifecycle evidence

[Validation/measurement run](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/47689377732).

- Approved baseline fails the targeted initial-paint assertion, both in the
  source-shaped fixture and when executing actual supplied Playstyle/Language
  callbacks with the pinned two-texture native constructor.
- Corrected implementation passes before first visibility, without clicks,
  simulated input, timers or forced values.
- Both valid pool paint orders, first show, native selection toggle/response,
  close/reopen, row recycling, mixed selected/unselected/disabled states,
  Language locks and equivalent class-filter rows covered.
- One-texture Vanilla and two-texture paths both pass.
- A selected marker must contain the expected accent/disabled color **and**
  remain visible above every overlapping plate. Checking SetColorTexture calls
  or cached RGB alone would not have caught this defect.
- 1,000 unchanged explicit refreshes perform zero marker size, layer or color
  writes. One initializer/resetter per description and a four-attachment pool
  per two-texture row remain bounded. Single-texture rows retain two attachments.
- Foreign-menu reuse restores native alpha and hides our art. Existing
  combat/disable, semantic icons, native actions and shared/default callers
  remain covered by the complete available suite.

The initial source harness needed missing layout/root-description stubs corrected;
those preliminary failed jobs were fixture errors, not additional runtime fixes.
All final checks must pass at the delivered commit.

## Five-trial hosted comparison

Ubuntu 24.04 / Lua 5.4, five independent states per treatment, identical native
source, UI adapters and workloads. Tables show complete workload totals, including
fixture work. The baseline intentionally records paint failures in benchmark
mode rather than pretending it is visually correct; ordinary regression mode
fails it. Corrected benchmark paint failures: 0 (baseline: 40 checks per trial).

| Workload | Approved baseline ms (min–max) | Corrected ms (min–max) | Median difference |
| --- | ---: | ---: | ---: |
| First opening, four selected Playstyles | 0.588 (0.564–0.627) | 0.591 (0.573–0.660) | 0.003 ms |
| 1,000 pooled reopenings | 45.560 (40.525–45.672) | 39.154 (38.543–46.358) | -6.406 ms |
| 1,000 state/reset/reinitialize cycles | 28.956 (28.432–29.086) | 28.981 (28.659–30.197) | 0.025 ms |
| 1,000 unchanged explicit menu refreshes | 12.738 (12.719–12.930) | 12.744 (12.627–12.866) | 0.006 ms |

The reopen ranges overlap and vary substantially: no speedup is claimed.
First-open/state/refresh differences are also too small to establish a meaningful
CPU change from these trials. The runtime changes only the layer argument when
the existing visual-state guard already permits a write.

Allocation churn and post-GC deltas are **identical** in both treatments:

| 1,000-cycle workload | GC-stopped allocation churn KiB | Post-GC delta KiB |
| --- | ---: | ---: |
| Reopen | 12892.143 | +0.397 |
| State/reset/reinitialize | 9860.103 | +0.770 |
| Explicit refresh | 1626.199 | +0.189 |

These include Lua fixture and measurement bookkeeping; they are not live WoW
retained-memory measurements. There is no incremental retained-memory difference
from the fix. Fixed row pools, initializer counts and unchanged callback
architecture provide bounded resource evidence, not proof of unlimited-session
client memory stability.

## Final scope and review gate

Full available Lua regressions, both archive/source checks, package/catalog/version
validation and GitHub Actions run on the final tree. Existing unrelated optional
source skips remain explicitly reported: Spy SharedMedia, Details native geometry
and Details persistence. No LFG-specific source checks are skipped.
No other skin/runtime module, TOC, catalog or version is changed.

The installable artifact is checked against every runtime byte at its exact
commit and contains only EUIAddonSkins/. No upstream files are redistributed.

Hosted paint-order simulations cannot prove live rendering, FPS or taint safety.
Required in-game check:

1. Install the test build, /reload, open Playstyle **without any option clicks**:
   native selected options must already show the accent squares.
2. Repeat with saved mixed selections, then with Languages and both class filters.
   Check natively disabled entries remain disabled.
3. Toggle options, scroll, close/reopen and reopen another addon's menu.
4. Recheck theme/accent, scale, combat recovery and /reload.

Keep #116 draft pending the user's first-open visual confirmation.
Do not merge, tag, bump the version or publish.
