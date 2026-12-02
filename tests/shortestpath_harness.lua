-- Test-only stateful client extensions; no production constructors are changed.
local C = {queue={}, named={}, hooks=0, callbacks=0, childReads=0, regionReads=0,
    colorWrites=0, alphaWrites=0, helperCalls=0, vertexWrites=0, textureWrites=0, fontWrites=0, pointWrites=0, enabled=true, accent={0.1,0.6,0.8},
    panel={0.07,0.08,0.09,0.9}, frames=0}
dofile(os.getenv("EUI_TEST_ROOT").."/tests/shortestpath_chrome.lua")(C)
local function region(r, kind, parent, layer)
    r.kind,r.parent,r.layer = kind,parent,layer or "ARTWORK"
    r.coords,r.vertex,r.color = {0,1,0,1},{1,1,1,1},{1,1,1,1}
    r.face,r.size,r.flags = "native-font",14,""
    r.alpha=1
    function r:GetAlpha() return self.alpha end
    function r:SetAlpha(a) self.alpha=a; C.alphaWrites=C.alphaWrites+1 end
    function r:IsObjectType(kind) return self.kind==kind end
    function r:SetWidth(width) self.width=width end
    function r:SetHeight(height) self.height,self.sized=height,true end
    function r:GetObjectType() return self.kind end
    function r:GetParent() return self.parent end
    function r:IsForbidden() return self.forbidden or false end
    function r:IsProtected() return self.protected or false end
    function r:GetAtlas()
        -- Live 1.51.5 readout: the client returns canonical QuestLog capitalization,
        -- although the XML requests lowercase questlog names.
        if os.getenv("SPF_ART_CASE")~="search" then
            if self.atlas=="questlog-frame" then return "QuestLog-frame" end
            if self.atlas=="questlog-frame-filigree" then return "QuestLog-frame-filigree" end
        end
        return self.atlas
    end
    function r:GetTexture() return self.file end
    function r:GetDrawLayer() return self.layer end
    function r:GetVertexColor() return unpack(self.vertex) end
    function r:SetVertexColor(...) self.vertex={...}; C.vertexWrites=C.vertexWrites+1 end
    function r:GetTexCoord() return unpack(self.coords) end
    function r:SetTexCoord(...) self.coords={...} end
    function r:SetColorTexture(...) self.color={...}; self.atlas=nil; self.file="solid"; C.colorWrites=C.colorWrites+1 end
    function r:SetTexture(file) self.file,self.atlas=file,nil; C.textureWrites=C.textureWrites+1 end
    function r:GetFont() return self.face,self.size,self.flags end
    function r:SetFont(face,size,flags)
        assert(type(size)=="number" and size>0)
        self.face,self.size,self.flags=face,size,flags; C.fontWrites=C.fontWrites+1
    end
    function r:GetTextColor() return unpack(self.color) end
    function r:SetTextColor(...) self.color={...} end
    if os.getenv("SPF_READ_PROFILE")=="1" then
        for _,key in ipairs({"GetParent","GetObjectType","IsProtected","IsForbidden","GetTexCoord","GetFont"}) do
            local original=r[key]
            if original then r[key]=function(...)
                C.auditReads=C.auditReads or {}; C.auditReads[key]=(C.auditReads[key] or 0)+1
                return original(...)
            end end
        end
    end
    return r
end
function C.Decorate(factory, nativeRegion)
    local wrap
    wrap=function(f)
        if f.decorated then return f end
        f.decorated,f.regions,f.children = true,{},{}
        f.scriptHooks.OnShow=f.scriptHooks.OnShow or {}
        f.scriptHooks.OnHide=f.scriptHooks.OnHide or {}
        region(f,f.frameType,f.parent)
        if f.parent and f.parent.children then table.insert(f.parent.children,f) end
        if f.name then C.named[f.name]=f; if C.env then C.env[f.name]=f end end
        function f:SetPoint(...)
            local point={...}
            for i,old in ipairs(self.points) do
                if old[1]==point[1] then self.points[i]=point; return end
            end
            self.points[#self.points+1]=point
        end
        function f:GetName() return self.name end
        function f:GetChildren() C.childReads=C.childReads+1; return unpack(self.children) end
        function f:GetNumChildren() return #self.children end
        function f:GetRegions() C.regionReads=C.regionReads+1; return unpack(self.regions) end
        function f:IsVisible() return self.shown and (not self.parent or not self.parent.IsVisible or self.parent:IsVisible()) end
        local texture,font = f.CreateTexture,f.CreateFontString
        function f:CreateTexture(name,layer)
            C.textureObjects=(C.textureObjects or 0)+1
            local t=region(texture(self,name,layer),"Texture",self,layer)
            table.insert(self.regions,t); return t
        end
        function f:CreateFontString(...)
            C.fontObjects=(C.fontObjects or 0)+1
            local t=region(font(self,...),"FontString",self)
            table.insert(self.regions,t); return t
        end
        if f.Instructions then
            region(f.Instructions,"FontString",f); table.insert(f.regions,f.Instructions)
            if os.getenv("SPF_ART_CASE")~="ornament" then
                local extra=f:CreateTexture(nil,"ARTWORK")
                -- Its asset/purpose was not established by the readout. Use an arbitrary
                -- test image to prove unknown texture content is never replaced.
                extra:SetTexture("test-native-editbox-region")
                C.searchNativeExtra,C.searchNativeExtraAlpha=extra,1
            end
            for _,key in ipairs({"Left","Middle","Right"}) do
                local t=f:CreateTexture(nil,"BACKGROUND"); t:SetAtlas("common-search-border-"..key:lower()); f[key]=t
            end
            f.searchIcon=f:CreateTexture(nil,"OVERLAY"); f.searchIcon:SetAtlas("common-search-magnifyingglass")
            f.clearButton=wrap(factory("Button",nil,f))
            f.clearButton:SetSize(17,17)
            f.clearButton.Icon=f.clearButton:CreateTexture(nil,"ARTWORK")
            f.clearButton.Icon:SetAtlas("common-search-clearbutton")
            f.clearButton:SetScript("OnClick",function() f:SetText("") end)
            C.SearchFixture(f)
        end
        if f.frameType=="CheckButton" then
            f:SetSize(32,32) -- verified inherited UICheckButtonTemplate size
            for _,key in ipairs({"Normal","Pushed","Highlight","Checked","DisabledChecked"}) do
                local t=f:CreateTexture(nil,key=="Highlight" and "HIGHLIGHT" or "ARTWORK")
                local file=[[Interface\Buttons\UI-CheckBox-]]..({Normal="Up",Pushed="Down",Highlight="Highlight",Checked="Check",DisabledChecked="Check-Disabled"})[key]
                t:SetTexture(file); t.nativeFile=file; f["Get"..key.."Texture"]=function() return t end
            end
        end
        if f.template=="QuestLogBorderFrameTemplate" then C.BorderFixture(f) end
        if f.ScrollBar then
            function f:GetScrollChild() return self.child end
            wrap(f.ScrollBar); C.ScrollFixture(f)
        end
        return f
    end
    C.makeFrame=function(...)
        C.frames=C.frames+1; return wrap(factory(...))
    end
    return C.makeFrame, nativeRegion
end
function C.Flush()
    local start,initialHooks=os.clock(),C.hooks
    local n=0
    while #C.queue>0 do
        n=n+1; assert(n<8,"uncontrolled refresh queue")
        local batch=C.queue; C.queue={}
        for _,fn in ipairs(batch) do fn() end
    end
    if initialHooks==0 and C.hooks>0 then C.bootstrapMs=(os.clock()-start)*1000 end
end
function C.Fire(event,name)
    for _,f in pairs(C.namedEvents or {}) do
        if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f,event,name) end
    end
end
function C.Install(env, ns)
    C.env,C.nativeNS=env,ns
    C.hostArt=env.QuestMapFrame:CreateTexture(nil,"BORDER"); C.hostArt:SetAtlas("questlog-frame")
    C.hostArt=env.QuestMapFrame:CreateTexture(nil,"BORDER"); C.hostArt:SetAtlas("questlog-frame")
    C.hostOriginalAtlas=C.hostArt:GetAtlas()
    function env.GameTooltip:SetText(text) self.text=text end
    C.inactive=C.case=="retail" or C.case=="disabled" or C.case=="protected" or C.case=="secret" or C.case=="missing" or C.case=="wrongowner" or C.case=="surfacechanged"
    C.enabled=C.case~="disabled"; C.build=C.case=="retail" and 120105 or 16001
    C.combat=C.case=="combat"
    C.secret={}; C.version=C.case=="version" and "v99.0.0" or os.getenv("SPF_VERSION") or "v1.51.4"
    for name,f in pairs(C.named) do env[name]=f end
    -- Atlas fixture semantics match UI/Art.lua; runtime ServicesPanel.lua is executed intact.
    ns.Art.RowArt=function(row)
        local bg=row:CreateTexture(nil,"BACKGROUND"); bg:SetAtlas("common-button-list-large")
        local hi=row:CreateTexture(nil,"HIGHLIGHT"); hi:SetAtlas("common-button-list-large-hover")
    end
    ns.Art.Band=function(t,atlas) t:SetAtlas(atlas) end
    ns.Art.CoverFrame=function(_,t,atlas) t:SetAtlas(atlas) end
    local nativeLoaded=env.EventUtil.ContinueOnAddOnLoaded
    env.EventUtil.ContinueOnAddOnLoaded=function(name,fn)
        if C.starting then C.bootstrap=fn; return end
        nativeLoaded(name,function(...)
            fn(...)
            local root=C.named.ShortestPathForeverServicesPanel
            if C.case=="protected" then root.protected=true elseif C.case=="secret" then root.protected=C.secret end
            -- Change discovery-facing capabilities only; native objects/scripts remain intact.
            if C.case=="searchchanged" then
                local function omit(f)
                    for i,child in ipairs(f.children or {}) do
                        if child.frameType=="EditBox" then table.remove(f.children,i); return true end
                        if omit(child) then return true end
                    end
                end
                assert(omit(root))
            elseif C.case=="barchanged" then
                for _,t in ipairs(C.scrollBar.Back.regions) do t:SetAtlas("future-native-arrow") end
            elseif C.case=="listchanged" then
                local function alter(f)
                    if f.frameType=="ScrollFrame" and f.child then
                        -- An extra content sibling makes the row lifecycle ambiguous.
                        C.makeFrame("Frame",nil,f.child):SetHeight(1); return true
                    end
                    for _,child in ipairs(f.children or {}) do if alter(child) then return true end end
                end
                assert(alter(root))
            elseif C.case=="wrongowner" then
                root.GetParent=function() return env.UIParent end
            elseif C.case=="surfacechanged" then root.regions[1]:SetAtlas("future-unknown-surface")
            end
            if C.late then C.Start(env) end
            if not C.explicit and C.bootstrap then local fn=C.bootstrap; C.bootstrap=nil; fn() end
            if C.explicit then C.Flush(); C.Fire("ADDON_LOADED", "UnrelatedAddon")
            else C.Fire("ADDON_LOADED","Blizzard_WorldMap"); C.Flush() end
        end)
    end
    local nativeSelect=env.ForeverCore.QuestLogTabs.Select
    env.ForeverCore.QuestLogTabs.Select=function(...)
        local start=os.clock(); local result=nativeSelect(...)
        if not C.firstOpen then C.firstOpen=(os.clock()-start)*1000 end
        return result
    end
    if not C.late then C.Start(env) end
    if C.explicit or C.delay then C.Flush() end
end
function C.Start(env)
    if C.started or C.baseline then return end
    C.started=true
    C.helpers=C.MakeHelpers()
    if C.case=="helpersmissing" then
        local function noop() C.helperCalls=C.helperCalls+1 end
        C.helpers={EditBox=noop,ScrollBar=noop}
    end
    local start=os.clock()
    local skinEnv=setmetatable({
        _G=C.case=="missing" and setmetatable({}, {__index=function(_,k) if k~="ShortestPathForever" then return env[k] end end}) or env,
        issecretvalue=function(v) return v==C.secret end, GetBuildInfo=function() return "1.60.1","1","date", C.build or 16001 end,
        C_AddOns={GetAddOnMetadata=function() return C.version or "v1.51.4" end},
        InCombatLockdown=function() return C.combat end,
        C_Timer={After=function(_,fn) C.queue[#C.queue+1]=fn end},
        CreateFrame=function(...)
            C.skinFrames=(C.skinFrames or 0)+1
            local f={events={},scripts={}}
            function f:RegisterEvent(event) self.events[event]=true end
            function f:SetScript(event,fn) self.scripts[event]=fn end
            C.namedEvents=C.namedEvents or {}; C.namedEvents[#C.namedEvents+1]=f
            function f:UnregisterEvent(e) self.events[e]=nil end
            return f
        end,
        hooksecurefunc=function(object,key,callback)
            C.hooks=C.hooks+1; local original=object[key]
            object[key]=function(...)
                original(...); C.callbacks=C.callbacks+1; callback(...) -- both hooked native setters return nothing
            end
        end,
        DEFAULT_CHAT_FRAME={AddMessage=function() end},
    },{__index=env})
    local eui={
        IsEnabled=function() return C.enabled end,
        IsValidFontHeight=function(size) return type(size)=="number" and size>0 and size<math.huge end,
        RegisterModule=function(_,_,available,install)
            C.available=available
            if available() and C.enabled then
                C.module={}
                install({
                    EditBox=function(...) return C.helpers.EditBox(...) end,
                    ScrollBar=function(...) return C.helpers.ScrollBar(...) end,
                    GetPanelColor=function() return unpack(C.panel) end,
                    GetAccentColor=function() return unpack(C.accent) end,
                    GetFont=function() return "eui-font","OUTLINE" end,
                    OnLooksChanged=function(fn) C.looks=fn end,
                },C.module)
            end
        end,
    }
    C.starting=true
    setfenv(assert(loadfile(os.getenv("SPF_SKIN_SOURCE") or os.getenv("EUI_TEST_ROOT").."/EUIAddonSkins/Skins/ShortestPathForever.lua")),skinEnv)("EUIAddonSkins",eui)
    C.starting=false
    C.activation=(os.clock()-start)*1000
end
return C
