"""Pinned upstream constructor, EUI helper and actual adapter geometry regression."""
import contextlib,ctypes,hashlib,json,os,re,statistics,subprocess,urllib.request
from pathlib import Path
BASE="34e042ef9c61833cfeb7615f20d833eb0b8b9f6a"
APPROVED="aafe8f6a06c92bb916d33c5c9262fa98d126bb7a"
BUGS=[("v12.1.10","ee0fab31460d39e22f9a2d14149cd674366fef20"),("v12.1.11","08ac7571c2415638f4c483f01f41afb37f21c577"),("v12.1.12","853ae63bbc8553828a7851b266a961c9b6186615")]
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
approved=subprocess.check_output(["git","show",APPROVED+":"+str(path)])
baseline=subprocess.check_output(["git","show",BASE+":"+str(path)])
@contextlib.contextmanager
def treatment(name):
 try:
  path.write_bytes(baseline if name=="published"else approved if name=="approved"else candidate);os.environ["BUGSACK_TREATMENT"]=name
  yield
 finally:path.write_bytes(candidate)
root=Path("/tmp/bugsack-navigation");root.mkdir(exist_ok=True)
eui_files=[];pins=[]
for tag,sha,p in EUIS:
 text=fetch("EllesmereGaming/EllesmereUI",sha,p).decode()
 pieces=[line for line in text.splitlines()if line.startswith(("local BG_ASPECT =", "local BASE_L,", "local BASE_U,"))]
 pieces.append(fn(text,"WSkin.CompleteSetup"))
 if "local function ButtonBorder("in text:pieces.append(fn(text,"ButtonBorder"))
 pieces.extend([fn(text,"ApplyButton"),fn(text,"WSkin.Button"),fn(text,"SolidTex")])
 pieces.append(re.search(r"local PAGE_ARROWS = \{.*?^\}",text,re.M|re.S).group(0))
 pieces.extend([fn(text,"WSkin.PageButton"),fn(text,"WSkin.CoverFit"),fn(text,"WSkin.Shell")])
 dest=root/(tag+".lua");dest.write_text("\n".join(pieces))
 eui_files.append((tag,dest));pins.append({"repo":"EllesmereGaming/EllesmereUI","tag":tag,"sha":sha,"path":p,"sha256":hashlib.sha256(text.encode()).hexdigest()})
rows=[]
for tag,sha in BUGS:
 data=fetch("funkydude/BugSack",sha,"sack.lua")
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
     expected="BUGSACK_TITLE_ACTION_RELOCATED"if tag=="v12.1.11"else"BUGSACK_COUNTER_OVERLAP"
     assert tag!="v12.1.10"and expected in str(err),str(err)
     print("EXPECTED_V170_FAILURE",tag,eui,client,str(err),flush=True)
    else:assert tag=="v12.1.10","negative sensitivity lost"
   for check in (("dialog",)if tag=="v12.1.10"else("button","dialog")):
    os.environ["BUGSACK_POLISH_CHECK"]=check
    with treatment("approved"):
     try:run()
     except RuntimeError as err:
      expected="BUGSACK_SEND_UNSKINNED"if check=="button"else"BUGSACK_POPUP_UNSKINNED"
      assert expected in str(err),str(err)
      print("EXPECTED_APPROVED_POLISH_FAILURE",tag,eui,client,check,str(err),flush=True)
     else:raise AssertionError("approved polish negative control lost")
   os.environ.pop("BUGSACK_POLISH_CHECK",None)
   with treatment("candidate"):fixed=run()
   row={"bug":tag,"eui":eui,"client":client,"geometry":{"native":native["BUGSACK_GEOMETRY_RESULT"],"candidate":fixed["BUGSACK_GEOMETRY_RESULT"]},"samples":{}}
   os.environ["BUGSACK_BENCH"]="1"
   # Five fresh-state trials; alternate pair order. Incorrect baseline visuals
   # are allowed ONLY for this labelled timing path, not functional evidence.
   for i in range(5):
    for name in (("native","approved","candidate")if i%2==0 else("candidate","approved","native")):
     with treatment(name):result=run()
     row["samples"].setdefault(name,[]).append(result["BUGSACK_RESULT"])
     if name=="approved":row["geometry"][name]=result["BUGSACK_GEOMETRY_RESULT"]
   rows.append(row);print("MATCHED",json.dumps(row),flush=True)
os.environ.pop("BUGSACK_BENCH",None)
for flag in ("BUGSACK_FOREIGN_FOCUS","BUGSACK_POPUP_COMBAT","BUGSACK_NO_FOCUS_API","BUGSACK_PROTECTED_POPUP","BUGSACK_SECRET_FOCUS","BUGSACK_LATE_INIT","BUGSACK_AUDIT"):
 os.environ[flag]="1"
 with treatment("candidate"):run()
 os.environ.pop(flag)
print("PASS final audit: foreign/protected/secret/missing API/late loading/combat and 5000 mixed cycles",flush=True)
Path("bugsack-navigation-results.json").write_text(json.dumps({"base":BASE,"candidate":subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip(),"pins":pins,"workloads":rows},indent=2))
assert path.read_bytes()==candidate
print("SOURCE_PINS",json.dumps(pins),flush=True)
print("PASS complete upstream BugSack constructors/actions, EUI source matrix, negative baseline and matched trials")
