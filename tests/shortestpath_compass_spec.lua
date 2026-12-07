-- Hosted client objects are spies; construction/rendering/art/mover and APIKit execute pinned upstream Lua.
local source=os.getenv("SPF_COMPASS_SOURCE")
if not source then print("SKIP compass source lifecycle: external pins supplied by compass Actions job"); return end
local function read(path) local f=assert(io.open(path));local s=f:read("*a");f:close();return s end
local harness=read(source.."/tests/compass_spec.lua")
local prefix=assert(harness:find("ns.RefreshCompass()\nclose(strip.Bend.x, 0)",1,true))
local fixture=harness:sub(1,prefix-1)..[[
return {env=env, native=ns, calls=calls, methods=methods,
 root=function() return strip end,
 face=function(value) facing=value end,
 guide=function(value) guided=value end,
 arrival=function(value) arrival=value end}
]]
-- The upstream fixture loads actual modules relative to the upstream working directory.
local c=assert(loadstring(fixture,"@native-compass-fixture"))()
local env,native,methods=c.env,c.native,c.methods
env._G=env
local case=os.getenv("SPF_COMPASS_CASE") or "early"
local mode=os.getenv("SPF_COMPASS_MODE") or "skin"
local combat,enabled=false,true
local counts={fonts=0,tints=0,backgrounds=0,lines=0,chromePoints=0,timers=0,settings=0,subscription=0,looks=0}
local frames,timers,looks,settings={}, {}, {}, {}
local registered=false
local accent={0.1,0.65,0.8}
local rootPath=assert(os.getenv("EUI_TEST_ROOT"))
local renderedFrameTime=0
env.GetTime=function() return renderedFrameTime end
local function flush()
    -- Core 1.18.4 batches public notifications by rendered-frame GetTime.
    -- Advance a simulated frame, then dispatch only its anonymous hub frames.
    renderedFrameTime=renderedFrameTime+1/60
    for _,object in ipairs(frames) do
        if object.kind=="Frame" and not object.parent and not object.hidden
            and object.scripts.OnUpdate then object.scripts.OnUpdate(object,1/60) end
    end
    local budget=0
    while #timers>0 do
        budget=budget+1;assert(budget<20,"discovery must never reschedule itself")
        local batch=timers;timers={}
        for _,fn in ipairs(batch) do fn() end
    end
end
env.C_Timer.After=function(delay,fn) assert(delay==0);counts.timers=counts.timers+1;timers[#timers+1]=fn end
env.InCombatLockdown=function() return combat end
env.C_AddOns={GetAddOnMetadata=function() return case=="future" and "99.0.0" or "1.51.7" end}
env.GetBuildInfo=function() return "","","",case=="retail" and 120100 or 16001 end
env.canaccessvalue=function(value) return value~="secret" end
env.issecretvalue=function(value) return value=="secret" end
env.wipe=function(t) for k in pairs(t) do t[k]=nil end end
env.EUIAddonSkinsDB=case=="saved" and {shortestPathCompass={opacity=35}} or {}
if case=="disabled" then env.EUIAddonSkinsDB.shortestPathCompass={enabled=false} end
function methods:GetObjectType() return self.kind end
function methods:GetParent() return self.parent end
function methods:IsForbidden() return self.forbidden or false end
function methods:IsProtected() return self.protected or false end
function methods:SetHeight(value) self.height=value end
function methods:GetScript(name) return self.scripts[name] end
function methods:UnregisterEvent(name) self.events[name]=nil end
function methods:GetFont() return self.face or "native.ttf",self.size or 14,self.flags or "" end
function methods:SetFont(face,size,flags)
    assert(not combat and type(size)=="number" and size>0)
    self.face,self.size,self.flags=face,size,flags;counts.fonts=counts.fonts+1
end
function methods:GetTextColor() return unpack(self.tint or (self.font=="GameFontHighlightSmall" and {1,1,1,1} or {1,0.82,0,1})) end
function methods:SetTextColor(r,g,b,a)
    assert(not combat);self.tint={r,g,b,a};counts.tints=counts.tints+1
end
function methods:IsShown() return not self.hidden end
local nativeTexture=methods.CreateTexture
function methods:CreateTexture(name,layer,template,sublevel)
    local object=nativeTexture(self)
    object.kind,object.parent,object.layer,object.sublevel="Texture",self,layer,sublevel
    frames[#frames+1]=object
    return object
end
local nativeText=methods.CreateFontString
function methods:CreateFontString(name,layer,font)
    local object=nativeText(self,name,layer,font)
    object.kind,object.parent="FontString",self
    frames[#frames+1]=object
    return object
end
local nativePoint=methods.SetPoint
function methods:SetPoint(point,owner,relative,x,y)
    if self.sublevel==-2 or (owner and owner.sublevel==-2) then
        self.chromePoints=self.chromePoints or {}
        self.chromePoints[point]={owner=owner,relative=relative,x=x,y=y}
        counts.chromePoints=counts.chromePoints+1
    end
    return nativePoint(self,point,owner,relative,x,y)
end
local originalColor=methods.SetColorTexture
function methods:SetColorTexture(...)
    if self.sublevel==-2 then assert(not combat);counts.backgrounds=counts.backgrounds+1 end
    if self.chromePoints and self.chromePoints.TOPLEFT and self.chromePoints.TOPLEFT.owner.sublevel==-2 then
        assert(not combat);counts.lines=counts.lines+1
    end
    return originalColor(self,...)
end
local create=env.CreateFrame
env.CreateFrame=function(kind,name,parent,template)
    local object=create(kind,name,parent,template)
    object.kind,object.parent=kind,parent
    frames[#frames+1]=object
    if name then env[name]=object end
    return object
end
-- Actual native Settings registration facade, backed by an owner/handle registry double.
env.SettingsCallbackRegistry={RegisterCallbackWithHandle=function(_,variable,callback,owner)
    local entry={fn=callback,owner=owner,live=true};settings[variable]=settings[variable] or {}
    table.insert(settings[variable],entry);counts.settings=counts.settings+1
    return {Unregister=function() if entry.live then entry.live=false;counts.settings=counts.settings-1 end end}
end}
env.Settings={}
local settingsSource=read(assert(os.getenv("SPF_COMPASS_NATIVE")).."/Settings.lua")
local settingFunction=assert(settingsSource:match("(function Settings.SetOnValueChangedCallback%([^\n]+\n.-\nend)"))
setfenv(assert(loadstring(settingFunction)),env)()
env.Settings.GetSetting=function() return registered and {GetValue=function() return native.db.compass end} end
local function signal()
    for _,entry in ipairs(settings.ShortestPathForever_compass or {}) do
        if entry.live then entry.fn(entry.owner,{},true) end
    end
end
local coreNS={SafeCallFor=function() return {SafeCall=function(_,_,fn,...) return true,fn(...) end} end}
setfenv(assert(loadfile(assert(os.getenv("FOREVER_CORE")).."/Core/APIKit.lua")),env)("ForeverCore",coreNS)
local revision=0
local hub=coreNS.APIKit.Hub("ShortestPathForever",{changed=function() return revision end})
env.ShortestPathForever={API={Subscribe=function(callback)
    counts.subscription=counts.subscription+1
    local remove=hub.Subscribe(callback)
    return function() counts.subscription=counts.subscription-1;remove() end
end}}
local ready
env.ForeverCoreLoader={OnReady=function(fn) ready=fn end}
local ns={IsEnabled=function() return enabled end,IsValidFontHeight=function(v) return type(v)=="number" and v>0 and v<math.huge end}
local available,install,module
ns.RegisterModule=function(id,_,check,fn) available,install=check,fn;module={id=id} end
local S={GetFont=function() return "EUI.ttf","OUTLINE" end,GetAccentColor=function() return unpack(accent) end,
 GetPanelColor=function() return 0.07,0.075,0.08 end,
 OnLooksChanged=function(fn) counts.looks=counts.looks+1;looks[#looks+1]=fn end}
local function loadSkin()
    setfenv(assert(loadfile(os.getenv("SPF_COMPASS_SKIN") or rootPath.."/EUIAddonSkins/Skins/ShortestPathForeverCompass.lua")),env)("EUIAddonSkins",ns)
    if available() then install(S,module) end
end
local function event(name)
    for _,object in ipairs(frames) do
        if object.events[name] and object.scripts.OnEvent then object.scripts.OnEvent(object,name) end
    end
end
local function snapshot() return {objects=c.calls.objects,fonts=counts.fonts,tints=counts.tints,backgrounds=counts.backgrounds,lines=counts.lines,chromePoints=counts.chromePoints,settings=counts.settings,subscription=counts.subscription,timers=counts.timers} end
local function same(a,b) for k,v in pairs(a) do assert(v==b[k],"resource/write drift: "..k) end end
local function fill()
    for _,object in ipairs(frames) do if object.sublevel==-2 then return object end end
end
if case=="nativeoff" then native.db.compass=false end
if case=="late" or case=="protected" or case=="optional" then native.RefreshCompass() end
if case=="protected" then c.root().protected=true end
if case=="optional" then c.root().Time.kind="foreign" end
local activationStart=os.clock()
if mode=="skin" then loadSkin() end
local activationMs=(os.clock()-activationStart)*1000
local openingStart=os.clock()
local openingMs
if case=="retail" then assert(not module.settingsAppearance);print("PASS Retail inactive");return end
if case=="disabled" then flush();assert(not fill() and counts.settings==0 and counts.subscription==0);print("PASS disabled inactive");return end
if mode=="skin" then
    flush()
    if case=="protected" then assert(not fill());print("PASS protected compass kept native");return end
    if case=="nativeoff" then
        registered=true;ready();flush()
        assert(counts.settings==5 and counts.subscription==0 and not fill())
        local count=counts.timers
        for _=1,1000 do revision=revision+1;hub.Queue() end
        assert(counts.timers==count,"native compass off must not add journey dispatches")
        native.db.compass=true;signal();flush()
        assert(counts.subscription==1)
        native.RefreshCompass();revision=revision+1;hub.Queue();flush()
        assert(fill() and counts.settings==0 and counts.subscription==0)
    elseif case=="worldlate" then
        registered=true
        event("PLAYER_ENTERING_WORLD") -- ours may run before native heading-only construction
        native.RefreshCompass()
        flush()
        assert(fill() and counts.settings==0 and counts.subscription==0,"completed login-event boundary")
    elseif case=="early" or case=="combat" or case=="incomplete" then
        assert(counts.settings==5 and counts.subscription==0 and not fill(),"bounded pre-ready listeners")
        if case=="incomplete" then env.ShortestPathForeverCompass={};signal();flush();assert(not fill()) end
        registered=true;ready();flush()
        assert(counts.subscription==1,"public subscription after native settings ready")
        if case=="combat" then combat=true end
        native.RefreshCompass()
        if case=="incomplete" then
            local saved=c.root().ticks[24];c.root().ticks[24]=nil
            signal();flush();assert(not fill(),"incomplete named root is not ready")
            c.root().ticks[24]=saved
        end
        -- A real journey notice and native settings burst, not a frame constructor hook.
        revision=revision+1;hub.Queue();signal();signal();flush()
        assert(counts.settings==0 and counts.subscription==0,"discovery listeners removed")
        if combat then assert(not fill());combat=false;event("PLAYER_REGEN_ENABLED") end
    elseif case~="late" and case~="optional" then
        registered=true;native.RefreshCompass();signal();flush()
    end
    assert(fill(),"completed compass discovered")
    if not os.getenv("SPF_COMPASS_BASELINE") and not os.getenv("SPF_COMPASS_BENCH") then
        local bg=fill()
        assert(bg.chromePoints and bg.chromePoints.TOPLEFT and bg.chromePoints.TOPRIGHT,"compact compass anchors")
        local left,right=bg.chromePoints.TOPLEFT,bg.chromePoints.TOPRIGHT
        assert(left.owner==c.root() and right.owner==c.root() and left.x==30 and right.x==-30 and left.y==-2 and right.y==-2)
        assert(c.root():GetWidth()-left.x+right.x==300 and bg:GetHeight()==34,"300x34 heading-only backdrop")
        -- For every heading, the live native tick positions enclose the static cosmetic panel.
        local oldFace=c.root().rawFacing or 0
        for i=0,359 do
            c.face(i*math.pi/180);native.RefreshCompass()
            local update=c.root().scripts.OnUpdate
            if update then update(c.root(),1) end -- settle native easing, not just its zero-elapsed refresh
            local lo,hi=math.huge,-math.huge
            for _,tick in ipairs(c.root().ticks) do
                if not tick.hidden and tick.alpha and tick.alpha>0 then lo=math.min(lo,tick.atX);hi=math.max(hi,tick.atX) end
            end
            assert(lo<=-150+0.001 and hi>=150-0.001,"panel must stay inside the visible tick span")
        end
        c.face(oldFace);native.RefreshCompass()
        for _,scale in ipairs({.7,1,1.3,1.8}) do
            native.SetCompassScale(scale*100)
            assert(bg:GetHeight()==34 and left.x==30 and right.x==-30 and c.root():GetWidth()==360,"parent scaling preserves UI-unit bounds")
        end
        native.SetCompassScale(100)
        local found
        for _,region in ipairs(frames) do
            if region.chromePoints and region.chromePoints.TOPLEFT and region.chromePoints.TOPLEFT.owner==bg then found=region end
        end
        assert(found and found:GetHeight()==1 and found.layer=="OVERLAY" and found.color[2]==accent[2],"live accent line at background top")
        c.chromeLine=found
    end
    local expected=case=="saved" and .35 or 0
    assert(fill().color[4]==expected,"independent default/saved background")
    assert(c.root().ticks[1].label.face=="EUI.ttf" and c.root().ticks[1].label.tint[2]==accent[2])
    if case=="optional" then assert(c.root().Time.face==nil,"optional incompatible text kept native") end
    openingMs=(os.clock()-openingStart)*1000
    local before=snapshot()
    for _=1,1000 do module.refresh() end
    same(before,snapshot())
end
if os.getenv("SPF_AUDIT_CAPTURE")=="1" then
 local r=c.root()
 assert(r and counts.settings==0 and counts.subscription==0,"capture after discovery listener cleanup")
 return {env=env,module=module,
 tick=function(i) c.face(i*.01);native.RefreshCompass();if r.scripts.OnUpdate then r.scripts.OnUpdate(r,.016) end end,
 theme=function(i) accent=i%2==0 and {.1,.65,.8} or {.7,.3,.2};looks[1]() end,
 close=function() r:Hide() end,open=function() r:Show() end,
 combat=function(v) combat=v;if not v then event("PLAYER_REGEN_ENABLED") end end,
 disable=function(v) module.settingsAppearance.set("enabled",not v) end,
 counts=function() return {objects=c.calls.objects,hooks=0,events=counts.settings+counts.subscription,fonts=counts.fonts,writes=counts.backgrounds+counts.lines+counts.tints} end}
end
local root=c.root()
if not root then native.RefreshCompass();root=c.root() end
openingMs=openingMs or (os.clock()-openingStart)*1000
local beforeWarm=snapshot()
local first=os.clock()
for i=1,1000 do
    c.face(i*.001)
    native.RefreshCompass()
end
local warm=(os.clock()-first)*1000
same(beforeWarm,snapshot()) -- no skin processing, writes or discovery listeners in navigation
local markerColor=root.Center.color
if mode=="skin" then
    local nativeBg=native.db.compassBackground
    for _,opacity in ipairs({0,25,50,75,100}) do module.settingsAppearance.set("opacity",opacity);assert(fill().color[4]==opacity/100) end
    assert(native.db.compassBackground==nativeBg,"never write SPF preferences")
    native.SetCompassBackground(40);assert(root.Backdrop.color[4]==.4 and fill().color[4]==1)
    native.SetCompassBackground(0)
    local objects=c.calls.objects
    local themeStart=os.clock()
    for i=1,2000 do
        accent=i%2==0 and {0.1,.65,.8} or {.7,.3,.2}
        looks[1]()
    end
    local themeMs=(os.clock()-themeStart)*1000
    assert(c.calls.objects==objects and counts.looks==1 and counts.settings==0 and counts.subscription==0)
    assert(root.Center.color==markerColor,"arrival/heading center remains native")
    c.arrival({map=1,x=0,y=0,hold=true,radius=50});c.guide(true)
    native.db.journey=true;native.RefreshCompass()
    assert(root.Center.color[1]==.62 and root.ticks[1].color[1]==.6,"native arrival colors")
    c.arrival(nil);native.RefreshCompass()
    local show=root.scripts.OnShow
    for _=1,1000 do root:Hide();root:Show() end
    assert(root.scripts.OnShow==show and c.calls.objects==objects)
    combat=true
    local before=snapshot()
    accent={.2,.3,.4};looks[1]();same(before,snapshot())
    combat=false;event("PLAYER_REGEN_ENABLED")
    assert(root.ticks[1].label.tint[1]==.2)
    if c.chromeLine then assert(c.chromeLine.color[1]==.2 and not c.chromeLine.hidden) end
    module.settingsAppearance.set("enabled",false)
    if c.chromeLine then assert(c.chromeLine.hidden,"accent hides on component disable") end
    assert(fill().hidden and root.ticks[1].label.face=="native.ttf" and root.ticks[1].label.tint[2]==.82)
    module.settingsAppearance.set("enabled",true)
    local stable=snapshot()
    -- CPU timings above use LuaJIT. Isolate retained Lua state from its nondeterministic trace cache here.
    if jit then jit.off();jit.flush() end
    local function nativeBatch() for _=1,5000 do native.RefreshCompass() end end
    nativeBatch();nativeBatch()
    collectgarbage("collect");local mem=collectgarbage("count")
    nativeBatch()
    collectgarbage("collect");local retained=collectgarbage("count")-mem
    same(stable,snapshot())
    assert(retained<4,"retained memory is bounded: "..retained.." KiB")
    assert(root:GetWidth()==360 and root:GetHeight()==65 and not root:IsMouseEnabled(),"native geometry and click-through")
    print(string.format("METRIC %s navigation1000_ms=%.6f objects=%d font_writes=%d tint_writes=%d retained_KiB=%.6f hooks=0 discovery_settings=%d discovery_subscriptions=%d activation_ms=%.6f first_open_ms=%.6f themes2000_ms=%.6f",case,warm,c.calls.objects,counts.fonts,counts.tints,retained,counts.settings,counts.subscription,activationMs,openingMs,themeMs))
else
    print(string.format("METRIC native navigation1000_ms=%.6f objects=%d first_open_ms=%.6f",warm,c.calls.objects,openingMs))
end
print("PASS actual compass construction, navigation, native rendering, scoped cosmetics, theme/opacity and resource lifecycle")

if os.getenv("SPF_SETTINGS_BRIDGE") and module and mode~="native" and case=="early" then
 assert(loadfile(rootPath.."/tests/spf_settings_bridge.lua"))()(env,module,rootPath)
end
