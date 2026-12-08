local _, ns = ...

-- Providers are metadata plus existing preference handlers. Registration
-- does not load targets, initialize saved values, or create controls.
local providers = {}
local ui, category, requested
local Refresh
function ns.RegisterSettingsProvider(id, provider)
    assert(type(id) == "string" and not providers[id], "Duplicate settings provider: " .. tostring(id))
    assert(type(provider.label) == "string" and type(provider.options) == "table", "Invalid settings provider")
    providers[id] = provider
    if ui and ui.open then Refresh() end
    if ns.PluginSettingsChanged then ns.PluginSettingsChanged(true) end
end

local function Combat()
    return InCombatLockdown and InCombatLockdown()
end

local function TargetAvailable(entry)
    local info = C_AddOns and C_AddOns.GetAddOnInfo or GetAddOnInfo
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    if not (entry and info and loaded) then return false end
    for _, target in ipairs(entry.targets) do
        if loaded(target) then
            local ok, name = pcall(info, target)
            if ok and name then return ns.TargetEnabled(entry) end
        end
    end
    return false
end

local function ActiveModule(id)
    local provider = providers[id]
    if not provider or #provider.options == 0 or not ns.IsEnabled() then return end
    local entry = ns.skinCatalogByID and ns.skinCatalogByID[id]
    if not entry or entry.failed or entry.skin and not ns.IsEnabled(entry) then return end
    for _, module in ipairs(ns.modules) do
        if module.id == id and module.active and ns.IsEnabled(module)
            and (not provider.ready or provider.ready(module)) and TargetAvailable(entry) then
            return module
        end
    end
end

-- Core calls this after successful activation, including deferred loads.
function ns.SettingsAvailabilityChanged(id)
    if ns.PluginSettingsChanged then ns.PluginSettingsChanged(true) end
    if ui and ui.open and (not id or providers[id]) then Refresh() end
end

local function Text(parent, template)
    local label = parent:CreateFontString(nil, "ARTWORK", template or "GameFontHighlight")
    label:SetJustifyH("LEFT")
    return label
end

local function Fill(parent, r, g, b, a)
    local texture = parent:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints(parent)
    texture:SetColorTexture(r, g, b, a)
    return texture
end

local function Button(parent)
    local button = CreateFrame("Button", nil, parent)
    button.fill = Fill(button, 0.54, 0.58, 0.62, 0.13)
    local hover = button:CreateTexture(nil, "HIGHLIGHT")
    hover:SetAllPoints(button); hover:SetColorTexture(1, 1, 1, 0.075)
    button:SetHighlightTexture(hover)
    button.label = Text(button)
    button.label:SetPoint("LEFT", button, "LEFT", 8, 0)
    button.label:SetPoint("RIGHT", button, "RIGHT", -8, 0)
    button.label:SetWordWrap(false)
    return button
end

local function Scroll(parent, name)
    local scroll = CreateFrame("ScrollFrame", name, parent, "UIPanelScrollFrameTemplate")
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    return scroll, content
end

local function Place(frame, parent, x, y, width, height)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    frame:SetSize(width, height)
end

local function FindValue(option, value)
    for i, choice in ipairs(option.values or {}) do
        if choice.value == value then return choice.label, i end
    end
end

local function Enabled(row)
    if not ui.open or ui.updating or not row.option or row.id ~= ui.selected or Combat() then return false end
    if not ui.module or not ns.IsEnabled(ui.module) then return false end
    local entry = ns.skinCatalogByID and ns.skinCatalogByID[row.id]
    if entry and ns.TargetEnabled and not ns.TargetEnabled(entry) then return false end
    return not row.option.enabled or row.option.enabled()
end

local function CloseDropdown()
    if ui.dropdown then ui.dropdown:Hide() end
end

local function MarkDropdownSelection(dropdown, value)
    for _, item in ipairs(dropdown.items) do
        if item.choice then
            local selected = item.choice.value == value
            item.mark:SetShown(selected)
            item.fill:SetColorTexture(selected and 0.16 or 0.08, selected and 0.22 or 0.09,
                selected and 0.21 or 0.10, 1)
        end
    end
end

local function SyncRow(row)
    local option = row.option
    if not option then return end
    local value = option.get and option.get()
    local control = row.control
    local enabled = not Combat() and (not option.enabled or option.enabled())
    if control.SetEnabled then control:SetEnabled(enabled)
    elseif enabled then control:Enable() else control:Disable() end
    if option.kind == "toggle" then control:SetChecked(value == true)
    elseif option.kind == "slider" then
        value = value or option.min
        if not control.GetValue or control:GetValue() ~= value then control:SetValue(value) end
        row.title:SetText(option.label .. ": " .. tostring(value) .. (option.unit or ""))
    elseif option.kind == "choice" or option.kind == "dropdown" then
        control.label:SetText(FindValue(option, value) or (value ~= nil and "Unavailable" or "Choose"))
        if ui.dropdown and ui.dropdown.row == row then MarkDropdownSelection(ui.dropdown, value) end
    else control.label:SetText(option.buttonLabel or option.label) end
    if option.status then row.description:SetText(option.status()) end
end

local function Write(row, value)
    if not Enabled(row) then return end
    local option = row.option
    if option.get() == value then return end
    option.set(value) -- Provider notifies after committing the shared preference.
end

-- A single canvas-owned popup sits outside the scrolling list. It observes
-- mouse input only while visible and lets the original outside click continue.
local function CreateDropdown()
    local popup = CreateFrame("Frame", nil, ui.root)
    popup:SetFrameStrata("FULLSCREEN_DIALOG")
    popup:SetClampedToScreen(true)
    popup:EnableMouse(true)
    popup.items = {}
    Fill(popup, 0.25, 0.27, 0.29, 1)
    local inset = popup:CreateTexture(nil, "BACKGROUND", nil, 1)
    inset:SetPoint("TOPLEFT", popup, "TOPLEFT", 1, -1)
    inset:SetPoint("BOTTOMRIGHT", popup, "BOTTOMRIGHT", -1, 1)
    inset:SetColorTexture(0.06, 0.07, 0.08, 1)
    popup:Hide()
    popup:SetScript("OnEvent", function(self)
        local row = self.row
        if row and not self:IsMouseOver() and not row.control:IsMouseOver() then self:Hide() end
    end)
    popup:SetScript("OnKeyDown", function(self, key)
        if Combat() then self:Hide(); return end
        self:SetPropagateKeyboardInput(key ~= "ESCAPE")
        if key == "ESCAPE" then self:Hide() end
    end)
    popup:SetScript("OnHide", function(self)
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        self.row = nil
        self:ClearAllPoints()
        for _, item in ipairs(self.items) do item.choice = nil; item:Hide() end
    end)
    return popup
end

local function DropdownItem(popup, index)
    local item = popup.items[index]
    if item then return item end
    item = Button(popup)
    item.mark = item:CreateTexture(nil, "ARTWORK")
    item.mark:SetPoint("TOPLEFT", item, "TOPLEFT", 1, -3)
    item.mark:SetPoint("BOTTOMLEFT", item, "BOTTOMLEFT", 1, 3)
    item.mark:SetWidth(2)
    item.mark:SetColorTexture(0.43, 0.78, 0.68, 1)
    item:SetScript("OnClick", function(self)
        local row, choice = popup.row, self.choice
        popup:Hide()
        if row and choice and (not choice.available or choice.available()) then Write(row, choice.value) end
    end)
    popup.items[index] = item
    return item
end

local function OpenDropdown(row)
    if not Enabled(row) then return end
    local popup = ui.dropdown
    local wasOpen = popup and popup.row == row
    CloseDropdown()
    if wasOpen then return end
    if not popup then popup = CreateDropdown(); ui.dropdown = popup end
    local option, owner = row.option, row.control
    local width, count = owner:GetWidth(), 0
    for _, choice in ipairs(option.values or {}) do
        if not choice.available or choice.available() then
            count = count + 1
            local item = DropdownItem(popup, count)
            item.choice = choice
            item.label:SetText(choice.label)
            Place(item, popup, 2, 2 + (count - 1) * 23, width - 4, 23)
            item:Show()
        end
    end
    if count == 0 then return end
    popup.row = row
    MarkDropdownSelection(popup, option.get())
    local height = count * 23 + 4
    popup:SetSize(width, height)
    local bottom = owner:GetBottom()
    if bottom and bottom * owner:GetEffectiveScale() < (height + 2) * popup:GetEffectiveScale() then
        popup:SetPoint("BOTTOMRIGHT", owner, "TOPRIGHT", 0, 2)
    else
        popup:SetPoint("TOPRIGHT", owner, "BOTTOMRIGHT", 0, -2)
    end
    ui.search:ClearFocus()
    popup:RegisterEvent("GLOBAL_MOUSE_DOWN")
    popup:EnableKeyboard(true)
    popup:SetPropagateKeyboardInput(true)
    popup:Show()
end

local function MakeRow(kind)
    local frame = CreateFrame("Frame", nil, ui.detailContent)
    local row = {frame = frame, title = Text(frame), description = Text(frame, "GameFontHighlightSmall")}
    row.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 8, -7)
    row.title:SetWordWrap(true)
    row.description:SetWordWrap(true)
    row.description:SetTextColor(0.72, 0.75, 0.78)
    local control
    if kind == "toggle" then
        control = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
        control:SetScript("OnClick", function(self) Write(row, self:GetChecked() == true) end)
    elseif kind == "slider" then
        control = CreateFrame("Slider", nil, frame)
        control:SetOrientation("HORIZONTAL")
        control:EnableMouse(true)
        control:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
        local track = control:CreateTexture(nil, "BACKGROUND")
        track:SetPoint("LEFT", control, "LEFT", 0, 0)
        track:SetPoint("RIGHT", control, "RIGHT", 0, 0)
        track:SetHeight(3)
        track:SetColorTexture(0.61, 0.65, 0.69, 0.38)
        if control.SetObeyStepOnDrag then control:SetObeyStepOnDrag(true) end
        control:SetScript("OnValueChanged", function(_, value) Write(row, value) end)
    elseif kind == "dropdown" then
        control = Button(frame)
        control.label:SetPoint("RIGHT", control, "RIGHT", -20, 0)
        local arrow = control:CreateTexture(nil, "OVERLAY")
        arrow:SetTexture("Interface\\AddOns\\EllesmereUI\\media\\icons\\eui-arrow-right.png")
        arrow:SetSize(10, 10)
        arrow:SetPoint("RIGHT", control, "RIGHT", -6, 0)
        arrow:SetRotation(-math.pi / 2)
        arrow:SetVertexColor(0.75, 0.75, 0.78, 1)
        control:SetScript("OnClick", function() OpenDropdown(row) end)
    else
        control = Button(frame)
        control:SetScript("OnClick", function()
            if not Enabled(row) then return end
            local option = row.option
            if kind == "action" then option.run(); Refresh(); return end
            local values = option.values or {}
            if #values == 0 then return end
            local _, index = FindValue(option, option.get())
            for offset = 1, #values do
                local choice = values[((index or 0) + offset - 1) % #values + 1]
                if not choice.available or choice.available() then Write(row, choice.value); return end
            end
        end)
    end
    row.control = control
    return row
end

local function BindDetails()
    CloseDropdown()
    ui.updating = true
    for _, pool in pairs(ui.pools) do
        for _, row in ipairs(pool) do row.option, row.id = nil, nil; row.frame:Hide() end
    end
    local provider = providers[ui.selected]
    local title = provider and provider.label or "No active configurable addons"
    local notice = not provider and "Enable and load a supported addon with configurable settings, or open Legacy options."
        or (Combat() and "Settings are unavailable during combat.") or ""
    ui.heading:SetText(title)
    ui.notice:SetText(notice)
    local width = ui.detailWidth
    ui.heading:SetWidth(width - 16); ui.notice:SetWidth(width - 16)
    local y = math.max(20, ui.heading:GetStringHeight()) + 8
    if notice ~= "" then y = y + math.max(16, ui.notice:GetStringHeight()) + 8 end
    ui.notice:ClearAllPoints()
    ui.notice:SetPoint("TOPLEFT", ui.heading, "BOTTOMLEFT", 0, -5)
    if provider then
        local used = {}
        local count = #provider.options + (provider.reset and 1 or 0)
        for i = 1, count do
            local option = provider.options[i] or provider.reset
            local kind = option.kind
            local pool = ui.pools[kind]
            if pool and (not option.visible or option.visible()) then
                local slot = (used[kind] or 0) + 1
                used[kind] = slot
                local row = pool[slot]
                if not row then row = MakeRow(kind); pool[slot] = row end
                row.option, row.id = option, ui.selected
                row.title:SetText(option.label)
                row.description:SetText(option.status and option.status() or option.description or "")
                local controlWidth = kind == "toggle" and 24 or math.min(150, math.floor(width * 0.38))
                if kind == "dropdown" then controlWidth = math.min(width - 16, math.max(118, controlWidth)) end
                local stacked = width < 225 and kind ~= "toggle"
                row.title:SetWidth(math.max(40, width - (stacked and 16 or controlWidth + 24)))
                row.description:SetWidth(width - 16)
                local titleHeight = math.max(18, row.title:GetStringHeight())
                local descHeight = (option.status or option.description) and math.max(14, row.description:GetStringHeight()) + 5 or 0
                local lineHeight = stacked and titleHeight + 29 or math.max(24, titleHeight)
                Place(row.frame, ui.detailContent, 0, y, width, lineHeight + descHeight + 8)
                Place(row.control, row.frame, width - controlWidth - 8, stacked and titleHeight + 9 or 3,
                    controlWidth, kind == "slider" and 18 or 24)
                row.description:ClearAllPoints()
                row.description:SetPoint("TOPLEFT", row.frame, "TOPLEFT", 8, -lineHeight - 6)
                if kind == "slider" then
                    row.control:SetMinMaxValues(option.min, option.max)
                    row.control:SetValueStep(option.step or 1)
                end
                SyncRow(row); row.frame:Show()
                y = y + lineHeight + descHeight + 12
            end
        end
    end
    ui.detailContent:SetHeight(math.max(1, y))
    ui.detailScroll:SetVerticalScroll(math.min(ui.detailScroll:GetVerticalScroll(), ui.detailScroll:GetVerticalScrollRange()))
    ui.updating = false
end

local Select
local function Sidebar()
    local query = (ui.search:GetText() or ""):lower()
    local shown = 0
    local r, g, b = 0.36, 0.70, 0.61
    local module = ui.module
    if module and module.skin and module.skin.GetAccentColor then r, g, b = module.skin.GetAccentColor() end
    ui.firstMatch = nil
    ui.clearSearch:SetShown(query ~= "")
    for _, entry in ipairs(ui.entries) do
        if query == "" or entry.label:lower():find(query, 1, true) then
            shown = shown + 1
            if not ui.firstMatch then ui.firstMatch = entry.id end
            local button = ui.buttons[shown]
            if not button then
                button = Button(ui.listContent)
                button:SetScript("OnClick", function(self) if ui.open and self.id then Select(self.id, true) end end)
                ui.buttons[shown] = button
            end
            button.id = entry.id
            button.label:SetText(entry.label)
            local selected = entry.id == ui.selected
            button.fill:SetShown(selected)
            if selected then
                button.fill:SetColorTexture(r, g, b, 0.27)
                button.label:SetTextColor(0.95, 0.98, 0.98)
            else
                button.label:SetTextColor(0.86, 0.88, 0.90)
            end
            Place(button, ui.listContent, 0, (shown - 1) * 25, ui.listWidth, 24)
            button:Show()
        end
    end
    for i = shown + 1, #ui.buttons do ui.buttons[i].id = nil; ui.buttons[i]:Hide() end
    ui.empty:SetText(#ui.entries == 0 and "No active addons" or "No matching addons")
    ui.empty:SetShown(shown == 0)
    ui.listContent:SetHeight(math.max(25, shown * 25))
    ui.listScroll:SetVerticalScroll(math.min(ui.listScroll:GetVerticalScroll(), ui.listScroll:GetVerticalScrollRange()))
end

Select = function(id, remember)
    local module = id and ui.activeModules[id]
    if not module then id = nil end
    local changed = ui.selected ~= id
    ui.selected, ui.module = id, module
    if remember and id then
        EUIAddonSkinsDB = EUIAddonSkinsDB or {}
        local db = EUIAddonSkinsDB
        if type(db.settingsUI) ~= "table" then db.settingsUI = {} end
        if db.settingsUI.lastAddonID ~= id then db.settingsUI.lastAddonID = id end
    end
    if changed then ui.detailScroll:SetVerticalScroll(0) end
    Sidebar()
    BindDetails()
end

Refresh = function()
    ui.entries = {}
    ui.activeModules = {}
    for id, provider in pairs(providers) do
        local module = ActiveModule(id)
        if module and not provider.nativeOnly then
            ui.activeModules[id] = module
            ui.entries[#ui.entries+1] = {id = id, label = provider.label}
        end
    end
    table.sort(ui.entries, function(a, b) return a.label:lower() < b.label:lower()
        or a.label:lower() == b.label:lower() and a.id < b.id end)
    local db = EUIAddonSkinsDB and EUIAddonSkinsDB.settingsUI
    local saved = type(db) == "table" and db.lastAddonID
    local id = ui.activeModules[requested] and requested
        or ui.activeModules[ui.selected] and ui.selected
        or ui.activeModules[saved] and saved
        or ui.entries[1] and ui.entries[1].id
    requested = nil
    Select(id)
end

local function Layout()
    local root = ui.root
    local w, h = root:GetWidth(), root:GetHeight()
    if w <= 0 or h <= 0 then w, h = 600, 450 end
    if ui.width == w and ui.height == h then return end
    ui.width, ui.height = w, h
    local narrow = w < 480
    local left = narrow and w - 36 or 170
    local listHeight = narrow and 76 or math.max(25, h - 107)
    local detailX, detailY = narrow and 12 or left + 38, narrow and 164 or 38
    Place(ui.legacy, root, w - 137, narrow and math.max(30, h - 32) or 8, 125, 23)
    Place(ui.search, root, 14, 52, math.max(45, left - 32), 22)
    Place(ui.clearSearch, root, left - 12, 52, 22, 22)
    Place(ui.listScroll, root, 12, 80, math.max(70, left), listHeight)
    Place(ui.detailScroll, root, detailX, detailY, math.max(100, w - detailX - 33), math.max(30, h - detailY - (narrow and 40 or 18)))
    ui.listWidth = math.max(70, left - 5)
    ui.detailWidth = math.max(100, w - detailX - 38)
    ui.listContent:SetWidth(ui.listWidth)
    ui.detailContent:SetWidth(ui.detailWidth)
    ui.divider:ClearAllPoints()
    ui.divider:SetPoint("TOPLEFT", root, "TOPLEFT", left + 30, -38)
    ui.divider:SetSize(1, math.max(1, h - 56))
    ui.divider:SetShown(not narrow)
end

local function Build(root)
    -- The native Settings canvas supplies the backdrop, as on the legacy page.
    local name = Text(root, "GameFontNormalLarge")
    name:SetPoint("TOPLEFT", root, "TOPLEFT", 12, -10); name:SetText("EUI AddonSkins")
    local legacy = Button(root)
    ui.legacy = legacy
    legacy.label:SetText("Legacy options")
    legacy:SetScript("OnClick", function() if not Combat() then ns.OpenLegacyAddonSettings() end end)
    ui.search = CreateFrame("EditBox", "EUIAddonSkinsSearch", root, "InputBoxTemplate")
    ui.search:SetAutoFocus(false)
    ui.clearSearch = Button(root)
    ui.clearSearch.label:SetText("×")
    ui.clearSearch:SetScript("OnClick", function() ui.search:SetText(""); ui.search:ClearFocus() end)
    local searchLabel = Text(root, "GameFontHighlightSmall")
    searchLabel:SetPoint("BOTTOMLEFT", ui.search, "TOPLEFT", 0, 3); searchLabel:SetText("Search addons")
    ui.search:SetScript("OnTextChanged", function() if ui.open and not ui.updating then Sidebar() end end)
    ui.search:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus() end)
    ui.search:SetScript("OnEnterPressed", function(self)
        if ui.open and ui.firstMatch then Select(ui.firstMatch, true) end
        self:ClearFocus()
    end)
    ui.listScroll, ui.listContent = Scroll(root, "EUIAddonSkinsSidebarScroll")
    ui.detailScroll, ui.detailContent = Scroll(root, "EUIAddonSkinsOptionsScroll")
    ui.detailScroll:HookScript("OnVerticalScroll", CloseDropdown)
    ui.heading = Text(ui.detailContent, "GameFontNormalLarge")
    ui.heading:SetPoint("TOPLEFT", ui.detailContent, "TOPLEFT", 0, -2)
    ui.heading:SetWordWrap(true)
    ui.notice = Text(ui.detailContent, "GameFontHighlightSmall")
    ui.notice:SetWordWrap(true)
    ui.empty = Text(ui.listContent, "GameFontHighlightSmall")
    ui.empty:SetPoint("TOPLEFT", ui.listContent, "TOPLEFT", 5, -5)
    ui.divider = root:CreateTexture(nil, "ARTWORK")
    ui.divider:SetColorTexture(0.54, 0.58, 0.62, 0.24)
    ui.built = true
    root:SetScript("OnSizeChanged", function()
        if not ui.open then return end
        Layout(); Sidebar(); BindDetails()
    end)
end

function ns.SettingsPreferenceChanged(id, key)
    if ns.PluginSettingsChanged then ns.PluginSettingsChanged(false, key == "style" or key == nil) end
    if not ui or not ui.open or ui.updating or ui.selected ~= id then return end
    ui.updating = true
    for _, pool in pairs(ui.pools) do
        for _, row in ipairs(pool) do
            if row.option and (not key or row.option.key == key or row.option.dependsOn == key) then SyncRow(row) end
        end
    end
    ui.updating = false
end

function ns.SupportsAddonSettingsCanvas()
    return Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory and Settings.OpenToCategory
end

local function RegisterCanvas()
    if category or not ns.SupportsAddonSettingsCanvas() then return end
    local root = CreateFrame("Frame", "EUIAddonSkinsSettingsCanvas", UIParent)
    root.name = "EUI AddonSkins"
    root:Hide()
    ui = {root=root, pools={toggle={},choice={},dropdown={},slider={},action={}}, entries={}, buttons={}}
    root:SetScript("OnShow", function()
        if ui.open then return end
        if not ui.built then Build(root) end
        Layout()
        ui.open = true
        root:RegisterEvent("PLAYER_REGEN_DISABLED")
        root:RegisterEvent("PLAYER_REGEN_ENABLED")
        root:RegisterEvent("UI_SCALE_CHANGED")
        Refresh()
    end)
    root:SetScript("OnHide", function()
        if not ui.open then return end
        ui.open = false
        CloseDropdown()
        root:UnregisterAllEvents()
        ui.search:ClearFocus(); ui.search:SetText("")
        for _, pool in pairs(ui.pools) do
            for _, row in ipairs(pool) do row.option, row.id = nil, nil end
        end
    end)
    root:SetScript("OnEvent", function(_, event)
        if not ui.open then return end
        if event == "UI_SCALE_CHANGED" then Layout() end
        Refresh()
    end)
    category = Settings.RegisterCanvasLayoutCategory(root, root.name)
    Settings.RegisterAddOnCategory(category)
end

function ns.OpenAddonSettings(id)
    if Combat() then return false end
    if ns.OpenPluginSettings and ns.OpenPluginSettings(id) then return true end
    return ns.OpenFallbackAddonSettings(id)
end

function ns.OpenFallbackAddonSettings(id)
    if id and providers[id] and providers[id].nativeOnly then return false end
    if not ns.SupportsAddonSettingsCanvas() or id and not ActiveModule(id) then return false end
    RegisterCanvas()
    if not category then return false end
    requested = id
    if ui.open and id then Refresh() end
    Settings.OpenToCategory(category:GetID())
    return true
end

local function Toggle(key, label, description, get, set)
    return {kind="toggle", key=key, label=label, description=description,
        get=function() return get(key) end, set=function(value) set(key, value) end}
end
ns.RegisterSettingsProvider("Details", {label="Details!", options={
    Toggle("menus", "Skin menus and options", "Styles Details! dialogs and dropdowns. Reload after changing.", ns.ReadDetailsSetting, ns.SetDetailsSetting),
    Toggle("meter", "Legacy Details! Styling", "Older automatic meter styling. Select the native Addonskins EUI skin separately in Details! > Options > Skins > Skin Selection.", ns.ReadDetailsSetting, ns.SetDetailsSetting),
    Toggle("tiny", "Style Tiny Threat", "Styles Tiny Threat independently of other Details! meters.", ns.ReadDetailsSetting, ns.SetDetailsSetting),
}})
ns.RegisterSettingsProvider("RXPGuides", {label="RestedXP", options={
    Toggle("arrow", "Skin navigation arrow", "Turn off to restore RestedXP's original arrow. Separate from guide style and opacity.", ns.ReadRXPSetting, ns.SetRXPSetting),
}})

-- Appearance providers delegate to the active adapter.
local function Handler(id)
    -- The open fallback canvas already resolved eligibility. Reuse that adapter
    -- only for the same ID; native pages must never inherit another selection.
    local module = ui and ui.open and ui.module
    if not module or module.id ~= id then module = ActiveModule(id) end
    return module and module.settingsAppearance
end

-- Both frontends share provider metadata, availability gates and adapter setters.
function ns.GetAddonSettingsProviders() return providers end
ns.GetActiveSettingsModule = ActiveModule

local function Appearance(id, kind, key, label, description)
    local option = {kind=kind, key=key, label=label, description=description}
    option.enabled = function() return Handler(id) ~= nil end
    option.get = function()
        local handler = Handler(id)
        if handler then return handler.get(key) end
    end
    option.set = function(value) Handler(id).set(key, value) end
    if kind == "slider" then option.min, option.max, option.step, option.unit = 0, 100, 1, "%" end
    return option
end

local function Reset(id, description)
    local option = Appearance(id, "action", "reset", "Reset Skin Settings", description)
    option.buttonLabel = "Reset"
    option.run = function() Handler(id).reset() end
    return option
end

local function ForeverAvailable()
    return _G.EllesmereUI and _G.EllesmereUI.IS_FOREVER == true
end

local function SkinStyle(id, available, unsupportedText)
    local option = Appearance(id, "dropdown", "style", "Skin Style")
    option.values = {
        {value="auto", label="Automatic"},
        {value="standard", label="EUI Standard"},
        {value="forever", label="EUI Forever", available=available},
    }
    option.status = function()
        local handler = Handler(id)
        if not handler then return "The effective style is available when the skin is active." end
        local text = "Effective: " .. handler.effectiveStyle()
        local supported = handler.supportsForever or available
        if option.get() == "forever" and supported and not supported() then return text .. ". " .. unsupportedText end
        return text
    end
    return option
end
local style = SkinStyle("RXPGuides", ForeverAvailable, "The saved EUI Forever choice requires the Forever client.")
local rxp = providers.RXPGuides
local rxpOpacity = Appearance("RXPGuides", "slider", "opacity", "Background Opacity", "Changes the guide background while leaving text and controls visible.")
rxpOpacity.dependsOn = "style"
table.insert(rxp.options, 1, rxpOpacity)
table.insert(rxp.options, 1, style)
rxp.reset = Reset("RXPGuides", "Resets guide style and opacity. Keeps the navigation arrow setting.")

ns.RegisterSettingsProvider("AllTheThings", {label="AllTheThings", options={
    Appearance("AllTheThings", "slider", "opacity", "Background Opacity", "Changes the window background without fading text or icons."),
}})
ns.RegisterSettingsProvider("RareScanner", {label="RareScanner", options={
    Appearance("RareScanner", "slider", "opacity", "Background Opacity", "Changes the alert and navigation button backgrounds."),
}})

local kiwiSource = Appearance("KiwiFarm", "choice", "opacitySource", "Background Opacity Source", "Follow KiwiFarm's opacity or set it here.")
kiwiSource.values = {{value="native", label="KiwiFarm"}, {value="custom", label="Custom"}}
kiwiSource.dependsOn = "backgroundOpacity"
local kiwiOpacity = Appearance("KiwiFarm", "slider", "backgroundOpacity", "Background Opacity")
kiwiOpacity.enabled = function() return kiwiSource.get() == "custom" end
local kiwiTreatment = Appearance("KiwiFarm", "choice", "backgroundStyle", "Background Style")
kiwiTreatment.values = {{value="soft", label="Soft highlight"}, {value="flat", label="Flat charcoal"}}
ns.RegisterSettingsProvider("KiwiFarm", {label="KiwiFarm",
    ready=function(module) return module.settingsAppearance ~= nil end, options={
    kiwiTreatment,
    Appearance("KiwiFarm", "toggle", "useEUIFont", "Use EUI Font", "Applies to KiwiFarm statistics. Turn off to restore the original font and outline."),
    kiwiSource,
    kiwiOpacity,
    Appearance("KiwiFarm", "slider", "menuOpacity", "Menu Background Opacity"),
    Appearance("KiwiFarm", "toggle", "accent", "Show Accent Line"),
}, reset=Reset("KiwiFarm", "Restores KiwiFarm's AddonSkins appearance defaults.")})

local spyReset = Reset("Spy", "Restores Spy's AddonSkins style and opacity. Keeps native Spy settings.")
spyReset.label = "Reset Appearance"
ns.RegisterSettingsProvider("Spy", {label="Spy", options={
    SkinStyle("Spy", function()
        local handler = Handler("Spy")
        return handler and handler.supportsForever()
    end, "EUI Forever rendering is unavailable on this client or EUI version."),
    Appearance("Spy", "slider", "opacity", "Background Opacity", "Changes only the Forever decorative background. Spy controls its own bar textures and window fading."),
}, reset=spyReset})

-- DBM keeps its original side panel on clients without the Plugin API.
-- Native-only controls are not passed to the older canvas renderer.
local dbmOptions = {}
local function DBMOption(kind, key, label, section, min, max, step)
    local option = Appearance("DBM", kind, key, label)
    option.section = section
    if kind == "slider" then option.min, option.max, option.step, option.unit = min, max, step, "" end
    dbmOptions[#dbmOptions + 1] = option
    return option
end
for _, entry in ipairs({{"small", "Small Bars"}, {"huge", "Big Bars"}}) do
    local prefix, section = entry[1], entry[2]
    DBMOption("toggle", prefix .. "Enabled", "Style bars", section)
    local layout = DBMOption("dropdown", prefix .. "Layout", "Layout", section)
    layout.values = {{value="strip", label="Name above progress"}, {value="fill", label="Name over progress"}}
    local colour = DBMOption("dropdown", prefix .. "Colour", "Progress colour", section)
    colour.values = {{value="category", label="DBM category colours"}, {value="accent", label="Accent colour"}}
    DBMOption("slider", prefix .. "Opacity", "Background opacity (0–1)", section, 0, 1, 0.01)
    DBMOption("toggle", prefix .. "Border", "Accent border", section)
end
DBMOption("toggle", "hugeGlyphs", "Use custom mechanic icons", "Mechanic Icons")
DBMOption("slider", "hugeIconScale", "Mechanic icon scale", "Mechanic Icons", 0.5, 2.5, 0.05)
DBMOption("toggle", "hugeIconAccent", "Use accent colour", "Mechanic Icons")
for _, option in ipairs(dbmOptions) do
    local prefix = option.key:match("^(small)") or option.key:match("^(huge)")
    if prefix and option.key ~= prefix .. "Enabled" then
        local key = option.key
        option.enabled = function()
            local h = Handler("DBM")
            return h and h.get(prefix .. "Enabled") and (key ~= "hugeIconAccent" or h.get("hugeGlyphs"))
        end
    end
end
local dbmColour = DBMOption("colorpicker", "hugeIconColour", "Custom icon colour", "Mechanic Icons")
dbmColour.get = function()
    local h = Handler("DBM")
    if h then return h.get("hugeIconR"), h.get("hugeIconG"), h.get("hugeIconB") end
    return 1, 1, 1
end
dbmColour.set = function(...) Handler("DBM").setIconColour(...) end
dbmColour.enabled = function()
    local h = Handler("DBM")
    return h and h.get("hugeEnabled") and h.get("hugeGlyphs") and not h.get("hugeIconAccent")
end
for _, entry in ipairs({{"rangeOpacity", "Text range background"}, {"radarOpacity", "Radar background"}, {"infoOpacity", "Info background"}}) do
    DBMOption("slider", entry[1], entry[2] .. " (0–1)", "Frames", 0, 1, 0.01)
end
local preview = DBMOption("action", "preview", "Preview DBM bars", "Preview")
preview.buttonLabel = "Preview"
preview.enabled = function()
    local h = Handler("DBM")
    return h and h.canPreview and h.canPreview() or false
end
preview.description = "Uses DBM\'s native bar preview. Unavailable in DBM builds without DemoMode; never runs in combat."
preview.run = function() Handler("DBM").preview() end
ns.RegisterSettingsProvider("DBM", {label="Deadly Boss Mods", nativeOnly=true,
    ready=function(module) return module.settingsAppearance ~= nil end,
    options=dbmOptions, reset=Reset("DBM", "Restores the existing DBM skin appearance defaults. Native DBM settings are unchanged.")})

local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    RegisterCanvas()
end)

-- Independent SPF tracker cosmetics; Nearby Services has no dependency on these preferences.
local trackerEnabled = Appearance("ShortestPathForeverTracker", "toggle", "enabled", "Skin Journey Tracker", "Styles only SPF's tracker section. Native journeys and Nearby Services are unchanged.")
local trackerOpacity = Appearance("ShortestPathForeverTracker", "slider", "opacity", "Background Opacity", "Changes only the Journey Tracker background. Text and icons keep their native opacity.")
trackerOpacity.dependsOn = "enabled"
trackerOpacity.enabled = function() return trackerEnabled.get() == true end
ns.RegisterSettingsProvider("ShortestPathForeverTracker", {label="SPF Journey Tracker",
    ready=function(module) return module.settingsAppearance ~= nil end,
    options={trackerEnabled, trackerOpacity}})

-- Compass preferences never write SPF's independent compass settings.
local compassEnabled = Appearance("ShortestPathForeverCompass", "toggle", "enabled", "Skin Compass", "EUI typography and cardinal accents only. Direction Arrow remains native.")
local compassOpacity = Appearance("ShortestPathForeverCompass", "slider", "opacity", "Background Opacity", "Independent EUI compass fill; 0% by default. SPF's native background remains independent.")
compassOpacity.dependsOn = "enabled"
compassOpacity.enabled = function() return compassEnabled.get() == true end
ns.RegisterSettingsProvider("ShortestPathForeverCompass", {label="SPF Compass",
    ready=function(module) return module.settingsAppearance ~= nil end,
    options={compassEnabled, compassOpacity}})

-- Source-owned utility windows share only their decorative opacity.
local utilityOpacity = Appearance("ShortestPathForeverUtilities", "slider", "opacity", "Window Background Opacity",
    "Changes Journey Stops and Farming window fills only; native actions, text and selection remain unchanged.")
local function UtilityOpen(command,label)
    local option={kind="action",key="open_"..command,label=label,buttonLabel="Open",
        description="Opens SPF's native window. For a first opening through a map menu, run /euiskins refresh if styling is not yet attached."}
    option.enabled=function() local h=Handler("ShortestPathForeverUtilities");return h and h.canOpen() end
    option.run=function() local h=Handler("ShortestPathForeverUtilities");if h then h.open(command) end end
    return option
end
ns.RegisterSettingsProvider("ShortestPathForeverUtilities", {label="SPF Utility Windows",
    ready=function(module) return module.settingsAppearance~=nil end,
    options={utilityOpacity,UtilityOpen("stops","Open Journey Stops"),UtilityOpen("farm","Open Farming")}})
