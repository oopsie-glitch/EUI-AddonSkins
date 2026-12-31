# Reproducing the read-only 10.2.8 audit

These are documentation/research helpers, not installed addon code or proposed
runtime changes. They read immutable sources, run Lua in an isolated host and
write evidence outside the checkout. No WoW client, auction, bid, search,
message, protected action or live addon file is invoked.

## Layout and prerequisites

Use a separate working directory with these names (the captured harnesses
intentionally use fixed audit-folder names so the original commands are exact):

```text
workspace/
  _eui1028_audit_20261231/       # this documentation branch, production runtime
  _eui1028_upstream_20261231/    # EllesmereUI git history; no checkout needed
  _eui1028_evidence/            # generated evidence
```

Requires Git, Python 3 and **Lupa 2.6 / Lua 5.4**, available in the isolated
Python runtime used for this audit. Install research dependencies in a separate
virtual environment if needed. No dependency is added to the addon or its CI.
Windows `os.clock` has approximately 1 ms resolution in this run; do not treat
sub-resolution cold samples as free operations. Linux/native WoW numbers are
not inferred from these measurements.

Read `EUI_10_2_8_EVIDENCE.json` for the immutable main, upstream tags and draft
head pins. Clone/fetch those objects read-only. The docs branch's runtime must
remain byte-equivalent to production `8096d5dfbd939ee2266e4a630ce40bea0bf578d4`.
The upstream primary tag resolves to
`289fe6841d5be41c9dab7200aa82f92d907d7e96`; do not silently substitute main.

From the AddonSkins audit clone, fetch the read-only draft references required
by the source inventory:

```sh
git fetch origin refs/pull/122/head:refs/remotes/origin/audit-pr122 refs/pull/123/head:refs/remotes/origin/audit-pr123 refs/pull/125/head:refs/remotes/origin/audit-pr125 refs/pull/91/head:refs/remotes/origin/audit-pr91 refs/pull/118/head:refs/remotes/origin/audit-pr118
```

Verify each fetched head against the report. If any moved, stop calling that
run a reproduction of this snapshot; fetch the recorded SHA instead.

## Prepare inputs without changing runtime

From `workspace`, create `_eui1028_evidence/baselines.json` from the evidence
file's `baselines` object. Copy the eight scripts under
`docs/eui-10.2.8-repro/` into that evidence folder. Run scripts from workspace,
not from inside either checkout:

```sh
python _eui1028_evidence/collect.py
python _eui1028_evidence/collect_extra.py
python _eui1028_evidence/analyze.py
python _eui1028_evidence/globals.py
python _eui1028_evidence/probe_api_suite.py
python _eui1028_evidence/probe_decoration.py
python _eui1028_evidence/probe_delta.py
python _eui1028_evidence/probe_failure.py
```

`collect.py` reads all 27 available 10.x tags and exact source diffs/hashes.
`collect_extra.py` reads plugin/palette/profile sources and pending adapter
snapshots; it does not check out those drafts or install them. Git partial
clones can download missing immutable blobs during these reads.

`analyze.py` produces a **lexical** dependency inventory, not a Lua type checker.
Review references in context: `skin.rare`, `skin.Colour` and
`skin.BORDER_ORDER` in Hunter's Field Guide/ItemTree are target-native tables,
not EUI facade calls. The checked-in exposure matrix has these false positives
removed. API member presence does not establish template or ownership safety.

## What each probe establishes

- **Facade suite:** executes each actual SkinAPI file with controlled native
  services; validates API4, getter arity, late binding, shell key currying,
  nil-containing returns and master/per-addon toggles. Runs unchanged production
  tests; scoped-installer observation is injected into the loaded string in
  memory, not written to Scoped.lua. Expected: 68 tests, all 16 real installers.
- **Decoration:** supplies actual CompleteSetup/ButtonBorder/ApplyButton/
  Button/Panel bodies to the existing scoped fixture. Pixel painting/native
  templates are modeled. Expected: 37 passing version/registration combinations,
  zero false panels and zero warm UI-object/hook growth. The pre-hardening
  helpers are loaded from Git into memory; generic, Attune and What's Training
  must fail with `SCOPED_DECORATION_FILL` on current raised/empty-bg source.
- **Delta:** executes actual TabIsSelected and ArmPendingSnap. Expected:
  explicit selection overrides survive both versions; owner fallback and
  refusal-safe pending-snap behavior differ as documented in 10.2.8.
- **Failure cache:** production H.Shell with a deliberately throwing cosmetic
  primitive. Expected current behavior: first call fails, second does not retry,
  primitive call count one. This is a controlled latent recovery finding,
  not a new game error or proposed exception suppression.

The existing historical scoped source runner is useful background but is
**not executed unchanged for this audit**: it temporarily replaces runtime
helper files for its negative control. This read-only audit uses the in-memory
control above instead. Do not copy its temporary-write strategy into this run.

## Completed Gargul correction

Use PR #122 at exactly `3e2d0091c169af5261a9615e90d02b1dc80f5aef` in a separate
research clone. Its existing `scripts/test_gargul_queue_sources.py` supplies
actual Gargul 9 ScrollBar construction and native BidderQueue open/close bodies.
Import the module in a one-off Python process and set its in-memory `EUI` list
to `[('10.2.8', '289fe6841d5be41c9dab7200aa82f92d907d7e96')]`, then call `main()`
from that PR clone. Save the result JSON outside the checkout. Do not edit the
runner, runtime or pinned branches to add a permanent version during this audit.

Expected: published v1.7.1 and the pre-fix PR head fail with nil **GetRegions**;
the completed correction passes five fresh trials. The runner performs no real
auction/bid and modifies no addon Lua. This confirms existing work remains
compatible; it does not reopen Gargul or authorize a duplicate fix.

## Integrity and limitations

After all probes:

```sh
git -C _eui1028_audit_20261231 diff --exit-code 8096d5dfbd939ee2266e4a630ce40bea0bf578d4 -- EUIAddonSkins scripts tests .github CHANGELOG.md
```

The documentation branch must contain only `docs/` changes. Verify that every
primary source hash matches the evidence, and that no upstream working tree
was edited. Standard repository CI should pass on the final docs-only commit.
No installable test ZIP or release artifact is needed for this audit.

Keep external-source skips separate from passes. Native menu rendering,
template/mask/pixel pools, protected calls, secret client state, actual alpha
behavior, screenshots and game FPS are not certified by these hosted probes.
Use the main report's focused client checklist if implementation is later
approved or a concrete new incident requires a diagnostic.
