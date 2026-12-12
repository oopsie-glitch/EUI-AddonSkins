"""Pinned upstream constructor, EUI helper and actual adapter geometry regression."""
import contextlib,ctypes,hashlib,json,os,re,statistics,subprocess,urllib.request
from pathlib import Path
BASE="34e042ef9c61833cfeb7615f20d833eb0b8b9f6a"
BUGS=[("v12.1.10","v12.1.10"),("v12.1.11","08ac7571c2415638f4c483f01f41afb37f21c577"),("v12.1.12","853ae63bbc8553828a7851b266a961c9b6186615")]
EUIS=[("v9.9.6","8c3d32e2745cf218dc279459994ff168f47418a8","EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin_WindowEngine.lua"),
("v10.0","fd5a4a19b6f5035e26d51928b79b2c912f4667df","EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"),
("v10.1.3","1672b1986352477bc9f81051ebc4459a81070351","EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua")]
def fetch(repo,ref,path):
 with urllib.request.urlopen(f"https://raw.githubusercontent.com/{repo}/{ref}/{path}",timeout=40)as r:return r.read()
def fn(s,name):
 m=re.search(r"^(?:local )?function "+re.escape(name)+r"\(.*?^end",s,re.M|re.S)
 assert m,name
 return m.group(0)
lua=ctypes.CDLL("liblua5.4.so.0");lua.luaL_newstate.restype=ctypes.c_void_p
for k,a in {"luaL_openlibs":[ctypes.c_void_p],"lua_close":[ctypes.c_void_p],"luaL_loadfilex":[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p],"lua_pcallk":[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p],"lua_tolstring":[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p],"lua_getglobal":[ctypes.c_void_p,ctypes.c_char_p]}.items():getattr(lua,k).argtypes=a
lua.lua_tolstring.restype=ctypes.c_char_p
def run():
 s=lua.luaL_newstate();lua.luaL_openlibs(s)
 try:
  rc=lua.luaL_loadfilex(s,b"tests/bugsack_navigation_spec.lua",None)
  if not rc:rc=lua.lua_pcallk(s,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(s,-1,None).decode())
  out={}
  for k in ("BUGSACK_RESULT","BUGSACK_GEOMETRY_RESULT"):
   lua.lua_getglobal(s,k.encode());out[k]=json.loads(lua.lua_tolstring(s,-1,None).decode())
  return out
 finally:lua.lua_close(s)
path=Path("EUIAddonSkins/Skins/BugSack.lua");candidate=path.read_bytes()
baseline=subprocess.check_output(["git","show",BASE+":"+str(path)])
@contextlib.contextmanager
def treatment(name):
 try:
  path.write_bytes(baseline if name=="published"else candidate);os.environ["BUGSACK_TREATMENT"]=name
  yield
 finally:path.write_bytes(candidate)
root=Path("/tmp/bugsack-navigation");root.mkdir(exist_ok=True)
eui_files=[];pins=[]
for tag,sha,p in EUIS:
 text=fetch("EllesmereGaming/EllesmereUI",sha,p).decode()
 pieces=[fn(text,"WSkin.CompleteSetup")]
 if "local function ButtonBorder("in text:pieces.append(fn(text,"ButtonBorder"))
 pieces.extend([fn(text,"ApplyButton"),fn(text,"WSkin.Button")])
 dest=root/(tag+".lua");dest.write_text("\n".join(pieces))
 eui_files.append((tag,dest));pins.append({"repo":"EllesmereGaming/EllesmereUI","tag":tag,"sha":sha,"path":p,"sha256":hashlib.sha256(text.encode()).hexdigest()})
rows=[]
for tag,sha in BUGS:
 data=fetch("funkydude/BugSack",sha,"sack.lua")
 if sha=="v12.1.10":
  # Resolve the tag once; report the immutable commit rather than a guessed build.
  req=urllib.request.Request("https://api.github.com/repos/funkydude/BugSack/commits/v12.1.10",headers={"Accept":"application/vnd.github+json"})
  with urllib.request.urlopen(req,timeout=40)as r:sha=json.load(r)["sha"]
  assert data==fetch("funkydude/BugSack",sha,"sack.lua")
 dest=root/(tag+"-sack.lua");dest.write_bytes(data);os.environ["BUGSACK_SOURCE"]=str(dest)
 pins.append({"repo":"funkydude/BugSack","tag":tag,"sha":sha,"path":"sack.lua","sha256":hashlib.sha256(data).hexdigest()})
 for eui,eui_file in eui_files:
  os.environ["BUGSACK_EUI_SOURCE"]=str(eui_file)
  for client in ("forever","retail"):
   os.environ["BUGSACK_CLIENT"]=client;os.environ.pop("BUGSACK_BENCH",None)
   with treatment("native"):native=run()
   with treatment("published"):
    try:old=run()
    except RuntimeError as err:
     assert tag!="v12.1.10"and "BUGSACK_COUNTER_OVERLAP"in str(err),str(err)
     print("EXPECTED_V170_FAILURE",tag,eui,client,str(err),flush=True)
    else:assert tag=="v12.1.10","negative sensitivity lost"
   with treatment("candidate"):fixed=run()
   row={"bug":tag,"eui":eui,"client":client,"geometry":{"native":native["BUGSACK_GEOMETRY_RESULT"],"candidate":fixed["BUGSACK_GEOMETRY_RESULT"]},"samples":{}}
   os.environ["BUGSACK_BENCH"]="1"
   # Five fresh-state trials; alternate pair order. Incorrect baseline visuals
   # are allowed ONLY for this labelled timing path, not functional evidence.
   for i in range(5):
    for name in (("native","published","candidate")if i%2==0 else("candidate","published","native")):
     with treatment(name):result=run()
     row["samples"].setdefault(name,[]).append(result["BUGSACK_RESULT"])
     if name=="published":row["geometry"][name]=result["BUGSACK_GEOMETRY_RESULT"]
   rows.append(row);print("MATCHED",json.dumps(row),flush=True)
os.environ.pop("BUGSACK_BENCH",None)
Path("bugsack-navigation-results.json").write_text(json.dumps({"base":BASE,"candidate":subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip(),"pins":pins,"workloads":rows},indent=2))
assert path.read_bytes()==candidate
print("PASS complete upstream BugSack constructors/actions, EUI source matrix, negative baseline and matched trials")
