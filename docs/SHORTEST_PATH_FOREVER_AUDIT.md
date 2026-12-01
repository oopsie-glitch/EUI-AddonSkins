# Shortest Path Forever: skin feasibility and ownership audit

Investigation date: 2026-12-01. Target client: **WoW Forever only**. This document proposes boundaries; it does not approve or implement a skin.

## Decision

**Latest unified reassessment:** section I finds automatic multi-component discovery **BLOCKED** under the current constraints. A manual snapshot of already-completed windows is an intentionally incomplete alternative for separate approval, not an implemented fallback. No upstream contact is recommended or authorized by this follow-up. Section H's unsent API proposal is retained as prior investigation context only.

**Phase 1: BLOCKED on the current upstream lifecycle.** A follow-up discovery investigation (section H) confirms that no supported current mechanism provides complete first-open and late-row coverage under the stated constraints. A small, separately approved cosmetic phase remains feasible in principle after reliable owned-frame discovery is exposed. Journey Stops and Farming are the strongest first targets. Nearby Services is a useful second phase, but it lives under the world map and depends on a shared ForeverCore tab host. Preserve navigation artwork, route/compass semantics and third-party UI.

Ownership is not a sufficient safety test: an addon-owned secure action or map descendant can still be taint-sensitive. There is no verified public Shortest Path skin API, UI getter or completed-construction callback. The private addon namespace and ForeverCore's internal tracker/settings modules are not integration contracts for an external skin. A broad scanner, global frame hook or recurring discovery timer would be the wrong solution.

No runtime Lua, TOC, settings, SavedVariables, routing code, version metadata or upstream files are changed by this investigation. No release build or client test was performed.

## A. Verified source and evidence

| Baseline | Verified identity |
| --- | --- |
| EUI AddonSkins | main `5648e521a89d4715128aaf7fa3c7427790203b5e`, published v1.6.9 |
| Shortest Path latest published release | [v1.51.4](https://github.com/cjber/shortest-path-forever/releases/tag/v1.51.4), published 2026-11-30; release commit `e21632b6b49b11a9af7219be7c782bf7142ba6ff` |
| Exact inspected upstream revision | `a2300c706c89fae738bc8df55d082d620bead465`, current main verified 2026-12-01 |
| Difference from published runtime | [Release-to-head comparison](https://github.com/cjber/shortest-path-forever/compare/e21632b6b49b11a9af7219be7c782bf7142ba6ff...a2300c706c89fae738bc8df55d082d620bead465): one tooling commit, changing only `tools/pyproject.toml` and `tools/uv.lock`; no runtime changes |
| Declared shared dependency | ForeverCore v1.17.8, tag resolving to `9b00dd312003bd2cef967599e9f04bb7651a26af`; inspected that revision's API, tracker, settings, map, menu and report implementations |
| Client / license | [ShortestPathForever.toc](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/ShortestPathForever.toc): Interface 16001; GPL-3.0-or-later; not a verified Retail target |

The TOC's `@project-version@` is a packaging token, not a literal installed version. GitHub lists a 25,494,772-byte Forever release ZIP and release.json; this audit inspected pinned repository source, not a downloaded/hashed release archive. No claim is made that a particular user's installation is byte-identical.

**Evidence levels used below:** “source” means verified at the pins above; “inference” is a consequence of that source, not a client observation; README/features statements describe intent; “live” means still requiring WoW Forever verification. Third-party compatibility rows verify Shortest Path's side of the contract unless explicitly stated otherwise; they do not certify every external version.

Inspection covers the TOC/load order, all `UI/*.lua` and UI XML, Core adapters/API/initialization, Journey inputs/companions/corpse/farming, transport lifecycle, public docs, relevant tests, issues and CI. Routing/data algorithms were not independently correctness-audited and are outside cosmetic scope.

### Initialization, settings and API boundaries

- [ShortestPathForever.toc](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/ShortestPathForever.toc) loads dependency guards first, locales and data/transport/routing next, then Core and UI/journey/settings/API/integration files. OptionalDeps include QuestieDB, TweaksForever, RXPGuides, Guidelime, !KalielsTracker, GatherMate2, DugisGuideViewerZ and ForeverCore.
- [Core/ForeverRequire.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/ForeverRequire.lua) and [Core/Require.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Require.lua) validate required core members, not merely a folder or version string. An unavailable/incompatible core stops initialization with a native dependency warning. Do not skin or override that recovery path.
- [Core/Core.lua:267](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Core.lua#L267) queues private `ns.Init` callbacks until this addon's ADDON_LOADED initializes defaults/migrations and attaches core. The two native stores are `ShortestPathForeverDB` and per-character `ShortestPathForeverCharDB`. Leave their migration, route resume, positions and appearance preferences untouched.
- [Core/API.lua:961](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/API.lua#L961) publishes `ShortestPathForever.API`; [docs/api.md](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/docs/api.md) documents version 2, minor 16, feature checks and accepting supported API majors. Navigation methods include Estimate/EstimateDetail/EstimateWalks, WalkPath, PlanRoute, Navigate/NavigateRoute, Journey/JourneyState/Guidance, ObserveStops/Subscribe, Pause/Resume/SkipLeg and owner-aware cancellation/state reads.
- `ForeverCore.Open("ShortestPathForever", where)` is a public map opener, with combat/gamepad refusal behavior. `SetArrowShown(owner, shown)`, `SuspendMapPins` and `ResumeMapPins` control functional ownership/visibility; they are **not cosmetic registration APIs**.
- [ForeverCore docs/api.md](https://github.com/cjber/forever-core/blob/9b00dd312003bd2cef967599e9f04bb7651a26af/docs/api.md) explicitly identifies Register, TrackerHost/TrackerSection/TrackerLine, QuestLogTabs and SettingsPage/SettingsSections as **internal members**, not a third-party contract and subject to change without an API bump. Public ContextMenu/APIKit/Open do not supply a skin lifecycle. APIKit.MapMarkers and the map-marker registry expose logical addon/x/y/kind records, not frame handles or a cosmetic construction callback; they cannot solve skin discovery.
- `ns`, `ns.Init`, `ns.ShowJourneyStops`, `ns.OpenFarming`, `ns.nearbyMapButton` and row builders are private addon state. Do not extract upvalues, replace private functions or assume a global exposes them.
- No native theme/skin registration mechanism was found. Native appearance controls already cover arrow/compass size and position, compass background, map/minimap pin scales, route color/style/visibility and tracker sizing/attachment. Use/preserve those preferences; EUI must not become a second configuration authority.

## B. UI inventory and ownership

**A:** created and owned by Shortest Path. **B:** Blizzard/shared host or pooled UI. **C:** another addon's UI. **D:** identity/discovery or external lifecycle insufficiently exposed. A/B indicates owned contents on a shared host. Risk refers to adding a skin, not an asserted upstream defect.

| Component | Source/owner and reference | Creation lifecycle | Skin feasibility | Risk | Recommendation |
| --- | --- | --- | --- | --- | --- |
| Journey Stops window | A; [UI/JourneyStops.lua:501](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/JourneyStops.lua#L501) Build; named `ShortestPathForeverJourneyStops`, UIParent/PortraitFrameTemplate | Lazy private ShowJourneyStops, reused; OnShow attaches controller/events, OnHide detaches | Matte shell, restrained header/border and static buttons, native layout | Medium: first-build discovery D | Phase 1 after supported discovery; keep title, actions and dimensions |
| Stops list/current step | A; same file :616; anonymous SharedButtonSmallTemplate rows in content | Indexed reusable row pool; refresh may grow it; surplus hidden; native LockHighlight/SetEnabled/tooltips | Subtle normal/hover/current/disabled art | Medium | Completed row acquisition only; preserve step/status colors, native selection and controller callbacks |
| Stops controls/status/help | A; same Build :503–662; Add map waypoint/Up/Down/Remove/Clear/Start/Pause/Resume/Stop, inset/scroll | Built with shell; status/state updates and waypoint capture later | Owned button, label and scrollbar styling | Medium | No changes to waypoint receiver, ordering, capture or drag behavior |
| Farming tour window | A; [UI/Farming.lua:241](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Farming.lua#L241) Build; `ShortestPathForeverFarming` | Lazy OpenFarming, reused; hidden ticker cancelled | Same calm shell/control family as Stops | Medium: discovery D | Phase 1; keep native dimensions and data handling |
| Farming tabs/choices/actions | A; same :176/:193/:275; Herbs/Mining, All/None, checkbox row pool, scroll/status/actions | Rows acquired during Refresh; visible Paint ticker 0.5 s; asynchronous route ordering | Compact checkbox art, scroll chrome, restrained selected state | Medium | No styling on Paint tick or route calculation; do not recolor unavailable-node/status messages |
| Shared tracker column/grip | B; [ForeverCore UI/TrackerHost.lua](https://github.com/cjber/forever-core/blob/9b00dd312003bd2cef967599e9f04bb7651a26af/UI/TrackerHost.lua); shared by Forever addons | Core attaches/moves/scales one column; user may detach/lock | No addon-local authority over whole host | High | Exclude host, grip, Blizzard tracker and other sections |
| Journey/departure tracker section | A/B; [UI/Tracker.lua:685](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Tracker.lua#L685) Section.Create(`ShortestPathForeverObjectiveTracker`) | ns.Init registers section order -3, maxHeight, click/menu contracts; updates on travel/timetable | Only SPF section-owned static header chrome, if supported contract added | High | Phase 2 conditional; preserve native collapse, scrolling, ordering, attachment and maxHeight |
| Tracker lines, progress, transport countdowns | A/B; [UI/Tracker.xml](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Tracker.xml), [UI/Tracker.lua:196](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Tracker.lua#L196); SPF-specific `ShortestPathForeverTrackerLineTemplate` | Client/core pooled lines; native text/color/mark reset on reuse | Data semantics dominate | High | Preserve native text/icons/colors; never change shared FontObjects or style every travel tick |
| Tracker spinner, context actions | A spinner under Header :709; B core menu under :173 | Spinner visibility follows work; menu per click | No need to replace status animation | High | Preserve spinner and menu behavior; no cosmetic hook on navigation refresh |
| Direction arrow/destination labels | A/D; [UI/Arrow.lua:555](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Arrow.lua#L555) anonymous UIParent frame; Arrow, Icon, Distance, Progress, Lines, ArrivalTitle/ArrivalLines | Lazy Refresh; OnUpdate while moving/turning/easing, 0.1 s poll while shown | At most optional static text readability if exposed safely | High | Preserve native arrow art, scale, rotation, ownership suppression, content and semantic opacity |
| Arrival/progress/completion display | A; same arrow reuses regions; [UI/TurnAround.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/TurnAround.lua) | State transitions hide/show existing arrow/arrival regions; behind cue uses alpha hysteresis | Not a separate popup needing shell | High | Preserve arrival/behind/quest-progress meanings; no blanket accent recoloring |
| Hearthstone/teleport prompt | A/D visual; [UI/Arrow.lua:1221](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Arrow.lua#L1221) anonymous prompt Icon/Action | Created when needed; item/spell data arrives late; action snapshot frozen during combat | Cosmetic icon/label only after explicit safe exposure | High | Preserve native initially; no combat geometry/font changes |
| Secure teleport action button | A protected; [UI/CastButton.lua:93](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/CastButton.lua#L93) anonymous SecureActionButtonTemplate | Apply changes native spell/item attributes out of combat | Inappropriate cosmetic target | Critical | Exclude attributes, scripts, hitbox, anchors and secure lifecycle |
| Compass ribbon | A; [UI/Compass.lua:395](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Compass.lua#L395) `ShortestPathForeverCompass`; ticks/cardinals/Center/Goal/Stop/Next/Bend/Distance/Time | Lazy when guidance/heading preference requires it; dynamic rotation/fade/labels | Optional static typography/background only, respecting native settings | High | Preserve native initially; no heavier panel or enforced opacity |
| In-world destination pin | A; [UI/DestinationPin.lua:70](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/DestinationPin.lua#L70) `ShortestPathForeverDestinationPin` | Projection/OnUpdate with poll; occlusion/behind behavior | Navigational artwork already meaningful | High | Preserve native |
| NPC/nameplate pointer arrows | A markers, B nameplate anchor; [UI/NpcArrows.lua:119](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/NpcArrows.lua#L119) `ShortestPathForeverNpcArrows` Left/Right | Target/nameplate events, native bob animation; guarded identity reads | No shell/control target | High | Preserve; never skin the borrowed nameplate |
| Corpse journey indicators | Existing A/B navigation; [Journey/Corpse.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Journey/Corpse.lua) and API CorpseJourney | Death/ghost route uses existing tracker/arrow/map surfaces | No independent corpse window found | High | Preserve death marker and route semantics |
| World-map canvas/pin infrastructure | A plain frames on B WorldMapFrame; [UI/Canvas.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Canvas.lua), [ForeverCore UI/MapCanvas.lua](https://github.com/cjber/forever-core/blob/9b00dd312003bd2cef967599e9f04bb7651a26af/UI/MapCanvas.lua) | Owned pools; visible-map watch; special gamepad-safe dispatch | Not a generic scan root | Critical | Exclude infrastructure; never add map-child OnShow/OnHide or global pin hooks |
| Boat/zeppelin/lift/tram pins | A/B; [UI/Map.xml](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Map.xml), [UI/Map.lua:115](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Map.lua#L115) DockPin; Dock/Portal pools :774 | Acquired/released on map/state refresh; hover/press and live timetable tooltip | Cosmetic replacement risks status loss | High | Preserve art, departure/countdown/status and native scale |
| Portal pins and map ping | A/B; Map.lua PortalPin :598 and PingPin :340 | Pools; ping/hover transitions | Functional map symbols | High | Preserve |
| Flight-master pins/info | A/B; [UI/FlightPins.lua:25](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/FlightPins.lua#L25) FlightPin, pool :333 | Taxi discovery/faction/reachability, highlight and context actions | Native semantic flight icons | High | Preserve; exclude Blizzard TaxiFrame/flight UI |
| Goal/stop/step/breadcrumb pins | A/B; [UI/StopPin.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/StopPin.lua), Map.xml GoalPinTemplate; Route goal pool :925 | Recycled per journey; kind art, step numbers, floor arrows/supertracking | Do not replace direction/status artwork | High | Preserve numeric, quest, destination and floor semantics |
| Route lines/dots/transport links | A/B; [UI/Route.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Route.lua), [UI/Strokes.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Strokes.lua), [UI/Smooth.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Smooth.lua), [UI/RouteTransports.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/RouteTransports.lua), [UI/FlightLines.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/FlightLines.lua) | Pooled line/layer art recalculated for map, zoom and journey | Already native user color/style/visibility controls | High | Exclude cosmetic enforcement; no geometry writes |
| Town/service/profession/entrance pins | A/B; [UI/TownServices.lua:654](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/TownServices.lua#L654), Nearby* data adapters | Conditional catalog, clustering, map filters and pools | Icons and clusters encode service/type/availability | High | Preserve pins; potential future control-only styling |
| Flight-master taxi route overlay | A textures on B TaxiRouteMap/TaxiButton slots; [Transport/Taxi.lua:127](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Transport/Taxi.lua#L127) RefreshTaxiRoute; line creation :181 | Native taxi opening/selection/hover callbacks, pooled line textures; reads displayed button centers and restores route state | Functional flight highlighting, not a cosmetic window | High | Preserve overlay, destination highlight and native TaxiFrame buttons; do not strip these textures as decorative artwork |
| Native arrow/compass movers | A; [UI/Mover.lua:126](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Mover.lua#L126) Attach and Stock | Existing mover regions, temporary fine-drag OnUpdate and keyboard handling | Optional hint readability only | High | Preserve drag, Shift fine-placement, hit regions, reset/stock positioning and saved coordinates; add no mover or layout hooks |
| Hearth map pin | A/B; [UI/HearthPin.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/HearthPin.lua) | Conditional hearth location/readiness; pooled | Time savings/cooldown semantics | High | Preserve |
| Minimap pins and route | A/B; [UI/MinimapPins.lua:145](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/MinimapPins.lua#L145) Acquire; named MinimapPins :317; [UI/Route.lua:950](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Route.lua#L950) named MinimapRoute | Reused anonymous markers; active 0.1 s update; independent minimap route layer | No new backdrop around map symbols | High | Preserve native minimap, masks, lines, pins and rotations |
| Nearby Services map button | A/D on B map; [UI/MapButton.lua:167](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/MapButton.lua#L167) Canvas.FrameUnder anonymous Button; Background/Icon/Highlight/pressRegions | ns.Init if WorldMapFrame exists; Canvas.Watch manages map lifecycle and native positioning | Owned button art could be softened without changing icon | High | Phase 2 only with supported reference/ready callback; no show/hide hook |
| Nearby Services side tab | A/B; [UI/ServicesPanel.lua:866](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/ServicesPanel.lua#L866) core QuestLogTabs.Register; named ServicesTab | Blizzard_WorldMap load; shared tab order and shown callback | Icon/surface only, shared host owns geometry | High | Phase 2 contract needed; do not style other tabs |
| Nearby main panel/search/header | A/B; [UI/ServicesPanel.lua:383](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/ServicesPanel.lua#L383) BuildTopBar; Attach :832; `ShortestPathForeverServicesPanel` under QuestMapFrame | EventUtil.ContinueOnAddOnLoaded; content anonymous; tab callback controls visibility | High-value matte content surface and search styling | High | Phase 2; retain native edit input, placeholder, focus, map layout |
| Nearby sections/collapse/count/dividers | A/B; same :338/:347/:423; quest-log atlas art | Reused/reflowed with groups and rank completion | Clear hierarchy/flat section art | High | Only actual owned regions after completed build; keep counts, collapse and header semantics |
| Nearby result/upgrade/item rows | A/B; same :196/:228/:256/:299; Label/Time/Detail/Icon/Check | Pools grow with catalog; rank completion, query and movement refresh | Quiet row background/checkbox/scroll art | High | Preserve rarity, item links, distances, timings, upgrades and semantic colors; no work per movement tick |
| Nearby empty/loading/error states | A; same STATUS :46 and emptyText | QuestieDB missing/loading/failure/no matching results, profession dependency | Owned static typography only | Medium | Keep all messages and dependency states; no fake empty success |
| Nearby filter menus | A descriptions on B menu; [UI/Nearby.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Nearby.lua), MapButton.BuildMenu :99 | Right-click, service/category/profession selection; rebuilt dynamically | Only with supported owner-scoped menu API | High | Preserve core menu by default; no global dropdown/font changes |
| Map quest/filter/context menus | B menu with A additions; [UI/MenuModifier.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/MenuModifier.lua), [Journey/JourneyInput.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Journey/JourneyInput.lua), Map.lua map filter | Native Menu.ModifyMenu; secure delegation; pooled entries | Not an SPF-owned popup simply because one entry is SPF | High | Exclude whole-menu skinning; preserve click handlers and native sizing |
| Road/wall report map marks | A/B; [UI/MapReport.lua:20](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/MapReport.lua#L20) Pin, max 20; ContextMenu :95 | Mark pool, combat-deferred map redraw; shared tooltip | Red wall vs road meaning, diagnostic action | High | Preserve native artwork/menu; no changes to marks or diagnostics |
| Settings: five areas | B Blizzard Settings rows with A definitions; [UI/Settings.lua:101](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Settings.lua#L101), [UI/SettingsMapMarks.lua:18](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/SettingsMapMarks.lua#L18) | ns.Init registers vertical categories/secure initializers; client pools widgets | Existing EUI Blizzard options styling is proper owner | Critical | Exclude new direct widget/font styling; keep native search, accessibility and setters |
| Shared report/issue/copy UI | B core Report; [Core/Report.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Report.lua), [ForeverCore UI/Report.lua](https://github.com/cjber/forever-core/blob/9b00dd312003bd2cef967599e9f04bb7651a26af/UI/Report.lua) | /path report/issue and core error tools open reusable core windows | Shared across suite, not solely SPF | High | Exclude; preserve selectable text, issue links and reporting |
| Notices/alerts/update/dependency warning | B native output/core warning; [UI/Alert.lua:31](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Alert.lua#L31), [UI/WhatsNew.lua:20](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/WhatsNew.lua#L20), ForeverRequire | RaidWarningUtil, sound, FlashClientIcon, chat notice; dependency warning before init | Not independent SPF alert frames | High | Leave native; do not claim a new alert popup exists |
| Tooltips and external controls | B GameTooltip; C guide/quest/companion UI | Shared tooltip ownership transfers and external pools | No global typography ownership | High | Preserve or require fully scoped supported restoration; default exclude |

This is a visual-surface inventory, not a list of independent windows. Several “components” are regions in one arrow, shared row pools or shared map hosts. Private frame references remain D for external discovery even when source ownership is clearly A.

### Settings and additional entry points

All five documented areas are present, built from native checkboxes, sliders, dropdown initializers, buttons, section labels and help tooltips. There is no verified independent AceGUI settings window or skin preview. Settings getters/formatters use secure delegates/isolated callbacks ([UI/Settings.lua:13](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Settings.lua#L13)), following upstream taint handling; do not replace them with a cosmetic wrapper.

| Area | Source-backed control coverage | Ownership decision |
| --- | --- | --- |
| Guidance | Journey/departure visibility; shared tracker attachment, lock, scale and SPF height; journey enable/modifier, map/minimap click hints, focused quest and destination guidance; NPC pointers and route tolerance; hearth/teleport/travel policies, minimum-savings sliders and Clear avoided transport action; guide follow/arrow choices and resume buttons; road/high-level-zone/flight policy, guide-stop markers, taxi-route highlighting and corpse-route toggle | Native settings and behavior. Shared tracker preferences affect more than SPF and must not be rewritten |
| Map marks | World map marks/routes; opposite faction, boats/zeppelins, lifts/tram, portals, flight masters, minimap pins; quest-pin suppression/keep-original-icons policy; map/flight/minimap scales; nearby tab/button, town-service categories/profession filter; route color, dotted/solid, world/minimap line, route scale and later legs | Preserve user choices and semantic artwork; use no second EUI preference store |
| Party mage portals | Main opt-in plus Stormwind, Ironforge, Darnassus, Undercity, Thunder Bluff and Orgrimmar toggles; routing conditional on another mage/faction | No skin-owned portal state or party data |
| Alerts | Boat-arrival notification, new-flight-master reminders, alert sound and goal-arrival sound | Native warning banner, sound and client flash remain native |
| Interface | Direction arrow, secure cast prompt, distance/time label choice, direct/objective/arrival presentation and sizing/movers; compass/heading/time, scale and **0–80%** background slider; units, stats, update notices | Keep fonts/position/opacity preferences authoritative; no cosmetic polling or replacement title |

Additional source-backed entry points ([UI/Settings.lua:917](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Settings.lua#L917), [UI/Nearby.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Nearby.lua), [UI/Map.lua:715](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Map.lua#L715)):
- `/path` and `/shortestpath`: open native Settings; `stops`, `farm`, `way`, `follow`, `perf`, `stats`, `help`, `debug`, core `report`/`issue`, and `menutest map|nearby|both|off`. Preserve diagnostic output and test switches; do not ship another test command.
- `/spfnear` opens Nearby Services or resolves a service request; `/way` compatibility is conditional on actual TomTom ownership.
- The addon-compartment click opens Settings. Core's registered opener and tracker/map/quest context actions reach navigation and map views.
- Journey Stops and Farming can open from the map-filter menu as well as slash commands. A slash-command-only posthook would miss real first-open paths.
- Some native controls are pooled/lazy; a one-time scan at ADDON_LOADED would miss later windows/rows. Conversely, rescanning on every travel update would be unjustified overhead.

## C. Verified integration and compatibility matrix

Current EUI overlap was checked against main's loader catalog and existing Questie, RXPGuides, AllTheThings and ForeverDungeonJournal registrations. Similar addon names do not establish shared ownership. “None” below means no matching integration in that catalog, not a claim that EUI or another plugin never styles it.

| Integration | Verified Shortest Path function/contract | Frame ownership / conditional lifecycle | EUI overlap and coexistence boundary |
| --- | --- | --- | --- |
| Questie / QuestieDB | [UI/NearbyQuestie.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/NearbyQuestie.lua), NearbyIndex and [Journey/JourneyInput.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Journey/JourneyInput.lua): NPC/service data and quest menu/waypoint entry points | QuestieDB is data; SPF creates service rows. Questie quest pins/menu/guide text remain C. Missing/loading/failed DB states explicit | Questie skin exists. Do not reskin its pins, tracker or menus through SPF; retain SPF rows' rarity/class/service semantics |
| RestedXP Guides | [Core/RestedXP.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/RestedXP.lua): UpdateMap/UpdateGotoSteps/ResetArrowPosition hooks publish/rename routes; configurable guide and arrow ownership | RXP arrow/guide windows C; SPF creates its own guidance only when policy permits; Adventure Guide may own front end | RXPGuides skin exists. Avoid competing arrow visibility/title/font hooks and respect user arrow mode |
| RestedXP-TomTom bridge | [Core/TomTom.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/TomTom.lua), [Core/TomTomArrow.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/TomTomArrow.lua): loaded bridge detection/waypoint-owner handoff, loop prevention | Bridge/RXP/TomTom arrows C, not new SPF skin targets | Preserve bridge metadata and arrow suppression. No global TomTom replacement for cosmetic work |
| Guidelime | [Core/Guidelime.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Guidelime.lua): guide target observation, late readiness and preference-gated follower; source identifies Guidelime 6.017 | GuidelimeArrow C; SPF deliberately manages alpha handoff and restores it | None. Never add competing alpha/font/color enforcement; exclude Guidelime-owned UI |
| Dugi Guides | [Core/Dugi.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Dugi.lua): opt-in read/step observation of DugisGuideViewer.DugisArrow targets | C private vendor UI; function/table guards; no stable public skin contract established | None. Exclude; native Dugi text/arrow stays native |
| Zygor | [Core/Zygor.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Zygor.lua): optional guide/pointer bridge and waypoint observation | C guide/pointer tables; opt-in and presence checks | None. Exclude all Zygor UI |
| TomTom | [Core/TomTom.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/TomTom.lua), [Core/TomTomArrow.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/TomTomArrow.lua), [Core/Way.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Way.lua): standalone waypoint compatibility when absent; optional real TomTom follow/arrow owner bridge | Real CrazyArrow/waypoint UI C; SPF fallback A. Identity tags distinguish owners | None. Keep native TomTom appearance and functional ownership; do not hook its update path to skin SPF |
| OpenMap | [UI/OpenMap.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/OpenMap.lua): feature-checked OpenMapAPI major 1, version at least 2; coordinate/canvas-level access. [UI/CompanionMaps.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/CompanionMaps.lua) observes visible native pins | C stitched-map host/pins; SPF overlays A on it. Conditional callback/projection paths | None. Do not move/recolor OpenMap UI or duplicate marks. Gamepad/map lifecycle rules still apply |
| Adventure Guide Forever | [Core/RestedXP.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/RestedXP.lua) tests integrated/native front-end API; [UI/AdventureSuggestions.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/AdventureSuggestions.lua) uses Suggestions/StartSuggestion, max three quest-menu offers | C guide cards/front-end and shared tracker; A menu descriptions inserted into shared menus | No matching catalog skin; ForeverDungeonJournal is a different addon. Exclude its UI; keep API-driven actions |
| SkillUp Forever | SPF Tracker.lua explicitly reserves shared section order; generic [docs/api.md](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/docs/api.md) supports navigation consumers | C/ForeverCore shared sections. This audit did not independently inspect SkillUp's consumer implementation/version | None. Verified shared-host adjacency is not permission to skin its section or claim its bridge was end-to-end tested |
| Legacy Forever | Same shared tracker ordering evidence and public navigation API model | C own sections; external implementation/version not independently audited | None. Exclude its sections; don't change shared host settings to style SPF |
| Tweaks Forever | [UI/NearbyProfessions.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/NearbyProfessions.lua): feature-check TweaksForever.API version/member Trainers for trainer data | Data enrichment; Tweaks-owned map/other UI C | None. Only SPF-owned resultant rows can be candidates; leave Tweaks UI/pins alone |
| Mountbound + bridge | [Core/API.lua:653](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/API.lua#L653): MountboundFollowing preference; `Mountbound:RefreshShortestPathIntegration()` if available; Mountbound submits Navigate steps | Mountbound/companion C; SPF output A. Separate companion distribution/version not independently verified | None. Preserve owner and resume/cancel behavior; do not alter its quest engine or UI |
| GatherMate2 | [Core/GatherMate.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/GatherMate.lua) reads ListByMap(nodeType,map,false), respecting enabled data; feeds farming choices/tours | C node database/map markers; A Farming window | None. Style only owned farming controls. Source comment's tested GatherMate2 v1.52.7 is not universal compatibility certification |
| !KalielsTracker | [Core/KalielsTracker.lua:8](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/KalielsTracker.lua#L8) subscribes EventRegistry `!KalielsTracker.CONTEXT_MENU_UPDATE`, adds MSA menu entries | C tracker and shared/reused MSA dropdown; delayed registration follows native OnEnable | None. Do not style whole MSA menu or Kaliel's tracker; retain signal ordering and owner transfer |
| Dungeon Journal / NeedRoll | [Journey/CompanionPins.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Journey/CompanionPins.lua) handles modifier-click on their ordinary map buttons; OpenMap can replace entrance presentation | C existing marker/button, not SPF art | ForeverDungeonJournal skin exists where identity matches. No blanket “all dungeon pins” styling; keep interactions |
| Leatrix Maps | [UI/CompanionMaps.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/CompanionMaps.lua) reads visible isLeaMapsPin/data to suppress duplicate transport/flight marks | C pins; observation at throttled map scan | None. Do not inherit this native scan as an EUI skin scan or repaint observed pins |
| Polestar | [Core/TomTom.lua](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/TomTom.lua) owner metadata/compatibility; upstream polestar_compat_spec | C waypoint/guide source; SPF observes through bridge | None. Navigation interoperability only, not a UI target |
| All The Things / other TomTom producers | Generic owner-aware waypoint API can receive their destinations; not a bespoke SPF visual module | C producer UI and menu/pin art; version-specific producers not inspected | AllTheThings skin exists. Generic waypoint compatibility does not authorize painting its windows |
| Blizzard map, quest tracker, taxi, Settings, raid warnings | Own pin/canvas abstractions, secure menu/settings delegates, shared tracker host, native flight/alert APIs | B native/protected/shared hosts, pools, tooltips | EUI may already skin these. SPF integration must not become another global Blizzard skin |

README family lists are not evidence of additional runtime adapters. Companion API consumers not independently source-pinned remain a compatibility verification gap, not an implementation target.

## D. Cosmetic scope and design proposal

Use the current EUI theme/font/accent sources and `CreateSoftSkin`/`CreateSkinHelper` where their behavior fits the verified owner. Current-main LFGForever, AtlasLootContinued and RareScanner demonstrate calm reading panels, restrained controls and scoped ownership; they are visual references, not permission to reuse their discovery/hook strategies on a map.

### Phase 1: independent windows, conditional on discovery approval

**Journey Stops and Farming:** dark matte outer shells with a soft outer treatment only where useful; quieter inset/scroll surfaces, subtle dividers, flat native buttons with restrained bottom accents, compact checkboxes and slim painted scroll grips retaining full native hit areas. Existing native dimensions, rows, clicks, drag/resize, keyboard input, fonts' readable hierarchy, tooltips, status/selection meaning and art remain. Do not add a background to every row.

Named roots provide exact identity after creation. They do **not** solve completed first-build/late-row discovery. Preferred prerequisite: upstream-supported read-only UI-ready / row-acquired notifications or an external cosmetic initializer contract. A narrow, source-pinned posthook to a public completed opener could also work if one is exposed. Today those openers are private. A slash posthook alone is insufficient because map menus also open these windows.

Until that gap is resolved, do not claim complete Phase 1 first-frame coverage and do not silently substitute periodic discovery, upvalue access or a global CreateFrame hook.

### Phase 2: useful but lifecycle-sensitive surfaces

- **Nearby Services:** owned search and static panel/section surfaces, row background/checkbox/scroll art after completed owned acquisition; no change to item/upgrade icon, text meaning, travel estimates, search/ranking/filter code. Requires safe reference/ready callbacks compatible with QuestLogTabs' explicit shown contract. No added OnShow/OnHide on map descendants.
- **Map Services button:** optional replacement of only Background/Highlight decoration through a supported button reference; preserve service icon, pressed regions, native placement, hitbox and tooltip anchor. Keep native until such discovery exists.
- **SPF tracker header/section:** only after ForeverCore supports an external, owner-scoped cosmetic contract. No changes to whole host, grip, pooled shared fonts or other sections.
- **Arrow/cast-prompt/compass text:** lower priority. Consider only static, verified owned nonsecure text after a supported UI callback exists; preserve native size/position preferences, behind/arrival dimming, all text content and gameplay colors. Font changes may affect native measurement and require live approval. Do not add decorative nav panels.

### Preserve native

Route/transport lines, dots, pins, breadcrumbs, supertracking, floor arrows, cardinal/distance/time/progress text and icon meanings; compass tick/arrival/behind states; corpse guidance; NPC pointers; hearth/cast icons; animations; departure warnings; navigation logic and update cadence. Native appearance settings already serve many of these surfaces. Skin coverage is not a goal in itself.

### Exclude

Other addons' controls, Blizzard Settings/menu/compositor widgets, shared GameTooltip/FontObjects, the complete ForeverCore tracker/report UI, secure action buttons, native taxi/quest/map systems, upstream routing/data/SavedVariables and unsupported client ports. No copied upstream code/media or new third-party dependencies.

## E. Lifecycle, safety and performance risks

| Risk / evidence | Consequence of careless skinning | Mitigation / release gate |
| --- | --- | --- |
| Map/gamepad taint; [UI/Canvas.lua:361](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Canvas.lua#L361), ServicesPanel.Attach and MapButton comments; [closed upstream #158](https://github.com/cjber/shortest-path-forever/issues/158) | Raw OnShow/OnHide / parented construction can reintroduce protected gamepad failures | No generic map subtree scanner, map child show/hide hooks, global pin factory or script replacement. Respect native canvas/frame construction and panel-hide mechanism; live gamepad tests mandatory |
| Pooled Settings getters/formatters; [closed #1219](https://github.com/cjber/shortest-path-forever/issues/1219), Settings.lua Secure/Isolated | Cosmetic wrappers can taint later protected settings operations | Leave native initializers/FontObjects alone; do not add another settings UI in this skin |
| Private lazy builders / no cosmetic API | Missed first show or late rows; temptation to use broad hooks | Resolve supported completed-build/acquisition contract first; keep unsupported surfaces native |
| Secure cast action and combat snapshots | Mismatched text/action, blocked spell/item execution | Exclude secure button; no in-combat reanchor/font/action changes, preserve snapshot |
| Secret values/forbidden regions | Boolean/comparison/arithmetic errors or taint | Preserve upstream canaccessvalue/forbidden guards; do not read native geometry/identity to infer cosmetic ownership; supported scalar theme data only |
| Recycled tracker/menu/row art | Old color/highlight persists on another owner or new item | Exact owner and current acquisition identity; restore only changed cosmetics on release/disable, reuse bounded state; no RGB-based ownership |
| Native settings / guide ownership | Stale restoration overrides user settings or guide handoff | No SV writes/restoration system; no arrow/timer/opacity enforcement; no use of API visibility methods to style |
| Hot-path skin refresh | Travel updates gain repeated scans/font/geometry/texture writes | Construction-time cosmetics; explicit theme invalidation only; no new callbacks on arrow, compass, ranking, route or player movement |
| Large result/pin pools | Strong historical references and decorative object growth | Weak-key bookkeeping where appropriate; no retention beyond live native owners; reuse native regions, active-row budgets; weak tables do not reclaim native frames |
| Version/shared-core drift; [closed #1060](https://github.com/cjber/shortest-path-forever/issues/1060) | Internal member changes invalidate adapter | Feature checks and pinned source fixtures; internal core interfaces are not an external support guarantee |
| Map waypoint/companion ownership; [closed #1336](https://github.com/cjber/shortest-path-forever/issues/1336) | Clicks route differently or duplicate native marks | Preserve modifier/click contracts, pin suppression and OpenMap coordinates; exclude third-party art |
| GPL upstream vs addon package | Accidental copying of implementation/media creates licensing obligations | No upstream files/assets redistributed; use EUI's own supported primitives and verify any new media independently |
| Source tests vs client behavior | False claims of taint safety, pixel fidelity or FPS | Keep hosted evidence separate; require client review before shipping |

Closed issues provide rationale for current code, not proof that a future skin is safe. Open upstream navigation/performance reports (including #1431 saved-stop login, #1280 memory/time and #1330 long routes) remain upstream concerns outside this audit. v1.51.4 release notes describe a saved-route startup improvement; an open report is not evidence that every installation is fixed. Cosmetic work must not attempt routing fixes.

### Hot-path map

| Existing native path | Source behavior | Future skin budget |
| --- | --- | --- |
| Arrow | Arrow.lua POLL_EVERY = 0.1; OnUpdate while moving/turning/easing; cached content | No skin callbacks/writes on normal frames, distance changes or poll ticks |
| Compass | Compass.lua POLL_EVERY = 0.1; moving rotation/fade; 24 tick textures, four cardinal labels, existing markers | Preserve caching, reuse regions; theme pass only if actual cosmetic values changed |
| Minimap pins / routes | MinimapPins.lua 0.1 s cadence; pools and native rotation/projection | No skin traversal per tick or per marker relocation |
| Shared travel / tracker | Core travel tick 1 s when needed; timetable/journey changes rebuild owned data | No new travel subscription; no row font/color enforcement |
| Nearby Services | ServicesPanel.lua TICK = 1, REFRESH_TICKS = 10; visible-only ranking/ticker via tab shown callback | No added ticker; style newly acquired rows only, not every query/rank/movement update |
| Farming | Visible Paint ticker 0.5 s, cancelled when hidden | No skin work on Paint; static/chosen-state updates only |
| Map canvas / companion observation | Map-visible OnUpdate; CompanionMaps.Scan throttled 0.25 s with reused storage/signature | Do not append a skin scan to map update/pan/zoom callbacks |
| Dropdowns / shared menu levels | Rebuilt descriptions / reused core rows | Do not style all historic rows or retain foreign owners |
| Closed/absent/disabled target | Target has its own necessary work; no skin implemented | Future adapter must do no polling/traversal, hooks or construction for missing/disabled target |

### Available measured baseline and limits

Upstream's exact inspected commit passed [CI run 46632025266](https://github.com/cjber/shortest-path-forever/actions/runs/46632025266), including [check job 142588782852](https://github.com/cjber/shortest-path-forever/actions/runs/46632025266/job/142588782852). These are **existing upstream hosted Lua/simulation results**, read from its logs, not independently rerun benchmarks or live WoW measurements.

| Upstream workload at the inspected pin | Recorded result | Interpretation |
| --- | --- | --- |
| `luajit -joff tests/runtime_bench.lua cold` | 41 measured frames; 2.7950 ms mean, 4.9340 ms worst; 417.197 KB/frame; 7,542.5 resident KB; 40,200.1 KB harness/addon base | Synthetic cold navigation workload; allocations are not all retained memory. Not login time, skin cost, FPS or a guarantee of a 3 ms maximum |
| Companion scans, 1,000 due scans | 0.000 KB reported allocation | Specific upstream stub workload only |
| Compass, 10,000 moving frames | 0.000 KB reported allocation; no text/atlas writes or new regions | Supports retaining native caching; does not establish client GPU/CPU cost |
| JIT-off journey bench, Auberdine → Tanaris | 54 frames; 135.8 ms search, 8.4 ms planner, 3.646 ms worst frame | Routing workload; excluded from skin scope, not an optimization target |

The cold harness simulates client updates and uses test UI/client support; its internal run length is not a real gameplay sampling period. No multiple-trial median, EUI-on/off delta, retained-memory comparison, UI-object/hook growth experiment or live frame-time baseline was produced in this documentation-only phase. Static counts/cadences above are source facts, not benchmark results. It would be misleading to claim zero overhead or an estimated FPS impact.

The upstream CI also runs Lua checks/specs, simulator/UI scenarios, generation/provenance/type checks and packaging. Its visual-proof workflow passed at the same head; simulated screenshots are not in-game visual acceptance. No contributor-controlled publishing workflow was executed by this audit.

## F. Proposed implementation architecture and tests

### Architecture boundaries, pending approval

1. Register one independently toggleable **Forever-only** SPF definition through EUI AddonSkins' existing loader/factory/catalog conventions. A future registration change belongs in a separate implementation PR, not this document. Do not register Retail merely because shared helpers support it.
2. Activation requires actual loaded/enabled target, supported UI contract and EUI public skin API; do not force-load missing optional addons or reimplement ForeverCore. One target toggle, no duplicate preference store.
3. Keep separate adapters for standalone windows, optional Services and any later approved owned section. Recognize owners by verified reference/template, not RGB/text/global enumeration. No UIParent-wide scan or global CreateFrame/FontObject/menu replacement.
4. Request/verify a read-only completed-UI/row-ready/owner-release contract upstream before implementing full lazy coverage. Do not modify upstream as part of this phase. Public routing ObserveStops/Subscribe are not substitutes: navigation state changes do not mean a UI subtree was built.
5. Apply static cosmetics once per verified owner/acquisition; idempotently update actual theme/opacity changes. Keep semantic colors and native text/data updates native. Do not use global font hooks.
6. Resolve accents/fonts/surfaces from existing EUI sources; use one calm background per owned panel. Preserve native opacity/mover/layout options. EUI theme refresh must not touch routing, query or profile settings.
7. Combat deferral must coalesce one eligible owner/theme refresh, recheck current ownership/toggle at execution and avoid protected action regions. No recurring timer, raw secret comparisons or retry storm.
8. On disable/foreign reuse, remove only added owned decoration and restore documented cosmetic changes without replaying stale user settings. If reliable reversible release cannot be established, leave that surface native.
9. Keep Questie/RXP/ATT/Dungeon Journal adapters independent. SPF presence must not alter their fonts, arrow choice, menu skin, visibility or SVs.

### Source-backed and hosted implementation tests

Use pinned source-shaped fixtures, preserving real completed build/release ordering. Upstream tests are useful evidence to model, not substitutes for our adapter tests. Relevant upstream coverage includes `journey_stops_ui_spec.lua`, `farming_ui_spec.lua`, `tracker_lifecycle_spec.lua`, `tracker_menu_spec.lua`, `services_panel_spec.lua`, `services_panel_direct_tab_spec.lua`, `service_filters_panel_spec.lua`, `nearby_gamepad_spec.lua`, `nearby_combat_spec.lua`, `map_combat_ui.lua`, `map_button_spec.lua`, `compass_spec.lua`, `arrow_spec.lua`, `api_map_pins_spec.lua`, `openmap_spec.lua`, `settings_layout_spec.lua`, `kaliels_tracker_spec.lua` and guide/bridge specs.

| Scenario | Required assertions |
| --- | --- |
| Missing/disabled target, broken/older core, both load orders | No force load, skin art, broad scans or recurring jobs; bounded initialization; dependency warning untouched |
| First lazy window via slash **and** map menu | Completed controls styled before first intended display; unchanged native title/dimensions/actions; no delayed flash workaround |
| Warm opens, tab/filter/query changes, same-count row replacement | Bounded current-row discovery; pooled/surplus/late rows correct; no repeated texture/font/geometry writes |
| Nearby missing/loading/failed QuestieDB, profession/vendor results | Native messages, item-quality colors, collapse/search/filter actions and dynamic item links preserved |
| Shared ownership transfer | Tooltip/menu release restores foreign reuse; no external-row/FontObject modifications; no raw map-child show/hide scripts |
| Native preferences / skin disable / reload | Positions, scale, compass background, route colors, tracker height, native layout and SV values unchanged |
| Combat queued theme change and UI rebuild | Coalesced deferred work; no action-attribute writes, secret arithmetic, protected API calls or stale owner repaint |
| Theme/accent/opacity stress | 2,000 alternations, hidden and late windows, explicit semantic recoloring; bounded tables, stable hook/object counts and no RGB-based ownership |
| Performance comparisons | Same fixture/runner, unskinned vs candidate; cold activation/first open separately, 1,000 warm reopens/row refreshes, large service pools, active/closed maps and journeys; >=5 trials, median CPU/temporary allocation/retained memory and writes/scans/objects/hooks reported distinctly |
| Package/client scope | Full EUI regression/package workflow, manifests/catalogs/Forever-only enablement; no imported upstream code/media, no Retail activation |

### Required later in-game validation

- Fresh login and /reload with SPF enabled/disabled, companion addons absent and late-loading, compatible standalone and embedded ForeverCore combinations.
- Active manual, multi-stop, farming, corpse, flight/boat/zeppelin/lift/tram/portal/hearth journeys; arrival, behind, warning, combat and protected cast prompts remain exactly native.
- Journey Stops/Farming first open from every entry point; actions, reorder/clear/capture, filtering, keyboard focus, escape, tooltips and native enabled/disabled states.
- Nearby Services search, item links, category/profession filters, loading/error/empty states, large catalogs, scrolling/recycled rows and direct side-tab opening.
- World map and minimap open/close, panning/zooming, floor/continent changes, masks/scales, OpenMap, companion duplicate suppression, pin tooltips and modifier clicks.
- **Gamepad and mouse separately:** map panel close, settings category navigation/search, UI reattachment and protected interaction target; enable taint/Lua error logging. Hosted tests cannot establish taint safety.
- Questie/QuestieDB; RXP native and Adventure Guide front ends; Guidelime; opt-in Dugi/Zygor; real TomTom and RestedXP-TomTom bridge; Mountbound companion; Tweaks trainer data; GatherMate2; Kaliel's menus; SkillUp/Legacy shared tracker; Dungeon Journal/NeedRoll and Leatrix/OpenMap combinations. Record exact external versions instead of treating all combinations as verified now.
- Existing EUI Questie/RXP/ATT/Dungeon Journal skins enabled/disabled independently; confirm SPF does not double-skin their UI.
- Theme/accent/opacity extremes, UI scale, long localized labels, hidden-to-shown controls; visuals reviewed in game.
- Repeated 1,000 open/close/alert/route transitions and long active/closed-window play; measure actual CPU/frame times, retained memory and hook/UI-object counts. Native pool high-water marks must be separated from skin leakage.

## G. Implementation recommendation and approval gate

The safe opportunity is **owned utility-window cosmetics**, not wholesale navigation restyling. Recommend approving Phase 1 boundaries in principle and resolving supported completed-frame discovery before coding. Defer Nearby Services and the shared tracker until explicit map/core-compatible ownership callbacks exist. Preserve arrows, compass/route markers and all third-party UI by default.

**Current blockers:** no documented external cosmetic/frame lifecycle API; anonymous map/cast/arrow references; private lazy openers reachable through multiple paths; shared core internals explicitly not a third-party contract. These prevent a maintainable claim of complete, first-frame, reversible coverage under the stated constraints. They do not justify private upvalue modifications, polling, global interception or a navigation-state-driven scanner.

No implementation begins until the owner approves the proposed scope and ownership boundaries. This audit does not claim live-client compatibility, visual acceptance, taint safety or negligible measured skin overhead. The requested documentation-only PR is the review artifact; no installable skin ZIP is appropriate at this stage.

## Documentation validation

The documentation branch's existing GitHub validation passed on initial audit commit `1fb7a65ff8f4b5f18d28f8db0f161e8eb340f43c`: [push run](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/46657442597), [PR run](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/46657459524). The package runner compiled/validated Lua, ran the registered regression suite and verified the unchanged v1.6.9 installation ZIP: **83 files, one addon folder, 50 deferred skin factories**. Optional Details native geometry/persistence source fixtures explicitly reported SKIP in this general workflow; they were not counted as passes or rerun as unrelated source jobs.

A Git tree comparison confirmed that only this audit document differs from main. Runtime files and their blob identities are unchanged. The CI package is validation of existing runtime, not a new Shortest Path skin/test build. This adds no Shortest Path tests or implementation; upstream test results and measured baselines above remain separately attributed.


## H. Follow-up: safe discovery investigation

### H1. Decision and reverified revision

**BLOCKED — do not implement Phase 1 against the current lifecycle.** This is a discovery/API blocker, not evidence that these ordinary utility windows cannot ever be styled.

Reverified for this follow-up:
- Upstream main remains `a2300c706c89fae738bc8df55d082d620bead465`; latest release remains v1.51.4. JourneyStops.lua, Farming.lua, Map.lua, Settings.lua, Core/API.lua, Core/Core.lua and docs/api.md were fetched again at that exact revision and match the original audit.
- ForeverCore v1.17.8 remains pinned to `9b00dd312003bd2cef967599e9f04bb7651a26af`; its public API documentation, TrackerSection and SettingsPage were checked again.
- PR #113 was open/draft at `0d5a2e70b3bfee34031a4ea17c406d658377efd2`; repository main remains `5648e521a89d4715128aaf7fa3c7427790203b5e`. This follow-up changes this document only.
- Upstream native UI specs were inspected directly at the pin: [tests/journey_stops_ui_spec.lua:1](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/tests/journey_stops_ui_spec.lua#L1) and [tests/farming_ui_spec.lua:1](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/tests/farming_ui_spec.lua#L1). They execute the actual UI modules with stateful native-template stubs; they are not client captures.

No actual UI-ready signal, external completed-window opener, row notification or read-only utility-window accessor was found. The two exact named globals identify owners after creation; they do not carry a ready flag or expose a completed-build contract.

### H2. Exact lifecycle and opening-path coverage

#### Journey Stops

`local function Build` and `ns.ShowJourneyStops` are in the private addon namespace, not `ShortestPathForever.API`. See [UI/JourneyStops.lua:501–687](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/JourneyStops.lua#L501-L687).

```mermaid
flowchart TD
    S["/path stops or /shortestpath stops"] --> O["private ns.ShowJourneyStops()"]
    M["World-map Map Filter: Journey stops"] --> O
    O --> E{"window already exists?"}
    E -- No --> B["Build(): acquire editor; create named root"]
    B --> G["Global root now exists; children are incomplete"]
    G --> C["Build labels, 10 action buttons, inset, scroll and content"]
    C --> R["Define private refresh and native event/show/hide scripts"]
    R --> H["Hide root; Build returns — static construction complete"]
    H --> V["window:Show()"]
    E -- Yes --> V
    V --> N["Native OnShow: register events, capture waypoint, Attach(refresh)"]
    N --> F["Private refresh: create/reuse and configure rows, then Show each"]
    F --> D["Opener returns; rows have completed this synchronous refresh"]
    A["API subscription / UI event / waypoint capture / explicit action / ordering completion"] --> F
    X["Native OnHide"] --> Y["Clear capture, unregister events, Detach and cancel ordering"]
```

Source ordering:
1. Root creation/global assignment occurs at :503–504, before help, controls and scrolling content (:524–554). A global-name lookup inside a reentrant creation callback cannot establish readiness.
2. Build installs `refresh` at :591, scripts at :651–679 and calls Hide at :680. It returns before the opener's explicit Show (:686).
3. Native OnShow attaches the editor callback and calls refresh (:677–678). **The static window is complete before this explicit Show, but row population is a separate later stage.**
4. Refresh chooses active/draft stops, grows `rows[i]` only when missing (:614–620), assigns text/highlight/enabled/click/tooltip state (:622–643), then calls row:Show (:644). Surplus rows are hidden; the content height changes afterward (:646–649).
5. Editor:Attach subscribes privately to the public navigation API and calls the same callback on later changes ([UI/JourneyStops.lua:378–395](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/JourneyStops.lua#L378-L395)). Existing button actions, event handling, waypoint capture and asynchronous ordering completion also call private refresh. Not every later row is created during a window OnShow.
6. Hide detaches the native subscription/events/capture. The root and row pool remain available for reuse. Cosmetic teardown must not call Detach or interfere with editor state.

Both production entry paths are verified: [UI/Settings.lua:917–931](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Settings.lua#L917-L931) invokes the private opener for the slash command; [UI/Map.lua:723–747](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Map.lua#L723-L747) builds the menu entry with a closure invoking the same private opener. No public opener wraps both.

#### Farming

`Build`, `Refresh` and `Paint` are local; `ns.OpenFarming` is private. See [UI/Farming.lua:176–324](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Farming.lua#L176-L324).

```mermaid
flowchart TD
    S["/path farm or /shortestpath farm"] --> O["private ns.OpenFarming()"]
    M["World-map Map Filter: Farming tour"] --> O
    O --> E{"window already exists?"}
    E -- No --> B["Build(): controller; named root"]
    B --> G["Global root now exists; children are incomplete"]
    G --> C["Build labels, 8 action buttons, inset, scroll and list"]
    C --> H["Install native scripts; Hide root; return"]
    H --> V["window:Show()"]
    E -- Yes --> V
    V --> N["Native OnShow calls Refresh()"]
    N --> R["Read current-zone nodes; deduplicate/sort choices"]
    R --> F["Create/reuse rows; configure label, checks and clicks; row:Show()"]
    F --> P["Hide surplus; set list height; Paint status/action states"]
    P --> T["Start existing 0.5-second Paint ticker"]
    A["Herbs / Mining / All / None click"] --> N
    X["OnHide"] --> Y["Cancel native ordering and Paint ticker"]
```

Source ordering:
1. Root global `ShortestPathForeverFarming` is created at :243, before most children and scripts. Build finishes with Hide (:316); explicit Show is in the private opener (:323).
2. OnShow runs Refresh synchronously and then starts the native Paint ticker (:312–315). **Paint is not a construction/completion notification.**
3. Refresh reads GatherMate.CurrentZone and produces choices (:176–189). It creates indexed CheckButton rows only when absent (:191–198), then assigns anchors, label, checked state and click script before Show (:200–214).
4. **Paint follows row Show**, at :224. Paint updates status and action/row enabled states; a proposed new-row notification must therefore distinguish fully initialized row identity from later native enabled-state presentation. An end-of-refresh publication of only newly completed rows would avoid promising that row:Show is the last native state write.
5. Herbs/Mining/All/None independently call Refresh (:259–274), potentially growing or reusing the pool without a new window Show. Reused slots change node identity/label/checked/script. The source does not recreate a row just because its node changes.
6. OnHide cancels the existing ordering/ticker, not the skin. Reopen reuses controller/root/row objects. Do not attach discovery to the native 0.5-second Paint loop or to route-ordering jobs.

**Rendering limit:** these diagrams describe Lua call order and explicitly bound scripts. They do not prove which pixels WoW displays on its first rendered frame or what inherited template internals do. No timers, extra Hide/Show calls or client-rendering claims are needed for the blocked conclusion.

### H3. Evaluation of current discovery strategies

| Strategy | First open / late rows / load order | Safety, overhead and maintenance | Verdict |
| --- | --- | --- | --- |
| Public SPF API callbacks (Subscribe/ObserveStops) | Navigation changes are not UI construction events; an empty utility window can open without a corresponding journey change. Farming filter refresh is not a route-change contract | Would add irrelevant discovery to route updates and still miss UI changes; no frame handles supplied | Reject as a discovery mechanism |
| Posthook a completed public utility-window opener | Would be excellent if one existed and every path used it. Current openers are private `ns` members and absent from exported API | Cannot obtain them without forbidden private access. Hooking public ForeverCore.Open observes map opening, not these utilities | Not currently available |
| Narrow SlashCmdList hook | A posthook after its native return can see completed window and initial rows for that slash invocation | Misses both map-menu entries; does not cover row growth while already open. Replacing/duplicating menu closures to fill gaps is not a supported observer | Insufficient; do not claim first-open coverage |
| ADDON_LOADED / PLAYER_LOGIN one-time root lookup | Can find an already-created root, but normal lazy windows are absent at both events. No addon lifecycle event occurs on each later window construction | Bounded lookup is cheap but not a construction signal. Repeated lifecycle guesses still miss the first late open and new rows | Safe best-effort lookup, insufficient for complete integration |
| Hook OnShow on exact named root once found | Native post-OnShow work can observe synchronous initial refresh for subsequent shows | Requires discovering the root first; cannot retroactively style first display. Later native refresh can grow rows without Show. No justification to add global creation interception | Partial fallback only, not a Phase 1 solution |
| Global frame-factory/template/SetScript hook, shared menu hook, UIParent scan, repeated name lookup or timer | Could observe broad activity but not a supported completed-owner boundary | Unnecessary global scope, taint/reentrancy/performance risks; explicitly outside constraints. Delay does not establish readiness | Reject |
| Upstream owner-scoped ready observer with late replay | Can cover both entry paths, static build, new rows, earlier/later registration and re-enable | No private state access, recurring discovery or navigation subscription; feature-versioned external contract | Recommended prerequisite |

A lookup performed at a known independent completed boundary can be useful **after** creation. The problem is not a claim that Lua normally runs these builders concurrently; it is the absence of an external completed boundary for every first-open and later-acquisition path. Neither an exact name nor hooking a later Show creates that missing signal.

Likewise, observing native Menu.ModifyMenu registration would expose shared descriptions rather than a stable utility-window lifecycle. Do not wrap localized menu labels/callbacks or alter shared menu initializers to manufacture an opener.

ForeverCore's public opener is verified in [Core/Core.lua:15–29](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Core.lua#L15-L29): it accepts the journey/numeric map selection and calls TryOpenWorldMap. Its internal TrackerSection/SettingsPage services do not construct either utility window and cannot supply their completion. Their third-party contract limitation remains unchanged.

### H4. Smallest upstream API proposal

This is a **proposed contract, not an available API or implementation**. Prefer one public, optional observer function (name negotiable), for example:

```text
ShortestPathForever.API.ObserveUtilityUI(listener) -> unsubscribe

listener("window-ready", "journey-stops" | "farming", root)
listener("row-ready",    "journey-stops" | "farming", root, row)
```

Required contract:
- Advertise the function through a documented API minor/member check. Stable surface IDs identify ownership without localized text/RGB inference. No controller, private namespace, route state or action closures are exposed.
- **Window-ready:** publish once after the complete static Build has installed native scripts and finished its final Hide, before the opener proceeds to explicit Show. The observer sees the finished root and can inspect only its owned static subtree. This must not force construction of an unopened window.
- **Row-ready:** publish once after a newly constructed row's full initialization/state binding has completed. For Journey Stops, a natural point is after the new row's scripts/state are assigned and before its first Show, or in one completed-refresh tail notification. For Farming, end-of-Refresh after Paint is the clearest completed-state boundary; retain a bounded new-row range rather than notifying on every subsequent Paint. No delayed dispatch is required.
- Existing row reuse in these two owners does not transfer ownership or recreate template cosmetics. Do **not** emit a cosmetic callback for every text, progress, selection, enabled-state or navigation update. If a future native path genuinely replaces/resets cosmetic regions, document a separate reacquisition/reset boundary and publish there; do not silently promise that construction-only notification handles arbitrary future resets.
- **Late registration:** synchronously replay already completed roots and their already-ready row pools, in root-before-row order. Do not build windows, Show/Hide them, run Refresh/Paint, query navigation or reset state to produce replay.
- Subscribe before replay so a callback-created later object cannot be missed; define reentrancy/deduplication behavior. An observer must not receive the same ready object twice from overlapping replay/publication. Callbacks do not alter native return values; isolate listener errors through the provider's existing error-reporting boundary.
- Return an idempotent unsubscribe function. After it returns, no further delivery to that listener, including pending replay, and release the listener reference. Do not persist subscribers or frames in SavedVariables. No additional polling, timer or OnUpdate.
- Expose ordinary utility UI only, without protected action handles or authority to mutate route/controllers. “Read-only” refers to observing the native lifecycle rather than replacing it; frame handles necessarily permit permitted cosmetics. Consumers must preserve scripts, geometry, actions, semantic content and ownership.
- Completion may occur during combat. Notification must not promise a protected mutation is allowed. Consumers defer eligible cosmetics; provider must not delay or mutate native behavior for a listener. No guarantee of fully skinned first frame during combat is appropriate.

This needs a small call site at each completed Build and at each new-row completion boundary, plus observer registration/replay/unsubscribe. It does **not** require making the private openers public, modifying ForeverCore's tracker/map internals, replacing constructors or publishing a general UI tree API.

A read-only accessor alone would allow a safe manual/current snapshot but would not notify future windows/rows. A callback without replay would fail when EUI loads or is enabled after construction. A public opener alone would cover initial population but miss later native row growth unless an additional lifecycle boundary exists.

### H5. Eventual consumer sequence and strict guards

This is design only; there is no skin implementation in this PR.

1. Existing EUI loader confirms Forever client, loaded/enabled SPF, enabled SPF skin toggle and available supported EUI skin API. Wait on existing target/API addon lifecycle only; do not force-load optional UI. Require the documented observer member and supported major/feature version.
2. Register exactly one observer when dependencies are ready, with replay. If an old SPF version lacks the member, remain inactive with one bounded diagnostic. Do not install a polling fallback or progressively broader hooks.
3. For window-ready, validate stable ID and supplied current root, allowed/nonforbidden methods and ownership. Do not infer completion from global existence. Inspect the completed owned subtree once; exclude borrowed/secure regions and retain native geometry/scripts.
4. For row-ready, inspect that supplied owned row only after the provider's completed boundary. Use native ownership/state and templates; no RGB/text ownership inference, whole-window rescan or extra current-row arrays. Initial decoration must survive subsequent SetText/SetChecked/SetEnabled/LockHighlight calls without continuous enforcement.
5. Cache cosmetics idempotently per live native object. Theme changes may update known eligible owned regions once for changed EUI values; no route, API state subscription, Paint hook or native Refresh invocation. Preserve semantic and native user colors.
6. In combat, coalesce eligible pending owners/rows and latest theme generation. Recheck toggle/current ownership at recovery; never mutate protected actions or secret geometry. A first combat open may remain native until safe.
7. Disable unsubscribes, invalidates pending work and removes/restores only the adapter's own cosmetics on known owners. Restore no stale user settings; native frame pools remain native-owned. Re-enable subscribes once and relies on replay, rather than storing a secondary preferences/window system.
8. Reload naturally reconstructs everything through native SavedVariables/initialization and fresh observer subscription. Observe nothing when target/skin is absent or disabled. Runtime version/source changes require fixture review, not merely recognition of a named global.

### H6. Verification performed, performance limits and required regressions

**Performed in this follow-up:** 21 lexical/source-order assertions over the exact re-fetched production source passed. They verify the constructor/open order, initial row binding order, private later refresh, row reuse/hide, all four Farming filter refresh callbacks, both slash/menu calls, absence of public aliases for either opener, map-only ForeverCore opener and absence of ready-event dispatch in both UI modules. This is static source verification, not Lua/client execution. The narrow negative checks support the larger manual source/API review; absence of one event-name pattern alone is not proof of no API.

The checks establish concrete counterexamples to current discovery proposals:
- At login neither window need exist; a later map-menu invocation creates/shows it with no ADDON_LOADED/PLAYER_LOGIN or public UI-ready callback. A one-shot startup lookup plus slash-only hook cannot observe that path.
- After discovery, a shown Journey Stops window can add stops through native capture/subscription/action refresh; Farming can add rows by changing resource choices. A window OnShow observer alone cannot guarantee discovery of those new rows.
- Root-name creation precedes static completion in both builders. Styling in a hypothetical broad CreateFrame posthook would be too early, even aside from its forbidden scope.

**Existing upstream execution evidence:** at the exact pin, [CI check job 142588782852](https://github.com/cjber/shortest-path-forever/actions/runs/46632025266/job/142588782852) reports `journey_stops_ui_spec: 116 checks passed` and `farming_ui_spec: passed`. Source assertions cover native window/template dimensions, immediate new stop row, reopen host/row reuse, hidden events, combat action states; Farming covers choice pooling, 23-choice scroll growth, selection reuse, ticker cancellation and combat/ordering cancellation. These are upstream hosted tests already run by upstream, not newly executed here; they do not test an unimplemented observer, skin or WoW rendering. Their reported 0.0-second summaries are not meaningful timing measurements.

**Measured skin overhead:** unavailable, because this PR contains no adapter or observer implementation. There is no honest before/after CPU, allocation or retained-memory number for this proposal. Section E's existing upstream cold/navigation/compass measurements remain attributed upstream evidence, not discovery benchmarks. No runtime was changed for profiling.

**Source-derived workload bounds, not measurements:** two lazy roots; Journey Stops has ten explicit action buttons and Farming eight, plus native template controls; row pool sizes vary. A proposed construction-only observer delivers at most one window-ready per constructed root and one row-ready per new row per listener, plus one explicit replay on subscription. With two windows and N completed rows, replay visits at most 2 + N existing objects once; normal reopen of existing objects, repeated Paint, travel/navigation/route updates and closed-window idle need **zero discovery notifications/scans** unless new UI is actually constructed. An actual future cosmetic reset would add its explicitly documented reset notifications. Do not duplicate native row pools just to implement replay.

Before calling Phase 1 GO, add and execute the following against the **actual supported observer implementation**, using the real UI builders/openers and stateful client fixtures:
- First-ever Journey Stops and Farming opening via slash and map menu, with EUI before SPF and SPF before EUI; verify notification order after static construction and row initialization, and native actions/returns unchanged.
- Replay for built-hidden and shown windows; no replay for half-built/unopened roots; root-before-row ordering, no forced construction and no duplicate callback during reentrant registration.
- New rows while already shown, row reuse with changed stop/node, pool growth/shrink, hidden rows, same-count replacement and explicit native cosmetic reset if supported. Verify no per-Paint/progress/selection discovery.
- Disable before/inside notification/replay, repeated unsubscribe, re-enable, listener error, missing/older API and supported feature-version checks. Verify callback references are released and native behavior continues.
- Combat-first-open, deferred theme work, disable before combat recovery, forbidden/secret values and unchanged secure actions. Confirm no false first-frame styling guarantee in combat.
- Theme/accent changes before build, while hidden and after row reuse; 2,000 alternations; semantic text/icon colors, scripts, dimensions, scroll state and saved preferences unchanged.
- At least five matched hosted trials for registration/replay/cold first open, 1,000 warm reopens, 1,000 native row refreshes and long Paint/navigation loops; report medians, temporary allocations vs retained memory, root/row visits, cosmetic writes, hook/subscriber count and native UI-object count. Warm paths should add zero recurring discovery work.
- Full EUI regression/package CI and source-version fixtures; later live Forever testing for first rendered frame, taint, combat, keyboard/tooltips, disabled skin, all opening paths and long-session resource stability.

This follow-up does not add a test runner or workflow to the repository: the approved scope is documentation-only. The ordinary repository CI still validates regressions and packaging for the unchanged runtime.

### H7. Draft upstream feature request — not submitted

**Suggested title:** Expose optional completed utility-window and new-row observer for cosmetic integrations

> EUI AddonSkins would like to offer optional cosmetics for Shortest Path Forever's Journey Stops and Farming windows, without touching navigation, geometry, native actions or settings.
>
> At v1.51.4 / a2300c706c89fae738bc8df55d082d620bead465, both windows are built lazily by private namespace functions and can open from slash commands or the world-map filter menu. Their named roots exist before construction finishes. Rows are also created later by private refresh functions, including while a window is already shown. We cannot cover those paths safely with a public completed-function hook or addon lifecycle event.
>
> Would you consider a small, optional public observer that delivers a stable window ID and root after static construction, and the same owner plus a row after a new row has completed initialization? Late subscribers would need a replay of already-ready roots/rows and an idempotent unsubscribe. No automatic window creation, navigation subscriptions, polling, timers or ordinary per-Paint/progress callbacks are needed.
>
> JourneyStops.lua Build completion and new-row completion in refresh, and Farming.lua Build completion plus the completed-refresh/new-row boundary, appear suitable. We would preserve scripts, dimensions, state, semantic colors and all native navigation and UI behavior; combat-sensitive cosmetics would defer in the consumer.
>
> We prefer observational notifications with ignored return values over exposing private controllers/upvalues, replacing constructors or modifying shared map/ForeverCore infrastructure. This is a request for discussion, not a proposed dependency or change to Shortest Path's routing behavior.

The wording above is prepared for owner review only. **No upstream issue, comment, pull request or message has been submitted.** Phase 1 remains BLOCKED until a supported complete discovery contract is available and validated, then separately approved for implementation.


## I. Unified discovery reassessment

### I1. Outcome and verified baseline

**BLOCKED for dependable automatic multi-component initialization.** This result follows a new review of the target and EUI AddonSkins loader, not merely the earlier findings. No component receives full lifecycle coverage through the examined shared mechanisms. A deliberately manual, static-only snapshot is a less invasive possible alternative, with substantial limitations; it is **not approved or implemented** and must not be presented as complete automatic support.

Verified source remains upstream v1.51.4 / main `a2300c706c89fae738bc8df55d082d620bead465`, ForeverCore v1.17.8 / `9b00dd312003bd2cef967599e9f04bb7651a26af`, and EUI AddonSkins main `5648e521a89d4715128aaf7fa3c7427790203b5e`. PR #113 was reverified at `df816068a129123b9e9eeb534968b9f1cb071893`. The relevant constructors, entry points, Core, public API and TOC were fetched again; they match the audited source.

Only this document changes. No runtime, TOC, settings, SavedVariables, existing skin, workflow or upstream files are changed. No upstream issue or message is submitted.

### I2. What the shared loader does—and does not—provide

| Existing mechanism | Verified behavior | Consequence for unified discovery |
| --- | --- | --- |
| [EUIAddonSkins/Loader.lua:91](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Loader.lua#L91) LoadSkin | Gates the factory on the collection/skin toggle, target enable/load state, EUI skin API and combat. Loading is one-shot after successful factory execution | Good activation gate; not a provider UI-ready event. A loaded target may still have no lazy windows |
| [EUIAddonSkins/Core.lua:16](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Core.lua#L16) TryModules | Checks available modules and marks each attempted before install; called by registration and addon/login/combat lifecycle | Can install one adapter, but does not notify that later children or roots were created |
| Core event dispatcher :69 | ADDON_LOADED, PLAYER_LOGIN and PLAYER_REGEN_ENABLED cause registration/load attempts | Those events establish addon/API availability, not ordering after every target UI callback. Arbitrary later addon loads are not evidence of utility-window completion |
| Core command :102 | Explicit `/euiskins refresh` invokes active enabled modules' refresh callbacks | A potential shared, user-requested snapshot entry point; no automatic first-show guarantee and no existing SPF adapter |
| [EUIAddonSkins/Scoped.lua:164](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Scoped.lua#L164) Apply | Looks up declared roots, then binds root/control hooks and scans eligible owned subtrees | Hooks only exist after a root was found. Generic root enumeration cannot observe an absent root's future birth |
| Scoped event frame :32 and look refresh :230 | Refreshes on addon/login/world-entry, eligible combat recovery and EUI look changes | Reusing defaults indiscriminately would cause repeated event-based discovery, not a proven finite constructor observer |
| [EUIAddonSkins/Widgets.lua:101](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Widgets.lua#L101) H.Queue | Coalesces callbacks into an existing C_Timer.After(0) batch | Prevents duplicate same-batch work; does not provide missing lifecycle information. “Next callback turn” is not “all future lazy UI has been built” |
| [Core/Core.lua:267](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Core.lua#L267) ns.Init | Private startup queue; target ADDON_LOADED populates native stores, attaches core and starts queued modules | It is not publicly subscribable, and Journey Stops/Farming/Compass may be created long after it drains |
| Public SPF API / ForeverCore APIKit | Routing/state subscriptions; map opener; registered-addon information; logical map-marker records | No owned-frame registry or completed-build callback. MapMarkers yields coordinates/kind/addon, not UI frame handles |
| ForeverCore tracker/tab/settings modules | Shared services build and attach suite UI; explicitly internal third-party contract | Do not hook these private services as a surrogate universal skin initializer |

A coalescing queue or one-shot callback can run after the **current** synchronous call stack returns. That does not prove a future private builder ran, nor that another provider's queued attachment, asynchronous row population or pooled rebuild completed. No added timer is proposed here.

### I3. Construction and visibility reassessment

**Compass:** [UI/Compass.lua:395](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Compass.lua#L395) creates the named root before Backdrop, Mover/MoverHint, 24 ticks, four cardinal labels, Center, Goal/Stop/Next/Bend and Distance/Time. It installs scripts and hides only at the end. Private RefreshCompass then shows it and calls Update(0). First creation is reachable through settings/move mode, heading-mode world entry ([Core/Core.lua:653](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/Core/Core.lua#L653)), guide changes and arrival/bearing changes ([UI/Arrow.lua:835](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Arrow.lua#L835), :942, :976). No single public completed utility opener covers these paths. Once complete, regions are stable; native rotation/edge fade, arrival tint, behind dimming, scale/position/background and existing 0.1-second polling must remain native. No discovery should be attached to them.

**Journey Stops and Farming:** section H's source order and diagrams remain valid. Slash and map-menu entry points call private openers. Native refresh grows indexed rows later without necessarily showing the window again. A root hook after first discovery cannot catch its own first construction and does not, by itself, observe later row growth.

**Nearby Services:** [UI/ServicesPanel.lua:832](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/ServicesPanel.lua#L832) creates the named panel, then body/search/list, then registers its shared tab, fits tab artwork and installs OnReady behavior. EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", Attach) is a real one-time bootstrap path, **not an external completed-panel callback**. The private tab `shown` callback starts/stops ranking. Dynamic rows can arrive later. The source deliberately avoids map-child OnShow/OnHide scripts because of gamepad taint; a generic scoped adapter would undo that boundary.

**Map Services button:** [UI/MapButton.lua:167](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/MapButton.lua#L167) builds an anonymous button during private ns.Init and stores it in private ns.nearbyMapButton. Named map hosts, API marker records and addon readiness do not provide this button's identity. Finding it by scanning map children, texture or tooltip text is excluded.

**Journey Tracker:** [UI/Tracker.lua:685](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Tracker.lua#L685) creates a named section through ForeverCore. [TrackerSection.Create](https://github.com/cjber/forever-core/blob/9b00dd312003bd2cef967599e9f04bb7651a26af/UI/TrackerSection.lua#L46) returns the root before core's later world-event/After(0) host attachment. Thus finding the section does not establish completed shared-host layout or ready pooled lines. The whole host, grip, protected attachment and other sections remain outside cosmetic ownership.

**Navigation arrow:** [UI/Arrow.lua:555](https://github.com/cjber/shortest-path-forever/blob/a2300c706c89fae738bc8df55d082d620bead465/UI/Arrow.lua#L555) creates an anonymous root; its cast prompt is also anonymous and its secure action separate. Public owner/visibility APIs do not expose cosmetic frame handles. Route observations are not an approved discovery loop.

**Readiness is not a name or script-presence check.** Source-order assertions show when the target installs its scripts; they do not make `GetScript("OnShow") ~= nil` a reliable external marker. A template or another addon may supply a script, and we cannot identify the target's private closure through that test. Likewise, visibility, a child count, an expected RGB, or the existence of Time is not a documented complete-root contract. Source-pinned structural validation can reject incomplete/unexpected shapes; it must not be advertised as a universal completion notification.

### I4. Shared-strategy decision matrix

| Strategy | First-show coverage | Late creation | Dynamic children | Taint risk | Runtime overhead | Maintenance risk / verdict |
| --- | --- | --- | --- | --- | --- | --- |
| Single activation snapshot after target/API load | Only roots already complete; no universal ordering guarantee | Misses roots built after snapshot | Misses later rows | Low for reads; mutation still owner/protection dependent | Fixed exact-name lookups once | Useful availability snapshot, not sufficient automatic support |
| Finite ADDON_LOADED/login/first-world-entry bootstrap | May cover some startup objects; relative provider handler/queue completion not guaranteed for all | Can always miss construction after final accepted event | Misses later rows | Low if read-only; unsafe if event is treated as permission to style shared UI | Bounded only when accepted events are consumed/unregistered | Incomplete, no GO for requested lifecycle |
| Wait for all named roots, then stop | Depends on those windows ever being opened | Cannot bound wait when optional UI is never constructed | Still misses later row pools | No lifecycle safety proof | Keeps checking indefinitely or needs a timeout that misses late roots | Reject |
| Recheck on every addon/world/combat/theme/gameplay event | Accidental coverage, not provider completion | Event may occur after first display or never at relevant time | Depends on unrelated events | Race/shared-host issues remain | Event-driven polling; no finite completion proof | Reject as automatic discovery |
| EUI RegisterScopedSkin defaults | Works after a found root; show hook cannot observe absent root | Depends on later unrelated refresh | May discover through later scans, not guaranteed provider completion | Inappropriate map show/hide hooks/scans; compass root hooks could feed render-related work | Repeated eligible-event/visible subtree work | Not an acceptable blanket SPF adapter |
| Posthook one completed public SPF opener | No such all-component opener exists | No cover for independent builders | No row-acquisition contract | Would be preferable if genuinely public, stable and post-build | Potentially minimal | Unavailable; private ns access is not a substitute |
| Public navigation Subscribe/ObserveStops | Not a UI-ready signal; heading/move/filter paths independent | Some journey-caused construction only | UI refresh/order differs from navigation state | Unnecessary cross-lifecycle coupling | Additional navigation-update work | Reject |
| Exact-root OnShow observation | Cannot bind until root exists; misses its first creation | Misses first show when discovered later | No new Show required for later rows | Unsafe for map descendants; must not own native scripts | Per-show work/hook state; does not solve root birth | Partial only after independent reliable discovery |
| Generic native frame/factory/template or shared menu hook | Broad observation is not completed-owner notification | Can observe unrelated activity | Often before initialization | Unacceptable scope/taint risk | Broad interception | Reject under constraints |
| Explicit user-requested, static-only snapshot | No automatic first-show promise | Can inspect a window the user has already opened/completed | Deliberately excludes new/recycled rows | Lower for exact ordinary owned roots; map/tracker remain excluded | One request, fixed root list; no self-retry | Possible reduced-scope alternative, not approved; needs its own readiness/ownership validation |
| Supported provider UI-ready/replay contract | Could cover all independently built owners if defined accordingly | Yes | Only owners with row-ready/acquisition contract | Still requires protected/shared-map scoping | Construction/replay only, not movement work | Not present. No upstream contact is a recommended next action in this task |

**Finite-discovery counterexample:** let T be the final observation in any finite bootstrap strategy. Compass can remain off, and utility windows unopened, through T. The player can enable compass or open either window from its map-menu entry after T. Those private constructors publish no new addon/UI-ready event. The strategy therefore misses that first appearance. Keeping it registered for arbitrary future events changes it into recurring discovery; a timeout merely moves T. Even “stop when all roots were seen” may never terminate because those optional components need never be created.

A finite number of possible frames or a maximum stop count does not bound when the player constructs them. Positive caches reduce repeated work on known objects but provide no signal for unknown future roots or rows.

### I5. Coverage by component

“Partial” below means what can be inspected or considered under explicitly reduced scope; it is not approval to apply cosmetics or a claim that first-show requirements are met.

| Component | Accessible reference | First appearance / long-delayed construction | Existing before activation / repeated show | Dynamic children | Shared-mechanism eligibility |
| --- | --- | --- | --- | --- | --- |
| Compass | Exact named root; public fields for native static regions | No universal completion signal across settings, move mode, world entry and journeys | A deliberate later snapshot can validate existing static regions; native show/hide stays untouched | No late row pool at inspected revision | **Partial candidate:** existing completed static text/readability only, if reduced manual scope approved; automatic complete lifecycle unsupported |
| Journey Stops | Exact named root; anonymous local controls/rows | Both private opening paths can occur after final bootstrap | Existing static root can be inspected; native events/visibility untouched | Rows grow/rebind from private refresh | **Partial candidate:** completed static shell/control chrome only; no automatic first-show or row coverage |
| Farming | Exact named root; anonymous local controls/choices | Both private opening paths can occur after final bootstrap | Existing static root can be inspected | Private filter refresh grows/reuses choices, native Paint changes state | **Partial candidate:** completed static shell/control chrome only; choices excluded without completed acquisition |
| Nearby Services | Named ServicesPanel/ServicesTab on QuestMapFrame | Known native bootstrap but no external complete-content signal | Exact references permit read-only inspection; shared-host taint rules persist | Query/ranking/QuestieDB completion creates/reuses rows | **Partial discovery only; exclude styling** from reduced option pending separate map-safe lifecycle/protection validation |
| Map Services button | Anonymous; private namespace field | No public completed reference | No reliable exact external handle | Owned icon/highlight/press regions | **Unsupported** without forbidden scan/private access |
| Journey Tracker | Named SPF section, but shared core attachment/lines | Root can precede delayed host attachment | Root presence is not shared layout readiness | Pooled blocks/lines and header updates | **Partial discovery only; exclude styling** from reduced option because shared/protected/core ownership is unresolved |
| Navigation arrow | Anonymous; no public cosmetic getter | Private refresh/creation paths | Public visibility APIs do not identify frame | Dynamic readouts/arrival/prompt states, separate secure action | **Unsupported**; no navigation subscription or private access fallback |

No row, map child, tracker or secure action becomes a cosmetic target merely because a reference can be read. All seven components remain unsupported for the **complete automatic** shared mechanism requested.

### I6. Conservative alternative without upstream cooperation

The least invasive option, if the owner deliberately accepts missing automatic coverage, is one **explicit “open the desired UI, then request refresh” snapshot**. Existing /euiskins refresh could be an entry point for a future target adapter; no new recurring listener or command is necessary. It is not a current SPF feature, and no such adapter is implemented here.

Proposed boundary for separate approval:
1. One fixed list of three named ordinary roots: Compass, Journey Stops and Farming. No global, UIParent or map scan. Missing/disabled target or toggle returns before lookups.
2. The user's explicit completed-opening workflow supplies the intended boundary. Guard target/client/source support and validate each current object's allowed/nonforbidden/nonprotected state and expected owned structure. If readiness/ownership cannot be justified, skip it. A native script-presence check alone is not sufficient. No implicit retry.
3. Compass: at most static, nonsemantic text readability, preserving face-size/layout compatibility, cardinal/indicator semantics and all native alpha. Do not repaint ticks/center, native marker art, backdrop opacity, mover or navigation labels per update.
4. Journey Stops/Farming: at most completed static owned surfaces/control chrome. Do not scan or skin their evolving row pools under this reduced contract. No native refresh, controller action or constructor is invoked to obtain UI.
5. Theme callbacks repaint **already-known** eligible cosmetic owners only; they are not another discovery source. No visibility hooks, navigation subscriptions, native Paint hooks or automatic layout writes.
6. State is bounded to current owners, not historical frame/color/event lists. Disabling cancels pending work and restores only owned cosmetics; never restore stale user preferences.
7. An explicit request during combat may be declined with a clear reason, or coalesced into one cancellable recovery request consumed at PLAYER_REGEN_ENABLED. No unbounded retries. Any deferred request must recheck toggle/current owner before doing work.
8. No attempt to style Nearby Services, shared tracker, Map Services button, arrow, protected actions or other addons.

Trade-offs: native first display; user refresh required for later windows; no row skin coverage; repeat source review if native static reset paths change; no claim of immediate full UI consistency after every native redraw. If those limitations are unacceptable, the safest option is **no integration and retain native SPF appearance/settings**.

This intentionally partial workflow is a proposal, not a workaround silently enabled to evade the first-show requirement. It requires separate scope approval and successful readiness/ownership/client tests before any runtime implementation. It does not justify PARTIAL GO for the original automatic objective.

### I7. Source checks, bounded trace validation and limits

**13 static checks passed** over re-fetched production source and current EUI helpers:
- Static constructor/region ordering for Compass, Journey Stops and Farming.
- Private row-growth/filter paths and both slash/map entry points.
- Absence of public utility/compass getters in the inspected API.
- Anonymous/private Map Services button identity and explicit no-show/hide policy for ServicesPanel.
- EUI one-shot module installation, root-before-show-hook order, repeated scoped event behavior, and the fact that H.Queue is a generic coalescer rather than an SPF completion signal.

**30 source-ordered model assertions passed** in an isolated cloud analysis model. It models only three roots, an explicit snapshot, known static owners, theme generations and a single coalesced combat request. Event ordering is based on the verified constructors/entry paths above. Its “ready” flag is an **oracle representing genuinely completed construction**, not a readiness detector available in WoW. Positive model results therefore do not establish that current client objects can be automatically recognized or styled safely. These were not executions of upstream Lua or a real EUI adapter.

| Modeled scenario | Result / limitation |
| --- | --- |
| EUI before provider/roots | Bootstrap sees no roots; later native construction causes no discovery automatically |
| Roots completed before activation | Explicit snapshot initializes modeled existing static owners once |
| Journey/Farming first open through slash and map menu | Both can be missed after bootstrap; deliberate later snapshot works only in the model's completed state |
| Immediate vs late Compass | Immediate available root can be observed; late birth does not schedule skin work |
| Named root before completion | Model skips it; completing the build alone supplies no observer event |
| Late/recycled rows, 1,000 changes | No discovery work under static-only policy; **rows intentionally remain unstyled** |
| 1,000 reopen cycles | No new discovery or static reinitialization in the observer-free model |
| 2,000 theme alternations | Only known modeled owners change; root-lookup count stays fixed; same generation is a no-op |
| Missing target / disabled toggle | Zero modeled named-root reads |
| Combat requests / disable before recovery | One coalesced pending flag/listener, no mutation in combat; disable cancels pending model work |
| Re-enable and repeated explicit requests | Known set bounded; request reads are explicit, not scheduled retries |

The model's 1,000 explicit requests after initial discovery produce **3,003 root lookups and one static initialization** for a single already-completed root. This is an operation count of the proposed fixed-list model, **not measured addon CPU time, actual font/texture writes or WoW memory usage**. It excludes any future readiness validation/one-time owned-region work. There is no self-scheduled discovery, movement callback, recurring timer or added UI object in that model. It cannot prove a native implementation would have identical allocations or taint behavior.

**No new runtime benchmark is claimed:** there is no skin implementation. Existing pinned upstream compass results (10,000 moving frames, reported 0.000 KB allocation, no extra regions/text/atlas writes) remain useful native reference evidence, not measurements of a discovery strategy. No live FPS, retained-memory delta, CPU median or secret-value safety claim is possible here.

The ordinary EUI regression/package workflow is run for the documentation commit. It verifies the unchanged runtime, not an unimplemented SPF adapter. The prior pinned upstream UI test results remain independently attributed; no provider tests or workflows were modified.

### I8. Required tests before any reduced-scope implementation

If the owner elects to approve a manual/static-only alternative, its own implementation PR must first cover:
- Actual target constructors/templates at the supported pin, not a simulated ready flag; incomplete, unexpected and foreign-collision objects must be skipped without private access.
- Manual request after a genuinely completed opening, with both load orders and both slash/map entry paths; late root creation remains native until a new explicit request. No hidden first-show claim.
- Native template scripts and downstream cosmetic resets; source-aware ownership, no assumptions that script presence alone proves readiness, no comparison of private closures.
- Dynamic/new/recycled rows intentionally untouched, including same-count replacement; static treatment must not leak into list content or semantic labels.
- Repeated show/hide, destination/arrival/behind states, movement, rotation and native opacity/scale/move behavior: no added discovery/write/geometry work.
- Disable/absence, re-enable, multiple requests, theme changes while hidden and before creation; 2,000 theme alternations; pending-combat cancellation.
- Map/tracker/anonymous arrow/button exclusions enforced, including protected/forbidden/secret-value cases and no shared FontObject mutations.
- Matched >=5-trial cold/explicit-refresh/theme benchmarks plus 1,000 reopen/native-row updates; counts for root reads, cosmetic writes, native objects, hooks, temporary allocations and retained references.
- Full regression/package CI plus live WoW Forever verification of first visible native appearance, manual skin transition, combat/taint, native actions/settings, UI scaling and long-session resources.

### I9. Recommended next action

Keep the automatic unified integration **BLOCKED**. Do not add a mix of fallback events that recreates polling, widen hooks, or use navigation notifications to force discovery.

For owner review, choose between:
- Preserve native SPF UI and end implementation planning under the existing complete-coverage requirement; or
- Separately authorize the explicitly manual, static-only reduced scope in I6, with its missing first-show/dynamic-row coverage and additional validation needs.

No upstream cooperation or contact is requested as the automatic next step. No fallback or skin is implemented. Await scope approval.
