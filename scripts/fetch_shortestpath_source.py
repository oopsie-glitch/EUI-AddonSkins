"""Fetch only pinned public test/source files. Never print addon source or user data."""
import hashlib
from pathlib import Path
from urllib.request import urlopen
PIN = "a2300c706c89fae738bc8df55d082d620bead465"
DEST = Path("/tmp/spf-nearby-source")
for name in ("UI/ServicesPanel.lua", "UI/Art.lua", "tests/services_panel_spec.lua", "tests/services_panel_frames.lua", "ShortestPathForever.toc"):
    with urlopen(f"https://raw.githubusercontent.com/cjber/shortest-path-forever/{PIN}/{name}", timeout=40) as response:
        data = response.read()
    path = DEST / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    print(name, hashlib.sha256(data).hexdigest())
source = (DEST / "UI/ServicesPanel.lua").read_text()
assert 'content:SetHeight(LIST_TOP + top + PAD)' in source
assert source.index('row:Show()', source.index('function Refresh()')) < source.index('content:SetHeight(LIST_TOP + top + PAD)')
assert 'local TICK = 1' in source and 'local REFRESH_TICKS = 10' in source
ranking = source[source.index('local function UpdateRow'):source.index('function Queue')]
assert 'content:SetHeight' not in ranking
art = (DEST / "UI/Art.lua").read_text()
assert 'function Art.RowArt(row)' in art
assert 'common-button-list-large-hover' in art
assert '## Interface: 16001' in (DEST / "ShortestPathForever.toc").read_text()
print("Pinned ServicesPanel completed-layout and ranking-isolation source checks passed:", PIN)

core="9b00dd312003bd2cef967599e9f04bb7651a26af"
for name in ("ForeverCore.toc","UI/QuestLogTabs.lua"):
    with urlopen(f"https://raw.githubusercontent.com/cjber/forever-core/{core}/{name}",timeout=40) as response:
        data=response.read()
    path=DEST/"forever-core"/name
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(data)
    print("ForeverCore",name,hashlib.sha256(data).hexdigest())
assert '## X-Forever-Core: v1.17.8' in (DEST/"ShortestPathForever.toc").read_text()
print("Matching shared-core source verified:",core)

# UI revision used by the target's own Forever simulator (client build 1.60.1.70425).
client="b401e0332adfbf0460d319b06d8ea29279a941f1"
name="Interface/AddOns/Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.xml"
with urlopen(f"https://raw.githubusercontent.com/Gethe/wow-ui-source/{client}/{name}",timeout=40) as response:
    data=response.read()
(DEST/"client-input.xml").write_bytes(data)
import xml.etree.ElementTree as ET
xml=ET.fromstring(data)
namespace={"ui":"http://www.blizzard.com/wow/ui/"}
search=xml.find(".//ui:EditBox[@name='SearchBoxTemplate']",namespace)
visual=xml.find(".//ui:EditBox[@name='InputBoxVisualTemplate']",namespace)
assert search is not None and visual is not None
assert search.find(".//ui:Layer[@level='OVERLAY']/ui:Texture[@parentKey='searchIcon']",namespace) is not None
assert search.find(".//ui:Button[@parentKey='clearButton']/ui:Layers/ui:Layer/ui:Texture[@parentKey='Icon']",namespace) is not None
for field in ("Left","Middle","Right"):
    assert visual.find(f".//ui:Layer[@level='BACKGROUND']/ui:Texture[@parentKey='{field}']",namespace) is not None
print("Pinned native search art ownership verified:",client,hashlib.sha256(data).hexdigest())

# Confirm the exact published archive matches the reviewed UI (test pins are not runtime version gates).
from io import BytesIO
from zipfile import ZipFile
url="https://github.com/cjber/shortest-path-forever/releases/download/v1.51.4/ShortestPathForever-v1.51.4-forever.zip"
with urlopen(url,timeout=90) as response:
    archive=response.read()
digest=hashlib.sha256(archive).hexdigest()
assert digest=="dd6792a7c55b9cf53cb58107bca68fc93d482897cac921a8a6188263e9511efc",digest
with ZipFile(BytesIO(archive)) as z:
    toc=z.read("ShortestPathForever/ShortestPathForever.toc").decode()
    version=next(line.split(":",1)[1].strip() for line in toc.splitlines() if line.startswith("## Version:"))
    assert version in ("v1.51.4","1.51.4"),version
    packed=z.read("ShortestPathForever/UI/ServicesPanel.lua")
    reviewed=(DEST/"UI/ServicesPanel.lua").read_bytes()
    print("Panel packaging comparison:",len(packed),len(reviewed),"CRLF counts",packed.count(bytes((13,10))),reviewed.count(bytes((13,10))),"packaged SHA",hashlib.sha256(packed).hexdigest())
    # The official embed step wraps host files; verify that exact transformation, never
    # broadly ignore executable differences. Parse only literal packaging constants.
    import ast
    with urlopen(f"https://raw.githubusercontent.com/cjber/shortest-path-forever/{PIN}/tools/forever_tools/embed.py",timeout=40) as response:
        embed=response.read()
    constants={}
    for node in ast.parse(embed).body:
        if isinstance(node,ast.Assign) and len(node.targets)==1 and isinstance(node.targets[0],ast.Name):
            key=node.targets[0].id
            if key in ("HEADER","FOOTER"): constants[key]=ast.literal_eval(node.value)
    assert set(constants)=={"HEADER","FOOTER"}
    normalize=lambda data: data.replace(bytes((13,10)),bytes((10,)))
    assert normalize(packed)==constants["HEADER"]+normalize(reviewed)+constants["FOOTER"],"Published panel differs from exact verified embed transformation"
    print("Verified exact native deferred-chunk packaging:",hashlib.sha256(embed).hexdigest())
    # Exercise the actual published bytes, not a silently substituted source version.
    (DEST/"UI/ServicesPanel.lua").write_bytes(packed)
print("Published archive verified:",digest,"TOC version",version,"panel body matches exact deferred wrapper plus line endings; tests use published bytes")


# Verify the actual state masks, inherited button size and owning SPF constructor.
name="Interface/AddOns/Blizzard_SharedXML/Shared/Button/CheckButtonTemplates.xml"
with urlopen(f"https://raw.githubusercontent.com/Gethe/wow-ui-source/{client}/{name}",timeout=40) as response:
    data=response.read()
(DEST/"client-checkbox.xml").write_bytes(data)
xml=ET.fromstring(data)
art=xml.find(".//ui:CheckButton[@name='UICheckButtonArtTemplate']",namespace)
template=xml.find(".//ui:CheckButton[@name='UICheckButtonTemplate']",namespace)
assert template.attrib["inherits"]=="UICheckButtonArtTemplate"
assert template.find("ui:Size",namespace).attrib=={"x":"32","y":"32"}
for tag,tail in (("NormalTexture","Up"),("PushedTexture","Down"),("HighlightTexture","Highlight"),("CheckedTexture","Check"),("DisabledCheckedTexture","Check-Disabled")):
    assert art.find("ui:"+tag,namespace).attrib["file"]==r"Interface\Buttons\UI-CheckBox-"+tail
assert 'CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")' in source
assert 'row.Filter:SetChecked(shown == true)' in source
assert 'SetOnMap(row.group, button:GetChecked())' in source
print("Pinned checkbox ownership/state masks verified:",client,hashlib.sha256(data).hexdigest())
# Previous EUI candidate is fixture input for regression sensitivity and matched benchmarks.
previous="716fff65f0f74ea66c1e40a0dc7691db0a1f7c80"
with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{previous}/EUIAddonSkins/Skins/ShortestPathForever.lua",timeout=40) as response:
    data=response.read()
(DEST/"previous-eui-skin.lua").write_bytes(data)
print("Previous EUI candidate:",previous,hashlib.sha256(data).hexdigest())


# Verify EUI's actual Quest Log helpers and the two native scrollbar contracts.
eui="a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc"
for name in ("EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua",
             "EllesmereUIBlizzardSkin/Frames/Unmigrated/EllesmereUIBlizzardSkin_WindowPacks.lua"):
    with urlopen(f"https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/{eui}/{name}",timeout=40) as response:
        data=response.read()
    (DEST/("eui-engine.lua" if name.endswith("WindowEngine.lua") else "eui-packs.lua")).write_bytes(data)
    print("Pinned EUI reference:",eui,name,hashlib.sha256(data).hexdigest())
packs=(DEST/"eui-packs.lua").read_text()
assert 'if qs.SearchBox then WSkin.EditBox(qs.SearchBox) end' in packs
assert 'if qs.ScrollBar then WSkin.ScrollBar(qs.ScrollBar) end' in packs
assert 'WSkin.Font(sb.Instructions, 0.55, 0.55, 0.55)' in packs
for name in ("Interface/AddOns/Blizzard_UIPanels_Game/Mainline/QuestMapFrame.xml",
             "Interface/AddOns/Blizzard_SharedXML/Shared/Scroll/MinimalScrollBar.xml",
             "Interface/AddOns/Blizzard_SharedXML/Mainline/Scroll/OribosScrollBar.xml",
             "Interface/AddOns/Blizzard_SharedXML/Shared/Scroll/ScrollBar.lua",
             "Interface/AddOns/Blizzard_SharedXML/Shared/InputBox/InputBoxTemplates.lua"):
    with urlopen(f"https://raw.githubusercontent.com/Gethe/wow-ui-source/{client}/{name}",timeout=40) as response:
        data=response.read()
    (DEST/Path(name).name).write_bytes(data)
    print("Pinned native contract:",name,hashlib.sha256(data).hexdigest())
quest=ET.fromstring((DEST/"QuestMapFrame.xml").read_bytes())
border=quest.find(".//ui:Frame[@name='QuestLogBorderFrameTemplate']",namespace)
assert border.find(".//ui:Texture[@parentKey='Border']",namespace).attrib["atlas"]=="questlog-frame"
assert border.find(".//ui:Texture[@parentKey='TopDetail']",namespace).attrib["atlas"]=="questlog-frame-filigree"
for name in ("MinimalScrollBar.xml","OribosScrollBar.xml"):
    xml=ET.fromstring((DEST/name).read_bytes())
    for key in ("Track","Thumb","Back","Forward"):
        assert any(node.attrib.get("parentKey")==key for node in xml.iter()),(name,key)
# Keep the original checkbox regression and compare this refinement to the approved visual baseline.
(DEST/"original-checkbox-skin.lua").write_bytes((DEST/"previous-eui-skin.lua").read_bytes())
previous="eaa699d9de3bdbd7696537794d70bf5eb9d78e97"
with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{previous}/EUIAddonSkins/Skins/ShortestPathForever.lua",timeout=40) as response:
    data=response.read()
(DEST/"previous-eui-skin.lua").write_bytes(data)
print("Prior visual baseline:",previous,hashlib.sha256(data).hexdigest())

# Keep separate regression inputs: approved chrome baseline and pre-compatibility head.
(DEST/"prior-chrome-skin.lua").write_bytes((DEST/"previous-eui-skin.lua").read_bytes())
previous="f543129469663523f6a2f4be9c4e346529b44472"
with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{previous}/EUIAddonSkins/Skins/ShortestPathForever.lua",timeout=40) as response:
    data=response.read()
(DEST/"previous-eui-skin.lua").write_bytes(data)
print("Pre-compatibility benchmark baseline:",previous,hashlib.sha256(data).hexdigest())

# The actual second release, not a TOC-only simulated version change.
import shutil
PIN155="776994e32e6f4b6a675af5eff6562ff627e45325"
DEST155=Path("/tmp/spf-nearby-source-155")
shutil.copytree(DEST,DEST155,dirs_exist_ok=True)
with urlopen("https://github.com/cjber/shortest-path-forever/releases/download/v1.51.5/ShortestPathForever-v1.51.5-forever.zip",timeout=90) as response:
    archive155=response.read()
digest155=hashlib.sha256(archive155).hexdigest()
assert digest155=="5c91d6dc9cf2d2a1032c9ca051cda0364d3d41754b32615d4788ad6d800c6639",digest155
with ZipFile(BytesIO(archive155)) as z:
    toc155=z.read("ShortestPathForever/ShortestPathForever.toc").decode()
    assert "## Version: v1.51.5" in toc155 or "## Version: 1.51.5" in toc155
    assert "## X-Forever-Core: v1.17.8" in toc155
    packed155=z.read("ShortestPathForever/UI/ServicesPanel.lua")
    assert packed155==packed,"ServicesPanel release bytes changed: review contract before proceeding"
    (DEST155/"UI/ServicesPanel.lua").write_bytes(packed155)
    (DEST155/"ShortestPathForever.toc").write_text(toc155)
for name in ("UI/Art.lua","tests/services_panel_spec.lua","tests/services_panel_frames.lua"):
    with urlopen(f"https://raw.githubusercontent.com/cjber/shortest-path-forever/{PIN155}/{name}",timeout=40) as response:
        data=response.read()
    assert data==(DEST/name).read_bytes(),name+" changed; review before sharing fixtures"
    (DEST155/name).write_bytes(data)
print("Second release verified:",PIN155,digest155,"same panel bytes and core contract")

# Run upstream's own gamepad/nearby dependencies from its pinned source archive.
with urlopen(f"https://codeload.github.com/cjber/shortest-path-forever/zip/{PIN155}",timeout=90) as response:
    upstream=response.read()
UPSTREAM=Path("/tmp/spf-upstream-155")
with ZipFile(BytesIO(upstream)) as z:
    prefix=z.namelist()[0].split("/")[0]+"/"
    for entry in z.infolist():
        relative=Path(entry.filename.removeprefix(prefix))
        assert not relative.is_absolute() and ".." not in relative.parts
        if entry.is_dir() or str(relative)==".": continue
        path=UPSTREAM/relative
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(z.read(entry))
assert (UPSTREAM/"UI/ServicesPanel.lua").read_bytes()==source.encode()
print("Pinned upstream gamepad fixture archive verified by revision and panel equality:",PIN155,hashlib.sha256(upstream).hexdigest())

# The native gamepad spec uses ForeverCore's real TOC and Text implementation.
with urlopen(f"https://codeload.github.com/cjber/forever-core/zip/{core}",timeout=90) as response:
    core_archive=response.read()
CORE_SOURCE=Path("/tmp/spf-forever-core")
with ZipFile(BytesIO(core_archive)) as z:
    prefix=z.namelist()[0].split("/")[0]+"/"
    for entry in z.infolist():
        relative=Path(entry.filename.removeprefix(prefix))
        assert not relative.is_absolute() and ".." not in relative.parts
        if entry.is_dir() or str(relative)==".": continue
        path=CORE_SOURCE/relative
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(z.read(entry))
assert (CORE_SOURCE/"ForeverCore.toc").read_bytes()==(DEST/"forever-core/ForeverCore.toc").read_bytes()
print("Matching native gamepad core dependency:",core,hashlib.sha256(core_archive).hexdigest())

# Reproduce the actual in-game readout against the exact pre-fix adapter.
art_baseline="d56005bbf2b2a63586417e496bdcf7428850abee"
with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{art_baseline}/EUIAddonSkins/Skins/ShortestPathForever.lua",timeout=40) as response:
    art_data=response.read()
for destination in (DEST,DEST155):
    (destination/"art-baseline-eui-skin.lua").write_bytes(art_data)
print("Observed-art regression baseline:",art_baseline,hashlib.sha256(art_data).hexdigest())

# Immutable approved appearance baseline for final audit comparisons.
approved="c9ecf2c31e2f017e210c511f7861736af2f7aad9"
with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{approved}/EUIAddonSkins/Skins/ShortestPathForever.lua",timeout=40) as response:
    approved_data=response.read()
for destination in (DEST,DEST155):
    (destination/"art-baseline-approved.lua").write_bytes(approved_data)
print("Approved final audit baseline:",approved,hashlib.sha256(approved_data).hexdigest())

# Record the real core test names; no consumer or upstream files are changed.
for test in ("tests/quest_log_tabs_spec.lua","tests/safe_call_spec.lua","tests/map_canvas_spec.lua"):
    assert (CORE_SOURCE/test).is_file(),test
print("Matching ForeverCore registry/safe-call/map-canvas specs available")
