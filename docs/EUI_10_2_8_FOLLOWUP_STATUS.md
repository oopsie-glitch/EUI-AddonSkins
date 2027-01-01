# Follow-up to the 10.2.8 audit

31 December 2026. Documentation only. Implementation/testing work is isolated in [draft PR #127](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/127), initially `932a7a23008b8448676a00348b3782e7c46804e4`. [Full decision matrix and recovery proposal](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/932a7a23008b8448676a00348b3782e7c46804e4/docs/EUI_10_2_8_FOLLOWUP.md).

The audit's architectural retention recommendation stands. Its shell-helper recovery proposal now has an explicit blocker, established by executing pinned upstream function bodies rather than only a throwing primitive substitute. The user chose to leave runtime unchanged and complete the remaining tests and assessment.

## Newly established limitation

In [EllesmereUI 10.2.8 WindowEngine](https://github.com/EllesmereGaming/EllesmereUI/blob/289fe6841d5be41c9dab7200aa82f92d907d7e96/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua), Shell can cache its bg before overlay/resize initialization completes. AtlasBorder records completion before creating/registering its frame. Injected failures can therefore lead to normal-returning retries with missing decoration. Failure before a texture is cached can also cause another allocation per blind retry.

The public facade supplies no transaction, completion/stage result or supported reset. A local helper cannot distinguish these cases reliably. Private FFD repair, broad subtree clearing and partial recovery are rejected. No developer has been contacted.

**Shell-helper correction: BLOCKED.** The current outer cache weakness remains, but there is no justified safe runtime fix yet. This is not a claim that the observed live Gargul scrollbar exception is a Shell failure, nor evidence of a newly established release-blocking v1.7.1 failure.

Proposed next step, requiring separate approval and coordination with the upstream maintainer: an upstream-owned resumable Shell contract that retains partially allocated resources, commits each hook/registration exactly once, reports complete/pending/terminal failure distinctly and guarantees bounded resource counts under repeated faults. Until available and independently tested, neither the helper nor Scoped completion flags are changed.

## Other completed assessment

- Exact source-contract tests now cover 9.9.6, 10.0, 10.1.3, 10.2.7 and 10.2.8 scrollbar shapes, optional methods, full facade dispatch, partial failures and source-body idempotency.
- API 11 RegisterPlugin/OpenPlugin is tested alongside the existing API 7 lifecycle/search fixtures. Relevant private dependencies are tested behaviorally without adopting additional private runtime APIs.
- Actual Attune and What's Training registrations remain compatible with inspected 10.2.8 decoration behavior; all 16 scoped installers retain their existing regression coverage.
- Five paired in-memory backdrop-check experiments identify a small host allocation opportunity, with overlapping timing ranges and no proven live benefit. No runtime optimization is incorporated.
- Caching fresh bar-texture catalog tables is rejected because it violates independent mutable-consumer ownership. Details and ThreatClassic2 both consume MeterStyle; the original exposure scope is retained.
- No workaround is demonstrated obsolete. Legacy sliders, soft-border ownership, settings fallback, protection and decoration guards remain appropriate.
- The completed Gargul #122 fix remains independent and is not copied into #127. Other pending skin PRs are not modified.

The new tests explicitly characterize known failures. A passing characterization is not a passing recovery implementation. Hosted measurements do not certify live rendering, FPS, WoW memory lifetime or taint safety.

PR #126 remains documentation-only. PR #127 contains tests, CI, benchmark tooling and reports, with no changed production Lua, version or release behavior. Review them independently; any future runtime recovery or optimization requires its own approval and validation. Nothing is merged, tagged or published.
