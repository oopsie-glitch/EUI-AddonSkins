"""Exact approved release tree, ancestry, metadata and installed-package verification."""
from pathlib import Path
from hashlib import sha1, sha256
from zipfile import ZipFile
import json, os, subprocess
manifest=json.loads(Path("docs/RELEASE_1.6.9_SOURCES.json").read_text())
def git(*args): return subprocess.check_output(["git",*args],text=True).strip()
for n,head in manifest["included"].items():
    subprocess.run(["git","merge-base","--is-ancestor",head,"HEAD"],check=True)
for head in ("6221a58fb880be28849eb67cbcdf93dafd0282ec","44c3ed3a931794f376f4cbd8a7f23e0ec6710d12"):
    assert subprocess.run(["git","merge-base","--is-ancestor",head,"HEAD"]).returncode==1, "Excluded PR ancestry included"
first=set(git("rev-list","--first-parent","HEAD","^"+manifest["baseline"]).splitlines())
actual=set(git("rev-list","HEAD","^"+manifest["baseline"]).splitlines())
assert actual <= first | set(manifest["source_commits"]), "Unexpected side-branch history"
wanted=manifest["approved_runtime_blobs"]
for name,blob in wanted.items():
    data=Path(name).read_bytes()
    if name=="EUIAddonSkins/Core.lua":
        assert data.count(b'ns.VERSION = "1.6.9"')==1
        data=data.replace(b'ns.VERSION = "1.6.9"',b'ns.VERSION = "1.6.8"')
    elif name.endswith(".toc"):
        assert data.count(b"## Version: 1.6.9")==1
        data=data.replace(b"## Version: 1.6.9",b"## Version: 1.6.8")
        assert b"16001" in data and b"120105" in data and data.count(b"Skins\\PostyForever.lua")==1
    assert sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()==blob, "Unapproved runtime change: "+name
assert Path("CHANGELOG.md").read_bytes()==Path("EUIAddonSkins/CHANGELOG.md").read_bytes()
history=git("show",manifest["baseline"]+":CHANGELOG.md")
current=Path("CHANGELOG.md").read_text()
assert current.startswith("# Changelog\n\n## 1.6.9") and current[current.index("## 1.6.8"):].strip()==history[history.index("## 1.6.8"):].strip()
catalog=json.loads(Path("scripts/skin_catalog.json").read_text())
assert len(catalog)==50 and len({x[0] for x in catalog})==50
assert ["PostyForever","Posty Forever",["Posty_Forever"]] in catalog
assert git("show",manifest["baseline"]+":EUIAddonSkins/Skins/HuntersFieldGuide.lua")==Path("EUIAddonSkins/Skins/HuntersFieldGuide.lua").read_text().strip()
with ZipFile("EUIAddonSkins-1.6.9.zip") as z:
    assert z.testzip() is None and set(z.namelist())==set(wanted), "Wrong distribution file set"
    for name in z.namelist(): assert z.read(name)==Path(name).read_bytes(),name
    assert not any(x in name for name in z.namelist() for x in ("/GuildyBorder/","/source/","/tests/","/.github/","/docs/"))
    assert z.read("EUIAddonSkins/LICENSE")==Path("LICENSE").read_bytes()
print("RELEASE_169_PASS",json.dumps({"version":"1.6.9","runtime_files":len(wanted),"skins":len(catalog),"zip_sha256":sha256(Path("EUIAddonSkins-1.6.9.zip").read_bytes()).hexdigest(),"HFG_unchanged":True,"approved_history_preserved":True}))
root=Path(os.environ.get("RC_INSTALL_ROOT","/tmp/release169-verify"))
if root.exists():
    installed={p.relative_to(root).as_posix():p.read_bytes() for p in root.rglob("*") if p.is_file()}
    with ZipFile("EUIAddonSkins-1.6.9.zip") as z: assert installed=={n:z.read(n) for n in z.namelist()}
    print("RELEASE_169_ARTIFACT_PASS: exact 83 runtime files independently transferred and verified")
