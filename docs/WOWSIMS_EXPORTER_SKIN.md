# WoWSims Exporter integration candidate

Status: first visual pass; draft PR #123, based on published v1.7.1 `8096d5dfbd939ee2266e4a630ce40bea0bf578d4`. No release/version change. In-game visual and functional approval is still required.

## Verified source baseline

| Source | Revision | Purpose |
| --- | --- | --- |
| [Exporter v3.2.22](https://github.com/wowsims/exporter/tree/0aa190f3cadfa58b2ff7ae04c72cf86c159ea98e) | `0aa190f3cadfa58b2ff7ae04c72cf86c159ea98e` | Latest published release inspected |
| [Exporter main](https://github.com/wowsims/exporter/tree/b27481ce3a3e1108803af1d9cf5cbfc8c441f7d8) | `b27481ce3a3e1108803af1d9cf5cbfc8c441f7d8` | Current source; UI.lua identical to release |
| [Ace3](https://github.com/WoWUIDev/Ace3/tree/10daff5768c546e95b19fbfad8e966ce02fd96b2) | `10daff5768c546e95b19fbfad8e966ce02fd96b2` | Actual AceGUI core, pool, containers and widgets |
| [EllesmereUI v10.2.3](https://github.com/EllesmereGaming/EllesmereUI/tree/c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a) | `c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a` | Actual public Panel, EditBox, Checkbox and Restrip implementations |

Pins reproduce test evidence, not runtime version restrictions. CI records archive SHA-256 values in `wowsims-results.json`. Upstream main adds bank bag-export support and related data/locale corrections after v3.2.22; each revision is compared with its own unskinned output.

The upstream TOC lists Classic-era clients and Forever (16001), not current Retail. This adapter enables **Forever only**, using the same `WOW_PROJECT_CAMELOT` identity as upstream. EUI AddonSkins does not ship Classic-era client manifests. Loading a definition through the Mainline TOC does not establish Retail support.

## Ownership and lifecycle

`AceAddon:GetAddon("WowSimsExporter", true)` is the public addon object. Post-hooks on its **CreateWindow** and **ExportGear** methods observe completed exporter construction without wrapping/replacing native functions. These cover slash, character/inspect/minimap/compartment entry points and Gear Sync's public export integration. No serialization or character-data method is hooked.

`UI.lua` keeps its own widget namespace private; no upvalues are inspected. The named native frame is accepted only after the completed public call, with frame.obj identity, Frame type and its expected TabGroup structure. A named frame alone is insufficient: the upstream global survives release and can later refer to a frame borrowed by another addon. Theme/manual refresh never uses that stale global to establish ownership.

Once acquired, per-instance **AddChild** post-hooks observe completed attachment to an owned container. They style only the new child, not the entire window. This covers tab replacement, saved-character refresh and same-count replacements. **Fire("OnRelease")** cleans up before AceGUI clears callbacks, releases children and returns the widget to its pool. This event is used because some widgets, including InlineGroup and CheckBox, have no OnRelease method.

Copy dialogs are private constructors. After an owned InteractiveLabel's native OnClick returns, the current keyboard focus identifies its fully assembled EditBox and exact one-child Frame parent. Frame/widget identity, content parenting and release state must all match. No title or URL matching, global scan or foreign menu interception is used.

AceConfigDialog's public **FeedGroup** completion is filtered to the exact exporter and exporter-profile application IDs before acquiring their owned root/body. Foreign application feeds do no traversal or cosmetic work. Shared Blizzard Settings frames are never acquired.

### Pool isolation

- Public EUI primitives receive only adapter-created, non-interactive cosmetic frames.
- Native widgets, FontObjects, callbacks, hit areas, anchors, sizes and input insets stay native.
- Only changed texture alpha, backdrops and header/tab text colors are snapshotted.
- Release restores native cosmetics and hides all added art, even after disabling the skin.
- Weak-key records retain no active owner after release. Per-instance hooks remain dormant on foreign reuse and are installed once.
- Parent changes invalidate an ownership lease. Legitimate native children remain discoverable through the owned widget's public child list.
- Thumb and hover textures are owned art on native controls, explicitly hidden on release. They are outside EUI's registered panel texture set so Restrip cannot accidentally suppress them.
- No global AceGUI Create/Release hooks, shared templates, frame scans, timers or OnUpdate callbacks are added.
- Combat construction can establish a release-observed ownership lease without cosmetic mutation; visible owned content is styled after PLAYER_REGEN_ENABLED. Protected/forbidden components remain native.

## Styled inventory

| Surface | Treatment | Preserved |
| --- | --- | --- |
| Main/copy Frame | Matte public EUI panel, subtle border, restrained accent title; native title ornament suppressed | Window dimensions, placement, drag/resize/Close and status text |
| TabGroup | Flat dark body and tabs; accent selected title | Native tab layout, selection and dynamic page callbacks |
| Main tab | Dark export input, consistent action buttons and thin scrollbar thumb | WoWSims logo, instructions, links, fonts, export bytes, text selection and focus |
| Saved Data | Flat InlineGroups, compact square accent checkboxes, action buttons and slim scrolling | Native autosave preferences, character names, dates, export/delete callbacks and list rebuilds |
| Forever About | Cohesive dark host and consistent optional Gear Sync action | All original headings, commands, credits, link colors and copy actions |
| Link-copy dialog | Dark Frame/input and Close button | Exact URL, automatic selection/focus, CTRL+C and native Escape behavior |
| Exporter settings | Owned toggles, action buttons and edit fields | Existing option getters/setters, profile storage and Blizzard/EUI settings host |

Native button text/disabled FontObjects and pressed text offsets remain authoritative. Hover uses an adapter-owned HIGHLIGHT texture driven by the existing button state machine, with no added mouse-state hooks. Scroll thumb artwork follows the native thumb's anchors; range, dragging, arrow click areas and wheel logic do not change.

### Deliberately native

- Minimap, compartment and character/inspect-panel launch controls: placement, icons, tooltips and drag behavior are untouched.
- WoWSims logo and native link/semantic colors.
- Gear Sync's separate UI and all export/data/business logic.
- AceDB profile dropdown fields/pullouts and any unsupported future widget types: these shared controls remain native rather than receiving incomplete pool/menu overrides. Ordinary exporter settings currently contain an action and four toggles, not sliders or custom menus.
- Blizzard Settings navigation and other addons' AceConfig pages.
- Native resize grips and scrolling mechanics.

## Settings and activation

The existing **Blizzard Skins+ → Window Skins → Third-Party Addons → EUI AddonSkins - WoWSims Exporter** toggle controls activation. No new SavedVariables, appearance preferences or separate settings framework are introduced. Exporter options remain accessible through its own `/wse options`.

The catalog grows from 54/51 to **55 skin registrations / 52 distinct addons**. The test package has **89 installable files**, still identifies as v1.7.1, and is not an official release.

If EUI AddonSkins activates after an exporter window is already open, invoke `/wse` once to establish the completed-call ownership boundary. This intentionally avoids adopting a stale pooled global. Disable/re-enable follows the collection's existing reload requirement; release cleanup remains unconditional.

## Automated validation and measurements

Run `python3 scripts/package.py` for the full registered regression suite and package checks. The dedicated Actions workflow also runs `python3 scripts/test_wowsims_sources.py`, downloading exact external sources to a temporary directory, never the installation folder.

The source fixture executes actual AceGUI constructors, acquisition/release, callbacks and layouts, and actual exporter UI, SavedDataManager, JSON and export structures in TOC order. It executes the pinned public EUI primitives and Restrip with isolated engine services. WoW rendering/input/security APIs are simulated.

Covered: main/Saved Data/About, equipped and bag export, byte equality of equipped/bag/inspect/saved/Gear Sync output against unskinned source, saved export/delete, autosave callbacks, copy URL/selection/Escape, public Gear Sync export/return and optional About launch, native option get/set callbacks, tab/row recycling, stale named globals, foreign widget/settings feeds, parent transfer, disable cleanup, combat construction/recovery, native EUI restrip and theme refresh. Registration tests cover absent target/API, unsupported Retail and unchanged future metadata.

Five fresh Lua states per mode and revision run at least 1,000 measured mixed cycles plus 1,000 extended memory-stability cycles each. A mixed cycle includes opening, export, bag generation, three pages, checkbox callbacks, two copy dialogs, closing and foreign-pool reuse. Separate 1,000-operation measurements cover reopening, export, tab pairs, 20-character saved-list rebuilding and open/closed theme refreshes. Both modes warm the same native widget types and maximum list pool before resource comparison. Object/hook counts must remain equal after warmup and stress; a second extended block must settle within 2 KiB retained growth after repeated collection. Checkbox state tracking uses scalar fields rather than allocating generation strings. Inactive release hooks return before traversal, restoration or allocation.

Raw timing, allocation and retained-memory results are attached to the exact commit's Actions run. They are hosted Lua measurements, **not live FPS, font metrics or taint certification**. The secure-hook fixture uses Lua wrappers and can overstate temporary allocation cost compared with native WoW hooks. EUI engine services (including border rendering) are isolated, so object counts establish bounded model resources, not exact live-client decoration counts.

The fixture models SetPoint replacement rather than accumulating anchor history. Native chat transcripts are discarded and the upstream duplicate UISpecialFrames history is separately reported/normalized at GC boundaries; neither is attributed to the adapter.

## Limitations and in-game approval checklist

1. Enable the toggle, /reload, open `/wse`; review window, title, logo, buttons, tabs and resize/Close at ordinary and fractional scales.
2. Generate equipped and bag exports, select all/copy and import into WoWSims. Confirm no truncation or changed content.
3. Open Saved Data with empty and long lists; toggle autosave/messages, export an entry and delete one. Reopen/reload and verify preferences/data.
4. Open all Main/About links: correct URL, immediate selection, CTRL+C, Escape and Close. Native copy-input Escape clears focus rather than closing its Frame.
5. Check About with/without Gear Sync; its separate UI remains native.
6. Review `/wse options`, then another AceGUI addon's UI: no inherited dark layers, labels, hidden artwork or active exporter styling.
7. Repeat tab changes, window/copy reopening, themes, scaling and scrolling; check thumb contrast, hover/disabled states and no clipping.
8. Test combat opening/tab/copy actions and recovery in Forever. Record any taint or protected-action errors; hosted guards cannot certify live-client safety.

Await screenshots and functional approval. No merge, tag, publication or release preparation is authorized.
