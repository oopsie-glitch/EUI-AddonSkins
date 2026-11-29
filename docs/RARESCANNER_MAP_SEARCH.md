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

The public EUI `S.EditBox(edit, {padInput = false})` primitive fades the owned
border textures and provides its standard matte fill and subtle border.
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
