local ADDON, ns = ...
local function Library(name)
    return LibStub and LibStub(name, true)
end
local function App()
    local ace = Library("AceAddon-3.0")
    return ace and ace.GetAddon and ace:GetAddon("WowSimsExporter", true)
end
local function Forever()
    return WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
end
local function DefineSkin()
ns.RegisterModule("WowSimsExporter", "WoWSims Exporter", function()
    local app = App()
    return Forever() and app and type(app.CreateWindow) == "function"
end, function(S, module)
    local H = ns.CreateSkinHelper(S, module)
    local records = setmetatable({}, {__mode="k"})
    local roots = setmetatable({}, {__mode="k"})
    local generation, pending = 0, false
    local Acquire, Root, Refresh, Restore, Character
    local function Ready()
        return Forever() and ns.IsEnabled(module) and not (InCombatLockdown and InCombatLockdown())
    end
    local function Safe(frame)
        return H.Allowed(frame) and not (frame.IsProtected and frame:IsProtected())
    end
    local function Owned(widget)
        local state = records[widget]
        if not state or not state.owner or not roots[state.owner] then return end
        if widget.frame ~= state.frame or widget.frame:GetParent() ~= state.parent then
            Restore(widget)
            return
        end
        return state
    end
    -- Public EUI primitives register ONLY our non-interactive art. They never
    -- acquire the pooled native widget or its FontObjects.
    local function Surface(state, frame, kind)
        if not Safe(frame) or frame:GetFrameLevel() < 3 then return end
        local art = state.surfaces[frame]
        if not art then
            local host = CreateFrame("Frame", nil, frame)
            host:EnableMouse(false)
            host:SetAllPoints(frame)
            host:SetFrameLevel(frame:GetFrameLevel()-2)
            if kind == "input" then S.EditBox(host)
            else S.Panel(host, {noBorder=kind == "group" or kind == "tab"}) end
            art = {host=host,kind=kind}
            state.surfaces[frame] = art
        end
        if art.host:GetFrameLevel() ~= frame:GetFrameLevel()-2 then art.host:SetFrameLevel(frame:GetFrameLevel()-2) end
        if not art.host:IsShown() then art.host:Show() end
        return art
    end
    local function Fade(state, region)
        if not region or not region.GetObjectType or region:GetObjectType() ~= "Texture" or not H.Allowed(region) then return end
        if state.alpha[region] == nil then state.alpha[region] = region:GetAlpha() end
        if region:GetAlpha() ~= 0 then region:SetAlpha(0) end
    end
    local function FadeArt(state, frame)
        if not Safe(frame) then return end
        local art = state.surfaces[frame]
        for _, region in ipairs({frame:GetRegions()}) do
            if not art or (region ~= art.hover and region ~= art.thumb and region ~= art.separator) then Fade(state, region) end
        end
    end
    local function Backdrop(state, frame)
        if not Safe(frame) or not frame.GetBackdrop or not frame.SetBackdrop or state.backdrops[frame] then return end
        local old = frame:GetBackdrop()
        if old then
            state.backdrops[frame] = {value=old,color={frame:GetBackdropColor()},border={frame:GetBackdropBorderColor()}}
            frame:SetBackdrop(nil)
        end
    end
    local function Color(state, text, r, g, b)
        if not H.Allowed(text) or type(text.GetTextColor) ~= "function" then return end
        if not state.colors[text] then state.colors[text] = {text:GetTextColor()} end
        local x,y,z = text:GetTextColor()
        if x ~= r or y ~= g or z ~= b then text:SetTextColor(r,g,b) end
    end
    Restore = function(widget)
        local state = records[widget]
        if not state or not state.owner then return end
        roots[widget] = nil
        state.owner = nil -- Release cleanup runs even when disabled/in combat.
        for region, alpha in pairs(state.alpha) do
            if H.Allowed(region) and region:GetAlpha() == 0 then region:SetAlpha(alpha) end
        end
        for frame, old in pairs(state.backdrops) do
            if Safe(frame) and frame:GetBackdrop() == nil then
                frame:SetBackdrop(old.value)
                frame:SetBackdropColor(unpack(old.color))
                frame:SetBackdropBorderColor(unpack(old.border))
            end
        end
        for text, old in pairs(state.colors) do
            if H.Allowed(text) then text:SetTextColor(unpack(old)) end
        end
        for _, art in pairs(state.surfaces) do
            art.host:Hide()
            if art.hover then art.hover:Hide() end
            if art.thumb then art.thumb:Hide() end
            if art.separator then art.separator:Hide() end
        end
        if state.grip then
            local old = state.grip
            local region = old.region
            if H.Allowed(region) then
                region:SetTexture(old.texture)
                region:SetTexCoord(unpack(old.coords))
                region:SetVertexColor(unpack(old.color))
                region:ClearAllPoints()
                for _, point in ipairs(old.points) do region:SetPoint(unpack(point)) end
                region:SetSize(old.width,old.height)
            end
            state.grip=nil
        end
        wipe(state.alpha); wipe(state.backdrops); wipe(state.colors)
        state.parent, state.owner, state.generation = nil, nil, nil
    end
    local function Button(state, frame, kind)
        if not Safe(frame) then return end
        FadeArt(state, frame)
        local art = Surface(state, frame, kind or "button")
        if not art then return end
        if not art.hover then
            -- HIGHLIGHT belongs to the native button's existing hover/disabled
            -- state machine. No added mouse-state hooks or input interception.
            art.hover = frame:CreateTexture(nil, "HIGHLIGHT")
            art.hover:SetAllPoints(kind == "tab" and art.host or frame)
            art.hover:SetColorTexture(1,1,1,.07)
        end
        art.hover:Show()
        return art
    end
    local function Scroll(state, bar)
        if not Safe(bar) or not bar.GetThumbTexture then return end
        local thumb = bar:GetThumbTexture()
        if not H.Texture(thumb) then return end
        FadeArt(state, bar)
        local art = Surface(state, bar, "group")
        if not art then return end
        if not art.thumb then
            art.thumb = bar:CreateTexture(nil, "ARTWORK")
            art.thumb:SetPoint("TOP",thumb,"TOP")
            art.thumb:SetPoint("BOTTOM",thumb,"BOTTOM")
            art.thumb:SetWidth(5)
            art.thumb:SetColorTexture(.45,.45,.45,.9)
        end
        art.thumb:Show()
        -- Native thumb geometry/range remains authoritative; the thin texture
        -- follows its anchors without a scroll/OnUpdate callback.
        for _, key in ipairs({"ScrollUpButton","ScrollDownButton"}) do
            local button = bar[key] or (bar:GetName() and _G[bar:GetName()..key])
            if button and button:GetParent() == bar then FadeArt(state, button) end
        end
    end
    local function Check(widget, state)
        if type(widget.GetValue) ~= "function" or not H.Texture(widget.checkbg) or not H.Texture(widget.check) then return end
        Fade(state,widget.checkbg); Fade(state,widget.check); Fade(state,widget.highlight)
        local art = state.check
        if not art then
            local host = CreateFrame("Frame",nil,widget.frame)
            host:EnableMouse(false); host:SetSize(22,22)
            host:SetPoint("CENTER",widget.checkbg,"CENTER")
            S.Checkbox(host,{borderInset=4})
            local mark = host:CreateTexture(nil,"OVERLAY")
            mark:SetSize(8,8); mark:SetPoint("CENTER")
            art = {host=host,mark=mark}; state.check=art
            state.surfaces.check=art
        end
        art.host:Show()
        local value = widget:GetValue()
        local disabled = widget.disabled or (widget.tristate and value == nil)
        if art.value ~= value or art.disabled ~= disabled or art.generation ~= generation then
            if disabled then art.mark:SetColorTexture(.4,.4,.4,.8)
            else art.mark:SetColorTexture(S.GetAccentColor()) end
            art.mark:SetShown(value == true or (widget.tristate and value == nil) or false)
            art.value, art.disabled, art.generation = value, disabled, generation
        end
    end
    local function Overlap(left, right, widget)
        if not left or not right or left.obj ~= widget or right.obj ~= widget or not Safe(right) then return 0 end
        local point,relative,to,x,y = right:GetPoint(1)
        if issecretvalue and (issecretvalue(x) or issecretvalue(y)) then return 0 end
        if point == "LEFT" and relative == left and to == "RIGHT" and type(x) == "number" and x < 0 and y == 0 then return -x end
        return 0
    end
    local function Tabs(widget,state)
        if widget.border then Backdrop(state,widget.border); Surface(state,widget.border,"group") end
        local tabs = widget.tabs or {}
        for i, tab in ipairs(tabs) do
            if tab.obj == widget and Safe(tab) then
                -- AceGUI overlaps its cap artwork. Trim only our painted cells;
                -- native sizes, anchors, label placement and click areas stay put.
                local left = Overlap(tabs[i-1],tab,widget)/2
                local right = Overlap(tab,tabs[i+1],widget)/2
                local art = Button(state,tab,"tab")
                if art then
                    if art.left ~= left or art.right ~= right then
                        art.host:ClearAllPoints()
                        art.host:SetPoint("TOPLEFT",tab,"TOPLEFT",left,0)
                        art.host:SetPoint("BOTTOMRIGHT",tab,"BOTTOMRIGHT",-right,0)
                        art.left,art.right=left,right
                    end
                    if right > 0 and not art.separator then
                        art.separator = tab:CreateTexture(nil,"BORDER")
                        art.separator:SetPoint("TOPRIGHT",art.host,"TOPRIGHT",0,-3)
                        art.separator:SetPoint("BOTTOMRIGHT",art.host,"BOTTOMRIGHT",0,3)
                        art.separator:SetWidth(1)
                        art.separator:SetColorTexture(.25,.25,.25,.7)
                    end
                    if art.separator then art.separator:SetShown(right > 0 and tabs[i+1]:IsShown()) end
                end
                local text = tab.Text or (tab.GetFontString and tab:GetFontString())
                if tab.disabled then Color(state,text,.5,.5,.5)
                elseif tab.selected then Color(state,text,S.GetAccentColor())
                else Color(state,text,.9,.9,.9) end
            end
        end
    end
    local function Grip(widget,state)
        if state.grip or widget.frame ~= _G.WowSimsExporter then return end
        local sizer = widget.sizer_se
        local icon = _G.EllesmereUI and _G.EllesmereUI.RESIZE_ICON
        if type(icon) ~= "string" or icon == "" or not Safe(sizer) or sizer:GetParent() ~= widget.frame then return end
        local regions = {sizer:GetRegions()}
        if #regions ~= 2 then return end
        for _, region in ipairs(regions) do
            if not H.Texture(region) or region:GetTexture() ~= 137057 then return end
        end
        local region = regions[1]
        local points = {}
        for i=1,region:GetNumPoints() do points[i]={region:GetPoint(i)} end
        state.grip={region=region,texture=region:GetTexture(),coords={region:GetTexCoord()},
            color={region:GetVertexColor()},points=points,width=region:GetWidth(),height=region:GetHeight()}
        region:SetTexture(icon); region:SetTexCoord(0,1,0,1)
        region:SetVertexColor(1,1,1,.65)
        region:ClearAllPoints(); region:SetPoint("BOTTOMRIGHT",sizer,"BOTTOMRIGHT",-2,2)
        region:SetSize(14,14)
        Fade(state,regions[2])
    end
    local function Paint(widget,state)
        if not Ready() or not Owned(widget) or not Safe(widget.frame) then return end
        local kind = widget.type
        if kind == "Frame" then
            Backdrop(state,widget.frame); FadeArt(state,widget.frame)
            Surface(state,widget.frame,"window")
            Color(state,widget.titletext,S.GetAccentColor())
            Grip(widget,state)
            -- AceGUI Frame exports neither the Close nor the status host.
            -- Only its own direct obj-bound controls are eligible.
            for _, child in ipairs({widget.frame:GetChildren()}) do
                if child.obj == widget and Safe(child) then
                    if child.GetFontString and child:GetFontString() then Button(state,child)
                    elseif child.GetBackdrop and child:GetBackdrop() then
                        Backdrop(state,child); Surface(state,child,"group")
                    end
                end
            end
        elseif kind == "TabGroup" then Tabs(widget,state)
        elseif kind == "InlineGroup" then
            if widget.content then -- Native border belongs to this pooled group.
                local border = widget.content:GetParent()
                if border and border:GetParent() == widget.frame then
                    Backdrop(state,border); Surface(state,border,"group")
                end
            end
        elseif kind == "Button" then Button(state,widget.frame)
        elseif kind == "CheckBox" then Check(widget,state)
        elseif kind == "EditBox" then
            if Safe(widget.editbox) then FadeArt(state,widget.editbox); Surface(state,widget.editbox,"input") end
            if widget.button then Button(state,widget.button) end
        elseif kind == "MultiLineEditBox" then
            if widget.scrollBG then Backdrop(state,widget.scrollBG); Surface(state,widget.scrollBG,"input") end
            Scroll(state,widget.scrollBar)
            if widget.button then Button(state,widget.button) end
        elseif kind == "ScrollFrame" then Scroll(state,widget.scrollbar)
        end
        state.generation=generation
    end
    local function CopyDialog()
        local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
        local edit = focus and focus.obj
        local parent = edit and edit.parent
        if not Forever() or not ns.IsEnabled(module) or not edit or edit.type ~= "EditBox" or edit.editbox ~= focus
            or not parent or parent.type ~= "Frame" or not Safe(parent.frame)
            or not parent.children or #parent.children ~= 1 or parent.children[1] ~= edit
            or focus:GetParent() ~= edit.frame or edit.frame:GetParent() ~= parent.content
            or parent.isQueuedForRelease then return end
        Root(parent)
    end
    Acquire = function(widget, owner)
        -- These source-verified leaf widgets keep all native art and fonts.
        -- Do not attach lifetime hooks or ownership records to untouched leaves.
        if widget and (widget.type == "Label" or widget.type == "Icon") then return end
        if not widget or not Safe(widget.frame) or widget.frame.obj ~= widget
            or widget.isQueuedForRelease then return end
        local state = records[widget]
        if not state then
            state = {frame=widget.frame,surfaces={},alpha={},backdrops={},colors={}}
            records[widget]=state
            hooksecurefunc(widget,"Fire",function(self,event)
                if event == "OnRelease" then Restore(self); return end
                if not ns.IsEnabled(module) or not Owned(self) then return end
                if event == "OnClick" and self.type == "InteractiveLabel" then CopyDialog() end
                if event == "OnGroupSelected" then
                    if Ready() then Tabs(self,state) else pending=true end
                end
            end)
            if type(widget.AddChild) == "function" then
                hooksecurefunc(widget,"AddChild",function(self,child)
                    local current = Owned(self)
                    if not current then return end
                    if not ns.IsEnabled(module) then return end
                    if not Ready() then pending=true end
                    if child and Safe(child.frame) and child.parent == self and child.frame:GetParent() == self.content then Acquire(child,current.owner) end
                end)
            end
            if widget.type == "TabGroup" then
                hooksecurefunc(widget,"BuildTabs",function(self) local current=Owned(self); if current then if Ready() then Tabs(self,current) else pending=true end end end)
            end
            if widget.type == "CheckBox" then
                hooksecurefunc(widget,"SetValue",function(self) local current=Owned(self); if current then if Ready() then Check(self,current) else pending=true end end end)
                hooksecurefunc(widget,"SetDisabled",function(self) local current=Owned(self); if current then if Ready() then Check(self,current) else pending=true end end end)
            end
        end
        if state.owner and state.owner ~= owner then Restore(widget) end
        if not state.owner then
            state.owner, state.parent = owner, widget.frame:GetParent()
            state.generation=nil
        end
        if state.generation ~= generation then Paint(widget,state) end
        for _, child in ipairs(widget.children or {}) do
            if Safe(child.frame) and child.parent == widget and child.frame:GetParent() == widget.content then Acquire(child,owner) end
        end
    end
    Root = function(widget)
        if not widget or not widget.frame or not Safe(widget.frame) or widget.frame.obj ~= widget then return end
        if not Forever() or not ns.IsEnabled(module) then return end
        if InCombatLockdown and InCombatLockdown() then pending=true end
        local state = records[widget]
        if roots[widget] and state and state.generation == generation then return end
        roots[widget]=true
        Acquire(widget,widget)
    end
    local function Main()
        if not Forever() or not ns.IsEnabled(module) then return end
        local frame = _G.WowSimsExporter
        local widget = frame and frame.obj
        if widget and Safe(frame) and widget.frame == frame and widget.type == "Frame" and not widget.isQueuedForRelease
            and frame:IsShown() and widget.children and widget.children[1]
            and widget.children[1].type == "TabGroup" then Root(widget) end
    end
    Character = function(expected)
        local button = _G.WSECharacterFrameButton
        if expected and expected ~= button then return end
        if not button or not Safe(button) then return end
        local state = records[button]
        if button:GetObjectType() ~= "Button" or button:GetParent() ~= _G.CharacterFrame then
            if state and state.launcher then Restore(button) end
            return
        end
        if not Ready() then
            if InCombatLockdown and InCombatLockdown() then pending=true
            elseif state and state.owner then Restore(button) end
            return
        end
        if not state then
            state={surfaces={},alpha={},backdrops={},colors={},launcher=true}
            records[button]=state
            H.Script(button,"OnShow",Character)
            H.Script(button,"OnEnable",Character)
            H.Script(button,"OnDisable",Character)
        end
        -- This is a permanent exporter-owned button, not an AceGUI widget.
        state.owner=button
        if state.generation ~= generation then
            Button(state,button); state.generation=generation
        end
        local label=button:GetFontString()
        if button:IsEnabled() then Color(state,label,S.GetAccentColor())
        else Color(state,label,.5,.5,.5) end
    end
    Refresh = function()
        if not Ready() then
            if InCombatLockdown and InCombatLockdown() then pending=true
            else for widget in pairs(records) do if records[widget].owner then Restore(widget) end end end
            return
        end
        generation=generation+1
        Character()
        for widget in pairs(roots) do
            if widget.frame:IsShown() and records[widget].generation ~= generation then Acquire(widget,widget) end
        end
    end
    local app=App()
    H.Hook(app,"CreateWindow",Main)
    H.Hook(app,"ExportGear",Main)
    H.Hook(app,"OnInitialize",function() Character() end)
    local dialog=Library("AceConfigDialog-3.0")
    if dialog and type(dialog.FeedGroup) == "function" then
        hooksecurefunc(dialog,"FeedGroup",function(_,name,_,container,root)
            if name ~= "WowSimsExporter" and name ~= "WowSimsExporter_Profiles" then return end
            root = root or container
            if root and (root.type == "BlizOptionsGroup" or root.type == "Frame") then Root(root) end
        end)
    end
    local events=CreateFrame("Frame")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent",function() if pending then pending=false; Refresh() end end)
    module.refresh=Refresh
    if S.OnLooksChanged then S.OnLooksChanged(Refresh) end
    Character()
    -- A stale global can point at a Frame already borrowed by another addon.
    -- Initial ownership therefore begins only at an observed completed exporter
    -- call (or app-filtered FeedGroup), never through global lookup on refresh.
end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("WowSimsExporter",DefineSkin)
else DefineSkin() end
