local ADDON, ns = ...
local function DefineSkin()
local selected = {}
local footerSends = setmetatable({}, {__mode = "k"})
local highlightLayout = setmetatable({}, {__mode = "k"})
local tabNames = {"BugSackTabAll", "BugSackTabSession", "BugSackTabLast", "BugSackTabOptions"}
local function Owned(tab)
    local name = tab and tab.GetName and tab:GetName()
    for _, value in ipairs(tabNames) do if name == value then return true end end
end
local function Label(C, button)
    local text = button.GetFontString and button:GetFontString() or button.Text
    if text then
        local shade = button.IsEnabled and not button:IsEnabled() and 0.65 or 1
        C.H.Font(text, shade, shade, shade)
    end
end

local watchedSend, titlePaint = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})
local sendDialog, looksRevision = nil, 0
local function SafeParent(f)
    local p = f.GetParent and f:GetParent()
    if issecretvalue and issecretvalue(p) then return end
    return p
end
local function Anchored(f, point, relative, relativePoint)
    if not f.GetPoint then return false end
    local p, r, rp = f:GetPoint(1)
    if issecretvalue and (issecretvalue(p) or issecretvalue(r) or issecretvalue(rp)) then return false end
    return p == point and r == relative and rp == relativePoint
end
local function Pressed(C, f)
    local t = f.GetPushedTexture and f:GetPushedTexture()
    if not t then return end
    local r, g, b = C.S.GetAccentColor()
    t:SetTexture(nil); t:SetColorTexture(r, g, b, 0.12)
    t:SetDrawLayer("ARTWORK"); t:ClearAllPoints(); t:SetAllPoints(f); t:SetAlpha(1)
end
local function TitleSend(C, f)
    if not titlePaint[f] then
        local page = C.S.SoftPageButton or C.S.PageButton
        if not page then return end
        page(f, ">")
        titlePaint[f] = -1
    end
    if titlePaint[f] ~= looksRevision then
        Pressed(C, f); titlePaint[f] = looksRevision
    end
end
local function PaintDialog(C)
    local d, H = sendDialog, C.H
    if not d or not ns.IsEnabled(C.module) or InCombatLockdown and InCombatLockdown()
        or not H.Allowed(d.frame) or not d.frame:IsShown() then return end
    if SafeParent(d.input) ~= d.frame or SafeParent(d.send) ~= d.frame
        or SafeParent(d.close) ~= d.frame or SafeParent(d.frame) ~= UIParent
        or not H.Allowed(d.input) or not H.Allowed(d.send) or not H.Allowed(d.close) then return end
    if d.revision == looksRevision then return end
    if not d.styled then
        C.S.Shell(d.frame, {noAccent = true})
        if d.frame.SetBackdrop then d.frame:SetBackdrop(nil) end
        if H.Allowed(d.frame.NineSlice) then C.S.FadeNineSlice(d.frame.NineSlice) end
        H.Portrait(d.frame, false, true)
        d.styled = true
    end
    -- The native paragraph/font determines the popup's automatic height.
    -- Do not scan/re-font it or traverse EUI's newly created decoration.
    C.S.EditBox(d.input)
    for _, button in ipairs({d.send, d.close}) do
        H.Action(button, {"Text", "text"}); Label(C, button)
        d.states[button] = button:IsEnabled()
        for _, method in ipairs({"Enable", "Disable", "SetEnabled"}) do
            H.Hook(button, method, function()
                if SafeParent(button) ~= d.frame or SafeParent(d.frame) ~= UIParent then return end
                local enabled = button:IsEnabled()
                if d.states[button] == enabled then return end
                d.states[button] = enabled; Label(C, button)
            end)
        end
    end
    local title = d.frame.TitleContainer and d.frame.TitleContainer.TitleText
    if title then H.Font(title) end
    d.revision = looksRevision
end
local function ObserveDialog(C, owner)
    local H = C.H
    if SafeParent(owner) ~= _G.BugSackFrame or not GetCurrentKeyBoardFocus then return end
    local input = GetCurrentKeyBoardFocus()
    if issecretvalue and issecretvalue(input) then return end
    if not H.Allowed(input) or input:GetObjectType() ~= "EditBox" then return end
    if sendDialog and input == sendDialog.input and SafeParent(input) == sendDialog.frame then
        C.RefreshNow(); return
    end
    local popup = SafeParent(input)
    if not H.Allowed(popup) or popup:GetObjectType() ~= "Frame"
        or SafeParent(popup) ~= UIParent or not popup:IsShown() then return end
    local _, paragraph = input:GetPoint(1)
    if issecretvalue and issecretvalue(paragraph) then return end
    if not H.Allowed(paragraph) or paragraph:GetObjectType() ~= "FontString"
        or SafeParent(paragraph) ~= popup or not Anchored(input, "TOP", paragraph, "BOTTOM")
        or type(input:GetScript("OnEnterPressed")) ~= "function"
        or type(input:GetScript("OnEscapePressed")) ~= "function"
        or type(input:GetScript("OnTextChanged")) ~= "function" then return end
    -- Only this focus-derived dialog's direct children, never UIParent.
    local children, confirm, close = {popup:GetChildren()}
    if #children > 12 then return end -- inspected base template + three controls
    for _, f in ipairs(children) do
        if H.Allowed(f) and f:GetObjectType() == "Button" and SafeParent(f) == popup
            and type(f:GetScript("OnClick")) == "function" then
            if Anchored(f, "BOTTOMRIGHT", popup, "BOTTOM") then confirm = f end
        end
    end
    if not confirm then return end
    for _, f in ipairs(children) do
        if H.Allowed(f) and f:GetObjectType() == "Button" and SafeParent(f) == popup
            and type(f:GetScript("OnClick")) == "function"
            and Anchored(f, "LEFT", confirm, "RIGHT") then close = f end
    end
    if not close then return end
    sendDialog = {frame = popup, input = input, send = confirm, close = close, states = {}}
    C.RefreshNow() -- native click completed sizing/focus; existing combat deferral
end

ns.RegisterScopedSkin("BugSack", "BugSack", {
    softBorders = true, immediateShow = true,
    available = function() return _G.BugSack ~= nil end,
    roots = function() return ns.SkinRoots({"BugSackFrame"}, {bottomBar = 76, noAccent = true}) end,
    setup = function(C)
        if C.S.OnLooksChanged then C.S.OnLooksChanged(function() looksRevision = looksRevision + 1 end) end
    end,
    hooks = function(C, refresh)
        C.H.Hook(_G, "PanelTemplates_SelectTab", function(tab)
            if not Owned(tab) then return end
            for _, name in ipairs(tabNames) do selected[name] = _G[name] == tab end
            refresh()
        end)
        C.H.Hook(_G, "PanelTemplates_DeselectTab", function(tab)
            if Owned(tab) then selected[tab:GetName()] = false; refresh() end
        end)
        C.H.Hook(_G.BugSack, "OpenSack", C.RefreshNow)
        C.H.Hook(_G.BugSack, "OpenConfig", C.RefreshNow)
        C.H.Hook(_G.BugSack, "CreateOptionsTab", refresh)
        PaintDialog(C)
    end,
    visit = function(C, f, kind)
        local H, S = C.H, C.S
        local name = f.GetName and f:GetName() or ""
        if name == "BugSackFrame" then
            H.Portrait(f, false, true)
            local previous
            for _, tabName in ipairs(tabNames) do
                local tab = _G[tabName]
                if H.Allowed(tab) and tab.ClearAllPoints and tab.SetPoint then
                    tab:ClearAllPoints()
                    if previous then tab:SetPoint("LEFT", previous, "RIGHT", 4, 0)
                    else tab:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 12, 8) end
                    previous = tab
                end
            end
        end
        if kind == "Button" then
            if Owned(f) then return H.Tab(f, selected[name]) end
            if name == "BugSackHighlightButton" and not highlightLayout[f] and f.SetHeight then
                -- Retain native horizontal anchors and generic button treatment;
                -- align height once with our existing Previous/Next footer.
                f:SetHeight(28); highlightLayout[f] = true
            end
            if name == "BugSackSendButton" and SafeParent(f) == _G.BugSackFrame and not watchedSend[f] then
                watchedSend[f] = true
                H.Script(f, "OnClick", function() ObserveDialog(C, f) end)
            end
            if name == "BugSackSendButton" and not footerSends[f] then
                -- New BugSack anchors search/count to the icon beside Close.
                -- Only the older, verified footer Send belongs in our footer.
                local point, relative, relativePoint
                if f.GetPoint then point, relative, relativePoint = f:GetPoint(1) end
                if issecretvalue and (issecretvalue(point) or issecretvalue(relative)
                    or issecretvalue(relativePoint)) then return true end
                if f:GetParent() ~= _G.BugSackFrame or point ~= "LEFT"
                    or relative ~= _G.BugSackPrevButton or relativePoint ~= "RIGHT" then
                    local close = _G.BugSackFrame and _G.BugSackFrame.CloseButton
                    if H.Allowed(close) and SafeParent(f) == _G.BugSackFrame
                        and Anchored(f, "RIGHT", close, "LEFT") then TitleSend(C, f) end
                    return true -- no movement; unknown actions keep native art
                end
                footerSends[f] = true -- our own footer anchors change after this
            end
            if name == "BugSackNextButton" or name == "BugSackPrevButton"
                or name == "BugSackSendButton" or name == "BugSackWipeButton" then
                -- Keep translated labels and native click/shift-click actions.
                H.Action(f, {"Text", "text"})
                if f.NineSlice then S.FadeNineSlice(f.NineSlice) end
                for _, getter in ipairs({"GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture"}) do
                    local texture = f[getter] and f[getter](f)
                    if texture then H.Fade(texture) end
                end
                if f.ClearAllPoints and f.SetPoint and f.SetSize then
                    f:ClearAllPoints()
                    if name == "BugSackPrevButton" then
                        f:SetPoint("BOTTOMLEFT", BugSackFrame, "BOTTOMLEFT", 12, 44); f:SetSize(110, 28)
                    elseif name == "BugSackNextButton" then
                        f:SetPoint("BOTTOMRIGHT", BugSackFrame, "BOTTOMRIGHT", -12, 44); f:SetSize(110, 28)
                    else
                        f:SetPoint("BOTTOM", BugSackFrame, "BOTTOM", 0, 44); f:SetSize(160, 28)
                    end
                end
                Label(C, f)
                for _, method in ipairs({"Enable", "Disable", "SetEnabled"}) do
                    H.Hook(f, method, function() Label(C, f) end)
                end
                return true
            end
            local parent = f.GetParent and f:GetParent()
            local window = _G.BugSackFrame
            -- Keep the caption's native drag, tooltip and search actions.
            if window and ((window.TitleContainer and parent == window.TitleContainer)
                or parent == window and f.GetScript and f:GetScript("OnDoubleClick")) then
                Label(C, f); return true
            end
        end
    end,
})

end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("BugSack", DefineSkin)
else DefineSkin() end
