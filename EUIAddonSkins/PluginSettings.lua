local ADDON, ns = ...
-- Public Plugin API only. No options-addon load, sidebar hooks or second DB.
local ID = "EUIAddonSkins"
local pages = {
    ["Meters and Alerts"] = {"Details", "AllTheThings", "RareScanner"},
    ["DBM"] = {"DBM"},
    ["Guides and Tools"] = {"RXPGuides", "KiwiFarm", "Spy"},
    ["Shortest Path Forever"] = {"ShortestPathForeverTracker", "ShortestPathForeverCompass", "ShortestPathForeverUtilities"},
}
local pageFor = {}
for page, ids in pairs(pages) do for _, id in ipairs(ids) do pageFor[id] = page end end
local registered, attempted, pending, pendingForce
local events = CreateFrame("Frame")

local function Combat()
    return InCombatLockdown and InCombatLockdown()
end
local function API()
    local E = _G.EllesmereUI
    if E and type(E.RegisterPlugin) == "function" and type(E.OpenPlugin) == "function"
        and type(E.GetPluginModuleKey) == "function" and type(E.IsSearchPrebuild) == "function"
        and type(E.InvalidateModulePageCache) == "function" and type(E.RefreshPage) == "function"
        and type(E.GetActiveModule) == "function" then return E end
end

function ns.PluginSettingsChanged(structural, force)
    if not registered then return end
    if Combat() then
        pending = true
        pendingForce = pendingForce or structural or force
        return
    end
    local E = API()
    if not E then return end
    local optionsKey = E.GetPluginModuleKey(ID, "Options")
    if structural then E:InvalidateModulePageCache(optionsKey) end
    local active = E:GetActiveModule()
    if active == optionsKey then E:RefreshPage(structural or force or false)
    elseif active == E.GetPluginModuleKey(ID, "Setup") then E:RefreshPage(false) end
end

local function Editable(id, option)
    return not Combat() and ns.GetActiveSettingsModule(id)
        and (not option.enabled or option.enabled()) and true or false
end

local function Config(id, option)
    local cfg = {
        type = option.kind == "choice" and "dropdown" or option.kind,
        text = option.label, tooltip = option.description,
        disabled = function() return not Editable(id, option) end,
        disabledTooltip = "Enable the target addon and its skin, outside combat. Some options depend on the selected appearance.",
    }
    if option.status then
        cfg.tooltip = (cfg.tooltip and cfg.tooltip .. "\n" or "") .. option.status()
    end
    if option.kind == "colorpicker" then
        cfg.getValue = option.get
        cfg.setValue = function(...)
            if Editable(id, option) then option.set(...) end
        end
    elseif option.kind == "action" then
        cfg.type, cfg.buttonText = "labeledButton", option.buttonLabel or "Reset"
        cfg.onClick = function()
            if Editable(id, option) then option.run() end
        end
    else
        cfg.getValue = option.get
        cfg.setValue = function(value)
            if not Editable(id, option) then return end
            if option.values then
                local allowed = false
                for _, item in ipairs(option.values) do
                    if item.value == value and (not item.available or item.available()) then allowed = true; break end
                end
                if not allowed then return end
            end
            option.set(value)
        end
        if option.kind == "slider" then
            cfg.min, cfg.max, cfg.step = option.min, option.max, option.step
            cfg.tooltip = (cfg.tooltip or "") .. " Range: " .. option.min .. "–" .. option.max .. (option.unit or "") .. "."
        elseif option.values then
            cfg.values, cfg.order = {}, {}
            for _, item in ipairs(option.values) do
                -- Keep an unsupported saved choice readable, but never offer it as a new choice.
                if not item.available or item.available() or option.get() == item.value then
                    cfg.values[item.value] = item.label
                    cfg.order[#cfg.order + 1] = item.value
                end
            end
            cfg.itemDisabled = function(value)
                for _, item in ipairs(option.values) do
                    if item.value == value then return item.available and not item.available() or false end
                end
                return true
            end
        end
    end
    return cfg
end

local function BuildOptions(page, parent, y)
    local W, count = _G.EllesmereUI.Widgets, 0
    local providers = ns.GetAddonSettingsProviders()
    for _, id in ipairs(pages[page] or {}) do
        local provider = providers[id]
        if provider and ns.GetActiveSettingsModule(id) then
            local _, h = W:SectionHeader(parent, provider.label, y); y = y - h
            local section
            for _, option in ipairs(provider.options) do
                if option.section and option.section ~= section then
                    section = option.section
                    _, h = W:SectionHeader(parent, section, y); y = y - h
                end
                _, h = W:DualRow(parent, y, Config(id, option)); y = y - h
            end
            if provider.reset then
                _, h = W:DualRow(parent, y, Config(id, provider.reset)); y = y - h
            end
            count = count + 1
        end
    end
    if page == "Shortest Path Forever" and count > 0 then
        local _, h = W:SectionHeader(parent, "Nearby Services", y,
            "Uses the approved EUI appearance with no additional appearance preferences. Its existing toggle stays under Blizzard Skins+ > Window Skins > Third-Party Addons. Journey Stops and Farming share Window Background Opacity above. Native SPF settings are independent.")
        y = y - h
    end
    if count == 0 then
        local _, h = W:SectionHeader(parent, "No active configurable addons on this page", y,
            "Enable the target addon and its Blizzard Skins+ skin. Load-on-demand addons appear after they load.")
        y = y - h
    end
    return math.abs(y)
end

local function BuildSetup(_, parent, y)
    local W = _G.EllesmereUI.Widgets
    local _, h = W:SectionHeader(parent, "Collection", y); y = y - h
    _, h = W:DualRow(parent, y, {
        type = "toggle", text = "Enable AddonSkins",
        tooltip = "Same collection switch as /euiskins on or off. Reload after changing. Individual skin toggles stay in Blizzard Skins+ > Window Skins > Third-Party Addons.",
        getValue = function() return not (EUIAddonSkinsDB and EUIAddonSkinsDB.disabled) end,
        disabled = Combat, disabledTooltip = "Leave combat before changing settings.",
        setValue = function(value)
            if Combat() then return end
            EUIAddonSkinsDB = EUIAddonSkinsDB or {}
            EUIAddonSkinsDB.disabled = not value
            ns.SettingsAvailabilityChanged()
        end,
    }); y = y - h
    _, h = W:SectionHeader(parent, "Individual skins: Blizzard Skins+ > Window Skins > Third-Party Addons", y,
        "Existing skin toggles and saved preferences are unchanged. Addon Options shows only active configurable integrations.")
    y = y - h
    _, h = W:DualRow(parent, y, {
        type = "labeledButton", text = "Compatibility settings", buttonText = "Open fallback",
        tooltip = "Original Blizzard settings canvas, for older EUI versions or troubleshooting.",
        disabled = Combat, onClick = function() if not Combat() then ns.OpenFallbackAddonSettings() end end,
    }); y = y - h
    _, h = W:DualRow(parent, y, {
        type = "labeledButton", text = "Loader diagnostics", buttonText = "Open diagnostics",
        tooltip = "Existing on-demand loader report. No profiling runs in the background.",
        disabled = Combat, onClick = function() if not Combat() then ns.ShowLoaderDiagnostics() end end,
    }); y = y - h
    return math.abs(y)
end

local function Register()
    if registered or attempted or Combat() then return end
    local E = API()
    if not E then return end
    attempted = true
    if E.IsPluginRegistered and E.IsPluginRegistered(ID) then return end -- never take over someone else's registration
    registered = E.RegisterPlugin(ID, {
        label = "AddonSkins",
        modules = {
            {key = "Setup", title = "Setup", pages = {"Settings"},
                description = "Collection controls and compatibility access. Individual skins remain under Blizzard Skins+.",
                buildPage = BuildSetup},
            {key = "Options", title = "Addon Options", pages = {"Meters and Alerts", "Guides and Tools", "DBM", "Shortest Path Forever"},
                description = "Existing addon-specific settings. Only active, enabled integrations are shown. Uses the same saved preferences as the original menus.",
                buildPage = BuildOptions,
                onPageCacheRestore = function() ns.PluginSettingsChanged(false) end},
        },
    }) == true
    if registered then events:UnregisterEvent("ADDON_LOADED") end
end

function ns.OpenPluginSettings(id)
    if Combat() or id and (not pageFor[id] or not ns.GetActiveSettingsModule(id)) then return false end
    Register()
    local E = registered and API()
    return E and E.OpenPlugin(ID, id and "Options" or "Setup", id and pageFor[id] or "Settings") or false
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, addon)
    if event == "ADDON_LOADED" and addon ~= ADDON and addon ~= "EllesmereUI" and addon ~= "EllesmereUIOptions" then return end
    Register()
    if event == "PLAYER_LOGIN" then
        events:UnregisterEvent("PLAYER_LOGIN")
        ns.PluginSettingsChanged(true)
    elseif event == "PLAYER_REGEN_ENABLED" and pending then
        local force = pendingForce
        pending, pendingForce = nil, nil
        ns.PluginSettingsChanged(force, force)
    end
end)
Register()
