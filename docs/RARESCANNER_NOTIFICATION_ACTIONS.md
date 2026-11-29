# RareScanner notification-action artwork

Continues PR #109; previous approved alert controls at `25ad25c1855c73d7db9cdf338c245c95d7eef0df`. Target: user-confirmed RareScanner Forever 1.60.1.14. This supersedes only the retained STOP/GO sprite choice in RARESCANNER_ALERT_CONTROLS.md.

## Meaning and ownership

STOP is **No more notifications** for this entity, not a playback-stop or audio-mute control. Its native FilterEntityButton callback applies the user's native entity filter mode and reveals UnFilterEntityButton. GO clears that filter and restores the first action. The original buttons inherit UIPanelCloseButtonNoScripts and have normal/pushed sprite-sheet cells plus disabled/highlight template textures.

## Cosmetic change

- Visibility-off (crossed eye): suppress future notifications for the current entity.
- Visibility-on (eye): restore notifications.
- Use EllesmereUI's existing EYE_INVISIBLE_ICON / EYE_VISIBLE_ICON exports, with the verified same-provider media paths as compatibility fallbacks.
- Reuse each native normal, pushed and disabled texture. No new frames, textures, assets or hooks.
- Render a centred 10x10 glyph inside the native 16x16 button. Native dimensions, anchors, hit areas, scripts and tooltip text are unchanged.
- Tint all three states from S.GetAccentColor: normal alpha 0.8, pressed 1, disabled 0.35. Keep the approved native highlight wash and theme-derived control surface/opacity.
- Set full texture coordinates for our own media; do not read, compare or calculate from native sprite UVs. No new secret-value operations.
- Cache artwork setup once. Theme/accent refresh recolours the six existing state regions; ordinary popup refreshes do not redo texture or geometry setup.

Provider media was verified in EllesmereGaming/EllesmereUI revision `8fafc8c03eb979e559a5dc09877183ef13eff263`. It remains in the required EllesmereUI installation; it is not copied or redistributed.

Close, navigation arrows, Explorer, alert/background opacity, queues, notification timing, native filtering and SavedVariables behavior are unchanged. CI compares the approved Close code, navigation block, control-surface helper and Explorer/later lifecycle byte-for-byte with the prior head.

## Automated evidence

- All 60 registered Lua suites, runtime compilation, catalogs, licence, 83-file packaging and exact downloaded-artifact verification.
- Pinned Forever archive, native state constructors and actual filter/unfilter callback execution in an isolated environment.
- Both NPC filter defaults (world-map preference and ordinary default), action visibility transitions, nil-entity guard and native minimap refresh.
- Native clicks survive theme refresh; neither action overwrites the replacement artwork.
- Normal/pushed/disabled glyphs, full owned UVs, native geometry/script identity, theme/opacity/combat/disabled paths.
- Actual native multi-entry navigation, hover tooltips, combat refusal and cleanup remain covered.
- Regression sensitivity: previous head fails the notification-off artwork assertion; candidate passes.
- No source archive or test-only navigation mechanism enters the player ZIP.

Initial five-trial hosted medians, 1,000 cycles per workload, identical Ubuntu 24.04 / Lua 5.4 runner:

| Workload | Previous | Candidate |
| --- | ---: | ---: |
| Warm alert/Explorer | 25.352 ms | 25.647 ms |
| Pooled loot rows | 4.149 ms | 4.152 ms |
| Theme refresh | 90.169 ms | 92.349 ms |
| Closed unrelated addon events | 0.408 ms | 0.396 ms |

Same fixture inventory in both: 58 frames, 95 textures, 23 FontStrings, 92 hooks and one view callback (includes native fixtures and the rest of this skin; not live client totals). No measured UI/hook growth or positive retained-memory growth. Warm texture/geometry write counts are unchanged; pre-existing loot-checkbox layout work is included. Theme refresh adds exactly six vertex-colour writes, with no new texture/geometry writes. Final-head CI logs are authoritative for timing variability; these measurements are not WoW FPS, rendering or taint certification.

## In-game review

1. On a real alert, confirm the crossed-eye action retains **No more notifications** and its original tooltip.
2. Click it, verify the eye/restore action appears, and confirm restoration uses the existing native behavior. This intentionally changes the normal filter through RareScanner's own callback.
3. Check hover, pressed/disabled feedback, accent/theme, opacity and UI scales.
4. Verify the previously approved Close and multi-alert arrows remain unchanged.
5. Test combat recovery, reopen/reload and Lua/taint logs.

The startup rectangle remains unidentified and no visibility workaround is introduced. Live artwork/file availability, click hit testing and taint safety require WoW Forever verification. Keep PR #109 draft. No merge, tag, version bump or publication.
