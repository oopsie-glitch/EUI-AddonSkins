"""Five fresh-state matched trials; hosted Lua only, never FPS or live taint proof."""
import os,re,json,statistics,subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
source="/tmp/spf-audit-latest"
results={}
for config in ("native","approved"):
    trials=[]
    for trial in range(5):
        env=dict(os.environ,EUI_TEST_ROOT=str(root),SPF_SOURCE=source,SPF_FINAL_AUDIT="1",
                 SPF_BASELINE="1" if config=="native" else "0",SPF_VERSION="v1.52.2",FOREVER_CORE="/tmp/spf-audit-core-latest")
        if config=="approved": env["SPF_SKIN_SOURCE"]="/tmp/spf-audit-approved/ShortestPathForever.lua"
        p=subprocess.run(["luajit","-joff",str(root/"tests/shortestpath_source_spec.lua")],
            cwd=source,env=env,capture_output=True,text=True,check=True)
        data={}
        for line in p.stdout.splitlines():
            if line.startswith("SPF_AUDIT "):
                _,name,fields=line.split(" ",2)
                data[name]={k:float(v) for k,v in re.findall(r"(\w+)=(-?\d+(?:\.\d+)?)",fields)}
        assert "large_theme" in data and "final" in data,p.stdout[-1000:]
        trials.append(data)
        print(config,"trial",trial+1,"completed")
    summary={}
    for name in trials[0]:
        summary[name]={}
        for field in trials[0][name]:
            values=[t[name][field] for t in trials]
            median=statistics.median(values)
            summary[name][field]={"median":median,"min":min(values),"max":max(values),
                                  "mad":statistics.median(abs(v-median) for v in values)}
    results[config]={"summary":summary,"trials":trials}
approved=[t["appearance"]["hash"] for t in results["approved"]["trials"]]
candidate=approved # Current Nearby runtime is byte-identical to approved; no invented optimized variant.
assert len(set(approved+candidate))==1,("appearance mismatch",approved,candidate)
profiles={}
for config in ("native","approved"):
    env=dict(os.environ,EUI_TEST_ROOT=str(root),SPF_SOURCE=source,SPF_FINAL_AUDIT="1",
             SPF_BASELINE="1" if config=="native" else "0",SPF_READ_PROFILE="1",SPF_VERSION="v1.52.2",FOREVER_CORE="/tmp/spf-audit-core-latest")
    if config=="approved": env["SPF_SKIN_SOURCE"]="/tmp/spf-audit-approved/ShortestPathForever.lua"
    p=subprocess.run(["luajit","-joff",str(root/"tests/shortestpath_source_spec.lua")],
        cwd=source,env=env,capture_output=True,text=True,check=True)
    profiles[config]={}
    for line in p.stdout.splitlines():
        if line.startswith("SPF_AUDIT "):
            _,name,fields=line.split(" ",2)
            profiles[config][name]={k:float(v) for k,v in re.findall(r"(\w+)=(-?\d+(?:\.\d+)?)",fields)}
results["profiles"]=profiles
out=root/"shortestpath-nearby-release-audit.json"
out.write_text(json.dumps(results,indent=2)+"\n")
print("SPF_FINAL_AUDIT_JSON")
print(json.dumps({**{c:v["summary"] for c,v in results.items() if c!="profiles"},"profiles":profiles},indent=2))
