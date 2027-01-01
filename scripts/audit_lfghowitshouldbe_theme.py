"""Read-only v1.9.24 native-theme feasibility probes; no addon runtime code."""
import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import re
import sys
import urllib.request
import zipfile

URL = "https://github.com/user-attachments/files/36864740/LFG-How-It-Should-Be-1.9.24.zip"
SHA = "f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c"


def extract(source, name, local=False):
    match = re.search(r"^" + ("local " if local else "") + "function " + re.escape(name)
                      + r"\(.*?^end\s*$", source, re.M | re.S)
    assert match, name
    return match.group()


def execute(code):
    if sys.platform == "win32":
        from lupa.lua54 import LuaRuntime
        return LuaRuntime(unpack_returned_tuples=True).execute(code)
    lua = ctypes.CDLL("liblua5.4.so.0")
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadbufferx.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p, ctypes.c_char_p]
    lua.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_close.argtypes = [ctypes.c_void_p]
    state = lua.luaL_newstate()
    lua.luaL_openlibs(state)
    try:
        raw = code.encode()
        rc = lua.luaL_loadbufferx(state, raw, len(raw), b"@native-theme-audit", None)
        if not rc:
            rc = lua.lua_pcallk(state, 0, 1, 0, 0, None)
        result = lua.lua_tolstring(state, -1, None).decode()
        if rc:
            raise RuntimeError(result)
        return result
    finally:
        lua.lua_close(state)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--archive", type=Path)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    data = args.archive.read_bytes() if args.archive else urllib.request.urlopen(URL, timeout=90).read()
    assert hashlib.sha256(data).hexdigest() == SHA
    import io
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        files = {name.split("/", 1)[1]: archive.read(name) for name in archive.namelist()
                 if name.startswith("LFG - How It Should Be/") and not name.endswith("/")}
    source = {name: raw.decode("utf-8-sig") for name, raw in files.items() if name.endswith((".lua", ".toc"))}
    options, creation, browse = (source[name] for name in ("Options.lua", "CreateListing.lua", "Browse.lua"))
    prelude = "unpack=table.unpack;LFGEnhanced={Filters={}}\n" + extract(source["Filters.lua"], "Filters.Readable").replace("function Filters.Readable", "function LFGEnhanced.Filters.Readable")
    prelude += "\n" + source["Theme.lua"] + "\nlocal addon=LFGEnhanced;local Theme=addon.Theme;local Readable=addon.Filters.Readable;local Options={}\n"
    prelude += extract(options, "Database", True) + "\n"
    prelude += extract(options, "Options:GetTheme") + "\n" + extract(options, "Options:SetTheme") + "\n"
    probes = {}
    cases = {
        "original": '''Theme:Initialize("original");assert(Theme.GetActive()=="original" and next(Theme.colors)==nil);return "PASS original uses empty palette and caller fallbacks"''',
        "dark": '''Theme:Initialize("dark");assert(Theme.colors.flat and Theme.colors.window[1]==.045);Theme:Initialize("classic");assert(Theme.GetActive()=="dark" and not Theme.colors.classic);return "PASS dark palette; second Initialize is ignored"''',
        "classic": '''Theme:Initialize("classic");assert(Theme.colors.classic and Theme.colors.stockButtons and Theme.colors.window[1]==.08);return "PASS Classic changes construction flags as well as colors"''',
        "append_external_choice": '''table.insert(Theme.choices,{id="eui_addonskins",label="EUI AddonSkins"});assert(#Theme.choices==4);assert(not Theme.IsSupported("eui_addonskins"));assert(Options:SetTheme("eui_addonskins")==false and LFGEnhancedCharacterDB==nil);Theme:Initialize("eui_addonskins");assert(Theme.GetActive()=="original");return "PASS visible choice alone cannot register/select/apply external theme"''',
        "unsupported_saved_id": '''LFGEnhancedCharacterDB={options={theme="eui_addonskins"}};assert(Options:GetTheme()=="original");Theme:Initialize(Options:GetTheme());assert(Theme.GetActive()=="original");assert(LFGEnhancedCharacterDB.options.theme=="eui_addonskins");return "PASS missing external ID falls back to Original without cleaning stored ID"''',
        "save_requires_reload": '''Theme:Initialize("original");assert(Options:SetTheme("dark"));assert(Options:GetTheme()=="dark");assert(Theme.GetActive()=="original" and next(Theme.colors)==nil);return "PASS SetTheme saves character preference without applying palette"''',
    }
    for name, body in cases.items():
        probes[name] = execute(prelude + body)
    hide = re.search(r'    frame:SetScript\("OnHide", function\(\).*?\n    end\)', options, re.S)
    assert hide and "Options:SetTheme(addon.Theme.GetActive())" in hide.group()
    probes["pending_choice_cancel"] = execute(prelude + '''
Theme:Initialize("original");local reloadRequested=false;local previewEvents,messageEditors={},{}
local frame={IsShown=function()return false end,SetScript=function(self,key,fn)self[key]=fn end}
''' + hide.group() + '''
Options:SetTheme("dark");frame.OnHide();assert(Options:GetTheme()=="original")
Options:SetTheme("dark");reloadRequested=true;frame.OnHide();assert(Options:GetTheme()=="dark")
return "PASS closing settings cancels pending choice unless Reload UI was requested"
''')
    gradient = browse[browse.index("        local topR, topG, topB ="):browse.index('        tray:HookScript("OnSizeChanged", UpdateHeaderGradient)')]
    probes["cached_header_scalars"] = execute(prelude + '''
Theme:Initialize("dark");local colors=Theme.colors
local headerBackground={GetHeight=function()return 30 end};local tray={GetHeight=function()return 100 end}
local function tex()return {SetGradient=function(self,dir,lo,hi)self.top=hi end}end
local headerFill,filterFill=tex(),tex()
CreateColor=function(...)return {...}end
''' + gradient + '''
UpdateHeaderGradient();assert(headerFill.top[1]==.105)
colors.headerTop[1]=.9;UpdateHeaderGradient();assert(headerFill.top[1]==.105)
return "PASS existing header closure retains captured scalars after public color table mutation"
''')
    mock = '''
local styledPanels=setmetatable({},{__mode="k"})
local function object()
 local o={regions={}}
 return setmetatable(o,{__index=function(self,key)
  if key=="IsForbidden"then return function()return false end end
  if key=="CreateTexture"then return function(s)local t=object();s.regions[#s.regions+1]=t;return t end end
  if key=="SetColorTexture"then return function(s,...)s.color={...}end end
  if key:match("^Set")or key=="EnableMouse"then return function()end end
 end})
end
CreateFrame=function()return object()end
'''
    style = extract(creation, "CanStyle", True) + "\n" + extract(creation, "StylePanel", True)
    for theme in ("original", "dark", "classic"):
        probes["creation_panel_" + theme] = execute(prelude + mock + style + '\nTheme:Initialize("' + theme + '''")
local panel=object();StylePanel(panel);assert(#panel.regions==1)
local c=panel.regions[1].color;assert(c[1]==.075 and c[2]==.059 and c[3]==.043 and c[4]==.96)
StylePanel(panel);assert(#panel.regions==1)
return "PASS creation panel uses identical hardcoded warm color and cached one-time styling"
''')
    assert 'local factories = {' in source["Theme.lua"] and 'factories = nil' in source["Theme.lua"]
    assert '16 + (index - 1) * 288' in options and 'button:SetSize(272, 216)' in options
    assert 'OPTIONS_WIDTH, OPTIONS_HEIGHT = 1100, 536' in options
    assert "addon.Theme" not in creation, "Revisit independent creation-theme conclusion"
    report = dict(archive_url=URL, archive_sha256=SHA,
                  source_sha256={name: hashlib.sha256(raw).hexdigest() for name, raw in files.items() if name.endswith((".lua", ".toc"))},
                  probes=probes, decision="Native registration not safely supported by v1.9.24; stop before fallback implementation",
                  limits="Actual Theme and extracted Options/CreateListing/header bodies; isolated rendering/services; no game client, taint emulation, runtime changes or integration performance claim")
    if args.output:
        args.output.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
