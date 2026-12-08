"""Execute reviewed native mode/background definitions for both exact builds."""
import ctypes,json,runpy,hashlib,io,zipfile,urllib.request,statistics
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

 # Run the actual public EUI button setup and border-root constructor. The
 # PixelPerfect/client adapter below models only its documented child topology.
 eui_ref="44c74fc651717777ece607c8c044e81c7a810a80"
 engine=urllib.request.urlopen("https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+eui_ref+"/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua").read().decode()
 pixel=urllib.request.urlopen("https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+eui_ref+"/EllesmereUI_PixelPerfect.lua").read().decode()
 assert hashlib.sha256(engine.encode()).hexdigest()=="8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6"
 assert hashlib.sha256(pixel.encode()).hexdigest()=="d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e"
 assert 'bdFrame:SetFrameLevel(borderFrame:GetFrameLevel())' in pixel
 assert 'Pool.CreateFrame("Frame", nil, borderFrame, "BackdropTemplate")' in pixel
 assert 'edgeFile = texPath' in pixel
 def extract(start,stop):return engine[engine.index(start):engine.index(stop,engine.index(start))]
 setup=extract("function WSkin.CompleteSetup(", "\n-------------------------------------------------------------------------------")
 border=extract("local function ButtonBorder(btn, d)","\nfunction WSkin.ButtonBorder(btn)")
 apply=extract("local function ApplyButton(","\n-- Force a button")
 factory+="""
 ATLAS_SOURCE_BUTTON=function(api,make,shape,states)
  local WSkin={}
  local FFD=setmetatable({},{__mode='k'})
  local setupInProgress=setmetatable({},{__mode='k'})
  local function GetFFD(f)if not FFD[f]then FFD[f]={}end;return FFD[f]end
  local Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92}
  local BUTTON_BORDER={level=2}
  local CreateFrame=make
  local EUI={RegisterPxReapply=function()end}
  function WSkin.PixelSnap(f,target)f:SetAllPoints(target)end
  local function FadeRegions(f,keep)
   for _,t in ipairs({f:GetRegions()})do
    if t:GetObjectType()=='Texture' and not keep[t]then t:SetAlpha(0)end
   end
  end
  local function Register()end
  local function TrackControl()end
  local function PaintButtonBorder(f)
   local owner=f:GetParent()
   local b=make('Frame',nil,f);b:SetFrameLevel(f:GetFrameLevel());b:SetAllPoints(f);b:EnableMouse(false)
   b:SetBackdrop({edgeFile='EUI-pixels-square',edgeSize=14,insets={left=0,right=0,top=0,bottom=0}})
   b:SetBackdropBorderColor(.57,.57,.57,.25)
   for i=1,10 do local t=b:CreateTexture();t:SetDrawLayer('BORDER');t:SetTexture('EUI-pixels-square')end
   if shape=='raised-empty'then
    local get=b.GetBackdrop
    function b:GetBackdrop()
     local original=get(self);if not original then return end
     local copy={};for k,v in pairs(original)do copy[k]=v end
     if copy.bgFile==nil then copy.bgFile=''end;return copy
    end
   end
   owner.testDecoration,owner.testBackdrop=f,b
  end
 """+setup+border+apply+"""
  api.Button=WSkin.Button
 end
 """
 print("EUI_SOURCE",eui_ref,"engine_sha256",hashlib.sha256(engine.encode()).hexdigest(),"pixel_sha256",hashlib.sha256(pixel.encode()).hexdigest())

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
 if version=="13051":
  runtime=Path("EUIAddonSkins/Skins/AtlasLootContinued.lua")
  candidate=runtime.read_bytes()
  baseline=urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Skins/AtlasLootContinued.lua").read()
  try:
   runtime.write_bytes(baseline)
   try:run(factory+fixture)
   except RuntimeError as err:
    assert "opaque AtlasLoot panel" in str(err),str(err)
    print("EXPECTED_BASELINE_FAILURE",str(err))
   else:raise AssertionError("Published implementation did not fail decoration regression")
   samples={}
   for label,code in (("published",baseline),("candidate",candidate)):
    runtime.write_bytes(code)
    samples[label]=[run("ATLAS_DECOR_BENCH=true; "+factory+fixture,True) for _ in range(5)]
   for label,trials in samples.items():
    for shape in trials[0]:
     report={}
     for metric in trials[0][shape]:
      values=[trial[shape][metric] for trial in trials]
      report[metric]={"median":statistics.median(values),"min":min(values),"max":max(values)}
     print("FIVE_TRIAL_BENCH",label,shape,json.dumps(report,sort_keys=True))
  finally:runtime.write_bytes(candidate)

