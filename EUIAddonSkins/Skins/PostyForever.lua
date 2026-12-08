local _, ns = ...

local function DefineSkin()
    ns.RegisterModule("PostyForever", "Posty Forever", function()
        local build = GetBuildInfo and select(4, GetBuildInfo())
        return not (issecretvalue and issecretvalue(build)) and type(build) == "number"
            and build >= 16000 and build < 20000 and type(_G.PostyForever) == "table"
            and type(_G.PostyForever.IterateModules) == "function"
    end, function(S, module)
        local app = _G.PostyForever
        local soft = ns.CreateSoftSkin(S, module)
        local H = ns.CreateSkinHelper(soft, module)
        local painted, bars, menus, checks = {}, {}, {}, {}
        local menuArt = setmetatable({}, {__mode = "k"})
        local generation, pending = 1, false
        local Discover, Recipients, About, Menu
        local recovery = CreateFrame("Frame")
        recovery:RegisterEvent("PLAYER_REGEN_ENABLED")
        local function Ready()
            if not ns.IsEnabled(module) then return false end
            if InCombatLockdown and InCombatLockdown() then pending = true; return false end
            return true
        end
        -- Posty owns every font and text colour, including processing states.
        local function Accent(texture, alpha)
            local r, g, b = ns.AccentBarColor(S)
            texture:SetColorTexture(r, g, b, alpha or 1)
        end
        local function Button(frame, kind)
            if not Ready() or not H.Allowed(frame) or painted[frame] == generation then return end
            if not painted[frame] then
                if kind == "arrow" then
                    soft.SoftPageButton(frame, "v")
                elseif kind == "icon" then
                    -- Preserve the original owned icon, including CarbonCopy's
                    -- normal-texture spell icon and DoNotWant's return/delete art.
                    frame.euiPostyIcon = frame.icon or frame.texture
                        or frame.GetNormalTexture and frame:GetNormalTexture()
                    soft.Button(frame, {"euiPostyIcon"})
                else
                    local bar = frame:CreateTexture(nil, "ARTWORK")
                    frame.euiPostyBar = bar
                    bar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT")
                    bar:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
                    bar:SetHeight(1); bars[frame] = bar
                    soft.Button(frame, {"icon", "euiPostyBar"})
                end
            end
            if bars[frame] then
                Accent(bars[frame], 0.35)
                bars[frame]:SetShown(ns.AccentBarShown())
            end
            painted[frame] = generation
        end
        -- Quick Attach's ActionButtonTemplate is a category shortcut, not a
        -- text button or a Blizzard inventory slot. Its icon is BACKGROUND/0;
        -- S.Button's later same-layer fill can cover it. The public item-slot
        -- primitive places its plate at BACKGROUND/-7 and uses a square edge.
        local function QuickAttach(frame)
            if not Ready() or not H.Allowed(frame) or painted[frame] then return end
            local icon = H.Texture(frame.icon)
            if not icon or icon:GetParent() ~= frame or frame:GetObjectType() ~= "Button"
                or frame:GetParent() ~= _G.SendMailFrame or type(S.ItemButton) ~= "function" then return end
            S.ItemButton(frame, {icon = icon})
            -- These are the owned template regions verified in the client.
            -- Leave quality/status regions, icon geometry and scripts native.
            for _, key in ipairs({"Border", "SlotBackground"}) do
                local art = H.Texture(frame[key])
                if art then art:SetAlpha(0) end
            end
            local pushed = frame.GetPushedTexture and H.Texture(frame:GetPushedTexture())
            if pushed then
                pushed:SetColorTexture(1, 1, 1, 0.08)
                pushed:SetBlendMode("BLEND")
            end
            painted[frame] = generation
        end
        local function InboxCheck(cb)
            if not Ready() or not H.Allowed(cb) or checks[cb] == generation then return end
            if not checks[cb] then soft.Checkbox(cb, {hover = 0.08, borderInset = 4}) end
            local tick = cb.GetCheckedTexture and H.Texture(cb:GetCheckedTexture())
            if tick then
                if not menuArt[tick] then
                    tick:SetTexCoord(0, 1, 0, 1); tick:SetVertexColor(1, 1, 1, 1)
                    tick:ClearAllPoints(); tick:SetPoint("CENTER", cb, "CENTER"); tick:SetSize(8, 8)
                    menuArt[tick] = true
                end
                Accent(tick)
            end
            checks[cb] = generation
        end
        local function Panel(frame)
            if not Ready() or not H.Allowed(frame) or painted[frame] == generation then return end
            if not painted[frame] then
                if frame.SetBackdrop then frame:SetBackdrop(nil) end
                -- One public EUI fill; no stacked replacement mailbox background.
                S.Panel(frame, {inset = false})
            end
            painted[frame] = generation
        end
        -- These textures belong to Posty's private dropdown implementation, not
        -- UIDropDownMenu/LibSFDropDown/AceGUI or another mail addon's menu pool.
        local function MenuCheck(row)
            if not Ready() or not H.Allowed(row) or row.notCheckable then return end
            local check, uncheck = H.Texture(row.Check), H.Texture(row.UnCheck)
            if check then
                check:SetTexCoord(0, 1, 0, 1); Accent(check)
                if not menuArt[check] then
                    check:SetVertexColor(1, 1, 1, 1)
                    check:ClearAllPoints(); check:SetPoint("CENTER", row, "LEFT", 8, 0); check:SetSize(8, 8)
                    menuArt[check] = true
                end
            end
            if uncheck then
                local r, g, b, a = S.GetPanelColor()
                uncheck:SetTexCoord(0, 1, 0, 1); uncheck:SetColorTexture(r, g, b, a)
                if not menuArt[uncheck] then
                    uncheck:SetVertexColor(1, 1, 1, 1)
                    uncheck:ClearAllPoints(); uncheck:SetPoint("CENTER", row, "LEFT", 8, 0); uncheck:SetSize(12, 12)
                    menuArt[uncheck] = true
                end
            end
            -- Never Show/Hide the check regions: Posty's UpdateCheck and
            -- UncheckHack own radio/checkbox/title/command visibility.
        end
        Menu = function(level)
            if _G.PostyDDM_OPEN_MENU ~= _G.Postal_DropDownMenu then return end
            local list = _G["PostyDDList" .. (level or 1)]
            if not H.Allowed(list) or not list:IsShown() or type(list.buttons) ~= "table" then return end
            menus[list] = true -- Discover ownership even if first creation occurs in combat.
            if not Ready() then return end
            Panel(list)
            for i = 1, list.numButtons do
                local row = list.buttons[i]
                if H.Allowed(row) and row:GetParent() == list then
                    if not painted[row] then
                        H.Script(row, "OnClick", function()
                            -- Only this native path calls UpdateCheck after a click.
                            if row.keepShownOnClick and not row.notCheckable then MenuCheck(row) end
                        end)
                    end
                    local hover = row.GetHighlightTexture and H.Texture(row:GetHighlightTexture())
                    if hover and not menuArt[hover] then
                        hover:SetColorTexture(1, 1, 1, 0.08); hover:SetBlendMode("BLEND")
                        menuArt[hover] = true
                    end
                    MenuCheck(row)
                    painted[row] = generation
                end
            end
        end
        Recipients = function()
            if not Ready() then return end
            local frame = _G.PostyQR_Frame
            if not H.Allowed(frame) or frame.IsVisible and not frame:IsVisible() then return end
            Panel(frame)
            -- A completed QR.Refresh has assigned entry metadata and recycled
            -- its pool. Only direct recipient buttons, never the SendMail tree.
            for _, row in ipairs(H.Children(frame)) do
                if row:GetParent() == frame and (row == _G.PostyQR_AddButton or row.entry) then
                    Button(row, row == _G.PostyQR_AddButton and "action" or "recipient")
                end
            end
        end
        About = function()
            if not Ready() then return end
            local frame = app.aboutFrame
            -- Posty can borrow ChatterCopyFrame. Leave that foreign window native.
            if not H.Allowed(frame) or frame ~= _G.PostalAboutFrame then return end
            if not painted[frame] then
                H.Shell(frame, About, {noAccent = true, noTopBar = true})
                local scroll = _G.PostalAboutScroll
                if H.Allowed(scroll) then
                    local slider = scroll.ScrollBar or _G.PostalAboutScrollScrollBar
                    if H.Allowed(slider) then
                        if slider.GetThumbTexture then
                            H.LegacySlider(slider)
                            local thumb = H.Texture(slider:GetThumbTexture())
                            if thumb then thumb:SetWidth(5) end
                        elseif S.ScrollBar then S.ScrollBar(slider) end
                    end
                end
                for _, child in ipairs(H.Children(frame)) do
                    if child:GetObjectType() == "Button" and S.CloseButton then S.CloseButton(child) end
                end
            end
            local scroll = _G.PostalAboutScroll
            local slider = scroll and (scroll.ScrollBar or _G.PostalAboutScrollScrollBar)
            local thumb = slider and slider.GetThumbTexture and H.Texture(slider:GetThumbTexture())
            if thumb and painted[frame] ~= generation then Accent(thumb, 0.65) end
            painted[frame] = generation
        end
        Discover = function()
            if not Ready() then return end
            for _, name in ipairs({"PostalOpenAllButton", "PostalSelectOpenButton",
                "PostalSelectReturnButton", "OpenMailForwardButton"}) do Button(_G[name], "action") end
            for _, name in ipairs({"Postal_ModuleMenuButton", "Postal_OpenAllMenuButton", "Postal_BlackBookButton"}) do
                Button(_G[name], "arrow")
            end
            for i = 1, 7 do
                InboxCheck(_G["PostalInboxCB" .. i])
                local expiry = _G["MailItem" .. i .. "ExpireTime"]
                if expiry then Button(expiry.returnicon, "icon") end
            end
            -- The verified Forever constructor creates exactly 17 owned QA
            -- buttons. No bag/mail/list update hooks or global frame discovery.
            for i = 1, 17 do QuickAttach(_G["Postal_QuickAttachButton" .. i]) end
            local copy = app.GetModule and app:GetModule("CarbonCopy", true)
            if copy then Button(copy.button, "icon") end
            Recipients(); About()
        end
        local visibleModules = {OpenAll = true, Select = true, BlackBook = true,
            QuickAttach = true, QuickRecipients = true, CarbonCopy = true, Forward = true, DoNotWant = true}
        for name, part in app:IterateModules() do
            if visibleModules[name] then H.Hook(part, "OnEnable", Discover) end
            if part == (app.GetModule and app:GetModule("QuickRecipients", true)) then
                H.Hook(part, "Refresh", Recipients)
            end
            if part == (app.GetModule and app:GetModule("CarbonCopy", true)) then
                H.Hook(part, "CreateButton", function() Button(part.button, "icon") end)
            end
        end
        -- If our ADDON_LOADED handler runs before AceAddon initialization,
        -- even an all-modules-disabled profile must acquire the core menu button.
        H.Hook(app, "OnInitialize", Discover)
        H.Hook(app, "CreateAboutFrame", About)
        -- Native dropdown construction owns text and width measurement.
        H.Hook(_G, "PostyDDM_Toggle", function(level) Menu(level) end)
        module.refresh = function()
            if not Ready() then return end
            generation = generation + 1
            Discover()
            for list in pairs(menus) do if list:IsShown() then Menu(list.level) end end
            soft.RefreshSoftBorders()
        end
        if S.OnLooksChanged then S.OnLooksChanged(module.refresh) end
        recovery:SetScript("OnEvent", function()
            if pending then pending = false; module.refresh() end
        end)
        Discover()
        -- EUI/API activation can happen with an already-open private menu.
        -- Enumerate only Posty's contiguous named level pool once at install.
        local level = 1
        while H.Allowed(_G["PostyDDList" .. level]) do Menu(level); level = level + 1 end
    end)
end
ns.RegisterSkinDefinition("PostyForever", DefineSkin)
