# BugSack navigation layout correction

Status: draft candidate, in-game approval pending. Production comparison:
v1.7.0 / `34e042ef9c61833cfeb7615f20d833eb0b8b9f6a`.
The runtime correction is `1ff11a0a640885f71f30cb77cbbbe82e42f2e2ad`;
subsequent commits add documentation/test assertions only.
[Draft PR #120](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/120).

> The layout phase below was approved in-game. The subsequent [Send action and dialog polish](BUGSACK_SEND_DIALOG.md) adds cosmetics while preserving these corrected anchors; statements below about leaving title artwork native describe the original layout-only snapshot.

## Verified cause

This is an outdated **BugSack-specific layout assumption**, not a demonstrated
EUI ButtonBorder regression. BugSack
[`08ac7571`](https://github.com/funkydude/BugSack/commit/08ac7571c2415638f4c483f01f41afb37f21c577)
(10 December 2026, released as v12.1.11) replaces the old footer Send action
with Highlight, moving Send beside Close in the title bar. The page counter
follows Send. v12.1.12 then makes the visible search field follow Send too:

`Close ← Send ← Search ← Count`.

Our v1.7.0 adapter unconditionally clears Send's anchors and assigns a
160×28 footer button in the window centre. Its dependents follow it into the
navigation row, although their parent remains TitleContainer. Parentage alone
does not constrain a region's anchors to the header.

The screenshot's Highlight plus visible search matches this new construction
contract. The exact installed BugSack metadata was not separately supplied;
the latest public release inspected is v12.1.12. Tests execute its entire sack.lua.
Public EUI Button implementations from 9.9.6, 10.0 and 10.1.3 do not change
the supplied button's native dimensions/anchors. A direct helper bounds test
confirms this on each extracted source. Raised decoration is not the cause
of the displaced counter/search.

## Minimal correction and preserved behavior

Only **EUIAddonSkins/Skins/BugSack.lua** changes at runtime.

- Apply the old footer Send treatment only after its original LEFT → Previous
  RIGHT relationship and direct BugSackFrame ownership are verified. Cache this
  fact weakly because our own existing footer styling then changes those anchors.
- Leave the new title Send action, its dimensions, anchors and all native state
  artwork unchanged. Unknown future Send layouts also remain native.
- Change the new Highlight button's height once to 28, matching our already
  approved Previous/Next footer. Preserve its native left/right span, generic
  EUI styling, click handler, text selection and enabled-state logic. It gets
  no new hooks, wrapper, background or label-state system.

Previous/Next keep the existing EUI 110×28 dimensions and footer anchors. Tabs,
Wipe, older footer Send, main window dimensions, text fonts, colours, scroll
controls and native search behavior retain their existing handling. Header
Send intentionally retains its native glyph and hover/pressed/disabled art;
generic text Button styling would erase an icon-only action.

There is no new polling, timer, OnUpdate callback, global hook, recurring
layout calculation, UI object or settings storage. The new Highlight height is
not written again during warm refreshes. Native selection/navigation/search
callbacks and return behavior are not replaced.

## Source and geometry evidence

All files are fetched at immutable pins and SHA-256 hashed in
[test_bugsack_navigation_sources.py](../scripts/test_bugsack_navigation_sources.py).
The compact evidence file retains these hashes; raw five-trial data are uploaded
by the dedicated Actions workflow.

| Source | Revision |
|---|---|
| BugSack 12.1.10 | `ee0fab31460d39e22f9a2d14149cd674366fef20` |
| BugSack 12.1.11 | `08ac7571c2415638f4c483f01f41afb37f21c577` |
| BugSack 12.1.12 | `853ae63bbc8553828a7851b266a961c9b6186615` |
| EUI 9.9.6 | `8c3d32e2745cf218dc279459994ff168f47418a8` |
| EUI 10.0 | `fd5a4a19b6f5035e26d51928b79b2c912f4667df` |
| EUI 10.1.3 | `1672b1986352477bc9f81051ebc4459a81070351` |

EUI 10.1.3 and BugSack 12.1.12 were the latest public releases when checked
on 12 December. These are fixture pins, not runtime version gates.

The actual upstream constructor, show/update functions and native actions run
in isolated Lua. The anchor solver models frame/FontString anchor equations,
including multi-anchor stretch. Numbers below are UI coordinates relative to
the native 800×310 window, left/bottom/right/top. Text width is a deterministic
host approximation; it is not WoW glyph rasterization.

| Region, BugSack 12.1.12 Forever | v1.7.0 | Candidate | Native |
|---|---|---|---|
| Previous | 12 / 44 / 122 / 72 | unchanged | 8 / 8 / 208 / 48 |
| Next | 678 / 44 / 788 / 72 | unchanged | 592 / 8 / 792 / 48 |
| Send | 320 / 44 / 480 / 72 | 746 / 284 / 770 / 308 | same as candidate |
| Search | 114 / 50 / 314 / 66 | 540 / 288 / 740 / 304 | same as candidate |
| 80/80 | 67 / 52 / 103 / 64 | 493 / 290 / 529 / 302 | same as candidate |

Thus the whole counter is inside Previous in the broken fixture; search
overlaps it by **8 UI pixels** horizontally. The correction restores the
native header chain, without offsets or extra window width. Highlight retains
its native horizontal endpoints and matches the existing footer's vertical
bounds, avoiding the old 40px control extending into the relocated tabs.

### Regression sensitivity

18 combinations: three BugSack revisions × three EUI helpers × Retail/Forever.
The unskinned native control is tested independently. The v1.7.0 adapter passes
the older 12.1.10 contract, but fails 12 negative cases:

- 12.1.11: title Send is relocated/its state art suppressed.
- 12.1.12: the counter overlaps Previous; search overlap is separately asserted.

The candidate passes all 18. The deliberately incorrect baseline is allowed
only in labelled benchmark mode to measure equivalent workloads, never counted
as a functional pass.

Checks cover counts 1/1, 80/80 and 999999/999999; previous/next and Shift
first/last navigation; enabled states; native Highlight focus/text selection;
search via the older title double-click entry or newer always-visible field;
matching/no-match/clear; reopening; theme callbacks; disabled gating; combat
deferral/recovery; unchanged search input scripts; and bounded warm resources.
The footer Send remains styled after our own anchors change. Uniform UI scaling
preserves the solved separations; actual fractional-scale pixel snapping,
font metrics, caret and template keyboard handling need live verification.

## Matched hosted measurements

Measurement runtime: `1ff11a0a640885f71f30cb77cbbbe82e42f2e2ad`,
[run 48984906575](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/48984906575).
Five fresh Lua 5.4 states per treatment/configuration; alternate treatment
order; Ubuntu hosted runner. Native, v1.7.0 and candidate share the same source
and services. Times are median (min–max) milliseconds; warm rows are batches
of 1,000 operations. Results include fixture/anchor-solver cost.

| EUI / workload | Native ms | v1.7.0 ms | Candidate ms |
|---|---:|---:|---:|
| v9.9.6 / cold activation | 0.074 (0.070–0.081) | 0.359 (0.354–0.377) | 0.343 (0.327–0.429) |
| v9.9.6 / reopen ×1,000 | 2.140 (2.047–2.182) | 177.102 (172.986–178.369) | 150.136 (147.529–160.163) |
| v9.9.6 / search ×1,000 | 5.642 (5.476–5.813) | 85.151 (80.417–88.254) | 77.282 (59.466–82.993) |
| v9.9.6 / theme ×1,000 | 0.075 (0.073–0.078) | 59.382 (51.856–61.051) | 50.497 (47.626–54.403) |
| v9.9.6 / refresh ×1,000 | 0.016 (0.016–0.017) | 62.930 (53.247–64.406) | 53.928 (46.558–55.592) |
| v9.9.6 / disabled ×1,000 | 0.016 (0.015–0.028) | 0.080 (0.075–0.092) | 0.079 (0.077–0.087) |
| v10.0 / cold activation | 0.073 (0.069–0.080) | 0.380 (0.366–0.385) | 0.353 (0.345–0.366) |
| v10.0 / reopen ×1,000 | 2.110 (2.065–2.173) | 184.914 (181.453–192.159) | 162.391 (160.655–166.819) |
| v10.0 / search ×1,000 | 5.479 (5.343–5.579) | 92.520 (85.399–95.091) | 67.157 (64.122–84.808) |
| v10.0 / theme ×1,000 | 0.073 (0.069–0.076) | 62.618 (57.749–66.421) | 53.817 (51.819–60.454) |
| v10.0 / refresh ×1,000 | 0.016 (0.015–0.016) | 64.683 (58.164–72.646) | 59.963 (51.310–65.846) |
| v10.0 / disabled ×1,000 | 0.015 (0.015–0.016) | 0.079 (0.076–0.082) | 0.077 (0.076–0.078) |
| v10.1.3 / cold activation | 0.073 (0.071–0.076) | 0.381 (0.370–0.396) | 0.357 (0.351–0.372) |
| v10.1.3 / reopen ×1,000 | 2.208 (2.096–2.330) | 185.309 (179.253–205.184) | 163.459 (160.586–172.634) |
| v10.1.3 / search ×1,000 | 5.571 (5.454–6.009) | 93.801 (90.082–100.889) | 79.048 (65.682–81.418) |
| v10.1.3 / theme ×1,000 | 0.075 (0.070–0.076) | 67.655 (61.406–69.959) | 57.091 (52.239–60.128) |
| v10.1.3 / refresh ×1,000 | 0.015 (0.015–0.016) | 71.664 (65.652–74.692) | 64.404 (58.425–66.360) |
| v10.1.3 / disabled ×1,000 | 0.016 (0.015–0.019) | 0.077 (0.074–0.079) | 0.078 (0.076–0.083) |

For latest EUI/Forever, cold activation is 0.073 → 0.381 → 0.357 ms
(native / v1.7.0 / candidate). Reopening is 2.208 → 185.309 → 163.459 ms
per 1,000, so the candidate adds about 0.161 ms per open relative to the native
fixture, and removes about 0.022 ms/open from the old adapter. These are hosted
costs, not live FPS or game performance promises. Native-only theme/skin-refresh
work is effectively empty and should not be interpreted as a full EUI benchmark.

No warm batch creates frames, textures, FontStrings or hooks. Latest fixture
totals are 31/29/12 frames/textures/fonts and 88 hooks on v1.7.0 versus
29/27/12 and 78 on the candidate: the title icon no longer receives an
inappropriate text-button decoration or adapter hooks. Counts include the same
isolated public-button probe and host template services.

Full refresh hierarchy reads fall 34,000 → 29,000 per 1,000 callbacks.
Existing geometry writes fall 24,000 → 20,000 after Send is left native.
These remaining writes belong to existing tab/footer handling, not the new
correction; this task intentionally does not refactor it. Title Send and
Highlight receive zero repeated layout writes from the correction.

Stopped-GC refresh churn: **10808.242 → 9409.805 KiB**. Post-GC retained
delta: **0.586 KiB on both**, including bounded measurement bookkeeping.
Disabled batches have zero hierarchy reads, geometry/paint writes or object/hook
growth. The weak tables add bounded metadata, not retained foreign frame roots.
This does not certify native frame-pool lifetime or live taint safety.

## Isolation, packaging and limitations

Shared Widgets.lua and Scoped.lua are byte-identical to production. #119 stays
at `13fca7af404b1779b4acd5155aa889387aac13ae` and is not included or modified.
No other skin, TOC, version, settings or media changes. The layout fix passes
without #119 and has no dependency on its ownership correction.

The independent decoration-classification risk documented in #118/#119 still
exists in the production shared stack; this task does not claim to solve it.
This fixture executes exact EUI button helpers but isolates pixel services and
shell/edit-box rendering. It does not execute the full EUI or Blizzard template
engine. Separate shared-hardening approval remains separate.

Standard Validate addon and the dedicated source/package/download workflow run
on the final commit. Package validation requires 88 files under one
EUIAddonSkins folder, each matched byte-for-byte to that commit, and verifies
BugSack.lua is the only changed installable file. Test ZIP metadata remains
1.7.0, with branch/commit identifying the candidate.

The standard suite's optional Spy/Details/SPF source-dependent skips remain
explicit skips. Their registered source-shaped tests run. This task explicitly
supplies all BugSack/EUI sources; no such case is silently skipped. Sources,
development scripts, tests and reports are excluded from the installation ZIP.

## In-game review

1. After /reload, open BugSack at 80/80. Counter/search should stay in the header;
   Previous/Next and Highlight must have separate readable/clickable bounds.
2. Type a matching query, no-match query and clear it. Check placeholder, caret,
   focus, Enter/Escape and the existing search entry behavior for your build.
3. Navigate normally and Shift-click to the first/last error. Check disabled
   states. Highlight must still focus/select the error text. Test title Send
   without sending mail/data to another player.
4. Switch all/session/last/options tabs, reopen, change EUI theme/accent and UI
   scale, then test after combat. No Lua/taint errors or altered other controls.
5. Compare with the skin disabled after reload. Native title positions should
   match. The existing EUI footer dimensions and matte appearance remain.

**Recommendation: fixed candidate, awaiting in-game visual approval.**
No merge, tag, version bump or publication.
