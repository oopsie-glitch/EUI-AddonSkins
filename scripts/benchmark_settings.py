"""Five paired hosted fallback-UI trials; these are mock UI timings, not WoW."""
from pathlib import Path
import ctypes
import os
import re
import statistics
import subprocess
import sys
if len(sys.argv)>1 and sys.argv[1]=="--child":
    os.chdir(sys.argv[2])
    lua=ctypes.CDLL("liblua5.4.so.0")
    lua.luaL_newstate.restype=ctypes.c_void_p
    lua.luaL_openlibs.argtypes=[ctypes.c_void_p]
    lua.luaL_loadfilex.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p]
    lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
    lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p]
    lua.lua_tolstring.restype=ctypes.c_char_p
    lua.lua_close.argtypes=[ctypes.c_void_p]
    state=lua.luaL_newstate()
    try:
        lua.luaL_openlibs(state)
        rc=lua.luaL_loadfilex(state,b"tests/settings_ui_spec.lua",None)
        if not rc: rc=lua.lua_pcallk(state,0,0,0,0,None)
        if rc: raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
    finally: lua.lua_close(state)
else:
    here=Path.cwd()
    trials={"v1.6.9":{}, "candidate":{}}
    for _ in range(5):
        for label,root in (("v1.6.9",here/".baseline"),("candidate",here)):
            output=subprocess.check_output([sys.executable,str(Path(__file__).resolve()),"--child",str(root)],text=True)
            for line in output.splitlines():
                if not line.startswith("BENCH "): continue
                key=line.split(":")[0]
                value=re.search(r"cycles ([0-9.]+) ms",line)
                if value: trials[label].setdefault(key,[]).append(float(value[1]))
    for key in trials["v1.6.9"]:
        a=statistics.median(trials["v1.6.9"][key])
        b=statistics.median(trials["candidate"][key])
        print(f"{key}: 200 cycles, paired five-trial median {a:.3f} -> {b:.3f} ms ({(b/a-1)*100:+.1f}%)")
    print("Both snapshots execute identical fallback navigation/reopen workloads; native EUI widget rendering is not benchmarked by these fixtures.")
