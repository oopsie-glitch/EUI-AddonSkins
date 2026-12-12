"""Publish only the authorized #121 approved compatibility release after combined main CI succeeds."""
import base64,hashlib,io,json,os,subprocess,sys,urllib.request,urllib.error,urllib.parse,zipfile
from pathlib import Path
REPO="oopsie-glitch/EUI-AddonSkins"
TAG="v1.7.1"
VERSION="1.7.1"
APPROVED=["13fca7af404b1779b4acd5155aa889387aac13ae","97cedf7c8cb9709ab389448bf06068486f78d2e5"]
BASE="34e042ef9c61833cfeb7615f20d833eb0b8b9f6a"
token=os.environ["GH_TOKEN"]
API="https://api.github.com/repos/"+REPO
headers={"Authorization":"Bearer "+token,"Accept":"application/vnd.github+json","X-GitHub-Api-Version":"2022-11-28","User-Agent":"EUI-AddonSkins-authorized-release"}
def api(path,method="GET",data=None,missing=False):
 req=urllib.request.Request(API+path,headers=headers,method=method,
  data=None if data is None else json.dumps(data).encode())
 try:
  with urllib.request.urlopen(req,timeout=60)as r:
   raw=r.read()
   return json.loads(raw)if raw else None
 except urllib.error.HTTPError as e:
  if missing and e.code==404:return None
  raise
def git(*a):return subprocess.check_output(["git",*a],text=True).strip()
def verify_zip(raw):
 with zipfile.ZipFile(io.BytesIO(raw))as z:
  m=json.loads(Path("docs/RELEASE_1.7.1_SOURCES.json").read_text())
  assert z.testzip()is None and len(z.namelist())==88
  assert set(z.namelist())==set(m["install_paths"])
  for n in z.namelist():assert z.read(n)==Path(n).read_bytes(),n
  assert z.read("EUIAddonSkins/LICENSE")==Path("LICENSE").read_bytes()
 return hashlib.sha256(raw).hexdigest()
class NoRedirect(urllib.request.HTTPRedirectHandler):
 def redirect_request(self,req,fp,code,msg,h,newurl):return None
def asset_bytes(asset):
 req=urllib.request.Request(API+"/releases/assets/"+str(asset["id"]),
  headers=dict(headers,Accept="application/octet-stream"))
 try:
  with urllib.request.build_opener(NoRedirect).open(req,timeout=60)as r:return r.read()
 except urllib.error.HTTPError as e:
  if e.code not in (301,302,303,307,308):raise
  url=e.headers["Location"]
  assert urllib.parse.urlsplit(url).scheme=="https"
  # Do not forward the repository token to the signed asset host.
  with urllib.request.urlopen(url,timeout=120)as r:return r.read()
pr=api("/pulls/121")
assert pr["merged"]and pr["base"]["ref"]=="main"and pr["head"]["repo"]["full_name"]==REPO
sha=pr["merge_commit_sha"]
assert sha==os.environ["RELEASE_SHA"]==git("rev-parse","HEAD")
assert api("/git/ref/heads/main")["object"]["sha"]==sha,"main moved"
assert git("rev-parse",pr["head"]["sha"]+"^{tree}")==git("rev-parse","HEAD^{tree}")
assert git("show","-s","--format=%P","HEAD").split()==[BASE,pr["head"]["sha"]],"Unexpected merge parents"
for approved in APPROVED:subprocess.run(["git","merge-base","--is-ancestor",approved,"HEAD"],check=True)
runs=api("/actions/runs?head_sha="+pr["head"]["sha"]+"&per_page=100")["workflow_runs"]
assert any(r["name"]=="Release 1.7.1 combined audit"and r["conclusion"]=="success"for r in runs),"Final combined CI missing"
assert any(r["name"]=="Validate addon"and r["conclusion"]=="success"for r in runs),"Final standard CI missing"
mainruns=api("/actions/runs?head_sha="+sha+"&per_page=100")["workflow_runs"]
assert any(r["name"]=="Release 1.7.1 combined audit"and r["conclusion"]=="success"and r["event"]=="push"and r["head_branch"]=="main"for r in mainruns),"Combined merge-commit CI missing"
assert any(r["name"]=="Validate addon"and r["conclusion"]=="success"and r["event"]=="push"for r in mainruns),"Merge-commit standard CI missing"
latest=api("/releases/latest")
assert latest["tag_name"]in("v1.7.0","v1.7.1"),"Unexpected release state"
subprocess.run([sys.executable,"scripts/package.py"],check=True)
subprocess.run([sys.executable,"scripts/check_release_1_7_1.py"],check=True)
assert os.environ.get("WAGO_API_TOKEN"),"Required existing Wago credential unavailable"
raw=Path("EUIAddonSkins-1.7.1.zip").read_bytes()
digest=verify_zip(raw)
notes=Path("docs/releases/v1.7.1.md").read_text().split("\n\n",1)[1]
changelog=Path("CHANGELOG.md").read_text()
assert notes.strip()==changelog.split("## 1.7.1\n\n",1)[1].split("\n## 1.7.0",1)[0].replace("### ","## ").strip()
existing=api("/git/ref/tags/"+TAG,missing=True)
if existing:
 obj=existing["object"]
 assert obj["type"]=="tag","Expected immutable annotated release tag"
 tag=api("/git/tags/"+obj["sha"])
 assert tag["object"]["sha"]==sha and tag["object"]["type"]=="commit","Existing tag points elsewhere"
else:
 subprocess.run(["git","config","user.name","github-actions[bot]"],check=True)
 subprocess.run(["git","config","user.email","41898282+github-actions[bot]@users.noreply.github.com"],check=True)
 subprocess.run(["git","tag","-a",TAG,sha,"-m","EUI AddonSkins 1.7.1"],check=True)
 auth=base64.b64encode(("x-access-token:"+token).encode()).decode()
 # Keep authentication out of command arguments and output.
 pushenv=dict(os.environ,GIT_CONFIG_COUNT="1",GIT_CONFIG_KEY_0="http.https://github.com/.extraheader",
  GIT_CONFIG_VALUE_0="AUTHORIZATION: basic "+auth)
 subprocess.run(["git","push","origin","refs/tags/"+TAG],env=pushenv,check=True)
ref=api("/git/ref/tags/"+TAG)
assert ref["object"]["type"]=="tag"and api("/git/tags/"+ref["object"]["sha"])["object"]["sha"]==sha
release=api("/releases/tags/"+TAG,missing=True)
if release is None:
 release=api("/releases","POST",{"tag_name":TAG,"target_commitish":sha,"name":"EUI AddonSkins v1.7.1",
  "body":notes,"draft":True,"prerelease":False})
assert release["tag_name"]==TAG and not release["prerelease"]
assets=api("/releases/"+str(release["id"])+"/assets")
matches=[a for a in assets if a["name"]=="EUIAddonSkins-1.7.1.zip"]
assert len(matches)<=1
if matches:
 asset=matches[0]
 verify_zip(asset_bytes(asset)) # Reuse an existing correct asset, never duplicate or overwrite it.
else:
 url="https://uploads.github.com/repos/"+REPO+"/releases/"+str(release["id"])+"/assets?name=EUIAddonSkins-1.7.1.zip"
 req=urllib.request.Request(url,data=raw,headers=dict(headers,**{"Content-Type":"application/zip"}),method="POST")
 with urllib.request.urlopen(req,timeout=120)as r:asset=json.load(r)
 uploaded=asset_bytes(asset)
 assert verify_zip(uploaded)==digest,"Uploaded asset differs"
release=api("/releases/"+str(release["id"]),"PATCH",{"name":"EUI AddonSkins v1.7.1","body":notes,
 "draft":False,"prerelease":False,"make_latest":"true"})
public=api("/releases/latest")
assert public["id"]==release["id"]and public["tag_name"]==TAG and not public["draft"]and not public["prerelease"]
with urllib.request.urlopen(asset["browser_download_url"],timeout=120)as r:downloaded=r.read()
public_digest=verify_zip(downloaded)
if not matches:assert public_digest==digest
result={"version":VERSION,"commit":sha,"tag":TAG,"tag_object":ref["object"]["sha"],
 "release_url":release["html_url"],"asset_url":asset["browser_download_url"],"asset_id":asset["id"],
 "files":88,"sha256":public_digest,"bytes":len(downloaded),"public_download_verified":True}
Path("release-1.7.1-published.json").write_text(json.dumps(result,indent=2)+"\n")
print("PUBLISHED_VERIFIED",json.dumps(result,sort_keys=True),flush=True)
# GITHUB_TOKEN pushes do not recursively start Actions; use the documented
# existing Wago workflow's explicit dispatch exactly once.
prior=api("/actions/workflows/wago-release.yml/runs?head_sha="+sha+"&per_page=100")["workflow_runs"]
matching=[r for r in prior if r["head_branch"]==TAG]
if not matching:
 api("/actions/workflows/wago-release.yml/dispatches","POST",{"ref":TAG,"inputs":{"release_tag":TAG}})
 print("WAGO_EXISTING_WORKFLOW_DISPATCHED",TAG,flush=True)
else:
 assert all(r["conclusion"]in(None,"success","skipped")for r in matching),"Existing Wago attempt failed; inspect before retrying"
 print("WAGO_EXISTING_WORKFLOW_ALREADY_PRESENT",flush=True)
