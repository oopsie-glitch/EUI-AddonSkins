local _, ns = ...
local ID = "ShortestPathForeverTracker"
local NAME = "ShortestPathForeverObjectiveTracker"
local LINE = "ShortestPathForeverTrackerLineTemplate"

local function DefineSkin()
    ns.RegisterModule(ID, "Shortest Path Forever - Journey Tracker", function()
        local build = GetBuildInfo and select(4, GetBuildInfo())
        return not (issecretvalue and issecretvalue(build)) and type(build) == "number"
            and build >= 16000 and build < 20000 and type(_G.ShortestPathForever) == "table"
            and type(_G.ForeverCore) == "table" and type(_G.ForeverCore.TrackerHost) == "table"
            and type(_G.ForeverCore.TrackerHost.Attach) == "function"
            and type(_G.ForeverCore.TrackerHost.IsAttached) == "function"
    end, function(S, module)
        local host = _G.ForeverCore.TrackerHost
        local root, header, fill, accent, nativeArt, artAtlas
        local active, waiting = false, false
        local nativeFace, nativeFlags, appliedFace, appliedFlags
        local last = {}
        local events = CreateFrame("Frame")
        local Refresh
        local function Secret(value)
            return (canaccessvalue and not canaccessvalue(value)) or (issecretvalue and issecretvalue(value))
        end
        local function Allowed(f, kind)
            if Secret(f) or (type(f) ~= "table" and type(f) ~= "userdata")
                or type(f.GetObjectType) ~= "function" then return false end
            local forbidden = f.IsForbidden and f:IsForbidden()
            local protected = f.IsProtected and f:IsProtected()
            if Secret(forbidden) or Secret(protected) or forbidden or protected then return false end
            local objectType = f:GetObjectType()
            return not Secret(objectType) and objectType == kind
        end
        local function Font(face, flags)
            if Secret(face) or Secret(flags) then return end
            local text = header.Text
            local path, size, currentFlags = text:GetFont()
            if Secret(path) or Secret(size) or Secret(currentFlags) or not ns.IsValidFontHeight(size) then return end
            currentFlags = currentFlags or ""
            if not nativeFace or path ~= appliedFace or currentFlags ~= appliedFlags then
                nativeFace, nativeFlags = path, currentFlags
            end
            -- Native auto-scaling owns point size, even while our face is applied.
            local target, outline = face or nativeFace, face and (flags or "") or nativeFlags
            if target and (path ~= target or currentFlags ~= outline) then text:SetFont(target, size, outline) end
            appliedFace, appliedFlags = target, outline
        end
        local function Read(key)
            local db = EUIAddonSkinsDB and EUIAddonSkinsDB.shortestPathTracker
            local value
            if type(db) == "table" then value = db[key] end
            if key == "enabled" then return value ~= false end
            if Secret(value) or type(value) ~= "number" or value ~= value then return 0 end
            return math.max(0, math.min(100, value))
        end
        local function Owns()
            if root ~= _G[NAME] or not Allowed(root, "Frame") or root.lineTemplate ~= LINE
                or not Allowed(header, "Frame") or root.Header ~= header or header:GetParent() ~= root
                or not Allowed(header.Text, "FontString") or header.Text:GetParent() ~= header
                or not Allowed(root.scrollFrame, "Frame") or root.scrollFrame:GetParent() ~= root
                or host ~= _G.ForeverCore.TrackerHost then return false end
            local attached = host.IsAttached(root)
            return not Secret(attached) and attached == true
        end
        local function Restore()
            if not active or not Allowed(root, "Frame") then return end
            if fill then fill:Hide(); accent:Hide() end
            if Owns() then
                Font()
                if nativeArt and nativeArt:GetParent() == header then
                    nativeArt:SetAtlas(artAtlas)
                end
            end
            active, last = false, {}
        end
        Refresh = function()
            if InCombatLockdown and InCombatLockdown() then
                waiting = true; events:RegisterEvent("PLAYER_REGEN_ENABLED"); return
            end
            if not (root and Owns()) then Restore(); return end
            if not ns.IsEnabled(module) or not Read("enabled") then Restore(); return end
            if not fill then
                -- Native layout measures wrapped rows and caps the visible viewport. Extend only our fill.
                fill = root:CreateTexture(nil, "BACKGROUND", nil, -8)
                fill:SetPoint("TOPLEFT", header, "TOPLEFT", 0, 0)
                fill:SetPoint("TOPRIGHT", header, "TOPRIGHT", 0, 0)
                fill:SetPoint("BOTTOM", root.scrollFrame, "BOTTOM", 0, -11)
                accent = header:CreateTexture(nil, "OVERLAY")
                accent:SetPoint("TOPLEFT", header, "TOPLEFT", 0, 0)
                accent:SetPoint("TOPRIGHT", header, "TOPRIGHT", 0, 0)
                accent:SetHeight(1)
            end
            if not active then
                -- Only this section's static header art; leave Shine/Glow/Spinner and their animations native.
                local art = header.Background
                if Allowed(art, "Texture") and art:GetParent() == header then
                    local atlas = art.GetAtlas and art:GetAtlas()
                    if not Secret(atlas) and atlas == "UI-QuestTracker-Secondary-Objective-Header" then
                        nativeArt, artAtlas = art, atlas
                        art:SetTexture(nil)
                    end
                end
            end
            local r,g,b = S.GetPanelColor()
            local a = Read("opacity") / 100
            if last.r ~= r or last.g ~= g or last.b ~= b or last.a ~= a then
                fill:SetColorTexture(r,g,b,a)
                last.r,last.g,last.b,last.a = r,g,b,a
            end
            local ar,ag,ab = S.GetAccentColor()
            if last.ar ~= ar or last.ag ~= ag or last.ab ~= ab then
                accent:SetColorTexture(ar,ag,ab,1)
                last.ar,last.ag,last.ab = ar,ag,ab
            end
            local face, flags = S.GetFont()
            Font(face, flags)
            if not active then fill:Show(); accent:Show() end
            active = true
        end
        local function Discover(candidate)
            if candidate ~= _G[NAME] or not Allowed(candidate, "Frame") or candidate.lineTemplate ~= LINE then return end
            root, header = candidate, candidate.Header
            Refresh()
        end
        -- Public attachment completes SetContainer/CreateTrackerScroll, after SPF's initializer and spinner.
        -- Filter before touching any shared/foreign section. No hooks on UpdateText, lines or travel ticks.
        hooksecurefunc(host, "Attach", function(candidate)
            if candidate == _G[NAME] then Discover(candidate) end
        end)
        events:SetScript("OnEvent", function(_, event)
            if event == "PLAYER_REGEN_ENABLED" then
                events:UnregisterEvent(event)
                if waiting then waiting = false; if root then Refresh() else Discover(_G[NAME]) end end
            end
        end)
        module.refresh = function() if root then Refresh() else Discover(_G[NAME]) end end
        module.settingsAppearance = {get=Read, set=function(key, value)
            if key ~= "enabled" and key ~= "opacity" then return end
            if key == "enabled" then value = value == true
            else
                if Secret(value) or type(value) ~= "number" or value ~= value then return end
                value = math.max(0, math.min(100, math.floor(value + 0.5)))
            end
            if Read(key) == value then return end
            EUIAddonSkinsDB = EUIAddonSkinsDB or {}
            EUIAddonSkinsDB.shortestPathTracker = EUIAddonSkinsDB.shortestPathTracker or {}
            EUIAddonSkinsDB.shortestPathTracker[key] = value
            module.refresh()
            if ns.SettingsPreferenceChanged then ns.SettingsPreferenceChanged(ID, key) end
        end}
        if S.OnLooksChanged then S.OnLooksChanged(module.refresh) end
        Discover(_G[NAME])
    end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition(ID, DefineSkin) else DefineSkin() end
