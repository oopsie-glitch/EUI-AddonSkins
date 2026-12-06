local _, ns = ...

local function DefineSkin()
    ns.RegisterModule("LFGForever", "LFG Forever", function()
        return type(_G.LFGForever_ToggleWindow) == "function"
    end, function(S, module)
        local soft = ns.CreateSoftSkin(S, module)
        local H = ns.CreateSkinHelper(S, module)
        local painted, lists, checks, navigation, sideTabs = {}, {}, {}, {}, {}
        local generation, pending, applying, softGeneration = 1, false, false, 0
        local root, content, filter
        local Apply, Discover
        local menuOptions = {compactChecks = true, modernChecks = true}
        local dropdownArt = setmetatable({}, {__mode = "k"})
        local menuEventsBound
        local events = CreateFrame("Frame")
        events:RegisterEvent("ADDON_LOADED")
        events:RegisterEvent("PLAYER_REGEN_ENABLED")
        -- The addon can open its private lazy window after posting a listing.
        -- Stop listening once that window has been discovered.
        events:RegisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE")

        local function Ready()
            if not ns.IsEnabled(module) then return false end
            if InCombatLockdown and InCombatLockdown() then pending = true; return false end
            return true
        end
        local function Owned(f)
            if not root then return false end
            for _ = 1, 20 do
                if f == root then return true end
                if not f or not f.GetParent then return false end
                f = f:GetParent()
            end
            return false
        end
        local function Font(text, accent)
            if not H.Allowed(text) or not text.GetFont or not text.SetFont then return end
            local face, size, flags = text:GetFont()
            if issecretvalue and (issecretvalue(face) or issecretvalue(size) or issecretvalue(flags)) then return end
            if type(size) ~= "number" or not (size > 0 and size < math.huge) or not face then return end
            local target, targetFlags = S.GetFont()
            if face ~= target or (flags or "") ~= (targetFlags or "") then
                local r, g, b, a = text:GetTextColor()
                S.Font(text, r, g, b); text:SetTextColor(r, g, b, a)
            end
            if accent then
                local r, g, b = S.GetAccentColor()
                local cr, cg, cb = text:GetTextColor()
                if not (issecretvalue and (issecretvalue(cr) or issecretvalue(cg) or issecretvalue(cb)))
                    and (r ~= cr or g ~= cg or b ~= cb) then text:SetTextColor(r, g, b) end
            end
        end
        local function Fade(texture)
            if H.Texture(texture) and texture:GetAlpha() ~= 0 then texture:SetAlpha(0) end
        end
        local function Button(f)
            local icon = H.Texture(f.Icon or f.icon)
            local alpha = icon and icon:GetAlpha()
            soft.Button(f, {"Icon", "icon", "IconMask", "Check", "SelectedTexture", "HighlightTexture", "euiLFGSideAccent"})
            if icon then icon:SetAlpha(alpha) end
            if S.StateButtonLabel then S.StateButtonLabel(f) end
        end
        local function Check(f)
            local art = checks[f]
            local icon, alpha = H.Texture(f.Icon)
            if icon then alpha = icon:GetAlpha() end
            if not art then
                local before = {}
                for _, r in ipairs(H.Regions(f)) do before[r] = true end
                for _, child in ipairs(H.Children(f)) do before[child] = true end
                soft.Checkbox(f, {borderInset = 4, hover = 0.08})
                art = {}; checks[f] = art
                for _, r in ipairs(H.Regions(f)) do if not before[r] and H.Texture(r) then art[#art + 1] = r end end
                for _, child in ipairs(H.Children(f)) do
                    if not before[child] and H.Allowed(child) and child:GetObjectType() == "Frame" then art[#art + 1] = child end
                end
            end
            -- Only reanchor artwork when its native control geometry changes.
            local size = math.min(14, f:GetWidth(), f:GetHeight())
            local resized = art.size ~= size
            art.size = size
            if resized then
                for _, r in ipairs(art) do r:ClearAllPoints(); r:SetPoint("CENTER", f, "CENTER"); r:SetSize(size, size) end
            end
            for _, getter in ipairs({"GetCheckedTexture", "GetDisabledCheckedTexture"}) do
                local mark = f[getter] and H.Texture(f[getter](f))
                if mark then
                    if getter == "GetCheckedTexture" then
                        mark:SetVertexColor(1, 1, 1, 1); mark:SetColorTexture(S.GetAccentColor())
                    end
                    if resized or art[getter] ~= mark then
                        art[getter] = mark
                        mark:ClearAllPoints(); mark:SetPoint("CENTER", f, "CENTER"); mark:SetSize(size - 4, size - 4)
                    end
                end
            end
            if icon then icon:SetAlpha(alpha) end
        end

        local function PaintSide(f, selected)
            local entry = sideTabs[f]
            if not entry then return end
            if selected ~= nil then entry.selected = selected end
            if not Ready() then return end
            for _, texture in ipairs(entry.chrome) do Fade(texture) end
            local r, g, b
            if ns.AccentBarColor then r, g, b = ns.AccentBarColor(S) else r, g, b = S.GetAccentColor() end
            if r ~= entry.r or g ~= entry.g or b ~= entry.b then
                entry.r, entry.g, entry.b = r, g, b
                entry.bar:SetColorTexture(r, g, b, 1)
            end
            local shown = not not (entry.selected and (not ns.AccentBarShown or ns.AccentBarShown()))
            if entry.shown ~= shown then entry.bar:SetShown(shown); entry.shown = shown end
        end
        local function Side(f)
            local entry = sideTabs[f]
            if not entry then
                local chrome = {}
                for _, texture in ipairs(H.Regions(f)) do
                    if H.Texture(texture) and texture ~= f.Icon and texture ~= f.IconMask then chrome[#chrome + 1] = texture end
                end
                local bar = f:CreateTexture(nil, "OVERLAY", nil, 6)
                bar:SetPoint("BOTTOMLEFT"); bar:SetPoint("BOTTOMRIGHT"); bar:SetHeight(1)
                f.euiLFGSideAccent = bar -- Public Button keep list protects it from EUI Restrip.
                Button(f) -- ApplyButton supports frames; Tab requires Button:SetText.
                local selected = f.GetChecked and f:GetChecked()
                if selected == nil and f.Icon and f.Icon.GetAtlas then
                    selected = f.Icon:GetAtlas() == "friends-icon-tab-quickJoin"
                end
                entry = {bar = bar, chrome = chrome, selected = selected}; sideTabs[f] = entry
                H.Hook(f, "SetChecked", function(_, value) PaintSide(f, value) end)
            end
            PaintSide(f)
        end

        local pageKeys = {"WhisperLog", "PlayerRatings", "RaidManager"}
        local function IsDropdown(f, kind)
            -- Forever's DropdownButton constructor reports Button at runtime.
            return kind == "DropdownButton" or type(f.SetupMenu) == "function"
                and type(f.GenerateMenu) == "function" and type(f.GetMenuDescription) == "function"
        end
        local function PrepareDropdown(f, description)
            if Ready() and root and root:IsShown() and Owned(f) and ns.PreparePopupDescription then
                ns.PreparePopupDescription(S, module, f, description, menuOptions)
            end
        end
        local function StripDropdownArt(f, art)
            if not Ready() or not Owned(f) or not H.Allowed(f) or not H.Allowed(art)
                or art:GetParent() ~= f or (f.Background ~= art and f.Arrow ~= art) then return end
            -- Alpha-only suppression leaves the copper atlas available to native
            -- button-state rendering. Remove only this owned decorative asset;
            -- native scripts/state and EUI's separate fill/arrow stay intact.
            Fade(art)
            local atlas = art.GetAtlas and art:GetAtlas()
            local texture = art.GetTexture and art:GetTexture()
            if type(atlas) == "string" or type(texture) == "string" or type(texture) == "number" then
                art:SetTexture(nil)
            end
        end
        local function DropdownChrome(f)
            for _, key in ipairs({"Background", "Arrow"}) do
                local art = H.Texture(f[key])
                if art and art.GetParent and art:GetParent() == f then
                    if not dropdownArt[art] then
                        dropdownArt[art] = true
                        -- Verified native state/size transitions use SetAtlas.
                        -- An instance post-hook clears it before that call returns.
                        H.Hook(art, "SetAtlas", function() StripDropdownArt(f, art) end)
                    end
                    StripDropdownArt(f, art)
                end
            end
        end
        local function Dropdown(f)
            soft.Dropdown(f)
            DropdownChrome(f)
            H.Hook(f, "RegisterMenu", PrepareDropdown)
            if f.GetMenuDescription then PrepareDropdown(f, f:GetMenuDescription()) end
        end

        local Walk
        local function Row(f)
            if not Ready() then return end
            -- Reuse the existing deferred-refresh flag; retain no hidden rows.
            if root and not root:IsShown() then pending = true; return end
            Walk(f, true)
        end
        local function List(box)
            if not H.Allowed(box) or not box.GetView then return end
            local view = box:GetView()
            if view and view.RegisterCallback and not lists[view] then
                lists[view] = box
                -- Native initializers have completed before this supported event.
                view:RegisterCallback("OnInitializedFrame", function(_, row) Row(row) end, module)
            end
            if box.ForEachFrame then box:ForEachFrame(Row) end
        end
        Walk = function(f, dynamic, depth, parent, discovery)
            depth = depth or 0
            if depth > 18 or not H.Allowed(f) then return end
            if parent then
                if f:GetParent() ~= parent then return end -- Snapshot child was reparented.
            elseif not Owned(f) then return end
            -- One ancestry check per entry; verify only each direct child edge.
            local kind = f:GetObjectType()
            if kind == "GameTooltip" or kind == "ModelScene" or kind == "PlayerModel" then return end
            -- The raid grid is a semantic data canvas: class fills, misfits, role
            -- icons, drag proxy and assignment state remain entirely native.
            local raid = filter and filter.RaidManager
            if raid and f == raid.Grid then return end
            -- Stars own their earned/unearned art, hover preview and rating input.
            if f.Unearned and f.Earned or f == root.ResizeButton or f == root.DragBar then return end
            local first = painted[f] ~= generation
            if not first and not dynamic then return end
            local virtual = f.GetView and f.ForEachFrame
            local children = virtual and {} or H.Children(f) -- Never walk a retired row pool.
            if first then
                painted[f] = generation
                local ownerParent = parent or f:GetParent()
                if f.NineSlice and S.FadeNineSlice then S.FadeNineSlice(f.NineSlice) end
                if f == content then
                    soft.Shell(f, {noAccent = true})
                    if f.PortraitContainer and f.PortraitContainer.SetAlpha then f.PortraitContainer:SetAlpha(0) end
                    Fade(f.portrait); Fade(f.TitleBg)
                elseif f == content.ListPanel or f == filter then
                    -- Let the theme-aware shell show through both body insets.
                    soft.Panel(f, {noBg = true})
                    if f.SetBackdrop then f:SetBackdrop(nil) end
                elseif f == root.CloseButton then
                    S.CloseButton(f)
                elseif filter and ownerParent == filter.TabSystem then
                    if S.Tab then S.Tab(f) end
                    Fade(f.LFGFGlow)
                elseif ownerParent == root and f.Icon and type(f.SetChecked) == "function" then
                    Side(f)
                elseif ownerParent and ownerParent.Header == f
                    and ownerParent.Content and ownerParent.Title then
                    -- Native collapse headers have no plate/border artwork.
                    -- Do not turn them into ordinary boxed action buttons.
                elseif IsDropdown(f, kind) then
                    Dropdown(f) -- Native whole-field input and menu generator remain intact.
                elseif kind == "CheckButton" then
                    Check(f)
                elseif kind == "EditBox" then
                    soft.EditBox(f, {padInput = false}); Font(f)
                elseif kind == "Slider" then
                    H.LegacySlider(f)
                elseif kind == "Button" and not (dynamic and depth == 0) then
                    local label = f.GetFontString and f:GetFontString()
                    -- Rows, links, stars and class/status art are not ordinary buttons.
                    if label then Button(f)
                    elseif f == root.CompactToggle then -- Keep its native direction/state artwork.
                    elseif f == content.ReportBug or filter and f == filter.SettingsGear then Button(f)
                    elseif ownerParent == root and f.Icon then Button(f) end
                end
                if f.ScrollBar and S.ScrollBar then S.ScrollBar(f.ScrollBar) end
                if f.Header and f.Content and f.Title then Font(f.Title, true) end
                for _, r in ipairs(H.Regions(f)) do
                    if r:GetObjectType() == "FontString" then Font(r) end
                end
                -- Theme callbacks repaint only known native objects, not API art.
                for _, child in ipairs(children) do Walk(child, dynamic, depth + 1, f, discovery) end
            elseif dynamic then
                for _, r in ipairs(H.Regions(f)) do
                    if r:GetObjectType() == "FontString" then Font(r) end
                end
                for _, child in ipairs(children) do Walk(child, true, depth + 1, f, discovery) end
            end
            if virtual and (not discovery or first or not lists[f:GetView()]) then List(f) end
        end

        local function MenuShown(_, menu)
            if not root or not root:IsShown() or not menu or not menu.GetOwnerRegion then return end
            local owner = menu:GetOwnerRegion()
            if Owned(owner) and Ready() and ns.BindPopupList then
                ns.BindPopupList(S, module, owner, menu, menuOptions)
            end
        end
        local function MenuOpened(manager)
            if not root or not root:IsShown() or not manager.GetOpenMenu then return end
            MenuShown(nil, manager:GetOpenMenu())
        end
        local function BindLaunchers()
            H.Hook(_G, "LFGForever_ToggleWindow", Discover)
            H.Hook(_G, "LFGForever_OnAddonCompartmentClick", Discover)
            if SlashCmdList then H.Hook(SlashCmdList, "LFGFOREVER", Discover) end
            for _, name in ipairs({"LFGForeverMinimapButton", "LFGForeverSearchKeyButton"}) do
                H.Script(_G[name], "OnClick", Discover)
            end
            H.Script(_G.LFGForeverBlizzardTab, "OnMouseUp", Discover)
            if EventRegistry and EventRegistry.RegisterCallback then
                if not menuEventsBound then
                    menuEventsBound = true
                    -- Completed native menu construction, before its first draw
                    -- and before the manager inserts it into its open-menu list.
                    EventRegistry:RegisterCallback("MenuProxy.OnShow", MenuShown, module)
                end
            else
                local manager = Menu and Menu.GetManager and Menu.GetManager()
                if manager then
                    H.Hook(manager, "OpenMenu", MenuOpened)
                    H.Hook(manager, "OpenContextMenu", MenuOpened)
                end
            end
        end
        local function Paint()
            content = root.Content
            if not H.Allowed(content) then return end
            filter = content.FilterPanel
            Walk(root)
            Font(content.TitleContainer and content.TitleContainer.TitleText or content.TitleText, true)
            if filter then
                for _, key in ipairs(pageKeys) do
                    local panel = filter[key]
                    if H.Allowed(panel) and not navigation[panel] then
                        navigation[panel] = true
                        local function PageReady()
                            if Ready() and root:IsShown() then Walk(panel, true, nil, nil, true) end
                        end
                        H.Script(panel, "OnShow", PageReady)
                    end
                end
            end
            if softGeneration ~= generation then
                soft.RefreshSoftBorders(); softGeneration = generation
            end
        end
        Apply = function()
            if applying or not Ready() or not H.Allowed(root) or not root:IsShown() then return end
            if pending then pending = false; generation = generation + 1 end
            applying = true; H.Safe(Paint); applying = false
        end
        Discover = function()
            if not Ready() then return end
            local current = _G.LFGForeverFrame
            if H.Allowed(current) and current.Content then
                if root ~= current then
                    root = current
                    events:UnregisterEvent("LFG_LIST_ACTIVE_ENTRY_UPDATE")
                    H.Script(root, "OnShow", Apply)
                end
                Apply()
            end
        end
        module.refresh = function()
            if not Ready() then return end
            generation = generation + 1
            BindLaunchers()
            Discover()
            local manager = Menu and Menu.GetManager and Menu.GetManager()
            if manager then MenuOpened(manager) end
        end
        if S.OnLooksChanged then S.OnLooksChanged(module.refresh) end
        events:SetScript("OnEvent", function(_, event)
            if event == "PLAYER_REGEN_ENABLED" then
                if pending then pending = false; module.refresh() end
            elseif Ready() then BindLaunchers(); Discover() end
        end)
        BindLaunchers()
        Discover()
    end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("LFGForever", DefineSkin)
else DefineSkin() end
