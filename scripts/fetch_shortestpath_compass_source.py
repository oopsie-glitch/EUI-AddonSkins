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


SPF = {
    "154": "e21632b6b49b11a9af7219be7c782bf7142ba6ff",
    "155": "776994e32e6f4b6a675af5eff6562ff627e45325",
    "157": "4bd043e3c126b6eada4a315dfb64f62d64e3ea2d",
    "1520": "f36fc142058217321748b85bc080b9ec02e7ee25",
}
CORE = {
    "178": "9b00dd312003bd2cef967599e9f04bb7651a26af",
    "179": "1e8bf0634a2fc2b0eaae811688090b45372175d4",
    "180": "4333f0b1edfbca83463f7c7c4494f1199845a61d",
    "181": "c2eccb31142f6c3ebee44626ca7f2cbd36c9e2ea",
}
for label,pin in SPF.items():
    p=archive("cjber/shortest-path-forever",pin,f"/tmp/spf-compass-{label}")
    compass=(p/"UI/Compass.lua").read_text()
    arrow=(p/"UI/Arrow.lua").read_text()
    api=(p/"Core/API.lua").read_text()
    assert 'CreateFrame("Frame", "ShortestPathForeverCompass", UIParent)' in compass
    assert compass.index('frame:SetScript("OnHide", OnHide)')>compass.index('frame.Time = frame:CreateFontString')
    assert "API.Subscribe = hub.Subscribe" in api
    assert 'CreateFrame("Frame", nil, UIParent)' in arrow
    assert 'local frame' in arrow and 'ns.CastButton.Apply(castPrompt' in arrow
    print("Verified named compass / anonymous arrow ownership",label,hashlib.sha256(compass.encode()).hexdigest())
for label,pin in CORE.items():
    p=archive("cjber/forever-core",pin,f"/tmp/spf-compass-core-{label}")
    assert "function APIKit.Hub(" in (p/"Core/APIKit.lua").read_text()
    assert "subscription.callback = nil" in (p/"Core/APIKit.lua").read_text()
native=Path("/tmp/spf-compass-native");native.mkdir(exist_ok=True)
with urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/b401e0332adfbf0460d319b06d8ea29279a941f1/Interface/AddOns/Blizzard_Settings_Shared/Blizzard_Settings.lua",timeout=40) as r:
    data=r.read()
(native/"Settings.lua").write_bytes(data)
assert b"function Settings.SetOnValueChangedCallback(variable, callback, owner)" in data
print("Native Settings callback facade",hashlib.sha256(data).hexdigest())
# Both approved modules must stay byte-for-byte identical, not merely pass new fixtures.
for name in ("ShortestPathForever","ShortestPathForeverTracker"):
    relative=f"EUIAddonSkins/Skins/{name}.lua"
    with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/c31e52ee815e2e5102b86d2434098e20a36d63f2/{relative}",timeout=40) as r:
        expected=r.read()
    assert Path(relative).read_bytes()==expected,relative
    print("Approved module unchanged",name,hashlib.sha256(expected).hexdigest())
