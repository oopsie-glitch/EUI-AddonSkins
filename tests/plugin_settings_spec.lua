-- Native plugin lifecycle fixture; the source job substitutes the pinned real
-- RegisterPlugin/OpenPlugin implementation and hidden-search widget builders.
do
local keys = {"EllesmereUI", "EUIAddonSkinsDB", "CreateFrame", "InCombatLockdown", "C_AddOns",
    "GetAddOnInfo", "IsAddOnLoaded", "Settings", "InterfaceOptions_AddCategory", "UIParent",
    "SlashCmdList", "InterfaceOptionsFrame_OpenToCategory"}
local saved = {}
for _, key in ipairs(keys) do saved[key] = {rawget(_G, key)} end
if os.getenv("EUI_CLIENT_SOURCE") then
    for _, iface in ipairs({16001, 120100, 120105}) do
        local env = setmetatable({
            GetBuildInfo=function() return "fixture", "fixture", "fixture", iface end,
            CreateFrame=function() error("supported client unexpectedly entered the EUI blocker") end,
        }, {__index=_G})
        assert(loadfile(os.getenv("EUI_CLIENT_SOURCE"), "t", env))()
        assert(not rawget(env, "EUI_CLIENT_BLOCKED"))
        assert((rawget(env, "EUI_CLIENT_FOREVER") == true) == (iface == 16001))
    end
end
local function Setup(forever, old, db, late)
    local h = {frames={}, rows={}, sections={}, counts={writes=0, builds=0, refreshes=0, invalidations=0, registrations=0},
        loaded={}, modules={}, errors={}, prebuild=false, combat=false, opened=false}
    EUIAddonSkinsDB, SlashCmdList, UIParent, Settings, InterfaceOptions_AddCategory = db, {}, {}, nil, nil
    InterfaceOptionsFrame_OpenToCategory = nil
    CreateFrame = function()
        local f = {events={}}
        function f:RegisterEvent(event) self.events[event] = true end
        function f:UnregisterEvent(event) self.events[event] = nil end
        function f:SetScript(_, callback) self.callback = callback end
        h.frames[#h.frames+1] = f
        return f
    end
    InCombatLockdown = function() return h.combat end
    local function Info(id) return h.loaded[id] and id end
    local function Loaded(id) return h.loaded[id] == true end
    C_AddOns = not old and {GetAddOnInfo=Info, IsAddOnLoaded=Loaded} or nil
    GetAddOnInfo, IsAddOnLoaded = old and Info or nil, old and Loaded or nil
    local ns = {modules={}, skinCatalogByID={}}
    ns.IsEnabled = function(module)
        return not (EUIAddonSkinsDB and EUIAddonSkinsDB.disabled or module and module.disabled)
    end
    ns.TargetEnabled = function(entry) return not entry.disabled end
    ns.ShowLoaderDiagnostics = function() h.diagnostics = true end
    assert(loadfile("EUIAddonSkins/DetailsSettings.lua"))("EUIAddonSkins", ns)
    assert(loadfile("EUIAddonSkins/SettingsUI.lua"))("EUIAddonSkins", ns)
    local E = {IS_FOREVER=forever}
    function E:GetActiveModule() return h.active end
    function E:InvalidateModulePageCache() h.counts.invalidations = h.counts.invalidations + 1 end
    function E:RefreshPage(force) h.counts.refreshes = h.counts.refreshes + 1; h.lastForce = force end
    E.IsSearchPrebuild = function() return h.prebuild end
    local function Key(_, key) return "plugin:EUIAddonSkins:" .. key end
    E.GetPluginModuleKey = Key
    E.IsPluginRegistered = function() return h.spec ~= nil end
    E.RegisterPlugin = function(id, spec)
        assert(id == "EUIAddonSkins" and not h.spec)
        h.spec = spec
        for _, module in ipairs(spec.modules) do h.modules[Key(id, module.key)] = module end
        h.counts.registrations = h.counts.registrations + 1
        return true
    end
    E.OpenPlugin = function(id, key, page)
        assert(id == "EUIAddonSkins" and not h.combat)
        h.active, h.page, h.opened = Key(id, key), page, true
        return true
    end
    local factory = {}
    function factory:SectionHeader(_, text, _, tooltip)
        h.sections[#h.sections+1] = {text=text, tooltip=tooltip}
        return {}, 40
    end
    function factory:DualRow(_, _, cfg, other)
        assert(not other, "plugin writes EUI row internals instead of using full-width native rows")
        h.rows[#h.rows+1] = cfg
        if not h.prebuild then
            if cfg.getValue then cfg.getValue() end
            if cfg.disabled then cfg.disabled() end
        end
        return {}, 50
    end
    E.Widgets = factory
    if os.getenv("EUI_PLUGIN_SOURCE") then
        local env = setmetatable({EllesmereUI=E, modules=h.modules, _lastPagePerModule={},
            sidebarButtons={}, RefreshSidebarStates=function() end,
            EUI_NS={PLUGIN_PREFIX="plugin:", coreGroups={}, pluginGroupsTop={}, pluginGroupsBottom={},
                navInfo={}, sidebarGroupButtons={},
                ReportError=function(err) h.errors[#h.errors+1] = tostring(err) end,
                IsModuleKeyTaken=function(key) return h.modules[key] ~= nil end,
                StoreModule=function(key, cfg) h.modules[key] = cfg end,
                RebuildNavGroups=function() h.counts.registrations=h.counts.registrations+1 end}},
            {__index=_G})
        E.L = function(s) return s end
        function E:ShowModule(key) h.active, h.opened = key, true; h.page = env._lastPagePerModule[key] end
        assert(loadfile(os.getenv("EUI_PLUGIN_SOURCE"), "t", env))()
        local native = E.RegisterPlugin
        E.RegisterPlugin = function(id, spec) h.spec = spec; return native(id, spec) end -- fixture instrumentation only
        if os.getenv("EUI_SEARCH_SOURCE") then
            local searchEnv = setmetatable({EllesmereUI=E,
                AbsorberRegister=function(text, tooltip)
                    if type(text)=="string" and text~="" then h.rows[#h.rows+1]={text=text,tooltip=tooltip} end
                end,
                NewAbsorber=function() return {} end,
                AbsorberRow=function() return {} end,
            }, {__index=_G})
            h.searchFactory = assert(loadfile(os.getenv("EUI_SEARCH_SOURCE"), "t", searchEnv))()
        end
    end
    if not late then EllesmereUI=E else EllesmereUI=nil end
    assert(loadfile("EUIAddonSkins/PluginSettings.lua"))("EUIAddonSkins", ns)
    function h:Event(event, ...)
        -- The legacy-canvas lifecycle has its own full-frame fixture.
        local f = self.frames[3]
        if f.events[event] then f.callback(f, event, ...) end
    end
    function h:Add(id)
        self.loaded[id]=true
        self.ns.skinCatalogByID[id]={targets={id}}
        local values = {style="auto", opacity=80, backgroundStyle="soft", opacitySource="native", backgroundOpacity=60,
            menuOpacity=95, accent=true, useEUIFont=true, smallEnabled=true, hugeEnabled=true, smallLayout="strip",
            hugeLayout="fill", smallColour="category", hugeColour="category", smallOpacity=0.65, hugeOpacity=0.65,
            smallBorder=true, hugeBorder=true, hugeGlyphs=true, hugeIconScale=1, hugeIconAccent=true,
            hugeIconR=1, hugeIconG=1, hugeIconB=1, rangeOpacity=0.85, radarOpacity=0.85, infoOpacity=0.85}
        local m={id=id,active=true}
        m.settingsAppearance={
            get=function(key) return values[key] end,
            set=function(key,value)
                values[key]=value; h.counts.writes=h.counts.writes+1
                ns.SettingsPreferenceChanged(id,key)
            end,
            reset=function() h.counts.writes=h.counts.writes+1; ns.SettingsPreferenceChanged(id) end,
            effectiveStyle=function() return forever and "EUI Forever" or "EUI Standard" end,
            supportsForever=function() return forever end,
            preview=function() h.preview=true end,
            canPreview=function() return not h.noPreview end,
            setIconColour=function(r,g,b) values.hugeIconR,values.hugeIconG,values.hugeIconB=r,g,b; h.counts.writes=h.counts.writes+1 end,
        }
        self.ns.modules[#self.ns.modules+1]=m
        return m,values
    end
    function h:AddSPF(id, storage, defaults)
        self.loaded.ShortestPathForever=true
        self.ns.skinCatalogByID[id]={targets={"ShortestPathForever"}}
        local m={id=id,active=true}
        m.settingsAppearance={
            get=function(key)
                local db=EUIAddonSkinsDB and EUIAddonSkinsDB[storage]
                local v=db and db[key]
                if v==nil then return defaults[key] end
                return v
            end,
            set=function(key,value)
                EUIAddonSkinsDB=EUIAddonSkinsDB or {}
                EUIAddonSkinsDB[storage]=EUIAddonSkinsDB[storage] or {}
                EUIAddonSkinsDB[storage][key]=value
                self.counts.writes=self.counts.writes+1
                self.ns.SettingsPreferenceChanged(id,key)
            end,
            canOpen=function() return not self.noOpen end,
            open=function(command) self.openCommand=command end,
        }
        self.ns.modules[#self.ns.modules+1]=m
        return m
    end
    function h:Build(key,page,prebuild)
        self.rows,self.sections={},{}
        self.prebuild = prebuild or false
        local oldW = E.Widgets
        if prebuild and self.searchFactory then E.Widgets=self.searchFactory end
        local module=assert(self.modules[Key(nil,key)])
        local height=module.buildPage(page,{},-10)
        assert(type(height)=="number" and height>0 and #self.errors==0, table.concat(self.errors,"\n"))
        E.Widgets=oldW
        self.prebuild=false
        self.counts.builds=self.counts.builds+1
    end
    function h:Row(text)
        for _, row in ipairs(self.rows) do if row.text==text then return row end end
        error("missing native settings row: " .. text)
    end
    h.E, h.ns = E, ns
    return h
end

for _, forever in ipairs({false,true}) do
    for _, old in ipairs({false,true}) do
        local h=Setup(forever,old,nil)
        assert(h.counts.registrations==1 and #h.frames==3 and #h.rows==0 and EUIAddonSkinsDB==nil)
        h:Event("PLAYER_LOGIN");h:Event("ADDON_LOADED","EllesmereUIOptions")
        assert(h.counts.registrations==1 and not h.frames[3].events.ADDON_LOADED)
        h:Build("Setup","Settings",true)
        h:Build("Options","Meters and Alerts",true)
        h:Build("Options","Guides and Tools",true)
        h:Build("Options","DBM",true)
        assert(EUIAddonSkinsDB==nil and h.counts.writes==0, "search created preferences")
        assert(#h.rows==0 and #h.sections==1 or h.searchFactory, "inactive addon controls became searchable")

        for _,id in ipairs({"Details","RXPGuides","AllTheThings","RareScanner","KiwiFarm","Spy","DBM"}) do h:Add(id) end
        for _,page in ipairs({"Meters and Alerts","Guides and Tools","DBM"}) do
            h:Build("Options",page)
            local labels={}
            for _,row in ipairs(h.rows) do labels[row.text]=(labels[row.text] or 0)+1 end
            local frames=#h.frames
            h:Build("Options",page,true)
            local indexed={}
            for _,row in ipairs(h.rows) do indexed[row.text]=(indexed[row.text] or 0)+1 end
            for label,count in pairs(labels) do
                assert((indexed[label] or 0)>=count,"search omitted a setting: "..label)
            end
            assert(#h.frames==frames and h.counts.writes==0 and EUIAddonSkinsDB==nil,
                "full settings search built UI or wrote preferences")
        end
        h:Build("Options","Meters and Alerts")
        assert(h:Row("Legacy Details! Styling").getValue()==false)
        assert(h:Row("Skin menus and options").getValue()==true and h:Row("Style Tiny Threat").getValue()==false)
        assert(EUIAddonSkinsDB==nil, "render materialized existing defaults")
        local details=h:Row("Style Tiny Threat")
        details.setValue(true)
        assert(EUIAddonSkinsDB.details.tiny==true)
        assert(h.ns.OpenAddonSettings("Details") and h.page=="Meters and Alerts")
        SlashCmdList.EUIDETAILS()
        assert(h.active=="plugin:EUIAddonSkins:Options")
        local rxp, rxpValues
        for _,m in ipairs(h.ns.modules) do if m.id=="RXPGuides" then rxp=m end end
        -- Bind separate adapters to prove a cached page never uses the canvas selection.
        h:Build("Options","Guides and Tools")
        local sliders={}
        for _,row in ipairs(h.rows) do if row.type=="slider" then sliders[#sliders+1]=row end end
        assert(#sliders==4)
        sliders[1].setValue(43);sliders[4].setValue(21)
        assert(rxp.settingsAppearance.get("opacity")==43)
        assert(h.ns.GetActiveSettingsModule("Spy").settingsAppearance.get("opacity")==21)
        assert(h.ns.GetActiveSettingsModule("AllTheThings").settingsAppearance.get("opacity")==80)
        local style=h:Row("Skin Style")
        if not forever then
            assert(style.values.forever==nil)
            style.setValue("forever")
            assert(rxp.settingsAppearance.get("style")=="auto")
        end
        h:Row("Background Opacity Source").setValue("custom")
        local custom=sliders[2]
        assert(not custom.disabled());custom.setValue(39)
        assert(h.ns.GetActiveSettingsModule("KiwiFarm").settingsAppearance.get("backgroundOpacity")==39)
        h:Build("Options","DBM")
        assert(h:Row("Custom icon colour").disabled())
        h:Row("Use accent colour").setValue(false)
        assert(not h:Row("Custom icon colour").disabled())
        h:Row("Custom icon colour").setValue(0.2,0.3,0.4)
        assert(h:Row("Custom icon colour").getValue()==0.2)
        local preview=h:Row("Preview DBM bars")
        h.noPreview=true
        assert(preview.disabled(),"preview offered without DBM native DemoMode")
        h.preview=false;preview.onClick();assert(not h.preview)
        h.noPreview=false;assert(not preview.disabled())
        preview.onClick(); assert(h.preview)
        h:Build("Options","Guides and Tools")
        local before=h.counts.writes
        h.combat=true
        local fallback=h.ns.OpenFallbackAddonSettings
        h.ns.OpenFallbackAddonSettings=function() error("combat attempted fallback construction") end
        SlashCmdList.EUIDETAILS()
        assert(not h.ns.OpenAddonSettings("Details"))
        h.ns.OpenFallbackAddonSettings=fallback
        sliders[1].setValue(5)
        h.ns.PluginSettingsChanged(true)
        assert(h.counts.writes==before and not h.ns.OpenPluginSettings())
        h.combat=false;h:Event("PLAYER_REGEN_ENABLED")
        assert(h.lastForce==true)
        local count=#h.frames
        local invalidations=h.counts.invalidations
        for i=1,2000 do h:Event("UNRELATED_EVENT");h:Event("ADDON_LOADED","Unrelated") end
        assert(#h.frames==count and h.counts.invalidations==invalidations and h.counts.writes==before)
        rxp.disabled=true;h.ns.SettingsAvailabilityChanged("RXPGuides")
        h:Build("Options","Guides and Tools")
        for _,row in ipairs(h.rows) do assert(row.text~="Skin navigation arrow") end
        local db=EUIAddonSkinsDB
        local reloaded=Setup(forever,old,db)
        reloaded:Add("Details");reloaded:Build("Options","Meters and Alerts")
        assert(reloaded:Row("Style Tiny Threat").getValue()==true and EUIAddonSkinsDB==db)
    end
end

-- Integrated SPF page: original providers, independent storage, defaults,
-- search prebuild, fallback routing and cached callbacks across other pages.
for _,forever in ipairs({false,true}) do
    local h=Setup(forever,false,nil)
    h:Build("Options","Shortest Path Forever",true)
    assert(EUIAddonSkinsDB==nil)
    for _,r in ipairs(h.rows) do assert(r.text~="Skin Compass" and r.text~="Skin Journey Tracker") end
    if forever then
        local nativeSPF={trackerOpacity=63,compassOpacity=82}
        local tracker=h:AddSPF("ShortestPathForeverTracker","shortestPathTracker",{enabled=true,opacity=0})
        local compass=h:AddSPF("ShortestPathForeverCompass","shortestPathCompass",{enabled=true,opacity=0})
        local utility=h:AddSPF("ShortestPathForeverUtilities","shortestPathUtilities",{opacity=100})
        h:Build("Options","Shortest Path Forever")
        assert(#h.rows==7 and EUIAddonSkinsDB==nil and h.counts.writes==0)
        local sliders={}
        for _,r in ipairs(h.rows) do if r.type=="slider" then sliders[#sliders+1]=r end end
        assert(#sliders==3 and sliders[1].getValue()==0 and sliders[2].getValue()==0 and sliders[3].getValue()==100,
            "SPF independent inherited opacity defaults changed")
        assert(h.ns.OpenAddonSettings("ShortestPathForeverCompass") and h.page=="Shortest Path Forever")
        local trackerSwitch=h:Row("Skin Journey Tracker")
        local compassSwitch=h:Row("Skin Compass")
        for _,v in ipairs({0,25,75,100}) do
            sliders[1].setValue(v)
            assert(tracker.settingsAppearance.get("opacity")==v and compass.settingsAppearance.get("opacity")==0
                and utility.settingsAppearance.get("opacity")==100)
        end
        compassSwitch.setValue(false)
        assert(sliders[2].disabled() and not sliders[1].disabled())
        local old=compass.settingsAppearance.get("opacity")
        sliders[2].setValue(44);assert(compass.settingsAppearance.get("opacity")==old)
        compassSwitch.setValue(true);sliders[2].setValue(25)
        sliders[3].setValue(75)
        h:Row("Open Journey Stops").onClick();assert(h.openCommand=="stops")
        h:Row("Open Farming").onClick();assert(h.openCommand=="farm")
        h.noOpen=true;assert(h:Row("Open Farming").disabled());h.noOpen=false
        assert(nativeSPF.trackerOpacity==63 and nativeSPF.compassOpacity==82)
        local db=EUIAddonSkinsDB
        assert(db.shortestPathTracker.opacity==100 and db.shortestPathCompass.opacity==25
            and db.shortestPathUtilities.opacity==75 and db.shortestPathCompass.enabled==true)
        local labels={}
        for _,r in ipairs(h.rows) do labels[r.text]=(labels[r.text]or 0)+1 end
        h:Build("Options","Shortest Path Forever",true)
        local indexed={}
        for _,r in ipairs(h.rows) do indexed[r.text]=(indexed[r.text]or 0)+1 end
        for label,count in pairs(labels) do assert(indexed[label]>=count,"SPF search omitted "..label) end
        assert(EUIAddonSkinsDB==db)
        h:Add("AllTheThings");h:Build("Options","Meters and Alerts")
        sliders[2].setValue(50)
        assert(db.shortestPathCompass.opacity==50 and h.ns.GetActiveSettingsModule("AllTheThings").settingsAppearance.get("opacity")==80)
        h.combat=true
        local writes=h.counts.writes
        sliders[1].setValue(5);assert(h.counts.writes==writes)
        h.combat=false;tracker.disabled=true
        h:Build("Options","Shortest Path Forever")
        for _,r in ipairs(h.rows) do assert(r.text~="Skin Journey Tracker") end
        local reloaded=Setup(true,false,db)
        reloaded:AddSPF("ShortestPathForeverTracker","shortestPathTracker",{enabled=true,opacity=0})
        reloaded:AddSPF("ShortestPathForeverCompass","shortestPathCompass",{enabled=true,opacity=0})
        reloaded:AddSPF("ShortestPathForeverUtilities","shortestPathUtilities",{opacity=100})
        reloaded:Build("Options","Shortest Path Forever")
        local n=0
        for _,r in ipairs(reloaded.rows) do
            if r.type=="slider" then n=n+1;assert(r.getValue()==({100,50,75})[n]) end
        end
        assert(EUIAddonSkinsDB==db)
    end
end
print("PASS: combined SPF native settings coverage, 0/0/100 defaults, isolated storage/setters, search, combat, disabled adapters and reload")

if os.getenv("PLUGIN_BENCH") then
    local samples={cold={},warm={},reads={},retained={}}
    for trial=1,5 do
        collectgarbage("collect")
        local start=os.clock()
        local h=Setup(true,false,{details={menus=true,meter=false,tiny=false}})
        for _,id in ipairs({"Details","RXPGuides","AllTheThings","RareScanner","KiwiFarm","Spy","DBM"}) do h:Add(id) end
        h:Build("Setup","Settings");h:Build("Options","Meters and Alerts")
        samples.cold[trial]=(os.clock()-start)*1000
        local frames,builds,writes=#h.frames,h.counts.builds,h.counts.writes
        collectgarbage("collect");local mem=collectgarbage("count")
        start=os.clock()
        for i=1,1000 do h.ns.OpenPluginSettings("Details") end
        samples.warm[trial]=(os.clock()-start)*1000
        collectgarbage("collect");samples.retained[trial]=collectgarbage("count")-mem
        start=os.clock()
        for i=1,1000 do h.ns.SettingsPreferenceChanged("Details","tiny") end
        samples.reads[trial]=(os.clock()-start)*1000
        assert(#h.frames==frames and h.counts.builds==builds and h.counts.writes==writes)
        h.active=nil
        local refreshes=h.counts.refreshes
        for i=1,1000 do h.ns.SettingsPreferenceChanged("Details","tiny") end
        assert(h.counts.refreshes==refreshes, "inactive plugin refreshed someone else's page")
    end
    for _,v in pairs(samples) do table.sort(v) end
    print(string.format("BENCH five-trial hosted medians: startup+first page %.3f ms; 1,000 cached opens %.3f ms; 1,000 visible value notifications %.3f ms; retained after opens %.3f KiB; zero extra objects/builds/writes on cached opens; zero foreign-page refreshes",
        samples.cold[3],samples.warm[3],samples.reads[3],samples.retained[3]))
end

local collection=Setup(true,false,nil)
collection:Build("Setup","Settings")
collection:Row("Enable AddonSkins").setValue(true)
assert(EUIAddonSkinsDB and EUIAddonSkinsDB.disabled==false,"explicit collection enable did not match /euiskins on")
collection:Row("Enable AddonSkins").setValue(false)
assert(EUIAddonSkinsDB.disabled==true)
local persisted=EUIAddonSkinsDB
local collectionReload=Setup(true,false,persisted)
collectionReload:Build("Setup","Settings")
assert(collectionReload:Row("Enable AddonSkins").getValue()==false and EUIAddonSkinsDB==persisted)
local late=Setup(true,false,nil,true)
assert(late.counts.registrations==0)
EllesmereUI=late.E;late.combat=true
late:Event("ADDON_LOADED","EllesmereUI")
assert(late.counts.registrations==0)
late.combat=false;late:Event("PLAYER_REGEN_ENABLED")
assert(late.counts.registrations==1)
late:Event("ADDON_LOADED","EllesmereUIOptions")
assert(late.counts.registrations==1)
local unavailable=Setup(false,false,nil,true)
assert(not unavailable.ns.OpenPluginSettings() and EUIAddonSkinsDB==nil)
print("PASS: native plugin registration, real/source-shaped search prebuild, Retail/Forever API shapes, provider ownership, shared setters, defaults, combat, reload and conditional controls")
for _,key in ipairs(keys) do _G[key]=saved[key][1] end
end
