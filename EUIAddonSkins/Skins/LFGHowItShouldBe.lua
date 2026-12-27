local _, ns = ...
local function Forever()
    return WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
end
local function App()
    local a = _G.LFGEnhanced
    if type(a) == "table" and type(a.GetTutorialContext) == "function"
        and a.Options and type(a.Options.Show) == "function" then return a end
end
local function DefineSkin()
ns.RegisterModule("LFGHowItShouldBe", "LFG - How It Should Be", function()
    return Forever() and App() ~= nil
end, function(S, module)
    local app = App()
    local H = ns.CreateSkinHelper(S, module)
    local roots, states, art = setmetatable({}, {__mode="k"}), setmetatable({}, {__mode="k"}), setmetatable({}, {__mode="k"})
    local excluded = setmetatable({}, {__mode="k"})
    local generation, pending, headerFound, excludedRaid = 1, false, false, nil
    local panels=setmetatable({}, {__mode="k"})
    local Walk, Discover, Refresh
    local menuOptions = {compactChecks=true, modernChecks=true}
    local function Ready()
        if not ns.IsEnabled(module) then return false end
        if InCombatLockdown and InCombatLockdown() then pending=true; return false end
        return true
    end
    local function Safe(f) return H.Allowed(f) end
    local function Visible(f)
        return f and (f.IsVisible and f:IsVisible() or not f.IsVisible and f:IsShown())
    end
    local function Native(f)
        if f == _G.LFGParentFrame or f == _G.LFGBrowseFrame or f == _G.LFGListingFrame
            or f == _G.LFGWhoListFrame or f == _G.LFGInvitePopup then return true end
        local name = f.GetName and f:GetName()
        return type(name) == "string" and name:match("^StaticPopup") ~= nil
    end
    local function Owned(f)
        for _=1,24 do
            if not Safe(f) or Native(f) then return false end
            if roots[f] then return true end
            f=f:GetParent()
        end
        return false
    end
    local function Texture(t) return H.Texture(t) end
    local function Fade(state,t)
        if not Texture(t) then return end
        if state.alpha[t] == nil then state.alpha[t]=t:GetAlpha() end
        if t:GetAlpha() ~= 0 then t:SetAlpha(0) end
    end
    local function Chrome(f,state,all)
        for _,t in ipairs({f:GetRegions()}) do
            if Texture(t) and t ~= state.hover and not art[t] then
                local layer=t:GetDrawLayer()
                if all or layer=="BACKGROUND" or layer=="BORDER" then Fade(state,t) end
            end
        end
    end
    local function Backdrop(f,state)
        if f.GetBackdrop and f.SetBackdrop then
            local old=f:GetBackdrop()
            if old then
                if not state.backdrop then state.backdrop={value=old,color={f:GetBackdropColor()},border={f:GetBackdropBorderColor()}} end
                f:SetBackdrop(nil)
            end
        end
    end
    local function Surface(f,state,kind)
        if not state.host then
            local host=CreateFrame("Frame",nil,f)
            art[host]=true
            host:EnableMouse(false); host:SetAllPoints(f)
            host:SetFrameLevel(math.max(0,f:GetFrameLevel()-(kind=="header" and 0 or 1)))
            if kind=="input" then S.EditBox(host)
            else S.Panel(host,{noBorder=kind=="panel" or kind=="header"}) end
            state.host=host
        end
        if not state.host:IsShown() then state.host:Show() end
    end
    local function Text(f)
        for _,key in ipairs({"Text","text","label","caption"}) do
            local t=f[key]
            if Safe(t) and t:GetObjectType()=="FontString" then return t end
        end
        local t=f.GetFontString and f:GetFontString()
        if Safe(t) and t:GetObjectType()=="FontString" then return t end
        for _,r in ipairs({f:GetRegions()}) do
            if Safe(r) and r:GetObjectType()=="FontString" then return r end
        end
    end
    local function MenuDescription(owner,description)
        if Ready() and Owned(owner) and ns.PreparePopupDescription then
            ns.PreparePopupDescription(S,module,owner,description,menuOptions)
        end
    end
    local function Paint(f,state,kind)
        if kind=="dropdown" then
            Backdrop(f,state);Chrome(f,state)
            Fade(state,f.Background);Fade(state,f.Arrow)
            Surface(f,state,"button")
            if not state.arrow then
                local arrow=f:CreateTexture(nil,"ARTWORK")
                arrow:SetSize(12,12);arrow:SetPoint("RIGHT",f,"RIGHT",-5,0)
                arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
                state.arrow=arrow;art[arrow]=true
            end
            state.arrow:SetVertexColor(S.GetAccentColor());state.arrow:Show()
            if not state.menu then
                state.menu=true;H.Hook(f,"RegisterMenu",MenuDescription)
            end
            if f.GetMenuDescription then MenuDescription(f,f:GetMenuDescription()) end
        elseif kind=="check" then
            -- Existing shared primitive owns only this addon-owned native check.
            if not state.check then
                local native={}
                for _,child in ipairs({f:GetChildren()}) do native[child]=true end
                S.Checkbox(f,{borderInset=4})
                -- Children created synchronously by this call are EUI decoration.
                -- Existing native children remain eligible for normal discovery.
                for _,child in ipairs({f:GetChildren()}) do if not native[child] then art[child]=true end end
                state.check=true
            end
        elseif kind=="input" then
            Backdrop(f,state);Chrome(f,state);Surface(f,state,"input")
        elseif kind=="scroll" then
            local thumb=f:GetThumbTexture()
            if Texture(thumb) then
                Chrome(f,state,true)
                for _,button in ipairs({f.ScrollUpButton,f.ScrollDownButton}) do
                    if Safe(button) then
                        excluded[button]=true
                        for _,t in ipairs({button:GetRegions()}) do Fade(state,t) end
                    end
                end
                if not state.scrollThumb then
                    local t=f:CreateTexture(nil,"ARTWORK")
                    t:SetPoint("TOP",thumb,"TOP");t:SetPoint("BOTTOM",thumb,"BOTTOM");t:SetWidth(5)
                    t:SetColorTexture(.45,.45,.45,.9)
                    state.scrollThumb=t;art[t]=true
                end
                state.scrollThumb:Show()
            end
        elseif kind=="button" then
            Backdrop(f,state);Chrome(f,state)
            for _,t in ipairs({f:GetRegions()}) do
                if Texture(t) and t~=state.hover and t:GetDrawLayer()=="HIGHLIGHT" then Fade(state,t) end
            end
            for _,getter in ipairs({"GetNormalTexture","GetPushedTexture","GetDisabledTexture"}) do
                if f[getter] then Fade(state,f[getter](f)) end
            end
            Surface(f,state,"button")
            if not state.hover then
                state.hover=f:CreateTexture(nil,"HIGHLIGHT")
                state.hover:SetAllPoints(f);state.hover:SetColorTexture(1,1,1,.07)
                art[state.hover]=true
            end
            state.hover:Show()
        elseif kind=="panel" or kind=="window" or kind=="header" then
            Backdrop(f,state);Chrome(f,state,kind=="header");Surface(f,state,kind)
        end
    end
    local function Semantic(f)
        if excluded[f] or art[f] then return true end
        -- Listing rows and icon controls keep native class, status and action art.
        if type(f.ActivateListing)=="function" and type(f.OpenContextMenu)=="function" then return true end
        if Texture(f.preview) or f.Unearned and f.Earned or Texture(f.fill) and Texture(f.border) then return true end
    end
    Walk = function(f,depth)
        depth=depth or 0
        if depth>20 or not Safe(f) or Native(f) or Semantic(f) then return end
        local state=states[f]
        if state and state.generation==generation then return end
        local kind=f:GetObjectType()
        if kind=="GameTooltip" or kind=="PlayerModel" or kind=="ModelScene" then return end
        -- Snapshot before styling; never discover our own EUI decoration children.
        local children={f:GetChildren()}
        if f.header and type(f.SetListings)=="function" then panels[f.header]=true end
        if type(f.SetNote)=="function" and type(f.RefreshNote)=="function" and not roots[f] then
            roots[f]="panel"
            H.Script(f,"OnShow",function()if Ready()then Walk(f)end end)
        end
        if not state then state={alpha={}};states[f]=state end
        local style
        if type(f.SetupMenu)=="function" and type(f.GetMenuDescription)=="function" then style="dropdown"
        elseif kind=="CheckButton" then style="check"
        elseif kind=="EditBox" then style="input"
        elseif kind=="Slider" and f.GetThumbTexture then style="scroll"
        elseif kind=="Button" and Text(f) then style="button"
        elseif roots[f] then style=roots[f]
        elseif panels[f] then style="panel"
        elseif f.GetBackdrop then
            local bg=f:GetBackdrop()
            if bg and type(bg.bgFile)=="string" and bg.bgFile~="" then style="panel"
            elseif bg and bg.edgeFile then
                -- An owned card's real fill is separate from its edge-only backdrop.
                for _,t in ipairs({f:GetRegions()}) do
                    if Texture(t) and t:GetDrawLayer()=="BACKGROUND" then style="panel";break end
                end
            end
        end
        if style then Paint(f,state,style) end
        state.generation=generation
        for _,child in ipairs(children) do
            if child:GetParent()==f then Walk(child,depth+1) end
        end
    end
    local function Observe(f,kind)
        if not Safe(f) or Native(f) then return end
        if not roots[f] then
            roots[f]=kind or "window"
            H.Script(f,"OnShow",function()if Ready() then Walk(f) end end)
        end
        if Ready() then Walk(f) end
    end
    local names={"LFGEnhancedOptionsFrame","LFGEnhancedRaidCompFrame","LFGEnhancedWhatsNewFrame",
        "LFGHowItShouldBeControllerSettings","LFGHowItShouldBeControllerActions",
        "LFGHowItShouldBeControllerKeyboard","LFGHowItShouldBeBindingConflict","LFGHowItShouldBeTutorialBubble"}
    local function Exclusions()
        local raid=app.RaidComp
        if raid and raid.frame and raid.frame~=excludedRaid then
            excludedRaid=raid.frame
            for _,key in ipairs({"slots","specButtons","coverageRows"}) do
                for _,f in pairs(raid[key] or {}) do excluded[f]=true end
            end
            if raid.ghost then excluded[raid.ghost]=true end
        end
    end
    Discover = function()
        if not Ready() then return end
        Exclusions()
        local context=app.GetTutorialContext()
        local panel=context and context.panel
        if Safe(panel) and panel:GetParent()==_G.LFGBrowseFrame
            and panel.groups and type(panel.groups.SetListings)=="function"
            and panel.players and type(panel.players.SetListings)=="function" then
            if panel.groups.header then panels[panel.groups.header]=true end
            if panel.players.header then panels[panel.players.header]=true end
            if Safe(panel.details) and type(panel.details.UpdateListing)=="function" then Observe(panel.details,"window") end
            if Safe(panel.whisperWindow) and panel.whispers and type(panel.whispers.SetListings)=="function" then Observe(panel.whisperWindow,"panel") end
            Observe(panel,"window")
            if not headerFound then
                -- Exactly one source-owned sibling references the owned panel.
                -- No UIParent/native-host recursion; only these direct children.
                for _,f in ipairs({_G.LFGBrowseFrame:GetChildren()}) do
                    if f~=panel and Safe(f) and f:GetNumPoints()==2 then
                        local p,r,to,x,y=f:GetPoint(1)
                        local bp,br,bt=f:GetPoint(2)
                        if p=="TOPLEFT" and r==_G.LFGBrowseFrame and to=="TOPLEFT" and x==4 and y==-21
                            and bp=="BOTTOMRIGHT" and br==panel and bt=="TOPRIGHT" then
                            Observe(f,"header");headerFound=true;break
                        end
                    end
                end
            end
        end
        for _,name in ipairs(names) do
            local f=_G[name]
            if Safe(f) and f:GetParent()==_G.UIParent then Observe(f,"window") end
        end
        local who=app.WhoList
        if who and who.view and who.view.page==_G.LFGWhoListFrame then Observe(who.view.frame,"panel") end
    end
    local function NewControl(_,f)
        if not Safe(f) or states[f] or not Owned(f) or not Ready() then return end
        -- Registered listing actions belong to semantic rows, not generic buttons.
        local parent=f:GetParent()
        if parent and Semantic(parent) then return end
        Walk(f)
    end
    local function Restore()
        for f,state in pairs(states) do
            for t,alpha in pairs(state.alpha) do if Safe(t) then t:SetAlpha(alpha) end end
            wipe(state.alpha)
            if state.backdrop and Safe(f) then
                local old=state.backdrop;f:SetBackdrop(old.value)
                f:SetBackdropColor(unpack(old.color));f:SetBackdropBorderColor(unpack(old.border));state.backdrop=nil
            end
            if state.host then state.host:Hide() end
            if state.hover then state.hover:Hide() end
            if state.arrow then state.arrow:Hide() end
            if state.scrollThumb then state.scrollThumb:Hide() end
            state.generation=nil
        end
    end
    Refresh = function()
        if not ns.IsEnabled(module) then Restore();return end
        if not Ready() then return end
        generation=generation+1;Discover()
        for root in pairs(roots) do if Visible(root) then Walk(root) end end
    end
    local function BindWho()
        local page=app.WhoList and app.WhoList.page
        if page==_G.LFGWhoListFrame and Safe(page) then
            H.Script(page,"OnShow",function()
                if Ready() and app.WhoList.view then Observe(app.WhoList.view.frame,"panel") end
            end)
        end
    end
    local function Bind()
        H.Hook(app,"AttachFinderDragging",Discover)
        H.Hook(app,"ToggleGroupFinder",Discover)
        for _,name in ipairs({"Toggle","Show","ShowTutorialSection"}) do H.Hook(app.Options,name,Discover) end
        if app.RaidComp then for _,name in ipairs({"Build","Show","Toggle"}) do H.Hook(app.RaidComp,name,Discover) end end
        if app.WhatsNew then H.Hook(app.WhatsNew,"TryShow",Discover) end
        if app.Gamepad then
            H.Hook(app.Gamepad,"RegisterControl",NewControl)
            H.Hook(app.Gamepad,"RegisterRoot",function(_,f)
                if Safe(f) and Owned(f:GetParent()) then Observe(f,"panel") end
            end)
            for _,name in ipairs({"ShowSettings","OpenKeyboard","ShowBindingConflict","ShowActions"}) do H.Hook(app.Gamepad,name,Discover) end
        end
        if app.Tutorial then for _,name in ipairs({"Start","Next","Back"}) do H.Hook(app.Tutorial,name,Discover) end end
        if app.WhoList then H.Hook(app.WhoList,"Attach",function()BindWho();Discover()end) end
        BindWho()
    end
    local events=CreateFrame("Frame")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_REGEN_ENABLED" then if pending then pending=false;Refresh() end
        end
    end)
    if EventRegistry and EventRegistry.RegisterCallback then
        EventRegistry:RegisterCallback("MenuProxy.OnShow",function(_,menu)
            local owner=menu and menu.GetOwnerRegion and menu:GetOwnerRegion()
            if Owned(owner) and Ready() and ns.BindPopupList then ns.BindPopupList(S,module,owner,menu,menuOptions) end
        end,module)
    end
    module.refresh=Refresh
    if S.OnLooksChanged then S.OnLooksChanged(Refresh) end
    Bind();Discover()
end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("LFGHowItShouldBe",DefineSkin)
else DefineSkin() end
