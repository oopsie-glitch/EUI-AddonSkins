"""Verify and stage Posty 1.0.15 in ephemeral CI storage, never the addon ZIP."""
import hashlib, io, os, pathlib, re, urllib.request, zipfile
URL = "https://edge.forgecdn.net/files/9847/401/Posty_Foreverv1.0.15.zip"
SHA256 = "86069de0bdc4ab30ab711f50ea4c839042b58749cc9e65c5510cd3e8eb7bd54c"
data = urllib.request.urlopen(URL, timeout=60).read()
assert hashlib.sha256(data).hexdigest() == SHA256, "Posty source changed"
root = pathlib.Path("/tmp/posty-source")
with zipfile.ZipFile(io.BytesIO(data)) as z:
    assert len(data) < 2_000_000 and sum(i.file_size for i in z.infolist()) < 5_000_000
    entries = {n.replace(chr(92), "/"): n for n in z.namelist()}
    toc = z.read(entries["Posty_Forever/Posty_Forever.toc"]).decode("utf-8-sig").replace(chr(13), "")
    assert re.search(r"^## Version: 1.0.15$", toc, re.M)
    assert re.search(r"^## Interface: 16001$", toc, re.M)
    for path, name in entries.items():
        p = pathlib.PurePosixPath(path)
        assert not p.is_absolute() and ".." not in p.parts
        if not path.endswith(".lua") or not ("/core/" in path or "/modules/" in path): continue
        relative = pathlib.Path(*p.parts[1:])
        target = root / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(z.read(name))
    checks = {
        "core/Core.lua": ["PostyForever", "Postal_ModuleMenuButton", "function Postal:CreateAboutFrame()", "ChatterCopyFrame"],
        "core/DropDown.lua": ["function PostyDDM_Toggle(", "function PostyDDM_AddButton(", "PostyDDList", "dropDownFrame.initialize", "Layout(list)", "list:Show()"],
        "modules/QuickRecipients.lua": ["function QR:Refresh()", "PostyQR_Frame", "b.entry = e", "Layout()", "Reposition()"],
        "modules/Select.lua": ["PostalInboxCB", "PostalSelectOpenButton", "PostalSelectReturnButton"],
        "modules/QuickAttach.lua": ["Postal_QuickAttachButton17"],
        "modules/CarbonCopy.lua": ["function Postal_CarbonCopy:CreateButton()", "self.CreateButton = nil"],
    }
    for file, tokens in checks.items():
        text = (root / file).read_text(encoding="utf-8-sig")
        assert all(token in text for token in tokens), file
    dd = (root / "core/DropDown.lua").read_text()
    assert dd.index("dropDownFrame.initialize(dropDownFrame, level, menuList)") < dd.index("Layout(list)", dd.index("function PostyDDM_Toggle"))
print("Verified Posty Forever 1.0.15 / interface 16001; SHA256", SHA256)
print("Private menus, completed constructors, recipient recycling and borrowed Chatter fallback verified; source stays outside package/logs.")

# EUI public buttons leave text native; the optional state-label helper does not.
# Stage only that reviewed helper for source-backed ownership regression tests.
EUI_REF="3760057b3f3642df7827c0f821b9b097617cbc1a"
eui_url="https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+EUI_REF+"/EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"
engine=urllib.request.urlopen(eui_url,timeout=40).read().decode("utf-8-sig")
label=re.search(r"^function WSkin[.]StateButtonLabel\(.*?^end",engine,re.M|re.S)
assert label and 'HookScript("OnEnable", reflect)' in label.group(0) and 'SetTextColor(0.5, 0.5, 0.5)' in label.group(0)
button=engine[engine.index("local function ApplyButton("):engine.index("function WSkin.Button(")]
assert "SetFont(" not in button and "SetTextColor(" not in button
helper=root/"eui-state-label.lua";helper.write_text(label.group(0)+"\n")
adapter=pathlib.Path("EUIAddonSkins/Skins/PostyForever.lua").read_text()
assert "StateButtonLabel" not in adapter and "SetTextColor" not in adapter
assert 'PostyDDM_AddButton' not in adapter and 'local function Font(' not in adapter
print("Verified EUI button text ownership and exact state-label callback source",EUI_REF)
print("Candidate has no font/text-colour writes or dropdown text-builder hook; source helper remains outside package/logs.")

# Current public EUI button/panel code and the real raised-decoration contract.
# Never stage this helper inside the installation tree or print full source.
CURRENT_EUI_REF="2bf8113866f68e389788e45d0c4ab622a7a3b749"
current_url="https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+CURRENT_EUI_REF+"/"
engine=urllib.request.urlopen(current_url+"EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua",timeout=40).read().decode()
pixel=urllib.request.urlopen(current_url+"EllesmereUI_PixelPerfect.lua",timeout=40).read().decode()
assert 'Pool.CreateFrame("Frame", nil, borderFrame, "BackdropTemplate")' in pixel
assert 'bdFrame:SetFrameLevel(borderFrame:GetFrameLevel())' in pixel
assert 'border:SetFrameLevel(btn:GetFrameLevel() + BUTTON_BORDER.level)' in engine
def take(start,stop):return engine[engine.index(start):engine.index(stop,engine.index(start))]
parts=[
 take("function WSkin.CompleteSetup(","\n-------------------------------------------------------------------------------"),
 take("local function ButtonBorder(btn, d)","\nfunction WSkin.ButtonBorder(btn)"),
 take("local function ApplyButton(","\n-- Force a button"),
 take("function WSkin.Panel(","\n-- Strip an InsetFrameTemplate"),
 take("function WSkin.PageButton(","\n-- Find PrevPageButton"),
]
(root/"eui-button-panel.lua").write_text("\n".join(parts)+"\n")
print("Current EUI public button/panel source",CURRENT_EUI_REF,"engine SHA256",hashlib.sha256(engine.encode()).hexdigest(),"PixelPerfect SHA256",hashlib.sha256(pixel.encode()).hexdigest())
# Metadata only, scoped to native constructors. No source text or player data.
for file in ("core/DropDown.lua","modules/QuickRecipients.lua","modules/BlackBook.lua","modules/QuickAttach.lua"):
 text=(root/file).read_text(encoding="utf-8-sig")
 print("POSTY_LAYER_CONTRACT",file,
  "level writes",text.count(":SetFrameLevel("),"strata writes",text.count(":SetFrameStrata("),
  "entry writes",len(re.findall(r"\.entry\s*=",text)),
  "button/list ownership",sorted(set(re.findall(r'["\x27](Post(?:al|y)[A-Za-z0-9_]+)["\x27]',text))))



# Category shortcuts inherit an action-button icon, not item/quality metadata.
qa=(root/"modules/QuickAttach.lua").read_text(encoding="utf-8-sig")
start=qa.index("local function CreateQAButton(")
ctor=qa[start:qa.index("function Postal_QuickAttachHideButtons",start)]
assert 'ActionButtonTemplate' in ctor and 'TempButton.icon:SetTexture(texture)' in ctor
assert 'Postal_QuickAttachButtonClick' in ctor and 'AnyUp' in ctor
assert 'GetItemQuality' not in ctor and 'SetItemButtonQuality' not in ctor
item_parts=["local QUALITY_CHROMA=0.1; local _qTiles=setmetatable({}, {__mode='k'}); local _qHooked=false", "local ItemCrop={tiles=setmetatable({}, {__mode='k'}),insets=setmetatable({}, {__mode='k'}),hooked=false}", re.search(r"^local ITEM_SLOT_OVERLAYS = .*?$",engine,re.M).group(0)]
for name in ("WSkin.RingQuality","PaintQuality","OnItemButtonQuality","WSkin.QualityBorder","ItemCrop.OwnIcon","ItemCrop.DropMasks","WSkin.RemoveStockItemMask","ItemCrop.OnTexture","ItemCrop.Keep","WSkin.SetIconCrop","WSkin.SquareIcon","WSkin.ItemButton"):
 pattern=r"^(?:local )?function "+re.escape(name)+r"\(.*?^end"
 item_parts.append(re.search(pattern,engine,re.M|re.S).group(0))
(root/"eui-item-button.lua").write_text("\n".join(item_parts)+"\n")
print("Quick Attach category constructor/template/icon/action contract verified; SHA256",hashlib.sha256(ctor.encode()).hexdigest())
print("Exact public EUI ItemButton staged for layer-order regression; upstream stays outside package.")
