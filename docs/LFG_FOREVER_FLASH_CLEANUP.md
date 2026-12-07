# LFG Forever: final dropdown flash decision and cleanup

**Decision: ACCEPT COSMETIC LIMITATION.** The user confirms that the brief field
copper-border flash persists with a7846bfd. No functional, security or stability
blocker was identified. Await approval; do not close/merge/publish this work.

## Verified baseline and scope

- User's current baseline: `a7846bfd6be7e003a87ec7ff4f44a787ece68861`.
- Pre-experiment approved runtime: `31f749dc01fc7db26ad330c1d4f9bb5aa2523288`.
- Cleanup runtime is **byte-for-byte identical to 31f749dc's LFGForever.lua**.
- `Menus.lua` remains byte-for-byte identical to 31f749dc as well.
- Only ineffective field-flash machinery is removed. No shared helper, other
  skin, TOC/catalog, SavedVariables, version or release change.

Preserved: 2.12.0 Raid manager/Filters coverage, capability-based dropdown
dispatch, compact checks, initial selection correction and OVERLAY/3 ordering,
unboxed section headers, private/public menu ownership and compositor recycling,
semantic assignment grid, native class/role/rating artwork, Whispers, Ratings,
compact mode, settings, dimensions, text, click/drag/drop and menu behavior.

## Correction to the previous explanation

The live report identifies the **field**, not the popup, but does not identify a
specific rendered region. The previous experiment cleared direct field
Background/Arrow assets after native SetAtlas calls. It passed an asset-free
fixture invariant while the user still saw the flash.

That is counter-evidence to claiming those two assets were the verified cause.
The former assertion was stricter than EUI's actual appearance contract and
was not a rendered-frame reproduction. It has been retired as an approval gate,
not silently relabelled as a live pass.

Verified source facts:

1. Supplied LFG 2.6.0 and 2.12.0 constructors use WowStyle1DropdownTemplate for
   the reviewed fields. Background/Arrow are native owned decorative textures.
2. Public EUI Dropdown fades them once and creates its own artwork. It
   deliberately retains the original atlas; retaining an asset does not mean
   it is visibly rendered.
3. The inspected native state/size functions assign atlases. Their Lua bodies
   do **not** set those regions' alpha to 1. SetAtlas alone is not source proof
   that EUI's alpha suppression is undone.
4. The same source-backed fixture maintains stable alpha 0, correct EUI
   replacement arrow and native disabled text **without** the experiment.
5. The experiment adds two setter hooks per field and asset-clearing work,
   with no demonstrated independent persistent visual or functional benefit.
6. User-confirmed live rendering, rather than a synthetic asset inventory,
   establishes that the experiment did not eliminate the symptom.

We cannot explain the exact client rendering step from the available evidence.
We retract the earlier retained/reassigned-atlas explanation as a confirmed
root cause. It remains source context only.

## Rendering hypotheses and safe-boundary assessment

| Candidate explanation | Evidence / remaining uncertainty | Decision |
| --- | --- | --- |
| Direct Background/Arrow restored by native state | Native setters exist, but alpha reset is not established; clearing both did not fix the user's observation | No further hooks |
| Another native region, focus/pressed overlay or higher-level decoration | Not captured by live object/region diagnostics during the transient interval | Unverified; do not hide guessed regions |
| EUI-created border/decoration momentarily appears native-looking | EUI owns replacement decoration; no source or runtime capture ties it to this flash | Unverified; leave approved art intact |
| Field visible before discovery / late API readiness | Styling follows existing completed launcher/OnShow paths; static Lua does not reveal the live rendered frame ordering | Plausible lifecycle class, not established |
| Renderer/template animation outside the pinned Lua contract | Hosted tests do not model native C rendering/effective animation alpha | Unverified |
| Popup/compositor acquisition or row pool | The user distinguishes the field from the popup; approved popup/checkbox fixes remain valid | Not evidence for changing field initialization |

Description initializers, AddMenuAcquiredCallback and MenuProxy.OnShow are
supported popup boundaries, not proof of a pre-display field boundary.
More field OnShow/state hooks, clearing unrelated children or suppressing
FrameGlow by name would not meet the verified-owner/cause criteria.
Global constructors, polling, timers, private extraction and temporary hiding
are rejected. No new alternative is implemented.

The canonical public EUI Dropdown function is the comparison control used by
the source fixture. EUI's own options Widgets can use different implementations;
a visual resemblance does not make them a matched native-template control.
No EUI, Blizzard or LFG source is modified.

## Removed and retained machinery

Removed:
- Weak dropdownArt bookkeeping.
- StripDropdownArt and DropdownChrome helpers.
- The two object-specific SetAtlas hooks for each discovered field.
- Asset clearing and repeated ancestry/safety checks on native texture updates.

Retained unchanged:
- Public EUI Dropdown and existing one-time native Arrow fading.
- One RegisterMenu hook per owned field, which prepares descriptions before
  compositor rows and is independently required by the approved checkbox fix.
- One owner-gated MenuProxy.OnShow event callback (manager fallback where that
  public event API is absent).
- Existing row initializers/resetters, view callbacks, launcher hooks, theme
  callback, combat recovery, discovery guards and disabled behavior.

No further runtime instrumentation or flash workaround remains.
Already installed hooks cannot be removed from a running WoW session:
install the cleanup and **/reload** before comparing.

## Sources and verification

Both exact supplied archives are downloaded/reverified by source CI:

- [2.6.0](https://github.com/user-attachments/files/35919735/LFGForever.zip):
  `68529acce2de99476226522242daacd9d277ffecd5b1a8b2d9c12c99febe6a6e`.
- [2.12.0](https://github.com/user-attachments/files/35919719/LFGForever.1.zip):
  `d1f22ad464dbb2354321170310bada82de244fec4b1cc95812fc74f1024fa7d8`.

Native menu source mirror:
`440c243e015489ff216f2f57a92530ee10643c2d`.
EUI public API/WindowEngine:
`2bf8113866f68e389788e45d0c4ab622a7a3b749`,
engine SHA-256 `8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6`.

The exact native state/size functions and public EUI Dropdown execute with
isolated frame adapters. The test now requires stable approved alpha/state,
preserved native setters/returns and no ineffective interception. a7846bfd
fails `INEFFECTIVE_FIELD_HOOK_RETAINED`; cleanup passes. This tests cleanup,
not the disappearance of a flash.

Retained-asset counts are explicitly observations, not failures. Zero retained
assets in the experiment is not a claim that the screen was flash-free.
All exact-source checkbox and compositor tests remain intact, including native
selection predicates, initial layer order, overflow/scrolling, reset/reuse,
foreign ownership and mixed selected/unselected/disabled states.

Full available regressions, supplied-source compatibility, Settings/Whispers/
Ratings/Filters/Raid tests, packaging and CI run on the final commit.
Three optional source checks remain explicit skips: Spy SharedMedia, Details
native geometry and persistence. No relevant LFG source checks are skipped.
Expected historical release/checkbox failures are sensitivity checks, not passes
for features missing from those older implementations.

## Matched performance

Five fresh matched trials per field treatment, alternating treatment order, on
hosted Lua 5.4 / Ubuntu 24.04 at cleanup runtime 6ca966d1. Times below are
milliseconds; parentheses give minimum–maximum. Cleanup and approved runtime
bytes are identical; their small timing differences are host variation.

| Workload | Approved 31f749dc | Experiment a7846bfd | Cleanup | Change vs experiment |
| --- | ---: | ---: | ---: | ---: |
| Eight-field initialization | 0.220 (0.208–0.273) | 0.241 (0.237–0.261) | 0.220 (0.193–0.241) | -0.021 ms (-8.7%) |
| First opening | 0.013 (0.011–0.014) | 0.022 (0.021–0.022) | 0.013 (0.013–0.014) | -0.009 ms (-40.9%) |
| 1,000 openings | 3.986 (3.490–4.100) | 11.253 (10.599–11.808) | 3.900 (3.739–4.015) | -7.353 ms (-65.3%) |
| 1,000 switches | 4.142 (3.770–4.319) | 11.252 (11.047–11.485) | 4.213 (3.916–4.340) | -7.039 ms (-62.6%) |
| 1,000 hover/press/release cycles | 1.590 (1.518–1.927) | 7.576 (7.051–8.085) | 1.742 (1.706–1.873) | -5.834 ms (-77.0%) |
| 1,000 size transitions | 0.097 (0.090–0.107) | 1.442 (1.321–1.570) | 0.096 (0.091–0.108) | -1.346 ms (-93.3%) |
| 1,000 state refreshes | 0.410 (0.368–0.427) | 1.808 (1.713–1.882) | 0.393 (0.364–0.419) | -1.415 ms (-78.3%) |
| 1,000 theme refreshes | 121.279 (119.419–127.161) | 145.309 (140.637–152.707) | 122.391 (120.556–123.916) | -22.918 ms (-15.8%) |
| 1,000 disabled-skin state updates | 0.385 (0.370–0.434) | 0.607 (0.600–0.658) | 0.378 (0.365–0.446) | -0.229 ms (-37.7%) |

The cleanup saves about 7.35 microseconds per open relative to the experiment
in this fixture; it is not evidence of live FPS improvement.

### Allocation and memory

| 1,000-cycle workload | Approved churn KiB | Experiment churn KiB | Cleanup churn KiB | Cleanup retained KiB |
| --- | ---: | ---: | ---: | ---: |
| Opens | 531.250 | 1156.438 | 531.250 | -0.164 |
| Switches | 531.625 | 1156.813 | 531.625 | +0.273 |
| Hover/press/release | 406.438 | 906.813 | 406.438 | +0.211 |
| State updates | 101.563 | 227.000 | 101.563 | +0.086 |
| Size transitions | 0.063 | 125.500 | 0.063 | +0.148 |
| Theme refreshes | 13208.063 | 14153.375 | 13208.063 | +0.961 |
| Disabled-skin state updates | 101.688 | 226.625 | 101.688 | +0.211 |

GC-stopped churn includes Lua table.pack-based secure-hook emulation. Native
hook dispatch is C, so these are fixture allocation figures, not a measurement
of actual WoW GC pressure. No growing retained references were identified.

Eight-field fixture:
- Objects: **184 in all three treatments**; no new skin frames/textures/FontStrings.
- Initialization hooks: approved **8**, experiment **24**, cleanup **8**.
  The retained eight are existing RegisterMenu hooks, not texture hooks.
- Alpha writes: **24 in every treatment**.
- Native atlas assignments: **27,058 in every treatment**.
- Experimental clearing writes: **26,071**; cleanup/approved **0**.
- Extended 2,000 mixed opens after warmup: zero added UI objects/hooks;
  cleanup post-GC delta **-0.375 KiB**, experiment **-0.250 KiB**.
- No new event subscriptions, recurring jobs, timers or OnUpdate callbacks.

### Broader native / published / approved / experimental / cleanup comparison

The broad fixture separately covers cold activation, list updates, tabs, raid,
checkboxes, themes, disabled and hidden UI. It uses fieldless public-API stubs:
it does not expose the 16 experimental texture hooks, so it must not replace
the targeted field measurements above. Native/published are context, not equal
feature coverage or visual approval of 2.12.0 Raid controls.

Values below are five-trial median milliseconds; most rows use 1,000 cycles,
activation/first-open once and theme_closed 100. Full ranges, allocation and
operation counts are emitted as LFG_COVERAGE_AUDIT in CI.

| Broad fixture workload | Native | Published v1.6.9 | Approved 31f749dc | Experiment a7846bfd | Cleanup |
| --- | ---: | ---: | ---: | ---: | ---: |
| skin_activation | 0.001 | 0.037 | 0.035 | 0.039 | 0.038 |
| first_open | 0.998 | 1.898 | 1.714 | 1.866 | 1.828 |
| warm_reopen_filters | 17.772 | 23.712 | 24.086 | 23.887 | 26.250 |
| four_tab_switches | 10.242 | 12.673 | 14.463 | 14.446 | 14.902 |
| search_result_refresh | 0.097 | 4.582 | 4.623 | 4.801 | 4.536 |
| filter_checkbox_changes | 0.069 | 0.064 | 0.065 | 0.066 | 0.069 |
| raid_reopen | 9.754 | 9.978 | 17.752 | 17.407 | 17.877 |
| theme_closed | 0.014 | 0.246 | 0.223 | 0.228 | 0.206 |

Approved/experiment/cleanup broad fixture inventories match: **262 frames,
188 textures, 295 FontStrings, 11 hooks, 2 event subscriptions**. The separate
eight-field fixture is not the same tree; do not add these counts together.
Published inventory has 12 hooks and lacks new Raid coverage.
Ordinary 1,000 group-list updates have identical approved/experiment/cleanup
operation counts (6,000 hierarchy reads, no cosmetic/font/geometry writes,
no new objects/hooks/listeners). Cleanup introduces no new group-update work.
Mixed semantic raid assignments and native drag/actions remain unchanged.
No unrelated optimization is included.

## Visual comparison procedure

Use the same EUI/client settings, scale and saved selections; /reload between
variants so hooks cannot carry over:

A. Disable only the LFG Forever AddonSkins toggle, then /reload: native LFG field
appearance is a control; other EUI/global skinning may still be active.
B. Published v1.6.9: historical skin comparison, not full 2.12.0 feature support.
C. 31f749dc: approved pre-experiment.
D. a7846bfd: ineffective experiment, flash still observed by the user.
E. Cleanup: exact C runtime, without D's extra texture callbacks.

For a matched EUI-owned comparison, use a known EUI-styled native
WowStyle1DropdownTemplate where available and record its actual identity.
An arbitrary custom options Widget is not automatically equivalent.
Neither this source review nor the five synthetic treatments constitutes live
A/B recordings; only the user-supplied observations are live evidence.

## Optional read-only diagnostic, not required for acceptance

If revisiting later, hover the actual affected field (not its popup) out of
combat and paste these separately, keeping the cursor over it:

```text
/run local f=GetMouseFoci()[1];print("LFG FIELD",f:GetName(),f:GetObjectType(),f:GetFrameLevel())
/run local f=GetMouseFoci()[1];for k,t in pairs({BG=f.Background,AR=f.Arrow})do print(k,t:GetAtlas(),t:GetAlpha(),t:GetDrawLayer())end
```

These inspect only the focused field and its named regions, add no hooks and
change no settings. A snapshot after the flash does not capture effective
animation alpha or identify the transient region. A frame-stack screenshot or
short visual recording can supplement it; no repeated runtime logging is
introduced or required to accept the minor limitation.

## Final in-game checklist and decision

Install the exact cleanup package and /reload. Check:

1. No groups with / Show groups with / Playstyle / Languages / category/activity
   and owned saved-filter fields still have the approved final EUI appearance.
2. Initial selected/unchecked/disabled indicators, long menus, scroll/dismiss,
   full-field input and foreign addon menus.
3. Raid settings, size/templates/loot rules, Copy/help, colored assignments and
   native drag/drop; Whispers, Ratings and compact mode.
4. Theme/scale changes, reload, disabling/re-enabling with reload and combat
   recovery. No new errors or persistent missing art.

The brief copper flash is **known, minor, unresolved and accepted as a cosmetic
limitation for approval consideration**. We do not claim it fixed, do not treat
it as a release blocker by itself and do not mark the whole LFG work complete.
No safely verified complete fix is available from the current evidence.
Await the user's approval before closing this draft. No merge/tag/version
bump/release preparation/publication.
