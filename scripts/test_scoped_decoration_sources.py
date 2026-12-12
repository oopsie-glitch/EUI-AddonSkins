"""Exact-source shared rendering regression and paired hosted measurements."""
import ctypes,contextlib,hashlib,json,os,re,statistics,subprocess,sys,urllib.request
from pathlib import Path
BASE="34e042ef9c61833cfeb7615f20d833eb0b8b9f6a"
VERSIONS=[{"tag":"v9.9.6","sha":"8c3d32e2745cf218dc279459994ff168f47418a8","engine_path":"EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin_WindowEngine.lua","engine_sha256":"0c60a843406bcb345c6332af117ea12e359dae89faa7b7282ffc755dcec72d61","pixel_sha256":"62f5f83f438165a4797a5e38f62bdd9eab78921fadad7b9f47ffe038c4899056"},{"tag":"v10.0","sha":"fd5a4a19b6f5035e26d51928b79b2c912f4667df","engine_path":"EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua","engine_sha256":"588b1e0c6d6a5c2780fb6107ff9fcf21786a38cb566dc3588616b76387ff4c06","pixel_sha256":"29d9f1968998bb1cade7140dc4fea3172dc57d8b54800cd158bdb8287385f533"},{"tag":"v10.0.7","sha":"626f146ddad0f2453d8b655bbef2011e95588cdc","engine_path":"EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua","engine_sha256":"8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6","pixel_sha256":"d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e"},{"tag":"v10.1.2","sha":"b9de6a68abdf6578ad628c6b698eebdf82773992","engine_path":"EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua","engine_sha256":"6341576b5c15db645b9b5b7c5620bb92284f34bbe213521c9a62b127ba475939","pixel_sha256":"763e1fbdc8375f321c3c47d258c3d959d5f0d344ee344a14ad7156078c07b772"}]
VERSIONS.append({"tag":"v10.1.3","sha":"1672b1986352477bc9f81051ebc4459a81070351","engine_path":"EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"})
def fetch(sha,path):
 with urllib.request.urlopen("https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+sha+"/"+path,timeout=40)as r:return r.read().decode()
def fn(code,name):
 m=re.search(r"^(?:local )?function "+re.escape(name)+r"\(.*?^end",code,re.M|re.S)
 assert m,name
 return m.group(0)
lua=ctypes.CDLL("liblua5.4.so.0");lua.luaL_newstate.restype=ctypes.c_void_p
for k,a in {"luaL_openlibs":[ctypes.c_void_p],"lua_close":[ctypes.c_void_p],"luaL_loadfilex":[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p],"lua_pcallk":[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p],"lua_tolstring":[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p],"lua_getglobal":[ctypes.c_void_p,ctypes.c_char_p]}.items():getattr(lua,k).argtypes=a
lua.lua_tolstring.restype=ctypes.c_char_p
def run():
 s=lua.luaL_newstate();lua.luaL_openlibs(s)
 try:
  rc=lua.luaL_loadfilex(s,b"tests/scoped_decoration_spec.lua",None)
  if not rc:rc=lua.lua_pcallk(s,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(s,-1,None).decode())
  lua.lua_getglobal(s,b"SCOPED_DECOR_RESULT")
  return json.loads(lua.lua_tolstring(s,-1,None).decode())
 finally:lua.lua_close(s)
paths=["EUIAddonSkins/Widgets.lua","EUIAddonSkins/Scoped.lua"]
baseline={p:subprocess.check_output(["git","show",BASE+":"+p])for p in paths}
candidate={p:Path(p).read_bytes()for p in paths}
@contextlib.contextmanager
def treatment(name):
 try:
  for p in paths:Path(p).write_bytes((baseline if name=="published"else candidate)[p])
  yield
 finally:
  for p in paths:Path(p).write_bytes(candidate[p])
root=Path("/tmp/eui-scoped-compat");root.mkdir(exist_ok=True)
rows=[]
for v in VERSIONS:
 e=fetch(v["sha"],v["engine_path"]);p=fetch(v["sha"],"EllesmereUI_PixelPerfect.lua")
 for k,data in (("engine_sha256",e),("pixel_sha256",p)):
  digest=hashlib.sha256(data.encode()).hexdigest()
  if k in v:assert digest==v[k],(v["tag"],k)
  v[k]=digest
 raised="local function ButtonBorder(btn, d)"in e
 if raised:
  assert 'Pool.CreateFrame("Frame", nil, borderFrame, "BackdropTemplate")'in p
  assert 'bdFrame:SetFrameLevel(borderFrame:GetFrameLevel())'in p
 parts=[fn(e,"WSkin.CompleteSetup")]
 if raised:parts.append(fn(e,"ButtonBorder"))
 parts += [fn(e,"ApplyButton"),fn(e,"WSkin.Button"),fn(e,"WSkin.Panel")]
 file=root/(v["tag"]+".lua");file.write_text("\n".join(parts)+"\n")
 os.environ.update(EUI_DECOR_ENGINE=str(file),EUI_DECOR_RAISED="1"if raised else"0")
 for bg in ("nil","empty"):
  os.environ["EUI_DECOR_BG"]=bg
  for registration in ("generic","Attune","WhatsTraining"):
   os.environ["EUI_DECOR_REGISTRATION"]=registration
   os.environ.pop("EUI_DECOR_BENCH",None)
   with treatment("published"):
    try:old=run()
    except RuntimeError as err:
     assert raised and bg=="empty"and"SCOPED_DECORATION_FILL"in str(err),str(err)
     print("EXPECTED_V170_FAILURE",v["tag"],bg,registration,str(err),flush=True)
    else:assert not(raised and bg=="empty"),"Baseline sensitivity lost"
   with treatment("candidate"):run()
   samples={}
   os.environ["EUI_DECOR_BENCH"]="1"
   # Alternate the paired order to avoid assigning all warm-worker drift to one side.
   for i in range(5):
    for name in (("published","candidate")if i%2==0 else("candidate","published")):
     with treatment(name):samples.setdefault(name,[]).append(run())
   rows.append({"version":v["tag"],"sha":v["sha"],"bgFile":bg,"registration":registration,"samples":samples})
   print("MATCHED",v["tag"],bg,registration,json.dumps(samples),flush=True)
 os.environ.pop("EUI_DECOR_BENCH",None)
os.environ.pop("EUI_DECOR_ENGINE",None);os.environ.pop("EUI_DECOR_REGISTRATION",None)
Path("scoped-rendering-benchmarks.json").write_text(json.dumps({"base":BASE,"candidate":subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip(),"versions":VERSIONS,"workloads":rows},indent=2))
for p in paths:assert Path(p).read_bytes()==candidate[p]
print("PASS all historical sources, baseline-failure sensitivity, actual scoped registrations and five paired trials",flush=True)
