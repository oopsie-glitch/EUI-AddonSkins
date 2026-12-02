local _, ns = ...

local function DefineSkin()
    ns.RegisterModule("ShortestPathForever", "Shortest Path Forever - Nearby Services", function()
        local build = GetBuildInfo and select(4, GetBuildInfo())
        return not (issecretvalue and issecretvalue(build)) and type(build) == "number"
            and build >= 16000 and build < 20000 and type(_G.ShortestPathForever) == "table"
            and type(_G.ShortestPathForever.API) == "table"
    end, function(S, module)
        -- Source fixtures are pinned; runtime compatibility follows this owned UI contract.
        local textures, fonts = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})
        local hiddenArt, helperArt = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})
        local root, content, list, background
        local generation, dirty, lastCount, applying, restored = 1, true, -1, false, false
        local pending, queued = false, false
        local events = CreateFrame("Frame")
        local Discover, Apply, Restore
        local warned
        local function Notice()
            if not warned and DEFAULT_CHAT_FRAME then
                warned=true
                DEFAULT_CHAT_FRAME:AddMessage("EUI AddonSkins: unrecognized/protected Nearby Services components kept native; compatible components remain styled.")
            end
        end
        local function Secret(value)
            if canaccessvalue and not canaccessvalue(value) then return true end
            return issecretvalue and issecretvalue(value)
        end
        local function Allowed(f)
            if Secret(f) or (type(f) ~= "table" and type(f) ~= "userdata")
                or type(f.GetObjectType) ~= "function" then return false end
            local forbidden = f.IsForbidden and f:IsForbidden()
            if Secret(forbidden) or forbidden then return false end
            local protected = f.IsProtected and f:IsProtected()
            if Secret(protected) or protected then return false end
            return true
        end
        local function Owned(f)
            for _ = 1, 10 do
                if f == root then return true end
                if not Allowed(f) or not f.GetParent then return false end
                f = f:GetParent()
            end
            return false
        end
        local function Visible()
            if not root then return false end
            local shown = root.IsVisible and root:IsVisible()
            return not Secret(shown) and shown == true
        end
        local function Defer()
            pending = true
            events:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
        local function Combat()
            if InCombatLockdown and InCombatLockdown() then Defer(); return true end
        end
        local function Kind(f, name)
            return Allowed(f) and f:GetObjectType() == name
        end
        local function Coords(t)
            if not t.GetTexCoord then return end
            local values = {t:GetTexCoord()}
            for _, value in ipairs(values) do if Secret(value) then return end end
            return values
        end
        local function PaintTexture(t, role, reset)
            if not Allowed(root) or not Kind(t, "Texture") or not Owned(t) then return end
            local state = textures[t]
            if not state then
                local atlas = t.GetAtlas and t:GetAtlas()
                local path = t.GetTexture and t:GetTexture()
                if Secret(atlas) or Secret(path) then return end
                local r,g,b,a = t:GetVertexColor()
                if Secret(r) or Secret(g) or Secret(b) or Secret(a) then return end
                state = {atlas = atlas, path = path, vertex = {r,g,b,a}, role = role}
                textures[t] = state
            end
            if state.generation == generation and not reset then return end
            local coords = Coords(t)
            if not coords then return end
            local r,g,b,a = S.GetPanelColor()
            local ar,ag,ab = S.GetAccentColor()
            if role == "checkboxNormal" or role == "checkboxPushed" or role == "checkboxHover"
                or role == "checkboxChecked" or role == "checkboxDisabledChecked" then
                -- Retain UICheckButtonArtTemplate's padded square/checkmark masks.
                -- Flattening them erases the unchecked outline and exposes a full hover quad.
                if role == "checkboxNormal" then
                    r,g,b,a = r + (1-r)*0.5, g + (1-g)*0.5, b + (1-b)*0.5, 1
                else
                    r,g,b,a = ar,ag,ab,role == "checkboxHover" and 0.5
                        or role == "checkboxDisabledChecked" and 0.45 or 1
                end
                if state.r ~= r or state.g ~= g or state.b ~= b or state.a ~= a then
                    t:SetVertexColor(r,g,b,a)
                    state.r,state.g,state.b,state.a = r,g,b,a
                end
                state.generation = generation
                return
            end
            if role == "hover" then r,g,b,a = ar,ag,ab,0.12
            elseif role == "thumb" then r,g,b,a = ar,ag,ab,0.65
            elseif role == "divider" then a = a * 0.35
            elseif role == "row" then a = a * 0.4 end
            if reset or state.r ~= r or state.g ~= g or state.b ~= b or state.a ~= a then
                t:SetColorTexture(r,g,b,a)
                t:SetTexCoord(unpack(coords))
                t:SetVertexColor(1,1,1,1)
                state.r,state.g,state.b,state.a = r,g,b,a
            end
            state.generation = generation
        end
        local function Font(f, accent)
            if not Allowed(root) or not (Kind(f, "FontString") or Kind(f, "EditBox")) or not Owned(f) or not f.GetFont then return end
            local face,size,flags = f:GetFont()
            if Secret(face) or Secret(size) or Secret(flags) or not ns.IsValidFontHeight(size) then return end
            local state = fonts[f]
            if not state then
                local r,g,b,a = f:GetTextColor()
                if Secret(r) or Secret(g) or Secret(b) or Secret(a) then return end
                state = {face = face, size = size, flags = flags or "", color = {r,g,b,a}, accent = accent}
                fonts[f] = state
            end
            if state.generation == generation then return end
            local target, targetFlags = S.GetFont()
            if target and (face ~= target or (flags or "") ~= (targetFlags or "")) then
                f:SetFont(target, size, targetFlags or "")
            end
            if state.accent then
                local r,g,b = S.GetAccentColor()
                if state.accent == "searchPlaceholder" then r,g,b = 0.55,0.55,0.55 end
                if state.r ~= r or state.g ~= g or state.b ~= b then
                    f:SetTextColor(r,g,b); state.r,state.g,state.b = r,g,b
                end
            end
            state.generation = generation
        end
        local function Regions(f, callback)
            for _, r in ipairs({f:GetRegions()}) do callback(r) end
        end
        -- Public Quest Log helpers, restricted to completed SPF-owned instances.
        local function Alpha(region, value)
            if Secret(value) or not Allowed(region) or not Owned(region) or not region.GetAlpha then return end
            local current = region:GetAlpha()
            if not Secret(current) and current ~= value then region:SetAlpha(value) end
        end
        local function RememberArt(host, before, known)
            if not Allowed(host) or not Owned(host) then return false end
            for _, region in ipairs({host:GetRegions()}) do
                if not Allowed(region) then return false end
                if Kind(region, "Texture") then
                    if not region.GetAlpha or not known(region) then return false end
                    local alpha = region:GetAlpha()
                    if Secret(alpha) then return false end
                    before[region] = alpha
                end
            end
            return true
        end
        local function Extra(region)
            if not Allowed(region) or not Owned(region) or not region.GetAlpha then return end
            local alpha = region:GetAlpha()
            if not Secret(alpha) then helperArt[region] = alpha; return true end
        end
        local function SearchChrome(search)
            if type(S.EditBox) ~= "function" then return end
            local expected, before, children = {}, {}, {}
            local atlases = {Left = "common-search-border-left", Middle = "common-search-border-middle",
                Right = "common-search-border-right", searchIcon = "common-search-magnifyingglass"}
            for key, name in pairs(atlases) do
                local region = search[key]
                if not Kind(region, "Texture") or region:GetParent() ~= search then return end
                local atlas = region.GetAtlas and region:GetAtlas()
                if Secret(atlas) or type(atlas) ~= "string" or atlas:lower() ~= name then return end
                expected[region] = true
            end
            -- Live EditBoxes also expose an unkeyed, atlas-less native texture.
            -- Snapshot all direct regions because the public helper fades them, but
            -- suppress only verified template art; restore every other region immediately.
            if search.NineSlice or not RememberArt(search, before, function(region)
                return region:GetParent() == search
            end) then return end
            for _, child in ipairs({search:GetChildren()}) do children[child] = true end
            S.EditBox(search)
            local added = 0
            for _, region in ipairs({search:GetRegions()}) do
                if Kind(region, "Texture") and before[region] == nil and Extra(region) then added = added + 1 end
            end
            for _, child in ipairs({search:GetChildren()}) do
                if not children[child] and Extra(child) then added = added + 1 end
            end
            for region, alpha in pairs(before) do
                if added > 0 and expected[region] then hiddenArt[region] = alpha else Alpha(region, alpha) end
            end
        end
        local function ScrollChrome(bar)
            if not Allowed(bar) or not Owned(bar) or type(S.ScrollBar) ~= "function" then return end
            local track, back, forward = bar.Track, bar.Back, bar.Forward
            local thumb = track and track.Thumb or bar.GetThumb and bar:GetThumb()
            if not (Allowed(track) and Owned(track) and Allowed(back) and Owned(back)
                and Allowed(forward) and Owned(forward) and Allowed(thumb) and Owned(thumb)) then return end
            local before = {}
            local function NativeArt(region)
                local atlas = region.GetAtlas and region:GetAtlas()
                if Secret(atlas) or type(atlas) ~= "string" then return false end
                return atlas:find("^!?minimal%-scrollbar%-") ~= nil
                    or atlas == "Soulbinds_Collection_Scrollbar_Background"
                    or atlas == "Soulbinds_Collection_Scrollbar_Thumb"
                    or atlas == "Soulbinds_Collection_Scrollbar_Arrow_Up"
                    or atlas == "Soulbinds_Collection_Scrollbar_Arrow_Down"
            end
            for _, host in ipairs({track, back, forward, thumb}) do
                if not RememberArt(host, before, NativeArt) then return end
            end
            S.ScrollBar(bar) -- EUI Quest Log's 4px white/.3 thumb and hidden arrow art.
            local added = false
            for _, region in ipairs({thumb:GetRegions()}) do
                if Kind(region, "Texture") and before[region] == nil and Extra(region) then added = true end
            end
            for region, alpha in pairs(before) do
                if added then hiddenArt[region] = alpha else Alpha(region, alpha) end
            end
        end
        local function Chrome()
            for region in pairs(hiddenArt) do Alpha(region, 0) end
            for region, alpha in pairs(helperArt) do Alpha(region, alpha) end
        end
        local function Child(f, region, kind)
            return Kind(region, kind) and region:GetParent() == f
        end
        local function Row(f)
            if not Allowed(f) or not Owned(f) then return end
            if Child(f, f.Label, "FontString") and Child(f, f.Time, "FontString")
                and Child(f, f.Icon, "Texture") and Child(f, f.Item, "Button") then
                -- Only this constructor's cosmetic row atlases; keep item/service art and text colours.
                Regions(f, function(t)
                    local state = textures[t]
                    local atlas = state and state.atlas or t.GetAtlas and t:GetAtlas()
                    if not Secret(atlas) and atlas == "common-button-list-large" then PaintTexture(t, "row")
                    elseif not Secret(atlas) and atlas == "common-button-list-large-hover" then PaintTexture(t, "hover") end
                end)
                Font(f.Label); Font(f.Time); if f.Detail then Font(f.Detail) end
                if Child(f, f.Filter, "CheckButton") then
                    for _, getter in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture",
                        "GetCheckedTexture","GetDisabledCheckedTexture"}) do
                        local t = f.Filter[getter] and f.Filter[getter](f.Filter)
                        PaintTexture(t, getter == "GetHighlightTexture" and "checkboxHover"
                            or getter == "GetCheckedTexture" and "checkboxChecked"
                            or getter == "GetDisabledCheckedTexture" and "checkboxDisabledChecked"
                            or getter == "GetPushedTexture" and "checkboxPushed" or "checkboxNormal")
                    end
                end
            elseif Child(f, f.Name, "FontString") and Child(f, f.Count, "FontString") and Child(f, f.CollapseButton, "Button") then
                Regions(f, function(t)
                    local state = textures[t]
                    local atlas = state and state.atlas or t.GetAtlas and t:GetAtlas()
                    if not Secret(atlas) and atlas == "common-button-list-collapseExpand" then
                        PaintTexture(t, t:GetDrawLayer() == "HIGHLIGHT" and "hover" or "row")
                    end
                end)
                Font(f.Name, true); Font(f.Count)
            elseif Kind(f, "Frame") then
                Regions(f, function(t)
                    local state = textures[t]
                    local atlas = state and state.atlas or t.GetAtlas and t:GetAtlas()
                    if not Secret(atlas) and atlas == "QuestLog-frame-devider" then PaintTexture(t, "divider") end
                end)
            end
        end
        Restore = function()
            if restored or not Allowed(root) then return end
            if Combat() then return end
            applying = true
            for region, alpha in pairs(hiddenArt) do Alpha(region, alpha) end
            for region in pairs(helperArt) do Alpha(region, 0) end
            for t, state in pairs(textures) do
                if Allowed(t) and Owned(t) then
                    local coords = Coords(t)
                    if state.atlas then t:SetAtlas(state.atlas) else t:SetTexture(state.path) end
                    if coords then t:SetTexCoord(unpack(coords)) end
                    t:SetVertexColor(unpack(state.vertex))
                    state.generation, state.r,state.g,state.b,state.a = nil,nil,nil,nil,nil
                end
            end
            for f, state in pairs(fonts) do
                if Allowed(f) and Owned(f) then
                    f:SetFont(state.face, state.size, state.flags)
                    if state.accent then f:SetTextColor(unpack(state.color)) end
                    state.generation, state.r, state.g, state.b = nil,nil,nil,nil
                end
            end
            applying, restored, dirty = false, true, true
        end
        Apply = function(force)
            if applying then return end
            if not ns.IsEnabled(module) then Restore(); return end
            if Combat() or not Allowed(root) or not Visible() then return end
            local count = 0
            if list then count = list:GetNumChildren() end
            if Secret(count) or type(count) ~= "number" then return end
            if not dirty and not force and count == lastCount then return end
            applying, restored = true, false
            if dirty then
                Chrome()
                for t,state in pairs(textures) do if Owned(t) then PaintTexture(t, state.role) end end
                for f,state in pairs(fonts) do if Owned(f) then Font(f, state.accent) end end
            end
            if list and count ~= lastCount then
                -- The verified native pool is append-only. Walk this owned list only when it grows.
                for _, child in ipairs({list:GetChildren()}) do Row(child) end
                lastCount = count
            end
            dirty, applying = false, false
        end
        Discover = function()
            if not ns.IsEnabled(module) then Restore(); return end
            if Combat() then return end
            if root then Apply(); return end
            local candidate = _G.ShortestPathForeverServicesPanel
            if candidate == nil then return end
            if not Kind(candidate, "Frame") or type(candidate.GetParent) ~= "function"
                or candidate:GetParent() ~= _G.QuestMapFrame or not Allowed(_G.QuestMapFrame)
                or type(candidate.GetChildren) ~= "function" or type(candidate.GetRegions) ~= "function" then Notice(); return end
            local foundScroll, search, scrolls, searches, visited = nil,nil,0,0,0
            local ornament, ornaments = nil, 0
            local function AtlasIs(t, name)
                if not Kind(t, "Texture") then return false end
                local atlas = t:GetAtlas()
                return not Secret(atlas) and type(atlas) == "string" and atlas:lower() == name:lower()
            end
            local function Visit(f, depth)
                visited = visited + 1
                if visited > 48 or depth > 3 or not Allowed(f) then return end
                if AtlasIs(f.Border, "questlog-frame") and AtlasIs(f.TopDetail, "questlog-frame-filigree")
                    and f.Border:GetParent() == f and f.TopDetail:GetParent() == f then ornament = f; ornaments = ornaments + 1 end
                if Kind(f, "ScrollFrame") and f.GetScrollChild then
                    scrolls = scrolls + 1; foundScroll = f
                elseif Kind(f, "EditBox") and f.Instructions then searches = searches + 1; search = f
                else
                    if type(f.GetChildren) == "function" then
                        for _, child in ipairs({f:GetChildren()}) do Visit(child, depth + 1) end
                    end
                end
            end
            Visit(candidate, 0)
            if visited > 48 then Notice(); return end
            -- A root name is insufficient: require its exact owner and native surface.
            local surface, surfaces = nil, 0
            Regions(candidate, function(t)
                if AtlasIs(t, "QuestLog-main-background") and t:GetParent() == candidate then
                    surface, surfaces = t, surfaces + 1
                end
            end)
            if surfaces ~= 1 then Notice(); return end
            local nextContent, nextList, header
            if scrolls == 1 then
                local sc = foundScroll:GetScrollChild()
                if Kind(sc, "Frame") and sc:GetParent() == foundScroll and type(sc.GetChildren) == "function" then
                    local children = {sc:GetChildren()}
                    if #children == 1 and Kind(children[1], "Frame") and children[1]:GetParent() == sc then
                        nextContent = children[1]
                        local lists, headers = 0, 0
                        for _, child in ipairs({nextContent:GetChildren()}) do
                            if Kind(child, "Frame") and child:GetParent() == nextContent then
                                local fontCount, textureCount = 0, 0
                                Regions(child, function(r)
                                    if Kind(r, "FontString") then fontCount = fontCount + 1
                                    elseif Kind(r, "Texture") then textureCount = textureCount + 1 end
                                end)
                                if fontCount == 1 and textureCount == 0 then nextList = child; lists = lists + 1
                                elseif fontCount == 2 and textureCount == 1 then header = child; headers = headers + 1 end
                            end
                        end
                        if lists ~= 1 or type(nextList.GetNumChildren) ~= "function" then nextList = nil end
                        if headers ~= 1 then header = nil end
                    end
                end
            end
            -- Optional chrome can drift independently. Keep an unrecognized component native.
            if searches ~= 1 then search = nil end
            if ornaments ~= 1 then ornament = nil end
            if not nextList or not header or not search then Notice() end
            root, content, list = candidate, nextContent, nextList
            events:UnregisterEvent("PLAYER_LOGIN")
            Regions(root, function(t)
                if AtlasIs(t, "QuestLog-main-background") then
                    background = t; PaintTexture(t, "surface")
                    -- Art.CoverFrame resets this owned atlas on native resize, not on ranking updates.
                    hooksecurefunc(t, "SetAtlas", function()
                        if applying then return end
                        if not ns.IsEnabled(module) then Restore(); return end
                        if Combat() or not Allowed(root) or not Visible() then dirty = true; return end
                        PaintTexture(t, "surface", true)
                    end)
                end
            end)
            if ornament and Owned(ornament) then
                for _, key in ipairs({"Border","TopDetail"}) do
                    local region, alpha = ornament[key], ornament[key]:GetAlpha()
                    if not Secret(alpha) then hiddenArt[region] = alpha; Alpha(region, 0) end
                end
            end
            if search then SearchChrome(search) end
            -- EUI's Quest Log keeps the native SearchBox insets, scripts and clear control.
            if search then Font(search); Font(search.Instructions, "searchPlaceholder") end
            if header then Regions(header, function(t) if Kind(t, "FontString") then Font(t, true) end end) end
            if list then Regions(list, function(t) if Kind(t, "FontString") then Font(t) end end) end
            local bar = scrolls == 1 and foundScroll.ScrollBar
            ScrollChrome(bar)
            -- Refresh's rows/state are complete here, including a ranking-completion layout.
            -- Individual UpdateRow/time paints never use this setter.
            if list and type(content.SetHeight) == "function" then
                hooksecurefunc(content, "SetHeight", function() Apply() end)
            end
            Apply(true)
        end
        local function QueueDiscovery()
            if not ns.IsEnabled(module) then Restore(); return end
            if queued then return end
            queued = true
            C_Timer.After(0, function() queued = false; Discover() end)
        end
        if not IsLoggedIn or not IsLoggedIn() then events:RegisterEvent("PLAYER_LOGIN") end
        if EventUtil and EventUtil.ContinueOnAddOnLoaded then
            EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", QueueDiscovery)
        end
        events:SetScript("OnEvent", function(_, event, name)
            if event == "PLAYER_REGEN_ENABLED" then
                events:UnregisterEvent(event)
                if pending then pending = false; Discover() end
            elseif event == "PLAYER_LOGIN" then
                events:UnregisterEvent(event); QueueDiscovery()
            end
        end)
        module.refresh = function() dirty = true; QueueDiscovery() end
        local function Look()
            local r,g,b,a = S.GetPanelColor()
            local ar,ag,ab = S.GetAccentColor()
            local path,flags = S.GetFont()
            return {r,g,b,a,ar,ag,ab,path,flags or ""}
        end
        local look = Look()
        if S.OnLooksChanged then S.OnLooksChanged(function()
            local nextLook, changed = Look(), false
            for i = 1,9 do if nextLook[i] ~= look[i] then changed = true; break end end
            if not changed and ns.IsEnabled(module) then return end
            look = nextLook
            generation, dirty = generation + 1, true
            if not ns.IsEnabled(module) then Restore()
            elseif Visible() then QueueDiscovery() end
        end) end
        QueueDiscovery()
    end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("ShortestPathForever", DefineSkin)
else DefineSkin() end
