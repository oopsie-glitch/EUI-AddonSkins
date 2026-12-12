# Changelog

## 1.7.1

### Shared rendering compatibility

- Improved compatibility with newer EllesmereUI button decorations.
- Prevented verified decorative frames from being treated as filled content panels, fixing black overlays caused by that classification issue.
- Preserved legitimate panel backgrounds, native child controls and existing addon-specific safeguards.

### BugSack

- Fixed navigation overlap involving the page counter and search field.
- Preserved the native position of BugSack's relocated Send bugs action.
- Added matching EUI styling to Send bugs and its recipient dialog, input and buttons.

### Compatibility and known limitations

- Existing Retail and Forever support, settings and approved addon appearances are preserved.
- This corrects a specific decoration-classification issue; it does not claim to resolve every possible dark rectangle.
- BugSack's dialog remains native if its ownership, focus API or protected state cannot be validated safely.
- Previously documented LFG copper-border flash and Shortest Path lazy-discovery limitations remain unchanged.
- Hosted regression and performance tests do not certify live-client FPS or taint safety.

Thanks to the original addon authors and contributors, including **goldenpipes**.

## 1.7.0

### New integration

- Added WoW Forever support for Shortest Path Forever: Nearby Services, Journey Tracker, Compass, Journey Stops and Farming Tour. These are five modules within one addon; the direction arrow remains native.
- Journey Tracker and Compass have independent EUI background-opacity controls, both defaulting to 0%. Native Shortest Path settings remain independent.

### Native EllesmereUI settings

- Added an integrated AddonSkins settings section with native controls and settings search.
- Preserved existing preferences, defaults and compatibility menus. Individual skin activation toggles remain under Blizzard Skins+ → Window Skins → Third-Party Addons.

### Improvements and fixes

- Refined RareScanner Explorer, owned filter menus, alert controls, notification icons and world-map search while preserving native colors and alert behavior.
- Preserved Posty Forever's native text and mail-processing colors. Updated Quick Attach item slots with clean square borders and visible icons, without dark overlays.
- Fixed opaque decoration overlays on AtlasLoot Classic dropdowns and footer controls. Forever Bronze and Atlas Nav remain native.
- Expanded LFG Forever 2.12.0 Filters and Raid Manager styling, including correct initial checkbox indicators and preserved raid-assignment graphics and interactions.

### Compatibility and known limitations

- Supports Retail and WoW Forever where the target addon supports that client.
- LFG dropdown fields may briefly show their native copper border.
- Some first Farming Tour openings may require `/euiskins refresh`; the compass may briefly appear native during lazy initialization.
- RareScanner's previously reported startup rectangle is currently not reproducible and is not claimed fixed.
- The current ForeverCore version creates native notification frames on Journey Stops reopening, equally with and without this skin. The integration does not add to that object growth.

Thanks to the original addon authors and contributors, including **goldenpipes**.

## 1.6.9 — Posty Forever and compatibility improvements

- Added Posty Forever styling for batch mail controls, Black Book and filter menus, Quick Attach, Quick Recipients, forwarding and copy windows.
- Reduced repeated Posty menu styling and unnecessary recipient updates while hidden, preserving native mail actions and settings.
- Restricted AtlasLoot Continued styling to its displayed Classic UI. Forever Bronze and Atlas Nav remain native.
- Refined AtlasLoot Classic backgrounds, lists, dropdowns, footer controls and scrollbars while preserving native layout and item colors.
- Improved Auctionator tab artwork isolation and first-open styling without overriding native tab sizing or third-party tab positions.
- Fixed unsafe secret-boolean checks in DBM aura-icon styling.

## 1.6.8 — New skins and native Details! customization

- Added Hunter's Field Guide styling for the Forever journal and Classic controls.
- Added ItemTree styling, including profession panels, boss loot and information panels.
- Added LFG Forever styling for Filters, Whispers and Player ratings.
- Added Cheap Upgrades styling for Upgrades, Alts, controls and options.

- Added the optional **Addonskins EUI** skin to **Details! → Options → Skins → Skin Selection**. Native customization and profile settings persist after reload. Toolbar artwork is self-contained and retains native sizing.
- Clarified **Legacy Details! Styling**. New installations default to legacy meter styling Off, Tiny Threat Off and menus/options On; existing saved preferences are preserved.
- Fixed Auctionator tabs overlapping third-party Auction House tabs, including Cheap Upgrades. Native tab order and click targets are preserved even with Cheap Upgrades styling disabled.
- Guarded shared font refreshes against zero, invalid and secret font heights without assigning arbitrary replacement sizes.

**Special thanks to [goldenpipes](https://github.com/goldenpipes) for contributing the original Hunter's Field Guide and ItemTree skins.**

Known limitation: Hunter's Field Guide retains its existing theme-refresh implementation. Repeated theme changes can accumulate accent-color history; the experimental optimization is not included.

## 1.6.7 — Addon Manargl and Guildy

- **Addon Manargl:** Added an EUI Standard skin with a compact rectangular scale grip and scoped styling for Filter, Profiles and character menus.
- **Guildy (WoW Forever):** Added an EUI skin for the guild window and Bank view, with guild colours, native banner artwork, and first-open tab styling. Thanks to **goldenpipes** for the original contribution.

## 1.6.6 — Spy, Addon Settings and DungeonJournal

- Spy now has compact EUI Standard and Forever styling for Normal and Inverted layouts, with Automatic style selection, background opacity and Reset Appearance. Forever defaults to 75% opacity. Spy keeps its own bar textures, class colours, tooltips and actions.
- Options > AddOns > EUI AddonSkins now has a searchable sidebar for active configurable addons and direct style dropdowns. The panel shows saved and effective styles, exposes supported opacity and font preferences, and shares settings with native quick menus. Legacy options remain available.
- RestedXP V1/V2 keep their released appearance and default opacity. The centralized controls expose style, opacity and the navigation arrow. Appearance Reset leaves the arrow setting intact.
- Forever Dungeon Journal's Share button keeps its native green and grey states and hover highlight with an EUI edge.

## 1.6.5 — RestedXP Forever V1/V2

- Added the approved Forever design for RestedXP V1 and V2, including guide and Current Step windows, Active Targets/Items, menus, controls and copper navigation artwork.
- Improved theme switching, pooled controls and V1/V2 window ownership while preserving native guide actions, quest/status colours and Standard styling.
- Forever backgrounds now default to 75% opacity. Saved overrides, including 0% and 100%, persist; Reset restores the selected look's default.
- Reduced repeated V1 step styling, V2 row/resize work and duplicate V2 theme refreshes, with regression coverage for combat deferral and restoration.
- RestedXP V1/V2 in-game acceptance is maintainer-approved. Performance figures remain host-Lua measurements; live frame timing, taint and long-session memory are unmeasured.

## 1.6.4 — Auctionator Settings Hotfix

- Keep Auctionator Settings checkbox and radio artwork from intercepting mouse input, and preserve native edit-box bounds.
- Automated regression and packaging checks passed. Live Settings interaction verification is limited.

## 1.6.3 — OneForAll

- Added an EllesmereUI skin for OneForAll on WoW Forever, including Armory, Gear Planner, Settings and Quality of Life. Equipped items retain their rarity colours.

## 1.6.2 — Atlas and Auctionator Improvements

- Added an Atlas skin for Retail and Forever, including map windows, selectors, search controls and settings while preserving map artwork and meaningful colours.
- Atlas: refined backgrounds, restored the round globe, added selector accent bars and full-field dropdown clicks, and reduced redundant styling during reopening and map updates.
- Auctionator: improved item-quality borders and selling-item frames, fixed clipped empty-slot artwork, and removed redundant inventory-slot backgrounds.

## 1.6.1 — Skin Fixes and Polish

- RareScanner: fixed an error when Explorer lists initialize late; styled dropdowns, filters, checkboxes, Rescan and confirmation controls.
- RareScanner: alert backgrounds now default to 80% opacity with a saved slider under Display; refined side-navigation artwork.
- BtWQuests: improved background contrast, styled information popouts on first display and matched the quest pulse to the selected accent.
- BtWQuests: refined square checkboxes, top navigation spacing and arrow alignment; made the full character selector clickable.
- Home Bound: fixed timer callback errors after achievements and quest turn-ins caused by the skin's UI refresh hook.

## 1.6.0 — Expanded Addon Support

### New skins

- AllTheThings
- Angrier World Quests
- CraftSim
- Decor Vendor
- Guild Roster Manager
- HandyNotes
- HekiLight
- Home Bound (including Blueprints)
- LiteMount
- Nova Instance Tracker
- Pawn
- Premade Groups Filter
- Quest Completist
- RareScanner
- RCLootCouncil
- Scrap
- SimulationCraft
- Talent Loadout Manager
- World Quests List

### Improvements and fixes

- Auctionator: replaced oversized settings checkboxes and yellow ticks with compact accent-coloured square indicators, preserving click areas and settings.
- DBM: safer restoration of shared options fonts.
- Added scoped refreshes and control reuse for the new integrations to reduce repeated styling work.
- AllTheThings: adjustable window opacity and support for its auction-house panel.
- Nova Instance Tracker: flat backgrounds at 80% opacity, compact controls and local styling for newly created log rows.

## 1.5.2 — Skin and Options Improvements

- RestedXP: added a navigation-arrow skin toggle, clearer options buttons and themed confirmation dialogs with native fonts preserved.
- KiwiFarm: improved reused dropdown menus and hover feedback; added Appearance > AddonSkins controls for background opacity, style and the accent line.
- Myslot: refined the main window, addon options, checkboxes and buttons while preserving import/export controls.
- GTFO: refined checkboxes, sliders and settings controls, with reduced repeated styling work.
- Altoholic: refined options checkboxes, achievement panels and controls; reduced unnecessary tab refresh work.
- Details: added a brighter options background and refined controls; fixed tab flicker and delayed font styling.
- Forever Dungeon Journal: improved browsing, boss and quest backgrounds, Loot Filter and Favourites; fixed quest text colours and tabs reverting after clicks.
- Forever Companion: improved row contrast, backgrounds, checkboxes, dropdowns and talent borders; reduced repeated font updates and overlapping scans.

## 1.5.1 — RestedXP and Gargul Improvements

- Refined RestedXP guide headers, backgrounds and Active Targets/Items windows; fixed clipped titles and matched auxiliary-window opacity.
- Updated RestedXP options controls and fixed dark button labels after state changes and preview/page rebuilds.
- Added an accent-coloured navigation arrow with sharper artwork, a thin black outline and smoother edges when rotated.
- Reduced redundant RestedXP guide scans, options refreshes and font updates.
- Improved Gargul settings performance with page-local refreshes.
- Refined Gargul's roll organizer, MS/OS/PASS window and accepted-roll notification.
- Fixed Gargul dropdown arrow click areas, input alignment, overlapping controls and oversized slider grips.

## 1.5.0 — DBM Skin and Performance Improvements

- Redesigned DBM timer bars with separate Small and Big Bar styling, clearer progress, countdowns and mechanic icons.
- Added Skin Options for bar layouts, colours, borders, mechanic icons and background opacity.
- Refined the DBM interface, range/radar and info frames, including menus, accent headings and draggable backgrounds.
- Reduced unnecessary work when switching DBM options pages and updating timers.
- Preserved DBM positioning, movement locks, category colours and encounter warnings.

## 1.4.2 — Auctionator and Performance Improvements

- Themed Auctionator’s crafting and enchanting price controls, Search buttons and quantity-search popup.
- Reduced unnecessary skin refresh work for hidden addon windows.

## 1.4.1 — Auctionator and Performance Improvements

- Themed Auctionator’s crafting and enchanting price controls, Search buttons and quantity-search popup.
- Reduced unnecessary skin refresh work for hidden addon windows.

## 1.4.0 — BtWQuests, ItemRack and Other Skin Improvements

### BtWQuests — New Skin
- Added Retail support for BtWQuests, including category cards, quest trees, search, dropdowns and options menus.
- Styled navigation, scrollbars and controls to match EllesmereUI.
- Preserved quest status colours, completion indicators and expansion artwork.

### ItemRack
- Updated settings, saved-set menus, equipment selectors and quick-access menus with softer EUI styling.
- Added square item icons with rarity-coloured borders.
- Improved sliders, checkboxes, dropdowns and input alignment.
- Added accent colours to tab labels and quick-access menu controls.
- Removed repeated input refreshes that could disrupt set editing and reduce performance.

### Auctionator
- Improved integration with the EUI auction-house background, tabs and result tables.
- Updated scrollbars, search controls, shopping-list buttons and pooled item rows.
- Corrected quantity, price and duration alignment in the Selling tab while preserving currency icons.

### Altoholic
- Improved summary tables, category navigation, options controls and scrollbars.
- Corrected missing equipment artwork and added square borders that follow item quality.
- Restored bottom-tab backgrounds and improved accent styling.
- Updated the Agenda calendar with dark day cells, subtle dividers, EUI navigation arrows and an accent outline for today.
- Aligned calendar filters and reduced unnecessary processing of hidden tabs and panels.

## 1.3.0 — PallyPower and Skin Loader Optimization

- Added PallyPower styling for Blessing Assignments, options, menus and buff controls, with clearer columns and softer controls. Kept the original lock button.
- Fixed Altoholic scrollbar styling and thumb size, hidden unused realm-row cells, and preserved category styling after tab changes.
- Cleaned up BugSack's header, portrait, navigation and footer. Removed its top accent bar.
- Show EUI skin toggles only for installed, enabled targets. Defer skin activation until the target loads while keeping one addon folder and existing settings.
- Reduced repeated refresh work in DBM, Details, Gargul and ThreatClassic2. Kept PallyPower checkbox updates local to avoid full-window scans.
- Added `/euiskins diagnostics` for copyable loader status.

## 1.2.0 — Details! and ThreatClassic2

- Added Details! meter, options, breakdown/report window and pop-out menu skins.
- Added independent Details meter, Tiny Threat and menus/options controls, accessible from the meter settings pop-out or `/euidetails`.
- Added ThreatClassic2 meter, context menu and options skins while preserving native threat values, colours and layout.
- Fixed header anchor cycles, restoration for missing Details windows, and raid-plugin menu switching/refreshes.
- Fixed ThreatClassic2 menu reuse and font resets after Lock/Test Mode changes.

## 1.1.1 — Styling improvements

- Softer window, panel and control styling, with darker outlines and clearer background contrast.
- Updated RestedXP, Altoholic, AtlasLootClassic Continued, Attune, Auctionator, BugSack, DBM, Forever Companion, Forever Dungeon Journal, Gargul, GTFO, KiwiFarm, Myslot, Spy, Questie and What's Training?.
- Improved Questie tracker font timing and continuous Questie/Dungeon Journal headers.
- Aligned Forever Companion header controls and side-tab icons.
- Fixed oversized GTFO slider thumbs and removed native slider border artwork.
- Retained accents, scrollbar styling, selection feedback and meaningful status/item colours.

## 1.1.0

- Promoted 1.1.0-beta.4 to stable with the same skin implementations.
- Added Questie, Deadly Boss Mods options, AtlasLootClassic Continued, GTFO settings and Gargul skins.
- Includes Questie toggle/dropdown, DBM font/tab, RXP scrollbar and AtlasLoot border fixes from the beta series.
- CrossGambling and ThreatClassic2 are no longer included.

## 1.1.0-beta.4

- Removed the boxed Questie tracker icon and styled tracker/Journey expand and collapse controls.
- Aligned Questie Journey dropdowns with their containing panels.
- Slimmed the RXP scrollbar thumb while preserving its drag area.
- Styled DBM paragraph fonts and native font changes immediately, including lazy panels.
- Prevented native DBM tab artwork from returning.
- Removed CrossGambling and ThreatClassic2 skins.

## 1.1.0-beta.3

- Fixed Questie initialization failing when hooked coroutine functions yield.
- Applied Gargul settings sections and DBM tab changes synchronously to avoid delayed skinning.
- Improved Gargul text contrast and removed boxed navigation rows.
- Completed DBM Classic tab styling and separated the search box from the content frame.
- Fixed AtlasLoot Favourites discovery and the main window's white border.
- Contained RXP header icons and styled its legacy scrollbar and resize grip.

## 1.1.0-beta.2

- Added ThreatClassic2 monitor typography, window accents and settings controls while preserving threat values, class colours and warnings.
- Added Gargul window, dialog, input, icon and menu styling.
- Preserved Gargul countdown colours, loot actions and its custom font-size methods.

## 1.1.0-beta

- Added AtlasLootClassic Continued window, favourites, settings, dropdown and selection-control styling.
- Preserved AtlasLoot item-quality colours, item overlays, expansion logos, maps and models.
- Added GTFO settings skins for checkboxes, test/reset buttons and sliders.
- Includes the Questie and DBM skins from the alpha builds.

## 1.1.0-alpha.2

- Added optional Deadly Boss Mods options-window styling, including tabs, category toggles, sliders, buttons and dropdown controls.
- Preserved DBM colour swatches, preview content, combat alerts and timer bars.
- Includes the Questie skin from the previous alpha.

## 1.1.0-alpha

- Added an optional Questie skin for Journey, settings, note windows, tracker typography and popup menus.
- Preserved quest colours, tracker opacity, map markers and secure quest-item buttons.

## 1.0.6

- Replaced the AddOns list icon with the correct A.S. logo.

## 1.0.5

- Added the addon icon to the in-game AddOns list.

## 1.0.4

- Promoted the tested 1.0.4-beta build to stable; no skinning behaviour changed.
- Includes the frame-guard and Auctionator refresh-discovery fixes from the beta.

## 1.0.4-beta

- Fixed frame guards attempting to inspect functions or other non-UI values.
- Removed Auctionator's ambiguous Refresh field from button discovery.
- Updates are now published as beta while the skinning fixes are being validated.

## 1.0.3

- Kept Dungeon Journal mode tabs flat in every enabled and disabled state, preserving their icons.
- Completed Auctionator legacy scrollbar, item-border, duration-selector and secondary-control styling.
- Corrected Auctionator tab selection when hidden wrappers retain visible child pages.
- Aligned Shopping search controls and separated them from its list tabs.
- Applied consistent panel and text styling while preserving item counts, rarity colours and loading indicators.
- Moved Forever Companion's auction scan footer below the tabs so its status text has room.

## 1.0.2

- Fixed missing-font errors in tree toggles, resize grips and the Dungeon Journal language picker.
- Fixed numeric icon IDs being passed to EllesmereUI as Texture objects.

## 1.0.1

- Removed the deferred native-menu flash when opening supported popup menus and submenus.
- Added scoped Altoholic options-menu styling and completed its legacy controls and header portrait.
- Styled Attune quest cards, zoom controls, tree selection and header portrait while preserving graph/status information.
- Completed Dungeon Journal header buttons, language picker, dungeon-card borders and legacy scrollbars.
- Flattened native control borders and resize artwork; preserved actions, icons and status colours.

## 1.0.0

- First stable release with fourteen optional addon skins and independent EllesmereUI toggles.
- Includes the performance improvements from 0.7.2.

## 0.7.2

- Reduced repeated scrolling, texture writes and hook allocations.
- Limited Auctionator configuration discovery to load/initialization events.
- Deferred RestedXP skin work during combat and removed unnecessary combat-end theme refreshes.

## 0.7.1

- Added scoped popup-menu styling for KiwiFarm, RestedXP and TwitchEmotes, including submenus.
- Fixed ItemRack labels hidden by background fills and preserved the selected-set icon.

## 0.7.0

- Added MIT licensing and publication disclaimers.

- Added CrossGambling, What’s Training?, ItemRack, KiwiFarm, Myslot, BugSack, Altoholic and Attune skins.
- Added shared support for lazy windows, native panels, AceGUI controls and multiline output panes.

## 0.6.2

- Skinned Forever Companion’s BiS Talents button above the spellbook/talent window.

## 0.6.1

- Fixed release packaging to include and load the Auctionator and Spy skins.

## 0.6.0

- Added Auctionator and Spy skins with individual EUI toggles.

## 0.5.0

- Added EUI theme backgrounds for RestedXP guide and Active Targets windows.
- Added selected-tab styling for Companion and Dungeon Journal.
- Added input padding, icon borders, footer strips and support for existing status bars and sortable headers.

## 0.4.1

- Added accent bars that follow EUI visibility and color settings.
- Fixed RestedXP borders flashing white during redraws.

## 0.4.0

- Added individual skin toggles to EUI's Third-Party Addons settings.

## 0.3.2

- Removed the gap between RestedXP backgrounds and borders.

## 0.3.1

- Fixed RestedXP border colors and Active Targets styling.
- Replaced Dungeon Journal's close button with the EUI style.

## 0.3.0

- Added Forever Dungeon Journal and RestedXP skins.

## 0.2.0

- Renamed the project to EUI AddonSkins.
- Made skins optional and switched addon text to English.
