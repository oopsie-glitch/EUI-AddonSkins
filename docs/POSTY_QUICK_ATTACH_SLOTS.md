# Posty Forever Quick Attach slot ownership and border follow-up

Status: focused #111 candidate for live visual review; not a release.
The earlier dark-overlay report remains a separate historical investigation.
The user now reports that the darkening has disappeared; that is not proof of
its original cause or a live guarantee for this new candidate.

## Verified baseline and sources

- Requested baseline: `c5ce6fc516f174111e1c711426a795f008b27ef7`.
- Posty Forever 1.0.15, TOC Interface 16001, official
  [source archive](https://edge.forgecdn.net/files/9847/401/Posty_Foreverv1.0.15.zip).
  Archive SHA-256:
  `86069de0bdc4ab30ab711f50ea4c839042b58749cc9e65c5510cd3e8eb7bd54c`.
- Public EllesmereUI source:
  `2bf8113866f68e389788e45d0c4ab622a7a3b749`, TOC 10.0.7.
  WindowEngine SHA-256:
  `8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6`;
  PixelPerfect SHA-256:
  `d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e`.
  These identify inspected public files, not a proven hash of the user's installation.
- Source is downloaded and verified in GitHub Actions temporary storage only.
  No upstream code or assets are redistributed in the addon package.

## Ownership and the live evidence

The read-only mouse diagnostic returned
`Postal_QuickAttachButton3 / SendMailFrame / Button`.
Posty's `modules/QuickAttach.lua`, private `CreateQAButton` called by
`Postal_QuickAttach:OnEnable`, creates this numbered family with
`ActionButtonTemplate`. The Forever branch defines 17 category shortcuts.
The screenshots' net, cloth, leather, ore, herbs, cooking, enchanting,
elemental, parts, rune, reagent, weapon, armour, consumable, recipe, bag and gem
icons match those category definitions.

These are Posty-owned category actions parented to Blizzard's SendMailFrame.
They are **not individual bag items, Blizzard attachment slots or EUI-owned
inventory buttons**. Parenting does not transfer their ownership. The patch
does not traverse or style SendMailFrame, its attachment slots or inventory.

The user's second diagnostic confirmed these actual regions on button 3:

| Region | Texture ID | Alpha | Draw layer / sublevel |
| --- | ---: | ---: | --- |
| normal texture | 7948326 | 0 | OVERLAY / 0 |
| Border | 4615764 | 0 | OVERLAY / 0 |
| icon | 134252 | 1 | BACKGROUND / 0 |
| SlotBackground | 4613342 | 0 | BACKGROUND / 0 |

Thus the still-visible outline cannot be the three already transparent template
regions. The baseline uses the generic EUI text-button primitive for these icon
shortcuts: it retains its generic button border and does not apply EUI's
square item-icon crop. A screenshot alone cannot isolate every bevel pixel
between baked icon artwork and that EUI edge; we do not claim the transparent
Classic regions remained visible.

The live BACKGROUND/0 icon also exposes a separate verified layering hazard:
current public `ApplyButton` creates its fill later at BACKGROUND/0 on the
same button. Our former ARTWORK-layer icon fixture missed this conflict.
The updated regression models the actual layer and native texture IDs.
It establishes why the generic primitive is unsuitable; it does not retroactively
prove which particular draw operation caused the user's earlier dark screenshot.
Unlike AtlasLoot #115, there is no recursive visitor repainting EUI's raised
border subtree here.

## Focused correction

Only the 17 exact Quick Attach names enter a new adapter-local helper.

- Require an allowed, nonprotected Button, parent SendMailFrame, and a Texture
  icon belonging to that same button. Missing public ItemButton API or an
  incompatible component leaves that shortcut native; no generic-fill fallback.
- Use public `S.ItemButton(frame, {icon = icon})`, the established EUI item-slot
  treatment. It supplies the native EUI square crop, thin square edge and matte
  plate at BACKGROUND/-7, below the verified BACKGROUND/0 icon.
- Keep the existing owned Border and SlotBackground transparent. Flatten the
  existing pushed texture to a restrained press tint; reuse the native highlight
  texture through the public helper. No extra adapter overlay or label.
- Preserve icon alpha, vertex colour, physical bounds and anchors. The standard
  8% EUI crop removes the baked icon edge; it zooms artwork within the same
  physical icon bounds, rather than reducing button/icon size or changing layout.
- Do not use generic `S.Button` on these shortcuts, so no generic raised button
  border or competing same-layer fill is created.
- Apply once per owned button. No content/hover/click/refresh styling hooks are
  added by the adapter. Existing completed module OnEnable discovery remains.
- Native scripts, AnyUp click registration, class/subclass arguments, recipient
  shortcuts, tooltip installation, module enable/disable, attachment logic and
  mail processing are unchanged.
- All code outside this helper and its exact discovery callsite is byte-for-byte
  identical to c5ce6fc5. In particular #111's native fonts, text colours and
  processing-state fix remain intact; no shared helper or other skin is changed.

The category shortcuts have no per-item rarity/occupied-slot state in their
constructor. We do not invent rarity cues for categories. EUI's public helper
retains its native quality handling where applicable, and foreign mail/item
buttons and quality colours are explicitly excluded in tests.

## Validation and limits

GitHub Actions runs all 60 standard Lua suites, exact Posty private-dropdown
source, the constructor/template/icon/action source contract, and current public
EUI CompleteSetup, ApplyButton, ButtonBorder, Panel, PageButton, ItemButton,
SquareIcon, crop and quality functions. Frame/render/pixel APIs are isolated
fixtures, not a WoW renderer. Quick Attach's constructor is inspected as source;
the tests do not claim to execute real bag operations or send mail.

Targeted assertions cover:

- first activation with native icon at BACKGROUND/0; exact template IDs;
- below-icon fill, square crop/edge, no raised opaque decoration, no hidden icon;
- native slot/icon geometry and click scripts unchanged;
- hidden/visible icon, native texture-update/crop lifecycle, enabled/disabled
  buttons, pressed and hover textures, module reopen and late completion;
- protected/foreign-parent replacements and missing item-helper API;
- native nil-containing setter return values, unrelated slots, green/blue/purple
  foreign quality colours, private recipient menus and native text states;
- existing disabled/Retail gates, combat deferral/recovery and 2,000 theme cycles;
- 1,000 repeated shortcut state/action/module-enable cycles, with zero growth
  in frames, textures or hooks after warmup.

The baseline fails the Quick Attach slot/layer regression and the candidate
passes. Published v1.6.9 still fails the independent POSTY_NATIVE_TEXT regression;
the candidate continues to pass it. The benchmark also mechanically verifies
that removing only the new helper and changing only its callsite reconstructs
the exact c5ce6fc5 runtime.

Three unrelated optional-source checks remain explicit skips: Spy SharedMedia,
Details native geometry and Details native persistence. No relevant Posty source
check is skipped in the source workflow. Hosted tests cannot certify actual
rendering, tooltip placement, drag/drop, protected action or live taint safety.
Disabling stops new adapter work; existing session cosmetics follow the pack's
reload-based toggle behavior. Test native appearance with a /reload after
disabling, rather than expecting this patch to introduce immediate restoration.

## Matched hosted benchmark

Five paired fresh Lua 5.4 trials on Ubuntu 24.04, baseline c5ce6fc5 versus the
candidate runtime, measured at 138ccab2. All subsequent report/test-only changes
retain this runtime. Times below are milliseconds; ranges are trial min–max.
They are synthetic CPU measurements, not live WoW FPS or mail-throughput claims.

| Workload | Baseline median (range) | Candidate median (range) | Delta |
| --- | ---: | ---: | ---: |
| Cold activation, once | 1.994 (1.975–2.115) | 1.618 (1.579–1.660) | -0.376 (-18.9%) |
| First lazy recipient opening, once | 0.141 (0.129–0.146) | 0.124 (0.121–0.128) | -0.017 |
| 1,000 mailbox reopenings | 3.193 (3.111–3.951) | 3.188 (3.068–3.207) | -0.005 (-0.2%) |
| 1,000 private menu cycles | 10.176 (9.688–10.559) | 10.191 (9.897–10.550) | +0.015 (+0.1%) |
| 1,000 Quick Attach icon/action updates | 0.110 (0.104–0.120) | 0.109 (0.107–0.131) | -0.001 |
| 1,000 module-enable pairs | 27.761 (26.698–28.674) | 28.412 (27.478–28.845) | +0.651 (+2.3%) |
| 1,000 hidden recipient refreshes | 0.610 (0.570–0.668) | 0.629 (0.607–0.673) | +0.019 |
| 1,000 theme refreshes | 27.078 (26.576–28.026) | 26.468 (26.397–27.496) | -0.610 (-2.3%) |

Warm timing ranges overlap; do not infer a material recurring speedup/regression.
Quick Attach gains no skin callbacks during its icon/action updates. Its 1,000
updates allocate 0 KiB in the GC-stopped fixture and add no UI objects/hooks.
The 1,000 module-enable pairs have 0 cosmetic/geometry writes and hierarchy reads
in both revisions. Theme writes from the rest of the adapter remain unchanged.

Fixture activation resources: 66 → 49 frames, 397 → 278 textures, and 32 → 34
hooks. This replaces generic button decorations, rather than adding a second
skin. The two extra hooks are EUI's **own once-only, owner-filtered public
item-texture and quality dispatchers**, not new Posty adapter hooks or global
mailbox modifications. Real clients may have these dispatchers registered already.

Activation pre-GC allocation is 1501.10 → 1103.25 KiB (allocation churn, not
retained memory). Warm representative post-GC deltas remain bounded between
-0.25 and +0.25 KiB in matched workloads; theme +0.063 KiB in both revisions.
First lazy recipient construction intentionally creates one native row and its
existing cosmetics (3 fixture frames, 15 textures, one hook); it is not warm growth.
Extended theme/module/shortcut tests create no accumulating objects/hooks.
No timers, polling, OnUpdate callbacks or inventory-processing hooks are added.

## Packaging and live review

The source workflow builds the one-folder installable artifact, downloads the
uploaded artifact into a second job, and compares all 83 runtime files byte for
byte with the exact commit. No source fixtures/tests/scripts enter the package.
Final run links, commit and temporary signed download are recorded on PR #111
and in the delivery message after completion, not assumed from earlier runs.

In game, install the exact candidate and /reload:

1. Open Send Mail; check every Quick Attach category is bright, with a square
   subdued edge and unchanged position/size/spacing. Check empty/hidden module.
2. Hover/press the shortcuts; confirm their native tooltips and intended
   left/right-click recipient/category actions. Use safe unsent test mail.
3. Attach/remove items manually, inspect several qualities and drag/drop;
   actual Blizzard attachments/bags must retain their native quality indicators.
4. Reopen mail, test Quick Recipients and Black Book, processing/disabled text
   colours, theme/scale changes and combat recovery.
5. Disable Posty skin, /reload, confirm native behavior; re-enable and /reload.
   Report any renewed icon darkening with the exact candidate commit.

Await visual and functional approval. No merge, tag, version bump or publication.
