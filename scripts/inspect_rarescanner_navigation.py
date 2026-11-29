"""Review only the pinned Forever test/navigation entry points as text."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
raw=urlopen("https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip").read()
assert sha256(raw).hexdigest()=="d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4"
z=ZipFile(BytesIO(raw))






from pathlib import Path
for n in z.namelist():
 if n.endswith(("RSNavigationMixin.lua","RSButtonHandler.lua","RSRecentlySeenTracker.lua","RareScanner.lua","RSConstants.lua","RSTomtom.lua","RSWaypointUI.lua","RSWaypoints.lua")):
  Path("/tmp/rarescanner-source/Forever",Path(n).name).write_bytes(z.read(n))
  if n.endswith(("RSTomtom.lua","RSWaypointUI.lua")):
   print("WAYPOINT_HELPER",n,"\n".join(z.read(n).decode("utf-8-sig").splitlines()[:54]))
print("NAVIGATION_SOURCE_VERIFIED")
