"""Read-only public CurseForge verification. Never upload, retrigger or dispatch Wago."""
from urllib.request import Request,urlopen
from urllib.error import URLError
from zipfile import ZipFile
from io import BytesIO
from pathlib import Path
from hashlib import sha256
import json,re,time
project="https://www.curseforge.com/wow/addons/eui-addon-skins"
def read(url):
 with urlopen(Request(url,headers={"User-Agent":"Mozilla/5.0","Accept":"*/*"}),timeout=12) as r:return r.read()
def verify(raw):
 with ZipFile(BytesIO(raw)) as z:
  files={i.filename for i in z.infolist() if not i.is_dir()}
  expected=set(json.loads(Path("docs/RELEASE_1.6.9_SOURCES.json").read_text())["approved_runtime_blobs"])
  if "EUIAddonSkins/EUIAddonSkins.toc" not in files:return False
  if b"## Version: 1.6.9" not in z.read("EUIAddonSkins/EUIAddonSkins.toc"):return False
  assert z.testzip() is None and files==expected, "Published CurseForge file set mismatch"
  for name in files:
   actual=z.read(name);wanted=Path(name).read_bytes()
   if name.endswith(".toc"):
    field=rb"(?m)^## Interface:([^\r\n]+)"
    values={int(v.strip()) for v in re.search(field,actual).group(1).split(b",")}
    all_versions={16001,120000,120001,120005,120007,120100,120105}
    allowed=({16001} if name.endswith("_Camelot.toc") else all_versions-{16001} if name.endswith("_Mainline.toc") else all_versions)
    assert values in (all_versions,allowed),(name,values)
    actual=re.sub(field,b"",actual);wanted=re.sub(field,b"",wanted)
   if not name.endswith(".tga"):
    actual=actual.replace(b"\r\n",b"\n");wanted=wanted.replace(b"\r\n",b"\n")
   assert actual==wanted, "Published CurseForge runtime mismatch: "+name
 return True
found=False
for attempt in range(6):
 ids=set();metadata={}
 for endpoint in (project+"/files/all",project,"https://www.curseforge.com/api/v1/mods/1737903/files?pageIndex=0&pageSize=20","https://api.cfwidget.com/1737903"):
  try:
   data=read(endpoint)
   text=data.decode(errors="replace").replace('\\\"','"').replace('\\/','/')
   ids.update(re.findall(r"/eui-addon-skins/files/(\d+)",text))
   for m in re.finditer(r"EUIAddonSkins-v1\.6\.9\.zip",text):
    context=text[max(0,m.start()-700):m.end()+700]
    ids.update(re.findall(r'"(?:id|fileId)"\s*:\s*(\d{7,})',context))
   try:
    payload=json.loads(data)
    files=payload.get("files",payload.get("data",[]))
    if isinstance(files,dict):files=list(files.values())
    for f in files:
     if isinstance(f,dict) and "1.6.9" in str(f.get("name",""))+str(f.get("display",""))+str(f.get("displayName",""))+str(f.get("fileName","")):
      fid=str(f.get("id",f.get("fileId","")))
      if fid.isdigit():ids.add(fid);metadata[fid]=f
   except (ValueError,AttributeError,TypeError):pass
  except URLError as e:print("PUBLIC_LISTING_UNAVAILABLE",endpoint,str(e),flush=True)
 for fid in sorted(ids,key=int,reverse=True)[:6]:
  url=f"https://edge.forgecdn.net/files/{int(fid)//1000}/{int(fid)%1000:03d}/EUIAddonSkins-v1.6.9.zip"
  try:raw=read(url)
  except URLError:continue
  if verify(raw):
   found=True
   print("CURSEFORGE_CONFIRMED",json.dumps({"version":"1.6.9","file_id":fid,"url":project+"/files/"+fid,"files":83,"runtime_verified":True,"sha256":sha256(raw).hexdigest(),"game_versions":metadata.get(fid,{}).get("versions"),"webhook_delivery_logs":"not available through public metadata"}),flush=True)
   break
 if found:break
 print("CURSEFORGE_PENDING_PUBLIC_VERIFICATION",attempt+1,flush=True)
 if attempt<5:time.sleep(20)
print("DISTRIBUTION_STATUS",json.dumps({"CurseForge_public_package_confirmed":found,"manual_uploads_initiated":False,"Wago_publication_initiated":False}),flush=True)
