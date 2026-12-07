-- Client objects are doubles; optional pins execute actual SPF Tracker and ForeverCore Section code.
local unpack = unpack or table.unpack
local rootPath = os.getenv("EUI_TEST_ROOT") or "."
local source = os.getenv("SPF_TRACKER_SOURCE")
local core = os.getenv("SPF_TRACKER_CORE")
local scenario=os.getenv("SPF_TRACKER_CASE") or "normal"
local C = {frames=0,textures=0,hooks=0,writes=0,fonts=0,callbacks=0}
local frames, timers, looks = {}, {}, {}
local combat, skinEnabled, install, module, headerText = false, true
local ns = {modules={}}
local env = setmetatable({}, {__index=_G})
env._G=env
env.EUIAddonSkinsDB=scenario=="savedopacity" and {shortestPathTracker={opacity=43}} or {}
env.InCombatLockdown=function() return combat end
env.issecretvalue=function(value) return value=="secret" end
env.canaccessvalue=function(value) return value~="secret" end
env.GetBuildInfo=function() return "", "", "", scenario=="retail" and 120100 or 16001 end
env.ShortestPathForever=scenario~="missing" and {} or nil
local function object(kind,parent)
    local f={kind=kind,parent=parent,scripts={},events={},shown=true,points={},size=14,face="native",flags="",alpha=1}
    function f:GetObjectType() return self.kind end
    function f:IsProtected() return self.protected or false end
    function f:IsForbidden() return self.forbidden or false end
    function f:GetParent() return self.parent end
    function f:SetParent(p) self.parent=p end
    function f:SetPoint(...) self.points[#self.points+1]={...} end
    function f:SetAllPoints(p) self.allpoints=p end
    function f:SetSize(w,h) self.width,self.height=w,h end
    function f:SetHeight(h) self.height=h end
    function f:SetWidth(w) self.width=w end
    function f:GetHeight() return self.height or 14 end
    function f:GetWidth() return self.width or 260 end
    function f:SetScript(k,fn) self.scripts[k]=fn end
    function f:RegisterEvent(k) self.events[k]=true end
    function f:UnregisterEvent(k) self.events[k]=nil end
    function f:EnableMouse() end
    function f:Show() self.shown=true end
    function f:Hide() self.shown=false end
    function f:IsShown() return self.shown end
    function f:GetAlpha() return self.alpha end
    function f:SetAlpha(a) self.alpha=a;C.writes=C.writes+1 end
    function f:SetAtlas(a) self.atlas,self.path=a,nil;C.writes=C.writes+1 end
    function f:GetAtlas() return self.atlas end
    function f:SetTexture(p) self.path,self.atlas=p,nil;C.writes=C.writes+1 end
    function f:GetTexture() return self.path end
    function f:SetColorTexture(...) self.color={...};C.writes=C.writes+1 end
    function f:SetFont(face,size,flags) assert(size>0);self.face,self.size,self.flags=face,size,flags;C.fonts=C.fonts+1 end
    function f:GetFont() return self.face,self.size,self.flags end
    function f:SetText(text) self.text=text end
    function f:GetText() return self.text end
    function f:CreateTexture(_,layer,_,sublevel)
        local t=object("Texture",self);t.layer,t.sublevel=layer,sublevel;C.textures=C.textures+1
        self.textures=self.textures or {};table.insert(self.textures,t);return t
    end
    return f
end
env.UIParent=object("Frame")
env.CreateFrame=function(kind,name,parent,template)
    C.frames=C.frames+1
    local f=object(kind,parent);frames[#frames+1]=f
    if name then env[name]=f end
    if template=="ObjectiveTrackerModuleTemplate" then
        f.Header=object("Frame",f);f.Header.Text=object("FontString",f.Header)
        f.Header.Background=object("Texture",f.Header)
        f.Header.Background.atlas="UI-QuestTracker-Secondary-Objective-Header"
        f.Header.MinimizeButton=object("Button",f.Header)
        f.ContentsFrame=object("Frame",f)
        function f:SetHeader(text) self.Header.Text:SetText(text);self.headerText=text end
    end
    return f
end
env.C_Timer={After=function(delay,fn) if delay==0 then timers[#timers+1]=fn end end}
env.Mixin=function(t,m) for k,v in pairs(m) do t[k]=v end end
env.ObjectiveTrackerFrame=object("Frame",env.UIParent)
local hostFrame=object("Frame",env.UIParent)
local host={}
function host.Attach(f,show,contract)
    if combat then return end
    if f.parentContainer==hostFrame then return end
    f.parentContainer=hostFrame;f:SetParent(hostFrame)
    f.scrollFrame=object("Frame",f)
    if contract then f.trackerClick=contract.click;f.trackerMenu=contract.menu end
end
function host.IsAttached(f) return f.parentContainer==hostFrame end
env.ForeverCore={TrackerHost=host}
env.hooksecurefunc=function(t,k,fn)
    C.hooks=C.hooks+1;local original=t[k]
    t[k]=function(...) local result={original(...)};C.callbacks=C.callbacks+1;fn(...);return unpack(result) end
end
ns.IsEnabled=function() return skinEnabled end
ns.RegisterModule=function(id,label,available,fn)
    module={id=id,label=label};ns.modules[1]=module
    if available() then install=fn end
end
ns.RegisterSkinDefinition=function(_,factory) factory() end
ns.SettingsPreferenceChanged=function(id,key) assert(id=="ShortestPathForeverTracker") end
local function loadIn(path,...)
    local fn=assert(loadfile(path))
    if setfenv then setfenv(fn,env) else fn=assert(loadfile(path,"t",env)) end
    return fn(...)
end
loadIn(rootPath.."/EUIAddonSkins/Widgets.lua","EUIAddonSkins",ns)
loadIn(os.getenv("SPF_TRACKER_SKIN_SOURCE") or rootPath.."/EUIAddonSkins/Skins/ShortestPathForeverTracker.lua","EUIAddonSkins",ns)
local accent={0.2,0.6,0.8}
local S={GetPanelColor=function() return .1,.12,.13,1 end,GetAccentColor=function() return unpack(accent) end,
    GetFont=function() return "eui","OUTLINE" end,OnLooksChanged=function(fn) looks[#looks+1]=fn end}
if scenario=="retail" or scenario=="missing" then
    assert(not install and C.hooks==0 and C.frames==0,"wrong target/client remains inactive")
    print("PASS: SPF tracker inactive "..scenario);return
end
local mode=os.getenv("SPF_TRACKER_ORDER") or "early"
if mode~="late" then install(S,module) end
local spf
if source and core then
    local safe={SafeCall=function(_,fn,...) return fn(...) end}
    local coreNS={TrackerHost=host,AfterWorldEvents=function(fn) fn() end,SafeCall=safe.SafeCall}
    loadIn(core.."/UI/TrackerSection.lua","ForeverCore",coreNS)
    env.ForeverCore.TrackerSection,env.ForeverCore.TrackerLine=coreNS.TrackerSection,coreNS.TrackerLine
    spf={core=safe,db={trackerHost={scale=.8}},L=setmetatable({},{__index=function(_,k)return k end}),
        Init=function(fn) fn() end,Timetable={OnChange=function() end,Version=function()return 0 end},
        OnTravelTick=function() end,NearestDock=function() end}
    -- Skip live journey data in this construction-only path; gameplay behavior has separate native specs.
    combat=true
    loadIn(source.."/UI/Tracker.lua","ShortestPathForever",spf)
    combat=false
else
    local f=env.CreateFrame("Frame","ShortestPathForeverObjectiveTracker",env.UIParent,"ObjectiveTrackerModuleTemplate")
    f.lineTemplate="ShortestPathForeverTrackerLineTemplate"
    f:SetHeader("Journey 12:34 · 400 yd")
    timers[#timers+1]=function() host.Attach(f) end
end
if scenario=="initialcombat" then combat=true end
for _,fn in ipairs(timers) do fn() end
local f=assert(env.ShortestPathForeverObjectiveTracker)
if mode=="late" then install(S,module) end
if scenario=="initialcombat" then
    assert(not f.textures,"no combat construction")
    combat=false;host.Attach(f)
    for _,ef in ipairs(frames) do if ef.events.PLAYER_REGEN_ENABLED then ef.scripts.OnEvent(ef,"PLAYER_REGEN_ENABLED") end end
end
local function painted() return f.textures and f.textures[1] and f.textures[1].shown end
assert(painted(),"completed attachment discovered on first supported path")
local fill=f.textures[1];local stripe=f.Header.textures[1]
assert(fill.layer=="BACKGROUND" and fill.sublevel==-8 and fill.color[4]==(scenario=="savedopacity" and .43 or 0),"default or saved tracker opacity")
assert(fill.points[3][2]==f.scrollFrame and fill.points[3][5]==-10,"fill follows measured native viewport with ten units of visual-only tail room")
assert(fill.points[2][4]==8 and fill.points[3][4]==4 and stripe.points[2][4]==8,
    "only owned artwork extends right; bottom centre remains consistent with native left edge")
assert(not env.EUIAddonSkinsDB.shortestPathTracker or scenario=="savedopacity","reading defaults never initializes preferences")
if scenario=="savedopacity" then assert(env.EUIAddonSkinsDB.shortestPathTracker.opacity==43,"saved opacity survives fresh load without migration") end
assert(stripe.height==1 and stripe.color[2]==.6)
assert(f.Header.Text.face=="eui" and f.Header.Text.size==14,"native header size preserved")
assert(f.Header.Background:GetAtlas()==nil,"only owned static header artwork removed")
assert(f.Header.MinimizeButton.scripts.OnClick==nil,"native controls not replaced")
local hooks,framesBefore,texturesBefore=C.hooks,C.frames,C.textures
local writes,fontsBefore,callbacks=C.writes,C.fonts,C.callbacks
for i=1,1000 do
    f:SetHeader("Journey "..i.." · "..i.." yd")
    -- Native content/geometry/state changes have no cosmetic hook.
    f.scrollFrame:SetHeight(i%200); f:Hide();f:Show()
end
assert(C.callbacks==callbacks and C.writes==writes and C.fonts==fontsBefore,"no recurring text/layout cosmetics")
assert(#fill.points==3 and fill.points[3][5]==-10,"native layout updates do not rewrite fill anchors")
module.refresh();module.refresh()
assert(C.writes==writes and C.fonts==fontsBefore,"unchanged explicit refresh is idempotent")
module.settingsAppearance.set("opacity",100);assert(fill.color[4]==1)
local textAlpha,iconArt=f.Header.Text.alpha,f.Header.MinimizeButton.atlas
module.settingsAppearance.set("opacity",0);assert(fill.color[4]==0 and stripe.shown and stripe.color[4]==1)
assert(f.Header.Text.alpha==textAlpha and f.Header.MinimizeButton.atlas==iconArt,"transparent fill does not fade header or change native artwork")
module.settingsAppearance.set("opacity",100);assert(fill.color[4]==1)
f.Header.Text.size=12 -- native title auto-scaling, without changing its concrete face
module.settingsAppearance.set("enabled",false)
assert(not fill.shown and not stripe.shown and f.Header.Text.face=="native" and f.Header.Text.size==12)
assert(f.Header.Background:GetAtlas()=="UI-QuestTracker-Secondary-Objective-Header")
assert(f.Header.Text:GetText()=="Journey 1000 · 1000 yd","native dynamic title preserved")
module.settingsAppearance.set("enabled",true)
accent={.7,.3,.2};looks[1]();assert(stripe.color[1]==.7)
for i=1,2000 do accent=i%2==0 and {.2,.6,.8} or {.7,.3,.2};looks[1]() end
assert(C.hooks==hooks and C.frames==framesBefore and C.textures==texturesBefore,"themes grow no hooks/UI")
combat=true
local old=fill.color[4];module.settingsAppearance.set("opacity",25);assert(fill.color[4]==old)
combat=false
for _,eventFrame in ipairs(frames) do
    if eventFrame.events.PLAYER_REGEN_ENABLED then eventFrame.scripts.OnEvent(eventFrame,"PLAYER_REGEN_ENABLED") end
end
assert(fill.color[4]==.25,"combat recovery applies pending setting")
-- Protected or structurally changed components remain native.
local protectedWrites=C.writes;f.protected=true;module.refresh();assert(C.writes==protectedWrites);f.protected=false;module.refresh()
local foreign=env.CreateFrame("Frame","Foreign",env.UIParent,"ObjectiveTrackerModuleTemplate")
foreign.lineTemplate="Other";host.Attach(foreign)
assert(not foreign.textures,"shared foreign section untouched")
-- Repeated native attach is idempotent and preserves its original result.
host.Attach(f);assert(C.hooks==hooks)
local m=module.settingsAppearance
local trials={}
collectgarbage("collect");local mem=collectgarbage("count")
for trial=1,5 do
    collectgarbage("collect");local start=os.clock()
    for i=1,1000 do f:SetHeader("Journey "..i) end
    trials[trial]=(os.clock()-start)*1000
end
table.sort(trials)
collectgarbage("collect");local retained=collectgarbage("count")-mem
print(string.format("SPF_TRACKER_RESOURCE retained_delta_KiB=%.3f hooks=%d frames=%d textures=%d",retained,C.hooks,C.frames,C.textures))
print(string.format("SPF_TRACKER: mode=%s source=%s hooks=%d extra_textures=2 native_header_updates1000_median_ms=%.3f",mode,source and "actual" or "fixture",hooks,trials[3]))
print("PASS: SPF tracker ownership, attachment, header native data, viewport fill, settings, restoration, 2000 themes, combat and warm isolation")

if os.getenv("SPF_SETTINGS_BRIDGE") and module then
 assert(loadfile(rootPath.."/tests/spf_settings_bridge.lua"))()(env,module,rootPath)
end
