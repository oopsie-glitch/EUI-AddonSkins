import subprocess,json,re,hashlib
from pathlib import Path
root=Path.cwd();up=root/'_eui1028_upstream_20261231';out=root/'_eui1028_evidence'
paths=['EllesmereUI_Panel.lua','EllesmereUI_RetailAtlas.lua','EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_Core.lua','EllesmereUIDamageMeters/EllesmereUIDamageMeters.lua','EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin.toc']
info=[]
for tag in ['v10.0','v10.0.8','v10.1.3','v10.2.3','v10.2.7','v10.2.8']:
 for path in paths:
  data=subprocess.check_output(['git','show',tag+':'+path],cwd=up)
  (out/tag/path.replace('/','__')).write_bytes(data)
  if path=='EllesmereUI_Panel.lua':info.append({'tag':tag,'plugin_api':re.search(rb'PLUGIN_API_VERSION\s*=\s*(\d+)',data).group(1).decode()})
(out/'plugin_versions.json').write_text(json.dumps(info,indent=2));print(info)
# Export relevant immutable pending code/docs for static inspection; no draft modifications.
repo=root/'_eui1028_audit_20261231'
for n in [122,123,125,91,118]:
 ref='origin/audit-pr'+str(n);dest=out/('pr'+str(n));dest.mkdir(exist_ok=True)
 names=subprocess.check_output(['git','ls-tree','-r','--name-only',ref],cwd=repo,text=True).splitlines()
 selected=[p for p in names if (p.startswith('EUIAddonSkins/')and p.endswith('.lua')) or (p.startswith('docs/')and ('GARGUL' in p or 'LFG_HOW' in p or 'WOWSIMS'in p or 'EUI_RENDERING'in p))]
 for p in selected:
  target=dest/p;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(subprocess.check_output(['git','show',ref+':'+p],cwd=repo))
 print('EXPORTED_DRAFT',n,len(selected))
