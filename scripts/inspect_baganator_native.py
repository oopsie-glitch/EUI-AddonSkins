"""Read public author distribution metadata; never execute or bundle target code."""
import json,re,hashlib,urllib.request,urllib.error
from pathlib import Path
from zipfile import ZipFile
from io import BytesIO
def get(url):
 req=urllib.request.Request(url,headers={"User-Agent":"EUIAddonSkins-source-review/1.0"})
 with urllib.request.urlopen(req,timeout=40) as response:return response.read()
for url in ("https://www.curseforge.com/wow/addons/baganator/files/all?page=1&pageSize=20",
            "https://www.curseforge.com/wow/addons/baganator/download"):
 try:
  data=get(url);text=data.decode("utf-8",errors="replace")
  print("AUTHOR_PAGE",url,"bytes",len(data),"sha256",hashlib.sha256(data).hexdigest())
  urls=sorted(set(re.findall(r'https[^"<>\\\\ ]+(?:\\.zip|/download/[^"<>\\\\ ]*)',text)))
  print("DISTRIBUTION_LINKS",json.dumps(urls[:15]))
  ids=sorted(set(re.findall(r'/wow/addons/baganator/files/(\\d+)',text)))
  print("FILE_IDS",json.dumps(ids[-25:]))
  # Cloudflare/Next payloads sometimes encode these as JSON keys.
  records=re.findall(r'.{0,80}(?:fileName|downloadUrl|displayName|latestFiles).{0,160}',text)
  print("FILE_METADATA",json.dumps(records[:20]))
 except Exception as error:
  print("SOURCE_ACCESS_LIMITATION",url,type(error).__name__,str(error))
