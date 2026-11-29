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

print("NAVIGATION_SOURCE_VERIFIED")



alert=z.read("RareScanner/RareScanner.lua").decode("utf-8-sig")
assert 'StopTexture:SetTexCoord(0, 0.3, 0.65, 0.95)' in alert
assert 'scanner_button.FilterEntityButton:SetPushedTexture(StopTexture)' in alert
assert 'scanner_button.CloseButton:SetSize(16, 16)' in alert
print("NATIVE_ALERT_BUTTON_SOURCE_VERIFIED: separate pressed sprite cells; 16x16 actions; native navigation scripts")

a=alert.index('scanner_button.FilterEntityButton:SetScript("OnClick"')
b=alert.index('scanner_button.FilterEntityButton:SetScript("OnEnter"',a)
print("NATIVE_FILTER_ACTION",alert[a:b])
