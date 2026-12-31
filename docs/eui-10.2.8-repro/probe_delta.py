import json,re,subprocess,hashlib
from pathlib import Path
from lupa.lua54 import LuaRuntime
root=Path.cwd();ev=root/'_eui1028_evidence';up=root/'_eui1028_upstream_20261231'
def fn(s,name):
 m=re.search(r'^(?P<indent>[ \t]*)(?:local )?function '+re.escape(name)+r'\(.*?^(?P=indent)end',s,re.M|re.S);assert m,name;return m.group(0)
results=[]
for tag in ['v10.2.7','v10.2.8']:
 pixel=(ev/tag/'EllesmereUI_PixelPerfect.lua').read_text(encoding='utf-8-sig')
 l=LuaRuntime(unpack_returned_tuples=True);l.execute('PP={_pendingSnapOnShow=function()end};BAD={SetScript=function()error("restricted script setter")end};GOOD={SetScript=function(self,_,f)self.script=f end};TARGET={}')
 l.execute(fn(pixel,'PP.ArmPendingSnap'))
 val=l.eval('function()return pcall(PP.ArmPendingSnap,BAD,TARGET)end')();ok=val[0]if isinstance(val,tuple)else val;assert ok==(tag=='v10.2.8'),val
 l.execute('PP.ArmPendingSnap(GOOD,TARGET);assert(GOOD._pendingSnap==TARGET)')
 engine=(ev/tag/'EllesmereUIBlizzardSkin__Core__EUI_BlizzardSkin_WindowEngine.lua').read_text()
 l.execute('AUDIT_FFD={};PanelTemplates_GetSelectedTab=function(f)return f.selected end;PARENT={};OWNER={selected=2};TAB={GetParent=function()return PARENT end,GetID=function()return 2 end};AUDIT_FFD[TAB]={tabOwner=OWNER}')
 l.execute('local FFD=AUDIT_FFD;'+fn(engine,'TabIsSelected')+';AUDIT_SELECTED=TabIsSelected')
 assert bool(l.eval('AUDIT_SELECTED(TAB)'))==(tag=='v10.2.8')
 l.execute('AUDIT_FFD[TAB].selOverride=true;assert(AUDIT_SELECTED(TAB));AUDIT_FFD[TAB].selOverride=false;assert(not AUDIT_SELECTED(TAB))')
 results.append({'tag':tag,'restricted_script_safe':bool(ok),'tab_owner_selected':tag=='v10.2.8','explicit_tab_override':'pass'})
for p in ['EllesmereUI_UICore.lua','EllesmereUI_Fonts.lua','EllesmereUI_SharedHelpers.lua']:
 b=subprocess.check_output(['git','show','v10.2.8:'+p],cwd=up);(ev/'v10.2.8'/p).write_bytes(b)
(ev/'delta-probes.json').write_text(json.dumps(results,indent=2));print(json.dumps(results))
