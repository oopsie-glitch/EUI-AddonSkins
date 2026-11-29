"""Review only the pinned Forever test/navigation entry points as text."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
raw=urlopen("https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip").read()
assert sha256(raw).hexdigest()=="d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4"
z=ZipFile(BytesIO(raw))

for n,ranges in {
"RareScanner/Core/Plugins/NavPlugin/RSNavigationMixin.lua":[(1,20),(48,103),(132,185)],
"RareScanner/RareScanner.lua":[(562,580)],
"RareScanner/Options/RSDisplayOptions.lua":[(185,210)],
"RareScanner/Core/Plugins/NavPlugin/RSNavigationTemplate.xml":[(1,130)]}.items():
 lines=z.read(n).decode("utf-8-sig").splitlines()
 for a,b in ranges:print("NAV_SOURCE",n,a,"\n".join(lines[a-1:b]))
