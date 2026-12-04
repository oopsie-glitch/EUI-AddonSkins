local _, ns = ...
local ID, NAME = "ShortestPathForeverCompass", "ShortestPathForeverCompass"

local function DefineSkin()
    ns.RegisterModule(ID, "Shortest Path Forever - Compass", function()
        local build = GetBuildInfo and select(4, GetBuildInfo())
        return not (issecretvalue and issecretvalue(build)) and type(build) == "number"
            and build >= 16000 and build < 20000
    end, function(S, module)
        local root, fill, line, texts
        local active, pending, subscribed = false, false, false
        local handles, unsubscribe = {}, nil
        local last = {}
        local events = CreateFrame("Frame")
        local Discover, Queue
        local function Secret(value)
            return (canaccessvalue and not canaccessvalue(value)) or (issecretvalue and issecretvalue(value))
        end
        local function Number(value)
            return not Secret(value) and type(value) == "number" and value == value and math.abs(value) < math.huge
        end
        local function Allowed(object, kind, parent)
            if Secret(object) or (type(object) ~= "table" and type(object) ~= "userdata")
                or type(object.GetObjectType) ~= "function" then return false end
            local forbidden = object.IsForbidden and object:IsForbidden()
            local protected = object.IsProtected and object:IsProtected()
            if Secret(forbidden) or Secret(protected) or forbidden or protected then return false end
            local objectType, owner = object:GetObjectType(), object:GetParent()
            return not Secret(objectType) and not Secret(owner) and objectType == kind and owner == parent
        end
        local function Read(key)
            local db = EUIAddonSkinsDB and EUIAddonSkinsDB.shortestPathCompass
            local value
            if type(db) == "table" then value = db[key] end
            if key == "enabled" then return value ~= false end
            if not Number(value) then return 0 end
            return math.max(0, math.min(100, value))
        end
        local function Enabled() return ns.IsEnabled(module) and Read("enabled") end
        local function Compatible(candidate)
            if candidate ~= _G[NAME] or not Allowed(candidate, "Frame", UIParent)
                or type(candidate.ticks) ~= "table" or #candidate.ticks ~= 24
                or type(candidate.GetScript) ~= "function"
                or type(candidate:GetScript("OnShow")) ~= "function"
                or type(candidate:GetScript("OnHide")) ~= "function"
                or type(candidate:GetScript("OnEvent")) ~= "function"
                or not Allowed(candidate.Backdrop, "Texture", candidate)
                or not Allowed(candidate.Center, "Texture", candidate) then return false end
            -- All of these fields precede the final scripts in SPF's synchronous constructor.
            -- A named root on its own is not a completed-build signal.
            for index = 1, 24 do
                local tick = candidate.ticks[index]
                if not Allowed(tick, "Texture", candidate) or Secret(tick.major)
                    or tick.major ~= ((index - 1) % 6 == 0) then return false end
                if tick.major and not Allowed(tick.label, "FontString", candidate) then return false end
            end
            for _, name in ipairs({"Goal", "Stop", "Next", "Bend"}) do
                if not Allowed(candidate[name], "Texture", candidate) then return false end
            end
            return true
        end
        local function StopDiscovery()
            for _, handle in ipairs(handles) do handle:Unregister() end
            wipe(handles)
            if unsubscribe then unsubscribe(); unsubscribe = nil end
            subscribed = false
            events:UnregisterEvent("PLAYER_ENTERING_WORLD")
        end
        local function Close(a,b)
            return Number(a) and Number(b) and math.abs(a-b) < 0.00001
        end
        local function SameColor(t,r,g,b,a)
            return Close(t[1],r) and Close(t[2],g) and Close(t[3],b) and Close(t[4],a)
        end
        local function Restore()
            if fill then fill:Hide(); line:Hide() end
            if active and root == _G[NAME] and Allowed(root,"Frame",UIParent) then
                for _, state in ipairs(texts or {}) do
                    local text = state.text
                    if Allowed(text,"FontString",root) then
                        local face,size,flags = text:GetFont()
                        if not Secret(face) and not Secret(flags) and ns.IsValidFontHeight(size)
                            and face == state.appliedFace and (flags or "") == state.appliedFlags then
                            if face ~= state.face or (flags or "") ~= state.flags then text:SetFont(state.face,size,state.flags) end
                        end
                        if state.appliedColor then
                            local r,g,b,a = text:GetTextColor()
                            if SameColor(state.appliedColor,r,g,b,a) then text:SetTextColor(unpack(state.color)) end
                        end
                    end
                end
            end
            active, last = false, {}
        end
        local function AddText(text, accent)
            if not Allowed(text,"FontString",root) then return end -- optional text degrades independently
            local face,size,flags = text:GetFont()
            local r,g,b,a = text:GetTextColor()
            if Secret(face) or Secret(flags) or type(face) ~= "string" or not ns.IsValidFontHeight(size)
                or not (Number(r) and Number(g) and Number(b) and Number(a)) then return end
            texts[#texts+1] = {text=text,face=face,flags=flags or "",color={r,g,b,a},accent=accent}
        end
        local function Apply()
            if not Enabled() then StopDiscovery() end
            if InCombatLockdown and InCombatLockdown() then
                events:RegisterEvent("PLAYER_REGEN_ENABLED"); return
            end
            if not Enabled() or not root or not Compatible(root) then Restore(); return end
            if not active then
                texts = {}
                for index=1,24 do
                    local tick=root.ticks[index]
                    if tick.major then AddText(tick.label,true) end
                end
                AddText(root.Distance,false); AddText(root.Time,false)
            end
            if not fill then
                local width, tickHeight = root:GetWidth(), root.ticks[1]:GetHeight()
                local labelHeight = 0
                for _, state in ipairs(texts) do
                    if state.accent then
                        local _, size = state.text:GetFont()
                        if Number(size) and size > labelHeight then labelHeight = size end
                    end
                end
                if not Number(width) or width <= 0 or not Number(tickHeight) or tickHeight <= 0 or labelHeight <= 0 then return end
                -- Render spaces 24 ticks around 2pi over a pi-wide ribbon: one pitch is width/12.
                -- Trim a pitch at either end; the inner span stays inside the outer visible ticks while turning.
                local inset = width * 2 / #root.ticks
                fill = root:CreateTexture(nil,"BACKGROUND",nil,-2)
                fill:SetPoint("TOPLEFT",root,"TOPLEFT",inset,-2)
                fill:SetPoint("TOPRIGHT",root,"TOPRIGHT",-inset,-2)
                -- Native ticks start at -6, major letters sit 4 below them; retain 2 units of lower air.
                -- Frame only the heading ribbon, not the independently moving markers/readouts below it.
                fill:SetHeight(10 + tickHeight + labelHeight)
                line = root:CreateTexture(nil,"OVERLAY")
                line:SetPoint("TOPLEFT",fill,"TOPLEFT",0,0)
                line:SetPoint("TOPRIGHT",fill,"TOPRIGHT",0,0)
                line:SetHeight(1)
            end
            local r,g,b = S.GetPanelColor()
            local opacity = Read("opacity") / 100
            if last.r ~= r or last.g ~= g or last.b ~= b or last.opacity ~= opacity then
                fill:SetColorTexture(r,g,b,opacity)
                last.r,last.g,last.b,last.opacity = r,g,b,opacity
            end
            local ar,ag,ab = S.GetAccentColor()
            if Number(ar) and Number(ag) and Number(ab) and (last.ar ~= ar or last.ag ~= ag or last.ab ~= ab) then
                line:SetColorTexture(ar,ag,ab,1)
                last.ar,last.ag,last.ab = ar,ag,ab
            end
            local target, outline = S.GetFont()
            if not Secret(target) and not Secret(outline) and type(target) == "string" then
                for _, state in ipairs(texts) do
                    local text=state.text
                    if Allowed(text,"FontString",root) then
                        local face,size,flags=text:GetFont()
                        if not Secret(face) and not Secret(flags) and ns.IsValidFontHeight(size) then
                            if face ~= target or (flags or "") ~= (outline or "") then text:SetFont(target,size,outline or "") end
                            state.appliedFace,state.appliedFlags=target,outline or ""
                        end
                        if state.accent and Number(ar) and Number(ag) and Number(ab) then
                            local cr,cg,cb,ca=text:GetTextColor()
                            if not SameColor({ar,ag,ab,state.color[4]},cr,cg,cb,ca) then text:SetTextColor(ar,ag,ab,state.color[4]) end
                            state.appliedColor=state.appliedColor or {}
                            state.appliedColor[1],state.appliedColor[2],state.appliedColor[3],state.appliedColor[4]=ar,ag,ab,state.color[4]
                        end
                    end
                end
            end
            if not active then fill:Show(); line:Show() end
            active=true
        end
        local function Arm()
            if not Enabled() then return end
            if #handles == 0 and Settings and type(Settings.SetOnValueChangedCallback) == "function" then
                -- Only SPF settings whose native callbacks can construct/show its compass.
                for _, key in ipairs({"compass","compassWithoutJourney","compassMove","compassScale","compassTime"}) do
                    handles[#handles+1] = Settings.SetOnValueChangedCallback("ShortestPathForever_"..key,Queue,module)
                end
            end
            local api = _G.ShortestPathForever and _G.ShortestPathForever.API
            -- SPF's settings are registered by ns.Init after its saved variables and modules are ready.
            local setting = Settings and type(Settings.GetSetting) == "function"
                and Settings.GetSetting("ShortestPathForever_compass")
            local shown = setting and type(setting.GetValue) == "function" and setting:GetValue()
            local watchJourney = not Secret(shown) and shown == true
            if not watchJourney and unsubscribe then
                unsubscribe(); unsubscribe, subscribed = nil, false
            end
            if watchJourney and not subscribed and type(api) == "table" and type(api.Subscribe) == "function" then
                unsubscribe = api.Subscribe(Queue)
                subscribed = true
            end
        end
        Discover = function()
            if not Enabled() then StopDiscovery(); Apply(); return end
            if root then Apply(); return end
            local candidate=_G[NAME]
            if Compatible(candidate) then
                root=candidate
                StopDiscovery() -- no journey/settings listener survives successful discovery, even in combat
                Apply()
            else Arm() end
        end
        Queue = function()
            if pending or not Enabled() then return end
            pending=true
            -- One completion-boundary callback per real notification burst; never retries itself.
            C_Timer.After(0,function()
                pending=false
                Discover()
            end)
        end
        events:SetScript("OnEvent",function(_,event)
            events:UnregisterEvent(event)
            if event == "PLAYER_ENTERING_WORLD" then Queue() else Discover() end
        end)
        events:RegisterEvent("PLAYER_ENTERING_WORLD") -- one startup boundary, not a discovery loop
        module.refresh=Discover
        module.settingsAppearance={get=Read,set=function(key,value)
            if key ~= "enabled" and key ~= "opacity" then return end
            if key == "enabled" then value=value == true
            else
                if not Number(value) then return end
                value=math.max(0,math.min(100,math.floor(value+0.5)))
            end
            if Read(key) == value then return end
            EUIAddonSkinsDB=EUIAddonSkinsDB or {}
            EUIAddonSkinsDB.shortestPathCompass=EUIAddonSkinsDB.shortestPathCompass or {}
            EUIAddonSkinsDB.shortestPathCompass[key]=value
            Discover()
            if ns.SettingsPreferenceChanged then ns.SettingsPreferenceChanged(ID,key) end
        end}
        if S.OnLooksChanged then S.OnLooksChanged(function()
            -- Themes repaint a known compass only; they are not recurring discovery signals.
            if root then Apply() elseif not Enabled() then StopDiscovery() end
        end) end
        local loader=_G.ForeverCoreLoader
        if loader and type(loader.OnReady) == "function" then
            loader.OnReady(Queue) -- latest embedded-Core boot may complete after ADDON_LOADED
        end
        Queue()
    end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition(ID,DefineSkin) else DefineSkin() end
