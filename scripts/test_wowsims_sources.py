"""Fetch pinned external sources and exercise real AceGUI + exporter lifecycle.
No third-party source is included in the installation package.
"""
import ctypes, hashlib, io, json, os, re, statistics, subprocess, sys, tempfile, urllib.request, zipfile
from pathlib import Path
PINS={
 "release":("wowsims/exporter","0aa190f3cadfa58b2ff7ae04c72cf86c159ea98e"),
 "current":("wowsims/exporter","b27481ce3a3e1108803af1d9cf5cbfc8c441f7d8"),
 "ace":("WoWUIDev/Ace3","10daff5768c546e95b19fbfad8e966ce02fd96b2"),
 "eui":("EllesmereGaming/EllesmereUI","c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a")}
def archive(repo,sha,dest):
 url=f"https://codeload.github.com/{repo}/zip/{sha}"
 data=urllib.request.urlopen(url,timeout=120).read()
 with zipfile.ZipFile(io.BytesIO(data)) as z:
  prefix=z.namelist()[0].split("/")[0]+"/"
  for n in z.namelist():
   if n.endswith("/"):continue
   p=dest/n.removeprefix(prefix);p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(z.read(n))
 return {"repository":repo,"commit":sha,"archive_sha256":hashlib.sha256(data).hexdigest()}
if len(sys.argv)>1 and sys.argv[1]=="--lua":
 lua=ctypes.CDLL("liblua5.4.so.0")
 lua.luaL_newstate.restype=ctypes.c_void_p
 lua.luaL_openlibs.argtypes=[ctypes.c_void_p]
 lua.luaL_loadfilex.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p]
 lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
 lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lua.lua_tolstring.restype=ctypes.c_char_p
 state=lua.luaL_newstate();lua.luaL_openlibs(state)
 rc=lua.luaL_loadfilex(state,b"tests/wowsims_source_spec.lua",None)
 if not rc:rc=lua.lua_pcallk(state,0,0,0,0,None)
 if rc:raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
 sys.exit(0)
with tempfile.TemporaryDirectory(prefix="wowsims-skin-") as work:
 root=Path(work);evidence={}
 for key,(repo,sha) in PINS.items():
  evidence[key]=archive(repo,sha,root/key)
 engine=(root/"eui/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua").read_text()
 primitives=""
 for start,end in [("function WSkin.Panel(","function WSkin.Inset("),("function WSkin.EditBox(","function WSkin.Checkbox("),("function WSkin.Checkbox(","function WSkin.Dropdown(")]:
  primitives+=engine[engine.index(start):engine.index(end)]+"\n"
 assert "SetFont" not in primitives
 primitives+=engine[engine.index("local PROTECT_KEYS ="):engine.index("WSkin.Restrip = Restrip")+len("WSkin.Restrip = Restrip")]+"\n"
 # Keep the approved adapter as a separate matched benchmark/control.
 approved=root/"approved.lua"
 approved.write_bytes(urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/0b61b972eb414c73441ef23567caad0f40bc721a/EUIAddonSkins/Skins/WowSimsExporter.lua",timeout=60).read())
 eui_main=(root/"eui/EllesmereUI.lua").read_text()
 assert 'EllesmereUI.RESIZE_ICON' in eui_main and 'icons\\\\eui-resize-5.png' in eui_main
 results={}
 for revision in ["release","current"]:
  src=root/revision
  (src/"public-primitives.lua").write_text(primitives)
  talents=(src/"Flavors/Forever/Talents.lua").read_text()
  block=talents[talents.index("-- BEGIN GENERATED TALENTS"):talents.index("-- END GENERATED TALENTS")]
  trees={}
  for cls,body in re.findall(r"^    ([A-Z]+) = \{\n((?:        \{[^\n]*\n)+)",block,re.M):
   ids=re.findall(r"^        \{ (\d+)",body,re.M);assert len(ids)==3
   trees[cls]=ids
  assert trees
  (src/"first-talents.lua").write_text("FOREVER_FIRST_TALENTS={"+",".join(k+"={"+",".join(v)+"}"for k,v in trees.items())+"}")
  files=[]
  for line in (src/"WowSimsExporter.toc").read_text().splitlines():
   line=line.strip()
   if not line or line.startswith("#")or line.endswith(".xml"):continue
   match=re.search(r"\[AllowLoadGameType ([^\]]+)\]",line)
   if match and "camelot"not in match[1]:continue
   files.append(re.sub(r"\s*\[.*$","",line).replace("\\","/"))
  (src/"forever-files.txt").write_text("\n".join(files)+"\n")
  results[revision]={}
  for case,marker in [("tabs","tab surface still has an outer border"),("grip","native grip asset still visible"),("character","character launcher still native")]:
   for candidate in [False,True]:
    env=dict(os.environ,WSE_SOURCE_DIR=str(src),ACE_SOURCE_DIR=str(root/"ace"),WSE_MOCK_DIR=str(root/"current"),WSE_SKIN="1",WSE_MODE="skin",WSE_VISUAL_CASE=case,WSE_LATE="1")
    if not candidate:env["WSE_ADAPTER_PATH"]=str(approved)
    check=subprocess.run([sys.executable,__file__,"--lua"],env=env,text=True,capture_output=True)
    if candidate:
     if check.returncode:print(check.stdout);print(check.stderr);raise RuntimeError(f"{revision}/{case} candidate failed")
    else:
     assert check.returncode and marker in check.stderr,(case,check.stdout,check.stderr)
    print("VISUAL",revision,case,"candidate PASS" if candidate else "approved negative reproduced")
  for mode in ["native","approved","skin"]:
   trials=[]
   for trial in range(5):
    env=dict(os.environ,WSE_SOURCE_DIR=str(src),ACE_SOURCE_DIR=str(root/"ace"),WSE_MOCK_DIR=str(root/"current"),WSE_SKIN="0"if mode=="native"else"1",WSE_MODE=mode,WSE_ITERATIONS="1000",WSE_LATE="1"if trial==0 else"0",WSE_EARLY_INIT="1"if trial==1 else"0")
    if mode=="approved":env["WSE_ADAPTER_PATH"]=str(approved)
    run=subprocess.run([sys.executable,__file__,"--lua"],env=env,text=True,capture_output=True)
    if run.returncode:print(run.stdout);print(run.stderr);raise RuntimeError(f"{revision}/{mode}/{trial} failed")
    trials.append(json.loads((src/f"result-{mode}.json").read_text()))
   ms=[t["elapsed_ms"]for t in trials]
   results[revision][mode]={"trials":trials,"median_ms":statistics.median(ms),"min_ms":min(ms),"max_ms":max(ms)}
   print(revision,mode,json.dumps({"median_ms":statistics.median(ms),"range_ms":[min(ms),max(ms)],"first_open_ms":statistics.median(t["first_open_ms"]for t in trials),"resources":trials[0],"workloads":{k:{"median_ms":statistics.median(t["measures"][k]["ms"]for t in trials),"range_ms":[min(t["measures"][k]["ms"]for t in trials),max(t["measures"][k]["ms"]for t in trials)],"churn_kb":statistics.median(t["measures"][k]["churn_kb"]for t in trials)}for k in trials[0]["measures"]}}))
  assert (src/"export-native.txt").read_bytes()==(src/"export-approved.txt").read_bytes()==(src/"export-skin.txt").read_bytes(),"serialized export changed"
  a=results[revision]["native"]["median_ms"];b=results[revision]["skin"]["median_ms"]
  results[revision]["overhead_ms"]=b-a
  results[revision]["overhead_percent"]=(b/a-1)*100
  print(revision,"1000 mixed cycles",json.dumps({k:v for k,v in results[revision].items()if k.startswith("overhead")}))
 Path("wowsims-results.json").write_text(json.dumps({"sources":evidence,"results":results,"environment":"Ubuntu hosted Lua 5.4, mocked rendering and input; real AceGUI and exporter constructors; not live FPS/taint"},indent=2))
 print("PASS both pinned exporter sources; real AceGUI pooling; three-way matched trials; visual negatives reproduced; byte-identical native/approved/skin export")
