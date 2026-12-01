local inventory = {frames=0,textures=0,fontstrings=0,hooks=0}
-- Native-control fixtures: actions, geometry, status colours, redraws and reuse.
local enabled, combat, accent, timers, events = true, false, 0.4, {}, {}
local ns = {IsEnabled = function() return enabled end, AttachAccent = function(_, f) f.accent = true end}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
InCombatLockdown = function() return combat end
geterrorhandler = function() return function(e) error(debug.traceback(e, 2)) end end
hooksecurefunc = function(object, name, callback)
    inventory.hooks = inventory.hooks + 1
    local original = object[name]
    object[name] = function(...)
        local values = table.pack(original(...)); callback(...); return table.unpack(values, 1, values.n)
    end
end
local function texture(kind, parent)
    local key = kind == 'FontString' and 'fontstrings' or 'textures'; inventory[key] = inventory[key] + 1
    local t = {kind = kind or 'Texture', alpha = 1, path = 'native', parent = parent, points = {}}
    function t:GetObjectType() return self.kind end
    function t:GetTexture() return self.path end
    function t:SetTexture(v) self.path = v; self.textureWrites = (self.textureWrites or 0) + 1 end
    function t:GetAlpha() return self.alpha end
    function t:SetAlpha(v) self.alpha = v end
    function t:GetDrawLayer() return self.layer or 'ARTWORK' end
    function t:SetColorTexture(...) self.color = {...}; self.path = 'solid' end
    function t:SetGradientAlpha(...) self.gradient = {...} end
    function t:SetVertexColor(...) self.color = {...} end
    function t:SetPoint(...) self.points[#self.points + 1] = {...} end
    function t:SetAllPoints(anchor) self.anchor = anchor end
    function t:ClearAllPoints() self.points = {} end
    function t:SetShown(v) self.shown = v end
    function t:IsShown() return self.shown ~= false end
    function t:GetVertexColor() return table.unpack(self.color or {1, 1, 1, 1}) end
    function t:SetSize(w, h) self.width, self.height = w, h end
    function t:SetHeight(h) self.height = h end
    function t:SetWidth(w) self.width = w end
    function t:GetStringWidth() return #(self.text or "") * 5 end
    function t:SetTexCoord(...) self.crop = {...} end
    function t:GetTexCoord() return table.unpack(self.crop or {0, 1, 0, 1}) end
    function t:GetNumMaskTextures() return self.masked and 1 or 0 end
    function t:SetText(s) assert(self.font, "FontString:SetText(): Font not set"); self.text = s end
    function t:GetFont() return self.font, self.font and 12, '' end
    function t:SetFont(v) self.font = v; self.fontWrites = (self.fontWrites or 0) + 1 end
    function t:SetFontObject(v) self.font = v end
    function t:SetTextColor(...) self.textColor = {...} end
    function t:GetTextColor() return table.unpack(self.textColor or {1, 1, 1, 1}) end
    function t:GetParent() return self.parent end
    return t
end
local function frame(kind, name, parent)
    inventory.frames = inventory.frames + 1
    local f = {kind = kind or 'Frame', name = name, parent = parent, regions = {}, children = {}, hooks = {}}
    function f:GetObjectType() return self.kind end
    function f:SetPoint(...)
        local point = {...}
        local function Depends(region, target, visited)
            if region == target then return true end
            if type(region) ~= 'table' or visited[region] then return false end
            visited[region] = true
            for _, anchor in ipairs(region.points or {}) do
                if Depends(anchor[2], target, visited) then return true end
            end
            return false
        end
        assert(not Depends(point[2], self, {}), 'Cannot anchor to a region dependent on it')
        self.points = self.points or {}; self.points[#self.points + 1] = point
    end
    function f:ClearAllPoints() self.points = {} end
    function f:SetSize(w, h)
        local changed = self.width ~= w or self.height ~= h; self.width, self.height = w, h
        if changed and self.hooks.OnSizeChanged then self.hooks.OnSizeChanged(self, w, h) end
    end
    function f:SetWidth(w)
        local changed = self.width ~= w; self.width = w
        if changed and self.hooks.OnSizeChanged then self.hooks.OnSizeChanged(self, w, self.height or 24) end
    end
    function f:GetID() return self.id end
    function f:IsShown() return not self.hidden end
    function f:IsEnabled() return not self.disabled end
    function f:Enable() self.disabled = false end
    function f:Disable() self.disabled = true end
    function f:SetChecked(v) self.checked = v end
    function f:GetChecked() return self.checked end
    function f:GetName() return self.name end
    function f:GetParent() return self.parent end
    function f:IsForbidden() return self.forbidden end
    function f:IsProtected() return self.protected end
    function f:GetChildren() return table.unpack(self.children) end
    function f:GetRegions() return table.unpack(self.regions) end
    function f:HookScript(event, fn) local old = self.hooks[event]; self.hooks[event] = function(...) if old then old(...) end; fn(...) end end
    function f:RegisterEvent(e) self.events = self.events or {}; self.events[e] = true end
    function f:SetScript(e, fn) self.hooks[e] = fn end
    function f:GetScript(e) return self.hooks[e] end
    function f:GetBackdrop() return self.backdrop end
    function f:SetBackdrop(b) assert(not combat); self.backdrop = b; self.color, self.border = {0, 0, 0, 1}, {0, 0, 0, 1} end
    function f:GetBackdropColor() return table.unpack(self.color or {1, 1, 1, 1}) end
    function f:GetBackdropBorderColor() return table.unpack(self.border or {1, 1, 1, 1}) end
    function f:SetBackdropColor(...) self.color = {...} end
    function f:SetBackdropBorderColor(...) self.border = {...} end
    function f:CreateTexture() local t = texture(nil, self); self.regions[#self.regions + 1] = t; return t end
    function f:CreateFontString(_, _, template) local t = texture('FontString', self); t.font = template; self.regions[#self.regions + 1] = t; return t end
    function f:GetNormalTexture() return self.normal end
    function f:GetLeft() return self.left end
    function f:GetRight() return self.left and self.left + self:GetWidth() end
    function f:GetEffectiveScale() return self.effectiveScale or 1 end
    function f:GetWidth() return self.width or 24 end
    function f:GetHeight() return self.height or 24 end
    function f:GetFontString() return self.label end
    if parent then parent.children[#parent.children + 1] = f end
    if name then _G[name] = f end
    return f
end
CreateFrame = function(kind, name, parent) local f = frame(kind, name, parent); events[#events + 1] = f; return f end
local auditButtonCalls, auditTabCalls, auditFontCalls = 0, 0, 0
local S = {GetAccentColor = function() return accent, 0.6, 0.7 end}
function S.Font(t, r, g, b) auditFontCalls = auditFontCalls + 1; t:SetFont('eui'); if r then t:SetTextColor(r, g, b) end end
function S.Button(f, keys)
    auditButtonCalls = auditButtonCalls + 1
    local keep = {}; for _, key in ipairs(keys or {}) do keep[f[key] or false] = true end
    for _, t in ipairs(f.regions) do if t.kind == 'Texture' and not keep[t] then t:SetAlpha(0) end end
    f.button = true
end
function S.SquareIcon(t, parent) if t:GetNumMaskTextures() > 0 then return end; t:SetTexCoord(0.08, 0.92, 0.08, 0.92); t.borderParent = parent end
function S.PageButton(f, label) f.glyph = label end
function S.ScrollBar(f) f.scroll = true end
function S.Panel(f, options) f.panel = true; f.panelOptions = options end
function S.Shell(f, options) f.shell = true; f.shellOptions = options end
function S.Tab(f) f.tab = true end
function S.SetTabSelection(f, selected)
    auditTabCalls = auditTabCalls + 1
    f.selected = selected
    if f.euiLabel then f.euiLabel:SetTextColor(1, 1, 1, selected and 1 or 0.5) end
end
function S.CloseButton(f) f.close = true end
function S.Checkbox(f) f.checkbox = true end
function S.EditBox(f, options)
    f.input = true; f.inputOptions = options
    if options.padInput and not f.padded then
        f.padded = true
        if f.points and f.points[1] then f.points[1][4] = (f.points[1][4] or 0) - 6 end
    end
end
function S.Dropdown(f) f.dropdown = true end
function S.FadeNineSlice() end
SetPortraitTexture = function(t) t:SetTexture('player-face') end
assert(loadfile('EUIAddonSkins/Widgets.lua'))('EUIAddonSkins', ns)
local auditScans = setmetatable({}, {__mode = 'k'})
local auditHelper = ns.CreateSkinHelper
ns.CreateSkinHelper = function(...)
    local H = auditHelper(...); local scan = H.Scan
    H.Scan = function(root, ...) auditScans[root] = (auditScans[root] or 0) + 1; return scan(root, ...) end
    return H
end
local auditBaseline = os.getenv('EUI_AUDIT_BASELINE') == '1'

local originalFrame = frame
frame = function(...)
    local f = originalFrame(...)
    function f:Show() self.hidden = false end
    function f:Hide() self.hidden = true end
    function f:GetNumPoints() return #(self.points or {}) end
    function f:GetPoint(i) return table.unpack(self.points[i]) end
    function f:GetFrameLevel() return self.level or 5 end
    function f:SetFrameLevel(level) self.level = level end
    function f:SetAllPoints() end
    function f:EnableMouse(value) self.mouse = value end
    function f:SetHeight(h)
        local changed = self.height ~= h; self.height = h
        if changed and self.hooks.OnSizeChanged then self.hooks.OnSizeChanged(self, self.width or 24, h) end
    end
    return f
end
local function font(parent)
    local t = parent:CreateFontString(nil, 'OVERLAY', 'native')
    t.font, t.size, t.flags = 'native', 12, ''
    function t:GetFont() return self.font, self.size, self.flags end
    function t:SetFont(path, size, flags) self.font, self.size, self.flags = path, size or self.size, flags or ''; self.writes = (self.writes or 0) + 1 end
    return t
end
-- DF completes some sections from delayed native builders. Keep the source
-- signatures and multiple returns; foreign framework users remain untouched.
DetailsFramework = {}
function DetailsFramework:BuildMenu(parent)
    parent.builtLabel = parent.builtLabel or font(parent)
    parent.builtLabel:SetFont('native-delayed-font', 12, '')
    if not parent.builtControl then
        parent.builtControl = frame('Button', nil, parent)
        parent.builtControl.MyObject = {type = 'switch', checked_texture = parent.builtControl:CreateTexture()}
    end
    return parent, nil, 'build-native'
end
function DetailsFramework:BuildMenuVolatile(parent)
    return self:BuildMenu(parent)
end
UIParent = frame()
local settingsRegistered, openedCategory = 0
Settings = {
    RegisterCanvasLayoutCategory = function(panel) settingsRegistered = settingsRegistered + 1; return {GetID = function() return 123 end} end,
    RegisterAddOnCategory = function() end,
    OpenToCategory = function(id) openedCategory = id end,
}
S.GetFont = function() return 'eui', '' end
S.GetPanelColor = function() return 0.03, 0.03, 0.03, 0.95 end
S.OnLooksChanged = function(fn) S.looks = fn end
local modules = {}
function ns.RegisterModule(id, _, available, install) modules[id] = {available = available, install = install} end
assert(loadfile('EUIAddonSkins/Scoped.lua'))('EUIAddonSkins', ns)
Details = nil
EUIAddonSkinsDB = nil; EllesmereUIDB = nil
assert(loadfile('EUIAddonSkins/MeterStyle.lua'))('EUIAddonSkins', ns)
assert(loadfile('EUIAddonSkins/DetailsNative.lua'))('EUIAddonSkins', ns)
assert(loadfile('EUIAddonSkins/DetailsLayout.lua'))('EUIAddonSkins', ns)
assert(loadfile('EUIAddonSkins/DetailsSettings.lua'))('EUIAddonSkins', ns)
assert(ns.DetailsSettings().meter == false and ns.DetailsSettings().menus == true, 'meter matching must be opt-in')
assert(loadfile('EUIAddonSkins/Skins/Details.lua'))('EUIAddonSkins', ns)
assert(not modules.Details.available(), 'Details must remain optional')
local function flush()
    local rounds = 0
    while #timers > 0 do local batch = timers; timers = {}; for _, fn in ipairs(batch) do fn() end; rounds = rounds + 1; assert(rounds < 12, 'refresh loop') end
end
C_AddOns = {IsAddOnLoaded = function(name) return name == 'EllesmereUIDamageMeters' end}
local nextInstanceId = 0
local function instance()
    nextInstanceId = nextInstanceId + 1
    local obj = {meu_id = nextInstanceId, baseframe = frame(), row_info = {height = 24, space = {between = 0}, texture = 'native', textR_show_data = {true, true, true}, textR_bracket = '[', textR_separator = ',', textR_enable_custom_text = true}, barras = {}, position = {x = 100, y = 200}, segment = 3}
    obj.baseframe.titleBar = frame('Frame', nil, obj.baseframe); obj.baseframe.titleBar.texture = obj.baseframe.titleBar:CreateTexture()
    obj.baseframe.cabecalho = {ball = obj.baseframe:CreateTexture(), fechar = frame('Button', nil, obj.baseframe)}
    obj.baseframe:SetSize(340, 160)
    obj.use_multi_fontstrings = true
    obj.baseframe.titleBar:Hide()
    obj.nativeTitle = font(obj.baseframe); obj.nativeTitle:SetText('00:06 Damage Done')
    obj.baseframe.lock_button = frame('Button', nil, obj.baseframe); obj.baseframe.lock_button.label = font(obj.baseframe.lock_button)
    obj.baseframe.resize_direita = frame('Button', nil, obj.baseframe); obj.baseframe.resize_direita.texture = obj.baseframe.resize_direita:CreateTexture()
    for _, key in ipairs({'modo_selecao', 'segmento', 'atributo', 'report', 'reset', 'fechar'}) do
        local b = key == 'fechar' and obj.baseframe.cabecalho.fechar or frame('Button', nil, obj.baseframe)
        obj.baseframe.cabecalho[key] = key == 'fechar' and b or {widget = b}
        b.normal = b:CreateTexture(); b:SetPoint('BOTTOMRIGHT', obj.baseframe, 'TOPRIGHT', 5, -6)
        -- Details can fade the button itself while its mouse scripts remain live.
        b.alpha = key == 'reset' and 1 or 0
        b.hooks.OnClick = function() return key .. '-native' end
    end
    obj.baseframe.cabecalho.fechar.action = function() return 'close-native' end
    obj.bgdisplay = frame(); obj.attribute_text = font(obj.baseframe)
    return setmetatable(obj, {__index = Details})
end
local callbacks, setterCalls = {}, 0
Details = {
    GetTitleBarFontString = function(self) return {widget = self.nativeTitle} end,
    GetInstanceAttributeText = function() return 'Damage Done' end,
    ToolbarMenuSetButtons = function(self, size, side)
        self.menu_icons_size, self.menu_anchor = size, {side = side}
        local prior = self.baseframe
        local keys = {'modo_selecao', 'segmento', 'atributo', 'report', 'reset', 'fechar'}
        for i, key in ipairs(keys) do
            local control = self.baseframe.cabecalho[key]
            local button = control.widget or control
            local point = side == 1 and 'LEFT' or 'RIGHT'
            button:ClearAllPoints(); button:SetPoint(point, prior, point, 0, 0)
            button:SetSize(16 * size, 16 * size)
            button:SetFrameLevel(4)
            button.left = side == 1 and (i - 1) * (16 * size) or self.baseframe:GetWidth() - i * (16 * size)
            prior = button
        end
        return 'native-toolbar'
    end,
    GetShowingCombat = function(self) return {GetCombatTime = function() return self.elapsed or 6 end} end,
    SetTitleBarText = function() return 'title-native' end,
    SetMode = function(self, mode) self.modo = mode; return 'mode-native' end,
    SetDisplay = function() return 'display-native', nil, 3 end,
    RefreshMainWindow = function() return 'refresh-native' end,
    SetMenuOwner = function(_, owner) GameCooltip:SetHost(owner); return 'owner-native' end,
    SetBarRightTextSettings = function(self, total, ps, percent, bracket, sep)
        self.row_info.textR_show_data = {total, ps, percent}; self.row_info.textR_bracket = bracket; self.row_info.textR_separator = sep
    end,
    CreateEventListener = function() return {RegisterEvent = function(_, event, fn) assert(not callbacks[event]); callbacks[event] = fn end} end,
    GetAllInstances = function() return Details.instances end,
    InstanceRefreshRows = function() return 'rows-native' end,
    SetBarSettings = function(self, height, textureName, _, _, _, _, _, _, _, _, spacing)
        setterCalls = setterCalls + 1; self.row_info.height = height; self.row_info.space.between = spacing; self.row_info.texture = textureName
        self:InstanceRefreshRows()
    end,
    OpenOptionsWindow = function() DetailsOptionsWindow = frame('Frame', 'DetailsOptionsWindow'); return 'options-native' end,
    ChangeSkin = function() return 'skin-native' end,
    ApplyProfile = function() return 'profile-native' end,
}
-- Source-shaped native raid-plugin menu: Cooltip injects Host as self.
Details.RaidTables = {IsAvailable = function(_, id, host) return id == 'compare' or id == 'vanguard' end}
function Details.RaidTables:switch(fixed, id, host)
    local fromMenu = not self
    self = self or Details.RaidTables
    assert(self:IsAvailable(id, host))
    host.selectedPlugin = id
    if fromMenu then GameCooltip:ExecFunc(host.baseframe.cabecalho.atributo.widget) end
    return 'switch-native', fixed, nil, 'tail-native'
end
local unrelatedAction = function() return 'unrelated-native' end
function Details:MontaRaidOption(host)
    GameCooltip.FunctionsTableMain = {unrelatedAction, self.RaidTables.switch, self.RaidTables.switch}
    GameCooltip.ParametersTableMain = {{}, {'compare', host}, {'vanguard', host}}
    return 'raid-menu-native'
end
Details.instances = {instance()}
local meter = Details.instances[1]
local function row()
    local r = frame('Button'); r.statusbar = frame('StatusBar', nil, r); r.textura = r.statusbar:CreateTexture()
    r.statusbar.SetStatusBarTexture = function(self, path) self.fill = path end
    r.statusbar.value, r.statusbar.classColour = 937, {0.3, 0.7, 1}
    r.lineText1, r.lineText4 = font(r), font(r)
    r.lineText1:SetTextColor(0.3, 0.7, 1, 0.8)
    r.icone_classe = r:CreateTexture(); r.icone_classe.crop = {0.25, 0.5, 0.5, 0.75}
    r.action = function() return 'breakdown-native' end
    return r
end
meter.barras[1] = row()
local media = {Register = function(self, kind, name, path) self[kind] = {name, path} end}
LibStub = function(name) if name == 'LibSharedMedia-3.0' then return media end end
_EDM_DB = {profile = {dm = {barHeight = 18, barSpacing = 2, barTexture = 'test', leftFontSize = 11, rightFontSize = 10, bgAlpha = 0.7}}}
_EDM_BarTextures = {test = 'eui-bar'}
EllesmereUI = {GetFontPath = function() return 'eui-meter-font' end, GetFontOutlineFlag = function() return 'OUTLINE' end}
local tip1, tip2 = frame(), frame()
local secretWidth = setmetatable({}, {__div = function() error('attempt to divide secret tooltip width') end})
local fadeFrame = function(_, tip, state)
    assert(state == 1)
    tip.hidden, tip.faded, tip.fading_out, tip.fading_in = true, true, false, false
    tip:SetAlpha(0)
    tip:Hide()
end
local backdropFixture
local extractedSource = os.getenv('DETAILS_COOLTIP_SOURCE_FIXTURE')
if extractedSource then fadeFrame, backdropFixture = assert(loadfile(extractedSource))() end
local backdropCalls = 0
for _, f in ipairs({tip1, tip2}) do
    f:SetBackdrop({bgFile = 'native-tooltip'}); f:SetBackdropColor(0.2, 0.2, 0.2, 1); f:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
    local line = frame(); f.Lines = {line}; local bar = frame('StatusBar', nil, line); line.leftText = font(bar); line.rightText = font(bar)
    f.HaveRoundedCorners = true
    function f:EnableRoundedCorners() self.disabled = false end
    function f:DisableRoundedCorners() self.disabled = true end
    local setBackdrop, nativeHide = f.SetBackdrop, f.Hide
    function f:SetBackdrop(info)
        backdropCalls = backdropCalls + 1
        if info and self.secretWidth then
            if backdropFixture then backdropFixture(self) end
            error('attempt to divide secret tooltip width')
        end
        setBackdrop(self, info)
    end
    function f:SetAlpha(alpha) self.alpha = alpha end
    function f:GetAlpha() return self.alpha end
    function f:GetWidth() return self.secretWidth or 220 end
    function f:GetEffectiveScale() return 1 end
    function f:GetEdgeSize() return 1 end
    function f:Hide()
        nativeHide(self)
        if self.hooks.OnHide then self.hooks.OnHide(self) end
    end
    f.frameBackgroundTexture, f.gradientTexture = f:CreateTexture(), f:CreateTexture()
    line.background, line.divbar, line.leftIcon = bar:CreateTexture(), line:CreateTexture(), bar:CreateTexture()
    line.divbar:SetAlpha(0.1); line.divbar:SetTexCoord(0.2, 0.8, 0, 0.1)
    line.leftIcon:SetVertexColor(1, 0, 0, 1)
    line.action = function() return 'delete-native' end
end
GameCooltip = {ExecFunc = function(_, host)
    assert(host.CoolTip, 'legacy ExecFunc requires missing CoolTip metadata')
end, entries = {}, Reset = function(self) self.entries = {} end,
    AddLine = function(self, text, right, level) self.entries[#self.entries + 1] = {text = text, right = right, level = level or 1} end,
    AddMenu = function(self, level, action) self.entries[#self.entries].action = action end,
    Hide = function(self)
        self.hidden, self.owner = true, nil
        fadeFrame(nil, self.frame1, 1); fadeFrame(nil, self.frame2, 1)
    end, frame1 = tip1, frame2 = tip2, GetOwner = function(self) return self.owner end,
    SetHost = function(self, owner) self.owner = owner end,
    ShowCooltip = function() return 'menu-native' end, BuildCooltip = function() end,
    BuildTooltip = function() end, BuildTooltipSecondFrame = function() end,
    ShowRoundedCorner = function(self)
        for _, f in ipairs({self.frame1, self.frame2}) do f:EnableRoundedCorners(); f:SetBackdrop(nil) end
    end}
modules.Details.install(S, modules.Details); flush()
assert(setterCalls == 0 and meter.baseframe.cabecalho.ball.alpha == 1, 'default menu-only mode changed the meter')
GameCooltip:SetHost(meter.baseframe.cabecalho.fechar); GameCooltip:ShowCooltip()
assert(tip1.border[1] == 0.055, 'menu-only mode missed a meter popup')
GameCooltip:SetHost(frame())
local settingsPanel = ns.CreateDetailsSettingsPanel()
settingsPanel.meter:SetChecked(true); settingsPanel.meter.hooks.OnClick(settingsPanel.meter); flush()
SlashCmdList.EUIDETAILS(); assert(settingsRegistered == 1 and openedCategory == 123, 'settings panel must register once and be reachable')
assert(setterCalls == 1 and meter.row_info.height == 18 and meter.row_info.space.between == 2)
assert(meter.position.x == 100 and meter.position.y == 200 and meter.segment == 3)
assert(meter.baseframe.cabecalho.ball.alpha == 0 and meter.baseframe.titleBar.height == 22)
assert(meter.baseframe.cabecalho.fechar.action() == 'close-native')
assert(meter.nativeTitle.alpha == 0 and meter.baseframe.lock_button.label.alpha == 0 and meter.baseframe.resize_direita.texture.alpha == 0)
assert(meter.use_multi_fontstrings == false and meter.row_info.textR_show_data[3] == false and meter.row_info.textR_bracket == '(')
local ownHeader
for _, f in ipairs(meter.baseframe.children) do if f.regions[1] and f.regions[1].text == 'Damage Done' then ownHeader = f end end
assert(ownHeader and not ownHeader.hidden and ownHeader.regions[2].text == ' (0:06)', 'independent header/timer missing')
local icons = {}
for _, key in ipairs({'modo_selecao', 'segmento', 'atributo', 'report', 'reset', 'fechar'}) do
    local value = meter.baseframe.cabecalho[key]
    local button = value.widget or value
    for _, region in ipairs(ownHeader.regions) do
        if region.kind == 'Texture' and region.anchor == button then icons[key] = region end
    end
    assert(icons[key] and icons[key].alpha == 1, 'toolbar icon must render independently of native button alpha: ' .. key)
    assert(not icons[key].width and not icons[key].height, 'header icon has a fixed size: ' .. key)
    button:SetWidth(12); button:SetHeight(12)
    assert(button:GetWidth() == 12 and button:GetHeight() == 12, 'skin changed the native toolbar hit area: ' .. key)
end
local closeButton = meter.baseframe.cabecalho.fechar
closeButton:Hide(); closeButton.hooks.OnHide()
assert(icons.fechar.alpha == 0, 'hidden native button left a floating icon')
closeButton:Show(); closeButton.hooks.OnShow(); flush()
assert(icons.fechar.alpha == 1, 'shown native button did not recover its icon')
assert(meter.baseframe.titleBar.hidden, 'native title-bar visibility should remain unchanged')
assert(meter.baseframe.cabecalho.fechar.normal.alpha == 0 and meter.baseframe.cabecalho.fechar.points[1][1] == 'BOTTOMRIGHT')
assert(meter.baseframe.cabecalho.reset.widget.hooks.OnClick() == 'reset-native', 'toolbar action changed')
meter.elapsed = 65; assert(Details:RefreshMainWindow(meter) == 'refresh-native'); assert(ownHeader.regions[2].text == ' (1:05)')
local secret = {}; issecretvalue = function(v) return v == secret end
meter.elapsed = secret; Details:RefreshMainWindow(meter); assert(ownHeader.regions[2].text == '', 'secret timer must not be formatted')
meter.elapsed = 6; issecretvalue = nil
Details:RefreshMainWindow(meter)
meter.baseframe.left = 0
local artCount, title = #ownHeader.regions, ownHeader.regions[1]
assert(Details.ToolbarMenuSetButtons(meter, 0.75, 1) == 'native-toolbar')
assert(closeButton:GetWidth() == 12 and closeButton.points[1][1] == 'LEFT' and closeButton.level == 4)
assert(icons.fechar.anchor == closeButton and title.points[1][4] == 78, 'left toolbar overlaps the EUI title')
local leftWidth = title.width
assert(meter:ToolbarMenuSetButtons(1.25, 2) == 'native-toolbar')
assert(closeButton:GetWidth() == 20 and closeButton:GetHeight() == 20 and closeButton.points[1][1] == 'RIGHT')
assert(title.points[1][4] == 6 and title.width < leftWidth, 'right toolbar reservation did not follow native geometry')
closeButton.effectiveScale = 0.5
meter:ToolbarMenuSetButtons(1.25, 2)
assert(closeButton:GetEffectiveScale() == 0.5 and icons.fechar.anchor == closeButton)
closeButton.effectiveScale = nil
for _ = 1, 10 do meter:ToolbarMenuSetButtons(1.25, 2) end
assert(#ownHeader.regions == artCount and icons.fechar.textureWrites == 1, 'warm redraw recreated or rewrote icon art')
combat = true
meter:ToolbarMenuSetButtons(0.875, 2)
assert(closeButton:GetWidth() == 14 and closeButton.points[1][1] == 'RIGHT', 'combat deferral intercepted native geometry')
combat = false; flush()
assert(closeButton:GetWidth() == 14 and meter.menu_icons_size == 0.875, 'refresh replaced the native size preference')
local r = meter.barras[1]
assert(r.textura.path == 'eui-bar' and r.lineText1.font == 'eui-meter-font' and r.lineText1.size == 11 and r.lineText4.size == 10)
assert(r.statusbar.value == 937 and r.statusbar.classColour[2] == 0.7 and r.lineText1.textColor[4] == 0.8 and r.icone_classe.crop[1] == 0.25 and r.action() == 'breakdown-native')
local writes = r.lineText1.writes
for _ = 1, 20 do assert(meter:InstanceRefreshRows() == 'rows-native'); modules.Details.refresh(); flush() end
assert(setterCalls == 1 and r.lineText1.writes == writes, 'warm refresh repeated geometry/font writes')
assert(Details:OpenOptionsWindow() == 'options-native' and DetailsOptionsWindow.shellOptions.noBorder)
-- Source-shaped category reset: a page OnShow scan runs before Details applies
-- the final selected template. Styling must be settled when the click returns.
DetailsOptionsWindow.sectionFramesContainer = {}
local originalTab, deferredTabs = S.Tab, {}
S.Tab = function(f)
    originalTab(f)
    if not f.euiLabel then
        f.euiLabel = font(f); deferredTabs[f] = true
        -- Model the actual public EUI Tab helper's next-frame UpdateAllTabs.
        f:HookScript('OnClick', function()
            C_Timer.After(0, function()
                for tab in pairs(deferredTabs) do
                    tab.euiLabel:SetTextColor(1, 1, 1, tab.selected and 1 or 0.5)
                end
            end)
        end)
    end
end
for id = 1, 3 do
    local page = frame('Frame', nil, DetailsOptionsWindow); page:Hide()
    local button = frame('Button', nil, DetailsOptionsWindow); button.label = font(button)
    local widget = {widget = button, type = 'button', icon = button:CreateTexture()}
    button.MyObject, page.sectionButton = widget, widget
    function widget:SetTemplate()
        button:SetBackdrop({bgFile = 'native-category'}); button.nativeSelected = nil
        button.label:SetFont('native-category-font', 12, '')
        button.label:SetAlpha(1)
    end
    function widget:SetIcon() self.icon:SetAlpha(1) end
    button.hooks.OnClick = function() return Details222.OptionsPanel.SelectOptionsSection(id) end
    DetailsOptionsWindow.sectionFramesContainer[id] = page
end
Details222 = {OptionsPanel = {SelectOptionsSection = function(id)
    local pages = DetailsOptionsWindow.sectionFramesContainer
    for _, page in ipairs(pages) do page:Hide(); page.sectionButton:SetTemplate(); page.sectionButton:SetIcon() end
    local page = pages[id]; page:Show()
    if page.hooks.OnShow then page.hooks.OnShow(page) end
    if page.RefreshOptions then page:RefreshOptions() end
    page.sectionButton:SetTemplate(); page.sectionButton:SetIcon()
    return 'section-native'
end}}
modules.Details.refresh(); flush()
for _, id in ipairs({1, 2, 3, 1, 3}) do
    local page = DetailsOptionsWindow.sectionFramesContainer[id]
    assert(Details222.OptionsPanel.SelectOptionsSection(id) == 'section-native', 'category method return changed')
    page.sectionButton.widget.hooks.OnClick()
    for i, section in ipairs(DetailsOptionsWindow.sectionFramesContainer) do
        local button = section.sectionButton.widget
        assert(button.backdrop == nil and button.tab and button.selected == (i == id), 'category styles/selection flashed after native reset')
        assert(section.sectionButton.icon.alpha == 0, 'native category marker returned')
        assert(button.label.alpha == 0, 'native template label overlapped the EUI tab label')
        assert(button.euiLabel.textColor[1] == (i == id and accent or 0.88), 'visible section label missed selection contrast')
    end
    flush()
    assert(page.sectionButton.widget.selected, 'queued scan lost the selected category')
    for i, section in ipairs(DetailsOptionsWindow.sectionFramesContainer) do
        local text = section.sectionButton.widget.euiLabel
        assert(text.textColor[1] == (i == id and accent or 0.88) and text.textColor[4] == 1,
            'deferred EUI tab update reset category colour/opacity')
    end
end
-- Repeated selection retains the completed tab highlight through native
-- Hide/SetTemplate bursts and never scans the whole options/meter hierarchy.
local selectedPage = DetailsOptionsWindow.sectionFramesContainer[3]
local selectedButton = selectedPage.sectionButton.widget
local selectionSetter, transientDeselections = S.SetTabSelection, 0
S.SetTabSelection = function(button, selected)
    if button == selectedButton and not selected then transientDeselections = transientDeselections + 1 end
    return selectionSetter(button, selected)
end
auditScans[DetailsOptionsWindow], auditScans[selectedPage] = 0, 0
local categoryPaints, categoryFonts = auditTabCalls, auditFontCalls
for _ = 1, 50 do selectedButton.hooks.OnClick(selectedButton) end
assert(transientDeselections == 0, 'active tab lost its highlight during native template reset')
if not auditBaseline then
    assert(auditTabCalls == categoryPaints, 'same-tab clicks repainted every category')
    assert(auditFontCalls == categoryFonts, 'native category templates caused unrelated font rewrites')
end
print(('BENCH details_category_reset clicks=50 selection_writes=%d font_calls=%d'):format(auditTabCalls-categoryPaints, auditFontCalls-categoryFonts))
assert(auditScans[DetailsOptionsWindow] == 0 and auditScans[selectedPage] == 50, 'tab clicks rescanned unrelated roots')
flush()
assert(auditScans[selectedPage] == 50, 'completed selection left a duplicate queued page scan')
S.SetTabSelection = selectionSetter
-- Native RefreshOptions may create controls after page OnShow. They must be
-- ready synchronously, without pre-scanning all hidden sections.
local lazyPage = DetailsOptionsWindow.sectionFramesContainer[2]
local lazyControl
lazyPage.RefreshOptions = function()
    if not lazyControl then
        lazyControl = frame('Button', nil, lazyPage)
        lazyControl.MyObject = {type = 'switch', checked_texture = lazyControl:CreateTexture(), SetTemplate = function() end}
    end
end
assert(Details222.OptionsPanel.SelectOptionsSection(2) == 'section-native')
assert(lazyControl.button, 'post-OnShow controls waited for a deferred full refresh')
flush()
auditScans[DetailsOptionsWindow], auditScans[lazyPage] = 0, 0
for _ = 1, 100 do lazyPage.hooks.OnShow(lazyPage) end
flush()
assert(auditScans[DetailsOptionsWindow] == 0 and auditScans[lazyPage] == 1, 'page show burst did not coalesce locally')
auditScans[lazyPage] = 0
lazyPage.hooks.OnShow(lazyPage); enabled = false; flush(); enabled = true
assert(auditScans[lazyPage] == 0, 'queued page scan ignored disabled skin')
lazyPage.hooks.OnShow(lazyPage); ns.DetailsSettings().menus = false; flush()
assert(auditScans[lazyPage] == 0, 'queued page scan ignored disabled menus')
ns.DetailsSettings().menus = true
print('BENCH details_navigation full=0 page=50 clicks=50; show_burst page=1 callbacks=100')
Details222.OptionsPanel.SelectOptionsSection(3); flush()
-- Native delayed construction must be skinned before it returns, even on a
-- hidden page. This is construction driven, not a poll or eager page traversal.
local hiddenBuild = DetailsOptionsWindow.sectionFramesContainer[2]
assert(not hiddenBuild:IsShown())
auditScans[DetailsOptionsWindow], auditScans[hiddenBuild] = 0, 0
C_Timer.After(0.2, function()
    local result, empty, tail = DetailsFramework:BuildMenu(hiddenBuild)
    assert(result == hiddenBuild and empty == nil and tail == 'build-native')
    assert(hiddenBuild.builtLabel:GetFont() == 'eui' and hiddenBuild.builtControl.button,
        'delayed hidden section was not styled at build completion')
    assert(not hiddenBuild:IsShown(), 'preparing controls showed a hidden section')
end)
flush()
assert(auditScans[DetailsOptionsWindow] == 0 and auditScans[hiddenBuild] == 1)
local foreignBuild = frame('Frame', nil, UIParent)
DetailsFramework:BuildMenu(foreignBuild)
assert(foreignBuild.builtLabel:GetFont() == 'native-delayed-font' and not foreignBuild.builtControl.button)
local builder = DetailsFramework.BuildMenu
for _ = 1, 3 do modules.Details.refresh(); flush() end
assert(DetailsFramework.BuildMenu == builder, 'framework builder hook duplicated')
local result, empty, tail = DetailsFramework:BuildMenuVolatile(hiddenBuild)
assert(result == hiddenBuild and empty == nil and tail == 'build-native' and hiddenBuild.builtLabel:GetFont() == 'eui')
ns.DetailsSettings().menus = false
DetailsFramework:BuildMenu(hiddenBuild)
assert(hiddenBuild.builtLabel:GetFont() == 'native-delayed-font', 'disabled menus styled hidden builder')
ns.DetailsSettings().menus = true
combat = true
DetailsFramework:BuildMenu(hiddenBuild)
assert(hiddenBuild.builtLabel:GetFont() == 'native-delayed-font', 'hidden builder ignored combat')
combat = false
DetailsFramework:BuildMenu(hiddenBuild); flush()
assert(hiddenBuild.builtLabel:GetFont() == 'eui')
S.Tab = originalTab
local input = frame('EditBox', nil, DetailsOptionsWindow)
local description = font(DetailsOptionsWindow)
local dfInput = frame('EditBox', nil, DetailsOptionsWindow)
dfInput.MyObject = {type = 'textentry'}
dfInput:SetPoint('LEFT', description, 'RIGHT', 2, 0); dfInput:SetSize(120, 18)
dfInput.value = 'saved-value'; dfInput.commit = function() return 'commit-native' end
local dropdown = frame('Button', nil, DetailsOptionsWindow); dropdown.MyObject = {type = 'dropdown', SetTemplate = function() end}
dropdown.dropdownframe = frame('ScrollFrame', nil, dropdown); dropdown.statusbar = dropdown:CreateTexture()
local check = frame('Button', nil, DetailsOptionsWindow); check.MyObject = {type = 'switch', checked_texture = check:CreateTexture(), SetTemplate = function() end}
check.action = function() return 'checkbox-native' end
local infoBar = frame('StatusBar', nil, DetailsOptionsWindow); infoBar.value = 65; infoBar.SetStatusBarTexture = function(self, p) self.fill = p end
modules.Details.refresh(); flush()
assert(input.inputOptions.noBorder and dropdown.dropdown and check.button and check.action() == 'checkbox-native')
assert(dfInput.inputOptions.padInput == false and not dfInput.padded and dfInput.points[1][4] == 2 and dfInput:GetWidth() == 120, 'DF field expanded across its description')
assert(dfInput.value == 'saved-value' and dfInput.commit() == 'commit-native', 'DF input contents/commit changed')
assert(infoBar.fill == 'eui-bar' and infoBar.value == 65)
-- Source-shaped DF options: pooled switches, template bursts and native value editing.
do
    local page = DetailsOptionsWindow.sectionFramesContainer[3]
    page:Show()
    local heading, warning, desc = font(page), font(page), font(page)
    heading:SetText('General:'); heading:SetTextColor(1, 0.82, 0)
    warning:SetText('|cffff0000Warning|r'); warning:SetTextColor(1, 0.1, 0.1)
    desc:SetText('Native description'); desc:SetTextColor(0.6, 0.6, 0.6)
    page.widget_list_by_type = {label = {{widget = heading}, {widget = warning}, {widget = desc}}}
    local title = font(DetailsOptionsWindow); title:SetText('Details! Options Panel')
    DetailsOptionsWindow.title = {widget = title}
    local close = frame('Button', 'DetailsOptionsWindowCloseButton', DetailsOptionsWindow)
    close.action = function() return 'close-native' end
    local button = frame('Button', nil, page); button:SetSize(20, 20)
    local mark = button:CreateTexture(); mark:SetShown(true)
    local label = font(page); label:SetText('Allow |cffff0000CLEAR|r')
    local w = {widget = button, type = 'switch', checked_texture = mark, value = true, hasLabel = {widget = label}}
    button.MyObject = w
    w.highlightFrame = frame('Button', nil, page)
    w.highlightFrame.highlightTexture = w.highlightFrame:CreateTexture(); w.highlightFrame.highlightTexture:SetShown(false)
    local rowWash = w.highlightFrame:CreateTexture(); rowWash.layer = 'ARTWORK'
    w.highlightFrame.action = function() return 'row-click-native' end
    function w:SetTemplate()
        mark:SetTexture('native-green-check'); mark:SetSize(32, 32); mark:SetVertexColor(0, 1, 0, 1)
        button.backdrop = {bgFile = 'native-switch'}
        return 'template-native', nil, 7
    end
    function w:SetValue(value) self.value = value; mark:SetShown(value); return 'value-native' end
    function w:Disable() self.lockdown = true; mark:SetShown(false); return 'disable-native' end
    function w:Enable() self.lockdown = false; mark:SetShown(self.value); return 'enable-native' end
    button.action = function() return w:SetValue(not w.value) end
    local drop = frame('Button', nil, page)
    drop.arrowTexture, drop.arrowTexture2 = drop:CreateTexture(), drop:CreateTexture()
    drop.arrowTexture2:SetShown(false)
    local icon = drop:CreateTexture(); icon.path = 'selected-spell'; icon:SetAlpha(0.7)
    local dropdownWidget = {widget = drop, type = 'dropdown', icon = icon}
    drop.MyObject = dropdownWidget
    function dropdownWidget:SetTemplate()
        drop.arrowTexture:SetTexture('native-gold-arrow'); drop.arrowTexture:SetSize(32, 28)
        return 'dropdown-template-native'
    end
    drop.dropdownframe = frame('ScrollFrame', nil, drop)
    local range = frame('Slider', nil, page); range:SetSize(180, 20)
    local thumb = range:CreateTexture(); range.GetThumbTexture = function() return thumb end
    range.GetOrientation = function() return 'HORIZONTAL' end
    local number = font(range); number:SetText('25')
    local slider = {widget = range, slider = range, type = 'slider', amt = number, value = 25, creates = 0}
    range.MyObject = slider
    function slider:SetValueBox(shown, side, width, height, gap)
        self.value_box_shown, self.value_box_side = shown, side
        if not self.value_box then
            self.creates = self.creates + 1
            self.value_box = frame('EditBox', nil, range); self.value_box.MyObject = self
            self.value_box.commit = function(value) self.value = math.max(1, math.min(50, value)); return 'commit-native' end
        end
        self.value_box:SetSize(width, height); self.value_box:SetPoint('LEFT', range, 'RIGHT', gap, 0)
        number:SetShown(not shown)
        self.value_box:Show()
        if self.value_box.hooks.OnShow then self.value_box.hooks.OnShow(self.value_box) end
    end
    function slider:SetTemplate() range:SetWidth(180); self.value_box_shown = false; return 'slider-template-native' end
    local hiddenPage = DetailsOptionsWindow.sectionFramesContainer[2]
    hiddenPage:Hide()
    local late = frame('Button', nil, hiddenPage)
    late.MyObject = {type = 'switch', checked_texture = late:CreateTexture()}
    local oldRange = frame('Slider', nil, page); oldRange:SetSize(180, 20)
    local oldThumb = oldRange:CreateTexture(); oldRange.GetThumbTexture = function() return oldThumb end
    oldRange.GetOrientation = function() return 'HORIZONTAL' end
    oldRange.MyObject = {widget = oldRange, type = 'slider', amt = font(oldRange)}
    local alreadyBoxed = frame('Slider', nil, page); alreadyBoxed:SetSize(120, 20)
    local boxedThumb = alreadyBoxed:CreateTexture(); alreadyBoxed.GetThumbTexture = function() return boxedThumb end
    alreadyBoxed.GetOrientation = function() return 'HORIZONTAL' end
    local boxed = {widget = alreadyBoxed, type = 'slider', value_box_shown = true, value_box_side = 'left'}
    boxed.value_box = frame('EditBox', nil, alreadyBoxed); boxed.value_box.MyObject = boxed
    boxed.SetValueBox = function() error('existing native box must keep its layout') end
    alreadyBoxed.MyObject = boxed
    modules.Details.refresh(); flush()
    assert(not late.button, 'hidden options content was skinned eagerly')
    assert(oldRange:GetWidth() == 180 and oldRange.MyObject.value_box == nil, 'legacy numeric UI was replaced without native support')
    assert(alreadyBoxed:GetWidth() == 120 and boxed.value_box_side == 'left', 'existing native value box layout changed')
    assert(Details222.OptionsPanel.SelectOptionsSection(2) == 'section-native' and late.button, 'newly selected section was not styled synchronously')
    Details222.OptionsPanel.SelectOptionsSection(3); flush()
    local function Backdrop(parent)
        for _, child in ipairs(parent.children) do
            if #child.regions == 5 and child.regions[2].gradient then return child end
        end
    end
    local background = Backdrop(DetailsOptionsWindow)
    assert(background and background.mouse == false and background:GetFrameLevel() == DetailsOptionsWindow:GetFrameLevel())
    assert(background.regions[1].color[1] == 0.055 and background.regions[1].color[4] == 0.82)
    assert(background.regions[2].gradient[5] == 0 and background.regions[2].gradient[9] == 0.5)
    assert(background.regions[3].gradient[5] == 0.5 and background.regions[3].gradient[9] == 0)
    assert(not background.hooks.OnShow, 'visual background acquired a full-refresh show hook')
    local function Contrast(parent)
        for _, child in ipairs(parent.children) do
            if #child.regions == 5 and (child.regions[2].width == 1 or child.regions[2].height == 1) then return child end
        end
    end
    local checkVisual, dropVisual, inputVisual = Contrast(button), Contrast(drop), Contrast(slider.value_box)
    assert(checkVisual and dropVisual and inputVisual)
    assert(checkVisual.mouse == false and checkVisual.regions[1].color[1] == 0.095 and not checkVisual.hooks.OnShow)
    assert(dropVisual.regions[1].color[1] == 0.065 and inputVisual.regions[1].color[1] == 0.065)
    assert(checkVisual.regions[2].color[4] == 0.45 and checkVisual.regions[2].height == 1)
    assert(rowWash.color[4] == 0.12 and rowWash.color[1] == 0 and not w.highlightFrame.highlightTexture:IsShown() and w.highlightFrame.action() == 'row-click-native')
    -- Both modern colour objects and legacy gradients are supported, without a new asset.
    local oldPanelColor, oldCreateColor = S.GetPanelColor, CreateColor
    CreateColor = function(r,g,b,a) return {r=r,g=g,b=b,a=a} end
    for i = 2, 5 do
        background.regions[i].SetGradient = function(self, direction, first, last) self.modernGradient={direction,first,last} end
    end
    S.GetPanelColor = function() return 0.08,0.08,0.09,1 end
    modules.Details.refresh(); flush()
    assert(Backdrop(DetailsOptionsWindow) == background and background.regions[1].color[1] == 0.08)
    assert(background.regions[2].modernGradient[2].a == 0 and background.regions[2].modernGradient[3].a == 0.5)
    S.GetPanelColor, CreateColor = oldPanelColor, oldCreateColor
    modules.Details.refresh(); flush()
    assert(heading.textColor[1] == accent and warning.textColor[1] == 1 and warning.text == '|cffff0000Warning|r' and desc.textColor[1] == 0.6)
    assert(title.textColor[1] == accent and DetailsOptionsWindow.shellOptions.noAccent and close.close and close.action() == 'close-native')
    assert(mark.path == 'solid' and mark.color[1] == accent and mark.points[1][4] == 4 and mark.points[2][4] == -4 and mark:IsShown())
    assert(button.action() == 'value-native' and not w.value and not mark:IsShown())
    assert(w:SetValue(true) == 'value-native' and mark:IsShown())
    assert(w:Disable() == 'disable-native' and not mark:IsShown() and label.textColor[1] == 0.5)
    assert(w:Enable() == 'enable-native' and mark:IsShown() and label.text:find('|cffff0000CLEAR|r', 1, true))
    assert(drop.arrowTexture.path:find('eui%-arrow%-down3') and drop.arrowTexture.width == 10 and not drop.arrowTexture2:IsShown())
    assert(icon.path == 'selected-spell' and icon.alpha == 0.7)
    assert(range:GetWidth() == 140 and slider.value_box:GetWidth() == 36 and slider.value_box.points[1][4] == 4 and not number:IsShown())
    assert(slider.value_box.inputOptions.padInput == false and slider.value_box.commit(100) == 'commit-native' and slider.value == 50)
    -- Account for work inside a scan, not just its entry count. Native page
    -- refreshes set current switch values and re-enable dependencies repeatedly.
    local calls, fonts = auditButtonCalls, label.writes or 0
    for _ = 1, 100 do w:SetValue(w.value); w:Enable(); button.hooks.OnShow(button) end
    print(('BENCH details_control_state callbacks=300 button_calls=%d label_font_writes=%d'):format(auditButtonCalls - calls, (label.writes or 0) - fonts))
    if not auditBaseline then
        assert(auditButtonCalls - calls == 0, 'unchanged value/enable/show callbacks reran the full button skinner')
        assert((label.writes or 0) - fonts == 0, 'unchanged state callbacks rewrote the label font')
    end
    calls, fonts = auditButtonCalls, label.writes or 0
    for _ = 1, 20 do Details222.OptionsPanel.SelectOptionsSection(3) end
    flush()
    print(('BENCH details_warm_tabs clicks=20 button_calls=%d label_font_writes=%d'):format(auditButtonCalls - calls, (label.writes or 0) - fonts))
    if not auditBaseline then
        assert(auditButtonCalls - calls == 0, 'warm tab selection reran control setup')
        assert((label.writes or 0) - fonts == 0, 'warm tab selection rewrote unchanged fonts')
    end
    -- External/native font changes must still be repaired, despite the cache.
    label:SetFont('native-reset-font', 12, ''); w:Enable()
    assert(label:GetFont() == 'eui', 'cached label ignored a native font reset')
    local savedAccent = accent
    accent = 0.23; modules.Details.refresh(); flush()
    assert(heading.textColor[1] == accent and mark.color[1] == accent and title.textColor[1] == accent)
    assert(warning.textColor[1] == 1 and desc.textColor[1] == 0.6, 'theme changed semantic label colours')
    accent = savedAccent; modules.Details.refresh(); flush()
    local nativeParent = button.parent
    button.parent = UIParent
    w:SetTemplate(); assert(mark.path == 'native-green-check', 'stale widget hook styled a foreign owner')
    button.parent = nativeParent
    local settings = ns.DetailsSettings(); settings.menus = false
    w:SetTemplate(); assert(mark.path == 'native-green-check', 'menu-disabled callback restyled a switch')
    settings.menus = true; modules.Details.refresh(); flush()
    local function VisualCount(f)
        local n = #f.regions + 1
        for _, child in ipairs(f.children) do n = n + VisualCount(child) end
        return n
    end
    local visualCount = VisualCount(DetailsOptionsWindow)
    local count, creates, hook = #button.regions + #drop.regions + #range.regions, slider.creates, w.SetTemplate
    auditScans[DetailsOptionsWindow] = 0
    for _ = 1, 100 do
        local a, b, c = w:SetTemplate(); assert(a == 'template-native' and b == nil and c == 7)
        assert(dropdownWidget:SetTemplate() == 'dropdown-template-native')
        assert(slider:SetTemplate() == 'slider-template-native')
    end
    flush()
    assert(auditScans[DetailsOptionsWindow] == 0 and slider.creates == creates and w.SetTemplate == hook)
    assert(VisualCount(DetailsOptionsWindow) == visualCount, 'template updates duplicated readable surfaces')
    assert(#button.regions + #drop.regions + #range.regions == count and range:GetWidth() == 140)
    assert(mark.path == 'solid' and drop.arrowTexture.path:find('eui%-arrow%-down3') and icon.alpha == 0.7)
    print('BENCH details_templates switches=100 dropdowns=100 sliders=100 full_scans=0 new_value_boxes=0')
    local nav = DetailsOptionsWindow.sectionFramesContainer[1].sectionButton
    nav.lockdown = true; nav:SetTemplate(); assert(nav.widget.euiLabel.textColor[1] == 0.5)
    nav.lockdown = false; nav:SetTemplate(); assert(nav.widget.euiLabel.textColor[1] == 0.88)
    local protected = frame('Button', nil, page); protected.protected = true
    protected.MyObject = {type = 'switch', checked_texture = protected:CreateTexture()}
    modules.Details.refresh(); flush(); assert(not protected.button)
    combat = true; mark:SetTexture('combat-native'); w:SetTemplate(); assert(mark.path == 'native-green-check')
    combat = false; modules.Details.refresh(); flush(); assert(mark.path == 'solid')
    enabled = false; w:SetTemplate(); assert(mark.path == 'native-green-check')
    enabled = true; modules.Details.refresh(); flush(); assert(mark.path == 'solid')
end

-- The designer is created after the options window and repopulates controls
-- after object clicks. Native refreshes must finish with styled pooled rows.
local editor = frame('Frame', 'DetailsOptionsDesignerEditor', DetailsOptionsWindow)
local selector = frame('ScrollFrame', nil, editor)
selector.lines = {}
for i = 1, 2 do
    local line = frame('Button', nil, selector); line.Label = font(line); line.Icon = line:CreateTexture()
    selector.lines[i] = line
end
function selector:GetLines() return self.lines end
function selector:Refresh()
    for i, line in ipairs(self.lines) do line.Label:SetText('Object ' .. i); line.Label:SetFont('native', 12) end
    return 'selector-native'
end
function selector:RefreshMe() self.initialRefreshes = (self.initialRefreshes or 0) + 1; self:Refresh() end
function editor:GetObjectSelector() return selector end
function editor:RefreshDisabledOptions() return "disabled-native" end
function editor:EditObject()
    self.lazyControl = frame('Button', nil, self)
    self.lazyControl.MyObject = {type = 'switch', checked_texture = self.lazyControl:CreateTexture()}
    selector:Refresh()
    return 'edit-native'
end
modules.Details.refresh(); flush()
assert(selector.initialRefreshes == 1 and selector.lines[1].Label.text == 'Object 1', 'designer list was not populated once')
assert(editor:EditObject() == 'edit-native' and editor.lazyControl.button, 'lazy designer controls waited for queued styling')
assert(selector:Refresh() == 'selector-native' and selector.lines[1].Label.font == 'eui', 'selector row waited for queued font styling')
for _ = 1, 3 do modules.Details.refresh(); flush() end
assert(selector.initialRefreshes == 1 and not selector.lines[1].button, 'designer refresh was repeated or pooled row became an action button')
auditScans[DetailsOptionsWindow], auditScans[editor] = 0, 0
for _ = 1,100 do assert(editor:RefreshDisabledOptions() == 'disabled-native') end
flush()
print(('BENCH details_disabled full=%d local=%d callbacks=100'):format(auditScans[DetailsOptionsWindow] or 0, auditScans[editor] or 0))
if not auditBaseline then assert(auditScans[DetailsOptionsWindow] == 0 and auditScans[editor] == 1, 'designer setter burst rescanned unrelated windows') end

-- Shared menu/submenu ownership must not leak to another addon.
GameCooltip:SetHost(meter.baseframe.cabecalho.fechar); assert(GameCooltip:ShowCooltip() == 'menu-native')
-- A width can become secret after the tooltip is skinned. Run the actual
-- fade/hide order while the width remains secret and check native cleanup.
local previousBackdropCalls = backdropCalls
tip1.secretWidth, tip2.secretWidth = secretWidth, secretWidth
issecretvalue = function(value) return value == secretWidth end
GameCooltip:Hide()
assert(tip1:GetAlpha() == 0 and tip2:GetAlpha() == 0 and GameCooltip:GetOwner() == nil)
assert(backdropCalls == previousBackdropCalls, 'Details! hide reapplied a backdrop with secret geometry')
assert(tip1.border[1] == 0.4 and tip2.border[1] == 0.4 and tip1.Lines[1].leftText.font == 'native')
GameCooltip:SetHost(meter.baseframe.cabecalho.fechar)
GameCooltip:ShowCooltip()
assert(tip1.backdrop.bgFile == 'native-tooltip' and tip2.border[1] == 0.055 and tip1.Lines[1].leftText.font == 'eui')
assert(backdropCalls == previousBackdropCalls, 'opening a secret-width tooltip rebuilt its backdrop')
GameCooltip:Hide()
ns.SetDetailsSetting('menus', false)
GameCooltip:SetHost(meter.baseframe.cabecalho.fechar); GameCooltip:ShowCooltip(); GameCooltip:Hide()
assert(backdropCalls == previousBackdropCalls and tip1.border[1] == 0.4, 'disabled menu skin touched the tooltip')
ns.SetDetailsSetting('menus', true)
tip1.secretWidth, tip2.secretWidth, issecretvalue = nil, nil, nil
GameCooltip:SetHost(meter.baseframe.cabecalho.fechar); GameCooltip:ShowCooltip()
for _ = 1, 100 do
    GameCooltip:Hide()
    GameCooltip:SetHost(meter.baseframe.cabecalho.fechar); GameCooltip:ShowCooltip()
end
assert(backdropCalls == previousBackdropCalls, 'warm Cooltip cycles rebuilt backdrop geometry')
print('PASS: Details Cooltip secret-width hide/show, native fade, disabled skin and 100 geometry-free cycles')
GameCooltip:ShowRoundedCorner()
assert(not tip1.disabled and not tip2.disabled and tip1.backdrop == nil, 'EUI changed the native rounded state')
assert(tip1.frameBackgroundTexture.alpha == 1 and tip2.gradientTexture.alpha == 1, 'EUI changed native background layers')
assert(tip1.Lines[1].background.path == 'Interface\\Buttons\\WHITE8X8' and tip1.Lines[1].background.color[4] == 0.14)
assert(tip1.Lines[1].leftIcon.color[1] == 1 and tip1.Lines[1].leftIcon.color[2] == 0 and tip1.Lines[1].action() == 'delete-native', 'semantic icon/action was changed')
for _, f in ipairs({tip1, tip2}) do f:SetBackdrop({bgFile = 'native-tooltip'}) end
local pooled = frame(); tip2.Lines[2] = pooled; pooled.leftText = font(pooled); pooled.background = pooled:CreateTexture()
GameCooltip:BuildTooltipSecondFrame()
assert(pooled.leftText.font == 'eui' and pooled.background.color[4] == 0.14, 'new submenu row was not styled synchronously')
accent = 0.8; modules.Details.refresh(); flush()
assert(tip1.Lines[1].background.color[1] == 0.8, 'open popup ignored the accent refresh')
editor:RefreshDisabledOptions()
ns.SetDetailsSetting('menus', false)
auditScans[editor] = 0; flush()
assert(auditScans[editor] == 0, 'queued designer refresh ignored disabled menu styling')
assert(not tip1.disabled and tip1.frameBackgroundTexture.alpha == 1 and pooled.background.path == 'native', 'menu toggle did not restore the shared popup')
ns.SetDetailsSetting('menus', true); flush()
assert(tip1.border[1] == 0.055 and tip1.Lines[1].leftText.font == 'eui', 'menu toggle did not restyle the open popup')
accent = 0.4
local stranger = frame(); GameCooltip:SetHost(stranger)
assert(tip1.backdrop.bgFile == 'native-tooltip' and tip2.border[1] == 0.4 and tip1.Lines[1].leftText.font == 'native')
assert(not tip1.disabled and not tip2.disabled and tip1.frameBackgroundTexture.alpha == 1 and tip2.gradientTexture.alpha == 1, 'shared menu native layers were not restored')
assert(tip1.Lines[1].background.path == 'native' and tip1.Lines[1].divbar.crop[1] == 0.2 and tip1.Lines[1].divbar.alpha == 0.1 and pooled.leftText.font == 'native', 'pooled menu art or fonts leaked to another addon')
GameCooltip:SetHost(meter.baseframe); tip1.hooks.OnHide()
assert(tip1.backdrop.bgFile == 'native-tooltip', 'hidden menu was not restored')
GameCooltip:SetHost(stranger)
local second = instance(); Details.instances[2] = second
second:ToolbarMenuSetButtons(0.625, 1)
callbacks.DETAILS_INSTANCE_OPEN('DETAILS_INSTANCE_OPEN', second); flush()
assert(second.baseframe.cabecalho.ball.alpha == 0 and setterCalls == 2, 'late meter was not styled')
assert(second.baseframe.cabecalho.fechar:GetWidth() == 10 and closeButton:GetWidth() == 14, 'meters shared toolbar sizing')
local late = row(); meter.barras[2] = late
callbacks.DETAILS_INSTANCE_NEWROW('DETAILS_INSTANCE_NEWROW', meter, late)
assert(late.lineText1.font == 'eui-meter-font' and late.textura.path == 'eui-bar')
combat = true
local deferred = row(); meter.barras[3] = deferred
callbacks.DETAILS_INSTANCE_NEWROW('DETAILS_INSTANCE_NEWROW', meter, deferred); flush()
assert(deferred.lineText1.font == 'native')
combat = false
for _, f in ipairs(events) do if f.events and f.events.PLAYER_REGEN_ENABLED then f.hooks.OnEvent(f, 'PLAYER_REGEN_ENABLED') end end
flush(); assert(deferred.lineText1.font == 'eui-meter-font')
_EDM_DB.profile.dm.barHeight = 20; _EDM_DB.profile.dm.barSpacing = 0
S.looks(); flush(); assert(meter.row_info.height == 20 and meter.row_info.space.between == 0 and setterCalls == 4)
assert(_EDM_DB.profile.dm.bgAlpha == 0.7, 'EUI profile was modified')
_EDM_DB, _EDM_BarTextures = nil, nil
S.looks(); flush(); assert(meter.row_info.height == 18 and r.textura.path == 'Interface\\Buttons\\WHITE8X8', 'missing EUI meter must use safe defaults')
assert(meter.baseframe.cabecalho.fechar.hooks.OnClick() == 'fechar-native', 'native close action was changed')
-- Independent controls: disabling meter matching restores its owned settings.
ns.SetDetailsSetting('meter', false); flush()
assert(meter.row_info.height == 24 and meter.row_info.space.between == 0 and meter.row_info.texture == 'native', 'meter settings not restored')
for _, icon in pairs(icons) do assert(icon.alpha == 0, 'header icon survived disabling meter matching') end
assert(meter.baseframe.cabecalho.modo_selecao.widget.alpha == 0, 'native button fade preference was changed')
assert(meter.baseframe.cabecalho.ball.alpha == 1 and r.lineText1.font == 'native', 'meter artwork/fonts not restored')
assert(ownHeader.hidden and meter.nativeTitle.alpha == 1 and meter.baseframe.cabecalho.fechar.normal.alpha == 1)
assert(closeButton.points[1][1] == 'RIGHT' and closeButton:GetWidth() == 14 and meter.use_multi_fontstrings and meter.row_info.textR_show_data[3] and meter.row_info.textR_bracket == '[' and meter.row_info.textR_enable_custom_text, 'format/control placement not restored')
assert(meter.position.x == 100 and meter.segment == 3)
local menuOnlyRow = row(); meter.barras[5] = menuOnlyRow
callbacks.DETAILS_INSTANCE_NEWROW('DETAILS_INSTANCE_NEWROW', meter, menuOnlyRow)
assert(menuOnlyRow.textura.path == 'native' and DetailsOptionsWindow.shellOptions.noBorder, 'menu-only mode changed the meter')
ns.SetDetailsSetting('menus', false); flush()
GameCooltip:SetHost(meter.baseframe); GameCooltip:ShowCooltip(); assert(tip1.backdrop.bgFile == 'native-tooltip')
local untouchedOptions = frame('Frame', 'DetailsReportWindow')
modules.Details.refresh(); flush(); assert(not untouchedOptions.shell, 'disabled menu skin changed a new window')
ns.SetDetailsSetting('meter', true); flush()
assert(meter.row_info.height == 18 and menuOnlyRow.lineText1.font == 'eui-meter-font' and not untouchedOptions.shell, 'meter-only mode must not enable menus')
ns.SetDetailsSetting('meter', false); flush()
assert(meter.row_info.height == 24 and menuOnlyRow.lineText1.font == 'native', 'second toggle lost original appearance')
ns.SetDetailsSetting('meter', true); flush()
enabled = false; local disabledRow = row(); meter.barras[4] = disabledRow
callbacks.DETAILS_INSTANCE_NEWROW('DETAILS_INSTANCE_NEWROW', meter, disabledRow); modules.Details.refresh(); flush()
assert(disabledRow.textura.path == 'native' and disabledRow.lineText1.font == 'native')
assert(not meter.baseframe.hooks.OnUpdate, 'skinning must not add polling')
-- Recovery still runs if EUI never dispatches a disabled skin after reloading.
local savedProfile = next(ns.DetailsSettings().backups)
ns.DetailsSettings().meter = false
ns.DetailsSettings().backups[savedProfile][meter.meu_id] = {height = 28, spacing = 3, texture = 'pre-reload'}
meter.row_info.height = 18
for _, f in ipairs(events) do
    if f.events and f.events.PLAYER_LOGIN and f.events.ADDON_LOADED and not f.events.PLAYER_REGEN_ENABLED then
        f.hooks.OnEvent(f, 'PLAYER_LOGIN')
    end
end
assert(meter.row_info.height == 28 and meter.row_info.space.between == 3 and meter.row_info.texture == 'pre-reload', 'disabled-skin reload recovery failed')
ns.DetailsSettings().backups[savedProfile][meter.meu_id] = {height = 29, spacing = 2, texture = 'pre-profile'}
assert(Details:ApplyProfile() == 'profile-native')
assert(meter.row_info.height == 29 and meter.row_info.texture == 'pre-profile', 'disabled-skin profile recovery failed')
-- Separate Details profiles must not inherit another profile's baseline.
enabled = true
local profileName = 'Profile A'
Details.GetCurrentProfileName = function() return profileName end
ns.SetDetailsSetting('meter', true); flush()
profileName = 'Profile B'
meter.row_info.height, meter.row_info.space.between, meter.row_info.texture = 35, 4, 'profile-b'
callbacks.DETAILS_PROFILE_APPLYED('DETAILS_PROFILE_APPLYED'); flush()
ns.SetDetailsSetting('meter', false); flush()
assert(meter.row_info.height == 35 and meter.row_info.space.between == 4 and meter.row_info.texture == 'profile-b', 'restoration crossed profile boundaries')
-- Quick controls append to the settings pop-out without replacing native entries.
assert(ns.DetailsSettings().tiny == false, 'Tiny Threat must be opt-in for new installations')
GameCooltip:Reset(); GameCooltip:AddLine('Native entry')
Details:SetMenuOwner(meter.baseframe.cabecalho.fechar, meter)
assert(#GameCooltip.entries == 1, 'submenu added to an unrelated pop-out')
local gear = meter.baseframe.cabecalho.modo_selecao.widget
assert(Details:SetMenuOwner(gear, meter) == 'owner-native')
assert(#GameCooltip.entries == 6 and GameCooltip.entries[1].text == 'Native entry')
assert(GameCooltip.entries[2].text == 'EUI AddonSkins' and GameCooltip.entries[3].level == 2)
assert(GameCooltip.entries[3].text == 'Legacy Details! Styling','quick-menu legacy label not renamed')
Details:SetMenuOwner(gear, meter); assert(#GameCooltip.entries == 6, 'submenu duplicated during reuse')
GameCooltip.entries[6].action(); assert(openedCategory == 123)
GameCooltip.entries[4].action(); flush()
assert(ns.DetailsSettings().tiny and GameCooltip.hidden, 'Tiny Threat menu toggle did not apply')
GameCooltip.entries[4].action(); flush(); assert(not ns.DetailsSettings().tiny)
assert(GameCooltip.entries[5].text:find('reload'), 'menu setting must explain reload')
GameCooltip:Reset(); Details:SetMenuOwner(gear, meter)
assert(#GameCooltip.entries == 5, 'reset did not rebuild the submenu exactly once')
-- Tiny Threat is a plugin hosted by one Details instance; DF rows are wrappers.
local tinyHost = instance(); tinyHost.modo = 4; tinyHost.current_raid_plugin = 'DETAILS_PLUGIN_TINY_THREAT'
Details.instances[3] = tinyHost
local bar = frame('StatusBar'); bar.fill = bar:CreateTexture()
bar.lefttext, bar.righttext = font(bar), font(bar)
bar.lefttext:SetText('Tank'); bar.righttext:SetText('100%'); bar.lefttext:SetTextColor(1, 0, 0, 1)
bar.GetStatusBarTexture = function(self) return self.fill end
local tinyRow = {widget = bar}
local tiny = {Rows = {tinyRow}, GetPluginInstance = function() return tinyHost end,
    RefreshRow = function(_, r)
        r.widget.fill:SetTexture('tiny-native'); r.widget.lefttext:SetFont('tiny-font'); r.widget.righttext:SetFont('tiny-font')
        return 'tiny-native-return'
    end}
tiny.RefreshRows = function(self) for _, r in ipairs(self.Rows) do self:RefreshRow(r) end end
Details.GetPlugin = function(_, id) if id == 'DETAILS_PLUGIN_TINY_THREAT' then return tiny end end
tiny:RefreshRows(); ns.SetDetailsSetting('meter', true); flush()
assert(meter.row_info.height == 18 and tinyHost.row_info.height == 24 and bar.lefttext.font == 'tiny-font', 'Details toggle leaked into Tiny Threat')
ns.SetDetailsSetting('tiny', true); flush()
assert(tinyHost.row_info.height == 18 and bar.lefttext.font == 'eui-meter-font' and bar.fill.path == 'Interface\\Buttons\\WHITE8X8')
assert(tinyHost.use_multi_fontstrings and tinyHost.row_info.textR_show_data[3], 'Tiny Threat inherited damage-number formatting')
for _ = 1, 3 do modules.Details.refresh(); flush() end
local writes = bar.lefttext.writes
assert(tiny:RefreshRow(tinyRow) == 'tiny-native-return' and bar.lefttext.font == 'eui-meter-font', 'native Tiny redraw lost styling or return value')
assert(bar.lefttext.writes - writes == 2, 'Tiny Threat refresh hook was duplicated')
assert(bar.lefttext.text == 'Tank' and bar.righttext.text == '100%' and bar.lefttext.textColor[2] == 0, 'Tiny Threat data/colours changed')
ns.SetDetailsSetting('meter', false); flush()
assert(meter.row_info.height == 35 and tinyHost.row_info.height == 18 and bar.lefttext.font == 'eui-meter-font', 'independent Tiny-only mode failed')
ns.SetDetailsSetting('tiny', false); flush()
assert(tinyHost.row_info.height == 24 and bar.lefttext.font == 'tiny-font' and bar.fill.path == 'tiny-native', 'Tiny Threat toggle did not restore native style')
ns.SetDetailsSetting('tiny', true); flush()
tinyHost.modo = 2; modules.Details.refresh(); flush()
assert(tinyHost.row_info.height == 24, 'leaving Tiny Threat retained its host styling')
tinyHost.modo = 4; modules.Details.refresh(); flush()
assert(tinyHost.row_info.height == 18 and bar.lefttext.font == 'eui-meter-font', 'returning to Tiny Threat did not restyle')
combat = true; ns.SetDetailsSetting('tiny', false); flush()
assert(tinyHost.row_info.height == 18, 'combat toggle changed UI immediately')
combat = false
for _, f in ipairs(events) do if f.events and f.events.PLAYER_REGEN_ENABLED then f.hooks.OnEvent(f, 'PLAYER_REGEN_ENABLED') end end
flush()
assert(tinyHost.row_info.height == 24 and bar.lefttext.font == 'tiny-font', 'combat-deferred independent restoration failed')
ns.SetDetailsSetting('meter', true); flush()
tinyHost.baseframe.cabecalho.ball:SetAlpha(0.7)
assert(tinyHost.baseframe.cabecalho.ball.alpha == 0.7, 'disabled Tiny window retained a fade guard from Details')
-- A retained instance can have saved appearance settings but no live window.
local retained = instance()
retained.baseframe = nil
retained.ChangeSkin = function(self)
    assert(self.baseframe, 'ChangeSkin called without a live window')
    self.skinResets = (self.skinResets or 0) + 1
end
Details.instances[4] = retained
local backups = ns.DetailsSettings().backups
local profile = '::' .. profileName
assert(backups[profile], 'fixture profile is missing')
backups[profile][retained.meu_id] = {height = 27, spacing = 3, texture = 'retained-native'}
retained.row_info.height = 18
ns.SetDetailsSetting('meter', false); flush()
assert(retained.row_info.height == 27 and retained.row_info.space.between == 3 and retained.row_info.texture == 'retained-native', 'unbuilt instance settings were not restored')
assert(not retained.skinResets and not backups[profile][retained.meu_id], 'unbuilt instance reset or backup was retained')
-- A previously styled window may also disappear before the toggle is clicked.
ns.SetDetailsSetting('meter', true); flush()
local existingFrame = meter.baseframe
meter.baseframe = nil
meter.ChangeSkin = retained.ChangeSkin
ns.SetDetailsSetting('meter', false); flush()
assert(not meter.skinResets and meter.row_info.height == 35, 'closed instance restoration called its renderer or lost settings')
meter.baseframe = existingFrame
ns.SetDetailsSetting('meter', true); flush()
assert(meter.row_info.height == 18, 'restored window could not be styled again')
-- Native anchors are never captured or rebuilt during toggles.
local isolated = instance()
local activeLayout = true
local helper = ns.CreateSkinHelper(S, modules.Details)
local layout = ns.CreateDetailsLayout(helper, function() return activeLayout end, function() end, function() end)
isolated:ToolbarMenuSetButtons(1.125, 1)
local initial = isolated.baseframe.cabecalho.fechar.points
layout.Window(isolated, ns.GetMeterStyle(S))
assert(isolated.baseframe.cabecalho.fechar.points == initial, 'skinning changed native sibling anchors')
isolated:ToolbarMenuSetButtons(0.625, 2)
local resized = isolated.baseframe.cabecalho.fechar.points
activeLayout = false
layout.Restore()
assert(isolated.baseframe.cabecalho.fechar.points == resized and isolated.baseframe.cabecalho.fechar:GetWidth() == 10,
    'disabling EUI restored stale toolbar geometry')
-- Release EUI anchors before native ChangeSkin starts rebuilding its graph.
local nativeResetChecked = false
meter.ChangeSkin = function(self)
    local button = self.baseframe.cabecalho.modo_selecao.widget
    assert(button.points[1][2] == self.baseframe, 'native renderer ran before releasing the custom layout')
    nativeResetChecked = true
    return 'skin-native'
end
ns.SetDetailsSetting('meter', false); flush()
assert(nativeResetChecked, 'restoration did not rebuild the live native skin')
-- Source-shaped modern menu refresh: button has OnEnter, no injected CoolTip.
local attribute = meter.baseframe.cabecalho.atributo.widget
assert(not attribute.CoolTip)
attribute:SetScript('OnEnter', function(self, motion, forced, fromClick)
    assert(self == attribute and forced and fromClick, 'native menu refresh arguments changed')
    meter.menuRefreshed = (meter.menuRefreshed or 0) + 1
    Details:MontaRaidOption(meter)
end)
-- Adapt only the exact native raid callbacks; retain arguments and other actions.
for _ = 1, 3 do
    assert(Details:MontaRaidOption(meter) == 'raid-menu-native')
    assert(GameCooltip.FunctionsTableMain[1] == unrelatedAction)
    for index, id in ipairs({'compare', 'vanguard'}) do
        local callback = GameCooltip.FunctionsTableMain[index + 1]
        GameCooltip:SetHost(attribute)
        local before = meter.menuRefreshed or 0
        local result, fixed, empty, tail = callback(attribute, 'fixed-native', id, meter)
        assert(result == 'switch-native' and fixed == 'fixed-native' and empty == nil and tail == 'tail-native' and meter.selectedPlugin == id and meter.menuRefreshed == before + 1, 'raid callback lost its native receiver/arguments/returns/menu refresh')
    end
end
-- Do not reopen a menu if the plugin changes its owner during activation.
local bound = GameCooltip.FunctionsTableMain[2]
GameCooltip:SetHost(stranger)
local before = meter.menuRefreshed
bound(attribute, 'fixed-native', 'compare', meter)
assert(meter.menuRefreshed == before and GameCooltip:GetOwner() == stranger, 'plugin callback hijacked a different popup')
-- A missing modern handler safely closes the old selection menu.
attribute:SetScript('OnEnter', nil); GameCooltip:SetHost(attribute); GameCooltip.hidden = false
bound(attribute, 'fixed-native', 'vanguard', meter)
assert(GameCooltip.hidden and meter.selectedPlugin == 'vanguard', 'missing menu handler did not close safely')
local currentSettings = EUIAddonSkinsDB.details
EUIAddonSkinsDB.details = {meter = true, menus = false}
assert(ns.DetailsSettings().tiny == true, 'existing meter users lost Tiny Threat appearance during migration')
EUIAddonSkinsDB.details.tiny = false
assert(ns.DetailsSettings().tiny == false, 'migration overwrote an explicit Tiny Threat choice')
EUIAddonSkinsDB.details = currentSettings
-- A real DF slider refresh can call Details' bar-setting method. Such meter
-- work must not refresh the options or invalidate every category's font cache.
enabled = true; ns.DetailsSettings().menus = true; DetailsOptionsWindow:Show()
modules.Details.refresh(); flush(); auditScans[DetailsOptionsWindow] = 0
for _ = 1, 100 do
    Details.SetBarSettings(meter, meter.row_info.height, meter.row_info.texture, nil,nil,nil,nil,nil,nil,nil,nil, meter.row_info.space.between)
end
flush()
print(('BENCH details_meter_setters callbacks=100 options_scans=%d'):format(auditScans[DetailsOptionsWindow] or 0))
if not auditBaseline then assert((auditScans[DetailsOptionsWindow] or 0) == 0, 'meter setting burst rescanned options') end
auditScans[DetailsOptionsWindow] = 0
for _ = 1, 20 do
    assert(Details.SetMode(meter, meter.modo) == 'mode-native')
    local a,b,c = Details.SetDisplay(meter)
    assert(a == 'display-native' and b == nil and c == 3)
end
print(('BENCH details_meter_modes callbacks=40 options_scans=%d'):format(auditScans[DetailsOptionsWindow] or 0))
if not auditBaseline then assert((auditScans[DetailsOptionsWindow] or 0) == 0, 'meter mode/display changes rescanned options') end
print('PASS: Details quick submenu, independent Tiny Threat modes, native plugin redraws/restoration, meter styles, actions/data, dynamic controls, themes and combat guards')

-- Switch a previously legacy-styled live window into the registered prototype.
-- The native renderer has already set new fonts/settings before our posthook.
local function clone(v)
    if type(v) ~= 'table' then return v end
    local result={}; for k,x in pairs(v) do result[k]=clone(x) end; return result
end
Details.CopyTable=clone
local nativeReady=false
Details.IsLoaded=function() return nativeReady end
Details.instance_defaults={row_info={height=14,space={between=1}},attribute_text={show_timer=true}}
Details.skins={Minimalistic={file='native-atlas',icon_anchor_main={0,0},icon_anchor_plugins={0,0}}}
Details.GetSkin=function(self) return Details.skins[self.skin] end
Details.InstallSkin=function(_,name,definition) Details.skins[name]=definition; return true end
modules.Details.refresh(); flush()
assert(not Details.skins['Addonskins EUI'], 'prototype registered before native initialization')
nativeReady=true; combat=true
callbacks.DETAILS_STARTED(); flush()
assert(not Details.skins['Addonskins EUI'], 'startup callback registered during combat')
combat=false
for _, f in ipairs(events) do
    if f.events and f.events.PLAYER_REGEN_ENABLED then f.hooks.OnEvent(f, 'PLAYER_REGEN_ENABLED') end
end
flush()
assert(Details.skins['Addonskins EUI'], 'native startup/combat recovery did not retry registration')
assert(Details.GetSkin({skin='Addonskins EUI'})==Details.skins['Addonskins EUI'], 'actual instance-only getter contract lost')
meter.ChangeSkin=nil
ns.SetDetailsSetting('meter',true); flush()
-- Simulate the completed native selection, without changing any other window.
meter.skin='Addonskins EUI'
meter.row_info.height=33; meter.row_info.texture='chosen-native'
meter.nativeTitle:SetAlpha(1)
meter.barras[1].lineText1:SetFont('chosen-font',15,'')
Details.ChangeSkin(meter); flush()
assert(meter.row_info.height==33 and meter.row_info.texture=='chosen-native','legacy restoration overwrote selected native defaults')
assert(meter.nativeTitle.alpha==1 and meter.barras[1].lineText1.font=='chosen-font','legacy title/font survived handoff')
assert(ownHeader.hidden,'legacy replacement header survived native selection')
for _=1,10 do modules.Details.refresh(); flush() end
assert(meter.row_info.height==33 and meter.row_info.texture=='chosen-native','legacy refresh reapplied row settings')
ns.SetDetailsSetting('meter',false); flush()
assert(meter.row_info.height==33 and meter.barras[1].lineText1.font=='chosen-font','legacy disable restored stale native settings')
meter.skin='Original'
Details.ChangeSkin(meter); flush()
ns.SetDetailsSetting('meter',true); flush()
assert(meter.row_info.height==18 and not ownHeader.hidden,'legacy appearance did not resume when leaving native prototype')
print('PASS: legacy-to-native handoff preserves newly selected settings; prototype and original windows remain isolated')

assert(loadfile("tests/settings_coverage.lua"))()("Details", ns, modules.Details, flush)
if os.getenv('DETAILS_NATIVE_BENCH') then
    DetailsOptionsWindow:Hide()
    ns.DetailsSettings().menus=false
    local mode=os.getenv('DETAILS_NATIVE_BENCH')
    if mode=='native' then meter.skin='Addonskins EUI'
    else meter.skin='Original' end
    ns.SetDetailsSetting('meter',mode~='unskinned'); flush()
    Details.ChangeSkin(meter); flush()
    local function benchmark(label,fn)
        local before={frames=inventory.frames,textures=inventory.textures,fontstrings=inventory.fontstrings,hooks=inventory.hooks}
        local samples={}
        for trial=1,5 do
            collectgarbage('collect')
            local start=os.clock(); fn(); samples[trial]=(os.clock()-start)*1000
        end
        table.sort(samples)
        collectgarbage('collect'); local heap=collectgarbage('count')
        fn(); collectgarbage('collect')
        print(('BENCH %s %s median_ms=%.3f retained_delta_KiB=%.3f frame_delta=%d texture_delta=%d fontstring_delta=%d hook_delta=%d'):format(
            mode,label,samples[3],collectgarbage('count')-heap,
            inventory.frames-before.frames,inventory.textures-before.textures,
            inventory.fontstrings-before.fontstrings,inventory.hooks-before.hooks))
    end
    benchmark('1000_row_updates',function() for _=1,1000 do meter:InstanceRefreshRows() end end)
    benchmark('100_toolbar_refreshes',function() for _=1,100 do meter:ToolbarMenuSetButtons(0.875,2) end end)
    benchmark('100_warm_refreshes',function() for _=1,100 do modules.Details.refresh(); flush() end end)
    benchmark('100_profile_callbacks',function() for _=1,100 do Details:ApplyProfile(); flush() end end)
    benchmark('100_theme_callbacks',function() for _=1,100 do S.looks(); flush() end end)
    print(('INVENTORY %s cumulative_fixture_frames=%d textures=%d fontstrings=%d hooks=%d'):format(mode,inventory.frames,inventory.textures,inventory.fontstrings,inventory.hooks))
end
