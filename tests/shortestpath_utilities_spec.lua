-- Hosted source integration: real SPF builders/actions; client template objects are instrumented doubles.
local source=os.getenv("SPF_UTILITIES_SOURCE")
if not source then print("SKIP utility source lifecycle: external pins supplied by SPF Utilities Actions job");return end
local root=assert(os.getenv("EUI_TEST_ROOT"))
-- Hosted template methods are Lua doubles: keep benchmark trials interpreter-stable.
if os.getenv("SPF_UTILITIES_BENCH") and jit then jit.off() end
local function read(p) local f=assert(io.open(p));local s=f:read("*a");f:close();return s end
local mode=os.getenv("SPF_UTILITIES_MODE") or "skin"
local scenario=os.getenv("SPF_UTILITIES_CASE") or "early"
local kind=os.getenv("SPF_UTILITIES_KIND") or "farm"
local spec=kind=="farm" and "farming_ui_spec.lua" or "journey_stops_ui_spec.lua"
local s=read(source.."/tests/"..spec)
local boundary=kind=="farm" and "ns.OpenFarming()\nlocal window, scroll" or "ns.ShowJourneyStops()\nlocal window, scroll"
local at=assert(s:find(boundary,1,true),"native fixture boundary changed")
local tail=kind=="farm" and [[
return {env=env,native=ns,frames=frames,find=find,flush=flushFrame,tickers=tickers,
 combat=function(v) combat=v end, state=function(v) state=v end,
 profile=function() return {timers=#timers,tickers=#tickers,snapshots=#snapshots,jobs=#jobs,starts=#starts} end,
 sourceState=function(v) sourceState=v end,
 clean=function() snapshots={};jobs={};starts={};for i=#tickers-1,1,-1 do table.remove(tickers,i) end end,
 grow=function(n) herb={};for i=1,n do herb[i]={nodeID=i,title="Herb "..i,uiMapID=10,x=.1,y=.2} end end}
]] or [[
return {env=env,native=ns,frames=frames,find=find,flush=flush,waypoint=waypoint,
 combat=function(v) combat=v end,
 profile=function() return {timers=#timers,frames=#frames} end,
 controller=function() return ns.JourneyStopsEditor.Current() end}
]]
local c=assert(loadstring(s:sub(1,at-1)..tail,"@native-utility-fixture"))()
local env,native=c.env,c.native
env._G=env
local count={objects=0,textures=0,fonts=0,hooks=0,scriptHooks=0,writes=0,cosmeticWrites=0,walks=0,countReads=0,fontWrites=0,events=0,timers=0}
local objects,posts,looks,addonTimers={},setmetatable({},{__mode="k"}),{},{}
local combat,enabled=false,scenario~="disabled"
local owner="native"
local function write() count.writes=count.writes+1;if owner=="skin" then count.cosmeticWrites=count.cosmeticWrites+1;assert(not combat,"cosmetic write in combat") end end
local function callSkin(fn,...) local before=owner;owner="skin";local a,b=fn(...);owner=before;return a,b end
local function post(f,event,...)
 for _,fn in ipairs(posts[f] and posts[f][event] or {}) do callSkin(fn,f,...) end
end
local methods={}
function methods:GetObjectType() return self.kind end
function methods:GetParent() return self.parent end
function methods:IsForbidden() return self.forbidden or false end
function methods:IsProtected() return self.protected or false end
function methods:GetName() return self.name end
function methods:GetNumChildren() count.countReads=count.countReads+1;return #self.kids end
function methods:GetChildren() count.walks=count.walks+1;return unpack(self.kids) end
function methods:GetRegions() count.walks=count.walks+1;return unpack(self.regions) end
function methods:GetAlpha() return self.alpha or 1 end
function methods:SetAlpha(a) write();self.alpha=a end
function methods:SetAllPoints(other) write();self.points={{"ALL",other}} end
function methods:SetColorTexture(...) write();self.color={...};self.atlas=nil;self.texture="solid" end
function methods:SetVertexColor(...) write();self.tint={...} end
function methods:SetAtlas(a) write();self.atlas=a end
function methods:GetAtlas() return self.atlas end
function methods:SetBlendMode(m) write();self.blend=m end
function methods:SetDrawLayer(...) write();self.layer={...} end
function methods:GetFont() return self.face or "native.ttf",self.size or 14,self.flags or "" end
function methods:SetFont(face,size,flags) assert(size>0);write();count.fontWrites=count.fontWrites+1;self.face,self.size,self.flags=face,size,flags end
function methods:GetTextColor() return unpack(self.tint or {1,.82,0,1}) end
function methods:SetTextColor(...) write();self.tint={...} end
function methods:GetNumMaskTextures() return #self.masks end
function methods:RemoveMaskTexture(mask) write();for i,m in ipairs(self.masks) do if m==mask then table.remove(self.masks,i);return end end end
function methods:GetScript(e) return self.scripts[e] end
function methods:HookScript(e,fn) count.scriptHooks=count.scriptHooks+1;posts[self]=posts[self] or {};posts[self][e]=posts[self][e] or {};table.insert(posts[self][e],fn) end
function methods:RegisterEvent(e) self.events[e]=true;count.events=count.events+1 end
function methods:UnregisterEvent(e) self.events[e]=nil end
function methods:UnregisterAllEvents() self.events={} end
function methods:GetScrollChild() return self.child end
function methods:GetFontString() return self.label end
function methods:GetHeight() return self.height or 26 end
function methods:GetWidth() return self.width or 104 end
function methods:SetScale(v) write();self.scale=v end
function methods:GetButtonState() return self.pressed and "PUSHED" or "NORMAL" end
function methods:IsEnabled() return self.enabled end
function methods:GetNormalTexture() return self.normal end
function methods:GetPushedTexture() return self.pushed end
function methods:GetHighlightTexture() return self.highlight end
function methods:GetDisabledTexture() return self.disabled end
function methods:GetCheckedTexture() return self.checkedArt end
function methods:GetDisabledCheckedTexture() return self.disabledCheck end
function methods:GetThumbTexture() return self.thumb end
local make
local function region(kind,parent)
 local o={kind=kind,parent=parent,points={},kids={},regions={},scripts={},events={},masks={},alpha=1}
 setmetatable(o,{__index=methods})
 function o:SetPoint(...) write();local p={...};for i,old in ipairs(self.points) do if old[1]==p[1] then self.points[i]=p;return end end;self.points[#self.points+1]=p end
 function o:ClearAllPoints() write();self.points={} end
 function o:SetSize(w,h) write();self.width,self.height=w,h end
 function o:SetWidth(w) write();self.width=w end
 function o:SetHeight(h) write();self.height=h end
 function o:SetTexture(t) write();self.texture=t;self.atlas=nil end
 function o:SetTexCoord(...) write();self.coords={...} end
 function o:SetText(t) self.text=t end
 function o:GetText() return self.text end
 function o:SetJustifyH() end
 count.objects=count.objects+1;objects[#objects+1]=o
 if parent then parent.regions[#parent.regions+1]=o end
 if kind=="Texture" then count.textures=count.textures+1 elseif kind=="FontString" then count.fonts=count.fonts+1 end
 return o
end
function methods:CreateTexture(_,layer,_,sublevel) local t=region("Texture",self);t.layer,t.sublevel=layer,sublevel;return t end
function methods:CreateFontString() local t=region("FontString",self);self.children[#self.children+1]=t;return t end
function methods:SetHighlightAtlas(a) if not self.highlight then self.highlight=region("Texture",self) end;self.highlight:SetAtlas(a) end
for _,pair in ipairs({{"SetNormalTexture","normal"},{"SetPushedTexture","pushed"},{"SetHighlightTexture","highlight"},{"SetDisabledTexture","disabled"}}) do
 methods[pair[1]]=function(self,value) local t=self[pair[2]];if not t then t=region("Texture",self);self[pair[2]]=t end;t:SetTexture(value) end
end
local function clone(...) local o={};for i=1,select("#",...) do for k,v in pairs(select(i,...) or {}) do o[k]=v end end;return o end
env.CreateFromMixins=clone;env.UIButtonMixin={}
env.C_Texture={GetAtlasInfo=function() return {width=12,height=26} end}
local nativePath=assert(os.getenv("SPF_UTILITIES_NATIVE"))
local mix=assert(loadfile(nativePath.."/ThreeSlice.lua"));setfenv(mix,env);mix()
local portrait=read(nativePath.."/PortraitFrame.lua"):match("function PortraitFrameMixin:SetPortraitTextureSizeAndOffset.-\nend")
assert(portrait);env.PortraitFrameMixin={}
local portraitChunk=assert(loadstring(portrait));setfenv(portraitChunk,env);portraitChunk()
local originalFactory=env.CreateFrame
make=function(kind,name,parent,template)
 local f=originalFactory(kind,name,parent,template)
 f.kids,f.regions,f.events,f.masks={},{},{},{}
 setmetatable(f,{__index=methods})
 -- Anchor replacement models native SetPoint, not the upstream append-only spy.
 function f:SetPoint(...) local p={...};for i,old in ipairs(self.points) do if old[1]==p[1] then self.points[i]=p;return end end;self.points[#self.points+1]=p end
 count.objects=count.objects+1;objects[#objects+1]=f
 if parent and parent.kids then parent.kids[#parent.kids+1]=f end
 if name then env[name]=f end
 for _,method in ipairs({"CreateFontString","RegisterEvent","UnregisterAllEvents"}) do f[method]=methods[method] end
 local show,hide=f.Show,f.Hide
 function f:Show() local changed=not self.shown;show(self);if changed then post(self,"OnShow") end end
 function f:Hide() local changed=self.shown;hide(self);if changed then post(self,"OnHide") end end
 if template=="PortraitFrameTemplate" then
  f.layoutType=template
  f.NineSlice=make("Frame",nil,f);f.NineSlice:CreateTexture():SetAtlas("portrait-frame")
  f.Bg=f:CreateTexture();f.Bg:SetAtlas("portrait-background")
  f.FunctionalOverlay=f:CreateTexture();f.FunctionalOverlay:SetAtlas("functional-state-overlay")
  f.TopTileStreaks=f:CreateTexture();f.TopTileStreaks:SetAtlas("portrait-title")
  f.PortraitContainer=make("Frame",nil,f);f.PortraitContainer.CircleMask=region("MaskTexture",f.PortraitContainer)
  local p=f.PortraitContainer:CreateTexture();p.masks={f.PortraitContainer.CircleMask}
  f.TitleContainer=make("Frame",nil,f);f.TitleContainer.TitleText=f.TitleContainer:CreateFontString()
  function f:GetPortrait() return p end
  function f:GetTitleText() return self.TitleContainer.TitleText end
  function f:SetTitle(t) self.title=t;self:GetTitleText():SetText(t) end
  f.SetPortraitTextureSizeAndOffset=env.PortraitFrameMixin.SetPortraitTextureSizeAndOffset
  f.CloseButton=make("Button",nil,f);f.CloseButton:SetScript("OnClick",function() f:Hide() end)
 elseif template=="InsetFrameTemplate" then
  f.layoutType=template
  f.NineSlice=make("Frame",nil,f);f.NineSlice:CreateTexture():SetAtlas("inset-border")
  f.Bg=f:CreateTexture();f.Bg:SetAtlas("inset-background")
 elseif template=="ScrollFrameTemplate" then
  local bar=make("EventFrame",nil,f);f.ScrollBar=bar
  bar.Track=make("Frame",nil,bar);bar.Track.Thumb=make("EventButton",nil,bar.Track)
  bar.Back=make("EventButton",nil,bar);bar.Forward=make("Button",nil,bar)
  for _,o in ipairs({bar.Back,bar.Forward,bar.Track,bar.Track.Thumb}) do o:CreateTexture():SetAtlas("native-scroll-art") end
 elseif template=="SharedButtonSmallTemplate" then
  for k,v in pairs(env.ThreeSliceButtonMixin) do f[k]=v end
  f.atlasName="common-button-small"
  f.Left,f.Center,f.Right=f:CreateTexture(),f:CreateTexture(),f:CreateTexture()
  f.label=f:CreateFontString()
  f:InitButton()
  local setEnabled=f.SetEnabled
  function f:SetEnabled(v) setEnabled(self,v);self:UpdateButton() end
  local setText=f.SetText
  function f:SetText(t) setText(self,t);self.label:SetText(t) end
  f:SetScript("OnShow",function(self) self:UpdateButton() end)
 elseif template=="InterfaceOptionsCheckButtonTemplate" then
  f:SetSize(26,26)
  f.normal,f.pushed,f.highlight,f.checkedArt,f.disabledCheck=f:CreateTexture(),f:CreateTexture(),f:CreateTexture(),f:CreateTexture(),f:CreateTexture()
  f.normal:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
  f.checkedArt:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
  f.disabledCheck:SetTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
 end
 return f
end
env.CreateFrame=make
env.hooksecurefunc=function(object,key,callback)
 count.hooks=count.hooks+1
 local fn=assert(object[key])
 object[key]=function(...) local a,b,c,d=fn(...);callSkin(callback,...);return a,b,c,d end
end
env.GetBuildInfo=function() return "","","",scenario=="retail" and 120100 or 16001 end
env.issecretvalue=function(v) return v=="secret" end
env.canaccessvalue=function(v) return v~="secret" end
env.InCombatLockdown=function() return combat end
env.C_AddOns=env.C_AddOns or {}
env.C_AddOns.GetAddOnMetadata=function() return scenario=="future" and "99.0.0" or "1.52.0" end
env.EUIAddonSkinsDB=scenario=="saved" and {shortestPathUtilities={opacity=35}} or {}
env.SlashCmdList={};env.SLASH_SHORTESTPATHFOREVER1="/path"
native.core=native.core or {};native.core.Report={Command=function() return false end}
local settings=read(source.."/UI/Settings.lua")
local from=assert(settings:find("SlashCmdList.SHORTESTPATHFOREVER = function(message)",1,true))
local finish=assert(settings:find('\n\t\tlocal way =',from,true))
local slash=assert(loadstring("local _,ns=...; "..settings:sub(from,finish-1).."\nend"))
setfenv(slash,env);slash("ShortestPathForever",native)
local nativeCommand=env.SlashCmdList.SHORTESTPATHFOREVER
local module,registered,readyCallback
local ns={IsEnabled=function() return enabled end,SettingsPreferenceChanged=function() end,SettingsAvailabilityChanged=function() end}
function ns.RegisterSkinDefinition(_,fn) registered=fn end
function ns.RegisterModule(_,_,available,install)
 if available() then module={};callSkin(install,ns.S,module) end
end
local cache=setmetatable({},{__mode="k"})
local function GetFFD(f) cache[f]=cache[f] or {};return cache[f] end
local function FadeRegions(f) for _,t in ipairs(f.regions) do if t.kind=="Texture" then t:SetAlpha(0) end end end
local function SolidTex(f,layer,...) local t=f:CreateTexture(nil,layer);t:SetColorTexture(...);return t end
local themeState=0
local S={GetPanelColor=function() if themeState==0 then return .07,.075,.08,.92 else return .095,.1,.11,.92 end end,
 GetAccentColor=function() if themeState==0 then return .15,.6,.7 else return .7,.3,.2 end end,GetFont=function() return "eui.ttf","OUTLINE" end,
 FadeNineSlice=function(f) f:SetAlpha(0) end,OnLooksChanged=function(fn) looks[#looks+1]=fn end}
ns.S=S
local engine=read(nativePath.."/WindowEngine.lua")
for _,name in ipairs({"ScrollBar","CloseButton"}) do
 local fn=assert(engine:match("function WSkin%."..name.."%([^\n]*\n.-\nend"))
 local chunk=assert(loadstring("local WSkin,GetFFD,FadeRegions,SolidTex=...; "..fn))
 setfenv(chunk,env);chunk(S,GetFFD,FadeRegions,SolidTex)
end
local widgets=assert(loadfile(root.."/EUIAddonSkins/Widgets.lua"));setfenv(widgets,env);widgets("EUIAddonSkins",ns)
env.ForeverCoreLoader={OnReady=function(fn) readyCallback=fn end}
local nativeAfter=env.C_Timer.After
env.C_Timer.After=function(delay,fn)
 if owner=="skin" then count.timers=count.timers+1;assert(delay==0);addonTimers[#addonTimers+1]=fn
 else return nativeAfter(delay,fn) end
end
local function flushSkin()
 local batch=addonTimers;addonTimers={}
 for _,fn in ipairs(batch) do callSkin(fn) end
 assert(#addonTimers==0,"discovery must not reschedule itself")
end
local command=kind=="farm" and "farm" or "stops"
local name=kind=="farm" and "ShortestPathForeverFarming" or "ShortestPathForeverJourneyStops"
local function open() env.SlashCmdList.SHORTESTPATHFOREVER(command) end
local function install()
 local fn=assert(loadfile(os.getenv("SPF_UTILITIES_SKIN") or root.."/EUIAddonSkins/Skins/ShortestPathForeverUtilities.lua"));setfenv(fn,env);fn("EUIAddonSkins",ns)
 callSkin(registered)
end
if scenario=="late" or scenario=="incomplete" or scenario=="optional" then open() end
if scenario=="incomplete" then env[name].protected=true end
if scenario=="optional" then for _,f in ipairs(c.frames) do if f.kind=="ScrollFrame" then f.ScrollBar.Track.Thumb.protected=true end end end
if scenario=="combat" then combat=true end
if scenario=="boot" then env.SlashCmdList.SHORTESTPATHFOREVER=nil end
local coldStart=os.clock()
if mode~="native" then install() end
local activation=(os.clock()-coldStart)*1000
if scenario=="boot" then env.SlashCmdList.SHORTESTPATHFOREVER=nativeCommand;callSkin(readyCallback);flushSkin() end
local firstStart=os.clock()
if scenario=="map" then nativeCommand(command) else open() end
if scenario=="map" then if kind=="stops" then assert(env[name].Bg:GetAlpha()==0,"public subscription completion styles first private Journey Stops opening")
 else assert(env[name].Bg:GetAlpha()==1,"idle Farming has no safe public completion signal");callSkin(module.refresh) end end
if scenario=="incomplete" then assert(env[name].Bg:GetAlpha()==1,"protected root skipped");env[name].protected=false;callSkin(module.refresh) end
local first=(os.clock()-firstStart)*1000
local window=assert(env[name])
local function fire(event) for _,f in ipairs(objects) do if f.events and f.events[event] and f.scripts.OnEvent then callSkin(f.scripts.OnEvent,f,event) end end end
if scenario=="combat" then
 assert(window.Bg:GetAlpha()==1,"combat must not skin");combat=false;fire("PLAYER_REGEN_ENABLED")
end
local scroll
for _,f in ipairs(c.frames) do if f.kind=="ScrollFrame" then scroll=f end end
local body=assert(scroll.child)
local function row(index) return body.kids[index] end
if scenario=="retail" or scenario=="disabled" then
 assert(window.Bg:GetAlpha()==1 and count.hooks==0 and count.scriptHooks==0)
 print("PASS inactive utility skin",kind,scenario);return
end
if mode~="native" then
 assert(window.Bg:GetAlpha()==0 and window.NineSlice:GetAlpha()==0,"owned decorative art suppressed")
 if os.getenv("SPF_UTILITIES_HISTORIC")=="1" then
  assert(window.FunctionalOverlay:GetAlpha()==0,"historical broad suppression is the measured baseline")
 else assert(window.FunctionalOverlay:GetAlpha()==1,"unrelated functional artwork preserved") end
 local p=window:GetPortrait()
 assert(p.width==40 and p.height==40 and #p.masks==0,"square contained portrait")
 local anchor=p.points[#p.points]
 assert(anchor[1]=="TOPLEFT" and anchor[2]==window and anchor[4]==16 and anchor[5]==-34,"portrait stays within unused help margin")
 assert(window.width==(kind=="farm" and 480 or 560) and window.height==(kind=="farm" and 520 or 560),"native root dimensions")
 assert(window:GetTitleText():GetText()==(kind=="farm" and "Farming tour" or "Journey stops"))
 assert(window:GetTitleText().face=="eui.ttf")
 if scenario~="optional" then
  assert(scroll.ScrollBar.Track.Thumb and GetFFD(scroll.ScrollBar.Track.Thumb).bg.width==4,"public slim scrollbar")
  assert(scroll.ScrollBar.Back.regions[1]:GetAlpha()==0,"arrow artwork only suppressed")
 else assert(scroll.ScrollBar.Back.regions[1]:GetAlpha()==1,"incompatible optional bar remains native") end
 assert(window.CloseButton.scripts.OnClick,"native close action")
end
if scenario=="subscribe" then
 assert(kind=="stops")
 local api=env.ShortestPathForever.API
 local before=count.objects;local fonts=count.fontWrites;local hooks=count.hooks;local walks=count.walks;local writes=count.cosmeticWrites
 for i=1,2000 do local unsubscribe=api.Subscribe(function() end);assert(type(unsubscribe)=="function","native unsubscribe return preserved");unsubscribe() end
 assert(count.objects==before and count.fontWrites==fonts and count.hooks==hooks and count.walks==walks and count.cosmeticWrites==writes,"warm subscribe observer adds no traversal, objects, writes or hooks")
 print("PASS bounded public subscription observer");return
end
if scenario=="warmcombat" then
 combat=true
 if kind=="farm" then c.grow(4);window:Hide();open() else c.waypoint(.504);c.find("Add map waypoint"):Click() end
 assert(row(1),"native row constructed during combat")
 if kind=="farm" then assert(#body.kids==4 and row(4).normal.texture~="solid","new combat checks initially native")
 else assert(row(1).Left:GetAlpha()==1,"combat-acquired row initially stays native") end
 combat=false;fire("PLAYER_REGEN_ENABLED")
 for _,b in ipairs(body.kids) do
  if kind=="farm" then assert(b.normal.texture=="solid","combat-acquired check styled on recovery")
  else assert(b.Left:GetAlpha()==0,"combat-acquired stop styled on recovery") end
 end
 print("PASS warm combat utility acquisition",kind);return
end
-- Use native handlers, controller and asynchronous native ordering jobs.
if kind=="farm" then
 local firstRow=row(1);local glyph=firstRow.checkedArt.texture
 assert(firstRow:GetChecked());firstRow:Click();assert(not firstRow:GetChecked());firstRow:Click();assert(firstRow:GetChecked())
 c.find("None"):Click();assert(not row(1):GetChecked())
 c.find("All"):Click();assert(row(1):GetChecked())
 c.find("Mining"):Click();assert(row(1).Label.text=="Copper")
 c.find("Herbs"):Click();assert(row(1).Label.text=="Peacebloom")
 assert(firstRow.checkedArt.texture==glyph,"native checked glyph unchanged")
 c.find("Start"):Click();c.flush();c.flush();c.find("Pause"):Click();c.find("Resume"):Click();c.find("Stop"):Click()
 c.sourceState("absent");window:Hide();open();c.sourceState("ready");window:Hide();open()
 c.grow(64);window:Hide();open();assert(#body.kids==64)
else
 c.waypoint(.502);c.find("Add map waypoint"):Click();c.waypoint(.503);c.flush()
 local controller=c.controller()
 assert(#controller.stops==2)
 row(2):Click();c.find("Up"):Click();assert(controller.stops[1].x==.503,"native stop ordering")
 c.find("Down"):Click();assert(controller.stops[2].x==.503)
 c.find("Remove"):Click();assert(#controller.stops==1)
 c.find("Clear"):Click();assert(#controller.stops==0)
 for i=1,64 do c.waypoint(.50+i*.002);if i==1 then c.find("Add map waypoint"):Click() end end
 c.flush()
 assert(#controller.stops==64,"native source must build 64 distinct stops: "..#controller.stops)
end
if mode~="native" then
 for _,b in ipairs(body.kids) do
  local label=kind=="farm" and b.Label or b.label
  assert(label.face==nil and label.tint==nil,"native row fonts and semantic colors remain native")
  if kind=="farm" then
   assert(b.normal.texture=="solid" and b.normal.layer[1]=="BACKGROUND","visible compact check surface")
   assert(b.checkedArt.texture=="Interface\\Buttons\\UI-CheckBox-Check","native check art")
  else
   b:UpdateButton("PUSHED");b:SetEnabled(false);b:SetEnabled(true)
   assert(b.Left:GetAlpha()==0 and b.Center:GetAlpha()==0 and b.Right:GetAlpha()==0,"native atlas rewrites cannot expose duplicate slices")
  end
 end
 local before=count.cosmeticWrites
 callSkin(module.refresh)
 assert(count.cosmeticWrites==before,"same theme manual refresh is write-idempotent")
 local stored=module.settingsAppearance.get("opacity");assert(stored==(scenario=="saved" and 35 or 100),"default or saved opacity preserved")
 callSkin(module.settingsAppearance.set,"opacity",25);assert(env.EUIAddonSkinsDB.shortestPathUtilities.opacity==25)
 callSkin(module.settingsAppearance.set,"opacity",100)
end
if scenario=="combined" then
 assert(kind=="stops")
 native.Farming={new=function() return {Status=function() return "idle",nil,1,0 end} end}
 native.GatherMate={CurrentZone=function() return {},"empty" end};native.FarmingOrder={}
 env.C_Timer.NewTicker=function(_,fn) return {callback=fn,Cancel=function(self) self.cancelled=true end} end
 local farm=assert(loadfile(source.."/UI/Farming.lua"));setfenv(farm,env);farm("ShortestPathForever",native)
 env.SlashCmdList.SHORTESTPATHFOREVER("farm")
 assert(env.ShortestPathForeverFarming.Bg:GetAlpha()==0 and window.Bg:GetAlpha()==0,"both independently owned windows styled")
 assert(count.hooks==4 and count.scriptHooks==4,"one public subscription observer plus existing bounded command/list hooks")
end
if os.getenv("SPF_AUDIT_CAPTURE")=="1" then
 return {kind=kind,env=env,counts=count,module=module,
 eventCount=function()local n=0;for _,f in ipairs(objects)do for _ in pairs(f.events or {})do n=n+1 end end;return n end,open=open,close=function() window:Hide() end,
 refresh=function() if kind=="farm" then c.find("All"):Click() else row(1):Click() end end,
 theme=function(i) themeState=i%2;for _,fn in ipairs(looks) do callSkin(fn) end end,
 opacity=function(i) callSkin(module.settingsAppearance.set,"opacity",i%101) end,
 combat=function(v) combat=v;if not v then fire("PLAYER_REGEN_ENABLED") end end,
 disable=function(v) enabled=not v end,clean=c.clean,profile=c.profile}
end
if scenario~="early" then print("PASS utility source lifecycle",kind,scenario,mode);return end
local function reopen() window:Hide();open() end
local function refresh() if kind=="farm" then c.find("All"):Click() else row(1):Click() end end
local function states()
 for _,f in ipairs(c.frames) do if f.template=="SharedButtonSmallTemplate" then f:SetEnabled(false);f:SetEnabled(true) end end
end
local function theme()
 themeState=1-themeState
 if mode~="native" then for _,fn in ipairs(looks) do callSkin(fn) end end
end
local function opacity(i) if mode~="native" then callSkin(module.settingsAppearance.set,"opacity",({0,25,75,100})[i%4+1]) end end
local function paint()
 if kind=="farm" then local t=c.tickers[#c.tickers];if t and not t.cancelled then t.callback() end end
end
local function measure(fn,n)
 collectgarbage("collect");local mem=collectgarbage("count")
 collectgarbage("stop");local a=os.clock()
 for i=1,n do fn(i) end
 local elapsed=(os.clock()-a)*1000;local churn=collectgarbage("count")-mem
 collectgarbage("restart");return {ms=elapsed,churn_kib=churn}
end
-- Warm every workload before collecting baseline growth counts.
for i=1,100 do reopen();refresh();states();theme();opacity(i);paint() end
local baseline={};for k,v in pairs(count) do baseline[k]=v end
local result={mode=mode,kind=kind,activation_ms=activation,first_ms=first}
for _,item in ipairs({{"reopen",reopen},{"refresh",refresh},{"states",states},{"theme",theme},{"opacity",opacity},{"native_paint",paint}}) do
 if os.getenv("SPF_UTILITIES_BENCH") then result[item[1]]=measure(item[2],1000)
 else for i=1,20 do item[2](i) end end
end
if kind=="stops" and os.getenv("SPF_UTILITIES_BENCH") then
 local api=assert(env.ShortestPathForever.API)
 result.subscribe=measure(function() local unsubscribe=api.Subscribe(function() end);unsubscribe() end,1000)
end
assert(count.objects==baseline.objects and count.hooks==baseline.hooks and count.scriptHooks==baseline.scriptHooks,"warm object/hook growth")
local walks=count.walks
for i=1,1000 do refresh();states();paint() end
assert(count.walks==walks,"warm native refreshes must not walk children or regions")
if mode~="native" then
 local writes=count.cosmeticWrites;for i=1,1000 do paint();states() end
 assert(count.cosmeticWrites==writes,"native enabled/status changes must do no skin writes")
 window:Hide();local hiddenWrites=count.cosmeticWrites
 for i=1,1001 do theme() end
 assert(count.cosmeticWrites==hiddenWrites,"hidden theme updates must defer paints")
 open()
 local ar,ag,ab=S.GetAccentColor();local tr,tg,tb=window:GetTitleText():GetTextColor()
 assert(tr==ar and tg==ag and tb==ab,"hidden theme color applied on next completed refresh")
 enabled=false;local w=count.cosmeticWrites;for i=1,100 do reopen();refresh();theme() end;assert(count.cosmeticWrites==w,"reload-bound disabled callbacks must be inert")
 enabled=true
end
-- Disable/flush JIT only for stable retained-state comparison; CPU benchmarks above retain normal JIT.
if jit then jit.off();jit.flush() end
local function stress() for i=1,(os.getenv("SPF_UTILITIES_BENCH") and 500 or 50) do reopen();refresh();states();theme();opacity(i);paint() end end
stress();if c.clean then c.clean() end;collectgarbage("collect");local retained=collectgarbage("count")
stress();if c.clean then c.clean() end;collectgarbage("collect");local growth=collectgarbage("count")-retained
assert(growth<12,"unbounded retained growth: "..growth)
result.retained_growth_kib=growth;result.objects=count.objects;result.textures=count.textures;result.fontstrings=count.fonts
result.hooks=count.hooks;result.script_hooks=count.scriptHooks
result.warm_object_growth=count.objects-baseline.objects
local function json(v)
 if type(v)=="table" then local parts={};for k,x in pairs(v) do parts[#parts+1]=string.format("%q",k)..":"..json(x) end;table.sort(parts);return "{"..table.concat(parts,",").."}"
 elseif type(v)=="string" then return string.format("%q",v) else return tostring(v) end
end
print("METRICS "..json(result))
print("PASS utility source lifecycle",kind,scenario,mode)

if os.getenv("SPF_SETTINGS_BRIDGE") and module and mode~="native" and scenario=="early" then
 assert(loadfile(root.."/tests/spf_settings_bridge.lua"))()(env,module,root,"ShortestPathForeverUtilities")
end
