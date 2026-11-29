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
 for n in z.namelist():
  if not n.endswith((".lua",".xml")) or "/libs/" in n:continue
  text=z.read(n).decode("utf-8-sig",errors="replace");lines=text.splitlines()
  if re.search(r"RARESCANNER_BUTTON|function.*ShowButton",text):
   print("ALERTFILE",client,n)
   for i,l in enumerate(lines):
    if re.search(r"function.*(?:OnLoad|ShowButton|HideButton)|hidden=|SetAlpha|:Hide\\(|:Show\\(|parentKey=|RARESCANNER_BUTTON",l):
     print("ALERT",client,n,i+1,"\\n".join(lines[max(0,i-1):i+5]))
  if client=="Forever" and ("ExplorerTemplate.xml" in n or "RSExplorerMixin.lua" in n):
   ranges=[(480,550)] if n.endswith(".xml") else [(925,980)]
   for a,b in ranges:print("ORDER_SOURCE",n,a,"\\n".join(lines[a-1:b]))
 print("MENU_IMPLEMENTATIONS",[n for n in z.namelist() if "Menu" in n and n.endswith((".lua",".xml"))])
