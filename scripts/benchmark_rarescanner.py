"""Fresh Lua states; source-shaped workloads, never WoW performance claims."""
import ctypes,os,json,statistics,subprocess
from pathlib import Path
from urllib.request import urlopen
lua=ctypes.CDLL("liblua5.4.so.0")
lua.luaL_newstate.restype=ctypes.c_void_p
lua.luaL_openlibs.argtypes=[ctypes.c_void_p]
lua.luaL_loadfilex.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p]
lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lua.lua_tolstring.restype=ctypes.c_char_p
lua.lua_close.argtypes=[ctypes.c_void_p]
def run():
 state=lua.luaL_newstate();lua.luaL_openlibs(state)
 try:
  rc=lua.luaL_loadfilex(state,os.getenv("RS_TEST", "tests/rarescanner_spec.lua").encode(),None)
  if not rc:rc=lua.lua_pcallk(state,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
 finally:lua.lua_close(state)
if os.getenv("RS_CHILD"):
 run()
else:
 original=Path("/tmp/rarescanner-original.lua")
 original.write_bytes(urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/31d017e2f7c9c6f0c8d899de1eea9b890cb489b5/EUIAddonSkins/Skins/RareScanner.lua").read())
 env=dict(os.environ,RS_CHILD="1",RARESCANNER_ADAPTER=str(original));env.pop("RS_BENCH",None)
 result=subprocess.run(["python3",__file__],env=env,capture_output=True,text=True)
 assert result.returncode!=0,"new regression did not detect original defect"
 print("ORIGINAL_REGRESSION_FAIL",result.stderr.splitlines()[-1])
 env.pop("RARESCANNER_ADAPTER");result=subprocess.run(["python3",__file__],env=env,capture_output=True,text=True)
 assert result.returncode==0,result.stderr
 print("CORRECTED_REGRESSION_PASS")
 for label,adapter in (("previous",str(original)),("candidate","EUIAddonSkins/Skins/RareScanner.lua")):
  trials={}
  for _ in range(5):
   env=dict(os.environ,RS_CHILD="1",RS_BENCH="1",RARESCANNER_ADAPTER=adapter)
   result=subprocess.run(["python3",__file__],env=env,capture_output=True,text=True)
   assert result.returncode==0,result.stderr
   for line in result.stdout.splitlines():
    if line.startswith("RS_INVENTORY "):print("INVENTORY",label,line)
    if not line.startswith("RS_BENCH "):continue
    _,workload,*values=line.split();entry={k:float(v) for k,v in (s.split("=") for s in values)}
    trials.setdefault(workload,[]).append(entry)
  for workload,values in trials.items():
   print("HOSTED_MEDIAN",label,workload,json.dumps({key:statistics.median(v[key] for v in values) for key in values[0]}))
