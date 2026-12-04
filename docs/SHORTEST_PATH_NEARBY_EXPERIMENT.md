# Shortest Path Forever Nearby Services experiment

Development-only prototype based on EUI AddonSkins v1.6.9. Not a release. The Nearby Services appearance has passed in-game visual review; the update-compatibility correction still needs client verification. Original investigation: [PR #113](https://github.com/oopsie-glitch/EUI-AddonSkins/pull/113), which remains unchanged.

## Source and compatibility

Reviewed SPF v1.51.4, commit a2300c706c89fae738bc8df55d082d620bead465; matching ForeverCore v1.17.8, commit 9b00dd312003bd2cef967599e9f04bb7651a26af. The release-number gate has been replaced by component-scoped ownership and capability checks; compatible unknown releases are accepted. Retail, missing targets, forbidden/protected objects and unknown root ownership remain excluded. Optional incompatible components stay native independently. See [the complete compatibility audit](UPDATE_COMPATIBILITY_AUDIT.md) for verified 1.51.4/1.51.5 revisions, exact archives, gamepad changes and lifecycle limits. No upstream code/media is packaged. Source fixtures download to the secret-free hosted runner only; logs contain hashes/results, not source dumps.

## Ownership and discovery

The named ShortestPathForeverServicesPanel is SPF-owned but parented to shared QuestMapFrame. The adapter inspects only its static subtree (depth at most 3, at most 48 nodes); it never walks a map host or UIParent. It independently validates search, scrollbar, ornament/header and dynamic-list structures after verifying the root owner and native background identity.

Initial discovery is coalesced at activation, one public EventUtil world-map-load callback and one pending login event. There is no general ADDON_LOADED observer; login is consumed and removed after success. The provider callback fires once. No recurring timer, OnUpdate or map-child script is added. A rare later callback/unsupported load order may require an explicit /euiskins refresh after opening Nearby Services. That is a documented limitation, not full first-frame certification.

A source-verified object-specific post-hook on the owned content's SetHeight observes the tail of UI/ServicesPanel.lua Refresh (:774). Native rows, states, tooltips and click bindings have already been assigned. Individual UpdateRow/time paints and RankRows' inner loop do not call this setter. Ranking completion explicitly calls Refresh to reorder results; that completed layout does reach the constant-time guard. No hierarchy walk or cosmetic write occurs there unless pool growth or a pending look change requires it. An unchanged child count plus unchanged theme returns without hierarchy traversal or cosmetic writes. The pinned pool only appends children; growth triggers discovery of that owned list, not the panel tree. Same-count replacement is outside the pinned implementation and requires a new source review.

One additional post-hook repairs only the owned background texture when Art.CoverFrame resets its atlas on resize. No native function or script is replaced. Hooks on pre-existing objects cannot be uninstalled; disabled callbacks are guarded and do not style. The native source's no-OnShow/OnHide map policy is retained.

## Visual scope

- Existing quest-log panel background becomes the current EUI matte panel color/opacity; no duplicated fill or new regions.
- The native InputBoxVisualTemplate Left/Middle/Right background textures and placeholder typography use EUI theme sources; input, clear icon, focus, Enter/Escape scripts and geometry remain native.
- Header/row/devider atlases are replaced only on verified owned structures. Header names receive EUI accent; native item/service icons, upgrades, text contents, rarity markup and data colors remain native.
- Existing checkbox state textures retain their native square/checkmark masks with theme-derived contrast and state tints; the scrollbar thumb receives restrained theme styling. Button objects, script bindings, anchors, hit regions and all navigation/filter state remain native.
- No new UI textures, FontStrings or decoration frames. One non-map event frame manages bounded bootstrap/combat work.
- Shared tab chrome, map buttons/pins/lines, menus, tooltips, navigation arrow, Compass, Journey Stops, Farming, tracker and other addons are excluded. Native collapse glyphs and unknown artwork remain native; the approved Quest Log refinement below suppresses only verified owned ornaments/scrollbar-arrow art.

## Theme, combat and disable

Only changed theme values invalidate cosmetics. Hidden panels defer theme work until the next native completed refresh. Individual ranking/travel-time paints do not call the adapter; completed ranking layouts reach only the guarded content-height callback. Combat defers eligible mutations; protected/forbidden objects are skipped. Explicit toggle/look refresh restores saved cosmetic properties only, not profiles or SavedVariables; collection-wide enable/disable follows the existing reload convention. Native row pools are not duplicated; cosmetic records use weak keys and store no routing/row identity data.

## Validation and acceptance

Dedicated read-only GitHub Actions fetches the exact upstream panel and executes its complete native services-panel spec with the adapter installed before/after construction and after a missed bootstrap. Its original assertions remain intact. Test-only client/art fixtures represent native templates; this is not execution in WoW. Additional cases cover row growth/reuse, a 250-section stress pool, 2,000 theme changes, warm traversal/write counters, disabled/missing/Retail/protected/secret guards and acceptance of unchanged future-version metadata and combat recovery. Full EUI regression/package validation runs separately. Benchmark native and skin configurations use identical fixtures and native pool workloads in five fresh JIT-disabled LuaJIT states. The separate lifecycle runs retain normal JIT behavior; performance runs skip the preceding 2,000-theme stress to avoid unrelated warmup differences.

Pending hosted results and exact package verification are recorded in the draft PR after CI. Mocks cannot prove live rendering, gamepad taint safety, secret-value engine behavior or FPS.

## In-game checklist

1. Install the one-folder test ZIP with SPF 1.51.4 or 1.51.5, matching ForeverCore and EUI; leave all navigation settings unchanged.
2. Open Nearby Services through its side tab, map button and /spfnear; test fresh login, /reload and warm map reopen. If initially native, try /euiskins refresh and report the entry path.
3. Search/clear/Enter/Escape, expand/collapse categories, toggle map filters, click service/item rows and check tooltips/item links. Confirm destinations and prices/times/data are unchanged.
4. Test QuestieDB available/loading/missing; change zones/maps; test large results and repeated scrolling/reuse.
5. Check native shared tabs, map pins, panning/zooming, OpenMap and other map addons remain unchanged.
6. Change theme/accent/opacity and UI scale, including while hidden; test combat entry/recovery, disabled skin and repeated alert/UI lifecycles.
7. Test both mouse and gamepad map close/reopen and menu navigation with Lua/taint logging. Stop using the prototype and report any protected-action error.
8. Review visuals in-game before approval. Do not merge or publish this experiment.

## Native template reference

The upstream simulator pins Gethe/wow-ui-source b401e0332adfbf0460d319b06d8ea29279a941f1 (Forever build 1.60.1.70425). InputBoxTemplates.xml explicitly puts Left/Middle/Right background art in InputBoxVisualTemplate, searchIcon in OVERLAY and clearButton.Icon on its own child. The approved Quest Log refinement below replaces only verified search artwork through the public EUI helper and styles the owned Instructions font. Typed text and focus/clear scripts remain native. CI verifies these XML ownership facts; it does not execute the full Blizzard client or certify the user's installed build.

## Published archive gate

The source workflow also downloads the official v1.51.4 Forever release ZIP, verifies its published SHA-256 dd6792a7c55b9cf53cb58107bca68fc93d482897cac921a8a6188263e9511efc, checks the packaged TOC version against the release fixture, and compares packaged UI/ServicesPanel.lua with the reviewed source after the exact HEADER/FOOTER transformation in pinned tools/forever_tools/embed.py and CRLF/LF normalization. The released file has an additional native deferred-host wrapper; its UI body is unchanged. The source validator parses those literal constants without executing packaging code, records hashes, rejects any other change and runs the fixture against the actual published bytes. An additional embedded test verifies that the chunk registers without constructing the panel until the host invokes it. This exercises the native file's wrapper, not the entire ForeverCore loader or live client's startup. The upstream archive remains test input only and is never redistributed in the installable EUI package.

## Checkbox visibility correction

In-game review identified an adapter defect: treating all five UICheckButtonArtTemplate state images as solid rectangles erased the native unchecked outline and checkmark, made the unchecked fill match the panel, and exposed the full padded hover quad. The correction retains all five native files, alpha masks, texture bounds and blend modes. Only vertex tints change: unchecked uses a neutral contrast derived from the EUI panel RGB independently of its opacity; checked/pressed use the current accent, with restrained hover and disabled-checked alpha.

This uses the native padded square/checkmark treatment rather than adding borders, textures or a second checkbox. Button dimensions/anchors, region geometry, state visibility, scripts, tooltips and map-filter actions are untouched. No per-control hooks or geometry writes are added. Exact source XML and native state file ownership are checked in hosted CI. The previous PR candidate must fail the mask-preservation regression; the corrected candidate must pass. Tests also cover pooling, search/category refresh, theme and opacity extremes, restoration, combat and unchanged warm writes. Pixel appearance still requires in-game approval.

## Quest Log visual alignment

Reference: EllesmereUI commit a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc, WindowPacks.lua Skin_WorldMap/SkinQuestLogTop and the public WindowEngine EditBox/ScrollBar helpers. Only three surfaces change:

- SPF's body creates its own QuestLogBorderFrameTemplate. Its Border (questlog-frame) and TopDetail (questlog-frame-filigree) are faded; the frame, geometry, clipping and shared host are untouched.
- The owned search field uses the same public EditBox helper as EUI's Quest Log: its existing native artwork is faded, a .02 matte fill and theme border are created by EUI, and the placeholder follows EUI's .55 presentation. The native magnifier is faded by that helper, as in EUI; its original region/asset and the clear icon remain native. Text insets, frame geometry, keyboard/focus and search callbacks stay native.
- The scrollbar uses EUI's public ScrollBar helper: hidden native track/stepper artwork and a 4-unit white/.3 thumb strip, preserving native control objects, drag area, scrolling and callbacks. Source-verified Minimal and Oribos shapes are supported; unknown/pre-skinned artwork is left alone. Previous fixtures incorrectly modeled only a Slider/GetThumbTexture layout, which could miss the current Track.Thumb/Back/Forward API.

The adapter snapshots native alpha only on verified owned art, captures only helper-created regions/children, and restores/hides them on disable without duplicating them on re-enable. No extra adapter hooks, timers or OnUpdate callbacks are introduced. Public helpers create a fixed search fill/border and thumb; fixture counts do not fully model EUI's pixel-border implementation or the live client.

Tests run the actual pinned public helper bodies with isolated frame/pixel-border contracts, actual published SPF panel and native input/wheel/drag functions where feasible. Original checkbox regression remains; the prior approved chrome must fail the ornament test. Source-backed checks cover exact ownership, input/state preservation, opacity, theme, lifecycle/reuse and no warm helper/alpha writes. Visual acceptance, exact live resource counts, full client taint and final performance approval remain in-game gates.

Fixture setup/parsing of the already-loaded public EUI API is excluded from module-activation timing; remaining host timings are simulated client workloads, not WoW measurements. Minimal and Oribos controls retain their independently verified native dimensions. The two helper bodies were also compared with EUI head df0d3f7518ae6e83adf0152aafa5761639f2203b on December 2 and were unchanged.


## Live search / ornament guard correction

The supplied 1.51.5 readout established two independent discovery defects:

1. Search is an unprotected EditBox. Its GetRegions includes an extra unkeyed Texture with no atlas, alongside the named border and magnifier regions. SearchChrome's former whitelist rejected the whole control before S.EditBox ran.
2. The owned ornament reports frame level 100 and returns `QuestLog-frame` / `QuestLog-frame-filigree`. XML requests lowercase `questlog-...`; exact case-sensitive comparisons missed the client-returned identities.

The extra search texture's asset/purpose was not established by the readout. It is not assumed to be disposable decoration. Validate the four known direct-child native atlas fields, snapshot direct-region alpha, invoke the public EUI EditBox helper and immediately restore every unknown region's alpha. Only the verified template art enters the suppression cache. Unknown texture files, atlas, coordinates, state and future changes remain native. No pointer to that unknown region is retained by the adapter.

Recognize the two ornament atlas identities case-insensitively while retaining the field/type/direct-parent/root ownership guards. Suppress only the SPF-owned Border (BORDER layer; surrounding edges/corners/bottom art) and TopDetail (ARTWORK; top filigree). The shared QuestMapFrame / ForeverCore host and their art remain untouched. No frame level, layout or visibility changes are introduced.

Earlier fixtures created exactly the expected four search textures and returned XML atlas spelling unchanged. Consequently they could pass while neither live guard matched. Updated fixtures reflect the observed extra native region and canonical return spelling; independent pre-fix failures must reproduce both defects. Tests execute the actual pinned EUI FadeTextures/FadeRegions/EditBox functions, plus native search input functions, and inspect final region atlas/alpha states after focus, text, clear, native atlas writes, completed refreshes, reopen, theme, opacity, combat and disable/re-enable.

SPF and the reviewed native input callbacks do not reset those decorative alpha values after construction. Tests additionally simulate an external alpha reset followed by the existing explicit refresh and combat recovery; this does not assert an unobserved native writer or justify new setter/show/focus hooks. Unchanged warm interactions must make no cosmetic writes. Both exact SPF release fixtures remain mandatory.

The final performance audit is explicitly deferred pending in-game visual acceptance. This pass runs functional regressions and resource-stability assertions, without the standalone five-trial performance comparison. Hosted alpha/layer checks still cannot prove pixel-perfect live rendering.
