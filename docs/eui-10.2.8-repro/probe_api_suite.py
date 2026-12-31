import json,re,os,subprocess
from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path.cwd();out=root/'_eui1028_evidence';repo=root/'_eui1028_audit_20261231'
results=[]
for row in json.loads((out/'timeline.json').read_text()):
 code=(out/row['version']/'EllesmereUIBlizzardSkin__Core__EUI_BlizzardSkin_SkinAPI.lua').read_text()
 l=LuaRuntime(unpack_returned_tuples=True);l.execute('''
EllesmereUIDB={};EllesmereUI={ELLESMERE_GREEN={r=.1,g=.2,b=.3}}
local frame={RegisterEvent=function()end,UnregisterEvent=function()end,SetScript=function(self,_,f)self.boot=f end}
CreateFrame=function()return frame end
local engine={Theme={fontPath="native",fontFlag="",bgR=.08,bgG=.08,bgB=.08,bgA=.92},ResolveTheme=function()end,OnLooksChanged=function()end}
AUDIT_ENGINE=engine;AUDIT_NS={WSkin=engine};AUDIT_FRAME=frame
EllesmereUI._skinRegistry={{name="Audit",apply=function(s)AUDIT_S=s end}}
''')
 l.execute('assert(load('+json.dumps(code)+',"@SkinAPI"))("EllesmereUIBlizzardSkin",AUDIT_NS);AUDIT_FRAME.boot(AUDIT_FRAME)')
 l.execute('''
assert(AUDIT_S.apiVersion==4 and AUDIT_S.IsEnabled())
local result=table.pack(AUDIT_S.GetPanelColor());assert(result.n==4 and result[4]==.92)
local f,g=AUDIT_S.GetFont();assert(f=="native"and g=="")
AUDIT_ENGINE.Button=function(f,a,b)return f,a,b end
local obj={};local v=table.pack(AUDIT_S.Button(obj,nil,17));assert(v.n==3 and v[1]==obj and v[2]==nil and v[3]==17)
AUDIT_ENGINE.Button=function()return 'replacement' end;assert(AUDIT_S.Button(obj)=='replacement')
AUDIT_ENGINE.Shell=function(key,f,opts)assert(key=='tp:Audit');return f,opts end;assert(AUDIT_S.Shell(obj)==obj)
EllesmereUIDB.thirdPartySkinAddons={Audit=false};assert(not AUDIT_S.IsEnabled())
EllesmereUIDB.thirdPartySkinAddons=nil;EllesmereUIDB.thirdPartySkinsOff=true;assert(not AUDIT_S.IsEnabled())
''')
 results.append({'tag':row['version'],'apiVersion':4,'late_bound_returns_toggle_shell_getters':'pass'})
 print('PASS_PUBLIC_FACADE',row['version'],flush=True)
# Run unchanged production suite; capture which of the 16 scoped installers actually execute.
os.chdir(repo)
runner=(repo/'tests/run_lua.py').read_text();import ast
names=ast.literal_eval(re.search(r'for test in (\[.*?\]):',runner,re.S).group(1))
l=LuaRuntime(unpack_returned_tuples=True);l.execute('AUDIT_SCOPED_CALLERS={};local original=loadfile;loadfile=function(p,mode,env)if p=="EUIAddonSkins/Scoped.lua"then local f=assert(io.open(p));local s=f:read("*a");f:close();s=s:gsub("local owner = module","AUDIT_SCOPED_CALLERS[id]=true;local owner = module",1);return load(s,"@"..p,mode or "t",env or _G)end;return original(p,mode,env or _G)end')
for p in (repo/'EUIAddonSkins').rglob('*.lua'):l.execute('assert(loadfile('+json.dumps(p.as_posix())+'))')
for name in names:l.execute('assert(loadfile('+json.dumps(name)+'))()')
expected={Path(r['file']).stem for r in json.loads((out/'runtime_inventory.json').read_text())if r['scoped'] and '/Skins/'in r['file']};callers=sorted(set(l.globals().AUDIT_SCOPED_CALLERS.keys())&expected);assert set(callers)==expected,callers
(out/'validation-results.json').write_text(json.dumps({'public_facade':results,'full_suite_tests':names,'scoped_activated':callers},indent=2))
print('PASS_FULL_SUITE',len(names),'SCOPED',','.join(callers),flush=True)
