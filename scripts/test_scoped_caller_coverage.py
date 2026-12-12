"""Exercise all scoped installers through their existing meaningful regression suites."""
import json,re,subprocess,sys
from pathlib import Path
p=Path("EUIAddonSkins/Scoped.lua");original=p.read_text()
ids=sorted(re.findall(r"ns.RegisterScopedSkin\([\"']([^\"']+)", "\n".join(f.read_text()for f in Path("EUIAddonSkins/Skins").glob("*.lua"))))
assert len(ids)==16,ids
needle="        local owner = module"
assert original.count(needle)==1
try:
 p.write_text(original.replace(needle,'        print("SCOPED_CALLER_ACTIVATED",id)\n'+needle))
 r=subprocess.run([sys.executable,"tests/run_lua.py"],capture_output=True,text=True,timeout=300)
finally:p.write_text(original)
print(r.stdout)
if r.returncode:raise RuntimeError(r.stderr)
observed=set(re.findall(r"SCOPED_CALLER_ACTIVATED\s+(\w+)",r.stdout))
covered=sorted(observed.intersection(ids))
assert covered==ids,{"missing":sorted(set(ids)-set(covered)),"covered":covered}
Path("scoped-caller-coverage.json").write_text(json.dumps({"registered":ids,"activated_in_regressions":covered,"runtime_restored":p.read_text()==original},indent=2))
print("PASS actual installers covered for all 16 scoped registrations",covered)
