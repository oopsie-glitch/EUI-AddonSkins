# LFG Forever 2.12.0 source comparison and coverage

## Exact baselines

EUI AddonSkins starts from published v1.6.9 / main
`5648e521a89d4715128aaf7fa3c7427790203b5e`. This is a separate task;
PRs #109, #111, #112, #114 and #115 are not integrated.

| Supplied archive | Version / Interface | SHA-256 |
| --- | --- | --- |
| [Original](https://github.com/user-attachments/files/35919735/LFGForever.zip) | 2.6.0 / 16001 | `68529acce2de99476226522242daacd9d277ffecd5b1a8b2d9c12c99febe6a6e` |
| [Updated target](https://github.com/user-attachments/files/35919719/LFGForever.1.zip) | 2.12.0 / 16001 | `d1f22ad464dbb2354321170310bada82de244fec4b1cc95812fc74f1024fa7d8` |

Both exact ZIPs are downloaded in GitHub Actions. Integrity, TOC metadata,
safe paths and checksums are verified before inspection. The original is
**byte-identical**, not merely version-identical, to the previously reviewed
2.6.0 archive documented in [LFG_FOREVER_SKIN.md](LFG_FOREVER_SKIN.md).
The original has 31 archive entries / 27 Lua-XML-TOC files; the target has
42 / 38. [The source manifest](LFG_FOREVER_SOURCE_COMPARISON.json) records
all 65 code-file hashes and the exact changed-file inventory. Upstream
source/media is not bundled or committed.

## Source changes and UI inventory

There are **11 added, 15 modified and no removed code/TOC files**.

Added: `gamepadui.lua`, `playernotes.lua`, `raidautorespond.lua`,
`raidlootrules.lua`, `raidmanager.lua`, `raidmanager_cells.lua`,
`raidmanager_config.lua`, `raidmanager_grid.lua`,
`raidmanager_placement.lua`, `raidmanager_text.lua`, `raidroster.lua`.

Modified: TOC, db, filterpanel and its groupclasses/miscellaneous/search/shared
components, listpanel, locale, main, playerratings, playerrow, settings,
whisperlog and window. The unchanged minimap, slash and Blizzard-tab files
retain the existing bounded launcher discovery paths.

| Surface | Comparison / ownership evidence | Treatment |
| --- | --- | --- |
| Filters role/class/level sections, Search and Role Check | Existing LFG-owned controls; filterpanel builders changed | Retain approved generic controls, native inputs/actions and role/class art |
| Group-class dropdowns | Existing feature with revised multi-selection menus; `SetupMenu` creates Select all / Unselect all and `CreateCheckbox` entries | Existing owned menu surface/font treatment plus compact compositor checkboxes |
| Activity/category/favorites | Updated search/menu construction and selection persistence | Owned dropdown/menu treatment; favorite art, native positioning and callbacks retained |
| Miscellaneous | Playstyle/language menu changes and additional whisper-related inputs/help | Existing traversal styles owned controls; labels/help semantics remain native |
| Saved filters and new raid templates | Shared saved-name builders and popup validation | Owned links/dropdowns styled; globally shared StaticPopup inputs/confirmation remain native |
| Raid controls | New `CreateRaidManager`; template/reset links, auto-response and send-rules buttons | Existing EUI button/header treatment; native actions, ON/OFF wording, tooltips and warning colors retained |
| Raid loot settings | New `BuildRaidConfig`; MS>OS, soft/hard reserve, loot council, size/count dropdowns and conditional text fields | Existing checkbox, dropdown, edit-box and button helpers; no values or validation changed |
| Auto-response / Copy / help | `LootRules.NoteBox`, `NoteCopy`, `NoteHelp` | Owned controls styled; native text/input and copy/help actions preserved |
| Raid assignment grid and bench | `manager.Grid`; class-colored Fill, Misfit warning, Role, Name; CellBoxes/BenchBoxes; native drag proxy/delegate | **Entire canvas remains native**, including fonts, color, selection, geometry, hover, drag/drop and role icons |
| Raid-cell context menus | Native menu owner is an LFG descendant | Same reversible owned-menu styling; native role/class choices, nested menus and callbacks |
| List results and divider rows | Updated listpanel/playerrow, action links, rating strip and notes | Existing completed ScrollBox initializers cover new/recycled descendants; semantic art/selection preserved |
| Whispers | Updated actions/location links and row refresh | Existing completed row callback and page-show discovery retained |
| Player ratings / party history / player notes | Updated rows and new note-related entries | Preserve stars, earned state, class/status colors and history; owned menus styled; shared note dialogs native |
| Compact mode and auto-response indicator | New window-side status controls, unchanged root ownership | Existing native toggle/indicator art and geometry retained; no compact/layout rewrite |
| Settings and auxiliary copy/report windows | Blizzard Settings / shared dialogs | Intentionally native; no global Settings, GameTooltip, Group Finder or popup reskin |
| Gamepad integration | New native shown/hidden notifications | No script replacement, secure interaction or gamepad logic changes |

The private Lua namespace is never extracted in runtime. No upstream files,
SavedVariables, communication, filtering, rating or raid-assignment logic change.

## Lifecycle findings and implementation

The main window remains lazy and named `LFGForeverFrame`. The updated
`BuildTabs` invokes `CreateRaidManager` and only then publishes
`panel.RaidManager`. The actual raid constructor builds its settings,
controls, scrollbar and grid before returning. `ShowControls()` expands the
controls section and scrolls it into view; it is **not** a constructor.

The adapter therefore uses the existing first-root discovery and a bounded
Raid Manager **OnShow** observer, matching the existing Whispers/Ratings
strategy. It does not hook ShowControls, Grid:Draw, ranking, roster events,
chat events or communication functions. Page discovery is tracked per page
rather than once per FilterPanel, allowing a later-added page to bind safely.
Warm virtual rows continue to be owned by OnInitializedFrame callbacks; retired
pools are not traversed. The explicit Grid boundary prevents cosmetic writes
to dynamic assignment slots and the drag canvas.

No runtime version allowlist is added. Both source versions keep their normal
loader, client support and toggle behavior. EUI's established reload-required
disable semantics remain unchanged.

## Why the shared menu extension is necessary

The released modern-menu helper handled surfaces/fonts but did not skin
compositor-created checkbox indicators. Those controls are shared/pooled;
using ordinary Checkbox or CreateTexture would violate compositor ownership.

A narrow opt-in extension in `Menus.lua` is used only by LFG Forever:
`BindPopupList(..., {modernChecks=true, compactChecks=true})`.

- Existing callers retain the default path. All call sites are inventoried
  by the source job; the full menu and addon regression suites remain enabled.
- It recognizes actual checkbox descriptions and their native
  `leftTexture1/leftTexture2`, never matching names, RGB values or arbitrary
  descendants.
- It uses **AttachTexture**, **AddInitializer** and **AddResetter**. Native
  indicators are alpha-suppressed; compact box/mark art stays registered with
  the compositor.
- The resetter restores native alpha and releases row bookkeeping **before**
  compositor detachment/recycling. This also handles checkbox
  MenuResponse.Refresh, foreign reuse and smaller/reopened menus.
- Guarded native hover/disabled state, icons, label text/colors, selection
  response, input, scroll extent and native return values remain owned by the
  client. No shared templates, row scripts, final initializers or global
  checkbox functions are replaced.
- Without the required public resetter/attachment facilities, checkbox
  cosmetics remain native rather than taking an unsafe fallback.

The public client contracts are cross-checked against the Blizzard UI mirror
revision `440c243e015489ff216f2f57a92530ee10643c2d` (Menu.lua,
MenuTemplates.lua, Compositor.lua). This is source/API evidence, not proof of
the installed client's live compositor behavior.

## Validation and limits

The source runner uses both exact supplied builds. It verifies the common
named-root, ownership, ScrollBox, rating-star and launcher contracts. For
2.12.0 it executes the **actual CreateRaidManager constructor** with deterministic
UI adapters and stubbed data/communication/config/grid builders. The actual
constructor's completion/publication ordering is exercised; native raid
business logic is deliberately not executed. The old 2.6.0 path omits the
new raid fixture and retains its previous UI coverage.

Regression coverage includes:

- First/later page discovery, root reopening, hidden refresh, load order,
  disable and combat recovery.
- All four raid loot toggles, owned edit/dropdown/copy controls and native
  action preservation in isolated fixtures.
- Fully native grid colors/fonts/icons and drag callback.
- Existing list/whisper/rating rows, same-count replacement and meaningful
  native artwork/colors.
- Opted-in menu checked/unchecked states, disabled state, selection refresh,
  public resetters, foreign reuse, combat and disable.
- 1,000 repeated checkbox reacquisitions: bounded attachment pool and exactly
  one initializer/resetter per description.
- Published adapter **fails** the new Raid Manager page-observation test.
  Candidate passes. The baseline menu benchmark explicitly permits its known
  missing checkbox cosmetics; it is not counted as a functional pass.
- Full available repository Lua suite, packaging and exact artifact checks.

The package suite reports these independent optional-source skips:
Spy SharedMedia requires SPY_SOURCE; Details native geometry and persistence
require their separate pinned-source CI. They are **not passes** and their
runtime files are unchanged. No relevant LFG checks are skipped.

Hosted fixtures do not certify live WoW pixels, font metrics, gamepad cursor,
drag/drop, network actions, FPS or taint safety. Saved templates, sending loot
rules/auto-response, actual raid assignment and clipboard behavior still need
the isolated in-game acceptance test below. No live player messages or group
changes were performed.

## Hosted performance

Five fresh Lua states per native / released / candidate treatment use matched
source-shaped UI and public EUI primitive adapters. Separate matched trials
exercise the real shared menu helper with restricted/compositor-shaped rows.
These are **hosted Lua measurements**, not live WoW CPU/FPS. Transient
GC-stopped allocation is distinct from retained memory.

Performance tables and resource findings follow after the final measured run.

## In-game review checklist

1. Install the test collection with LFG Forever 2.12.0; cold login and /reload.
   Open from minimap, slash/keybinding, addon compartment and Blizzard tab;
   check full and compact modes.
2. Capture Filters with expanded group-class/activity/language/playstyle menus:
   checked/unchecked/disabled states, icons, select-all/unselect-all, scrolling,
   full-field clicking and selection persistence.
3. Check role/class/level search, Role Check, save/reset/delete filters.
4. Open Raid manager first; capture controls, expanded loot settings,
   auto-response/help/Copy, templates and the colored group/bench grid.
5. In a private test group only, exercise ON/OFF, loot settings/size,
   auto-response, send rules, templates/reset and drag/drop assignments.
   Verify class colors, misfit warnings, role icons and native selection remain.
6. Recheck Whispers, Player ratings/party history/notes, list actions, tooltips
   and settings. Open another addon's menu immediately after an LFG menu.
7. Test EUI theme/accent, opacity and UI scale, repeated tabs/openings and
   combat recovery; report screenshots and any Lua/blocked-action errors.

Keep this draft pending visual and functional approval. No merge, tag,
version bump, release or distribution upload is authorized.
