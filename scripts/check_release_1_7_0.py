"""Exact six-PR release scope, history, versions and installable bytes. Never publishes."""
from pathlib import Path
from hashlib import sha1,sha256
from zipfile import ZipFile
import subprocess,json,os
m=json.loads(Path("docs/RELEASE_1.7.0_SOURCES.json").read_text())
def git(*a):return subprocess.check_output(["git",*a],text=True).strip()
for n,head in m["included"].items():
 subprocess.run(["git","merge-base","--is-ancestor",head,"HEAD"],check=True)
actual=set(git("rev-list","HEAD","^"+m["baseline"]).splitlines())
first=set(git("rev-list","--first-parent","HEAD","^"+m["baseline"]).splitlines())
parents=git("show","-s","--format=%P","HEAD").split()
if len(parents)==2 and parents[0]==m["baseline"]:
 assert git("rev-parse","HEAD^{tree}")==git("rev-parse",parents[1]+"^{tree}"),"Merge tree differs from validated PR head"
 first|=set(git("rev-list","--first-parent",parents[1],"^"+m["baseline"]).splitlines())
assert actual<=first|set(m["source_commits"]),"Unexpected side-branch history"
# Version-only promotion: every installation byte except four version declarations
# must equal the exact in-game-approved candidate, not merely an earlier PR.
approved=m["approved_candidate"]
for p in m["approved_runtime_blobs"]:
 before=subprocess.check_output(["git","show",approved+":"+p])
 after=Path(p).read_bytes()
 if p in m["metadata_edits"]:
  old=b'ns.VERSION = "1.6.10"' if p.endswith("Core.lua") else b"## Version: 1.6.10"
  new=old.replace(b"1.6.10",b"1.7.0")
  assert before.count(old)==1 and after==before.replace(old,new),"Not a version-only change: "+p
 else:
  assert after==before,"Approved candidate runtime changed: "+p
assert len(m["approved_runtime_blobs"])==88
# Every adapter stays byte-identical to its selected approved head or published main.
for p,wanted in m["approved_runtime_blobs"].items():
 data=Path(p).read_bytes()
 assert sha1(b"blob "+str(len(data)).encode()+b"\0"+data).hexdigest()==wanted,p
 if p.startswith("EUIAddonSkins/Skins/"):
  origin=m["approved_origins"].get(p,m["baseline"])
  assert data==subprocess.check_output(["git","show",origin+":"+p]),"Adapter drift: "+p
for p in m["metadata_edits"]:
 data=Path(p).read_text()
 assert ('ns.VERSION = "1.7.0"' if p.endswith("Core.lua") else "## Version: 1.7.0") in data
 if p.endswith(".toc"):assert "16001" in data and "120105" in data
assert Path("CHANGELOG.md").read_bytes()==Path("EUIAddonSkins/CHANGELOG.md").read_bytes()
old=git("show",m["baseline"]+":CHANGELOG.md")
now=Path("CHANGELOG.md").read_text()
assert now[now.index("## 1.6.9"):].strip()==old[old.index("## 1.6.9"):].strip()
assert now.startswith("# Changelog\n\n## 1.7.0\n") and "\n## 1.6.10" not in now
assert "goldenpipes" in now
catalog=json.loads(Path("scripts/skin_catalog.json").read_text())
assert len(catalog)==54 and len({x[0]for x in catalog})==54
assert len({x[0] if not x[0].startswith("ShortestPathForever") else "ShortestPathForever" for x in catalog})==51
# Exact selected bytes above exclude the rejected LFG experiment and Direction Arrow skinning.
with ZipFile("EUIAddonSkins-1.7.0.zip")as z:
 assert z.testzip()is None and set(z.namelist())==set(m["approved_runtime_blobs"])
 assert {n.split("/")[0]for n in z.namelist()}=={"EUIAddonSkins"}
 for n in z.namelist():assert z.read(n)==Path(n).read_bytes(),n
 assert z.read("EUIAddonSkins/LICENSE")==Path("LICENSE").read_bytes()
 assert not any(part in n for n in z.namelist() for part in ("/tests/","/.github/","/source/","/docs/"))
 result={"commit":git("rev-parse","HEAD"),"version":m["version"],"runtime_files":len(z.namelist()),"skin_factories":54,"supported_addons":51,
 "zip_sha256":sha256(Path("EUIAddonSkins-1.7.0.zip").read_bytes()).hexdigest(),
 "runtime_tree_sha256":sha256(b"".join(n.encode()+z.read(n)for n in sorted(z.namelist()))).hexdigest()}
 root=Path(os.environ.get("RC_INSTALL_ROOT","/tmp/release170-verify"))
 if root.exists():
  actual={p.relative_to(root).as_posix():p.read_bytes()for p in root.rglob("*")if p.is_file()}
  assert actual=={n:z.read(n)for n in z.namelist()}
  result["independent_artifact_verification"]=True
 print("RELEASE_170_PASS",json.dumps(result,sort_keys=True))
 Path("release-1.7.0-package.json").write_text(json.dumps(result,indent=2)+"\n")
