# LFG Forever #116 live-review follow-up

> Historical follow-up evidence. The later [initial-checkbox paint investigation](LFG_FOREVER_INITIAL_CHECKBOX.md) supersedes this report's assumption that the live Forever client uses a single selection texture.

## Scope and evidence

This follow-up compares reviewed PR head
`1d59436205e9b13f94bcf404c83b90a18ac34e09` with corrected runtime
`cee0751978a8d8746056967ffcfdce5973a5ba7a`.
The supplied 2.6.0 and 2.12.0 archives, hashes and source inventory remain
documented in [the coverage report](LFG_FOREVER_212_COVERAGE.md).
Both exact archives are verified again in Actions; neither addon is modified,
redistributed or printed in full in logs.

Client lifecycle and renderer evidence is pinned to
[Blizzard UI source 440c243](https://github.com/Gethe/wow-ui-source/tree/440c243e015489ff216f2f57a92530ee10643c2d/Interface/AddOns/Blizzard_Menu).
This is source evidence, not proof that the mirror exactly matches every
internal implementation in the user's client.

## Confirmed defects and correction

| Finding | Evidence | Narrow correction |
| --- | --- | --- |
| Owned dropdown fields retain bronze Background/Arrow | Live Playstyle diagnostic: `Button false false function 1 1`. The adapter dispatched only on `DropdownButton`; the exposed public menu API survives on Forever's Button object. | Recognize SetupMenu + GenerateMenu + GetMenuDescription capabilities within the verified LFG-owned subtree; use the existing dropdown primitive and suppress the extra native Arrow. Preserve native whole-field click, dimensions and generator. |
| First-display/reinitialized/overflow rows miss the intended styling boundary | Previous helper discovered descriptions only after manager OpenMenu returned and visited direct children. Native menu construction builds rows, calls Show, then inserts the menu into the manager list. Overflow elements are data frames inside public viewport containers. | Hook only each owned dropdown's public RegisterMenu; add owner-gated public description initializers/resetters before construction. Observe public MenuProxy.OnShow with its actual menu argument, rather than relying on GetOpenMenu at that boundary. Visit only current overflow viewport data frames during explicit menu/theme refreshes. |
| Checked Playstyle/Language entries look unchecked | Actual Vanilla MenuVariants.CreateCheckbox creates only leftTexture1 and changes its atlas by selection; old code treated that texture as always unchecked and expected a separate leftTexture2. | Read the native description IsSelected state; reuse bounded compact indicator/box attachments. Keep the two-texture Mainline path, disabled text semantics and native class/role art. No RGB/atlas ownership inference. |
| Filters/Raid section headers have unwanted boxes | Both supplied filterpanel_shared.BuildHeader constructors create a plain collapse Button with Icon and native FontString; generic Button styling adds the plate/border. | Identify the section's own Header/Content/Title relationship and skip action-button styling for that header. Preserve title, icon, dividers, collapse script and adjacent Save/Reset actions. |

The old post-hook generally runs synchronously. Source review alone does not
prove the duration or every cause of the reported visible flash. The new
regressions establish that owned menu cosmetics exist before first display and
after row reinitialization, without a timer or another interaction. A live
first-open/reload review remains required; no frame-time rendering claim is made.

The parent used for control classification is reused from the already validated
traversal edge. This removes redundant parent queries introduced by the header
predicate without changing discovery, layout or visual output.

## Listing creation is intentionally outside this adapter

Both archives' window.LFGF.GoToBlizzardTab invoke GroupFinderVanillaStyle_LoadUI /
LFGVanilla_ToggleFrame. The screenshot's Looking For Group listing screen is
Blizzard-owned LFGListingFrame beneath LFGParentFrame, not an LFGForeverFrame
descendant. Its role CheckButtons use LFGListingRoleButtonTemplate and native
SaveSoloRoles. Its Playstyle, level range, voice and description fields are also
native Group Finder controls.

EUI's own GroupFinderForever skin already targets that screen, including the role
controls. Extending LFG Forever ownership to it would duplicate another skin and
violate this task's isolation. No native listing controls were changed here.
Their reported appearance remains a separate native EUI Group Finder issue;
it is not claimed fixed by this PR.

## Shared helper impact and unchanged behavior

Only LFGForever opts into modernChecks and the new PreparePopupDescription API.
The full 50-adapter caller inventory was reviewed: popup callers include
Altoholic, AngrierWorldQuests, Atlas, CheapUpgrades, CraftSim, DBM,
ForeverCompanion, ForeverDungeonJournal, HandyNotes, HekiLight, HomeBound,
KiwiFarm, LiteMount, Myslot, NovaInstanceTracker, PallyPower, QuestCompletist,
RCLootCouncil, RXPGuides, RareScanner, Spy, TalentLoadoutManager, ThreatClassic2
and TwitchEmotes. Their menu options/default paths remain unchanged.
Shared default/legacy, compositor, foreign reuse and relevant integration
fixtures run in the full suite.

No target business logic, native scripts, callback return values, window geometry,
semantic assignment grid, raid actions, whispers/ratings, compact-mode behavior,
settings storage, TOCs, catalogs, version metadata or other skins change.
No global dropdown template changes, new polling, recurring timers, OnUpdate,
constructor hooks or private namespace extraction.

One public menu event callback replaces two manager hooks when EventRegistry is
available. There is one bounded RegisterMenu post-hook per owned dropdown.
Callbacks recheck ownership, enabled state and combat. On unsupported clients
without the public event API, the prior bounded manager-hook fallback remains;
the strengthened first-show guarantee is validated for the supplied Forever path.
Initializers are registered once per native description via weak-key context;
resetters restore owned alpha/font changes before compositor recycling.

## Validation

- Both supplied versions' common constructors/contracts pass; 2.12.0 actual
  Raid manager constructor executes with isolated business/config/grid/network
  adapters. No live communications or group changes.
- Execute the actual pinned Vanilla CreateCheckbox in the menu fixture, covering
  one-texture selected/unchecked states before first show.
- Previous PR adapter fails the Button-typed dropdown regression; previous helper
  fails the required preconstruction description regression. Published adapter
  still fails the original new Raid-page observation regression.
- Native RegisterMenu nil-containing returns, first OnShow before manager
  publication, owned fields, unboxed section headers, unchanged native listing,
  direct/overflow rows, themes, combat/disabled recovery, native class/rating
  semantics, foreign reuse and default shared callers covered.
- 1,000 in-place single-texture state flips retain exactly two EUI attachments.
  Two-texture compositor recycling retains exactly four. Initializer/resetter
  counts stay one each per description. Warm event tests add no UI objects/hooks.
- Full available Lua suite and package validation pass. Unrelated optional-source
  skips remain explicit: Spy SharedMedia, Details native geometry and Details
  persistence. No relevant LFG checks skipped.

## Matched hosted measurements

[Measured runtime CI](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/47578825340)
runs five fresh Lua 5.4 trials per treatment on Ubuntu 24.04. Adapter workloads use
the same source-shaped UI and public primitive stubs, not a live game client.
Ranges below are minimum–maximum; percentages of tiny/noisy differences are not
interpreted as meaningful changes. Each total includes the native model cost.

| Hosted workload | Native ms | Previous PR ms (range) | Corrected ms (range) | Change vs PR ms |
| --- | ---: | ---: | ---: | ---: |
| first_open (1) | 0.808 | 1.525 (1.505–1.544) | 1.519 (1.511–1.540) | -0.006 |
| warm_reopen_filters (1000) | 14.498 | 19.761 (19.380–20.443) | 19.871 (19.490–20.366) | 0.110 |
| four_tab_switches (1000) | 8.310 | 11.621 (11.598–12.574) | 11.934 (11.493–12.297) | 0.313 |
| search_result_refresh (1000) | 0.081 | 3.938 (3.843–3.997) | 3.905 (3.751–4.008) | -0.033 |
| raid_reopen (1000) | 7.836 | 15.117 (14.094–16.834) | 14.823 (13.900–16.285) | -0.294 |
| dropdown_open_selection (1000) | 0.743 | 0.874 (0.848–1.150) | 0.557 (0.541–0.765) | -0.317 |
| theme_open (100) | 0.012 | 32.745 (32.385–33.305) | 33.009 (32.350–33.291) | 0.264 |
| foreign_menus_closed (1000) | 0.159 | 0.496 (0.487–0.505) | 0.215 (0.204–0.223) | -0.281 |

The adapter menu workload stubs BindPopupList, so it measures the adapter's
event/ownership routing, not compositor rendering. The separate matched helper
test performs 1,000 checkbox reset/reinitialize/refresh cycles:
previous PR **11.846 ms** (11.723–12.122), corrected **12.329 ms**
(12.157–12.404), **+0.483 ms / +4.1% total**, approximately **0.48 microseconds
per cycle**. GC-stopped allocation churn is 2059.583 → 2114.271 KiB
(+54.688 KiB per 1,000); this includes fixture/table allocations and is not
retained memory. Post-GC delta is -0.188 KiB for both, with identical four-texture
pool. Font cleanup and state tracking are justified by native reset/reuse,
rather than being presented as a speed optimization.

The adapter snapshot has identical total frames/textures/FontStrings
(262 / 188 / 295) before and after the follow-up. Warm workloads create none;
the isolated dropdown workload includes one native mock menu acquisition in both
treatments. Adapter hook count is 13 → 11; the public event callback is recorded
separately above. Warm resource and native cosmetic-write counters are unchanged.
The 100-theme workload uses 53,800 parent reads versus 88,800 previously; its
timing ranges overlap. Closed/disabled paths have no new cosmetic writes.

These results do not establish WoW FPS, long-session client memory, rendered
no-flash behavior or live taint safety.

## In-game review gate

1. Cold login/reload: first-open every owned category/activity/class/Playstyle/
   Language dropdown, close/reopen, scroll and select; check for native flashing.
2. Check both class-filter fields use the same EUI field treatment; check selected,
   unselected and natively disabled Language/Playstyle entries remain distinct.
3. Collapse/expand Filters and Raid sections; titles/dividers remain readable,
   Save/Reset actions work, and no thin header boxes return.
4. Exercise Raid size/reserve/template/Copy controls in a private test group.
   Confirm semantic colored assignment slots, roles and drag/drop remain native.
5. Recheck whispers, ratings, compact mode, foreign menus, scale/theme and combat
   recovery. Native listing-screen issues are intentionally not resolved here.

Keep PR #116 draft pending in-game visual and functional approval. No merge,
tag, release or distribution publication is authorized.
