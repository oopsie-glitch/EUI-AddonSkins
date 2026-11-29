# RareScanner final release audit

Runtime under review: PR #109, `f233b4b9b23636ee8eb474589854bd5418b3c935`.
Published comparison: v1.6.9 / `5648e521a89d4715128aaf7fa3c7427790203b5e`.
Target: Forever 1.60.1.14; pinned Retail 12.1.5.8 compatibility source.
The user approves the current Explorer, alert controls and world-map search visuals.
This audit changes tests, documentation and read-only CI only; runtime bytes remain
identical to f233b4b. No optimization justified a runtime change.

## Findings

No confirmed release-blocking runtime defect or accumulating resources was found
in source review and exercised hosted workloads. This is not a live WoW taint or
FPS certification.

- **Startup rectangle:** currently not reproducible in recent user testing;
  not confirmed fixed. Its frame identity remains unknown. The alert's added
  fill belongs to the native alert frame and follows inherited visibility.
  Actual native HideButton is tested both outside combat and with pending hide
  during combat. No timer, forced visibility or speculative workaround.
- **Warm alert:** generation cache avoids repeat styling on each ShowButton.
  No recurring art/geometry writes or hierarchy traversal in the isolated
  warm alert workload. Native ShowButton and detection/notification timing remain
  upstream-owned.
- **World-map search:** private template identities and parent relationship
  restrict discovery. One successful direct-child lookup; same public theme
  Panel fill/border, no input/focus/tooltip/geometry hooks. Its cached reference
  is one session-lifetime native widget. Warm map/search/tooltip cycles add no
  traversal or cosmetic writes. Shared map search and map data are not skinned.
- **Explorer:** bounded generation-based subtree discovery; map canvases,
  native semantic art, virtualized row subtrees and compositor controls excluded.
  Visible current rows are repaired on native initialization/reopening. Some
  repeated row color and checkbox geometry writes remain. In this fixture
  they cost microseconds per callback, with no closed-window work. Eliminating
  them safely would require proving which native row resets can be skipped;
  no speculative cache or cosmetic change was added.
- **Menus/options:** existing shared Menu/Ace methods are post-hooked with
  explicit RareScanner ownership gates, never replaced. Menu state restores on
  hide/owner transfer; widget snapshots restore on pool release, including after
  disabling. Foreign menus and Ace pages remain native. One initializer per
  native description; weak-key description tracking. No polling/OnUpdate.
- **Closed/absent/disabled:** absent target cannot activate. Installed skin has
  one frame and two events (ADDON_LOADED, PLAYER_REGEN_ENABLED). Unrelated addon
  loads do constant-time library identity checks, no UI walk or paint. This is
  small nonzero callback overhead, not zero CPU. Disabled cosmetic callbacks
  stop; shared pool cleanup remains intentionally available.
- **Retention:** session-owned frames/art and one record per native pool
  instance are cached. Snapshot tables clear on release; repeated theme changes
  do not store theme history. Stable native pools show no UI/hook growth or
  positive post-GC retained-memory growth. Native pool expansion can legitimately
  add objects; hosted tests cannot establish long-session client memory.
- **Combat/secrets:** Ready gates cosmetics; existing waiting flag coalesces
  recovery to one refresh. Secure alert objects are not recursively walked or
  assigned attributes; only explicit owned art is changed outside combat.
  The alert no longer reads inherited sprite UVs. Native secret-token guard
  regressions and unrelated secret/font suites pass. No new Blizzard API
  replacements, backdrop/Hide hooks or restricted-value arithmetic introduced.
  Snapshot/restore targets ordinary owned Ace controls, not secret gameplay data.
  Live-client blocked-action/taint safety is still a required limit.
- **Retail:** actual Retail HideButton follows a different next-method ordering
  from Forever. The initial expanded test failed on an extractor assumption,
  not runtime behavior. Extract the verified method through its top-level end
  instead. Do not weaken combat assertions or alter runtime to fit fixtures.
  Retail also lacks Forever's four-radio OrderBy constructor in its Explorer
  mixin; this contract is tested only against Forever. Retail's actual HideButton
  is executed separately; optional XML field coverage is inspected per client.

## Reproducible workloads

Run the existing source inspector steps, then:
`RARESCANNER_SOURCE=/tmp/rarescanner-source python3 scripts/audit_rarescanner_release.py`.
All execution occurs on read-only GitHub Actions, without publishing credentials.
Five fresh Lua 5.4 states per adapter on the same Ubuntu 24.04 runner.
Every trial independently constructs identical native-shaped fixtures.
Definition compilation, absent-target registration, cold activation and first
window opening are timed separately. Source construction/data/rendering and
fixtures are not equivalent to running the entire addon in WoW.

Warm tests initialize all native list views. Each timed workload has 1,000
iterations; alternating-theme workload does two changes per iteration (2,000
total). Source-backed native callbacks cover HideButton, OrderBy, filtering,
restoration and private map input; navigation has its own actual-source suite.
Menu cycles reuse one native menu/description; assertions reject initializer,
UI-object and hook growth. Disabled callbacks, closed addon events and combat
recovery are separate workloads.

Post-GC retention is measured after warm-up. Additional 100-cycle probes with
GC paused report gross Lua allocation in the fixture, including mocked setter
tables. These are not real WoW native UI allocation counts or GPU/frametime costs.
Existing five-trial per-revision regression benchmarks remain unchanged.

## First comparative audit sample

Measurements below are hosted medians; repeat-run variation is expected. Final
exact-head CI and PR summary supersede numbers when rerun on another worker.

| Workload | v1.6.9 ms | Approved candidate ms |
| --- | ---: | ---: |
| Definition load (one) | 1.061 | 1.170 |
| Cold skin activation (one) | 1.103 | 0.923 |
| First opening (one) | 0.035 | 0.041 |
| 1,000 warm alert-only openings | 0.582 | 0.599 |
| 1,000 warm Explorer openings | 25.239 | 27.354 |
| 1,000 map/search/tooltip cycles | 0.627 | 0.597 |
| 1,000 native menu cycles | 9.361 | 9.171 |
| 1,000 rare-row refreshes | 3.200 | 3.508 |
| 1,000 added loot-row callbacks | 0.042 | 4.102 |
| 1,000 theme refreshes | 122.657 | 93.609 |
| 2,000 alternating themes | 250.087 | 194.698 |
| 1,000 combat recoveries | 124.321 | 98.092 |
| 1,000 closed unrelated-addon events | 0.387 | 0.416 |

The release did not style the added RareLoot row path, so its near-zero
loot-row cost is not equivalent visual coverage. Candidate warm Explorer work
includes that additional path. No claim of general live performance improvement.

Cold-activation retained fixture memory: 577.771 -> 458.382 KiB, excluding source
compilation. Inventories including native fixture controls after initializing
views: 66 -> 64 frames, 114 -> 103 textures, 23 -> 23 FontStrings,
104 -> 93 method/script hooks, one -> two counted list view callbacks.
Custom group callbacks are not counted by this fixture's view counter.
Counts describe the fixture, not actual installed addon totals.
Every warm workload showed no new UI objects/hooks or positive retained memory.

## Gates and live limits

Run all 60 standard suites, source/version/hash checks, native navigation and
filter actions, map early/late/combat/disabled scenarios, Retail native
HideButton and per-client Explorer schema checks, full packaging and exact downloadable archive
verification. Compare runtime bytes to f233b4b and unrelated files to main.
The install ZIP must contain exactly the 83 intended runtime files, no test
macros, benchmarks, source archives, scripts or workflows.

User-approved appearance is preserved; no further visual redesign is part of
this audit. Before final release approval, check cold login/reload, a real alert,
multiple-alert navigation, notification filter/restore, Close, Explorer sorting/
filtering/scrolling, map typing/Enter/Escape/clear, tooltips, themes/opacity/scale,
and combat recovery with Lua/taint logging. Retail source/fixture checks cannot
replace actual Retail rendering/taint testing. Keep draft; no merge/tag/publish.
