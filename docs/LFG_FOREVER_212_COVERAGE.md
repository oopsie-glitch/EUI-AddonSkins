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

Measured on runtime `45292565b3a8e38274e0ffcdb3aa958d3261919b`; five fresh-state trials. Times are milliseconds. Brackets show min–max. Baseline is published v1.6.9. [Complete timings/allocation/counter data](LFG_FOREVER_212_BENCHMARKS.json).

| Workload | Native median | Released median | Candidate median [range] | Added vs released |
| --- | ---: | ---: | ---: | ---: |
| skin_activation (1) | 0.001 | 0.031 | 0.033 [0.032–0.042] | 0.002 (6.5%) |
| first_open (1) | 0.976 | 1.738 | 1.720 [1.656–1.739] | -0.018 (-1.0%) |
| warm_reopen_filters (1000) | 14.764 | 18.800 | 20.425 [19.409–20.975] | 1.625 (8.6%) |
| warm_reopen_whispers (1000) | 26.583 | 33.441 | 35.370 [33.983–36.215] | 1.929 (5.8%) |
| four_tab_switches (1000) | 8.408 | 10.309 | 12.043 [11.693–12.335] | 1.734 (16.8%) |
| search_result_refresh (1000) | 0.084 | 3.867 | 4.028 [3.909–4.125] | 0.161 (4.2%) |
| player_list_refresh (1000) | 0.077 | 3.856 | 4.013 [3.963–4.111] | 0.157 (4.1%) |
| whisper_display (1000) | 0.080 | 3.865 | 4.050 [3.898–4.172] | 0.185 (4.8%) |
| rating_display (1000) | 0.078 | 3.798 | 4.069 [4.028–4.242] | 0.271 (7.1%) |
| raid_state_changes (1000) | 0.040 | 0.039 | 0.042 [0.039–0.047] | 0.003 (7.7%) |
| raid_group_updates (1000) | 5.264 | 5.420 | 5.233 [5.138–6.165] | -0.187 (-3.5%) |
| raid_reopen (1000) | 7.923 | 8.186 | 14.589 [14.399–14.883] | 6.403 (78.2%) |
| dropdown_open_selection (1000) | 0.738 | 0.738 | 0.771 [0.754–0.957] | 0.033 (4.5%) |
| filter_checkbox_changes (1000) | 0.055 | 0.056 | 0.057 [0.054–0.064] | 0.001 (1.8%) |
| theme_open (100) | 0.016 | 38.605 | 34.465 [34.246–35.691] | -4.140 (-10.7%) |
| theme_closed (100) | 0.013 | 0.206 | 0.224 [0.206–0.239] | 0.018 (8.7%) |
| theme_then_combat_recovery (100) | 0.011 | 38.086 | 34.563 [33.905–35.131] | -3.523 (-9.3%) |
| addon_loads_closed (1000) | 0.054 | 1.819 | 1.943 [1.802–1.973] | 0.124 (6.8%) |
| closed_view_notification_stress (1000) | 0.079 | 0.204 | 0.214 [0.203–0.220] | 0.010 (4.9%) |
| disabled_native_updates (1000) | 0.079 | 0.146 | 0.152 [0.147–0.163] | 0.006 (4.1%) |

Small timing differences within run variability are not performance conclusions.
The Raid reopen increase is bounded discovery of owned static controls on show:
**6.403 ms / 1,000 opens**, about **6.4 microseconds/open**. It skips the
assignment grid and adds no work to its data/roster/drag update path.
The theme workload is lighter because that native semantic canvas is excluded.
No speculative navigation/data optimization is included.

A separate real shared-helper workload resets and reacquires a checkbox row,
runs its initializers, refreshes the menu, and exercises foreign reuse:

| 1,000 checkbox refreshes, five trials | Released helper | Candidate helper |
| --- | ---: | ---: |
| Median ms [min–max] | 8.426 [8.344–8.843] | 11.987 [11.876–12.160] |
| GC-stopped allocation KiB | 1415.052 | 2059.583 |
| Retained KiB after collection | -0.188 | -0.188 |
| Added attachment-pool maximum | 0 | 4 |

The released helper has no compact checkbox art. New coverage costs **3.561 ms
per 1,000 refreshes** (42.3%, about 3.6 microseconds each), with bounded native
attachments and no retained growth in this trial. An intermediate implementation
allocated temporary map arrays while resetting. Replacing those arrays with
direct map access reduced churn from **2188.489 to 2059.583 KiB / 1,000**
under the same reset workload; no visuals changed. Timing across separate
host runs is not used to claim that micro-optimization's CPU speedup.

### Resource and stability findings

- Candidate fixture inventory: 262 frames, 188 textures, 295 FontStrings,
  13 hooks and two remaining lifecycle listeners. Released: same object counts,
  12 hooks / two listeners. The one additional hook is Raid Manager OnShow.
  Counts include the source-shaped native UI, not just skin allocations.
- Warm reopens, tab changes, list/whisper/rating refreshes, raid state/group
  updates and theme changes add **no frames, textures, FontStrings, hooks or
  event subscriptions** after warmup. The first menu pool acquisition is native
  one-time setup, not repeated growth.
- Existing native view callbacks remain three; no new recurring timer,
  navigation event, chat listener or OnUpdate is introduced.
- Warm retained deltas are sub-KiB fixture/GC bookkeeping, not an upward
  per-cycle trend. Checkbox reacquisition keeps a four-texture pool and one
  initializer/resetter; released-row references are removed before recycling.
- Closed theme and closed view notifications perform no child/region reads,
  font writes, texture writes or UI allocations. Existing guarded load/menu
  notifications retain their small pre-existing overhead.
- Native raid-group color writes in the benchmark are counted as native work.
  No EUI callback is attached to Grid:Draw, roster or auto-response events.
- Existing approved visual-property snapshots match between released and
  candidate for the original surfaces. Newly native raid-grid typography and
  new compact menu markers are intentionally outside that historical snapshot.

Shared-helper callers reviewed: RareScanner, LiteMount, RCLootCouncil,
ThreatClassic2, LFGForever, Altoholic, AngrierWorldQuests, Myslot,
TalentLoadoutManager, HomeBound and CheapUpgrades. Only LFGForever enables
modernChecks; default callers and legacy menus remain covered by full tests.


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
