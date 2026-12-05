"""Execute reviewed native mode/background definitions for both exact builds."""
import ctypes,json,runpy,hashlib,io,zipfile,urllib.request
from pathlib import Path
runpy.run_path("scripts/inspect_atlasloot_13051.py")
for version in ("13014","13051"):
 folder=Path("/tmp/atlas-source-"+version)
 def source(path):return (folder/path).read_text()
 nav=source("AtlasLootContinued/GUI/Nav.lua")
 gui=source("AtlasLootContinued/GUI/GUI.lua")
 fav=source("AtlasLootContinued_Favourites/Favourites_Nav.lua")
 assert 'GUI.NavStyle = FN' in fav and 'FN.applied = true' in fav and 'self.applied = false' in fav
 assert 'Nav.active = true' in nav and 'self.active = false' in nav
 assert 'if (db.style or "nav") == "nav" and GUI.Nav then' in gui
 assert 'GUI.Nav:Apply(frame)' in gui
 print("PASS: exact selected build main navigation/fallback and independent Favourites runtime contracts")
 def part(start, stop):
     return nav[nav.index(start):nav.index(stop,nav.index(start))]
 parts=[
     part("function Nav:Revert()", "function Nav.GetStyle()"),
     part("function Nav.GetStyle()", "function Nav.SetStyle("),
     part("function Nav.SetStyle(", "function Nav.GetTheme()"),
     part("function Nav.GetLook()", "local function LookName("),
     part("function Nav.SetLook(", "function Nav.GetDungeonSort()"),
 ]
 for name in ("ATLASLOOT_RELOAD_STYLE","ATLASLOOT_RELOAD_THEME"):
     start=nav.index('_G.StaticPopupDialogs["'+name+'"] = {')
     end=nav.index("\n\t}",start)+len("\n\t}")
     parts.append(nav[start:end])
 factory="""
 ATLAS_SOURCE_LIFECYCLE = function(AtlasLoot, GUI, Nav, db)
     local realG = _G
     local _G = setmetatable({StaticPopupDialogs={}, StaticPopup_Show=function()end,
         ReloadUI=function() Nav.testReloaded=true end}, {__index=realG})
     local Theme={LEGACY='legacy', themes={foreverbronze={},atlasnav={}},
         GetKey=function() return db.theme end, SetKey=function(key) db.theme=key;return true end}
     local DB=function()return db end
     local AL=setmetatable({}, {__index=function(_,key)return key end})
     local ShowBottomBar, ShowLegacyInfo, RestorePoints, UnskinItemButton =
         function()end,function()end,function()end,function()end
 """
 factory+="\n".join(parts)+"""
     Nav.TestCancelReload=function()
         for _,dialog in pairs(_G.StaticPopupDialogs) do assert(dialog.OnCancel==nil) end
     end
 end
 """
 # Exercise the actual native solid/image repaint against the cosmetic adapter.
 paint=gui[gui.index("function GUI.RefreshContentBackGround()"):gui.index("function GUI.RefreshMainFrame()")]
 factory+="\nATLAS_SOURCE_SURFACE = function(GUI,db)\n"+paint+"\nend\n"
 lua=ctypes.CDLL("liblua5.4.so.0")
 lua.luaL_newstate.restype=ctypes.c_void_p
 lua.luaL_openlibs.argtypes=[ctypes.c_void_p]
 lua.luaL_loadbufferx.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_size_t,ctypes.c_char_p,ctypes.c_char_p]
 lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
 lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p]
 lua.lua_tolstring.restype=ctypes.c_char_p
 lua.lua_getglobal.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
 lua.lua_close.argtypes=[ctypes.c_void_p]
 def run(code,result=False):
     state=lua.luaL_newstate();lua.luaL_openlibs(state)
     try:
         data=code.encode()
         rc=lua.luaL_loadbufferx(state,data,len(data),b"@tests/legacy_controls_spec.lua",None)
         if not rc: rc=lua.lua_pcallk(state,0,0,0,0,None)
         if rc: raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
         if result:
             lua.lua_getglobal(state,b"ATLAS_BENCH")
             return json.loads(lua.lua_tolstring(state,-1,None).decode())
     finally: lua.lua_close(state)
 fixture=Path("tests/legacy_controls_spec.lua").read_text()
 run(factory+fixture)
 print("PASS: actual selected build GetStyle/SetStyle/GetLook/SetLook/Revert and reload dialogs in adapter fixture")
 
 print("SOURCE_LIFECYCLE_PASS",version)
