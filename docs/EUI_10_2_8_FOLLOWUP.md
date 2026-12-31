# EllesmereUI 10.2.8 follow-up: contracts and modernization

Status: **tests implemented; shell-helper recovery BLOCKED by public-contract limitations**. Runtime remains byte-identical to production v1.7.1, commit `8096d5dfbd939ee2266e4a630ce40bea0bf578d4`. No addon version, adapter, shared Lua helper, preference, or supported-version policy changes are included.

This supplements [audit PR #126](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/126), originally `37c167df4fe16149f5af4fee4801103511c97a78`. The user's subsequent instruction supersedes the earlier authorization to implement local shell recovery. It expressly requires retaining the current runtime until deterministic recovery is demonstrated. Passing failure-characterization tests below does **not** mean recovery is fixed.

## Audit verification and gaps

The original facade, 27-release history, decoration, caller and pending-Gargul evidence remains useful. We reused it rather than repeating every source download. API version 4 is not, by itself, sufficient evidence of compatible object shapes or failure semantics.

The follow-up closes these gaps:

1. The previous shell experiment used a throwing primitive substitute. It established an early helper cache, but did not exercise the real upstream allocation/cache ordering. Exact selected source bodies now demonstrate why moving that cache is unsafe.
2. Scrollbar coverage now executes real historical `ScrollBar`/`FadeRegions` implementations with distinct Frame and Texture capabilities. A Texture is not a miniature Frame and deliberately has no `GetRegions` method in the fixture.
3. Optional-method absence, late readiness, callback failures, nil-containing returns and the actual public dispatcher are tested. A facade method's existence does not establish that its underlying engine method is ready.
4. Existing Plugin API 7 tests are supplemented with the pinned API 11 RegisterPlugin/OpenPlugin implementation. Native search builders remain covered by the existing separately pinned API 7 job; this is not a claim that every API 11 search implementation was executed.
5. Relevant internal dependency behavior is now exercised, not merely located: damage-meter profile export, fresh texture-catalog ownership, legacy texture keys, native/third-party style separation and Retail/Forever profile interpretation.
6. Isolated alternatives are measured under matching fixtures. No favorable microbenchmark is automatically a recommendation to ship it.

## Exact source and scope

The authoritative target is [EllesmereUI 10.2.8](https://github.com/EllesmereGaming/EllesmereUI/tree/289fe6841d5be41c9dab7200aa82f92d907d7e96). The runner pins full immutable commits and records SHA-256 for each downloaded source file.

| Version | Commit |
| --- | --- |
| 9.9.6 | `8c3d32e2745cf218dc279459994ff168f47418a8` |
| 10.0 | `fd5a4a19b6f5035e26d51928b79b2c912f4667df` |
| 10.1.3 | `1672b1986352477bc9f81051ebc4459a81070351` |
| 10.2.7 | `05dc19f5e1457582ab854223c090fdb7f5b5f2a6` |
| 10.2.8 | `289fe6841d5be41c9dab7200aa82f92d907d7e96` |

The tests execute extracted, unmodified function bodies from WindowEngine, the **entire** SkinAPI dispatcher/facade, and selected Core/shared/DamageMeters functions. Native frame services, theme painting, PanelPP border service and registration storage are controlled fixtures. This isolates control flow and allocation ordering; it does not reproduce the renderer, engine secrets, every window look, actual taint or game-client memory lifetime. It is not equivalent to loading the complete EllesmereUI addon in WoW.

## Shell failure and recovery assessment

Relevant production locations: `Widgets.lua` `H.Shell` (line 142; `shells[f] = true` at 145), and `Scoped.lua` `Apply` (`styled[f] = true` at 179). The outer flags are written before the public primitive returns. A failed operation can therefore suppress another attempt. The original observation is confirmed.

Relevant upstream functions: [WindowEngine Shell, AtlasBorder, AdoptShell and FitBackdropOnResize](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua), and [public SkinAPI](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_SkinAPI.lua).

| Initialization stage | Verified ordering / fault result | Recoverability through current public API |
| --- | --- | --- |
| Eligibility rejected before calling upstream | Forbidden/protected/combat/disabled gates can defer work without constructing decorations | A later existing eligible lifecycle is appropriate; no failed Shell has run |
| Before first texture allocation | Injected CreateTexture failure leaves no region; a direct subsequent upstream call succeeds | Recoverable in that controlled case. Callers cannot generally identify this exact failure stage from a public exception |
| Background allocated, before `d.bg` assignment | SetTexture failure leaves an allocated texture outside the completion cache | Blind retry allocates again; 20 injected failures produce 20 orphan regions in the model |
| `d.bg` assigned, before overlay completes | Overlay CreateTexture failure leaves the background cached | Retry skips the guarded block and returns without the missing overlay/resize setup. With no top bar, host regions are 2 rather than the normal 3 |
| Resize callback / subsequent bars | Installed after bg/overlay and within the same guarded block | No public rollback/completion query; a failure here may skip remaining setup on retry. Ordering assessment, not a separately injected assertion for every setter |
| AtlasBorder starts | `d.atlasBorder=true` is assigned before creating the decoration frame | Injected CreateFrame failure: retry returns normally with no border child |
| Border exists, registration fails | Registration follows creation and the early completion flag | Retry skips registration; the controlled registration registry remains empty |
| AdoptShell/style application | Owns modern backing, shell registry and style application | Public API does not expose a transaction, generation token or completed-stage status; no general local rollback can be justified |
| EUIAddOnSkins post-processing | Icon restoration, accent attachment, backdrop removal and show hook follow upstream | Some isolated operations may be idempotent, but a general helper retry cannot prove upstream completion; no partial local recovery is shipped |

The failure controls run against actual pinned Shell/AtlasBorder/AdoptShell bodies. They are deliberately expected to expose the limitation. Earlier sources are characterized too; 9.9.6 has no border-registration stage, explicitly reported as not applicable.

### Why a completion-flag-only fix is rejected

Moving `shells[f]` and `styled[f]` after the call fixes one outer-cache symptom but permits re-entry into incomplete upstream state. It cannot detect a missing overlay, border or resize callback. A retry returning nil is not a completion certificate. Deleting helper flags, calling Panel instead, probing raw FFD, hiding decorations or repeatedly invoking Shell is not a supported recovery protocol.

The public facade's ordinary operations are void. It exposes neither completion/error-stage information nor a supported reset. Changing private FFD fields would couple production to implementation details and can duplicate native frames or hooks. A weak table would not solve native object lifetime.

### Concrete upstream-owned recovery proposal

No developer has been contacted. Coordination with the EllesmereUI maintainer would be necessary before implementing or depending on any extension; none is assumed available.

Preferred proposal: make the public Shell operation explicitly resumable after a failed call, with upstream retaining ownership of each allocated resource and each hook-registration stage. An additive `TryShell`/status API is one possible interface, not an existing API:

- Return distinguishable `complete`, `pending/not-ready`, and `failed/reload-required` outcomes (plus a generation/handle if needed). A nil result must not ambiguously certify success.
- Cache an allocated resource immediately, then finish its initialization on re-entry. Never allocate a second copy to recover the first. Record hook/registration completion separately.
- Commit overall completion only after bg, overlay, resize handling, border, shell registration and style application finish.
- Keep native children and foreign decorations intact; no broad subtree clearing or destruction.
- Define behavior for style changes, forbidden/protected objects, combat deferral, reparenting, callbacks that fail and repeated failures.
- Guarantee bounded frame/texture/hook counts under repeated faults. If a stage cannot resume safely, return an explicit terminal outcome and require reload; do not pretend successful recovery.

Acceptance tests must inject failures before/after each allocation and registration, prove complete final visuals/state, preserve native callbacks/returns, and show bounded resources. Once such a public guarantee exists, an independently reviewed helper change can commit its own completion only after upstream completion, with no polling or new retry event. Until then the shell-helper correction remains **BLOCKED**. This finding alone does not establish a newly occurring live release-blocking error in v1.7.1.

## Optional API and scrollbar findings

The public facade is late-bound. `S.Tab` exists even when `WSkin.Tab` does not; the wrapper returns nil. `H.Tab` can treat that no-op as successful styling. A new negative control records the ambiguity. Normal dispatch waits for engine boot, so this is a readiness/precondition concern, not evidence that ordinary tabs currently fail. A supported readiness/status contract would address it; no speculative runtime capability introspection is added.

When a method is genuinely absent from the supplied facade, existing helper checks avoid caching it and later arrival works. Optional callback hooks preserve nil-containing native returns and install once. Profile/font/texture fallbacks tolerate relevant absent exports; thrown resolvers are observable and do not create a success cache. The existing broad Safe boundary is not strengthened into another exception-suppression layer.

The real ScrollBar primitive expects a Frame-like Track/Thumb (or Frame-returning GetThumb), fades arrow art unless keepSteppers is set, and caches `d.skinned` before later optional construction. It should be called at a **completed construction boundary**. Styling an empty host and then attaching a Track is not repaired by simply calling it again. This is now a characterized limitation, not hidden by a permissive mock.

A custom Texture Track fails at `GetRegions`. A legacy Slider with a Texture thumb uses `H.LegacySlider`, not the MinimalScrollBar path. This distinction supports the already completed Gargul #122 correction; it does not justify changing all Scoped scrollbars.

## Modernization and compatibility decision matrix

| Area | Current implementation / upstream alternative | Evidence and benefit | Risk | Decision |
| --- | --- | --- | --- | --- |
| Window Shell completion | Early outer flags / resumable public Shell | Fault injection establishes missing stages and retry growth; public recovery unavailable | Partial upstream state and duplicated resources | **Requires further evidence/API support; runtime correction blocked** |
| Scoped discovery/classification | Owned roots + synchronous decoration boundary / broad engine traversal | Actual Attune, What's Training and generic 10.2.8 paths pass; existing all-16 caller suite retained | Broad traversal could enroll foreign/native controls | **Retain existing implementation** |
| Empty/edge-only backgrounds | Explicit valid background classification | Existing negative regressions retained | Removing it restores raised-decoration fills | **Required — retain** |
| Decoration ownership | Weak synchronous new-child records, parent revalidation | Native children, foreign objects, coroutine/return/error cases remain tested | Name/level heuristics would exclude legitimate controls | **Required — retain** |
| Repeated backdrop clearing | Cached panel/root clearing / conditional read before write | Isolated guard removes 3,000 backdrop writes per 1,000 explicit fixture refreshes; adds 3,000 reads; timing ranges overlap | Live backdrop/redraw behavior and alternate objects require adapter checks | **Optional improvement; not implemented** |
| Panel primitive caching | Helper-local first application / call public Panel each refresh | Real Panel still fades/registers on reapplication; upstream idempotency bounds objects but does not mean zero recurring work | Removing cache increases work and could hide content | **Retain** |
| Soft borders | CreateSoftSkin tracks owned border policy / public defaults | Public defaults do not reproduce per-adapter borderless appearance, restoration and theme behavior | Appearance regression, especially shared/recycled widgets | **Required — retain** |
| Buttons/item slots | Public Button versus ItemButton with explicit semantics | Actual decoration paths pass. Posty BACKGROUND icons require the independent item-slot treatment | Generic button replacement can cover artwork | **Retain distinct paths** |
| Scrollbar dispatch | Minimal Frame contract + legacy Slider fallback | Exact five-version source tests; custom Texture Track negative control | Passing arbitrary texture-backed controls is invalid | **Required compatibility fallback — retain** |
| Dropdowns/menus | Owned descriptions and restoration / global interception | Existing menu regressions retained; LFG protected exclusion belongs to pending #125 | Global hooks or callback wrappers can taint native Search | **Retain; no shared menu changes** |
| Checkbox/radio/edit-box/tab treatments | Public primitives plus owned compatibility/state handling | Full suites preserve selected/disabled states, input geometry and original data | Blanket conversion loses native semantics or pool restoration | **Retain; no universal rewrite** |
| Fonts/heights | Public font + secret/invalid-height guards | Existing font-height and native-font regressions retained | Removing guards can turn restricted or unset sizes into errors | **Required — retain** |
| Accent | Window-specific custom accent/visibility plus public color getters | Global GetAccentColor is not equivalent to window-specific preferences | Silent preference/visual change | **Required — retain** |
| Settings UI | Public Plugin API plus existing legacy providers | Actual API 11 registration/open and 40-field integration suites pass; API 7 job retained | Removing fallback reduces supported environments/access | **Required for backward compatibility — retain** |
| Meter profile coupling | MeterStyle reads optional `_EDM_DB.profile.dm` / public skin getters | Used by both Details and ThreatClassic2; no equivalent public API supplies all meter-specific height/spacing/text settings | Internal schema can change; isolated fallback limits impact | **Retain isolated dependency; monitor** |
| Fresh bar-texture tables | Upstream returns fresh tables / local catalog cache | Cache is measurably faster but violates independent mutable consumer ownership | SharedMedia appenders/cache identities and invalidation can differ | **Rejected — invalid replacement contract** |
| Optional BorderRegion/RemovePortrait | Guarded addon-local usage / facade does not export them | Missing-export tests pass; no guaranteed replacement established | Requiring them would break standard facade | **Backward-compatibility optional path — retain guards** |
| Core loader/gates | Existing module lifecycle / newer global lifecycle rewrite | Full Retail/Forever, settings, missing-addon and toggle suites pass | New framework adds unproven complexity | **Retain existing implementation** |

No compatibility workaround was demonstrated to be obsolete. This is an evidence-backed retention decision, not an assertion that every possible optimization has been exhausted. Native EUI module UI styling and scoped third-party ownership are different responsibilities; automatically switching all adapters to new engine internals is not modernization.

## Measurements

Raw Windows-host observations are in `docs/eui-10.2.8-followup/host-contracts.json` and `host-modernization.json`. CI records its own Linux-host output as artifacts. The experiment changes only `loadfile` results in a fresh isolated Lua state; it never edits a production Lua file. All functional assertions remain enabled. Five alternating matched trials per variant; GC-stopped allocation churn is separated from post-GC retention.

| Workload | Current runtime | Isolated alternative | Interpretation |
| --- | --- | --- | --- |
| 1,000 explicit Scoped refreshes | 26 ms median, 23–29 ms; 3,391.74 KiB churn | Guard: 22 ms, 20–25 ms; 2,688.62 KiB | 4 ms / 1,000 calls (~15.4%) host median difference, overlapping ranges. About 703 KiB less modeled callback allocation; not a live FPS result |
| 1,000 theme refreshes | 25 ms, 21–30 ms | Guard: 22 ms, 21–25 ms | Same 7,000 child and 7,000 region reads in both; no discovery saving |
| Backdrop calls / 1,000 refreshes | 3,000 writes + 4,000 reads | 0 writes + 7,000 reads | Other counted font/alpha writes remain 3,000; this is a tradeoff, not zero cosmetic work |
| Disabled refreshes | 0 writes/child/region reads | Same | Timing at/below Windows clock resolution; allocation bookkeeping <0.5 KiB |
| 1,000 catalog builds | 7 ms median, 6–8 ms; 2,165.20 KiB churn | Invalid cache: below 1 ms; 0 KiB after warmup | Benefit is not permission to violate fresh-table semantics; calls occur at look refresh, not per gameplay frame |
| 10,000 Shell+ScrollBar pairs, five fresh trials | 23 ms median, 21–24 ms; 2,265.63 KiB temporary churn | No runtime candidate difference | 50,000 total pairs; 10 modeled UI objects and 1 resize hook stay constant; settled delta -0.0625 KiB per trial |

Cold initialization, first button and late discovery were below useful Windows timing resolution (0–1 ms per observation). No sub-millisecond precision is claimed. Scoped warm trials retained about 0.83 KiB in the measurement result/bookkeeping, with no additional frames, textures, fonts, hooks or script registrations. This is not a growing cache and is not live-client retained memory.

The candidate's installed runtime is exactly the baseline, so it introduces **zero new** polling, hooks, event subscriptions, objects or idle work. Existing Scoped explicitly scans visible owned roots on requested refreshes; first hidden roots are scanned once and subsequent hidden roots skipped. Its registered lifecycle/event callbacks and queued work are not literally absent. There is no new background workload from tests or documentation: they are excluded from the player package. The unchanged generic fixture makes 7,000 child reads and 7,000 region reads per 1,000 requested refreshes; a rewrite to eliminate those scans is neither authorized nor justified by a demonstrated material regression.

## Validation and release/development isolation

- Full portable Lua suite: **69 registered suites**, including the new optional API test; Lua syntax, catalog, settings, native controls, menus, decorations, Retail/Forever paths and existing independent fixes pass.
- New source matrix: nine named cases per version (one stage not applicable on 9.9.6), public facade per version, 10.2.8 internal contracts and API 11 settings implementation. Expected failure-characterization assertions pass; no shell recovery pass is claimed.
- Actual 10.2.8 generic/Attune/What's Training registrations pass; the all-16 caller CI job retains every actual installer. Historical decoration and negative pre-hardening controls remain unchanged.
- Optional external-source suites in the general runner still report their dedicated-job skips (including SPF source fixtures); they are not counted as new source-backed passes. CI artifact results distinguish host shapes from downloaded source.
- Reused #126 evidence confirms pending Gargul #122 with its exact Gargul 9.0.0 source and EUI 10.2.8. The fix is not copied into this branch. Current main still does not contain #122; an unchanged-runtime ZIP is not a Gargul queue fix.
- No shared runtime differences means no textual/runtime conflict with pending #122, #123 or #125. Integration order: documentation #126 and this tests-only PR can be reviewed independently; approved skin PRs remain separate. Any future Shell change needs the upstream contract first, then a new shared-helper review, full combined tests and in-game validation. No PR is merged here.

### Files and package

Changes are confined to tests, source/benchmark runners, one CI workflow and this evidence/report. `EUIAddonSkins/` has no changed files. The test job packages v1.7.1 without a version bump, verifies all **88** installed files against the exact commit and asserts the entire runtime equals the published baseline. The package is for reproducibility only; it is **not** a shell fix or a combination of pending skins. Do not replace an approved pending-skin test build with it expecting those features.

## Conclusions and approval boundary

1. Current public styling APIs remain the right default, subject to completed-object contracts; there is no evidence for replacing Scoped.
2. Legacy sliders, soft-border ownership, optional APIs, client/protection gates, native semantic colors, settings fallback and decoration exclusions remain necessary.
3. No workaround is proven obsolete.
4. There is a small measured backdrop-check opportunity requiring separate approval/live redraw evidence. Texture-catalog caching is rejected as a contract violation.
5. Private meter/profile/style dependencies are isolated but remain a compatibility watchpoint; no equivalent public replacement is established. Tests do not make them public.
6. No Scoped or Core runtime change is warranted by this follow-up. Widgets shell completion remains a real weakness, but safe recovery requires a stronger public contract.
7. Architecture is appropriately retained, with stronger testing rather than an unapproved rewrite.
8. The shell-helper work remains blocked; this does not block completion/review of the tests and modernization assessment.

Recommended in-game checks for any later approved runtime candidate: cold/reopen and theme changes in Attune/What's Training/Questie/BugSack; disabled skin + reload; combat deferral/recovery; pending Gargul queue source correction independently; no foreign menu changes. Do **not** inject failures or install tracing in the player addon. Hosted tests cannot certify rendering, native taint safety, FPS, or real WoW long-session memory.

**Recommendation: retain runtime; review testing improvements; await approval for any upstream coordination or separate optimization. Shell recovery remains BLOCKED.**
