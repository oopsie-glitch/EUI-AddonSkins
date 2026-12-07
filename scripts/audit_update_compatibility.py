"""Guard the complete factory inventory; source pins belong to tests, never runtime gates."""
from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
catalog=json.loads((root/"scripts/skin_catalog.json").read_text())
runtime=list((root/"EUIAddonSkins").rglob("*.lua"))
audit=(root/"docs/UPDATE_COMPATIBILITY_AUDIT.md").read_text()
for entry in catalog:
    assert "| ["+entry[0]+".lua]" in audit,entry[0]+" missing audit inventory"
# Numeric metadata acceptance was the confirmed defect. Retain client/interface and schema checks.
for path in runtime:
    text=path.read_text()
    assert not re.search(r"""(?:version|Version)\s*(?:~=|==|[<>]=?)\s*["']v?\d+\.\d+""",text),str(path)
skin=(root/"EUIAddonSkins/Skins/ShortestPathForever.lua").read_text()
assert "GetAddOnMetadata" not in skin
assert "build >= 16000 and build < 20000" in skin
assert "candidate:GetParent() ~= _G.QuestMapFrame" in skin
assert 'if surfaces ~= 1 then Notice(); return end' in skin
assert 'if list and type(content.SetHeight) == "function"' in skin
assert 'if search then SearchChrome(search) end' in skin
assert 'local function Child(f, region, kind)' in skin
assert len(catalog)==54
print("Compatibility inventory checked:",len(catalog),"factories;",len(runtime),"runtime Lua files; no numeric addon metadata acceptance gates")
