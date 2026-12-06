local timers, errors, looks = {}, {}, {}
local combat, accent = false, 0.4
local ns = {IsEnabled = function(module) return module and module.enabled end,
    AttachAccent = function(_, f) f.accent = true end}
C_Timer.After = function(_, fn) timers[#timers + 1] = fn end
InCombatLockdown = function() return combat end
geterrorhandler = function() return function(e) errors[#errors + 1] = e end end
hooksecurefunc = function(obj, name, callback)
    local original = obj[name]
    obj[name] = function(...)
        local values = table.pack(original(...)); callback(...); return table.unpack(values, 1, values.n)
    end
end
local function flush()
    local rounds = 0
    while #timers > 0 do
        local batch = timers; timers = {}; for _, fn in ipairs(batch) do fn() end
        rounds = rounds + 1; assert(rounds < 15, 'menu refresh loop')
    end
end
local function region(kind)
    local r = {kind = kind or 'Texture', alpha = 0.8, color = {1, 0.82, 0, 1}, font = {'native-font', 13, 'OUTLINE'}, text = '|Temote-art:0|t xqcA'}
    function r:GetObjectType() return self.kind end
    function r:IsShown() return self.shown ~= false end
    function r:SetSize() end
    function r:SetHeight() end
    function r:SetAllPoints() end
    function r:SetDrawLayer(value) self.layer = value end
    function r:SetPoint() end
    function r:SetColorTexture(...) self.color = {...} end
    function r:SetTexture(path) self.path = path end
    function r:GetAlpha() return self.alpha end
    function r:SetAlpha(a) self.alpha = a end
    function r:GetDrawLayer() return self.layer or 'BACKGROUND' end
    function r:GetVertexColor() return table.unpack(self.color) end
    function r:SetVertexColor(...) self.color = {...} end
    function r:GetFont() return table.unpack(self.font) end
    function r:SetFont(...) self.font = {...} end
    return r
end
local function frame(kind, name, parent)
    local f = {kind = kind or 'Frame', name = name, shown = false, alpha = 1, children = {}, regions = {}, hooks = {}, scripts = {}}
    function f:GetObjectType() return self.kind end
    function f:CreateTexture(_, layer) local r = region(); r.layer = layer; self.regions[#self.regions + 1] = r; return r end
    function f:GetName() return self.name end
    function f:IsProtected() return self.protected end
    function f:IsForbidden() return self.forbidden end
    function f:GetRegions() return table.unpack(self.regions) end
    function f:GetChildren() return table.unpack(self.children) end
    function f:GetAlpha() return self.alpha end
    function f:SetAlpha(a) self.alpha = a end
    function f:GetFrameLevel() return 5 end
    function f:SetFrameLevel(v) self.level = v end
    function f:SetAllPoints() end
    function f:EnableMouse(v) self.mouse = v end
    function f:IsShown() return self.shown end
    function f:HookScript(event, callback) self.hooks[event] = callback end
    function f:RegisterEvent() end
    function f:SetScript(event, callback) self.scripts[event] = callback end
    function f:Hide() self.shown = false; if self.hooks.OnHide then self.hooks.OnHide() end end
    if parent then parent.children[#parent.children + 1] = f end
    if name then _G[name] = f end
    return f
end
local events
CreateFrame = function(kind, _, parent)
    local f = frame(kind, nil, parent)
    if not parent then events = f end
    return f
end
local lib = {ToggleDropDownMenu = function() return 'lib-original' end, UIDropDownMenu_AddButton = function() end}
local questLib = {ToggleDropDownMenu = function() return 'quest-menu-native' end, UIDropDownMenu_AddButton = function() end}
LibStub = function(name) if name == 'LibUIDropDownMenu-4.0' then return lib elseif name == 'LibUIDropDownMenuQuestie-4.0' then return questLib end end
ToggleDropDownMenu = function() return 'native-original', nil, 9 end
UIDropDownMenu_AddButton = function() end
local S = {GetFont = function() return 'eui-font', '' end, GetAccentColor = function() return accent, 0.5, 0.6 end,
    GetPanelColor = function() return 0.03, 0.03, 0.03, 0.95 end,
    OnLooksChanged = function(fn) looks[#looks + 1] = fn end}
function S.Shell(f, options) f.shell = true; assert(options.noTopBar) end
local module = {enabled = true}
assert(loadfile('EUIAddonSkins/Menus.lua'))('EUIAddonSkins', ns)
local owner, unrelated = frame(), frame()
DropDownList1 = frame('Frame', 'DropDownList1')
DropDownList1.MenuBackdrop = frame('Frame', nil, DropDownList1)
local button = frame('Button', 'DropDownList1Button1', DropDownList1)
local text, highlight, arrow = region('FontString'), region(), region()
button.regions = {text}
button.GetFontString = function() return text end
button.GetHighlightTexture = function() return highlight end
button.ExpandArrow = arrow
button.callback = function() return 'emote-insert-original' end
button.disabled = true
DropDownList1.dropdown, DropDownList1.shown = owner, true
ns.BindPopupOwner(S, module, owner); flush()
assert(DropDownList1.MenuBackdrop.alpha == 0 and text.font[1] == 'eui-font')
assert(text.color[2] == 0.82 and text.text == '|Temote-art:0|t xqcA' and button.callback() == 'emote-insert-original' and button.disabled)
assert(arrow.color[1] == accent and highlight.color[4] == 0.1)
local layer = DropDownList1.children[#DropDownList1.children]
assert(layer.shell and layer.accent and layer.mouse == false and layer.level < DropDownList1:GetFrameLevel())
-- Submenus inherit root ownership, retaining independent content/actions.
DropDownList2 = frame('Frame', 'DropDownList2'); DropDownList2.shown = true; DropDownList2.dropdown = button
DropDownList2.Backdrop = frame('Frame', nil, DropDownList2)
local sub = frame('Button', nil, DropDownList2); sub.regions = {region('FontString')}
local a, b, c = ToggleDropDownMenu(); assert(a == 'native-original' and b == nil and c == 9)
assert(DropDownList2.Backdrop.alpha == 0 and sub.regions[1].font[1] == 'eui-font', 'submenu exposed native style until timer')
flush()
assert(DropDownList2.Backdrop.alpha == 0 and sub.regions[1].font[1] == 'eui-font')
-- A visual variant follows the owning menu through the submenu chain.
local forever, shellsBuilt = true, 0
local variant = {noAccent = true, hoverColor = {0.8, 0.56, 0.32}, hoverAlpha = 0.38,
    legacyShell = function(host) host.forever = true; shellsBuilt = shellsBuilt + 1 end}
local options = {legacyLook = function() return forever and variant or nil end}
DropDownList2.rxpBackground = frame()
local separator = region()
separator.GetTexture = function() return "Interface/Common/UI-TooltipDivider-Transparent" end
sub.Icon = separator
sub.scripts.OnClick = function() return 'native nested selection' end
ns.BindPopupOwner(S, module, owner, options)
local foreverRoot = DropDownList1.children[#DropDownList1.children]
local foreverSub = DropDownList2.children[#DropDownList2.children]
assert(foreverRoot.forever and foreverSub.forever and not foreverSub.mouse and layer.alpha == 0)
assert(DropDownList2.rxpBackground.alpha == 0 and highlight.color[1] == 0.8 and highlight.color[4] == 0.38)
assert(sub.scripts.OnClick() == 'native nested selection' and separator.color[1] == 0.75)
ToggleDropDownMenu(); assert(shellsBuilt == 2)
forever = false
ns.RefreshPopupMenusNow()
assert(foreverRoot.alpha == 0 and foreverSub.alpha == 0 and layer.alpha == 1)
assert(DropDownList2.rxpBackground.alpha == 1 and highlight.color[4] == 0.1 and separator.color[2] == 0.82)
accent = 0.9; for _, fn in ipairs(looks) do fn() end; flush(); assert(arrow.color[1] == 0.9)
DropDownList1:Hide(); DropDownList2:Hide()
assert(layer.alpha == 0 and DropDownList1.MenuBackdrop.alpha == 1 and text.font[1] == 'native-font')
assert(arrow.color[2] == 0.82 and highlight.color[4] == 1)
-- Reuse for an unrelated addon must not inherit our overlay or font.
DropDownList1.dropdown, DropDownList1.shown = unrelated, true
ToggleDropDownMenu(); flush()
assert(layer.alpha == 0 and text.font[1] == 'native-font' and DropDownList1.MenuBackdrop.alpha == 1)
-- Native changes during owner replacement win over old snapshot values.
DropDownList1.dropdown = owner; ToggleDropDownMenu(); flush()
DropDownList1.dropdown = unrelated; text:SetFont('other-native-font', 17, 'THICKOUTLINE')
ToggleDropDownMenu(); flush(); assert(text.font[1] == 'other-native-font' and text.font[2] == 17)
-- Library menus, independent module toggles and combat deferral.
local emoteOwner = frame()
local emoteModule = {enabled = true}
L_DropDownList1 = frame('Frame', 'L_DropDownList1'); L_DropDownList1.dropdown, L_DropDownList1.shown = emoteOwner, true
L_DropDownList1.Backdrop = frame('Frame', nil, L_DropDownList1)
ns.BindPopupOwner(S, emoteModule, emoteOwner); assert(lib:ToggleDropDownMenu() == 'lib-original'); flush()
assert(L_DropDownList1.Backdrop.alpha == 0)
emoteModule.enabled = false; for _, fn in ipairs(looks) do fn() end; flush()
assert(L_DropDownList1.Backdrop.alpha == 1)
emoteModule.enabled = true; combat = true; ns.RefreshPopupMenus(); flush(); assert(L_DropDownList1.Backdrop.alpha == 1)
combat = false; events.scripts.OnEvent(events, 'PLAYER_REGEN_ENABLED'); flush(); assert(L_DropDownList1.Backdrop.alpha == 0)
L_DropDownList1:Hide()
-- Questie's private menu namespace paints immediately and restores on native reuse.
local questOwner = frame(); local questModule = {enabled = true}
L_DropDownListQuestie1 = frame('Frame', 'L_DropDownListQuestie1')
L_DropDownListQuestie1.dropdown, L_DropDownListQuestie1.shown = questOwner, true
L_DropDownListQuestie1.Backdrop = frame('Frame', nil, L_DropDownListQuestie1)
ns.BindPopupOwner(S, questModule, questOwner)
assert(questLib:ToggleDropDownMenu() == 'quest-menu-native')
assert(L_DropDownListQuestie1.Backdrop.alpha == 0, 'Questie menu deferred past first draw')
L_DropDownListQuestie1.dropdown = unrelated; questLib:UIDropDownMenu_AddButton()
assert(L_DropDownListQuestie1.Backdrop.alpha == 1, 'Questie menu reuse lost native style')
L_DropDownListQuestie1:Hide()
-- AddonFactory's unnamed pool is registered explicitly and restores on reuse.
local custom = frame('Button'); custom.Backdrop = frame('Frame', nil, custom)
local customRow = frame('Button', nil, custom); local customText = region('FontString')
customRow.regions = {customText}; customRow.GetFontString = function() return customText end
customRow.callback = function() return 'original-options-action' end
customRow.Check, customRow.UnCheck = region(), region()
customRow.UnCheck.shown = false
function custom:Toggle(dropdown) self.dropdown = dropdown; self.shown = true; return nil, 31 end
ns.BindPopupList(S, emoteModule, emoteOwner, custom)
local missing, extra = custom:Toggle(emoteOwner)
assert(missing == nil and extra == 31 and custom.Backdrop.alpha == 0, 'custom menu first-frame paint/returns lost')
assert(customText.font[1] == 'eui-font' and customRow.callback() == 'original-options-action')
assert(customRow.Check.alpha == 0 and customRow.regions[2].alpha == 1 and customRow.regions[3].alpha == 0)
customRow.Check.shown, customRow.UnCheck.shown = false, true
customRow.hooks.OnClick()
assert(customRow.regions[2].alpha == 0 and customRow.regions[3].alpha == 1, 'live menu marker state lost')
local customLayer = custom.children[#custom.children]
custom:Hide(); assert(custom.Backdrop.alpha == 1 and customLayer.alpha == 0)
assert(customRow.Check.alpha == 0.8 and customRow.regions[2].alpha == 0 and customRow.regions[3].alpha == 0, 'native marker restoration lost')
custom:Toggle(unrelated)
assert(customText.font[1] == 'native-font' and custom.Backdrop.alpha == 1 and customLayer.alpha == 0, 'unrelated pool owner inherited skin')
custom:Toggle(emoteOwner); assert(custom.Backdrop.alpha == 0)
-- Compact menu checks are opt-in; defaults above keep their existing artwork.
local previousLibList = L_DropDownList1
local compactOwner, compactModule = frame(), {enabled = true}
local compactOptions = {compactChecks = true, noAccent = true, chevrons = true}
local compactList = frame('Frame', 'L_DropDownList1')
compactList.Backdrop = frame('Frame', nil, compactList)
local compactRow = frame('Button', nil, compactList)
local compactText = region('FontString'); compactRow.regions = {compactText}
compactRow.GetFontString = function() return compactText end
compactRow.Check, compactRow.UnCheck = region(), region()
compactRow.Check.shown, compactRow.UnCheck.shown = false, true
-- The native texture stays shown while its actual submenu button is hidden.
local expand = frame('Button', nil, compactRow); local expandTexture = region()
expand.GetNormalTexture = function() return expandTexture end
expand.scripts.OnMouseDown = function() return 'native submenu', nil, 17 end
compactRow.ExpandArrow = expand
compactList.dropdown, compactList.shown = compactOwner, true
ns.BindPopupOwner(S, compactModule, compactOwner, compactOptions)
local compactLayer = compactList.children[#compactList.children]
assert(not compactLayer.accent, 'compact owner unexpectedly acquired a top accent stripe')
local submenuChevron = compactRow.regions[2]
assert(expandTexture:IsShown() and not expand:IsShown() and submenuChevron.alpha == 0, 'leaf row gained a false submenu arrow')
expand.shown = true; ns.RefreshPopupMenusNow(); assert(submenuChevron.alpha == 1)
local sa,sb,sc = expand.scripts.OnMouseDown(); assert(sa == 'native submenu' and sb == nil and sc == 17)
expand:Hide(); ns.RefreshPopupMenusNow(); assert(submenuChevron.alpha == 0)
local checkedMarker, firstBox = compactRow.regions[3], compactRow.regions[4]
local uncheckedMarker, secondBox = compactRow.regions[5], compactRow.regions[6]
assert(firstBox.alpha == 0 and secondBox.alpha == 1 and uncheckedMarker.color[1] == 0.05)
compactRow.Check.shown, compactRow.UnCheck.shown = true, false
compactRow.hooks.OnClick()
assert(firstBox.alpha == 1 and secondBox.alpha == 0 and checkedMarker.color[1] == accent)
local compactCount, markerWrites = #compactRow.regions, 0
for _, marker in ipairs({checkedMarker, uncheckedMarker}) do
    local original = marker.SetColorTexture
    marker.SetColorTexture = function(...) markerWrites = markerWrites + 1; return original(...) end
end
for _ = 1, 1000 do compactRow.hooks.OnClick() end
assert(#compactRow.regions == compactCount and markerWrites == 0, 'stable compact checks recreated or repainted artwork')
compactRow.disabled = true; compactRow.hooks.OnClick(); assert(checkedMarker.color[1] == 0.4)
compactRow.disabled = false; compactRow.hooks.OnClick(); assert(checkedMarker.color[1] == accent)
compactModule.enabled = false; ns.RefreshPopupMenusNow()
assert(firstBox.alpha == 0 and secondBox.alpha == 0 and compactRow.Check.alpha == 0.8)
compactModule.enabled = true; ns.RefreshPopupMenusNow()
compactList.dropdown = unrelated; ns.RefreshPopupMenusNow()
assert(firstBox.alpha == 0 and secondBox.alpha == 0 and compactRow.Check.alpha == 0.8)
assert(compactText.font[1] == 'native-font' and compactText.color[2] == 0.82)
compactList.dropdown = emoteOwner; ns.RefreshPopupMenusNow()
assert(firstBox.alpha == 0 and secondBox.alpha == 0 and uncheckedMarker.color[1] == 0.3, 'default owner inherited compact artwork')
compactList:Hide(); L_DropDownList1 = previousLibList
-- Modern Menu.GetManager() proxies expose their current owner publicly.
local modern = frame('Frame'); modern.NineSlice = frame('Frame', nil, modern)
modern.shown, modern.owner = true, emoteOwner
function modern:GetOwnerRegion() return self.owner end
local attached, allocatedFonts = 0, 0
local textures = {}
function modern:AttachTexture()
    attached = attached + 1
    -- Reuse the same native pool across menu acquisitions.
    local tex = textures[attached] or region(); textures[attached] = tex
    self.regions[attached] = tex
    return tex
end
function modern:CreateTexture() error('compositor CreateTexture forbidden') end
CreateFont = function()
    allocatedFonts = allocatedFonts + 1
    return {SetFont = function(self, ...) self.font = {...} end}
end
local modernRow = frame('Button', nil, modern)
local nativeFont = {font = {'native-font', 13, 'OUTLINE'}}
local modernText = region('FontString'); modernText.SetFont = nil; modernText.fontObject = nativeFont
setmetatable(modernText, {__index = function(_, key) if key == 'SetFont' then error('compositor SetFont forbidden, including lookup') end end})
function modernText:GetFont() return table.unpack(self.fontObject.font) end
function modernText:GetFontObject() return self.fontObject end
modernText.textColor = {0.5, 0.5, 0.5, 0.8}
function modernText:GetTextColor() return table.unpack(self.textColor) end
function modernText:SetTextColor(...) self.textColor = {...} end
function modernText:SetFontObject(value) self.fontObject = value; self.textColor = {1, 1, 1, 1} end
modernRow.regions = {modernText}
modernRow.GetFontString = function() return modernText end
modernRow.callback = function() return 'modern-native-action' end
local description = {initializers = {}}
function description:AddInitializer(callback) self.initializers[#self.initializers + 1] = callback end
function modern:EnumerateElementDescriptions(callback) callback(1, description) end
local function toggleModern()
    -- MenuResponse.Refresh clears pooled row state and runs native initializers
    -- before addon initializers, without closing or reopening the menu.
    modernText.fontObject = nativeFont
    for _, initialize in ipairs(description.initializers) do initialize(modernRow, description, modern) end
    return 'toggle-native'
end
ns.BindPopupList(S, emoteModule, emoteOwner, modern)
assert(modern.NineSlice.alpha == 0, 'modern menu native border was left visible')
assert(modernText:GetFont() == 'eui-font' and modernRow.callback() == 'modern-native-action', 'modern menu font/action lost')
assert(modernText.textColor[1] == 0.5 and modernText.textColor[4] == 0.8, 'modern disabled/text colours were changed')
assert(#modern.children == 2 and attached == 2, 'modern menu created an unmanaged overlay frame')
ns.RefreshPopupMenusNow(); assert(attached == 2, 'warm modern menu refresh allocated duplicate regions')
for _ = 1, 20 do
    assert(toggleModern() == 'toggle-native' and modernText:GetFont() == 'eui-font', 'checkbox refresh reset the modern menu font')
    ns.RefreshPopupMenusNow()
end
assert(#description.initializers == 1 and attached == 2, 'checkbox refresh duplicated initializers or menu regions')
emoteModule.enabled = false; toggleModern()
assert(modernText:GetFontObject() == nativeFont, 'disabled skin initializer still changed menu fonts')
emoteModule.enabled = true; toggleModern()
assert(modernText:GetFont() == 'eui-font')
modern.owner = unrelated; ns.RefreshPopupMenusNow()
assert(modern.NineSlice.alpha == 1, 'modern pooled menu retained another owner skin')
toggleModern(); assert(modernText:GetFontObject() == nativeFont, 'old initializer styled another owner menu')
modern.owner = emoteOwner; ns.RefreshPopupMenusNow()
assert(modern.NineSlice.alpha == 0, 'modern menu failed to restyle for its owner')
modern:Hide(); assert(modern.NineSlice.alpha == 1)
assert(modernText:GetFontObject() == nativeFont, 'modern font-object restoration failed')
for _ = 1, 50 do
    -- Blizzard discards compositor-assigned fields and returns its textures to
    -- the pool. A new acquisition can have a different level and new rows.
    modern.euiAddonSkinsMenuFill, modern.euiAddonSkinsMenuAccent = nil, nil
    modern.owner, modern.shown, attached = emoteOwner, true, 0
    modernText.fontObject = nativeFont
    ns.BindPopupList(S, emoteModule, emoteOwner, modern)
    assert(modern.euiAddonSkinsMenuFill.alpha == 1 and modernText:GetFont() == 'eui-font', 'reopened menu lost its background or text')
    assert(attached == 2 and #modern.children == 2 and modernRow.callback() == 'modern-native-action')
    modern:Hide()
end
assert(allocatedFonts == 1 and #textures == 2, 'modern menu font/texture pool grew on every open')
modern.owner, modern.shown = emoteOwner, true
ns.RefreshPopupMenusNow()
-- A renderer reset may precede our hide callback. Stale snapshot restoration
-- must not modify regions that now belong to an unrelated pooled menu.
modern.euiAddonSkinsMenuFill, modern.euiAddonSkinsMenuAccent = nil, nil
modern.owner = unrelated; modern.NineSlice.alpha = 1; modernText.fontObject = nativeFont
ns.RefreshPopupMenusNow()
assert(modernText:GetFontObject() == nativeFont and modern.NineSlice.alpha == 1, 'stale acquisition restored into a reused menu')
flush()
assert(#errors == 0, table.concat(errors, '\n'))
print('PASS: scoped legacy/library popup/submenu styling, native reuse/restoration, preserved emotes/actions/colors, live accents, independent toggles and combat deferral')

do
-- Shared confirmation dialogs: texture-only, no font or action setters.
local popup = frame('Frame')
function popup:Show() self.shown = true end
popup.accept = frame('Button', nil, popup)
popup.cancel = frame('Button', nil, popup)
local border = frame('Frame', nil, popup)
local edge, red = region(), region()
border.regions = {edge}; popup.accept.regions = {red}
local text = region('FontString'); popup.regions = {text}
function text:SetFont() error('confirmation font must remain native') end
function text:SetTextColor() error('confirmation colour must remain native') end
local action = function() return 'accepted', nil, 7 end
popup.accept.scripts.OnClick = action
local panels = 0
local dialogLooks = {}
local dialogSkin = {
    Panel = function(layer) panels = panels + 1 end,
    OnLooksChanged = function(fn) dialogLooks[#dialogLooks+1] = fn end,
}
module.enabled = true; combat = false; popup.shown = true
ns.StyleTextureDialog(dialogSkin, module, popup, true)
assert(edge.alpha == 0 and red.alpha == 0 and text.alpha == 0.8)
assert(panels == 3 and popup.accept.scripts.OnClick == action)
local a,b,c = popup.accept.scripts.OnClick(); assert(a=='accepted' and b==nil and c==7)
for _=1,30 do
    ns.StyleTextureDialog(dialogSkin, module, popup, true)
    popup:Hide()
    assert(edge.alpha==0.8 and red.alpha==0.8)
    popup:Show()
    ns.StyleTextureDialog(dialogSkin, module, popup, true)
end
assert(panels==3 and #dialogLooks==1, 'popup reopening allocated layers/hooks')
popup:Show()
assert(edge.alpha==0.8 and red.alpha==0.8, 'visible popup replacement retained previous owner skin')
ns.StyleTextureDialog(dialogSkin, module, popup, true)
ns.StyleTextureDialog(dialogSkin, module, popup, false)
assert(edge.alpha==0.8 and red.alpha==0.8, 'foreign owner retained dialog skin')
combat=true;ns.StyleTextureDialog(dialogSkin,module,popup,true)
assert(edge.alpha==0.8 and panels==3, 'combat created or styled popup')
combat=false;ns.StyleTextureDialog(dialogSkin,module,popup,true)
module.enabled=false;dialogLooks[1]()
assert(edge.alpha==0.8, 'disabled popup skin not restored')
module.enabled=true;popup.protected=true
ns.StyleTextureDialog(dialogSkin,module,popup,true)
assert(edge.alpha==0.8, 'protected popup styled')
print('PASS: texture-only dialogs preserve fonts/actions; restore ownership/toggle/hide; reuse layers and skip combat/protected frames')
end

do
-- KiwiFarm completion must repaint reused lists after native reconstruction,
-- without queuing a full stats-window scan. Use the real guarded hook helper.
assert(loadfile('EUIAddonSkins/Widgets.lua'))('EUIAddonSkins', ns)
local kiwiConfig
KiwiFarm = nil
ns.RegisterScopedSkin = function(id, _, config) if id == 'KiwiFarm' then kiwiConfig = config end end
assert(loadfile('EUIAddonSkins/Skins/KiwiFarm.lua'))('EUIAddonSkins', ns)
assert(kiwiConfig and not kiwiConfig.available(), 'missing KiwiFarm reported available')
local kiwiModule = {enabled=true}
local fullRefreshes, nativeOpens = 0, 0
KiwiFarm = frame('Frame', 'KiwiFarm')
local statsText=region('FontString');KiwiFarm.regions={statsText}
local statsWrites=0
function statsText:SetFont(...)statsWrites=statsWrites+1;self.font={...};return true,nil,19 end
function statsText:SetText(value)self.text=value;return 'stats-native'end
KiwiFarmPopupMenu = frame('Frame', 'KiwiFarmPopupMenu')
local kiwiOwner = KiwiFarmPopupMenu
local kiwiList = frame('Frame', 'DropDownList1')
kiwiList.MenuBackdrop = frame('Frame', nil, kiwiList)
local kiwiRow = frame('Button', nil, kiwiList)
local kiwiText = region('FontString');kiwiRow.regions={kiwiText}
function kiwiText:GetTextColor()return table.unpack(self.color)end
function kiwiText:SetTextColor(...)self.color={...}end
function kiwiText:GetText()return self.text end
local nativeArrow=region();kiwiRow.ExpandArrow=nativeArrow
local kiwiHighlight=region();kiwiRow.GetHighlightTexture=function()return kiwiHighlight end
local previousCreate=kiwiRow.CreateTexture
function kiwiRow:CreateTexture(...)
    local texture=previousCreate(self,...)
    function texture:SetTexture(value)self.path=value end
    return texture
end
kiwiRow.name='KiwiTestRow'
KiwiTestRowCheck=region();KiwiTestRowUnCheck=region();KiwiTestRowUnCheck.shown=false
kiwiRow.GetFontString=function()return kiwiText end
kiwiRow.callback=function()return 'session-native',nil,23 end
local kiwiSub = frame('Frame', 'DropDownList2')
kiwiSub.MenuBackdrop=frame('Frame',nil,kiwiSub)
local subRow=frame('Button',nil,kiwiSub);local subText=region('FontString');subRow.regions={subText}
function KiwiFarm:ShowMenu(newOwner)
    nativeOpens=nativeOpens+1
    if newOwner then kiwiOwner=newOwner end
    kiwiList.dropdown,kiwiList.shown=kiwiOwner,true
    if kiwiList.hooks.OnShow then kiwiList.hooks.OnShow()end
    -- Renderer rebuilding after OnShow can overwrite an early skin pass.
    kiwiText:SetFont('native-font',13,'OUTLINE')
    kiwiSub.dropdown,kiwiSub.shown=kiwiRow,true
    subText:SetFont('native-font',13,'OUTLINE')
    return 'kiwi-native',nil,nativeOpens
end
function KiwiFarm:PLAYER_REGEN_ENABLED()return 'native-combat-end'end
local H=ns.CreateSkinHelper(S,kiwiModule)
local C={H=H,S=S,module=kiwiModule,MenuOwner=function(owner)ns.BindPopupOwner(S,kiwiModule,owner)end}
local function fullRefresh()fullRefreshes=fullRefreshes+1 end
kiwiConfig.hooks(C,fullRefresh)
assert(statsText.font[1]=='eui-font'and statsText.font[2]==13 and statsText.font[3]=='',
    'KiwiFarm stats font retains heavy outline or changes chosen size')
local fa,fb,fc=statsText:SetFont('user-font',20,'OUTLINE')
assert(fa==true and fb==nil and fc==19 and statsText.font[1]=='eui-font'and statsText.font[2]==20 and statsText.font[3]=='',
    'native layout font reset lost themed font, size or return values')
local stableFontWrites=statsWrites
for i=1,100 do assert(statsText:SetText('Session '..i)=='stats-native')end
assert(statsWrites==stableFontWrites,'recurring stats data triggered font work')
assert(kiwiConfig.available())
local x,y,z=KiwiFarm:ShowMenu()
assert(x=='kiwi-native'and y==nil and z==1,'KiwiFarm ShowMenu native returns changed')
assert(kiwiText.font[1]=='eui-font'and subText.font[1]=='eui-font','KiwiFarm completed menu did not repaint')
assert(fullRefreshes==0,'KiwiFarm menu unnecessarily refreshes main stats window')
local ownLayer=kiwiList.children[#kiwiList.children]
assert(not ownLayer.accent,'KiwiFarm menu retains repeated top accent bars')
assert(kiwiHighlight.color[4]==0.25,'KiwiFarm hover contrast did not increase')
assert(nativeArrow.alpha==0 and KiwiTestRowCheck.alpha==0,'native gold arrow/checkbox was not replaced')
local chevron=kiwiRow.regions[2]
assert(chevron.path:match('eui%-arrow%-right.png')and chevron.color[1]==0.75,'EUI neutral chevron missing')
kiwiText.text='Settings';ns.RefreshPopupMenusNow()
assert(kiwiText.color[1]==accent and kiwiText.color[2]==0.5,'KiwiFarm heading does not follow accent')
kiwiText.text='Session';ns.RefreshPopupMenusNow()
assert(kiwiText.color[2]==0.82,'pooled heading row did not recover native text colour')
local stableChildren=#kiwiList.children+#kiwiSub.children
local stableMarkers=#kiwiRow.regions
local stableShowHook=KiwiFarm.ShowMenu
for i=1,100 do
    kiwiList:Hide();kiwiSub:Hide();flush()
    assert(kiwiText.font[1]=='native-font' and ownLayer.alpha==0,'KiwiFarm hide failed native restoration')
    kiwiConfig.hooks(C,fullRefresh)
    local result,empty,count=KiwiFarm:ShowMenu()
    assert(result=='kiwi-native'and empty==nil and count==i+1)
    assert(kiwiText.font[1]=='eui-font'and subText.font[1]=='eui-font'and ownLayer.alpha==1,
        'KiwiFarm second/repeated open exposed native menu')
end
assert(KiwiFarm.ShowMenu==stableShowHook and #kiwiList.children+#kiwiSub.children==stableChildren,
    'KiwiFarm repeated opens duplicated hooks or visual layers')
assert(#kiwiRow.regions==stableMarkers,'KiwiFarm repeated opens allocated chevrons/checkbox markers')
assert(fullRefreshes==0,'KiwiFarm repeated opens queued stats scans')
local dynamicRow=frame('Button',nil,kiwiSub)
local dynamicText=region('FontString');dynamicRow.regions={dynamicText}
UIDropDownMenu_AddButton()
assert(dynamicText.font[1]=='eui-font'and fullRefreshes==0,'dynamic KiwiFarm submenu row missed styling')
-- Named global and active launcher can differ after native recreation.
kiwiList:Hide();kiwiSub:Hide();flush()
local replacement=frame('Frame');replacement.name='KiwiFarmPopupMenu'
KiwiFarm:ShowMenu(replacement)
assert(kiwiList.dropdown==replacement and kiwiText.font[1]=='eui-font','actual KiwiFarm owner not registered')
assert(KiwiFarm:PLAYER_REGEN_ENABLED()=='native-combat-end'and fullRefreshes==0)
kiwiList:Hide();kiwiSub:Hide();flush()
kiwiModule.enabled=false;KiwiFarm:ShowMenu()
for _,fn in ipairs(looks)do fn()end;flush()
assert(statsText.font[1]=='user-font'and statsText.font[2]==20 and statsText.font[3]=='OUTLINE',
    'disabled KiwiFarm did not restore native stats typography')
assert(kiwiText.font[1]=='native-font'and ownLayer.alpha==0,'disabled KiwiFarm menu styled')
kiwiList:Hide();kiwiSub:Hide();flush();kiwiModule.enabled=true;combat=true
KiwiFarm:ShowMenu()
assert(kiwiText.font[1]=='native-font','KiwiFarm menu styled during combat')
combat=false;events.scripts.OnEvent(events,'PLAYER_REGEN_ENABLED');flush()
assert(kiwiText.font[1]=='eui-font'and fullRefreshes==0,'KiwiFarm combat recovery lost styling')
kiwiList:Hide();kiwiSub:Hide();flush()
kiwiList.dropdown,kiwiList.shown=unrelated,true
ns.RefreshPopupMenusNow()
assert(kiwiText.font[1]=='native-font'and ownLayer.alpha==0,'unrelated menu inherited KiwiFarm skin')
assert(nativeArrow.alpha==0.8 and KiwiTestRowCheck.alpha==0.8 and chevron.alpha==0,
    'native menu artwork not restored for unrelated owner')
assert(kiwiHighlight.color[4]==1,'KiwiFarm hover tint leaked to an unrelated menu')
local aa,bb,cc=kiwiRow.callback();assert(aa=='session-native'and bb==nil and cc==23)
assert(kiwiText.color[2]==0.82,'KiwiFarm semantic text colours changed')
assert(#errors==0,table.concat(errors,'\n'))
print('BENCH KiwiFarm 100 repeated opens: full-window refreshes=0; new layers=0; duplicate hooks=0 (mock)')
print('PASS: KiwiFarm repeat opens/submenus/owner recreation, native actions/returns/colours, disable/combat, bounded layers/hooks')


-- Opted-in compositor checkbox cosmetics use AttachTexture and public resetters.
do
 local compare=LFG_CHECK_COMPARE==true
 local options={modernChecks=true,compactChecks=true}
 local own=frame();local menu=frame("Frame");menu.shown=true;menu.owner=own
 function menu:GetOwnerRegion()return self.owner end
 function menu:AttachTexture()local r=region();self.regions[#self.regions+1]=r;return r end
 local row=frame("Button",nil,menu)
 local desc={initializers={},resetters={},selected=true,enabled=true}
 function desc:IsCheckbox()return true end
 function desc:IsEnabled()return self.enabled end
 function desc:AddInitializer(fn)self.initializers[#self.initializers+1]=fn end
 function desc:AddResetter(fn)self.resetters[#self.resetters+1]=fn end
 function menu:EnumerateElementDescriptions(fn)fn(1,desc)end
 function row:GetElementDescription()return desc end
 local native1,native2=region(),region();local classIcon=region()
 row.leftTexture1,row.leftTexture2=native1,native2
 local pool,used={},0
 function row:AttachTexture()
  used=used+1;pool[used]=pool[used]or region();return pool[used]
 end
 function row:CreateTexture()error("raw compositor region creation forbidden")end
 row.action=function()return "native-pick",nil,71 end
 ns.BindPopupList(S,module,own,menu,options)
 if not compare then
 assert(native1.alpha==0 and native2.alpha==0,"opted-in menu checkbox was not replaced")
 assert(#pool==4 and #desc.resetters==1 and #desc.initializers==1)
 assert(pool[3].color[1]==accent,"selected marker lost the theme accent")
 end
 local a,b,c=row.action();assert(a=="native-pick"and b==nil and c==71)
 collectgarbage("collect");local heap=collectgarbage("count")
 collectgarbage("stop");local started=os.clock()
 for i=1,1000 do
  for _,fn in ipairs(desc.resetters)do fn(row)end
  assert(native1.alpha==.8 and native2.alpha==.8,"resetter failed to restore native checkbox")
  used=0;desc.selected=i%2==0;row.leftTexture2=desc.selected and native2 or nil
  for _,fn in ipairs(desc.initializers)do fn(row,desc,menu)end
  ns.RefreshPopupMenusNow()
  assert(native1.alpha==(compare and .8 or 0) and #pool==(compare and 0 or 4),"checkbox reacquisition grew art or lost styling")
 end
 local elapsed=(os.clock()-started)*1000
 local churn=collectgarbage("count")-heap;collectgarbage("restart");collectgarbage("collect")
 LFG_CHECK_RESULT=string.format('{"ms":%.6f,"churn_kib":%.6f,"retained_kib":%.6f,"pool":%d}',elapsed,churn,collectgarbage("count")-heap,#pool)
 desc.enabled=false
 for _,fn in ipairs(desc.initializers)do fn(row,desc,menu)end
 assert(classIcon.alpha==.8,"class icon was altered")
 menu.owner=unrelated;ns.RefreshPopupMenusNow()
 assert(native1.alpha==.8,"foreign menu retained checkbox suppression")
 for _,fn in ipairs(desc.resetters)do fn(row)end
 for _,fn in ipairs(desc.initializers)do fn(row,desc,menu)end
 assert(native1.alpha==.8 and #desc.resetters==(compare and 0 or 1),"old initializer modified foreign owner")
 menu.owner=own;menu.shown=true
 ns.BindPopupList(S,module,own,menu,options)
 combat=true;for _,fn in ipairs(desc.resetters)do fn(row)end
 for _,fn in ipairs(desc.initializers)do fn(row,desc,menu)end
 assert(native1.alpha==.8,"combat initializer restyled checkbox")
 combat=false;ns.RefreshPopupMenusNow();assert(native1.alpha==(compare and .8 or 0))
 module.enabled=false;ns.RefreshPopupMenusNow();assert(native1.alpha==.8)
 module.enabled=true;menu:Hide()
 print("PASS: opt-in modern compact checks, native actions/class art, public resetters, foreign reuse, combat/toggle and bounded attachment pool")
end


-- The Forever/Vanilla renderer creates one texture, including selected rows.
-- Prepare descriptions BEFORE native row construction; no first-frame fallback.
if not LFG_CHECK_COMPARE then
 local owner=frame();local menu=frame("Frame");menu.shown=false;menu.owner=owner
 function menu:GetOwnerRegion()return self.owner end
 function menu:AttachTexture()local r=region();self.regions[#self.regions+1]=r;return r end
 local selected=true
 local entry={initializers={},resetters={}}
 function entry:IsCheckbox()return true end
 function entry:IsEnabled()return true end
 function entry:IsSelected()return selected end
 function entry:AddInitializer(fn)self.initializers[#self.initializers+1]=fn end
 function entry:AddResetter(fn)self.resetters[#self.resetters+1]=fn end
 function entry:EnumerateElementDescriptions()return ipairs({})end
 local root={}
 function root:EnumerateElementDescriptions()return ipairs({entry})end
 local options={modernChecks=true,compactChecks=true}
 assert(ns.PreparePopupDescription,"missing pre-construction description preparation")
 ns.PreparePopupDescription(S,module,owner,root,options)
 local row=frame("Button",nil,menu)
 function row:GetElementDescription()return entry end
 local pool,used={},0
 function row:AttachTexture()
  used=used+1;pool[used]=pool[used]or region();return pool[used]
 end
 function row:CreateTexture()error("compositor CreateTexture lookup/call forbidden")end
 if LFG_NATIVE_VANILLA_CHECKBOX then
  local attach=row.AttachTexture
  function row:AttachTexture()
   local r=region();function r:SetAtlas(value)self.atlas=value end;return r
  end
  function row:AttachFontString()
   local text=region("FontString")
   function text:SetTextToFit(value)self.text=value end
   return text
  end
  LFG_NATIVE_VANILLA_CHECKBOX("English",row,function()return selected end)
  row.AttachTexture=attach
  assert(row.leftTexture1 and not row.leftTexture2,"actual Vanilla renderer contract changed")
 else row.leftTexture1=region()end
 for _,fn in ipairs(entry.initializers)do fn(row,entry,menu)end
 assert(row.leftTexture1.alpha==0 and pool[1].color[1]==accent,"selected Forever mark not lit before first show")
 assert(#pool==2 and #entry.initializers==1 and #entry.resetters==1)
 menu.shown=true
 function menu:EnumerateElementDescriptions(fn)fn(1,entry)end
 ns.BindPopupList(S,module,owner,menu,options)
 assert(#pool==2,"first menu show replaced or duplicated prebuilt checkbox art")
 for i=1,1000 do
  selected=i%2==0
  ns.RefreshPopupMenusNow()
  assert(#pool==2,"in-place selection change grew attachment pool")
  assert(pool[1].color[1]==(selected and accent or .05),"single-texture selection state incorrect")
 end
 -- Current overflow rows live behind public viewport containers.
 menu.children={}
 menu.ScrollBox={}
 function menu.ScrollBox:ForEachFrame(fn)
  fn({GetElementData=function()return row end})
 end
 selected=true;ns.RefreshPopupMenusNow()
 assert(pool[1].color[1]==accent,"current overflow viewport lost selected styling")
 selected=false;ns.RefreshPopupMenusNow()
 assert(pool[1].color[1]==.05,"current overflow viewport retained selected styling")
 for _,fn in ipairs(entry.resetters)do fn(row)end
 assert(row.leftTexture1.alpha==.8)
 menu:Hide()
 assert(#errors==0,table.concat(errors,"\n"))
 print("PASS: prepared first-draw Forever one-texture checkbox, live selected/unchecked states and bounded state flips")
end


-- Initial selected-state rendering must not depend on texture-pool paint order.
-- The live Forever client exposes TWO native selection textures, unlike the
-- single-texture Vanilla variant also covered above.
if not LFG_CHECK_COMPARE and not LFG_SKIP_INITIAL_PAINT then
 local function PaintedRegion(order)
  local r=region();r.paintOrder=order;r.width,r.height=20,20;r.x,r.y=0,0;r.layer,r.sub="ARTWORK",0
  function r:SetSize(w,h)self.width,self.height=w,h;self.writes=(self.writes or 0)+1 end
  function r:SetColorTexture(...)self.color={...};self.writes=(self.writes or 0)+1 end
  function r:SetDrawLayer(layer,sub)self.layer,self.sub=layer,sub or 0;self.writes=(self.writes or 0)+1 end
  function r:GetDrawLayer()return self.layer,self.sub end
  function r:SetPoint(point,relative,relativePoint,x,y)
   if point=="CENTER"then self.x=(relative.x or 0)+(x or 0);self.y=(relative.y or 0)+(y or 0)end
  end
  function r:SetAtlas(atlas)self.atlas=atlas end
  return r
 end
 local paintFailures=0
 local metrics={}
 local function Exercise(name,selections)
  local firstStarted=os.clock()
  local owner=frame();local menu=frame("Frame");menu.owner=owner
  local options={modernChecks=true,compactChecks=true}
  function menu:GetOwnerRegion()return self.owner end
  function menu:AttachTexture()local r=region();self.regions[#self.regions+1]=r;return r end
  local entries,rows={},{}
  for i,state in ipairs(selections)do
   local entry={initializers={},resetters={},state=state}
   function entry:IsCheckbox()return true end
   function entry:IsSelected()return self.state.selected()end
   function entry:IsEnabled()return self.state.enabled()end
   function entry:AddInitializer(fn)self.initializers[#self.initializers+1]=fn end
   function entry:AddResetter(fn)self.resetters[#self.resetters+1]=fn end
   function entry:EnumerateElementDescriptions()return ipairs({})end
   entries[i]=entry
   local row=frame("Button",nil,menu);rows[i]=row
   function row:GetElementDescription()return entry end
   row.native={PaintedRegion(0),PaintedRegion(0)}
   row.pool={}
   for j=1,4 do row.pool[j]=PaintedRegion(j);row.pool[j].alpha=0 end
   function row:CreateTexture()error("raw compositor region creation forbidden")end
   row.nativeCount=0
   function row:AttachTexture()
    if self.buildingNative then
     self.nativeCount=self.nativeCount+1
     return self.native[self.nativeCount]
    end
    self.used=self.used+1
    assert(self.used<=4,"initial-paint attachment growth")
    local texture=self.pool[self.order[self.used]]
    texture.alpha=.8
    return texture
   end
   function row:AttachFontString()
    local t=region("FontString");function t:SetTextToFit(text)self.text=text end
    return t
   end
  end
  local root={}
  function root:EnumerateElementDescriptions()return ipairs(entries)end
  function menu:EnumerateElementDescriptions(fn)for i,e in ipairs(entries)do fn(i,e)end end
  ns.PreparePopupDescription(S,module,owner,root,options)
  local function Build(row,order)
   row.used,row.nativeCount,row.order=0,0,order
   row.leftTexture1,row.leftTexture2=nil,nil
   for _,t in ipairs(row.native)do t.alpha=.8 end
   row.buildingNative=true
   local e=row:GetElementDescription()
   if LFG_NATIVE_TWO_TEXTURE_CHECKBOX then
    LFG_NATIVE_TWO_TEXTURE_CHECKBOX(name,row,function()return e:IsSelected()end)
   else
    row.leftTexture1=row:AttachTexture();row.leftTexture1:SetDrawLayer("ARTWORK",0)
    row.leftTexture1:SetPoint("LEFT")
    if e:IsSelected()then
     row.leftTexture2=row:AttachTexture();row.leftTexture2:SetDrawLayer("ARTWORK",1)
     row.leftTexture2:SetPoint("CENTER",row.leftTexture1,"CENTER",2,1)
    end
   end
   row.buildingNative=false
   for _,fn in ipairs(e.initializers)do fn(row,e,menu)end
  end
  local function VisibleCenter(row)
   local target=row.leftTexture2 or row.leftTexture1
   local top
   for _,t in ipairs(row.pool)do
    if t.alpha>0 and t.layer=="OVERLAY"
     and math.abs(target.x-t.x)<t.width/2 and math.abs(target.y-t.y)<t.height/2
     and(not top or t.sub>top.sub or t.sub==top.sub and t.paintOrder>top.paintOrder)then top=t end
   end
   return top
  end
  local function Verify(row)
   local e=row:GetElementDescription();local selected=e:IsSelected()
   local top=assert(VisibleCenter(row),"initial-paint indicator invisible")
   local expected=selected and(e:IsEnabled()and accent or .4)or .05
   if selected then
    local hasAccent=false
    for _,t in ipairs(row.pool)do if t.alpha>0 and t.color[1]==expected then hasAccent=true end end
    assert(hasAccent,"selected state was not painted before visibility test")
   end
   if top.color[1]~=expected then
    paintFailures=paintFailures+1
    assert(LFG_PAINT_BENCH,"initial selected indicator occluded by unchecked plate: "..name)
   end
   assert(row.leftTexture1.alpha==0 and(not row.leftTexture2 or row.leftTexture2.alpha==0))
   assert(#row.pool==4 and #e.initializers==1 and #e.resetters==1)
  end
  -- Same render layer uses pre-existing texture order, not acquisition order.
  -- This valid reused-pool order puts the empty plate above the selected mark
  -- on the broken implementation. There has been no click or timer.
  for _,row in ipairs(rows)do Build(row,{3,4,1,2});Verify(row)end
  menu.shown=true;ns.BindPopupList(S,module,owner,menu,options)
  for _,row in ipairs(rows)do Verify(row)end
  if name=="Playstyle"then metrics.first_open_ms=(os.clock()-firstStarted)*1000 end
  for _,row in ipairs(rows)do
   local e=row:GetElementDescription()
   if e:IsEnabled()then e.state.pick()end
   for _,fn in ipairs(e.resetters)do fn(row)end
   Build(row,{1,2,3,4});Verify(row)
  end
  menu:Hide()
  for _,row in ipairs(rows)do
   for _,fn in ipairs(row:GetElementDescription().resetters)do fn(row)end
   Build(row,{3,4,1,2});Verify(row)
  end
  menu.shown=true;ns.BindPopupList(S,module,owner,menu,options)
  local function Snapshot()
   local out={}
   for _,row in ipairs(rows)do
    for _,t in ipairs(row.pool)do out[#out+1]=t.color[1]end
   end
   return table.concat(out,",")
  end
  local before=Snapshot()
  local function Measure(key,fn)
   collectgarbage("collect");local heap=collectgarbage("count")
   collectgarbage("stop");local started=os.clock()
   for _=1,1000 do fn()end
   metrics[key.."_ms"]=(os.clock()-started)*1000
   metrics[key.."_churn_kib"]=collectgarbage("count")-heap
   collectgarbage("restart");collectgarbage("collect")
   metrics[key.."_retained_kib"]=collectgarbage("count")-heap
  end
  if name=="Playstyle"and LFG_PAINT_BENCH then
   Measure("refresh",ns.RefreshPopupMenusNow)
   Measure("reopen",function()
    menu:Hide()
    for _,row in ipairs(rows)do
     for _,fn in ipairs(row:GetElementDescription().resetters)do fn(row)end
     Build(row,{3,4,1,2})
    end
    menu.shown=true;ns.BindPopupList(S,module,owner,menu,options)
   end)
   Measure("state",function()
    for _,row in ipairs(rows)do
     local e=row:GetElementDescription();if e:IsEnabled()then e.state.pick()end
     for _,fn in ipairs(e.resetters)do fn(row)end
     Build(row,{1,2,3,4})
    end
   end)
   for _,row in ipairs(rows)do Verify(row)end
   before=Snapshot()
  end
  local function Writes()
   local count=0
   for _,row in ipairs(rows)do for _,t in ipairs(row.pool)do count=count+(t.writes or 0)end end
   return count
  end
  local written=Writes()
  for _=1,1000 do ns.RefreshPopupMenusNow()end
  assert(Writes()==written,"unchanged checkbox refresh rewrote cosmetic state")
  assert(Snapshot()==before,"unchanged refresh changed state")
  menu.owner=unrelated;ns.RefreshPopupMenusNow()
  for _,row in ipairs(rows)do
   for _,fn in ipairs(row:GetElementDescription().resetters)do fn(row)end
   assert(row.leftTexture1.alpha==.8,"foreign menu native art not restored")
   for _,t in ipairs(row.pool)do assert(t.alpha==0,"foreign menu retained indicator")end
  end
  menu:Hide()
 end
 local function Shapes(states)
  local rows={}
  for i,value in ipairs(states)do
   local selected,enabled=value[1],value[2]
   rows[i]={selected=function()return selected end,enabled=function()return enabled end,
    pick=function()selected=not selected end}
  end
  return rows
 end
 for _,name in ipairs({"Playstyle","Languages","Group classes"})do
  local rows=(LFG_SOURCE_INITIAL_SELECTIONS and LFG_SOURCE_INITIAL_SELECTIONS(name))or
   Shapes({{true,true},{true,true},{true,true},{true,true}})
  assert(#rows>0,"source-backed menu has no checkboxes: "..name)
  Exercise(name,rows)
  Exercise(name.." mixed",Shapes({{true,true},{false,true},{true,false},{false,false}}))
 end
 metrics.paint_failures=paintFailures
 local fields={}
 for k,v in pairs(metrics)do fields[#fields+1]=string.format('"%s":%.9f',k,v)end
 LFG_INITIAL_PAINT_RESULT="{"..table.concat(fields,",").."}"
 assert(#errors==0,table.concat(errors,"\n"))
 print("PASS: initial selected paint before clicks, both pool orders, native selection/disabled states, response/reopen/recycle and foreign isolation")
end

-- KiwiFarm's Appearance submenu controls only owned skin backgrounds.
do
    kiwiModule.enabled = true; combat = false
    EUIAddonSkinsDB = {details = {meter = true}, kiwiFarm = {backgroundOpacity = 0.6, menuOpacity = 0.8}}
    KiwiFarm.nativeColor = {0.1, 0.1, 0.1, 0.4}
    function KiwiFarm:GetBackdropColor() return table.unpack(self.nativeColor) end
    function KiwiFarm:SetBackdropColor(...) self.nativeColor = {...}; return 'colour-native' end
    UIDropDownMenu_Initialize = function() return 'init-native', nil, 7 end
    kiwiConfig.hooks(C, fullRefresh)
    local oldBackground = KiwiFarm:CreateTexture(); oldBackground.layer = 'BACKGROUND'
    kiwiConfig.visit(C, KiwiFarm, 'Frame')
    local background
    for _, child in ipairs(KiwiFarm.children) do if #child.regions == 3 and child.mouse == false then background = child end end
    assert(background and background.alpha == 0.6 and background.regions[1].color[4] == 1 and oldBackground.alpha == 0)
    local line = KiwiFarm.regions[#KiwiFarm.regions]
    assert(line.alpha == 0 and KiwiFarm.alpha == 1 and statsText:GetAlpha() == 0.8)
    ns.SkinRoots = function(_, options) return {{frame = KiwiFarm, options = options}} end
    local roots = kiwiConfig.roots()
    assert(roots[1].exclude[background], 'background was included in stats scans')
    local appearance = {text = 'Appearance', menuList = {{text = 'Native appearance', func = function() return 'appearance-native' end}}}
    local menu = {appearance}
    local a,b,c = UIDropDownMenu_Initialize(kiwiOwner, function() end, 'MENU', nil, menu)
    assert(a == 'init-native' and b == nil and c == 7 and #appearance.menuList == 2)
    local settings = appearance.menuList[2]
    assert(settings.text == 'AddonSkins' and appearance.menuList[1].func() == 'appearance-native')
    for _ = 1, 100 do UIDropDownMenu_Initialize(kiwiOwner, nil, 'MENU', nil, menu) end
    assert(#appearance.menuList == 2, 'settings entry duplicated on menu opens')
    local other = {{text = 'Appearance', menuList = {}}}
    UIDropDownMenu_Initialize(unrelated, nil, 'MENU', nil, other)
    assert(#other[1].menuList == 0, 'unrelated addon menu received settings')
    local function Find(list, text)
        for _, item in ipairs(list) do
            local name = type(item.text) == 'function' and item.text() or item.text
            if name:sub(1, #text) == text then return item end
        end
        error('missing menu item: ' .. text)
    end
    local opacity = Find(settings.menuList, 'Background opacity')
    Find(opacity.menuList, '0%').func()
    assert(background.alpha == 0 and KiwiFarm.alpha == 1 and statsText:GetAlpha() == 0.8, 'background opacity changed text/frame alpha')
    Find(opacity.menuList, '100%').func(); assert(background.alpha == 1)
    Find(opacity.menuList, 'Use KiwiFarm opacity').func(); assert(background.alpha == 0.4)
    assert(KiwiFarm:SetBackdropColor(0.2, 0.2, 0.2, 0.25) == 'colour-native' and background.alpha == 0.25)
    Find(opacity.menuList, '60%').func()
    KiwiFarm:SetBackdropColor(0.2, 0.2, 0.2, 0.9)
    assert(background.alpha == 0.6 and KiwiFarm.nativeColor[4] == 0.9, 'skin overwrote the native colour setting')
    local style = Find(settings.menuList, 'Background style')
    Find(style.menuList, 'Flat charcoal').func()
    assert(background.regions[2].color[4] == 0)
    Find(style.menuList, 'Soft centre highlight').func()
    assert(background.regions[2].color[4] > 0)
    local accentOption = Find(settings.menuList, 'Show accent line')
    accentOption.func(); assert(line.alpha == 1 and line.color[1] == accent, tostring(line.alpha)..':'..tostring(line.color[1])..':'..tostring(accent)..':'..tostring(EUIAddonSkinsDB.kiwiFarm.accent))
    -- Reopen the actual legacy menu and change only its owned fill.
    KiwiFarm:ShowMenu(); flush()
    local menuOpacity = Find(settings.menuList, 'Menu background opacity')
    Find(menuOpacity.menuList, '20%').func()
    local fill
    for _, texture in ipairs(ownLayer.regions) do if texture.color[1] == 0.065 then fill = texture end end
    assert(fill and fill.color[4] == 0.2 and kiwiList.alpha == 1 and kiwiText:GetAlpha() == 0.8)
    -- Rebuild the current owned submenu so native checkmarks stay current.
    local nativeToggle, rebuilds = ToggleDropDownMenu, 0
    ToggleDropDownMenu = function(...) rebuilds = rebuilds + 1; return nativeToggle(...) end
    local list = frame('Frame', 'DropDownList4'); list.shown = true; list.dropdown = kiwiOwner
    local anchor = {menuList = opacity.menuList}
    list.GetPoint = function() return 'TOPLEFT', anchor end
    UIDROPDOWNMENU_OPEN_MENU, UIDROPDOWNMENU_MENU_LEVEL = kiwiOwner, 4
    Find(opacity.menuList, '60%').func(); assert(rebuilds == 1)
    UIDROPDOWNMENU_OPEN_MENU = unrelated
    Find(opacity.menuList, '60%').func(); assert(rebuilds == 1)
    UIDROPDOWNMENU_OPEN_MENU, UIDROPDOWNMENU_MENU_LEVEL = nil, nil
    list.shown = false; ToggleDropDownMenu = nativeToggle
    local children, textures = #KiwiFarm.children, #KiwiFarm.regions
    for _ = 1, 100 do KiwiFarm:ShowMenu() end
    assert(#KiwiFarm.children == children and #KiwiFarm.regions == textures and fullRefreshes == 0)
    combat = true; Find(opacity.menuList, '80%').func()
    assert(EUIAddonSkinsDB.kiwiFarm.backgroundOpacity == 0.8 and background.alpha == 0.6)
    combat = false; events.scripts.OnEvent(); assert(background.alpha == 0.8)
    kiwiModule.enabled = false
    Find(opacity.menuList, '10%').func(); assert(EUIAddonSkinsDB.kiwiFarm.backgroundOpacity == 0.8)
    assert(settings.hidden())
    kiwiModule.enabled = true
    Find(settings.menuList, 'Reset skin settings').func()
    assert(EUIAddonSkinsDB.kiwiFarm == nil and EUIAddonSkinsDB.details.meter)
    assert(background.alpha == 0.9 and line.alpha == 0 and fill.color[4] == 0.95)
    assert(KiwiFarm.nativeColor[4] == 0.9 and KiwiFarm.alpha == 1)
    assert(#errors == 0, table.concat(errors, '\n'))
    print('PASS: KiwiFarm Appearance settings, saved values, native opacity cooperation, independent backgrounds, reset, combat/disable, owner scoping and menu reuse')
end
end
