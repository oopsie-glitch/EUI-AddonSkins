"""Fetch pinned read-only audit sources privately; never print upstream source."""
from pathlib import Path
from urllib.request import urlopen
import runpy,hashlib,shutil
BASE="ad328f9d4426e5ea75520b55684b566231157493"
# Existing scripts retain the published-byte and historic source tests.
for file in ("fetch_shortestpath_source.py","fetch_shortestpath_tracker_source.py",
             "fetch_shortestpath_compass_source.py","fetch_shortestpath_utilities_source.py"):
    result=runpy.run_path("scripts/"+file)
archive=result["archive"]
spf=archive("cjber/shortest-path-forever","5fe7e00464c561129e9325fa54831a4fa2332a6e","/tmp/spf-audit-latest")
core=archive("cjber/forever-core","8c1afe641fb699b592c90810886b9b0e8ecf2165","/tmp/spf-audit-core-latest")
# Nearby's deterministic helper/code fixtures are test-only, never packaged.
for name in ("client-input.xml","client-checkbox.xml","eui-engine.lua","eui-packs.lua","QuestMapFrame.xml",
             "MinimalScrollBar.xml","OribosScrollBar.xml","ScrollBar.lua","InputBoxTemplates.lua"):
    shutil.copyfile(Path("/tmp/spf-nearby-source")/name,spf/name)
baseline=Path("/tmp/spf-audit-approved");baseline.mkdir(exist_ok=True)
for name in ("ShortestPathForever","ShortestPathForeverTracker","ShortestPathForeverCompass","ShortestPathForeverUtilities"):
    file=f"EUIAddonSkins/Skins/{name}.lua"
    with urlopen(f"https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/{BASE}/{file}",timeout=40) as r: data=r.read()
    (baseline/(name+".lua")).write_bytes(data)
    if name!="ShortestPathForeverUtilities":
        assert Path(file).read_bytes()==data,"approved runtime changed unexpectedly: "+name
    else:
        candidate=Path(file).read_text()
        start=candidate.index('            local api=_G.ShortestPathForever and _G.ShortestPathForever.API')
        end=candidate.index('            Discover()',start)
        candidate=candidate[:start]+candidate[end:]
        candidate=candidate.replace('local bound, queued, recovering, apiBound = false,false,false,false','local bound, queued, recovering = false,false,false')
        assert candidate==data.decode(),"non-discovery utility runtime changed"
    print("Approved runtime baseline",name,hashlib.sha256(data).hexdigest())
journey=(spf/"UI/JourneyStops.lua").read_text()
assert 'controller:Attach(refresh)' in journey and journey.index('controller:Attach(refresh)')>journey.index('window:SetScript("OnShow"')
assert journey.index('window:SetScript("OnShow"')>journey.index('Button(L["Close"]')
assert 'content:SetHeight(math.max(288, #displayed * 28))' in journey
farming=(spf/"UI/Farming.lua").read_text()
assert 'ticker = C_Timer.NewTicker(0.5, Paint)' in farming
assert 'list:SetHeight(listHeight)' in farming
api=(spf/"Core/API.lua").read_text();assert "API.Subscribe = hub.Subscribe" in api
hub=(core/"Core/APIKit.lua").read_text()
assert "local function Subscribe(callback)" in hub and "subscription.callback = nil" in hub
tracker=(spf/"UI/Tracker.lua").read_text()
assert tracker.index("SetLineMark(line, RowMark(row))")>tracker.index("block:AddObjective(row.key")
print("Latest SPF 1.52.2 / Core 1.18.2 reviewed contracts confirmed")

# Confirm current published packages match the reviewed source plus the exact official host wrapper.
from zipfile import ZipFile
from io import BytesIO
import ast
for folder,version,path,files in (
 ("ShortestPathForever","v1.52.2",spf,("UI/ServicesPanel.lua","UI/Tracker.lua","UI/Compass.lua","UI/JourneyStops.lua","UI/Farming.lua","UI/Arrow.lua")),
 ("ForeverCore","v1.18.2",core,("UI/TrackerSection.lua","UI/TrackerHost.lua","Core/APIKit.lua"))):
    with urlopen(f"https://github.com/cjber/{'shortest-path-forever' if folder=='ShortestPathForever' else 'forever-core'}/releases/download/{version}/{folder}-{version}-forever.zip",timeout=120) as r:
        packed=r.read()
    constants={}
    embed=path/"tools/forever_tools/embed.py"
    if embed.is_file():
        for node in ast.parse(embed.read_text()).body:
            if isinstance(node,ast.Assign) and len(node.targets)==1 and isinstance(node.targets[0],ast.Name) and node.targets[0].id in ("HEADER","FOOTER"):
                constants[node.targets[0].id]=ast.literal_eval(node.value)
    normalize=lambda x:x.replace(b"\r\n",b"\n")
    with ZipFile(BytesIO(packed)) as z:
        toc=z.read(folder+"/"+folder+".toc").decode()
        assert "## Version: "+version in toc or "## Version: "+version.removeprefix("v") in toc
        for file in files:
            actual=normalize(z.read(folder+"/"+file));reviewed=normalize((path/file).read_bytes())
            expected=reviewed
            if actual!=reviewed and folder=="ShortestPathForever" and set(constants)=={"HEADER","FOOTER"}:
                expected=constants["HEADER"]+reviewed+constants["FOOTER"]
            elif actual!=reviewed and folder=="ForeverCore":
                producer=(path/"tools/build_embedded_core.py").read_text()
                assert 'b"local _, host = ...\\nhost.ForeverCoreCopy:Define(function(...)\\n" + data + b"\\nend)\\n"' in producer
                expected=b"local _, host = ...\nhost.ForeverCoreCopy:Define(function(...)\n"+reviewed+b"\nend)\n"
            if actual!=expected:
                print("Package transform diagnostic",folder,file,"bytes",len(actual),len(reviewed),"body_offset",actual.find(reviewed),"constants",sorted(constants))
                # Print only structural prefix/suffix lengths, never upstream source.
                before=0
                while before<min(len(actual),len(reviewed)) and actual[before]==reviewed[before]: before+=1
                suffix=0
                while suffix<min(len(actual),len(reviewed))-before and actual[-suffix-1]==reviewed[-suffix-1]: suffix+=1
                print("Common prefix/suffix byte counts",before,suffix)
            assert actual==expected,"packaged source differs from reviewed body/wrapper: "+folder+"/"+file
    print("Verified published package",folder,version,hashlib.sha256(packed).hexdigest())
