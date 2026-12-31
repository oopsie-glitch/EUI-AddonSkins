import json,os
from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path.cwd();repo=root/'_eui1028_audit_20261231';ev=root/'_eui1028_evidence';os.chdir(repo)
s=Path('tests/legacy_controls_spec.lua').read_text();prefix=s[:s.index('-- Exercise the adapters, not just utility primitives.')]
l=LuaRuntime(unpack_returned_tuples=True);l.execute(prefix+'''
local calls=0
local api={Shell=function()calls=calls+1;error('controlled shell failure')end}
local h=ns.CreateSkinHelper(api,{})
local f=frame('Frame')
local first=pcall(h.Shell,f,function()end)
local second=pcall(h.Shell,f,function()end)
assert(not first and second and calls==1,'shell failure-cache behavior changed')
AUDIT_FAILURE_CACHE={first_failed=not first,second_retried=calls>1,primitive_calls=calls}
''')
result=dict(l.globals().AUDIT_FAILURE_CACHE.items());(ev/'failure-cache-probe.json').write_text(json.dumps(result,indent=2));print(result)
