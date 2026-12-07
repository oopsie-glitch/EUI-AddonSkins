# v1.6.10 integration audit

Release preparation PR: [#117](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/117).
No merge, tag, release or platform upload is authorized. The final PR report links
the exact successful Actions run, candidate commit, measured results and installable artifact.

## Baseline and traceable scope

Published v1.6.9 and main: `5648e521a89d4715128aaf7fa3c7427790203b5e`.
Annotated v1.6.9 tag: `d2894c6c1c604f71c973273160b5004784045ec5`.
Proposed version: **1.6.10**. Core, all three client TOCs and both changelogs agree.

| PR | Included approved head |
| --- | --- |
| #109 | `70fc50eb861448e4a46e767cf868b3b39198d4b2` |
| #111 | `776f33ba9f87010cd3b962bb136173f7871cf2f5` |
| #112 | `4464ae03c7e6c261dd06ad38ed8d4a38bbad19ac` |
| #114 | `29f57188762c3e49432ae2c65e8975f55155d829` |
| #115 | `c5647441b3506704c69c6c0ce781f9dad6332787` |
| #116 | `bfda3bd339afe33268985c7e32cef7cf55d6f5d1` |

Integration order: 109 → 111 → 115 → 116 → 112 → 114. Each merge commit retains
the original PR head as a parent. The only textual conflict was tests/run_lua.py;
both plugin settings and all SPF suites are retained. Clean textual merging did
not establish semantic compatibility: SPF's settings providers still used the
old Appearance/Handler signature. Those calls now bind their own IDs, and the
native plugin exposes a fourth categorized page for the existing SPF providers.

Current Core 1.18.4 creates a native notification frame per Journey Stops subscription. The latest-source zero-total-object assertion is replaced by a matched native/skinned attribution check; all original historical resource assertions remain. This is an upstream allocation behavior, not an EUI leak fix. The final report records measured growth and does not claim zero total native frame growth on this dependency. The latest mixed zero-total-object assertion is explicitly skipped; the approved-source coordinated five-module stress remains mandatory.

No approved skin adapter was edited for release integration. The scope verifier
compares every packaged skin with its selected PR head, or v1.6.9 for unchanged
skins. It also checks all side-branch commits against the selected histories.
The [source manifest](RELEASE_1.6.10_SOURCES.json) pins every packaged blob.

Excluded: current heads of #69, #97, #91, #87/#88, #105, #113, unfinished World
Quest Tracker / Waypoint work and all other unrelated drafts. Previously
published portions of historical work remain part of the v1.6.9 baseline.

## Settings and catalog

The [complete inventory](settings-inventory.json) and
[native settings mapping](NATIVE_SETTINGS.md#v1610-combined-spf-integration)
record 40 persistent preference fields, 39 value controls and 9 actions/access
controls. All 35 published preference fields remain covered.

SPF contributes five existing fields: Tracker enabled/opacity, Compass
enabled/opacity, and shared utility opacity. Defaults are true/0%, true/0% and
100%, respectively. Nearby Services has no separate appearance preference.
Journey Stops and Farming share one opacity; the two native Open actions do
not create settings. No SPF reset handler is invented. Existing addon resets
keep their original semantics. Skin activation toggles remain in Blizzard Skins+.

The catalog has **54 skin factories for 51 distinct third-party addons**:
one newly supported addon, SPF, with four registrations covering five modules.
These are not five new addons. No new direction-arrow factory or settings exist.

Frontend tests include actual EUI Plugin API/search builders, Retail/Forever API
shapes, all original provider setters/resets, SPF actual adapter bridge tests,
fresh/saved values, default reads without writes, dependency gates, cached
cross-page callbacks, search, missing/disabled targets, combat and fallback.
No preference migration, duplicate DB or native SPF SavedVariables writes.

## Compatibility and combined validation

The release workflow preserves selected native source suites and relevant
published regression checks rather than substituting old standalone green CI.
All available Lua regressions and package validation run on the combined tree.

Historical SPF coverage retains 1.51.4 / 1.51.5 and Core 1.17.8 / 1.17.9, with
later approved fixtures through SPF 1.52.2 / Core 1.18.2. Current release checks
also pin SPF **1.54.2**, `8c891513dae8c138190e05fc55d9683047664e9b`,
and Core **1.18.4**, `03fb638d6cd781cec2d353b2fa14f5e1fb2e40d2`.

Core 1.18.4's public API hub batches notifications by rendered-frame GetTime;
the hosted Compass fixture now models that contract and SafeCall's success
return. These are test-only adaptations, not changes to native runtime or our
approved compass. Source archive/body and packaged-wrapper checks identify
which upstream files are actually executed.

Posty uses verified 1.0.15; LFG uses both exact supplied archives including
2.12.0; AtlasLoot covers 13014 and 13051 with Classic-only isolation.
RareScanner Forever 1.60.1.14 and the pinned Retail lifecycle remain covered.
Pinned EUI menu/compositor/decorations preserve their ownership and reset tests.

## Performance, resources and safety

Five-trial paired benchmark suites compare published or approved standalone
adapters with this combined tree, plus native controls where meaningful.
Raw reports/logs distinguish milliseconds, ranges/MAD, stopped-GC allocation
churn and post-GC retention. No skin optimization was added during integration.

SPF's coordinated one-VM stress exercises all five modules, native route/time
updates, theme/opacity changes and restoration. Per-module trials cover pooled
rows, large lists, cold/warm opens, hidden states and combat recovery.
The settings addition creates metadata only until options open; it adds no
gameplay hooks, timers, scans or OnUpdate callbacks. Ordinary routing and
navigation calculations are untouched. Native public API notifications are
unsubscribed after compass discovery as in the approved implementation.

Absolute timings, variability, resource growth and final CI outcomes are in the
final PR report and linked Actions measurement artifacts. Do not equate hosted
CPU timings with WoW FPS or simulated protection checks with live taint safety.

## Package gate

The established scripts/package.py workflow builds one EUIAddonSkins folder:
**88 installable files**, including all runtime modules, three matching TOCs,
media and the exact MIT license. It excludes tests, scripts, docs, CI and
third-party source archives. An independent Actions job downloads the uploaded
installation artifact and compares every file byte-for-byte with the same
commit and strict blob manifest. The final PR records ZIP SHA-256, runtime-tree
SHA-256 and GitHub artifact digest separately.

The source suites may report ordinary package-run skips when external pins are
not supplied; dedicated source jobs are responsible for those cases. A skipped
test is not counted as passed. Unavailable native upstream tests are listed in
the final CI report. Client rendering, full logout/login, FPS and live taint
verification cannot be certified by hosted jobs.

## Accepted limitations and final client checks

- LFG's brief native copper field-border flash is accepted. Removed setter hooks
  are not restored.
- Some first Farming Tour private-map openings may need /euiskins refresh.
  No global discovery scan or polling is added.
- Compass may have a one-frame native appearance during lazy initialization.
- Direction Arrow remains entirely native.
- RareScanner's startup rectangle is currently not reproducible, not confirmed fixed.
- Existing main-only HFG/other historical limitations are not silently changed.

Before publication, review the candidate in Retail and Forever: native settings
search and all four pages; SPF 0% defaults and independent saved opacity;
reload/relogin; all five SPF modules; Posty text/status and icon visibility;
RareScanner alert/Explorer/search; AtlasLoot Classic and both excluded modes;
LFG first-open checks and Raid Manager; theme/scale/combat recovery. Native
mail/group actions must retain their normal confirmations and interactions.

Final recommendation belongs to the completed PR gate, not to an intermediate
green standalone run. Publication remains pending explicit user approval.
