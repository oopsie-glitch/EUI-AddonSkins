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
