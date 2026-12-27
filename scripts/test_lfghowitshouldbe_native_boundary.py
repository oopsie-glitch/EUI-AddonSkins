"""Native search/menu ownership contract; does NOT emulate WoW taint tracking."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import statistics
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
REV = "440c243e015489ff216f2f57a92530ee10643c2d"
BASE = f"https://raw.githubusercontent.com/Gethe/wow-ui-source/{REV}/Interface/AddOns/"
PINS = {
    "Blizzard_Menu/DropdownButton.lua": "dc68e281eb03d7f1c558ab3faad429686a4db8f4e87a52f8d7bab99cbd1b7116",
    "Blizzard_GroupFinder_VanillaStyle/Blizzard_LFGVanilla_Browse.lua": "03b8b23d2aa01c34751dfcfb75c876ffb5f25ac0c7db560c51b654264dc144d2",
}
BASELINE = "b45ba3ccf012c4da167246980945d8d55030f904"
BASELINE_SHA = "9b704bc7adaaa1f500a9d7ce976d3dca626e5d79de85482ea2cb22e99e3ae3e8"


def function(source, name):
    match = re.search(r"^function " + re.escape(name) + r"\(.*?^end\s*$", source, re.M | re.S)
    assert match, name
    return match.group()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--archive", type=Path)
    parser.add_argument("--sources", type=Path)
    parser.add_argument("--baseline", type=Path)
    parser.add_argument("--approved-adapter", type=Path)
    args = parser.parse_args()
    sys.path.insert(0, str(ROOT / "scripts"))
    import test_lfghowitshouldbe as target
    out = ROOT / "artifacts/lfghowitshouldbe"
    out.mkdir(parents=True, exist_ok=True)
    archive = args.archive.read_bytes() if args.archive else urllib.request.urlopen(target.URL).read()
    assert hashlib.sha256(archive).hexdigest() == target.SHA
    sources = {}
    for path, digest in PINS.items():
        data = (args.sources / path.replace("/", "_")).read_bytes() if args.sources else urllib.request.urlopen(BASE + path).read()
        assert hashlib.sha256(data).hexdigest() == digest, path
        sources[path] = data.decode("utf-8-sig")
    dropdown = sources["Blizzard_Menu/DropdownButton.lua"]
    browse = sources["Blizzard_GroupFinder_VanillaStyle/Blizzard_LFGVanilla_Browse.lua"]
    native = "DropdownButtonMixin={}; LFGBrowseCategoryDropdownMixin={}\n"
    for name in ("RegisterMenu", "SetupMenu", "GenerateMenu", "GetMenuDescription"):
        native += function(dropdown, "DropdownButtonMixin:" + name) + "\n"
    for name in ("SetupDropdown", "GetValue", "SetValue"):
        native += function(browse, "LFGBrowseCategoryDropdownMixin:" + name) + "\n"
    native += function(browse, "LFGBrowseCategoryButton_OnClick") + "\n"
    native += function(browse, "LFGBrowse_DoSearch") + "\n"
    contract = r'''
local phase,ns,S,module,MOCK,D,methods=...
if phase=="prepare"then
 function D:EnumerateElementDescriptions()return ipairs(self.children)end
 function D:AddInitializer(fn)self.initializers=self.initializers or{};table.insert(self.initializers,fn)end
 function D:AddResetter(fn)self.resetters=self.resetters or{};table.insert(self.resetters,fn)end
 function D:AddMenuResponseCallback()end
 function D:AddMenuChangedCallback()end
 function D:GetMinimumWidth()return self.minimumWidth end
 function D:SetMinimumWidth(v)self.minimumWidth=v end
 assert(loadfile("EUIAddonSkins/Menus.lua"))("EUIAddonSkins",ns)
 local prepare=ns.PreparePopupDescription
 BOUNDARY={nativeCalls=0,searches=0,nativeLists=0}
 ns.PreparePopupDescription=function(s,m,owner,d,opts)
  if LFGBrowseFrame and (owner==LFGBrowseFrame.CategoryDropdown or owner==LFGBrowseFrame.ActivityDropdown) then
   BOUNDARY.nativeCalls=BOUNDARY.nativeCalls+1
  end
  return prepare(s,m,owner,d,opts)
 end
 local bind=ns.BindPopupList
 ns.BindPopupList=function(s,m,owner,list,opts)
  if LFGBrowseFrame and (owner==LFGBrowseFrame.CategoryDropdown or owner==LFGBrowseFrame.ActivityDropdown)then
   BOUNDARY.nativeLists=BOUNDARY.nativeLists+1
  end
  return bind(s,m,owner,list,opts)
 end
 return
end
if phase=="native-setup"then
 -- Exact pinned native method bodies; renderer/services remain isolated.
 NATIVE_BODIES()
 securecallfunction=function(fn,...)return fn(...)end
 Menu={PopulateDescription=function(generator,owner,root)generator(owner,root)end}
 local f=LFGBrowseFrame.CategoryDropdown
 for k,v in pairs(DropdownButtonMixin)do f[k]=v end
 for k,v in pairs(LFGBrowseCategoryDropdownMixin)do f[k]=v end
 f.CreateDefaultRootMenuDescription=function()return setmetatable({children={}},D)end
 f.OnMenuAssigned=function()end
 f:Show()
 -- GenerateMenu's local wrapper in native source is preserved by extraction.
 C_LFGList.GetAvailableCategories=function()return {2,3}end
 C_ChatInfo={InChatMessagingLockdown=function()return false end}
 C_LFGList.GetLfgCategoryInfo=function(id)return {name=tostring(id)}end
 LFGUtil_GetFilteredActivities=function(id)return {id*10}end
 LFGBrowseFrame.ActivityDropdown.Reset=function(self)self.selectedValues={}end
 LFGBrowseFrame.UpdateResults=function()end
 C_LFGList.Search=function(category,filter,preferred,language,cross,advanced,activities)
  BOUNDARY.searches=BOUNDARY.searches+1
  assert(category==2 or category==3)
  assert(filter==0 and preferred==0 and language==nil and cross==false and advanced==nil)
  assert(activities[1]==category*10,"native search arguments preserved")
 end
 f:SetValue(2)
 BOUNDARY.register=f.RegisterMenu
 BOUNDARY.setup=f.SetupMenu
 BOUNDARY.activityRegister=LFGBrowseFrame.ActivityDropdown.RegisterMenu
 return
end
local f=LFGBrowseFrame.CategoryDropdown
local first=f:GetMenuDescription()
assert(first and #first.children==2)
-- Native SetSelected -> SetValue -> SetupDropdown -> GenerateMenu -> RegisterMenu
-- occurs synchronously BEFORE the native category callback calls Search.
local function cycle(i)
 LFGBrowseFrame.searching=false
 local e=f:GetMenuDescription().children[i%2+1]
 e.action(e.data)
end
for i=1,100 do cycle(i)end
collectgarbage("collect");local memory=collectgarbage("count")
local frames=#MOCK.frames
collectgarbage("stop");local time=os.clock()
for i=1,1000 do cycle(i)end
local elapsed=(os.clock()-time)*1000
local churn=collectgarbage("count")-memory
collectgarbage("restart");collectgarbage("collect")
print(string.format("BOUNDARY_METRIC %.6f %.6f %.6f %d",elapsed,churn,collectgarbage("count")-memory,#MOCK.frames-frames))
assert(BOUNDARY.searches==1100,"native category search path executed")
print("BOUNDARY_OBSERVATION native_description_calls="..BOUNDARY.nativeCalls)
assert(f.RegisterMenu==BOUNDARY.register,"native RegisterMenu must not gain an adapter hook")
assert(f.SetupMenu==BOUNDARY.setup,"native SetupMenu unchanged")
local activity=LFGBrowseFrame.ActivityDropdown
assert(activity.RegisterMenu==BOUNDARY.activityRegister,"native activity registration unchanged")
local activityRoot=setmetatable({children={}},D)
activityRoot:CreateCheckbox("activity",function()return true end,function()end,20)
activity:RegisterMenu(activityRoot)
assert(not activityRoot.children[1].initializers and not activityRoot.children[1].resetters,
 "native activity descriptions not enrolled")
assert(BOUNDARY.nativeCalls==0,"native search descriptions must never enter adapter menu styling")
EventRegistry:TriggerEvent("MenuProxy.OnShow",{GetOwnerRegion=function()return f end})
assert(BOUNDARY.nativeLists==0,"native popup list not enrolled by owner callback")
for _,e in ipairs(f:GetMenuDescription().children)do
 assert(not e.initializers and not e.resetters,"native description not mutated by our shared helper")
end
assert(f.Background:GetAlpha()==1 and f.Arrow:GetAlpha()==1,"native field art untouched")
-- Owned menus still use the real shared helper; this is not a blanket disable.
if module then
local own=LFGEnhancedOptionsFrame
local root=setmetatable({children={}},D)
local e=root:CreateCheckbox("owned",function()return true end,function()end,7)
ns.PreparePopupDescription(S,module,own,root,{compactChecks=true,modernChecks=true})
assert(#e.initializers==1 and #e.resetters==1)
assert(e.data==7 and e:IsSelected(),"selection model unchanged")
end
print("PASS native search ownership boundary: 1000 exact native responder paths; real shared helper isolated")
'''
    # GenerateMenu calls this file-local helper in the pinned native source.
    native = "local function PopulateDescription(self,generator,root)Menu.PopulateDescription(generator,self,root)end\n" + native
    contract = contract.replace("NATIVE_BODIES()", native)
    baseline = args.baseline.read_bytes() if args.baseline else urllib.request.urlopen(
        f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{BASELINE}/EUIAddonSkins/Skins/LFGHowItShouldBe.lua").read()
    assert hashlib.sha256(baseline).hexdigest()==BASELINE_SHA,"Baseline pin changed"
    approved=args.approved_adapter.read_bytes() if args.approved_adapter else urllib.request.urlopen(target.APPROVED_URL).read()
    assert hashlib.sha256(approved).hexdigest()==target.APPROVED_SHA
    with tempfile.TemporaryDirectory(prefix="native-boundary-", dir=out) as temp:
        temp = Path(temp)
        zpath = temp / "source.zip"
        zpath.write_bytes(archive)
        with zipfile.ZipFile(zpath) as z:
            for name in z.namelist():
                assert (temp/name).resolve().is_relative_to(temp.resolve())
            z.extractall(temp)
        cpath = temp / "contract.lua"
        cpath.write_text(contract, encoding="utf-8")
        bpath = temp / "baseline.lua"
        bpath.write_bytes(baseline)
        apath=temp/"approved.lua"
        apath.write_bytes(approved)
        outcomes = {}
        for mode in ("baseline", "approved", "candidate", "native"):
            env = dict(os.environ, LFGHISB_SOURCE=str(temp / "LFG - How It Should Be"),
                       LFGHISB_NATIVE_CONTRACT=str(cpath), LFGHISB_NATIVE="1" if mode=="native" else "0")
            if mode=="baseline": env["LFGHISB_ADAPTER"]=str(bpath)
            if mode=="approved": env["LFGHISB_ADAPTER"]=str(apath)
            trials=[]
            for trial in range(5):
                r=subprocess.run([sys.executable,str(ROOT/"scripts/test_lfghowitshouldbe.py"),"--worker"],
                                 cwd=ROOT,env=env,capture_output=True,text=True,timeout=180)
                (out/f"native-boundary-{mode}-{trial}.log").write_text(r.stdout+r.stderr,encoding="utf-8")
                if mode=="baseline":
                    assert r.returncode!=0 and "native RegisterMenu must not gain an adapter hook" in r.stderr,r.stdout+r.stderr
                else: assert r.returncode==0,r.stdout+r.stderr
                metric=re.search(r"BOUNDARY_METRIC ([\d.]+) ([\d.]+) (-?[\d.]+) (\d+)",r.stdout)
                assert metric,r.stdout+r.stderr
                trials.append(dict(zip(("ms_1000","churn_kib","retained_kib","new_frames"),map(float,metric.groups()))))
            values=[r["ms_1000"] for r in trials]
            outcomes[mode]={"trials":trials,"median_ms":statistics.median(values),"min_ms":min(values),"max_ms":max(values)}
    (out/"native-boundary.json").write_text(json.dumps(dict(native_revision=REV,pins=PINS,
        baseline=BASELINE,outcomes=outcomes,limit="Contract test; not WoW taint emulation or live safety certification"),indent=2)+"\n")
    print("PASS negative boundary regression: b45ba3c fails; candidate and native control pass")


if __name__=="__main__": main()
