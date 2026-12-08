"""Five fresh-process trials; initial visual-pass measurements, not live WoW/FPS or final module audit."""
import os,subprocess,re,json,statistics
from urllib.request import urlopen
from pathlib import Path
root=Path.cwd()
rows={}
baseline=Path("/tmp/spf-compass-approved.lua")
with urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/e6d9f89fde73cf82580987e840efadd900605eb4/EUIAddonSkins/Skins/ShortestPathForeverCompass.lua",timeout=40) as r:
    baseline.write_bytes(r.read())
for label in ("native","approved","refined"):
    mode="native" if label=="native" else "skin"
    samples=[]
    for trial in range(5):
        env=dict(os.environ,EUI_TEST_ROOT=str(root),SPF_COMPASS_SOURCE="/tmp/spf-compass-1520",
                 FOREVER_CORE="/tmp/spf-compass-core-181",SPF_COMPASS_NATIVE="/tmp/spf-compass-native",
                 SPF_COMPASS_MODE=mode,SPF_COMPASS_CASE="early",SPF_COMPASS_BENCH="1")
        if label=="approved": env.update(SPF_COMPASS_BASELINE="1",SPF_COMPASS_SKIN=str(baseline))
        run=subprocess.run(["luajit",str(root/"tests/shortestpath_compass_spec.lua")],
            cwd="/tmp/spf-compass-157",env=env,capture_output=True,text=True)
        assert run.returncode==0,run.stderr[-3000:]+run.stdout[-1500:]
        metric=next(x for x in run.stdout.splitlines() if x.startswith("METRIC "))
        values={k:float(v) for k,v in re.findall(r"([A-Za-z0-9_]+)=(-?[0-9.]+)",metric)}
        samples.append(values)
    keys=samples[0]
    rows[label]={k:{"median":statistics.median(s[k] for s in samples),
                   "min":min(s[k] for s in samples),"max":max(s[k] for s in samples)} for k in keys}
Path("shortestpath-compass-initial.json").write_text(json.dumps(rows,indent=2)+"\n")
print(json.dumps(rows,indent=2))
