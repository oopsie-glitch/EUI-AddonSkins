"""Matched five-trial source-fixture CPU/churn report. No live-client/FPS inference."""
import os,subprocess,json,re,statistics
from pathlib import Path
root=Path.cwd()
base=dict(os.environ,EUI_TEST_ROOT=str(root),FOREVER_CORE="/tmp/spf-audit-core-latest",
 SPF_TRACKER_SOURCE="/tmp/spf-audit-latest",SPF_TRACKER_CORE="/tmp/spf-audit-core-latest",SPF_TRACKER_NATIVE="/tmp/spf-tracker-native",
 SPF_COMPASS_SOURCE="/tmp/spf-audit-latest",SPF_COMPASS_NATIVE="/tmp/spf-compass-native",
 SPF_UTILITIES_SOURCE="/tmp/spf-audit-latest",SPF_UTILITIES_NATIVE="/tmp/spf-utility-native",
 SPF_SOURCE="/tmp/spf-audit-latest",SPF_VERSION="v1.52.2")
results={}
def run(file,env,cwd=None):
 p=subprocess.run(["luajit","-joff",str(root/file)],cwd=cwd or root,env=dict(base,**env),capture_output=True,text=True)
 assert p.returncode==0,p.stderr[-3000:]+p.stdout[-1500:]
 return p.stdout
def parse_kv(lines,prefix):
 d={}
 for line in lines.splitlines():
  if line.startswith(prefix):
   fields=line.split()
   if prefix=="TRACKER_BENCH ": key=fields[1];fields=fields[2:]
   else:key="workloads";fields=fields[2:]
   d[key]={k:float(v)for k,v in re.findall(r"([A-Za-z0-9_]+)=(-?[0-9.]+)"," ".join(fields))}
 return d
def summarize(trials):
 out={}
 for work,fields in trials[0].items():
  out[work]={}
  for field,value in fields.items():
   if not isinstance(value,(int,float)):continue
   v=[t[work][field]for t in trials];med=statistics.median(v)
   out[work][field]={"median":med,"min":min(v),"max":max(v),"mad":statistics.median(abs(x-med)for x in v)}
 return out
for component in ("tracker","compass","stops","farm"):
 configs=("native","approved","candidate") if component in ("stops","farm") else ("native","approved")
 collected={c:[]for c in configs}
 for trial in range(5):
  for config in configs:
   native=config=="native"
   if component=="tracker":
    text=run("tests/shortestpath_tracker_benchmark.lua",{"SPF_BENCH_MODE":"native" if native else "candidate",
     "SPF_LAYOUT_SKIN":"/tmp/spf-audit-approved/ShortestPathForeverTracker.lua"})
    metric=parse_kv(text,"TRACKER_BENCH ")
   elif component=="compass":
    text=run("tests/shortestpath_compass_spec.lua",{"SPF_COMPASS_MODE":"native" if native else "skin",
     "SPF_COMPASS_CASE":"early","SPF_COMPASS_BENCH":"1","SPF_COMPASS_SKIN":"/tmp/spf-audit-approved/ShortestPathForeverCompass.lua"},"/tmp/spf-audit-latest")
    metric=parse_kv(text,"METRIC ")
   else:
    extra={"SPF_UTILITIES_KIND":component,"SPF_UTILITIES_MODE":"native" if native else "skin",
     "SPF_UTILITIES_BENCH":"1","SPF_UTILITIES_CASE":"early"}
    if config=="approved":extra["SPF_UTILITIES_SKIN"]="/tmp/spf-audit-approved/ShortestPathForeverUtilities.lua"
    text=run("tests/shortestpath_utilities_spec.lua",extra,"/tmp/spf-audit-latest")
    raw=json.loads(next(l.removeprefix("METRICS ")for l in text.splitlines()if l.startswith("METRICS ")))
    metric={k:v for k,v in raw.items()if isinstance(v,dict)}
    metric["resources"]={k:v for k,v in raw.items()if isinstance(v,(int,float))}
   collected[config].append(metric)
  print("Completed matched audit trial",component,trial+1,flush=True)
 results[component]={c:{"summary":summarize(t),"trials":t}for c,t in collected.items()}
Path("shortestpath-cross-module-benchmarks.json").write_text(json.dumps(results,indent=2)+"\n")
print("CROSS_AUDIT_JSON",json.dumps({k:{c:v["summary"]for c,v in configs.items()}for k,configs in results.items()},sort_keys=True))
