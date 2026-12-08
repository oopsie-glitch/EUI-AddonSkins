# Native AddonSkins settings

## Scope and compatibility

Baseline: main `5648e521a89d4715128aaf7fa3c7427790203b5e` (v1.6.9).
Official EllesmereUI source: `3760057b3f3642df7827c0f821b9b097617cbc1a`,
[Plugin API](https://github.com/EllesmereGaming/EllesmereUI/blob/3760057b3f3642df7827c0f821b9b097617cbc1a/PLUGINS_API.md).

The same EUI core TOC declares Retail and Forever and loads EllesmereUI_Panel.lua,
which supplies Plugin API v7 on both. This establishes source compatibility,
not that every installed EUI build has the API. Feature checks retain the
existing settings canvas/legacy access on older builds. No options addon is
force-loaded. Registration is once per session, delayed only by missing API or
combat and retried on relevant addon/login/combat-recovery events.
No EUI private fields, sidebar hooks, skin registration changes or profile APIs
are used. Plugin preferences remain in EUIAddonSkinsDB, not EUI profiles.

## Inventory and mapping

| Existing setting/access | Native location | Storage/default and behavior |
| --- | --- | --- |
| /euiskins on/off | Setup: Enable AddonSkins | Existing disabled flag, enabled unless explicitly disabled; reload required |
| Individual skin toggles (54 registrations / 51 addons) | Remain in Blizzard Skins+ > Window Skins > Third-Party Addons | Existing EUI Skin API toggles, unchanged |
| /euiskins diagnostics | Setup: Loader diagnostics | Same on-demand report; no stored preferences |
| /euiskins refresh/list | Existing commands retained | Same runtime refresh/status behavior |
| Details menus, legacy meters, Tiny Threat | Meters and Alerts: Details! | Same details.menus/meter/tiny; defaults On/Off/Off (legacy tiny fallback follows meter) |
| Details settings icon, /euidetails | Opens native Meters and Alerts when active | Original legacy page available as fallback |
| AllTheThings opacity | Meters and Alerts: AllTheThings | Same allTheThings.opacity, existing adapter default; native ATT settings entry retained |
| RareScanner background opacity | Meters and Alerts: RareScanner | Same rareScanner.backgroundOpacity and adapter default |
| RestedXP style/opacity/arrow/reset | Guides and Tools: RestedXP | Same restedXP.style/opacity and rxp.arrow; reset keeps arrow |
| Spy style/opacity/reset | Guides and Tools: Spy | Same spy.style/opacity; reset keeps native Spy preferences |
| RestedXP/Spy appearance commands and menus | Open native page when available | Original AceConfig dialogs remain fallback; direct menu setters unchanged |
| KiwiFarm soft/flat, font, opacity source/custom value, menu opacity, accent/reset | Guides and Tools: KiwiFarm | Same kiwiFarm keys/defaults; custom opacity disabled while following native source |
| DBM small/big enabled, layout, category/accent progress, opacity, border | DBM: Small Bars / Big Bars | Same dbm.small*/huge* defaults and setters |
| DBM mechanic glyphs, scale, accent/custom icon RGB | DBM: Mechanic Icons | Same dbm.hugeGlyphs/hugeIconScale/hugeIconAccent/hugeIconR/G/B |
| DBM range/radar/info background opacity | DBM: Frames | Same dbm.rangeOpacity/radarOpacity/infoOpacity |
| DBM preview/reset | DBM: Preview and Reset | Existing preview action and complete skin-default reset; no native DBM profile changes |
| DBM Skin Options button | Native DBM page when available | Original side panel and DBM timer-layout selectors retained for compatibility |
| Canvas addon search / remembered selection | Compatibility canvas retained | Existing settingsUI.lastAddonID; native EUI manages its own navigation/search |
| Native Details Addonskins EUI selection | Remains exclusively inside Details | Not selected or migrated by this plugin |
| Native addon settings (mail, inventory, meters, etc.) | Remain in their addons | Never copied into AddonSkins or changed by viewing options |

The original seven configurable addon groups and the three SPF appearance providers appear only when their target and skin
are active. Missing, disabled, failed and unloaded targets have no controls.
An empty page explains eligibility. Unsupported Forever choices are not offered
on Retail; an existing saved choice remains readable and is not rewritten.

## Complete v1.6.9 coverage audit

Audited release tag `v1.6.9`, annotated tag object
`d2894c6c1c604f71c973273160b5004784045ec5`, resolves to
`5648e521a89d4715128aaf7fa3c7427790203b5e`.
All **61 runtime Lua files**, all TOCs, the loader catalog, generic menu helpers,
the original six providers, all addon-specific settings/menus, DBM's two
configuration interfaces and slash commands were reviewed.

The independent inventory contains **35 persistent preference fields**, represented
by **34 native value controls** (KiwiFarm's source is derived; DBM RGB is one
picker), plus **7 action/access controls**. That is **41 plugin controls** in
the existing categorized layout. The **50 per-skin toggles** remain under
Blizzard Skins+, intentionally separate. No configurable addon family was missing
from PR #112; this audit found two behavior/availability differences instead.

### Corrections from the coverage audit

- Removed the plugin's extra same-value rejection. Original setters can
  intentionally materialize an inherited default as an explicit override
  (for example RXP style/opacity or ATT/Spy opacity; Setup also matches an
  explicit /euiskins on by saving disabled=false). Merely opening, searching
  or refreshing still never invokes a setter. Existing setter-level no-op
  guards and EUI's changed-snap drag behavior remain authoritative.
- DBM preview now follows the actual native DemoMode capability, matching the
  original panel's disabled state instead of exposing an enabled no-op button.

### One-to-one value mapping

All storage paths below are relative to `EUIAddonSkinsDB`. Defaults describe a
fresh profile; saved valid values take precedence. Existing validation and
historical compatibility remain in the original setters/readers.

| Addon / page | Native control key | Original storage | Original default | Original access and preserved semantics |
| --- | --- | --- | --- | --- |
| Collection / Setup | `disabled` | `disabled` | Enabled (disabled unset/false) | /euiskins on/off; /fcskin alias. Reload required; does not change individual skin toggles |
| Details / Meters and Alerts | `menus` | `details.menus` | On for a fresh profile | Shared settings; settings-icon quick menu. Reload notice retained |
| Details / Meters and Alerts | `meter` | `details.meter` | Off | Shared settings; settings-icon quick menu. Legacy meter styling; native Details skin selection is separate |
| Details / Meters and Alerts | `tiny` | `details.tiny` | Off fresh; absent historical key follows meter | Shared settings; settings-icon quick menu. Independent Tiny Threat control; preserve historical inheritance |
| AllTheThings / Meters and Alerts | `opacity` | `allTheThings.opacity` | 65% | ATT Settings > EUI AddonSkins. 0–100%, step 1; background only |
| RareScanner / Meters and Alerts | `opacity` | `rareScanner.backgroundOpacity` | 80% | RareScanner Display injected Background opacity. 0–100%, step 1; alert/navigation surfaces |
| RXPGuides / Guides and Tools | `style` | `restedXP.style` | Automatic | Guide menu Style choices. Automatic/Standard/Forever; Forever only selectable on supported client |
| RXPGuides / Guides and Tools | `opacity` | `restedXP.opacity` | Unset: Forever 75%; Standard uses EUI panel alpha (92% fallback) | Guide menu > opacity; AceConfig dialog. 0–100%, step 1; selecting the current inherited value explicitly saves it |
| RXPGuides / Guides and Tools | `arrow` | `rxp.arrow` | On | Original shared settings page. Independent of guide appearance/reset |
| KiwiFarm / Guides and Tools | `backgroundStyle` | `kiwiFarm.backgroundStyle` | Soft centre highlight | Appearance > AddonSkins > Background style. Soft/flat; no native statistics layout changes |
| KiwiFarm / Guides and Tools | `useEUIFont` | `kiwiFarm.useEUIFont` | On | Appearance > AddonSkins > Use EUI font for statistics. False restores native statistics font/outline |
| KiwiFarm / Guides and Tools | `opacitySource` | Derived; no additional storage | Custom (existing default is numeric 90%) | Background opacity > Use KiwiFarm opacity. Derived view of backgroundOpacity: native string or numeric; switching to Custom uses existing 90% default; no separate key |
| KiwiFarm / Guides and Tools | `backgroundOpacity` | `kiwiFarm.backgroundOpacity` | 90% | Generated Background opacity menu: 0,10,…,100%. Native UI offers 0–100% step 1; disabled while source is Native; same key stores native sentinel |
| KiwiFarm / Guides and Tools | `menuOpacity` | `kiwiFarm.menuOpacity` | 95% | Generated Menu background opacity: 0,10,…,100%, plus 95%. Native slider covers all original choices and intermediate percentages |
| KiwiFarm / Guides and Tools | `accent` | `kiwiFarm.accent` | Off | Appearance > AddonSkins > Show accent line. Still respects global EUI accent visibility |
| Spy / Guides and Tools | `style` | `spy.style` | Automatic | Spy right-click menu /euispy AceConfig. Forever selection requires supported client and border APIs; saved unsupported value is retained |
| Spy / Guides and Tools | `opacity` | `spy.opacity` | 75% | Spy right-click menu /euispy AceConfig. 0–100% step 1; affects Forever decoration, not native bar textures/fading |
| DBM / DBM | `smallEnabled` | `dbm.smallEnabled` | true | DBM Skin Options > Small Bars: Style bars. Always editable when eligible |
| DBM / DBM | `smallLayout` | `dbm.smallLayout` | strip | DBM Skin Options > Small Bars: Layout. Enabled while smallEnabled; strip/fill |
| DBM / DBM | `smallColour` | `dbm.smallColour` | category | DBM Skin Options > Small Bars: Progress colour. Enabled while smallEnabled; category/accent |
| DBM / DBM | `smallOpacity` | `dbm.smallOpacity` | 0.65 | DBM Skin Options > Small Bars: Background opacity. Enabled while smallEnabled; 0–1 step .01 (same as old 0–100%) |
| DBM / DBM | `smallBorder` | `dbm.smallBorder` | true | DBM Skin Options > Small Bars: Accent border. Enabled while smallEnabled; global accent visibility retained |
| DBM / DBM | `hugeEnabled` | `dbm.hugeEnabled` | true | DBM Skin Options > Big Bars: Style bars. Always editable when eligible |
| DBM / DBM | `hugeLayout` | `dbm.hugeLayout` | fill | DBM Skin Options > Big Bars: Layout. Enabled while hugeEnabled; strip/fill |
| DBM / DBM | `hugeColour` | `dbm.hugeColour` | category | DBM Skin Options > Big Bars: Progress colour. Enabled while hugeEnabled; category/accent |
| DBM / DBM | `hugeOpacity` | `dbm.hugeOpacity` | 0.65 | DBM Skin Options > Big Bars: Background opacity. Enabled while hugeEnabled; 0–1 step .01 |
| DBM / DBM | `hugeBorder` | `dbm.hugeBorder` | true | DBM Skin Options > Big Bars: Accent border. Enabled while hugeEnabled; global accent visibility retained |
| DBM / DBM | `hugeGlyphs` | `dbm.hugeGlyphs` | true | DBM Skin Options > Mechanic Icons: Use custom mechanic icons. Enabled while hugeEnabled |
| DBM / DBM | `hugeIconScale` | `dbm.hugeIconScale` | 1.0 | DBM Skin Options > Mechanic Icons: Mechanic icon scale. Enabled while hugeEnabled; .5–2.5 step .05 (old 50–250% step 5) |
| DBM / DBM | `hugeIconAccent` | `dbm.hugeIconAccent` | true | DBM Skin Options > Mechanic Icons: Use accent colour. Enabled while hugeEnabled and hugeGlyphs |
| DBM / DBM | `hugeIconColour` | `dbm.hugeIconR`, `dbm.hugeIconG`, `dbm.hugeIconB` | 1,1,1 | DBM Skin Options > Mechanic Icons: Custom icon colour. Three existing RGB channels; enabled for hugeEnabled + hugeGlyphs + accent off |
| DBM / DBM | `rangeOpacity` | `dbm.rangeOpacity` | 0.85 | DBM Skin Options > Frames: Text range background. 0–1 step .01, equivalent to original percentage slider |
| DBM / DBM | `radarOpacity` | `dbm.radarOpacity` | 0.85 | DBM Skin Options > Frames: Radar background. 0–1 step .01 |
| DBM / DBM | `infoOpacity` | `dbm.infoOpacity` | 0.85 | DBM Skin Options > Frames: Info background. 0–1 step .01 |

### Actions and resets

| Addon / page | Action | Exact scope |
| --- | --- | --- |
| RXPGuides / Guides and Tools | `reset` | Delete restedXP; preserve rxp.arrow and native RestedXP options |
| KiwiFarm / Guides and Tools | `reset` | Delete kiwiFarm; preserve native KiwiFarm preferences |
| Spy / Guides and Tools | `reset` | Delete spy; preserve native Spy preferences |
| DBM / DBM | `reset` | Restore all 19 DBM skin fields, not just selected section; preserve native DBM profile |
| DBM / DBM | `preview` | Native DemoMode/CollapseForPreview action; unavailable if DemoMode is absent or during combat |
| Collection / Setup | `diagnostics` | Existing on-demand LoaderDiagnostics, no settings |
| Collection / Setup | `fallback` | Existing Blizzard settings canvas, no preference migration |

### All individual skin toggles (intentionally retained in Blizzard Skins+)

Each entry below is one original toggle, with its existing EUI Skin API name.
The path for every row is **Blizzard Skins+ > Window Skins > Third-Party Addons**.
Installed/enabled target gating and current-character overrides remain unchanged.
The plugin does not create another switch or storage key for these entries.

| Skin ID | Existing EUI registration | Target addon folders |
| --- | --- | --- |
| `AddonMrgl` | EUI AddonSkins - Addon Manargl | `AddonMrgl` |
| `AllTheThings` | EUI AddonSkins - AllTheThings | `AllTheThings` |
| `Altoholic` | EUI AddonSkins - Altoholic | `Altoholic` |
| `AngrierWorldQuests` | EUI AddonSkins - Angrier World Quests | `AngrierWorldQuests` |
| `Atlas` | EUI AddonSkins - Atlas | `Atlas` |
| `AtlasLootContinued` | EUI AddonSkins - AtlasLootClassic Continued | `AtlasLootContinued` |
| `Attune` | EUI AddonSkins - Attune | `Attune` |
| `Auctionator` | EUI AddonSkins - Auctionator | `Auctionator` |
| `BtWQuests` | EUI AddonSkins - BtWQuests | `BtWQuests` |
| `BugSack` | EUI AddonSkins - BugSack | `BugSack` |
| `CheapUpgrades` | EUI AddonSkins - Cheap Upgrades | `CheapUpgrades` |
| `CraftSim` | EUI AddonSkins - CraftSim | `CraftSim` |
| `DBM` | EUI AddonSkins - Deadly Boss Mods | `DBM-Core`, `DBM-GUI` |
| `DecorVendor` | EUI AddonSkins - Decor Vendor | `DecorVendor` |
| `Details` | EUI AddonSkins - Details! | `Details` |
| `ForeverCompanion` | EUI AddonSkins - Forever Companion | `ForeverCompanion` |
| `ForeverDungeonJournal` | EUI AddonSkins - Forever Dungeon Journal | `ForeverDungeonJournal` |
| `Gargul` | EUI AddonSkins - Gargul | `Gargul` |
| `GTFO` | EUI AddonSkins - GTFO | `GTFO` |
| `GuildRosterManager` | EUI AddonSkins - Guild Roster Manager | `Guild_Roster_Manager` |
| `Guildy` | EUI AddonSkins - Guildy | `Guildy` |
| `HandyNotes` | EUI AddonSkins - HandyNotes | `HandyNotes` |
| `HekiLight` | EUI AddonSkins - HekiLight | `HekiLight` |
| `HomeBound` | EUI AddonSkins - Home Bound | `HomeBound` |
| `HuntersFieldGuide` | EUI AddonSkins - Hunter's Field Guide | `HuntersFieldGuide` |
| `ItemRack` | EUI AddonSkins - ItemRack | `ItemRack`, `ItemRackOptions` |
| `ItemTree` | EUI AddonSkins - ItemTree | `ItemTree` |
| `KiwiFarm` | EUI AddonSkins - KiwiFarm | `KiwiFarm` |
| `LFGForever` | EUI AddonSkins - LFG Forever | `LFGForever` |
| `LiteMount` | EUI AddonSkins - LiteMount | `LiteMount` |
| `Myslot` | EUI AddonSkins - Myslot | `Myslot` |
| `NovaInstanceTracker` | EUI AddonSkins - Nova Instance Tracker | `NovaInstanceTracker` |
| `OneForAll` | EUI AddonSkins - OneForAll | `OneForAll` |
| `PallyPower` | EUI AddonSkins - PallyPower | `PallyPower` |
| `Pawn` | EUI AddonSkins - Pawn | `Pawn` |
| `PostyForever` | EUI AddonSkins - Posty Forever | `Posty_Forever` |
| `PremadeGroupsFilter` | EUI AddonSkins - Premade Groups Filter | `PremadeGroupsFilter` |
| `QuestCompletist` | EUI AddonSkins - Quest Completist | `QuestCompletist` |
| `Questie` | EUI AddonSkins - Questie | `Questie` |
| `RareScanner` | EUI AddonSkins - RareScanner | `RareScanner` |
| `RCLootCouncil` | EUI AddonSkins - RCLootCouncil | `RCLootCouncil` |
| `RXPGuides` | EUI AddonSkins - RestedXP Guides | `RXPGuides` |
| `Scrap` | EUI AddonSkins - Scrap | `Scrap`, `Scrap_Merchant`, `Scrap_Config` |
| `Simulationcraft` | EUI AddonSkins - SimulationCraft | `Simulationcraft` |
| `Spy` | EUI AddonSkins - Spy | `Spy` |
| `TalentLoadoutManager` | EUI AddonSkins - Talent Loadout Manager | `TalentLoadoutManager` |
| `ThreatClassic2` | EUI AddonSkins - ThreatClassic2 | `ThreatClassic2` |
| `TwitchEmotes` | EUI AddonSkins - TwitchEmotes | `TwitchEmotes` |
| `WhatsTraining` | EUI AddonSkins - What's Training? | `WhatsTraining` |
| `WorldQuestsList` | EUI AddonSkins - World Quests List | `WorldQuestsList` |

### Existing access, intentional exclusions and differences

- **All 50 skin toggles:** unchanged Core.Register -> EUI.RegisterSkin ->
  Blizzard Skins+ > Window Skins > Third-Party Addons. The existing catalog
  controls supported targets and enable state. Not copied into plugin storage.
- **Commands:** `/euiskins` and `/fcskin` aliases retain status/list, on/off,
  refresh and diagnostics. `/euiskins settings` is the new native entry.
  `/euidetails`, `/euispy`, Details' quick-menu settings link and RXP/Spy
  opacity links open the corresponding native category when supported.
  `/euidetailsnative` remains a read-only registration diagnostic, intentionally
  not a second Details skin selector. Diagnostics/refresh/status are actions,
  not persistent settings; refresh/list remain commands.
- **Fallbacks:** the old searchable canvas and its original shared legacy page
  remain. ATT's injected slider, RareScanner's AceConfig opacity row, KiwiFarm's
  generated menu, RXP/Spy direct menu setters and DBM's original timer-layout
  selectors remain. The RXP/Spy dialogs and DBM side panel remain compatibility
  fallbacks when native plugin access is unavailable.
- **Dynamic controls:** KiwiFarm's generated percentages (including 95% menu
  opacity) are covered by the same native sliders, not extra settings.
  No original choice is lost. KiwiFarm opacity source is an existing virtual
  provider control; it does not create an opacitySource SavedVariables key.
- **Eligibility:** only active skin adapters for enabled, loaded targets expose
  settings. A load-on-demand target must load normally first; nothing is
  force-loaded to show its settings. Empty category tabs retain an explanatory
  notice because EUI registration is a snapshot. This is intentional.
- **Client/API conditions:** unsupported Forever style choices remain saved and
  readable, but cannot be newly chosen in the native UI on Retail/unsupported
  EUI. Spy's older menu can still save that ineffective choice; the runtime
  falls back to Standard exactly as before. DBM custom colour uses the native
  EUI picker; the old side-panel picker retains its native API availability
  checks. Combat blocks plugin writes and actions.
- **Native addon preferences are excluded:** Details title/timer/bar/button/profile
  options and native Addonskins EUI selection; DBM positions/sizes, encounter
  warnings and DBM profiles; KiwiFarm statistics layout/native opacity; Spy
  class/KOS/status settings; RXP guide behavior; ATT completion/data filters;
  RareScanner detection/sorting/filtering/alerts/maps/loot options. They belong
  to their addons even when AddonSkins styles their controls.
- **EUI's own theme/accent/font/skin-opacity preferences** remain EUI settings.
  AddonSkins-specific overrides listed above are the only ones duplicated as
  controls, sharing the same underlying keys.
- **Internal state is not a user setting:** Details restoration backups,
  DBM iconScaleVersion normalization/session panel drag state, fallback
  settingsUI.lastAddonID, menu pools, frame positions managed by native addons
  and caches. No new controls or migrations are created for these.

### Exhaustive verification

`tests/settings_coverage.lua` is invoked from all seven actual skin fixtures.
It compares each native control with its original provider operation, including
explicit same-value selections, min/max/toggle/enum values, RGB, dependencies,
resets, saved-profile reuse and settings-module reinitialization. Live
restoration state is reset between paired paths; native addon fixtures retain
their existing functionality assertions. Every metadata key is checked against
an independently enumerated expected list, so an absent control fails.

`scripts/check_settings_coverage.py` checks the inventory against the published
runtime tree and performs negative tests for both confirmed defects. Existing
search, Retail/Forever API shapes, combat, disabled/late targets, fallback,
performance and packaging suites remain in place. These are hosted/source-shaped
checks, not actual WoW logout/login, pixel rendering or taint validation.

## Lifecycle and ownership

SettingsUI's appearance callbacks now resolve their own adapter ID rather than
the currently selected fallback-canvas addon. Both frontends reuse the exact
same providers and setters. DBM exposes a narrow settings adapter around its
existing ChangeSetting/preview/reset paths; timer rendering is unchanged.

All native rows use EllesmereUI.Widgets (full-width DualRow, SectionHeader).
Their disabled predicates and write guards recheck target eligibility/combat.
Availability changes invalidate only this plugin's option cache. Value changes
use EUI's fast refresh; style/reset changes rebuild the active page for status
text. Other EUI modules are never refreshed. EUI itself defers hidden-page
refreshes. Cached page restoration rereads current preferences.

Search uses EUI's existing widget indexing and hidden prebuild. Builders create
no custom UI, listeners, hooks or timers and do not call setters. Registration
does not materialize defaults. One plugin event frame handles initialization
and deferred invalidation; its ADDON_LOADED subscription is removed after
successful registration. No per-frame or gameplay hooks are added.

## Validation and live review

The dedicated Actions job downloads pinned upstream code, executes the actual
RegisterPlugin/OpenPlugin implementation with a minimal panel host, and uses
the actual hidden-search SectionHeader/DualRow builders. Other rendering and
client APIs are simulated. Source code is not bundled into the addon ZIP.

Automated coverage includes modern/legacy addon APIs, Retail/Forever flags,
absent/disabled/late targets, callback ownership with no canvas selection,
fresh/saved preferences, native write-through, conditional controls, resets,
color/preview, registration load order, combat deferral, search prebuild,
repeated events and existing fallback regressions. Hosted CPU/memory numbers
are not FPS, native UI resource costs or proof of taint safety.

In-game review:
1. Open EllesmereUI, find AddonSkins; navigate all four option pages.
2. Search before visiting a page; select a result and edit the expected control.
3. Compare saved choices with old menus; change each option, reopen and reload.
4. Check Details defaults, KiwiFarm dependencies, RXP/Spy Forever availability,
   DBM preview/color/reset and disabled/missing targets.
5. Verify Blizzard Skins+ toggles, fallback access, theme changes and combat
   recovery on Retail and Forever. Confirm no skin appearance changes.

## v1.6.10 combined SPF integration

The v1.6.9 inventory above remains the published-baseline audit. The complete
combined inventory is [settings-inventory.json](settings-inventory.json):
**40 persistent preference fields, 39 value controls and 9 actions/access controls**.
There are **54 skin registrations for 51 distinct third-party addons**. SPF's
four existing registrations cover five modules; these are not five new addons.

Native location: **EllesmereUI → AddonSkins → Addon Options → Shortest Path Forever**.
The approved categorized layout, fallback canvas and all previous providers remain.

| Module | Existing provider / storage | Default and native presentation |
| --- | --- | --- |
| Nearby Services | No independent appearance preference | Read-only coverage note; approved look and existing Blizzard Skins+ toggle |
| Journey Tracker | `ShortestPathForeverTracker`; `shortestPathTracker.enabled`, `shortestPathTracker.opacity` | On; **0%** EUI background; slider disabled when module appearance is off |
| Compass | `ShortestPathForeverCompass`; `shortestPathCompass.enabled`, `shortestPathCompass.opacity` | On; **0%** EUI background; independent dependency |
| Journey Stops | `ShortestPathForeverUtilities`; `shortestPathUtilities.opacity` | Shared utility background **100%**; existing Open Journey Stops action |
| Farming Tour | Same utility provider and same existing opacity key | Same control, not a duplicate setting; existing Open Farming action |

All opacity values use 0–100%, step 1. Saved valid values take priority over
inherited defaults. Reading/searching never initializes preferences. Existing
module appearance switches retain their original semantics and storage; they
are not duplicates of EUI Skin API activation toggles.

No SPF reset handler exists, so none is invented. Restoring its defaults means
setting the existing controls to the values above. Original RXP, KiwiFarm, Spy
and DBM resets remain unchanged. No SPF native SavedVariables are read, copied,
synchronized or written by these controls.

The integrated code binds each SPF provider to its own adapter ID, replacing
the obsolete helper calling convention left by an otherwise clean merge.
Utility actions bind the same explicit ID. Callbacks cached on another page
therefore cannot write another module's opacity.

The updated native fixture covers both API/client shapes, missing/disabled
adapters, initial 0/0/100 values, 0/25/75/100 edits, original module switches,
cross-page cached callbacks, combat, persistence and search prebuild. Additional
source-backed bridge tests attach the frontend to actual activated SPF adapter
getters/setters. Existing full fallback navigation tests remain mandatory.
These checks simulate reload/relogin persistence; real client logout/login and
native taint verification remain in-game checks.
