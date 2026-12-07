"""Private runner source fixtures. Pins reproduce evidence, never runtime acceptance rules."""
from pathlib import Path
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
import hashlib

def archive(repo, revision, dest):
    with urlopen(f"https://codeload.github.com/{repo}/zip/{revision}",timeout=90) as r:
        data=r.read()
    with ZipFile(BytesIO(data)) as z:
        prefix=z.namelist()[0].split("/")[0]+"/"
        for e in z.infolist():
            rel=Path(e.filename.removeprefix(prefix))
            assert not rel.is_absolute() and ".." not in rel.parts
            if e.is_dir() or str(rel)==".": continue
            p=Path(dest)/rel;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(z.read(e))
    print("Source archive",repo,revision,"SHA256",hashlib.sha256(data).hexdigest())
    return Path(dest)

SPF={
 "154":"e21632b6b49b11a9af7219be7c782bf7142ba6ff",
 "155":"776994e32e6f4b6a675af5eff6562ff627e45325",
 "157":"4bd043e3c126b6eada4a315dfb64f62d64e3ea2d",
 "1520":"f36fc142058217321748b85bc080b9ec02e7ee25"}
CORE={
 "178":"9b00dd312003bd2cef967599e9f04bb7651a26af",
 "179":"1e8bf0634a2fc2b0eaae811688090b45372175d4",
 "180":"4333f0b1edfbca83463f7c7c4494f1199845a61d",
 "181":"c2eccb31142f6c3ebee44626ca7f2cbd36c9e2ea"}
for label,pin in SPF.items():
    p=archive("cjber/shortest-path-forever",pin,f"/tmp/spf-utility-{label}")
    for file,name,completion in (
        ("JourneyStops","ShortestPathForeverJourneyStops","content:SetHeight(math.max(288, #displayed * 28))"),
        ("Farming","ShortestPathForeverFarming","list:SetHeight(listHeight)")):
        s=(p/f"UI/{file}.lua").read_text()
        assert name in s and completion in s
        assert 'window:SetScript("OnShow"' in s and 'window:SetScript("OnHide"' in s
        assert s.index(completion)>s.index('row:Show()'),"rows must finish before height completion"
        assert 'CreateFrame("Frame", nil,' in s and '"SharedButtonSmallTemplate"' in s
    settings=(p/"UI/Settings.lua").read_text()
    assert 'SlashCmdList.SHORTESTPATHFOREVER = function(message)' in settings
    assert 'if message == "stops" then' in settings and 'if message == "farm" then' in settings
    print("Verified utility constructors, append-only row pools and public slash completion",label)
for label,pin in CORE.items():
    archive("cjber/forever-core",pin,f"/tmp/spf-utility-core-{label}")
native=Path("/tmp/spf-utility-native");native.mkdir(exist_ok=True)
pins={
 "ThreeSlice.lua":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Shared/Button/ThreeSliceButtonTemplate.lua"),
 "ThreeSlice.xml":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Shared/Button/ThreeSliceButtonTemplate.xml"),
 "PortraitFrame.lua":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/PortraitFrame.lua"),
 "Portrait.xml":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Mainline/SharedUIPanelTemplates.xml"),
 "Checks.xml":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Shared/Button/CheckButtonTemplates.xml"),
 "Deprecated.xml":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_FrameXML/DeprecatedTemplates.xml"),
 "Scroll.xml":("Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Shared/Scroll/MinimalScrollBar.xml"),
 "WindowEngine.lua":("EllesmereGaming/EllesmereUI","b7f9bd6ec2a8537cb8a687851f3dcd53f00668aa","EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua")}
for name,(repo,pin,file) in pins.items():
    with urlopen(f"https://raw.githubusercontent.com/{repo}/{pin}/{file}",timeout=40) as r: data=r.read()
    (native/name).write_bytes(data)
    print("Pinned native/EUI fixture",name,hashlib.sha256(data).hexdigest())
assert "SetAlpha" not in (native/"ThreeSlice.lua").read_text()
assert 'normalTexture' in (native/"Scroll.xml").read_text()
assert 'size, offsetX, offsetY' in (native/"PortraitFrame.lua").read_text()
for name in ("ShortestPathForever","ShortestPathForeverTracker","ShortestPathForeverCompass"):
    file=f"EUIAddonSkins/Skins/{name}.lua"
    with urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/d8bae0a157ab034e53cf9d7b360d16815e22d8da/"+file,timeout=40) as r: expected=r.read()
    assert Path(file).read_bytes()==expected,"approved runtime changed: "+name
    print("Approved module byte-identical",name,hashlib.sha256(expected).hexdigest())

# Prior passing visual candidate for a controlled callback-redundancy comparison.
with urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/d59a5d834467d9f07067c30bf1675d68c951a14b/EUIAddonSkins/Skins/ShortestPathForeverUtilities.lua",timeout=40) as r:
    Path("/tmp/spf-utility-before.lua").write_bytes(r.read())
