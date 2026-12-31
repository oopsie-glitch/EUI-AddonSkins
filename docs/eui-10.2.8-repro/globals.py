import json,re,subprocess,hashlib
from pathlib import Path
r=Path.cwd();out=r/'_eui1028_evidence';src=out/'v10.2.8';repo=r/'_eui1028_audit_20261231';up=r/'_eui1028_upstream_20261231'
allcode='\n'.join(p.read_text(encoding="utf-8-sig")for p in src.glob('*.lua'))
rows=json.loads((out/'runtime_inventory.json').read_text());exports={}
for row in rows:
 for name in row['EUI_members']:
  hits=[]
  for p in src.glob('*.lua'):
   for i,line in enumerate(p.read_text(encoding="utf-8-sig").splitlines(),1):
    if re.search(r'(?:function\s+(?:EllesmereUI|EUI)[.:]'+re.escape(name)+r'\b|(?:EllesmereUI|EUI)\.'+re.escape(name)+r'\s*=)',line):hits.append({'file':p.name.replace('__','/'),'line':i,'definition':line.strip()[:160]})
  exports[name]=hits
(out/'global_api_locations.json').write_text(json.dumps(exports,indent=2))
for key,value in exports.items():
 if key not in ['Widgets','thirdPartySkinAddons','thirdPartySkinsOff']:print(key,[(x['file'],x['line'])for x in value])
for n in [91,122,123,125]:
 ref='origin/audit-pr'+str(n);base=subprocess.check_output(['git','merge-base','main',ref],cwd=repo,text=True).strip();files=subprocess.check_output(['git','diff','--name-only',base,ref,'--','EUIAddonSkins'],cwd=repo,text=True).splitlines();print('DRAFT_OWN_FILES',n,base[:8],files)
