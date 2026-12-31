import json,re,subprocess,hashlib
from pathlib import Path
root=Path.cwd();out=root/'_eui1028_evidence';repo=root/'_eui1028_audit_20261231';up=root/'_eui1028_upstream_20261231'
timeline=json.loads((out/'timeline.json').read_text())
for row in timeline:
 s=(out/row['version']/'EllesmereUIBlizzardSkin__Core__EUI_BlizzardSkin_WindowEngine.lua').read_text()
 api=(out/row['version']/'EllesmereUIBlizzardSkin__Core__EUI_BlizzardSkin_SkinAPI.lua').read_text()
 row['apiVersion']=re.search(r'base.apiVersion\s*=\s*(\d+)',api).group(1)
 diff=(out/row['version']/'previous.diff').read_text()
 row['function_diff_context']=list(dict.fromkeys(re.findall(r'^@@.*?@@\s*(.*)',diff,re.M)))
 print(row['version'],row['commit'][:10],'api'+row['apiVersion'],','.join(Path(p).name for p in row['changed']),'; '.join(row['function_diff_context'])[:550])
(out/'timeline.json').write_text(json.dumps(timeline,indent=2))
rows=[]
for p in sorted((repo/'EUIAddonSkins').rglob('*.lua')):
 s=p.read_text();rows.append({'file':p.relative_to(repo).as_posix(),'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'scoped':'RegisterScopedSkin(' in s,'S_members':sorted(set(re.findall(r'\b(?:S|skin)\.([A-Za-z_]\w*)',s))),'H_members':sorted(set(re.findall(r'\bH\.([A-Za-z_]\w*)',s))),'EUI_members':sorted(set(re.findall(r'\b(?:EUI|EllesmereUI|eui|E)\.([A-Za-z_]\w*)',s))),'DB_fields':sorted(set(re.findall(r'\b(?:EllesmereUIDB|eui)\.([A-Za-z_]\w*)',s))),'onupdate_lines':[i for i,l in enumerate(s.splitlines(),1)if 'OnUpdate' in l and not l.lstrip().startswith('--')]})
(out/'runtime_inventory.json').write_text(json.dumps(rows,indent=2))
print('SCOPED',','.join(Path(r['file']).stem for r in rows if r['scoped'] and '/Skins/' in r['file']))
print('S USED',','.join(sorted(set(x for r in rows for x in r['S_members']))))
print('EUI USED',','.join(sorted(set(x for r in rows for x in r['EUI_members']))))
