# EllesmereUI rendering compatibility: historical investigation

**Recommendation: SHARED COMPATIBILITY HARDENING — propose a separate, narrowly scoped follow-up. No runtime change is implemented here.**

Snapshot: 11 December 2026. Research interval: 15 November–11 December, with two preceding release boundaries. Our production baseline is **v1.7.0 / `34e042ef9c61833cfeb7615f20d833eb0b8b9f6a`**. Latest upstream release inspected is **v10.1.2 / `b9de6a68abdf6578ad628c6b698eebdf82773992`**, published 11 December at 08:56:43 UTC. The conclusions apply to these immutable sources, not an unidentified installed source checkout.

## Executive findings

1. **AtlasLoot's specific trigger first ships in EUI v10.0, not v10.0.7.** Development commit [7c2a7b5](https://github.com/EllesmereGaming/EllesmereUI/commit/7c2a7b5d90ffd2042e7006e1958dee3141748c7d), 1 December at 05:31:55 UTC, changes `ApplyButton` from `AddBorder(btn)` to `ButtonBorder(btn,d)`. The new root sits at control level +2 and delegates to a textured border with a nested BackdropTemplate. Its immediate parent [6a861d6](https://github.com/EllesmereGaming/EllesmereUI/commit/6a861d61880a1003ff36781490a56b75b863b315) has no `ButtonBorder` constructor. Every inspected published 9.x boundary lacks it; v10.0 contains it.
2. **The decoration is not born as an opaque panel.** Our scanner mistakes an EUI-owned descendant for addon content and adds the fill. Higher frame level takes precedence over its BACKGROUND layer. This is an ownership/dispatch compatibility error exposed by an upstream structural change, not evidence that EUI intentionally paints over labels.
3. **Posty's Quick Attach conflict is separate.** Generic Button creates its fill later at BACKGROUND/0, where Posty's native icon already lives. That public fill behavior exists in the pre-period v9.8.5 source and remains in v10.1.2. The historical screenshot's exact darkening operation was never captured; the layer hazard is reproduced and the current ItemButton correction avoids it.
4. **The shared scoped dispatcher still has the AtlasLoot failure pattern.** Under an edge-only backdrop represented with `bgFile=""`, actual v1.7.0 Widgets/Scoped and the actual Attune and What's Training registrations add two unwanted decoration fills in the isolated two-button fixture. Nil-bgFile controls do not reproduce the fill. This is confirmed code-path evidence, not proof of two new live user reports.
5. **Current AtlasLoot and Posty corrections remain appropriate on v10.1.2.** Exact-source adapter regressions pass. EUI 10.1's rounding corrections do not remove the raised button subtree or fix our ownership classifier.
6. Auctionator label/first-paint problems, RareScanner search fill, LFG checkbox ordering and LFG's unresolved field flash must not be collapsed into this one cause.

Production Lua, TOCs, preferences, release tags, upstream repositories and published assets are unchanged. No developer was contacted.

## A. Verified sources and chronology

### Sources and confidence

- GitHub [release records](https://github.com/EllesmereGaming/EllesmereUI/releases), immutable release commits, file histories and actual diffs provide dates and contracts.
- The [public patch-notes page](https://ellesmereui.com/patch-notes) was accessed. Its accessible server-rendered response exposes the page shell but not release entries; it is **not** used to invent a timeline. GitHub release bodies provided no substantive border diagnosis. Source, rather than marketing notes, establishes the conclusions.
- Historical files are fetched directly at pinned commits and hashed. Full engine/PixelPerfect SHA-256 values, source paths and five-trial results are retained in [the evidence manifest](EUI_RENDERING_HISTORY_EVIDENCE.json).
- Before the 30 November reorganization the path is `EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin_WindowEngine.lua`; afterward it is `EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua`. This is a path change, not itself the layering regression.
- Old and latest engines retain weak external per-frame data and one-time setup guards. `CompleteSetup` still separates reentrancy from successful completion. No evidence shows that broken EUI idempotency is the cause: two different frames are being styled by two different owners.

### Release-by-release comparison

Dates below are **GitHub publication timestamps, UTC**, not dates inferred from commit messages. Commit links identify the exact resolved release revision. A/B are old button structure; C–G contain the raised structure. The two 14 November rows establish the pre-period boundary; there was no inspected 15 November release.

| Release | Published UTC | Exact release commit | Engine group | Relevant button structure |
| --- | --- | --- | --- | --- |
| [v9.8.5](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.8.5) (boundary) | 2026-11-14 05:43:12 | [`6c7968460b05b78e36cf074f50e855997d8e18c6`](https://github.com/EllesmereGaming/EllesmereUI/commit/6c7968460b05b78e36cf074f50e855997d8e18c6) | A | Same-level four-strip button edge |
| [v9.8.6](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.8.6) (boundary) | 2026-11-14 21:46:16 | [`0780ce8c954f6c355af818391d0ecee52e36fff8`](https://github.com/EllesmereGaming/EllesmereUI/commit/0780ce8c954f6c355af818391d0ecee52e36fff8) | A | Same-level four-strip button edge |
| [v9.8.7](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.8.7) | 2026-11-16 02:07:23 | [`d5e45ecc127cad4fa457fa57e57a93d80163f4d0`](https://github.com/EllesmereGaming/EllesmereUI/commit/d5e45ecc127cad4fa457fa57e57a93d80163f4d0) | A | Same-level four-strip button edge |
| [v9.8.8](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.8.8) | 2026-11-16 06:23:32 | [`a3063140cf14e0e6e220e13b9046a85fc436244b`](https://github.com/EllesmereGaming/EllesmereUI/commit/a3063140cf14e0e6e220e13b9046a85fc436244b) | A | Same-level four-strip button edge |
| [v9.8.9](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.8.9) | 2026-11-18 07:43:50 | [`f9578dbadec915ffce98d9e497b8f8cee121db5d`](https://github.com/EllesmereGaming/EllesmereUI/commit/f9578dbadec915ffce98d9e497b8f8cee121db5d) | A | Same-level four-strip button edge |
| [v9.9](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9) | 2026-11-19 07:41:06 | [`9409539138b09a2d82bbf37981875308015e600b`](https://github.com/EllesmereGaming/EllesmereUI/commit/9409539138b09a2d82bbf37981875308015e600b) | A | Same-level four-strip button edge |
| [v9.9.1](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9.1) | 2026-11-20 01:49:23 | [`8abfcbf6afa4129369cdc9fb5e03e96d1fdd94e5`](https://github.com/EllesmereGaming/EllesmereUI/commit/8abfcbf6afa4129369cdc9fb5e03e96d1fdd94e5) | A | Same-level four-strip button edge |
| [v9.9.2](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9.2) | 2026-11-22 07:16:54 | [`e95e531ad99ddb8ae3901c4fdc9fffd98e7f56bb`](https://github.com/EllesmereGaming/EllesmereUI/commit/e95e531ad99ddb8ae3901c4fdc9fffd98e7f56bb) | A | Same-level four-strip button edge |
| [v9.9.3](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9.3) | 2026-11-25 04:53:00 | [`a3b0ae5d81d11227289f812d73b11e84673d85c6`](https://github.com/EllesmereGaming/EllesmereUI/commit/a3b0ae5d81d11227289f812d73b11e84673d85c6) | B | Same-level four-strip button edge |
| [v9.9.4](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9.4) | 2026-11-25 08:33:32 | [`3faa39b7df83da79efabc10265d895a130152dc9`](https://github.com/EllesmereGaming/EllesmereUI/commit/3faa39b7df83da79efabc10265d895a130152dc9) | B | Same-level four-strip button edge |
| [v9.9.5](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9.5) | 2026-11-26 08:27:45 | [`7586e8b6d1cb9bc9841a58c67a9533ee98eb72f1`](https://github.com/EllesmereGaming/EllesmereUI/commit/7586e8b6d1cb9bc9841a58c67a9533ee98eb72f1) | B | Same-level four-strip button edge |
| [v9.9.6](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v9.9.6) | 2026-11-27 08:23:02 | [`8c3d32e2745cf218dc279459994ff168f47418a8`](https://github.com/EllesmereGaming/EllesmereUI/commit/8c3d32e2745cf218dc279459994ff168f47418a8) | B | Same-level four-strip button edge |
| [v10.0](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0) | 2026-12-01 16:42:10 | [`fd5a4a19b6f5035e26d51928b79b2c912f4667df`](https://github.com/EllesmereGaming/EllesmereUI/commit/fd5a4a19b6f5035e26d51928b79b2c912f4667df) | C | Raised Pixels root + nested edge |
| [v10.0.1](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.1) | 2026-12-01 18:17:24 | [`d316205bd8a0af674da4480b8331a8c46b7d98ed`](https://github.com/EllesmereGaming/EllesmereUI/commit/d316205bd8a0af674da4480b8331a8c46b7d98ed) | C | Raised Pixels root + nested edge |
| [v10.0.2](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.2) | 2026-12-01 18:49:01 | [`d039ce910072949b1eeeb5504ca7f390ef259b0a`](https://github.com/EllesmereGaming/EllesmereUI/commit/d039ce910072949b1eeeb5504ca7f390ef259b0a) | C | Raised Pixels root + nested edge |
| [v10.0.3](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.3) | 2026-12-01 19:47:31 | [`a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc`](https://github.com/EllesmereGaming/EllesmereUI/commit/a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc) | C | Raised Pixels root + nested edge |
| [v10.0.4](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.4) | 2026-12-02 04:24:24 | [`501e58dbdf08aeba6b372f55aef8ed8122f98f60`](https://github.com/EllesmereGaming/EllesmereUI/commit/501e58dbdf08aeba6b372f55aef8ed8122f98f60) | D | Raised Pixels root + nested edge |
| [v10.0.5](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.5) | 2026-12-02 12:18:42 | [`df0d3f7518ae6e83adf0152aafa5761639f2203b`](https://github.com/EllesmereGaming/EllesmereUI/commit/df0d3f7518ae6e83adf0152aafa5761639f2203b) | D | Raised Pixels root + nested edge |
| [v10.0.6](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.6) | 2026-12-03 04:36:06 | [`1f5dff3231765092bdad045c167b8c8dc0501b52`](https://github.com/EllesmereGaming/EllesmereUI/commit/1f5dff3231765092bdad045c167b8c8dc0501b52) | D | Raised Pixels root + nested edge |
| [v10.0.7](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.7) | 2026-12-03 10:44:01 | [`626f146ddad0f2453d8b655bbef2011e95588cdc`](https://github.com/EllesmereGaming/EllesmereUI/commit/626f146ddad0f2453d8b655bbef2011e95588cdc) | D | Raised Pixels root + nested edge |
| [v10.0.8](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.8) | 2026-12-07 20:22:10 | [`a6227d45d5b6e42938075790eac768c250243a21`](https://github.com/EllesmereGaming/EllesmereUI/commit/a6227d45d5b6e42938075790eac768c250243a21) | D | Raised Pixels root + nested edge |
| [v10.0.9](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.0.9) | 2026-12-08 18:06:09 | [`122da96c7cd902659341107c9b1ab34f25a45463`](https://github.com/EllesmereGaming/EllesmereUI/commit/122da96c7cd902659341107c9b1ab34f25a45463) | D | Raised Pixels root + nested edge |
| [v10.1](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.1) | 2026-12-10 11:58:14 | [`a91db00da92a9739353e2a28654d081fd3d80790`](https://github.com/EllesmereGaming/EllesmereUI/commit/a91db00da92a9739353e2a28654d081fd3d80790) | E | Raised Pixels root + nested edge |
| [v10.1.1](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.1.1) | 2026-12-10 18:24:33 | [`5f44aa84c49eadf80628141fa3fadafc12a23335`](https://github.com/EllesmereGaming/EllesmereUI/commit/5f44aa84c49eadf80628141fa3fadafc12a23335) | F | Raised Pixels root + nested edge |
| [v10.1.2](https://github.com/EllesmereGaming/EllesmereUI/releases/tag/v10.1.2) | 2026-12-11 08:56:43 | [`b9de6a68abdf6578ad628c6b698eebdf82773992`](https://github.com/EllesmereGaming/EllesmereUI/commit/b9de6a68abdf6578ad628c6b698eebdf82773992) | G | Raised Pixels root + nested edge |

Engine SHA-256 groups:

- A: `b274a4a6fe14dc79cad1f38b0505d55b5fb21448c07e9b64c40b75539849b0f6`
- B: `0c60a843406bcb345c6332af117ea12e359dae89faa7b7282ffc755dcec72d61`
- C: `588b1e0c6d6a5c2780fb6107ff9fcf21786a38cb566dc3588616b76387ff4c06`
- D: `8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6`
- E: `735e6ce587bcf47dab2463dc2406341d74fc22da7bfd2d59a683fd91176bfde9`
- F: `5d4e066a3f46cdcbb98078f64f8f1e5b9bfd9f1ec60e7b6c2d5fec421df0a2e4`
- G: `6341576b5c15db645b9b5b7c5620bb92284f34bbe213521c9a62b127ba475939`

All 25 snapshots execute the extracted public Button setup/application and Panel/ItemButton entry points against the same isolated client adapter. SHA equality is whole-file equality of fetched bytes, not a claim that unrelated modules or the entire releases are identical. In particular **v10.0.4 through v10.0.9 share the exact WindowEngine file**: 10.0.7 cannot be the introduction of this engine behavior.

### Relevant development diffs and first shipping boundary

| Change | Previous → new behavior | First reviewed shipping evidence | Relevance / limit |
| --- | --- | --- | --- |
| [6e0cebb, 25 Nov](https://github.com/EllesmereGaming/EllesmereUI/commit/6e0cebb79615543e8f249000454ce31f8ddd2166) | Global configured window borders, explicit border owners and icon-corner handling | Present in v10.0; do not infer a 9.9.x shipping date from this development timestamp | Expands decoration topology generally. Not the specific ordinary-button +2 transition; no separate screenshot is attributed to it. |
| [fceefe5, 30 Nov](https://github.com/EllesmereGaming/EllesmereUI/commit/fceefe5ab1bbd4dd53cf70ed36e707273ec95330) | Shell rounding, explicit exempt walks, reusable Restrip keep table | v10.0 | Preserves owned textures and reduces refresh allocations; does not establish a black-overlay defect. |
| [55219b8, 30 Nov](https://github.com/EllesmereGaming/EllesmereUI/commit/55219b871767d55c849ebf26d5ef0e00a87d0e41) | WindowEngine/SkinAPI moved into Core | v10.0 | A source-path transition, not a reason to blacklist runtime versions. |
| [7c2a7b5, 1 Dec](https://github.com/EllesmereGaming/EllesmereUI/commit/7c2a7b5d90ffd2042e7006e1958dee3141748c7d) | Button's same-level PP strip border → raised Pixels border; hover alpha .10 → .05; owned rounding; masks excluded by exact Texture type | **v10.0**, published 1 Dec 16:42:10 UTC | Exact structural trigger for the reproduced AtlasLoot/shared-scanner mechanism. Previous parent lacks the constructor. Does not change the generic fill's BACKGROUND/0 placement. |
| [501e58d, 2 Dec](https://github.com/EllesmereGaming/EllesmereUI/commit/501e58dbdf08aeba6b372f55aef8ed8122f98f60) | Rounded Buttons option; PixelSnap for EUI-owned border frame; hidden-border preservation across repaint | **v10.0.4** | Adds coalesced next-frame pixel alignment on show/size, owned by EUI. The +2 hierarchy remains. Not proof of LFG copper flash, whose Dropdown path uses AddBorder rather than ButtonBorder. |
| [89ab9aa, 10 Dec](https://github.com/EllesmereGaming/EllesmereUI/commit/89ab9aa340dd9344cac2d7343c7aac425ca66511) | HandShellRing/repaint after round-shell registration | **v10.1** | Repairs shell ring rounding, not addon scanner ownership. |
| [5f44aa8, 10 Dec](https://github.com/EllesmereGaming/EllesmereUI/commit/5f44aa84c49eadf80628141fa3fadafc12a23335) | Adds HideBackdrop for explicit native nine-piece suppression | **v10.1.1** | An optional internal helper, not a reason to blanket-hide addon children or use a private engine table. |
| [49c0eed, 10 Dec](https://github.com/EllesmereGaming/EllesmereUI/commit/49c0eed342a921cd881f48be5cb5285efafb9e84) | Refit rounded shell rings on size changes | Included in **v10.1.2** | Shell geometry, not an opaque-fill correction. |
| [b9de6a6, 11 Dec](https://github.com/EllesmereGaming/EllesmereUI/commit/b9de6a68abdf6578ad628c6b698eebdf82773992) | Replaces per-shell ring resize closures with weak ring→shell association and one hook per ring | **v10.1.2** | Bounded ring lifecycle improvement; does not remove the dangerous descendant shape for our scanner. |

The historical `ApplyBorderStyle` textured-border facility predates the ordinary-button switch. The causal novelty is that **every public Button now uses it through a raised root**. PixelPerfect's latest [ApplyBorderStyle](https://github.com/EllesmereGaming/EllesmereUI/blob/b9de6a68abdf6578ad628c6b698eebdf82773992/EllesmereUI_PixelPerfect.lua#L1900) still creates a pooled BackdropTemplate child and explicitly aligns its frame level to the border root.

**Boundary precision:** v9.9.6 is the last inspected published old-button source and v10.0 the first new-button source. This establishes the source-contract regression boundary for this mechanism. We do not have a clean installed-client version bisection establishing the first user-visible incident; the exact pre-skin GetBackdrop result in the AtlasLoot report was not captured. Other older border shapes or other adapters could produce independent overlays.

## B. Root causes and cross-addon comparison

### AtlasLoot Classic: verified ownership defect, corrected in v1.7.0

See [PR #115](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/115) and [the exact build investigation](ATLASLOOT_13051_REGRESSION.md). Builds 13014 and 13051 have byte-identical Classic GUI, dropdown/select constructors and mode lifecycle. The comparison does not implicate the 13051 Classic template.

The original recursive pass styles a native dropdown/button; EUI adds its decoration synchronously; the same walk then enters those new children. A custom visitor returning true suppresses generic painting on that one object, **not child traversal**. Scoped's generic backdrop rule can classify the nested edge as a panel, clear its backdrop and paint a matte fill above the original label.

```text
AtlasLoot field/label                      level 2
├─ native arrow                           level 3
└─ EUI ButtonBorder root                   level 4 (+2)
   └─ EUI textured edge / BackdropTemplate  level 4
      └─ unwanted AddonSkins Panel fill    BACKGROUND/-6, but still level 4
```

The live diagnostics showed field 2, native arrow 3, anonymous root/descendant 4 and a surviving nil-file texture at alpha 1 after the other edge art was transparent. A solid color texture can report nil GetTexture. That supports the reproduced mechanism but does not recover its unknown pre-skin bgFile representation.

The shipped local DecorationBoundary records new direct child roots created during its own public primitive calls and excludes entire EUI-owned subtrees from both regular and synchronous category-menu walks. Existing native children and later native controls remain discoverable. No global EUI function is replaced.

**New validation:** original released v1.6.9 adapter fails the opaque-decoration assertion with actual public helper excerpts from **v10.0, v10.0.7 and v10.1.2**; v1.7.0 passes for both exact AtlasLoot builds. Legacy/nil/empty edge shapes, native edge reapplication, theme changes, click/return semantics, late controls, disabled/combat cases and bounded warm resources remain covered.

### Posty Forever: different layer collision; historical screenshot attribution remains probable

See [PR #111](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/111), [initial unresolved report](POSTY_OVERLAY_INVESTIGATION.md) and [later slot evidence](POSTY_QUICK_ATTACH_SLOTS.md). These are historical snapshots, not conflicting current statuses.

The hovered family was verified as `Postal_QuickAttachButton3 / SendMailFrame / Button`. Posty creates 17 category shortcuts with ActionButtonTemplate; Blizzard parenting does not make them Blizzard-owned inventory slots. The live icon was **BACKGROUND/0, alpha 1**; normal/Border/SlotBackground already had alpha 0.

Generic EUI ApplyButton creates a later **BACKGROUND/0** fill on that same button. Preserving the icon from alpha stripping does not put it above that new fill. This hazard is present in **all 25 inspected snapshots, including v9.8.5 before the requested period**; we do not claim its first-ever introduction. It is not created by the Dec 1 raised-border change.

The shipped adapter uses public ItemButton on the exact owned family, with a matte plate at **BACKGROUND/-7**, native icon bounds, square crop/edge and original actions. It does not recursively repaint EUI decoration. The old Posty adapter already passed AtlasLoot-style decoration-ownership assertions.

**Classification:** layer mismatch and the suitability of the item-slot correction are verified; the exact draw responsible for the original dark screenshot remains **probable, not retroactively proven**. Latest-source tests pass at v10.1.2, including native text/status colors, icon visibility, hover/pressed states, theme cycles, private menu source and bounded warm resources.

### Other cases

| Case | Verified mechanism / status | Same as raised-decoration repaint? |
| --- | --- | --- |
| [Auctionator #106](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/106), [audit](AUCTIONATOR_TABS_LABELS.md) | Native selection reapplies FontObject/color and can reveal the suppressed original label; separate late-art stress reproduces returning artwork. The queued completed-constructor cosmetic pass also misses the synchronous first-paint boundary. Native sizing remains upstream-owned. Four-letter wrapping remains unconfirmed. | **No.** Native/EUI label ownership and initialization, not nested panel classification. |
| [Atlas](ATLAS_TEST.md) | Earlier information-panel fill was excessive; native composite removal missed numeric texture IDs, normalized paths, anchor forms and early initialization. Map tiles needed explicit preservation. | **No matched evidence.** Adapter content/art identification and presentation. Atlas is not AtlasLoot. |
| [RareScanner map search](RARESCANNER_MAP_SEARCH.md) | Generic EditBox deliberately paints .02/.02/.02 at alpha 1. Adapter replaced it with theme Panel. Original search size was unchanged; no retained border/stacked layer explains the harsh rectangle. | **No.** Primitive choice, not a new raised descendant. |
| [RareScanner startup rectangle](RARESCANNER_FINAL_AUDIT.md) | Frame identity remains unknown; currently not reproducible, not confirmed fixed. | **Unresolved.** Do not attribute it to EUI 10.0 or introduce visibility workarounds. |
| [LFG initial checks](LFG_FOREVER_INITIAL_CHECKBOX.md) | Selected native state was true, but the custom selected indicator could be below the empty marker following compositor attachment/initialization. OVERLAY/3 above the empty plate fixes first presentation. | **No.** Region/sublevel and compositor lifecycle; no raised Frame panel required. |
| [LFG field copper flash](LFG_FOREVER_FLASH_CLEANUP.md) | The user identified the field, not popup. Clearing Background/Arrow after setters did not fix live rendering. Native SetAtlas does not itself prove alpha reset. Experiment removed; limitation accepted. | **Unresolved.** Public Dropdown uses the old AddBorder path, not ButtonBorder. No evidence ties EUI PixelSnap or a particular overlay to the flash. |
| CraftSim raised backdrops, graphs/quality canvases | Existing adapter explicitly avoids filling unclassified raised GGUI border/validation frames and excludes graph canvases. This established the same general rule that a decorative child is not content. | **Related ownership principle, different producer.** Not a proven EUI 10.0-triggered live incident. Its private walk can strip edge artwork; that alone does not establish an opaque fill or justify changing this adapter now. |

No evidence supports describing all dark surfaces as one upstream bug or treating a newer EUI version as a universal repair.

## C. Shared infrastructure assessment

### Confirmed remaining shared path

At v1.7.0:

1. [Widgets H.Scan](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/34e042ef9c61833cfeb7615f20d833eb0b8b9f6a/EUIAddonSkins/Widgets.lua#L170) traverses children after styling the current frame. The generic `handled` flag is deliberately not a subtree-exclusion signal.
2. [Scoped Visit](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/34e042ef9c61833cfeb7615f20d833eb0b8b9f6a/EUIAddonSkins/Scoped.lua#L77) accepts an ordinary Frame with a backdrop whose bgFile is truthy and does not contain "icons".
3. In Lua, **`""` is truthy**. [The dispatch at line 102](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/34e042ef9c61833cfeb7615f20d833eb0b8b9f6a/EUIAddonSkins/Scoped.lua#L102) therefore treats an edge-only BackdropTemplate represented with empty bgFile as a content panel.
4. [PaintPanel](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/34e042ef9c61833cfeb7615f20d833eb0b8b9f6a/EUIAddonSkins/Scoped.lua#L55) calls public Panel and clears the old backdrop. The EUI fill is legal on that frame, but the frame is EUI decoration above the actual content.
5. [CreateSoftSkin](https://github.com/oopsie-glitch/EUI-AddonSkins/blob/34e042ef9c61833cfeb7615f20d833eb0b8b9f6a/EUIAddonSkins/Widgets.lua#L383) inspects newly created children to soften the old four-strip border shape. It does not register general decoration ownership or exclude a raised root with a nested backdrop.
6. Idempotency then preserves the wrong decision: it bounds repeated construction, but does not make a misclassified fill correct. Refreshing a theme or giving the texture a BACKGROUND layer does not repair ownership/frame level.

The new probe runs the actual v1.7.0 shared code and extracted historical public helpers. Edge-only **nil bgFile** yields no spurious panel. Edge-only **empty bgFile** yields two spurious panels on the two ordinary owned text buttons with v10.0–v10.1.2. Actual Attune and What's Training registrations reproduce the same result at v10.1.2 on source-shaped roots. No real Attune/What's Training addon constructor or live renderer is executed.

### Exposure inventory, not an incident count

Sixteen skin factories use RegisterScopedSkin. AtlasLoot has its specific complete decoration boundary. Altoholic, ItemRack and KiwiFarm set `panels=false`, disabling this automatic backdrop-to-panel branch. DBM passes `panelOptions.noBg=true`, so this branch does not add the opaque fill there, though ownership remains relevant to edge treatment.

The remaining **11 potential callers** are Attune, BugSack, Details, GTFO, Gargul, Guildy, Myslot, PallyPower, Questie, ThreatClassic2 and What's Training. Local roots, exclusions, widget types, template behavior and whether EUI's Button primitive is used determine actual exposure. Guildy's visibility guard is not a general decoration ownership guard. The two executed registrations demonstrate reachability, **not eleven confirmed in-game regressions**.

H.Scan used alone does not automatically paint every Frame as a panel. Bespoke explicit discovery, such as Posty's known button family/private row list, is not covered merely by counting scanners. Do not copy AtlasLoot's boundary into every adapter indiscriminately.

### Why not a blanket guard

- A real native child control may be under a handled Button. The probe verifies such a child is still skinned; changing "handled" to stop recursion would hide it from discovery.
- Existing native panels can be anonymous, raised and backdrop-bearing. The probe verifies a legitimate native content panel remains styled. Frame level, anonymity or BackdropTemplate alone is insufficient ownership evidence.
- A different addon may create content synchronously during a callback. "Every child appearing during any hook is decoration" would be too broad.
- Recycled menu/Settings controls can transfer owners; markers cannot authorize later foreign mutations.
- Public SkinAPI v4 does not export raw engine FFD/GetFFD or a universal decoration-owner accessor. Do not inspect private engine data or invent field-name heuristics.
- Capturing newly created roots cannot by itself identify decoration that was already present before activation or is lazily added later. Any proposal must explicitly cover, or gracefully leave alone, those cases.

## D. Source-backed tests and measurements

Reproducible Python/Lua research is in [the probe document](EUI_RENDERING_HISTORY_REPRO.md); raw pinned hashes/trials are in [JSON](EUI_RENDERING_HISTORY_EVIDENCE.json). Run on Ubuntu 24.04 with Python 3 and liblua5.4. No production diagnostics are installed.

[Historical research and adapter compatibility job](https://github.com/oopsie-glitch/EUI-AddonSkins/actions/runs/48822277299) executes:

- **25 releases × two backdrop-return shapes × five fresh Lua states = 250 shared-path trials**.
- Exact CompleteSetup, ButtonBorder where present, ApplyButton/Button, Panel and ItemButton entry points. Fade/rounding/pixel renderer services are isolated adapters, not full EUI boot.
- Actual Widgets, CreateSoftSkin and Scoped code.
- Actual Attune and What's Training registration callbacks on isolated roots.
- Native content-panel and real child-control counterexamples, disabled refresh gating, repeated application and 1,000 warm refreshes per trial.
- Full existing AtlasLoot source-backed scripts for **13014 and 13051 × EUI v10.0, v10.0.7 and v10.1.2**. All previous-runtime-failure assertions retained; current correction passes. These scripts also cover themes/native edge repaint, actions, late controls, mode isolation, disabled/combat guards, object/hook bounds and five-trial workloads.
- Posty 1.0.15 exact source and current public EUI pipeline at v10.1.2. Native text/processing colors, BACKGROUND icon, square crop/plate, ownership, private menu, disabled/combat, repeated themes and warm resources pass.

A successful research job means the **expected shared counterexample reproduced**, not that all v1.7.0 adapters are immune. Existing tests execute relevant helper excerpts, not entire EUI, Blizzard, addons or native rendering code.

### Matched shared-dispatch timings

Milliseconds for **1,000 queued complete refreshes**, medians (min–max), five fresh-state trials per shape. Includes Lua fixture/table/scheduler overhead. Nil versus empty shape is a controlled input comparison, not a newly implemented guard benchmark.

| EUI source | nil bgFile, no false fill | empty bgFile | False panels |
| --- | ---: | ---: | ---: |
| v9.9.6 | 17.657 (17.518–17.811) | 17.861 (17.654–18.435) | 0 / 0 |
| v10.0 | 18.728 (18.529–31.160) | 19.335 (19.195–19.478) | 0 / 2 |
| v10.0.7 | 19.008 (18.839–19.077) | 19.536 (19.458–19.626) | 0 / 2 |
| v10.1.2 | 18.813 (18.593–19.151) | 19.482 (19.274–25.762) | 0 / 2 |

At v10.1.2, the representative two-button fixture has 8 frames in both shapes, **7 → 9 textures** and **1 → 3 counted hooks** when the wrong Panel path runs. Two unnecessary fills and two backdrop-restoration hooks are construction-time costs. Warm counts remain bounded; this is a persistent wrong object classification, not demonstrated unbounded leakage.

GC-stopped allocation churn per 1,000 refreshes is 3182.000 → 3213.313 KiB; post-GC retained delta is 0.000 KiB in all five generic trials. The 0.669 ms median batch difference is about 0.67 microseconds per refresh; host variability and large outliers prevent a live-performance claim. Avoid interpreting cross-version totals as a full EUI benchmark.

Actual scoped-registration examples: Attune 40.245 ms, What's Training 25.835 ms per 1,000 fixture refreshes; each reports +0.0625 KiB retained bookkeeping and stable warm resources. These are **single coverage probes**, not five-trial addon-performance claims.

This investigation adds **zero runtime CPU, allocations, hooks, events, UI objects, timers or OnUpdate callbacks** to v1.7.0. No proposed hardening's performance benefit is claimed before implementation.

### Limits and optional live evidence

The generic probe models PixelPerfect's verified nested-frame topology and two permissible GetBackdrop representations; it does not execute WoW BackdropTemplate internals. A real client's pre-skin empty/nil representation, texture equal-layer ordering, exact font pixels, native GPU rendering, combat taint and every installed-addon combination remain unverified. Hosted guards do not certify live taint safety.

For a new report, capture the exact installed EUI/AddOnSkins versions, affected owner/name, enabled/disabled skin comparison and a short recording. Out of combat, hover the affected control and use bounded read-only diagnostics (no hooks, settings changes or scans):

```lua
/run local f=GetMouseFoci()[1];if not f then return end;print("OWNER",f:GetName(),f:GetFrameLevel());for _,c in ipairs({f:GetChildren()})do print("CHILD",c:GetName(),c:GetFrameLevel(),c:GetObjectType())end
```

Inspect the identified root and its one direct decoration subtree in a separate command if necessary; do not scan UIParent or guess a global frame name. Capture **pre-skin** backdrop values only in an explicitly disabled/reloaded comparison, since post-skin clearing cannot reveal them. No further LFG hooks or RareScanner startup workarounds are justified by this report.

### Validation scope

The research job passed at `5aac69f5e9046e6e91042745bbf629ae100de264`. The final documentation-only commit's standard **Validate addon** result is recorded on the draft PR. Standard packaging runs all registered Lua regressions and catalog/version/license checks; source-dependent Spy/Details/SPF cases remain explicit skips unless their dedicated source inputs are supplied. This investigation supplies the relevant AtlasLoot and Posty inputs independently, but does **not** rerun every unrelated release source/benchmark workflow. Auctionator, Atlas, RareScanner, LFG and CraftSim comparisons above combine source inspection with their cited historical evidence, not newly claimed live reproductions.

The temporary research workflow is removed from the final PR diff. Only this report, its executable documentation and JSON evidence are proposed; no runtime, version, settings, TOC or permanent CI change is included. The final tree comparison checks that all tracked `EUIAddonSkins/` blobs remain byte-identical to v1.7.0.

## E. Compatibility outlook

- The known AtlasLoot boundary remains correct across tested v10.0, v10.0.7 and v10.1.2; its captured complete subtree includes the raised edge.
- Posty's ItemButton plate remains below its native icon on all inspected source versions. Full latest pipeline tests pass. Do not revert to generic Button for these shortcuts.
- EUI 10.1/10.1.1/10.1.2 fix shell ring rounding/resize and native backdrop suppression. They do **not** prevent another addon's scanner from entering an EUI decoration frame.
- EUI's own PixelSnap/resize/rounding scheduling belongs to upstream. Do not count it as newly added AddonSkins polling or introduce extra callbacks to compensate without a separate demonstrated defect.
- No current evidence requires modifying the approved AtlasLoot/Posty corrections for 10.1.2. No behavior beyond the latest inspected release is certified.
- API/structural capability checks remain preferable to a runtime version allowlist.

## F. Ranked recommendations and approval boundary

| Priority | Finding / scope | Risk and recurrence | Proposed benefit and limits |
| --- | --- | --- | --- |
| 1 | Shared scoped panel/decoration classification | Verified source counterexample; 11 potential callers, two actual registrations exercised. Recurs when upstream changes cosmetic topology or the client represents unused bgFile as empty. | A separately reviewed, narrow shared ownership boundary plus explicit content-panel classification. Prevent duplicate fills/traversal, not a promise of broad FPS gains. |
| 2 | Generic text Button on BACKGROUND icon actions | Confirmed layer hazard, already corrected for Posty's exact family. Other icon buttons require owner/layer evidence first. | Retain ItemButton correction; audit only newly reported concrete families. No global icon relayering. |
| 3 | Native art/label restoration and lazy first paint | Auctionator verified and corrected; LFG field flash unresolved. Different lifecycle per control. | Preserve source-specific fixes. Do not reintroduce LFG setter experiments. |
| 4 | Harsh deliberate primitive fills | RareScanner search corrected through an appropriate theme primitive; Atlas presentation adjusted locally. | Keep these local choices. Do not globally change EUI panel alpha/palette. |
| 5 | RareScanner startup rectangle | No current reproduction/frame identity. | Leave unresolved, require evidence if it returns; no timer/hide workaround. |

### Proposed follow-up, not implemented

Keep AtlasLoot's proven local correction until a shared alternative demonstrates exact behavioral parity. A small opt-in shared helper could record **only direct child roots created synchronously by its own public cosmetic calls**, keep weak ownership records and compose exclusions with existing per-adapter skips before traversal. An explicit panel dispatcher must also treat empty bgFile as insufficient proof of content; unknown edge-only frames should not gain a fill merely because they have a backdrop.

Do not globally skip all anonymous, raised or handled children. Do not consume private FFD, replace EUI primitives globally, add frame scanners or install a repair hook per decoration. Account for already-skinned controls, helper reuse, lazy descendants, foreign pooled owners and primitive error/return semantics before choosing default versus opt-in activation. A simplistic nonempty-bgFile test alone prevents this particular fill but does not establish ownership or preserve every legitimate custom panel; review affected callers first.

Required follow-up gate:

1. Make actual generic/Attune/What's Training empty-edge counterexamples fail before and pass after the candidate.
2. Preserve existing native content panels, real child controls, AtlasLoot old/new menu paths and nil/legacy edge variants.
3. Test pre-existing EUI decoration, later child construction, pooled/foreign reuse, disable/re-enable, themes/opacity and combat recovery.
4. Preserve semantic artwork and native scripts/returns; never mutate protected/shared frames.
5. Re-run shared callers and source tests with v9.9.6, v10.0, v10.0.4/10.0.7 and v10.1.2.
6. Measure cold snapshots, warm zero-snapshot behavior, traversal/writes, object/hook counts and retained memory under matched trials.
7. Obtain targeted live screenshots before changing the stable release.

**Final decision: SHARED COMPATIBILITY HARDENING.** The recurring shared code path is proven sufficiently to justify a narrowly scoped proposal. It is not authorization to modify production now, a claim that every reported rectangle has one cause, or evidence that v1.7.0 must be republished. This documentation-only investigation stops here pending scope approval.
