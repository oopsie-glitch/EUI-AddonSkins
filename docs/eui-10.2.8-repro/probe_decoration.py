from pathlib import Path
import subprocess,json,re,os
from lupa.lua54 import LuaRuntime
root=Path.cwd();repo=root/'_eui1028_audit_20261231';ev=root/'_eui1028_evidence';os.chdir(repo)
def fn(code,name):
 m=re.search(r'^(?:local )?function '+re.escape(name)+r'\(.*?^end',code,re.M|re.S);assert m,name;return m.group(0)
def run(registration,engine):
 os.environ.update(EUI_DECOR_ENGINE=str(engine),EUI_DECOR_REGISTRATION=registration,EUI_DECOR_BG='empty')
 lua=LuaRuntime(unpack_returned_tuples=True);lua.execute(Path('tests/scoped_decoration_spec.lua').read_text());return json.loads(lua.globals().SCOPED_DECOR_RESULT)
results=[]
for row in json.loads((ev/'timeline.json').read_text()):
 tag=row['version'];source=(ev/tag/'EllesmereUIBlizzardSkin__Core__EUI_BlizzardSkin_WindowEngine.lua').read_text()
 parts=[fn(source,n)for n in ['WSkin.CompleteSetup','ButtonBorder','ApplyButton','WSkin.Button','WSkin.Panel']]
 engine=ev/tag/'decoration-probe.lua';engine.write_text('\n'.join(parts))
 registrations=['generic','Attune','WhatsTraining']if tag in ['v10.0','v10.0.7','v10.1.2','v10.2.7','v10.2.8']else['generic']
 for reg in registrations:
  samples=[run(reg,engine)for _ in range(5 if tag in ['v10.2.7','v10.2.8']else 1)]
  results.append({'tag':tag,'registration':reg,'samples':samples});print('PASS_DECOR',tag,reg,flush=True)
# Negative control loads the published pre-hardening helpers in memory only.
old={p:subprocess.check_output(['git','show','34e042ef9c61833cfeb7615f20d833eb0b8b9f6a:'+p]).decode()for p in ['EUIAddonSkins/Scoped.lua','EUIAddonSkins/Widgets.lua']}
for reg in ['generic','Attune','WhatsTraining']:
 os.environ.update(EUI_DECOR_ENGINE=str(ev/'v10.2.8/decoration-probe.lua'),EUI_DECOR_REGISTRATION=reg,EUI_DECOR_BG='empty')
 lua=LuaRuntime(unpack_returned_tuples=True);lua.globals().auditSources=lua.table_from(old)
 lua.execute('local original=loadfile;loadfile=function(p,mode,env)if auditSources[p]then return load(auditSources[p],"@"..p,mode or "t",env or _G)end;return original(p,mode,env or _G)end')
 try:lua.execute(Path('tests/scoped_decoration_spec.lua').read_text())
 except Exception as error:assert 'SCOPED_DECORATION_FILL'in str(error);print('EXPECTED_PRE119_FAILURE',reg,flush=True)
 else:raise AssertionError('negative sensitivity lost')
for key in ['EUI_DECOR_ENGINE','EUI_DECOR_REGISTRATION','EUI_DECOR_BG']:os.environ.pop(key,None)
(ev/'decoration-results.json').write_text(json.dumps(results,indent=2));print('PASS historical decoration source probes',len(results),flush=True)
