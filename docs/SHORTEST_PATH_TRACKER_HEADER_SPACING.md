# SPF Journey Tracker: right air and canonical icon atlases

Draft PR #114. Approved baseline: `093332045d06d230497e457eb9733905091557b7`.
This follow-up changes only Skins/ShortestPathForeverTracker.lua at runtime. Nearby Services is unchanged.

## Right-side air

The native ObjectiveTrackerModuleHeaderTemplate at Gethe/wow-ui-source `b401e0332adfbf0460d319b06d8ea29279a941f1` places Text.LEFT 7 UI units inside the header; the native MinimizeButton.RIGHT overhangs its header by 1 unit.

The existing EUI fill and top accent line extend 8 logical UI units past Header.RIGHT. That leaves 7 units after the native button's right edge, matching the title's 7-unit left inset. These values scale with the tracker; they are not physical screenshot pixels. Native icon artwork includes its own internal transparent margins, so optical equality still needs visual review.

Only two existing noninteractive textures change anchors. The fill's bottom centre moves horizontally by 4 units to remain consistent with its unchanged left edge and 8-unit right extension; its vertical anchor remains exactly 10 units below the native viewport. This avoids overconstraining the texture's horizontal anchors. No new texture, frame, hook, timer, clipping change, root width, header text width or row geometry is introduced.

The native ForeverCore background belongs to the **whole shared column**, not SPF alone. Its geometry and opacity are deliberately untouched. At EUI opacity 0 the EUI fill remains fully transparent; the top accent line still shows the new right edge. This change does not force an opaque margin or change either opacity setting.

## Why the icon could stay yellow

The previous guard matched only lowercase atlas strings before capturing button colors. EllesmereUI's own Quest Tracker source documents mixed-case names from its in-game atlas inspection:
- UI-QuestTrackerButton-Secondary-Collapse
- UI-QuestTrackerButton-Secondary-Expand

Reference: EllesmereUIQuestTracker/EllesmereUIQuestTracker_Skin.lua at `026ded5196656833c4ab88798e39c2cb37303fab`. The pushed and highlight regions follow the same naming family.

A mixed-case GetAtlas result caused the old guard to return and permanently mark this optional component unavailable. The earlier fixtures returned only lowercase names from native XML, so they missed this valid case. The screenshot confirms that the icon remained untinted, but it does not itself disclose texture metadata; case-sensitive rejection is the verified source defect and reproduced failure, not a claim that the screenshot alone proves every runtime detail.

Normalize the nonsecret atlas string to lowercase **only for validation**. Keep the same exact button/texture-parent checks and known atlas-family allowlist. Do not rewrite atlas names, replace native textures, generate icons or alter native scripts. Existing desaturation/vertex coloring applies the active accent to normal, pushed and hover regions; native collapse/expand atlas switching retains those colors. The prior color-precision guard and restoration remain unchanged. No state/update hook is added.

## Source and regression coverage

Supported source matrix remains SPF 1.51.4 / `e21632b6b49b11a9af7219be7c782bf7142ba6ff`, SPF 1.51.5 / `776994e32e6f4b6a675af5eff6562ff627e45325`, Core 1.17.8 / `9b00dd312003bd2cef967599e9f04bb7651a26af`, Core 1.17.9 / `1e8bf0634a2fc2b0eaae811688090b45372175d4`. 1.51.5 and 1.17.9 are the latest releases checked for this task. No runtime release-number restriction is added.

New tests demonstrate two separate baseline failures:
1. Canonical mixed-case collapse/expand/pressed/hover atlas results prevent the approved baseline from applying icon accent.
2. The approved artwork lacks the requested right air.

The corrected candidate is checked across all four SPF/Core combinations, both atlas spellings, native toggles, red/green accent changes, precision round trips, restore/re-enable, combat recovery and 2,000 look/state cycles. Anchor calculations cover widths 200/260/350 and scales .7/1/1.3, symmetric 7-unit inset versus button bounds, consistent fill centre, unchanged row width, native button size, 10-unit bottom tail and opacity 0/25/75/100.

Existing geometry/timestamp, scrollbar/native state, source lifecycle/late attachment, Core host, packaging and full available repository regressions remain enabled. Nearby Services is byte-compared with its approved pin. Exact uploaded runtime files are re-downloaded and compared with the final commit.

## Performance and limits

The five-trial benchmark now compares the approved 0933320 adapter with this candidate under identical canonical-atlas fixtures. This models the previously skipped button tint accurately: the correction intentionally adds three state-texture color writes on actual theme changes, not on countdowns or toggles. Timings, ranges/MAD, transient allocations, retained heap and resource counts are reported in PR #114 and the workflow audit artifact.

Right padding is set once when existing textures are created. Atlas normalization occurs only while capturing the three owned button regions. Ordinary title/time/scroll/toggle updates gain no styling callback or repeated write. No speculative performance rewrite is included.

Hosted font/frame/native-state simulations do not establish live pixel alignment, client GetAtlas spelling, FPS or taint safety. In-game review should confirm the right air at the user's scale and EUI opacity, red/custom accents on both button states and hover/pressed feedback, unchanged scrolling/wrapping and no effect on other Core sections or Nearby Services.

No merge, tag, version bump or publication. Await visual approval.
