# LFG How It Should Be: approved independent EUI skin

> Live review rejected this candidate on 2026-12-28. Historical hosted results below do not establish visual completeness. See [the live-evidence retry and unresolved creation issue](LFG_HOW_IT_SHOULD_BE_LIVE_RENDERING_RETRY.md).

Implementation base: investigation `2911945f283fb2de08c7769c38abe9d333cbacdd`; runtime comparison `1065988c9f0a387f95fbfada12c52c7d6928693a`. Target: exact v1.9.24 attachment, SHA-256 `f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c`. Client: Forever / Interface 16001. EUI API fixture: v10.2.3 `c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a`. Version stays 1.7.1. Draft PR #125 awaits in-game visual and functional approval.

## Approved behavior

The existing LFG How It Should Be skin toggle is the **only** activation setting. No additional appearance selector, native theme entry, first-use marker, preference migration or reset is introduced. Original, Dark and Classic continue to be valid native choices with their original reload/cancellation rules. With this skin enabled, qualified cosmetic surfaces use the active EUI panel/accent colors irrespective of the selected native profile. With it disabled before activation, no adapter cosmetics are created. Disable/reload restores native presentation; removal cannot leave an invalid native theme ID because the adapter never writes one.

This supersedes the earlier feasibility report's proposed additional EUI appearance preference. The [native theme investigation](LFG_HOW_IT_SHOULD_BE_THEME_FEASIBILITY.md) remains historical evidence: native registration is still unsupported and is not attempted. The target's own files and palette factories are untouched.

LFG Forever is the design reference: neutral matte fills, restrained hover and separators, dynamic accent details and preserved semantic content. Its layout, runtime and ownership model are not copied or modified.

## Verified causes and implementation

The prior source inventory remains applicable. The important distinction is that target-created artwork can sit on **native controls**; that does not make the controls or their menu/search data addon-owned.

| Source path / constructor | Remaining inconsistency | Correction / boundary |
| --- | --- | --- |
| Theme.lua; Options.GetTheme/SetTheme; Browse.BuildPanel | Constructor branches differ between Original, Dark and Classic; colors/templates are cached and native changes require reload | Do not patch the registry or force a profile. Reapply the same EUI cosmetics at verified construction/theme lifecycle boundaries in each fresh profile |
| Browse.BuildPanel upper sibling, raised panel/backing/filter surfaces | Original warm gradient, Classic stone atlas and cached source colors | Retain 1065988's exact upper OVERLAY/7 replacement and raised opaque body backing; do not lower masks or change native dimensions |
| Browse.MakeFilterButton / MakeClassBar / MakeRoleBar | Native state painting uses profile-dependent fill colors | Retain verified neutral centers/hover, native state-colored edges/slashes/checks/icons and disabled alpha; no setter hooks or per-filter repaint callback added |
| CreateListing.Attach, around 750 | Independent target-created BACKGROUND/7 warm main-window gradient, inset (8,-25)/(-8,8) | Identify this exact region on the known native host, fade it and create one reusable opaque EUI fill at its original layer/anchors |
| CreateListing.StylePanel, 239+ | Target-created page papers and edge-only child borders, independent of palette | Existing direct page surfaces remain; suppress only verified Tooltip-Border/8 edge children anchored to the known page |
| CreateListing.StyleButton / Details.MakePanelButton | Target-created paper/highlight/pressed/disabled art on native category/footer buttons; Classic uses stock red assets | Identify the target's separate caption plus source-shaped paper/edges. Replace only that paper/hover and suppress its heavy state art; preserve native label/icon alpha feedback and callbacks. Do not pass these native buttons through generic Button/menu dispatch |
| CreateListing.StyleCategoryCard, 159+ | Warm paper, text shades and gold decorative next arrow on each native category | Keep the full target-created illustration, native Icon/Cover hidden as upstream intended, all dimensions/anchors and native arrow shape. Suppress qualified warm BG/2 shades; accent the target caption/arrow and add a neutral BG/0 plate/hover |
| CreateListing.StyleFields / StyleActivityRow / native listing mixins | Native Playstyle/Voice/Group Role dropdowns, activity data/selection/validation and navigation | Retain the protected-menu exclusion and native operations. Existing safe comment/role-check cosmetics remain; do not claim activity rows or dropdowns as owned just because the target styles text |
| AutoSearch.AttachAutoSearch | Owned refresh glyph previously present at alpha 0 | Preserve 1065988's source-icon restoration and public Button keep list. No new alpha enforcement, state override, timer or search hook |

The current adapter does not read or write native theme preferences and does not invoke native theme application. It cooperates with the lifecycle by handling the source's construction variants and letting reload rebuild them normally. It does not fight a hypothetical live palette-reapplication loop; none exists in 1.9.24.

### Completed-construction boundaries

Existing object-specific post-hooks on `app.CreateListing:Attach` and `:Refresh` now call the **creation-only** cosmetic routine. The old callback invalidated native page state and called full `Discover`, including unrelated roots/raid exclusions. Removing that broad work is justified by the newly completed creation path; ordinary Browse list/filter updates still have no new skin callback.

Two instance-specific hooks observe the exact native **CategoryView OnShow and OnSizeChanged**, appended after the target's existing handlers. These are cosmetic completion/layout boundaries, not search/category-pick/Post callbacks. There are no new global hooks or constructor replacements and no hooks on native dropdown registration. The creation routine iterates the known small `CategoryButtons` list and known page/footer objects; it never recurses the native window or activity viewport.

Per-control caches use generation, region/child counts, scale and caption identity. Unchanged controls skip region traversal and cosmetic writes. New/lazy source parts are discovered when counts change; existing source borders restored by a scale/layout change are checked at the completed page boundary. Added textures are reused. Weak category bookkeeping is bounded by the native category/footer pool; removed/reparented controls release their cosmetic ownership, and protected/forbidden controls are skipped. No listing-row references or per-row caches are added.

## Creation workflow coverage

| Stage / component | Ownership / resulting treatment | Behavior retained |
| --- | --- | --- |
| Main listing host and header | Native host; qualified target inset gradient replaced; existing shell/header treatment retained | Drag/resize/placement/title/close and native frame levels unchanged |
| Role selection area / large Tank, Healer, Damage icons | Native controls/icons; existing narrow checkbox styling and source-owned backing | Native roles, checked/disabled states, interactions and icon dimensions |
| Additional grouped-role / friendly/status controls | Native semantic controls; existing supported cosmetics only | Group-role dropdown remains outside menu styling; status art/validation native |
| Category chooser | Native button array; target-created caption/card paper/border/shades/arrow qualified independently | Native category IDs, handlers, tooltip/action logic, stacking and hit areas |
| Dungeons / Raids / Quests & Zones / Battlegrounds / Custom | Same source category constructor; all five cases executed in fixture | Actual availability/enabled state remains client-driven; not all categories must be available to every character |
| Category illustrations | Target's BG/1 full native atlas illustration preserved | Aspect ratio, complete artwork and source enabled/disabled alpha |
| Category arrow/caption | Original target-created shape/caption; EUI accent | Native disabled alpha, label content and navigation callback |
| Category/Activity/Locked pages | Target papers and exact private edges suppressed; opaque EUI surroundings | Native page switching/restrictions and all view state |
| Back / List Self / edit action | Existing native button, source-created paper/caption styled; no generic native-button enrollment | Original button functions, text mirroring, validation, dimensions, nil-containing returns |
| Activity tree / rows / level ranges | Native viewport/rows/check states/scrolling remain native; surrounding page styled | Source text formatting/layout, activity selection and restrictions |
| Playstyle / Voice Chat / native Group Role menus | **Excluded for security/ownership** | Original menu generation, descriptions, callback closures and selected values |
| Note/description editor | Existing safe input surface retained; source text/focus logic untouched | Typing, caret, instructions, focus handoff, edits and native note content |
| Listing creation / editing / cancellation / confirmations | Native workflow; no API replacement or live network action sent by tests | Native Create/Update/Remove behavior, role/pick state and shared dialogs |
| Optional Mastercraft category integration | Separate addon/banner and its art remain native | Its placement/behavior is not claimed or re-skinned |

The target's private `styledButtons` / `styledPanels` maps are not inspected. `StyleNativePanelButton` is not recalled merely to retrieve its result, and its function is not replaced/wrapped. Qualification uses the exact public native category/footer instances, the source-created caption distinct from the native FontString, source paper anchors/layers and known edge geometry. EUI-owned decoration is excluded through existing `art` ownership. Unexpected/secret backdrop values are rejected. Unknown shapes stay native rather than expanding ownership heuristically.

## Whole-interface final matrix

| Subsystem | Final coverage | Notes |
| --- | --- | --- |
| Browse shell / upper header / body / filter tray / footer | Supplementary EUI styling | Existing opaque mask and 1065988 improvements preserved under all profiles |
| Groups/Players/Whispers headers / sorting / collapse | Supplementary EUI styling | Existing matte shade/separator; sort/collapse functions and column geometry retained |
| Class/role filters and owned Playstyle/Role/Languages fields | Supplementary EUI styling | Existing compact visuals and native state semantics; owned menus only |
| Enhanced refresh / Settings / footer actions | Supplementary EUI styling | Existing icon keep/restoration, unread glow and native actions |
| Group/player row content, eligibility, status and class/role art | Intentionally native | No brightening inactive/delisted rows or changes to semantic colors |
| Rows / scrollbars / pane hover | Existing supplementary styling | No new per-data-update work or geometry changes |
| Right-side navigation symbols | Intentionally native artwork, existing matte surrounds | Baked icon framing is not cropped or replaced |
| Listing main/page/card/footer decoration | **Expanded supplementary EUI styling** | Complete source-backed category workflow rather than root-only background |
| Native activity content, role semantics, protected menus and actions | Excluded for security/ownership | Native search/listing state remains authoritative |
| Settings pages / native previews / message editors | Existing supplementary styling; previews native | Exactly three native profiles remain selectable; no extra appearance option |
| Conversations / whispers / detached details / roster drawers | Existing supplementary surfaces | Source semantic content, links, messages, cooldowns and fonts preserved |
| Raid planner / toolbar / owned share menu | Existing supplementary styling | Assignment slots/spec/coverage/ghost/drag states deliberately native |
| Who / group management | Existing owned filters/surfaces; native data/actions excluded | No new native-menu enrollment |
| Tutorial / notice / controller auxiliary windows | Existing supplementary styling | Native spotlight/focus/meaningful art retained |
| Shared confirmations / protected invitations | Intentionally native / excluded | No global popup or secure-data modifications |
| Fourth native theme / palette registration / extra selector | Not applicable | Explicitly superseded by approved Approach C |

This is not a claim that every pixel is EUI-owned. Excluded native dropdowns, semantic graphics, activity controls, shared dialogs and optional foreign UI can retain native/profile differences. Full live rendering and all client-dependent category availability require user review.

## Enable, disable, reload and removal

| Configuration | Validated contract |
| --- | --- |
| Enabled + Original / Dark / Classic | Same EUI mask/card/accent path; source shapes for all three profiles tested |
| Disabled before activation + each profile | Definition registered but factory not installed, matching existing Core gating; source native appearance/objects/hooks retained |
| Disable after activation | Tracked source alpha, border backdrops, caption/arrow colors restored and added art hidden |
| Re-enable | Source pieces suppressed again; same skin textures/hooks reused |
| Native profile change + reload | Fresh native palette/constructor state receives the same EUI treatment; native saved theme remains unchanged |
| EUI accent/theme change | Existing generation callback recolors known art only; no native palette writes |
| Combat / missing / protected UI | Existing deferral and guards retained; no protected action workaround |
| Uninstalled | No native theme ID/marker/preferences written; source startup remains native |

**Disable/reload is the supported full-native visual transition**, as allowed by the request and existing project lifecycle. Immediate restoration tests cover this adapter's tracked art; they do not claim that every internal EUI primitive can be globally “unskinned” without reload. Other independently installed EUI/Blizzard skins remain outside this adapter's ownership. No upstream or EUI settings are changed to enforce appearance.

## Validation and methodology

The dedicated source runner verifies the exact ZIP and EUI source hashes. It executes real target Options, Appearance, Details, CreateListing, Listings, Raid/UI and other existing constructors. The native creation fixture now supplies five real category cases, separate native and target captions, role/friendly/group controls and native action callbacks, so the actual upstream creation painter runs instead of an empty category list. Public EUI Button bodies and actual native responder/menu contracts remain covered.

Tests include all three profiles enabled and cold-disabled, late installation after creation already exists, first/warm opens, category navigation, original illustration preservation, source disabled alpha/captions, original callback identity/returns, scaled borders, reparented/late categories, secret backdrop fields, appearance changes, disable/re-enable restoration and unchanged native theme preference. Tests execute fake action callbacks in isolation; they do not create or edit a live group listing.

Stress includes 5,000 mixed Options/Raid/Browse/menu cycles and a separate 5,000 creation refresh/navigation/theme cycle workload after warmup. No object/hook growth and bounded settled memory are asserted, including the late category high-water case. Cold construction and native UI high-water allocations are distinguished from warm leaks.

Negative regressions are retained: f92eeb1 fails raised masking; df056c8 fails the separate header/filter/hidden-glyph cases; **1065988 fails the new creation BACKGROUND/7 replacement/coverage assertion**, while the candidate passes. b45ba3c still fails native menu ownership; the runtime baseline and candidate pass. Native Category/Activity and creation/Who dropdowns are never enrolled; no search callback or protected menu description is modified.

Native Theme registration feasibility probes still pass and document why a fourth theme is not registered. General Lua regressions and package checks run in addition to the dedicated source tests. CI also runs both supplied LFG Forever builds. Optional general-suite external-source skips remain skips: BugSack exact-source navigation, Spy SharedMedia, Details native geometry/persistence and SPF external-source suites. Hosted fixtures do not certify live taint safety, FPS, real font metrics or screenshot rendering.

## In-game review checklist

1. Enable the existing skin toggle and reload. Test Original, Dark and Classic using the target's native Reload UI action; closing its settings normally cancels a pending native choice. Each profile should retain its selected value while qualified surfaces look EUI-styled.
2. Browse: inspect upper header/filter tray/panel/footer consistency, no underlying result bleed-through, class/role include/exclude/disabled/hover states, Groups/Players sorting/collapse and both lists/scrollbars.
3. Refresh: inspect the original glyph enabled/disabled, press/release movement, language changes and repeated opening. Native cooldown/search availability must remain authoritative.
4. Creation: roles/checks, every available category, original full illustrations/arrows, hover/disabled captions, Back/List Self, activity selection, ranges, notes, Voice Chat, editing and cancellation. Check source layout while resizing/scaling; no clipping or smaller hit areas.
5. Security: repeat Dungeons -> another category -> Dungeons, activity selection/reset and normal search after a fresh reload and combat recovery. Confirm no ADDON_ACTION_BLOCKED. Native excluded dropdowns deliberately retain native styling. Repeat with LFG Forever absent/present if coexistence is supported.
6. Secondary UI: Settings/editors/previews, conversations/whispers/detached notes, Who filters, Raid planner/share menus/assignment drag/drop, tutorial/notice/controller windows and confirmations. Semantic art and shared dialogs must remain intact.
7. Disable + reload under each native profile; compare native appearance and preferences. Re-enable + reload, change EUI accents and reopen repeatedly. No stale/duplicate decorations or preference resets should appear. Removal should likewise leave a valid native profile.

Await visual and functional approval. No merge, tag, publication or version bump.

## Final hosted measurements (2026-12-27)

Five independent fresh Lua states per Original configuration, identical exact-source workload, Windows portable Python 3.12.8 / Lupa 2.6 / Lua 5.4. Dark and Classic each repeat the same correctness/stress workload once; this is not five-trial statistical performance evidence for those profiles. Timings are process CPU milliseconds, median [minimum–maximum], with approximately 1 ms local clock granularity. A zero cold activation reading is below that clock resolution, not proof of zero work. Source generation and renderer-facing calls are simulated; no live search, posting or invitations occur.

| Workload (total repetitions) | Native | 1065988 | Approach C |
| --- | ---: | ---: | ---: |
| activation_1 | — | 0 [0–1] | 0 [0–0] |
| first_options_1 | 2 [1–2] | 6 [6–6] | 6 [6–6] |
| first_browse_assembly_1 | 8 [7–10] | 15 [15–16] | 16 [15–17] |
| options_open_1000 | 2 [1–2] | 65 [65–68] | 66 [64–67] |
| raid_open_1000 | 0 [0–1] | 129 [128–146] | 128 [126–134] |
| dropdown_open_1000 | 3 [3–4] | 15 [15–15] | 15 [14–17] |
| list_refresh_1000 | 271 [264–297] | 272 [268–321] | 266 [263–292] |
| player_refresh_1000 | 271 [262–274] | 281 [274–309] | 289 [269–305] |
| large_refresh_1000 | 775 [771–814] | 782 [767–858] | 781 [766–804] |
| filter_1000 | 219 [205–230] | 216 [205–246] | 211 [207–220] |
| creation_refresh_1000 | 196 [193–206] | 605 [591–663] | 310 [307–320] |
| category_navigation_1000 | 185 [178–197] | 224 [219–259] | 296 [291–298] |
| navigation_1000 | 1 [0–1] | 2 [1–3] | 1 [1–2] |
| theme_100 | 0 [0–0] | 756 [741–829] | 759 [741–765] |
| mixed_5000 | 1474 [1433–1577] | 2597 [2557–2954] | 2549 [2524–2559] |

The full-window work previously triggered by completed creation refresh is narrowed to the actual creation objects. In this fixture, 1,000 creation refreshes fall from 605 to 310 ms (−295 ms, −48.8%; 0.310 ms per candidate call). Added category cosmetics/layout checks cost 296 versus 224 ms per 1,000 category navigation operations (+72 ms, +32.1%; +72 μs per operation). This is event-driven UI work, not an idle/gameplay update. Theme totals (759 versus 756 ms per 100) overlap measured variation; no improvement/regression claim is made for those small differences. Mixed totals also overlap. Group/player refresh loops have no added adapter callback; observed timing differences there are noise, not an optimization claim.

| Representative temporary heap delta (KiB, no-GC batch) | Native | 1065988 | Approach C |
| --- | ---: | ---: | ---: |
| creation_refresh_1000 | 16086.188 | 20695.961 | 17414.555 |
| category_navigation_1000 | 14149 | 15438.125 | 15399.156 |
| list_refresh_1000 | 4230.438 | 4230.375 | 4230.375 |
| theme_100 | 0 | 9014.469 | 9259 |
| mixed_5000 | 31414.695 | 35203.82 | 35203.82 |

These deltas include the native source, fixture instrumentation and short-lived callback tables; they are allocation-churn estimates, not real-client allocation rates. Creation refresh churn drops by approximately 3,281 KiB per 1,000 in this fixture; category navigation churn changes by −39 KiB. Theme churn increases by approximately 245 KiB per 100 to service the new surfaces. No recurring list-refresh allocation was added. The larger-list test retains about 31.6 KiB once to reach the native row-pool high-water mark; it does not grow on repeated warm work.

| Original post-warmup fixture resources | Native | 1065988 | Approach C |
| --- | ---: | ---: | ---: |
| objects | 3246 | 3734 | 3741 |
| frames | 674 | 794 | 792 |
| textures | 1997 | 2359 | 2368 |
| fonts | 536 | 542 | 542 |
| hooks | 1008 | 1057 | 1059 |
| settled_growth_kib | -0.109 | 0.203 | 0.203 |

The candidate adds **nine reusable textures, no FontStrings and two CategoryView script hooks**, while avoiding two generic native-footer Button decoration frames. Hence total UI-object delta is +7 and frame delta −2. Counts include upstream/source and fixture hooks and therefore vary with native profile; the candidate increment is +2 hooks in each profile. No global hook, event subscription, timer or OnUpdate was added. Existing Attach/Refresh hooks are reused. The known-category loop runs only at creation completion, visibility/layout or existing EUI refresh; ordinary list refresh and closed-idle gameplay have no new callback. Existing event-driven theme/refresh callbacks remain installed as before.

Both the 5,000 mixed-module stress workload and additional 5,000 creation/theme workload assert stable warm object/hook counts. Extra creation stress reports:

- original: `CREATION_STRESS cycles=5000 extra_objects=0 extra_hooks=0 settled_KiB=0.711`
- dark: `CREATION_STRESS cycles=5000 extra_objects=0 extra_hooks=0 settled_KiB=0.930`
- classic: `CREATION_STRESS cycles=5000 extra_objects=0 extra_hooks=0 settled_KiB=0.617`

Cold-disabled registration exactly matches native object/texture/font/hook totals in all three profiles, with the native theme key unchanged. Tracked disable/re-enable art restoration, lazy sixth category, reparented controls, scale and secret-backdrop cases pass. Settled deltas under 1 KiB in these stress batches are bounded fixture/measurement residue, not a sustained growth trend. The five-trial source report and all resource/allocation data are retained in [machine-readable evidence](LFG_HOW_IT_SHOULD_BE_APPROACH_C_EVIDENCE.json).

Local full validation: **69 registered Lua specs**, production Lua compilation and packaging pass; package contains **89 files** in one EUIAddonSkins folder at unchanged version 1.7.1. Source-dependent general-suite skips listed above remain skips. Exact-source dedicated CI additionally runs both supplied LFG Forever builds, native ownership negatives and the 11 historical native-theme probes. CI and final artifact verification are linked from PR #125 after its final commit, rather than inventing a commit-dependent result inside this report.

## Exact change scope

- `EUIAddonSkins/Skins/LFGHowItShouldBe.lua`: creation-qualified artwork, bounded completion handling, caption/arrow restoration; existing Browse/security behavior retained.
- `tests/lfghowitshouldbe_source_spec.lua`: actual creation source fixtures, native states/callbacks, all-profile restoration, lazy/reparent/secret cases, extended stress.
- `scripts/test_lfghowitshouldbe.py`: pinned 1065988 comparison, separate df056c8 historical negative, creation negative and cold-disabled/late cases.
- This report and evidence JSON; historical feasibility report receives a superseding architecture notice only.

No shared helper, other skin, native addon/EUI source, catalog/settings field, release metadata or workflow is changed. The previous protected-action ownership exclusion remains intact. Verdict: **implementation candidate ready for in-game review**, not live-taint/rendering certification or authorization to integrate/release.
