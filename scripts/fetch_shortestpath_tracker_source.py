"""Pin public tracker source for hosted tests. Never print upstream source."""
from pathlib import Path
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
import hashlib

def archive(repo, revision, dest):
    with urlopen(f"https://codeload.github.com/{repo}/zip/{revision}",timeout=90) as response:
        data=response.read()
    with ZipFile(BytesIO(data)) as z:
        prefix=z.namelist()[0].split("/")[0]+"/"
        for entry in z.infolist():
            relative=Path(entry.filename.removeprefix(prefix))
            assert not relative.is_absolute() and ".." not in relative.parts
            if entry.is_dir() or str(relative)==".": continue
            p=Path(dest)/relative;p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(z.read(entry))
    print("Verified revision archive",repo,revision,hashlib.sha256(data).hexdigest())
    return Path(dest)

for label,pin in (("154","e21632b6b49b11a9af7219be7c782bf7142ba6ff"),("155","776994e32e6f4b6a675af5eff6562ff627e45325")):
    p=archive("cjber/shortest-path-forever",pin,f"/tmp/spf-tracker-{label}")
    source=(p/"UI/Tracker.lua").read_text()
    assert 'Section.Create("ShortestPathForeverObjectiveTracker"' in source
    assert 'lineTemplate = LINE_TEMPLATE' in source and 'ShortestPathForeverTrackerLineTemplate' in source
    assert 'Section.UpdateText(module, blocks)' in source
    assert 'ns.OnTravelTick(RefreshTracker)' in source
    print("Tracker owner/lifecycle/source",label,hashlib.sha256(source.encode()).hexdigest())
for label,pin in (("178","9b00dd312003bd2cef967599e9f04bb7651a26af"),("179","1e8bf0634a2fc2b0eaae811688090b45372175d4")):
    p=archive("cjber/forever-core",pin,f"/tmp/spf-tracker-core-{label}")
    source=(p/"UI/TrackerHost.lua").read_text()
    assert 'function api.Attach(module, show, contract)' in source
    assert 'module:SetContainer(host)' in source
    assert 'local scroll = CreateFrame("Frame", nil, self)' in source
    print("Core attachment/viewport source",label,hashlib.sha256(source.encode()).hexdigest())

# Exact native layout functions for geometry-sensitive tests. Test-only, never shipped.
native=Path("/tmp/spf-tracker-native");native.mkdir(parents=True,exist_ok=True)
for target,name in (("Module.lua","Blizzard_ObjectiveTrackerModule.lua"),("Block.lua","Blizzard_ObjectiveTrackerBlock.lua")):
    with urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/b401e0332adfbf0460d319b06d8ea29279a941f1/Interface/AddOns/Blizzard_ObjectiveTracker/"+name,timeout=40) as response:
        data=response.read()
    (native/target).write_bytes(data)
    print("Native layout pin b401e0332adfbf0460d319b06d8ea29279a941f1",name,hashlib.sha256(data).hexdigest())

# Cosmetic contracts: native state writes and the public EUI scrollbar helper, test-only.
for target,repo,pin,name in (
    ("Minimal.lua","Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Shared/Scroll/MinimalScrollBar.lua"),
    ("Minimal.xml","Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_SharedXML/Shared/Scroll/MinimalScrollBar.xml"),
    ("Header.xml","Gethe/wow-ui-source","b401e0332adfbf0460d319b06d8ea29279a941f1","Interface/AddOns/Blizzard_ObjectiveTracker/Blizzard_ObjectiveTrackerModule.xml"),
    ("EUI.lua","EllesmereGaming/EllesmereUI","026ded5196656833c4ab88798e39c2cb37303fab","EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"),
):
    with urlopen(f"https://raw.githubusercontent.com/{repo}/{pin}/{name}",timeout=40) as response:
        data=response.read()
    (native/target).write_bytes(data)
    print("Cosmetic contract source",target,pin,hashlib.sha256(data).hexdigest())

# EUI records the canonical mixed-case minimize atlases from its own in-game inspection.
with urlopen("https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/026ded5196656833c4ab88798e39c2cb37303fab/EllesmereUIQuestTracker/EllesmereUIQuestTracker_Skin.lua",timeout=40) as response:
    data=response.read()
assert b"UI-QuestTrackerButton-Secondary-Collapse" in data
assert b"UI-QuestTrackerButton-Secondary-Expand" in data
(native/"EUI-Tracker.lua").write_bytes(data)
print("Canonical header atlas source",hashlib.sha256(data).hexdigest())
