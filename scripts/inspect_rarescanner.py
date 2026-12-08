"""Inspect upstream archives as data only; never execute or redistribute the addon."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
import re,json
urls={
"Forever":"https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip",
"Retail":"https://github.com/curseforge-mirror/rarescanner/releases/download/v2026.11.29.06.43/RareScanner_12.1.5.8.zip"}



from pathlib import Path
checksums={"Forever":"d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4","Retail":"316decd33e398a0f7a8d29994258e194fe7a6c56f8b578a1b4298e75544424f7"}
for client,url in urls.items():
 raw=urlopen(url).read();assert sha256(raw).hexdigest()==checksums[client]
 z=ZipFile(BytesIO(raw));assert z.testzip() is None
 toc=z.read("RareScanner/RareScanner.toc").decode("utf-8-sig")
 version="1.60.1.14" if client=="Forever" else "12.1.5.8"
 assert "## Version: "+version in toc
 root=Path("/tmp/rarescanner-source")/client;root.mkdir(parents=True,exist_ok=True)
 for name in ("RareScanner.lua","Core/Plugins/ExplorerPlugin/RSExplorerTemplate.xml","Core/Plugins/ExplorerPlugin/RSExplorerMixin.lua","Core/Plugins/ExplorerPlugin/RSExplorerListTemplate.xml"):
  data=z.read("RareScanner/"+name);(root/Path(name).name).write_bytes(data)
 alert=(root/"RareScanner.lua").read_text(encoding="utf-8-sig")
 assert 'scanner_button:Hide();' in alert and 'function scanner_button:HideButton()' in alert
 if client=="Forever":
  xml=(root/"RSExplorerTemplate.xml").read_text()
  mixin=(root/"RSExplorerMixin.lua").read_text()
  for key in ("RareLoot","OrderByDropDown","FilterDropDown","WantedButton","ToggleLootButton"):assert 'parentKey="'+key+'"' in xml
  assert "self.OrderByDropDown:SetupMenu" in mixin and "rootDescription:CreateRadio" in mixin
 print("SOURCE_VERIFIED",client,version,checksums[client])

# Verify optional client-specific Explorer coverage without pretending their
# native constructors are interchangeable.
for client in ("Forever","Retail"):
 root=Path("/tmp/rarescanner-source")/client
 xml=(root/"RSExplorerTemplate.xml").read_text()
 mixin=(root/"RSExplorerMixin.lua").read_text()
 print("CLIENT_EXPLORER_CONTRACT",client,json.dumps({
  key:('parentKey="'+key+'"') in xml for key in
  ("RareLoot","OrderByDropDown","FilterDropDown","WantedButton","ToggleLootButton")}))
 print("CLIENT_SORT_CONTRACT",client,"four_radio_values" if "local orderByValues" in mixin else "different_native_implementation")
