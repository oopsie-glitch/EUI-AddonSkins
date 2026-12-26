# EUI AddonSkins

EllesmereUI skins for World of Warcraft addons.

## Supported addons

- Addon Manargl
- AllTheThings
- Altoholic
- Angrier World Quests
- Atlas
- AtlasLootClassic Continued
- Attune
- Auctionator
- BtWQuests
- BugSack
- Cheap Upgrades (WoW Forever)
- CraftSim
- Deadly Boss Mods
- Decor Vendor
- Details!
- Forever Companion
- Forever Dungeon Journal
- Gargul
- GTFO
- Guild Roster Manager
- Guildy (WoW Forever)
- HandyNotes
- HekiLight
- Home Bound
- Hunter's Field Guide (WoW Forever)
- ItemRack
- ItemTree (WoW Forever)
- KiwiFarm
- LFG Forever (WoW Forever)
- LiteMount
- Myslot
- Nova Instance Tracker
- OneForAll (Forever; supplied Retail-loadable builds require in-game verification)
- PallyPower
- Pawn
- Posty Forever (WoW Forever; owned controls and private menus)
- Premade Groups Filter
- Quest Completist
- Questie
- RareScanner
- RCLootCouncil
- RestedXP Guides
- Scrap
- Shortest Path Forever (Nearby Services, optional Journey Tracker, Compass, Journey Stops and Farming; WoW Forever)
- SimulationCraft
- Spy
- Talent Loadout Manager
- ThreatClassic2
- TwitchEmotes
- What's Training?
- World Quests List
- WoWSims Exporter (WoW Forever; exporter, Saved Data, About and link-copy dialogs)

Each skin is optional. Only installed, enabled targets appear in EUI settings; their skins activate when the target loads. Everything installs in one addon folder.

## Installation

1. Install EllesmereUI and enable its Blizzard Skins+ module.
2. Copy the `EUIAddonSkins` folder to `Interface/AddOns/`.
3. Enable EUI AddonSkins and restart the game.

Install the addons you want to skin separately. Client support varies by target addon and version; a skin does not make a Retail-only addon work on Forever, or the reverse.

## Settings

Toggle individual skins in **Blizzard Skins+ > Window Skins > Third-Party Addons**.

Open **EllesmereUI > AddonSkins** (or `/euiskins settings`) for native EUI settings and integrated search. **Setup** contains the collection switch and compatibility access. **Addon Options** groups active integrations into **Meters and Alerts**, **Guides and Tools**, **DBM**, and **Shortest Path Forever**. Individual skin toggles stay under Blizzard Skins+.

Older EUI versions without the public Plugin API retain **Options > AddOns > EUI AddonSkins** and the original menus. The fallback canvas is also available from Setup. Both interfaces use the same saved settings; opening or searching them does not reset preferences.

- Details! exposes **Legacy Details! Styling**, the older automatic meter styling method, separately from Tiny Threat and menus/options. Fresh defaults are Off / Off / On; saved preferences are preserved. Use the meter settings icon or `/euidetails` for quick access. The optional native **Addonskins EUI** skin is selected only through **Details! > Options > Skins > Skin Selection** and does not require legacy styling.
- Spy offers Automatic, EUI Standard and EUI Forever, decorative background opacity and Reset Appearance. Use its right-click **EUI AddonSkins** menu or `/euispy` for quick access. The Forever look requires the supported Forever client and EUI appearance API.
- RestedXP offers style, opacity and its separate navigation-arrow toggle. Appearance Reset preserves the arrow preference.
- AllTheThings, RareScanner and KiwiFarm expose their existing appearance controls. KiwiFarm can also restore its native statistics font. Nova Instance Tracker windows retain their 80% background opacity.

Skins follow EUI's theme and accent settings. Run `/reload` after disabling a skin.

## Commands

- `/euiskins` — show version and skin status.
- `/euiskins settings` — open the native AddonSkins section, with a compatibility fallback.
- `/euiskins on` or `/euiskins off` — enable or disable the collection; then `/reload`.
- `/euiskins refresh` — refresh loaded skins.
- `/euiskins diagnostics` — show copyable target and activation status.

## Issues

Include the affected addon's version, any Lua error and a screenshot.

See [CHANGELOG.md](CHANGELOG.md) for changes.

ItemRack’s secure equipment buttons and Attune’s quest graph/map retain their artwork and status colors. Myslot’s private import-progress dialog and shared Blizzard tooltips keep their existing styling. Altoholic, KiwiFarm, RestedXP and TwitchEmotes popup menus use temporary EUI styling while open.

PallyPower support targets the Forever beta layout. Its original lock button, secure actions, status colours and native layout are preserved.

DBM timer and range/radar/info appearance can be adjusted under **AddonSkins > Addon Options > DBM**, or through **Skin Options** beside its options window (the original panel remains the compatibility fallback). DBM controls positioning, size and spacing; encounter warning colours and behaviour remain native.

## Development

See [the documentation index](docs/README.md) for contribution rules, engineering checks, benchmarks and releases.

## License

EUI AddonSkins is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## Disclaimer

EUI AddonSkins is an independent third-party addon and is not affiliated with, sponsored by, or officially endorsed by EllesmereUI or the developers of the supported addons.

All trademarks and addon names belong to their respective owners.

EUI AddonSkins integrates with EllesmereUI's public skinning API. EllesmereUI and the supported addons are developed and distributed separately and are not included in this project.

## Addon authors

If you are an addon author and have any concerns regarding an EUI AddonSkins integration, please contact me through CurseForge or GitHub.

Shortest Path Forever offers independent Journey Tracker and Compass EUI background opacity (both default 0%), their existing module appearance switches, and shared Journey Stops/Farming window opacity. Native SPF backgrounds and preferences remain independent. Direction Arrow stays native. Certain first Farming Tour openings may require `/euiskins refresh`.
