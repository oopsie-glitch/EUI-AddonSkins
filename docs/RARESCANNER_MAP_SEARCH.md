# RareScanner private world-map search field

Target: RareScanner Forever 1.60.1.14. Pinned provider archive SHA-256:
`d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4`.

## Ownership and cause

`Core/Plugins/MapPlugin/SearchBar/RSSearchTemplate.xml` declares the anonymous
`WorldMapRSSearchTemplate` host and its 175 x 32 EditBox. Three directly owned
`UI-ChatInputBorder-Left/Mid/Right` textures produce the decorative field.
`RareScanner:OnInitialize` creates that host as a direct WorldMapFrame child
and anchors it to the canvas container. This is not Blizzard's shared map search.

The previous adapter never discovered this private field. No input or tooltip
positioning defect was identified. `RSSearchBoxMixin:OnMouseEnter` natively uses
`RSTooltip.Tooltip:SetOwner(self, "ANCHOR_RIGHT")`.

## Narrow correction

One successful direct-child lookup verifies the actual host OnLoad and EditBox
RefreshAll / OnEnterPressed function identities, parent relationship and safe
widget ownership. It does not recursively scan the map, traverse UIParent, or
style map frames. An existing integration discovery handles an already-created
field; one addon-owned OnInitialize post-hook handles construction after setup.
No global constructor, map, font, input or tooltip hooks are installed.

The public EUI `S.Panel(edit)` primitive fades the owned border textures and
provides the EUI theme panel fill/opacity and standard subtle border.
The native inherited font, text, cursor, focus/input scripts, field size,
anchors and tooltip remain unchanged. No placeholder exists in this template.
Other map buttons are unrelated and remain native.

After discovery, subsequent refreshes return without traversal or cosmetic writes.
The existing enabled/combat gate and recovery path apply. No new timer, event,
SavedVariables field or settings toggle is introduced. The private control lives
for the session; one cached reference is bounded. Existing approved Explorer and
display-box rendering is checked byte-for-byte by the source inspector.

## Verification and limits

The regression fixture runs the pinned real RSSearchMixin file and constructor
excerpt in source CI, with mocked Blizzard frames and provider dependencies.
It checks early/late construction, combat deferral, disabled initialization,
Enter submission, native click-to-clear, Escape, tooltip owner/anchor, native
show/clear preferences, shared-map exclusion and 100 warm cycles without growth.
A baseline sensitivity run must fail on the previous adapter.
Five fresh hosted Lua trials compare 1,000 operations using identical fixtures.
These tests cannot establish pixel rendering, real WoW taint, FPS or map panning.

In-game review: open/close the map; type, press Enter, click to clear and Escape;
hover/leave the field; change RareScanner searcher visibility/clear preference;
pan/zoom; change theme/UI scale; reload; check combat recovery and Lua errors.
Confirm a restrained matte field with readable text/caret, unchanged tooltip
placement and no changes to Blizzard search, map navigation or other map controls.

## Final surface correction

The preceding head `31d017e2f7c9c6f0c8d899de1eea9b890cb489b5` used
EUI's generic EditBox primitive. Its source paints `(0.02, 0.02, 0.02, 1)`:
an opaque near-black fill across the native 175 x 32 field. This explains the
black rectangle; it is not a retained chat-border texture or a stacked native
background. No dimensions were enlarged by the adapter.

Verified EUI reference commit:
`8fafc8c03eb979e559a5dc09877183ef13eff263`.
`Skin_WorldMap` in WindowPacks uses the same generic EditBox helper for
QuestScrollFrame.SearchBox. Exact reuse of that input fill would retain the
reported defect. This narrowly approved adaptation instead uses the public
Panel primitive from the same engine, which consumes Theme.bgR/G/B/A
(currently neutral 0.08 at 0.92 opacity) and the same Theme.brdR/G/B/A border
(currently 0.2 at 1). These values are not copied into the runtime adapter.
S.Panel reads the resolved EUI theme; no independent palette is introduced.
These neutral primitive colors are presently constant across EUI accents/styles,
so no custom per-theme repaint is needed or installed. The outer map shell
continues to be owned entirely by EUI.

Only one runtime helper call changes. No additional UI objects, hooks, callbacks
or events versus the prior map-search implementation. There is one fill and the
same four border strips; both sit behind native text. No accent/focus overlay,
placeholder, font rewrite, padding, input interception or geometry correction
is added. The native template has no placeholder. Its inherited ChatFontNormal
and native cursor/focus behavior remain in charge. Existing focus/Enter/Escape,
click-to-clear, tooltip, early/late/combat/disabled and warm resource tests remain.
Regression sensitivity now rejects the preceding opaque fill specifically.
Pixel appearance, readability over changing map artwork, UI scaling, map
panning/zooming and real taint safety still require the user's live review.
