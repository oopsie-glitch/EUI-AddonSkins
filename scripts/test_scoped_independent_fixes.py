"""Preserve original baseline-failure assertions while testing the new shared stack."""
import ctypes,hashlib,json,os,subprocess,urllib.request
from pathlib import Path
BASE="34e042ef9c61833cfeb7615f20d833eb0b8b9f6a"
# A finite network timeout applies only in this test process.
original_urlopen=urllib.request.urlopen
def bounded(url,*args,**kwargs):
 if "timeout"not in kwargs:kwargs["timeout"]=40
 return original_urlopen(url,*args,**kwargs)
urllib.request.urlopen=bounded
data=json.loads(Path("scoped-rendering-benchmarks.json").read_text())
for v in data["versions"]:
 if v["tag"]=="v9.9.6":continue
 code=Path("scripts/test_atlasloot_13051.py").read_text()
 code=code.replace('eui_ref="44c74fc651717777ece607c8c044e81c7a810a80"','eui_ref="'+v["sha"]+'"')
 code=code.replace("8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6",v["engine_sha256"]).replace("d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e",v["pixel_sha256"])
 # The old adapter's negative assertion must use the old shared stack too.
 # Otherwise successful shared hardening makes that known-bad adapter safe,
 # invalidating the old script's intentionally-failing control.
 code=code.replace(" def run(code,result=False):"," def original_run(code,result=False):")
 insertion=r'''
 def run(code,result=False):
  helpers=["EUIAddonSkins/Widgets.lua","EUIAddonSkins/Scoped.lua"]
  saved={p:Path(p).read_bytes()for p in helpers}
  old=Path("EUIAddonSkins/Skins/AtlasLootContinued.lua").read_bytes()==_atlas_published_adapter
  try:
   if old:
    for p in helpers:Path(p).write_bytes(subprocess.check_output(["git","show","34e042ef9c61833cfeb7615f20d833eb0b8b9f6a:"+p]))
   return original_run(code,result)
  finally:
   for p in helpers:Path(p).write_bytes(saved[p])
'''
 assert code.count(' fixture=Path("tests/legacy_controls_spec.lua").read_text()')==1
 code=code.replace(' fixture=Path("tests/legacy_controls_spec.lua").read_text()',insertion+'\n fixture=Path("tests/legacy_controls_spec.lua").read_text()')
 scope={"__name__":"__main__","subprocess":subprocess,"_atlas_published_adapter":subprocess.check_output(["git","show","5648e521a89d4715128aaf7fa3c7427790203b5e:EUIAddonSkins/Skins/AtlasLootContinued.lua"])}
 exec(compile(code,"atlas-shared-stack-"+v["tag"],"exec"),scope)
 print("PASS AtlasLoot local boundary + shared candidate",v["tag"],flush=True)
v=data["versions"][-1]
code=Path("scripts/inspect_posty.py").read_text().replace('CURRENT_EUI_REF="2bf8113866f68e389788e45d0c4ab622a7a3b749"','CURRENT_EUI_REF="'+v["sha"]+'"')
exec(compile(code,"posty-current-source","exec"),{"__name__":"__main__"})
os.environ.update(POSTY_SOURCE="/tmp/posty-source",POSTY_EUI_LABEL_SOURCE="/tmp/posty-source/eui-state-label.lua",POSTY_EUI_BUTTON_SOURCE="/tmp/posty-source/eui-button-panel.lua")
# Run all relevant menu/settings and both-client regression entries with Posty's source installed.
subprocess.run(["python3","scripts/package.py"],check=True)
print("PASS latest Posty, native text/icon layers and full regression package",flush=True)
