"""Final release audit: five fresh hosted states per adapter, never WoW FPS."""
import os,json,statistics,subprocess
from pathlib import Path
from urllib.request import urlopen
released=Path("/tmp/rarescanner-release-1.6.9.lua")
released.write_bytes(urlopen("https://raw.githubusercontent.com/oopsie-glitch/EUI-AddonSkins/5648e521a89d4715128aaf7fa3c7427790203b5e/EUIAddonSkins/Skins/RareScanner.lua",timeout=30).read())
for label,adapter in (("published_v1.6.9",str(released)),("candidate","EUIAddonSkins/Skins/RareScanner.lua")):
 trials={}
 for trial in range(5):
  env=dict(os.environ,RS_CHILD="1",RS_BENCH="1",RS_FINAL_AUDIT="1",RARESCANNER_ADAPTER=adapter)
  result=subprocess.run(["python3","scripts/benchmark_rarescanner.py"],env=env,capture_output=True,text=True)
  assert result.returncode==0,result.stderr
  for line in result.stdout.splitlines():
   if line.startswith("RS_INVENTORY "): print("FINAL_INVENTORY",label,line)
   if not line.startswith(("RS_STAGE ","RS_BENCH ","RS_ALLOC ")):continue
   category,workload,*values=line.split()
   entry={k:float(v) for k,v in (s.split("=") for s in values)}
   trials.setdefault((category,workload),[]).append(entry)
 for (category,workload),values in trials.items():
  assert len(values)==5
  print("FINAL_MEDIAN",label,category,workload,json.dumps({key:statistics.median(v[key] for v in values) for key in values[0]}))
