import subprocess,json,re,hashlib
from pathlib import Path
root=Path.cwd();up=root/'_eui1028_upstream_20261231';out=root/'_eui1028_evidence'
base=json.loads((out/'baselines.json').read_text());releases={x['tag']:x for x in base['releases']}
def git(*args):return subprocess.check_output(['git',*args],cwd=up)
paths=['SKINNING_API.md','PLUGINS_API.md','EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua','EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_SkinAPI.lua','EllesmereUI_PixelPerfect.lua','EllesmereUI.lua','EllesmereUI_ClientGate.lua','AGENTS.md']
tags=git('tag','--list','v10*').decode().splitlines();tags.sort(key=lambda t:tuple(map(int,t[1:].split('.'))))
timeline=[];prev='v9.9.6'
for tag in tags:
 sha=git('rev-parse',tag+'^{commit}').decode().strip();dest=out/tag;dest.mkdir(exist_ok=True)
 files={}
 for p in paths:
  try:data=git('show',tag+':'+p)
  except subprocess.CalledProcessError:continue
  (dest/p.replace('/','__')).write_bytes(data);files[p]={'sha256':hashlib.sha256(data).hexdigest(),'git_blob':hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()}
 diff=git('diff','--unified=3',prev,tag,'--',*paths);(dest/'previous.diff').write_bytes(diff)
 timeline.append({'version':tag,'commit':sha,'commit_date':git('show','-s','--format=%cI',sha).decode().strip(),'release':releases.get(tag),'files':files,'changed':git('diff','--name-only',prev,tag,'--',*paths).decode().splitlines()});prev=tag
(out/'timeline.json').write_text(json.dumps(timeline,indent=2));print('Collected',len(timeline),'tags; latest',timeline[-1]['commit'])
for p in ['CHANGELOG.md','README.md']:
 (out/('10.2.8-'+p)).write_bytes(git('show','v10.2.8:'+p))
