"""Pinned attachment UI constructors and matched native/skin trials; no live game."""
import argparse
import ctypes
import hashlib
import json
import os
import re
from pathlib import Path
import statistics
import subprocess
import sys
import tempfile
import urllib.request
import zipfile

URL = "https://github.com/user-attachments/files/36864740/LFG-How-It-Should-Be-1.9.24.zip"
SHA = "f3cefed7fbc601d458c67c4b4af84961373ca6bbd4f35220bd1b89f5b4812d7c"
EUI_REV = "c31cfb9c0ef6f61a4b99bcc5a0878ab799f6d37a"
EUI_SHA = "6341576b5c15db645b9b5b7c5620bb92284f34bbe213521c9a62b127ba475939"
EUI_URL = f"https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/{EUI_REV}/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"
LISTING_REF_REV = "05dc19f5e1457582ab854223c090fdb7f5b5f2a6"  # Installed EUI v10.2.7
LISTING_REF_SHA = "19efe793592094c45188565c269b365f4c600c73bfffa3cf7e97b9822f830cf2"
LISTING_REF_URL = f"https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/{LISTING_REF_REV}/EllesmereUIBlizzardSkin/Frames/Unmigrated/EllesmereUIBlizzardSkin_GroupFinderForever.lua"
INITIAL_REV = "f92eeb12912a1fd690d7b1bab54ec8794b0343cc"
INITIAL_SHA = "f0610976a5e9da4534dd15532026278ff7a99e361b7069e76869d13127c418fc"
INITIAL_URL = f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{INITIAL_REV}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
HARMONY_REV = "df056c8ab02b2862f0fd38b442db945f9ae06a5d"
HARMONY_SHA = "f096fd947885c52782299058a5c892f82d18cb03ce4d05c49339819513402dab"
HARMONY_URL = f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{HARMONY_REV}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
APPROVED_REV = "1065988c9f0a387f95fbfada12c52c7d6928693a"
APPROVED_SHA = "95f8fc82b4ffe375316b333f1db6deaf45787dda1d5ab47d0eaa2531e801c4e4"
APPROVED_URL = f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{APPROVED_REV}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
LIVE_REV = "e4c305b4ef959dbcf341bfbf9189e85790f9e59b"
LIVE_SHA = "4dbdf4756c924baac1be5392a1918039c265893b9ddf702b36cbed7f354b2e9a"
LIVE_URL = f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{LIVE_REV}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
CURRENT_REV = "87202c75c9a3dafc32effe78efe3cf37ee870f7e"
CURRENT_SHA = "2f43c9543f9d54595e47414c147c685f97e180668a9e35152f9ade2008e1b3dc"
CURRENT_URL = f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{CURRENT_REV}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
REFINEMENT_REV = "810df14bf3764a7f0939d25afd1ccf20059be852"
REFINEMENT_SHA = "7e5c50fcd84bc5da1046126155fe5cb81adf1c1a8f879f12691f4143e168d49c"
REFINEMENT_URL = f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{REFINEMENT_REV}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
ROOT = Path(__file__).resolve().parents[1]

def worker():
    os.chdir(ROOT)
    if sys.platform == "win32":
        from lupa.lua54 import LuaRuntime  # Existing portable local test runtime only.
        LuaRuntime(unpack_returned_tuples=True).execute(
            (ROOT / "tests/lfghowitshouldbe_source_spec.lua").read_text(encoding="utf-8"))
        return
    lua = ctypes.CDLL("liblua5.4.so.0")
    lua.luaL_newstate.restype = ctypes.c_void_p
    lua.luaL_openlibs.argtypes = [ctypes.c_void_p]
    lua.luaL_loadfilex.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p]
    lua.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
    lua.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    lua.lua_tolstring.restype = ctypes.c_char_p
    lua.lua_close.argtypes = [ctypes.c_void_p]
    state = lua.luaL_newstate()
    lua.luaL_openlibs(state)
    try:
        rc = lua.luaL_loadfilex(state, b"tests/lfghowitshouldbe_source_spec.lua", None)
        if not rc:
            rc = lua.lua_pcallk(state, 0, 0, 0, 0, None)
        if rc:
            raise RuntimeError(lua.lua_tolstring(state, -1, None).decode())
    finally:
        lua.lua_close(state)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--archive", type=Path)
    parser.add_argument("--trials", type=int, default=5)
    parser.add_argument("--eui-engine", type=Path)
    parser.add_argument("--initial-adapter", type=Path)
    parser.add_argument("--approved-adapter", type=Path)
    parser.add_argument("--harmony-adapter", type=Path)
    parser.add_argument("--live-adapter", type=Path)
    parser.add_argument("--current-adapter", type=Path)
    parser.add_argument("--refinement-adapter", type=Path)
    parser.add_argument("--listing-reference", type=Path)
    parser.add_argument("--worker", action="store_true")
    args = parser.parse_args()
    if args.worker:
        worker()
        return
    assert args.trials >= 5, "Use at least five independent matched trials"
    out = ROOT / "artifacts/lfghowitshouldbe"
    out.mkdir(parents=True, exist_ok=True)
    data = args.archive.read_bytes() if args.archive else urllib.request.urlopen(URL, timeout=90).read()
    assert hashlib.sha256(data).hexdigest() == SHA, "Authoritative attachment changed"
    engine = args.eui_engine.read_bytes() if args.eui_engine else urllib.request.urlopen(EUI_URL, timeout=90).read()
    assert hashlib.sha256(engine).hexdigest() == EUI_SHA, "Pinned public EUI source changed"
    listing_ref=args.listing_reference.read_bytes() if args.listing_reference else urllib.request.urlopen(LISTING_REF_URL,timeout=90).read()
    assert hashlib.sha256(listing_ref).hexdigest()==LISTING_REF_SHA,"Pinned EUI listing reference changed"
    for contract in (b'local anchor = btn.Icon',b'WSkin.AddBorder(host)',b'"groupfinder-roles-background"',
                     b'mask:SetPoint("BOTTOM", inset, "TOP")',b'WSkin.StateButtonLabel(b)',b'borderInset = 4, hover = 0.18'):
        assert contract in listing_ref,contract
    assert b'opts.stockCheck' in engine,"Public EUI native-checkmark option is required"
    initial_data=args.initial_adapter.read_bytes() if args.initial_adapter else urllib.request.urlopen(INITIAL_URL,timeout=90).read()
    assert hashlib.sha256(initial_data).hexdigest()==INITIAL_SHA, "Initial adapter pin changed"
    approved_data=args.approved_adapter.read_bytes() if args.approved_adapter else urllib.request.urlopen(APPROVED_URL,timeout=90).read()
    assert hashlib.sha256(approved_data).hexdigest()==APPROVED_SHA,"Approved runtime baseline pin changed"
    harmony_data=args.harmony_adapter.read_bytes() if args.harmony_adapter else urllib.request.urlopen(HARMONY_URL,timeout=90).read()
    assert hashlib.sha256(harmony_data).hexdigest()==HARMONY_SHA
    live_data=args.live_adapter.read_bytes() if args.live_adapter else urllib.request.urlopen(LIVE_URL,timeout=90).read()
    assert hashlib.sha256(live_data).hexdigest()==LIVE_SHA
    current_data=args.current_adapter.read_bytes() if args.current_adapter else urllib.request.urlopen(CURRENT_URL,timeout=90).read()
    assert hashlib.sha256(current_data).hexdigest()==CURRENT_SHA
    refinement_data=args.refinement_adapter.read_bytes() if args.refinement_adapter else urllib.request.urlopen(REFINEMENT_URL,timeout=90).read()
    assert hashlib.sha256(refinement_data).hexdigest()==REFINEMENT_SHA
    candidate_path=ROOT/"EUIAddonSkins/Skins/LFGHowItShouldBe.lua"
    candidate_hash=hashlib.sha256(candidate_path.read_bytes()).hexdigest()
    with tempfile.TemporaryDirectory(prefix="lfghisb-", dir=out) as directory:
        archive = Path(directory) / "source.zip"
        archive.write_bytes(data)
        with zipfile.ZipFile(archive) as z:
            for name in z.namelist():
                target = (Path(directory) / name).resolve()
                assert target.is_relative_to(Path(directory).resolve()), "Unsafe source ZIP path"
            z.extractall(directory)
        source = Path(directory) / "LFG - How It Should Be"
        initial=Path(directory)/"initial.lua"
        initial.write_bytes(initial_data)
        approved=Path(directory)/"approved.lua"
        approved.write_bytes(approved_data)
        harmony=Path(directory)/"harmony.lua"
        harmony.write_bytes(harmony_data)
        live=Path(directory)/"live.lua"
        live.write_bytes(live_data)
        current=Path(directory)/"current.lua"
        current.write_bytes(current_data)
        refinement=Path(directory)/"refinement.lua"
        refinement.write_bytes(refinement_data)
        # Execute exact public primitive bodies, with lower renderer services isolated.
        # This is not a full client/window engine or proof of rendering.
        bodies = []
        complete = re.search(r"^function WSkin\.CompleteSetup\(.*?^end\s*$",engine.decode("utf-8-sig"),re.M|re.S)
        apply_button = re.search(r"^local function ApplyButton\(.*?^end\s*$",engine.decode("utf-8-sig"),re.M|re.S)
        assert complete and apply_button
        bodies.extend((complete.group(),apply_button.group()))
        for name in ("Panel", "EditBox", "Checkbox", "Dropdown", "Button"):
            match = re.search(r"^function WSkin\." + name + r"\(.*?^end\s*$",
                              engine.decode("utf-8-sig"), re.M | re.S)
            assert match, name
            bodies.append(match.group())
        primitives = Path(directory) / "primitives.lua"
        primitives.write_text("""
local WSkin={White=function(f)f:SetTextColor(1,1,1)end}
local Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92,accR=.8,accG=.3,accB=.2}
local data=setmetatable({},{__mode="k"})
local function GetFFD(f)if not data[f]then data[f]={}end;return data[f]end
local setupInProgress=setmetatable({},{__mode="k"})
local registered=setmetatable({},{__mode="k"})
local function Register(f,keep)registered[f]=keep end
local function TrackControl()end
local function FadeRegions(f,keep)
 for _,r in ipairs({f:GetRegions()})do
  if r:GetObjectType()=="Texture"and not(keep and keep[r])then r:SetAlpha(0)end
 end
end
local function SolidTex(f,layer,...)local t=f:CreateTexture(nil,layer);t:SetColorTexture(...);return t end
local function AddBorder(f)
 local d=GetFFD(f);if d.border then return end
 local b=CreateFrame("Frame",nil,f);b.euiDecoration=true;b:SetFrameLevel(f:GetFrameLevel()+1)
 b:SetBackdrop({bgFile="",edgeFile="edge"});b:CreateTexture(nil,"BACKGROUND"):SetTexture("edge")
 d.border=b
end
local function ButtonBorder(f)AddBorder(f)end
function WSkin.TestRestrip(f)FadeRegions(f,registered[f])end
""" + "\n".join(bodies) + "\nreturn WSkin\n", encoding="utf-8")
        toc = (source / "LFG - How It Should Be.toc").read_text(encoding="utf-8-sig")
        assert "## Version: 1.9.24" in toc and "## Interface: 16001" in toc
        files = {p.relative_to(source).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
                 for p in sorted(source.rglob("*")) if p.is_file()}
        results = []
        for theme in ("original", "dark", "classic"):
            for trial in range(args.trials if theme == "original" else 1):
                for mode in ("native", "initial", "approved", "live", "current", "refinement", "skin"):
                    # Five matched trials concern native/810df14/candidate.
                    # Historical pre-overhaul controls retain one correctness
                    # run per profile plus their independent negative tests.
                    if trial and mode in ("initial", "approved", "live", "current"):
                        continue
                    env = dict(os.environ, LFGHISB_SOURCE=str(source), LFGHISB_THEME=theme,
                               LFGHISB_EUI_PRIMITIVES=str(primitives),
                               LFGHISB_NATIVE="1" if mode == "native" else "0")
                    if mode=="initial":
                        env.update(LFGHISB_ADAPTER=str(initial),LFGHISB_INITIAL="1")
                    if mode=="approved":
                        env.update(LFGHISB_ADAPTER=str(approved),LFGHISB_PREHARMONY="1",LFGHISB_PRECREATION="1")
                    if mode=="live":
                        env.update(LFGHISB_ADAPTER=str(live),LFGHISB_PRELIVE="1",LFGHISB_PRECOHESIVE="1")
                    if mode=="current":
                        env.update(LFGHISB_ADAPTER=str(current),LFGHISB_PRECOHESIVE="1")
                    if mode=="refinement":env["LFGHISB_ADAPTER"]=str(refinement)
                    run = subprocess.run([sys.executable, __file__, "--worker"], env=env,
                                         capture_output=True, text=True, timeout=180, cwd=ROOT)
                    logname = f"{theme}-{mode}-{trial}.log"
                    (out / logname).write_text(run.stdout + run.stderr, encoding="utf-8")
                    if run.returncode:
                        raise RuntimeError(f"{logname}: {run.stdout[-3000:]}\n{run.stderr[-3000:]}")
                    assert "PASS actual source lifecycle stress" in run.stdout
                    metrics = {}
                    resources = None
                    for line in run.stdout.splitlines():
                        if line.startswith("METRIC "):
                            _, name, ms, heap, retained = line.split()
                            metrics[name] = dict(ms=float(ms), heap_delta_kib=float(heap),
                                                 settled_delta_kib=float(retained))
                        if line.startswith("RESOURCES "):
                            values = line.split()[1:]
                            resources = dict(zip(("objects", "textures", "fonts", "hooks", "settled_growth_kib"),
                                                 map(float, values)))
                        if line.startswith("FRAMES ") and resources is not None:
                            resources["frames"]=int(line.split()[1])
                    results.append(dict(theme=theme, mode=mode, trial=trial,
                                        metrics=metrics, resources=resources))
        env = dict(os.environ, LFGHISB_SOURCE=str(source), LFGHISB_THEME="original",
                   LFGHISB_EUI_PRIMITIVES=str(primitives), LFGHISB_NATIVE="0", LFGHISB_LATE="1")
        late = subprocess.run([sys.executable, __file__, "--worker"], env=env,
                              capture_output=True, text=True, timeout=180, cwd=ROOT)
        (out / "late-activation.log").write_text(late.stdout + late.stderr, encoding="utf-8")
        assert late.returncode == 0, late.stdout + late.stderr
        late_env=dict(env,LFGHISB_CREATION_LATE="1")
        late=subprocess.run([sys.executable,__file__,"--worker"],env=late_env,capture_output=True,text=True,timeout=180,cwd=ROOT)
        (out/"late-creation.log").write_text(late.stdout+late.stderr,encoding="utf-8")
        assert late.returncode==0,late.stdout+late.stderr
        for theme in ("original","dark","classic"):
            disabled_env=dict(env,LFGHISB_NATIVE="1",LFGHISB_REGISTER_ONLY="1",LFGHISB_THEME=theme)
            disabled=subprocess.run([sys.executable,__file__,"--worker"],env=disabled_env,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"{theme}-disabled.log").write_text(disabled.stdout+disabled.stderr,encoding="utf-8")
            assert disabled.returncode==0,disabled.stdout+disabled.stderr
        negative_env=dict(env,LFGHISB_ADAPTER=str(initial),LFGHISB_PRECREATION="1")
        negative_env.pop("LFGHISB_INITIAL",None)
        negative=subprocess.run([sys.executable,__file__,"--worker"],env=negative_env,
                                capture_output=True,text=True,timeout=180,cwd=ROOT)
        (out/"negative-initial.log").write_text(negative.stdout+negative.stderr,encoding="utf-8")
        assert negative.returncode!=0 and "opaque cover must remain on raised panel" in negative.stderr
        print("PASS negative regression: initial f92eeb1 fails raised-cover invariant; candidate passes")
        negative_env["LFGHISB_ADAPTER"]=str(harmony)
        for case,message in {
            "filter":"owned filter brown centre must be replaced",
            "refresh":"completed owned refresh repairs initially hidden source icon",
            "header":"upper header cover preserves source masking layer",
        }.items():
            negative_env["LFGHISB_HARMONY_CASE"]=case
            negative=subprocess.run([sys.executable,__file__,"--worker"],env=negative_env,
                                    capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"negative-approved-{case}.log").write_text(negative.stdout+negative.stderr,encoding="utf-8")
            assert negative.returncode!=0 and message in negative.stderr,negative.stdout+negative.stderr
        print("PASS negative harmonization regressions: df056c8 fails filter fill, hidden refresh and upper-mask layer; candidate passes")
        negative_env["LFGHISB_ADAPTER"]=str(approved)
        negative_env.pop("LFGHISB_PRECREATION",None)
        negative_env.pop("LFGHISB_HARMONY_CASE",None)
        negative_env["LFGHISB_PRELIVE"]="1"  # Isolate this older creation failure; Who has its own negative below.
        negative=subprocess.run([sys.executable,__file__,"--worker"],env=negative_env,capture_output=True,text=True,timeout=180,cwd=ROOT)
        (out/"negative-creation-1065988.log").write_text(negative.stdout+negative.stderr,encoding="utf-8")
        assert negative.returncode!=0 and "creation source BACKGROUND/7 requires opaque EUI replacement" in negative.stderr,negative.stdout+negative.stderr
        print("PASS negative creation regression: 1065988 fails source art coverage; candidate passes")
        for case,message in {"who":"Who native backing atlas must have matched replacement",
                             "refresh":"owned refresh icon recognition must accept rendered 16px size",
                             "header":"source-verified owned header"}.items():
            check=dict(env,LFGHISB_ADAPTER=str(live))
            if case!="who":check.update(LFGHISB_PRELIVE="1",LFGHISB_PRECISION=case)
            negative=subprocess.run([sys.executable,__file__,"--worker"],env=check,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"negative-live-{case}.log").write_text(negative.stdout+negative.stderr,encoding="utf-8")
            assert negative.returncode!=0 and message in negative.stderr,negative.stdout+negative.stderr
        for theme in ("original","dark","classic"):
            check=dict(env,LFGHISB_THEME=theme,LFGHISB_PRECISION="1")
            positive=subprocess.run([sys.executable,__file__,"--worker"],env=check,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"{theme}-live-precision.log").write_text(positive.stdout+positive.stderr,encoding="utf-8")
            assert positive.returncode==0,positive.stdout+positive.stderr
        print("PASS negative live precision and actual Who coverage: e4c305b fails; candidate passes all profiles")
        # Replay the exact reported opacity contract separately from ordinary
        # matched timings. This is a client-observation model, not a C renderer.
        for case,extra,message in (
            ("opacity",dict(LFGHISB_OPACITY_RECOVERY="1"),"refresh must restore creation replacement region opacity, not only its color"),
            ("alpha",dict(LFGHISB_ALPHA_REFUSAL="1",LFGHISB_PRELIVE="1"),"source creation background must be invisible when SetAlpha(0) does not take effect"),
            ("decor",dict(LFGHISB_CREATION_DECOR="1"),"raised creation divider must not retain gold decoration"),
            ("who",{},"Who columns are sort labels, not framed action buttons"),
        ):
            check=dict(env,LFGHISB_ADAPTER=str(current),**extra)
            if case!="who":check["LFGHISB_PRECOHESIVE"]="1"
            negative=subprocess.run([sys.executable,__file__,"--worker"],env=check,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"negative-current-{case}.log").write_text(negative.stdout+negative.stderr,encoding="utf-8")
            assert negative.returncode!=0 and message in negative.stderr,negative.stdout+negative.stderr
        for theme in ("original","dark","classic"):
            check=dict(env,LFGHISB_THEME=theme,LFGHISB_ALPHA_REFUSAL="1",LFGHISB_OPACITY_RECOVERY="1",LFGHISB_CREATION_DECOR="1")
            positive=subprocess.run([sys.executable,__file__,"--worker"],env=check,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"{theme}-live-alpha-contract.log").write_text(positive.stdout+positive.stderr,encoding="utf-8")
            assert positive.returncode==0,positive.stdout+positive.stderr
        print("PASS 87202c7 negative opacity/alpha/decor/Who regressions; candidate passes the observed contract in all profiles")
        for case,message in {
            "art":"category artwork must fill its inner button rectangle",
            "header":"EUI role header uses neutral native atlas below role controls",
            "footer":"footer active text is EUI white",
            "checks":"role checkboxes preserve native EUI checkmark artwork",
        }.items():
            check=dict(env,LFGHISB_ADAPTER=str(refinement),LFGHISB_CREATION_POLISH_CASE=case)
            negative=subprocess.run([sys.executable,__file__,"--worker"],env=check,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"negative-creation-refinement-{case}.log").write_text(negative.stdout+negative.stderr,encoding="utf-8")
            assert negative.returncode!=0 and message in negative.stderr,negative.stdout+negative.stderr
        for theme in ("original","dark","classic"):
            check=dict(env,LFGHISB_THEME=theme,LFGHISB_CREATION_POLISH_CASE="all",LFGHISB_ALPHA_REFUSAL="1")
            positive=subprocess.run([sys.executable,__file__,"--worker"],env=check,capture_output=True,text=True,timeout=180,cwd=ROOT)
            (out/f"{theme}-creation-refinement.log").write_text(positive.stdout+positive.stderr,encoding="utf-8")
            assert positive.returncode==0,positive.stdout+positive.stderr
        print("PASS negative 810df14 artwork/header/footer/checkmark cases; refinement passes all profiles and observed alpha contract")
        summary = {}
        for mode in ("native", "initial", "approved", "live", "current", "refinement", "skin"):
            rows = [r for r in results if r["theme"] == "original" and r["mode"] == mode]
            summary[mode] = {}
            for name in rows[0]["metrics"]:
                values = [r["metrics"][name]["ms"] for r in rows]
                summary[mode][name] = dict(median_ms=statistics.median(values), min_ms=min(values),
                                          max_ms=max(values))
        report = dict(source_url=URL, archive_sha256=SHA, source_files=files,
                      candidate_adapter_sha256=candidate_hash,
                      eui_revision=EUI_REV, eui_engine_sha256=EUI_SHA,
                      listing_reference_revision=LISTING_REF_REV, listing_reference_sha256=LISTING_REF_SHA,
                      initial_revision=INITIAL_REV, initial_adapter_sha256=INITIAL_SHA,
                      approved_revision=APPROVED_REV, approved_adapter_sha256=APPROVED_SHA,
                      live_revision=LIVE_REV, live_adapter_sha256=LIVE_SHA,
                      current_revision=CURRENT_REV, current_adapter_sha256=CURRENT_SHA,
                      refinement_revision=REFINEMENT_REV, refinement_adapter_sha256=REFINEMENT_SHA,
                      methodology="Fresh Lua 5.4 states; actual owned constructors/data methods; isolated native and public styling APIs; hosted CPU, not rendering/FPS/taint.",
                      summary=summary, trials=results)
        (out / "results.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        assert hashlib.sha256(candidate_path.read_bytes()).hexdigest()==candidate_hash, "Adapter changed during matched trials"
        print(json.dumps(summary, indent=2))
        print("PASS exact source, three native themes, matched trials and bounded resources")

if __name__ == "__main__":
    main()
