"""Review only the pinned Forever test/navigation entry points as text."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
raw=urlopen("https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip").read()
assert sha256(raw).hexdigest()=="d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4"
z=ZipFile(BytesIO(raw))




for n in z.namelist():
 if not n.endswith(".lua") or "ExternalLibs" in n:continue
 lines=z.read(n).decode("utf-8-sig",errors="replace").splitlines()
 if n=="RareScanner/RareScanner.lua":print("HIDE_SOURCE","\n".join(lines[99:145]))
 if n.endswith(("RSRecentlySeenTracker.lua","RSTomtom.lua","RSWaypointUI.lua")):
  for i,l in enumerate(lines):
   if l.startswith(("function ","local function ")) and any(k in l for k in ("AddRecentlySeen(","AddTomtomWaypoint(","AddWaypointUIWaypoint(")):
    end=next((j for j in range(i+1,len(lines)) if lines[j].startswith(("function ","local function "))),len(lines))
    print("SIDE_EFFECT_BOUNDARY",n,i+1,"\n".join(lines[i:min(end,i+65)]))
