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
  urls=sorted(set(re.findall(r'https[^"<>\\\\ ]+(?:\.zip|/download/[^"<>\\\\ ]*)',text)))
  print("DISTRIBUTION_LINKS",json.dumps(urls[:15]))
  ids=sorted(set(re.findall(r'/wow/addons/baganator/files/(\\d+)',text)))
  print("FILE_IDS",json.dumps(ids[-25:]))
  # Cloudflare/Next payloads sometimes encode these as JSON keys.
  records=re.findall(r'.{0,80}(?:fileName|downloadUrl|displayName|latestFiles).{0,160}',text)
  print("FILE_METADATA",json.dumps(records[:20]))
 except Exception as error:
  print("SOURCE_ACCESS_LIMITATION",url,type(error).__name__,str(error))

# Official author download, inspection only. Never use a blocked mirror.
url="https://edge.forgecdn.net/files/9826/681/Baganator-870.zip"
try:
 raw=get(url);z=ZipFile(BytesIO(raw));assert z.testzip() is None
 assert hashlib.sha256(raw).hexdigest()=="0115c8f6afa673c80e29d2b4a63443c304447e75f42f6c6a49197b7436d8a003"
 print("AUTHOR_ARCHIVE",json.dumps({"url":url,"bytes":len(raw),"sha256":hashlib.sha256(raw).hexdigest()}))
 names=z.namelist()
 for name in names:
  if name.endswith(".toc"):
   toc=z.read(name).decode("utf-8-sig")
   print("TOC_METADATA",name,json.dumps([line for line in toc.splitlines() if line.startswith(("## Version","## Interface","## OptionalDeps","## Dependencies"))]))
 for name in names:
  if name.endswith(".lua") and ("Skin" in name or name.endswith(("API/Main.lua","Core/Config.lua","Core/Initialize.lua"))):
   text=z.read(name).decode("utf-8-sig")
   functions=re.findall(r"(?:function\s+([\w.:]+)\s*\(([^)]*)\)|([\w.]+)\s*=\s*function\s*\(([^)]*)\))",text)
   print("SOURCE_FUNCTIONS",name,json.dumps(functions))
   if name.endswith(("API/Skins.lua","Skins/Initialize.lua","Skins/EllesmereUI.lua")):
    literals=sorted(set(re.findall(r'"([^"\\n]{1,100})"',text)))
    print("SKIN_LITERALS",name,json.dumps(literals))
    fields=sorted(set(re.findall(r'(?:EllesmereUI|Baganator|addonTable|details|skin)[.:][A-Za-z_][A-Za-z_0-9.]*',text)))
    print("SKIN_FIELDS",name,json.dumps(fields))
    print("RELOAD_CONTRACT",name,json.dumps({"ReloadUI":"ReloadUI" in text,"RegisterListener":"RegisterListener" in text,"RegisterSkin":"RegisterSkin" in text,"SettingChanged":"SettingChanged" in text,"Unregister":"Unregister" in text}))
   # Names/calls describe API and lifecycle without publishing source bodies.
   calls=sorted(set(re.findall(r"(?:Baganator\.(?:API\.)?Skins|addonTable\.(?:Skins|Skin[^. ]*))[.:][A-Za-z_]+",text)))
   print("SKIN_CALLS",name,json.dumps(calls))
 root=Path("/tmp/baganator-source");root.mkdir(exist_ok=True)
 for name in names:
  if name.endswith((".lua",".toc",".xml")):
   path=root/name;path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(z.read(name))

 init=z.read("Baganator/Skins/Initialize.lua").decode("utf-8-sig")
 api=z.read("Baganator/API/Main.lua").decode("utf-8-sig")
 native=z.read("Baganator/Skins/EllesmereUI.lua").decode("utf-8-sig")
 utility=z.read("Baganator/Skins/Utilities.lua").decode("utf-8-sig")
 print("PUBLIC_SKIN_EXPORT_ASSIGNMENTS",json.dumps(re.findall(r'Baganator[.]Skins\\s*=\\s*([^\\r\\n]+)',init)))
 print("NATIVE_PROVIDER_REGISTRATION",json.dumps(re.findall(r'addonTable[.]Skins[.]RegisterSkin\\(([^\\r\\n]+)',native)))
 print("NATIVE_PROVIDER_AVAILABILITY",json.dumps({
  "checks_EUI_addon_loading":'IsAddOnLoading("EllesmereUI")' in native,
  "registers_with_EUI":'EllesmereUI.RegisterSkin' in native,
  "mentions_EUIAddonSkins":'EUIAddonSkins' in native,
  "is_LoadSkin_gated":'LoadSkin' in native,
  "public_RegisterSkin_export":'function Baganator.API.Skins.RegisterSkin' in api,
  "public_RemoveSkin_export":'function Baganator.API.Skins.Unregister' in api}))
 callbacks=re.findall(r'RegisterCallback\\(\\s*"([^"]+)"',init)
 print("NATIVE_SWITCH_EVENTS",json.dumps(callbacks))
 print("NATIVE_SWITCH_MECHANISMS",json.dumps({
  name:name in init for name in ("SettingChanged","CURRENT_SKIN","DISABLED_SKINS","autoEnable","GenerateFrameGroup","HideCustomise","ReloadUI","PLAYER_LOGIN","IsAddOnLoaded","GetBackpackFrame")}))
 print("EUI_SKINNER_REGION_TYPES",json.dumps(re.findall(r'^  ([A-Za-z_]+) = function',native,re.M)))
 print("SOURCE_INSPECTION_COMPLETE; no target execution, redistribution or runtime changes")
except Exception as error:
 print("AUTHOR_ARCHIVE_UNAVAILABLE",type(error).__name__,str(error))
