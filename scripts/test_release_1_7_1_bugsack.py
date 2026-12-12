"""Run the retained BugSack negatives plus standalone/combined matched trials."""
from pathlib import Path
code=Path("scripts/test_bugsack_navigation_sources.py").read_text()
needle='path=Path("EUIAddonSkins/Skins/BugSack.lua");candidate=path.read_bytes()'
replacement=needle+'''
helpers=["EUIAddonSkins/Widgets.lua","EUIAddonSkins/Scoped.lua"]
combined_helpers={p:Path(p).read_bytes()for p in helpers}
original_helpers={p:subprocess.check_output(["git","show",BASE+":"+p])for p in helpers}
'''
assert code.count(needle)==1;code=code.replace(needle,replacement)
needle='  path.write_bytes(baseline if name=="published"else approved if name=="approved"else candidate);os.environ["BUGSACK_TREATMENT"]=name'
replacement=needle+'''
  for p in helpers:Path(p).write_bytes((original_helpers if name in("published","approved","standalone")else combined_helpers)[p])
'''
assert code.count(needle)==1;code=code.replace(needle,replacement)
needle=' finally:path.write_bytes(candidate)'
replacement=' finally:\n  path.write_bytes(candidate)\n  for p in helpers:Path(p).write_bytes(combined_helpers[p])'
assert code.count(needle)==1;code=code.replace(needle,replacement)
needle='   with treatment("candidate"):fixed=run()'
assert code.count(needle)==1;code=code.replace(needle,'   with treatment("standalone"):run()\n'+needle)
needle='(("native","approved","candidate")if i%2==0 else("candidate","approved","native"))'
assert code.count(needle)==1;code=code.replace(needle,'(("native","approved","standalone","candidate")if i%2==0 else("candidate","standalone","approved","native"))')
# Fixture treats standalone like candidate; only its helpers differ.
code=code.replace('os.environ["BUGSACK_TREATMENT"]=name','os.environ["BUGSACK_TREATMENT"]="candidate"if name=="standalone"else name')
code+='\nfor p in helpers:assert Path(p).read_bytes()==combined_helpers[p]\n'
exec(compile(code,"bugsack-combined-release","exec"),{"__name__":"__main__"})
print("PASS exact combined helpers restored; standalone-versus-combined matched trials",flush=True)
