"""Execute exact native selection builders, without exposing upstream source."""
import ctypes,json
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
 return o
end
CreateFrame=function()return object()end
GameFontNormalSmall={}
GetGeneralPlaystyleString=function(v)return tostring(v)end
C_LFGList={
 GetAvailableLanguageSearchFilter=function()return {enUS=true,ptBR=true,frFR=true,deDE=true}end,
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
  local row={text=text,selected=function()return selected(data)end,pick=function()return pick(data)end}
  self.rows[#self.rows+1]=row;return object()
 end
 function root:CreateButton()return object()end
 dropdown.generator(dropdown,root)
 return root.rows
end
local rows=entries(section.PlaystyleDropdown)
for i,r in ipairs(rows)do print("NATIVE_PLAYSTYLE_FIRST",i,r.selected(),section.PlaystyleDropdown.default)end
section:SetPlaystyles({learning=false,relaxed=true,competitive=false,carry=true})
rows=entries(section.PlaystyleDropdown)
for i,r in ipairs(rows)do print("NATIVE_PLAYSTYLE_MIXED",i,r.selected())end
section:SetPlaystyles({learning=false,relaxed=false,competitive=false,carry=false})
rows=entries(section.PlaystyleDropdown)
for i,r in ipairs(rows)do print("NATIVE_PLAYSTYLE_EMPTY",i,r.selected(),section.PlaystyleDropdown.default)end
factories.languages(panel,section)
rows=entries(section.LanguagesDropdown)
for i,r in ipairs(rows)do print("NATIVE_LANGUAGE_FIRST",i,r.selected())end
'''
code="NATIVE_SOURCE="+json.dumps(source)+";\n"+code
state=lua.luaL_newstate();lua.luaL_openlibs(state)
try:
 raw=code.encode()
 rc=lua.luaL_loadbufferx(state,raw,len(raw),b"@source-selection-probe",None)
 if not rc:rc=lua.lua_pcallk(state,0,0,0,0,None)
 if rc:raise RuntimeError(lua.lua_tolstring(state,-1,None).decode())
finally:lua.lua_close(state)
