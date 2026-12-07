# Temporary RareScanner Forever navigation preview

For RareScanner Forever **1.60.1.14** only. This is a manual, version-specific development aid using native instance methods, not a documented third-party API or new supported RareScanner test mode.

## Native findings

- RareScanner.lua:795-817: Launch Test calls RareScanner:Test(), hardcodes Sandworm (NPC 17075), and calls ShowButton directly. It never populates navigation history. Repeating Launch Test cannot create multiple entries.
- RSNavigationMixin.lua:14-17: history and index are local session state.
- AddNext (64-102) accepts distinct GUIDs; the index advances when the alert is hidden, regardless of navigation-lock preference.
- Native OnPreviousMouseDown/OnNextMouseDown (132-145) change the index and call Navigate.
- Navigate (147-165) invokes RSButtonHandler.AddAlert(parent, entry, true), then the automatic-waypoint helper.
- AddAlert's navigation path bypasses detection queue/timers and telemetry; ShowAlert skips detection/database-update and notification branches. AddRecentlySeen explicitly returns immediately for isNavigating=true.
- Waypoint, TomTom and WaypointUI helpers require coordinates before creating or removing markers. The preview deliberately supplies none.
- Actual alert OnHide clears ordinary navigation entries through Reset. Reload creates a fresh session cache.

These findings use the checksum-pinned archive already recorded in RARESCANNER_REVIEW.md. No private upvalues, global hooks, method replacements or detection events are involved.

## Preparation

1. Keep the EUI RareScanner skin enabled.
2. Be out of combat, in a quiet location, and start with /reload. Do not run this while reviewing real alerts or a wanted offer: the command dismisses the current alert and replaces its ordinary history.
3. In RareScanner's Display options, under Navigation options, enable **Show navigation arrows**. The **Block display of new entities if one is already shown** setting can remain either way.
4. If you use automatic guidance icons, temporarily turn that feature off through RareScanner's own options. Native navigation can otherwise replace an active guidance selection. Remember your preference and restore it after testing. The command does not alter settings.
5. Use the normal **Launch Test** once, then close the options window.

## Run

Paste this single line into chat, or put it in a temporary macro (244 characters):

```text
/run if InCombatLockdown() then return end local b=RARESCANNER_BUTTON local a=b.atlasName b:HideButton() for i=1,3 do b.NextButton:AddNext(nil,nil,nil,"EUI test "..i,a,"a-a-a-a-a-17075-eui"..i) end b.NextButton:OnPreviousMouseDown("LeftButton")
```

This creates three **temporary entries for the native test NPC**, not three real rare detections. RareScanner may resolve all titles to Sandworm; that is expected. The arrows' endpoint visibility verifies the current history position.

## Verify

- Initial state: middle entry; **both arrows visible**.
- Click previous: first entry; **previous disappears**, next remains.
- Click next: middle; **both return**.
- Click next again: last entry; **next disappears**, previous remains.
- Inspect hover feedback, icon direction, accent colour, spacing and full native clickable area. Repeat with your usual UI scales and alert opacity.
- Use only navigation arrows during this test; filter/unfilter controls intentionally change normal RareScanner preferences.
- Native auto-hide remains active. If it closes, repeat Launch Test and the command; no additional timer keeps it open.

Cleanup: close the alert normally or /reload; delete the temporary macro if saved. Restore any navigation/guidance preferences you manually changed. No helper addon is installed.

## Validation and limits

Development-only tests execute the actual upstream navigation mixin, FixVignetteInfo/ShowAlert/AddAlert navigation path, HideButton/UpdateNavigationArrows and AddRecentlySeen guard in an isolated hosted Lua environment. They check all three positions, both navigation-lock settings, combat refusal, no detection/telemetry/timer entry and native cleanup. Rendering, secure execution/taint and physical mouse hit areas still require WoW Forever verification.

The macro and fixture live under tests/, the source inspector under scripts/, and this note under docs/. None is loaded by a client TOC or included in the 83-file installable release package. EUIAddonSkins runtime files remain byte-identical to the prior PR #109 test build.
