# AtlasLoot Classic visual pass

Draft PR #105 is stacked on PR #104 at `95c2d6b3b2a512aef03d8242d07f1418e3eb3b27`. PR #69 is excluded.

## Source and ownership

The reference is AtlasLootContinued Forever 13014:
https://github.com/user-attachments/files/35548736/AtlasLootContinued-Forever_13014.zip

SHA-256: `f3a7ffc65480a92c7b18961409087d9b2f83b1bf9d942fcd230b3cc28d479a1d`.

The source and its media are not bundled. GitHub Actions retrieves and verifies the exact archive for source/lifecycle checks. No upstream files are modified.

The displayed mode is still determined by `GUI.Nav.active`, not pending `db.GUI.style` or `GetLook()` selections. The independent Favourites `NavStyle.applied` exclusion remains. Source-specific tests cover cancelled reload prompts, navigation initialization/fallback, pending callbacks and combat recovery.

## Visual changes

- Reuse `contentFrame.topBG`, `itemBG` and `downBG` for cohesive EUI matte RGB from the public `GetPanelColor()` source. The reading fill receives a 6.5% neutral lift of that theme tone for softer contrast; alpha remains native, and no extra reading-area layer is added.
- Restore the public EUI Shell background on the outer host, matching LFG Forever's theme-aware treatment. The native outer backdrop retains its border but no competing solid fill. No proprietary media is bundled.
- Preserve native `mainFrame.bgColor.a`, title alpha and the three separate content alpha settings, including zero. Never write SavedVariables.
- Retain optional native content background images, map/model artwork, expansion logo and item overlays.
- Replace only decorative backdrop fills with WHITE8X8 and existing thin, subdued EUI borders.
- Keep title and popup surfaces out of the generic panel painter so a second fill cannot obscure the native opacity.
- Use the public Button helper on each dropdown field and the existing SoftPageButton helper on its native arrow button. There is one arrow; native click targets/actions stay in place.
- Soften boss/difficulty/extra selection wash from 20% to 14% accent. Keep native semantic text, selection coins, row dimensions and order.
- Use the existing Button helper for AtlasLoot's text controls; keep footer/search/page anchors and native actions unchanged.

The refinement reuses the public Shell helper used by LFG Forever on one non-interactive background host per Classic window. The host sits one frame level below the native window (clamped at zero) and follows its bounds without moving the window or controls. The helper owns three reusable background textures and one size-change handler (no border or top bar); native main-window opacity applies to the host alone. A faint 1px bottom accent uses one cached texture per native dropdown and one on the existing footer band. Warm object/hook growth is checked. No global fonts, shared helper changes, polling or OnUpdate handlers were added.

## Refresh and validation

Two additional owned native completion paths are observed: RefreshContentBackGround invalidates only the three existing surface colors, and RefreshMainFrame requests the existing coalesced refresh. Both inherit the Classic/enabled gate. Background writes are cached until a native repaint, opacity change or EUI panel-color change. Native artwork selection remains authoritative.

`tests/atlasloot_visual_cases.lua` asserts EUI color sources, independent opacity, background-image preservation, native footer geometry, semantic colors, no warm surface writes, no hook/region growth, theme refresh, combat deferral and navigation isolation. The source runner injects the real 13014 background repaint and mode-selection/revert functions into the fixture.

The hosted comparison runs five fresh Lua 5.4 states per variant with the same native control tree, against the verified PR #104 baseline and first PR #105 visual pass. It measures 1,000 warm opens, font writes, root scans, retained Lua memory, added root regions/hooks/listeners. This is synthetic host evidence, not WoW FPS, GPU cost, screenshot parity or proof of live taint safety.

## In-game acceptance

1. Open Classic: compare the subtle outer background with LFG Forever, quiet lifted reading tone, right-side section separation, dropdown arrows and footer. Native optional background-image artwork remains supported.
2. Navigate loot and boss lists; check hover, selected rows, rarity/boss/difficulty colors, scrollbars and native actions.
3. Test search, page navigation, models/maps and optional background images.
4. Change opacity, theme/accent, UI scale and window size; confirm readability and no clipping.
5. Switch through Classic, Forever Bronze, Atlas Nav and back, including cancelled reload prompts and actual reloads. Both navigation looks must remain fully native.
6. Reopen repeatedly and test combat entry/recovery with Lua errors enabled.

Visual acceptance remains pending actual WoW testing. Nothing is merged, tagged or published.

## Hosted refinement comparison

On one GitHub-hosted Ubuntu 24.04 / Lua 5.4 runner, five fresh-state medians for 1,000 warm openings were 48.178 ms (PR #104), 52.294 ms (first visual pass at dc5c25e), and 54.987 ms (refinement at 4262cd4). This is approximately 2.7 microseconds more per opening than the first pass. Both versions performed 1,000 root scans and 1,000 fixture font writes; no additional hooks, root regions or event-list entries accumulated during the warm workload. Retained Lua heap delta was -0.438 KiB in every case, consistent with collection noise rather than a memory saving.

The hosted primitive stub verifies Shell selection, ownership, opacity, bounds and stable reuse. It does not measure the real engine's GPU texture cost; the fixed three-texture/size-handler inventory comes from the inspected public Shell implementation at EUI revision d84a1e19d0b63a9a944dd8023e436290a1b7a173. Actual layering, texture visibility, contrast and visual acceptance require in-game screenshots.

## Borderless lists and final readability pass

Full-width selection/dropdown entries no longer use Button/Action and therefore no longer allocate that primitive's individual fills and borders. Normal rows let the matte container show through. The native highlight texture becomes an 8% neutral hover wash, with native hover visibility/interaction preserved. Selected rows use one cached 14% accent wash (6% when disabled). CheckButton rows reuse their native checked texture as a 1px selected underline (65%, 35% disabled); no extra enter/leave hooks are required. Native coins and dropdown radio checks still carry their own selection state. Semantic label colors are untouched.

Dropdown ownership is resolved from the current row.cat parent (dropdown.frame.par), with row.id matched to the native selectedId. No RGB inference, cached old owner or shared menu changes. Native constructor/selection/refresh paths already observed by the adapter handle pooling and late creation.

The reading surface now uses a 6.5% neutral lift of the current EUI RGB source instead of 2.5%, with the same native alpha and no added reading-area texture. Optional native background images remain supported, so that native preference can still affect the appearance.

The footer search EditBox uses the public Button cosmetic primitive (which accepts frames), as do its neighboring actions, rather than EditBox's fixed 0.02 black fill. Native edit scripts, text, placeholder, search/clear icons, hit area and padding remain native. Button/page dimensions, positions and native icon artwork are unchanged; differing native control heights are intentionally retained instead of forcing a new layout.

Targeted tests cover borderless entries, distinct hover/selected/disabled art, native colors and icons, current-owner selection, recycled row identity, unchanged object/hook counts, accent preferences, opacity and Classic-only gates. The previous gradient pass must fail the framed-row regression; the candidate must pass. The warm comparison includes that previous pass in the same runner. Hosted fixtures do not establish actual pixel appearance, cursor rendering, GPU costs or live-client taint safety.

## Empty pooled rows, difficulty and scrollbar correction

The 13014 selector pool clears button.info while retaining button.obj, parent and label. Requiring info to identify a full-width row let the shared generic CheckButton branch style an empty row before it was populated. That branch applies square-checkbox artwork to the entire row width; later row painting does not remove its registered checkbox chrome. The same pool supplies difficulty rows. This is a confirmed source/fixture path for the inset rectangular artifact; hosted tests cannot establish that every pixel in a user screenshot has the same origin.

Classify by stable selector ownership (obj.frame equals parent, plus its native label), including empty rows. No generic Checkbox is installed on them. Difficulty rows use the existing matte container, native gold/grey coin and selected underline instead of the accent wash. Other boss rows retain their distinct hover wash, selected fill and underline. Native Enter/Leave, click, keyboard/focus behavior, selection, scrolling and color strings remain untouched. No global restyling or focus suppression is introduced. Tests explicitly fail the preceding c39e761 implementation on a first-seen empty row, then pass the correction.

The solid wide yellow thumb came from LegacySlider recoloring its entire native ThumbTexture and styling arrows with framed PageButton art. The public ScrollBar primitive only supports MinimalScrollBar, not this legacy Slider. The narrow local fallback therefore preserves the native slider/ThumbTexture size, range, values, scripts and drag hit area. It makes that existing thumb transparent, anchors one 4px accent-muted grip to it and uses a 2px quiet track. No OnValueChanged skin hook is installed. Native arrow Normal/Pushed/Disabled regions reuse the installed EUI left-arrow artwork already used by the public PageButton helper, rotated for up/down, with compact cosmetic bounds; button hitboxes/anchors are unchanged. Hover uses its existing native region. No media is copied or bundled. Native state presentation handles press/disable without new hooks.

Fixed resource trade-off: two reusable scrollbar textures replace the previous legacy track and framed arrow treatment; no arrow frames or FontStrings are created by the fallback. All changes remain Classic-only and addon-local. Other slider types retain the previous shared helper.

The hosted tests assert empty-row recognition, matte difficulty selection, native row colors, unchanged 16x24 test thumb geometry, 4px grip/2px track, native range/value and OnValueChanged identity, arrow state textures, warm texture/hook reuse and combat/mode isolation. Real pointer dragging, native keyboard focus rendering, exact arrow orientation/contrast at different UI scales and live-client taint safety still require WoW verification.
