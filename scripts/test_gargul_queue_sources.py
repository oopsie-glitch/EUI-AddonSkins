"""Pinned native scrollbar/open and WindowEngine contracts. No auctions or bids."""
import base64, ctypes, hashlib, json, os, re, subprocess, sys, tempfile
import urllib.request, urllib.error
from pathlib import Path

BASE = "8096d5dfbd939ee2266e4a630ce40bea0bf578d4"
PREVIOUS = "e2b0356eba886c16fef5b74922ea90aad57ec924"
GARGUL = "d41d59df6f2d5082c2bf7217a272903689541384"  # v9.0.0
EUI = [
    ("10.1.3", "1672b1986352477bc9f81051ebc4459a81070351"),
    ("10.2.3", "c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a"),
    ("10.2.7", "05dc19f5e1457582ab854223c090fdb7f5b5f2a6"),
]
pins = []

def fetch(repo, ref, path):
    request = urllib.request.Request(
        f"https://raw.githubusercontent.com/{repo}/{ref}/{path}",
        headers={"User-Agent": "EUIAddonSkins-Gargul-queue-test"})
    try:
        data = urllib.request.urlopen(request, timeout=60).read()
    except urllib.error.HTTPError as error:
        if error.code not in (429, 500, 502, 503, 504):
            raise
        request = urllib.request.Request(
            f"https://api.github.com/repos/{repo}/contents/{path}?ref={ref}",
            headers={"User-Agent": "EUIAddonSkins-Gargul-queue-test"})
        entry = json.load(urllib.request.urlopen(request, timeout=60))
        data = base64.b64decode(entry["content"])
        assert hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest() == entry["sha"]
    pins.append(dict(repo=repo, ref=ref, path=path, sha256=hashlib.sha256(data).hexdigest()))
    return data.decode("utf-8-sig")

def function(source, name, local=False):
    prefix = "local function " if local else "function "
    match = re.search(r"^" + prefix + re.escape(name) + r"\(.*?^end\b[^\n]*", source, re.M | re.S)
    assert match, name
    return match.group(0)

def run(adapter=None):
    redirect = ""
    if adapter:
        redirect = 'local original=loadfile;loadfile=function(p,...)if p=="EUIAddonSkins/Skins/Gargul.lua"then p=' + json.dumps(str(adapter).replace("\\", "/")) + ' end;return original(p,...)end;'
    code = redirect + 'assert(loadfile("tests/gargul_queue_spec.lua"))()'
    if sys.platform == "win32":
        from lupa.lua54 import LuaRuntime
        runtime = LuaRuntime(unpack_returned_tuples=True)
        runtime.execute(code)
        return json.loads(runtime.globals().GARGUL_QUEUE_RESULT)
    lua = ctypes.CDLL("liblua5.4.so.0")
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_getglobal.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lua.lua_close.argtypes = [ctypes.c_void_p]
    state = lua.luaL_newstate(); lua.luaL_openlibs(state)
    try:
        rc = lua.luaL_loadstring(state, code.encode())
        if not rc:
            rc = lua.lua_pcallk(state, 0, 0, 0, 0, None)
        if rc:
            raise RuntimeError(lua.lua_tolstring(state, -1, None).decode())
        lua.lua_getglobal(state, b"GARGUL_QUEUE_RESULT")
        return json.loads(lua.lua_tolstring(state, -1, None).decode())
    finally:
        lua.lua_close(state)

def main():
    with tempfile.TemporaryDirectory(prefix="gargul-queue-") as temporary:
        root = Path(temporary)
        scrollbar = fetch("papa-smurf/Gargul", GARGUL, "UI/Widgets/ScrollBar.lua")
        queue = fetch("papa-smurf/Gargul", GARGUL, "Interface/GDKP/BidderQueue.lua")
        # Pin the complete construction and event evidence, not just the methods executed.
        ui_source = fetch("papa-smurf/Gargul", GARGUL, "UI/UI.lua")
        auction = fetch("papa-smurf/Gargul", GARGUL, "Classes/GDKP/Auction.lua")
        assert 'self.Widgets[Object] = true' in ui_source
        assert 'GL.Events:fire("GL.GDKP_QUEUE_UPDATED")' in auction
        window = fetch("papa-smurf/Gargul", GARGUL, "UI/Widgets/Window.lua")
        listing = fetch("papa-smurf/Gargul", GARGUL, "UI/Widgets/List.lua")
        assert 'Frame.Track = Frame:CreateTexture' in scrollbar
        assert 'Frame.Thumb = Frame:CreateTexture' in scrollbar
        assert 'Frame.ScrollBar = UI.ScrollBar(Frame)' in listing
        assert 'local Window = UI.Window(IDENTIFIER, GLOBAL_NAME, "dense")' in queue
        assert 'GL.GDKP_QUEUE_UPDATED' in queue and 'self:open();' in queue
        assert 'local Frame = CreateFrame("Frame", globalName, UIParent)' in window
        (root / "scrollbar.lua").write_text(scrollbar, encoding="utf-8")
        (root / "open.lua").write_text(
            'return function(UI,Settings)\nlocal BidderQueue={}\n' + function(queue, "BidderQueue:open") + '\n' +
            function(queue, "BidderQueue:close") + '\nreturn BidderQueue\nend', encoding="utf-8")
        os.environ["GARGUL_QUEUE_SCROLLBAR"] = str(root / "scrollbar.lua")
        os.environ["GARGUL_QUEUE_OPEN"] = str(root / "open.lua")
        controls = {}
        for label, commit in (("published", BASE), ("previous_PR122", PREVIOUS)):
            p = root / (label + ".lua")
            p.write_bytes(subprocess.check_output(["git", "show", commit + ":EUIAddonSkins/Skins/Gargul.lua"]))
            controls[label] = p
        results = []
        for version, revision in EUI:
            source = fetch("EllesmereGaming/EllesmereUI", revision,
                           "EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua")
            wrapper = 'local WSkin={}\nlocal data=setmetatable({},{__mode="k"})\nlocal function GetFFD(f)local d=data[f];if not d then d={};data[f]=d end;return d end\n'
            wrapper += '\n'.join(function(source, name, True) for name in ("SolidTex", "FadeTextures", "FadeRegions"))
            wrapper += '\n' + function(source, "WSkin.ScrollBar") + '\nreturn WSkin.ScrollBar\n'
            (root / "engine.lua").write_text(wrapper, encoding="utf-8")
            os.environ["GARGUL_QUEUE_EUI"] = str(root / "engine.lua")
            for label, path in controls.items():
                try:
                    run(path)
                except Exception as error:
                    assert "nil value" in str(error) and "GetRegions" in str(error), str(error)
                    print("EXPECTED_FAILURE", label, version, str(error).splitlines()[0], flush=True)
                else:
                    raise AssertionError("baseline did not reproduce the GetRegions failure")
            samples = [run() for _ in range(5)]
            results.append(dict(eui=version, samples=samples))
            print("PASS_SOURCE_MATRIX", version, json.dumps(samples), flush=True)
        Path("gargul-queue-results.json").write_text(json.dumps(dict(pins=pins, results=results), indent=2))

if __name__ == "__main__":
    main()
