"""Pinned behavior contracts and blocked-recovery evidence. Never edits runtime."""
import base64
import ctypes
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
from pathlib import Path

PINS = [
    ("9.9.6", "8c3d32e2745cf218dc279459994ff168f47418a8"),
    ("10.0", "fd5a4a19b6f5035e26d51928b79b2c912f4667df"),
    ("10.1.3", "1672b1986352477bc9f81051ebc4459a81070351"),
    ("10.2.7", "05dc19f5e1457582ab854223c090fdb7f5b5f2a6"),
    ("10.2.8", "289fe6841d5be41c9dab7200aa82f92d907d7e96"),
]
SOURCE_REPO = "EllesmereGaming/EllesmereUI"
BASE = "8096d5dfbd939ee2266e4a630ce40bea0bf578d4"
MANIFEST = []


def fetch(ref, path, repository=SOURCE_REPO):
    headers = {"User-Agent": "EUIAddonSkins-source-contracts"}
    url = f"https://raw.githubusercontent.com/{repository}/{ref}/{path}"
    try:
        data = urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=60).read()
    except urllib.error.HTTPError as error:
        if error.code not in (429, 500, 502, 503, 504):
            raise
        url = f"https://api.github.com/repos/{repository}/contents/{path}?ref={ref}"
        entry = json.load(urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=60))
        data = base64.b64decode(entry["content"])
        assert hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest() == entry["sha"]
    MANIFEST.append(dict(repository=repository, commit=ref, path=path, sha256=hashlib.sha256(data).hexdigest()))
    return data.decode("utf-8-sig")


def function(source, name):
    match = re.search(r"^(?P<i>[ \t]*)(?:local )?function " + re.escape(name)
                      + r"\(.*?^(?P=i)end\b[^\n]*", source, re.M | re.S)
    assert match, name
    return match.group(0)


def run(test, result=None, prefix=""):
    code = prefix + "assert(loadfile(" + json.dumps(test) + "))()"
    if sys.platform == "win32":
        from lupa.lua54 import LuaRuntime
        runtime = LuaRuntime(unpack_returned_tuples=True)
        runtime.execute(code)
        return runtime.globals()[result] if result else None
    lua = ctypes.CDLL("liblua5.4.so.0")
    lua.luaL_newstate.restype = ctypes.c_void_p
    signatures = {"luaL_openlibs": [ctypes.c_void_p], "luaL_loadstring": [ctypes.c_void_p, ctypes.c_char_p],
                  "lua_pcallk": [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p],
                  "lua_tolstring": [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p],
                  "lua_getglobal": [ctypes.c_void_p, ctypes.c_char_p], "lua_close": [ctypes.c_void_p]}
    for key, args in signatures.items():
        getattr(lua, key).argtypes = args
    lua.lua_tolstring.restype = ctypes.c_char_p
    state = lua.luaL_newstate(); lua.luaL_openlibs(state)
    try:
        rc = lua.luaL_loadstring(state, code.encode())
        if not rc:
            rc = lua.lua_pcallk(state, 0, 0, 0, 0, None)
        if rc:
            raise RuntimeError(lua.lua_tolstring(state, -1, None).decode())
        if result:
            lua.lua_getglobal(state, result.encode())
            raw = lua.lua_tolstring(state, -1, None)
            return raw.decode() if raw else None
    finally:
        lua.lua_close(state)


def engine_factory(engine):
    protect = re.search(r"^local PROTECT_KEYS = .*", engine, re.M)
    assert protect
    setup = """return function(UI)
local WSkin={}
local state=setmetatable({},{__mode='k'})
local function GetFFD(f)if not state[f]then state[f]={}end;return state[f]end
local Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92,brdR=.2,brdG=.2,brdB=.2,brdA=1}
local registrations=setmetatable({},{__mode='k'})
local borders=setmetatable({},{__mode='k'})
local function Register(f)registrations[f]=true end
local registrationWindow
local _shells={}
local motionShells={}
local Motion
local NO_SHOW_FADE=setmetatable({},{__index=function()return true end})
local function HookShellFade()error('motion outside probe scope')end
local function ApplyShellStyle()UI.hit('ApplyShellStyle')end
local function RoundShell()end
local function HandShellRing()end
local function border(parent)
    local f=UI.CreateFrame('Frame',nil,parent)
    for _=1,4 do local t=f:CreateTexture(nil,'BORDER');t:SetColorTexture(.2,.2,.2,1)end
    return f
end
local EUI={PanelPP={CreateBorder=border,GetBorders=function()return {}end}}
local C_Texture={GetAtlasInfo=function()return {}end}
local CreateFrame=UI.CreateFrame
WSkin.HandShellRing=function()end
WSkin.RegisterWindowBorder=function(host)
    UI.hit('RegisterWindowBorder',host);borders[host]=true
end
"""
    names = ["SolidTex", "AddBorder", "FadeTextures", "FadeRegions", "WSkin.CoverFit",
             "WSkin.FitBackdropOnResize", "WSkin.AdoptShell", "WSkin.AtlasBorder", "WSkin.Shell",
             "WSkin.Panel", "WSkin.ScrollBar"]
    # Legacy releases do not expose the later resize helper. Include it only
    # when present; Shell itself remains the unmodified pinned body.
    bodies = []
    for name in names:
        if name in ("WSkin.CoverFit", "WSkin.FitBackdropOnResize") and not re.search(
                r"function " + re.escape(name) + r"\(", engine):
            continue
        bodies.append(function(engine, name))
    constants = "\n".join(re.findall(r"^local (?:BG_ASPECT|BASE_[^\n]*|BORDER_ATLAS)[^\n]*", engine, re.M))
    registration = "true" if "WSkin.RegisterWindowBorder(" in function(engine, "WSkin.AtlasBorder") else "false"
    return setup + constants + "\n" + protect.group(0) + "\n" + "\n".join(bodies) + "\nreturn {W=WSkin,hasBorderRegistration=" + registration + """,borderRegistrations=function()local n=0;for _ in pairs(borders)do n=n+1 end;return n end}
end
"""


def facade_source(api):
    # Execute the entire public facade/dispatcher, not an enumerated mock API.
    return api


def internal_factory(core, shared, meters):
    catalog = "\n".join(re.findall(r"^EllesmereUI\.BAR_TEXTURE_(?:FILES|NAMES|ORDER) = \{.*?^\}", shared, re.M | re.S))
    assert catalog
    return """return function()
local EllesmereUI={};local EUI=EllesmereUI
local MEDIA_PATH='Interface\\\\AddOns\\\\EllesmereUI\\\\media\\\\'
local WINDOW_ENABLE_KEYS={test='testOn'}
local STYLE_CARDS={}
local function EnabledValue(_,v)return v~=false end
local DM_DEFAULTS={};local _dmDB
local REFRESH_RATE_FLOOR,REFRESH_RATE_HARD_FLOOR=.5,.05
""" + catalog + "\n" + "\n".join([
        function(core, "EllesmereUI.GetBlizzWindowStyle"),
        function(core, "EllesmereUI.ProfileWindowSkinLook"),
        function(shared, "EllesmereUI.BuildBarTextureTables"),
        function(shared, "EllesmereUI.ResolveTexturePath"),
        function(meters, "EnsureDB"),
    ]) + "\nreturn EllesmereUI,EnsureDB\nend\n"


def main():
    before = {p.as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
              for p in Path("EUIAddonSkins").rglob("*") if p.is_file()}
    results = []
    with tempfile.TemporaryDirectory(prefix="eui-contract-") as temporary:
        folder = Path(temporary)
        for version, revision in PINS:
            core = "EllesmereUIBlizzardSkin/" + ("" if version == "9.9.6" else "Core/")
            engine = fetch(revision, core + "EUI_BlizzardSkin_WindowEngine.lua"
                           if version != "9.9.6" else core + "EllesmereUIBlizzardSkin_WindowEngine.lua")
            api = fetch(revision, core + "EUI_BlizzardSkin_SkinAPI.lua"
                        if version != "9.9.6" else core + "EllesmereUIBlizzardSkin_SkinAPI.lua")
            (folder / "engine.lua").write_text(engine_factory(engine), encoding="utf-8")
            (folder / "api.lua").write_text(facade_source(api), encoding="utf-8")
            os.environ["EUI_CONTRACT_ENGINE"] = str(folder / "engine.lua")
            os.environ["EUI_CONTRACT_API"] = str(folder / "api.lua")
            result = run("tests/eui_engine_contract_spec.lua", "EUI_ENGINE_CONTRACT_RESULT")
            facade = run("tests/eui_facade_contract_spec.lua", "EUI_FACADE_CONTRACT_RESULT")
            results.append(dict(version=version, engine_cases=result, facade=facade))
            print("PASS_SOURCE_CONTRACTS", version, result, flush=True)
            if version == "10.2.8":
                core_source = fetch(revision, core + "EUI_BlizzardSkin_Core.lua")
                shared = fetch(revision, "EllesmereUI.lua")
                meters = fetch(revision, "EllesmereUIDamageMeters/EllesmereUIDamageMeters.lua")
                (folder / "internal.lua").write_text(internal_factory(core_source, shared, meters), encoding="utf-8")
                os.environ["EUI_CONTRACT_INTERNAL"] = str(folder / "internal.lua")
                results[-1]["internal"] = run("tests/eui_internal_contract_spec.lua", "EUI_INTERNAL_CONTRACT_RESULT")
                results[-1]["benchmarks"] = [json.loads(run("tests/eui_engine_benchmark.lua", "ENGINE_BENCH")) for _ in range(5)]
                panel = fetch(revision, "EllesmereUI_Panel.lua")
                plugin = "EllesmereUI.PLUGIN_API_VERSION = 11" + panel.split("EllesmereUI.PLUGIN_API_VERSION = 11", 1)[1]
                plugin = plugin.split("    --  Pages from addons written before this API", 1)[0] + "\nend\n"
                (folder / "plugin.lua").write_text(plugin, encoding="utf-8")
                os.environ["EUI_PLUGIN_SOURCE"] = str(folder / "plugin.lua")
                run("tests/plugin_settings_spec.lua")
                os.environ.pop("EUI_PLUGIN_SOURCE", None)
                results[-1]["plugin"] = "actual RegisterPlugin/OpenPlugin API 11; search builders remain covered by separate API 7 source job"
                (folder / "decoration.lua").write_text("\n".join(function(engine, name) for name in
                    ["WSkin.CompleteSetup", "ButtonBorder", "ApplyButton", "WSkin.Button", "WSkin.Panel"]), encoding="utf-8")
                os.environ.update(EUI_DECOR_ENGINE=str(folder / "decoration.lua"), EUI_DECOR_BG="empty")
                results[-1]["scoped"] = {}
                for registration in ["generic", "Attune", "WhatsTraining"]:
                    os.environ["EUI_DECOR_REGISTRATION"] = registration
                    results[-1]["scoped"][registration] = json.loads(run("tests/scoped_decoration_spec.lua", "SCOPED_DECOR_RESULT"))
                for key in ["EUI_DECOR_ENGINE", "EUI_DECOR_REGISTRATION", "EUI_DECOR_BG"]:
                    os.environ.pop(key, None)
    after = {p.as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
             for p in Path("EUIAddonSkins").rglob("*") if p.is_file()}
    assert before == after, "source probes modified runtime"
    Path("eui-contract-results.json").write_text(json.dumps(dict(pins=MANIFEST, results=results,
        runtime_unchanged=True, shell_recovery="BLOCKED: public partial initialization is not transactional"), indent=2))


if __name__ == "__main__":
    main()
