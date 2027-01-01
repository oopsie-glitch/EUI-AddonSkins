# LFG - How It Should Be: initial skin candidate

> This is the historical first-pass report for f92eeb1. Current coverage,
> rendering findings and limitations are documented in the
> [overhaul audit](LFG_HOW_IT_SHOULD_BE_OVERHAUL.md). Original benchmark
> evidence remains available in this file and its evidence JSON at f92eeb1.

Status: experimental, awaiting in-game visual and functional approval. No release,
version change or merge is included. Based on published v1.7.1,
`8096d5dfbd939ee2266e4a630ce40bea0bf578d4`.

## Authoritative source and client

- [Supplied 1.9.24 attachment](https://github.com/user-attachments/files/36864740/LFG-How-It-Should-Be-1.9.24.zip).
- ZIP SHA-256: `f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c`.
- Actual addon folder/title: `LFG - How It Should Be`; namespace:
  `LFGEnhanced`. TOC version 1.9.24, Interface 16001.
- Supported client for this adapter: **WoW Forever only**. Retail and absent
  capability contracts are rejected. There is no runtime version allowlist.
- Public EUI primitive bodies tested from v10.2.3,
  `c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a`.
  WindowEngine SHA-256:
  `6341576b5c15db645b9b5b7c5620bb92284f34bbe213521c9a62b127ba475939`.
- [Evidence JSON](LFG_HOW_IT_SHOULD_BE_EVIDENCE.json) records every extracted
  source-file hash, matched local trials and their resource counts.

The archive is the authority; no claim is made that another similarly named
GitHub project is an identical build.

## Comparison with LFG Forever

| Contract | LFG Forever | LFG - How It Should Be 1.9.24 |
| --- | --- | --- |
| Root | Independent LFGForeverFrame | Owned panels inside native Forever Group Finder |
| Namespace | LFGF / LFGForever globals | LFGEnhanced |
| Rows | ScrollBox views/initializers | CreateListingPane viewport/high-water row pool |
| Main discovery | Public LFG Forever window boundaries | Completed AttachFinderDragging/ToggleGroupFinder plus public tutorial context |
| Management | Its own Filters/Raid Manager | Native listing creation; owned raid composition planner |
| Settings | LFG Forever settings | Owned five-page Options window and controller windows |
| Invitations | Its own handlers/controls | Borrowed native invitation/confirmation frames |
| Menus | Owned menu descriptions | Owned DropdownButton capabilities and descriptions |

Use a **separate adapter** with existing public project helpers. No LFG Forever
code, shared menu implementation, Scoped.lua or Widgets.lua changes are needed.
Only catalog/manifest registration is shared. Each addon gets its own existing
Blizzard Skins+ activation toggle; no separate preference framework is added.

## Source ownership and completion boundaries

Source paths below are relative to the exact supplied addon folder.

| Surface | Verified source/reference | Ownership and observation |
| --- | --- | --- |
| Browse content | Browse.lua BuildPanel; GetTutorialContext at 3368 | Only returned panel with LFGBrowseFrame parent and two SetListings panes |
| Completed Browse | Browse.lua AttachFinderDragging call at 3201; public definition 3298; ToggleGroupFinder 3567 | Post-hooks on addon methods; no global finder/constructor hook |
| Browse header | Browse.lua header construction | One direct-sibling lookup with both exact source anchors referencing the owned panel |
| Listing panes | Listings.lua CreateListingPane | Owned headings, scroll controls and surrounding surfaces; semantic rows excluded |
| Details/conversations | Details.lua CreateListingDetails | Published panel.details; separate root survives native detachment to UIParent |
| Detached note card | Details.lua SetNote/RefreshNote | Recorded while still inside trusted owned hierarchy |
| Options | Options.lua Show/Toggle/ShowTutorialSection | Exact LFGEnhancedOptionsFrame, UIParent, completed public method |
| Raid composition | RaidComp.lua Build/Show/Toggle | Exact owned window; slots, spec buttons, coverage rows and drag ghost excluded |
| Who filter tray | WhoList.lua Build/Attach | Only view.frame where view.page equals native LFGWhoListFrame; native page OnShow observed after upstream builds tray |
| Controller auxiliary windows | Gamepad.lua ShowSettings/OpenKeyboard/ShowBindingConflict/ShowActions | Exact addon-named, nonprotected UIParent roots after public completion |
| Tutorial | Tutorial.lua Start/Next/Back | Only named tutorial bubble; dim/spotlight/native highlights excluded |
| What's New | WhatsNew.lua TryShow | Exact LFGEnhancedWhatsNewFrame |
| New child controls | Gamepad.lua RegisterControl | Only new controls whose ancestor is a previously verified root |
| Popup menus | Owned field RegisterMenu / MenuProxy.OnShow | Shared description preparation and compact-check helpers after owner validation |

Gamepad:RegisterRoot is observed only when its parent is already owned. It does
not confer ownership on native finder pages or StaticPopup instances. The native
controller binding/confirm frames remain untouched. Frame recursion is bounded
to 20 levels; ownership walks to 24 ancestors. No UIParent-wide discovery exists.

### Rendering boundaries

Matte surfaces use public Panel/EditBox styling on mouse-disabled cosmetic
hosts below the owned content. There are no font replacements or native anchor,
width, height or hit-region changes. Owned button texture suppression preserves
native click/state scripts. One subtle HIGHLIGHT wash replaces owned button
chrome. Sliders retain their native thumb geometry/range and receive a slim
visual thumb; known native arrow artwork is hidden without removing controls.

Each public Checkbox call snapshots its pre-existing children. Newly created
children from that synchronous styling call are recorded as EUI decoration and
excluded on later passes. Legitimate pre-existing children remain discoverable.
Surface hosts exclude their complete EUI subtree. Empty/edge-only backdrops are
not independently sufficient panel evidence.

## Styled inventory and intentional native boundaries

Styled: owned Browse content/header, pane headers/surrounding panels, generic
owned buttons, dropdown fields and owned menus, input fields, checkboxes,
scrollbars, options pages/message editors, conversation/detail/note surfaces,
raid-planner chrome/toolbar/name field, controller dialogs, tutorial bubble and
What's New window when present.

Deliberately native:

- Blizzard Group Finder shell, tabs, category/activity selectors, native
  listing creation and validation/actions, Who result rows and invitation UI.
- Shared StaticPopup confirmations, global templates, tooltips and foreign menus.
- Listing-row class/role/status artwork, action/selection logic and semantic
  text colors. No hook on SetListings, ranking, requests or network updates.
- Raid player slots, role/spec/coverage canvases, assignment highlights and ghost.
- Class/role filter artwork and previews, minimap placement/icon/drag behavior,
  controller binding frames, focus rings and tutorial spotlight/dim overlays.

CreateListing.lua explicitly delegates creation pages, controls and validation
to native Blizzard UI. InvitePopup.lua operates on native/shared frames. Their
private extra textures have no sufficiently complete exposed ownership boundary;
this adapter does not restyle borrowed controls merely to maximize coverage.

The upstream Browse.lua itself disables EUI's competing Group Finder options
(`reskinLFGMenu` / `groupFinder.foreverEnabled`). That behavior belongs to the
target, not this adapter; the skin does not write those settings or native SVs.

## Lifecycle, restoration and cost

Initialization, public completed-window hooks and addon-specific control
registration are event-driven. A generation cache avoids warm traversal.
Explicit theme/manual refresh revisits owned roots; it does not refresh native
list data. Existing EUI public primitives own their theme handling.

One PLAYER_REGEN_ENABLED subscription does work only if cosmetic deferral is
pending. MenuProxy.OnShow checks the actual owner before styling. No timers,
polling, OnUpdate, global frame/constructor hooks or per-search/list-update hooks
are installed. Permanent upstream windows/row pools use bounded weak-key
appearance bookkeeping; no AceGUI pool is involved.

Tracked native alpha/backdrops restore on explicit disabled refresh and cosmetic
hosts hide; re-enabling reuses resources. The standard skin toggle still requires
reload for complete reversal of the public Checkbox primitive. Do not promise
live restoration beyond the project's existing reload contract.

## Validation and measurements

The dedicated runner verifies the exact ZIP and EUI engine hashes, executes real
Options, Gamepad, Appearance, Details, RaidComp and Listings source, and tests
original/dark/classic target themes, early/late activation, native menu predicates,
semantic artwork, trusted/foreign ownership, callback return values, protected
controls, combat deferral, disable/re-enable, detached drawers and row reuse.

Browse's private native-host assembly is represented by its verified public
shape/anchors. Native UI/services and lower EUI renderer services are isolated;
the exact public Panel/EditBox/Checkbox function bodies execute. Shared menu
dispatch is observed here; the unchanged full menu and LFG Forever suites test
the actual project menu implementation separately. These are hosted simulations,
not full native matchmaking/controller execution or real font/render metrics.

Five independent matched Lua 5.4 trials per native/candidate configuration.
Native is also the v1.7.1 behavior for this previously unsupported addon.
The GC is paused during measured warm batches and collected afterward. Windows
local CPU clock has approximately 1 ms resolution: below-resolution results are
not a claim of literally zero cost.

| Local batch | Native median [range], ms | Candidate median [range], ms |
| --- | ---: | ---: |
| First options construction, once | 2 [1–3] | 6 [6–6] |
| Options opening, 1,000 | 1 [1–2] | 50 [47–52] |
| Raid planner opening, 1,000 | 0 [0–1] | 94 [93–104] |
| Owned menu generation, 1,000 | 4 [4–5] | 20 [17–20] |
| Native list refresh, 1,000 | 19 [18–22] | 20 [17–21] |
| Explicit theme refresh, 100 | 0 [0–0] | 547 [503–569] |
| Mixed window/menu/list cycles, 1,000 | 36 [34–38] | 211 [200–214] |

Additional open/menu costs are approximately 16–94 microseconds per operation in
this model. List-refresh differences overlap timing variability; no cosmetic
callback is installed on that method. Explicit theme changes cost approximately
5.5 ms each across all constructed owned windows, including hidden settings; this
is a low-frequency user action, not idle/navigation work. No FPS claim is made.

Batch heap growth (GC paused, first matched trial): native/candidate options
0/156.4 KiB; raid opens 0.25/313.2 KiB; menu generation 2056.3/2134.6 KiB;
list refresh 266.0/265.9 KiB; 100 themes 0/5520.6 KiB. These are temporary Lua
heap allocations, not retained growth or native renderer allocations.

After warmup and 1,000 mixed cycles, native/candidate fixture totals remain:
2,020/2,517 objects (including textures/fonts), 1,240/1,531 textures,
387/392 FontStrings, 622/655 native-plus-skin hooks. No new objects or hooks
appear during the stress batch. Settled growth is -0.047/+0.141 KiB.
Totals include adversarial candidate-only test controls and modeled lower EUI
borders; their subtraction is not an exact live-client skin allocation count.
The direct warm skin OnShow callback performs zero traversal/cosmetic writes.

The full available suite passes 69 Lua specs and package validation. Source-only
Details geometry/persistence, Posty private menus, SPF and historical engine
fixtures remain conditional in the standard suite; unprovided optional sources
are reported as SKIP, not pass. Dedicated Actions additionally checks both
supplied LFG Forever versions and the exact new source/pinned EUI bodies.
CI artifacts retain the complete trial logs and independently verify every
installable file against checkout.

Catalog: 55 skin registrations / 52 distinct addon targets. Package: **89 files**
under one EUIAddonSkins folder. Production version remains 1.7.1. No shared helper,
existing adapter, SV defaults, release metadata or historical changelog changed.

## In-game approval checklist

1. Enable the separate LFG - How It Should Be toggle; reload on Forever 1.9.24.
2. Open Browse cold and repeatedly; check matte header/content, role/class art,
   selected results, level fields, playstyle/language menus and compact checks.
3. Filter/search, refresh results, resize, collapse panes, change selection;
   verify native actions, text/icons and scroll wheel/thumb/track behavior.
4. Open conversations, notes and whisper history; detach/reopen drawers, enter
   text, select/copy, and verify scrolling, focus, tooltips and native callbacks.
5. Visit all five options pages, message editors, controller settings/keyboard,
   tutorial and What's New. Check both light/dark surroundings and UI scale.
6. Exercise raid-planner controls and colored player/spec/coverage assignments;
   verify drag/drop in a safe test state. Native group/raid actions are unchanged.
7. Check native listing creation, Who and invitations still work; these borrowed
   surfaces intentionally retain the native/EUI host appearance.
8. Change EUI theme/accent, reopen/reload, test combat deferral/recovery. Disable
   the skin and reload to confirm native restoration.
9. Test with LFG Forever absent, alone, and both installed; their skin toggles and
   foreign menus must remain isolated. Live compatibility of competing upstream
   native-host modifications is not established by the isolated fixtures.

Remaining gate: real rendering, first-visible-frame transitions, secure actions,
gamepad input and taint behavior require the user's in-game review. The hosted
pass does not make this draft a release-approved integration.
