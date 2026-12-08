# SPF Compass: experimental first visual pass

Scope: PR #114; approved baseline c31e52ee815e2e5102b86d2434098e20a36d63f2. Reference investigation: [PR #113](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/113). No release approval, final module audit, upstream changes or contact.

## Verified sources and decision

| Source | Revision |
| --- | --- |
| SPF 1.51.4 | e21632b6b49b11a9af7219be7c782bf7142ba6ff |
| SPF 1.51.5 | 776994e32e6f4b6a675af5eff6562ff627e45325 |
| SPF 1.51.7 (latest release inspected) | 4bd043e3c126b6eada4a315dfb64f62d64e3ea2d |
| ForeverCore 1.17.8 | 9b00dd312003bd2cef967599e9f04bb7651a26af |
| ForeverCore 1.17.9 | 1e8bf0634a2fc2b0eaae811688090b45372175d4 |
| ForeverCore 1.18.0 (latest release inspected) | 4333f0b1edfbca83463f7c7c4494f1199845a61d |

**PARTIAL GO:** compass-only, with an explicit first-display timing limitation. Direction Arrow remains entirely native. Runtime does not reject unknown version metadata. No route, tracker, Nearby Services or other navigation implementation changes.

### Compass ownership

[UI/Compass.lua](https://github.com/cjber/shortest-path-forever/blob/4bd043e3c126b6eada4a315dfb64f62d64e3ea2d/UI/Compass.lua) creates a named nonsecure UIParent child, ShortestPathForeverCompass, synchronously. Its private constructor assigns:

- Backdrop (BACKGROUND, sublevel -1), Mover and MoverHint.
- 24 ticks, including four individually owned cardinal FontStrings.
- Center and Goal/Stop/Next/Bend markers.
- Distance and Time FontStrings.
- Final OnShow, OnHide and OnEvent scripts, then Hide.

Root identity alone is insufficient. We verify the exact named root, direct ownership, unprotected/nonforbidden objects, 24 expected major/minor ticks, four owned labels, marker fields and final scripts before applying. Optional Distance/Time font incompatibility leaves that component native. No shared FontObject is changed.

Native OnShow starts its own 0.1-second ticker and movement events; rotation can attach native OnUpdate. Render places/fades ticks and markers; Paint changes tick/Center colors on arrival. RenderTime owns the countdown and updates only when needed. EUI neither hooks nor replaces these paths.

### Discovery and completed-build ordering

There is no public compass-ready callback or public RefreshCompass function. The implementation uses supported public notifications instead of accessing the private namespace:

1. One activation callback performs an exact named-root lookup.
2. While absent/incomplete, subscribe only to Settings.SetOnValueChangedCallback for SPF compass, compassWithoutJourney, compassMove, compassScale and compassTime. The supported handles are unregistered after discovery.
3. Once SPF's compass setting is registered by its initialized settings page and its native value is enabled, subscribe to ShortestPathForever.API.Subscribe. When native Compass is off before first construction, retain only the five settings notifications; unsubscribe the journey observer and add no journey-dispatch work. This avoids reading the public hub before native initialization.
4. A settings/journey notification queues one coalesced next-frame callback. It does not retry itself. Native synchronous construction has then completed, and structural validation still runs.
5. The public ForeverCoreLoader.OnReady callback covers the newer embedded-Core boot boundary. One PLAYER_ENTERING_WORLD startup event covers normal initialization. Neither is used as recurring gameplay polling.
6. On successful binding, remove every settings/journey discovery subscription and startup event immediately, even if cosmetics must wait for PLAYER_REGEN_ENABLED.
7. Native movement/rotation/countdown updates subsequently have no EUI callbacks. Theme changes repaint only the known compass; manual /euiskins refresh may attempt discovery explicitly.

Sources: SPF UI/Settings.lua and Core/API.lua; ForeverCore Core/APIKit.lua and Core/Loader.lua. Native callback facade: Gethe/wow-ui-source b401e0332adfbf0460d319b06d8ea29279a941f1, Blizzard_Settings_Shared/Blizzard_Settings.lua.

**Limitation:** a lazily created compass can appear native for the notification's coalesced frame before styling. This is not a guaranteed zero-frame first-show API. If a future version constructs it without any verified notification, it remains native until an explicit EUI refresh. No polling, visibility script replacement, private upvalues or constructor interception is added. While waiting, the public API hub has a bounded subscriber and its native notice-dispatch cost; after binding it has none from this skin.

### Direction Arrow: blocked

[UI/Arrow.lua](https://github.com/cjber/shortest-path-forever/blob/4bd043e3c126b6eada4a315dfb64f62d64e3ea2d/UI/Arrow.lua) keeps its anonymous UIParent frame in a private local. The public ShortestPathForever.API has no frame accessor. Public journey notifications do not carry it. ForeverCore.Register returns services, not the consumer namespace; ForeverCoreLoader.Namespace is Core's namespace. The native Blizzard navigation frame is not SPF's arrow.

The circular pin/ring is compound artwork, not independent outer-ring geometry. The same file also owns a separate secure casting prompt, which must not be touched. Discovering this arrow would require forbidden global scanning/hooks/private extraction or an unsupported reference. We do none of these. No inert Direction Arrow setting is advertised, no artwork is replaced, and no secure cast button is modified. This is the independently safe subset allowed by the request.

## First-pass visuals and settings

- EUI font face/outline for the four cardinal labels, distance and time; native point sizes, shadows, text, anchors and colors remain, except owned cardinal text receives the current EUI accent.
- Ticks, arrival Center, numbered/transport/destination markers and behind-player fading stay native, including semantic green arrival colors.
- One matte EUI panel-color texture below native Backdrop, anchored to the existing compass; no border, extra line, resized frame or new FontString.
- Separate Forever-only catalog toggle: Shortest Path Forever - Compass.
- Skin Compass: enabled by default when its normal EUI catalog toggle is enabled.
- Background Opacity: 0–100%, default 0%, stored only in EUIAddonSkinsDB.shortestPathCompass.
- SPF's native compassBackground remains independent. If both fills are enabled their alpha naturally composites; neither setting changes the other.
- Disable restores captured font/color cosmetics where still owned, hides the added fill and unsubscribes discovery. Combat changes defer until combat ends. Re-enabling reuses resources.
- Existing Nearby Services and Journey Tracker runtime files are checked byte-for-byte against the approved baseline.

## Validation and initial measurement plan

The dedicated Actions job downloads exact public sources without printing source contents. It executes native compass/arrow tests; the new lifecycle fixture loads real Compass, Art, Mover and APIKit code on client-object spies. Native Settings registration uses its actual public facade over a registry double. Setting/journey notification delivery is simulated at the source-verified completed boundary, not a live client test.

Coverage: nine SPF/Core combinations; early and late discovery; incomplete roots; optional incompatible text; protected roots; saved opacity; future metadata; native Compass off; disabled setting and Retail; deferred combat styling; ordinary refresh idempotence; 2,000 theme changes; native arrival colors; 1,000 hide/show cycles; 5,000 navigation refreshes with bounded memory. Packaging executes the full local Lua regression list; source-dependent skips are explicitly labelled until source CI runs. Settings UI tests exercise the independent toggle/slider without touching tracker preferences.

Five fresh-process trials compare native and candidate navigation workloads. Record median, min/max, objects, retained Lua memory, callback counts and initial/theme costs in shortestpath-compass-initial.json. Measurements are hosted LuaJIT simulations, not WoW FPS/rendering/taint proof. First-opening timing includes test discovery setup, so treat it as fixture timing rather than a precise client frame budget. This is an initial visual-pass check, not the requested later final performance audit.

## In-game review required

1. Enable the separate SPF Compass skin, enable SPF's native compass, then test a journey and heading-only mode. Note any brief native first frame.
2. Confirm cardinal typography/accent and unchanged tick/marker/arrival colors while turning, moving, facing behind and arriving.
3. Test EUI opacity 0/25/75/100 and SPF's independent native opacity; verify text/markers do not fade with the extra fill.
4. Change theme/accent, native scale and compass position; test move mode and gamepad input.
5. Hide/show compass, /reload, start/cancel a journey and repeat in/out of combat.
6. Disable/re-enable EUI Compass and verify native restoration.
7. Confirm Nearby Services, Journey Tracker and the entirely native Direction Arrow retain their approved behavior.

Live font metrics, rendering at UI scales, navigation gameplay, gamepad interactions and taint/protected-action behavior require WoW Forever verification. Await screenshots before further visual work.
