"""Review only the pinned Forever test/navigation entry points as text."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
raw=urlopen("https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip").read()
assert sha256(raw).hexdigest()=="d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4"
z=ZipFile(BytesIO(raw))





for n in z.namelist():
 if n.endswith(("RSRecentlySeenTracker.lua","RSTomtom.lua","RSWaypointUI.lua")):
  lines=z.read(n).decode("utf-8-sig",errors="replace").splitlines()
  print("FILE",n,"LINES",len(lines))
  for i,l in enumerate(lines):
   if any(k in l for k in ("AddRecentlySeen","AddTomtomWaypoint =","AddWaypointUIWaypoint =")):
    print("GUARD",n,i+1,"\n".join(lines[max(0,i-2):i+38]))
