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
| Individual skin toggles (50 integrations) | Remain in Blizzard Skins+ > Window Skins > Third-Party Addons | Existing EUI Skin API toggles, unchanged |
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

The seven configurable addon groups appear only when their target and skin
are active. Missing, disabled, failed and unloaded targets have no controls.
An empty page explains eligibility. Unsupported Forever choices are not offered
on Retail; an existing saved choice remains readable and is not rewritten.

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
1. Open EllesmereUI, find AddonSkins; navigate all three option pages.
2. Search before visiting a page; select a result and edit the expected control.
3. Compare saved choices with old menus; change each option, reopen and reload.
4. Check Details defaults, KiwiFarm dependencies, RXP/Spy Forever availability,
   DBM preview/color/reset and disabled/missing targets.
5. Verify Blizzard Skins+ toggles, fallback access, theme changes and combat
   recovery on Retail and Forever. Confirm no skin appearance changes.
