# Historical rendering probe

Research only. Extract the Python fence to a temporary file and run from this repository with Python 3 and liblua5.4. No package or upstream source is modified. Existing adapter scripts temporarily substitute historical adapters on the isolated runner and restore them in `finally`; this is not a change to released code. Sources use immutable commits. PixelPerfect/client frame construction is modeled; this is not live rendering, FPS or taint proof.

```python
"""Read-only historical research; sources/fixtures stay on this runner."""
import ctypes, hashlib, json, os, re, statistics, time, urllib.request
from pathlib import Path
versions=[{"tag":"v9.8.5","sha":"6c7968460b05b78e36cf074f50e855997d8e18c6","date":"2026-11-14T05:43:12Z"},{"tag":"v9.8.6","sha":"0780ce8c954f6c355af818391d0ecee52e36fff8","date":"2026-11-14T21:46:16Z"},{"tag":"v9.8.7","sha":"d5e45ecc127cad4fa457fa57e57a93d80163f4d0","date":"2026-11-16T02:07:23Z"},{"tag":"v9.8.8","sha":"a3063140cf14e0e6e220e13b9046a85fc436244b","date":"2026-11-16T06:23:32Z"},{"tag":"v9.8.9","sha":"f9578dbadec915ffce98d9e497b8f8cee121db5d","date":"2026-11-18T07:43:50Z"},{"tag":"v9.9","sha":"9409539138b09a2d82bbf37981875308015e600b","date":"2026-11-19T07:41:06Z"},{"tag":"v9.9.1","sha":"8abfcbf6afa4129369cdc9fb5e03e96d1fdd94e5","date":"2026-11-20T01:49:23Z"},{"tag":"v9.9.2","sha":"e95e531ad99ddb8ae3901c4fdc9fffd98e7f56bb","date":"2026-11-22T07:16:54Z"},{"tag":"v9.9.3","sha":"a3b0ae5d81d11227289f812d73b11e84673d85c6","date":"2026-11-25T04:53:00Z"},{"tag":"v9.9.4","sha":"3faa39b7df83da79efabc10265d895a130152dc9","date":"2026-11-25T08:33:32Z"},{"tag":"v9.9.5","sha":"7586e8b6d1cb9bc9841a58c67a9533ee98eb72f1","date":"2026-11-26T08:27:45Z"},{"tag":"v9.9.6","sha":"8c3d32e2745cf218dc279459994ff168f47418a8","date":"2026-11-27T08:23:02Z"},{"tag":"v10.0","sha":"fd5a4a19b6f5035e26d51928b79b2c912f4667df","date":"2026-12-01T16:42:10Z"},{"tag":"v10.0.1","sha":"d316205bd8a0af674da4480b8331a8c46b7d98ed","date":"2026-12-01T18:17:24Z"},{"tag":"v10.0.2","sha":"d039ce910072949b1eeeb5504ca7f390ef259b0a","date":"2026-12-01T18:49:01Z"},{"tag":"v10.0.3","sha":"a7c6b4b12a6917f145d8b89907dd8626c2fcc3bc","date":"2026-12-01T19:47:31Z"},{"tag":"v10.0.4","sha":"501e58dbdf08aeba6b372f55aef8ed8122f98f60","date":"2026-12-02T04:24:24Z"},{"tag":"v10.0.5","sha":"df0d3f7518ae6e83adf0152aafa5761639f2203b","date":"2026-12-02T12:18:42Z"},{"tag":"v10.0.6","sha":"1f5dff3231765092bdad045c167b8c8dc0501b52","date":"2026-12-03T04:36:06Z"},{"tag":"v10.0.7","sha":"626f146ddad0f2453d8b655bbef2011e95588cdc","date":"2026-12-03T10:44:01Z"},{"tag":"v10.0.8","sha":"a6227d45d5b6e42938075790eac768c250243a21","date":"2026-12-07T20:22:10Z"},{"tag":"v10.0.9","sha":"122da96c7cd902659341107c9b1ab34f25a45463","date":"2026-12-08T18:06:09Z"},{"tag":"v10.1","sha":"a91db00da92a9739353e2a28654d081fd3d80790","date":"2026-12-10T11:58:14Z"},{"tag":"v10.1.1","sha":"5f44aa84c49eadf80628141fa3fadafc12a23335","date":"2026-12-10T18:24:33Z"},{"tag":"v10.1.2","sha":"b9de6a68abdf6578ad628c6b698eebdf82773992","date":"2026-12-11T08:56:43Z"}]
def fetch(ref,path):
 url="https://raw.githubusercontent.com/EllesmereGaming/EllesmereUI/"+ref+"/"+path
 for attempt in range(3):
  try:
   with urllib.request.urlopen(url,timeout=40) as r:return r.read().decode()
  except Exception:
   if attempt==2:raise
   time.sleep(2)
oldpath="EllesmereUIBlizzardSkin/EllesmereUIBlizzardSkin_WindowEngine.lua"
newpath="EllesmereUIBlizzardSkin/Core/EUI_BlizzardSkin_WindowEngine.lua"
prefix=Path("tests/legacy_controls_spec.lua").read_text().split("local auditScans =",1)[0]
prefix=prefix.replace("function f:CreateTexture() local t = texture(nil, self);","function f:CreateTexture(_,layer,_,sub) local t = texture(nil,self);t:SetDrawLayer(layer or 'ARTWORK',sub or 0);")
lua=ctypes.CDLL("liblua5.4.so.0")
lua.luaL_newstate.restype=ctypes.c_void_p
for name,args in {"luaL_openlibs":[ctypes.c_void_p],"lua_close":[ctypes.c_void_p],"luaL_loadbufferx":[ctypes.c_void_p,ctypes.c_char_p,ctypes.c_size_t,ctypes.c_char_p,ctypes.c_char_p],"lua_pcallk":[ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p],"lua_tolstring":[ctypes.c_void_p,ctypes.c_int,ctypes.c_void_p],"lua_getglobal":[ctypes.c_void_p,ctypes.c_char_p]}.items():getattr(lua,name).argtypes=args
lua.lua_tolstring.restype=ctypes.c_char_p
def run(code):
 s=lua.luaL_newstate();lua.luaL_openlibs(s)
 try:
  b=code.encode();rc=lua.luaL_loadbufferx(s,b,len(b),b"@render-history-research",None)
  if not rc:rc=lua.lua_pcallk(s,0,0,0,0,None)
  if rc:raise RuntimeError(lua.lua_tolstring(s,-1,None).decode())
  lua.lua_getglobal(s,b"AUDIT_RESULT");return json.loads(lua.lua_tolstring(s,-1,None).decode())
 finally:lua.lua_close(s)
def fn(code,name):
 m=re.search(r"^(?:local )?function "+re.escape(name)+r"\(.*?^end",code,re.M|re.S)
 assert m,name
 return m.group(0)
prelude=r'''
local WSkin={}
local FFD=setmetatable({},{__mode='k'})
local function GetFFD(f)if not FFD[f]then FFD[f]={}end;return FFD[f]end
local setupInProgress=setmetatable({},{__mode='k'})
local Theme={bgR=.08,bgG=.08,bgB=.08,bgA=.92,insetR=.04,insetG=.04,insetB=.04,insetA=.85}
local BUTTON_BORDER={level=2}
local decorated={}
local function strip(f)
 local b=frame('Frame',nil,f);b:SetFrameLevel(f:GetFrameLevel())
 for i=1,4 do local t=b:CreateTexture(nil,'BORDER',nil,-7);t:SetSize(1,20);t:SetColorTexture(.2,.2,.2,1)end
 return b
end
local EUI={RegisterPxReapply=function()end}
function WSkin.PixelSnap(b,f)b:SetAllPoints(f)end
local function PaintButtonBorder(b)
 local edge=frame('Frame',nil,b);edge:SetFrameLevel(b:GetFrameLevel())
 edge:SetBackdrop({edgeFile='pixels',edgeSize=14,bgFile=EMPTY_BG and '' or nil})
 decorated[#decorated+1]=edge
end
local function AddBorder(f)
 if GetFFD(f).border then return end
 GetFFD(f).border=true;strip(f)
end
local function FadeRegions(f,keep)
 for _,t in ipairs({f:GetRegions()})do if t:GetObjectType()=='Texture'and not(keep and keep[t])then t:SetAlpha(0)end end
end
local function Register()end
local function TrackControl()end
local function ResolveTheme()end
local ItemCrop={OwnIcon=function(b)return b.icon end,DropMasks=function()end}
local ITEM_SLOT_OVERLAYS={}
function WSkin.SquareIcon(t)t:SetTexCoord(.08,.92,.08,.92)end
'''
test=r'''
S.Button=WSkin.Button
S.Panel=WSkin.Panel
S.GetPanelColor=function()return .08,.08,.08,.92 end
local root=frame('Frame','AuditRoot')
local button=frame('Button','AuditTextButton',root)
button.label=button:CreateFontString(nil,'ARTWORK','GameFontNormal');button.label:SetText('native')
local native=frame('Frame','NativeContentPanel',root);native:SetBackdrop({bgFile='native',edgeFile='native'})
local extra=frame('Button','NativeLateButton',button)
extra.label=extra:CreateFontString(nil,'ARTWORK','GameFontNormal');extra.label:SetText('child')
local module={}
ns.RegisterModule=function(id,label,available,install)install(S,module)end
assert(loadfile('EUIAddonSkins/Scoped.lua'))('EUIAddonSkins',ns)
ns.RegisterScopedSkin('Audit','Audit',{softBorders=true,roots=function()return{{frame=root,mode='controls'}}end})
local function flush()
 local guard=0
 while #timers>0 do guard=guard+1;assert(guard<100);local batch=timers;timers={};for _,f in ipairs(batch)do f()end end
end
flush()
local fills=0
for _,edge in ipairs(decorated)do if GetFFD(edge).bg then fills=fills+1;assert(edge:GetFrameLevel()>button:GetFrameLevel())end end
assert(GetFFD(native).bg,'native content panel must still be skinned')
assert(GetFFD(extra).skinned,'handled parent must not skip real child controls')
assert((fills>0)==(EXPECT_RAISED and EMPTY_BG),'shared reproduction unexpected')
local function count()
 local n,t=0,0
 local function walk(f)n=n+1;t=t+#f.regions;for _,c in ipairs(f.children)do walk(c)end end
 walk(root);return n,t
end
local n,t=count();local h=hooksCreated
collectgarbage('collect');local mem=collectgarbage('count');collectgarbage('stop')
local start=os.clock()
for i=1,1000 do module.refresh();flush()end
local ms=(os.clock()-start)*1000
local churn=collectgarbage('count')-mem;collectgarbage('restart');collectgarbage('collect')
local retained=collectgarbage('count')-mem
local nn,tt=count();assert(n==nn and t==tt and h==hooksCreated,'warm growth')
enabled=false;module.refresh();flush();assert(n==select(1,count()))
enabled=true
-- Run the real public Button and ItemButton entry points on a BACKGROUND/0 icon.
local iconButton=frame('Button')
iconButton.icon=iconButton:CreateTexture(nil,'BACKGROUND',nil,0);iconButton.icon:SetTexture('category')
WSkin.Button(iconButton,{'icon'})
local fill=assert(GetFFD(iconButton).bg)
assert(fill.layer=='BACKGROUND'and(fill.sublevel or 0)==0 and iconButton.regions[1]==iconButton.icon)
assert(iconButton.regions[2]==fill,'generic button fill must be later than native icon')
local item=frame('Button');item.icon=item:CreateTexture(nil,'BACKGROUND',nil,0)
WSkin.ItemButton(item,{icon=item.icon})
assert(item.regions[2].layer=='BACKGROUND'and item.regions[2].sublevel==-7,'item plate must be below icon')
AUDIT_RESULT=string.format('{"raised":%s,"empty_bg":%s,"false_panels":%d,"frames":%d,"textures":%d,"hooks":%d,"warm_ms":%.6f,"churn_KiB":%.6f,"retained_KiB":%.6f}',tostring(EXPECT_RAISED),tostring(EMPTY_BG),fills,n,t,h,ms,churn,retained)
'''
rows=[]
for v in versions:
 path=oldpath if v["tag"].startswith("v9.") else newpath
 e=fetch(v["sha"],path)
 pixel=fetch(v["sha"],"EllesmereUI_PixelPerfect.lua")
 raised="local function ButtonBorder(btn, d)"in e
 parts=[fn(e,"WSkin.CompleteSetup")]
 if raised:parts.append(fn(e,"ButtonBorder"))
 parts += [fn(e,"ApplyButton"),fn(e,"WSkin.Button"),fn(e,"WSkin.Panel"),fn(e,"WSkin.ItemButton")]
 code=prefix+prelude+"\n"+"\n".join(parts)+"\n"+test
 probes=[]
 for empty in (False,True):
  results=[run("EXPECT_RAISED="+str(raised).lower()+";EMPTY_BG="+str(empty).lower()+";\n"+code)for _ in range(5)]
  probes.append({"empty_bg":empty,"false_panels":results[0]["false_panels"],"frames":results[0]["frames"],"textures":results[0]["textures"],"hooks":results[0]["hooks"],"trials":results})
 row=dict(v,engine_path=path,engine_sha256=hashlib.sha256(e.encode()).hexdigest(),pixel_sha256=hashlib.sha256(pixel.encode()).hexdigest(),raised_border=raised,button_fill_at_background0=True,item_plate_at_background_minus7='nil, -7)'in fn(e,"WSkin.ItemButton"),probes=probes)
 rows.append(row);print("HISTORY",json.dumps({k:v for k,v in row.items()if k!="probes"}),flush=True)
 print("PROBE",v["tag"],json.dumps(probes),flush=True)
Path("/tmp/eui-render-history-results.json").write_text(json.dumps(rows,indent=2))
print("PASS historical public primitives + actual v1.7.0 Widgets/Scoped; modeled PixelPerfect/client topology. No live rendering claim.")

# Execute the actual scoped registrations as well as the generic shared path,
# with source-shaped owned controls (not the whole target addon).
latest=rows[-1]
e=fetch(latest["sha"],newpath)
parts=[fn(e,"WSkin.CompleteSetup"),fn(e,"ButtonBorder"),fn(e,"ApplyButton"),fn(e,"WSkin.Button"),fn(e,"WSkin.Panel"),fn(e,"WSkin.ItemButton")]
for addon in ("Attune","WhatsTraining"):
 registration="ns.RegisterScopedSkin('Audit','Audit',{softBorders=true,roots=function()return{{frame=root,mode='controls'}}end})"
 replacement="_G.Attune={};_G.Attune_MainFrame=root;_G.WhatsTrainingFrame=root; assert(loadfile('EUIAddonSkins/Skins/"+addon+".lua'))('EUIAddonSkins',ns)"
 result=run("EXPECT_RAISED=true;EMPTY_BG=true;\n"+prefix+prelude+"\n"+"\n".join(parts)+"\n"+test.replace(registration,replacement))
 assert result["false_panels"]==2
 print("ACTUAL_ADAPTER_SHARED_PATH",addon,json.dumps(result),flush=True)

# The existing regression scripts execute approved adapters against native
# AtlasLoot/Posty sources. Only source pins/hashes are changed in runner memory.
# All original behavior and baseline-failure assertions remain enabled.
default_urlopen=urllib.request.urlopen
def bounded_urlopen(url,*args,**kwargs):
 if "timeout" not in kwargs:kwargs["timeout"]=40
 return default_urlopen(url,*args,**kwargs)
urllib.request.urlopen=bounded_urlopen
for tag in ("v10.0","v10.0.7","v10.1.2"):
 row=next(v for v in rows if v["tag"]==tag)
 code=Path("scripts/test_atlasloot_13051.py").read_text()
 code=code.replace('eui_ref="44c74fc651717777ece607c8c044e81c7a810a80"','eui_ref="'+row["sha"]+'"')
 code=code.replace("8437f0846d32154f85aa800b9e69523f5be24046b8157e71c49e5ecded2ffec6",row["engine_sha256"]).replace("d7a2650e28fc3e97412afd9d744a31b7eb2465e783cc6788ad3c96d8e0ab5a4e",row["pixel_sha256"])
 exec(compile(code,"historical-atlas-"+tag,"exec"),{"__name__":"__main__"})
 print("ATLAS_CORRECTION_PASS",tag,flush=True)
code=Path("scripts/inspect_posty.py").read_text().replace('CURRENT_EUI_REF="2bf8113866f68e389788e45d0c4ab622a7a3b749"','CURRENT_EUI_REF="'+latest["sha"]+'"')
exec(compile(code,"current-posty-inspector","exec"),{"__name__":"__main__"})
os.environ.update(POSTY_SOURCE="/tmp/posty-source",POSTY_EUI_LABEL_SOURCE="/tmp/posty-source/eui-state-label.lua",POSTY_EUI_BUTTON_SOURCE="/tmp/posty-source/eui-button-panel.lua")
# This fixture is self-contained and asserts its own resources/states.
run_code=Path("tests/posty_spec.lua").read_text()
s=lua.luaL_newstate();lua.luaL_openlibs(s)
try:
 b=run_code.encode();rc=lua.luaL_loadbufferx(s,b,len(b),b"@latest-posty-compat",None)
 if not rc:rc=lua.lua_pcallk(s,0,0,0,0,None)
 if rc:raise RuntimeError(lua.lua_tolstring(s,-1,None).decode())
finally:lua.lua_close(s)
print("POSTY_CORRECTION_PASS",latest["tag"],flush=True)

```
