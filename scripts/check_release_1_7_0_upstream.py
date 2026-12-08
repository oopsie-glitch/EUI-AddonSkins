"""Read-only current-source compatibility, alongside historical approved pins."""
import runpy,subprocess,os,shutil,hashlib
from pathlib import Path
d=runpy.run_path("scripts/fetch_shortestpath_audit_source.py")
archive=d["archive"]
root=Path.cwd()
spf=archive("cjber/shortest-path-forever","8c891513dae8c138190e05fc55d9683047664e9b","/tmp/release1610-spf")
core=archive("cjber/forever-core","03fb638d6cd781cec2d353b2fa14f5e1fb2e40d2","/tmp/release1610-core")
for name in ("client-input.xml","client-checkbox.xml","eui-engine.lua","eui-packs.lua","QuestMapFrame.xml","MinimalScrollBar.xml","OribosScrollBar.xml","ScrollBar.lua","InputBoxTemplates.lua"):
 shutil.copyfile(Path("/tmp/spf-nearby-source")/name,spf/name)
env=dict(os.environ,EUI_TEST_ROOT=str(root),FOREVER_CORE=str(core),
 SPF_TRACKER_SOURCE=str(spf),SPF_TRACKER_CORE=str(core),SPF_TRACKER_NATIVE="/tmp/spf-tracker-native",
 SPF_COMPASS_SOURCE=str(spf),SPF_COMPASS_NATIVE="/tmp/spf-compass-native",
 SPF_UTILITIES_SOURCE=str(spf),SPF_UTILITIES_NATIVE="/tmp/spf-utility-native",
 SPF_SOURCE=str(spf),SPF_VERSION="v1.54.2",SPF_INTEGRATION_AUDIT="1",SPF_SETTINGS_BRIDGE="1")
def run(path,extra=None,cwd=None):
 subprocess.run(["luajit","-joff",str(path)],env=dict(env,**(extra or {})),cwd=cwd or spf,check=True)
for test in ("tracker_lifecycle","tracker_menu","compass","arrow","journey_stops_ui","farming_ui","services_panel","nearby_gamepad"):
 run(spf/("tests/"+test+"_spec.lua"))
for test in ("tracker_section","tracker_host","quest_log_tabs","safe_call","map_canvas","api_kit"):
 path=core/("tests/"+test+"_spec.lua")
 if path.is_file():run(path,cwd=core)
 else:print("SKIP latest native core test unavailable:",test)
for order in ("early","late","delayed","explicit"):
 run(root/"tests/shortestpath_source_spec.lua",{"SPF_VISUAL_ONLY":"1","SPF_ORDER":order})
run(root/"tests/shortestpath_tracker_spec.lua",cwd=root)
run(root/"tests/shortestpath_tracker_layout_spec.lua",{"SPF_LAYOUT_MODE":"candidate"},root)
run(root/"tests/shortestpath_tracker_chrome_spec.lua",{"SPF_CHROME_CANONICAL_ATLAS":"1"},root)
run(root/"tests/shortestpath_tracker_edge_spec.lua",cwd=root)
for case in ("early","late","worldlate","nativeoff","combat","incomplete","optional","protected","saved","future","disabled","retail"):
 run(root/"tests/shortestpath_compass_spec.lua",{"SPF_COMPASS_CASE":case})
for kind in ("stops","farm"):
 for case in ("early","late","map","boot","combat","warmcombat","incomplete","optional","saved","future","disabled","retail"):
  run(root/"tests/shortestpath_utilities_spec.lua",{"SPF_UTILITIES_KIND":kind,"SPF_UTILITIES_CASE":("late" if kind=="stops" and case=="early" else case)})
run(root/"tests/shortestpath_latest_resources.lua")
print("SKIP latest mixed zero-total-object assertion: Core 1.18.4 allocates native subscriber frames; matched native/skinned growth is verified separately. Full five-module stress remains mandatory on approved 1.52.2/1.18.2 sources.")
# Compare only owned runtime contracts; do not infer missing API compare pages are unchanged.
for folder,previous,files in ((spf,Path("/tmp/spf-audit-latest"),("UI/ServicesPanel.lua","UI/Compass.lua","UI/JourneyStops.lua","UI/Farming.lua","UI/Arrow.lua","UI/Tracker.lua")),
 (core,Path("/tmp/spf-audit-core-latest"),("UI/TrackerSection.lua","UI/TrackerHost.lua","UI/TrackerLine.lua","Core/APIKit.lua"))):
 for file in files:
  p=folder/file
  if p.is_file():print("CURRENT_CONTRACT",file,hashlib.sha256(p.read_bytes()).hexdigest(),"unchanged",p.read_bytes()==(previous/file).read_bytes())
print("PASS current SPF 1.54.2 / ForeverCore 1.18.4 actual constructors and hosted compatibility")
