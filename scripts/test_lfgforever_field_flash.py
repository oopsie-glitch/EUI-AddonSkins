"""Owned field atlas lifecycle; exact native state methods and public EUI Dropdown.
The client renderer/animation engine is not available on hosted Lua.
"""
import ctypes,hashlib,json,re,statistics,urllib.request
from pathlib import Path
CLIENT="440c243e015489ff216f2f57a92530ee10643c2d"
EUI="2bf8113866f68e389788e45d0c4ab622a7a3b749"
BASE="31f749dc01fc7db26ad330c1d4f9bb5aa2523288"
EXPERIMENT="a7846bfd6be7e003a87ec7ff4f44a787ece68861"
def fetch(repo,ref,path):
 return urllib.request.urlopen(f"https://raw.githubusercontent.com/{repo}/{ref}/{path}",timeout=60).read().decode("utf-8-sig")
def function(code,name):
 pattern=r"^(?:local )?function "+re.escape(name)+r"\(.*?^end\b"
 value=re.search(pattern,code,re.M|re.S)
 assert value,name
 return value.group(0)
native={name:fetch("Gethe/wow-ui-source",CLIENT,"Interface/AddOns/"+path)for name,path in {
 "state":"Blizzard_SharedXMLBase/ButtonStateBehavior.lua",
 "shared":"Blizzard_Menu/MenuTemplates.lua",
 "classic":"Blizzard_Menu/Classic/MenuTemplates.lua",
 "xml":"Blizzard_Menu/Classic/MenuTemplates.xml",
 "dropdown":"Blizzard_Menu/DropdownButton.lua",
 "menu":"Blizzard_Menu/Menu.lua"}.items()}
engine=fetch("EllesmereGaming/EllesmereUI",EUI,"EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua")
for name,code in native.items():print("FIELD_SOURCE_SHA256",name,hashlib.sha256(code.encode()).hexdigest())
print("FIELD_EUI_ENGINE_SHA256",hashlib.sha256(engine.encode()).hexdigest())
assert 'parentKey="Background" atlas="common-dropdown-classic-textholder"'in native["xml"]
assert 'parentKey="Arrow" atlas="common-dropdown-classic-a-buttonDown"'in native["xml"]
for release in ("original","updated"):
 folder=Path("/tmp/lfg-coverage-"+release+"/LFGForever/core")
 for file in ("filterpanel_groupclasses.lua","filterpanel_miscellaneous.lua","filterpanel_search.lua"):
  text=(folder/file).read_text(encoding="utf-8-sig")
  assert '"WowStyle1DropdownTemplate"'in text,(release,file)
 if release=="updated":
  assert '"WowStyle1DropdownTemplate"'in(folder/"raidmanager_config.lua").read_text()
print("FIELD_TEMPLATE_OWNERSHIP_PASS supplied 2.6.0 and 2.12.0")
openfn=function(native["dropdown"],"DropdownButtonMixin:OpenMenu")
assert openfn.index("self:GenerateMenu()")<openfn.index("Menu.GetManager():OpenMenu(")<openfn.index("self:OnMenuOpened(menu)")
print("FIELD_NATIVE_OPEN_ORDER_PASS generation -> popup -> OnMenuOpened; state methods are independent")
parts=["ButtonStateBehaviorMixin={};WowStyle1DropdownMixin={};TextureKitConstants={UseAtlasSize=true};",
 "HIGHLIGHT_FONT_COLOR={GetRGB=function()return 1,1,1 end};DISABLED_FONT_COLOR={GetRGB=function()return .5,.5,.5 end};"]
for name in ("IsDownOver","IsDown","IsOver","OnEnter","OnLeave","OnMouseDown","OnMouseUp","OnEnable","OnDisable","OnShow"):
 parts.append(function(native["state"],"ButtonStateBehaviorMixin:"+name))
parts.extend([function(native["classic"],"GetWowStyle1ArrowButtonState"),
 function(native["classic"],"WowStyle1DropdownMixin:GetArrowAtlas"),
 function(native["classic"],"WowStyle1DropdownMixin:OnSizeChanged"),
 function(native["shared"],"WowStyle1DropdownMixin:OnButtonStateChanged")])
parts.append("""
LFG_FIELD_NATIVE=function(f)
 for k,v in pairs(ButtonStateBehaviorMixin)do f[k]=v end
 for k,v in pairs(WowStyle1DropdownMixin)do f[k]=v end
end
""")
dropdown=function(engine,"WSkin.Dropdown")
parts.append("""
LFG_FIELD_EUI_DROPDOWN=function(frame,texture,S)
 local state=setmetatable({},{__mode="k"})
 local WSkin={White=function(fs)fs:SetTextColor(1,1,1)end}
 local env=setmetatable({WSkin=WSkin,GetFFD=function(f)
  if not state[f]then state[f]={}end;return state[f]end,
  Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92},
  FadeRegions=function(f)for _,r in ipairs(f.regions)do if r:GetObjectType()=="Texture"then r:SetAlpha(0)end end end,
  SolidTex=function(f,layer,...)local t=f:CreateTexture(nil,layer);t:SetColorTexture(...);return t end,
  AddBorder=function(f)f.fieldBorder=true end},{__index=_G})
 assert(load(EUI_DROPDOWN_SOURCE,"@exact-eui-dropdown","t",env))()
 return function(f)
  if not f.fieldCreateBound then
   f.fieldCreateBound=true;local create=f.CreateTexture
   f.CreateTexture=function(self,...)
    local t=create(self,...)
    function t:SetAtlas(value)self.atlas=value end
    return t
   end
  end
  WSkin.Dropdown(f)
  local arrow=state[f].arrow
  assert(arrow and arrow.atlas=="Azerite-PointingArrow","public EUI replacement arrow changed")
 end
end
""")
prefix="EUI_DROPDOWN_SOURCE="+json.dumps(dropdown)+";\n"+"\n".join(parts)+"\n"
fixture=Path("tests/lfgforever_spec.lua").read_text()
lib=ctypes.CDLL("liblua5.4.so.0");lib.luaL_newstate.restype=ctypes.c_void_p
lib.luaL_openlibs.argtypes=[ctypes.c_void_p]
lib.luaL_loadbufferx.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_size_t,ctypes.c_char_p,ctypes.c_char_p]
lib.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lib.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lib.lua_tolstring.restype=ctypes.c_char_p
lib.lua_getglobal.argtypes=[ctypes.c_void_p,ctypes.c_char_p];lib.lua_close.argtypes=[ctypes.c_void_p]
def run(code,result=False):
 state=lib.luaL_newstate();lib.luaL_openlibs(state)
 try:
  raw=code.encode()
  rc=lib.luaL_loadbufferx(state,raw,len(raw),b"@lfg-field-source-test",None)
  if not rc:rc=lib.lua_pcallk(state,0,0,0,0,None)
  if rc:raise RuntimeError(lib.lua_tolstring(state,-1,None).decode())
  if result:
   lib.lua_getglobal(state,b"LFG_FIELD_RESULT_JSON");return json.loads(lib.lua_tolstring(state,-1,None).decode())
 finally:lib.lua_close(state)
runtime=Path("EUIAddonSkins/Skins/LFGForever.lua");candidate=runtime.read_bytes()
approved=fetch("oopsie-glitch/EUI-AddonSkins",BASE,runtime.as_posix()).encode()
experiment=fetch("oopsie-glitch/EUI-AddonSkins",EXPERIMENT,runtime.as_posix()).encode()
assert candidate==approved,"cleanup must restore exact approved adapter"
menus=Path("EUIAddonSkins/Menus.lua")
assert menus.read_bytes()==fetch("oopsie-glitch/EUI-AddonSkins",BASE,menus.as_posix()).encode(),"shared menu/checkbox runtime changed"
try:
 runtime.write_bytes(experiment)
 try:run(prefix+fixture)
 except RuntimeError as err:
  assert "INEFFECTIVE_FIELD_HOOK_RETAINED" in str(err),str(err)
  print("EXPECTED_EXPERIMENT_CLEANUP_FAILURE",str(err))
 else:raise AssertionError("experiment passed no-setter-hooks regression")
finally:runtime.write_bytes(candidate)
run(prefix+fixture)
print("FIELD_SOURCE_PASS approved runtime restored exactly; native alpha/state contracts; popup/checkbox helper unchanged")
samples={name:[]for name in ("approved","experiment","cleanup")}
treatments={"approved":approved,"experiment":experiment,"cleanup":candidate}
try:
 for trial in range(5):
  order=list(treatments)
  if trial%2:order.reverse()
  for name in order:
   runtime.write_bytes(treatments[name])
   result=run(prefix+"LFG_FIELD_BENCH=true;\n"+fixture,True)
   assert result["hooks"]==(24 if name=="experiment"else 8)
   assert (result["clears"]>0 if name=="experiment"else result["clears"]==0)
   assert result["extraWarmObjects"]==0 and result["extraWarmHooks"]==0
   samples[name].append(result)
 def summarize(values):
  if isinstance(values[0],dict):return{k:summarize([v[k]for v in values])for k in values[0]}
  return{"median":statistics.median(values),"min":min(values),"max":max(values)}
 print("FIELD_CLEANUP_FIVE_TRIAL_JSON",json.dumps({k:summarize(v)for k,v in samples.items()},sort_keys=True))
finally:runtime.write_bytes(candidate)
print("HOSTED LIMIT: retained/cleared atlases are observations, not live flash failures/passes. User confirms experiment did not solve flash. No rendered-frame or FPS/taint proof.")
