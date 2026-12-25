"""Actual lib-st row construction/update and EUI button-fill regression; never publishes."""
import base64,contextlib,ctypes,hashlib,json,os,re,subprocess,urllib.request,urllib.error,urllib.parse
from pathlib import Path
BASE="8096d5dfbd939ee2266e4a630ce40bea0bf578d4"
GARGUL=[("v8.1.7","f1f1b84ff1465efff820f3b09cc852d3533e335d"),("v8.1.9","e337b7f56349a7fbb14295ad6b658a0a5e3ebed5")]
EUI=[("v10.1.3","1672b1986352477bc9f81051ebc4459a81070351"),("v10.2.3","c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a")]
def fetch(repo,ref,path):
 url=f"https://raw.githubusercontent.com/{repo}/{ref}/{path}"
 headers={"User-Agent":"EUI-AddonSkins-Gargul-source-regression"}
 try:
  with urllib.request.urlopen(urllib.request.Request(url,headers=headers),timeout=45)as r:return r.read()
 except urllib.error.HTTPError as err:
  if err.code not in(429,500,502,503,504):raise
  # The raw CDN can cache a 503. Read the same immutable commit through the
  # official contents API instead, and verify its Git blob digest.
  api=f"https://api.github.com/repos/{repo}/contents/{urllib.parse.quote(path,safe='/')}?ref={ref}"
  with urllib.request.urlopen(urllib.request.Request(api,headers=headers),timeout=45)as r:entry=json.load(r)
  assert entry["encoding"]=="base64"and entry["type"]=="file"
  data=base64.b64decode(entry["content"])
  assert hashlib.sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()==entry["sha"]
  print("SOURCE_CDN_FALLBACK",repo,ref,path,flush=True)
  return data
def local_fn(s,name):
 m=re.search(r"^\tlocal function "+re.escape(name)+r"\s*\(.*?^\tend",s,re.M|re.S)
 assert m,name
 return m.group(0)
def eui_fn(s):
 m=re.search(r"^local function ApplyButton\(.*?^end",s,re.M|re.S)
 assert m
 return m.group(0)
lua=ctypes.CDLL("liblua5.4.so.0");lua.luaL_newstate.restype=ctypes.c_void_p
for k,a in {"luaL_openlibs":[ctypes.c_void_p],"lua_close":[ctypes.c_void_p],"luaL_loadfilex":[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p],"lua_pcallk":[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p],"lua_tolstring":[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p],"lua_getglobal":[ctypes.c_void_p,ctypes.c_char_p]}.items():getattr(lua,k).argtypes=a
lua.lua_tolstring.restype=ctypes.c_char_p
def run():
 state=lua.luaL_newstate();lua.luaL_openlibs(state)
 try:
  rc=lua.luaL_loadfilex(state,b"tests/gargul_contrast_spec.lua",None)
  if not rc:rc=lua.lua_pcallk(state,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
  lua.lua_getglobal(state,b"GARGUL_CONTRAST_RESULT")
  # The test serializes only its numeric resource/benchmark results.
  raw=lua.lua_tolstring(state,-1,None)
  return json.loads(raw.decode())
 finally:lua.lua_close(state)
path=Path("EUIAddonSkins/Skins/Gargul.lua");candidate=path.read_bytes()
baseline=subprocess.check_output(["git","show",BASE+":"+str(path)])
@contextlib.contextmanager
def treatment(name):
 try:
  path.write_bytes(baseline if name=="published"else candidate)
  yield
 finally:path.write_bytes(candidate)
root=Path("/tmp/gargul-contrast");root.mkdir(exist_ok=True)
pins=[];rows=[]
for tag,sha in GARGUL:
 core=fetch("papa-smurf/Gargul",sha,"Libs/lib-st/Core.lua").decode()
 ml=fetch("papa-smurf/Gargul",sha,"Classes/MasterLooterUI.lua").decode()
 roll=fetch("papa-smurf/Gargul",sha,"Classes/RollOff.lua").decode()
 assert 'col.text = row:CreateFontString' in core
 assert roll.count("color = GL:classRGBAColor(Entry.class)")>=6
 assert 'ScrollingTable:CreateST(Columns, 8, 15, nil, parent)'in ml
 assert 'Table.Players'in ml
 native="\n".join(["local lrpadding=2",local_fn(core,"SetDisplayRows"),local_fn(core,"DoCellUpdate"),'return {SetDisplayRows=SetDisplayRows,DoCellUpdate=DoCellUpdate}'])
 file=root/(tag+".lua");file.write_text(native);os.environ["GARGUL_CONTRAST_NATIVE"]=str(file)
 for p,data in [("Libs/lib-st/Core.lua",core),("Classes/MasterLooterUI.lua",ml),("Classes/RollOff.lua",roll)]:
  pins.append({"repo":"papa-smurf/Gargul","tag":tag,"sha":sha,"path":p,"sha256":hashlib.sha256(data.encode()).hexdigest()})
 for etag,eref in EUI:
  p="EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"
  engine=fetch("EllesmereGaming/EllesmereUI",eref,p).decode()
  assert 'fill:SetAllPoints(btn)'in eui_fn(engine)
  code="return function(Theme,FadeRegions,ButtonBorder,Register,TrackControl)\n"+eui_fn(engine)+"\nreturn ApplyButton\nend\n"
  ef=root/(etag+"-button.lua");ef.write_text(code);os.environ["GARGUL_CONTRAST_EUI"]=str(ef)
  pins.append({"repo":"EllesmereGaming/EllesmereUI","tag":etag,"sha":eref,"path":p,"sha256":hashlib.sha256(engine.encode()).hexdigest()})
  with treatment("published"):
   try:run()
   except RuntimeError as err:
    assert "GARGUL_ROW_TEXT_OCCLUDED"in str(err),str(err)
    print("EXPECTED_BASELINE_FAILURE",tag,etag,str(err),flush=True)
   else:raise AssertionError("baseline failed to reproduce covering fill")
  with treatment("candidate"):run()
  row={"gargul":tag,"eui":etag,"samples":{}}
  os.environ["GARGUL_CONTRAST_BENCH"]="1"
  for i in range(5):
   for name in (("published","candidate")if i%2==0 else("candidate","published")):
    with treatment(name):row["samples"].setdefault(name,[]).append(run())
  os.environ.pop("GARGUL_CONTRAST_BENCH",None)
  rows.append(row);print("MATCHED",json.dumps(row),flush=True)
assert path.read_bytes()==candidate
Path("gargul-contrast-results.json").write_text(json.dumps({"base":BASE,"candidate":subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip(),"pins":pins,"workloads":rows},indent=2))
print("PASS source-backed Gargul/EUI matrix, baseline failure, native colours/actions and matched resources",flush=True)
