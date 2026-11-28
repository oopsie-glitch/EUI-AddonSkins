"""Compare the installed artifact against an independent exact-commit rebuild."""
from pathlib import Path
from zipfile import ZipFile
root=Path("/tmp/posty-verify")
with ZipFile("EUIAddonSkins.zip") as archive:
    expected={name:archive.read(name) for name in archive.namelist()}
actual={p.relative_to(root).as_posix():p.read_bytes() for p in root.rglob("*") if p.is_file()}
assert actual==expected, "Uploaded install tree differs from validated commit"
assert "EUIAddonSkins/Skins/PostyForever.lua" in actual
assert not any("Posty_Forever/" in name or "/tests/" in name or "/scripts/" in name for name in actual)
print("Verified all",len(actual),"packaged runtime files byte-for-byte; no upstream addon or development files.")
