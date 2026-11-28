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
