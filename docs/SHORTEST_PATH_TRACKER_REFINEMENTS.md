# Journey Tracker final visual refinements

Draft PR #114. Approved baseline: `b29f081670b13b8a88d70d0ca7949d98afd98c85`. Measured runtime: `2c515e5218c24c9587ba5b7b008858b1890d4389`. The initial follow-up expanded tests/documentation. A final refinement adds a one-millionth color-channel comparison tolerance so native single-precision round trips cannot cause redundant writes; intended colors and all geometry are unchanged.

## Ownership and lifecycle

Sources remain SPF 1.51.4 / `e21632b6b49b11a9af7219be7c782bf7142ba6ff`, SPF 1.51.5 / `776994e32e6f4b6a675af5eff6562ff627e45325`, Core 1.17.8 / `9b00dd312003bd2cef967599e9f04bb7651a26af`, Core 1.17.9 / `1e8bf0634a2fc2b0eaae811688090b45372175d4`. 1.51.5/1.17.9 are the latest published releases checked for this task. Runtime uses capabilities/ownership, not exact version allowlists.

Core UI/TrackerHost.lua CreateTrackerScroll constructs a separate MinimalScrollBar as module.scrollBar, parented to the specific SPF section. Track is its child; Thumb is Track's child; Back/Forward are bar children. The source template uses an 8-unit native hit width, separate stepper controls and native thumb hit insets. Only this verified instance is a skin target; shared Core/Blizzard definitions and other sections are untouched.

Native methods/XML inspected at Gethe/wow-ui-source `b401e0332adfbf0460d319b06d8ea29279a941f1`:
- Blizzard_ObjectiveTrackerModule.lua/XML: Header.Text is the section's own FontString. SetHeader only calls Text:SetText; it does not reset color.
- ObjectiveTrackerModuleHeaderMixin:SetCollapsed changes the same normal/pushed texture regions between secondary-expand and secondary-collapse atlases. It does not reset vertex color/desaturation. The native highlight atlas is ui-questtrackerbutton-yellow-highlight; there is no separate disabled texture in this template.
- Shared/Scroll/MinimalScrollBar.lua/XML: native thumb and stepper state changes replace atlases on existing texture regions. They retain region alpha. Native scripts, dimensions, scroll percentages, hit insets and disabled/frozen behavior stay native.

SPF UI/Tracker.lua JourneyHeader builds Journey/time/distance as a single plain header string. Rows retain their own semantic color markup and are excluded from header coloring.

## Exact cosmetic changes

1. **Scrollbar:** call the same public S.ScrollBar helper used by approved Nearby Services. EUI's implementation at `026ded5196656833c4ab88798e39c2cb37303fab` (EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua) fades native track/thumb/arrow artwork and creates one centered 4-unit white grip at 0.3 alpha. This is the established EUI neutral scrollbar treatment, not a separately invented accent palette. Native arrows remain functional and present; only their artwork is suppressed. No bar/track/thumb frame resizing, anchor changes, script replacement or visibility enforcement is added.
2. **Header:** apply current S.GetAccentColor to the entire concrete Header.Text once and on explicit appearance refresh. Native countdown/distance SetText retains the color without a setter hook, extra tracker rebuild or replacement text.
3. **Collapse/expand:** desaturate and tint the existing normal/pushed/highlight textures with the same active accent. Native shape, atlas switching, alpha/blend feedback, geometry and click handler remain. Both states persist without a SetCollapsed/SetAtlas hook.

Only validated local cosmetic regions are touched. Native colors, desaturation and texture alphas are captured once and restored when disabled; current native atlas state is not rolled back. The helper's one grip is hidden during restoration and reused on re-enable. An unrecognized/protected/foreign optional component remains native without blocking independently compatible header/scrollbar styling.

The timestamp correction, approved header font/size/anchors, accent line, row typography/colors/icons, native layout, 10-unit visual bottom padding and independent EUI opacity (default 0, saved 0–100) are unchanged. Nearby Services is byte-for-byte unchanged.

## Hooks, objects and runtime work

No new hooks, event subscriptions, timers, OnUpdate handlers, row scans, scroll callbacks, routing work or native refreshes. The existing Attach observer and SPF-only LayoutBlock correction remain the two hooks. One native helper call creates one thumb texture; no new frames or FontStrings.

Steady title/time updates and native toggle/scroll-state transitions do not call the cosmetic helpers. Explicit theme/opacity refresh checks a fixed set of already captured regions and compares actual color/alpha/desaturation before writing. No unchanged color, font or texture writes are added by repeated explicit refreshes. Theme changes intentionally recolor the header and three state textures. No per-row cache or retained recycled-line reference is introduced.

## Five-trial hosted comparison

Same actual SPF/Core/native source and deterministic client services for approved b29f081 and refined 2c515e5; LuaJIT JIT disabled, five fresh states each. Values are total milliseconds per 1,000 operations:

| Workload | Approved median | Refined median | Refined min–max; MAD |
|---|---:|---:|---:|
| Header writes | 0.182 | 0.182 | 0.176–0.202; 0.006 |
| Stable time/distance | 13.925 | 14.193 | 13.605–14.212; 0.019 |
| Short native row rebuilds | 90.469 | 90.766 | 90.110–91.252; 0.412 |
| 40-row rebuilds | 851.705 | 850.133 | 849.868–879.586; 0.265 |
| Collapse/expand | 597.419 | 592.870 | 587.389–598.131; 3.120 |
| Theme changes | 2.711 | 11.220 | 11.037–11.367; 0.147 |
| Opacity changes | 3.041 | 11.234 | 11.028–11.441; 0.205 |

Small stable-update differences are within observed trial variability; counters confirm no added recurring styling. Explicit theme/opacity changes cost about 0.011 ms each in this model; this is a bounded fixed-region refresh, not per-tick work. No speculative optimization is justified. Full machine-readable workloads, min/max/MAD and allocation data are in the audit artifact from workflow 47298198055; final-head CI repeats them.

Warm peak resources (whole fixture, including native scrollbar/header objects newly modeled):
| Resource | Approved | Refined |
|---|---:|---:|
| Frames | 136 | 136 |
| Textures | 14 | 15 |
| FontStrings | 242 | 242 |
| Hooks | 2 | 2 |
| Active event registrations at rest | 0 | 0 |
| Native layout calls across workload | 13,120 | 13,120 |

The extra texture is the public helper's grip. Five successive 1,000-cycle stress batches retain stable object/hook counts. Refined last-minus-first retained heap median is -0.039 KiB (range -0.250 to +0.336), versus approved -0.070 KiB; the fixture setup heap is approximately 13.1 KiB larger. Temporary allocation data are separate from retained memory. Existing row geometry/measurement counts match approved exactly. Theme-dependent color writes and one-time setup are intentional.

## Tests and limitations

Four SPF/Core combinations execute actual SPF construction, Core section code, native header collapse/expand and native scrollbar state methods. The actual public EUI ScrollBar body is downloaded at a pin and executed with test-only low-level UI/FFD services; upstream source is neither redistributed in player ZIPs nor printed to logs.

Regressions prove:
- Approved candidate fails the new header-accent assertion; refinement passes.
- The first refinement's exact comparisons fail a modeled native single-precision round-trip/unchanged-refresh test. The final precision guard passes, preventing needless writes without a setter hook or per-tick cache.
- Same 4-unit/.3 grip as Nearby; native track/arrow/thumb artwork remains hidden after hover/pressed/disabled atlas writes.
- Native header click collapses/expands; both native atlas states retain accent without re-color hooks.
- Header content/font/size/anchors, native controls/scripts and mouse targets remain owned by native code.
- 1,000 stable title/time updates add no cosmetic writes/callbacks/helper calls; 2,000 theme/toggle/opacity iterations grow no UI or hooks.
- Disable restores native color/desaturation/scrollbar artwork; re-enable reuses the same grip; combat defers appearance writes.
- Optional foreign/protected/unknown components fail safely.
- Prior timestamp/wrap/viewport/padding/opacity lifecycle tests, actual Core host scroll tests and full available repository/package checks remain enabled.
- Nearby Services bytes are compared with the approved pin in CI. Final uploaded install ZIP is independently downloaded and checked against the exact runtime files.

Hosted FontStrings, frame state and secure execution remain doubles. Actual mouse-wheel/drag/track clicks, overflow visibility and scroll-position continuity use unchanged native logic, but require WoW verification. No live FPS, pixel parity, taint safety or long-session client-memory certification is claimed. Existing unrelated external-source fixture skips are not counted as passes.

## In-game review

Check a long overflowing journey: wheel, grip dragging, native arrow hit regions, collapse/expand, resize, position retention during countdowns and route replacement. Verify full header accent (Journey/time/distance), collapse and expand glyph tint plus pressed/hover feedback. Change EUI accent, opacity, scale and reload; verify native row colors/icons, wrapping, 10-unit tail and other Core sections/EUI Quest Tracker. Repeat in combat and after recovery. Nearby Services should be visually unchanged.

Keep PR #114 draft. No merge, release preparation, version change, tag or publication. Await the user's visual approval.
