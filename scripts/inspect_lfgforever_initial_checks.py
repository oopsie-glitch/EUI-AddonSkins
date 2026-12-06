"""Inspect selection contracts without printing upstream source."""
import json,re
from pathlib import Path
for name in ("filterpanel_miscellaneous.lua","filterpanel_groupclasses.lua"):
 text=(Path("/tmp/lfg-coverage-updated/LFGForever/core")/name).read_text(encoding="utf-8-sig")
 text=re.sub(r"--\[\[.*?\]\]","",text,flags=re.S);text=re.sub(r"--[^\n]*","",text)
 print("SELECTION_FILE",name)
 # Metadata only; literal method names, scopes and identifiers, never full source.
 for no,line in enumerate(text.splitlines(),1):
  if any(k in line for k in ("local ","function ","return ","CreateCheckbox","SetIsSelected","AddInitializer","AddResetter","selectedPlaystyles","selectedLanguages","selectedClasses")):
   print("SELECTION_META",no,json.dumps({
    "functions":re.findall(r"\bfunction\s*([A-Za-z0-9_.:]*?)\s*\(([^)]*)\)",line),
    "assignments":re.findall(r"^\s*(?:local\s+)?([A-Za-z_][A-Za-z0-9_.]*)\s*=",line),
    "identifiers":re.findall(r"\b[A-Za-z_][A-Za-z0-9_.:]*\b",re.sub(r'(["\x27]).*?\1',"",line)),
    "operators":re.findall(r"==|~=|>=|<=|\bnot\b|\band\b|\bor\b",line),
    "nil":bool(re.search(r"\bnil\b",line)),
    "boolean_literals":re.findall(r"\btrue\b|\bfalse\b",line),
    "calls":re.findall(r"([A-Za-z_][A-Za-z0-9_.:]*)\s*\(",line)}))
