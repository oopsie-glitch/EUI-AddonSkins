# v1.7.1 combined release verification

Approved scope: [PR #119](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/119) at `13fca7af404b1779b4acd5155aa889387aac13ae` and [PR #120](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/120) at `97cedf7c8cb9709ab389448bf06068486f78d2e5`. Baseline: published v1.7.0 / `34e042ef9c61833cfeb7615f20d833eb0b8b9f6a`.

The user approved both changes, including actual Questie overlay removal and the BugSack layout/Send dialog appearance. Release authorization is conditional on the final combined checks; isolated PR passes are not substituted for them.

## Integration and exact installed scope

Both approved heads are retained as merge parents on release/1.7.1. The sole source overlap was tests/run_lua.py; both new regression entries are retained. No shared or adapter runtime conflict was resolved by replacing a file arbitrarily.

| Changed installed file | Authorized origin/change |
|---|---|
| Scoped.lua | Exact PR #119 bytes |
| Widgets.lua | Exact PR #119 bytes |
| Skins/BugSack.lua | Exact PR #120 bytes |
| Core.lua | Only ns.VERSION 1.7.0 → 1.7.1 |
| EUIAddonSkins.toc | Only Version 1.7.0 → 1.7.1 |
| EUIAddonSkins_Camelot.toc | Only Version 1.7.0 → 1.7.1 |
| EUIAddonSkins_Mainline.toc | Only Version 1.7.0 → 1.7.1 |

The remaining 81 installed files equal published v1.7.0 exactly. Both changelog copies gain the concise v1.7.1 entry; historical entries and goldenpipes credit are preserved. No Interface, catalog, preference, settings, asset or unrelated adapter change. Inventory stays 88 installation files, 54 skin factories and 51 distinct third-party addons.

docs/RELEASE_1.7.1_SOURCES.json and scripts/check_release_1_7_1.py enforce exact source origins and version-only metadata, all install bytes, selected side-branch history and absence of unexpected runtime edits. The release PR and Actions artifacts record exact final head, checksums and measured results, without a self-referential commit identifier here.

## Combined test gates

The read-only Release 1.7.1 combined audit workflow runs on the actual combined branch and again on the final main merge:

- Historical EUI 9.9.6, 10.0, 10.0.7, 10.1.2 and 10.1.3 helpers, nil/empty backgrounds and actual Attune/What's Training registrations; retained production negative controls.
- All 16 scoped installers through their existing meaningful tests, including BugSack, Questie, Details, Guildy and Myslot.
- Exact AtlasLoot 13014/13051 and Posty source pipelines with the combined shared stack; local independent corrections remain intact.
- BugSack 12.1.10/12.1.11/12.1.12 × EUI 9.9.6/10.0/10.1.3 × Retail/Forever, executing complete native constructors and selected exact helper bodies. Retain all original layout/polish negatives, focus/ownership/combat and 5,000-cycle stress assertions.
- Full available Lua suite, settings/menu/native control regressions, catalogs and packaging.
- Independent artifact download, archive validation and every installed byte against the validated commit.

## Performance comparison

The source runners use five fresh-state matched trials. Shared tests compare published v1.7.0 helpers with unchanged approved PR #119 helpers. The additional release BugSack runner also compares the approved PR #120 adapter with its original v1.7.0 helpers against the identical adapter with PR #119 helpers. This isolates the actual integration effect; the earlier layout-only baseline is kept separately.

Cold setup, reopen/search/dialog cycles, refreshes, themes, disabled paths, retained memory, stopped-GC churn and object/hook/write/read counters remain recorded. Warm resource assertions must pass. No speculative performance optimization is part of this release. Results and any measured overhead are reported on the release PR; a material regression blocks publication.

## Limitations and skips

These are hosted source-backed simulations, not real WoW FPS, font rasterization, taint or long-session client-memory certification. User visual acceptance is separate evidence.

Optional external-source skips in the general suite remain explicit: Spy SharedMedia, Details native geometry/persistence, and SPF source lifecycles where their private/external pins are not supplied. Their source-shaped tests remain registered. Dedicated BugSack, historical EUI, AtlasLoot and Posty sources are required in the release jobs.

The ownership guard observes synchronous public cosmetic creation, not all unknown/pre-existing/asynchronous art. Legitimate addon children continue to be traversed. BugSack falls back to native dialog styling on missing/redirected focus, protected or incompatible structure. Reopen a dialog opened before adapter activation. Existing LFG copper flash, SPF lazy-discovery/manual-refresh limits and unresolved RareScanner startup report remain unchanged.

## Publication safeguards

Release PR #121 must merge with the baseline as first parent and the exact validated PR tree as second. The publication workflow is gated on successful combined main CI and the specific authorized v1.7.1 merge title. It independently revalidates the package and strict manifest before creating an annotated immutable tag, a single stable release and one installable asset. Existing correct tags/assets are verified and reused on retry; never overwritten.

The existing Wago workflow is dispatched once if no attempt exists, because GITHUB_TOKEN pushes do not recursively start Actions. CurseForge remains its configured tag-only webhook; platform upload success and public availability are distinct. Final workflow results, public asset SHA-256 and distribution status are recorded in the release PR and final report.
