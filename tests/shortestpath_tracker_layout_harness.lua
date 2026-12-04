-- Actual SPF/TrackerSection/Blizzard layout bodies; deterministic client font metrics and host/pool doubles.
local H={}
function H.new(mode,skinPath)
    local rootPath=assert(os.getenv("EUI_TEST_ROOT"))
    local source=assert(os.getenv("SPF_TRACKER_SOURCE"))
    local core=assert(os.getenv("SPF_TRACKER_CORE"))
    local native=assert(os.getenv("SPF_TRACKER_NATIVE"))
    local C={headerColors=0,buttonColors=0,scrollHelperCalls=0,frames=0,textures=0,fontstrings=0,hooks=0,callbacks=0,skinCallbacks=0,fontWrites=0,textureWrites=0,
        layoutCalls=0,metrics=0,lineHeightWrites=0,blockHeightWrites=0,events=0}
    local env=setmetatable({},{__index=_G});env._G=env
    local function mix(t,...)for i=1,select("#",...)do for k,v in pairs(select(i,...) or {})do t[k]=v end end;return t end
    env.table=setmetatable({wipe=function(t)for k in pairs(t)do t[k]=nil end end},{__index=table})
    env.Mixin=mix;env.CreateFromMixins=function(...)return mix({},...)end
    env.GenerateClosure=function(fn,self)return function(...)return fn(self,...)end end
    env.EnumUtil={MakeEnum=function(...)local t={};for i=1,select("#",...)do t[select(i,...)]=i end;return t end}
    env.ObjectiveTrackerSlidingMixin={EndSlide=function()end}
    env.OBJECTIVE_DASH_STYLE_SHOW=1;env.OBJECTIVE_DASH_STYLE_HIDE=2;env.OBJECTIVE_DASH_STYLE_HIDE_AND_COLLAPSE=3
    env.QUEST_DASH="-"
    local normal={r=1,g=1,b=1};env.OBJECTIVE_TRACKER_COLOR={Normal=normal,NormalHighlight=normal,Header={r=1,g=.8,b=0}}
    env.GRAY_FONT_COLOR={r=.5,g=.5,b=.5};env.RED_FONT_COLOR={r=1,g=0,b=0}
    function env.GRAY_FONT_COLOR:WrapTextInColorCode(s)return "|cff808080"..s.."|r"end
    env.CreateColor=function(r,g,b)return {WrapTextInColorCode=function(_,s)return string.format("|cff%02x%02x%02x",math.floor(r*255),math.floor(g*255),math.floor(b*255))..s.."|r"end}end
    local function loadIn(path,...)
        local fn=setfenv(assert(loadfile(path)),env);return fn(...)
    end
    loadIn(native.."/Module.lua");loadIn(native.."/Block.lua")
    local pending,combat,seconds,version,collapsed=false,false,1,1,false
    local palette=false
    local timers,looks={},{}
    local registeredHooks={}
    local root,sectionMixin,sectionAPI,foreign
    local pool,all={},{}
    local seeds={{action="Walk to Grom'gol, Stranglethorn",mode="walk",time="0:14",current=true},
        {action="Fly to Kargath, Badlands",mode="flight",time="5:27"}}
    local width=260
    local function plain(s)return (s or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")end
    local function glyphs(s)
        s=plain(s)
        local w=0
        for c in s:gmatch(".")do w=w+(c==" " and 3.5 or c:match("[il',%.:]") and 3.5 or 7)end
        return w
    end
    local function channel(value)
        if os.getenv("SPF_CHROME_ROUND_COLORS")=="1"then
            return ({[.3]=.30000001192092896,[.7]=.69999998807907104,[.2]=.20000000298023224,[.8]=.80000001192092896})[value]or value
        end
        return value
    end
    local canonicalNames
    if os.getenv("SPF_CHROME_CANONICAL_ATLAS")=="1"then
        canonicalNames={
            ["ui-questtrackerbutton-secondary-collapse"]="UI-QuestTrackerButton-Secondary-Collapse",
            ["ui-questtrackerbutton-secondary-collapse-pressed"]="UI-QuestTrackerButton-Secondary-Collapse-Pressed",
            ["ui-questtrackerbutton-secondary-expand"]="UI-QuestTrackerButton-Secondary-Expand",
            ["ui-questtrackerbutton-secondary-expand-pressed"]="UI-QuestTrackerButton-Secondary-Expand-Pressed",
            ["ui-questtrackerbutton-yellow-highlight"]="UI-QuestTrackerButton-Yellow-Highlight"}
    end
    local object
    object=function(kind,parent,role)
        local f={kind=kind,parent=parent,role=role,scripts={},events={},points={},shown=true,text="",size=12,face="native",flags="",height=0}
        if parent and (kind=="FontString"or kind=="Texture")then parent.regions=parent.regions or {};table.insert(parent.regions,f)end
        if kind=="FontString"then C.fontstrings=C.fontstrings+1 elseif kind=="Texture"then C.textures=C.textures+1 else C.frames=C.frames+1 end
        function f:GetObjectType()return self.kind end
        function f:IsProtected()return self.protected or false end
        function f:IsForbidden()return self.forbidden or false end
        function f:GetParent()return self.parent end
        function f:SetParent(p)self.parent=p end
        function f:SetPoint(point,...)self.points[point]={...}end
        function f:ClearAllPoints()self.points={}end
        function f:SetWidth(w)self.width=w end
        function f:GetWidth()
            if self.width then return self.width end
            if self.role=="text"then return self.parent:GetWidth()-self.parent.Dash:GetStringWidth() end
            if self.role=="dash"then return self:GetStringWidth() end
            if self.role=="block"then return self.parent:GetWidth()-20 end
            return self.parent and self.parent:GetWidth() or width
        end
        function f:SetHeight(h)
            if self.role=="line"then C.lineHeightWrites=C.lineHeightWrites+1
            elseif self.role=="block"then C.blockHeightWrites=C.blockHeightWrites+1 end
            self.height=h
        end
        function f:GetStringWidth()
            if self.text:find("|T",1,true)or self.text:find("|A",1,true)then return 12+3.5 end
            return glyphs(self.text)*self.size/12
        end
        function f:GetStringHeight()
            C.metrics=C.metrics+1
            local limit=math.max(1,self:GetWidth());local lines,current=1,0
            local s=plain(self.text)
            for paragraph in (s.."\n"):gmatch("(.-)\n")do
                if current<0 then lines=lines+1;current=0 end
                for word in paragraph:gmatch("%S+")do
                    local w=glyphs(word)*self.size/12
                    local gap=current>0 and 3.5*self.size/12 or 0
                    if current>0 and current+gap+w>limit then lines=lines+1;current=w
                    else current=current+gap+w end
                    while current>limit do current=current-limit;lines=lines+1 end
                end
                current=-1
            end
            return math.min(lines,self.maxLines and self.maxLines>0 and self.maxLines or lines)*self.size
        end
        function f:SetScale(value)self.scale=value end
        function f:GetEffectiveScale()return self.scale or(self.parent and self.parent:GetEffectiveScale())or 1 end
        function f:GetHeight()
            if self.kind=="FontString"then return self.height>0 and self.height or self:GetStringHeight() end
            return self.height
        end
        function f:GetTop()
            if self.role=="text"or self.role=="dash"then return self.parent:GetTop() end
            if self.role=="blockHeader"then return self.parent:GetTop() end
            local p=self.points.TOPLEFT or self.points.TOP
            if p and type(p[1])=="table"then
                local anchor,relative,_,y=p[1],p[2],p[3],p[4]
                return (relative and relative:find("BOTTOM")and anchor:GetBottom()or anchor:GetTop())+(y or 0)
            end
            return 0
        end
        function f:GetBottom()return self:GetTop()-self:GetHeight()end
        function f:SetSize(w,h)self.width,self.height=w,h end
        function f:SetText(s)self.text=s or ""end
        function f:GetText()return self.text end
        function f:SetMaxLines(n)self.maxLines=n end
        function f:SetTextColor(r,g,b,a)self.color={r,g,b,a or 1};if self.role=="headerText"then C.headerColors=C.headerColors+1 end end
        function f:GetTextColor()local c=self.color or {1,.8,0,1};return channel(c[1]),channel(c[2]),channel(c[3]),channel(c[4])end
        function f:GetVertexColor()local c=self.vertex or {1,1,1,1};return channel(c[1]),channel(c[2]),channel(c[3]),channel(c[4])end
        function f:SetVertexColor(...)self.vertex={...};C.textureWrites=C.textureWrites+1;if self.role=="buttonArt"then C.buttonColors=C.buttonColors+1 end end
        function f:IsDesaturated()return self.desaturated or false end
        function f:SetDesaturated(v)self.desaturated=v;C.textureWrites=C.textureWrites+1 end
        function f:GetAlpha()return self.alpha or 1 end
        function f:SetAlpha(a)self.alpha=a;C.textureWrites=C.textureWrites+1 end
        function f:GetRegions()return unpack(self.regions or {})end
        function f:GetFont()return self.face,self.size,self.flags end
        function f:SetFont(face,size,flags)self.face,self.size,self.flags=face,size,flags;C.fontWrites=C.fontWrites+1 end
        function f:SetScript(k,fn)self.scripts[k]=fn end
        function f:RegisterEvent(k)if not self.events[k]then C.events=C.events+1 end;self.events[k]=true end
        function f:UnregisterEvent(k)if self.events[k]then C.events=C.events-1 end;self.events[k]=nil end
        function f:EnableMouse(v)self.mouse=v end
        function f:Show()self.shown=true end
        function f:Hide()self.shown=false end
        function f:SetShown(v)self.shown=v end
        function f:IsShown()return self.shown end
        function f:SetAtlas(a)self.atlas,self.path=a,nil;C.textureWrites=C.textureWrites+1 end
        function f:GetAtlas()return canonicalNames and(canonicalNames[self.atlas]or self.atlas)or self.atlas end
        function f:SetTexture(p)self.path,self.atlas=p,nil;C.textureWrites=C.textureWrites+1 end
        function f:GetTexture()return self.path end
        function f:SetColorTexture(...)self.color={...};C.textureWrites=C.textureWrites+1 end
        function f:CreateTexture(_,layer,_,sublevel)local t=object("Texture",self);t.layer,t.sublevel=layer,sublevel;return t end
        return f
    end
    env.UIParent=object("Frame");env.ObjectiveTrackerFrame=object("Frame",env.UIParent)
    local parent=object("Frame",env.UIParent)
    function parent:MarkDirty()pending=true end
    function parent:IsCollapsed()return false end
    local function no()end
    local function build(kind,owner,template)
        local f=object(kind,owner)
        if template=="ObjectiveTrackerModuleTemplate"then
            mix(f,env.ObjectiveTrackerModuleMixin)
            f.Header=object("Frame",f);f.Header.height=25
            f.Header.Text=object("FontString",f.Header,"headerText");f.Header.Text.size=14
            f.Header.Text:SetPoint("LEFT",f.Header,"LEFT",7,0)
            f.Header.Background=object("Texture",f.Header);f.Header.Background.atlas="UI-QuestTracker-Secondary-Objective-Header"
            f.Header.MinimizeButton=object("Button",f.Header)
            local button=f.Header.MinimizeButton
            button:SetSize(16,16);button:SetPoint("RIGHT",f.Header,"RIGHT",1,0)
            button.normal=object("Texture",button,"buttonArt");button.normal.atlas="ui-questtrackerbutton-secondary-collapse"
            button.pushed=object("Texture",button,"buttonArt");button.pushed.atlas="ui-questtrackerbutton-secondary-collapse-pressed"
            button.highlight=object("Texture",button,"buttonArt");button.highlight.atlas="ui-questtrackerbutton-yellow-highlight"
            function button:GetNormalTexture()return self.normal end
            function button:GetPushedTexture()return self.pushed end
            function button:GetHighlightTexture()return self.highlight end
            mix(f.Header,env.ObjectiveTrackerModuleHeaderMixin)
            f.Header:OnLoad()
            f.Header.PlayAddAnimation=no
            f.ContentsFrame=object("Frame",f);f.ContentsFrame.width=width-18
            f.ContentsFrame:SetPoint("TOPLEFT",f.Header,"BOTTOMLEFT",0,0)
            f.usedTimerBars={};f.usedProgressBars={};f.usedRightEdgeFrames={}
            f:OnLoad()
            for _,k in ipairs({"UpdateCachedOrderList","CheckCachedBlocks","MarkTimerBarsUnused","MarkProgressBarsUnused",
                "MarkRightEdgeFramesUnused","ClearFanfares","RemoveBlockFromCache","OnFreeBlock"})do f[k]=no end
            function f:CanFitBlock()return true end -- actual core allows all rows in a scrollable section
            function f:IsCollapsed()return self.isCollapsed==true end
            local updateHeight=f.UpdateHeight
            function f:UpdateHeight()
                updateHeight(self)
                self.scrollFrame:SetHeight(math.min(math.max(0,self.contentsHeight-25),self.trackerMaxHeight-25))
            end
        elseif template=="ObjectiveTrackerBlockTemplate"then
            f.role="block";mix(f,env.ObjectiveTrackerBlockMixin)
            f.HeaderText=object("FontString",f,"blockHeader");f:Init()
            all[#all+1]=f
        elseif template=="ShortestPathForeverTrackerLineTemplate" or template=="ObjectiveTrackerLineTemplate" then
            f.role="line";f.template=template
            f.Text=object("FontString",f,"text");f.Dash=object("FontString",f,"dash");f.Dash.text="-"
            all[#all+1]=f
        end
        return f
    end
    env.ObjectiveTrackerManager={
        AcquireFrame=function(_,owner,template)
            local p=pool[template];local f=p and table.remove(p)or build("Frame",owner,template)
            f.template=template;return f
        end,
        ReleaseFrame=function(_,f)pool[f.template]=pool[f.template]or{};table.insert(pool[f.template],f)end}
    env.testEvents={}
    env.CreateFrame=function(kind,name,owner,template)local f=build(kind,owner,template);if name then env[name]=f end;if not template then env.testEvents[#env.testEvents+1]=f end;return f end
    env.C_Timer={After=function(delay,fn)if delay==0 then timers[#timers+1]=fn end end}
    env.InCombatLockdown=function()return combat end
    env.GetBuildInfo=function()return "","","",16001 end
    env.GetTime=function()return seconds end
    env.UnitOnTaxi=function()return false end
    env.GetTimePreciseSec=env.GetTime
    env.issecretvalue=function(value)return value=="secret"end
    env.hooksecurefunc=function(t,k,fn)
        registeredHooks[t]=registeredHooks[t]or{};registeredHooks[t][k]=fn
        local original=t[k];C.hooks=C.hooks+1
        t[k]=function(...)local result=original(...);C.callbacks=C.callbacks+1;fn(...);return result end
    end
    env.GameTooltip={Hide=no}
    env.PlaySound=no;env.SOUNDKIT={IG_MAINMENU_OPTION_CHECKBOX_ON=1}
    env.ButtonStateBehaviorMixin={}
    env.TextureKitConstants={UseAtlasSize=true}
    local nativeFile=io.open(native.."/Minimal.lua")
    if nativeFile then nativeFile:close();loadIn(native.."/Minimal.lua")end
    local function scrollbar(owner)
        local bar=object("EventFrame",owner);bar:SetWidth(8)
        bar.Track=object("Frame",bar);bar.Back=object("EventButton",bar);bar.Forward=object("EventButton",bar)
        bar.Track.Thumb=object("EventButton",bar.Track);local thumb=bar.Track.Thumb
        for _,k in ipairs({"Begin","Middle","End"})do
            bar.Track[k]=object("Texture",bar.Track);bar.Track[k].atlas="minimal-scrollbar-track-"..k:lower()
            thumb[k]=object("Texture",thumb);thumb[k].atlas="minimal-scrollbar-small-thumb-"..k:lower()
        end
        for _,k in ipairs({"Back","Forward"})do bar[k].Texture=object("Texture",bar[k]);bar[k].Texture.atlas="minimal-scrollbar-arrow-top"end
        if env.MinimalScrollBarThumbScriptsMixin then
            mix(thumb,env.MinimalScrollBarThumbScriptsMixin)
            for _,k in ipairs({"Begin","Middle","End"})do
                thumb["up"..k.."Texture"]="minimal-scrollbar-small-thumb-"..k:lower()
                thumb["over"..k.."Texture"]="minimal-scrollbar-small-thumb-"..k:lower().."-over"
                thumb["down"..k.."Texture"]="minimal-scrollbar-small-thumb-"..k:lower().."-down"
            end
            function thumb:IsEnabled()return not self.disabled end
            for _,k in ipairs({"Back","Forward"})do
                local step=bar[k];mix(step,env.MinimalScrollBarStepperScriptsMixin)
                step.normalTexture="minimal-scrollbar-arrow-top";step.overTexture="minimal-scrollbar-arrow-top-over";step.downTexture="minimal-scrollbar-arrow-top-down"
                function step:IsEnabled()return not self.disabled end
            end
        end
        return bar
    end
    local ffd=setmetatable({},{__mode="k"})
    local WSkin={}
    local function SolidTex(f,layer,r,g,b,a)local t=f:CreateTexture(nil,layer);t:SetColorTexture(r,g,b,a);return t end
    local scrollPath=os.getenv("EUI_SCROLL_SOURCE")
    if scrollPath then
        local file=assert(io.open(scrollPath));local code=file:read("*a");file:close()
        local body=assert(code:match("(function WSkin.ScrollBar%(sb, keepSteppers%).-\nend)"),"actual EUI ScrollBar body")
        local e={WSkin=WSkin,GetFFD=function(f)ffd[f]=ffd[f]or{};return ffd[f]end,
            SolidTex=SolidTex,FadeRegions=function(f)for _,r in ipairs({f:GetRegions()})do r:SetAlpha(0)end end}
        setmetatable(e,{__index=_G});setfenv(assert(loadstring(body)),e)()
    else
        function WSkin.ScrollBar(bar)
            if bar:IsForbidden()or ffd[bar]then return end;ffd[bar]=true
            for _,f in ipairs({bar.Back,bar.Forward,bar.Track,bar.Track.Thumb})do for _,r in ipairs({f:GetRegions()})do r:SetAlpha(0)end end
            local thumb=bar.Track.Thumb;local t=SolidTex(thumb,"ARTWORK",1,1,1,.3)
            t:SetPoint("TOP",thumb,"TOP",0,0);t:SetPoint("BOTTOM",thumb,"BOTTOM",0,0);t:SetWidth(4)
        end
    end
    local host={}
    function host.Attach(f,_,contract)
        if combat then return end
        if host.IsAttached(f)then return end
        f.parentContainer=parent;f:SetParent(parent);f.scrollFrame=object("Frame",f);f.trackerScrollable=true
        f.scrollBar=scrollbar(f)
        local chromeCase=os.getenv("SPF_CHROME_CASE")
        if chromeCase=="foreignbar"then f.scrollBar:SetParent(parent)
        elseif chromeCase=="protectedbar"then f.scrollBar.protected=true
        elseif chromeCase=="unknownart"then f.scrollBar.Track.Begin.atlas="foreign-art"
        elseif chromeCase=="buttonart"then f.Header.MinimizeButton.normal.atlas="foreign-art"end
        f.trackerClick=contract and contract.click;f.trackerMenu=contract and contract.menu
        f:MarkDirty()
    end
    function host.IsAttached(f)return f.parentContainer==parent end
    local coreNS={TrackerHost=host,AfterWorldEvents=function(fn)fn()end}
    loadIn(core.."/UI/TrackerSection.lua","ForeverCore",coreNS);sectionAPI=coreNS.TrackerSection
    env.ForeverCore={TrackerHost=host,TrackerSection=sectionAPI,TrackerLine=coreNS.TrackerLine}
    env.EUIAddonSkinsDB={}
    env.ShortestPathForever={}
    local skinNS={IsEnabled=function()return mode~="disabled"end}
    local module
    function skinNS.RegisterModule(_,_,available,install)
        assert(available());module={};install({
            GetPanelColor=function()if palette then return .14,.15,.16,1 end;return .1,.12,.13,1 end,
            GetAccentColor=function()if palette then return .7,.3,.2 end;return .3,.7,.5 end,
            ScrollBar=function(bar)C.scrollHelperCalls=C.scrollHelperCalls+1;return WSkin.ScrollBar(bar)end,
            GetFont=function()return "eui",""end,OnLooksChanged=function(fn)looks[#looks+1]=fn end},module)
    end
    loadIn(rootPath.."/EUIAddonSkins/Widgets.lua","EUIAddonSkins",skinNS)
    local start=os.clock()
    if mode~="native" and mode~="late" then loadIn(skinPath,"EUIAddonSkins",skinNS)end
    local activation=(os.clock()-start)*1000
    local route={legs={}}
    local function rowData()
        local rows={}
        for i,s in ipairs(seeds)do rows[i]={key=i,action=s.action,text=s.action,mode=s.mode,icon=s.icon,time=s.time,current=s.current,grey=s.grey}end
        return rows
    end
    local spf={L=setmetatable({},{__index=function(_,k)return k end}),db={tracker=false,journeyTracker=true},core={SafeCall=function(_,fn,...)return fn(...)end},
        Init=function(fn)fn()end,Timetable={OnChange=no,Version=function()return 1 end},OnTravelTick=no,
        NearestDock=no,HasJourney=function()return #seeds>0 end,
        JourneyInfo=function()return #seeds>0 and "Journey to RestedXP"or nil,rowData(),route,1,false end,
        JourneyTime=function()return seconds end,FormatCountdown=function(v)return tostring(v)end,FormatDistance=function()return "400 yd"end,
        PlanContext={LegPoints=function()return{}end},JourneyPosition=no,CurrentRide=no,
        Corpse={Active=function()return false end},Art={FileMarkup=function()return "|Ticon:12|t"end,ModeMarkup=function()return "|Tmode:12|t"end},
        GoalPinFile=function()return "pin"end,RefreshJourneyPulse=no,IsFarmingJourney=function()return false end,
        journeyVersion=version}
    -- Record only the public constructor result, without private upvalue access.
    local create=sectionAPI.Create
    sectionAPI.Create=function(name,mixin,opts)local f=create(name,mixin,opts);root=f;sectionMixin=mixin;return f end
    for _=1,#seeds do route.legs[#route.legs+1]={mode="walk"}end
    start=os.clock();loadIn(source.."/UI/Tracker.lua","ShortestPathForever",spf)
    for _,fn in ipairs(timers)do fn()end
    local function flush()
        if pending and not combat then
            pending=false;C.layoutCalls=C.layoutCalls+1;root:Update(1000,false)
        end
    end
    flush()
    if mode=="late" then loadIn(skinPath,"EUIAddonSkins",skinNS);flush()end
    local first=(os.clock()-start)*1000
    local out={env=env,root=root,C=C,module=module,spf=spf,flush=flush,activation=activation,first=first}
    function out.rows()
        local block=root:GetExistingBlock("journey");local a={}
        if block then for i=1,#seeds do local line=block:GetExistingLine(i);if line and line.used then a[#a+1]=line end end end
        return a,block
    end
    function out.overlap()
        local rows=out.rows()
        for i,line in ipairs(rows)do
            if line.Text:GetStringHeight()>line:GetHeight()+.5 then return true,i end
            if rows[i+1]and line.Text:GetBottom()<rows[i+1]:GetTop()-.5 then return true,i end
        end
        return false
    end
    function out.replace(count,long)
        seeds={}
        for i=1,count do seeds[i]={action=long and "Walk to Grom'gol, Stranglethorn"or "Walk to town",mode=i%3==0 and "flight"or "walk",time="0:14",current=i==1 and version%2==0}end
        route={legs={}};for i=1,count do route.legs[i]={mode="walk"}end
        version=version+1;spf.journeyVersion=version;seconds=seconds+1;spf.RefreshTracker();flush()
    end
    function out.tick(i)
        seconds=seconds+1
        if seeds[1]then seeds[1].time=(i%2==0 and "0:14"or "0:15")end
        spf.RefreshTracker();flush()
    end
    function out.header(i)root:SetHeader("Journey "..i.." · 400 yd")end
    function out.collapse(value)collapsed=value;root:SetCollapsed(value);flush()end
    function out.theme(i)palette=i%2==0;for _,fn in ipairs(looks)do fn()end end
    function out.opacity(i)if module then module.settingsAppearance.set("opacity",({0,25,75,100})[i%4+1])end end
    function out.resize(w)width=w;root.ContentsFrame.width=w-18;root:MarkDirty();flush()end
    function out.seedDash()for _,line in ipairs(out.rows())do line.Dash:SetText("-")end end
    function out.version()return version end
    function out.scale(value)root:SetScale(value)end
    function out.mixed()
        seeds={{action="Use Hearthstone",mode="hearthstone",icon="stone",time="ready in 5:28 · 0:14"},
            {action="Walk to Grom\'gol, Stranglethorn",mode="walk",time="0:14",current=true},
            {action="Fly to Kargath, Badlands",mode="flight",time="5:27"},
            {action="Zeppelin to Orgrimmar",mode="zeppelin",time="leaves in 2:39 · 1:45"},
            {action="No route available",grey=true}}
        route={legs={}};for i=1,#seeds do route.legs[i]={mode="walk"}end
        version=version+1;spf.journeyVersion=version;seconds=seconds+1;spf.RefreshTracker();flush()
    end
    function out.repair(block,self)return registeredHooks[root].LayoutBlock(self or root,block)end
    function out.font(size)for _,line in ipairs(out.rows())do line.Text.size=size;line.Dash.size=size end;root:MarkDirty();flush()end
    function out.marks(i)out.seedDash();root:MarkDirty();flush()end
    function out.hidden(value)spf.db.journeyTracker=not value;seconds=seconds+1;spf.RefreshTracker();flush()end
    function out.disable(value)if module then module.settingsAppearance.set("enabled",not value)end end
    function out.nativeRows()local a=out.rows();return a end
    function out.combat(value)
        combat=value
        if not value then
            for _,f in ipairs(env.testEvents or {})do if f.events.PLAYER_REGEN_ENABLED then f.scripts.OnEvent(f,"PLAYER_REGEN_ENABLED")end end
            flush()
        end
    end
    function out.dirty()root:MarkDirty();flush()end
    return out
end
return H
