"""Strict approved scope, preserved histories, installed content and ZIP verification."""
import hashlib,json,os,subprocess
from pathlib import Path
from zipfile import ZipFile
m=json.loads(Path("docs/RELEASE_1.7.1_SOURCES.json").read_text())
def git(*a):return subprocess.check_output(["git",*a],text=True).strip()
def source(ref,p):return subprocess.check_output(["git","show",ref+":"+p])
for head in m["included"].values():
 subprocess.run(["git","merge-base","--is-ancestor",head,"HEAD"],check=True)
actual=set(git("rev-list","HEAD","^"+m["baseline"]).splitlines())
first=set(git("rev-list","--first-parent","HEAD","^"+m["baseline"]).splitlines())
parents=git("show","-s","--format=%P","HEAD").split()
if len(parents)==2 and parents[0]==m["baseline"]:
 assert git("rev-parse","HEAD^{tree}")==git("rev-parse",parents[1]+"^{tree}"),"Merge tree drift"
 first|=set(git("rev-list","--first-parent",parents[1],"^"+m["baseline"]).splitlines())
assert actual<=first|set(m["source_commits"]),"Unselected side branch"
changed=set(git("diff","--name-only",m["baseline"],"HEAD","--","EUIAddonSkins").splitlines())
assert changed==set(m["origins"])|set(m["metadata"])|{"EUIAddonSkins/CHANGELOG.md"},changed
for p in m["install_paths"]:
 before=source(m["origins"].get(p,m["baseline"]),p)
 if p in m["metadata"]:
  old=b'ns.VERSION = "1.7.0"' if p.endswith("Core.lua")else b"## Version: 1.7.0"
  assert before.count(old)==1
  before=before.replace(old,old.replace(b"1.7.0",b"1.7.1"))
 assert Path(p).read_bytes()==before,"Unexpected runtime content: "+p
assert len(m["install_paths"])==88
old=source(m["baseline"],"CHANGELOG.md").decode()
now=Path("CHANGELOG.md").read_text()
assert now.startswith("# Changelog\n\n## 1.7.1\n")and now[now.index("## 1.7.0"):]==old[old.index("## 1.7.0"):]
assert Path("EUIAddonSkins/CHANGELOG.md").read_text()==now and "goldenpipes"in now
notes=Path("docs/releases/v1.7.1.md").read_text().split("\n\n",1)[1]
assert now.split("## 1.7.1\n\n",1)[1].split("\n## 1.7.0",1)[0].replace("### ","## ").strip()==notes.strip()
catalog=json.loads(Path("scripts/skin_catalog.json").read_text())
assert len(catalog)==54
assert len({x[0]if not x[0].startswith("ShortestPathForever")else"ShortestPathForever"for x in catalog})==51
zpath=Path("EUIAddonSkins-1.7.1.zip")
with ZipFile(zpath)as z:
 assert z.testzip()is None and len(z.namelist())==88
 assert set(z.namelist())==set(m["install_paths"])
 assert {n.split("/")[0]for n in z.namelist()}=={"EUIAddonSkins"}
 for n in z.namelist():assert z.read(n)==Path(n).read_bytes()==source("HEAD",n),n
 assert z.read("EUIAddonSkins/LICENSE")==Path("LICENSE").read_bytes()
 root=Path(os.environ.get("RC_INSTALL_ROOT","/tmp/release171-verify"))
 if root.exists():
  actual={p.relative_to(root).as_posix():p.read_bytes()for p in root.rglob("*")if p.is_file()}
  assert actual=={n:z.read(n)for n in z.namelist()}
 result={"commit":git("rev-parse","HEAD"),"version":"1.7.1","files":88,"skin_factories":54,"addons":51,
 "zip_sha256":hashlib.sha256(zpath.read_bytes()).hexdigest(),
 "runtime_tree_sha256":hashlib.sha256(b"".join(n.encode()+z.read(n)for n in sorted(z.namelist()))).hexdigest(),
 "changed_install_files":sorted(set(m["origins"])|set(m["metadata"])),
 "independent_artifact_verification":root.exists()}
Path("release-1.7.1-package.json").write_text(json.dumps(result,indent=2)+"\n")
print("RELEASE_171_PASS",json.dumps(result,sort_keys=True),flush=True)
