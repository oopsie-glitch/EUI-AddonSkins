"""Identical source-backed workloads in five fresh LuaJIT states per configuration."""
import json, os, re, statistics, subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[1]
results={}
for configuration in ("native","previous","skinned"):
    baseline=configuration=="native"
    trials=[]
    for _ in range(5):
        env=dict(os.environ, EUI_TEST_ROOT=str(root), SPF_SOURCE="/tmp/spf-nearby-source",
                 SPF_BASELINE="1" if baseline else "0", SPF_PERF="1")
        if configuration=="previous":
            env.update(SPF_SKIN_SOURCE="/tmp/spf-nearby-source/previous-eui-skin.lua",SPF_COMPARE_PREVIOUS="1")
        result=subprocess.run(["luajit","-joff",str(root/"tests/shortestpath_source_spec.lua")],
            cwd="/tmp/spf-nearby-source",env=env,text=True,capture_output=True,check=True)
        line=next(x for x in result.stdout.splitlines() if x.startswith("SPF_BENCH"))
        trials.append({k:float(v) for k,v in re.findall(r"(\w+)=(-?\d+(?:\.\d+)?)",line)})
    results[configuration]={k:statistics.median(t[k] for t in trials) for k in trials[0]}
print("Five-trial JIT-disabled source-backed hosted medians (not WoW FPS/taint):")
print(json.dumps(results,indent=2))
(root/"shortestpath-benchmarks.json").write_text(json.dumps(results,indent=2)+"\n")
