"""Read-only cloud three-way integration plan; no push, merge to main or publication."""
import json,subprocess,tempfile,pathlib
BASE="5648e521a89d4715128aaf7fa3c7427790203b5e"
HEADS=[[109,"70fc50eb861448e4a46e767cf868b3b39198d4b2"],[111,"776f33ba9f87010cd3b962bb136173f7871cf2f5"],[115,"c5647441b3506704c69c6c0ce781f9dad6332787"],[116,"bfda3bd339afe33268985c7e32cef7cf55d6f5d1"],[112,"4464ae03c7e6c261dd06ad38ed8d4a38bbad19ac"],[114,"29f57188762c3e49432ae2c65e8975f55155d829"]]
def git(*args,check=True):
 r=subprocess.run(["git",*args],capture_output=True,check=check)
 return r.stdout
def tree(sha):
 return {line.split("\t",1)[1]:tuple(line.split("\t",1)[0].split())for line in git("ls-tree","-r",sha).decode().splitlines()}
def data(sha):return git("cat-file","blob",sha)
base=tree(BASE);current=dict(base)
for n,head in HEADS:
 git("fetch","origin",head)
 their=tree(head);changes=[];conflicts=[]
 for path in sorted(set(base)|set(their)):
  b=base.get(path);t=their.get(path);o=current.get(path)
  if b==t:continue
  if o==t:continue
  if o==b:
   changes.append({"path":path,"mode":t[0]if t else"100644","type":"blob","sha":t[2]if t else None})
   if t:current[path]=t
   else:current.pop(path,None)
   continue
  assert b and o and t,("add/delete conflict",path)
  with tempfile.TemporaryDirectory()as tmp:
   paths=[pathlib.Path(tmp)/x for x in ("ours","base","theirs")]
   for p,item in zip(paths,(o,b,t)):p.write_bytes(data(item[2]))
   r=subprocess.run(["git","merge-file","-p",*map(str,paths)],capture_output=True)
   text=r.stdout.decode()
   if r.returncode:
    conflicts.append({"path":path,"content":text})
   else:
    changes.append({"path":path,"mode":t[0],"type":"blob","content":text})
    # Store only in the ephemeral object database for following three-way steps.
    blob=subprocess.run(["git","hash-object","-w","--stdin"],input=r.stdout,capture_output=True,check=True).stdout.decode().strip()
    current[path]=(t[0],"blob",blob)
 print("RELEASE_PLAN_STEP "+json.dumps({"pr":n,"head":head,"changes":changes,"conflicts":conflicts},ensure_ascii=False))
 if conflicts:
  print("RELEASE_PLAN_STOP conflicts require review");break
