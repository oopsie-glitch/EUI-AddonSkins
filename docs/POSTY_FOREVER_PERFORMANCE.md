# Posty Forever performance and safety audit

Approved runtime baseline: `a947fd434578c9a07d34a23980e705f00d558ec0`. Target source remains the checksum-pinned Posty 1.0.15 archive documented in [POSTY_FOREVER.md](POSTY_FOREVER.md). No mail logic, SavedVariables, Blizzard mailbox, other addons or shared helpers change.

## Findings and correction

1. **Repeated menu-art setup.** Posty's private UpdateCheck resets texture paths and coordinates on native rebuild/check clicks. It does **not** reset anchors, sizes, tint or hover art. The approved adapter unnecessarily repeated those operations on each open/click/theme refresh. A weak-key texture cache now initializes stable geometry/neutral tint/hover once, including replacement textures. Native-reset paths/coordinates are still repaired. Native check visibility and inline class colours remain authoritative. Non-checkable commands need no hidden check-art repair, and command clicks do not use the native UpdateCheck path.
2. **Hidden recipient scans.** The old adapter walked the recipient panel's direct children after every QR.Refresh, even when hidden. It now returns before that traversal while invisible. Posty's existing OnShow calls QR.Refresh synchronously, so newly constructed rows receive the same approved styling before display. No new OnShow hook, timer or extra queue is required.
3. **Theme geometry.** Inbox check geometry is also stable; theme refresh changes its accent fill without re-anchoring/resizing the same texture.
4. **Retained visible discovery.** Visible QR.Refresh still enumerates direct children, never the mailbox or UIParent. The native recipient pool is private and metadata can be reassigned; a child-count cache would risk missed controls. This small cost is intentional. Infrequent module-enable callbacks retain bounded discovery rather than adding extra cache invalidation machinery.
5. **Memory.** Existing generation counters replace values, not append theme history. Global private menu pools/native recipient pools already retain their frames. The new texture cache has weak keys; it adds no frame, texture, FontString, hook or event. One existing combat-recovery listener remains. No timers/OnUpdate/polling are introduced.

## Repeatable validation

Run the existing Posty workflow, or in a hosted runner:

- `python3 scripts/inspect_posty.py`
- `POSTY_SOURCE=/tmp/posty-source python3 scripts/package.py`
- `POSTY_SOURCE=/tmp/posty-source python3 scripts/benchmark_posty.py`

The paired runner fetches the approved adapter by immutable commit, uses the exact same current fixture and pinned source for both revisions, alternates trial order and runs five fresh Lua states per revision. It checks baseline sensitivity: approved code fails the new hidden-traversal assertion, candidate passes it. Existing functional assertions remain active for both. Visual-property snapshots compare approved texture sizes/coordinates/colours/tints, native button geometry, semantic text and icons. Secret font tuples, combat-first controls, native menu rebuilds/check clicks, replacement textures, hidden-created recipients, disabled skins and repeated module/theme/open cycles are covered.

Columns printed as POSTY_AUDIT_JSON are milliseconds, GC-stopped allocation churn KiB, post-GC retained delta KiB, frames, textures, FontStrings, hooks, events, cosmetic writes, geometry writes, hierarchy reads, callbacks and font writes. Cold activation keeps its explicitly labelled older columns. Fixture allocation churn includes Lua tables used by mock setters/anchors and hook return preservation; it is **not** actual WoW API allocation or skin-exclusive memory. Retention is measured after GC. Mock object counts exclude actual EUI renderer helper allocations.

The first paired comparison identified 24,000 geometry writes per 1,000 two-row menu cycles, 48,000 for nested menus, and 1,000 direct-child enumerations per 1,000 hidden recipient refreshes. Candidate removed half the menu geometry writes (the remainder belongs to native layout), all check-click/theme geometry writes, and all hidden-recipient hierarchy reads. Full final numbers and CI/build links are recorded in PR #107.

## Security, taint and remaining verification

- Only Posty-owned controls and its private PostyDDM functions are hooked; no global Blizzard/DF/AceGUI/mail-processing functions are replaced. Shared tooltips/confirmation dialogs and borrowed Chatter UI remain native.
- No network, file access, dynamic execution or Posty profile writes exist in runtime code. Upstream source is used only in secret-free read-only CI, outside the install package.
- Font tuples are validated for secret values and positive finite heights before comparison/application. The adapter does not inspect mail/aura/unit secret state or branch on native checked values. New caches do not read texture/geometry values.
- Cosmetic writes remain behind enabled/allowed/combat checks. Combat recovery handles first-created private menus and recipient controls. No new protected script/attribute changes.
- Hosted fixtures cannot prove WoW taint safety, rendering, secure execution, mail delivery or long-session C-frame retention. The user's visual approval applies to the previous build; optimized snapshots preserve its properties, but actual mailbox/send/recipient/gold/confirmation/combat behavior should be smoke-tested before release.
- Visible recipient refreshes retain their small discovery cost. Theme refresh still repaints the bounded static owned control set, including hidden controls, to preserve first-frame appearance without adding many OnShow hooks.
