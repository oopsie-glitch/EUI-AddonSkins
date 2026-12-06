"""Execute exact native selection builders, without exposing upstream source."""
import ctypes,json,re,statistics,urllib.request
from pathlib import Path
lua=ctypes.CDLL("liblua5.4.so.0")
lua.luaL_newstate.restype=ctypes.c_void_p
lua.luaL_openlibs.argtypes=[ctypes.c_void_p]
lua.luaL_loadbufferx.argtypes=[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_size_t,ctypes.c_char_p,ctypes.c_char_p]
lua.lua_pcallk.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lua.lua_tolstring.argtypes=[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p];lua.lua_tolstring.restype=ctypes.c_char_p
lua.lua_close.argtypes=[ctypes.c_void_p]
source=Path("/tmp/lfg-coverage-updated/LFGForever/core/filterpanel_miscellaneous.lua").read_text(encoding="utf-8-sig")
code=r'''
local function object()
 local o={Text={},scripts={}}
 local noop=function()end
 setmetatable(o.Text,{__index=function()return noop end})
 setmetatable(o,{__index=function(_,key)return noop end})
 function o:CreateFontString()return object()end
 function o:SetScript(event,fn)self.scripts[event]=fn end
 function o:HookScript(event,fn)self.scripts[event]=fn end
 function o:SetupMenu(fn)self.generator=fn end
 function o:SetDefaultText(text)self.default=text end
 function o:SetText(text)self.text=text end
 function o:OverrideText(text)self.text=text end
 function o:SetEnabled(value)self.enabled=value end
 return o
end
CreateFrame=function()return object()end
GameFontNormalSmall={}
GetGeneralPlaystyleString=function(v)return tostring(v)end
C_LFGList={
 GetAvailableLanguageSearchFilter=function()return {"enUS","ptBR","frFR","deDE"}end,
 GetDefaultLanguageSearchFilter=function()return {enUS=true}end}
strcmputf8i=function(a,b)return a<b and -1 or a>b and 1 or 0 end
MenuResponse={Refresh=1}
local L=setmetatable({},{__index=function(_,k)return k end})
local LFGF={L=L,FilterShared={GridCell=function()return 0,0 end},
 PLAYSTYLES={{key="learning",value=1},{key="relaxed",value=2},{key="competitive",value=3},{key="carry",value=4}}}
setmetatable(LFGF.FilterShared,{__index=function()return 0 end})
setmetatable(LFGF,{__index=function(_,key)
 if key:match("^[A-Z_]+$")then return 0 end
 return function()end
end})
local factories=assert(load(NATIVE_SOURCE.."\nreturn {play=BuildPlaystyleRow,languages=BuildLanguagesRow}","@actual-lfs-misc"))("LFGForever",LFGF)
local section=object();section.Content=object()
local panel={Layout=setmetatable({},{__index=function()return 500 end})}
factories.play(panel,section)
local function entries(dropdown)
 local root=setmetatable({rows={}},{__index=function()return function()end end})
 function root:CreateCheckbox(text,selected,pick,data)
  local control=object()
  local row={text=text,selected=function()return selected(data)end,pick=function()return pick(data)end,
   enabled=function()return control.enabled~=false end}
  self.rows[#self.rows+1]=row;return control
 end
 function root:CreateButton()return object()end
 dropdown.generator(dropdown,root)
 return root.rows
end
local rows=entries(section.PlaystyleDropdown)
for i,r in ipairs(rows)do print("NATIVE_PLAYSTYLE_FIRST",i,r.selected(),section.PlaystyleDropdown.text)end
section:SetPlaystyles({learning=false,relaxed=true,competitive=false,carry=true})
rows=entries(section.PlaystyleDropdown)
for i,r in ipairs(rows)do print("NATIVE_PLAYSTYLE_MIXED",i,r.selected())end
section:SetPlaystyles({learning=false,relaxed=false,competitive=false,carry=false})
rows=entries(section.PlaystyleDropdown)
for i,r in ipairs(rows)do print("NATIVE_PLAYSTYLE_EMPTY",i,r.selected(),section.PlaystyleDropdown.text)end
factories.languages(panel,section)
rows=entries(section.LanguagesDropdown)
for i,r in ipairs(rows)do print("NATIVE_LANGUAGE_FIRST",i,r.selected(),r.enabled())end
assert(#rows>0,"source language menu must contain native entries")
LFG_SOURCE_INITIAL_SELECTIONS=function(name)
 if name=="Playstyle"then section:SetPlaystyles(nil);return entries(section.PlaystyleDropdown)
 elseif name=="Languages"then section:SetLanguages(nil);return entries(section.LanguagesDropdown)end
end
'''

client_ref="440c243e015489ff216f2f57a92530ee10643c2d"
def fetch(name):
 return urllib.request.urlopen("https://raw.githubusercontent.com/Gethe/wow-ui-source/"+client_ref+"/Interface/AddOns/Blizzard_Menu/"+name).read().decode()
def function(text,name):
 match=re.search(r"^function "+re.escape(name)+r"\(",text,re.M);assert match,name
 end=re.search(r"^end\b",text[match.end():],re.M);assert end
 return text[match.start():match.end()+end.end()]
render=("local MenuTemplates={};local MenuVariants={};TextureKitConstants={UseAtlasSize=true};"+
 function(fetch("MenuTemplates.lua"),"MenuTemplates.CreateSelectionTextures")+"\n"+
 function(fetch("Mainline/MenuVariants.lua"),"MenuVariants.CreateCheckbox")+
 "\nLFG_NATIVE_TWO_TEXTURE_CHECKBOX=MenuVariants.CreateCheckbox;\n")
code="NATIVE_SOURCE="+json.dumps(source)+";\n"+render+code
lua.lua_getglobal.argtypes=[ctypes.c_void_p,ctypes.c_char_p]
def run(text,result=None):
 state=lua.luaL_newstate();lua.luaL_openlibs(state)
 try:
  raw=text.encode()
  rc=lua.luaL_loadbufferx(state,raw,len(raw),b"@source-selection-probe",None)
  if not rc:rc=lua.lua_pcallk(state,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
  if result:
   lua.lua_getglobal(state,result.encode());return json.loads(lua.lua_tolstring(state,-1,None).decode())
 finally:lua.lua_close(state)
fixture=Path("tests/menus_spec.lua").read_text()
runtime=Path("EUIAddonSkins/Menus.lua");candidate=runtime.read_bytes()
baseline=urllib.request.urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/3ade39cda3a16b95a7ff6ba1ece1fd79a1ece220/EUIAddonSkins/Menus.lua").read()
try:
 runtime.write_bytes(baseline)
 try:run(code+"\nC_Timer={};"+fixture)
 except RuntimeError as err:
  assert "initial selected indicator occluded" in str(err),str(err)
  print("EXPECTED_EXACT_SOURCE_INITIAL_PAINT_FAILURE",str(err))
 else:raise AssertionError("Previous PR passed source-backed initial-paint regression")
finally:runtime.write_bytes(candidate)
run(code+"\nC_Timer={};"+fixture)
print("EXACT_SOURCE_INITIAL_PAINT_PASS",client_ref)
try:
 for name,data in (("approved",baseline),("corrected",candidate)):
  runtime.write_bytes(data)
  trials=[run(code+"\nC_Timer={};LFG_PAINT_BENCH=true;"+fixture,"LFG_INITIAL_PAINT_RESULT")for _ in range(5)]
  assert all(t["paint_failures"]>0 if name=="approved"else t["paint_failures"]==0 for t in trials)
  print("INITIAL_PAINT_FIVE_TRIAL",name,json.dumps({key:{"median":statistics.median(t[key]for t in trials),"min":min(t[key]for t in trials),"max":max(t[key]for t in trials)}for key in trials[0]}))
finally:runtime.write_bytes(candidate)
