"""Inspect upstream archives as data only; never execute or redistribute the addon."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
import re,json
urls={
"Forever":"https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip",
"Retail":"https://github.com/curseforge-mirror/rarescanner/releases/download/v2026.11.29.06.43/RareScanner_12.1.5.8.zip"}


for client,url in urls.items():
 raw=urlopen(url).read();z=ZipFile(BytesIO(raw))
 print("SOURCE",client,sha256(raw).hexdigest())
 for n in ("RareScanner/RareScanner.lua","RareScanner/Core/Plugins/ExplorerPlugin/RSExplorerTemplate.xml","RareScanner/Core/Plugins/ExplorerPlugin/RSExplorerListTemplate.xml"):
  lines=z.read(n).decode("utf-8-sig").splitlines()
  if n.endswith("RareScanner.lua"):
   for a,b in ([(55,100),(285,310),(600,620)] if client=="Forever" else [(50,90),(230,255),(545,565)]):
    print("LIFECYCLE",client,n,a,"\n".join(lines[a-1:b]))
  elif client=="Forever":
   print("XML_SCHEMA",n,"\n".join(l.strip() for l in lines if any(k in l for k in ('parentKey=','mixin=','<OnShow','<OnHide'))))
