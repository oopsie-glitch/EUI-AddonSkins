# Working on EUI AddonSkins

Use the task reading paths below; docs/DESIGN_AND_DEVELOPMENT.md owns visual standards, reference choices and the guide authority map. Compliance with every applicable rule is mandatory; full-document reading is required only where specified below or when scope cannot be bounded safely. Reading fewer sections never reduces applicable validation.

## Task reading paths

Read this file in full. For every task, read Design's Task workflow and verification, Working procedures and publication boundary, and Completion criteria, applying them within the authorized scope. Before editing, read the sections for the selected task below. Combine paths when scope overlaps and expand them when scope changes.

Here Design means docs/DESIGN_AND_DEVELOPMENT.md, Engineering means docs/ENGINEERING.md, Contributing means CONTRIBUTING.md, Release means docs/RELEASING.md, and Benchmarks means benchmarks/README.md. Section numbers below refer to Engineering.

| Task | Required reading beyond the common sections |
| --- | --- |
| Small skin fix | Design: Visual identity, Architecture and consistency, closest Reference implementations entry and its relevant tests/exceptions. Engineering: 1, 5–8; 2 for callbacks/scans, 3 for shared/pooled widgets or menus, 4 for fonts/input/hooks, Scoped decoration ownership for traversal/decoration changes. Contributing: Branches; Shared code if a helper is affected. Release: Packaging. |
| New skin | Full Design and Engineering. Contributing: Branches and Shared code. Release: Packaging. Benchmarks: relevant workload and interpretation rules when performance changes. |
| Shared utility change | Full Engineering. Design: Visual identity, Architecture and consistency, relevant reference entry/tests/exceptions. Contributing: Branches and Shared code. Release: Packaging. Inspect all callers and relevant tests as required below. |
| Performance audit | Engineering: 1, 2, 5–8 and other sections for the measured paths. Design: Architecture and consistency, plus Visual identity for affected UI. Benchmarks: prerequisites, selected workload and all interpretation/caveat paragraphs. Add the skin/shared path before implementing a fix. |
| Release preparation | Full Contributing and Release. Engineering: 6–7 and the rules applicable to every selected change. Design: visual/architecture rules applicable to selected changes. Review relevant benchmark evidence and unresolved concerns. |
| Documentation/tooling maintenance | Contributing: Branches and any rules affected by the change; owning guide sections. Add the runtime, performance or release paths if the scope reaches them. |

Read Benchmarks' prerequisites, selected workload and interpretation/caveat paragraphs whenever comparative performance work is needed, including for skin/shared changes. Read Release's Versions and channels when version/channel metadata is involved, and the full release path before release preparation or publication. Read other sections whenever the work touches their subject; an uncertain boundary requires broader reading, not an exemption. Keep complete rule paragraphs, table rows, qualifications and exceptions together. Full-document reading remains appropriate for broad changes or unclear scope.

## Efficient context and tools

- Use `rg --files` for file discovery and `rg -n` with explicit paths/globs for targeted searches. Locate headings/symbols, then read bounded sections including relevant exceptions and callers. Batch independent read-only operations where practical.
- Links identify authorities, not recursive reading requirements. Do not reload already supplied instructions or follow every reference. Read only relevant implementation references, API material and historical evidence.
- Reuse loaded context unless task scope, source revision or relevant requirements change. Refresh affected material when they do. Routine reads need no formal log; retain task evidence and unresolved concerns required by the owning guides.
- Run normal commands; use automatic RTK filtering when available. Do not assume a global RTK.md reference is expanded or loaded. Follow reported truncation recovery; recover raw output with `rtk bypass <cmd>` when filtering obscures required evidence (for example unexpected emptiness, garbling or an exit-code contradiction). This bypasses output filtering only, never sandbox permissions. RTK is optional for contributors and CI; no global configuration change is required.
- Before API-dependent changes, establish the actual addon version and client. Verify Forever and Retail separately. If using optional wow-addon-dev, select the correct client target explicitly and load only relevant skills/API references. Otherwise use actual target source and client-specific API references. Verify signatures, security annotations, secret-value restrictions and compatibility; distinguish source declarations from demonstrated runtime behavior. Record relevant API evidence and uncertainty in the task report. Neither client proves the other, and no external plugin is required for contributors or CI.

## Engineering checks

Apply docs/ENGINEERING.md through the task reading paths before adding or revisiting a skin, changing shared utilities or reviewing performance. Use benchmarks/README.md to choose repeatable workloads when needed. Historical reports in docs/history/development are evidence for earlier snapshots, not pending work. Carry forward unresolved concerns in the relevant task or release notes.

## Branches and scope

- Start each task from current main: skin/<addon>-<change> for an integration, fix/<shared-change> for shared code, chore/<maintenance> for tooling/docs.
- Keep branches focused and untagged. Do not combine unrelated addon changes until preparing release/<version>.
- Keep main's runtime at the latest validated release. Documentation and build-system maintenance may follow without a new addon version. Update Core, client TOCs and changelog versions together at release preparation, not independently in each task branch.
- Before retiring any branch, verify its head is an ancestor of main. Preserve unmerged work, contributor pull requests and published tags. Record retired branch heads in docs/history/BRANCHES.md or a merged pull request.

## Shared Lua changes

- Put addon-specific behavior in its skin module. Do not change every integration's defaults to fix one addon.
- Before editing Widgets.lua, Scoped.lua, Core.lua, Loader.lua, Accent.lua, Menus.lua, MeterStyle.lua, DetailsSettings.lua or DetailsLayout.lua, inspect their callers across all skins and relevant tests.
- Prefer existing options or a small opt-in extension with backward-compatible defaults. Keep target-specific detection and layout values in the skin module.
- Review shared changes in a focused commit. Identify affected integrations and explain intended effects on both opted-in and unaffected callers.
- Preserve native actions/returns, secure-frame handling, coroutine behavior, target/toggle gating, load order, dynamic controls and theme/accent refreshes.
- Coalesce construction/setter bursts or repaint only owned controls. Preserve synchronous completed-window/tab styling where it prevents native UI flashes. Do not add global AceGUI replacements or polling to solve an integration-local problem.
- Add meaningful regression coverage for the reported failure and affected existing callers. For callback changes, include dynamic controls, repeated calls/hook reuse, disabled skins and combat deferral where applicable. Do not weaken existing assertions to make a merge pass.

## Integration and validation

- Retain each skin's RegisterSkinDefinition factory, the single-folder packaging layout, Lua catalog, Python packaging catalog and all client TOC entries. New integrations must appear in all relevant catalogs/manifests.
- Merge complete, selected work into one release branch. Resolve shared-file conflicts by preserving both intended behaviors; never choose one entire file blindly.
- Run python3 scripts/package.py on the combined final tree. It validates Lua, the regression suite, manifests, version and installation ZIP. Rerun after runtime or packaging changes.
- Review the complete diff, excluded development files, exact MIT license and all required runtime files before publication. CI is validation only; it must not upload on branch pushes or pull requests.
- Actual WoW behavior is not established by mocks. Report limitations honestly and leave changes whose safety cannot be justified untouched; do not require the user to profile or debug the addon to complete feasible checks.
- Published tags are immutable. Publishing requires explicit user instruction. Use the existing release workflow and exact validated commit; no duplicate tags or unnecessary platform uploads.
