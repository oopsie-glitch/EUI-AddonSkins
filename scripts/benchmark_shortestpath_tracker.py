"""Five fresh source-backed Lua states per configuration. No client FPS inference."""
import json,os,statistics,subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
env=dict(os.environ,EUI_TEST_ROOT=str(root),SPF_TRACKER_SOURCE="/tmp/spf-tracker-155",SPF_TRACKER_CORE="/tmp/spf-tracker-core-179",SPF_TRACKER_NATIVE="/tmp/spf-tracker-native")
baseline=os.getenv("SPF_BENCH_BASELINE","/tmp/spf-layout-approved.lua")
all_trials={}
for name,mode,skin in (("native","native",baseline),("approved","baseline",baseline),("corrected","candidate",str(root/"EUIAddonSkins/Skins/ShortestPathForeverTracker.lua"))):
    trials=[]
    for trial in range(5):
        e=dict(env,SPF_BENCH_MODE=mode,SPF_LAYOUT_SKIN=skin)
        r=subprocess.run(["luajit","-joff","tests/shortestpath_tracker_benchmark.lua"],cwd=root,env=e,capture_output=True,text=True,check=True)
        data={}
        for line in r.stdout.splitlines():
            if line.startswith("TRACKER_BENCH "):
                _,workload,*fields=line.split();data[workload]={k:float(v)for k,v in (f.split("=",1)for f in fields)}
        assert "resources"in data,r.stdout[-2000:]
        trials.append(data)
        print("Completed tracker benchmark",name,trial+1,flush=True)
    all_trials[name]=trials
summary={}
for name,trials in all_trials.items():
    summary[name]={}
    for workload,fields in trials[0].items():
        summary[name][workload]={}
        for field in fields:
            values=[t[workload][field]for t in trials];m=statistics.median(values)
            summary[name][workload][field]={"median":m,"min":min(values),"max":max(values),"mad":statistics.median(abs(v-m)for v in values)}
Path("shortestpath-tracker-audit.json").write_text(json.dumps({"trials":all_trials,"summary":summary},indent=2)+"\n")
print("SPF_TRACKER_FINAL_JSON",json.dumps(summary,sort_keys=True))
