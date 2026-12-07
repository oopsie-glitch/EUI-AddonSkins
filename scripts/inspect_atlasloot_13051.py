"""Read-only official-source structural comparison. Never prints full upstream files."""
import hashlib,io,zipfile,urllib.request,re,difflib,json
from pathlib import Path
SOURCES={
 "13014":"https://github.com/user-attachments/files/35548736/AtlasLootContinued-Forever_13014.zip",
 "13051":"https://edge.forgecdn.net/files/10028/367/AtlasLootContinued-Forever_13051.zip"}
archives={}
for version,url in SOURCES.items():
 req=urllib.request.Request(url,headers={"User-Agent":"EUI-AddonSkins-source-compatibility-audit"})
 with urllib.request.urlopen(req,timeout=120)as r:raw=r.read()
 digest=hashlib.sha256(raw).hexdigest()
 if version=="13014":assert digest=="f3a7ffc65480a92c7b18961409087d9b2f83b1bf9d942fcd230b3cc28d479a1d"
 if version=="13051":assert digest=="a839f74355443723be09bf28d39bf1397e7844234a6e71289fec38d145731160"
 z=zipfile.ZipFile(io.BytesIO(raw));assert z.testzip()is None
 toc=z.read("AtlasLootContinued/AtlasLootContinued_Camelot.toc").decode("utf-8-sig")
 assert "## Version: "+version in toc
 archives[version]={p:z.read(p).decode("utf-8-sig")for p in z.namelist()if p.endswith((".lua",".xml",".toc",".md",".yml",".yaml"))}
 folder=Path("/tmp/atlas-source-"+version);folder.mkdir(exist_ok=True)
 for name,text in archives[version].items():
  p=(folder/name).resolve();assert p.is_relative_to(folder.resolve()),name
  p.parent.mkdir(parents=True,exist_ok=True);p.write_text(text)
 print("VERIFIED_ARCHIVE",version,digest,len(raw),"code_files",len(archives[version]))
 print("SOURCE_URLS",version,sorted(set(re.findall(r"https?://[^\\s\\\"<>]+",toc)))[:12])
a,b=archives["13014"],archives["13051"]
for path in ("AtlasLootContinued/GUI/GUI.lua","AtlasLootContinued/GUI/Template_DropDown.lua","AtlasLootContinued/GUI/Template_Select.lua","AtlasLootContinued/GUI/Nav.lua"):
 assert a[path]==b[path],path+" changed: reassess compatibility"
 print("IDENTICAL_CLASSIC_SOURCE",path,hashlib.sha256(b[path].encode()).hexdigest())
changed=[]
for path in sorted(set(a)|set(b)):
 if a.get(path)!=b.get(path)and("/GUI/"in path or "Favourites" in path or path.endswith(".toc")):
  changed.append(path)
print("CHANGED_GUI_FILES",json.dumps(changed))
methods=("CreateFrame","CreateTexture","SetFrameLevel","SetDrawLayer","SetAlpha","SetBackdrop","SetBackdropColor","SetTextColor","SetFontObject","SetParent","SetShown","Hide","Show","SetAllPoints","SetSize","SetPoint","SetEnabled")
for path in changed:
 if not path.endswith((".lua",".xml")):continue
 if "/GUI/"not in path and "Favourites_Nav"not in path:continue
 old,new=a.get(path,"").splitlines(),b.get(path,"").splitlines()
 chunks=[]
 for tag,i,j,k,l in difflib.SequenceMatcher(None,old,new,autojunk=False).get_opcodes():
  if tag=="equal":continue
  # Structural metadata only: method names/receivers/constants, not source listings.
  relevant=[]
  for offset,line in enumerate(new[k:l],k+1):
   calls=re.findall(r"([A-Za-z_][A-Za-z0-9_.\[\]]*)[.:]("+"|".join(methods)+r")\s*\((.*)",line)
   if calls:
    relevant.append({"line":offset,"calls":[{"owner":x,"method":m,"strings":re.findall(r'["\x27]([^"\x27]*)["\x27]',args),"numeric":re.findall(r"(?<![A-Za-z_])[-+]?\d+(?:\.\d+)?",args)}for x,m,args in calls]})
  chunks.append({"change":tag,"old":[i+1,j],"new":[k+1,l],"ui_ops":relevant[:35]})
 if len(chunks)>100:chunks=chunks[:100]
 print("CHANGES",path,json.dumps(chunks,separators=(",",":")))
 # Mode indicator and new control fields remain source-verified.
 for key in ("Nav.active","self.active","NavStyle.applied","db.style","SetStyle","GetStyle","SetLook","GetLook"):
  n=sum(key in line for line in new)
  if n:print("MODE_CONTRACT",path,key,n)

# Unchanged constructors: record real text/background owner and draw-layer declarations.
for path in ("AtlasLootContinued/GUI/Template_DropDown.lua","AtlasLootContinued/GUI/GUI.lua",
             "AtlasLootContinued/GUI/Template_Select.lua"):
 text=b[path];scope=""
 for line_no,line in enumerate(text.splitlines(),1):
  function=re.search(r"(?:local )?function ([A-Za-z0-9_.:]+)",line)
  if function:scope=function.group(1)
  calls=re.findall(r"([A-Za-z_][A-Za-z0-9_.]*)[.:](CreateFontString|CreateTexture|SetDrawLayer|SetFrameLevel|SetParent|SetAlpha|SetBackdrop|SetTextColor)\s*\((.*)",line)
  for owner,method,args in calls:
   if path.endswith("GUI.lua") and line_no<1200 and "Search"not in scope and "Create"not in scope:continue
   print("DRAW_CONTRACT",json.dumps({"file":path,"line":line_no,"function":scope,"owner":owner,"method":method,
    "strings":re.findall(r'["\x27]([^"\x27]*)["\x27]',args),"numeric":re.findall(r"(?<![A-Za-z_])[-+]?\d+(?:\.\d+)?",args)}))
