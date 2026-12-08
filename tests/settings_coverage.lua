-- Exhaustive bridge test using the real, already activated skin adapter.
-- Called from the seven existing addon fixtures; no substitute setters/defaults.
local function Run(id, original, module, flush, mode)
    if not mode then
        local e=EllesmereUI or {}
        local previous,flag=EllesmereUI,e.IS_FOREVER
        EllesmereUI=e
        for _,client in ipairs({false,true}) do
            e.IS_FOREVER=client
            Run(id,original,module,flush,client and "Forever" or "Retail")
        end
        e.IS_FOREVER=flag;EllesmereUI=previous
        return
    end
    flush = flush or function() end
    local expected = {
        Details={"menus","meter","tiny"},
        RXPGuides={"style","opacity","arrow","reset"},
        AllTheThings={"opacity"}, RareScanner={"opacity"},
        KiwiFarm={"backgroundStyle","useEUIFont","opacitySource","backgroundOpacity","menuOpacity","accent","reset"},
        Spy={"style","opacity","reset"},
        DBM={"smallEnabled","smallLayout","smallColour","smallOpacity","smallBorder",
            "hugeEnabled","hugeLayout","hugeColour","hugeOpacity","hugeBorder","hugeGlyphs",
            "hugeIconScale","hugeIconAccent","hugeIconColour","rangeOpacity","radarOpacity","infoOpacity","preview","reset"},
    }
    local keys={"EllesmereUI","CreateFrame","C_AddOns","GetAddOnInfo","IsAddOnLoaded","SlashCmdList","EUIAddonSkinsDB"}
    local prior={}
    for _, key in ipairs(keys) do prior[key]={_G[key]} end
    local function Copy(t,seen)
        if type(t)~="table" then return t end
        seen=seen or {};if seen[t] then return seen[t] end
        local c={};seen[t]=c
        for k,v in pairs(t) do c[Copy(k,seen)]=Copy(v,seen) end
        return c
    end
    local function Equal(a,b)
        if type(a)~=type(b) then return false end
        if type(a)~="table" then return a==b end
        for k,v in pairs(a) do if not Equal(v,b[k]) then return false end end
        for k in pairs(b) do if a[k]==nil then return false end end
        return true
    end
    local originalCreate=CreateFrame
    local E=Copy(EllesmereUI or {})
    local spec, rows
    E.RegisterPlugin=function(_, definition) spec=definition;return true end
    E.IsPluginRegistered=function() return false end
    E.OpenPlugin=function() return true end
    E.GetPluginModuleKey=function(_,key) return "plugin:EUIAddonSkins:"..key end
    E.GetActiveModule=function() end
    E.IsSearchPrebuild=function() return false end
    E.InvalidateModulePageCache=function() end
    E.RefreshPage=function() end
    E.Widgets={
        SectionHeader=function() return {},40 end,
        DualRow=function(_,parent,y,cfg) rows[#rows+1]=cfg;return {},50 end,
    }
    EllesmereUI=E;SlashCmdList=SlashCmdList or {}
    C_AddOns={GetAddOnInfo=function(target) return target end,IsAddOnLoaded=function() return true end}
    GetAddOnInfo,IsAddOnLoaded=nil,nil
    CreateFrame=function() return {RegisterEvent=function() end,UnregisterEvent=function() end,SetScript=function() end} end
    local front={modules={{id=id,active=true,settingsAppearance=module.settingsAppearance}},
        skinCatalogByID={[id]={targets={id}}},
        IsEnabled=function() return true end,TargetEnabled=function() return true end,
        DetailsSettingsChanged=original.DetailsSettingsChanged,RXPSettingsChanged=original.RXPSettingsChanged}
    assert(loadfile("EUIAddonSkins/DetailsSettings.lua"))("EUIAddonSkins",front)
    assert(loadfile("EUIAddonSkins/SettingsUI.lua"))("EUIAddonSkins",front)
    assert(loadfile("EUIAddonSkins/PluginSettings.lua"))("EUIAddonSkins",front)
    CreateFrame=originalCreate
    local provider=assert(front.GetAddonSettingsProviders()[id])
    local options={}
    for _,option in ipairs(provider.options) do options[#options+1]=option end
    if provider.reset then options[#options+1]=provider.reset end
    assert(#expected[id]==#options,id..": missing or unexpected setting")
    for n,key in ipairs(expected[id]) do assert(options[n].key==key,id..": missing/misordered "..key) end
    local adapter=module.settingsAppearance
    local function Read(option)
        if id=="Details" then return (original.ReadDetailsSetting or front.ReadDetailsSetting)(option.key) end
        if id=="RXPGuides" and option.key=="arrow" then return (original.ReadRXPSetting or front.ReadRXPSetting)(option.key) end
        return adapter.get(option.key)
    end
    local function Write(option,value)
        if id=="Details" then return (original.SetDetailsSetting or front.SetDetailsSetting)(option.key,value) end
        if id=="RXPGuides" and option.key=="arrow" then return (original.SetRXPSetting or front.SetRXPSetting)(option.key,value) end
        return adapter.set(option.key,value)
    end
    local page=id=="DBM" and "DBM" or
        (id=="Details" or id=="AllTheThings" or id=="RareScanner") and "Meters and Alerts" or "Guides and Tools"
    local function Build()
        rows={}
        spec.modules[2].buildPage(page,{},-10)
        assert(#rows==#options,id..": incomplete native page")
    end
    Build()
    -- Compare every option against the original provider, including selecting
    -- an inherited default explicitly (which may intentionally save an override).
    local compared=0
    for i,option in ipairs(options) do
        if id=="DBM" then
            module.settingsAppearance.set("smallEnabled",true)
            module.settingsAppearance.set("hugeEnabled",true)
            module.settingsAppearance.set("hugeGlyphs",true)
            module.settingsAppearance.set("hugeIconAccent",false)
        elseif id=="KiwiFarm" and option.key=="backgroundOpacity" then
            module.settingsAppearance.set("opacitySource","custom")
        end
        flush();Build()
        local row=rows[i]
        if option.kind=="action" then
            -- Preview can be unavailable in a supported DBM build.
            if not row.disabled() then
                local seed=Copy(EUIAddonSkinsDB)
                if option.key=="preview" then adapter.preview() else adapter.reset() end
                flush();local wanted=Copy(EUIAddonSkinsDB)
                EUIAddonSkinsDB=Copy(seed);row.onClick();flush()
                assert(Equal(EUIAddonSkinsDB,wanted),id..": action differs "..option.key)
            else assert(option.key=="preview",id..": unexpected disabled action") end
        elseif option.kind=="colorpicker" then
            local seed=Copy(EUIAddonSkinsDB)
            adapter.setIconColour(0.23,0.41,0.67);flush();local wanted=Copy(EUIAddonSkinsDB)
            EUIAddonSkinsDB=Copy(seed);row.setValue(0.23,0.41,0.67);flush()
            assert(Equal(EUIAddonSkinsDB,wanted),id..": custom colour differs")
        else
            local values={Read(option)}
            if option.kind=="toggle" then values[#values+1]=not values[1]
            elseif option.kind=="slider" then values[#values+1]=option.min;values[#values+1]=option.max
            elseif option.values then
                for _,item in ipairs(option.values) do
                    if not item.available or item.available() then values[#values+1]=item.value end
                end
            end
            for _,value in ipairs(values) do
                local supported=true
                for _,item in ipairs(option.values or {}) do
                    if item.value==value and item.available and not item.available() then supported=false end
                end
                if supported then
                    local seed,previous=Copy(EUIAddonSkinsDB),Read(option)
                    Write(option,value);flush()
                    local wanted,read=Copy(EUIAddonSkinsDB),Read(option)
                    -- Restore through the real setter before rewinding persistence:
                    -- Details owns live backup/restore state outside SavedVariables.
                    Write(option,previous);flush()
                    EUIAddonSkinsDB=Copy(seed)
                    if module.refresh then module.refresh();flush() end
                    row.setValue(value);flush()
                    assert(Equal(EUIAddonSkinsDB,wanted),id..": native write differs from original provider: "..option.key.."="..tostring(value))
                    assert(row.getValue()==read,id..": getter differs "..option.key)
                    local saved=Copy(EUIAddonSkinsDB)
                    Build()
                    assert(Equal(saved,EUIAddonSkinsDB),id..": page reopening changed settings")
                    -- Re-execute settings modules with the same saved profile.
                    local reloaded={}
                    for key,v in pairs(front) do reloaded[key]=v end
                    reloaded.PluginSettingsChanged=nil
                    assert(loadfile("EUIAddonSkins/SettingsUI.lua"))("EUIAddonSkins",reloaded)
                    assert(Equal(saved,EUIAddonSkinsDB),id..": reload changed settings")
                    assert(reloaded.GetAddonSettingsProviders()[id].options[i].get()==read,id..": reload lost "..option.key)
                end
            end
        end
        compared=compared+1
    end
    -- Verify the original dependency rules, not just eventual write-through.
    local function ByKey(key)
        for i,option in ipairs(options) do if option.key==key then return rows[i] end end
        error(key)
    end
    if id=="KiwiFarm" then
        adapter.set("opacitySource","native");flush();Build()
        assert(ByKey("backgroundOpacity").disabled() and not ByKey("menuOpacity").disabled())
        adapter.set("opacitySource","custom");flush();assert(not ByKey("backgroundOpacity").disabled())
    elseif id=="DBM" then
        adapter.set("hugeEnabled",true);adapter.set("smallEnabled",false);flush();Build()
        for _,key in ipairs({"smallLayout","smallColour","smallOpacity","smallBorder"}) do assert(ByKey(key).disabled(),key) end
        assert(not ByKey("smallEnabled").disabled() and not ByKey("hugeLayout").disabled())
        adapter.set("smallEnabled",true);adapter.set("hugeGlyphs",false);flush()
        assert(ByKey("hugeIconAccent").disabled() and ByKey("hugeIconColour").disabled() and not ByKey("hugeIconScale").disabled())
        adapter.set("hugeGlyphs",true);adapter.set("hugeIconAccent",true);flush()
        assert(ByKey("hugeIconColour").disabled())
        adapter.set("hugeIconAccent",false);flush();assert(not ByKey("hugeIconColour").disabled())
    end
    -- Search metadata and cached page controls must expose every option.
    Build()
    for i, option in ipairs(options) do
        assert(rows[i].text==option.label,id..": missing search label")
        if option.kind~="action" then assert(rows[i].getValue, id..": missing native getter") end
    end
    for _,key in ipairs(keys) do _G[key]=prior[key][1] end
    if module.refresh then module.refresh();flush() end
    print(("PASS: exhaustive %s %s native coverage: %d controls match actual original setters, saved values, defaults, reset and reload"):format(mode,id,compared))
end
return Run
