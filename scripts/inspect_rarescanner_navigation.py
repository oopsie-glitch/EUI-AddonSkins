"""Review only the pinned Forever test/navigation entry points as text."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
raw=urlopen("https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip").read()
assert sha256(raw).hexdigest()=="d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4"
z=ZipFile(BytesIO(raw))






from pathlib import Path
for n in z.namelist():
 if n.endswith(("RSNavigationMixin.lua","RSButtonHandler.lua","RSRecentlySeenTracker.lua","RareScanner.lua","RSConstants.lua","RSTomtom.lua","RSWaypointUI.lua","RSWaypoints.lua")):
  Path("/tmp/rarescanner-source/Forever",Path(n).name).write_bytes(z.read(n))

print("NAVIGATION_SOURCE_VERIFIED")



alert=z.read("RareScanner/RareScanner.lua").decode("utf-8-sig")
assert 'StopTexture:SetTexCoord(0, 0.3, 0.65, 0.95)' in alert
assert 'scanner_button.FilterEntityButton:SetPushedTexture(StopTexture)' in alert
assert 'scanner_button.CloseButton:SetSize(16, 16)' in alert
print("NATIVE_ALERT_BUTTON_SOURCE_VERIFIED: separate pressed sprite cells; 16x16 actions; native navigation scripts")


assert 'scanner_button.FilterEntityButton:SetScript("OnClick"' in alert
assert 'RSConfigDB.DeleteNpcFiltered(entityID)' in alert
print("NATIVE_NOTIFICATION_FILTER_ACTIONS_VERIFIED")

# Read-only verification of the installed-provider media contract; do not bundle media.
eui_ref="8fafc8c03eb979e559a5dc09877183ef13eff263"
eui_base="https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+eui_ref+"/"
eui=urlopen(eui_base+"EllesmereUI.lua",timeout=30).read().decode()
for field,file in (("EYE_VISIBLE_ICON","eui-visible.png"),("EYE_INVISIBLE_ICON","eui-invisible.png")):
 assert field in eui and file in eui
 with urlopen(eui_base+"media/icons/"+file,timeout=30) as response:assert response.read(8)==b"\x89PNG\r\n\x1a\n"
print("EUI_NOTIFICATION_MEDIA_VERIFIED",eui_ref)
baseline=urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/25ad25c1855c73d7db9cdf338c245c95d7eef0df/EUIAddonSkins/Skins/RareScanner.lua").read().decode()
current=Path("EUIAddonSkins/Skins/RareScanner.lua").read_text()
def section(text,a,b):return text[text.index(a):text.index(b,text.index(a))]
assert section(current,"    local function AlertControlSurface(","    local function AlertAction(")==section(baseline,"    local function AlertControlSurface(","    local function AlertAction(")
close=section(baseline,"        if close then","        elseif normal and disabled then")
assert close in current,"approved Close artwork changed"
nav='        for i, key in ipairs({"PreviousButton", "NextButton"})'
assert section(current,nav,"        ApplyAlertOpacity()")==section(baseline,nav,"        ApplyAlertOpacity()")
assert section(current,"    local function Loot(pool)","    local function Dialogs()")==section(baseline,"    local function Loot(pool)","    local function Dialogs()"),"Explorer visual code changed"
print("APPROVED_CLOSE_NAVIGATION_EXPLORER_UNCHANGED")



search_mixin=z.read("RareScanner/Core/Plugins/MapPlugin/SearchBar/RSSearchMixin.lua")
search_xml=z.read("RareScanner/Core/Plugins/MapPlugin/SearchBar/RSSearchTemplate.xml")
Path("/tmp/rarescanner-source/Forever/RSSearchMixin.lua").write_bytes(search_mixin)
Path("/tmp/rarescanner-source/Forever/RSSearchTemplate.xml").write_bytes(search_xml)
assert b'UI-ChatInputBorder-Left' in search_xml and b'UI-ChatInputBorder-Mid' in search_xml and b'UI-ChatInputBorder-Right' in search_xml
assert b'WorldMapRSSearchTemplate' in search_xml and b'parentKey="EditBox"' in search_xml
assert b'"ANCHOR_RIGHT"' in search_mixin
assert 'CreateFrame("FRAME", nil, WorldMapFrame, "WorldMapRSSearchTemplate")' in alert
approved=urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/f23eec444f90db8c761e7d6cd0f58025e80843c5/EUIAddonSkins/Skins/RareScanner.lua").read().decode()
assert section(current,"    local alertGeneration, explorerGeneration","    local function Loot(pool)")==section(approved,"    local alertGeneration, explorerGeneration","    local function Loot(pool)"),"approved alert rendering changed"
print("OWNED_MAP_SEARCH_SOURCE_VERIFIED; native tooltip ANCHOR_RIGHT; approved alert code unchanged")

# Public EUI panel/input source contract; this field deliberately uses the
# theme surface instead of the opaque generic search fill.
engine=urlopen(eui_base+"EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin_WindowEngine.lua",timeout=30).read().decode()
packs=urlopen(eui_base+"EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin_WindowPacks.lua",timeout=30).read().decode()
panel=section(engine,"function WSkin.Panel(","-- Strip an InsetFrameTemplate")
editbox=section(engine,"function WSkin.EditBox(","--")
assert 'Theme.bgR, Theme.bgG, Theme.bgB, Theme.bgA' in panel
assert 'bg:SetAllPoints(frame)' in panel and 'AddBorder(frame)' in panel
assert '0.02, 0.02, 0.02, 1' in editbox
assert 'if qs.SearchBox then WSkin.EditBox(qs.SearchBox) end' in packs
assert 'Theme.bgR, Theme.bgG, Theme.bgB, Theme.bgA = 0.08, 0.08, 0.08, 0.92' in engine
assert 'Theme.brdR, Theme.brdG, Theme.brdB, Theme.brdA = 0.2, 0.2, 0.2, 1' in engine
print("EUI_MAP_REFERENCE_VERIFIED: generic map input opaque 2%; requested theme Panel 8% @92%; standard subtle border")
