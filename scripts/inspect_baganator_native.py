"""Pinned author-package contract checks; no target execution or source in logs."""
import hashlib,json,re,urllib.request
from io import BytesIO
from zipfile import ZipFile
URL="https://edge.forgecdn.net/files/9826/681/Baganator-870.zip"
SHA256="0115c8f6afa673c80e29d2b4a63443c304447e75f42f6c6a49197b7436d8a003"
with urllib.request.urlopen(URL,timeout=40) as response:raw=response.read()
assert hashlib.sha256(raw).hexdigest()==SHA256
z=ZipFile(BytesIO(raw));assert z.testzip() is None
def read(path):return z.read("Baganator/"+path).decode("utf-8-sig").replace("\r\n","\n")
toc=read("Baganator.toc").replace(chr(92),"/");api=read("API/Main.lua")
init=read("Skins/Initialize.lua");native=read("Skins/EllesmereUI.lua")
assert "## Version: 870" in toc
interfaces=re.search(r"^## Interface: (.+)$",toc,re.M).group(1)
assert "120105" in interfaces and "16001" in interfaces
assert "Skins/Initialize.lua" in toc and "Skins/EllesmereUI.lua" in toc
public=re.findall(r"function Baganator[.]API[.]Skins[.]([A-Za-z_]+)\(",api)
assert set(public)=={"GetCurrentSkin","GetAllFrames","RegisterListener"}
compat=re.findall(r"Baganator[.]Skins\s*=\s*([^\n]+)",init)
assert len(compat)==1 and "AddFrame = addonTable.Skins.AddFrame" in compat[0] and "RegisterSkin" not in compat[0]
assert "function addonTable.Skins.RegisterSkin(label, key, initializer, skinner, constants, options, autoEnable)" in init
register=re.search(r'addonTable[.]Skins[.]RegisterSkin\("([^"]+)", "([^"]+)", ([^\n]+)',native)
assert register and register.group(1)=="Ellesmere UI" and register.group(2)=="ellesmereui"
assert 'IsAddOnLoading("EllesmereUI")' in native and "EllesmereUI.RegisterSkin" in native
assert "EUIAddonSkins" not in native
assert "SettingChanged" in init and "CURRENT_SKIN" in init and "GenerateFrameGroup" in init
assert "ReloadUI" not in init
print("AUTHOR_SOURCE_PASS",json.dumps({"version":870,"archive_sha256":SHA256,"interfaces":interfaces}))
print("PUBLIC_API_PASS",json.dumps(public))
print("PRIVATE_REGISTRATION_GATE_PASS; selectable RegisterSkin is not exported")
print("BUILTIN_PROVIDER_PASS",json.dumps({"label":register.group(1),"key":register.group(2),"requires_EUIAddonSkins":False,"registers_with_EUI":True}))
print("SWITCH_SOURCE_PASS; SettingChanged/current-skin/frame-group regeneration present; no ReloadUI call in skin manager")
print("NO_TARGET_CODE_EXECUTED_OR_BUNDLED; no source bodies emitted")
