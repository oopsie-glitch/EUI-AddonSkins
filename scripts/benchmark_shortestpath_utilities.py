"""Five fresh-state trials; interleaved configs, hosted LuaJIT interpreter, never in-game CPU/FPS."""
import os,subprocess,json,statistics
from pathlib import Path
root=Path.cwd()
rows={}
for kind in ("stops","farm"):
    samples={mode:[] for mode in ("native","before","skin")}
    for trial in range(5):
        for mode in ("native","before","skin"):
            env=dict(os.environ,EUI_TEST_ROOT=str(root),SPF_UTILITIES_SOURCE="/tmp/spf-utility-1520",
                     FOREVER_CORE="/tmp/spf-utility-core-181",SPF_UTILITIES_NATIVE="/tmp/spf-utility-native",
                     SPF_UTILITIES_MODE="native" if mode=="native" else "skin",
                     SPF_UTILITIES_KIND=kind,SPF_UTILITIES_CASE="early",SPF_UTILITIES_BENCH="1")
            if mode=="before": env.update(SPF_UTILITIES_SKIN="/tmp/spf-utility-before.lua",SPF_UTILITIES_HISTORIC="1")
            run=subprocess.run(["luajit",str(root/"tests/shortestpath_utilities_spec.lua")],
                cwd=env["SPF_UTILITIES_SOURCE"],env=env,capture_output=True,text=True)
            assert run.returncode==0,run.stderr[-3000:]+run.stdout[-1500:]
            samples[mode].append(json.loads(next(x.removeprefix("METRICS ") for x in run.stdout.splitlines() if x.startswith("METRICS "))))
    rows[kind]={}
    for mode,trials in samples.items():
        summary={}
        for key,value in trials[0].items():
            if isinstance(value,dict):
                summary[key]={m:{"median":statistics.median(s[key][m] for s in trials),
                                  "min":min(s[key][m] for s in trials),"max":max(s[key][m] for s in trials)} for m in value}
            elif isinstance(value,(int,float)):
                summary[key]={"median":statistics.median(s[key] for s in trials),
                              "min":min(s[key] for s in trials),"max":max(s[key] for s in trials)}
        rows[kind][mode]=summary
Path("shortestpath-utilities-initial.json").write_text(json.dumps(rows,indent=2)+"\n")
print(json.dumps(rows,indent=2))
