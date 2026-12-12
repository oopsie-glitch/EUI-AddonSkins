# BugSack PR #120 final performance and stability audit

Date: 2026-12-12. Result: **READY WITH DOCUMENTED LIMITATIONS for integration review**. This audit does not authorize merging or publication.

## Scope and content identity

The user approved the navigation fix and Send bugs button/dialog visuals. Approved installed-code baseline: `866c8e447a3b41a14a6bb771dcbf0176894b2453`. Audit execution commit: `391f70795673e7dc357d8475f24c4c564c719012`. This report is a documentation-only follow-up; all files under EUIAddonSkins must remain byte-identical to the approved baseline. CI enforces that identity and checks the package against both HEAD and the approved baseline.

No runtime optimization was justified. Only tests, the branch-specific validation workflow and this report change during the audit. Production v1.7.0 remains untouched. Shared compatibility PR #119 is neither incorporated nor modified. No version, settings, shared helper or unrelated adapter changes.

[Audit workflow](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/49001866099) passed sources, package and independent download verification. Both standard push/PR validation runs also passed. Final documentation commit receives the same checks; exact final commit, artifact SHA-256 and links are recorded in PR #120 after completion.

## Ownership and lifecycle review

The native BugSack v12.1.11 change moved Send from the footer to a compact title action; v12.1.12 anchors search and counter to it. The old adapter's footer relocation pulled those controls into Previous. The approved fix identifies only the legacy footer topology and preserves the newer title-action anchors. Button decoration was not the established cause of that layout defect.

The title action uses the public EUI PageButton through the existing soft facade, retaining native bounds, tooltip and scripts. Its pushed wash reuses native artwork. The anonymous recipient dialog is outside the named main root; its native opener completes layout then focuses the edit box. An owned Send post-click observer validates the focused field, parent, paragraph/input and Confirm/Close anchor and script relationships. It inspects only the candidate dialog's direct children, bounded to 12, then caches the single reusable dialog. No UIParent enumeration, private upvalue access or global constructor hook is used.

The popup uses public shell/edit-box/button primitives; body text and its font remain native because upstream sizes the dialog from wrapped text height. Send/Close enabled labels update only when state changes. Parentage is revalidated before repainting; protected, secret, foreign or structurally changed candidates remain native.

No new OnUpdate, polling, recurring timer or navigation callback. Existing coalesced one-shot refresh and combat recovery remain in use. Existing scoped tab-selection hooks are owner-filtered; the test rejects any additional global hook. Native send is mocked in tests: no messages are transmitted.

## Source verification and test method

Pinned full BugSack sack.lua constructors/actions are executed with actual production BugSack adapter, Scoped.lua and Widgets.lua. Historical EUI helper bodies are extracted unchanged from the pinned engines, including Button, ApplyButton, ButtonBorder where present, PageButton, Shell and supporting functions. WoW frame, texture, font metrics and motion/template services are modeled; these are source-backed hosted tests, not live renderer or taint certification.

| Source | Revision |
|---|---|
| BugSack v12.1.10 | ee0fab31460d39e22f9a2d14149cd674366fef20 |
| BugSack v12.1.11 | 08ac7571c2415638f4c483f01f41afb37f21c577 |
| BugSack v12.1.12 | 853ae63bbc8553828a7851b266a961c9b6186615 |
| EUI v9.9.6 | 8c3d32e2745cf218dc279459994ff168f47418a8 |
| EUI v10.0 | fd5a4a19b6f5035e26d51928b79b2c912f4667df |
| EUI v10.1.3 | 1672b1986352477bc9f81051ebc4459a81070351 |

Latest checked releases remain BugSack v12.1.12 and EUI v10.1.3. File SHA-256 pins and all raw trial data are in the workflow measurements artifact; prior details remain in BUGSACK_SEND_POLISH.md and the source runner.

The 3 × 3 × 2 matrix covers Retail and Forever. All 18 candidate combinations pass. Sensitivity controls produce 12 expected v1.7.0 navigation failures and 30 expected layout-only Send/popup failures; these are deliberately asserted negative controls, not skipped tests.

Coverage includes counts 1/1, 80/80 and 999999/999999; native Previous/Next and first/last behavior; empty/matched/unmatched/cleared search; Highlight and tabs; source anchor geometry; popup focus, validation, Enter/Escape and Close; enabled/disabled buttons; repeated opening; themes; late initialization; disabled skins; combat deferral/recovery; foreign focus; missing focus API; protected popup; secret focus; changed parent isolation; preserved actions and return behavior. UIParent.GetChildren throws throughout the fixture to reject global scans.

## Matched performance

Five fresh Lua states per treatment and matrix combination, alternating treatment order. Table below is the latest source/EUI Forever configuration from audit run 49001866099. Values are total hosted CPU ms; final column compares the approved Send/dialog implementation with the earlier approved layout-only baseline `aafe8f6a06c92bb916d33c5c9262fa98d126bb7a`. The current audit runtime is identical to approved 866c, so this is not a claimed audit optimization.

| Workload | Native ms | Layout-only ms | Approved final ms | Final − layout ms (%) |
|---|---:|---:|---:|---:|
| Cold activation | 0.088 | 0.436 | 0.462 (0.454–0.470) | 0.026 (6.0%) |
| 1,000 reopen operations | 2.744 | 224.912 | 232.185 (229.969–238.030) | 7.273 (3.2%) |
| 1,000 popup operations | 6.630 | 237.794 | 253.501 (250.982–258.052) | 15.707 (6.6%) |
| 1,000 search operations | 6.856 | 99.555 | 107.400 (100.063–114.663) | 7.845 (7.9%) |
| 1,000 theme operations | 0.088 | 71.811 | 77.815 (76.843–85.437) | 6.004 (8.4%) |
| 1,000 refresh operations | 0.019 | 70.678 | 75.465 (74.340–79.168) | 4.787 (6.8%) |
| 1,000 disabled operations | 0.019 | 0.092 | 0.093 (0.091–0.106) | 0.001 (1.1%) |

Final-column ranges in parentheses beside final timings are min–max across five trials. Absolute cost matters: compared with layout-only, the final dialog adds about 0.016 ms per popup cycle and 0.007 ms per main reopen in this run. The much larger native-versus-skinned totals include the existing EUI styling and shared refresh machinery, not just this polish. Small differences/percentages are sensitive to runner noise and are not FPS predictions.

The approved implementation still performs existing full-main refresh geometry work: 20,000 geometry writes per 1,000 full refreshes in the latest topology. Theme and search refresh costs are measurable; they run from UI events, not continuous gameplay. Rewriting that established layout without a demonstrated defect would exceed this audit and risk approved behavior. No speculative cache or optimization was added.

## Memory and resources

Latest modeled warm totals: native 29 frames / 27 textures / 17 FontStrings / 2 hook registrations; layout-only 38 / 40 / 17 / 82; approved final 43 / 51 / 17 / 94. The final increment is bounded first-use decoration and owned state/discovery hooks. The audit adds **zero runtime objects, hooks or subscriptions**. Counts include modeled native and EUI services and are not a live global UI census.

After warmup, all measured 1,000-operation workloads allocate zero additional UI objects or hooks. A 1,000-popup workload creates about 32,034.6 KiB transient Lua heap with GC stopped, versus 31,558.1 KiB layout-only; post-GC delta is identical at 0.461 KiB including measurement bookkeeping. It is allocation churn, not retained growth. Search retains one bounded final native result state (~6.56 KiB); this is not progressive pooling growth.

An additional 5,000 mixed cycles (open, recipient validity changes, close, themes, options, disabled/re-enabled and combat recovery) took 1,357.658 ms total, with 164,415.692 KiB stopped-GC churn and 0.305 KiB post-GC delta. Frames/textures/fonts/hooks each grew by zero. No pending timers remained.

With the panel closed, 1,000 theme notifications took 3.552 ms, zero hierarchy reads, geometry writes or paints, zero UI/hook growth and 0.180 KiB post-GC delta. The callback still advances its bounded revision, but does not repaint hidden controls.

Repeated valid-recipient edits do not rewrite unchanged label fonts. No unbounded cache was found: ownership maps are weak-keyed, the dialog cache holds one reusable native dialog and theme state is a revision number.

## Regression, packaging and skips

The full available Lua regression runner and packaging/catalog validation pass. Existing AtlasLoot, Posty, LFG/menu, settings and SPF source-shaped regressions remain intact. BugSack exact-source coverage is mandatory in the dedicated source job.

Optional sources not supplied to the general package job are reported separately: Spy SharedMedia investigation; Details native geometry/persistence; SPF Nearby Services, Compass, Utilities and coordinated source audits. These are **not claimed as fresh exact-source passes**. General package execution also reports the BugSack source fixture unavailable there; the required dedicated source matrix independently runs it with all pins.

The installation artifact contains exactly 88 files under one EUIAddonSkins folder. No fixtures, third-party archives, development scripts or workflow files are installed. Version/interface metadata remain unchanged. The package job compares every entry to HEAD and approved 866c, then a separate job downloads the artifact, checks its SHA-256 and compares all 88 bytesets against final HEAD. Artifact SHA and final run are recorded on PR #120, avoiding a self-referential commit hash in this report.

## Remaining limits and in-game checklist

The user has approved actual visual output. Hosted tests cannot establish real font rasterization, FPS, secure execution or live combat taint. Native mail/group/network behavior is not exercised; BugSack sending is isolated and mocked.

A missing/redirected focus API, protected popup or changed private dialog topology safely leaves that popup native. If Send was opened before adapter activation, reopen after activation; no global discovery fallback is introduced. Disable guards stop new processing; public EUI primitives retain their established restoration semantics rather than a new skin-wide rollback guarantee.

For final live spot-check: after /reload, open BugSack, search and clear; check 80/80 and first/last navigation; open Send, type/erase recipient, verify Send disabled/enabled, Enter/Escape/Close and tooltip; change accent and scale; reopen and cross combat boundaries. Confirm no overlap or altered approved visuals and no taint errors. Sending real reports is unnecessary for visual checks.

**Recommendation:** approved runtime is suitable for integration review with the documented fallback and live-client verification limits. No merge, tag, release or production change is performed by this audit.
