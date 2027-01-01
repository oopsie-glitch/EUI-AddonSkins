# LFG How It Should Be: source inventory and overhaul

> Security status: the native dropdown coverage below describes historical b45ba3c. The subsequent [taint investigation](LFG_HOW_IT_SHOULD_BE_TAINT.md) removes native finder dropdown/menu styling. The user subsequently reported df056c8 works without the prior Lua error so far. See the [current harmonization coverage and approval gate](LFG_HOW_IT_SHOULD_BE_HARMONIZATION.md).

## Investigation completed before implementation

Baseline: PR #125 at f92eeb12912a1fd690d7b1bab54ec8794b0343cc.
Authoritative attachment: 1.9.24, SHA-256
f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c.
The source is unchanged. Interface 16001 / Forever only.

The three supplied screenshots establish native, initial-candidate and approved
LFG Forever appearance respectively. Source references below use the extracted
attachment's filenames. The inventory and plan were written before changing
runtime Lua. The final status/results section is completed after validation.

## Inventory, initial coverage, and actionable treatment

Risk keys: L = layering; S = state/semantic art; C = combat/protected;
D = dynamic/lazy completion; R = shared/reused ownership.

| Subsystem / source constructor | Runtime identity and ownership | Creation / refresh / reuse | Native artwork | Initial coverage | Planned treatment / risks |
| --- | --- | --- | --- | --- | --- |
| Host window; Browse.Attach/ConfigureFinderLayout/AttachFinderDragging | LFGParentFrame, borrowed native shell used by addon | Native first creation; addon attachment completes owned panel; drag/resize native | Portrait, title strip, NineSlice | Missing | Explicit shell chrome profile only while validated addon attached; no recursive native scan, no geometry change. L/C/R |
| Title/close/drag/resize; Browse.ConfigureFinderLayout | Native title/close, addon drag handle and resize edges | Show/resize; no destruction | Classic portrait/borders; functional grip | Missing | Preserve title/icon and resize hit areas; flatten frame chrome, clean close control. C/S |
| Native search; Browse.LayoutBrowseControls | LFGBrowseFrame.CategoryDropdown/ActivityDropdown/RefreshButton/OptionsButton | Native dropdown state/generators retained | Copper fields, refresh/gear icons | Missing | Explicit four-control profile and owned menus; preserve arrow/icon/state; no native row traversal. R/C |
| Enhanced search action; AutoSearch.AttachAutoSearch 146/370–420 | addon.BrowseLanguageRefreshButton, sibling anchored to stock RefreshButton | Constructed once, enabled/show state via SyncBrowseSearchButton | Square button textures and separate ARTWORK/5 16px refresh icon | Missing | Completed addon AttachAutoSearch post-hook; public Button styling with exact owned icon keep-key; no hook on search ticks or SyncBrowseSearchButton. S/D |
| Main panel; Browse.BuildPanel 2890–3240 | Tutorial context panel parent LFGBrowseFrame; raised +10 | Private permanent construction; source completed AttachFinderDragging hook | Opaque backing BACKGROUND on panel; BORDER atlas/gradient | Incorrect | Replacement backing directly on same raised panel, not lower child; retain cover contract. L |
| Header slice; Browse.BuildPanel | Exact two-anchor direct sibling referencing owned panel | Source OnShow/OnHide; gradient OnSizeChanged | OVERLAY7 header gradient | Partial | Exact source identity; matte direct texture in same frame layer. L/D |
| Top filters; Browse.MakeFilters/MakeClassBar/MakeLevelRange | panel.tutorialFilterTray, levelRange, owned children | Once; layout/selection updates | Gold rule, icon boxes, InputBox textures | Partial | Explicit filter surface, retain class/role glyphs and inclusion/exclusion marks; clean boxes and edit fields. S |
| Playstyle; Browse.MakePlaystyleFilter | panel.playstyleDropdown | Once, native SetupMenu/RegisterMenu | WowStyle1DropdownTemplate | Incorrect | Existing soft Dropdown design, full-size EUI chevron, no extra tiny textured button. D/S |
| Language; Browse.MakeSearchLanguageDropdown | panel.languageDropdown | Once; generated multi-select | Native field/menu checks | Partial | Same soft Dropdown + existing owned-menu helpers. S/R |
| Panes; Listings.CreateListingPane 1001 | panel.groups/players/whispers | Permanent panes; row high-water pool | No opaque body; relies on main backing | Partial | Explicit opaque backing contract at main; matte pane/filter surfaces; no per-update cover creation. L |
| Pane headings/sort; Listings.CreateListingPane; Browse.MakeColumnHeader | pane.header + GetTutorialHeaderTargets level/role controls | Header collapse and sort direction updates | Collapse atlas, text-only sort buttons with arrow child | Incorrect | Flat heading plate; sort remains text-only, no boxed generic buttons; preserve +/- and sort direction. S |
| Pane filters; Browse.MakeGroupRoleFilters/MakePlayerRoleFilter | pane.filterBar, role dropdown/owned icon buttons | Native state painting on filter changes | Brown panel and role-box textures | Partial | Matte plate and restrained neutral borders; retain native selected/disabled semantics and role art. S |
| Listing rows; Listings.MakeListingRow/SetListing | Button with ActivateListing/OpenContextMenu in owned pane | Created on pool growth; reused; metadata caching | fill, HIGHLIGHT hover, selection, marker, rule, class text/role/status art | Intentionally native (too broad) | Preserve native row geometry, colors, alpha, selection and contact artwork; style decorative fill/hover/rule once; no SetListings hook. S/D |
| Listing actions; Listings.MakeInvite/MakeRequestButton/MakeDeleteWhisper | Row-owned icon buttons | State/eligibility changes during row refresh | Plus/request/delete and feedback animations | Intentionally native | Remain native semantic art; do not hide actions or animation layers. S |
| Listing scroll; Listings.CreateListingPane | pane.scroll native Slider | Range/thumb/visibility updated by data/layout | Atlas thumb/track caps | Partial | Preserve native range/hit target; slim visual grip and neutral track, hide decorative caps only. L/S |
| Footer; Browse.BuildPanel | resultCount, tutorialOptionsButton, whispersButton, delistButton | Labels/status/glow refreshed by unread/listing state | Red/gold buttons, unread glow | Partial | Soft buttons, preserve unread/status glow and native label updates; no network/update hook. S |
| Right navigation; Browse.BuildPanel / RaidComp.AttachLauncherPlacement | Native ListingTab/BrowsingTab/WhoListingTab and owned panel.raidButton | Native SetChecked/icon state, addon raid launcher | LargeSideTabButtonTemplate frame + icon | Missing | Exact instances: matte plate, one accent selection line; preserve Icon/IconMask and native selection scripts. S/R |
| Conversations; Details.CreateListingDetails/CreateBrowseSidePanel | panel.details, whisperWindow; detached UIParent root | Permanent; native detachment, note/message/roster updates | Gradients/cards, buttons, input, scrolls | Partial | Direct matte surfaces; existing verified roots + owned controls, preserve roster colors, cooldown/status art. L/S |
| Notes; Details.MakeListingNoteCard | SetNote/RefreshNote owned card | Detached/reused for current listing | Native dark card/editor | Partial | Independent root retained through detachment; no data/font/cursor writes. D |
| Group roster/location; Details.MakeGroupRoster | Owned dynamic rows/cells under drawer | Grows/reuses rows; location cooldowns | Class/role/proximity/status icons | Intentionally native | Semantic cells/native values stay; surrounding matte surface, no whole-tree data callback. S/D |
| Options; Options.BuildWindow/Show | LFGEnhancedOptionsFrame | Five permanent pages; page visibility | Backdrop, header/cards, navigation, dropdowns, checkboxes, editors | Partial | Consistent shell/cards/buttons/compact checks; previews/semantic validation stay; no root boxed-everywhere treatment. L/S |
| Appearance previews; Options.BuildWindow | preview/selected children | Selection reflects native theme (reload) | Screenshot textures + selected checks | Intentionally native | Preserve preview artwork, style only surrounding owned chrome. S |
| Options reset confirmations; Options.BuildWindow | StaticPopup IDs LFGHOWITSHOULDBERESETALL/RESETSIZE | Shared frames reset/reused | Native dialog | Intentionally native | Existing ownership-aware shared dialog support if exposed; otherwise native with explicit reason, never global popup scan. R/C |
| Raid composition; RaidComp.Build/Show | LFGEnhancedRaidCompFrame, toolbar, name input, cards | Permanent planner; frequent Refresh paints semantics | Dark/brown chrome; slot/class/spec/coverage colors | Partial | Matte shell/toolbar; exclude slots/specButtons/coverageRows/ghost; preserve drag/drop/selection/rename. S/C |
| Raid share menu; RaidComp.ShowShareMenu | self.shareMenu, owner shareButton or frame | MenuUtil context menu each open | Native menu | Partial | Bind actual owned menu after completed ShowShareMenu; no global MenuUtil hook. R/D |
| Raid import/whisper confirmations; RaidComp.Build/RequestImport/PromptWhisperShare | Shared StaticPopup IDs LFGEnhancedRaidCompImport/Whisper | Shared/recycled; data identity guards | Native dialog/input | Intentionally native | Shared confirmation reuse requires verified temporary restoration; keep native absent safe integration. R/C |
| Native creation; CreateListing.Attach/Refresh | LFGListingFrame.CategoryView/ActivityView/LockedView | Native category/ScrollBox factories; target later styling | Addon BACKGROUND7 gradient and private border children over borrowed controls | Missing | Explicit known page/field/footer profile; native rows via supported view callback only if available; retain category artwork and validation. R/D/C |
| Creation fields; CreateListing.StyleFields | PlayStyleDropdown, VoiceChatDropdown, LevelRangesCheckbox, Comment.EditBox | Page show, size, native selected updates | Native dropdown/check/input | Missing | Explicit controls, unchanged input geometry/focus; shared owned-menu registration by verified page boundary. R/S |
| Native Who; WhoList.Attach/Build | Who.view.frame owned tray on LFGWhoListFrame | Lazy page OnShow; native ScrollBox rows unchanged | Owned filters plus native results | Partial | Owned tray and exact native input/dropdown/refresh profile; native result text/status remains. R/D |
| Invitations; InvitePopup.CreateView/Attach | Private owned panel under native LFGInvitePopup / StaticPopup PARTY_INVITE | Target reversible private native override; protected actions/timeouts | Gradient, private backdrop, roster, native role/accept/decline | Intentionally native | Keep private shared/protected invitation surfaces native; no unverified subtree claim or secure mutation. R/C |
| Controller UI; Gamepad.ShowSettings/OpenKeyboard/ShowActions/ShowBindingConflict | Exact named owned UIParent windows | Lazy; native input binding/state behavior | Backdrop/keys/buttons | Partial | Same matte surfaces and controls; secure bindings/focus rings native. D/C |
| Tutorial; Tutorial.CreateUI/Start/Next/Back | Named owned bubble; separate dim/spotlight/input blockers | Lazy; source OnUpdate drives placement | GlowBox border/arrow, marker highlights | Partial | Bubble chrome only; preserve tutorial focus/spotlight/arrow meaning and input shields. D/S/C |
| What's New; WhatsNew.TryShow | LFGEnhancedWhatsNewFrame | Lazy; account seen-state owned upstream | Backdrop and text/buttons | Partial | Matte shell/controls; original content and read state untouched. D |
| Minimap; Appearance.CreateMinimapButton | Addon-owned icon | Native click/drag/tooltip lifecycle | Logo/minimap border | Intentionally native | Placement/art/drag unchanged. S |
| Tooltips; Browse/Details/Appearance/RaidComp | LFGEnhancedBrowseTooltip or shared GameTooltip | Content rebuilt; native cursor handling | Icons/links/class/rarity text | Intentionally native | Preserve semantic tooltip content and target-owned cursor behavior; no shared tooltip hooks. R/S |
| Tooltip build chips; RaidCompTooltip.Panel | Owned preview panels inserted into shared tooltip | Rebuilt with current build/spec tooltip content | Class/spec/coverage presentation | Intentionally native | Semantic tooltip content, not a missing utility window; no shared-tooltip traversal. R/S |

Other source files are data/business services, not missing windows:
Filters, Locale, Theme, ActivityAliases, WhisperInbox, RosterWho, Requests,
ActivityMenu, ZoneConnections, DungeonLocations, SubzoneLocations,
InstanceLocations, ActivityProximity, InviteContext, InviteLayout, RaidCompData,
RaidCompPlan, RaidCompShare, RaidCompChat and RaidCompTooltip. ActivityMenu creates
descriptions for native fields, handled through verified owner registration.
Bindings.xml defines commands, not UI frames; the TOC creates no XML window.
Texture assets include previews, class/role/contact/status glyphs and sort/resize
art; none are replaced wholesale or globally suppressed.

## Initial adapter defects and design plan

1. **Cover contract broken:** BuildPanel's backing intentionally covers native
   results at browse+10. Initial Chrome hides it, then Surface creates a child
   at panel level minus one. Native rows at that level or above can show through.
   The test must model native row text at the intermediate level and require the
   new opaque backing to remain on the raised panel itself.
2. **Discovery scope confused with styling scope:** rejecting every native host
   was safe against broad scanning but omitted the source-verified host chrome
   and native selectors the addon deliberately retains. Use explicit borrowed
   profiles only after validating the attached two-pane contract.
3. **Backdrop inference misses real fill-only frames:** pane filter bars and
   owned main filter tray use textures without backdrops. Mark those exact
   published instances as decorative surfaces; do not turn all frames into panels.
4. **Generic dispatch boxes text headings:** header/sort controls need their own
   treatment. Do not box every Button containing a FontString.
5. **Dropdown glyph mismatch:** the custom 12px chat-scroll asset is not EUI's
   dropdown chevron. Reuse the same soft Dropdown helper as LFG Forever.
6. **Semantic exclusion too broad:** preserve row fields/actions but refine
   source-identified decorative row layers once. Class/role button fill/border
   is state-bearing; use narrow neutral chrome treatment without altering native
   selection values, exclusion slashes, eligibility alpha or class icons.
7. **Secondary completeness:** preserve already covered roots; explicitly cover
   creation controls and raid share menu. Shared/private secure dialogs remain
   native with documented ownership limitations, not an invented global fix.

Implementation must preserve the native two-column geometry and source scripts.
Use existing public EUI primitives, theme colors and project soft controls.
No new shared helper, frame-wide polling, setter hooks, recurring discovery or
data-path restyling. Tests must compare native, frozen f92eeb1 and revised adapter,
including intermediate-layer native text, first/lazy appearance, row reuse,
disabled/combat recovery, menu isolation and bounded mixed-cycle resources.

## Final status and validation

### Rendering cause

The pinned EUI WindowEngine ResolveTheme (line 69) sets panel alpha to **0.92**
and inset alpha to 0.85. Panel() uses those tokens. The initial adapter replaced
the target's explicitly opaque Browse backing with Panel() on a child one level
lower. It therefore changed **both opacity and ordering** of a surface whose
source comment explicitly requires masking native results. At 0.92 alpha, 8% of
underlying content can contribute even when other ordering is favorable.

The revised backing is a direct BACKGROUND texture on the original raised owned
panel, uses the public theme RGB and alpha 1, and follows the original anchors.
It replaces the original cosmetic backing instead of hiding native data or
putting a new high-level overlay over current rows. Row alpha/eligibility remains
under upstream control. The original source cover contract and the previous
adapter's deviation are verified; exact live native frame levels and final
rendering still require in-game confirmation.

### Plan amendment: private invitation completion

Further inspection established an independently usable source signal:
InvitePopup.CreateView calls the addon-specific Gamepad:RegisterRoot with label
"Group invitation", priority 75, after constructing its private child. The
adapter now observes only that completed child under LFGInvitePopup or one of
the four native StaticPopup instances. The native parent, role selectors and
Accept/Decline controls are never included in the observed root. Protected
children/parents are rejected. The source-owned tooltip-border child is stripped
without giving an edge-only frame an opaque fill.

This improves on the original inventory's conservative invitation exclusion.
The fixture executes the actual addon-specific registration contract with native
invite services isolated; it does not send, accept or decline an invitation.

### Final coverage matrix

| Inventory components | Final classification | Deliberate boundary / validation |
| --- | --- | --- |
| Host window, title strip, portrait chrome, close | Skinned | Explicit known host only; title and all anchors/scripts retained |
| Native animated portrait/input identity | Intentionally native | Upstream includes it in native navigation; keep its art and hit area together rather than leave an invisible control |
| Dragging, resizing, geometry | Intentionally native | No hit regions, dimensions, drag/resize logic or native limits changed |
| Category/activity fields and settings/refresh controls | Skinned | Exact borrowed controls, full-size public EUI dropdown chevron; functional icons remain |
| Enhanced AutoSearch refresh action | Skinned | Source-published owned sibling; icon explicitly preserved through public Button keep list; no per-search cosmetic callback |
| Main Browse/header slices | Skinned | Direct opaque cover at source level, matte theme RGB, no lower-child masking |
| Top filter tray and pane filter bars | Skinned | Published owned instances explicitly classified; no generic all-frame fill |
| Class/role filters | Skinned | Decorative border restrained; native icons, selection/exclusion/disabled indicators retained |
| Playstyle/language/role menus and fields | Skinned | Same soft Dropdown and owned menu helpers as LFG Forever |
| Groups/Players/Whispers headers and sort controls | Skinned | Flat plate; text-only column controls stay borderless and retain sort arrows |
| Row fills, hover and separators | Skinned | Once per row generation; no hooks on SetListings/metadata/ranking |
| Row names, role/status/class icons, action/selection/eligibility states | Intentionally native | Source refresh/fade/click handlers remain authoritative; text RGBA and click identity asserted |
| Pane scrollbar artwork | Skinned | Native geometry/range/wheel/drag behavior retained |
| Settings/whispers/delist footer controls | Skinned | Native unread glow and labels remain; public Button styling |
| Four right-side navigation tabs | Skinned | Matte background and accent selection line; original icons/masks and SetChecked preserved |
| Conversations, detached notes, whisper surfaces | Skinned | Existing independent roots; input/text/cooldown and roster semantics retained |
| Group roster/location content | Intentionally native | Owned surrounding panels skinned; class/proximity/cooldown/status data not restyled |
| Five-page options, cards, navigation, message editors | Skinned | Exact anonymous header profile; previews and validation colors remain native |
| Appearance preview graphics | Intentionally native | Illustrate the target's own selectable styles; not ordinary control chrome |
| Raid planner chrome, toolbar and rename input | Skinned | Slot/spec/coverage/ghost canvases excluded |
| Raid assignments and meaningful class/spec/coverage colors | Intentionally native | Drag/drop and assignment state remain unchanged |
| Raid sharing menu | Skinned | Completed addon-specific ShowShareMenu observation; no global MenuUtil interception |
| Reset/import/whisper confirmation dialogs | Intentionally native | Shared StaticPopup reuse; no public per-invocation styling/restore boundary used here |
| Listing creation pages/fields/footer and fixed role checks | Skinned | Exact known pages/fields; source's own private border shape identified narrowly |
| Dynamic native category/activity rows and their item/check artwork | Intentionally native | Native ScrollBox ownership/pooling and semantic warning/selection behavior; no persistent per-row EUI registrations |
| Who filter tray and known input/dropdown | Skinned | Native Who result rows remain untouched |
| Private invitation child | Skinned when nonprotected | Completed source registration; secure/native parent and actions excluded |
| Native/protected invitation surfaces and controls | Intentionally native | Protection/ownership boundary; protected private child also remains native |
| Controller auxiliary windows | Skinned | Native secure bindings, focus rings and input behavior untouched |
| Tutorial bubble | Skinned | Native spotlight/dim/input shield/arrow placement and updates retained |
| What's New window | Skinned | Original text, images, arrows and acknowledgement remain; actual constructor executed |
| Minimap, shared tooltips, preview/status/feedback animations | Intentionally native | Semantic artwork, native positioning and callbacks retained |
| XML windows absent from archive / nonexistent features | Not applicable | Bindings.xml contains commands, not window templates |

No whole subsystem is declared complete solely from styling its root. Shared
confirmations and native/protected controls are deliberate exclusions, not
silently missed children. Remaining unresolved gate: real first-frame rendering,
glyph/font metrics, native secure input and gameplay interactions require the
user's in-game review.

### Architecture and regression isolation

Only the target adapter changes at runtime. LFG Forever, Widgets, Scoped, Menus,
Core, settings/defaults, catalogs, TOCs, version and release notes remain
byte-for-byte as in the initial candidate. The existing public soft primitives
are reused. Panel inference now uses the production HasPanelBackground guard;
an empty backdrop cannot become a panel, while an explicit, source-verified
Options.Card inset fill is handled separately.

New discovery remains addon-specific. The existing RegisterRoot callback observes
the verified invitation child; no global constructor/menu hooks are added.
Navigation adds one SetChecked post-hook per exact side tab and performs only
bounded texture/state work on actual toggles. Window profiles cache their
completed generation, so normal reopen paths do not rescan native pages.
New source rows are observed through existing completed addon control registration.
No styling is attached to list refresh, filtering, ranking or gameplay ticks.

### Test methodology and limits

The runner pins native 1.9.24, initial f92eeb1 and revised adapter; it uses at
least five fresh matched trials per main configuration plus original/dark/classic
themes and late activation. It executes actual Options, Gamepad, Appearance,
Details, Listings, CreateListing, Tutorial and What's New constructors and
native filter functions. Browse's private assembly and invitation services use
source-verified shapes/contracts rather than live matchmaking or private upvalues.

The test executes exact public Panel/EditBox/Checkbox/Dropdown bodies from pinned
EUI v10.2.3; lower rendering services and Button/Shell endpoints are modeled.
Object/hook/heap results consequently describe the hosted fixture, not exact live
EUI allocations or WoW FPS/taint safety. Native/high-level UI animations in the
source are not advanced by a fake wall clock.

Coverage includes a negative raised-cover assertion (initial candidate fails),
actual initial menu predicates, navigation icon/state isolation, inner checkbox
identity, class-text/click identity, inactive alpha, zero/small/large list
recycling, late children, legitimate children inside edge-only containers,
private versus foreign/protected invitation roots, themes, scale/dimensions,
combat recovery, disable/re-enable and direct warm OnShow no-write/no-traversal.

Workloads: cold activation/first options open, 1,000 window/menu/navigation/group
and player list/filter/large-list operations, 100 complete theme changes, and
5,000 mixed cycles per independent trial. GC is paused per measured batch and
collected afterward; temporary heap growth is not retained growth. Large-list
first use may grow the upstream row high-water pool, then stabilizes.

Machine-readable before/after timings, ranges, allocations and resource totals
are recorded in LFG_HOW_IT_SHOULD_BE_EVIDENCE.json and CI trial artifacts.
The full suite and exact package/CI results are recorded in the PR after checks
finish; optional-source skips are distinct from passes.

### In-game review by subsystem

1. **Cold Browse/reload:** inspect full outer shell/header, side tabs and icons;
   native category/activity, playstyle/language fields and arrows should match.
2. **Cover/rows:** put text-heavy UI behind the finder; inspect both columns at
   top/bottom and during scrolling. No native results should bleed through.
   Inactive/delisted rows should still be dim; class/role colors remain native.
3. **Filters/listings:** vary categories, activities, role/class/include/exclude,
   level ranges, search/languages; check zero/few/many results, hover, selection,
   sorting, collapse, invitations/actions and both scrollbars.
4. **Navigation/layout:** switch all tabs, raid launcher, native/owned views;
   toggle repeatedly, resize/drag/scale and reopen. Check icon art and click areas.
5. **Creation/Who:** roles, fixed checks, playstyle, level ranges, notes, voice,
   validation, native activity rows, Back/Post and Who filtering remain functional.
6. **Conversations:** select/send only safe test messages, detach notes/chat,
   inspect history/rosters, selection/copy/focus, scroll and cooldown indicators.
7. **Raid planner:** toolbar/share menu, rename, slots/specs/coverage and drag/drop;
   shared confirmation dialogs deliberately remain native.
8. **Options/controller/tutorial/notice:** all pages, message editors, theme
   previews, keyboard/binding dialogs, tutorial callout/spotlights and notice art.
9. **Invitation:** inspect a legitimate test invitation; only the private owned
   panel should change. Native role/accept/decline and protected cases stay native.
10. **Safety/isolation:** themes, combat/recovery, disable plus reload; test with
    and without LFG Forever. Foreign menus and unrelated skins must be unchanged.

This remains a draft test candidate awaiting visual and functional approval.

## Final matched local results

Five fresh trials per main configuration; batch totals in milliseconds, median [minimum–maximum]. First Browse is the source-backed assembly fixture, not a live complete native constructor. Cold allocation fields are not measured; warm allocations use GC-stopped batches. The local CPU clock has approximately 1 ms resolution; zero is below resolution.

| Workload | Native | Initial f92eeb1 | Revised |
| --- | ---: | ---: | ---: |
| first_options_1 | 2 [1–2] | 8 [5–9] | 6 [5–10] |
| first_browse_assembly_1 | 8 [8–8] | 14 [12–15] | 15 [13–26] |
| options_open_1000 | 1 [1–2] | 65 [60–88] | 72 [68–77] |
| raid_open_1000 | 0 [0–1] | 135 [132–155] | 151 [144–166] |
| dropdown_open_1000 | 4 [3–5] | 19 [18–22] | 17 [16–22] |
| list_refresh_1000 | 290 [283–328] | 301 [290–325] | 297 [279–314] |
| player_refresh_1000 | 292 [276–312] | 313 [290–363] | 305 [281–367] |
| large_refresh_1000 | 856 [815–901] | 892 [832–952] | 870 [835–928] |
| filter_1000 | 240 [227–283] | 238 [230–294] | 238 [231–241] |
| navigation_1000 | 0 [0–1] | 0 [0–0] | 1 [1–2] |
| theme_100 | 0 [0–0] | 591 [568–698] | 796 [769–884] |
| mixed_5000 | 1625 [1545–1712] | 2675 [2563–2753] | 2822 [2733–3090] |

Revised versus initial: +7 microseconds per options opening, +16 microseconds per raid opening; menu differences overlap ranges. Infrequent all-window theme changes add about 2.05 ms each in this model. Native list/filter ranges overlap substantially; there is no adapter hook on those updates. Mixed 5,000-cycle delta is 147 ms total, about 29 microseconds per mixed cycle. These are absolute hosted costs, not FPS predictions.

| Warm fixture resource | Native | Initial | Revised |
| --- | ---: | ---: | ---: |
| frames | 649 | 875 | 709 |
| objects | 3101 | 3660 | 3406 |
| textures | 1888 | 2215 | 2127 |
| fonts | 525 | 531 | 531 |
| hooks | 952 | 992 | 1006 |
| settled_growth_kib | 0.109 | 0.422 | 0.422 |

Counts remain constant through 5,000 warm cycles. Totals include source UI, native animations and adversarial test controls; they are not pure live skin allocations. The direct-layer design removes helper hosts compared with the initial model. Additional hooks are scoped to exact completed addon/native-control boundaries, not ordinary data ticks. No idle polling or recurring navigation work is introduced.

The full local suite passed 69 Lua specs; packaging validates 89 installable files, one EUIAddonSkins root. BugSack exact-source, Spy SharedMedia, Details native geometry/persistence and SPF external-source fixtures are conditional SKIPs in the general suite, not passes. Dedicated CI additionally executes both supplied LFG Forever builds and pinned new-addon/EUI source tests. No shared or unrelated runtime file changed.

Changed files relative to f92eeb1: EUIAddonSkins/Skins/LFGHowItShouldBe.lua; tests/lfghowitshouldbe_source_spec.lua; scripts/test_lfghowitshouldbe.py; this inventory/audit; LFG_HOW_IT_SHOULD_BE_SKIN.md (historical-note link); LFG_HOW_IT_SHOULD_BE_EVIDENCE.json (current matched evidence).
