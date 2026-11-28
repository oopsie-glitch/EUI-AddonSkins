# Auctionator tab-layer audit and first-login labels

Baseline: published v1.6.8 / main `0e388c8fc9fd635d5ec50d2a78d83a843005b7fd`. Branch `fix/auctionator-tabs-labels`, draft PR #106. AtlasLoot #104/#105 and unrelated integrations are excluded.

## Sources and limits

- Forever implementation: fiote/AuctionatorForever `b94ea1d807a434761cf4c511b028b7b1635b1be2`, Libs_ModernAH/LibAHTab/LibAHTab.lua; Source_ModernAH/Tabs/Mixins/TabContainer.lua; Source_LegacyAH/Tabs/Mixins/TabButton.lua; Source/Tabs/Shopping/Frames/Main.xml; Source/Font.lua. Its TOC declares both 16001 and 120001, but uses @project-version@, so this is a source revision, not proof of the reporter's installed package version.
- Blizzard Retail source mirror: Gethe/wow-ui-source `ab5cb850a3f65e742959e379c4689353a2f4549f`, SharedUIPanelTemplates.lua and PanelTabButtonTemplate XML. The runner executes the actual SelectTab/DeselectTab functions against frame/FontObject mocks.
- Public EUI Tab implementation: EllesmereGaming/EllesmereUI d84a1e19d0b63a9a944dd8023e436290a1b7a173. It replaces native tab art and creates its own plate, label and underline; its native label is suppressed with SetTextColor.
- The linked current official Retail Auctionator repository was not accessible through the available GitHub APIs. Retail compatibility therefore has existing modern integration fixtures and pinned native UI API coverage, not a newly verified official Retail addon package.
- No upstream sources, media or user data are bundled. All operations use GitHub APIs and Actions, never the user's computer.

## Confirmed failure modes and minimal correction

The skin calls H.Tab once per owned tab; later refreshes update visual selection but do not repeat native-art stripping. The public primitive suppresses its original label through color. Native PanelTemplates_SelectTab disables the button and reapplies its disabled FontObject, which can restore that label's color. The fixture models that native FontObject effect and reproduces duplicate native-label visibility against the release. A separate late-art restoration stress case also fails the release's one-shot strip.

HouseTab captures only pre-existing native Texture regions and the native label on Auctionator-owned AH buttons before the public primitive adds its artwork. It preserves Icon/IconMask. It then keeps that superseded art and label at alpha zero. Native logical text and metrics remain available to tab resizing/tooltips. EUI's replacement plate/label/underline are untouched. This does not change native selection state, positions, sizes, hit insets or callbacks, and adds no hooks, timers, polling or UI objects. Missing public Tab leaves native art alone.

The native library remains responsible for the complete ordered row. Foreign LibAHTab consumers, Blizzard's base tabs and unrelated Scan Prices artwork are not captured or stripped.

The exact writer of the reporter's returning textures is not proven without the affected client/version or screenshots. Native texture reappearance is tested as a scoped repaint stress case; it is not evidence that Auctionator continuously resets every atlas. Source-derived label restoration and the skin's missing persistence boundary are distinguished from that live-client uncertainty.

## First-login wrapping: unresolved; no runtime change

No actual four-letter wrapping report was reproduced. Native shopping buttons use UIPanelDynamicResizeButtonTemplate. Auctionator registers its font roots and reapplies its own font on show and once per second in the reviewed Forever source. EUI also applies its configured font during scans, while the skin's existing ListButtons operation sizes New List/Import/Export from the column width. These are possible font-metric/initial-layout interactions, not a verified diagnosis.

Native XML declares a 224-unit list column, so an arbitrary tiny-width fixture would not by itself prove the user's cold-login case. A hosted string-width model also cannot reproduce WoW's font rasterization and wrapping. No fixed widths, word-wrap suppression, resize retries, extra delays or font hooks are added. The affected button label, client, Auctionator version and cold-login reproduction remain needed. Do not claim this symptom fixed by the tab patch.

## Verification

The new source runner compares the released adapter and candidate using the same native library and actual native selection functions. Both independent label-restoration and late-art stress assertions fail the release and pass the candidate. It covers before/after/absent third-party insertion, late additional consumers, 2,000 warm native selection switches, foreign/tab geometry preservation and red Scan Prices exclusion, for Retail/Forever API identities.

Full repository regressions cover legacy and modern Auctionator, theme/scale behavior, combat deferral and unrelated skins. Packaging must byte-match all 82 runtime files in one install folder. Hosted timings use five fresh Lua states per variant. They are not live WoW FPS/frametime, font rendering or proof of taint safety.

## In-game checklist

1. Install and /reload. Open the AH; inspect owned Auctionator tabs and native base/third-party tabs.
2. Select each tab and use native selection paths repeatedly. Reopen AH and switch theme/accent/UI scale; confirm no old artwork or duplicate labels.
3. Check Cheap Upgrades/other tab consumers with their skins enabled and disabled. Do not alter the separate red Scan Prices button.
4. Compare a genuine login (not only /reload), first opening, later openings and tab switching. Record which button wraps, its client/version and language; no settings reset is required.
5. Test combat recovery, native tooltips/click targets and Lua/taint logging.

Keep draft. No merge, tag, version bump or publication.

## First-open lifecycle audit

### Ownership and layers

| Property | Owner / implementation |
| --- | --- |
| Native tab creation and full-row anchors | LibAHTab CreateTab; native template then SetText, native PanelTemplates_TabResize and anchors to the preceding library tab |
| Initial/normal width | Native text measurement, padding 20 and minimum 70 in the modern library; small-tab option later uses padding 0/minimum 36 |
| Native reopen/display-size changes | AuctionHouseFrameTabMixin / PanelTabButtonMixin OnShow, DISPLAY_SIZE_CHANGED; Auctionator's small-tab OnShow callbacks |
| Native font face | Reviewed Forever RegisterFontRoot applies Expressway to visible roots immediately/on show and periodically; hidden roots wait until visible |
| EUI plate | Public Tab: BACKGROUND solid, full native frame bounds |
| EUI active wash and selected underline | Public Tab: ARTWORK/-6 additive wash and OVERLAY/6 accent underline |
| EUI displayed title | Public Tab: its own OVERLAY FontString, configured EUI face/11px; mirrors logical native Text |
| Suppressed native art/label | Public Tab clears native textures; PR #106 keeps only the named native regions and original label at alpha zero |
| Tab selection and native interaction | LibAHTab/PanelTemplates; skin changes only visual selection overrides, never native state or click callbacks |

Both object sets remain allocated because native state/sizing/tooltips still use their logical controls. They are not intended to be two visible skins: native regions are suppressed while EUI plate/label/underline are displayed. A later native color/art restoration could reveal redundant pieces in the release; #106's scoped alpha cleanup addresses that failure mode without hiding EUI-generated art or other consumers.

The EUI Tab primitive does not resize/reanchor the button. Its plate follows native bounds. Neither v1.6.8 nor #106 reintroduces the old Auctionator-subset rechain removed by PR #100. Header widths and the full ordered tab row remain native.

### Construction and first paint

1. Native AuctionatorAHFrame OnShow initializes its tab container once. If the host scale is below 0.5 it waits through its own OnUpdate workaround before initializing; **0.5 is a scale threshold, not a half-second tab timer**.
2. Actual container OnLoad constructs each view, calls LibAHTab CreateTab, assigns the Auctionator alias, registers font roots and applies the optional small-tab width. The library/native templates perform the initial width and anchor operations.
3. Native ShowDefaultTab runs immediately, then once more through its own After(0). Native OnShow/font/display-size callbacks can subsequently settle font metrics, widths and selected state.
4. v1.6.8 and previous #106 post-hooked completed construction only to queue a coalesced full Apply via After(0). Cosmetic painting therefore waited for a later callback/frame, even when the tab row was already complete.
5. The correction uses that **existing completed OnLoad post-hook** to paint only the finished owned tab row synchronously. Content discovery/scans remain on the existing coalesced queue. Late skin activation also paints an already-built row immediately. Disabled, combat, missing API and native-style gates remain. No extra hooks, timers, polling or forced widths/fonts are added.

The confirmed skin-side defect is that avoidable queued first-paint gap, not a measured 0.5-second timer. A source-driven test observes the row immediately after the real container constructor returns and before flushing timers: both the released skin and fa1933e fail; the corrected skin passes, after native sizing/font-root registration. Existing-row activation and combat recovery are covered too. Width 90 in that fixture is a mocked native resize sentinel, not a new runtime default.

The first visible GPU frame, exact 0.5-second duration and interaction with the installed Forever/EUI build cannot be established by hosted tests. Native font visibility/reapplication, native size callbacks, default-tab selection and first-open loading remain potential contributors. Do not label all visible settling as native or promise this removes every transition.

### Reports of overlap / wrapping

Native width changes can make anchored tabs expand and reflow, and delayed cosmetic replacement can make that initialization look inconsistent. They do not prove that the complete-row anchor conflict from before v1.6.8 has returned. Neither does this establish the unrelated four-letter button-wrapping report. The skin's existing content-button column layout/font application remains unchanged; no font sizes, word-wrap flags, button widths or arbitrary delays are adjusted.

In-game review should compare true login, first opening, /reload, warm opening, default and small-tab settings, third-party tabs and UI scale. Check whether any remaining transition affects Auctionator's own tabs or Blizzard/foreign tabs, since those have different owners. No permanent profiling is shipped.
