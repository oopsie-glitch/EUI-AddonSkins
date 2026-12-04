"""Five independent fresh-state source-fixture trials; hosted Lua, not in-game CPU/FPS."""
import os,subprocess,json,statistics
from pathlib import Path
root=Path.cwd()
rows={}
for kind in ("stops","farm"):
    rows[kind]={}
    for mode in ("native","skin"):
        samples=[]
        for trial in range(5):
            env=dict(os.environ,EUI_TEST_ROOT=str(root),SPF_UTILITIES_SOURCE="/tmp/spf-utility-1520",
                     FOREVER_CORE="/tmp/spf-utility-core-181",SPF_UTILITIES_NATIVE="/tmp/spf-utility-native",
                     SPF_UTILITIES_MODE=mode,SPF_UTILITIES_KIND=kind,SPF_UTILITIES_CASE="early")
            run=subprocess.run(["luajit",str(root/"tests/shortestpath_utilities_spec.lua")],
                cwd=env["SPF_UTILITIES_SOURCE"],env=env,capture_output=True,text=True)
            assert run.returncode==0,run.stderr[-3000:]+run.stdout[-1500:]
            samples.append(json.loads(next(x.removeprefix("METRICS ") for x in run.stdout.splitlines() if x.startswith("METRICS "))))
        summary={}
        for key,value in samples[0].items():
            if isinstance(value,dict):
                summary[key]={m:{"median":statistics.median(s[key][m] for s in samples),
                                  "min":min(s[key][m] for s in samples),"max":max(s[key][m] for s in samples)} for m in value}
            elif isinstance(value,(int,float)):
                summary[key]={"median":statistics.median(s[key] for s in samples),
                              "min":min(s[key] for s in samples),"max":max(s[key] for s in samples)}
        rows[kind][mode]=summary
Path("shortestpath-utilities-initial.json").write_text(json.dumps(rows,indent=2)+"\n")
print(json.dumps(rows,indent=2))
