# RareScanner alert-control refinement

Continues draft PR #109 against user-confirmed Forever 1.60.1.14. Previous runtime: `7c49d6fbc96c8477b29b93bede6af5330833dd45`. Explorer code and its approved visual pass are unchanged.

## Ownership and confirmed defects

RareScanner.lua constructs the secure RARESCANNER_BUTTON and all three action controls. Close uses UIPanelCloseButton; FilterEntityButton and UnFilterEntityButton use UIPanelCloseButtonNoScripts. Their native dimensions are 16x16; STOP/GO use different normal and pressed cells from RareScanner's own stop_icons.blp. Previous/Next are native 32x32 RSNavigationMixin frames anchored beside the alert. Native XML supplies normal and highlight arrow textures and native enter/leave/down scripts.

The prior adapter called the public EUI S.Button with only the normal sprite in keepKeys. The verified WindowEngine ApplyButton fades unlisted normal/pushed/disabled/highlight regions. Consequently the pressed STOP/GO sprite was suppressed. This is reproduced by the state-region fixture, which fails against the previous PR head and passes after the correction.

The public CloseButton primitive adds a 14-pixel glyph over a native 16x16 control; its public signature has no glyph-size option. Previous/Next used separate 24x32 full-opacity surfaces and an extra hover wash. These were skin-owned visual treatments, not native control dimensions.

## Minimal cosmetic correction

- Preserve the original STOP and GO normal **and pressed** sprite regions, paths, UVs and native state switching.
- Remove duplicate generic-button chrome from these explicit alert actions. Retain the full native sprite, including baked-in edging: no speculative crop, media replacement or redistributed artwork.
- Reuse Close's native normal/pushed/disabled regions for a compact 10x10 standard EUI close atlas. No second glyph or button frame is created.
- Reuse native action highlights for a restrained hover wash and represent disabled STOP/GO with the matching muted native icon. Unknown secret UVs keep their native disabled fallback without arithmetic or comparison.
- Give action controls and navigation a consistent panel-colour surface at 55% of the configured background alpha. Main alert opacity is unchanged. Text/icons/models remain independent of background opacity.
- Inset the navigation fill on all four sides to paint 24x24 within the existing 32x32 hit area; use a slightly smaller theme-accent arrow and its original native highlight region. Remove the extra navigation hover wash.
- No button size, position, anchor, parent, scale, attribute, script, tooltip or click handler changes. No new runtime hooks, timers, polling, detection events or queue changes.

This bounded adapter-specific treatment is necessary because the existing public primitives fade the pressed sprite or supply a fixed glyph/chrome treatment. It uses the existing explicit secure-alert cosmetic exception, same-frame regions, Ready/combat gating, generation cache, theme source and opacity preference; no shared helper changes or EUI internals.

## Startup rectangle

Still unresolved. All added regions remain children of the original alert/control frames and inherit native visibility. The actual Forever HideButton and native cache cleanup are tested. No independently shown background frame, timer, forced startup hide or visibility workaround has been introduced. The screenshot alone does not establish frame identity or a connection to these controls.

## Verification

All 60 standard regression suites plus the dedicated actual-source navigation test and package validation run in GitHub Actions. The archive hash is pinned in inspect_rarescanner.py. Source assertions verify the native separate pressed sprite cell and 16x16 action definitions.

The fixture checks unchanged native geometry and script identity; normal/pushed/disabled/hover art; secret-UV fallback; native opacity at 0/80/100%; theme refresh, disabled/combat guards, inherited visibility and repeated reuse. The native source test exercises three entries, both lock settings, real navigation and alert callbacks, hover tooltips, combat refusal and cleanup. Exact artifact verification compares all 83 runtime files with the task commit and excludes tests, source archives and development files.

Initial same-runner five-trial hosted comparison (1,000 cycles, Ubuntu 24.04, Lua 5.4):

| Workload | Previous | Candidate |
| --- | ---: | ---: |
| Warm alert / Explorer cycles | 20.660 ms | 20.547 ms |
| Pooled loot-row callbacks | 3.122 ms | 3.130 ms |
| Theme refresh | 77.882 ms | 80.403 ms |
| Closed unrelated-addon events | 0.341 ms | 0.329 ms |

Fixture inventory at the same stage: 60 -> 58 frames, 103 -> 95 textures, 23 -> 23 FontStrings, 94 -> 92 hooks; one view callback in both. No UI-object or hook growth, hierarchy/font work on warm cycles, or positive post-GC retained-memory growth. Theme refresh has four extra colour writes for the additional action surfaces; no high-frequency handler is added. Small timing differences are hosted noise/cost measurements, not an FPS or live taint-safety claim. Final-head CI logs contain the authoritative repeated results.

## In-game checklist

1. Test a single alert, then use the documented temporary three-entry preview: both arrows in the middle, correct disappearance at each endpoint.
2. Inspect STOP/GO normal, press, hover and disabled feedback; check the original action and tooltip. Verify Close still dismisses normally.
3. Reopen repeatedly; test theme/accent, background opacity and UI scaling. Verify native click areas remain full-sized.
4. Test cold login and /reload separately for the unresolved rectangle; capture frame identity if it recurs.
5. Enter/leave combat and inspect Lua/taint errors. Confirm Explorer remains unchanged.

Visual acceptance, actual mouse hit testing and live-client secure/taint validation remain pending. No merge, tag, version bump or publication. Temporary navigation test code remains outside every runtime TOC/package.
