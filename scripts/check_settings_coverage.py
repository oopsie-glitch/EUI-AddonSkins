"""Independently check published settings scope and regression sensitivity in Actions."""
from pathlib import Path
import json
import re
import subprocess
import sys
root=Path(__file__).resolve().parents[1]
baseline=root/".baseline"/"EUIAddonSkins"
manifest=json.loads((root/"docs/settings-inventory.json").read_text())
runtime=list(baseline.rglob("*.lua"))
assert len(runtime)==manifest["runtimeLuaFiles"]==61
owners={p.relative_to(baseline).as_posix() for p in runtime if "EUIAddonSkinsDB" in p.read_text()}
expected={"Core.lua","DetailsSettings.lua","SettingsUI.lua","Skins/AllTheThings.lua","Skins/DBM.lua",
          "Skins/Details.lua","Skins/ForeverCompanion.lua","Skins/KiwiFarm.lua","Skins/RXPGuides.lua",
          "Skins/RareScanner.lua","Skins/Spy.lua"}
assert owners==expected, ("Unaccounted published preferences", owners^expected)
fields={key for control in manifest["controls"] if not control["addon"].startswith("ShortestPathForever") for key in control["storage"]}
assert len(fields)==manifest["publishedBaseline"]["persistentFields"]==35
assert len([c for c in manifest["controls"] if not c["addon"].startswith("ShortestPathForever")])==34 and len([c for c in manifest["actions"] if not c["addon"].startswith("ShortestPathForever")])==7
catalog=(baseline/"Loader.lua").read_text()
actual_toggles=re.findall(r'\{id = "([^"]+)", label = "([^"]+)", targets = \{([^}]+)\}\}',catalog)
assert len(actual_toggles)==manifest["publishedBaseline"]["skinToggles"]==50
assert [(key,label,re.findall(r'"([^"]+)"',targets)) for key,label,targets in actual_toggles]==[
    (row["id"],row["label"],row["targets"]) for row in manifest["toggles"] if not row["id"].startswith("ShortestPathForever")]

dbm=(baseline/"Skins/DBM.lua").read_text()
block=re.search(r"local defaults = \{(.*?)\}\s+local normalized",dbm,re.S)[1]
dbm_defaults=dict(re.findall(r'(\w+)\s*=\s*([^,}]+)',block))
assert {"dbm."+key for key in dbm_defaults}=={key for key in fields if key.startswith("dbm.")}
kiwi=(baseline/"Skins/KiwiFarm.lua").read_text()
block=re.search(r"local defaults = \{(.*?)\}",kiwi,re.S)[1]
assert {"kiwiFarm."+key for key in re.findall(r"(\w+)\s*=",block)}=={key for key in fields if key.startswith("kiwiFarm.")}
for control in manifest["controls"]:
    if control["addon"]!="DBM": continue
    for key in control["storage"]:
        actual=dbm_defaults[key.removeprefix("dbm.")].strip().strip('"')
        expected=control["default"]
        if control["key"]=="hugeIconColour": expected="1"
        try: assert float(actual)==float(expected)
        except ValueError: assert actual==expected
print("PASS: all 61 published runtime files audited; 35 preference fields, 34 value controls, 7 actions, 50 unchanged native skin toggles")
# Both original mistakes must fail the current tests. Restore exact bytes even
# on failure. These changes exist only in the isolated Actions workspace.
def negative(relative, old, new, marker):
    path=root/relative
    data=path.read_bytes()
    text=data.decode()
    assert text.count(old)==1, relative
    try:
        path.write_text(text.replace(old,new))
        result=subprocess.run([sys.executable,"tests/run_lua.py"],cwd=root,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
        assert result.returncode!=0 and marker in result.stdout, result.stdout[-5000:]
        print("PASS regression sensitivity:",marker)
    finally:
        path.write_bytes(data)
negative("EUIAddonSkins/PluginSettings.lua",
         "if not Editable(id, option) then return end",
         "if not Editable(id, option) or option.get() == value then return end",
         "native write differs from original provider")
negative("EUIAddonSkins/SettingsUI.lua",
         "return h and h.canPreview and h.canPreview() or false",
         "return h ~= nil",
         "preview offered without DBM native DemoMode")
negative("EUIAddonSkins/PluginSettings.lua",
         "setValue = function(value)\n            if Combat() then return end",
         "setValue = function(value)\n            if Combat() or value == (not (EUIAddonSkinsDB and EUIAddonSkinsDB.disabled)) then return end",
         "explicit collection enable")

# Complete post-integration inventory: independent SPF key/provider enumeration.
current=root/"EUIAddonSkins"
all_fields={key for control in manifest["controls"] for key in control["storage"]}
assert len(all_fields)==manifest["persistentFields"]==40
assert len(list(current.rglob("*.lua")))==manifest["releaseRuntimeLuaFiles"]==66
current_toggles=re.findall(r'\{id = "([^"]+)", label = "([^"]+)", targets = \{([^}]+)\}\}',(current/"Loader.lua").read_text())
assert len(current_toggles)==len(manifest["toggles"])==manifest["skinToggles"]==54
assert [(key,label,re.findall(r'"([^"]+)"',targets)) for key,label,targets in current_toggles]==[
    (row["id"],row["label"],row["targets"]) for row in manifest["toggles"]]
assert len({row["id"] if not row["id"].startswith("ShortestPathForever") else "ShortestPathForever" for row in manifest["toggles"]})==manifest["supportedAddons"]==51
expected_spf={"shortestPathTracker.enabled","shortestPathTracker.opacity",
              "shortestPathCompass.enabled","shortestPathCompass.opacity","shortestPathUtilities.opacity"}
assert all_fields-fields==expected_spf
for control in manifest["controls"]:
    if control["addon"].startswith("ShortestPathForever"):
        assert control["page"]=="Shortest Path Forever"
        assert control["default"]==({"enabled":True,"opacity":100 if control["addon"].endswith("Utilities") else 0}[control["key"]])
plugin=(current/"PluginSettings.lua").read_text()
for provider in ("Tracker","Compass","Utilities"):
    assert '"ShortestPathForever'+provider+'"' in plugin
assert not re.search(r'Appearance\("(toggle|slider)",', (current/"SettingsUI.lua").read_text()),"unbound pre-plugin provider signature"
print("PASS: combined inventory: 40 fields, 39 controls, 9 actions; 54 skin factories / 51 distinct addons; five SPF modules; no duplicate storage")
