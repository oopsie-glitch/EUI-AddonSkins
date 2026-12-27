# LFG How It Should Be: native-theme integration feasibility gate

> Historical architecture gate: the user subsequently approved Approach C using only the existing skin toggle, with EUI appearance under all three native profiles. The earlier additional-appearance-option proposal is superseded. See [the approved implementation](LFG_HOW_IT_SHOULD_BE_APPROACH_C.md).

Baseline: PR #125 at `1065988c9f0a387f95fbfada12c52c7d6928693a`. Investigation date: 2026-12-27. Authoritative v1.9.24 attachment SHA-256: `f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c`; Forever / Interface 16001. Production stays v1.7.1.

**Decision: stop at the requested architecture gate.** Native registration is not safely supported by this archive. No native theme was registered or selected, no preference or first-activation marker was written, and no production Lua changed. An independent theme-aware fallback requires user approval; it has not been silently substituted.

The requested preferred outcome cannot be achieved merely by appending an entry to an exposed table. This conclusion is about v1.9.24, not every possible future release.

## 1. Complete native theme contract

| Source / function | Verified behavior | Integration consequence |
| --- | --- | --- |
| Theme.lua 1–13, `Theme.choices` | Public list of Original/original, Dark/dark, Classic/classic, preview filename/coordinates/aspect | Read by the picker; not a palette registry |
| Theme.lua 15–44, local `factories` | Private palette factories for Dark and Classic; Original has no palette factory | There is no externally accessible palette registration map |
| Theme.lua 45–49, local `initialized`, `active`, `IsSupported` | Validator accepts exactly three literal IDs | A fourth displayed choice remains rejected |
| Theme.lua `Initialize` | One-shot; validates ID, copies factory values into existing `colors`, discards private factories | No reinitialize/reapply API; appending a choice cannot apply colors |
| Theme.lua `GetActive`, `IsInitialized`, `MuteColor` | Read-only active/init queries and a color transformation utility | None registers a theme or changes active state |
| Options.lua 106–119, `Database` | Native appearance preference is **LFGEnhancedCharacterDB.options.theme**, per character | It is not an account-wide theme preference |
| Options.lua 298–310, `GetTheme` / `SetTheme` | Getter validates/falls back to Original; setter rejects unsupported IDs and only saves a changed supported preference | Setter does not apply or broadcast a theme change |
| Options.lua 146–158, `Changed` / `AddListener` | General option listeners exist | `SetTheme` does **not** call `Changed`; no native theme-applied notification |
| Browse.lua around 3868–3873 | On target ADDON_LOADED: locale initialization, then `Theme:Initialize(Options:GetTheme())` | Palette initialization belongs to target startup, not window opening |
| InvitePopup.lua 687–692 | A second guarded initializer runs on the target's own ADDON_LOADED; this file is earlier in the TOC | External code cannot assume Browse is the sole initialization boundary or rely on undocumented event-dispatch order |
| Options.lua 903–979, `BuildWindow` | Dynamic loop over choices, but fixed 272x216 preview cards spaced by 288, fixed 1100-wide window, reload instructions/button | Public list is not proof of arbitrary-count UI support |
| Options.lua 955–958 | Preview filename is always prefixed with the target addon's own installation folder | An external preview path is not a supported field |
| Options.lua 970 / 1646 | Tooltip/controller handling explicitly lists original, dark, classic | Fourth-choice coverage would need more than a table append |
| Options.lua 1576–1582, OnHide | Unless the native Reload UI action was requested, closing settings saves the active theme back over the pending choice | Clicking another card then closing is cancellation, not committed switching |

### Native themes

* **Original:** empty `Theme.colors`; UI components use their local warm/brown fallback values and artwork. It is not a complete stored palette.
* **Dark:** `flat=true`, matte bluish/neutral dark values, e.g. window (0.045,0.048,0.055,1), headerTop (0.105,0.11,0.125,1). Several constructors choose different templates/art based on `flat`.
* **Classic:** `classic=true`, `stockButtons=true`, darker window (0.08,0.07,0.06,1), but headerTop remains warm (0.23,0.21,0.18,1). Browse selects stone header artwork; Details uses stock panel-button textures. This is intentionally a Classic presentation, not an EUI preset.

The palette object is publicly reachable, and several files retain a local reference to it (`Options`, `Appearance`, `Details`, `InvitePopup`, `Listings`, `Browse`, `WhatsNew`). That is not equivalent to a supported live theme engine. Constructors create textures/fonts/templates once, controls retain style caches, and some values are copied into closure-local scalars. Replacing the table leaves earlier local references behind; mutating it in place does not repaint existing textures or reverse constructor branches.

`Browse.BuildPanel` copies headerTop/headerBottom into numeric locals captured by `UpdateHeaderGradient`. The source-backed probe mutates the public headerTop table and invokes that actual closure again: the existing header still uses the original captured value. RaidComp/WhoList have some later table reads, which increases the risk of a hybrid appearance if the public palette is changed without a full lifecycle.

### Initialization / persistence / cancellation / removal

1. TOC loads Filters, Locale, Theme, Options, then appearance and UI files, with Browse/CreateListing later. Theme starts as a shared empty table; modules cache references before startup initialization.
2. The target's InvitePopup and Browse ADDON_LOADED handlers both guard/read restored per-character options and initialize exactly once. InvitePopup registers earlier in the TOC; no guarantee about native event-dispatch order is needed for this finding. Native UI attachment may also run later when Blizzard_GroupFinder_VanillaStyle loads.
3. Opening/reopening windows uses that initialized theme. Selecting a card stores a pending ID but does not apply colors, reconstruct windows or issue `Changed` callbacks.
4. The native Reload UI button commits the saved choice by requesting reload. Closing without that action reverts the pending ID to `Theme.GetActive()`. Other means of reload before closing can also persist the saved ID; the important point is that there is no immediate live application.
5. On reload/login, the native initialization validates the stored ID again. An unsupported ID reads/applies as Original. **The getter does not erase the unsupported stored string or recover a previous native selection.** This is tolerant fallback, not a crash, but not a full external-theme uninstall/restoration contract.

No supported callback guarantees external registration before initialization. Both before/after-init registration are required by the request, while the actual palette factories/active state are private and initialization is irreversible for that UI session. Patching event order, replacing validators, replacing initialization/active queries or extracting private upvalues would be a different and unsupported architecture. None was implemented.

## 2. Why the visual inconsistencies persist

| Reported behavior | Source-backed explanation | Certainty / limit |
| --- | --- | --- |
| Browse header lighter/browner | Original fallback gradient is (0.24,0.195,0.14) to (0.14,0.11,0.08); Classic uses stone atlas; scalar closure retains its startup values | Verified source mechanisms; no new live screenshot/render capture independently identifies every remaining region on 1065988 |
| Classic darkens only some surfaces | Classic changes its palette **and** constructor/art flags; many UI components honor those values | Verified; it is not appropriate to force Classic as an EUI substitute |
| Creation window remains warm/light | CreateListing.lua has no `addon.Theme` reference; separate explicit background, paper, gradients, border and text colors | Verified independently of all three native profiles |
| Existing patches produce a mixture | Current adapter is independent and enabled-state driven, not keyed to native Theme.GetActive. It overrides selected owned surfaces while native theme branches/independent creation art remain | Verified adapter/source behavior; native profile selection currently does not fully deactivate/restore EUI styling |
| Editing the colors table might seem sufficient | Cached texture values, one-shot setup, flat/stock constructor branches and captured numeric gradients do not automatically update | Actual-source probes confirm cached-gradient and creation-panel counterexamples |

There is **no verified recurring native theme-reapplication loop** to fight. The native contract explicitly defers changes to reload. Additional repaint hooks or enforcement timers would target the wrong model.

The prior header/masking and refresh-glyph corrections in 1065988 are not reverted. The last user diagnostic confirmed the owned refresh icon existed at alpha 0; its earlier writer remains unresolved. Nothing in this theme investigation changes alpha handling or claims that a palette registry would repair it.

## 3. Architecture comparison and decision

| Criterion | A: supported native registration | B: patch exposed theme objects/functions | C: independent theme-aware adapter |
| --- | --- | --- | --- |
| Availability in 1.9.24 | **Absent**: choices is not a registration API | Mutable objects permit experiments, not a supported extension contract | Existing separate adapter is a basis, not an approved replacement design |
| Native picker integration | Desired, but requires upstream capability | Would need validator/init/state handling plus picker layout/preview/controller changes | No fake native fourth entry; separate EUI appearance choice would need approval |
| Initialization / switching | No register-before-init/reapply API | Sensitive to load/event order; cannot legitimately reinitialize private state | Can respect reload-only native preferences if policy/restoration are explicitly designed |
| User choice / SavedVariables | Setter rejects new ID | Would introduce unsupported saved ID and alter native policy | Can avoid native theme writes; keep EUI preference separate |
| Disable/removal | Original fallback exists for unknown ID, but no previous-theme restoration | Removed patch cannot execute restoration; residual ID falls back to Original | Native saved IDs can remain valid/unmodified |
| Security / ownership | A real upstream API could be scoped safely | No proof the necessary replacements preserve all secure UI interactions | Retain exact native dropdown/menu exclusion; new creation coverage still needs ownership proof |
| Runtime / memory | Not measurable: no implementation available | No justified overhead model for unsafe unimplemented patches | Event-driven finite owned controls possible; full restoration/mixed-window costs require implementation tests |
| Maintainability / future updates | Best if a supported API becomes available | Fragile, broad behavioral dependency on private implementation | More adapter responsibility, but independently isolated if approved and tested |
| Current decision | Cannot proceed on this source | **Do not implement** | Recommended alternative **only with user approval** |

Adding a fourth `Theme.choices` entry was tested in an isolated state: list length becomes four, `IsSupported` stays false, `Options:SetTheme` returns false, and `Theme:Initialize` falls back to Original. This is decisive evidence against treating the exposed choices array as a verified external theme registry.

### Recommended alternatives for approval

1. **If a native selectable EUI profile is mandatory:** defer that feature until the target provides a supported registration/initialization and fallback contract. This investigation does not authorize or perform contact with upstream.
2. **If a different architecture is acceptable:** approve a separate EUI appearance preference through the existing AddonSkins settings system, leaving the native Original/Dark/Classic registry and saved IDs untouched. Define how manual native choices suspend EUI styling, how it is re-enabled, and when reload is required. Then audit and prove full owned-art restoration before expanding creation styling. Do not equate this with the preferred native fourth-theme implementation.

No alternative is implemented in this commit. No automatic theme selection, first-use marker, native preference migration or reset is introduced. Because native preferences are per character, any later first-use policy also needs deliberate character-scoping rather than a single indiscriminate account marker.

## 4. Listing-creation workflow and ownership audit

`CreateListing.lua` is an adapter inside the target addon for **Blizzard's existing LFGListingFrame**, not a wholly addon-owned replacement window. Its own comment at Attach states Blizzard owns both pages, all control parents, activity viewport, initialization, validation and listing actions. Target-created art does not confer ownership over those underlying controls.

Native source comparison: Gethe/wow-ui-source `440c243e015489ff216f2f57a92530ee10643c2d`, Blizzard_GroupFinder_VanillaStyle/Blizzard_LFGVanilla_Listing.lua. Native UpdateFrameView/SetCategorySelection/LoadActiveEntry and CreateOrUpdateListing/RemoveListing own workflow and CreateListing/UpdateListing/RemoveListing API calls. None is called or hooked by this research.

| Component / source function | Owner and native-theme support | Existing skin / architectural consequence |
| --- | --- | --- |
| Main listing host and header; `Listing:Attach` 726+ | Native LFGListingFrame; target creates BACKGROUND/7 warm gradient at (8,-25)/(-8,8), hardcoded | Existing exact shell/panel profile cannot make this a fully owned root; fourth palette would not change the added gradient |
| Roles section / Tank / Healer / Damage; `UpdateDungeonNavigation` 405+ | Native SoloRoleButtons / CheckButton, native large role icons and actions | Retain semantic icons and existing narrow cosmetics; no new generic traversal or action mutation |
| Group role selection / new-player-friendly / polling | Native GroupRoleButtons.RoleDropdown and native check/action regions | Dropdown/menu remains excluded by df056c8; native status/role semantics authoritative |
| Category chooser; `StyleCategories` 273+, `StyleButton` 144+ | Native CategoryView.CategoryButtons; target adds/holds private skin objects and presentation geometry | Category IDs/callbacks remain native; decoration handles are not an externally documented registry |
| Dungeons / Raids / Quests & Zones / Battlegrounds / Custom | Shared category-button pipeline over the native available-category list, not five independent target theme constructors | Exact visibility/enabled availability comes from client/category data. No claim that every requested category is always present |
| Category paper/illustration/arrow; `StyleCategoryCard` 159+ | Target-created paper gradient, art/shade/arrow on native category button; explicit warm RGBA | Complete illustration is preserved by target sizing; neutralizing that paper cannot be solved solely with Theme.colors |
| Category page / Activity page / Locked page; `StylePanel` 239+ | Native pages; target adds BACKGROUND/-7 paper (.075,.059,.043,.96) and border child | Same warm paper in actual-source tests under Original, Dark and Classic; once-cached style |
| Category stacking / resize; `StyleCategories`, `StyleFooter` | Native pages/buttons, target existing layout adjustments; optional Mastercraft banner adapter | Do not enlarge/reanchor to fit a cosmetic theme; Mastercraft's separate artwork/UI is outside scope |
| Back / List Self / edit/remove action; `StyleFooter`, native CreateOrUpdateListing | Native BackButton/PostButton; target uses `StyleNativePanelButton` plus 128x34 footer layout | Existing native callbacks and post validation must stay; not safe to call them merely to skin state |
| Playstyle / Voice Chat; `StyleFields` 659+ | Native dropdowns, Text styled by target hardcoded INK/GOLD | No theme-table read; native dropdown and menu exclusion remains mandatory |
| Level range / activity tree / checks / expand controls | Native ScrollBox and recycled row controls; target observes initializers to adjust text and layout | Source availability, restrictions, trivial/difficult fonts and checks must remain native; new skin coverage needs a narrow completed-owned-art contract |
| Notes / description / focus | Native Comment.EditBox/Instructions; target changes font/color and preserves focus on native view updates | No serialization/matchmaking change; cosmetic writes must not trigger validation or keyboard behavior |
| Existing listing edit / active listing / cancellation / Locked view | Native state machine; target adds validation/focus/navigation adapters | Not a separate theme implementation or safe replacement target; real group actions not exercised by audit |
| Invitation / shared confirmations | Native protected/shared surfaces, some separate target private art | No global confirmation or protected menu changes permitted |

`Details.lua:StyleNativePanelButton` returns a skin object, but calling it is not a read-only lookup: it styles native labels and installs caption/state hooks. Recalling it to retrieve private creation decoration would add work/hooks and is not justified as an external discovery API. Private `styledButtons` / `styledPanels` caches in CreateListing are not accessed by this investigation.

Some base-button presentation can inherit the selected native theme indirectly through Details' `SetPanelButtonPaper`. This does not make the entire creation workflow theme-independent or theme-complete: CreateListing's main/page fills, category gradients/shades and explicit text/border values remain hardcoded. The three-profile execution probes establish the fixed page-paper behavior specifically, not that every creation pixel is identical across profiles.

## 5. Whole-interface theme/coverage matrix

The comprehensive [previous inventory](LFG_HOW_IT_SHOULD_BE_OVERHAUL.md) and [1065988 coverage](LFG_HOW_IT_SHOULD_BE_HARMONIZATION.md) remain the runtime baseline. No component is newly marked complete because a theme table exists.

| UI subsystem | Native theme support / lifecycle | Final status at this gate |
| --- | --- | --- |
| Theme picker / previews / reload | Three supported IDs; fixed card layout; pending choice cancels on ordinary close | **Unresolved:** preferred fourth theme unavailable |
| Browse window, upper header, filter tray, footer | Startup palette, original/classic atlas branches, captured gradient scalars | **Supplementary EUI styling:** existing 1065988, not newly theme-integrated |
| Raised Groups/Players backing / pane headers | Palette/art chosen during construction | **Supplementary EUI styling:** opaque masking and separators retained |
| Owned class/role filters | Native palette state paints border/fill; existing replacement centers | **Supplementary EUI styling**; semantic icons/states **intentionally native** |
| Owned Playstyle/Role/Languages menus | Target controls plus shared native compositor | **Supplementary EUI styling**, ownership/reset guards retained |
| Native Category/Activity / creation / Who dropdown menus | Native secure/search data | **Excluded for security/ownership** |
| Enhanced owned refresh | Original texture and native target visibility/search control | **Supplementary EUI styling**, existing alpha correction unchanged |
| Group/player listings, hover/selection/scrollbars | Cached theme, native row pools and semantic alpha | Existing surrounds **supplementary**; data/eligibility artwork **intentionally native** |
| Navigation / role / class / rating / category art | Native or target semantic textures | **Intentionally native**; no cropping or generic recolor |
| Conversations / whispers / detached details | Details caches theme; mixed reusable helper art and dynamic data | Existing **supplementary**; full native-switch restoration still requires separate validation |
| Settings / editors / controller windows / notice / tutorial | Cached theme and creation-time styles; some previews/indicators deliberately native | Existing **supplementary**; no fourth-profile coverage claim |
| Raid planner / share menus / assignment slots | Many Color helper reads resolve current table; source-created/cached art also exists | Existing surrounds **supplementary**, assignments/ghost/status **intentionally native** |
| Creation categories/pages/field backgrounds | Independent hardcoded styling, native underlying widgets | **Unresolved** expanded visuals; no safe registry-only solution |
| Who / group management | Mixed owned filters and native business UI | Existing owned filters **supplementary**, native operations **excluded** |
| Shared confirmations / protected invitations | Shared/native lifecycle | **Excluded for security/ownership** |
| New native EUI theme / live-switch application / first-use marker | No native implementation available | **Not applicable / not implemented** after gate decision |

There is no new “Native EUI theme integration” entry in the implemented coverage column. Claiming one would be misleading. Native profile switching currently changes upstream appearance after reload, but does not automatically suspend the existing independent EUI overrides. Fixing that policy and proving reversible restoration belongs to an approved fallback, not this feasibility commit.

## 6. Reproducible verification and limitations

Run `python3 scripts/audit_lfghowitshouldbe_theme.py --archive /path/to/LFG-How-It-Should-Be-1.9.24.zip`. It checks the archive SHA, loads the actual Theme.lua, executes actual extracted Filters.Readable / Options database/get/set bodies, the actual settings OnHide callback and header-gradient closure, and the actual CreateListing StylePanel/CanStyle bodies. Extraction occurs only inside this offline fixture, never in addon runtime; no debug/private-upvalue APIs are used.

Eleven probes pass:

1. Original uses an empty palette and caller fallbacks.
2. Dark initializes correctly; a second Initialize is ignored.
3. Classic enables `classic` and `stockButtons` constructor flags.
4. Appending a fourth visible choice does not make it supported/selectable/applicable.
5. An unknown saved ID safely reads/applies as Original, while its raw stored value remains unchanged.
6. SetTheme saves a supported per-character preference but does not apply colors.
7. Actual settings OnHide cancels a pending choice unless native reload was requested.
8. The actual existing header closure retains copied scalar colors after public-palette mutation.
9–11. The actual creation-panel painter produces the same warm RGBA in Original, Dark and Classic and remains one-shot.

Machine-readable evidence includes source hashes: `LFG_HOW_IT_SHOULD_BE_THEME_FEASIBILITY_EVIDENCE.json`. Renderer/services are isolated. These probes establish source contracts, not actual rasterization, taint safety, secure action success or gameplay FPS. Native listing creation/edit/invite APIs are not sent by the audit.

There is **no revised runtime implementation** to benchmark against 1065988. New registration/selection/switching/stress/performance results would be fabricated; those deliverables are **not applicable at this gate**. Runtime CPU, objects, hooks, callbacks, memory and installed files remain exactly the baseline because all production blobs are unchanged. Existing general/source/ownership regression workflows validate that unchanged integration; conditional external-source skips remain separately documented by the baseline reports.

No new test ZIP is needed for these documentation/tooling changes. The verified 1065988 ZIP remains the current test implementation; it does not contain a selectable EUI native theme. No production SavedVariables or upstream files are changed. PR #125 remains draft, version 1.7.1 unchanged, with no merge/tag/publication.

Local validation: all 11 feasibility probes, the 69 general Lua specs and package validation pass; the package remains 89 files. The dedicated PR workflow now executes the feasibility probes alongside its existing target/EUI/LFG Forever/native ownership checks. Final CI results and commit identity are recorded in the PR. This is not a claim that an unimplemented fourth theme passed switching or performance tests.

Changed files: this report; `docs/LFG_HOW_IT_SHOULD_BE_THEME_FEASIBILITY_EVIDENCE.json`; `scripts/audit_lfghowitshouldbe_theme.py`; `.github/workflows/lfghowitshouldbe-test.yml` (one source-audit step). No production files or historical release metadata change.

## 7. Approval needed before a fallback

Choose whether to defer native integration pending a real upstream API, or approve designing the separate theme-aware EUI appearance option described above. After approval, require a restoration proof for native profiles, a source-owned creation-art strategy, retained native menu/search exclusions, fresh source/regression/resource trials, and in-game visual plus protected-action confirmation. Do not force Classic, replace native validators, patch private factories or silently continue with the old always-on cosmetic behavior under a new “theme integration” label.
