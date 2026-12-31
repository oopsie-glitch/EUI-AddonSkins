# EllesmereUI 10.2.8 compatibility and architecture audit

Audit date: **31 December 2026**. Research only; no runtime changes authorized.

**Follow-up supersession:** [draft #127](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/127)
executes the real partial-initialization Shell paths. It establishes that moving
our completion flag cannot guarantee safe recovery. The user has explicitly
blocked that runtime correction pending a deterministic public upstream
contract. The original measurements below remain historical evidence; the
recovery recommendation is superseded by the [follow-up status](EUI_10_2_8_FOLLOWUP_STATUS.md).
No production runtime has been changed.

## Executive assessment

**Retain the current shared architecture. No new release-blocking 10.2.8
incompatibility was established. Prioritize permanent API-contract testing,
then consider a small error-recovery correction after approval.**

The public skin facade remains **API version 4**, with the same exports and
call signatures throughout the 27 inspected 10.x tags. The two relevant
10.2.8 engine changes improve native tab-owner selection and restricted border
script handling. They do not require a replacement for Scoped, Widgets or our
loader. The raised-decoration ownership correction in production remains
effective against the actual inspected Button/Panel implementations.

The completed Gargul correction is **already implemented in draft #122** and
passes an additional 10.2.8 source-backed run. It is not reopened here. It
demonstrates that an allowed Frame and a `.ScrollBar` name do not establish
the structural contract of a styling primitive. Other callers are exposure
paths requiring target-specific tests, not automatically broken skins.

One separate, controlled probe confirms a latent recovery weakness:
`H.Shell` records completion before the underlying call succeeds. A failed
call can therefore be skipped later. No additional live skin failure is
attributed to this behavior. It warrants a narrow proposed follow-up, not a
rewrite, broad exception suppression or an unapproved runtime patch.

The audit includes a complete [registration exposure matrix](EUI_10_2_8_EXPOSURE_MATRIX.md),
[machine-readable source/results evidence](EUI_10_2_8_EVIDENCE.json), and
[reproduction instructions](EUI_10_2_8_REPRO.md). The matrix distinguishes
production, pending corrections, unreleased integrations and older experiments.
No entry is a claim of comprehensive live-client certification.

## 1. Verified baselines and boundaries

| Item | Verified state |
| --- | --- |
| Latest published AddonSkins release | [v1.7.1](https://github.com/oopsie-glitch/EUI-AddonSkins/releases/tag/v1.7.1), published 12 December 2026 |
| Production main / release commit | `8096d5dfbd939ee2266e4a630ce40bea0bf578d4`; main matches the release target |
| Production inventory | 54 registrations, 51 distinct third-party addons; SPF is one addon with five modules through four registrations |
| Primary upstream | [v10.2.8](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.2.8), published 30 December; commit `289fe6841d5be41c9dab7200aa82f92d907d7e96` |
| Observed upstream development HEAD | `29e3c40cd6f57d9ebb678777de7f6534ab610fda`; not substituted for the release. Panel.lua has later development changes outside this audit target |
| Historical range | All 27 available v10.x tags from v10.0 through v10.2.8; exact commits, dates and relevant file hashes in evidence |
| Installed EUI | Metadata reports 10.2.8; primary conclusions use immutable tagged sources rather than assuming every installed file matches its metadata |
| Client boundary | EUI's ClientGate accepts Retail interface >=120100 and Forever 16000–19999; pre-12.1 ordinary Retail/Classic is blocked. AddonSkins' older TOC interface entries do not override EUI's gate |

Pending work was read without modification:

| PR | Head | Status relevant to this audit |
| --- | --- | --- |
| [#122](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/122) | `3e2d0091c169af5261a9615e90d02b1dc80f5aef` | Completed Gargul contrast + texture-scrollbar correction; not yet in production |
| [#123](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/123) | `67b50522259e95804e08ab22f791218d1a211249` | WoWSims Exporter, independent pending integration; approved visuals are not production support |
| [#125](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/125) | `30e6f7f1893d770ad9951802b50e8bf7a59cf787` | LFG How It Should Be; ownership, alpha/geometry and creation refinements remain pending visual review |
| [#118](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/118) | `bc2854cf5b95591cee91e169764c1a2267b7777f` | Prior documentation-only research; its shared correction subsequently shipped in v1.7.1 |
| [#91](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/91) | `017efd5f483d7bba14fef62e32224ccd42e042ae` | Older Details experiment. Its own changes affect Details/layout relative to its merge-base; a two-tree diff against modern main misleadingly shows many later features removed |

No pending runtime was integrated into the audit branch. In particular,
production's Gargul issue is recorded as **correction already implemented**,
not a request to recreate it. Future release selection is separate work.

## 2. Upstream history: source contracts, not only release prose

GitHub release bodies and CHANGELOG.md link to the public patch-notes page.
The page's fetched static representation did not include its client-rendered
release entries. Pinned in-addon What's New content and actual diffs were
therefore inspected instead of treating that empty representation as evidence
of no changes. The main changes below are supported by code, not inferred from
notes. The appendix gives every inspected tag and exact commit.

| First relevant reviewed version / source | Previous -> current behavior | Affected subsystem / effect on AddonSkins | Required action |
| --- | --- | --- | --- |
| v10.0; [7c2a7b5](https://github.com/EllesmereGaming/EllesmereUI/commit/7c2a7b5d90ffd2042e7006e1958dee3141748c7d) | Ordinary button border switches to a raised Pixels decoration root and nested edge child; fill remains on the original control | Scanners can enter helper-created descendants and misclassify empty-backdrop edges | Already addressed locally in AtlasLoot and shared in v1.7.1; retain both boundaries |
| v10.0; [55219b8](https://github.com/EllesmereGaming/EllesmereUI/commit/55219b871767d55c849ebf26d5ef0e00a87d0e41) | SkinAPI/WindowEngine move into Core; client fail-safe is present | Source-fixture paths and client support differ; facade API remains available through RegisterSkin | Fix fixture paths/version pins, not runtime namespace extraction |
| v10.0.1–10.0.3 | No reviewed SkinAPI/WindowEngine changes relative to v10.0 | Other suite updates are not evidence of a third-party skin contract regression | None from these files |
| v10.0.4; [501e58d](https://github.com/EllesmereGaming/EllesmereUI/commit/501e58dbdf08aeba6b372f55aef8ed8122f98f60) | Rounded-button option, pixel snapping and hidden-border preservation | Decoration topology stays raised; geometry is scale-dependent | Retain tolerance tests and decoration exclusions |
| v10.0.5–10.0.9 | WindowEngine stays byte-identical to 10.0.4; parent/pixel/plugin code changes separately | 10.0.7 was not the first affected engine version. Plugin API grows (7 at 10.0, 9 at 10.0.8) | Do not version-blacklist 10.0.7; keep capability-based plugin checks |
| v10.1; [89ab9aa](https://github.com/EllesmereGaming/EllesmereUI/commit/89ab9aa340dd9344cac2d7343c7aac425ca66511) | Shell border/rounding coordination changes | Shell painting and ownership remain separate from content traversal | Retain shared approach; test rounded/flat styles |
| v10.1.1; [5f44aa8](https://github.com/EllesmereGaming/EllesmereUI/commit/5f44aa84c49eadf80628141fa3fadafc12a23335) | Internal HideBackdrop added for native nine-piece artwork | Not exported on the public skin facade | Do not replace owned artwork handling with a raw WSkin dependency |
| v10.1.2; [49c0eed](https://github.com/EllesmereGaming/EllesmereUI/commit/49c0eed342a921cd881f48be5cb5285efafb9e84), [b9de6a6](https://github.com/EllesmereGaming/EllesmereUI/commit/b9de6a68abdf6578ad628c6b698eebdf82773992) | Resize refits shell rounding; weak ring associations and bounded hooks | Improves upstream lifecycle; does not remove raised button decorations | No duplication of ring-resize logic |
| v10.1.3–10.2.3 | Reviewed WindowEngine remains unchanged; plugin/core/other suite functionality evolves | Plugin API reaches 10 at 10.1.3 and 11 by 10.2.3; facade remains 4 | Preserve existing optional/fallback behavior |
| v10.2.5; [b5d8c1f](https://github.com/EllesmereGaming/EllesmereUI/commit/b5d8c1f8a8113047a1fefc6ec6bb006b2c5bcd60) | Optional shell rectangle, overlay-tint reset, matching border/rounding rect and safe SortHeaderBar geometry | Existing no-rect calls retain behavior. An AH nil guard does not replace Auctionator's shorter header layout | No forced geometry migration; test existing custom panels |
| v10.2.6; [51ee381](https://github.com/EllesmereGaming/EllesmereUI/commit/51ee381ddea03ff03eb571bbc14c571043a645d2) | Reviewed engine diff is comment-only; other suite/profile/options changes | No new facade requirement | None from engine contract |
| v10.2.7 | Reviewed WindowEngine unchanged from 10.2.6 | Gargul failure is a custom-scrollbar template mismatch, not a new function removal | Existing #122 correction, not a second fix |
| v10.2.8; [53e5fc0](https://github.com/EllesmereGaming/EllesmereUI/commit/53e5fc0ed7b14f4e5d65835757ac47c06f24652f) | Tab selection can consult opts.owner when the parent carries no selection | Existing SetTabSelection overrides still win; no need to change working tab systems | Optional only for a demonstrated grouped-tab problem |
| v10.2.8; [ca6509c](https://github.com/EllesmereGaming/EllesmereUI/commit/ca6509c31789f02f99826a8e2f1cf305a2f89dba), [PR #4217](https://github.com/EllesmereGaming/EllesmereUI/pull/4217) | Pending pixel snap catches refused SetScript and only arms after success; removal is guarded too | Resolves upstream restricted aura-border script error. Our guards must still exclude protected/secret native paths | Use released fix; do not install a duplicate border hook |

The inspected tag list contains v10.1.5 without a corresponding GitHub release
record in the returned release history; this is labeled tag-only, not claimed
unreleased on every distribution channel. No v10.2.4 tag was found. Later main
changes, including Panel.lua development after 10.2.8, are excluded.

Recent upstream issue/PR review was scoped to relevant public history, not a
claim to inspect every bug on external trackers. #4217 documents a live Retail
restricted-aura border report; it explicitly did not test Forever. The audit
does not convert that report into an AddonSkins taint defect. Open proposals
such as Death Recap or character-sheet additions are not treated as released
skin contracts. Exact issue metadata is in the evidence file.

## 3. Public API compatibility matrix

Authoritative sources: [Skinning API](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/SKINNING_API.md),
[actual facade](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_SkinAPI.lua),
[WindowEngine](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua),
[Plugin API](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/PLUGINS_API.md).

| Integration point | 10.2.8 contract, initialization and return behavior | Local usage / assessment |
| --- | --- | --- |
| EUI.RegisterSkin(name, callback) | Public queued registration, unique names, callback once when enabled/login-ready; late registrations dispatch live | Core's collection-prefixed registration and Loader's target gating remain valid. No direct _skinRegistry/_Dispatch dependence |
| S.Shell(frame, opts) | Public facade curries tp:name; frame container; noBorder/noTopBar/bottomBar and additive engine rect option; own state tracks themes | Roots and owned window styling remain suitable; do not pass data/region objects. Existing options unchanged |
| S.Panel(frame, opts), S.Inset(frame) | Container regions/backdrops; Panel options inset/noBorder/noBg; Inset expects native inset structure | Keep strict content-panel recognition; opts.noBg still strips native art, so caller ownership matters |
| S.FadeRegions(frame), S.FadeNineSlice(frame) | Enumerate frame regions; fade textures; no generic ownership or restricted-menu guarantee | Allowed region is not enough: a Texture lacks GetRegions. Keep object/structure distinctions |
| S.Button(button, keepKeys), WhiteButtonLabel, StateButtonLabel | Button-owned fill/hover and raised border; keepKeys protect named regions; color helpers intentionally override labels | Preserve semantic text through local ownership paths. Parent-row labels are not protected by a child button's keepKeys |
| S.EditBox(box, opts) | Expects owned input frame. Optional padInput changes left geometry after anchoring; noBorder supported | Keep padInput=false and texture-only shared-input exceptions; do not apply a blanket padding change |
| S.Checkbox(button, opts) | CheckButton-like textures and state; optional stockCheck, borderInset and hover supported by source | Ordinary compact markers and #125's local role stock-check treatment are distinct; no global checkbox rewrite |
| S.Dropdown(frame) | Own frame regions, Background/Texture, Text/fontstring and house arrow; does not own native menu descriptions | Protected Blizzard dropdown exclusion remains mandatory; cosmetic API does not grant secure ownership |
| S.ScrollBar(bar) | Actual engine is MinimalScrollBar-oriented: Track and Thumb must be region-containing Frames where supplied | #122 correctly preserves Gargul's custom Texture bar. Other custom schemas require exact tests, not shared-name assumptions |
| S.Tab(tab), S.SetTabSelection(tab, selected) | Tab frame; explicit override wins, nil returns to native resolution; 10.2.8 adds owner fallback | Existing adapters' explicit native-state sync remains valid. H.Tab is not obsolete merely because owner is available |
| S.CloseButton, S.PageButton | Owned button glyphs; original click functions are not replaced | Retain native action/geometry constraints |
| S.SquareIcon(texture, parent, quality), S.ItemButton(button, opts) | Region crop versus full item-slot family, quality/overlays preserved when proper objects supplied; ItemButton is API4 | Retain Posty ItemButton and version/capability fallback. A generic Button is not an interchangeable slot primitive |
| S.SortHeaderBar(list) | ScrollBox/AH-style header structure; 10.2.5 guard is additive | Auctionator's measured target-specific header treatment still has a purpose |
| S.Font, S.White | Concrete FontString/font methods and optional RGB; Font preserves current size | Keep IsValidFontHeight/secret guard, native font-overload exceptions and texture-only shared-dialog rules |
| S.ApplyBarFill(statusBar) | Bar-family methods and owned fill state; automatically follows upstream looks | Keep native status semantics and target-local coloring decisions |
| S.IsEnabled, GetStyle | Current toggle and eui/modern state; OFF is gating, not a third style return | Core/Loader gates and reload-on-disable behavior remain appropriate |
| S.GetAccentColor, GetPanelColor, GetFont | RGB, RGBA and fontPath/outline respectively; resolve live state | Actual facade probes verified arity/value contracts on all 27 tags |
| S.OnLooksChanged(fn) | Registers a persistent theme callback; primitives already refresh themselves | Required for custom surfaces; do not register per routine repaint. No public unsubscribe contract was found |
| EUI.RegisterPlugin/OpenPlugin/GetPluginModuleKey/IsPluginRegistered/IsSearchPrebuild | Public plugin API11; registration true on success, key/lookup may be nil; OpenPlugin returns false for invalid/combat cases | PluginSettings validates capabilities, supplies owned modules/pages and preserves search-prebuild behavior; no migration needed |
| EUI.GetActiveModule/InvalidateModulePageCache/RefreshPage; Widgets SectionHeader/DualRow | Documented panel/plugin access, key ownership and buildPage lifecycle matter; method/dot calling conventions remain those used locally | Existing cache invalidation, availability and fallback tests pass; do not insert pages into EUI-owned built-in modules |
| EUI.GetFontPath/GetFontOutlineFlag | Documented font getters, optional module key, fallback to current global | Meter/custom-label reads remain guarded and available |
| GetBlizzWindowStyle/ProfileWindowSkinLook/GetActiveProfileData; ForeverBorder family | Current globals exist, but not stable exports of the skin facade; optional source-level coupling | Auctionator/RXP/Spy guard availability. Keep fallbacks; add targeted tests before replacement |
| _EDM_DB/_EDM_BarTextures and selected EllesmereUIDB fields | Internal profile/schema reads, not public skin API. Current source still exposes them | MeterStyle/Accent/Details compatibility risk, not a reproduced 10.2.8 failure. No documented equivalent for every semantic preference was found |
| S.BorderRegion / S.RemovePortrait | Not exported by the current public facade | HekiLight/Scrap check availability and safely skip. Do not model these as mandatory supported exports or call raw WSkin to obtain them |

All 27 actual facade files were executed with controlled native services to
verify late binding, nil-containing returns, getters, per-addon/master gating
and shell key currying. This checks facade contracts, not full engine drawing.
The signature inventory is supplemented by actual source-body decoration,
tab, pixel-snap and Gargul probes described below.

## 4. Shared runtime review and Scoped decision

| Shared file | Assessment / action |
| --- | --- |
| Core.lua | Retain. Once-only registration/install and normal error reporting match upstream dispatch. Late target readiness is separated from facade readiness. No polling |
| Loader.lua | Retain. Target enable/load checks and deferred factories prevent absent/disabled targets from activating. Catalog count/client metadata are consistent |
| Widgets.lua | Retain decoration boundary, backdrop test, native-return/yield handling and legacy controls. Proposed low-severity H.Shell error-completion follow-up only; no changes made |
| Scoped.lua | Retain architecture, excludes and bounded discovery. Test structural primitive contracts and premature panel/root completion flags. Do not replace it with WSkin's broader internal tree sweep |
| Accent.lua | Retain: window accent-bar visibility/custom color is not the same semantic as global S.GetAccentColor. DB reads remain a guarded compatibility dependency; no public facade equivalent justifies removal |
| Menus.lua | Retain owner gating, compositor AttachTexture/initializer/resetter path, foreign restoration and texture-only dialogs. Existing legacy global completion observers are bounded but not zero-cost on unrelated menu calls |
| SettingsUI.lua | Retain original providers, persistent keys/defaults and fallback. Removing it would reduce supported older-EUI behavior |
| PluginSettings.lua | Retain public Plugin API path and capability fallback; profile/search/load behavior tested. API11 does not require new preferences or migration |
| MeterStyle.lua | Retain current fallback; audit/internal-schema test candidate, not an authorized runtime replacement. No equivalent public damage-meter profile query was established |
| DetailsSettings.lua | Retain preferences and explicit native/legacy choices; pending Details branch is separate |
| DetailsLayout.lua | Retain native layout safeguards, optional module/media behavior; requires source-specific Details regression coverage |
| DetailsNative.lua | Retain isolated opt-in native prototype/ownership behavior. Do not force this mode as a modernization shortcut |

### Scoped: retain, with narrowly defined follow-ups

The runtime remains a target-root coordinator, not an unbounded global scanner.
Its content classification rejects nil/empty/whitespace/icon bgFile values.
Synchronous before/after observation records only newly created direct
decoration roots, with weak keys and values. Descendants are skipped by
traversal; pre-existing native children and genuine raised content remain
discoverable. Reparenting invalidates an old ownership decision. Errors and
nil-containing returns propagate through the boundary, and yielding facade
calls are not wrapped in a new pcall. Tests cover each of these properties.

The actual 10.2.8 Button still creates the +2 decoration root and its Pixels
subtree. The shared protection is therefore still needed. A visitor returning
true stops generic styling of that node, not traversal of its children; the
explicit decoration boundary is not interchangeable with that return value.

The generic scanner is depth bounded; hidden roots get one discovery pass and
later show-triggered passes. Dynamic target-specific adapters supply narrower
control refreshes, while generic callers can still perform whole-root work.
Known-control caching avoids repeated setup but does not make recursive visits
or repeated Font/backdrop writes free. Source/current fixtures show bounded
warm work, not universal zero-overhead refreshes.

Limits to retain explicitly:

- H.Allowed establishes basic object/protection eligibility, not Button,
  MinimalScrollBar, panel, AceGUI-session or secure-menu ownership contracts.
- Newly created decoration after the first observed primitive call is not
  blindly claimed. Current upstream permanent border roots encompass later
  children; this should stay a source-contract regression case.
- Strong known/hook/refresh tables coexist with weak decoration tables.
  They are not a promise that every pooled frame can be collected. Native WoW
  frames and Lua fixtures have different lifetime semantics.
- Error flags are not transactional everywhere. H.Shell and Scoped's root/
  panel flags can precede a helper call. The controlled H.Shell failure probe
  confirms a later call skips the failed setup; no new live incident is asserted.
- Generic native-control ownership must not expand to protected Blizzard
  menus merely because a visual surface needs styling.

There is no public replacement for this complete target ownership/lifecycle
policy. Upstream ButtonsIn/ControlsIn/ExemptWalk are internal engine helpers,
not a supported substitute for addon-specific secure discovery. A wholesale
Scoped rewrite would add risk without evidence of a corresponding benefit.

## 5. Completed Gargul correction and historical incidents

The corrected [Gargul report](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/3e2d0091c169af5261a9615e90d02b1dc80f5aef/docs/GARGUL_BIDDER_QUEUE_COMPATIBILITY.md)
identifies a Texture Track passed to a frame-based primitive, through Scoped
and the owned completed-window callback. PR #122's local facade checks native
UI.Widgets membership and direct Track/Thumb texture ownership, then leaves
that native custom renderer alone. It does not change the global EUI helper,
call bids, add retries, or mutate shared search/menu state.

The additional 10.2.8 run retains its two expected negative controls and all
five passing candidate trials. This is compatible within the tested source
scope; the user reports the issue resolved. No duplicate fix is proposed.
Equivalent custom bars in Gargul's List/Scroll/TextArea share that constructor;
this is not evidence that every scoped addon uses it. No second confirmed
affected addon was established in this audit.

| Incident | Mechanism / attribution | Current status and consequence |
| --- | --- | --- |
| AtlasLoot opaque dropdown/footer rectangles | Local/shared discovery enters EUI-owned raised decorations; empty backdrop incorrectly treated as content | Local #115 correction and shared v1.7.1 protection remain; Classic-only and lazy-menu boundaries retained |
| Posty dark category icons | Independent generic Button fill above BACKGROUND icon artwork | Production ItemButton/lower backing correction retained; not classified as the AtlasLoot mechanism |
| Gargul dark row labels | Hit-cell child fill above parent-row FontString, not necessarily incorrect RGB | #122's separately approved row membership exemption retained; no forced-white policy |
| Gargul WindowEngine nil GetRegions | Wrong native scrollbar schema for MinimalScrollBar helper | Completed #122 correction passes 10.2.8; not reopened |
| LFG How It Should Be native dropdown taint | Blizzard-owned native search dropdown enrolled in addon menu preparation | Pending #125 explicitly excludes that path; cosmetic uniformity cannot override ownership |
| LFG How It Should Be alpha / geometry discrepancy | Live alpha writes did not establish the tested visual postcondition; exact float/dimension qualification missed actual objects | Pending #125 includes narrowly qualified alpha/visibility recovery and tolerances. No basis to globally hide regions or force opacity |
| LFG category illustration mismatch | Source image contain-fit anchors versus surrounding styled card bounds | Pending local creation geometry/cover crop; unrelated to a general EUI palette failure |
| LFG Forever copper flash | Minor live field-state artifact, not fully attributed to a safe pre-display API boundary | Accepted limitation; experimental texture hooks stay removed |
| Auctionator startup/layout | Target constructor timing, shorter headers and EUI-owned AH interaction | Keep source-specific sizing, stock mode and deferred ownership logic; no evidence every startup rectangle shares one cause |
| BugSack navigation/Send movement | Target placement/layout assumptions and changed action location | Production #120 correction retained; not evidence of ButtonBorder changing native hit areas |
| RareScanner startup rectangle | No verified ownership/cause from the historical report | Remains an explicit unresolved hypothesis; no speculative visibility fix |

The recurring architectural issue is **a correct cosmetic primitive applied
to the wrong owner, object family or layer**, not a universal upstream black
rectangle defect. Structural tests and target-source pinning are more valuable
than a global color override, unconditional extra overlay or version blacklist.

## 6. Performance, resource and idle assessment

Five fresh Lua 5.4/Windows trials per target version, unchanged production
runtime, identical generic scoped fixture and actual selected engine bodies.
The two versions were sampled in version batches rather than randomized pairs;
timings are coarse host observations. Button/Panel bodies are identical across
10.2.7/10.2.8, and operation counters are the stronger comparison.

| Workload | 10.2.7 median ms (range) | 10.2.8 median ms (range) | Interpretation |
| --- | ---: | ---: | --- |
| 1,000 warm primitive calls | 1 (1–1) | 1 (0–1) | No writes, child/region reads or new objects in either version |
| 1,000 explicit root refreshes | 27 (22–35) | 31 (24–34) | Overlapping ranges; same 7,000 child reads, 7,000 region reads, 6,000 parent reads and 3,000 cosmetic writes |
| 1,000 theme-triggered passes | 27 (25–38) | 28 (26–33) | Same counters; not evidence of a new EUI regression |
| 1,000 disabled requests | 0 (0–1) | 0 (0–1) | No hierarchy reads or cosmetic writes |

Single cold/first-button/late measurements were 0–1 ms at this clock's
resolution. They are **not reported as zero cost**; finer native timing is
required to compare these small one-time operations.

Both fixture versions settle at 29 Frames, 13 Textures, 7 FontStrings, one
counted secure hook, 24 script hooks and one fixture event frame. Every warm
workload adds zero Frames/Textures/FontStrings/hooks/scripts and produces zero
false content panels. These counts include modeled border/pixel services,
not the complete native EUI resource graph.

Stopped-GC allocation churn: 3,391.617 KiB per 1,000 explicit refreshes in both
versions; collected delta 0.703 KiB. Theme churn is 3,394.117 KiB and collected
delta 0.578 KiB. Persistent growth was not demonstrated. Lua table/anchor
models contribute to those figures; they are not WoW allocator measurements.

The corrected Gargul 9 / EUI 10.2.8 five-trial source fixture separately reports
1,000 reopenings, 10,000 native updates and 1,000 explicit refreshes with no
warm object/hook growth; native updates add zero scans. It is recorded as
completed compatibility evidence, not a fresh performance improvement claim.

Idle qualifications:

- No shared global OnUpdate, repeating theme timer or periodic full-tree scan
  was found. Core/Loader/Scoped use event or explicit queued work.
- ADDON_LOADED/login/world/theme/combat-recovery handling is event-driven,
  not literally free on every unrelated event.
- Menus.lua has existing global legacy dropdown completion observers. A
  foreign legacy menu can cause bounded list/owner checks (three prefixes,
  up to eight levels), although it must not receive owned styling. This is
  nonzero callback overhead, not gameplay polling or a confirmed performance
  problem. Do not remove legacy support based on an unmeasured optimization.
- ForeverDungeonJournal's legacy worker OnUpdate observer is conditional on
  missing completed render exports; keep the version-specific test and inspect
  its actual native lifetime before calling it idle polling.
- Upstream primitives/theme callbacks and our custom repaint can both run on
  a look change. Object reuse is verified; a whole-addon CPU profile was not
  performed. No FPS or native taint claims follow from these hosted numbers.

## 7. Prioritized findings and required evidence

### F1 — Primitive-family validation is thinner than basic eligibility

- **Severity/confidence:** Medium, confirmed architectural exposure; no new
  affected addon beyond completed Gargul.
- **Upstream:** 10.2.8 WindowEngine ScrollBar/FadeRegions, lines 1554–1578 and
  146–149; unchanged relevant contract from earlier inspected versions.
- **Local:** Scoped Visit lines 98–99; Widgets Scan/LegacySlider dispatch.
- **Affected:** Gargul already corrected in #122. Other custom scrollbar
  consumers (including ForeverCompanion's permissive dispatch) need exact
  source tests; this is not a classification of all 16 scoped skins as broken.
- **Current/expected:** Allowed Frame + field name is accepted, but helper
  requires specific nested object families.
- **Recommendation:** Add source-shaped contract negatives first. If another
  real caller violates the contract, prefer its local existing legacy/native
  branch; consider a narrowly specified shared dispatch only with two supported
  callers and backward-compatible tests. Do not duplicate #122.
- **Risk/performance:** Wrong global heuristic could leave legitimate native
  bars unskinned. A small dispatch check is possible, but no recurring CPU
  saving is measured here.
- **Validation:** Texture versus frame Track/Thumb, native GetThumbTexture
  sliders, foreign ownership, secrets/protection, theme and recycle/reset.

### F2 — Premature completion flags prevent recovery after a failed helper

- **Severity/confidence:** Low, confirmed controlled behavior; no newly
  reported live integration failure.
- **Upstream:** Public primitives may surface unsupported-object errors;
  CompleteSetup makes Button's internal success flag transactional, not ours.
- **Local:** Widgets H.Shell sets shells[f] before S.Shell; Scoped sets styled
  and panels flags before its helper calls.
- **Affected:** Generic scoped/root helper users conditionally exposed if
  their underlying initial cosmetic call fails. Completed Gargul's unsupported
  call has already been excluded.
- **Evidence:** In-memory production helper test: first S.Shell throws; second
  H.Shell returns without invoking S.Shell again (one primitive call total).
- **Recommendation:** After approval, move success-only cache commits after
  successful native calls; use a distinct bounded reentrancy guard where needed.
  No new broad pcall or silent exception hiding. Test before changing code.
- **Risk/performance:** Reentrant or yielding calls and partially-created art
  require care; preserve returns and bounded retries. No normal-path benefit
  is claimed. No existing draft was found addressing this exact helper flag.
- **Validation:** First failure then successful retry, recursive hook entry,
  coroutine behavior, native multi-return, disabled/combat and object stability.

### F3 — Internal EUI profile/theme coupling needs explicit contract coverage

- **Severity/confidence:** Medium maintenance risk, confirmed reads but no
  current 10.2.8 incompatibility.
- **Upstream:** DamageMeters exposes _EDM_DB around line 187; current profile
  shape remains present. Skinning API does not promise that schema.
- **Local/affected:** MeterStyle (Details/ThreatClassic2), Accent's window-bar
  preference reads, guarded Auctionator/RXP/Spy global theme/border helpers.
- **Recommendation:** Record these as optional source dependencies, test their
  absence/schema changes, keep the current graceful fallback. Replace only
  when a documented public API preserves the same semantics. No equivalent
  damage-meter profile query or facade accent-bar visibility query was found.
- **Risk/performance:** Blindly replacing with S.GetAccentColor or a fixed
  palette loses existing preferences. No measured performance problem.
- **Existing correction/validation:** Existing guards remain; test module
  disabled, profile absent/present, look changes and semantic colors.

### F4 — Some mocks expose capabilities the real facade does not

- **Severity/confidence:** Low, confirmed guarded optional lookups; no nil call.
- **Local/affected:** HekiLight's S.BorderRegion and Scrap's S.RemovePortrait.
  Both are checked before use; they are not in 10.2.8's public PASS list.
- **Recommendation:** Derive an API-exact test facade and exercise the missing
  capability path. Only propose local cosmetic replacement if a live visual
  gap is verified. Do not reach into raw WSkin.
- **Risk/performance:** Removing fallbacks or adding duplicate art can regress
  older supported versions. No runtime/performance patch justified now.

### F5 — Current source fixtures are incomplete, not a blanket rendering oracle

- **Severity/confidence:** Medium, confirmed test-coverage gap.
- **Evidence:** Permanent scoped source matrix tops out at 10.1.3; prior
  Gargul matrix at 10.2.7. General suite models primitive behavior and skips
  several exact external sources. A stub ScrollBar merely marks a field and
  cannot expose the Texture GetRegions error.
- **Affected:** Testing confidence across the collection, not all skins' runtime.
- **Recommendation:** Add a 10.2.8 primary source lane and targeted older
  contracts, API-exact facade tests, float/no-op alpha cases, current actual
  menu compositor and pool transitions. Keep negative controls.
- **Risk/performance:** CI download reliability and source drift need immutable
  hashes/cache fallback; do not weaken assertions to pass. No production cost.
- **Existing work:** #119/#122/#125 already improve these mechanisms. Reuse,
  do not replace their tests or reopen their corrected bugs.

### F6 — Broad idle/performance claims need narrower wording

- **Severity/confidence:** Low; confirmed observers/counters, not measured harm.
- **Local:** Menus InstallHooks/Apply; Scoped full-root refresh; custom theme
  callbacks; conditional legacy FDJ worker.
- **Recommendation:** Document event/callback scope and source-version limits.
  Profile actual high-frequency paths before proposing coalescing changes.
- **Risk/performance:** Aggressive deferral can restore first-frame flashes;
  removing legacy global observers can break old menus. No optimization PR
  is justified solely by these small synthetic totals.

### F7 — Upstream changes already provide relevant safeguards

- **Severity/confidence:** Informational, confirmed actual source probes.
- **Evidence:** 10.2.8 TabIsSelected recognizes owner; explicit overrides still
  win. ArmPendingSnap contains script refusal and does not arm a failed setter.
- **Affected:** Native EUI tab/border consumers indirectly; no forced local change.
- **Recommendation:** Retain current public integration. Add regression cases,
  not duplicate hooks or a new border engine. #4217 is an upstream Retail fix,
  not proof that we style restricted aura frames.

## 8. Modernization and phased approval plan

No phase grants implementation permission. Every runtime change still needs
the user's approval and a focused PR. Existing corrections are excluded from
new work.

| Phase | Proposed scope / files | Benefit, dependencies and risk | Required validation / PR decision |
| --- | --- | --- | --- |
| A — Critical compatibility | **No new critical runtime patch established.** Gargul is already fixed in #122; #125's protected-dropdown exclusion remains mandatory | Do not recreate #122 or broaden #125 ownership; production integration is a separate approved release decision | Retain existing tests and normal in-game checks; no duplicate corrective PR |
| B1 — Error completion | If approved: small Widgets H.Shell and Scoped root/panel cache-success changes, plus dedicated tests | Demonstrated recovery defect; must distinguish in-progress from complete and preserve partial-art/idempotent behavior | Negative fail-then-retry, reentrancy/yield/returns, all 16 scoped installers, warm resource counts; separate shared PR |
| B2 — Primitive contracts | Tests first in scoped/legacy/current-source suites; runtime dispatcher only after a second concrete caller is identified | Prevents the known category of wrong-object call without guessing foreign ownership | MinimalScrollBar/legacy/custom variants, forbidden/secret/native returns, existing Gargul unchanged; do not preemptively patch every skin |
| C — Modernization | Optional test inventory for MeterStyle/Accent and RXP/Spy/Auctionator global dependencies; API-exact mocks | Makes unsupported coupling explicit. No evidence supports a complete theme-framework replacement or deleting older-EUI fallback | Documented equivalent semantics required before any runtime replacement. No rewrite PR now |
| D — Performance | **No runtime optimization proposed.** Preserve event coalescing and current hot-path isolation | Same object/read/write counters across target versions; timing ranges overlap; cosmetic complexity would exceed demonstrated benefit | Native-frequency measurements needed before a targeted performance PR |
| E — Permanent compatibility matrix | Tests/CI only, after approval: 10.2.8 primary; 9.9.6 legacy, 10.0 raised boundary, 10.1.3 and 10.2.7 regression anchors | Existing source suites supply most of the scaffolding; upgrade pins and real contracts rather than duplicate all history in every CI run | Retail >=12.1 and Forever 16001, EUI/Modern, rounded/square/pixel-scale, theme, disabled/reload, combat/secrets, foreign pools and menu owners; separate validation PR |

Files requiring a demonstrated new compatibility runtime patch **now: none**.
Files proposed for a justified optional robustness correction after approval:
**Widgets.lua and Scoped.lua** (F2 only, with tests). Files needing improved
source-contract tests: the scoped/legacy/menu/settings suites and dedicated
source runners/CI pins. All other shared runtime files and unrelated skins
should remain untouched unless those tests establish a specific defect.

Do not delete CreateSoftSkin, legacy Slider/menu handling, local AtlasLoot
boundaries, ItemButton fallback, native settings fallback, font-overload
handling or older target lifecycle routes merely because newer EUI methods
exist. Each preserves a behavior not supplied by an interchangeable public
replacement. Conversely, do not build a global compatibility framework for
the two unexported optional helper names.

## 9. Validation scope and remaining uncertainty

Completed during this read-only audit:

- Exact commits/diffs and key source hashes for all 27 tags; current public
  skin facade executed on every tag.
- 37 decoration source/registration combinations, including five trials for
  generic/Attune/What's Training on both 10.2.7 and 10.2.8. Nil/empty/backdrop,
  native children, late construction, reparent, disabled/combat, returns/errors,
  coroutine and weak ownership checks are in the retained fixture.
- Pre-hardening in-memory negative control fails on all three current-source
  registration paths. No production source file was overwritten for the control.
- Full unchanged production suite: **68 tests**; all 16 scoped installers
  observed in-memory. Syntax checks pass.
- Completed Gargul correction rechecked against exact 10.2.8 sources: previous
  published/PR controls fail as expected, five corrected trials pass.
- Actual 10.2.7/10.2.8 tab-owner and refused-script setter deltas exercised.
- Controlled existing H.Shell failure-cache behavior reproduced in memory.
- Documentation branch runtime, catalogs, version metadata and workflows are
  verified unchanged. Standard repository CI validates that final branch.

Important limits/skips:

- General suite skips exact BugSack navigation source, Spy SharedMedia,
  Details geometry/persistence and several SPF source-dependent lifecycle
  paths where external pins are absent. These are not claimed as new passes.
- No new exact-target-source compatibility run for every one of the 51 addons.
  The matrix says which cases need targeted validation. In particular, the
  pending WoWSims/LFG integrations are not declared live-approved on 10.2.8.
- No real-game auction, protected search, matchmaking, bid, secure combat
  action, rendered screenshot comparison or live taint/FPS certification.
- Native templates, masks, pixel-border pool and menu rendering are partially
  modeled even where actual Lua bodies execute. Their object hierarchy and
  alpha/visibility behavior must remain explicit regression assumptions.
- No reason to request more broad user diagnostics before this report. If a
  specific new visual/runtime failure is reported, capture the exact installed
  file identity and an owned object's type/parent/regions before patching it.

Focused eventual live review: Retail tab selection and restricted-aura border
behavior with EUI 10.2.8; Forever Gargul queue under normal use; AtlasLoot
Classic/other-mode isolation; Posty icon/status layers; LFG protected category
search and foreign menus; settings search/availability/persistence; theme,
scale, disabled/reload and pooled/foreign ownership. Keep #125 visual review
separate from approving this audit's implementation plan.

**Conclusion:** the shared infrastructure is appropriately structured for the
inspected 10.2.8 public contracts. Retain its ownership and security boundaries.
Approve source-contract test hardening first; consider the demonstrated small
completion-cache recovery change separately. No complete rewrite or speculative
collection-wide cosmetic/performance pass is warranted.

## Appendix: every inspected 10.x tag

Release dates below are from GitHub publication metadata (UTC); tag-only uses its commit date and is labeled. This list does not invent a missing 10.2.4 release. Every relevant file hash and function-diff context is in the evidence JSON.

| Tag | Exact commit | Date / status | Reviewed contract delta |
| --- | --- | --- | --- |
| [v10.0](https://github.com/EllesmereGaming/EllesmereUI/tree/fd5a4a19b6f5035e26d51928b79b2c912f4667df) | `fd5a4a19b6f5035e26d51928b79b2c912f4667df` | 2026-12-01 | Raised Button decoration; moved Core source path; API4 |
| [v10.0.1](https://github.com/EllesmereGaming/EllesmereUI/tree/d316205bd8a0af674da4480b8331a8c46b7d98ed) | `d316205bd8a0af674da4480b8331a8c46b7d98ed` | 2026-12-01 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.2](https://github.com/EllesmereGaming/EllesmereUI/tree/d039ce910072949b1eeeb5504ca7f390ef259b0a) | `d039ce910072949b1eeeb5504ca7f390ef259b0a` | 2026-12-01 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.3](https://github.com/EllesmereGaming/EllesmereUI/tree/a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc) | `a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc` | 2026-12-01 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.4](https://github.com/EllesmereGaming/EllesmereUI/tree/501e58dbdf08aeba6b372f55aef8ed8122f98f60) | `501e58dbdf08aeba6b372f55aef8ed8122f98f60` | 2026-12-02 | Skin facade API4; WindowEngine changes described above |
| [v10.0.5](https://github.com/EllesmereGaming/EllesmereUI/tree/df0d3f7518ae6e83adf0152aafa5761639f2203b) | `df0d3f7518ae6e83adf0152aafa5761639f2203b` | 2026-12-02 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.6](https://github.com/EllesmereGaming/EllesmereUI/tree/1f5dff3231765092bdad045c167b8c8dc0501b52) | `1f5dff3231765092bdad045c167b8c8dc0501b52` | 2026-12-03 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.7](https://github.com/EllesmereGaming/EllesmereUI/tree/626f146ddad0f2453d8b655bbef2011e95588cdc) | `626f146ddad0f2453d8b655bbef2011e95588cdc` | 2026-12-03 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.8](https://github.com/EllesmereGaming/EllesmereUI/tree/a6227d45d5b6e42938075790eac768c250243a21) | `a6227d45d5b6e42938075790eac768c250243a21` | 2026-12-07 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.0.9](https://github.com/EllesmereGaming/EllesmereUI/tree/122da96c7cd902659341107c9b1ab34f25a45463) | `122da96c7cd902659341107c9b1ab34f25a45463` | 2026-12-08 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.1](https://github.com/EllesmereGaming/EllesmereUI/tree/a91db00da92a9739353e2a28654d081fd3d80790) | `a91db00da92a9739353e2a28654d081fd3d80790` | 2026-12-10 | Skin facade API4; WindowEngine changes described above |
| [v10.1.1](https://github.com/EllesmereGaming/EllesmereUI/tree/5f44aa84c49eadf80628141fa3fadafc12a23335) | `5f44aa84c49eadf80628141fa3fadafc12a23335` | 2026-12-10 | Skin facade API4; WindowEngine changes described above |
| [v10.1.2](https://github.com/EllesmereGaming/EllesmereUI/tree/b9de6a68abdf6578ad628c6b698eebdf82773992) | `b9de6a68abdf6578ad628c6b698eebdf82773992` | 2026-12-11 | Skin facade API4; WindowEngine changes described above |
| [v10.1.3](https://github.com/EllesmereGaming/EllesmereUI/tree/1672b1986352477bc9f81051ebc4459a81070351) | `1672b1986352477bc9f81051ebc4459a81070351` | 2026-12-12 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.1.4](https://github.com/EllesmereGaming/EllesmereUI/tree/1dfeda08b061cf4d22b14d6ed30e019047bfb376) | `1dfeda08b061cf4d22b14d6ed30e019047bfb376` | 2026-12-15 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.1.5](https://github.com/EllesmereGaming/EllesmereUI/tree/a902b2246952919cdba67545529af3cbb0769fce) | `a902b2246952919cdba67545529af3cbb0769fce` | 2026-12-15 tag-only | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.1.6](https://github.com/EllesmereGaming/EllesmereUI/tree/d83ea70d7c0ea94f33c7612ebdc093ef7037b643) | `d83ea70d7c0ea94f33c7612ebdc093ef7037b643` | 2026-12-15 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.1.7](https://github.com/EllesmereGaming/EllesmereUI/tree/99641b4b71a27292b9128628bf9594b3cb3bb3e6) | `99641b4b71a27292b9128628bf9594b3cb3bb3e6` | 2026-12-16 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.1.8](https://github.com/EllesmereGaming/EllesmereUI/tree/7c45bb5b266725d48e11d1a5c6b10d3880ebd54f) | `7c45bb5b266725d48e11d1a5c6b10d3880ebd54f` | 2026-12-16 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.2](https://github.com/EllesmereGaming/EllesmereUI/tree/f3f47482864a72795f54973420c982f07a425f59) | `f3f47482864a72795f54973420c982f07a425f59` | 2026-12-17 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.2.1](https://github.com/EllesmereGaming/EllesmereUI/tree/a2225d6477a45cd9052b941bf515500886978db0) | `a2225d6477a45cd9052b941bf515500886978db0` | 2026-12-19 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.2.2](https://github.com/EllesmereGaming/EllesmereUI/tree/d17d6e6be71d945317f930c9b223aadb651c4ff9) | `d17d6e6be71d945317f930c9b223aadb651c4ff9` | 2026-12-20 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.2.3](https://github.com/EllesmereGaming/EllesmereUI/tree/c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a) | `c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a` | 2026-12-21 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.2.5](https://github.com/EllesmereGaming/EllesmereUI/tree/b5d8c1f8a8113047a1fefc6ec6bb006b2c5bcd60) | `b5d8c1f8a8113047a1fefc6ec6bb006b2c5bcd60` | 2026-12-27 | Skin facade API4; WindowEngine changes described above |
| [v10.2.6](https://github.com/EllesmereGaming/EllesmereUI/tree/51ee381ddea03ff03eb571bbc14c571043a645d2) | `51ee381ddea03ff03eb571bbc14c571043a645d2` | 2026-12-28 | Skin facade API4; WindowEngine changes described above |
| [v10.2.7](https://github.com/EllesmereGaming/EllesmereUI/tree/05dc19f5e1457582ab854223c090fdb7f5b5f2a6) | `05dc19f5e1457582ab854223c090fdb7f5b5f2a6` | 2026-12-29 | Skin facade API4 unchanged; no WindowEngine delta |
| [v10.2.8](https://github.com/EllesmereGaming/EllesmereUI/tree/289fe6841d5be41c9dab7200aa82f92d907d7e96) | `289fe6841d5be41c9dab7200aa82f92d907d7e96` | 2026-12-30 | Skin facade API4; WindowEngine changes described above |
