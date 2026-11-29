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
 print("SOURCE",client,sha256(raw).hexdigest(),len(z.namelist()))
 names=[n for n in z.namelist() if n.endswith((".lua",".xml",".toc")) and ("Explorer" in n or "ScannerButton" in n or n.endswith(".toc"))]
 print("FILES",json.dumps(names))
 for n in names:
  text=z.read(n).decode("utf-8-sig",errors="replace")
  if n.endswith(".toc"):print("VERSION",n,[l for l in text.splitlines() if l.startswith("## Version")])
  if "ScannerButton" in n:
   lines=text.splitlines()
   for i,l in enumerate(lines):
    if re.search(r"function.*(?:OnLoad|ShowButton|HideButton)|<Button.*RARESCANNER|<OnLoad>|<OnShow>|<OnHide>|hidden=|SetAlpha|:Hide\(|:Show\(",l):
     print("ALERT",client,n,i+1,"\n".join(lines[max(0,i-2):min(len(lines),i+5)]))
  if "Explorer" in n:
   lines=text.splitlines()
   for i,l in enumerate(lines):
    if re.search(r"OrderBy|OrderDrop|Sorting|sortDrop|Order.*Mixin|MSA_|UIDropDown|orderBy",l):
     print("MENU",client,n,i+1,"\n".join(lines[max(0,i-1):min(len(lines),i+3)]))
