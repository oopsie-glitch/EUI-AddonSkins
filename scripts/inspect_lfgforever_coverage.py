"""Inspect exact supplied archives without logging or redistributing addon source."""
import hashlib,io,json,re,zipfile,urllib.request,difflib
from pathlib import Path
SOURCES={
"original":"https://github.com/user-attachments/files/35919735/LFGForever.zip",
"updated":"https://github.com/user-attachments/files/35919719/LFGForever.1.zip"}
archives={}
for label,url in SOURCES.items():
 with urllib.request.urlopen(url,timeout=120)as r:raw=r.read()
 expected={"original":"68529acce2de99476226522242daacd9d277ffecd5b1a8b2d9c12c99febe6a6e","updated":"d1f22ad464dbb2354321170310bada82de244fec4b1cc95812fc74f1024fa7d8"}
 assert hashlib.sha256(raw).hexdigest()==expected[label]
 z=zipfile.ZipFile(io.BytesIO(raw));assert z.testzip()is None
 names=z.namelist()
 assert all(not re.search(r"(^|/)(WTF|Account|SavedVariables)(/|$)",n,re.I) for n in names)
 code={n:z.read(n)for n in names if n.endswith((".lua",".xml",".toc"))}
 archives[label]=code
 tocs={n:b.decode("utf-8-sig")for n,b in code.items()if n.endswith(".toc")}
 print("ARCHIVE",label,"sha256",hashlib.sha256(raw).hexdigest(),"bytes",len(raw),"files",len(names),"code",len(code))
 for name,toc in tocs.items():
  print("TOC",label,name,json.dumps({k:v for k,v in re.findall(r"^## ([^:]+):\s*(.*)$",toc,re.M)}))
 folder=Path("/tmp/lfg-coverage-"+label)
 for n,data in code.items():
  p=(folder/n).resolve();assert p.is_relative_to(folder.resolve());p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(data)
 for n in sorted(code):print("FILE_HASH",label,n,hashlib.sha256(code[n]).hexdigest())
 print("MATCH_PREVIOUS_260",label,hashlib.sha256(raw).hexdigest()=="68529acce2de99476226522242daacd9d277ffecd5b1a8b2d9c12c99febe6a6e")
a,b=archives["original"],archives["updated"]
for n in sorted(set(a)|set(b)):
 if a.get(n)==b.get(n):continue
 status="added"if n not in a else"removed"if n not in b else"modified"
 print("DIFF",status,n)
 if n.endswith(".lua"):
  text=b.get(n,b"").decode("utf-8-sig")
  text=re.sub(r"--[^\n]*","",text)
  funcs=re.findall(r"(?:local\s+)?function\s+([A-Za-z0-9_.:]+)\s*\(([^)]*)\)",text)
  print("FUNCTIONS",n,json.dumps(funcs))
  for line_no,line in enumerate(text.splitlines(),1):
   # Metadata only: identify ownership assignments, templates, scripts and UI contracts.
   if any(k in line for k in ("CreateFrame(",":CreateTexture(",":CreateFontString(",":SetScript(",":HookScript(",":RegisterCallback(",":SetElement","CreateDrop","CreateMenu","CreateCheckbox","CreateButton","SetAtlas(","SetNormalTexture(","SetCheckedTexture(",".ScrollBox =",".Raid","TabSystem","CreateScrollList","SetPoint(","SetColorTexture(","SetVertexColor(")):
    methods=re.findall(r"([A-Za-z_][A-Za-z0-9_.:]*)\s*\(",line)
    strings=re.findall(r'["\x27]([^"\x27]*)["\x27]',line)
    lhs=re.match(r"\s*((?:local )?[A-Za-z_][A-Za-z0-9_., ]*(?:\.[A-Za-z0-9_]+)?)\s*=",line)
    print("UI_OP",n,line_no,json.dumps({"calls":methods,"strings":strings,"assignment":lhs.group(1)if lhs else None}))

# Fine-grained ownership and lifecycle metadata; no source text.
for name in ("raidmanager.lua","raidmanager_grid.lua","raidmanager_config.lua","filterpanel_groupclasses.lua"):
 text=b["LFGForever/core/"+name].decode("utf-8-sig")
 scope=""
 for no,line in enumerate(text.splitlines(),1):
  fn=re.search(r"(?:local )?function\s+([A-Za-z0-9_.:]+)",line)
  if fn:scope=fn.group(1)
  members=re.findall(r"([A-Za-z_][A-Za-z0-9_]*\.[A-Za-z_][A-Za-z0-9_]*)\s*=\s*([A-Za-z_][A-Za-z0-9_.:]*)(?:\(|\s|$)",line)
  calls=re.findall(r"([A-Za-z_][A-Za-z0-9_.:]*)\s*\(",line)
  if members or any(k in line for k in ("OnShow","OnHide","OnInitializedFrame","OnEnter","OnLeave","ShowControls","CreateRaidManager","GenerateMenu","SetupMenu","SetInitializer","SetResponder","SetSelectionIgnored","SetRadio","SetIsSelected","AddInitializer","CreateCheckbox","CreateButton","SetScrollMode","EventRegistry","GetFontString")):
   print("CONTRACT",name,no,json.dumps({"scope":scope,"members":members,"calls":calls,"strings":re.findall(r'["\x27]([^"\x27]*)["\x27]',line)}))

for filename,names in {
 "raidmanager.lua":["LFGF.CreateRaidManager","manager:ShowControls"],
 "raidmanager_grid.lua":["Grid:Box","Grid:Draw","BuildArt"],
 "filterpanel.lua":["BuildTabs","panel:ShowRaidManagerTab"],
 "filterpanel_groupclasses.lua":["SetupMenu"],
}.items():
 text=b["LFGForever/core/"+filename].decode("utf-8-sig")
 for name in names:
  match=re.search(r"^([ \t]*)(?:local )?function "+re.escape(name)+r"\(([^)]*)\)",text,re.M)
  assert match,(filename,name)
  end=re.search(r"^"+re.escape(match[1])+r"end\b",text[match.end():],re.M)
  assert end
  body=text[match.start():match.end()+end.end()]
  body=re.sub(r"--[^\n]*","",body)
  print("FUNCTION_CONTRACT",filename,name,json.dumps({
   "arguments":match[2],
   "calls":re.findall(r"([A-Za-z_][A-Za-z0-9_.:]*)\s*\(",body),
   "members":sorted(set(re.findall(r"\b(?:self|manager|panel|child|grid|box)\.[A-Za-z_][A-Za-z0-9_]*",body))),

   "returns":re.findall(r"\breturn\s+([A-Za-z_][A-Za-z0-9_.:]*)",body)}))

# Review all shared-helper callers; the new option is explicitly opt-in.
for path in Path("EUIAddonSkins").rglob("*.lua"):
 text=path.read_text()
 if "BindPopupList(" in text:print("SHARED_MENU_CALLER",path.as_posix(),text.count("BindPopupList("))
 if "modernChecks = true" in text:assert path.name=="LFGForever.lua";print("MODERN_CHECK_OPT_IN",path.as_posix())

# Follow-up ownership report: no upstream source text is logged.
for label in ("original","updated"):
 files=archives[label]
 for filename,functions in {
  "filterpanel_shared.lua":["BuildHeader","BuildSection"],
  "window.lua":["LFGF.GoToBlizzardTab","BuildSideTabs"],
  "filterpanel_groupclasses.lua":["BuildClassDropdown"],
  "filterpanel_miscellaneous.lua":["SetupMenu","SetupLanguagesMenu","BuildPlaystyleRow","BuildLanguagesRow"],
 }.items():
  text=files["LFGForever/core/"+filename].decode("utf-8-sig")
  text=re.sub(r"--\[\[.*?\]\]","",text,flags=re.S);text=re.sub(r"--[^\n]*","",text)
  for fn in functions:
   match=re.search(r"^([ \t]*)(?:local )?function "+re.escape(fn)+r"\(([^)]*)\)",text,re.M)
   if not match:continue
   end=re.search(r"^"+re.escape(match[1])+r"end\b",text[match.end():],re.M)
   body=text[match.start():match.end()+end.end()]
   print("FOLLOWUP",label,filename,fn,json.dumps({
    "calls":re.findall(r"([A-Za-z_][A-Za-z0-9_.:]*)\s*\(",body),
    "members":sorted(set(re.findall(r"\b(?:self|frame|section|header|panel|dropdown)\.[A-Za-z_][A-Za-z0-9_]*",body))),
    "literals":re.findall(r'"([^"\n]*)"',body),
    "global_refs":sorted(set(re.findall(r"\b[A-Z][A-Za-z0-9_]*(?:Frame|Panel|Dropdown|Button|Dialog|Role|Tabs)\b",body)))}))
 print("LISTING_OWNERSHIP",label,[(n,sorted(set(re.findall(r"\b(?:LFGListEntryCreation\w*|LFGListFrame|PVEFrame|LFGListApplication\w*|LFGListFrame_CreateListing)\b",v.decode("utf-8-sig")))))for n,v in files.items()if n.endswith(".lua")and re.search(rb"LFGListEntryCreation|LFGListFrame|PVEFrame",v)])
