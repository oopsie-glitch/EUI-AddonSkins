"""Review only the pinned Forever test/navigation entry points as text."""
from urllib.request import urlopen
from zipfile import ZipFile
from io import BytesIO
from hashlib import sha256
raw=urlopen("https://github.com/andi-74/rarescanner-mirror/releases/download/v2026.11.29.06.26/RareScanner_FOREVER_1.60.1.14-forever.zip").read()
assert sha256(raw).hexdigest()=="d7a2245dd8818dd748dbfc0547a2afa72ad1413f6cfa61b20b0163a1fecd25e4"
z=ZipFile(BytesIO(raw))
for n in z.namelist():
 if not n.endswith((".lua",".xml")) or "ExternalLibs" in n:continue
 if "Nav" in n or "RecentlySeen" in n:print("PATH",n)
 lines=z.read(n).decode("utf-8-sig",errors="replace").splitlines()
 if n=="RareScanner/RareScanner.lua":
  for start,end in [(620,645),(790,835)]:
   print("ALERT",n,start,"\n".join(lines[start-1:end]))
 if n.endswith(".lua") and any("EnableNextButton" in l or "EnablePreviousButton" in l for l in lines):
  print("NAV_FILE",n)
  for i,l in enumerate(lines):
   if l.startswith("function "): print("FUNCTION",i+1,l)
 if n.endswith(".lua"):
  for i,l in enumerate(lines):
   if "LaunchTest" in l or "Launch Test" in l or ("test" in l.lower() and ("Test(" in l or "Test)" in l)):
    print("TEST_ENTRY",n,i+1,"\n".join(lines[max(0,i-1):i+3]))
